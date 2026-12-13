/**
 * Request logic for the status API: checks the API key, validates the body
 * and writes an order's live status.
 *
 * Everything that touches the outside world (the secret, Firestore, the
 * clock, the logger) comes in through {@link Deps}, so the handler runs in
 * plain unit tests with no emulator.
 */

import { timingSafeEqual } from "node:crypto";

import { isOrderStatus, ORDER_STATUSES, OrderStatusName } from "./statuses";

/** The document written to `orderStatus/{orderId}`. */
export interface StatusWrite {
  /** The new status name, always one of the known names. */
  status: OrderStatusName;
  /** The merchant the order belongs to, as the caller sent it. */
  merchantId: string;
  /** When the status changed. */
  updatedAt: Date;
}

/** The parts of an HTTP request the handler reads. */
export interface StatusRequest {
  /** The HTTP method, for example `POST`. */
  method: string;
  /** The `x-api-key` header, or undefined when it is absent. */
  apiKey?: string;
  /** The parsed JSON body. Anything may arrive here. */
  body: unknown;
}

/** The status code and JSON body the handler wants sent back. */
export interface StatusResponse {
  /** HTTP status code. */
  status: number;
  /** JSON response body. */
  body: unknown;
}

/** The outside world the handler depends on. */
export interface Deps {
  /** Returns the expected API key. May throw; that counts as missing. */
  readSecret(): string | undefined;
  /** Writes the status document for `orderId`. */
  writeStatus(orderId: string, data: StatusWrite): Promise<void>;
  /** Returns the current time. */
  now(): Date;
  /** Records an unexpected failure for the operator. */
  logError(message: string, error: unknown): void;
}

/** Signature of a constant-time buffer comparison such as `timingSafeEqual`. */
export type CompareBuffers = (a: Buffer, b: Buffer) => boolean;

/**
 * Returns true when `provided` equals `secret`.
 *
 * The comparison runs in constant time. `timingSafeEqual` throws on buffers
 * of different lengths, so the lengths are checked first. A missing or empty
 * secret never matches, so a misconfigured deploy fails closed.
 */
export function apiKeyMatches(
  provided: string | undefined,
  secret: string | undefined,
  compare: CompareBuffers = timingSafeEqual,
): boolean {
  if (!secret || provided === undefined) return false;
  const given = Buffer.from(provided, "utf8");
  const expected = Buffer.from(secret, "utf8");
  if (given.length !== expected.length) return false;
  return compare(given, expected);
}

/** Builds the `{error: {code, message}}` body every failure uses. */
function failure(status: number, code: string, message: string): StatusResponse {
  return { status, body: { error: { code, message } } };
}

/** Returns true when `value` is a string with at least one character. */
function isNonEmptyString(value: unknown): value is string {
  return typeof value === "string" && value.length > 0;
}

/** Calls `readSecret`, treating a throw as a missing secret. */
function safeReadSecret(deps: Deps): string | undefined {
  try {
    return deps.readSecret();
  } catch {
    return undefined;
  }
}

/**
 * Handles one status API request.
 *
 * Order of checks: method (405), API key (401), body shape (400
 * `invalid_request`), status name (400 `invalid_status`). Only a request
 * that passes all four reaches Firestore. Returns 200 with the order id,
 * status and ISO 8601 UTC time of the change, or 500 when the write fails.
 */
export async function handleUpdateOrderStatus(
  req: StatusRequest,
  deps: Deps,
): Promise<StatusResponse> {
  if (req.method !== "POST") {
    return failure(405, "method_not_allowed", "Use POST.");
  }

  if (!apiKeyMatches(req.apiKey, safeReadSecret(deps))) {
    return failure(401, "unauthorized", "Missing or wrong API key.");
  }

  const body = req.body;
  if (typeof body !== "object" || body === null || Array.isArray(body)) {
    return failure(400, "invalid_request", "Send a JSON object body.");
  }
  const { orderId, merchantId, status } = body as Record<string, unknown>;
  if (
    !isNonEmptyString(orderId) ||
    !isNonEmptyString(merchantId) ||
    !isNonEmptyString(status)
  ) {
    return failure(
      400,
      "invalid_request",
      "orderId, merchantId and status must be non-empty strings.",
    );
  }
  // Reject invalid Firestore document IDs before attempting a write.
  if (
    orderId.includes("/") ||
    orderId === "." ||
    orderId === ".." ||
    /^__.*__$/s.test(orderId) ||
    Buffer.byteLength(orderId, "utf8") > 1500 ||
    Buffer.from(orderId, "utf8").toString("utf8") !== orderId
  ) {
    return failure(400, "invalid_request", "Invalid order ID.");
  }
  // The push for this change goes to the topic `merchant-<merchantId>`, and
  // FCM topic names allow only these characters.
  if (!/^[A-Za-z0-9\-_.~%]+$/.test(merchantId)) {
    return failure(
      400,
      "invalid_request",
      "merchantId may only use letters, digits and - _ . ~ %.",
    );
  }
  if (!isOrderStatus(status)) {
    return failure(
      400,
      "invalid_status",
      `Unknown status. Use one of: ${ORDER_STATUSES.join(", ")}.`,
    );
  }

  const updatedAt = deps.now();
  try {
    await deps.writeStatus(orderId, { status, merchantId, updatedAt });
  } catch (error) {
    deps.logError(`Failed to write status for order ${orderId}`, error);
    return failure(500, "write_failed", "Couldn't save the status. Try again.");
  }

  return {
    status: 200,
    body: { orderId, status, updatedAt: updatedAt.toISOString() },
  };
}

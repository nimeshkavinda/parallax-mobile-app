/**
 * Push logic for status changes: decides whether a write to
 * `orderStatus/{orderId}` deserves a push and builds the FCM message.
 *
 * The app subscribes to `merchant-<merchantId>` after login and reads the
 * `data` block to open the order, so the topic name and payload keys here
 * must match `lib/core/push/status_push.dart`.
 *
 * FCM and the logger come in through {@link PushDeps}, so the handler runs in
 * plain unit tests with no emulator and no real sends.
 */

import { isOrderStatus } from "./statuses";

/** The Android notification channel the app creates for status pushes. */
export const STATUS_CHANNEL_ID = "order_status";

/** The fields of an `orderStatus` document the push reads. */
export interface StatusDoc {
  /** The status name, as `updateOrderStatus` wrote it. */
  status?: unknown;
  /** The merchant the order belongs to. */
  merchantId?: unknown;
}

/** A topic message in the shape `firebase-admin` `messaging().send` takes. */
export interface StatusPushMessage {
  /** The FCM topic, `merchant-<merchantId>`. */
  topic: string;
  /** What the system tray shows. */
  notification: { title: string; body: string };
  /** What the app reads to open the order. Values must be strings. */
  data: {
    type: "order_status";
    orderId: string;
    status: string;
    merchantId: string;
  };
  /** Android delivery options. */
  android: {
    priority: "high";
    notification: { channelId: string };
  };
}

/** The outside world the trigger depends on. */
export interface PushDeps {
  /** Sends one message through FCM. */
  send(message: StatusPushMessage): Promise<void>;
  /** Records why a push was skipped or failed. */
  logInfo(message: string): void;
  /** Records a failed send for the operator. */
  logError(message: string, error: unknown): void;
}

/** The topic a merchant's device subscribes to. */
export function merchantTopic(merchantId: string): string {
  return `merchant-${merchantId}`;
}

/** Builds the push for `orderId` moving to `status`. */
export function buildStatusPush(
  orderId: string,
  status: string,
  merchantId: string,
): StatusPushMessage {
  return {
    topic: merchantTopic(merchantId),
    notification: {
      title: "Order status updated",
      body: `Order ${orderId} is now ${status}.`,
    },
    data: { type: "order_status", orderId, status, merchantId },
    android: {
      priority: "high",
      notification: { channelId: STATUS_CHANNEL_ID },
    },
  };
}

/**
 * Returns the push a write deserves, or null when it deserves none.
 *
 * `before` and `after` are the document data, or undefined when the document
 * did not exist. A delete, an unchanged status and a document the status API
 * could not have written all produce null.
 */
export function pushForWrite(
  orderId: string,
  before: StatusDoc | undefined,
  after: StatusDoc | undefined,
): StatusPushMessage | null {
  if (after === undefined) return null;
  const { status, merchantId } = after;
  if (!isOrderStatus(status)) return null;
  if (typeof merchantId !== "string" || !/^[A-Za-z0-9\-_.~%]+$/.test(merchantId)) {
    return null;
  }
  if (before !== undefined && before.status === status) return null;
  return buildStatusPush(orderId, status, merchantId);
}

/**
 * Handles one write to `orderStatus/{orderId}`.
 *
 * Sends at most one push. A failed send is logged and swallowed: the status
 * is already saved, and the app shows it on the next refresh.
 */
export async function handleStatusWrite(
  orderId: string,
  before: StatusDoc | undefined,
  after: StatusDoc | undefined,
  deps: PushDeps,
): Promise<void> {
  const message = pushForWrite(orderId, before, after);
  if (message === null) {
    deps.logInfo(`No push for order ${orderId}.`);
    return;
  }
  try {
    await deps.send(message);
  } catch (error) {
    deps.logError(`Failed to send the status push for order ${orderId}`, error);
  }
}

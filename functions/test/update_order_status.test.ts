/** Unit tests for the status API handler, with fake dependencies. */

import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  apiKeyMatches,
  Deps,
  handleUpdateOrderStatus,
  StatusRequest,
  StatusWrite,
} from "../src/update_order_status";

const SECRET = "k".repeat(24);
const NOW = new Date("2026-12-13T08:30:00.000Z");
const VALID_BODY = {
  orderId: "CFC0060300",
  merchantId: "MC-0002",
  status: "Delivered",
};

/** Fake dependencies that record every write and logged error. */
function fakeDeps(overrides: Partial<Deps> = {}) {
  const writes: Array<{ orderId: string; data: StatusWrite }> = [];
  const errors: Array<{ message: string; error: unknown }> = [];
  const deps: Deps = {
    readSecret: () => SECRET,
    writeStatus: async (orderId, data) => {
      writes.push({ orderId, data });
    },
    now: () => NOW,
    logError: (message, error) => {
      errors.push({ message, error });
    },
    ...overrides,
  };
  return { deps, writes, errors };
}

/** A POST with the right key and a valid body, with optional changes. */
function request(overrides: Partial<StatusRequest> = {}): StatusRequest {
  return { method: "POST", apiKey: SECRET, body: VALID_BODY, ...overrides };
}

/** Returns the error code from a failure body. */
function errorCode(body: unknown): string {
  return (body as { error: { code: string } }).error.code;
}

describe("handleUpdateOrderStatus", () => {
  it("writes the status and returns 200 for a valid request", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(request(), deps);

    assert.equal(res.status, 200);
    assert.deepEqual(res.body, {
      orderId: "CFC0060300",
      status: "Delivered",
      updatedAt: "2026-12-13T08:30:00.000Z",
    });
    assert.deepEqual(writes, [
      {
        orderId: "CFC0060300",
        data: { status: "Delivered", merchantId: "MC-0002", updatedAt: NOW },
      },
    ]);
  });

  for (const [label, readSecret] of [
    ["undefined", () => undefined],
    ["empty", () => ""],
    [
      "unreadable",
      () => {
        throw new Error("secret not available");
      },
    ],
  ] as const) {
    it(`fails closed with 401 when the secret is ${label}`, async () => {
      const { deps, writes } = fakeDeps({ readSecret });

      const res = await handleUpdateOrderStatus(request({ apiKey: "" }), deps);
      const withKey = await handleUpdateOrderStatus(request(), deps);

      assert.equal(res.status, 401);
      assert.equal(errorCode(res.body), "unauthorized");
      assert.equal(withKey.status, 401);
      assert.equal(writes.length, 0);
    });
  }

  it("returns 401 when the x-api-key header is absent", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(
      request({ apiKey: undefined }),
      deps,
    );

    assert.equal(res.status, 401);
    assert.equal(errorCode(res.body), "unauthorized");
    assert.equal(writes.length, 0);
  });

  it("returns 401 for a wrong key of the same length", async () => {
    const { deps, writes } = fakeDeps();
    const wrong = "x".repeat(SECRET.length);

    const res = await handleUpdateOrderStatus(request({ apiKey: wrong }), deps);

    assert.equal(res.status, 401);
    assert.equal(errorCode(res.body), "unauthorized");
    assert.equal(writes.length, 0);
  });

  it("returns 401 for a key of a different length", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(
      request({ apiKey: "wrong" }),
      deps,
    );

    assert.equal(res.status, 401);
    assert.equal(errorCode(res.body), "unauthorized");
    assert.equal(writes.length, 0);
  });

  it("checks the key before the body", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(
      request({ apiKey: "wrong", body: "not an object" }),
      deps,
    );

    assert.equal(res.status, 401);
    assert.equal(writes.length, 0);
  });

  const badBodies: Array<[string, unknown]> = [
    ["a string body", "orderId=CFC0060300"],
    ["a null body", null],
    ["an array body", [VALID_BODY]],
    ["an undefined body", undefined],
  ];
  for (const field of ["orderId", "merchantId", "status"] as const) {
    badBodies.push([`${field} missing`, { ...VALID_BODY, [field]: undefined }]);
    badBodies.push([`${field} empty`, { ...VALID_BODY, [field]: "" }]);
    badBodies.push([`${field} a number`, { ...VALID_BODY, [field]: 42 }]);
  }
  for (const [label, body] of badBodies) {
    it(`returns 400 invalid_request for ${label}`, async () => {
      const { deps, writes } = fakeDeps();

      const res = await handleUpdateOrderStatus(request({ body }), deps);

      assert.equal(res.status, 400);
      assert.equal(errorCode(res.body), "invalid_request");
      assert.equal(writes.length, 0);
    });
  }

  it("returns 400 invalid_status naming the allowed statuses", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(
      request({ body: { ...VALID_BODY, status: "Lost" } }),
      deps,
    );

    assert.equal(res.status, 400);
    assert.equal(errorCode(res.body), "invalid_status");
    const message = (res.body as { error: { message: string } }).error.message;
    assert.match(message, /Pickup Rider Assigned/);
    assert.match(message, /Failed To Deliver/);
    assert.equal(writes.length, 0);
  });

  for (const [reason, orderId] of [
    ["a path", "a/b"],
    ["a dot", "."],
    ["two dots", ".."],
    ["a reserved name", "__x__"],
    ["more than 1500 bytes", "é".repeat(751)],
    ["invalid Unicode", "\ud800"],
  ]) {
    it(`returns 400 without writing when orderId is ${reason}`, async () => {
      const { deps, writes } = fakeDeps();
      const res = await handleUpdateOrderStatus(
        request({ body: { ...VALID_BODY, orderId } }),
        deps,
      );
      assert.equal(res.status, 400);
      assert.equal(errorCode(res.body), "invalid_request");
      assert.equal(writes.length, 0);
    });
  }

  it("returns 400 when merchantId cannot be part of a topic name", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(
      request({ body: { ...VALID_BODY, merchantId: "MC 0002" } }),
      deps,
    );

    assert.equal(res.status, 400);
    assert.equal(errorCode(res.body), "invalid_request");
    assert.equal(writes.length, 0);
  });

  it("returns 500 and logs the error when the write fails", async () => {
    const cause = new Error("firestore down");
    const { deps, errors } = fakeDeps({
      writeStatus: async () => {
        throw cause;
      },
    });

    const res = await handleUpdateOrderStatus(request(), deps);

    assert.equal(res.status, 500);
    assert.equal(errorCode(res.body), "write_failed");
    assert.equal(errors.length, 1);
    assert.equal(errors[0].error, cause);
  });

  it("returns 405 for a GET", async () => {
    const { deps, writes } = fakeDeps();

    const res = await handleUpdateOrderStatus(request({ method: "GET" }), deps);

    assert.equal(res.status, 405);
    assert.equal(errorCode(res.body), "method_not_allowed");
    assert.equal(writes.length, 0);
  });
});

describe("apiKeyMatches", () => {
  it("does not call the comparison when the lengths differ", () => {
    let calls = 0;
    const compare = () => {
      calls++;
      return true;
    };

    assert.equal(apiKeyMatches("wrong", SECRET, compare), false);
    assert.equal(calls, 0);
  });

  it("uses the comparison when the lengths match", () => {
    let calls = 0;
    const compare = () => {
      calls++;
      return false;
    };

    assert.equal(apiKeyMatches("x".repeat(SECRET.length), SECRET, compare), false);
    assert.equal(calls, 1);
  });

  it("matches the right key", () => {
    assert.equal(apiKeyMatches(SECRET, SECRET), true);
  });

  it("never matches an empty or missing secret", () => {
    assert.equal(apiKeyMatches("", ""), false);
    assert.equal(apiKeyMatches("", undefined), false);
    assert.equal(apiKeyMatches(undefined, undefined), false);
  });
});

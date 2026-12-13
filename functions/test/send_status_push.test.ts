/** Unit tests for the status push trigger, with a fake FCM sender. */

import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  handleStatusWrite,
  pushForWrite,
  PushDeps,
  StatusDoc,
  StatusPushMessage,
} from "../src/send_status_push";

/** Fake dependencies that record every send and logged error. */
function fakeDeps(send?: PushDeps["send"]) {
  const sent: StatusPushMessage[] = [];
  const errors: Array<{ message: string; error: unknown }> = [];
  const deps: PushDeps = {
    send:
      send ??
      (async (message) => {
        sent.push(message);
      }),
    logInfo: () => {},
    logError: (message, error) => {
      errors.push({ message, error });
    },
  };
  return { deps, sent, errors };
}

const CANCELLED: StatusDoc = { status: "Cancelled", merchantId: "MC-0002" };
const DELIVERED: StatusDoc = { status: "Delivered", merchantId: "MC-0002" };

describe("pushForWrite", () => {
  it("builds the topic, notification and data for a status change", () => {
    assert.deepEqual(pushForWrite("CFC0060300", CANCELLED, DELIVERED), {
      topic: "merchant-MC-0002",
      notification: {
        title: "Order status updated",
        body: "Order CFC0060300 is now Delivered.",
      },
      data: {
        type: "order_status",
        orderId: "CFC0060300",
        status: "Delivered",
        merchantId: "MC-0002",
      },
      android: {
        priority: "high",
        notification: { channelId: "order_status" },
      },
    });
  });

  it("pushes on the first write of a document", () => {
    const message = pushForWrite("CF0003034", undefined, DELIVERED);
    assert.equal(message?.data.status, "Delivered");
    assert.equal(message?.topic, "merchant-MC-0002");
  });

  it("sends nothing when the status did not change", () => {
    assert.equal(pushForWrite("CFC0060300", DELIVERED, DELIVERED), null);
  });

  it("sends nothing when the document is deleted", () => {
    assert.equal(pushForWrite("CFC0060300", DELIVERED, undefined), null);
  });

  for (const [label, after] of [
    ["an unknown status", { status: "Lost", merchantId: "MC-0002" }],
    ["a missing status", { merchantId: "MC-0002" }],
    ["a missing merchantId", { status: "Delivered" }],
    ["a merchantId FCM cannot use", { status: "Delivered", merchantId: "a b" }],
  ] as const) {
    it(`sends nothing for ${label}`, () => {
      assert.equal(pushForWrite("CFC0060300", CANCELLED, after), null);
    });
  }
});

describe("handleStatusWrite", () => {
  it("sends one push for a change", async () => {
    const { deps, sent } = fakeDeps();

    await handleStatusWrite("CFC0060300", CANCELLED, DELIVERED, deps);

    assert.equal(sent.length, 1);
    assert.equal(sent[0].notification.body, "Order CFC0060300 is now Delivered.");
  });

  it("sends one push when the same status is written twice", async () => {
    const { deps, sent } = fakeDeps();

    await handleStatusWrite("CFC0060300", CANCELLED, DELIVERED, deps);
    await handleStatusWrite("CFC0060300", DELIVERED, DELIVERED, deps);

    assert.equal(sent.length, 1);
  });

  it("logs a failed send instead of throwing", async () => {
    const failure = new Error("messaging/unavailable");
    const { deps, errors } = fakeDeps(async () => {
      throw failure;
    });

    await handleStatusWrite("CFC0060300", CANCELLED, DELIVERED, deps);

    assert.equal(errors.length, 1);
    assert.match(errors[0].message, /CFC0060300/);
    assert.equal(errors[0].error, failure);
  });
});

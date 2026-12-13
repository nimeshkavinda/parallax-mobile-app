/**
 * Guards the scaling limits that keep both Functions inside the free tier.
 */

import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { sendStatusPush, updateOrderStatus } from "../src/index";

describe("deploy limits", () => {
  for (const [name, fn] of [
    ["updateOrderStatus", updateOrderStatus],
    ["sendStatusPush", sendStatusPush],
  ] as const) {
    it(`${name} runs at most one instance in asia-south1`, () => {
      assert.equal(fn.__endpoint.maxInstances, 1);
      assert.deepEqual(fn.__endpoint.region, ["asia-south1"]);
    });
  }
});

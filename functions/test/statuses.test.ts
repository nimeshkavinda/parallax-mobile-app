/**
 * Keeps the Functions status vocabulary in step with the app's, so the API
 * never accepts a status the app cannot show, or rejects one it can.
 */

import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, it } from "node:test";

import { isOrderStatus, ORDER_STATUSES } from "../src/statuses";

/** The nine status names from the experience spec, in legend order. */
const EXPECTED = [
  "Pickup Rider Assigned",
  "Picked Up",
  "Confirmed",
  "Delivered",
  "Partially Delivered",
  "Cancelled",
  "Draft",
  "Rescheduled",
  "Failed To Deliver",
];

/** Path to the app's status map, from the compiled `lib/test/` folder. */
const DART_STATUS_FILE = resolve(
  __dirname,
  "../../../lib/features/orders/data/order_status.dart",
);

/** Reads the keys of `OrderStatus.all` from the Dart source, in order. */
function dartStatusNames(): string[] {
  const source = readFileSync(DART_STATUS_FILE, "utf8");
  const start = source.indexOf("static const Map<String, OrderStatus> all = {");
  assert.notEqual(start, -1, "OrderStatus.all not found in the Dart file");
  const end = source.indexOf("\n  };", start);
  assert.notEqual(end, -1, "end of OrderStatus.all not found");
  const block = source.slice(start, end);
  return [...block.matchAll(/^\s*'([^']+)':\s*OrderStatus\(/gm)].map(
    (match) => match[1],
  );
}

describe("ORDER_STATUSES", () => {
  it("lists exactly the nine known names", () => {
    assert.deepEqual([...ORDER_STATUSES], EXPECTED);
  });

  it("matches the keys of the app's OrderStatus map", () => {
    assert.deepEqual([...ORDER_STATUSES], dartStatusNames());
  });

  it("accepts known names only, matching case exactly", () => {
    assert.equal(isOrderStatus("Delivered"), true);
    assert.equal(isOrderStatus("delivered"), false);
    assert.equal(isOrderStatus("Lost"), false);
    assert.equal(isOrderStatus(7), false);
  });
});

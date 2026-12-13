/**
 * The order status vocabulary the status API accepts.
 *
 * The app keeps the same nine names, with their colors, in
 * `lib/features/orders/data/order_status.dart`. A test parses that file and
 * fails if the two lists drift apart.
 */

/** Every status name an order can have, in the app's legend order. */
export const ORDER_STATUSES = [
  "Pickup Rider Assigned",
  "Picked Up",
  "Confirmed",
  "Delivered",
  "Partially Delivered",
  "Cancelled",
  "Draft",
  "Rescheduled",
  "Failed To Deliver",
] as const;

/** One of the nine known status names. */
export type OrderStatusName = (typeof ORDER_STATUSES)[number];

/** Returns true when `value` is exactly one of the known status names. */
export function isOrderStatus(value: unknown): value is OrderStatusName {
  return (
    typeof value === "string" &&
    (ORDER_STATUSES as readonly string[]).includes(value)
  );
}

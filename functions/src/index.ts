/**
 * Cloud Functions entry point.
 *
 * `updateOrderStatus` is the only way an order's live status changes. It
 * takes `{orderId, merchantId, status}` with an `x-api-key` header and writes
 * `orderStatus/{orderId}`, which the app reads on top of the mock data.
 */

import { initializeApp } from "firebase-admin/app";
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import { defineSecret } from "firebase-functions/params";
import { onRequest } from "firebase-functions/v2/https";

import { handleUpdateOrderStatus } from "./update_order_status";

initializeApp();

/** The shared key callers send in `x-api-key`, kept in Secret Manager. */
const STATUS_API_KEY = defineSecret("STATUS_API_KEY");

/**
 * HTTPS endpoint that changes an order's status.
 *
 * Adapts the Express request to the pure handler and wires it to the
 * secret, Firestore, the clock and the Functions logger.
 */
export const updateOrderStatus = onRequest(
  { region: "asia-south1", secrets: [STATUS_API_KEY] },
  async (req, res) => {
    const result = await handleUpdateOrderStatus(
      { method: req.method, apiKey: req.get("x-api-key"), body: req.body },
      {
        readSecret: () => STATUS_API_KEY.value(),
        writeStatus: async (orderId, data) => {
          await getFirestore()
            .collection("orderStatus")
            .doc(orderId)
            .set({
              status: data.status,
              merchantId: data.merchantId,
              updatedAt: Timestamp.fromDate(data.updatedAt),
            });
        },
        now: () => new Date(),
        logError: (message, error) => logger.error(message, error),
      },
    );
    res.status(result.status).json(result.body);
  },
);

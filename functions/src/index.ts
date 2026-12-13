/**
 * Cloud Functions entry point.
 *
 * `updateOrderStatus` is the only way an order's live status changes. It
 * takes `{orderId, merchantId, status}` with an `x-api-key` header and writes
 * `orderStatus/{orderId}`, which the app reads on top of the mock data.
 * `sendStatusPush` watches those documents and pushes each change to the
 * merchant's topic.
 *
 * Each Function runs at most one instance, so a flood of requests to the
 * public URL queues instead of scaling up and billing more instances.
 */

import { initializeApp } from "firebase-admin/app";
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import { getMessaging } from "firebase-admin/messaging";
import { defineSecret } from "firebase-functions/params";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { onRequest } from "firebase-functions/v2/https";

import { handleStatusWrite, StatusPushMessage } from "./send_status_push";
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
  { region: "asia-south1", maxInstances: 1, secrets: [STATUS_API_KEY] },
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

/**
 * Sends the FCM message, or only logs it in the local emulator.
 *
 * The emulator suite has no FCM, so a send there would reach the real
 * service with demo credentials and fail. Logging keeps local runs free and
 * shows the exact message a deploy would send.
 */
async function sendPush(message: StatusPushMessage): Promise<void> {
  if (process.env.FUNCTIONS_EMULATOR === "true") {
    logger.info("Emulator: status push not sent", message);
    return;
  }
  await getMessaging().send(message);
}

/**
 * Pushes an order's new status to its merchant's devices.
 *
 * Runs on every write to `orderStatus/{orderId}`, including the first. The
 * pure handler skips deletes and unchanged statuses and logs failed sends.
 */
export const sendStatusPush = onDocumentWritten(
  {
    document: "orderStatus/{orderId}",
    region: "asia-south1",
    maxInstances: 1,
  },
  async (event) => {
    await handleStatusWrite(
      event.params.orderId,
      event.data?.before.data(),
      event.data?.after.data(),
      {
        send: sendPush,
        logInfo: (message) => logger.info(message),
        logError: (message, error) => logger.error(message, error),
      },
    );
  },
);

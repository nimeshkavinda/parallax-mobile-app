# Postman mock

`parallax-mock.postman_collection.json` is the mock backend the app reads from. It holds no keys.

## Endpoints

| Request | Example | Returns |
| --- | --- | --- |
| `POST /auth/login` | Log in: success | 200 with a token and the merchant profile |
| `POST /auth/login` | Log in: wrong password | 401 with `{"error": {"code": "invalid_credentials", ...}}` |
| `GET /dashboard` | Dashboard: success | 200 with `orders` (count, delivery charge) and `finance` (invoice value, pending, paid, approved). Money is in LKR |
| `GET /dashboard/status` | Status statistics: page 1 | 200 with the first six `statuses` (name, orders, delivery charge in LKR, ratio as a whole percent) and `hasMore: true` |
| `GET /dashboard/status?page=2` | Status statistics: page 2 | 200 with the last three `statuses` and `hasMore: false`. The app asks for it when the merchant taps "see more" |
| `GET /orders` | Orders: success | 200 with an `orders` array. Each order has a unique `id` and a `status`, including CF0003034 (Confirmed) and CFC0060300 (Cancelled). |
| `GET /orders/{id}` | Order {id}: success | 200 with matching details for every ID in `GET /orders`. The seven orders CF0003035 through CF0003041 have fictional customer details and no remarks. |
| `GET /orders/CF0003034` | Order CF0003034: success | 200 with the order detail: `status`, `cod` in LKR, `weight`, `createdAt`, the `summary` blocks (merchant and customer details) and three `remarks`, each with `author`, `text`, `tags`, `readBy` and `createdAt` |
| `GET /orders/CFC0060300` | Order CFC0060300: success | 200 with the detail of the Cancelled order used in the status push demo. Its `remarks` list is empty |

My Orders uses the status in `orderStatus/{id}` when available. Refresh to see changes. Dashboard statistics stay fixed.

The order detail sheet also uses `orderStatus/{id}` when available. Remarks added in the app stay in memory until the app restarts. The app checks that the detail body's `id` matches the order it asked for, because the mock may answer an unknown order ID with the nearest saved example; a mismatch shows "Can't load order.".

Demo credentials: `demo@example.com` / `demo1234`. The same email with the password `wrong-password` returns the 401.

## Set up the mock server

1. In Postman, choose **Import** and pick this folder's `parallax-mock.postman_collection.json`.
2. Open the collection's **...** menu and choose **Mock collection**. Give the mock a name and leave **Make mock server private** unticked, so the app needs no Postman API key.
3. Copy the mock URL, for example `https://<id>.mock.pstmn.io`.
4. Copy `config/dev.example.json` to `config/dev.json` and set `MOCK_BASE_URL` to that URL. `config/dev.json` is gitignored.
5. Run the app with `flutter run --dart-define-from-file=config/dev.json`.

## Update the live mock after changing the collection

A mock server stays tied to the collection it was created from. Importing the file again creates a new collection, and the old mock stops answering. To change an existing mock, edit the collection in place: either by hand in Postman, or by sending the file to the Postman API (`PUT /collections/{uid}`) with your own Postman API key. A first-time setup needs neither: follow the steps above.

## How the mock picks the status page

The two status examples share the path and differ only in the `page` query parameter. Postman's matching compares query parameters, so a request with no query gets page 1 and `?page=2` gets page 2. The app sends no query for the first page.

## How the mock picks the failing example

Both examples share the method and path, so the mock needs the request body to tell them apart. The app sends the header `x-mock-match-request-body: true` on the login request. Postman then filters out every example whose saved request body does not match the incoming body. The header takes precedence over the mock server's own matching settings, so no extra configuration is needed. See Postman's [matching algorithm](https://learning.postman.com/docs/design-apis/mock-apis/matching-algorithm/) docs.

Keep `Content-Type: application/json` on the request and both saved examples. Use `wrong-password` for the 401 demo. In the live mock check, a password outside the two saved examples returned 404 and the app showed "We couldn't find that."

## Status API

The **Status API** folder holds one request, **Update order status**. It calls the `updateOrderStatus` Cloud Function, not the mock, and is how a demo changes an order's live status. The mock server ignores it.

| Request | Body | Returns |
| --- | --- | --- |
| `POST {{STATUS_FUNCTION_URL}}` with `x-api-key` | `{"orderId": "CFC0060300", "merchantId": "MC-0002", "status": "Delivered"}` | 200 with `orderId`, `status` and `updatedAt` (ISO 8601 UTC) |

Failures use `{"error": {"code", "message"}}`: 401 `unauthorized` for a missing or wrong key, 400 `invalid_request` for a body that is not a JSON object, a missing, empty or non-string field, an `orderId` that violates [Firestore document ID limits](https://firebase.google.com/docs/firestore/quotas#collections_documents_and_fields), or a `merchantId` with characters a push topic name cannot hold, 400 `invalid_status` for a status outside the nine names the app knows, 405 for anything but POST, and 500 `write_failed` when Firestore rejects the write.

To send it:

1. Copy `postman/environment.example` to `postman/parallax.postman_environment.json`. That file is gitignored, so the key never reaches git.
2. In the copy, set `STATUS_FUNCTION_URL` to the deployed function's URL (`firebase deploy --only functions` prints it) and `STATUS_API_KEY` to the value you stored with `firebase functions:secrets:set STATUS_API_KEY`.
3. In Postman, choose **Import**, pick the copy, and select the **Parallax status API** environment.
4. Send **Update order status**. The function writes `orderStatus/{orderId}`, which the app reads on top of the mock status.

The function trusts the `merchantId` it is sent. Only callers holding the key get past the check, and the mock data is not in Firebase to check the merchant against, so this is a demo limit: anyone with the key can set any order's status for any merchant.

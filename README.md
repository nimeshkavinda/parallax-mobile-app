# Merchant shipping insights

This Flutter app lets a merchant check delivery progress, look up an order and download orders by status. It uses fictional data. Use only the demo credentials below.

## Three ways to run it

1. **Install the [signed Android APK](https://github.com/nimeshkavinda/parallax-mobile-app/releases/download/v1.0.0/parallax.apk).** The full demo uses the hosted mock, Firebase and Google Maps. No setup is needed.
2. **[Build with the public mock](#build-with-the-public-mock).** Try login, the dashboard, orders, Excel downloads and remarks. Statuses stay fixed. Live updates, push notifications and maps are unavailable.
3. **[Build with your own Firebase project](#configure-firebase-and-maps).** Start with the mock setup below, then connect Firebase and Maps to test the full flow, including sending your own status changes.

Sign in with `demo@example.com` and `demo1234`. Use `wrong-password` with the same email to try the login error.

## Build with the public mock

Use Flutter 3.50.1, JDK 21 and Android SDK Platform 37. Run `flutter doctor` and start an Android emulator. Use an image with Google Play services for the full demo.

From the project root, run these commands.

```sh
flutter pub get
cp config/dev.example.json config/dev.json
```

In `config/dev.json`, set `MOCK_BASE_URL` to `https://7322be5d-cd87-4b11-b93d-757715fdff5d.mock.pstmn.io`. Keep `MERCHANT_BRAND_NAME` or supply a display name. The [hosted mock orders](https://7322be5d-cd87-4b11-b93d-757715fdff5d.mock.pstmn.io/orders) show the sample data.

```sh
flutter run --dart-define-from-file=config/dev.json
```

To build an installable debug APK, run `flutter build apk --debug --dart-define-from-file=config/dev.json`. Rebuild after changing the configuration. Use a separate emulator if you already have the signed release installed, since Android requires matching certificates for updates.

For your own mock, import the [Postman collection](postman/parallax-mock.postman_collection.json), choose **Mock collection**, leave **Make mock server private** unchecked and use the new URL in `config/dev.json`. The [mock guide](postman/README.md) explains how to update an existing collection.

## Configure Firebase and Maps

Use a dedicated Firebase project. Functions and Maps require billing. Select the Blaze plan for the deployed demo and set a USD 1 budget alert. An alert warns you of spending but does not stop charges. Check quotas and remove unused deployments after the demo.

1. Use Node.js 22 and the FlutterFire CLI. Make sure the Firebase CLI is on the path for FlutterFire. Run `npx -y firebase-tools@latest login`. Replace `YOUR_PROJECT_ID` below with your project ID.
2. Enable Anonymous sign-in in Firebase Authentication and the Firebase Cloud Messaging API. Create the default Firestore database in Standard edition in Mumbai (`asia-south1`).
3. Run `flutterfire configure --project YOUR_PROJECT_ID --platforms=android`. Decline reuse of existing project settings if prompted. Register `com.nimeshkavinda.parallax_mobile_app`. Check that `android/app/google-services.json` points to your project. The app uses native configuration. [The example Dart file](lib/firebase_options.example.dart) shows the generated options.
4. Run `(cd android && ./gradlew signingReport)` after the first debug build. Register the debug SHA-1 with your Firebase Android app.
5. Enable Maps SDK for Android. Restrict the Android key to the package above and the SHA-1 for each allowed signing certificate. Restrict a dedicated Maps key to Maps SDK for Android. If Firebase and Maps share a key, retain the Firebase APIs when you add Maps or sign-in can fail. Add `MAPS_API_KEY=your-key` to `android/local.properties` without replacing the SDK paths.
6. Review [the demo rules](firestore.rules). The deploy command below replaces your project's Firestore rules. Run the [local checks](#local-checks) before deploying. Keep `STATUS_API_KEY` in Secret Manager and a private Postman environment. Never include it in the app.

```sh
npx -y firebase-tools@latest deploy --only firestore:rules --project YOUR_PROJECT_ID
npx -y firebase-tools@latest functions:secrets:set STATUS_API_KEY --project YOUR_PROJECT_ID
npx -y firebase-tools@latest deploy --only functions --project YOUR_PROJECT_ID
npx -y firebase-tools@latest functions:artifacts:setpolicy --location asia-south1 --days 1 --project YOUR_PROJECT_ID
```

Save the deployed `updateOrderStatus` URL. Rebuild the app, sign in and allow notifications.

## Walk through the demo

The route requires Maps. Steps 3 to 5 require your own deployed Functions and private Postman environment.

1. Check the merchant logo, try the failing login, then sign in. Review the order and finance totals and expand the status statistics.
2. In **My Orders**, open **Cancelled**, download the list and check the rows in `cancelled-orders.xlsx` in Downloads. Opening the workbook on Android requires a spreadsheet viewer. Go back and open **Confirmed**. Open `CF0003034`, read its remarks and add one. Choose **Track order** in the row menu to see the simulated route.
3. Find `CFC0060300` under **Cancelled**. Copy [the environment example](postman/environment.example) to `postman/parallax.postman_environment.json`. Set `STATUS_FUNCTION_URL` and `STATUS_API_KEY` locally. Import the copy into Postman and select **Parallax status API**. Keep the values private.
4. Send **Status API** / **Update order status**. The request sends the secret in `x-api-key` and posts `{"orderId":"CFC0060300","merchantId":"MC-0002","status":"Delivered"}` to the Function. Expect HTTP 200. Tap the notification to open the order. Refresh My Orders and check that the order moved to **Delivered** and the counts changed.
5. Send `Cancelled` to restore the example. Repeating the same status does not trigger another push. Local Functions emulators log the payload without sending it. A live push requires deployed Functions and a connected device or Android emulator.

## How the app works

State management uses Cubit from `flutter_bloc`, the bloc library's lighter API. Views render Cubit state. Repositories handle network requests and device storage, returning either data or a typed failure. A shared message function keeps errors consistent across screens. See the [architecture decisions](_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md) for details.

After mock login, the full build signs in to Firebase anonymously and subscribes to the merchant topic. The `updateOrderStatus` Function checks the key and status, then writes `orderStatus/{orderId}`. When a document is created or its status changes, `sendStatusPush` sends a notification to `merchant-<merchantId>`. Tapping it opens the same order detail sheet whether the app is open, in the background or starting up.

## Challenges

- **Login examples.** Both the successful login and the wrong password use the same Postman endpoint. The app sends `x-mock-match-request-body: true` so Postman matches the submitted credentials to the right example. Other credentials can return 404.
- **Status changes.** The mock replays saved examples and cannot remember a delivery update. The app applies live Firestore statuses by order ID before counting or filtering orders. If the read fails, the original mock data is still usable.
- **Material widgets.** Flutter 3.50.1 marks `package:flutter/material.dart` as deprecated. The app imports Material widgets from `package:material_ui/material_ui.dart` instead.
- **Storage costs.** Only three US regions qualify for the [Cloud Storage free tier for new buckets](https://firebase.google.com/docs/storage/locations). I chose `us-east1` for the bucket and kept Firestore in Mumbai. This release saves Excel files locally.
- **Shared Android key.** FlutterFire reused the Android key restricted to Maps, which blocked Firebase sign-in. I kept the package and certificate restrictions and allowed the required Firebase APIs alongside Maps SDK for Android.
- **Release builds.** The APK built locally, but Android lint failed on Java 17 in GitHub Actions. Switching the workflow to Java 21 matched the local build and fixed the failure.

## Coverage

### Covered

- Merchant splash, login, session restore, logout and error messages.
- Order, finance and status statistics from the Postman mock.
- Orders by status, live tile counts on refresh, local Excel downloads, order and invoice history tabs, and session remarks.
- A simulated route for `CF0003034`, the status API and Android push handling. A live Postman update delivered a notification that opened the updated order on Android.
- The bell shows the unread count. Open Notifications to clear it and review the latest 50 status updates on this device. Tap a row to open its order. Logout clears the list.
- Reviewer setup, implementation notes and automated tests.

### Not built in the time frame

- No Cloud Storage archive or Firestore export metadata. The workbook stays in Downloads.
- No Firestore remark persistence. Added remarks disappear on logout or restart.
- Real merchant authentication, live GPS, iOS push and password recovery fall outside the demo.

## Demo limits

Android can show a tray alert without running the background handler. Tapping the alert also saves the update for an active session. Dismissed alerts can be missing from the inbox.

The mock returns a static token. Firebase has no merchant isolation. Any signed-in client can read every status, and clients cannot write statuses. App Check is disabled. The `updateOrderStatus` endpoint trusts the caller's `merchantId`. Anyone with the key can change any order. A client that knows a merchant ID can subscribe to its notification topic. If logout happens offline, the device may keep receiving alerts until the app retries removal on a later session change. For production, verify order ownership on the server, issue custom tokens with a `merchantId` claim, enforce that claim in Firestore rules and restrict notification recipients.

## Local checks

Install actionlint and Gitleaks for the workflow and secret checks. Run these commands from the project root. Use Java 21 for the Firebase emulators. The rules test uses a local demo project.

```sh
actionlint
dart analyze --fatal-infos
flutter analyze --fatal-infos
flutter test
(cd functions && npm ci && npm test)
npx -y firebase-tools@latest emulators:exec --project demo-orders-rules --only auth,firestore 'node --test test/firestore.rules.test.mjs'
gitleaks git --log-opts="--branches --tags --remotes" --redact .
```

## Release builds

The APK attached to [v1.0.0](https://github.com/nimeshkavinda/parallax-mobile-app/releases/tag/v1.0.0) is built and signed by the [release workflow](.github/workflows/release.yml) when a version tag such as `v1.0.0` is pushed on `main`. Debug builds need no signing setup.

Illustrations and icons by [Icons8](https://icons8.com/).

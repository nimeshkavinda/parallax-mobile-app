# Merchant shipping insights

This Flutter app lets a merchant check delivery progress, look up an order and download orders by status. It uses fictional data. Use only the demo credentials below.

The [Android APK](https://github.com/nimeshkavinda/parallax-mobile-app/releases/latest/download/parallax.apk) will be available after the owner publishes the GitHub Release and makes the repository public.

## Run on Android

Use Flutter 3.50.1, JDK 17, Android SDK Platform 37 and an emulator with Google Play services. Run `flutter doctor` to check the toolchain. Start the emulator in Android Studio.

The [hosted Postman mock](https://7322be5d-cd87-4b11-b93d-757715fdff5d.mock.pstmn.io/orders) shows the demo orders. Use its origin without `/orders` as `MOCK_BASE_URL`, or follow step 1 to run an independent copy.

1. Import the [Postman collection](postman/parallax-mock.postman_collection.json). Choose **Mock collection** and leave **Make mock server private** unchecked. Copy the mock URL.
2. From the project root, run `flutter pub get` and `cp config/dev.example.json config/dev.json`.
3. Set `MOCK_BASE_URL` in `config/dev.json` to the mock URL. Keep `MERCHANT_BRAND_NAME` or replace it with a display name.
4. Run `flutter run --dart-define-from-file=config/dev.json`. Rebuild after changing the configuration.

The example alone lets you build a debug APK with `flutter build apk --debug --dart-define-from-file=config/dev.example.json`. Its placeholder URL cannot serve requests. With a working mock, you can sign in, browse orders and export Excel files. Without Firebase you get mock statuses and no pushes. Without a Maps key, tracking shows the order and a map unavailable message.

Sign in with `demo@example.com` and `demo1234`. Use the same email with `wrong-password` for a 401. The app sends `x-mock-match-request-body: true` so Postman selects the login example by JSON body. Other credentials can return 404. See the [mock guide](postman/README.md) to update a hosted collection in place.

## Configure Firebase and Maps

Use a dedicated Firebase project. Functions and Maps require billing. Select the Blaze plan for the deployed demo and set a USD 1 budget alert. An alert warns you of spending but does not stop charges. Check quotas and remove unused deployments after the demo.

1. Use Node.js 22 and the FlutterFire CLI. Make sure the Firebase CLI is on the path for FlutterFire. Run `npx -y firebase-tools@latest login`. Replace `YOUR_PROJECT_ID` below with your project ID.
2. Enable Anonymous sign-in in Firebase Authentication and the Firebase Cloud Messaging API. Create the default Firestore database in Standard edition in Mumbai (`asia-south1`).
3. Run `flutterfire configure --project YOUR_PROJECT_ID --platforms=android`. Decline reuse of existing project settings if prompted. Register `com.nimeshkavinda.parallax_mobile_app`. Check that `android/app/google-services.json` points to your project. The app uses native configuration. [The example Dart file](lib/firebase_options.example.dart) shows the generated options.
4. Run `(cd android && ./gradlew signingReport)` after the first debug build. Register the debug SHA-1 with your Firebase Android app. Repeat for the upload certificate before releasing.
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

1. Check the merchant logo, try the failing login, then sign in. Review the order and finance totals and expand the status statistics.
2. In **My Orders**, open **Cancelled**, download the list and check the rows in `cancelled-orders.xlsx` in Downloads. Opening the workbook on Android requires a spreadsheet viewer. Go back and open **Confirmed**. Open `CF0003034`, read its remarks and add one. Choose **Track order** in the row menu to see the simulated route.
3. Find `CFC0060300` under **Cancelled**. Copy [the environment example](postman/environment.example) to `postman/parallax.postman_environment.json`. Set `STATUS_FUNCTION_URL` and `STATUS_API_KEY` locally. Import the copy into Postman and select **Parallax status API**. Keep the values private.
4. Send **Status API** / **Update order status**. The request sends the secret in `x-api-key` and posts `{"orderId":"CFC0060300","merchantId":"MC-0002","status":"Delivered"}` to the Function. Expect HTTP 200. Tap the notification to open the order. Refresh My Orders and check that the order moved to **Delivered** and the counts changed.
5. Send `Cancelled` to restore the example. Repeating the same status does not trigger another push. Local Functions emulators log the payload without sending it. A live push requires deployed Functions and a connected device or Android emulator.

## How the app works

State management uses Cubit from `flutter_bloc`, the bloc library's lighter API. Views render Cubit state. Repositories call Dio, Firebase and device storage, then return a result. A shared failure mapper gives each screen consistent error text. Views never call Dio or Firebase directly, and repositories never throw: each returns either a value or a typed failure. The [architecture decisions](_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md) explain each choice.

Postman replays fixed examples. To keep changes visible across refreshes, the orders repository applies Firestore statuses by order ID before it counts or filters rows. The mock stays the source of every read, and Firestore only overlays the statuses changed through the status API. If the live read fails, merchants can still browse mock orders. Dashboard statistics use a separate fixed example, so totals can differ from My Orders.

A slow second page could undo a refresh. Status Statistics discards stale responses. Returning from an order list also refreshes the grid even when an older request is still running.

After mock login, the app signs in to Firebase anonymously and subscribes to the merchant topic. The `updateOrderStatus` Function checks the key and status, then writes `orderStatus/{orderId}`. On creation or a status change, `sendStatusPush` sends a Firebase Cloud Messaging notification to `merchant-<merchantId>`. Foreground, background and launch taps all open the same detail sheet.

## Coverage

### Covered

- Merchant splash, login, session restore, logout and error messages.
- Order, finance and status statistics from the Postman mock.
- Orders by status, live tile counts on refresh, local Excel downloads and session remarks.
- A simulated route for `CF0003034`, the status API and Android push handling. Live delivery still needs a deployed demo check.
- Reviewer setup, implementation notes and automated tests.

### Uncovered or partial

- Cut 1. No Cloud Storage archive or Firestore export metadata. The workbook stays in Downloads. Firestore would hold metadata rather than the file bytes.
- Cut 3. No in-app notification history. Android notifications still open orders.
- Cut 4. No Firestore remark persistence. Added remarks disappear on logout or restart.
- Real merchant authentication, live GPS, iOS push, password recovery and invoice and order history tabs fall outside the demo.
- Public repository access and release availability need owner verification.

## Demo limits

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

## Sign and release an APK

Use a fresh emulator for the signed APK. Android blocks an update over a debug build signed with another certificate. Removing that debug app first also works, but clears its local data.

Keep the upload keystore outside the checkout. Use alias `upload`. For a local release, set `UPLOAD_KEYSTORE_PATH` to its absolute path and supply `UPLOAD_STORE_PASSWORD` and `UPLOAD_KEY_PASSWORD` through the environment. Run `flutter build apk --release --dart-define-from-file=config/dev.json`. Missing signing inputs fail the build. The APK contains Android client keys, so verify the package and certificate restrictions before distribution.

Configure these GitHub Actions secrets privately. Base64 only encodes the files. Never commit the files, encoded values or passwords.

| Secret | Value |
| --- | --- |
| `GOOGLE_SERVICES_JSON_BASE64` | Base64 of `android/app/google-services.json` |
| `DEV_JSON_BASE64` | Base64 of `config/dev.json` |
| `MAPS_API_KEY` | Restricted Android key |
| `UPLOAD_KEYSTORE_BASE64` | Base64 of the upload keystore |
| `UPLOAD_STORE_PASSWORD` | Keystore password |
| `UPLOAD_KEY_PASSWORD` | Upload key password |

Restrict creation and modification of release tags to trusted maintainers. The [release workflow](.github/workflows/release.yml) accepts version tags such as `v1.0.0` on commits in `main`. It verifies the APK signature and compares the signer certificate with the upload certificate. A separate job publishes `parallax.apk` to GitHub Releases.

### Manual checks before submission

- [ ] Confirm the hosted mock matches the bundled collection, including both logins and the tracking route.
- [ ] Send a live status change and check delivery, tap handling and refreshed counts on Android.
- [ ] Have another reviewer follow this guide from a clean checkout with their own project.
- [ ] Scan all Git history and review personal data, generated configuration and key restrictions before changing visibility.
- [ ] With owner approval, protect `main`, make the repository public and open it signed out.
- [ ] With release approval, tag the reviewed commit on `main`. Download the signed APK, check the certificate and repeat the demo.

Illustrations and icons by [Icons8](https://icons8.com/).

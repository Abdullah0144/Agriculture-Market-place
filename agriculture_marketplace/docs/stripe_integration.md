Stripe Integration (local testing)

Overview
- This project contains a lightweight client-side scaffold for Stripe using `flutter_stripe`.
- To accept real payments you need a backend that creates a PaymentIntent and returns the `client_secret` to the client.

Quick steps
1. Add your publishable key in `lib/config.dart`:

Stripe Integration (local testing)

Overview
- This project contains a client-side wrapper for Stripe using `flutter_stripe`.
- To accept real payments you need a backend that creates a PaymentIntent and returns the `client_secret` to the client.

Quick steps
1) Runtime config
- You can provide your publishable key and backend URL from the in-app Payment Settings screen (`Settings → Payment Settings`). These values persist to SharedPreferences and are used at checkout.

2) Start the example server (or your own) to create PaymentIntents. Using the included example:

```powershell
cd server_example
npm install
# Windows PowerShell example (set secret and run)
$env:STRIPE_SECRET_KEY='sk_test_...'; node stripe_server_example.js
```

On macOS/Linux use `export STRIPE_SECRET_KEY=sk_test_...; node stripe_server_example.js`.

3) Create a PaymentIntent on your backend and include `metadata.order_id` so webhooks can map payments to orders.

Request (example):

```json
POST /create-payment-intent
{
  "amount": 12.50,
  "currency": "usd",
  "metadata": { "order_id": "123456789" }
}
```

Response:

```json
{ "clientSecret": "pi_..._secret_..." }
```

4) From the app, navigate to the payment screen using the client secret:

```dart
Navigator.pushNamed(context, '/payment', arguments: {
  'stripe': true,
  'clientSecret': '<client_secret_from_backend>',
  'name': 'Buyer Name',
  'address': '123 Main St',
});
```

Platform setup (minimal / copy-paste)

Android (quick checklist)
- Open `android/app/build.gradle` and ensure `minSdkVersion` is at least 21:

```gradle
android {
    defaultConfig {
        minSdkVersion 21
        // ...
    }
}
```
- Confirm `INTERNET` permission in `android/app/src/main/AndroidManifest.xml` (usually present):

```xml
<uses-permission android:name="android.permission.INTERNET" />
```
- If you plan to use Google Pay, follow `flutter_stripe` docs to add the Play services dependency and configure the JSON merchant config.

iOS (quick checklist)
- In `ios/Runner/Info.plist` add any descriptive usage strings you need. If using Apple Pay you must also:
  - Add a Merchant ID in your Apple Developer account and enable Apple Pay capability in the Xcode project.
  - Set `merchantIdentifier` where required by `flutter_stripe`.

Example (Info.plist snippet placeholder):

```xml
<!-- Add NSAppTransportSecurity or other keys as required by your app -->
```

Notes
- The `PaymentService` wrapper in the app will initialize `flutter_stripe` when a publishable key is provided at runtime. If initialization fails or the app runs on web, the code falls back to a short mock delay so flows remain testable.
- The example server includes a `/webhook` endpoint and a small `orders_store.json` used for local testing. Use the Stripe CLI to forward events to your local server:

```bash
stripe listen --forward-to localhost:4242/webhook
```

Security
- Never store your Stripe secret key in the client. Keep it on your server only.
- Enable webhook signature verification in production (`STRIPE_WEBHOOK_SECRET`) and secure your endpoints.

If you'd like, I can apply concrete file edits for Android (`build.gradle`) and iOS (`Info.plist`) as patches to this repo so you have everything staged. Reply `Do Android+iOS` and I will create those edits and a short checklist of manual steps in Xcode/Android Studio.

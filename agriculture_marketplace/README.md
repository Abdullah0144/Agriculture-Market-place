# agriculture_marketplace

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:


For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Development
 - Flutter SDK >= 3.x
 - Run `flutter pub get` to fetch dependencies

### Stripe native setup (Android / iOS)

To fully test `flutter_stripe` PaymentSheet on devices, perform these manual steps:

- Android:
	1. Ensure `minSdkVersion` is at least 21 in `android/app/build.gradle`.
	2. Add your `Google Pay` configuration and JSON if you plan to enable Google Pay.
	3. In `AndroidManifest.xml` you may need to add stripe-related meta-data or file resources.

- iOS:
	1. In Xcode, enable `Apple Pay` capability if you plan to use Apple Pay and add the required merchant IDs.
	2. Ensure your `Info.plist` contains any required usage descriptions and entitlements.

The repository includes a client-side scaffold and example server; keep your test keys only on the server. See `docs/stripe_integration.md` for full details.

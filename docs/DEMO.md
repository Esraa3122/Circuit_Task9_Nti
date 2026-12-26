# Circuit demo guide

[Back to the project](../README.md)

## Simulated checkout

Both Route and the local demo use a Flutter simulation. Never enter real payment, contact or address details. No gateway credentials are required. There is no Paymob connection, bank request, SMS, charge or delivery.

1. Sign in, add a product and open Bag → Checkout. Enter a fictional delivery address such as 12 Demo Street.
2. **Cash on delivery** is selected by default. Choose Place order. The amount remains due on delivery.
3. **Credit or debit card** shows a live card preview. Use Fill demo card, then Pay. To test a decline, use Fill demo card and replace the number with 4000 0000 0000 0002. The accepted sample uses 4242 4242 4242 4242, a sample name, a valid future MM/YY and code 123. On rejection, use Fill demo card to retry.
4. **Mobile wallet** accepts only 01000000000 (success) and 01000000001 (decline). Select Pay and confirm or cancel the test transaction.
5. Check My orders for payment method and status. A cancelled or declined payment leaves the bag unchanged. A confirmed order clears the account bag. Earlier 1.6 receipts are interpreted as simulated card payments. Only the order reference, line items, date and payment method are saved with receipts. Payment form fields and the address are discarded.

## Profile and presentation

Use a test account. After signing in, open the avatar in the top bar, choose Edit profile and pick a portrait or your initial. Display name, city and mobile are optional. Save changes to update this profile. Your email and sign-in credentials remain unchanged. The profile shows your account, favorite count, bag quantity and locally saved order count.

The four portraits and all four Lottie empty-state animations ship with the app. Shimmer marks loading products and remote photos. SpinKit marks pending actions. The featured carousel supports swiping and tapping indicators. Opening a featured product leads to its own details. Flutter ScreenUtil adjusts spacing with limits for small and large displays. CachedNetworkImage handles remote pictures with a placeholder and an error fallback. Native builds use reduced decode sizes. Browser caching depends on Flutter's in-memory image cache, the browser and response headers. A cold load still requires the image host. Some bundled artwork is preloaded during splash.

Edited profile fields and receipts are held in SharedPreferences for the signed-in account on this device. Use the same browser profile and address to see them again. Clearing site data or using a temporary Flutter debug profile can discard them. Registration now fills the profile and edit field automatically on this device. Older accounts without a saved number or API value require one manual entry. There is no profile sync. The local demo and Route use separate accounts.

### Device Preview

After flutter pub get, use one command from the Flutter project root. Preview is opt-in for debug builds. The local preview uses Python 3.9 or newer.

```powershell
python tool/demo.py --flutter --preview
```

For Route mode use `flutter run -d chrome --dart-define=DEVICE_PREVIEW=true`. Stop any previous Flutter process first. Normal runs and release builds do not show the preview tools.

## Local demo for networks that cannot reach Route

Extract the full archive. For local Chrome debugging on Windows with Flutter and Python 3.9+, open Run-Local-Chrome.bat from the project root. The equivalent command is `python tool/demo.py --flutter`. The launcher starts the loopback API at 127.0.0.1:8766 and Flutter on 127.0.0.1:8374. Keep it open. Quit Flutter with q. Stop older copies before launching. Flutter may require internet to fetch missing SDK files and packages on first run. For offline use, extract the prebuilt Circuit-Web-Local-1.6.3 archive and run Start-Web.bat with Python 3.9+. No pip packages are required.

Look for “Local demo” in the header. Create a new fictional account with its own test password, an example.com email and an Egyptian-format mobile such as 01000000000. Use the heart while signed out to test the sign-in requirement and automatic resumption. Open Bag, change the quantity, select Checkout, enter a fictional address and try the three methods listed above.

This mode uses nine local products with illustrative EGP prices. It provides separate registration, sign-in, favorites and cart endpoints. The local API never contacts Route and does not import, sync or create a Route account. Server-side data is in ~/.circuit-demo/shop.sqlite3 under the current OS user. The local API validates the phone without storing it in SQLite. The database holds the test email, display name, salted password verifier, bag and saved product IDs. Tokens expire after 12 hours or restarting the server. Sign in again when reopening. Receipts are in browser storage and may differ by origin and Chrome profile. This is a development demo, not a public server. Use only fictional details.

To rebuild the local web demo from source, run the following from the project root.

```sh
flutter pub get
flutter build web --no-web-resources-cdn --dart-define=CIRCUIT_LOCAL=true
python tool/demo.py
```

Run `python tool/test_demo.py` to test local API persistence, account isolation and all nine products with a temporary database.

## Online Route mode · Chrome sign-up and sign-in

Stop the previous Flutter process with q before starting this version. Extract the entire project, including web_dev_config.yaml next to pubspec.yaml. Use Flutter 3.41.9. A hot reload cannot apply the development server configuration. Run `flutter pub get` followed by `flutter run -d chrome` in the new folder. Check for "Loaded configuration from web_dev_config.yaml" in the terminal.

Debug Chrome sends the supported API requests and Route cover images through the Flutter dev server on loopback. If the public catalog read fails or returns HTML, the app tries the same Route catalog directly. If successful, later requests use Route directly. Auth and cart writes are never replayed for transport selection. Native apps and ordinary release builds use the Route HTTPS URL. The optional `flutter run -d chrome --dart-define=CIRCUIT_DIRECT=true` selects the direct HTTPS connection in debug mode too. Keep TLS verification enabled. Online mode requires internet access and uses a public training service. Use a separate test password and fictional details only.

If you submitted the form before but did not receive a response, try Sign in first. After an uncertain registration, Check with sign-in uses the entered email and password for one login attempt without creating a second account. A session is opened only after receiving a token. If the error persists, share just its code. TIMEOUT means slow or missing response. WEB means the browser could not read a response. HTTP 403 means access denied. An HTTP 404 from the dev server may indicate missing config or a proxy failure. Look for proxyMiddleware errors in the terminal. The bundled preview can also report DNS, TLS, UPSTREAM or LOCAL issues.

## Classic storefront

The launcher uses the adaptive Circuit icon. The featured grid uses the original illustrative art for four matching Route IDs (camera, laptop, headphones and TV) when present. Open a tile or search for the full product name to see the provider’s photo while online. The catalog, prices in EGP and purchase flow remain connected to the same Route products. My orders appears after sign-in.

## Run online on Windows

Extract the whole archive into a fresh folder. Open the directory containing pubspec.yaml in VS Code or Android Studio. Use Flutter 3.41.9 (Dart 3.11.5) to reproduce the tested environment.

```powershell
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

For Android, install Android SDK Platform 36, NDK (Side by side) 28.2.13676358 and the Android SDK tools in Android Studio. Use JDK 17, start the emulator or connect your phone, and choose its ID from the list.

```powershell
flutter devices
flutter run -d DEVICE_ID
flutter build apk --debug
```

Replace DEVICE_ID with your device ID. The APK output is build/app/outputs/flutter-apk/app-debug.apk. The first Android build downloads dependencies and needs internet access. Gradle 8.13, Android Gradle Plugin 8.11.1, Kotlin plugin 2.2.20, Java/Kotlin target 17. The wrapper scripts, JAR and distribution checksum are included. Use a fresh folder instead of copying an old android/local.properties, .gradle or build directory. The example app ID and debug signing are for development only.

## Try the purchase cycle in Route mode

1. Skip the welcome tour or complete it. Guests can browse, filter and search. Saving a favorite, adding to the bag or opening either list opens the account screen. Finish signing in to resume an action or go back to cancel. Use fictional data and a unique test password on this public training service. Registration requires a name, Egyptian mobile format, email, password (8+ characters) and confirmation. Egyptian Arabic digits and +20 mobile numbers are normalized. Registration signs you in when the server issues a token. If you already registered, use Sign in. If a network response was lost, try signing in before registering a second time.
2. Search, filter or sort. Try two items with identical names. Product IDs keep them separate. Save a favorite, open Favorites, add to Bag, increase or decrease quantity, delete an item, or clear the whole bag with confirmation.
3. Choose Checkout, enter a sample delivery address, and try a demo wallet, test card or cash on delivery. The receipt has a unique reference, line items and EGP total. See My orders in the top bar.
4. Disconnect before launching to try the sample catalog. Reconnect and retry. Account actions require internet. If a cart write fails, open Bag and refresh before repeating the change. A lost network response may hide a successful server write.

## Route data and limitations

- [Route Academy API](https://ecommerce.routemisr.com/) supplies both catalog and account shopping. GET /api/v1/products with page and limit, POST /api/v1/auth/signup and /signin, GET/POST/DELETE /api/v2/cart, PUT/DELETE /api/v2/cart/:productId. The signed-in bag belongs to the API account and may appear on other devices through that service. No custom synchronization layer.
- Signed-in favorites load from GET /api/v1/wishlist at login and on manual refresh. POST /api/v1/wishlist saves a product and DELETE /api/v1/wishlist/:productId removes it. The app uses the account token in the token header and waits for server confirmation. There is no background sync. If the connection fails, open Favorites and retry to check the current server state.
- Guests cannot place orders. Prior local guest data is ignored and is never uploaded. Sign out to return to browsing. Receipts are stored only on the device and shown to the corresponding signed-in account. The token is held in memory. Reopening the app requires another login.
- The Route offline sample has eight products. Its images are bundled. This browsing fallback does not create local accounts or process orders. A broken image icon indicates an unavailable picture. Availability and prices may change at the API. The catalog uses the regular price; the signed-in bag uses server line prices. Delivery is free in the simulation.
- Payment is simulated on the device. Test fields remain in memory during checkout, no payment gateway is called and no order or address is sent for fulfillment. Checkout rechecks account cart totals and items, clears that test cart using DELETE and stores a local receipt. Server deletion and local storage are separate operations. A storage failure after deletion can leave the bag empty without a saved receipt. Use test accounts only.
- The app uses English UI. Source folders separate the API client, shop state, models, device storage, theme, account, shopping and checkout screens. The branch's onboarding, animated transitions and glass panels were retained and updated.

## Verification and optional Route web preview

Flutter analysis, 50 Flutter tests and two Python tests passed. Coverage includes form validation, account isolation, approval and rejection, wallet cancellation, retries, receipt data and earlier receipt compatibility. Live Route registration and native Android, iOS and desktop builds were not verified for this release.

```sh
flutter build web --no-web-resources-cdn --dart-define=CIRCUIT_PREVIEW=true
python tool/start.py
```

These commands reproduce the separate, optional Python 3.9+ preview. It serves the web build on http://127.0.0.1:8765/ and relays only the supported Route endpoints and JPEG cover paths. The preview runs locally and does not log passwords or store tokens. Stop it with Ctrl+C. Do not deploy this development server to a public host. For a normal web release omit the preview define. Roboto is bundled under assets/fonts with its license.

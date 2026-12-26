<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/circuit_launcher.png" width="86" alt="Circuit app icon">
</p>
<h1 align="center">Circuit</h1>
<p align="center"><strong>A Flutter storefront for browsing, saving and checking out.</strong></p>
<p align="center">
  <a href="https://github.com/Esraa3122/e_commerce_elect_Task9_Nti/actions/workflows/flutter.yml"><img alt="Flutter build and tests" src="https://github.com/Esraa3122/e_commerce_elect_Task9_Nti/actions/workflows/flutter.yml/badge.svg?branch=fix%2Fshopper-session-and-cart"></a>
  <a href="https://github.com/Esraa3122/e_commerce_elect_Task9_Nti/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Esraa3122/e_commerce_elect_Task9_Nti?label=release&color=9665cc"></a>
</p>
<p align="center">
  <a href="https://github.com/Esraa3122/e_commerce_elect_Task9_Nti/releases/latest"><strong>Download the Android APK and web demo</strong></a> · <a href="https://github.com/Esraa3122/e_commerce_elect_Task9_Nti/releases">All releases</a>
</p>
<p align="center">Flutter &nbsp; · &nbsp; Dart &nbsp; · &nbsp; Cubit &nbsp; · &nbsp; Dio &nbsp; · &nbsp; REST</p>
<p align="center"><a href="#quick-start">Quick start</a> &nbsp; · &nbsp; <a href="#architecture">Architecture</a> &nbsp; · &nbsp; <a href="#testing">Testing</a></p>

Circuit lets a guest explore a catalog, then sign in at the point of saving an item or adding it to a bag. After authentication, the original action resumes. A local demo makes the full shopping flow available even when the public training API is unreachable.

## App tour

<table>
  <tr><th>Onboarding</th><th>Storefront</th><th>Product details</th></tr>
  <tr>
    <td><img src="docs/screenshots/welcome.png" width="250" alt="Circuit welcome carousel"></td>
    <td><img src="docs/screenshots/shop.png" width="250" alt="Search, category chips and product grid"></td>
    <td><img src="docs/screenshots/details.png" width="250" alt="Smartphone details with a rating and price in EGP"></td>
  </tr>
  <tr><th>Favorites</th><th>Shopping bag</th><th>Profile</th></tr>
  <tr>
    <td><img src="docs/screenshots/favorites.png" width="250" alt="Saved products with quick bag actions"></td>
    <td><img src="docs/screenshots/bag.png" width="250" alt="Bag with quantity controls and a running total"></td>
    <td><img src="docs/screenshots/profile.png" width="250" alt="Demo shopper profile with a selected avatar and mobile number"></td>
  </tr>
</table>

<details>
<summary><strong>Registration and profile editing</strong></summary>

<p align="center">
  <img src="docs/screenshots/signup.png" width="265" alt="New account form">
  <img src="docs/screenshots/edit-profile.png" width="265" alt="Editable profile with the registration number already filled in">
</p>

Circuit accepts Egyptian phone numbers in local or international format and normalizes Arabic digits. Once a session is confirmed, the profile uses the number supplied at registration, even when the server omits it. The same value appears in the edit field. An edited number takes priority over later server responses, and clearing it intentionally keeps it empty.

</details>

*Captured in the local Flutter web demo at 390 × 844 with a fictional account. Public catalog content can vary.*

## Downloads and releases

Open the [latest release](https://github.com/Esraa3122/e_commerce_elect_Task9_Nti/releases/latest) and expand **Assets**.

- **Android** — Install the `.apk` to try Circuit. The demo uses a temporary development signature. A new build may require uninstalling the previous one, which removes local data. Use fictional account details with the Route training API. Payments are simulated.
- **Web** — Extract the `-web.zip` file. Run `python start.py` with Python 3.9+ or double-click `Start-Web.bat` on Windows. The web demo uses its own local accounts.
- **Checksums** — Download both packages and `SHA256SUMS.txt` into the same directory and run `sha256sum -c SHA256SUMS.txt`.

The [Flutter workflow](.github/workflows/flutter.yml) analyzes and tests pull requests. Pushes to `fix/shopper-session-and-cart` also build both packages. To publish a new release, increase the version before `+` in `pubspec.yaml`. The workflow skips versions that already have a release.

## Quick start

Use Flutter 3.41.9 and Python 3.9+ for the local web demo. Run these commands from the folder containing `pubspec.yaml`.

```sh
flutter pub get
python tool/demo.py --flutter
```

The launcher starts a loopback API on port 8766 and Chrome on port 8374. Windows users can also run `Run-Local-Chrome.bat`. To explore other screen sizes, run `python tool/demo.py --flutter --preview` instead.

1. Tap a heart while signed out. Create a test account with a fictional name, an unused example.com email, a dedicated test password and a sample mobile such as `01000000000`.
2. Open **Account → Edit profile**. Check the prefilled number, choose an avatar and save. Sign out and back in using the same browser profile and address.
3. Open **Favorites**, add a product to **Bag**, change its quantity and try **Checkout** with a fictional address. Open **My orders** to see the local receipt.

> **Demo payments only.** Use fictional contact details and the built-in test values. No money is transferred and no delivery is scheduled.

| Method | How to try it | Result |
| --- | --- | --- |
| Cash on delivery | Select **Place order** | The receipt shows the amount due on delivery. |
| Demo card | Select **Fill demo card** and pay | An approved payment clears the bag. Try the decline case in the [demo guide](docs/DEMO.md). |
| Mobile wallet | Select **Fill demo wallet** and confirm or cancel | Cancellation leaves the bag intact. |

### Online mode

Run `flutter run -d chrome` for the Route Academy training API. Android uses the same remote service with `flutter run -d DEVICE_ID`. The two modes have independent accounts.

| Data | Route mode | Local demo |
| --- | --- | --- |
| Products | Paginated REST requests with a sample fallback for browsing | Nine bundled products |
| Sign-in, wishlist and bag | Route API | Python API backed by SQLite on this computer |
| Profile and receipts | Per-account device storage | Per-account browser storage |
| Session | In memory | In memory |

A temporary browser profile or clearing site data can erase local edits and receipts. For an older account whose phone was never saved, enter it once in **Edit profile** if the API omits it. The local server validates the mobile at signup and leaves its storage to the client. No background profile sync runs.

## Architecture

Each feature under [lib/src/feature](lib/src/feature/) groups its screens and widgets with the data, models and state they use. Shared HTTP configuration, storage helpers, styling and reusable widgets live in [core](lib/src/core/).

Start with [HomeScreen](lib/src/feature/home/view/screen/home_screen.dart). Its [HomeBody](lib/src/feature/home/view/refactors/home_body.dart) connects the search controls and product grid to the catalog state. [CartScreen](lib/src/feature/cart/view/screen/cart_screen.dart) and [FavScreen](lib/src/feature/fav/view/screen/fav_screen.dart) reuse the same list layout while keeping checkout and bag actions in the cart feature.

| Component | Responsibility |
| --- | --- |
| [AuthCubit](lib/src/feature/auth/cubit/auth_cubit.dart) | Manages the sign-in and registration form, errors and the recovery step after an uncertain signup. Passwords stay out of emitted states. |
| [HomeCubit](lib/src/feature/home/cubit/home_cubit.dart) | Handles loading, retries, search, category filtering and price sorting. Late responses cannot replace newer results. |
| [ShopCubit](lib/src/feature/store/cubit/shop_cubit.dart) and [ShopState](lib/src/feature/store/cubit/shop_state.dart) | Keep the active session, bag count, wishlist, profile and order history consistent as screens change. |
| [RouteApi](lib/src/feature/store/data/route_api.dart) | Shares a Dio client across [authentication](lib/src/feature/auth/data/data_auth.dart), [favorites](lib/src/feature/fav/data/data_fav.dart) and [cart](lib/src/feature/cart/data/data_cart.dart) requests. |
| [DataProfile](lib/src/feature/profile/data/data_profile.dart) and [CatalogSelections](lib/src/core/helper/catalog_selections.dart) | Resolve the registration phone and keep profile preferences and receipts separate for each account and mode. |

**Checkout consistency.** Before clearing the account bag, Circuit reads it again and compares item IDs, prices and quantities with the reviewed order. If they differ, the shopper sees the updated bag and can review it again. Receipts omit the address and payment form fields.

**Presentation.** Shimmer and SpinKit indicate loading. Lottie illustrates empty states. CachedNetworkImage handles remote images and fallbacks. Carousel Slider, ScreenUtil and an opt-in Device Preview support the storefront across screen sizes.

## Testing

```sh
flutter analyze
flutter test
python tool/test_demo.py
```

The 1.6.3 test suite includes 50 Flutter tests and two local API tests. Coverage includes session recovery, account isolation, profile persistence, catalog request ordering, quantity changes, declined payments and receipts.

- [Mobile persistence tests](test/profile_mobile_test.dart)
- [Catalog state tests](test/home_cubit_test.dart)
- [Shopping flow tests](test/shopping_actions_test.dart)
- [Setup, Android prerequisites and troubleshooting](docs/DEMO.md)

# SouLocal — Grocery & Essential Shopping App (Flutter)

A complete Flutter UI implementation of the SouLocal system-test spec, using **local mock
data only** — no backend, no Firebase project, nothing to configure. Everything (stores,
products, cart, coupons, checkout, order tracking, and push-style notifications) runs
entirely on-device with in-memory state (Provider).

## What's included
- **Home / Store Listing** — 5 stores (Pazhamudir, Pharmacy, Nama Covai Mutton Shop,
  Electrical & Gadgets, Milk Store) with name, category, open/closed status, min order
  amount, delivery time & fee.
- **Product Listing** — category-filter chips, product image/icon, name, description,
  price + discount price, stock count, +/- quantity stepper, Add to Cart.
- **Cart** — quantity edit, remove, coupon apply (`SOLOCAL50`, `WELCOME20`, `FLAT100`),
  delivery tip selector, full bill summary (subtotal, discount, delivery charge, tip, total).
- **Checkout** — delivery details form, Cash on Delivery / Online Payment selection,
  order confirmation screen with Order ID.
- **Order Tracking** — 6-stage progress (Placed → Confirmed → Preparing → Ready for
  Delivery → Out for Delivery → Delivered), auto-advances every ~6s for demo purposes.
- **Notifications** — an in-app notification center that simulates FCM push messages for
  every stage change (title + body), exactly matching the spec's example copy.

> **Note on FCM:** Real Firebase Cloud Messaging requires a live Firebase project,
> `google-services.json`, and a backend/Cloud Function to actually trigger pushes. Since
> this build is local-data-only with no backend, the notification center simulates the
> same behavior in-app so you can see and demo the full flow without any setup.

## How to build the APK (2 minutes)

You'll need Flutter installed locally (this build could not be compiled in the sandbox
this project was generated in, since it has no access to the Flutter/Android SDK
download servers).

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Unzip this project, then from inside the folder run:
   ```bash
   flutter create .        # generates the android/ and ios/ platform folders
   flutter pub get         # installs provider, intl, cupertino_icons
   flutter build apk --release
   ```
3. Your APK will be at:
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```
4. Install it on a phone with:
   ```bash
   flutter install
   ```
   or copy the APK to the device and tap to install (enable "install from unknown
   sources" first).

To just preview the UI instantly without building an APK, run:
```bash
flutter run
```
on a connected device/emulator, or `flutter run -d chrome` to preview in a browser.

## Project structure
```
lib/
  main.dart                     # app entry, providers
  theme/app_theme.dart          # brand colors, Material 3 theme
  models/                       # Store, Product, CartItem, Order
  data/mock_data.dart           # all local mock stores/products/coupons
  providers/                    # CartProvider, OrderProvider (state mgmt)
  screens/                      # Home, ProductListing, Cart, Checkout,
                                 # OrderConfirmation, OrderTracking, Orders, Notifications
  widgets/                      # StoreCard, ProductCard
```

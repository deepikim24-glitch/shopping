# shop_app_api (Flutter + BLoC + DummyJSON)

Products come from https://dummyjson.com/products (limit=100 so search has more to work with).

## Run
1. `flutter create .`   (inside this folder, generates android/ios/web folders)
2. `flutter pub get`
3. `flutter run`

Android release builds need the internet permission in
`android/app/src/main/AndroidManifest.xml`:
`<uses-permission android:name="android.permission.INTERNET"/>`
(debug builds already have it). On macOS add the
`com.apple.security.network.client` entitlement.

## Features
- Product grid/list toggle, search by name, loading / error / empty states, pull-to-refresh
- Product details with image gallery, description, price, rating, add to cart
- Cart: repeated adds merge into one row, +/- quantity (never below 1), remove, live total items and total price

## Structure
- `blocs/product`  load, refresh, search
- `blocs/cart`     add, decrement (min 1), remove, clear, totals
- `data/`          API repository (http)
- `models/`, `screens/`, `widgets/`

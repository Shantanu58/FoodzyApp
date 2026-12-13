# Foodzy (Flutter)

Food delivery app with an animated splash (cartoon rider), green hero headers, docked bottom navigation and fully working flows on **demo data**. The backend comes later.

## Run

```bash
cd foodzy_flutter
flutter create --org com.foodzy --project-name foodzy .   # generates android/ ios/ (keeps lib/ and pubspec.yaml)
flutter pub get
flutter run
```

Requires Flutter 3.16+ (Dart 3). Only dependency: `provider`.

## What works (all on demo data)

Splash (painted rider, ~5 s, tap to skip) → onboarding → login (validated phone) → OTP (demo code `482196`) → location → Home (filters, sort sheet, quick chips, categories) · Search (restaurants + dishes, recents) · Dining (search + table booking) · Profile.
Restaurant page (veg toggle, category tabs, menu search, customise sheet, favourites, replace-cart prompt) → Cart (qty, edit, note, tip, coupons, bill) → Payment (UPI / card / bank / wallet / COD validation) → Processing → Success (confetti) → live Tracking (auto-advances every 7 s) → Rating.
Orders (+ bookings, reorder, invoice copy), Favourites, Addresses (add / edit / delete / select), Notifications, Help + chat bot, Settings (dark mode, language, delete account), Edit profile.

Demo coupons: `FOODZY50`, `FREEDEL`, `TASTY75`.

## Structure

```
lib/
  main.dart                 app + providers
  theme.dart                green palette, light/dark theme
  data/
    models.dart             Rest, Dish, Order, Bill, ...
    demo_data.dart          all demo content
    logic.dart              pricing, coupon, filter helpers
    repository.dart         FoodRepository (interface) + DemoRepository
  state/app_state.dart      single ChangeNotifier: cart, orders, favourites, ...
  widgets/                  common.dart (header, buttons, cards), cards.dart (restaurant/dish)
  screens/                  splash, auth, shell (tabs), restaurant, checkout, account
```

## Adding the backend later

1. Make `FoodRepository` methods return `Future`s and add `ApiRepository` (e.g. with `dio`/`http`) next to `DemoRepository`.
2. Swap it in `main.dart` (`AppState(ApiRepository())`).
3. Replace the in-memory actions in `AppState` with API calls: `login/verifyOtp`, `placeOrder`, `applyCoupon`, `rateOrder`, `addresses CRUD`, `bookings`, `chat`, and poll or stream order status instead of the demo timer in `_advanceOrders`.
4. Suggested endpoints: `POST /auth/otp`, `POST /auth/verify`, `GET /restaurants`, `GET /restaurants/:id/menu`, `GET/POST /cart`, `POST /orders`, `GET /orders/:id` (status), `GET/POST/PUT/DELETE /addresses`, `POST /coupons/validate`, `POST /bookings`.

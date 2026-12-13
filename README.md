# Foodzy

A Flutter food delivery app with an animated splash screen, a fresh green theme and complete ordering flows, running on demo data. Backend integration is planned for a later phase.

## Features

- **Onboarding and authentication:** animated splash (cartoon rider), onboarding, phone login with validation, OTP verification and location selection
- **Discovery:** home feed with filters, sorting and categories, plus search across restaurants and dishes with recent searches
- **Dining:** restaurant search and table booking
- **Restaurant page:** veg-only toggle, category tabs, menu search, dish customisation and favourites
- **Cart and checkout:** quantity editing, notes, tips, coupons and bill breakdown
- **Payments:** UPI, card, net banking, wallet and cash on delivery, with input validation
- **Order experience:** success screen, live order tracking and order rating
- **Account:** order history with reorder, favourites, saved addresses, notifications, help with chat bot, settings (dark mode, language) and profile editing

## Tech Stack

| Area | Technology |
| --- | --- |
| Framework | Flutter 3.16+ (Dart 3) |
| State management | Provider |
| Data | In-memory demo data |

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16 or later
- Android Studio or Xcode, with an emulator or a physical device

Verify your setup:

```bash
flutter doctor
```

### Installation and Run

```bash
# 1. Go to the project folder
cd foodzy_flutter

# 2. Generate the platform folders (android/, ios/); lib/ and pubspec.yaml are kept
flutter create --org com.foodzy --project-name foodzy .

# 3. Install dependencies
flutter pub get

# 4. Run the app
flutter run
```

### Demo Credentials

| Item | Value |
| --- | --- |
| OTP | `482196` |
| Coupons | `FOODZY50`, `FREEDEL`, `TASTY75` |

## Project Structure

```
lib/
├── main.dart                 # App entry point and providers
├── theme.dart                # Green palette, light and dark themes
├── data/
│   ├── models.dart           # Restaurant, Dish, Order, Bill, ...
│   ├── demo_data.dart        # Demo content
│   ├── logic.dart            # Pricing, coupon and filter helpers
│   └── repository.dart       # FoodRepository interface + DemoRepository
├── state/
│   └── app_state.dart        # Cart, orders, favourites and app state
├── widgets/
│   ├── common.dart           # Headers, buttons, shared components
│   └── cards.dart            # Restaurant and dish cards
└── screens/                  # Splash, auth, tabs, restaurant, checkout, account
```

## Backend Integration Roadmap

1. Convert `FoodRepository` methods to return `Future`s and add an `ApiRepository` (using `dio` or `http`) alongside `DemoRepository`.
2. Swap the repository in `main.dart`: `AppState(ApiRepository())`.
3. Replace in-memory actions in `AppState` with API calls for login and OTP, orders, coupons, ratings, addresses, bookings and chat.
4. Replace the demo order-status timer with polling or streaming.

### Suggested Endpoints

| Method | Endpoint | Purpose |
| --- | --- | --- |
| POST | `/auth/otp` | Send OTP |
| POST | `/auth/verify` | Verify OTP |
| GET | `/restaurants` | List restaurants |
| GET | `/restaurants/:id/menu` | Restaurant menu |
| GET / POST | `/cart` | Read and update cart |
| POST | `/orders` | Place an order |
| GET | `/orders/:id` | Order status |
| GET / POST / PUT / DELETE | `/addresses` | Manage addresses |
| POST | `/coupons/validate` | Validate a coupon |
| POST | `/bookings` | Book a table |
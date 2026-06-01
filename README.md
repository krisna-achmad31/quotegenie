# QuoteGenie

> Smart Quote Requests. Better Connections. Faster Deals.

QuoteGenie is a **Request For Quote (RFQ)** marketplace — customers send requests, and dealerships/salesmen reply with quotes. It is a multi-role app (Customer, Dealership Owner, Salesman, Admin) built within a **single Flutter project**.

---

## 🏗️ Architecture

### Stack

| Layer | Tech |
|---|---|
| Framework | Flutter (>=3.22) |
| State Management | **BLoC** (`flutter_bloc`) |
| Architecture | **Clean Architecture + MVVM** |
| Routing | `go_router` (declarative, multi-role aware) |
| DI | `get_it` (manual registration) |
| Error Handling | `dartz` (`Either<Failure, T>`) |
| Local Storage | `flutter_secure_storage` |
| Network (Ready to use) | `dio` |

### Layer Breakdown

```
Presentation (UI + BLoC + ViewModel)
        ↓ events / states
Domain (Entities + UseCases + Repository abstract)
        ↑ Either<Failure, T>
Data (Models + DataSources + Repository impl)
        ↑ Exception / Result
External (Mock for now, BE later)
```

**Golden Rules:**
- Domain **DOES NOT** import external packages (except `dartz` & `equatable`).
- Data layer throws `Exception`, repository catches and converts them to `Failure`.
- Presentation **DOES NOT** know about Exceptions — only typed `Failure`.
- Thin BLoC: delegates to UseCase, focuses on state transformation.

### Folder Structure

```
lib/
├── core/                          # Shared across features
│   ├── constants/                 # App-wide constants
│   ├── error/                     # Failure, Exception
│   ├── theme/                     # Colors, typography, dimens
│   ├── usecase/                   # Base UseCase
│   ├── utils/                     # Validators, geolocation
│   ├── routing/                   # GoRouter config
│   └── di/                        # Service locator
│
├── features/
│   ├── auth/                      ✅ DONE (Phase 1.1)
│   │   ├── data/{datasources,models,repositories}
│   │   ├── domain/{entities,repositories,usecases}
│   │   └── presentation/{bloc,viewmodels,pages,widgets}
│   ├── customer/                  ✅ Dashboard + Request Quote
│   ├── dealership/                🚧 Placeholder dashboard
│   ├── salesman/                  ✅ Dashboard + Quote Flow + Chat
│   ├── admin/                     🚧 Placeholder dashboard
│   └── shared/                    # chat, notification, quote (cross-role)
│
└── main.dart
```

---

## 🎯 Project Progress

### ✅ Auth Feature (Complete)
Implements all flows from `Customer Login & Signup Flow`:
- [x] Welcome / Get Started
- [x] Login method selector (Phone / Google / Apple / Email)
- [x] Phone input with **country auto-detect + LOCKED**
- [x] OTP verification with timer countdown & resend
- [x] Google Sign In → routing to phone verify
- [x] Apple Sign In → routing to phone verify
- [x] Email login → routing to phone verify
- [x] Complete signup form (full name, email optional, address optional)
- [x] Address autocomplete placeholder (ready for Google Places API)
- [x] Signup success page
- [x] Multi-role routing redirect via GoRouter
- [x] Token + user persisted in secure storage
- [x] Auto-login on app launch

### ✅ Request Quote Feature (Complete)
- [x] 11-step wizard for customers to request vehicle quotes.
- [x] Category, Vehicle Type, Usage, Make/Model selection.
- [x] Location selection (States/Cities in India).
- [x] Privacy settings for contact sharing.

### ✅ Salesman Flow (Complete)
- [x] Dashboard with New, Active, Sent, and Closed requests.
- [x] "Assign to Me" functionality.
- [x] Prepare Quote form with live price calculation.
- [x] Review and Send Quote flow.
- [x] Real-time Quote Status Tracking timeline.
- [x] In-app Chat with mock auto-replies.
- [x] Customer acceptance and deal closure simulation.

### 🚧 Next
- [ ] Dealership Dashboard + Salesman Management
- [ ] Real Backend Integration
- [ ] Real-time Push Notifications
- [ ] Admin Panel

---

## 🧪 Demo Credentials (Mock)

Since the backend is not yet available, all API data uses `AuthMockDataSource`. Dummy rules:

| Scenario | Input |
|---|---|
| **Valid OTP** | `123456` (any other OTP → invalid) |
| **Existing user** (Go to dashboard) | Phone `9999999999` + OTP `123456` |
| **New user** (Go to signup form) | Any other phone + OTP `123456` |
| **Send OTP failure** | Phone `0000000000` |
| **Login Google/Apple** | Always redirects → phone verify |

---

## 🚀 Setup

```bash
flutter pub get
flutter run
```

### Build runner (if using freezed/json_serializable later)

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 🔄 Swap Mock → Real Backend

Due to the repository pattern, swapping to a real backend requires only **1 line** change in `core/di/injection_container.dart`:

```dart
// Phase 1 (current):
sl.registerLazySingleton<AuthRemoteDataSource>(
  () => AuthMockDataSource(geolocationService: sl()),
);

// Phase 2 (when BE is ready):
sl.registerLazySingleton<AuthRemoteDataSource>(
  () => AuthRemoteDataSourceImpl(dio: sl()),
);
```

No changes are needed in BLoCs, UseCases, or the UI.

---

## 🧠 Design Decisions

**1. Why split into multiple BLoCs?**
Each BLoC has a different lifecycle. `AuthBloc` is root-level (singleton), `OtpBloc` has a timer that must be disposed when leaving the page, and `PhoneInputBloc` needs to re-detect the country upon entry. Splitting BLoCs by *bounded context* prevents god-objects and simplifies testing.

**2. Why use a sealed class for `AuthResult`?**
OTP verification/sign-in results have 3 possible branches (PhoneNotVerified / NewUser / ExistingUser). Pattern matching with sealed classes is safer than boolean flags — Dart 3 will complain if any case is missed.

**3. Why `geolocator` instead of a standalone `country_code_picker`?**
The client requested **country code auto-detection from location** and for it to be **locked**. `country_code_picker` is just a UI picker. Geolocator + bounding box check → ISO 3166-1 alpha-2 → mapping to dial code. Phase 2 can upgrade to a reverse geocoding API.

**4. Why MVVM within Clean Architecture?**
The ViewModel here acts as a *presentation logic helper* on the widget side (formatting, computed properties), not as a replacement for BLoC. BLoC still handles the state, while the ViewModel exists in the widget for display logic. This pattern is familiar to Kotlin/Swift developers.

---

## 📝 License

Internal — QuoteGenie contest project.

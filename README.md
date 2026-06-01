# QuoteGenie

> Smart Quote Requests. Better Connections. Faster Deals.

QuoteGenie adalah marketplace **Request For Quote (RFQ)** — customer kirim request, dealership/salesman balas dengan quote. Multi-role app (Customer, Dealership Owner, Salesman, Admin) dalam **single Flutter project**.

---

## 🏗️ Arsitektur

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
| Network (siap pakai) | `dio` |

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

**Aturan emas:**
- Domain **TIDAK** import package eksternal (selain `dartz` & `equatable`)
- Data layer throw `Exception`, repository catch dan convert ke `Failure`
- Presentation **TIDAK** kenal Exception — hanya `Failure` typed
- BLoC tipis: delegasi ke UseCase, fokus ke state transformation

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
│   ├── customer/                  🚧 Placeholder dashboard
│   ├── dealership/                🚧 Placeholder dashboard
│   ├── salesman/                  🚧 Placeholder dashboard
│   ├── admin/                     🚧 Placeholder dashboard
│   └── shared/                    # chat, notification, quote (cross-role)
│
└── main.dart
```

---

## 🎯 Phase 1 Progress

### ✅ Auth Feature (Complete)

Implements semua flow dari `Customer Login & Signup Flow`:

- [x] Welcome / Get Started
- [x] Login method selector (Phone / Google / Apple / Email)
- [x] Phone input dengan **country auto-detect + LOCKED**
- [x] OTP verification dengan timer countdown & resend
- [x] Google Sign In → routing ke phone verify
- [x] Apple Sign In → routing ke phone verify
- [x] Email login → routing ke phone verify
- [x] Complete signup form (full name, email opt, address opt)
- [x] Address autocomplete placeholder (siap diisi Google Places API)
- [x] Signup success page
- [x] Multi-role routing redirect via GoRouter
- [x] Token + user persisted di secure storage
- [x] Auto-login saat app launch

### 🚧 Next

- [ ] Customer Request Quote flow (11 step sesuai Image 2)
- [ ] Dealership Dashboard + Assign Salesman
- [ ] Salesman Prepare Quote
- [ ] Quote Status Tracking (NEW→IN PROGRESS→SENT→VIEWED→SHORTLISTED→ACCEPTED→CLOSED)
- [ ] In-app Chat
- [ ] Notifications
- [ ] Admin Panel

---

## 🧪 Demo Credentials (Mock)

Karena BE belum ada, semua data API pakai `AuthMockDataSource`. Aturan dummy:

| Scenario | Input |
|---|---|
| **Valid OTP** | `123456` (semua OTP lain → invalid) |
| **Existing user** (langsung ke dashboard) | Phone `9999999999` + OTP `123456` |
| **New user** (ke signup form) | Phone lain + OTP `123456` |
| **Send OTP gagal** | Phone `0000000000` |
| **Login Google/Apple** | Selalu balik → phone verify |

---

## 🚀 Setup

```bash
flutter pub get
flutter run
```

### Build runner (kalau pakai freezed/json_serializable nanti)

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 🔄 Swap Mock → Real Backend

Karena pakai repository pattern, swap ke real BE cukup **1 baris** di `core/di/injection_container.dart`:

```dart
// Phase 1 (sekarang):
sl.registerLazySingleton<AuthRemoteDataSource>(
  () => AuthMockDataSource(geolocationService: sl()),
);

// Phase 2 (saat BE ready):
sl.registerLazySingleton<AuthRemoteDataSource>(
  () => AuthRemoteDataSourceImpl(dio: sl()),
);
```

Tidak perlu sentuh BLoC, UseCase, atau UI sama sekali.

---

## 🧠 Design Decisions

**1. Kenapa BLoC dipecah jadi 5 BLoC?**
Setiap BLoC punya lifecycle berbeda. `AuthBloc` root-level (singleton), `OtpBloc` punya timer yang harus dispose saat keluar page, `PhoneInputBloc` perlu re-detect country saat masuk. Memecah BLoC sesuai *bounded context* mencegah god-object dan memudahkan testing.

**2. Kenapa `AuthResult` sealed class?**
Hasil verify OTP / sign in punya 3 kemungkinan branch (PhoneNotVerified / NewUser / ExistingUser). Pattern matching dengan sealed class lebih safe daripada flag boolean — Dart 3 akan complain kalau ada case yang ke-skip.

**3. Kenapa `geolocator` bukan `country_code_picker` standalone?**
Klien minta country code **auto-detect dari lokasi** dan **locked**. `country_code_picker` cuma UI picker. Geolocator + bounding box check → ISO 3166-1 alpha-2 → mapping ke dial code. Phase 2 bisa upgrade pakai reverse geocoding API.

**4. Kenapa MVVM dalam Clean Architecture?**
ViewModel di sini berperan sebagai *presentation logic helper* di sisi widget (formatting, computed property), bukan replace BLoC. BLoC tetap pegang state, ViewModel ada di widget untuk display logic. Pattern yang familiar untuk dev Kotlin/Swift.

---

## 📝 Lisensi

Internal — QuoteGenie contest project.

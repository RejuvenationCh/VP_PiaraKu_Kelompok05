# PiaraKu (VP_PiaraKu_Kelompok05)

Virtual pet Flutter app built with MVVM (`ChangeNotifier` + `ListenableBuilder`) and a clean data layer for Visual Programming Module 3.

## Team Members & Module Ownership

| Member | Student ID (NIM) | Module |
|---|---|---|
| Chris Brilianto Chandra | `2086022510022` | Shared (`StorageService`, `GameRules`, `AppDependencies`, `GameShell`, integration) |
| Intan Adhara Tangkelangi | `2086022510041` | Module A (Pets & Time: `FR-WKT`, `FR-PET`) |
| Mellinda Anggryani | `2086022510012` | Module B (Shop & Wallet: `FR-TKO`) |
| Kevin Stello Liling Paseru | `2086022510029` | Module C (Expeditions & Achievements: `FR-EKS`, `FR-PCP`) |

## Group Twists

- **`TW-01` (Greedy cat):** Pets at home gain Hunger `+12` per hour instead of `+10` (`GameRules.homeHungerPerHour = 12`).
- **`TW-07` (Medicine stock):** At most `2` Obat can be bought per day; further purchases are rejected with `"Stok Obat habis"` (`GameRules.maxObatPerDay = 2`, persisted via `StorageKeys.purchaseLog`).

## How to Run the App

```bash
flutter pub get
flutter run -d chrome
```

*(Replace `-d chrome` with your Android emulator or `-d macos` as needed.)*

## How to Run the Tests

```bash
flutter test
```

## Architecture & ADRs

- Architecture decisions are documented in [docs/ADR.md](docs/ADR.md).
- Layer structure: `View -> ViewModel -> UseCase -> Repository -> Service` (`lib/ui/`, `lib/domain/`, `lib/data/`, assembled in `lib/dependencies.dart`).

# Architecture Decision Records (ADRs)

> Group: Kelompok 05 (PiaraKu)
> Template follows SRS Appendix B. Required: 6 ADRs total (at least 2 per member), covering the 3 mandatory topics: (1) inter-module contract, (2) group twist, and (3) balance decision in `FR-TKO-06`.

---

## ADR-1: Inter-module repository contract [Mandatory]
Author: Intan Adhara Tangkelangi, Mellinda Anggryani, & Chris Brilianto Chandra

**Context:** Modul saling bergantung: `FeedPetUseCase` (A) memakai inventori (B, `FR-PET-05`, `FR-PET-06`), `PlayPetUseCase` dan `AdoptPetUseCase` (A) mengubah koin (B), `AdvanceTimeUseCase` (A) menandai ekspedisi selesai (C, `FR-EKS-04`) dan memicu evaluasi pencapaian (C, `FR-PCP-02`), `ClaimRewardUseCase` (C) menambah koin dan item ke wallet dan inventori (B, `FR-EKS-05`), dan `AchievementTracker` (C) bereaksi pada transaksi dari B (`FR-PCP-02`, Juragan). `NFR-ARS-05`, `NFR-ARS-06`, `NFR-ARS-07`, dan `NFR-TST-01` mewajibkan abstract class plus implementasi, satu pemilik per data, dan melarang repository saling mengenal.
**Decision:** Setiap repository dibuat sebagai abstract class dan implementasinya terpisah di `lib/data/repositories/`. Repository yang dibaca UI mengimplementasikan `Listenable` (dengan implementasi `extends ChangeNotifier` sehingga `notifyListeners()` dipanggil setiap data berubah):
- `PetRepository` / `PetRepositoryImpl` (A): `hasStarted`, `pets`, `byId`, `add`, `update`, `updateAll`, `remove`.
- `GameClockRepository` / `GameClockRepositoryImpl` (A): `hour`, `currentHour`, `day`, `advanceOneHour`.
- `ShopRepository` / `ShopRepositoryImpl` (B): `fetchCatalog`, `purchase`.
- `InventoryRepository` / `InventoryRepositoryImpl` (B): `items`, `totalCount`, `countOf`, `add`, `remove`, `purchasedOn`, `recordPurchase`.
- `WalletRepository` / `WalletRepositoryImpl` (B): `balance`, `transactions`, `addTransaction` (serta kontrak lintas modul `addCoins` dan `record`).
- `ExpeditionRepository` / `ExpeditionRepositoryImpl` (C): `destinations`, `activeExpeditions`, `pendingRewards`, `claimedExpeditionCount`, `isPetOnExpedition`, `expeditionForPet`, `fetchDestinations`, `addActiveExpedition`, `completeExpiredExpeditions`, `requestRewardFromServer`, `markRewardClaimed`.
- `AchievementRepository` / `AchievementRepositoryImpl` (C): `achievements`, `isUnlocked`, `unlock`.
Modul lain hanya mengimpor abstract class-nya, tidak pernah `*Impl`. Semua instance tunggal dirakit sekali di `lib/dependencies.dart`.
**Rationale:** Flutter *Guide to app architecture* menetapkan setiap repository sebagai Single Source of Truth (SSOT) untuk satu jenis data yang diakses melalui abstraksi agar mudah di-mock saat testing, dengan arah dependensi hanya ke bawah (`View -> ViewModel -> UseCase -> Repository -> Service`). *Flutter Design Patterns and Best Practices* (Ch. 6-7) juga menekankan pemisahan kontrak dari implementasi.
**Rejected alternative:** Modul lain memakai `*Impl` langsung atau menggabungkan semua state ke satu `GameRepository` global. Ditolak karena mengikat modul ke implementasi konkret, menyulitkan fake repository untuk unit test, serta membocorkan detail implementasi ke View bila interface tidak mengimplementasikan `Listenable`.
**Consequences:** Modul dapat dikerjakan paralel setelah kontrak disepakati dan diuji memakai fake repository. Ongkosnya ada file tambahan per repository dan perubahan signature kontrak harus disepakati bersama. Instance dibuat tunggal di `dependencies.dart` sehingga semua layar membaca saldo dan inventori yang sama (`TC-24`).

---

## ADR-2: Centralized constructor DI (`AppDependencies`) and `StorageService` wrapper
Author: Chris Brilianto Chandra

**Context:** Seluruh state permainan harus tersimpan saat aplikasi ditutup dan dipulihkan saat dibuka kembali menggunakan `shared_preferences` (`NFR-DAT-01`, `TC-25`, Section 3.2). Setiap repository wajib memiliki tepat satu instance untuk seluruh aplikasi, ViewModel dan use-case menerima dependensi lewat constructor, View hanya mengenal satu ViewModel, dan service simulasi mendukung `failureRate` serta `Random` yang dapat disuntikkan (`NFR-ARS-02`, `NFR-ARS-03`, `NFR-ARS-04`, `NFR-TST-02`).
**Decision:** Membungkus `SharedPreferences` ke dalam satu `StorageService` dengan konstanta key terpusat `StorageKeys` (`lib/data/services/storage_service.dart`) yang menangani serialisasi JSON dan mengembalikan `null` dengan aman bila data korup. Seluruh singleton service (`StorageService`, `ShopService`, `ExpeditionService`), repository, use-case, dan ViewModel dirakit di satu composition root `AppDependencies` (`lib/dependencies.dart`) yang diinisialisasi sekali di `lib/main.dart`. `GameShell` (`lib/ui/navigation/game_shell.dart`) hanya menerima `GameShellViewModel`.
**Rationale:** Flutter *Guide to app architecture* menempatkan plugin platform di layer Service agar repository fokus pada konversi model domain, serta merekomendasikan satu composition root dengan constructor injection. *Flutter Design Patterns and Best Practices* (Ch. 6-7) juga menyarankan membungkus storage pihak ketiga di balik service khusus agar logika serialisasi tidak terduplikasi.
**Rejected alternative:** Memanggil `SharedPreferences.getInstance()` langsung di setiap repository dan membuat instance repository di dalam ViewModel. Ditolak karena menduplikasi `jsonEncode`/`jsonDecode` di enam repository, melanggar batas layer, dan menyulitkan pengaturan `failureRate: 0` / `1` saat testing dan defense.
**Consequences:** `main()` harus bersifat `async` (`WidgetsFlutterBinding.ensureInitialized()` + `await AppDependencies.create()`), dan setiap repository/ViewModel baru didaftarkan di `dependencies.dart`. Keuntungannya, persistensi terpusat dan aman dari crash, singleton terjamin, dan konfigurasi `failureRate`/`Random` cukup diubah di satu tempat.

---

## ADR-3: Coin balance strategy (`FR-TKO-06`) [Mandatory - Module B]
Author: Mellinda Anggryani

**Context:** `FR-TKO-06` mewajibkan saldo selalu sama dengan `100` ditambah jumlah semua transaksi, dan kelompok boleh memilih menyimpan saldo atau menghitungnya dari riwayat. `FR-TKO-07` melarang saldo negatif (`"Koin tidak cukup"`). Saldo dibaca di setiap layar lewat coin chip (`UI-03`, `UI-04`, Section 3.1) dan dievaluasi oleh Juragan setelah setiap transaksi (`FR-PCP-02`). `NFR-DAT-01` mewajibkan koin dan transaksi tersimpan setelah aplikasi ditutup.
**Decision:** `WalletRepositoryImpl` menghitung `balance` langsung dari `GameRules.initialCoins` (`100`) ditambah jumlah seluruh `amount` di `_transactions` (`fold`), sehingga riwayat transaksi menjadi satu-satunya sumber kebenaran. Di dalam `addTransaction()`, sebelum menambah transaksi baru dicek apakah `balance + amount < 0`; bila negatif, dilempar `GameFailure.notEnoughCoins` dan tidak ada state yang berubah. Hanya `_transactions` yang disimpan ke `StorageService` melalui `StorageKeys.transactions`.
**Rationale:** Flutter *Guide to app architecture*: repository adalah Single Source of Truth dan data turunan sebaiknya tidak diduplikasi agar tidak pernah tidak sinkron. Dengan menghitung dari riwayat transaksi, invarian `100 + sum(transactions)` selalu dijamin secara otomatis baik saat runtime maupun setelah pemulihan dari `StorageService`.
**Rejected alternative:** Menyimpan field `_balance` terpisah dan memperbaruinya bersamaan dengan `_transactions`. Meskipun pembacaan `O(1)` lebih cepat, ada risiko `_balance` dan `_transactions` tidak sinkron bila ada jalur kode yang mengubah salah satunya atau data tersimpan korup.
**Consequences:** Saldo dijamin konsisten dengan riwayat transaksi tanpa perlu menyimpan dua data terpisah (`TC-23`). Biaya hitung `O(n)` per pembacaan sangat kecil untuk skala transaksi game virtual pet lokal, dan seluruh perubahan koin dari modul mana pun tetap terpusat melalui `WalletRepositoryImpl`.

---

## ADR-4: Group twist implementation (`TW-01` & `TW-07`) [Mandatory]
Author: Intan Adhara Tangkelangi & Mellinda Anggryani

**Context:** Kelompok mendapat dua twist. `TW-01` (Greedy cat): peliharaan di rumah mendapat Hunger `+12` per jam, bukan `+10`, sehingga `FR-WKT-03` berubah. `TW-07` (Medicine stock): maksimal `2` Obat dapat dibeli per hari dan pembelian berikutnya ditolak dengan `"Stok Obat habis"` sebelum menghubungi server (`FR-TKO-03`). Hari diturunkan dari jam di `GameClockRepository` (`FR-WKT`). Terkait `NFR-ARS-05`, `NFR-ARS-10`, dan `NFR-DAT-01`, setiap angka aturan didefinisikan sekali dan seluruh state tersimpan.
**Decision:**
- `TW-01`: didefinisikan sekali pada `GameRules.homeHungerPerHour = 12` (`lib/domain/rules/game_rules.dart`), dipakai oleh `Pet.afterHour` saat dipanggil `AdvanceTimeUseCase`.
- `TW-07`: didefinisikan pada `GameRules.maxObatPerDay = 2` (`ShopRules.medicinePerDay`) dan diperiksa di `BuyItemUseCase` menggunakan jam dari `GameClockRepository` (`GameRules.dayOf(hour)`) serta jumlah pembelian harian dari `InventoryRepository.purchasedOn(day, 'obat')`. Jika `sudahDibeli + quantity > ShopRules.medicinePerDay`, dilempar `GameFailure.medicineSoldOut` (`"Stok Obat habis"`) sebelum memanggil server. Catatan pembelian (`recordPurchase`) hanya bertambah setelah `ShopService.purchase()` berhasil dan dipersist lewat `StorageKeys.purchaseLog`.
**Rationale:** Flutter *Guide to app architecture*: logika yang menggabungkan lebih dari satu repository ditempatkan di domain layer (use-case), sehingga repository tidak saling mengenal. Seluruh angka twist terpusat di `GameRules` agar perubahan batas cukup satu baris.
**Rejected alternative:** Memeriksa batas Obat di `ShopViewModel` / `ShopScreen`, menuliskan angka `12` atau `2` secara hardcode, atau memodifikasi `ShopService`. Ditolak karena melanggar pemisahan layer, menyebar angka aturan, dan service simulasi tidak boleh diubah bila tidak diperlukan (Section 2.3).
**Consequences:** Aturan kedua twist terpusat dan mudah diuji dengan fake repository. Ada satu key persistensi tambahan (`StorageKeys.purchaseLog`), dan angka uji yang berubah karena `TW-01` adalah `TC-01` Hunger `56`, `TC-04` Hunger `87`, `TC-05` Hunger `57`, serta `TC-07` Hunger P2 `56`. `TC-11` sampai `TC-14` tidak terpengaruh oleh `TW-07`.

---

## ADR-5.1: `AdvanceTimeUseCase` as the single owner of time progression (Module A)
Author: Intan Adhara Tangkelangi

**Context:** `FR-WKT-02` menetapkan 6 langkah berurutan per jam: (1) update stat (`FR-WKT-03`), (2) penghitung jam sakit (`FR-PET-09`), (3) peliharaan kabur, (4) uang saku (`FR-WKT-04`), (5) ekspedisi selesai (`FR-EKS-04`), dan (6) evaluasi pencapaian (`FR-PCP-02`). Langkah-langkah ini menyentuh data milik `PetRepository`, `GameClockRepository`, `WalletRepository`, `ExpeditionRepository`, dan `AchievementTracker`, sementara `NFR-ARS-05` melarang repository saling kenal.
**Decision:** Hanya `AdvanceTimeUseCase` yang memanggil `GameClockRepository.advanceOneHour()`, menjalankan langkah 1 sampai 6 untuk setiap jam di satu alur terpusat. Aksi Skip 1 jam memanggil `AdvanceTimeUseCase` untuk 1 jam, sedangkan `SleepPetUseCase` memanggil `AdvanceTimeUseCase` untuk 3 jam. `PetViewModel` hanya memanggil use-case tersebut dan tidak pernah mengubah jam sendiri.
**Rationale:** Flutter *Guide to app architecture*: use-case dipakai ketika logika menggabungkan data dari beberapa repository, dan ViewModel tidak berisi logika bisnis. Karena urutan langkah per jam ada di satu kelas, urutannya mudah diperiksa saat defense dan mudah diuji dengan fake repository.
**Rejected alternative:** `PetViewModel` memajukan jam sendiri, atau `PetRepository` memanggil `WalletRepository` untuk uang saku. Ditolak karena mencampur logika lintas repository dan membuat urutan langkah per jam tersebar di beberapa kelas.
**Consequences:** Pengujian jadi mudah (`TC-01`, `06`, `07`, `08`, dan `17` diuji langsung di use-case ini). Konsekuensinya constructor `AdvanceTimeUseCase` memiliki lima dependensi, dan setiap fitur baru yang terjadi per jam harus ditambahkan di sini.

---

## ADR-5.2: Status dan Stage dihitung dari data Pet, bukan disimpan (Module A)
Author: Intan Adhara Tangkelangi

**Context:** Status (`Sakit`/`Lapar`/`Lelah`/`Sehat`) dan stage (`Bayi`/`Remaja`/`Dewasa`) bergantung pada Hunger, Happiness, Energy, Age, dan CP (`FR-PET-*`, `NFR-ARS-08`, `NFR-ARS-10`, `NFR-ARS-11`). Nilai-nilai ini berubah dari banyak tempat: Feed, Play, Sleep, dan Skip 1 jam.
**Decision:** Model `Pet` (immutable, diubah lewat `copyWith`) hanya menyimpan `hunger`, `happiness`, `energy`, `age`, `cp`, `sickHours`, dan `lastVitaminDay`. `status` dan `stage` adalah getter yang dihitung setiap kali dibaca. Ambang batas (`80`, `10`, `50`, `20`, `24`, `72`, `30`) didefinisikan sekali di `GameRules`.
**Rationale:** Prinsip Single Source of Truth (Flutter *Guide to app architecture*): data turunan yang disimpan menjadi salinan kedua yang bisa tidak sinkron dengan sumbernya.
**Rejected alternative:** Menyimpan `status` dan `stage` sebagai field lalu memperbaruinya di tiap aksi. Ditolak karena setiap aksi baru wajib mengingat untuk memperbaruinya, dan satu saja terlupa langsung memicu bug (misalnya `TC-04`, `TC-09`).
**Consequences:** Dihitung ulang tiap dibaca (sangat ringan), aturan berubah cukup edit satu tempat di `GameRules`, dan persistensi lebih sederhana.

---

## ADR-6: Domain use cases for failure-resilient expedition claiming and idempotent achievements (Module C)
Author: Kevin Stello Liling Paseru

**Context:** `ExpeditionService` has a 1-second delay and a 10% failure rate (`SVC-02`). Module C must validate pet eligibility and deduct energy (`FR-EKS-02`), prevent losing rewards on server failure or double-taps (`FR-EKS-05`, `NFR-UX-01`), convert items to coins when inventory is full (`FR-EKS-05`), and unlock each of the 6 achievements at most once with coins and a global banner (`FR-PCP-01`, `FR-PCP-02`, `FR-PCP-03`).
**Decision:**
- `StartExpeditionUseCase` validates the pet, stage, status, and energy, deducts `energyCost`, and calls `ExpeditionRepository.addActiveExpedition`.
- `ExpeditionRepositoryImpl.completeExpiredExpeditions` turns finished expeditions into persisted `PendingReward` entries.
- `ClaimRewardUseCase` (`ClaimRewardOutcome`) guards against double-taps with `_claimingIds` / `claimingRewardId`, awaits `requestRewardFromServer` before mutating state (keeping the reward pending on failure), converts items to coins with `GameRules.sellPrice` when the bag is full, and calls `markRewardClaimed` only after coins and items are applied.
- `AchievementTracker` listens to `WalletRepository` and exposes `onFeedSuccess`, `onPetsUpdated`, and `onExpeditionRewardClaimed`. It blocks duplicate unlocks with `_inFlightUnlocks` and `isUnlocked`, and feeds its FIFO `_bannerQueue` into the global banner in `GameShell`.
**Rationale:** Follows Flutter's *Guide to app architecture* (domain layer use-cases for multi-repository workflows, unidirectional data flow, and explicit async state handling).
**Rejected alternative:** Putting claim/unlock logic inside `ExpeditionViewModel` or `ExpeditionScreen`, or auto-claiming rewards during the clock tick. Rejected because auto-claiming risks losing rewards when the server fails and ties business rules to the UI lifecycle.
**Consequences:** Adds dedicated use-case classes and requires the player to tap Claim. In return, rewards are never lost on server errors, coins cannot be paid out twice, full-bag conversion is isolated and unit-testable, and screens remain thin.

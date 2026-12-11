# System Architecture — UniKantin

**Versi:** 1.0  
**Tanggal:** 11 Desember 2026  
**Topik:** UniKantin (Offline-First Canteen Expense Tracker)  
**Prasyarat:** M02 (`m02-spec`)

---

## 1. Gambaran Umum Arsitektur

**UniKantin** menerapkan pola **Layered Clean Architecture** berbasis Flutter dengan prinsip **100% Offline-First** (`PRV-01`). Seluruh pemrosesan logika bisnis, validasi input, kriptografi PIN, serta penyimpanan data berlangsung sepenuhnya di perangkat lokal tanpa ketergantungan pada server backend maupun koneksi internet.

Pemisahan tanggung jawab antar-lapisan dirancang untuk memastikan:
1. **Testabilitas Tinggi:** UI terpisah dari logika akses data melalui abstraksi `ExpenseRepository`.
2. **Keamanan Data Sensitif (`SEC-01`, `SEC-02`):** Pemisahan fisik antara data operasional transaksi (SQLite/Memory) dengan kredensial keamanan dan batas anggaran (`flutter_secure_storage`).
3. **Kepatuhan Privasi (`PRV-03`):** Eksekusi penghapusan data mandiri (*Right to Erasure* UU PDP Ps. 8) berjalan secara atomik lintas lapisan penyimpanan.

---

## 2. Diagram Arsitektur Sistem

```mermaid
flowchart TB
    subgraph UI ["1. Presentation Layer (Flutter UI)"]
        direction LR
        S1["PinScreen<br/>(Otentikasi)"]
        S2["HomeScreen<br/>(Dashboard & Budget Guard)"]
        S3["AddExpenseScreen<br/>(Form & QRIS Simulasi)"]
        S4["SettingsScreen<br/>(Privasi, CSV & Reset)"]
    end

    subgraph SM ["2. State Management Layer"]
        P["ExpenseProvider<br/>(extends ChangeNotifier)"]
    end

    subgraph DOM ["3. Domain & Repository Interface Layer"]
        direction LR
        M["Models & Enums<br/>(ExpenseItem, ExpenseCategory)"]
        R["ExpenseRepository<br/>(Abstract Interface)"]
    end

    subgraph DATA ["4. Data & Security Services Layer"]
        direction LR
        DB["LocalExpenseRepository<br/>(SQLite / In-Memory)"]
        SEC["SecureStorageService<br/>(flutter_secure_storage)"]
        PIN["PinService<br/>(PBKDF2 HMAC-SHA256)"]
        CSV["CsvExportService<br/>(File Generator)"]
    end

    subgraph OS ["5. Native OS Hardware & Storage"]
        direction LR
        SQL[("SQLite Local DB<br/>(App Sandbox)")]
        KS[("Android Keystore /<br/>iOS Keychain")]
        FS[("Local File System<br/>(Downloads / Share)")]
    end

    S1 & S2 & S3 & S4 <-->|Consumer / Selector| P
    P --> M
    P --> R
    P --> SEC
    P --> PIN
    P --> CSV

    R -.->|implements| DB
    DB <--> SQL
    SEC <--> KS
    CSV --> FS
```

---

## 3. Penjelasan Tiap Lapisan (Layer)

| Lapisan | Komponen Utama | Tanggung Jawab Teknis | Referensi Requirement |
|---|---|---|---|
| **1. Presentation Layer** | `PinScreen`, `HomeScreen`, `AddExpenseScreen`, `SettingsScreen` | Menampilkan antarmuka pengguna, menangani validasi form dasar, serta mendengarkan perubahan state via `Provider`. | `FR-01` – `FR-06`, `UX-03` |
| **2. State Management** | `ExpenseProvider` | Mengelola daftar transaksi aktif, kalkulasi persentase *Budget Guard* (≥ 80%), serta memicu `notifyListeners()`. | `FR-02`, `FR-03` |
| **3. Domain & Contract** | `ExpenseItem`, `ExpenseCategory`, `ExpenseRepository` | Mendefinisikan struktur entitas bisnis dan kontrak metode CRUD (`getAll`, `add`, `update`, `remove`, `clear`). | `FR-01`, `FR-05` |
| **4. Data & Security** | `LocalExpenseRepository`, `SecureStorageService`, `PinService`, `CsvExportService` | Implementasi konkret penyimpanan lokal, hashing PIN dengan 16-byte random salt, serta serialisasi ekspor CSV. | `SEC-01`, `SEC-02`, `PRV-04` |
| **5. Native OS Storage** | SQLite Sandbox, Android Keystore / iOS Keychain | Penyimpanan fisik terisolasi di tingkat sistem operasi perangkat. | `PRV-01`, `PRV-03` |

---

## 4. Arsitektur Keamanan & Privasi Data

### 4.1 Pemisahan Penyimpanan (Data Segregation)
Untuk memenuhi standar **OWASP Mobile Top 10 (M9: Insecure Data Storage)** dan **UU PDP No. 27/2022**:
- **Data Transaksi (`ExpenseItem`):** Disimpan di dalam *Application Sandbox* lokal. Tidak mengandung identitas pribadi mahasiswa (NIM, nama lengkap, atau nomor telepon) sehingga menerapkan prinsip *Data Minimization*.
- **Data Sensitif (`PIN Hash`, `Salt`, `Monthly Budget`):** Disimpan terenkripsi menggunakan `flutter_secure_storage` yang memanfaatkan **Android Keystore** (AES-256) atau **iOS Keychain**.

### 4.2 Alur Penghapusan Data Atomik (`PRV-03`)
Saat pengguna mengonfirmasi **"Hapus Semua Data"** di `SettingsScreen`:
1. `ExpenseProvider.clearAll()` memanggil `ExpenseRepository.clear()` untuk menghapus seluruh baris pada tabel transaksi lokal.
2. Secara bersamaan, `SecureStorageService.clearAll()` menghapus kunci `pin_hash`, `pin_salt`, dan `monthly_budget` dari Keystore/Keychain.
3. State di memori dikosongkan (`_expenses.clear()`, `_monthlyBudget = 0`) dan UI langsung di-reset ke kondisi instalasi awal.

---

## 5. Batasan Arsitektur (Architectural Constraints)
- **Zero-Network Policy:** Aplikasi dilarang mendeklarasikan izin akses jaringan untuk pengiriman data keluar (`INTERNET` hanya digunakan bila diperlukan untuk memuat aset font lokal atau dinonaktifkan sepenuhnya pada build rilis M04).
- **Latensi Lokal:** Seluruh operasi tulis/baca ke `ExpenseRepository` harus selesai di bawah **100 ms** (`UX-01`) guna menjamin pengalaman pencatatan transaksi kantin yang instan.
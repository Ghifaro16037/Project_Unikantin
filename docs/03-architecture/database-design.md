# Database & Storage Design — UniKantin

**Versi:** 1.0  
**Tanggal:** 11 Desember 2026  
**Topik:** UniKantin (Offline-First Canteen Expense Tracker)  
**Prasyarat:** `system-architecture.md` (M03) & `classdiagram.md` (M02)

---

## 1. Strategi Penyimpanan Data (Data Segregation)

Untuk mematuhi prinsip **Data Minimization** (UU PDP No. 27/2022) dan standar keamanan **OWASP Mobile M9 (Insecure Data Storage)**, penyimpanan data lokal dibagi menjadi dua mekanisme terpisah:

1. **SQLite Local Database (`unikantin.db`):** Menyimpan riwayat transaksi pengeluaran kantin. Tidak mengandung identitas pribadi (PII) seperti nama mahasiswa, NIM, atau nomor telepon.
2. **Encrypted Key-Value Storage (`flutter_secure_storage`):** Menyimpan kredensial PIN dan batas anggaran bulanan menggunakan enkripsi perangkat keras (**Android Keystore** / **iOS Keychain**).

---

## 2. Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    EXPENSE_CATEGORIES ||--o{ EXPENSES : "mengelompokkan"

    EXPENSE_CATEGORIES {
        TEXT code PK "MAKANAN | MINUMAN | CAMILAN | LAINNYA"
        TEXT label "Label tampilan UI"
    }

    EXPENSES {
        TEXT id PK "UUID v4"
        TEXT nama_item "Nama menu / pengeluaran"
        REAL nominal "Nominal Rupiah (> 0)"
        TEXT kategori_code FK "Referensi ke EXPENSE_CATEGORIES"
        TEXT tanggal "ISO-8601 Timestamp"
        TEXT metode_bayar "TUNAI | QRIS"
    }

    SECURE_KEYSTORE {
        TEXT key PK "pin_hash | pin_salt | monthly_budget"
        TEXT encrypted_value "AES-256 Encrypted String"
        TEXT updated_at "ISO-8601 Timestamp"
    }
```

---

## 3. Spesifikasi Skema Tabel SQLite (`unikantin.db`)

### 3.1 Tabel `expenses`
Menyimpan seluruh catatan pengeluaran mahasiswa di kantin (`FR-01`, `FR-02`).

| Kolom | Tipe Data | Constraint | Deskripsi |
|---|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY NOT NULL` | Identitas unik transaksi (UUID v4). |
| `nama_item` | `TEXT` | `NOT NULL` | Nama makanan, minuman, atau item kantin. |
| `nominal` | `REAL` | `NOT NULL CHECK(nominal > 0)` | Nilai transaksi dalam Rupiah (`UX-03`). |
| `kategori` | `TEXT` | `NOT NULL` | Nilai enum: `MAKANAN`, `MINUMAN`, `CAMILAN`, `LAINNYA`. |
| `tanggal` | `TEXT` | `NOT NULL` | Waktu pencatatan format ISO-8601 (`YYYY-MM-DDTHH:mm:ssZ`). |
| `metode_bayar` | `TEXT` | `DEFAULT 'TUNAI'` | Metode transaksi (`TUNAI` atau `QRIS`). |

### 3.2 Indeks Performa (`UX-01`)
Untuk menjamin waktu kueri daftar transaksi bulanan dan perhitungan *Budget Guard* tetap di bawah **100 ms**:

```sql
CREATE INDEX idx_expenses_tanggal ON expenses(tanggal DESC);
CREATE INDEX idx_expenses_kategori ON expenses(kategori);
```

---

## 4. Skema Penyimpanan Terenkripsi (`SecureStorageService`)

Disimpan melalui pustaka `flutter_secure_storage` (`SEC-01`, `SEC-02`):

| Key | Format Nilai | Deskripsi | Requirement |
|---|---|---|---|
| `pin_hash` | Hex String (64 chars) | Hasil derivasi PBKDF2 HMAC-SHA256 (100.000 iterasi). | `SEC-02`, `FR-04` |
| `pin_salt` | Base64 String (24 chars) | Salt acak kriptografis sepanjang 16 byte. | `SEC-02` |
| `monthly_budget` | Numeric String (e.g. `"500000"`) | Batas anggaran pengeluaran kantin per bulan. | `SEC-01`, `FR-03` |

---

## 5. Mekanisme Kepatuhan Privasi (UU PDP No. 27/2022)

### 5.1 Ekspor Data Mandiri (`PRV-04` / `FR-06`)
Kueri pembacaan seluruh riwayat transaksi untuk serialisasi ke berkas CSV:
```sql
SELECT id, tanggal, nama_item, kategori, metode_bayar, nominal
FROM expenses
ORDER BY tanggal DESC;
```

### 5.2 Penghapusan Data Permanen / Right to Erasure (`PRV-03` / `FR-05`)
Saat pengguna mengonfirmasi **Hapus Semua Data**, sistem menjalankan operasi penghapusan atomik berikut:
1. **SQLite:** `DELETE FROM expenses;` diikuti `VACUUM;` untuk memastikan sisa blok data dihapus dari berkas database lokal.
2. **Keystore:** `await secureStorage.deleteAll();` untuk menghapus `pin_hash`, `pin_salt`, dan `monthly_budget`.
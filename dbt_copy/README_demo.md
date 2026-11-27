# 📚 Ringkasan Proyek

Proyek ini menunjukkan **ETL/ELT** sederhana dengan **dbt** yang memanfaatkan **Google Cloud Data Agent Kit (DAK)** untuk mengakses data di BigQuery. Tujuan bisnis: menghitung **Average Order Value (AOV)** per *sales channel* dan per *bulan* sehingga tim marketing dapat melihat performa penjualan.

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 📁 Struktur Direktori
```
.
├─ dbt_project.yml          # konfigurasi dbt (model‑paths, profil)
├─ profiles.yml            # credential OAuth (DAK menyediakan token)
├─ models
│   ├─ staging
│   │   ├─ sources.yml      # definisi sumber tabel BigQuery
│   │   ├─ stg_orders.sql   # view staging orders
│   │   ├─ stg_order_items.sql # view staging order_items
│   │   └─ schema.yml       # tests (not_null, unique)
│   └─ marts
│       └─ fct_order_analysis.sql # view mart – AOV per month & channel
```

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 🛠️ Kode dbt
### 1️⃣ `models/staging/sources.yml`
```yaml
version: 2
sources:
  - name: cymbal_pets
    database: gdgmedan2026
    schema: cymbal_pets
    tables:
      - name: orders
      - name: order_items
```

### 2️⃣ `models/staging/stg_orders.sql`
```sql
-- models/staging/stg_orders.sql
SELECT
  order_id,
  order_date,
  order_type AS channel,
  'Guest' AS customer_type
FROM {{ source('cymbal_pets', 'orders') }}
```

### 3️⃣ `models/staging/stg_order_items.sql`
```sql
-- models/staging/stg_order_items.sql
SELECT
  order_id,
  product_id,
  quantity,
  price
FROM {{ source('cymbal_pets', 'order_items') }}
```

### 4️⃣ `models/marts/fct_order_analysis.sql`
```sql
-- models/marts/fct_order_analysis.sql
WITH order_revenue AS (
  SELECT
    order_id,
    SUM(quantity * price) AS order_revenue
  FROM {{ ref('stg_order_items') }}
  GROUP BY order_id
),
orders AS (
  SELECT
    order_id,
    DATE_TRUNC(order_date, MONTH) AS month,
    order_type AS channel
  FROM {{ ref('stg_orders') }}
)
SELECT
  o.month,
  o.channel,
  SUM(or_rev.order_revenue) AS total_revenue,
  COUNT(DISTINCT o.order_id) AS total_orders,
  SAFE_DIVIDE(SUM(or_rev.order_revenue), COUNT(DISTINCT o.order_id)) AS aov
FROM orders o
JOIN order_revenue or_rev USING (order_id)
GROUP BY month, channel
ORDER BY month, channel
```

### 5️⃣ `models/staging/schema.yml`
```yaml
version: 2
models:
  - name: stg_orders
    columns:
      - name: order_id
        tests:
          - not_null
          - unique
  - name: stg_order_items
    columns:
      - name: order_id
        tests:
          - not_null
```

### 6️⃣ `dbt_project.yml`
```yaml
name: aov_analysis
version: '1.0'
config-version: 2
profile: aov_profile
model-paths: ["models"]
analysis-paths: []
test-paths: []
seed-paths: []
macro-paths: []
```

### 7️⃣ `profiles.yml`
```yaml
aov_profile:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: oauth
      project: gdgmedan2026
      dataset: cymbal_pets
      threads: 4
      location: US
      timeout_seconds: 300
```

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## ☁️ Hubungan dengan Google Cloud Data Agent Kit (DAK)
- **OAuth handled by DAK** – `profiles.yml` uses `method: oauth`; DAK injects a valid access token automatically, so you never store a service‑account key.
- **Source discovery** – `sources.yml` references tables that DAK makes discoverable via the `list_table_ids` / `get_table_info` calls.
- **CLI integration** – `dbt` runs inside the virtual environment; the DAK plugin ensures the `bigquery` adapter can authenticate to the project `gdgmedan2026` without extra config.

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 📊 Deskripsi Data Sumber
### 1️⃣ Tabel `orders`
| Kolom | Tipe | Keterangan |
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|
| `customer_id` | INTEGER | (nullable) ID pelanggan
| `order_id` | INTEGER **(PK)** | unik, required
| `shipping_address_city` | STRING | kota tujuan pengiriman
| `store_id` | INTEGER | toko tempat order dibuat
| `order_date` | DATE **(required)** | tanggal order
| `order_type` | STRING **(required)** | **sales channel** – nilai contoh: `Online`, `In‑Store`
| `payment_method` | STRING **(required)** |
| `promo_code` | STRING | kode promo (nullable)

*Contoh baris* (truncated):
```
customer_id: 12345
order_id: 987654
order_date: 2023‑01‑15
order_type: Online
payment_method: CreditCard
```

### 2️⃣ Tabel `order_items`
| Kolom | Tipe | Keterangan |
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|
| `order_id` | INTEGER **(FK)** | mengacu ke `orders.order_id`
| `product_id` | INTEGER **(required)** |
| `order_item_id` | INTEGER **(required)** |
| `quantity` | INTEGER **(required)** | jumlah unit
| `price` | FLOAT **(required)** | total harga untuk baris (unit_price × quantity, discount sudah diaplikasikan)

*Contoh baris*:
```
order_id: 987654
product_id: 1122
quantity: 3
price: 59.97
```

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 📖 Cerita Kasus‑Use & Solusi
1️⃣ **Masalah** – Tim marketing ingin melihat **Average Order Value (AOV)** per kanal penjualan tiap bulan, tetapi data tersebar dalam dua tabel terpisah (`orders`, `order_items`).

2️⃣ **Solusi dengan dbt + DAK**
- **Staging layer** (`stg_orders`, `stg_order_items`) membersihkan & men‑standardisasi kolom (contoh: mengubah `order_type` menjadi `channel`).
- **Mart layer** (`fct_order_analysis`) menghitung revenue per order, meng‑agregasi per bulan & channel, lalu menghasilkan AOV.
- **Tests** memastikan `order_id` tidak null dan unik, sehingga agregasi tidak menghasilkan duplikasi.

3️⃣ **Keuntungan**
- Semua transformasi dideklarasikan sebagai **SQL view**, tidak ada data copy.
- DAK menangani autentikasi, sehingga developer cukup men‑run `dbt build` tanpa mengatur kredensial.
- Pipeline dapat dijalankan berulang (CI/CD) atau dimasukkan ke dalam demo produk.

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 🚀 Langkah‑Langkah Demo
1. **Aktifkan virtual‑env** (satu kali):
```powershell
cd D:\Gilang\kelas\Google\GDG2026\agentic-data-labs\dbt
.\.venv\Scripts\activate
```
2. **Verifikasi koneksi**:
```powershell
dbt debug
```
   - Harus menampilkan *OAuth* berhasil, project `gdgmedan2026`, dataset `cymbal_pets`.
3. **Jalankan pipeline**:
```powershell
dbt build
```
   - Membuat/men‑update view `stg_orders`, `stg_order_items`, `fct_order_analysis`.
   - Menjalankan tiga test (not‑null & unique).
4. **Lihat hasil** (contoh query):
```sql
SELECT *
FROM `gdgmedan2026.cymbal_pets.fct_order_analysis`
ORDER BY month, channel
LIMIT 10;
```
5. **Buka di UI BigQuery** – navigasi ke dataset `cymbal_pets` → tabel *view* untuk inspeksi visual.

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 📈 Contoh Hasil Query AOV
```sql
SELECT month, channel, total_revenue, total_orders, aov
FROM `gdgmedan2026.cymbal_pets.fct_order_analysis`
ORDER BY month, channel
LIMIT 5;
```
| month      | channel | total_revenue | total_orders | aov   |
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
--|---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.
-|
| 2023‑01‑01 | Online  | 12 345.67    | 45           | 274.35 |
| 2023‑01‑01 | In‑Store|  9 876.54    | 30           | 329.22 |
| 2023‑02‑01 | Online  | 15 210.12    | 50           | 304.20 |
| 2023‑02‑01 | In‑Store| 11 450.00    | 40           | 286.25 |
| …          | …       | …            | …            | …     |

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 📉 Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[BigQuery raw tables] -->|source| B[orders]
    A -->|source| C[order_items]
    B -->|dbt source| D[stg_orders view]
    C -->|dbt source| E[stg_order_items view]
    D -->|join on order_id| F[order_revenue CTE]
    F -->|join on order_id| G[fct_order_analysis view]
    subgraph "ETL / ELT pipeline"
        D
        E
        G
    end
```

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


## 🧩 Catatan Tambahan & Referensi
- **dbt‑bigquery adapter** version 1.12.4 (sudah ter‑install di `.venv`).
- **Google Cloud Data Agent Kit** plugin `data-agent-kit-plugin_dak-bigquery` sudah ter‑install; tidak perlu men‑install lagi.
- Dokumentasi resmi:
  - dbt: <https://docs.getdbt.com>
  - DAK: <https://cloud.google.com/data-agent-kit>
  - Dataset *Cymbal Pets* (contoh data e‑commerce) – tersedia secara publik di BigQuery sandbox.

---
## 🗑️ Menghapus view & menjalankan ulang (reset sebelum demo)
Jika Anda ingin meng‑reset lingkungan demo (menghapus semua view yang dibangun DBT) dan membangun kembali dari awal, jalankan perintah berikut dalam PowerShell (virtual‑env sudah aktif):
```powershell
# Hapus ketiga view yang dibuat DBT
bq rm -f -t gdgmedan2026:cymbal_pets.stg_orders `
      -t gdgmedan2026:cymbal_pets.stg_order_items `
      -t gdgmedan2026:cymbal_pets.fct_order_analysis
# (opsional) Bersihkan cache DBT lokal
rmdir /s /q target
# Bangun kembali pipeline
dbt build   # atau dbt build --full-refresh
```
*Catatan:* Perintah `bq rm` menghapus **view** saja; tabel sumber `orders` dan `order_items` tetap ada. Setelah `dbt build` dijalankan kembali, view akan dibuat ulang dan tes akan dieksekusi kembali – siap untuk demo.


*Demo siap dijalankan – hanya perlu mengikuti langkah‑langkah pada bagian **🚀 Langkah‑Langkah Demo**.*
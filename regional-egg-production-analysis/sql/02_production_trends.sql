/*
PROJECT / PROYEK:
Regional Egg Production Analysis / Analisis Produksi Telur Regional
PRODUCTION TRENDS / TREN PRODUKSI
Database: PostgreSQL

Purpose / Tujuan:
Analyze annual egg production trends in West Java from 2018 to 2025.
Menganalisis tren produksi telur tahunan di Jawa Barat dari 2018 sampai 2025.

Scope / Cakupan:
The main trend analysis uses 2018–2025. The 2026 period is excluded
because full-year coverage has not been confirmed.
Analisis tren utama menggunakan periode 2018–2025. Tahun 2026
dikecualikan karena kelengkapan data satu tahun penuh belum dikonfirmasi.
*/


/* ============================================================
   1. ANNUAL TOTAL PRODUCTION / TOTAL PRODUKSI TAHUNAN

   Logic / Logika:
   - SUM() adds production across all regions and poultry types.
     SUM() menjumlahkan produksi seluruh wilayah dan jenis unggas.
   - GROUP BY tahun produces one total for each year.
     GROUP BY tahun menghasilkan satu total untuk setiap tahun.
   - The result provides the province-wide trend.
     Hasilnya menunjukkan tren produksi tingkat provinsi.
   ============================================================ */

SELECT
    tahun,
    COUNT(*) AS jumlah_catatan,
    ROUND(SUM(jumlah_produksi), 2) AS total_produksi_ton,
    ROUND(AVG(jumlah_produksi), 2) AS rata_rata_produksi_per_catatan
FROM produksi_telur
WHERE tahun BETWEEN 2018 AND 2025
GROUP BY tahun
ORDER BY tahun;


/* ============================================================
   2. ANNUAL PRODUCTION BY POULTRY TYPE
      PRODUKSI TAHUNAN BERDASARKAN JENIS UNGGAS

   Logic / Logika:
   - GROUP BY tahun and jenis_unggas separates each poultry type
     within each year.
     GROUP BY tahun dan jenis_unggas memisahkan setiap jenis unggas
     pada masing-masing tahun.
   - SUM() calculates the annual production for each type.
     SUM() menghitung total produksi tahunan setiap jenis unggas.
   - ORDER BY helps compare the relative scale of poultry types.
     ORDER BY membantu membandingkan skala produksi antarjenis unggas.
   ============================================================ */

SELECT
    tahun,
    jenis_unggas,
    COUNT(*) AS jumlah_wilayah,
    ROUND(SUM(jumlah_produksi), 2) AS total_produksi_ton
FROM produksi_telur
WHERE tahun BETWEEN 2018 AND 2025
GROUP BY
    tahun,
    jenis_unggas
ORDER BY
    tahun,
    total_produksi_ton DESC;


/* ============================================================
   3. POULTRY CONTRIBUTION TO ANNUAL PRODUCTION
      KONTRIBUSI JENIS UNGGAS TERHADAP PRODUKSI TAHUNAN

   Logic / Logika:
   - The CTE calculates total production by year and poultry type.
     CTE menghitung produksi berdasarkan tahun dan jenis unggas.
   - SUM(total_produksi) OVER (PARTITION BY tahun) calculates
     the province-wide annual total without collapsing the rows.
     Window function menghitung total tahunan provinsi tanpa
     menggabungkan baris per jenis unggas.
   - The contribution formula divides each poultry type's
     production by the annual total.
     Rumus kontribusi membagi produksi setiap jenis unggas
     dengan total produksi pada tahun yang sama.
   ============================================================ */

WITH produksi_unggas AS (
    SELECT
        tahun,
        jenis_unggas,
        SUM(jumlah_produksi) AS total_produksi
    FROM produksi_telur
    WHERE tahun BETWEEN 2018 AND 2025
    GROUP BY
        tahun,
        jenis_unggas
),
kontribusi AS (
    SELECT
        tahun,
        jenis_unggas,
        total_produksi,
        SUM(total_produksi) OVER (
            PARTITION BY tahun
        ) AS total_produksi_tahunan
    FROM produksi_unggas
)
SELECT
    tahun,
    jenis_unggas,
    ROUND(total_produksi, 2) AS produksi_ton,
    ROUND(total_produksi_tahunan, 2) AS total_provinsi_ton,
    ROUND(
        total_produksi * 100.0
        / NULLIF(total_produksi_tahunan, 0),
        2
    ) AS kontribusi_persen
FROM kontribusi
ORDER BY
    tahun,
    kontribusi_persen DESC;


/* ============================================================
   4. YEAR-OVER-YEAR PRODUCTION GROWTH BY POULTRY TYPE
      PERTUMBUHAN PRODUKSI TAHUNAN BERDASARKAN JENIS UNGGAS

   Logic / Logika:
   - First aggregate production by year and poultry type.
     Pertama, agregasikan produksi berdasarkan tahun dan jenis unggas.
   - LAG() retrieves the previous year's production for the same
     poultry type.
     LAG() mengambil produksi tahun sebelumnya untuk jenis unggas
     yang sama.
   - PARTITION BY jenis_unggas prevents values from different
     poultry types from mixing.
     PARTITION BY jenis_unggas mencegah data antarjenis unggas
     tercampur.
   - The growth formula compares the current year with the
     previous year. NULLIF prevents division by zero.
     Rumus pertumbuhan membandingkan tahun berjalan dengan tahun
     sebelumnya. NULLIF mencegah pembagian dengan nol.
   ============================================================ */

WITH produksi_tahunan AS (
    SELECT
        tahun,
        jenis_unggas,
        SUM(jumlah_produksi) AS total_produksi
    FROM produksi_telur
    WHERE tahun BETWEEN 2018 AND 2025
    GROUP BY
        tahun,
        jenis_unggas
),
perubahan_tahunan AS (
    SELECT
        tahun,
        jenis_unggas,
        total_produksi,
        LAG(total_produksi) OVER (
            PARTITION BY jenis_unggas
            ORDER BY tahun
        ) AS produksi_tahun_sebelumnya
    FROM produksi_tahunan
)
SELECT
    tahun,
    jenis_unggas,
    ROUND(produksi_tahun_sebelumnya, 2) AS produksi_tahun_sebelumnya,
    ROUND(total_produksi, 2) AS produksi_tahun_ini,
    ROUND(
        total_produksi - produksi_tahun_sebelumnya,
        2
    ) AS perubahan_produksi,
    ROUND(
        (total_produksi - produksi_tahun_sebelumnya)
        * 100.0
        / NULLIF(produksi_tahun_sebelumnya, 0),
        2
    ) AS pertumbuhan_persen
FROM perubahan_tahunan
ORDER BY
    jenis_unggas,
    tahun;


/*
KEY FINDINGS / TEMUAN UTAMA (2018–2025):

ENGLISH:
- Total annual production increased from 236,862.63 tons in 2018
  to 844,282.68 tons in 2025.
- Laying hens (ayam ras petelur) became increasingly dominant.
  Their contribution rose from 63.81% in 2018 to 87.64% in 2025.
- Duck (itik) contribution declined from 26.37% in 2018 to 5.66%
  in 2025.
- Total production experienced a temporary decline in 2023
  compared with 2022, then increased again in 2024 and 2025.
- Between 2018 and 2025, laying-hen production increased from
  151,144.25 to 739,963.32 tons.
- The annual growth calculation uses LAG() to compare each
  poultry type with its own previous-year production.

BAHASA INDONESIA:
- Total produksi tahunan meningkat dari 236.862,63 ton pada 2018
  menjadi 844.282,68 ton pada 2025.
- Ayam ras petelur semakin mendominasi komposisi produksi.
  Kontribusinya meningkat dari 63,81% pada 2018 menjadi 87,64%
  pada 2025.
- Kontribusi itik menurun dari 26,37% pada 2018 menjadi 5,66%
  pada 2025.
- Total produksi sempat mengalami penurunan pada 2023 dibandingkan
  2022, kemudian kembali meningkat pada 2024 dan 2025.
- Selama 2018–2025, produksi ayam ras petelur meningkat dari
  151.144,25 ton menjadi 739.963,32 ton.
- Perhitungan pertumbuhan tahunan menggunakan LAG() untuk
  membandingkan produksi setiap jenis unggas dengan produksinya
  pada tahun sebelumnya.

INTERPRETATION NOTES / CATATAN INTERPRETASI:
- A rising production share does not by itself explain why
  production changed.
  Kenaikan pangsa produksi tidak dengan sendirinya menjelaskan
  penyebab perubahan produksi.
- These results describe production patterns, not demand,
  consumption, distribution, or profitability.
  Hasil ini menggambarkan pola produksi, bukan permintaan,
  konsumsi, distribusi, atau profitabilitas.
- The 2026 period is excluded until its coverage is verified.
  Tahun 2026 dikecualikan sampai kelengkapan periodenya diverifikasi.
*/
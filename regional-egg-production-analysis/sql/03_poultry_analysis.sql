/*
PROJECT / PROYEK:
Regional Egg Production Analysis / Analisis Produksi Telur Regional
POULTRY TYPE ANALYSIS / ANALISIS JENIS UNGGAS
Database: PostgreSQL

Purpose / Tujuan:
Analyze production levels, contribution, changes, and zero-production
records across poultry types in West Java.
Menganalisis tingkat produksi, kontribusi, perubahan, dan catatan
produksi nol pada setiap jenis unggas di Jawa Barat.

Main comparison / Perbandingan utama:
2023 versus 2025. The 2026 period is excluded from the main comparison
because full-year coverage has not been confirmed.
2023 dibandingkan 2025. Tahun 2026 dikecualikan dari perbandingan utama
karena kelengkapan data satu tahun penuh belum dikonfirmasi.
*/


/* ============================================================
   1. PRODUCTION BY POULTRY TYPE IN 2023 AND 2025
      PRODUKSI BERDASARKAN JENIS UNGGAS PADA 2023 DAN 2025

   Logic / Logika:
   - WHERE selects the two comparison years.
     WHERE memilih dua tahun pembanding.
   - GROUP BY jenis_unggas aggregates records for each type.
     GROUP BY jenis_unggas menggabungkan catatan untuk setiap jenis.
   - SUM() calculates total production for each type and year.
     SUM() menghitung total produksi setiap jenis pada masing-masing tahun.
   ============================================================ */

SELECT
    tahun,
    jenis_unggas,
    COUNT(*) AS jumlah_catatan,
    ROUND(SUM(jumlah_produksi), 2) AS total_produksi_ton
FROM produksi_telur
WHERE tahun IN (2023, 2025)
GROUP BY tahun, jenis_unggas
ORDER BY jenis_unggas, tahun;


/* ============================================================
   2. ABSOLUTE AND PERCENTAGE CHANGE BY POULTRY TYPE
      PERUBAHAN VOLUME DAN PERSENTASE BERDASARKAN JENIS UNGGAS

   Logic / Logika:
   - Conditional aggregation places 2023 and 2025 values
     in separate columns.
     Agregasi bersyarat menempatkan nilai 2023 dan 2025
     ke dalam kolom yang berbeda.
   - The difference shows net production change.
     Selisih menunjukkan perubahan bersih produksi.
   - NULLIF protects the percentage calculation if the baseline is zero.
     NULLIF melindungi perhitungan persentase jika nilai dasar nol.
   ============================================================ */

WITH produksi_perbandingan AS (
    SELECT
        jenis_unggas,
        SUM(CASE WHEN tahun = 2023 THEN jumlah_produksi ELSE 0 END)
            AS produksi_2023,
        SUM(CASE WHEN tahun = 2025 THEN jumlah_produksi ELSE 0 END)
            AS produksi_2025
    FROM produksi_telur
    WHERE tahun IN (2023, 2025)
    GROUP BY jenis_unggas
)
SELECT
    jenis_unggas,
    ROUND(produksi_2023, 2) AS produksi_2023_ton,
    ROUND(produksi_2025, 2) AS produksi_2025_ton,
    ROUND(produksi_2025 - produksi_2023, 2) AS perubahan_ton,
    ROUND(
        (produksi_2025 - produksi_2023) * 100.0
        / NULLIF(produksi_2023, 0),
        2
    ) AS perubahan_persen
FROM produksi_perbandingan
ORDER BY perubahan_ton DESC;


/* ============================================================
   3. PRODUCTION SHARE BY POULTRY TYPE
      PANGSA PRODUKSI BERDASARKAN JENIS UNGGAS

   Logic / Logika:
   - First calculate production by year and poultry type.
     Hitung terlebih dahulu produksi per tahun dan jenis unggas.
   - SUM() OVER (PARTITION BY tahun) calculates the annual
     provincial total while retaining each poultry type row.
     SUM() OVER (PARTITION BY tahun) menghitung total provinsi
     per tahun tanpa menghilangkan baris setiap jenis unggas.
   - Divide each type's production by the annual total to obtain
     its production share.
     Bagi produksi setiap jenis dengan total tahunan untuk memperoleh
     pangsa produksinya.
   ============================================================ */

WITH produksi_jenis AS (
    SELECT
        tahun,
        jenis_unggas,
        SUM(jumlah_produksi) AS produksi_jenis
    FROM produksi_telur
    WHERE tahun IN (2023, 2025)
    GROUP BY tahun, jenis_unggas
),
total_tahunan AS (
    SELECT
        tahun,
        jenis_unggas,
        produksi_jenis,
        SUM(produksi_jenis) OVER (PARTITION BY tahun) AS total_provinsi
    FROM produksi_jenis
)
SELECT
    tahun,
    jenis_unggas,
    ROUND(produksi_jenis, 2) AS produksi_ton,
    ROUND(
        produksi_jenis * 100.0 / NULLIF(total_provinsi, 0),
        2
    ) AS pangsa_produksi_persen
FROM total_tahunan
ORDER BY tahun, pangsa_produksi_persen DESC;


/* ============================================================
   4. ZERO-PRODUCTION RECORDS BY POULTRY TYPE
      CATATAN PRODUKSI NOL BERDASARKAN JENIS UNGGAS

   Logic / Logika:
   - COUNT(*) counts all records for each poultry type.
     COUNT(*) menghitung seluruh catatan untuk setiap jenis unggas.
   - FILTER counts only records where production equals zero.
     FILTER menghitung hanya catatan dengan produksi sama dengan nol.
   - The percentage shows the frequency of zero values per type.
     Persentase menunjukkan frekuensi nilai nol pada setiap jenis.
   - Zero production is not automatically classified as missing data.
     Produksi nol tidak otomatis dikategorikan sebagai data hilang.
   ============================================================ */

SELECT
    jenis_unggas,
    COUNT(*) AS total_catatan,
    COUNT(*) FILTER (WHERE jumlah_produksi = 0) AS jumlah_produksi_nol,
    ROUND(
        COUNT(*) FILTER (WHERE jumlah_produksi = 0) * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS persentase_produksi_nol
FROM produksi_telur
WHERE tahun BETWEEN 2018 AND 2026
GROUP BY jenis_unggas
ORDER BY jumlah_produksi_nol DESC;


/* ============================================================
   5. ZERO-PRODUCTION RECORDS BY YEAR AND POULTRY TYPE
      CATATAN PRODUKSI NOL BERDASARKAN TAHUN DAN JENIS UNGGAS

   Logic / Logika:
   - GROUP BY year and poultry type reveals when zero values occur.
     GROUP BY tahun dan jenis unggas memperlihatkan kapan nilai nol muncul.
   - HAVING keeps groups with at least one zero-production record.
     HAVING mempertahankan kelompok yang memiliki setidaknya satu
     catatan produksi nol.
   - This helps distinguish recurring patterns from isolated cases.
     Analisis ini membantu membedakan pola berulang dari kasus terpisah.
   ============================================================ */

SELECT
    tahun,
    jenis_unggas,
    COUNT(*) AS total_catatan,
    COUNT(*) FILTER (WHERE jumlah_produksi = 0) AS jumlah_produksi_nol
FROM produksi_telur
WHERE tahun BETWEEN 2018 AND 2026
GROUP BY tahun, jenis_unggas
HAVING COUNT(*) FILTER (WHERE jumlah_produksi = 0) > 0
ORDER BY tahun, jumlah_produksi_nol DESC, jenis_unggas;


/*
KEY FINDINGS / TEMUAN UTAMA:

ENGLISH:
- Between 2023 and 2025, total production increased by 44,546.71 tons.
- Laying hens (ayam ras petelur) recorded the largest increase,
  rising from 679,710.13 tons in 2023 to 739,963.32 tons in 2025,
  a net increase of 60,253.19 tons.
- Local chicken (ayam lokal) recorded the largest decline,
  decreasing from 58,747.72 tons in 2023 to 45,652.10 tons in 2025,
  a net decrease of 13,095.62 tons.
- Across the 2018–2026 dataset, 172 of 1,215 records have
  zero production. Of those, 159 (92.44%) are from Manila duck
  (itik manila) and quail (puyuh) combined.
- Zero values may represent actual zero production and should not
  automatically be treated as missing observations.

BAHASA INDONESIA:
- Pada periode 2023–2025, total produksi meningkat sebesar 44.546,71 ton.
- Ayam ras petelur mencatat kenaikan terbesar, dari 679.710,13 ton
  pada 2023 menjadi 739.963,32 ton pada 2025, atau meningkat bersih
  sebesar 60.253,19 ton.
- Ayam lokal mencatat penurunan terbesar, dari 58.747,72 ton
  pada 2023 menjadi 45.652,10 ton pada 2025, atau turun bersih
  sebesar 13.095,62 ton.
- Dari seluruh dataset 2018–2026, terdapat 172 dari 1.215 catatan
  dengan produksi nol. Sebanyak 159 catatan (92,44%) berasal dari
  gabungan itik manila dan puyuh.
- Nilai nol mungkin menunjukkan produksi yang memang nol dan tidak
  boleh otomatis dianggap sebagai observasi yang hilang.

BUSINESS INTERPRETATION / INTERPRETASI BISNIS:
- The production mix is heavily influenced by laying hens.
  Komposisi produksi sangat dipengaruhi oleh ayam ras petelur.
- The decline in local chicken production deserves further regional
  investigation before drawing operational conclusions.
  Penurunan produksi ayam lokal perlu ditelusuri lebih lanjut
  berdasarkan wilayah sebelum menarik kesimpulan operasional.
- Zero-production patterns may affect comparisons between poultry
  types and should be disclosed.
  Pola produksi nol dapat memengaruhi perbandingan antarjenis unggas
  dan perlu dijelaskan dalam analisis.

LIMITATIONS / KETERBATASAN:
- These queries describe recorded production, not demand, prices,
  farm costs, or profitability.
  Query ini menggambarkan produksi yang tercatat, bukan permintaan,
  harga, biaya peternakan, atau profitabilitas.
- The 2018–2026 zero-value profile is descriptive. The 2026 period
  should not be interpreted as a complete year until verified.
  Profil nilai nol 2018–2026 bersifat deskriptif. Tahun 2026
  tidak boleh ditafsirkan sebagai satu tahun penuh sebelum diverifikasi.
*/
/*
PROJECT / PROYEK:
Regional Egg Production Analysis / Analisis Produksi Telur Regional
REGIONAL ANALYSIS / ANALISIS WILAYAH
Database: PostgreSQL

Purpose / Tujuan:
Evaluate egg production across regencies and cities in West Java,
identify leading and changing regions, and compare regional performance.
Mengevaluasi produksi telur di seluruh kabupaten/kota di Jawa Barat,
mengidentifikasi wilayah dengan produksi tertinggi dan perubahan terbesar,
serta membandingkan kinerja antarwilayah.

Main comparison / Perbandingan utama:
2023 versus 2025. The 2026 period is excluded from the main comparison
because full-year coverage has not been confirmed.
2023 dibandingkan 2025. Tahun 2026 dikecualikan dari perbandingan utama
karena kelengkapan data satu tahun penuh belum dikonfirmasi.

Tables / Tabel:
- produksi_telur: production records / catatan produksi
- ref_wilayah: regional reference / referensi wilayah
*/


/* ============================================================
   1. ANNUAL PRODUCTION BY REGENCY/CITY
      PRODUKSI TAHUNAN BERDASARKAN KABUPATEN/KOTA

   Logic / Logika:
   - JOIN connects production records with regional names using
     kode_kabupaten_kota.
     JOIN menghubungkan catatan produksi dengan nama wilayah
     menggunakan kode_kabupaten_kota.
   - GROUP BY year and region calculates one regional total
     for each year.
     GROUP BY tahun dan wilayah menghitung satu total produksi
     untuk setiap wilayah pada setiap tahun.
   - This provides the base table for regional comparisons.
     Hasil ini menjadi dasar untuk perbandingan antarwilayah.
   ============================================================ */

SELECT
    p.tahun,
    w.nama_kabupaten_kota,
    COUNT(*) AS jumlah_catatan,
    ROUND(SUM(p.jumlah_produksi), 2) AS total_produksi_ton
FROM produksi_telur AS p
JOIN ref_wilayah AS w
    ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
WHERE p.tahun BETWEEN 2018 AND 2025
GROUP BY
    p.tahun,
    w.nama_kabupaten_kota
ORDER BY
    p.tahun,
    total_produksi_ton DESC;


/* ============================================================
   2. TOP 10 REGIONS BY PRODUCTION IN 2025
      10 WILAYAH DENGAN PRODUKSI TERTINGGI PADA 2025

   Logic / Logika:
   - WHERE limits the analysis to 2025.
     WHERE membatasi analisis pada tahun 2025.
   - SUM() calculates total production for each region.
     SUM() menghitung total produksi setiap wilayah.
   - ORDER BY DESC places the highest production first.
     ORDER BY DESC menempatkan produksi tertinggi di urutan pertama.
   - LIMIT 10 returns the ten leading regions.
     LIMIT 10 menampilkan sepuluh wilayah teratas.
   ============================================================ */

SELECT
    w.nama_kabupaten_kota,
    ROUND(SUM(p.jumlah_produksi), 2) AS total_produksi_ton
FROM produksi_telur AS p
JOIN ref_wilayah AS w
    ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
WHERE p.tahun = 2025
GROUP BY w.nama_kabupaten_kota
ORDER BY total_produksi_ton DESC
LIMIT 10;


/* ============================================================
   3. REGIONAL PRODUCTION CHANGE: 2023 VS 2025
      PERUBAHAN PRODUKSI WILAYAH: 2023 VS 2025

   Logic / Logika:
   - Conditional aggregation creates separate 2023 and 2025
     production values for each region.
     Agregasi bersyarat membuat nilai produksi 2023 dan 2025
     dalam kolom terpisah untuk setiap wilayah.
   - The absolute difference measures the net change in tons.
     Selisih absolut mengukur perubahan bersih dalam satuan ton.
   - The percentage change compares the difference with the
     2023 baseline.
     Persentase perubahan membandingkan selisih dengan nilai dasar 2023.
   - NULLIF prevents division by zero.
     NULLIF mencegah pembagian dengan nol.
   ============================================================ */

WITH produksi_wilayah AS (
    SELECT
        w.kode_kabupaten_kota,
        w.nama_kabupaten_kota,
        SUM(
            CASE WHEN p.tahun = 2023
                 THEN p.jumlah_produksi ELSE 0 END
        ) AS produksi_2023,
        SUM(
            CASE WHEN p.tahun = 2025
                 THEN p.jumlah_produksi ELSE 0 END
        ) AS produksi_2025
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun IN (2023, 2025)
    GROUP BY
        w.kode_kabupaten_kota,
        w.nama_kabupaten_kota
)
SELECT
    nama_kabupaten_kota,
    ROUND(produksi_2023, 2) AS produksi_2023_ton,
    ROUND(produksi_2025, 2) AS produksi_2025_ton,
    ROUND(produksi_2025 - produksi_2023, 2) AS perubahan_ton,
    ROUND(
        (produksi_2025 - produksi_2023) * 100.0
        / NULLIF(produksi_2023, 0),
        2
    ) AS perubahan_persen
FROM produksi_wilayah
ORDER BY perubahan_ton DESC;


/* ============================================================
   4. REGIONS WITH THE LARGEST INCREASE
      WILAYAH DENGAN KENAIKAN PRODUKSI TERBESAR

   Logic / Logika:
   - Reuse the regional comparison calculation.
     Gunakan kembali perhitungan perbandingan antarwilayah.
   - ORDER BY change DESC ranks the strongest absolute increases.
     ORDER BY perubahan DESC mengurutkan kenaikan absolut terbesar.
   - LIMIT 5 highlights the five regions with the largest gains.
     LIMIT 5 menampilkan lima wilayah dengan kenaikan terbesar.
   ============================================================ */

WITH produksi_wilayah AS (
    SELECT
        w.nama_kabupaten_kota,
        SUM(CASE WHEN p.tahun = 2023 THEN p.jumlah_produksi ELSE 0 END)
            AS produksi_2023,
        SUM(CASE WHEN p.tahun = 2025 THEN p.jumlah_produksi ELSE 0 END)
            AS produksi_2025
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun IN (2023, 2025)
    GROUP BY w.nama_kabupaten_kota
)
SELECT
    nama_kabupaten_kota,
    ROUND(produksi_2023, 2) AS produksi_2023_ton,
    ROUND(produksi_2025, 2) AS produksi_2025_ton,
    ROUND(produksi_2025 - produksi_2023, 2) AS kenaikan_ton
FROM produksi_wilayah
ORDER BY kenaikan_ton DESC
LIMIT 5;


/* ============================================================
   5. REGIONS WITH THE LARGEST DECLINE
      WILAYAH DENGAN PENURUNAN PRODUKSI TERBESAR

   Logic / Logika:
   - Use the same regional comparison baseline.
     Gunakan dasar perbandingan wilayah yang sama.
   - ORDER BY change ASC places the largest negative changes first.
     ORDER BY perubahan ASC menempatkan penurunan terbesar di urutan awal.
   - LIMIT 5 identifies regions requiring closer investigation.
     LIMIT 5 mengidentifikasi wilayah yang perlu ditelusuri lebih lanjut.
   ============================================================ */

WITH produksi_wilayah AS (
    SELECT
        w.nama_kabupaten_kota,
        SUM(CASE WHEN p.tahun = 2023 THEN p.jumlah_produksi ELSE 0 END)
            AS produksi_2023,
        SUM(CASE WHEN p.tahun = 2025 THEN p.jumlah_produksi ELSE 0 END)
            AS produksi_2025
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun IN (2023, 2025)
    GROUP BY w.nama_kabupaten_kota
)
SELECT
    nama_kabupaten_kota,
    ROUND(produksi_2023, 2) AS produksi_2023_ton,
    ROUND(produksi_2025, 2) AS produksi_2025_ton,
    ROUND(produksi_2025 - produksi_2023, 2) AS penurunan_ton
FROM produksi_wilayah
ORDER BY penurunan_ton ASC
LIMIT 5;


/*
KEY FINDINGS / TEMUAN UTAMA (2023–2025):

ENGLISH:
- West Java's total egg production increased from 799,735.97 tons
  in 2023 to 844,282.68 tons in 2025, a net increase of 44,546.71 tons.
- Bogor Regency recorded the largest regional increase:
  +108,606.20 tons, from 231,794.26 tons to 340,400.46 tons.
- Tasikmalaya Regency recorded the largest regional decline:
  -39,854.25 tons, from 52,687.25 tons to 12,833.00 tons.
- The regional results show that provincial growth was not evenly
  distributed across all regencies and cities.
- Regional production totals should be interpreted alongside
  poultry-type composition and data-quality checks.

BAHASA INDONESIA:
- Total produksi telur Jawa Barat meningkat dari 799.735,97 ton
  pada 2023 menjadi 844.282,68 ton pada 2025, atau naik bersih
  sebesar 44.546,71 ton.
- Kabupaten Bogor mencatat kenaikan produksi wilayah terbesar:
  +108.606,20 ton, dari 231.794,26 ton menjadi 340.400,46 ton.
- Kabupaten Tasikmalaya mencatat penurunan produksi wilayah terbesar:
  -39.854,25 ton, dari 52.687,25 ton menjadi 12.833,00 ton.
- Hasil analisis menunjukkan bahwa pertumbuhan tingkat provinsi
  tidak tersebar secara merata di seluruh kabupaten/kota.
- Total produksi wilayah perlu ditafsirkan bersama komposisi jenis
  unggas dan pemeriksaan kualitas data.

BUSINESS INTERPRETATION / INTERPRETASI BISNIS:
- Bogor Regency is a key contributor to the province-wide production
  increase and merits closer analysis by poultry type.
  Kabupaten Bogor menjadi kontributor penting terhadap kenaikan
  produksi provinsi dan perlu dianalisis lebih lanjut berdasarkan
  jenis unggas.
- The sharp decline in Tasikmalaya Regency warrants validation
  against source records and a more detailed poultry-level breakdown.
  Penurunan tajam di Kabupaten Tasikmalaya perlu divalidasi terhadap
  catatan sumber dan ditelusuri lebih lanjut berdasarkan jenis unggas.
- A regional increase or decline alone does not establish its cause.
  Kenaikan atau penurunan produksi wilayah saja belum menjelaskan
  penyebab terjadinya perubahan tersebut.

LIMITATIONS / KETERBATASAN:
- The analysis measures recorded production volume, not regional
  demand, prices, farm capacity, or profitability.
  Analisis mengukur volume produksi yang tercatat, bukan permintaan
  wilayah, harga, kapasitas peternakan, atau profitabilitas.
- Changes are compared in absolute tons. Percentage changes should
  also be considered when comparing regions with different baselines.
  Perubahan dibandingkan dalam satuan ton. Persentase perubahan juga
  perlu dipertimbangkan saat membandingkan wilayah dengan nilai dasar
  yang berbeda.
- The 2026 period is excluded from the main comparison until its
  full-year coverage is confirmed.
  Tahun 2026 dikecualikan dari perbandingan utama sampai kelengkapan
  data satu tahun penuh dikonfirmasi.
*/
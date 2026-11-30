/*
PROJECT / PROYEK:
Regional Egg Production Analysis / Analisis Produksi Telur Regional
VALIDATION AND EXECUTIVE SUMMARY / VALIDASI DAN RINGKASAN EKSEKUTIF
Database: PostgreSQL

Purpose / Tujuan:
Validate key calculations, reconcile production changes, and consolidate
the findings into an executive summary.
Memvalidasi perhitungan utama, merekonsiliasi perubahan produksi,
dan merangkum temuan menjadi ringkasan eksekutif.

Main comparison / Perbandingan utama:
2023 versus 2025. The 2026 period is excluded from the main comparison
because full-year coverage has not been confirmed.
2023 dibandingkan 2025. Tahun 2026 dikecualikan dari perbandingan utama
karena kelengkapan data satu tahun penuh belum dikonfirmasi.
*/


/* ============================================================
   1. VALIDATE RECORD COUNTS AND UNIQUE REGION-POULTRY KEYS
      VALIDASI JUMLAH CATATAN DAN KUNCI WILAYAH-JENIS UNGGAS

   Logic / Logika:
   - COUNT(*) counts source records for each year.
     COUNT(*) menghitung catatan sumber untuk setiap tahun.
   - COUNT(DISTINCT (...)) counts unique region-poultry combinations.
     COUNT(DISTINCT (...)) menghitung kombinasi wilayah-unggas yang unik.
   - A difference can indicate duplicate combinations within a year.
     Selisih dapat mengindikasikan kombinasi yang terduplikasi dalam tahun.
   ============================================================ */

SELECT
    tahun,
    COUNT(*) AS jumlah_catatan,
    COUNT(DISTINCT (kode_kabupaten_kota, jenis_unggas))
        AS kombinasi_wilayah_unggas_unik,
    COUNT(*) - COUNT(DISTINCT (kode_kabupaten_kota, jenis_unggas))
        AS selisih_potensi_duplikasi
FROM produksi_telur
WHERE tahun BETWEEN 2018 AND 2026
GROUP BY tahun
ORDER BY tahun;


/* ============================================================
   2. VALIDATE NULL, NEGATIVE, AND ZERO VALUES
      VALIDASI NILAI NULL, NEGATIF, DAN NOL

   Logic / Logika:
   - FILTER counts records that match each condition.
     FILTER menghitung catatan yang memenuhi setiap kondisi.
   - NULL, negative, and zero values are reported separately.
     Nilai NULL, negatif, dan nol dilaporkan secara terpisah.
   - Zero production is not automatically considered an error.
     Produksi nol tidak otomatis dianggap sebagai kesalahan.
   ============================================================ */

SELECT
    COUNT(*) AS total_catatan,
    COUNT(*) FILTER (WHERE kode_kabupaten_kota IS NULL)
        AS kode_wilayah_null,
    COUNT(*) FILTER (WHERE jenis_unggas IS NULL)
        AS jenis_unggas_null,
    COUNT(*) FILTER (WHERE jumlah_produksi IS NULL)
        AS produksi_null,
    COUNT(*) FILTER (WHERE jumlah_produksi < 0)
        AS produksi_negatif,
    COUNT(*) FILTER (WHERE jumlah_produksi = 0)
        AS produksi_nol
FROM produksi_telur;


/* ============================================================
   3. RECONCILE PROVINCIAL TOTAL WITH REGIONAL TOTALS
      REKONSILIASI TOTAL PROVINSI DENGAN TOTAL WILAYAH

   Logic / Logika:
   - The first CTE calculates provincial totals directly.
     CTE pertama menghitung total provinsi secara langsung.
   - The second CTE calculates totals through the regional reference.
     CTE kedua menghitung total melalui referensi wilayah.
   - FULL OUTER JOIN retains years present on either side.
     FULL OUTER JOIN mempertahankan tahun yang muncul di salah satu sisi.
   - A zero difference indicates that both calculation paths agree.
     Selisih nol menunjukkan kedua jalur perhitungan menghasilkan nilai sama.
   ============================================================ */

WITH total_langsung AS (
    SELECT
        tahun,
        SUM(jumlah_produksi) AS total_provinsi_langsung
    FROM produksi_telur
    WHERE tahun BETWEEN 2018 AND 2025
    GROUP BY tahun
),
total_wilayah AS (
    SELECT
        p.tahun,
        SUM(p.jumlah_produksi) AS total_dari_wilayah
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun BETWEEN 2018 AND 2025
    GROUP BY p.tahun
)
SELECT
    COALESCE(td.tahun, tw.tahun) AS tahun,
    ROUND(td.total_provinsi_langsung, 2) AS total_provinsi_langsung,
    ROUND(tw.total_dari_wilayah, 2) AS total_dari_wilayah,
    ROUND(
        td.total_provinsi_langsung - tw.total_dari_wilayah,
        2
    ) AS selisih_rekonsiliasi
FROM total_langsung AS td
FULL OUTER JOIN total_wilayah AS tw
    ON td.tahun = tw.tahun
ORDER BY tahun;


/* ============================================================
   4. RECONCILE INCREASES, DECLINES, AND NET CHANGE
      REKONSILIASI KENAIKAN, PENURUNAN, DAN PERUBAHAN BERSIH
      BY REGION-POULTRY COMBINATION / BERDASARKAN KOMBINASI WILAYAH-UNGGAS
      2023 VS 2025

   Logic / Logika:
   - Aggregate each region-poultry combination for both years.
     Agregasikan setiap kombinasi wilayah-unggas untuk kedua tahun.
   - Calculate each combination's production change.
     Hitung perubahan produksi setiap kombinasi.
   - FILTER separates increases from declines.
     FILTER memisahkan kenaikan dari penurunan.
   - Total increases plus total declines should reconcile to net change.
     Total kenaikan ditambah total penurunan seharusnya sama dengan
     perubahan bersih.
   ============================================================ */

WITH produksi_kombinasi AS (
    SELECT
        kode_kabupaten_kota,
        jenis_unggas,
        SUM(CASE WHEN tahun = 2023 THEN jumlah_produksi ELSE 0 END)
            AS produksi_2023,
        SUM(CASE WHEN tahun = 2025 THEN jumlah_produksi ELSE 0 END)
            AS produksi_2025
    FROM produksi_telur
    WHERE tahun IN (2023, 2025)
    GROUP BY kode_kabupaten_kota, jenis_unggas
),
perubahan AS (
    SELECT
        kode_kabupaten_kota,
        jenis_unggas,
        produksi_2023,
        produksi_2025,
        produksi_2025 - produksi_2023 AS perubahan_ton
    FROM produksi_kombinasi
)
SELECT
    COUNT(*) AS jumlah_kombinasi,
    COUNT(*) FILTER (
        WHERE produksi_2023 IS NOT NULL AND produksi_2025 IS NOT NULL
    ) AS kombinasi_tercatat,
    ROUND(SUM(produksi_2023), 2) AS total_2023_ton,
    ROUND(SUM(produksi_2025), 2) AS total_2025_ton,
    ROUND(
        SUM(perubahan_ton) FILTER (WHERE perubahan_ton > 0),
        2
    ) AS total_kenaikan_ton,
    ROUND(
        SUM(perubahan_ton) FILTER (WHERE perubahan_ton < 0),
        2
    ) AS total_penurunan_ton,
    ROUND(SUM(perubahan_ton), 2) AS perubahan_bersih_ton
FROM perubahan;


/* ============================================================
   5. CHECK WHETHER EACH REGION-POULTRY COMBINATION EXISTS
      IN BOTH COMPARISON YEARS
      PERIKSA KETERSEDIAAN SETIAP KOMBINASI WILAYAH-UNGGAS
      PADA KEDUA TAHUN PEMBANDING

   Logic / Logika:
   - Build the list of combinations found in either year.
     Buat daftar kombinasi yang ditemukan pada salah satu tahun.
   - LEFT JOIN checks whether a matching record exists in each year.
     LEFT JOIN memeriksa apakah catatan yang cocok tersedia pada tiap tahun.
   - Missing records are flagged separately from recorded zero values.
     Catatan yang tidak tersedia ditandai terpisah dari nilai nol yang tercatat.
   ============================================================ */

WITH kombinasi AS (
    SELECT DISTINCT
        kode_kabupaten_kota,
        jenis_unggas
    FROM produksi_telur
    WHERE tahun IN (2023, 2025)
),
pasangan_tahun AS (
    SELECT
        k.kode_kabupaten_kota,
        k.jenis_unggas,
        p23.id AS id_2023,
        p25.id AS id_2025
    FROM kombinasi AS k
    LEFT JOIN produksi_telur AS p23
        ON k.kode_kabupaten_kota = p23.kode_kabupaten_kota
       AND k.jenis_unggas = p23.jenis_unggas
       AND p23.tahun = 2023
    LEFT JOIN produksi_telur AS p25
        ON k.kode_kabupaten_kota = p25.kode_kabupaten_kota
       AND k.jenis_unggas = p25.jenis_unggas
       AND p25.tahun = 2025
)
SELECT
    COUNT(*) AS total_kombinasi,
    COUNT(*) FILTER (
        WHERE id_2023 IS NOT NULL AND id_2025 IS NOT NULL
    ) AS tersedia_di_kedua_tahun,
    COUNT(*) FILTER (
        WHERE id_2023 IS NULL OR id_2025 IS NULL
    ) AS tidak_lengkap_di_kedua_tahun
FROM pasangan_tahun;


/* ============================================================
   6. EXECUTIVE SUMMARY: PROVINCIAL AND REGIONAL CHANGE
      RINGKASAN EKSEKUTIF: PERUBAHAN PROVINSI DAN WILAYAH

   Logic / Logika:
   - Calculate province-wide production totals for both years.
     Hitung total produksi provinsi untuk kedua tahun.
   - Calculate production change for each region.
     Hitung perubahan produksi untuk setiap wilayah.
   - Select the largest regional increase and decline separately.
     Pilih kenaikan dan penurunan wilayah terbesar secara terpisah.
   - UNION ALL combines the indicators into one compact result.
     UNION ALL menggabungkan indikator menjadi satu hasil ringkas.
   ============================================================ */

WITH total_provinsi AS (
    SELECT
        SUM(CASE WHEN tahun = 2023 THEN jumlah_produksi ELSE 0 END)
            AS produksi_2023,
        SUM(CASE WHEN tahun = 2025 THEN jumlah_produksi ELSE 0 END)
            AS produksi_2025
    FROM produksi_telur
    WHERE tahun IN (2023, 2025)
),
produksi_wilayah AS (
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
),
perubahan_wilayah AS (
    SELECT
        nama_kabupaten_kota,
        produksi_2023,
        produksi_2025,
        produksi_2025 - produksi_2023 AS perubahan_ton
    FROM produksi_wilayah
),
indikator AS (
    SELECT
        'TOTAL_PRODUKSI'::text AS indikator,
        'JAWA BARAT'::text AS kategori,
        produksi_2023 AS nilai_2023,
        produksi_2025 AS nilai_2025,
        produksi_2025 - produksi_2023 AS perubahan
    FROM total_provinsi
    UNION ALL
    SELECT
        'KENAIKAN_TERBESAR',
        nama_kabupaten_kota,
        produksi_2023,
        produksi_2025,
        perubahan_ton
    FROM (
        SELECT *
        FROM perubahan_wilayah
        ORDER BY perubahan_ton DESC
        LIMIT 1
    ) AS wilayah_naik
    UNION ALL
    SELECT
        'PENURUNAN_TERBESAR',
        nama_kabupaten_kota,
        produksi_2023,
        produksi_2025,
        perubahan_ton
    FROM (
        SELECT *
        FROM perubahan_wilayah
        ORDER BY perubahan_ton ASC
        LIMIT 1
    ) AS wilayah_turun
)
SELECT
    indikator,
    kategori,
    ROUND(nilai_2023, 2) AS nilai_2023_ton,
    ROUND(nilai_2025, 2) AS nilai_2025_ton,
    ROUND(perubahan, 2) AS perubahan_ton
FROM indikator
ORDER BY
    CASE indikator
        WHEN 'TOTAL_PRODUKSI' THEN 1
        WHEN 'KENAIKAN_TERBESAR' THEN 2
        WHEN 'PENURUNAN_TERBESAR' THEN 3
        ELSE 4
    END;


/*
EXECUTIVE SUMMARY / RINGKASAN EKSEKUTIF
Comparison period / Periode perbandingan: 2023–2025

ENGLISH:
1. Provincial production:
   Recorded egg production in West Java increased from 799,735.97 tons
   in 2023 to 844,282.68 tons in 2025. The net increase was 44,546.71
   tons, or approximately 5.57%.

2. Poultry type:
   Laying hens (ayam ras petelur) recorded the largest increase,
   adding 60,253.19 tons. Local chicken (ayam lokal) recorded the
   largest decline among poultry types, decreasing by 13,095.62 tons.

3. Regional performance:
   Bogor Regency recorded the largest regional increase
   (+108,606.20 tons). Tasikmalaya Regency recorded the largest
   regional decline (-39,854.25 tons).

4. Production concentration:
   The top-five regional concentration ratio (CR5) increased
   from 55.56% in 2018 to 78.52% in 2025.

5. Data quality:
   The dataset contains 1,215 records across 2018–2026, covering
   27 regions and five poultry types. Previous quality checks found
   no null production values, negative production values, or duplicate
   region-poultry-year keys. There were 172 zero-production records,
   which require contextual interpretation.

BAHASA INDONESIA:
1. Produksi provinsi:
   Produksi telur Jawa Barat yang tercatat meningkat dari 799.735,97 ton
   pada 2023 menjadi 844.282,68 ton pada 2025. Kenaikan bersih mencapai
   44.546,71 ton atau sekitar 5,57%.

2. Jenis unggas:
   Ayam ras petelur mencatat kenaikan terbesar, yaitu 60.253,19 ton.
   Ayam lokal mencatat penurunan terbesar di antara jenis unggas,
   yaitu sebesar 13.095,62 ton.

3. Kinerja wilayah:
   Kabupaten Bogor mencatat kenaikan wilayah terbesar
   (+108.606,20 ton). Kabupaten Tasikmalaya mencatat penurunan
   wilayah terbesar (-39.854,25 ton).

4. Konsentrasi produksi:
   Rasio konsentrasi lima wilayah terbesar (CR5) meningkat
   dari 55,56% pada 2018 menjadi 78,52% pada 2025.

5. Kualitas data:
   Dataset berisi 1.215 catatan pada periode 2018–2026,
   mencakup 27 wilayah dan lima jenis unggas. Pemeriksaan kualitas
   sebelumnya tidak menemukan nilai produksi NULL, nilai produksi
   negatif, maupun duplikasi kunci wilayah-jenis unggas-tahun.
   Terdapat 172 catatan produksi nol yang perlu ditafsirkan
   berdasarkan konteks.

BUSINESS IMPLICATIONS / IMPLIKASI BISNIS:
- Production growth is increasingly concentrated in a small group
  of regions, so geographic concentration should be monitored.
  Pertumbuhan produksi semakin terkonsentrasi pada sejumlah kecil
  wilayah, sehingga konsentrasi geografis perlu dipantau.
- Laying hens are the dominant driver of the production increase.
  Ayam ras petelur menjadi pendorong dominan kenaikan produksi.
- The decline in Tasikmalaya Regency and local chicken production
  merits further investigation.
  Penurunan di Kabupaten Tasikmalaya dan produksi ayam lokal
  perlu ditelusuri lebih lanjut.
- These findings support further analysis but do not establish
  the causes of change, demand, prices, or profitability.
  Temuan ini mendukung analisis lanjutan, tetapi tidak membuktikan
  penyebab perubahan, permintaan, harga, atau profitabilitas.

LIMITATIONS / KETERBATASAN:
- The dataset measures recorded production volume only.
  Dataset hanya mengukur volume produksi yang tercatat.
- The 2026 period is excluded from the main comparisons because
  full-year coverage has not been confirmed.
  Tahun 2026 dikecualikan dari perbandingan utama karena kelengkapan
  data satu tahun penuh belum dikonfirmasi.
- CR5 measures geographic production concentration, not company
  market share or market competition.
  CR5 mengukur konsentrasi produksi secara geografis, bukan pangsa
  pasar perusahaan atau tingkat persaingan pasar.
*/
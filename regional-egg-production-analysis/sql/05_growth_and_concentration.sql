/*
PROJECT / PROYEK:
Regional Egg Production Analysis / Analisis Produksi Telur Regional
GROWTH AND PRODUCTION CONCENTRATION
PERTUMBUHAN DAN KONSENTRASI PRODUKSI
Database: PostgreSQL

Purpose / Tujuan:
Measure annual production growth and assess how much provincial
production is concentrated in the largest regencies and cities.
Mengukur pertumbuhan produksi tahunan dan menilai seberapa besar
produksi provinsi terkonsentrasi pada kabupaten/kota terbesar.

Main comparison / Perbandingan utama:
2018–2025 for the annual concentration trend, and 2023 versus 2025
for the regional growth contribution.
2018–2025 untuk tren konsentrasi tahunan, serta 2023 dibandingkan 2025
untuk kontribusi pertumbuhan wilayah.

Note / Catatan:
The 2026 period is excluded because full-year coverage has not
been confirmed.
Tahun 2026 dikecualikan karena kelengkapan data satu tahun penuh
belum dikonfirmasi.
*/


/* ============================================================
   1. YEAR-OVER-YEAR PROVINCIAL PRODUCTION GROWTH
      PERTUMBUHAN PRODUKSI PROVINSI DARI TAHUN KE TAHUN

   Logic / Logika:
   - Aggregate production to one provincial total per year.
     Agregasikan produksi menjadi satu total provinsi per tahun.
   - LAG() retrieves the previous year's total.
     LAG() mengambil total produksi tahun sebelumnya.
   - Calculate the absolute and percentage changes.
     Hitung perubahan absolut dan persentasenya.
   - NULLIF avoids division by zero in the growth formula.
     NULLIF menghindari pembagian dengan nol dalam rumus pertumbuhan.
   ============================================================ */

WITH produksi_tahunan AS (
    SELECT
        tahun,
        SUM(jumlah_produksi) AS total_produksi
    FROM produksi_telur
    WHERE tahun BETWEEN 2018 AND 2025
    GROUP BY tahun
),
pertumbuhan AS (
    SELECT
        tahun,
        total_produksi,
        LAG(total_produksi) OVER (ORDER BY tahun)
            AS produksi_tahun_sebelumnya
    FROM produksi_tahunan
)
SELECT
    tahun,
    ROUND(produksi_tahun_sebelumnya, 2)
        AS produksi_tahun_sebelumnya_ton,
    ROUND(total_produksi, 2) AS total_produksi_ton,
    ROUND(
        total_produksi - produksi_tahun_sebelumnya,
        2
    ) AS perubahan_ton,
    ROUND(
        (total_produksi - produksi_tahun_sebelumnya) * 100.0
        / NULLIF(produksi_tahun_sebelumnya, 0),
        2
    ) AS pertumbuhan_persen
FROM pertumbuhan
ORDER BY tahun;


/* ============================================================
   2. REGIONAL PRODUCTION SHARE AND RANK IN 2025
      PANGSA DAN PERINGKAT PRODUKSI WILAYAH PADA 2025

   Logic / Logika:
   - JOIN adds readable region names to production records.
     JOIN menambahkan nama wilayah pada catatan produksi.
   - Aggregate production for each region.
     Agregasikan produksi untuk setiap wilayah.
   - SUM() OVER calculates the provincial total while preserving
     each region's row.
     SUM() OVER menghitung total provinsi tanpa menghilangkan
     baris masing-masing wilayah.
   - RANK() orders regions by production volume.
     RANK() mengurutkan wilayah berdasarkan volume produksi.
   - The share indicates each region's percentage of the
     provincial total.
     Pangsa menunjukkan persentase produksi setiap wilayah
     terhadap total provinsi.
   ============================================================ */

WITH produksi_wilayah AS (
    SELECT
        w.kode_kabupaten_kota,
        w.nama_kabupaten_kota,
        SUM(p.jumlah_produksi) AS total_produksi
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun = 2025
    GROUP BY
        w.kode_kabupaten_kota,
        w.nama_kabupaten_kota
),
peringkat_wilayah AS (
    SELECT
        kode_kabupaten_kota,
        nama_kabupaten_kota,
        total_produksi,
        SUM(total_produksi) OVER () AS total_provinsi,
        RANK() OVER (ORDER BY total_produksi DESC)
            AS peringkat_produksi
    FROM produksi_wilayah
)
SELECT
    peringkat_produksi,
    nama_kabupaten_kota,
    ROUND(total_produksi, 2) AS produksi_wilayah_ton,
    ROUND(
        total_produksi * 100.0 / NULLIF(total_provinsi, 0),
        2
    ) AS pangsa_provinsi_persen
FROM peringkat_wilayah
ORDER BY peringkat_produksi, nama_kabupaten_kota;


/* ============================================================
   3. TOP 5 REGIONAL CONCENTRATION (CR5) OVER TIME
      KONSENTRASI LIMA WILAYAH TERBESAR (CR5) DARI WAKTU KE WAKTU

   Logic / Logika:
   - Calculate total production for every region in every year.
     Hitung total produksi setiap wilayah pada setiap tahun.
   - RANK() identifies the five largest producing regions
     within each year.
     RANK() mengidentifikasi lima wilayah dengan produksi terbesar
     pada masing-masing tahun.
   - Sum the production of those five regions.
     Jumlahkan produksi dari kelima wilayah tersebut.
   - Divide the top-five total by provincial production.
     Bagi total lima wilayah terbesar dengan produksi provinsi.
   - CR5 is expressed as a percentage. A higher value indicates
     a larger share of production is concentrated in the top five.
     CR5 dinyatakan dalam persentase. Nilai yang lebih tinggi
     menunjukkan porsi produksi yang lebih besar terkonsentrasi
     pada lima wilayah teratas.
   ============================================================ */

WITH produksi_wilayah_tahunan AS (
    SELECT
        p.tahun,
        w.kode_kabupaten_kota,
        w.nama_kabupaten_kota,
        SUM(p.jumlah_produksi) AS total_produksi
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun BETWEEN 2018 AND 2025
    GROUP BY
        p.tahun,
        w.kode_kabupaten_kota,
        w.nama_kabupaten_kota
),
peringkat AS (
    SELECT
        tahun,
        nama_kabupaten_kota,
        total_produksi,
        RANK() OVER (
            PARTITION BY tahun
            ORDER BY total_produksi DESC
        ) AS peringkat
    FROM produksi_wilayah_tahunan
),
ringkasan AS (
    SELECT
        tahun,
        SUM(total_produksi) AS total_provinsi,
        SUM(
            CASE WHEN peringkat <= 5
                 THEN total_produksi ELSE 0 END
        ) AS total_top_5
    FROM peringkat
    GROUP BY tahun
)
SELECT
    tahun,
    ROUND(total_provinsi, 2) AS total_provinsi_ton,
    ROUND(total_top_5, 2) AS total_top_5_wilayah_ton,
    ROUND(
        total_top_5 * 100.0 / NULLIF(total_provinsi, 0),
        2
    ) AS cr5_persen
FROM ringkasan
ORDER BY tahun;


/* ============================================================
   4. REGIONAL CONTRIBUTION TO NET PRODUCTION GROWTH
      KONTRIBUSI WILAYAH TERHADAP PERTUMBUHAN PRODUKSI BERSIH

   Logic / Logika:
   - Conditional aggregation calculates each region's production
     in 2023 and 2025.
     Agregasi bersyarat menghitung produksi setiap wilayah
     pada 2023 dan 2025.
   - The absolute change shows each region's increase or decline.
     Perubahan absolut menunjukkan kenaikan atau penurunan setiap wilayah.
   - The contribution percentage divides the regional change by
     the province-wide net change.
     Persentase kontribusi membagi perubahan wilayah dengan
     perubahan bersih tingkat provinsi.
   - A negative contribution means the region reduced the
     province-wide net increase.
     Kontribusi negatif berarti perubahan wilayah tersebut
     mengurangi kenaikan bersih tingkat provinsi.
   - This ratio can exceed 100% for a growing region when other
     regions have offsetting declines.
     Rasio ini dapat melebihi 100% pada wilayah yang tumbuh ketika
     wilayah lain mengalami penurunan yang mengimbangi kenaikan.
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
),
perubahan_wilayah AS (
    SELECT
        kode_kabupaten_kota,
        nama_kabupaten_kota,
        produksi_2023,
        produksi_2025,
        produksi_2025 - produksi_2023 AS perubahan_ton
    FROM produksi_wilayah
),
perubahan_provinsi AS (
    SELECT
        SUM(perubahan_ton) AS perubahan_bersih_provinsi
    FROM perubahan_wilayah
)
SELECT
    pw.nama_kabupaten_kota,
    ROUND(pw.produksi_2023, 2) AS produksi_2023_ton,
    ROUND(pw.produksi_2025, 2) AS produksi_2025_ton,
    ROUND(pw.perubahan_ton, 2) AS perubahan_ton,
    ROUND(
        pw.perubahan_ton * 100.0
        / NULLIF(pp.perubahan_bersih_provinsi, 0),
        2
    ) AS kontribusi_terhadap_perubahan_bersih_persen
FROM perubahan_wilayah AS pw
CROSS JOIN perubahan_provinsi AS pp
ORDER BY pw.perubahan_ton DESC;


/* ============================================================
   5. HERFINDAHL-HIRSCHMAN INDEX (HHI) BY YEAR
      INDEKS HERFINDAHL-HIRSCHMAN (HHI) BERDASARKAN TAHUN

   Logic / Logika:
   - Calculate each region's share of provincial production.
     Hitung pangsa produksi setiap wilayah terhadap produksi provinsi.
   - Square each share and sum the squared shares by year.
     Kuadratkan setiap pangsa lalu jumlahkan hasil kuadratnya
     untuk setiap tahun.
   - This produces an HHI on a 0–10,000 scale when shares
     are expressed as percentages.
     Hasilnya berupa HHI pada skala 0–10.000 ketika pangsa
     dinyatakan dalam persentase.
   - A higher HHI indicates greater concentration. Interpret
     the index comparatively over time and do not apply market
     competition thresholds directly to this production dataset.
     HHI yang lebih tinggi menunjukkan konsentrasi lebih besar.
     Tafsirkan indeks ini sebagai perbandingan antarwaktu dan jangan
     langsung menerapkan ambang persaingan pasar pada dataset produksi ini.
   ============================================================ */

WITH produksi_wilayah AS (
    SELECT
        p.tahun,
        w.kode_kabupaten_kota,
        SUM(p.jumlah_produksi) AS produksi_wilayah
    FROM produksi_telur AS p
    JOIN ref_wilayah AS w
        ON p.kode_kabupaten_kota = w.kode_kabupaten_kota
    WHERE p.tahun BETWEEN 2018 AND 2025
    GROUP BY
        p.tahun,
        w.kode_kabupaten_kota
),
pangsa_wilayah AS (
    SELECT
        tahun,
        kode_kabupaten_kota,
        produksi_wilayah,
        SUM(produksi_wilayah) OVER (
            PARTITION BY tahun
        ) AS produksi_provinsi
    FROM produksi_wilayah
),
hhi_tahunan AS (
    SELECT
        tahun,
        SUM(
            POWER(
                produksi_wilayah * 100.0
                / NULLIF(produksi_provinsi, 0),
                2
            )
        ) AS nilai_hhi
    FROM pangsa_wilayah
    GROUP BY tahun
)
SELECT
    tahun,
    ROUND(nilai_hhi, 2) AS hhi_konsentrasi_wilayah
FROM hhi_tahunan
ORDER BY tahun;


/*
KEY FINDINGS / TEMUAN UTAMA:

ENGLISH:
- The top-five regional concentration ratio (CR5) increased
  from 55.56% in 2018 to 78.52% in 2025.
- This indicates that a larger share of West Java's recorded
  egg production was concentrated in the five largest regions
  by 2025 than in 2018.
- The 2023–2025 comparison shows that regional changes were
  uneven: some regions expanded while others declined.
- Bogor Regency recorded the largest regional increase
  (+108,606.20 tons), while Tasikmalaya Regency recorded
  the largest decline (-39,854.25 tons).
- HHI is included as an additional concentration measure.
  Its calculated values should be reviewed before drawing
  conclusions about the change in concentration.

BAHASA INDONESIA:
- Rasio konsentrasi lima wilayah terbesar (CR5) meningkat
  dari 55,56% pada 2018 menjadi 78,52% pada 2025.
- Hal ini menunjukkan bahwa porsi produksi telur Jawa Barat
  yang tercatat pada lima wilayah terbesar lebih tinggi pada
  2025 dibandingkan 2018.
- Perbandingan 2023–2025 menunjukkan bahwa perubahan antarwilayah
  tidak merata: sebagian wilayah meningkat, sedangkan wilayah lain
  mengalami penurunan.
- Kabupaten Bogor mencatat kenaikan wilayah terbesar
  (+108.606,20 ton), sedangkan Kabupaten Tasikmalaya mencatat
  penurunan terbesar (-39.854,25 ton).
- HHI digunakan sebagai ukuran konsentrasi tambahan.
  Nilai hasil perhitungannya perlu ditinjau sebelum menyimpulkan
  perubahan tingkat konsentrasi.

BUSINESS INTERPRETATION / INTERPRETASI BISNIS:
- Increasing CR5 suggests greater dependence on a small group
  of high-producing regions. This can be relevant when assessing
  geographic exposure in the production system.
  CR5 yang meningkat menunjukkan ketergantungan lebih besar
  pada sejumlah kecil wilayah dengan produksi tinggi. Hal ini
  relevan untuk menilai eksposur geografis sistem produksi.
- Regional growth contribution helps identify which regions
  support or offset the province-wide change.
  Kontribusi pertumbuhan wilayah membantu mengidentifikasi
  wilayah yang mendorong atau mengurangi perubahan produksi provinsi.
- Concentration metrics describe distribution, not the causes
  of concentration or the resilience of the supply chain.
  Metrik konsentrasi menggambarkan distribusi, bukan penyebab
  konsentrasi atau ketahanan rantai pasok.

LIMITATIONS / KETERBATASAN:
- CR5 and HHI are calculated from recorded production volume
  by region, not from sales, market share, or company ownership.
  CR5 dan HHI dihitung dari volume produksi tercatat per wilayah,
  bukan dari penjualan, pangsa pasar, atau kepemilikan perusahaan.
- These indicators do not establish market power or competition.
  Indikator ini tidak membuktikan kekuatan pasar atau tingkat persaingan.
- The 2026 period is excluded until full-year coverage is confirmed.
  Tahun 2026 dikecualikan sampai kelengkapan data satu tahun penuh
  dikonfirmasi.
*/
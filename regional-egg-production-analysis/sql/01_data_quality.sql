/*
PROJECT / PROYEK:
Regional Egg Production Analysis / Analisis Produksi Telur Regional
DATA QUALITY CHECKS / PEMERIKSAAN KUALITAS DATA
Database: PostgreSQL

Purpose / Tujuan:
Review dataset structure and quality before production analysis.
Memeriksa struktur dan kualitas dataset sebelum analisis produksi.

Tables / Tabel:
- produksi_telur
- ref_wilayah

Business key / Kunci bisnis:
(kode_kabupaten_kota, jenis_unggas, tahun)
*/


-- 1. Dataset size / Ukuran dataset
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT kode_kabupaten_kota) AS region_count,
    COUNT(DISTINCT jenis_unggas) AS poultry_type_count,
    COUNT(DISTINCT tahun) AS year_count
FROM produksi_telur;


-- 2. Available years / Tahun yang tersedia
SELECT
    tahun,
    COUNT(*) AS record_count
FROM produksi_telur
GROUP BY tahun
ORDER BY tahun;


-- 3. Production records by poultry type / Jumlah data berdasarkan jenis unggas
SELECT
    jenis_unggas,
    COUNT(*) AS record_count
FROM produksi_telur
GROUP BY jenis_unggas
ORDER BY jenis_unggas;


-- 4. Check missing values / Memeriksa nilai kosong pada tabel produksi
SELECT
    COUNT(*) FILTER (WHERE id IS NULL) AS null_id,
    COUNT(*) FILTER (WHERE kode_kabupaten_kota IS NULL) AS null_region_code,
    COUNT(*) FILTER (WHERE jenis_unggas IS NULL) AS null_poultry_type,
    COUNT(*) FILTER (WHERE jumlah_produksi IS NULL) AS null_production,
    COUNT(*) FILTER (WHERE satuan IS NULL) AS null_unit,
    COUNT(*) FILTER (WHERE tahun IS NULL) AS null_year
FROM produksi_telur;


-- 5. Check duplicate business keys / Memeriksa duplikasi kunci bisnis
SELECT
    kode_kabupaten_kota,
    jenis_unggas,
    tahun,
    COUNT(*) AS duplicate_count
FROM produksi_telur
GROUP BY
    kode_kabupaten_kota,
    jenis_unggas,
    tahun
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- 6. Check unit consistency / Memeriksa konsistensi satuan
SELECT
    satuan,
    COUNT(*) AS record_count
FROM produksi_telur
GROUP BY satuan
ORDER BY record_count DESC;


-- 7. Check negative production values / Memeriksa nilai produksi negatif
SELECT
    COUNT(*) AS negative_record_count,
    MIN(jumlah_produksi) AS minimum_production
FROM produksi_telur
WHERE jumlah_produksi < 0;


-- 8. Review zero-production records / Meninjau catatan produksi nol
SELECT
    COUNT(*) AS zero_record_count,
    ROUND(
        COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM produksi_telur), 0),
        2
    ) AS zero_record_percentage
FROM produksi_telur
WHERE jumlah_produksi = 0;


-- 9. Check unmatched region codes / Memeriksa kode wilayah yang tidak cocok
SELECT
    p.kode_kabupaten_kota,
    COUNT(*) AS unmatched_record_count
FROM produksi_telur p
LEFT JOIN ref_wilayah r
    ON p.kode_kabupaten_kota = r.kode_kabupaten_kota
WHERE r.kode_kabupaten_kota IS NULL
GROUP BY p.kode_kabupaten_kota
ORDER BY unmatched_record_count DESC;


-- 10. Check reference table key uniqueness / Memeriksa keunikan kunci tabel referensi
SELECT
    kode_kabupaten_kota,
    COUNT(*) AS record_count
FROM ref_wilayah
GROUP BY kode_kabupaten_kota
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


/*
DATA QUALITY SUMMARY / RINGKASAN KUALITAS DATA:

The dataset contains 1,215 production records covering
27 regions, 5 poultry types, and 9 years (2018–2026).
Dataset berisi 1.215 catatan produksi dari 27 wilayah,
5 jenis unggas, dan 9 tahun (2018–2026).

Expected complete panel:
27 regions x 5 poultry types x 9 years = 1,215 records.
Ekspektasi panel lengkap:
27 wilayah x 5 jenis unggas x 9 tahun = 1.215 catatan.

Previous checks found / Pemeriksaan sebelumnya menemukan:
- No missing values / Tidak ada nilai kosong.
- No duplicate business keys / Tidak ada duplikasi kunci bisnis.
- One consistent unit: TON / Satu satuan yang konsisten: TON.
- No negative production values / Tidak ada nilai produksi negatif.
- 172 zero-production records / Terdapat 172 catatan produksi nol.

Zero values are retained and should not automatically be
treated as missing data. Their meaning should be verified
against source metadata.
Nilai nol tetap dipertahankan dan tidak otomatis dianggap
sebagai data hilang. Maknanya perlu diverifikasi melalui
metadata sumber.

The 2026 period is excluded from the main 2023–2025
comparison until full-year coverage is confirmed.
Periode 2026 tidak dimasukkan dalam perbandingan utama
2023–2025 sampai cakupan satu tahun penuh terkonfirmasi.
*/
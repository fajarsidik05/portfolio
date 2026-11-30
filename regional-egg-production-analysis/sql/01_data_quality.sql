/*
PROJECT: Regional Egg Production Analysis
DATA QUALITY CHECKS
Database: PostgreSQL

Purpose:
Review dataset structure and quality before conducting
production trend and regional performance analysis.

Tables:
- produksi_telur
- ref_wilayah

Business key:
(kode_kabupaten_kota, jenis_unggas, tahun)
*/


-- 1. Dataset size
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT kode_kabupaten_kota) AS region_count,
    COUNT(DISTINCT jenis_unggas) AS poultry_type_count,
    COUNT(DISTINCT tahun) AS year_count
FROM produksi_telur;


-- 2. Available years
SELECT
    tahun,
    COUNT(*) AS record_count
FROM produksi_telur
GROUP BY tahun
ORDER BY tahun;


-- 3. Production records by poultry type
SELECT
    jenis_unggas,
    COUNT(*) AS record_count
FROM produksi_telur
GROUP BY jenis_unggas
ORDER BY jenis_unggas;


-- 4. Check missing values in production table
SELECT
    COUNT(*) FILTER (WHERE id IS NULL) AS null_id,
    COUNT(*) FILTER (WHERE kode_kabupaten_kota IS NULL) AS null_region_code,
    COUNT(*) FILTER (WHERE jenis_unggas IS NULL) AS null_poultry_type,
    COUNT(*) FILTER (WHERE jumlah_produksi IS NULL) AS null_production,
    COUNT(*) FILTER (WHERE satuan IS NULL) AS null_unit,
    COUNT(*) FILTER (WHERE tahun IS NULL) AS null_year
FROM produksi_telur;


-- 5. Check duplicate business keys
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


-- 6. Check unit consistency
SELECT
    satuan,
    COUNT(*) AS record_count
FROM produksi_telur
GROUP BY satuan
ORDER BY record_count DESC;


-- 7. Check negative production values
SELECT
    COUNT(*) AS negative_record_count,
    MIN(jumlah_produksi) AS minimum_production
FROM produksi_telur
WHERE jumlah_produksi < 0;


-- 8. Review zero-production records
SELECT
    COUNT(*) AS zero_record_count,
    ROUND(
        COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM produksi_telur), 0),
        2
    ) AS zero_record_percentage
FROM produksi_telur
WHERE jumlah_produksi = 0;


-- 9. Check whether production region codes match the reference table
SELECT
    p.kode_kabupaten_kota,
    COUNT(*) AS unmatched_record_count
FROM produksi_telur p
LEFT JOIN ref_wilayah r
    ON p.kode_kabupaten_kota = r.kode_kabupaten_kota
WHERE r.kode_kabupaten_kota IS NULL
GROUP BY p.kode_kabupaten_kota
ORDER BY unmatched_record_count DESC;


-- 10. Check reference table key uniqueness
SELECT
    kode_kabupaten_kota,
    COUNT(*) AS record_count
FROM ref_wilayah
GROUP BY kode_kabupaten_kota
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


/*
DATA QUALITY SUMMARY:

The dataset contains 1,215 production records covering
27 regions, 5 poultry types, and 9 years (2018–2026).

The expected number of records for a complete region,
poultry type, and year panel is:
27 regions x 5 poultry types x 9 years = 1,215 records.

Previous checks found:
- No missing values across the production table.
- No duplicate region-poultry-year business keys.
- One consistent unit: TON.
- No negative production values.
- 172 zero-production records.

Zero values are retained for analysis and should not
automatically be treated as missing data. Their meaning
should be verified against source metadata.

The 2026 period is excluded from the main 2023–2025
comparison until full-year coverage is confirmed.
*/

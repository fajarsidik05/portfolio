# Regional Egg Production Analysis: West Java, Indonesia
# Analisis Produksi Telur Regional: Jawa Barat, Indonesia

## 1. Project Overview | Gambaran Proyek

**English**

This project analyzes egg production across 27 regencies and cities in West Java, Indonesia, using PostgreSQL. It explores production trends, poultry composition, regional concentration, and changes between 2023 and 2025.

**Bahasa Indonesia**

Proyek ini menganalisis produksi telur pada 27 kabupaten dan kota di Jawa Barat menggunakan PostgreSQL. Analisis mencakup tren produksi, komposisi jenis unggas, konsentrasi produksi antarwilayah, serta perubahan produksi selama 2023–2025.

## 2. Business Questions | Pertanyaan Bisnis

- How did total egg production change between 2023 and 2025?  
  Bagaimana perubahan total produksi telur selama 2023–2025?
- Which poultry types contributed most to production growth or decline?  
  Jenis unggas apa yang paling berkontribusi terhadap kenaikan atau penurunan produksi?
- Which regions recorded the largest production increases and decreases?  
  Wilayah mana yang mencatat kenaikan dan penurunan produksi terbesar?
- How concentrated is production across the leading regions?  
  Seberapa terkonsentrasi produksi pada wilayah-wilayah dengan produksi tertinggi?
- Which regional and poultry-level changes deserve further monitoring?  
  Perubahan wilayah dan jenis unggas mana yang perlu dipantau lebih lanjut?

## 3. Dataset | Dataset

| Attribute / Atribut | Description / Keterangan |
|---|---|
| Production records / Jumlah data | 1,215 |
| Regions / Wilayah | 27 |
| Poultry types / Jenis unggas | 5 |
| Available years / Rentang tahun | 2018–2026 |
| Unit / Satuan | Tons / Ton |

**English:** The main comparison uses 2023 and 2025. The 2026 period is excluded because its coverage has not yet been confirmed as a complete year.

**Bahasa Indonesia:** Perbandingan utama menggunakan data 2023 dan 2025. Data 2026 belum dimasukkan karena kelengkapan cakupan satu tahun penuh belum dapat dikonfirmasi.

## 4. Tools and Methods | Tools dan Metode

- PostgreSQL
- SQL: JOIN, CTE, aggregation, CASE, subqueries, window functions, LAG, and ranking.
- Power BI: dashboard development (in progress) / pengembangan dashboard (dalam proses).

## 5. Key Findings | Temuan Utama (2023–2025)

| Indicator / Indikator | Result / Hasil |
|---|---:|
| Total production, 2023 / Total produksi 2023 | 799,735.97 tons / ton |
| Total production, 2025 / Total produksi 2025 | 844,282.68 tons / ton |
| Net change / Perubahan bersih | +44,546.71 tons / ton (+5.57%) |
| Largest poultry-level increase / Kenaikan terbesar berdasarkan jenis unggas | Laying hens / Ayam ras petelur: +60,253.19 tons / ton |
| Largest regional increase / Kenaikan terbesar berdasarkan wilayah | Bogor Regency / Kabupaten Bogor: +108,606.20 tons / ton |
| Largest regional decline / Penurunan terbesar berdasarkan wilayah | Tasikmalaya Regency / Kabupaten Tasikmalaya: -39,854.25 tons / ton |
| Top-five regional concentration, 2025 / Konsentrasi lima wilayah teratas, 2025 | 78.52% |

**English interpretation:** Production increased overall, but the change was uneven across regions and poultry types. Laying hens were the largest poultry-level growth contributor. Bogor Regency recorded the largest regional increase, while Tasikmalaya Regency recorded the largest decline.

**Interpretasi Bahasa Indonesia:** Secara keseluruhan produksi meningkat, tetapi perubahan tersebut tidak merata antarwilayah dan jenis unggas. Ayam ras petelur menjadi penyumbang kenaikan terbesar berdasarkan jenis unggas. Kabupaten Bogor mencatat kenaikan wilayah terbesar, sedangkan Kabupaten Tasikmalaya mengalami penurunan terbesar.

## 6. Business Implications | Implikasi Bisnis

- **English:** Monitor laying-hen production in Bogor and Sukabumi, where production growth was substantial.  
  **Indonesia:** Pantau produksi ayam ras petelur di Bogor dan Sukabumi karena keduanya mencatat pertumbuhan produksi yang besar.
- **English:** Investigate large declines in Tasikmalaya, Cianjur, and Purwakarta.  
  **Indonesia:** Evaluasi penurunan produksi yang besar di Tasikmalaya, Cianjur, dan Purwakarta.
- **English:** Review source records for extreme changes and zero-to-positive production movements.  
  **Indonesia:** Periksa data sumber pada perubahan ekstrem dan peralihan produksi dari nol menjadi positif.
- **English:** Monitor production by region and poultry type rather than relying only on province-wide totals.  
  **Indonesia:** Lakukan pemantauan berdasarkan wilayah dan jenis unggas, bukan hanya mengandalkan total tingkat provinsi.

## 7. Data Quality and Validation | Kualitas dan Validasi Data

**English**

The analysis checked missing values, duplicate business keys, unit consistency, negative values, zero-production records, regional reference matching, and completeness of the 2023–2025 comparison.

Reconciliation confirmed:
- 135 region–poultry combinations with data in both years.
- 2023 total: 799,735.97 tons.
- 2025 total: 844,282.68 tons.
- Total increases and decreases reconcile to the net change of 44,546.71 tons.

**Bahasa Indonesia**

Analisis memeriksa nilai kosong, duplikasi kunci bisnis, konsistensi satuan, nilai produksi negatif, catatan produksi nol, kecocokan kode referensi wilayah, serta kelengkapan perbandingan 2023–2025.

Hasil rekonsiliasi mengonfirmasi:
- Terdapat 135 kombinasi wilayah dan jenis unggas dengan data pada kedua tahun.
- Total produksi 2023: 799.735,97 ton.
- Total produksi 2025: 844.282,68 ton.
- Akumulasi kenaikan dan penurunan menghasilkan perubahan bersih yang sama, yaitu 44.546,71 ton.

## 8. Limitations | Keterbatasan

- **English:** The dataset contains aggregate production records and does not explain the causes of changes.  
  **Indonesia:** Dataset berisi catatan produksi agregat dan tidak menjelaskan penyebab perubahan.
- **English:** Production data alone cannot establish distribution, consumption, demand, costs, or profitability.  
  **Indonesia:** Data produksi saja tidak dapat menjelaskan distribusi, konsumsi, permintaan, biaya, atau profitabilitas.
- **English:** Extreme changes should be checked against source metadata before assigning operational explanations.  
  **Indonesia:** Perubahan ekstrem perlu diperiksa terhadap metadata sumber sebelum diberikan penjelasan operasional.
- **English:** Findings describe patterns in the data and do not establish causation.  
  **Indonesia:** Temuan menggambarkan pola dalam data dan tidak membuktikan hubungan sebab-akibat.

## 9. Project Structure | Struktur Proyek

- `sql/`: SQL analysis scripts organized by topic / File SQL yang dikelompokkan berdasarkan topik.
- `dashboard/`: Power BI dashboard files and documentation / File dashboard Power BI dan dokumentasi.
- `screenshots/`: Project and dashboard screenshots / Tangkapan layar proyek dan dashboard.

## 10. Project Status | Status Proyek

**English:** SQL analysis and reconciliation are complete. SQL scripts are being organized, followed by dashboard development and final portfolio presentation.

**Bahasa Indonesia:** Analisis SQL dan rekonsiliasi telah selesai. Saat ini file SQL sedang dirapikan, kemudian dilanjutkan dengan pengembangan dashboard dan finalisasi presentasi portofolio.

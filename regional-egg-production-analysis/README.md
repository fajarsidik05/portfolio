# Regional Egg Production Analysis: West Java, Indonesia

## Project Overview
This project explores regional egg production across 27 regencies and cities in West Java, Indonesia, using PostgreSQL. The analysis examines production trends, poultry composition, regional concentration, and changes between 2023 and 2025.

## Business Questions
- How did total egg production change between 2023 and 2025?
- Which poultry types contributed most to production growth or decline?
- Which regions recorded the largest production increases and decreases?
- How concentrated is production across the leading regions?
- Which regional and poultry-level changes deserve further monitoring?

## Dataset
- Production records: 1,215
- Regions: 27
- Poultry types: 5
- Years available: 2018–2026
- Unit: tons (TON)

The main comparison in this project uses 2023 and 2025. The 2026 period is excluded from the main comparison because its coverage has not yet been confirmed as a complete year.

## Tools
- PostgreSQL
- SQL (JOIN, CTEs, aggregation, CASE, window functions, LAG, ranking)
- Power BI (dashboard to be added)

## Key Findings (2023–2025)
- Total production increased from 799,735.97 tons to 844,282.68 tons (+5.57%).
- Net production growth was 44,546.71 tons.
- Laying hens (ayam ras petelur) recorded the largest poultry-level increase: +60,253.19 tons.
- Bogor Regency recorded the largest regional increase: +108,606.20 tons.
- Tasikmalaya Regency recorded the largest regional decline: -39,854.25 tons.
- The five highest-producing regions accounted for 78.52% of total production in 2025.

## Business Implications
- Monitor laying-hen production in Bogor and Sukabumi, where production growth was substantial.
- Investigate large declines in Tasikmalaya, Cianjur, and Purwakarta.
- Review source records for regions and poultry types showing extreme changes or zero-to-positive production.
- Use regional and poultry-level monitoring rather than relying only on province-wide totals.

## Data Quality and Validation
The analysis checked missing values, duplicate business keys, unit consistency, negative values, zero-production records, and completeness of the 2023–2025 comparison.

The reconciliation confirmed:
- 135 region–poultry combinations with data in both years.
- 2023 total: 799,735.97 tons.
- 2025 total: 844,282.68 tons.
- Sum of increases and decreases reconciles to the net change of 44,546.71 tons.

## Limitations
- The dataset contains aggregate production records and does not explain the causes of changes.
- Production data alone cannot establish distribution, consumption, demand, costs, or profitability.
- Extreme changes should be investigated against source metadata before assigning operational explanations.
- Findings describe patterns in the data and do not establish causation.

## Project Structure
- `sql/`: SQL analysis scripts, organized by topic.
- `dashboard/`: Power BI dashboard files and documentation.
- `screenshots/`: project and dashboard screenshots.

## Project Status
SQL analysis and reconciliation are complete. SQL files are being organized, followed by dashboard development and final portfolio presentation.

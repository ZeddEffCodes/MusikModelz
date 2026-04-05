# Music publishing royalties — data model

A complete relational database model for a music publishing royalties accounting company. Covers the full lifecycle from song registration through consumption tracking, royalty calculation, and payment.

Built as a learning resource for understanding data modelling concepts through a real-world domain.

## What this covers

- **Catalog management** — songs, writers, publishers, and territorial rights ownership
- **Consumption data** — streaming counts and revenue from Spotify, Apple Music, YouTube, and Deezer
- **Royalty calculations** — applying ownership splits, contractual rates, withholding tax, and FX conversion
- **Statements and payments** — periodic royalty statements and payment tracking
- **Multi-currency handling** — FX rates with full audit trail (original amount, converted amount, rate used)
- **Territorial rights** — different publishers controlling the same song in different countries

## Project structure

```
music-royalties-db/
├── README.md
├── .gitignore
├── sql/
│   ├── 01_schema.sql       # CREATE TABLE statements with indexes
│   ├── 02_seed_data.sql     # Realistic dummy data (10 songs, 8 writers, 4 platforms)
│   └── 03_queries.sql       # 5 management reporting queries
└── docs/
    └── data-dictionary.md   # Every table, column, and relationship documented
```

## Quick start

### Prerequisites

- [PostgreSQL](https://www.postgresql.org/download/) 14 or later (recommended)
- Alternatively: any SQL database — the schema uses standard SQL with minor PostgreSQL-specific syntax (`SERIAL`, `NOW()`)

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/music-royalties-db.git
   cd music-royalties-db
   ```

2. Create the database:
   ```bash
   createdb music_royalties
   ```

3. Run the schema and seed data:
   ```bash
   psql -d music_royalties -f sql/01_schema.sql
   psql -d music_royalties -f sql/02_seed_data.sql
   ```

4. Run the management queries:
   ```bash
   psql -d music_royalties -f sql/03_queries.sql
   ```

### Using SQLite instead

The schema is mostly standard SQL. To use SQLite, make these changes:
- Replace `SERIAL` with `INTEGER PRIMARY KEY AUTOINCREMENT`
- Replace `NOW()` with `datetime('now')`
- Remove `DECIMAL(x,y)` type hints (SQLite uses dynamic typing)
- Remove the `CREATE INDEX` statements (optional — they'll work but aren't needed for small datasets)

### Using MySQL instead

- Replace `SERIAL` with `INT AUTO_INCREMENT`
- Replace `BOOLEAN` with `TINYINT(1)` if used
- Wrap table and column names in backticks if they conflict with reserved words

## Data model overview

### Table types

The model uses three types of tables, following dimensional modelling principles:

| Type | Colour in ERD | Purpose | Tables |
|------|--------------|---------|--------|
| **Fact** | Coral | Measurable events — the numbers you aggregate in reports | `usage_line`, `royalty_calc`, `payment` |
| **Dimension** | Blue | Context — the who, what, where that gives facts meaning | `song`, `writer`, `publisher`, `platform`, `agreement`, `fx_rate`, `statement` |
| **Bridge** | Teal | Many-to-many connectors between dimensions | `song_writer`, `rights_share` |

### Core data flow

```
Song → gets Played on a Platform → generates Revenue →
gets Split according to Deals → produces a Royalty calculation →
feeds into a Statement → settles as a Payment
```

### Key design decisions

**Territorial rights are first-class citizens.** The `rights_share` table captures who controls a song in which country, for which type of right (mechanical, performance, sync), with date ranges. This is essential because a single song can have different publishers in different territories.

**Every intermediate value is stored.** The `royalty_calc` table keeps gross revenue, ownership share applied, deductions, withholding tax, FX rate used, and net payable — not just the final number. This enables full auditability and powers the FX leakage analysis query.

**Currency is never assumed.** Every monetary column has an accompanying currency code column. The `royalty_calc` table stores both the original currency and payment currency with the FX rate used for conversion.

**Bridge tables carry data.** `song_writer` stores the role and ownership percentage. `rights_share` stores territory, right type, share percentage, and effective dates. The relationship itself has important information attached to it.

## Management queries

The `sql/03_queries.sql` file contains five queries that demonstrate how the model supports real business reporting:

| Query | Question | Key concepts demonstrated |
|-------|----------|--------------------------|
| **Q1** | What are our top earning songs this quarter? | Fact → Dimension join, GROUP BY, currency grouping |
| **Q2** | How much do we owe each writer? | Snowflake chain (fact → dimension → dimension), multi-table JOIN |
| **Q3** | What's our revenue split by platform? | Window functions (OVER), percentage calculations |
| **Q4** | Which territories are growing fastest? | CASE WHEN conditional aggregation, NULLIF, HAVING |
| **Q5** | How much are we losing to FX and tax? | Calculated fields, leakage analysis |

## Dummy data summary

### Platforms
| Platform | Type |
|----------|------|
| Spotify | Streaming |
| Apple Music | Streaming |
| YouTube | Streaming |
| Deezer | Streaming |

### Publishers
| Publisher | Country | Role |
|-----------|---------|------|
| Meridian Music Publishing | GB | Primary UK publisher |
| Atlas Songs Inc. | US | US market publisher |
| Sakura Music Japan | JP | Japanese sub-publisher |
| Nova Edições Musicais | BR | Brazilian market publisher |

### Writers
| Writer | Country | Notable songs |
|--------|---------|--------------|
| Aisha Okonkwo | GB | Midnight signal, Velvet horizon, Salt and ember |
| Marcus Hale | US | Midnight signal, Ghost frequency, Salt and ember |
| Yuki Tanaka | JP | Paper lanterns, Silver tongue |
| Elena Vasquez | ES | Iron garden, Silver tongue |
| Liam Osei | GH | Coral drift, Silver tongue |
| Sophie Laurent | FR | Iron garden, Neon cathedral |
| Rafael Souza | BR | Coral drift, Hollow mountain |
| Jin-Soo Park | KR | Paper lanterns |

### Data coverage
- **Songs:** 10 compositions with varied territorial footprints
- **Time range:** 2024 (baseline) through Q1 2026 (current)
- **Currencies:** GBP, USD, EUR, JPY, BRL, KRW, MXN
- **Territories:** GB, US, JP, DE, FR, ES, BR, KR, MX

## Learning path

If you're using this to learn data modelling, here's a suggested order:

1. **Read the data dictionary** (`docs/data-dictionary.md`) to understand what each table stores
2. **Study the schema** (`sql/01_schema.sql`) to see how tables are defined and connected
3. **Browse the seed data** (`sql/02_seed_data.sql`) to see realistic examples of each record
4. **Run the queries** (`sql/03_queries.sql`) to see how facts and dimensions combine for reporting
5. **Try writing your own queries** — some ideas:
   - Which writer has the most songs?
   - What's the average revenue per stream by platform?
   - Which agreements are expiring in the next 12 months?
   - What would the top songs look like if everything was converted to GBP?

## Extending the model

Some natural next steps if you want to build on this:

- **Recoupment tracking** — add a ledger to track advances being recouped against earned royalties
- **Work matching** — add a table to map external identifiers (ISRCs, DSP IDs) to your canonical song records
- **Rate cards** — model per-platform, per-territory stream rates that change over time
- **Tax treaties** — model withholding tax rates by source/recipient country pair
- **Audit log** — track changes to rights shares and agreements over time
- **Catalogue grouping** — group songs into catalogues for portfolio-level reporting

## Licence

This project is provided as a learning resource. Use it however you like.

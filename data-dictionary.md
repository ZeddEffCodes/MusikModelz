# Data dictionary

This document describes every table, column, and relationship in the music publishing royalties database.

---

## Table classification

Tables are classified by their role in the data model:

| Type | Purpose | Examples |
|------|---------|---------|
| **Dimension** | Context — the who, what, where | `song`, `writer`, `publisher`, `platform`, `agreement`, `fx_rate`, `statement` |
| **Fact** | Measurable events — the numbers you aggregate | `usage_line`, `royalty_calc`, `payment` |
| **Bridge** | Many-to-many relationship connectors | `song_writer`, `rights_share` |

---

## Dimension tables

### song

The core intellectual property asset. Each row is one composition.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `title` | VARCHAR(255) | No | Song title |
| `iswc` | VARCHAR(20) | Yes | International Standard Musical Work Code — the industry barcode for a composition |
| `registered_date` | DATE | No | Date the work was registered |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

### writer

People who compose music and write lyrics.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `name` | VARCHAR(255) | No | Full name |
| `country` | CHAR(2) | No | ISO 3166-1 alpha-2 country code (e.g. GB, US, JP) |
| `ipi_number` | VARCHAR(20) | Yes | Interested Parties Information number — global identifier for rights holders |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

### publisher

Companies that manage and commercially exploit songs on behalf of writers.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `name` | VARCHAR(255) | No | Company name |
| `country` | CHAR(2) | No | ISO 3166-1 alpha-2 country code |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

### platform

Where songs get played — streaming services, radio stations, sync licensees.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `name` | VARCHAR(100) | No | Platform name (e.g. Spotify, Apple Music) |
| `type` | VARCHAR(50) | No | Category: Streaming, Performance, Download, or Sync |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

### agreement

Contracts between writers and publishers governing royalty splits.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `publisher_id` | INTEGER | No | FK → `publisher.id` |
| `writer_id` | INTEGER | No | FK → `writer.id` |
| `deal_type` | VARCHAR(50) | No | Co-publishing, Admin, or Sub-publishing |
| `royalty_rate` | DECIMAL(5,4) | No | Pass-through rate to writer (e.g. 0.7500 = 75%) |
| `advance_amount` | DECIMAL(12,2) | No | Upfront payment that must be recouped before royalties flow |
| `start_date` | DATE | No | Contract start date |
| `end_date` | DATE | Yes | Contract end date (NULL = open-ended) |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

### fx_rate

Daily exchange rates for converting royalties between currencies.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `from_currency` | CHAR(3) | No | Source currency (ISO 4217) |
| `to_currency` | CHAR(3) | No | Target currency (ISO 4217) |
| `rate_date` | DATE | No | Date the rate applies to |
| `rate` | DECIMAL(12,6) | No | Conversion rate (multiply source amount by this to get target amount) |
| `source` | VARCHAR(50) | No | Where the rate came from (e.g. ECB, Bloomberg) |

**Unique constraint:** One rate per currency pair per date.

### statement

Periodic royalty statements issued to payees before payment.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `payee_id` | INTEGER | No | ID of the writer or publisher being paid |
| `payee_type` | VARCHAR(20) | No | 'writer' or 'publisher' |
| `period_start` | DATE | No | Statement period start |
| `period_end` | DATE | No | Statement period end |
| `total_amount` | DECIMAL(14,2) | No | Total amount on the statement |
| `currency` | CHAR(3) | No | Payment currency |
| `status` | VARCHAR(20) | No | draft → approved → sent |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

---

## Bridge tables

### song_writer

Connects songs to their writers. A song can have multiple writers (many-to-many).

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `song_id` | INTEGER | No | FK → `song.id` (part of composite PK) |
| `writer_id` | INTEGER | No | FK → `writer.id` (part of composite PK) |
| `role` | VARCHAR(50) | No | Composer, Lyricist, or Composer & Lyricist |
| `share_pct` | DECIMAL(5,2) | No | Ownership percentage (all shares per song must sum to 100) |

### rights_share

Who controls a song in which territory, for which type of right. This is the key table that handles the complexity of territorial ownership.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `song_id` | INTEGER | No | FK → `song.id` |
| `publisher_id` | INTEGER | No | FK → `publisher.id` |
| `territory` | CHAR(2) | No | ISO country code where this right applies |
| `right_type` | VARCHAR(20) | No | Mechanical, Performance, or Sync |
| `share_pct` | DECIMAL(5,2) | No | Ownership percentage in this territory for this right type |
| `start_date` | DATE | No | When this right share became effective |
| `end_date` | DATE | Yes | When this right share expires (NULL = ongoing) |

**Why this table exists:** A single song can have different publishers controlling it in different countries, for different types of rights, at different times. Without this table, you'd have no way to model that Publisher A controls mechanical rights in the UK while Publisher B controls them in Japan.

---

## Fact tables

### usage_line

Every play, stream, download, or broadcast. This is the highest-volume table.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `song_id` | INTEGER | No | FK → `song.id` |
| `platform_id` | INTEGER | No | FK → `platform.id` |
| `territory` | CHAR(2) | No | Country where the play occurred |
| `usage_type` | VARCHAR(20) | No | Stream, Download, Broadcast, or Performance |
| `quantity` | INTEGER | No | Number of plays/streams |
| `revenue` | DECIMAL(14,2) | No | Revenue in the original reporting currency |
| `currency` | CHAR(3) | No | Reporting currency (ISO 4217) |
| `period` | DATE | No | First day of the reporting month |
| `report_date` | DATE | No | When the data was received from the platform |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

### royalty_calc

Computed royalties per agreement per song. Links usage data to agreements through the rights chain.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `agreement_id` | INTEGER | No | FK → `agreement.id` |
| `song_id` | INTEGER | No | FK → `song.id` |
| `usage_line_id` | INTEGER | Yes | FK → `usage_line.id` (source usage record) |
| `territory` | CHAR(2) | No | Territory for this calculation |
| `right_type` | VARCHAR(20) | No | Mechanical, Performance, or Sync |
| `gross_revenue` | DECIMAL(14,2) | No | Revenue before any deductions |
| `share_pct_applied` | DECIMAL(5,2) | No | The ownership percentage used in this calculation |
| `share_amount` | DECIMAL(14,2) | No | gross_revenue × share_pct / 100 |
| `deductions` | DECIMAL(14,2) | No | Admin fees, reserves, contractual retentions |
| `withholding_tax` | DECIMAL(14,2) | No | Cross-border withholding tax applied |
| `original_currency` | CHAR(3) | No | Currency the revenue was originally earned in |
| `payment_currency` | CHAR(3) | No | Currency the payee will receive |
| `fx_rate_used` | DECIMAL(12,6) | No | Exchange rate applied for conversion |
| `net_payable` | DECIMAL(14,2) | No | Final amount owed after all deductions and conversion |
| `period` | DATE | No | Royalty period |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

**Design principle — don't throw away the working:** This table stores every intermediate value (gross, share, deductions, tax, FX rate, net) rather than just the final number. This enables auditing, recalculation, and the FX leakage query.

### payment

Actual money transferred to payees.

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| `id` | SERIAL | No | Primary key |
| `statement_id` | INTEGER | No | FK → `statement.id` |
| `payment_date` | DATE | No | Date the payment was made |
| `amount` | DECIMAL(14,2) | No | Amount paid |
| `currency` | CHAR(3) | No | Payment currency |
| `payment_method` | VARCHAR(50) | No | Bank transfer, cheque, etc. |
| `reference` | VARCHAR(100) | Yes | Bank reference or transaction ID |
| `created_at` | TIMESTAMP | No | Record creation timestamp |

---

## Key relationships

The core data flow follows this chain:

```
Song → Usage line → Royalty calculation → Statement → Payment
```

Supporting dimensions feed into the chain at various points:

- **Song ↔ Writer** via `song_writer` bridge (many-to-many)
- **Song ↔ Publisher** via `rights_share` bridge (many-to-many, territory-scoped)
- **Writer ↔ Publisher** via `agreement` (the contractual relationship)
- **Usage line → Platform** (where it was played)
- **Royalty calc → FX rate** (currency conversion applied)
- **Royalty calc → Agreement** (which contract governs the split)

---

## Currency handling

All monetary values are stored in their original currency alongside a currency code column. This is deliberate — it prevents accidental summing of different currencies and enables full FX audit trails.

The `royalty_calc` table stores both `original_currency` and `payment_currency` with the `fx_rate_used`, so any calculation can be traced back to its source amount and conversion rate.

---

## Territory handling

Territory codes use ISO 3166-1 alpha-2 (two-letter country codes). Territories appear on:

- `rights_share.territory` — who controls the song where
- `usage_line.territory` — where the play happened
- `royalty_calc.territory` — which territory the royalty relates to

This allows territorial analysis at every level of the data model.

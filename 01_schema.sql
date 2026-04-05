-- ============================================================
-- MUSIC PUBLISHING ROYALTIES — DATABASE SCHEMA
-- ============================================================
-- This schema models the full lifecycle of music royalties:
-- Song → Plays → Royalty calculation → Statement → Payment
--
-- Table types:
--   DIMENSION  = context tables (who, what, where)
--   FACT       = measurable events (streams, royalties, payments)
--   BRIDGE     = many-to-many relationship connectors
--
-- Designed for PostgreSQL. Adjust types if using MySQL/SQLite.
-- ============================================================


-- ===================
-- DIMENSION TABLES
-- ===================

-- Songs: the core intellectual property asset
-- Each row is one composition, identified by ISWC (industry barcode)
CREATE TABLE song (
    id              SERIAL PRIMARY KEY,
    title           VARCHAR(255) NOT NULL,
    iswc            VARCHAR(20) UNIQUE,           -- International Standard Musical Work Code
    registered_date DATE NOT NULL,
    created_at      TIMESTAMP DEFAULT NOW()
);

-- Writers: the people who compose and write lyrics
CREATE TABLE writer (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(255) NOT NULL,
    country         CHAR(2) NOT NULL,             -- ISO 3166-1 alpha-2 (GB, US, JP, etc.)
    ipi_number      VARCHAR(20) UNIQUE,           -- Interested Parties Information number
    created_at      TIMESTAMP DEFAULT NOW()
);

-- Publishers: the companies that manage and exploit songs commercially
CREATE TABLE publisher (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(255) NOT NULL,
    country         CHAR(2) NOT NULL,
    created_at      TIMESTAMP DEFAULT NOW()
);

-- Platforms: where songs get played (streaming services, radio, etc.)
CREATE TABLE platform (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    type            VARCHAR(50) NOT NULL,         -- 'Streaming', 'Performance', 'Download', 'Sync'
    created_at      TIMESTAMP DEFAULT NOW()
);

-- Agreements: contracts between writers and publishers
-- Governs how royalties are split and paid
CREATE TABLE agreement (
    id              SERIAL PRIMARY KEY,
    publisher_id    INTEGER NOT NULL REFERENCES publisher(id),
    writer_id       INTEGER NOT NULL REFERENCES writer(id),
    deal_type       VARCHAR(50) NOT NULL,         -- 'Co-publishing', 'Admin', 'Sub-publishing'
    royalty_rate    DECIMAL(5,4) NOT NULL,         -- e.g. 0.7500 = 75% pass-through to writer
    advance_amount  DECIMAL(12,2) DEFAULT 0.00,   -- upfront payment to recoup
    start_date      DATE NOT NULL,
    end_date        DATE,                          -- NULL = open-ended
    created_at      TIMESTAMP DEFAULT NOW()
);

-- FX rates: daily exchange rates for currency conversion
CREATE TABLE fx_rate (
    id              SERIAL PRIMARY KEY,
    from_currency   CHAR(3) NOT NULL,             -- ISO 4217 (USD, GBP, JPY, etc.)
    to_currency     CHAR(3) NOT NULL,
    rate_date       DATE NOT NULL,
    rate            DECIMAL(12,6) NOT NULL,
    source          VARCHAR(50) DEFAULT 'ECB',    -- where the rate came from
    UNIQUE(from_currency, to_currency, rate_date)
);

-- Statements: periodic royalty statements issued to payees
CREATE TABLE statement (
    id              SERIAL PRIMARY KEY,
    payee_id        INTEGER NOT NULL,             -- references writer or publisher id
    payee_type      VARCHAR(20) NOT NULL,         -- 'writer' or 'publisher'
    period_start    DATE NOT NULL,
    period_end      DATE NOT NULL,
    total_amount    DECIMAL(14,2) NOT NULL,
    currency        CHAR(3) NOT NULL,
    status          VARCHAR(20) DEFAULT 'draft',  -- 'draft', 'approved', 'sent'
    created_at      TIMESTAMP DEFAULT NOW()
);


-- ===================
-- BRIDGE TABLES
-- ===================

-- Song–Writer: connects songs to their writers (many-to-many)
-- A song can have multiple writers; a writer can write multiple songs
CREATE TABLE song_writer (
    song_id         INTEGER NOT NULL REFERENCES song(id),
    writer_id       INTEGER NOT NULL REFERENCES writer(id),
    role            VARCHAR(50) NOT NULL,         -- 'Composer', 'Lyricist', 'Composer & Lyricist'
    share_pct       DECIMAL(5,2) NOT NULL,        -- ownership percentage (e.g. 50.00)
    PRIMARY KEY (song_id, writer_id),
    CHECK (share_pct >= 0 AND share_pct <= 100)
);

-- Rights share: who controls a song in which territory, for which right type
-- This is the key table that handles territorial ownership splits
CREATE TABLE rights_share (
    id              SERIAL PRIMARY KEY,
    song_id         INTEGER NOT NULL REFERENCES song(id),
    publisher_id    INTEGER NOT NULL REFERENCES publisher(id),
    territory       CHAR(2) NOT NULL,             -- ISO country code
    right_type      VARCHAR(20) NOT NULL,         -- 'Mechanical', 'Performance', 'Sync'
    share_pct       DECIMAL(5,2) NOT NULL,
    start_date      DATE NOT NULL,
    end_date        DATE,                          -- NULL = ongoing
    CHECK (share_pct >= 0 AND share_pct <= 100)
);


-- ===================
-- FACT TABLES
-- ===================

-- Usage lines: every play, stream, download, or broadcast
-- This is the highest-volume table — millions of rows per month
CREATE TABLE usage_line (
    id              SERIAL PRIMARY KEY,
    song_id         INTEGER NOT NULL REFERENCES song(id),
    platform_id     INTEGER NOT NULL REFERENCES platform(id),
    territory       CHAR(2) NOT NULL,
    usage_type      VARCHAR(20) NOT NULL,         -- 'Stream', 'Download', 'Broadcast', 'Performance'
    quantity        INTEGER NOT NULL,
    revenue         DECIMAL(14,2) NOT NULL,
    currency        CHAR(3) NOT NULL,
    period          DATE NOT NULL,                 -- first day of the reporting month
    report_date     DATE DEFAULT CURRENT_DATE,     -- when the data was received
    created_at      TIMESTAMP DEFAULT NOW()
);

-- Royalty calculations: the computed royalties per agreement per song
-- Links usage data to agreements via the rights chain
CREATE TABLE royalty_calc (
    id                  SERIAL PRIMARY KEY,
    agreement_id        INTEGER NOT NULL REFERENCES agreement(id),
    song_id             INTEGER NOT NULL REFERENCES song(id),
    usage_line_id       INTEGER REFERENCES usage_line(id),
    territory           CHAR(2) NOT NULL,
    right_type          VARCHAR(20) NOT NULL,
    gross_revenue       DECIMAL(14,2) NOT NULL,
    share_pct_applied   DECIMAL(5,2) NOT NULL,     -- the ownership % used
    share_amount        DECIMAL(14,2) NOT NULL,     -- gross × share %
    deductions          DECIMAL(14,2) DEFAULT 0.00,
    withholding_tax     DECIMAL(14,2) DEFAULT 0.00,
    original_currency   CHAR(3) NOT NULL,
    payment_currency    CHAR(3) NOT NULL,
    fx_rate_used        DECIMAL(12,6) NOT NULL,
    net_payable         DECIMAL(14,2) NOT NULL,     -- final amount owed
    period              DATE NOT NULL,
    created_at          TIMESTAMP DEFAULT NOW()
);

-- Payments: actual money transferred to payees
CREATE TABLE payment (
    id              SERIAL PRIMARY KEY,
    statement_id    INTEGER NOT NULL REFERENCES statement(id),
    payment_date    DATE NOT NULL,
    amount          DECIMAL(14,2) NOT NULL,
    currency        CHAR(3) NOT NULL,
    payment_method  VARCHAR(50) DEFAULT 'Bank transfer',
    reference       VARCHAR(100),                  -- bank reference or transaction ID
    created_at      TIMESTAMP DEFAULT NOW()
);


-- ===================
-- INDEXES
-- ===================
-- These speed up the most common queries

CREATE INDEX idx_usage_line_song       ON usage_line(song_id);
CREATE INDEX idx_usage_line_platform   ON usage_line(platform_id);
CREATE INDEX idx_usage_line_period     ON usage_line(period);
CREATE INDEX idx_usage_line_territory  ON usage_line(territory);

CREATE INDEX idx_royalty_calc_agreement ON royalty_calc(agreement_id);
CREATE INDEX idx_royalty_calc_song      ON royalty_calc(song_id);
CREATE INDEX idx_royalty_calc_period    ON royalty_calc(period);

CREATE INDEX idx_rights_share_song     ON rights_share(song_id);
CREATE INDEX idx_rights_share_publisher ON rights_share(publisher_id);
CREATE INDEX idx_rights_share_territory ON rights_share(territory);

CREATE INDEX idx_fx_rate_lookup        ON fx_rate(from_currency, to_currency, rate_date);

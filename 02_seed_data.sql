-- ============================================================
-- MUSIC PUBLISHING ROYALTIES — SEED DATA
-- ============================================================
-- Realistic dummy data covering:
--   10 songs, 8 writers, 4 publishers, 4 platforms
--   Usage data across 12 months (2025) and 3 months (Q1 2026)
--   Royalty calculations, statements, and payments
-- ============================================================


-- ===================
-- PLATFORMS
-- ===================

INSERT INTO platform (id, name, type) VALUES
(1, 'Spotify',      'Streaming'),
(2, 'Apple Music',  'Streaming'),
(3, 'YouTube',      'Streaming'),
(4, 'Deezer',       'Streaming');


-- ===================
-- PUBLISHERS
-- ===================

INSERT INTO publisher (id, name, country) VALUES
(1, 'Meridian Music Publishing',  'GB'),
(2, 'Atlas Songs Inc.',           'US'),
(3, 'Sakura Music Japan',         'JP'),
(4, 'Nova Edições Musicais',      'BR');


-- ===================
-- WRITERS
-- ===================

INSERT INTO writer (id, name, country, ipi_number) VALUES
(1, 'Aisha Okonkwo',    'GB', '00523874100'),
(2, 'Marcus Hale',      'US', '00398271456'),
(3, 'Yuki Tanaka',      'JP', '00614829337'),
(4, 'Elena Vasquez',    'ES', '00729104582'),
(5, 'Liam Osei',        'GH', '00841256790'),
(6, 'Sophie Laurent',   'FR', '00456183920'),
(7, 'Rafael Souza',     'BR', '00582947163'),
(8, 'Jin-Soo Park',     'KR', '00673018245');


-- ===================
-- SONGS
-- ===================

INSERT INTO song (id, title, iswc, registered_date) VALUES
(1,  'Midnight signal',     'T-927.314.825-6', '2023-03-15'),
(2,  'Velvet horizon',      'T-801.556.442-3', '2022-11-08'),
(3,  'Paper lanterns',      'T-615.223.901-1', '2024-01-22'),
(4,  'Ghost frequency',     'T-442.718.336-9', '2023-07-04'),
(5,  'Iron garden',         'T-558.902.114-7', '2024-05-18'),
(6,  'Coral drift',         'T-331.640.578-2', '2023-09-30'),
(7,  'Neon cathedral',      'T-219.487.663-5', '2024-02-14'),
(8,  'Salt and ember',      'T-774.325.890-8', '2022-06-01'),
(9,  'Hollow mountain',     'T-163.592.741-4', '2024-08-12'),
(10, 'Silver tongue',       'T-890.136.204-0', '2023-12-20');


-- ===================
-- SONG–WRITER BRIDGE
-- ===================
-- Ownership splits must add up to 100% per song

INSERT INTO song_writer (song_id, writer_id, role, share_pct) VALUES
-- Midnight signal: Aisha (60%) + Marcus (40%)
(1, 1, 'Composer & Lyricist', 60.00),
(1, 2, 'Composer',            40.00),
-- Velvet horizon: Aisha solo
(2, 1, 'Composer & Lyricist', 100.00),
-- Paper lanterns: Yuki (50%) + Jin-Soo (50%)
(3, 3, 'Composer',            50.00),
(3, 8, 'Lyricist',            50.00),
-- Ghost frequency: Marcus solo
(4, 2, 'Composer & Lyricist', 100.00),
-- Iron garden: Elena (50%) + Sophie (50%)
(5, 4, 'Composer',            50.00),
(5, 6, 'Lyricist',            50.00),
-- Coral drift: Liam (70%) + Rafael (30%)
(6, 5, 'Composer & Lyricist', 70.00),
(6, 7, 'Composer',            30.00),
-- Neon cathedral: Sophie solo
(7, 6, 'Composer & Lyricist', 100.00),
-- Salt and ember: Marcus (50%) + Aisha (50%)
(8, 2, 'Composer',            50.00),
(8, 1, 'Lyricist',            50.00),
-- Hollow mountain: Rafael solo
(9, 7, 'Composer & Lyricist', 100.00),
-- Silver tongue: Elena (40%) + Liam (35%) + Yuki (25%)
(10, 4, 'Composer',           40.00),
(10, 5, 'Lyricist',           35.00),
(10, 3, 'Composer',           25.00);


-- ===================
-- AGREEMENTS
-- ===================

INSERT INTO agreement (id, publisher_id, writer_id, deal_type, royalty_rate, advance_amount, start_date, end_date) VALUES
-- Meridian (GB) deals
(1,  1, 1, 'Co-publishing',  0.7500, 25000.00, '2022-01-01', NULL),
(2,  1, 2, 'Admin',          0.8500, 0.00,     '2023-01-01', '2026-12-31'),
(3,  1, 5, 'Co-publishing',  0.7000, 10000.00, '2023-06-01', NULL),
-- Atlas (US) deals
(4,  2, 2, 'Co-publishing',  0.7500, 50000.00, '2022-06-01', NULL),
(5,  2, 4, 'Admin',          0.8000, 0.00,     '2024-01-01', '2027-12-31'),
-- Sakura (JP) deals
(6,  3, 3, 'Sub-publishing', 0.7000, 15000.00, '2023-01-01', NULL),
(7,  3, 8, 'Sub-publishing', 0.7000, 12000.00, '2024-01-01', NULL),
-- Nova (BR) deals
(8,  4, 7, 'Co-publishing',  0.7500, 8000.00,  '2023-03-01', NULL),
(9,  4, 6, 'Admin',          0.8500, 0.00,     '2024-06-01', NULL);


-- ===================
-- RIGHTS SHARES
-- ===================
-- Different publishers control different songs in different territories

INSERT INTO rights_share (song_id, publisher_id, territory, right_type, share_pct, start_date, end_date) VALUES
-- Midnight signal: Meridian controls GB/US mechanical + performance
(1, 1, 'GB', 'Mechanical',  100.00, '2023-03-15', NULL),
(1, 1, 'GB', 'Performance', 100.00, '2023-03-15', NULL),
(1, 2, 'US', 'Mechanical',  100.00, '2023-03-15', NULL),
(1, 2, 'US', 'Performance', 100.00, '2023-03-15', NULL),
(1, 3, 'JP', 'Mechanical',  100.00, '2023-03-15', NULL),
-- Velvet horizon: Meridian worldwide
(2, 1, 'GB', 'Mechanical',  100.00, '2022-11-08', NULL),
(2, 1, 'US', 'Mechanical',  100.00, '2022-11-08', NULL),
(2, 1, 'DE', 'Mechanical',  100.00, '2022-11-08', NULL),
(2, 1, 'FR', 'Mechanical',  100.00, '2022-11-08', NULL),
-- Paper lanterns: Sakura in JP/KR, Meridian elsewhere
(3, 3, 'JP', 'Mechanical',  100.00, '2024-01-22', NULL),
(3, 3, 'KR', 'Mechanical',  100.00, '2024-01-22', NULL),
(3, 1, 'GB', 'Mechanical',  100.00, '2024-01-22', NULL),
(3, 1, 'US', 'Mechanical',  100.00, '2024-01-22', NULL),
-- Ghost frequency: Atlas in US, Meridian in GB
(4, 2, 'US', 'Mechanical',  100.00, '2023-07-04', NULL),
(4, 2, 'US', 'Performance', 100.00, '2023-07-04', NULL),
(4, 1, 'GB', 'Mechanical',  100.00, '2023-07-04', NULL),
-- Iron garden: Atlas in US/ES, Nova in BR
(5, 2, 'US', 'Mechanical',  100.00, '2024-05-18', NULL),
(5, 2, 'ES', 'Mechanical',  100.00, '2024-05-18', NULL),
(5, 4, 'BR', 'Mechanical',  100.00, '2024-05-18', NULL),
-- Coral drift: Nova in BR, Meridian in GB
(6, 4, 'BR', 'Mechanical',  100.00, '2023-09-30', NULL),
(6, 4, 'BR', 'Performance', 100.00, '2023-09-30', NULL),
(6, 1, 'GB', 'Mechanical',  100.00, '2023-09-30', NULL),
-- Neon cathedral: Meridian in GB/FR
(7, 1, 'GB', 'Mechanical',  100.00, '2024-02-14', NULL),
(7, 1, 'FR', 'Mechanical',  100.00, '2024-02-14', NULL),
-- Salt and ember: Meridian in GB, Atlas in US
(8, 1, 'GB', 'Mechanical',  100.00, '2022-06-01', NULL),
(8, 2, 'US', 'Mechanical',  100.00, '2022-06-01', NULL),
-- Hollow mountain: Nova in BR/MX
(9, 4, 'BR', 'Mechanical',  100.00, '2024-08-12', NULL),
(9, 4, 'MX', 'Mechanical',  100.00, '2024-08-12', NULL),
-- Silver tongue: Atlas in US, Sakura in JP/KR
(10, 2, 'US', 'Mechanical',  100.00, '2023-12-20', NULL),
(10, 3, 'JP', 'Mechanical',  100.00, '2023-12-20', NULL),
(10, 3, 'KR', 'Mechanical',  100.00, '2023-12-20', NULL);


-- ===================
-- FX RATES
-- ===================
-- Monthly average rates for 2025 + Q1 2026 (GBP as base payment currency)

INSERT INTO fx_rate (from_currency, to_currency, rate_date, rate, source) VALUES
-- USD → GBP
('USD', 'GBP', '2025-01-01', 0.7920, 'ECB'),
('USD', 'GBP', '2025-02-01', 0.7885, 'ECB'),
('USD', 'GBP', '2025-03-01', 0.7910, 'ECB'),
('USD', 'GBP', '2025-04-01', 0.7945, 'ECB'),
('USD', 'GBP', '2025-05-01', 0.7900, 'ECB'),
('USD', 'GBP', '2025-06-01', 0.7870, 'ECB'),
('USD', 'GBP', '2025-07-01', 0.7835, 'ECB'),
('USD', 'GBP', '2025-08-01', 0.7860, 'ECB'),
('USD', 'GBP', '2025-09-01', 0.7890, 'ECB'),
('USD', 'GBP', '2025-10-01', 0.7925, 'ECB'),
('USD', 'GBP', '2025-11-01', 0.7950, 'ECB'),
('USD', 'GBP', '2025-12-01', 0.7980, 'ECB'),
('USD', 'GBP', '2026-01-01', 0.8010, 'ECB'),
('USD', 'GBP', '2026-02-01', 0.7995, 'ECB'),
('USD', 'GBP', '2026-03-01', 0.8020, 'ECB'),
-- EUR → GBP
('EUR', 'GBP', '2025-01-01', 0.8580, 'ECB'),
('EUR', 'GBP', '2025-02-01', 0.8550, 'ECB'),
('EUR', 'GBP', '2025-03-01', 0.8565, 'ECB'),
('EUR', 'GBP', '2025-04-01', 0.8590, 'ECB'),
('EUR', 'GBP', '2025-05-01', 0.8610, 'ECB'),
('EUR', 'GBP', '2025-06-01', 0.8575, 'ECB'),
('EUR', 'GBP', '2025-07-01', 0.8540, 'ECB'),
('EUR', 'GBP', '2025-08-01', 0.8560, 'ECB'),
('EUR', 'GBP', '2025-09-01', 0.8585, 'ECB'),
('EUR', 'GBP', '2025-10-01', 0.8600, 'ECB'),
('EUR', 'GBP', '2025-11-01', 0.8620, 'ECB'),
('EUR', 'GBP', '2025-12-01', 0.8640, 'ECB'),
('EUR', 'GBP', '2026-01-01', 0.8660, 'ECB'),
('EUR', 'GBP', '2026-02-01', 0.8645, 'ECB'),
('EUR', 'GBP', '2026-03-01', 0.8670, 'ECB'),
-- JPY → GBP
('JPY', 'GBP', '2025-01-01', 0.005120, 'ECB'),
('JPY', 'GBP', '2025-02-01', 0.005080, 'ECB'),
('JPY', 'GBP', '2025-03-01', 0.005100, 'ECB'),
('JPY', 'GBP', '2025-04-01', 0.005140, 'ECB'),
('JPY', 'GBP', '2025-05-01', 0.005110, 'ECB'),
('JPY', 'GBP', '2025-06-01', 0.005070, 'ECB'),
('JPY', 'GBP', '2025-07-01', 0.005050, 'ECB'),
('JPY', 'GBP', '2025-08-01', 0.005090, 'ECB'),
('JPY', 'GBP', '2025-09-01', 0.005100, 'ECB'),
('JPY', 'GBP', '2025-10-01', 0.005130, 'ECB'),
('JPY', 'GBP', '2025-11-01', 0.005150, 'ECB'),
('JPY', 'GBP', '2025-12-01', 0.005160, 'ECB'),
('JPY', 'GBP', '2026-01-01', 0.005180, 'ECB'),
('JPY', 'GBP', '2026-02-01', 0.005170, 'ECB'),
('JPY', 'GBP', '2026-03-01', 0.005190, 'ECB'),
-- BRL → GBP
('BRL', 'GBP', '2025-01-01', 0.1580, 'ECB'),
('BRL', 'GBP', '2025-02-01', 0.1560, 'ECB'),
('BRL', 'GBP', '2025-03-01', 0.1570, 'ECB'),
('BRL', 'GBP', '2025-04-01', 0.1590, 'ECB'),
('BRL', 'GBP', '2025-05-01', 0.1575, 'ECB'),
('BRL', 'GBP', '2025-06-01', 0.1555, 'ECB'),
('BRL', 'GBP', '2025-07-01', 0.1540, 'ECB'),
('BRL', 'GBP', '2025-08-01', 0.1550, 'ECB'),
('BRL', 'GBP', '2025-09-01', 0.1565, 'ECB'),
('BRL', 'GBP', '2025-10-01', 0.1580, 'ECB'),
('BRL', 'GBP', '2025-11-01', 0.1595, 'ECB'),
('BRL', 'GBP', '2025-12-01', 0.1610, 'ECB'),
('BRL', 'GBP', '2026-01-01', 0.1620, 'ECB'),
('BRL', 'GBP', '2026-02-01', 0.1615, 'ECB'),
('BRL', 'GBP', '2026-03-01', 0.1630, 'ECB'),
-- KRW → GBP
('KRW', 'GBP', '2025-01-01', 0.000580, 'ECB'),
('KRW', 'GBP', '2025-06-01', 0.000575, 'ECB'),
('KRW', 'GBP', '2025-12-01', 0.000590, 'ECB'),
('KRW', 'GBP', '2026-01-01', 0.000595, 'ECB'),
('KRW', 'GBP', '2026-03-01', 0.000600, 'ECB'),
-- MXN → GBP
('MXN', 'GBP', '2025-01-01', 0.0395, 'ECB'),
('MXN', 'GBP', '2025-06-01', 0.0388, 'ECB'),
('MXN', 'GBP', '2025-12-01', 0.0402, 'ECB'),
('MXN', 'GBP', '2026-01-01', 0.0408, 'ECB'),
('MXN', 'GBP', '2026-03-01', 0.0412, 'ECB'),
-- GBP → GBP (identity, for domestic transactions)
('GBP', 'GBP', '2025-01-01', 1.000000, 'ECB'),
('GBP', 'GBP', '2026-01-01', 1.000000, 'ECB');


-- ===================
-- USAGE LINES
-- ===================
-- 15 months of streaming data across all 4 platforms
-- Data represents monthly aggregated reports from each DSP

-- Midnight signal — strong performer across GB, US, JP
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
-- 2024 (baseline year for growth comparison)
(1, 1, 'GB', 'Stream', 820000,  2788.00, 'GBP', '2024-01-01'),
(1, 1, 'GB', 'Stream', 850000,  2890.00, 'GBP', '2024-04-01'),
(1, 1, 'GB', 'Stream', 900000,  3060.00, 'GBP', '2024-07-01'),
(1, 1, 'GB', 'Stream', 870000,  2958.00, 'GBP', '2024-10-01'),
(1, 2, 'US', 'Stream', 680000,  3060.00, 'USD', '2024-01-01'),
(1, 2, 'US', 'Stream', 720000,  3240.00, 'USD', '2024-07-01'),
-- 2025
(1, 1, 'GB', 'Stream', 1200000, 4080.00, 'GBP', '2025-01-01'),
(1, 1, 'GB', 'Stream', 1350000, 4590.00, 'GBP', '2025-02-01'),
(1, 1, 'GB', 'Stream', 1180000, 4012.00, 'GBP', '2025-03-01'),
(1, 1, 'GB', 'Stream', 1420000, 4828.00, 'GBP', '2025-04-01'),
(1, 1, 'GB', 'Stream', 1500000, 5100.00, 'GBP', '2025-05-01'),
(1, 1, 'GB', 'Stream', 1380000, 4692.00, 'GBP', '2025-06-01'),
(1, 1, 'GB', 'Stream', 1250000, 4250.00, 'GBP', '2025-07-01'),
(1, 1, 'GB', 'Stream', 1300000, 4420.00, 'GBP', '2025-08-01'),
(1, 1, 'GB', 'Stream', 1150000, 3910.00, 'GBP', '2025-09-01'),
(1, 1, 'GB', 'Stream', 1100000, 3740.00, 'GBP', '2025-10-01'),
(1, 1, 'GB', 'Stream', 1280000, 4352.00, 'GBP', '2025-11-01'),
(1, 1, 'GB', 'Stream', 1400000, 4760.00, 'GBP', '2025-12-01'),
(1, 2, 'US', 'Stream', 980000,  4410.00, 'USD', '2025-01-01'),
(1, 2, 'US', 'Stream', 1050000, 4725.00, 'USD', '2025-04-01'),
(1, 2, 'US', 'Stream', 920000,  4140.00, 'USD', '2025-07-01'),
(1, 2, 'US', 'Stream', 1100000, 4950.00, 'USD', '2025-10-01'),
(1, 3, 'JP', 'Stream', 620000,  372000.00, 'JPY', '2025-01-01'),
(1, 3, 'JP', 'Stream', 580000,  348000.00, 'JPY', '2025-04-01'),
(1, 3, 'JP', 'Stream', 710000,  426000.00, 'JPY', '2025-07-01'),
(1, 3, 'JP', 'Stream', 690000,  414000.00, 'JPY', '2025-10-01'),
-- Q1 2026
(1, 1, 'GB', 'Stream', 1520000, 5168.00,  'GBP', '2026-01-01'),
(1, 1, 'GB', 'Stream', 1480000, 5032.00,  'GBP', '2026-02-01'),
(1, 1, 'GB', 'Stream', 1610000, 5474.00,  'GBP', '2026-03-01'),
(1, 2, 'US', 'Stream', 1180000, 5310.00,  'USD', '2026-01-01'),
(1, 3, 'JP', 'Stream', 750000,  450000.00, 'JPY', '2026-01-01');

-- Velvet horizon — Apple Music heavy
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(2, 2, 'GB', 'Stream', 950000,  3800.00, 'GBP', '2024-01-01'),
(2, 2, 'GB', 'Stream', 980000,  3920.00, 'GBP', '2024-07-01'),
(2, 2, 'GB', 'Stream', 1100000, 4400.00, 'GBP', '2025-01-01'),
(2, 2, 'GB', 'Stream', 1250000, 5000.00, 'GBP', '2025-04-01'),
(2, 2, 'GB', 'Stream', 1180000, 4720.00, 'GBP', '2025-07-01'),
(2, 2, 'GB', 'Stream', 1300000, 5200.00, 'GBP', '2025-10-01'),
(2, 1, 'DE', 'Stream', 420000,  1596.00, 'EUR', '2025-01-01'),
(2, 1, 'DE', 'Stream', 480000,  1824.00, 'EUR', '2025-07-01'),
(2, 4, 'FR', 'Stream', 310000,  1178.00, 'EUR', '2025-01-01'),
(2, 4, 'FR', 'Stream', 350000,  1330.00, 'EUR', '2025-07-01'),
(2, 2, 'GB', 'Stream', 1420000, 5680.00, 'GBP', '2026-01-01'),
(2, 2, 'GB', 'Stream', 1380000, 5520.00, 'GBP', '2026-02-01'),
(2, 2, 'GB', 'Stream', 1450000, 5800.00, 'GBP', '2026-03-01');

-- Paper lanterns — big in Japan & Korea
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(3, 1, 'JP', 'Stream', 1800000, 1080000.00, 'JPY', '2024-01-01'),
(3, 1, 'JP', 'Stream', 1650000, 990000.00,  'JPY', '2024-07-01'),
(3, 1, 'JP', 'Stream', 2100000, 1260000.00, 'JPY', '2025-01-01'),
(3, 1, 'JP', 'Stream', 2350000, 1410000.00, 'JPY', '2025-04-01'),
(3, 1, 'JP', 'Stream', 2200000, 1320000.00, 'JPY', '2025-07-01'),
(3, 1, 'JP', 'Stream', 2500000, 1500000.00, 'JPY', '2025-10-01'),
(3, 3, 'KR', 'Stream', 890000,  534000.00,  'KRW', '2025-01-01'),
(3, 3, 'KR', 'Stream', 1100000, 660000.00,  'KRW', '2025-07-01'),
(3, 2, 'GB', 'Stream', 340000,  1360.00,    'GBP', '2025-01-01'),
(3, 2, 'GB', 'Stream', 380000,  1520.00,    'GBP', '2025-07-01'),
(3, 1, 'JP', 'Stream', 2650000, 1590000.00, 'JPY', '2026-01-01'),
(3, 1, 'JP', 'Stream', 2720000, 1632000.00, 'JPY', '2026-02-01'),
(3, 1, 'JP', 'Stream', 2580000, 1548000.00, 'JPY', '2026-03-01');

-- Ghost frequency — YouTube heavy, US market
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(4, 3, 'US', 'Stream', 1500000, 3750.00, 'USD', '2024-01-01'),
(4, 3, 'US', 'Stream', 1620000, 4050.00, 'USD', '2024-07-01'),
(4, 3, 'US', 'Stream', 2100000, 5250.00, 'USD', '2025-01-01'),
(4, 3, 'US', 'Stream', 2400000, 6000.00, 'USD', '2025-04-01'),
(4, 3, 'US', 'Stream', 2250000, 5625.00, 'USD', '2025-07-01'),
(4, 3, 'US', 'Stream', 2600000, 6500.00, 'USD', '2025-10-01'),
(4, 1, 'GB', 'Stream', 510000,  1734.00, 'GBP', '2025-01-01'),
(4, 1, 'GB', 'Stream', 580000,  1972.00, 'GBP', '2025-07-01'),
(4, 3, 'US', 'Stream', 2800000, 7000.00, 'USD', '2026-01-01'),
(4, 3, 'US', 'Stream', 2750000, 6875.00, 'USD', '2026-02-01'),
(4, 3, 'US', 'Stream', 2900000, 7250.00, 'USD', '2026-03-01');

-- Iron garden — European spread across Spotify & Deezer
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(5, 1, 'ES', 'Stream', 480000,  1440.00, 'EUR', '2024-01-01'),
(5, 1, 'ES', 'Stream', 520000,  1560.00, 'EUR', '2024-07-01'),
(5, 1, 'ES', 'Stream', 680000,  2040.00, 'EUR', '2025-01-01'),
(5, 1, 'ES', 'Stream', 750000,  2250.00, 'EUR', '2025-04-01'),
(5, 1, 'ES', 'Stream', 810000,  2430.00, 'EUR', '2025-07-01'),
(5, 1, 'ES', 'Stream', 720000,  2160.00, 'EUR', '2025-10-01'),
(5, 4, 'BR', 'Stream', 390000,  1950.00, 'BRL', '2025-01-01'),
(5, 4, 'BR', 'Stream', 450000,  2250.00, 'BRL', '2025-07-01'),
(5, 2, 'US', 'Stream', 280000,  1260.00, 'USD', '2025-01-01'),
(5, 2, 'US', 'Stream', 320000,  1440.00, 'USD', '2025-07-01'),
(5, 1, 'ES', 'Stream', 880000,  2640.00, 'EUR', '2026-01-01'),
(5, 1, 'ES', 'Stream', 910000,  2730.00, 'EUR', '2026-02-01'),
(5, 1, 'ES', 'Stream', 850000,  2550.00, 'EUR', '2026-03-01');

-- Coral drift — Brazilian & UK
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(6, 1, 'BR', 'Stream', 320000,  1600.00, 'BRL', '2024-01-01'),
(6, 1, 'BR', 'Stream', 350000,  1750.00, 'BRL', '2024-07-01'),
(6, 1, 'BR', 'Stream', 580000,  2900.00, 'BRL', '2025-01-01'),
(6, 1, 'BR', 'Stream', 720000,  3600.00, 'BRL', '2025-04-01'),
(6, 1, 'BR', 'Stream', 810000,  4050.00, 'BRL', '2025-07-01'),
(6, 1, 'BR', 'Stream', 950000,  4750.00, 'BRL', '2025-10-01'),
(6, 2, 'GB', 'Stream', 210000,  840.00,  'GBP', '2025-01-01'),
(6, 2, 'GB', 'Stream', 250000,  1000.00, 'GBP', '2025-07-01'),
(6, 1, 'BR', 'Stream', 1100000, 5500.00, 'BRL', '2026-01-01'),
(6, 1, 'BR', 'Stream', 1050000, 5250.00, 'BRL', '2026-02-01'),
(6, 1, 'BR', 'Stream', 1180000, 5900.00, 'BRL', '2026-03-01');

-- Neon cathedral — French + UK on Deezer
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(7, 4, 'FR', 'Stream', 420000, 1596.00, 'EUR', '2025-01-01'),
(7, 4, 'FR', 'Stream', 480000, 1824.00, 'EUR', '2025-04-01'),
(7, 4, 'FR', 'Stream', 510000, 1938.00, 'EUR', '2025-07-01'),
(7, 4, 'FR', 'Stream', 550000, 2090.00, 'EUR', '2025-10-01'),
(7, 1, 'GB', 'Stream', 290000, 986.00,  'GBP', '2025-01-01'),
(7, 1, 'GB', 'Stream', 330000, 1122.00, 'GBP', '2025-07-01'),
(7, 4, 'FR', 'Stream', 600000, 2280.00, 'EUR', '2026-01-01'),
(7, 4, 'FR', 'Stream', 580000, 2204.00, 'EUR', '2026-02-01'),
(7, 4, 'FR', 'Stream', 620000, 2356.00, 'EUR', '2026-03-01');

-- Salt and ember — steady catalogue track
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(8, 1, 'GB', 'Stream', 180000, 612.00,  'GBP', '2025-01-01'),
(8, 1, 'GB', 'Stream', 190000, 646.00,  'GBP', '2025-04-01'),
(8, 1, 'GB', 'Stream', 175000, 595.00,  'GBP', '2025-07-01'),
(8, 1, 'GB', 'Stream', 200000, 680.00,  'GBP', '2025-10-01'),
(8, 2, 'US', 'Stream', 320000, 1440.00, 'USD', '2025-01-01'),
(8, 2, 'US', 'Stream', 350000, 1575.00, 'USD', '2025-07-01'),
(8, 1, 'GB', 'Stream', 210000, 714.00,  'GBP', '2026-01-01'),
(8, 2, 'US', 'Stream', 380000, 1710.00, 'USD', '2026-01-01');

-- Hollow mountain — Latin America growth story
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(9, 1, 'BR', 'Stream', 180000, 900.00,   'BRL', '2024-07-01'),
(9, 1, 'BR', 'Stream', 220000, 1100.00,  'BRL', '2024-10-01'),
(9, 1, 'BR', 'Stream', 450000, 2250.00,  'BRL', '2025-01-01'),
(9, 1, 'BR', 'Stream', 620000, 3100.00,  'BRL', '2025-04-01'),
(9, 1, 'BR', 'Stream', 780000, 3900.00,  'BRL', '2025-07-01'),
(9, 1, 'BR', 'Stream', 910000, 4550.00,  'BRL', '2025-10-01'),
(9, 3, 'MX', 'Stream', 180000, 4500.00,  'MXN', '2025-01-01'),
(9, 3, 'MX', 'Stream', 250000, 6250.00,  'MXN', '2025-07-01'),
(9, 1, 'BR', 'Stream', 1050000, 5250.00, 'BRL', '2026-01-01'),
(9, 3, 'MX', 'Stream', 310000, 7750.00,  'MXN', '2026-01-01');

-- Silver tongue — multi-territory
INSERT INTO usage_line (song_id, platform_id, territory, usage_type, quantity, revenue, currency, period) VALUES
(10, 1, 'US', 'Stream', 380000,  1710.00,   'USD', '2024-01-01'),
(10, 1, 'US', 'Stream', 410000,  1845.00,   'USD', '2024-07-01'),
(10, 1, 'US', 'Stream', 520000,  2340.00,   'USD', '2025-01-01'),
(10, 1, 'US', 'Stream', 580000,  2610.00,   'USD', '2025-04-01'),
(10, 1, 'US', 'Stream', 550000,  2475.00,   'USD', '2025-07-01'),
(10, 1, 'US', 'Stream', 610000,  2745.00,   'USD', '2025-10-01'),
(10, 3, 'JP', 'Stream', 420000,  252000.00, 'JPY', '2025-01-01'),
(10, 3, 'JP', 'Stream', 480000,  288000.00, 'JPY', '2025-07-01'),
(10, 3, 'KR', 'Stream', 290000,  174000.00, 'KRW', '2025-01-01'),
(10, 3, 'KR', 'Stream', 340000,  204000.00, 'KRW', '2025-07-01'),
(10, 1, 'US', 'Stream', 650000,  2925.00,   'USD', '2026-01-01'),
(10, 3, 'JP', 'Stream', 510000,  306000.00, 'JPY', '2026-01-01');


-- ===================
-- ROYALTY CALCULATIONS
-- ===================
-- Calculated royalties for Q1 2026 period
-- Shows the full chain: gross → share → deductions → tax → FX → net

INSERT INTO royalty_calc (agreement_id, song_id, territory, right_type, gross_revenue, share_pct_applied, share_amount, deductions, withholding_tax, original_currency, payment_currency, fx_rate_used, net_payable, period) VALUES
-- Aisha Okonkwo (agreement 1, Meridian GB) — domestic, no withholding
(1, 1, 'GB', 'Mechanical', 15674.00, 60.00, 9404.40, 470.22, 0.00, 'GBP', 'GBP', 1.000000, 8934.18, '2026-01-01'),
(1, 2, 'GB', 'Mechanical', 17000.00, 100.00, 17000.00, 850.00, 0.00, 'GBP', 'GBP', 1.000000, 16150.00, '2026-01-01'),
(1, 8, 'GB', 'Mechanical', 714.00, 50.00, 357.00, 17.85, 0.00, 'GBP', 'GBP', 1.000000, 339.15, '2026-01-01'),

-- Marcus Hale (agreement 4, Atlas US) — US withholding 15%
(4, 1, 'US', 'Mechanical', 5310.00, 40.00, 2124.00, 106.20, 318.60, 'USD', 'USD', 1.000000, 1699.20, '2026-01-01'),
(4, 4, 'US', 'Mechanical', 21125.00, 100.00, 21125.00, 1056.25, 3168.75, 'USD', 'USD', 1.000000, 16900.00, '2026-01-01'),
(4, 8, 'US', 'Mechanical', 1710.00, 50.00, 855.00, 42.75, 128.25, 'USD', 'USD', 1.000000, 684.00, '2026-01-01'),

-- Yuki Tanaka (agreement 6, Sakura JP) — Japan withholding 10%, FX JPY→GBP
(6, 3, 'JP', 'Mechanical', 4770000.00, 50.00, 2385000.00, 119250.00, 238500.00, 'JPY', 'GBP', 0.005180, 10498.55, '2026-01-01'),
(6, 10, 'JP', 'Mechanical', 306000.00, 25.00, 76500.00, 3825.00, 7650.00, 'JPY', 'GBP', 0.005180, 337.01, '2026-01-01'),

-- Elena Vasquez (agreement 5, Atlas US) — via EUR, 10% withholding
(5, 5, 'ES', 'Mechanical', 7920.00, 50.00, 3960.00, 198.00, 396.00, 'EUR', 'GBP', 0.866000, 2912.62, '2026-01-01'),

-- Liam Osei (agreement 3, Meridian GB) — Ghana withholding 15%
(3, 6, 'GB', 'Mechanical', 840.00, 70.00, 588.00, 29.40, 88.20, 'GBP', 'GBP', 1.000000, 470.40, '2026-01-01'),
(3, 10, 'US', 'Mechanical', 2925.00, 35.00, 1023.75, 51.19, 153.56, 'USD', 'GBP', 0.801000, 656.22, '2026-01-01'),

-- Sophie Laurent (agreement 9, Nova BR) — via EUR
(9, 5, 'ES', 'Mechanical', 7920.00, 50.00, 3960.00, 198.00, 0.00, 'EUR', 'GBP', 0.866000, 3255.59, '2026-01-01'),
(9, 7, 'FR', 'Mechanical', 6840.00, 100.00, 6840.00, 342.00, 0.00, 'EUR', 'GBP', 0.866000, 5627.21, '2026-01-01'),

-- Rafael Souza (agreement 8, Nova BR) — Brazil withholding 15%, FX BRL→GBP
(8, 6, 'BR', 'Mechanical', 16650.00, 30.00, 4995.00, 249.75, 749.25, 'BRL', 'GBP', 0.163000, 651.27, '2026-01-01'),
(8, 9, 'BR', 'Mechanical', 5250.00, 100.00, 5250.00, 262.50, 787.50, 'BRL', 'GBP', 0.163000, 684.63, '2026-01-01'),

-- Jin-Soo Park (agreement 7, Sakura JP) — KR withholding 10%
(7, 3, 'JP', 'Mechanical', 4770000.00, 50.00, 2385000.00, 119250.00, 238500.00, 'JPY', 'GBP', 0.005180, 10498.55, '2026-01-01');


-- ===================
-- STATEMENTS
-- ===================

INSERT INTO statement (id, payee_id, payee_type, period_start, period_end, total_amount, currency, status) VALUES
(1, 1, 'writer', '2026-01-01', '2026-03-31', 25423.33, 'GBP', 'approved'),
(2, 2, 'writer', '2026-01-01', '2026-03-31', 19283.20, 'USD', 'approved'),
(3, 3, 'writer', '2026-01-01', '2026-03-31', 10835.56, 'GBP', 'approved'),
(4, 4, 'writer', '2026-01-01', '2026-03-31', 2912.62,  'GBP', 'approved'),
(5, 5, 'writer', '2026-01-01', '2026-03-31', 1126.62,  'GBP', 'draft'),
(6, 6, 'writer', '2026-01-01', '2026-03-31', 8882.80,  'GBP', 'approved'),
(7, 7, 'writer', '2026-01-01', '2026-03-31', 1335.90,  'GBP', 'draft'),
(8, 8, 'writer', '2026-01-01', '2026-03-31', 10498.55, 'GBP', 'approved');


-- ===================
-- PAYMENTS
-- ===================

INSERT INTO payment (statement_id, payment_date, amount, currency, payment_method, reference) VALUES
(1, '2026-03-28', 25423.33, 'GBP', 'Bank transfer', 'MER-2026-Q1-001'),
(2, '2026-03-28', 19283.20, 'USD', 'Bank transfer', 'ATL-2026-Q1-002'),
(3, '2026-03-28', 10835.56, 'GBP', 'Bank transfer', 'SAK-2026-Q1-003'),
(4, '2026-03-28', 2912.62,  'GBP', 'Bank transfer', 'ATL-2026-Q1-004'),
(6, '2026-03-28', 8882.80,  'GBP', 'Bank transfer', 'NOV-2026-Q1-006'),
(8, '2026-03-28', 10498.55, 'GBP', 'Bank transfer', 'SAK-2026-Q1-008');

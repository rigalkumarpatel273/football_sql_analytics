-- seed.sql

-- 1. Populate Teams
INSERT INTO teams (team_name, stadium, founded_year) VALUES
('Manchester City', 'Etihad Stadium', 1880),
('Real Madrid', 'Santiago Bernabéu', 1902),
('PSG', 'Parc des Princes', 1970),
('Bayern Munich', 'Allianz Arena', 1900),
('Arsenal', 'Emirates Stadium', 1886);

-- 2. Populate Players
INSERT INTO players (player_name, position, nationality, market_value_euros, team_id) VALUES
('Erling Haaland', 'Forward', 'Norway', 180000000.00, 1),
('Kevin De Bruyne', 'Midfielder', 'Belgium', 60000000.00, 1),
('Kylian Mbappé', 'Forward', 'France', 180000000.00, 2),
('Jude Bellingham', 'Midfielder', 'England', 140000000.00, 2),
('Ousmane Dembélé', 'Forward', 'France', 60000000.00, 3),
('Harry Kane', 'Forward', 'England', 110000000.00, 4),
('Jamal Musiala', 'Midfielder', 'Germany', 110000000.00, 4),
('Bukayo Saka', 'Forward', 'England', 130000000.00, 5),
('Martin Ødegaard', 'Midfielder', 'Norway', 95000000.00, 5);

-- 3. Populate Matches
INSERT INTO matches (home_team_id, away_team_id, match_date, home_score, away_score, season) VALUES
(2, 1, '2025-04-09', 3, 3, '2024/2025'),
(1, 2, '2025-04-17', 1, 1, '2024/2025'),
(4, 5, '2025-04-17', 1, 0, '2024/2025'),
(1, 5, '2025-09-22', 2, 2, '2025/2026'),
(2, 3, '2025-11-26', 2, 0, '2025/2026');

-- 4. Populate Match Events
INSERT INTO match_events (match_id, player_id, minute, event_type) VALUES
(1, 4, 12, 'Goal'),      -- Bellingham goals/assists
(1, 2, 66, 'Goal'),      -- De Bruyne
(1, 1, 79, 'Assist'),    -- Haaland
(2, 2, 76, 'Goal'),      -- De Bruyne
(3, 6, 63, 'Goal'),      -- Kane
(4, 1, 9, 'Goal'),       -- Haaland
(4, 8, 22, 'Goal'),      -- Saka
(4, 1, 98, 'Goal'),      -- Haaland late equalizer
(5, 3, 44, 'Goal'),      -- Mbappé
(5, 4, 74, 'Goal');      -- Bellingham

-- 5. Populate Transfers
INSERT INTO transfers (player_id, from_team_id, to_team_id, transfer_fee_euros, transfer_date) VALUES
(3, 3, 2, 0.00, '2024-07-01'),          -- Mbappé free transfer PSG to Real Madrid
(4, 4, 2, 103000000.00, '2023-07-01'),  -- Bellingham Dortmund to Real Madrid (Simulated via NULL/Teams)
(6, 5, 4, 95000000.00, '2023-08-11');   -- Kane to Bayern
-- schema.sql

CREATE TABLE teams (
    team_id SERIAL PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    stadium VARCHAR(100),
    founded_year INT
);

CREATE TABLE players (
    player_id SERIAL PRIMARY KEY,
    player_name VARCHAR(150) NOT NULL,
    position VARCHAR(50),
    nationality VARCHAR(50),
    market_value_euros NUMERIC(15, 2),
    team_id INT REFERENCES teams(team_id) ON DELETE SET NULL
);

CREATE TABLE matches (
    match_id SERIAL PRIMARY KEY NOT NULL,
    home_team_id INT REFERENCES teams(team_id) ON DELETE CASCADE,
    away_team_id INT REFERENCES teams(team_id) ON DELETE CASCADE,
    match_date DATETIME,
    home_score INT,
    away_score INT,
    season VARCHAR(50)
);

CREATE TABLE match_events (
    event_id SERIAL PRIMARY KEY NOT NULL,
    match_id INT REFERENCES matches(match_id) ON DELETE CASCADE,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    minute INT,
    event_type VARCHAR(50)
);

CREATE TABLE transfers (
    transfer_id SERIAL PRIMARY KEY NOT NULL,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    from_team_id INT REFERENCES teams(team_id) ON DELETE CASCADE,
    to_team_id INT REFERENCES teams(team_id) ON DELETE CASCADE,
    transfer_fee_euros INT,
    transfer_date DATETIME
);
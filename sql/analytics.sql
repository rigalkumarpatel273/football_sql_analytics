-- Challenge 1: The Transfer Accounting Report
-- Objective: Find the total money spent on player transfers by each acquiring team.
SELECT tms.team_name, SUM(tfs.transfer_fee_euros) AS total_spent_euros
FROM teams tms
INNER JOIN transfers tfs ON tms.team_id = tfs.to_team_id
GROUP BY tms.team_name;


-- Challenge 2: The Goal-Scoring Leaderboard
-- Objective: Rank our top-scoring players based on match tracking events.
SELECT COUNT(me.player_id) AS No_of_Goals, p.player_name As player_name
FROM match_events me
INNER JOIN players p ON me.player_id = p.player_id
WHERE event_type = 'Goal'
GROUP BY p.player_name
ORDER BY COUNT(me.player_id) DESC;


-- Challenge 3: The Transfer Net Spend Balance Sheet
-- Objective: Calculate total earnings, total spending, and net balance for each team.
SELECT 
    t.team_name,
    COALESCE(SUM(t_out.transfer_fee_euros), 0) AS total_earned_euros,
    COALESCE(SUM(t_in.transfer_fee_euros), 0) AS total_spent_euros,
    COALESCE(SUM(t_out.transfer_fee_euros), 0) - COALESCE(SUM(t_in.transfer_fee_euros), 0) AS net_balance_euros
FROM teams t
LEFT JOIN transfers t_out ON t.team_id = t_out.from_team_id
LEFT JOIN transfers t_in ON t.team_id = t_in.to_team_id
GROUP BY t.team_name
ORDER BY net_balance_euros DESC;

-- Challenge 4: Disciplinary & Fair Play Analysis
-- Objective: The league wants to audit team discipline to hand out a "Fair Play" award, but they 
-- also want to see if aggressive teams win more matches. We need to aggregate disciplinary actions
-- per team.
WITH cards_calculated AS(
    SELECT t.team_name,
        COUNT(CASE WHEN me.event_type = 'Red Card' THEN 1 END) AS red_cards,
        COUNT(CASE WHEN me.event_type = 'Yellow Card' THEN 1 END) AS yellow_cards
    FROM teams t
    INNER JOIN players p ON t.team_id = p.team_id
    INNER JOIN match_events me ON p.player_id = me.player_id
    GROUP BY t.team_name
)
SELECT cc.team_name, cc.red_cards, cc.yellow_cards, (cc.yellow_cards + (3 * cc.red_cards)) AS discipline_score
FROM cards_calculated cc
ORDER BY discipline_score DESC
LIMIT 3;

-- Challenge 5: The Form Guide & Momentum Tracker
-- Objective: The coaching staff wants to analyze team momentum. They need to see a running total of
-- points accumulated by a specific team across the season to visualize their form graph.
WITH team_matches AS(
    SELECT match_date, home_team_id AS team_id,
            CASE 
                WHEN home_score > away_score THEN 3 
                WHEN home_score = away_score THEN 1
                WHEN home_score < away_score THEN 0
            END AS points_earned
    FROM matches
    UNION ALL
    SELECT match_date, away_team_id AS team_id,
            CASE 
                WHEN away_score > home_score THEN 3
                WHEN away_score = home_score THEN 1
                WHEN away_score < home_score THEN 0 
            END AS points_earned
    FROM matches
)
SELECT tm.match_date, tm.team_id, t.team_name,
        SUM(points_earned) OVER(
            PARTITION BY tm.team_id
            ORDER BY tm.match_date
        ) AS points_accumulated
FROM team_matches tm
INNER JOIN teams t ON t.team_id = tm.team_id;

-- Challenge 6: The Live League Table Generator
-- Objective: The business stakeholders want a master query that dynamically generates a classic, 
-- live league table. It needs to look exactly like what you’d see on ESPN or BBC Sport.
WITH team_matches AS(
    SELECT home_score AS goals_scored, home_team_id AS team_id, away_score AS goals_conceded,
        CASE 
            WHEN home_score > away_score THEN 3
            WHEN home_score = away_score THEN 1
            ELSE 0
        END AS result,
        CASE WHEN home_score > away_score THEN 1 ELSE 0 END AS is_win,
        CASE WHEN home_score = away_score THEN 1 ELSE 0 END AS is_draw,
        CASE WHEN home_score < away_score THEN 1 ELSE 0 END AS is_loss
    FROM matches
    UNION ALL
    SELECT away_score AS goals_scored, away_team_id AS team_id, home_score AS goals_conceded,
        CASE
            WHEN away_score > home_score THEN 3
            WHEN away_score = home_score THEN 1
            ELSE 0
        END AS result,
        CASE WHEN away_score > home_score THEN 1 ELSE 0 END AS is_win,
        CASE WHEN away_score = home_score THEN 1 ELSE 0 END AS is_draw,
        CASE WHEN away_score < home_score THEN 1 ELSE 0 END AS is_loss
    FROM matches
)
SELECT t.team_name, COUNT(tm.team_id) AS matches_played, SUM(tm.goals_scored) AS goals_scored, 
        SUM(tm.goals_conceded) AS goals_conceded, (SUM(tm.goals_scored) - SUM(tm.goals_conceded)) AS goals_difference,
        SUM(tm.result) AS total_points, SUM(tm.is_win) AS Wins, SUM(tm.is_draw) AS Draws, SUM(tm.is_loss) AS Loss
FROM team_matches tm
INNER JOIN teams t ON t.team_id = tm.team_id
GROUP BY t.team_name
ORDER BY total_points DESC, goals_difference DESC, goals_scored DESC;

-- Challenge 7: The Unbroken Streak Tracker
-- Objective: The analytics team needs to identify top-performing clubs riding active momentum. Your task is to calculate each team's 
-- longest winning streak across the season.
WITH team_matches AS (
    SELECT home_team_id AS team_id, match_date,
           CASE WHEN home_score > away_score THEN 1 ELSE 0 END AS is_win
    FROM matches
    UNION ALL
    SELECT away_team_id AS team_id, match_date,
           CASE WHEN away_score > home_score THEN 1 ELSE 0 END AS is_win
    FROM matches
),
streak_groups AS (
    SELECT team_id, is_win,
           -- Running total of non-wins (is_win = 0) creates a unique ID for each winning run!
           SUM(CASE WHEN is_win = 0 THEN 1 ELSE 0 END) OVER (
               PARTITION BY team_id 
               ORDER BY match_date
           ) AS streak_group
    FROM team_matches
),
streak_counts AS (
    SELECT team_id, 
           COUNT(*) AS streak_length
    FROM streak_groups
    WHERE is_win = 1 -- We only count the winning matches in each group
    GROUP BY team_id, streak_group
)
SELECT t.team_name, 
       MAX(sc.streak_length) AS longest_winning_streak
FROM streak_counts sc
INNER JOIN teams t ON t.team_id = sc.team_id
GROUP BY t.team_id, t.team_name
ORDER BY longest_winning_streak DESC;

-- Challenge 8: The Clutch Performer Index
-- Objective: The coaching staff wants to identify players who produce high-impact results with efficiency. Your task is to calculate
-- player-level performance metrics, 
-- focusing on goal scoring efficiency per minute played and discipline impact.
WITH team_matches AS (
    SELECT home_team_id AS team_id FROM matches
    UNION ALL
    SELECT away_team_id AS team_id FROM matches
),
team_match_counts AS (
    SELECT team_id, COUNT(*) AS total_matches
    FROM team_matches
    GROUP BY team_id
),
player_goals AS (
    SELECT player_id, COUNT(*) AS goals
    FROM match_events
    WHERE event_type = 'Goal'
    GROUP BY player_id
    HAVING COUNT(*) >= 3
)
SELECT 
    p.player_name,
    t.team_name,
    pg.goals,
    (tmc.total_matches * 90) AS total_minutes_played,
    ROUND((tmc.total_matches * 90.0) / pg.goals, 2) AS minutes_per_goal
FROM player_goals pg
INNER JOIN players p ON p.player_id = pg.player_id
INNER JOIN teams t ON t.team_id = p.team_id
INNER JOIN team_match_counts tmc ON tmc.team_id = p.team_id
ORDER BY minutes_per_goal ASC;

-- Challenge 9: The Value-For-Money Matrix
-- Objective: The sporting director wants to evaluate transfer market efficiency. Calculate each player's cost efficiency based on their
-- goal contribution.
WITH player_buying_goals AS (
    SELECT 
        me.player_id, 
        t.to_team_id AS team_id, 
        COUNT(*) AS total_goals
    FROM match_events me
    INNER JOIN matches m ON m.match_id = me.match_id
    INNER JOIN transfers t ON t.player_id = me.player_id
    WHERE me.event_type = 'Goal'
      -- Ensure the match was played by the buying team
      AND (m.home_team_id = t.to_team_id OR m.away_team_id = t.to_team_id)
    GROUP BY me.player_id, t.to_team_id
)
SELECT 
    p.player_name, 
    st.team_name AS selling_team, 
    bt.team_name AS buying_team, 
    t.transfer_fee_euros,
    pbg.total_goals,
    ROUND(t.transfer_fee_euros / pbg.total_goals, 2) AS cost_per_goal 
FROM transfers t
INNER JOIN player_buying_goals pbg ON t.player_id = pbg.player_id AND t.to_team_id = pbg.team_id
INNER JOIN players p ON p.player_id = t.player_id
INNER JOIN teams st ON st.team_id = t.from_team_id
INNER JOIN teams bt ON bt.team_id = t.to_team_id
WHERE t.transfer_fee_euros > 0
ORDER BY cost_per_goal ASC;

-- Challenge 10: Player Discipline & Fair Play Matrix
-- Business Context: The sporting director wants to evaluate squad discipline across teams. Yellow cards and red cards cost teams crucial
-- points and lead to suspensions.
-- We need to calculate a Discipline Score for each player and identify the teams with the highest disciplinary risks.
WITH cards_calculated AS(
    SELECT player_id,
        COUNT(CASE WHEN event_type = 'Yellow Card' THEN 1 END) AS yellow_cards,
        COUNT(CASE WHEN event_type = 'Red Card' THEN 1 END) AS red_cards
    FROM match_events
    GROUP BY player_id
)
SELECT p.player_name, t.team_name, cc.red_cards, cc.yellow_cards,
        (cc.red_cards*3)+cc.yellow_cards AS discipline_score
FROM players p 
INNER JOIN teams t ON p.team_id = t.team_id
INNER JOIN cards_calculated cc ON p.player_id = cc.player_id
WHERE cc.yellow_cards > 0 OR cc.red_cards > 0
ORDER BY discipline_score DESC;

-- Challenge 11: Home Advantage & Goal Margin Matrix
-- Business Context: The performance analytics team wants to measure "Home Field Advantage." They need a breakdown of each team's home
-- performance, including total home matches played, home goals scored, home goals conceded, and average goal margin at their home stadium.
WITH home_performance AS (
    SELECT 
        home_team_id, 
        COUNT(*) AS total_home_games, 
        SUM(home_score) AS goals_scored, 
        SUM(away_score) AS goals_conceded,
        SUM(home_score) - SUM(away_score) AS total_margin
    FROM matches
    GROUP BY home_team_id
)
SELECT 
    t.team_name, 
    t.stadium,
    hp.total_home_games, 
    hp.goals_scored, 
    hp.goals_conceded,
    ROUND(hp.total_margin::numeric / hp.total_home_games, 2) AS avg_home_margin
FROM home_performance hp
INNER JOIN teams t ON hp.home_team_id = t.team_id
WHERE hp.total_home_games >= 1
ORDER BY avg_home_margin DESC;

-- Challenge 12: The Clutch Performers (Late-Game Impact)
-- Business Context: The coaching staff wants to identify "clutch" players who impact games when the pressure is highest. They need a list
-- of players who scored goals in the 80th minute or later across all matches, along with their total late-game goal count and their 
-- percentage of total goals scored late in matches.
WITH goals_count AS(
    SELECT player_id, COUNT(event_type) AS total_goals,
        COUNT(CASE WHEN minute >= 80 THEN 1 END) AS late_impact_goals
    FROM match_events
    WHERE event_type = 'Goal'
    GROUP BY player_id
)
SELECT p.player_name, t.team_name, gc.total_goals, gc.late_impact_goals, 
        ROUND((gc.late_impact_goals::NUMERIC/gc.total_goals::NUMERIC) * 100,2) AS late_goal_cent
FROM goals_count gc
INNER JOIN players p ON p.player_id = gc.player_id
INNER JOIN teams t ON p.team_id = t.team_id
WHERE gc.late_impact_goals > 0
ORDER BY gc.late_impact_goals DESC,late_goal_cent DESC;

-- Challenge 13: Player Transfer Value ROI (Goals per €1M Spent)
-- Business Context: The finance committee wants a clear return-on-investment (ROI) metric for transfer spend. Instead of looking at cost
-- per goal, they want to evaluate Goals Scored per €1 Million Spent on players bought by each team.
WITH player_buying_goals AS (
    SELECT 
        me.player_id, 
        t.to_team_id AS team_id, 
        COUNT(*) AS total_goals
    FROM match_events me
    INNER JOIN matches m ON m.match_id = me.match_id
    INNER JOIN transfers t ON t.player_id = me.player_id
    WHERE me.event_type = 'Goal'
      -- Ensure the match was played by the buying team
      AND (m.home_team_id = t.to_team_id OR m.away_team_id = t.to_team_id)
    GROUP BY me.player_id, t.to_team_id
)
SELECT p.player_name, bt.team_name, st.team_name, t.transfer_fee_euros, pbg.total_goals,
        ROUND((pbg.total_goals::NUMERIC*1000000)/t.transfer_fee_euros, 2) AS goals_per_million
FROM transfers t
INNER JOIN player_buying_goals pbg ON t.player_id = pbg.player_id AND t.to_team_id = pbg.team_id
INNER JOIN players p ON p.player_id = t.player_id
INNER JOIN teams st ON st.team_id = t.from_team_id
INNER JOIN teams bt ON bt.team_id = t.to_team_id
WHERE t.transfer_fee_euros >= 1000000 AND pbg.total_goals > 0
ORDER BY goals_per_million DESC;

-- Challenge #14: Head-to-Head Team Matrix & Goal Margins
-- Business Context: The rivalry analytics team wants to evaluate team performance against specific rivals. They need a head-to-head match
-- summary showing total matches played, home wins, away wins, draws, and net goal margins between pairs of teams.
WITH team_performance AS(
    SELECT home_team_id, away_team_id, COUNT(*) AS total_matches,
        COUNT(CASE WHEN home_score > away_score THEN 1 END) AS home_wins,
        COUNT(CASE WHEN away_score > home_score THEN 1 END) AS away_wins,
        COUNT(CASE WHEN home_score = away_score THEN 1 END) AS draws,
        SUM(home_score) - SUM(away_score) AS net_goal_margin
    FROM matches
    GROUP BY home_team_id, away_team_id
)
SELECT ht.team_name, atm.team_name, tp.total_matches, tp.home_wins, tp.away_wins, tp.draws,
        tp.net_goal_margin
FROM team_performance tp
INNER JOIN teams ht ON ht.team_id = tp.home_team_id
INNER JOIN teams atm ON atm.team_id = tp.away_team_id
WHERE tp.total_matches >= 2
ORDER BY tp.total_matches DESC, tp.home_wins DESC;

-- Challenge #15: Rolling 3-Match Goal Scoring Trend
-- Business Context: The performance team wants to track momentum and scoring consistency for teams throughout the season. They need to 
-- see each team's home goals match-by-match, alongside a rolling 3-match average of home goals scored.
SELECT t.team_name, m.match_id, m.home_score,
        ROUND(AVG(home_score) OVER(
            PARTITION BY m.home_team_id
            ORDER BY m.match_id
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),2) AS rolling_score
FROM matches m
INNER JOIN teams t ON t.team_id = m.home_team_id
ORDER BY t.team_name, m.match_id;

-- Challenge 16: Squad Goal Contribution Variance
-- Business Context: The technical director wants to assess team dependency on key goalscorers. They need to identify teams where
-- goalscoring is heavily reliant on 1–2 star players versus teams that distribute goals evenly across the squad.
WITH team_goals AS(
    SELECT home_team_id AS team_id, SUM(home_score) AS goals
    FROM matches
    GROUP BY home_team_id
    UNION ALL
    SELECT away_team_id AS team_id, SUM(away_score) AS goals
    FROM matches
    GROUP BY away_team_id
),
individual_performance AS(
    SELECT player_id, COUNT(*) AS individual_goals
    FROM match_events
    WHERE event_type = 'Goal'
    GROUP BY player_id
),
players_count AS(
    SELECT p.team_id, COUNT(ip.player_id) AS total_players, ROUND(AVG(ip.individual_goals),2) AS avg_players_goals, 
            ROUND(STDDEV(ip.individual_goals),2) AS goals_std_dev
    FROM individual_performance ip
    INNER JOIN players p ON p.player_id = ip.player_id
    GROUP BY p.team_id
    HAVING COUNT(ip.player_id) >= 2
)
SELECT t.team_name,pc.total_players, SUM(tg.goals) AS team_total_goals, pc.avg_players_goals, pc.goals_std_dev
FROM team_goals tg
INNER JOIN teams t ON tg.team_id = t.team_id
INNER JOIN players_count pc ON pc.team_id = tg.team_id
GROUP BY t.team_name,pc.avg_players_goals, pc.goals_std_dev, pc.total_players
ORDER BY pc.goals_std_dev DESC;

-- Challenge #17: Discipline Hotspots & Fair Play Index
-- Business Context: The league's discipline committee wants to evaluate team conduct and referee risk. They need a Weighted Card Penalty
-- Index for each team to identify squad frustration, dirty play, or tactical foul reliance across all matches.
WITH cards_totaled AS(
    SELECT t.team_name,
            COUNT(CASE WHEN event_type = 'Yellow Card' THEN 1 END) AS yellow_cards,
            COUNT(CASE WHEN event_type = 'Red Card' THEN 1 END) AS red_cards,
            COUNT(*) AS total_cards
    from match_events me 
    INNER JOIN players p ON p.player_id = me.player_id
    INNER JOIN teams t ON t.team_id = p.team_id
    WHERE event_type IN ('Yellow Card', 'Red Card')
    GROUP BY t.team_name
)
SELECT *, (ct.yellow_cards + (ct.red_cards * 3)) AS penalty_score
FROM cards_totaled ct
WHERE ct.red_cards > 0
ORDER BY penalty_score DESC;

-- Challenge 18: Unbroken Scoring Streaks (Consecutive Match Performance)
-- Business Context: The media and broadcasting team wants to highlight team consistency for an upcoming matchday segment. They need to
-- analyze each team's home performance to identify all instances where a team scored 2 or more goals in consecutive home matches.
WITH curr_pre_score AS (
    SELECT 
        m.match_id,
        m.home_team_id, 
        m.match_date, 
        m.home_score,
        LAG(m.home_score, 1) OVER (
            PARTITION BY m.home_team_id
            ORDER BY m.match_date, m.match_id
        ) AS pre_score
    FROM matches m
)
SELECT 
    t.team_name, 
    cps.match_id,
    cps.match_date, 
    cps.home_score AS curr_score, 
    cps.pre_score,
    'Unbroken Streak' AS streak_indicator
FROM curr_pre_score cps
INNER JOIN teams t ON t.team_id = cps.home_team_id
WHERE cps.home_score >= 2 
  AND cps.pre_score >= 2
ORDER BY t.team_name ASC, cps.match_id ASC;

-- Challenge 19: Multi-Condition Inactivity & Performance Slump Analysis
-- Business Context: The technical director wants to identify teams experiencing offensive slumps at home. They need a list of teams that
-- have gone at least 2 consecutive home matches without scoring more than 1 goal (i.e., scored 0 or 1 goal in both the current match and
-- the immediately preceding home match).
WITH curr_pre_score AS (
    SELECT 
        m.match_id,
        m.home_team_id AS team_id, 
        m.match_date, 
        m.home_score AS curr_score, 
        LAG(m.home_score, 1) OVER (
            PARTITION BY m.home_team_id
            ORDER BY m.match_date, m.match_id
        ) AS pre_score
    FROM matches m
),
slump_matches AS (
    SELECT *,
           COUNT(*) OVER(PARTITION BY team_id) AS total_team_slumps
    FROM curr_pre_score
    WHERE curr_score <= 1 AND pre_score <= 1
)
SELECT 
    t.team_name, 
    sm.match_id, 
    sm.match_date, 
    sm.curr_score, 
    sm.pre_score
FROM slump_matches sm
INNER JOIN teams t ON t.team_id = sm.team_id
WHERE sm.total_team_slumps >= 1  -- Keeps every team with at least 1 slump event!
ORDER BY t.team_name ASC, sm.match_id ASC;

-- Challenge #20: The Executive Performance & ROI Master Matrix
-- Business Context: The Board of Directors needs a unified executive summary table evaluating every team’s overall performance across the
-- season. They want a single query output that combines league standing points, goal productivity, discipline risk, squad goal dispersion,
-- and transfer market ROI.
-- Challenge 20: The Executive Performance & ROI Master Matrix
WITH team_match_stats AS (
    SELECT home_team_id AS team_id, 
           COUNT(*) AS matches_played, 
           SUM(home_score) AS goals_scored, 
           SUM(away_score) AS goals_conceded,
           SUM(CASE WHEN home_score > away_score THEN 3 WHEN home_score = away_score THEN 1 ELSE 0 END) AS points
    FROM matches
    GROUP BY home_team_id
    UNION ALL
    SELECT away_team_id AS team_id, 
           COUNT(*) AS matches_played, 
           SUM(away_score) AS goals_scored, 
           SUM(home_score) AS goals_conceded,
           SUM(CASE WHEN away_score > home_score THEN 3 WHEN away_score = home_score THEN 1 ELSE 0 END) AS points
    FROM matches
    GROUP BY away_team_id
),
team_matches_aggregated AS (
    SELECT 
        team_id,
        SUM(matches_played) AS matches_played,
        SUM(goals_scored) AS total_goals_scored,
        SUM(goals_conceded) AS total_goals_conceded,
        SUM(points) AS total_points,
        SUM(goals_scored) - SUM(goals_conceded) AS goal_difference
    FROM team_match_stats
    GROUP BY team_id
),
team_discipline AS (
    SELECT 
        p.team_id,
        COUNT(CASE WHEN me.event_type = 'Yellow Card' THEN 1 END) AS yellow_cards,
        COUNT(CASE WHEN me.event_type = 'Red Card' THEN 1 END) AS red_cards,
        (COUNT(CASE WHEN me.event_type = 'Yellow Card' THEN 1 END) * 1) + 
        (COUNT(CASE WHEN me.event_type = 'Red Card' THEN 1 END) * 3) AS discipline_penalty_score
    FROM match_events me
    INNER JOIN players p ON p.player_id = me.player_id
    WHERE me.event_type IN ('Yellow Card', 'Red Card')
    GROUP BY p.team_id
),
team_transfers AS (
    SELECT 
        t.team_id,
        COALESCE(spent.total_spent, 0) AS total_spent,
        COALESCE(earned.total_earned, 0) AS total_earned,
        COALESCE(spent.total_spent, 0) - COALESCE(earned.total_earned, 0) AS net_spend_euros
    FROM teams t
    LEFT JOIN (
        SELECT to_team_id AS team_id, SUM(transfer_fee_euros) AS total_spent 
        FROM transfers GROUP BY to_team_id
    ) spent ON t.team_id = spent.team_id
    LEFT JOIN (
        SELECT from_team_id AS team_id, SUM(transfer_fee_euros) AS total_earned 
        FROM transfers GROUP BY from_team_id
    ) earned ON t.team_id = earned.team_id
)
SELECT 
    t.team_name,
    COALESCE(tma.matches_played, 0) AS matches_played,
    COALESCE(tma.total_points, 0) AS total_points,
    COALESCE(tma.total_goals_scored, 0) AS total_goals_scored,
    COALESCE(tma.total_goals_conceded, 0) AS total_goals_conceded,
    COALESCE(tma.goal_difference, 0) AS goal_difference,
    COALESCE(td.discipline_penalty_score, 0) AS discipline_penalty_score,
    ROUND(tt.net_spend_euros / 1000000.0, 2) AS net_transfer_spend_millions,
    CASE 
        WHEN tt.net_spend_euros > 0 THEN ROUND(tma.total_goals_scored / (tt.net_spend_euros / 1000000.0), 2)
        ELSE 0.00
    END AS goals_per_million_spent
FROM teams t
LEFT JOIN team_matches_aggregated tma ON t.team_id = tma.team_id
LEFT JOIN team_discipline td ON t.team_id = td.team_id
LEFT JOIN team_transfers tt ON t.team_id = tt.team_id
ORDER BY total_points DESC, goal_difference DESC, total_goals_scored DESC;
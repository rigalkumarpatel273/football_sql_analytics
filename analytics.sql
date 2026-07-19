-- Challenge 1: The Transfer Accounting Report
-- Objective: Find the total money spent on player transfers by each acquiring team.
SELECT tms.team_name, SUM(tfs.transfer_fee_euros) 
FROM teams tms
INNER JOIN transfers tfs ON tms.team_id = tfs.to_team_id
GROUP BY tms.team_name;


-- Challenge 2: The Goal-Scoring Leaderboard
-- Objective: Rank our top-scoring players based on match tracking events.
SELECT COUNT(me.player_id), p.player_name
FROM match_events me
INNER JOIN players p ON me.player_id = p.player_id
WHERE event_type = 'Goal'
GROUP BY p.player_name
ORDER BY COUNT(me.player_id) DESC;
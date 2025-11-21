
-- Batting Performance Analysis
CREATE OR REPLACE VIEW psl_batting_analysis AS
WITH batting_stats AS (
    SELECT
        player,
        runs,
        strike_rate,
        fours,
        average AS batting_Average,
        (runs * (strike_rate / 100)) + (fours * 2) AS impact_score
    FROM psl.most_runs_by_player
)
SELECT
    player,
    runs,
    strike_rate,
    fours,
    
    ROUND(batting_average, 2)           AS batting_average,
    ROUND(impact_score, 2) AS impact_score,
    RANK() OVER (ORDER BY impact_score DESC) AS batting_rank
FROM batting_stats;


SELECT * 
FROM psl_batting_analysis 
ORDER BY batting_rank 
LIMIT 10;




-- Bowling Analysis
CREATE OR REPLACE VIEW psl_bowling_analysis AS
WITH bowling_stats AS (
    SELECT
        player,
        wickets,
        economy,
        strike_rate,
        ROUND((wickets * 10) - (economy * 2) - (strike_rate / 5), 2) AS bowling_impact
    FROM psl.most_wickets_psl
)
SELECT
    player,
    wickets,
    economy,
    strike_rate,
    bowling_impact,
    RANK() OVER (ORDER BY bowling_impact DESC) AS bowling_rank
FROM bowling_stats;


SELECT * 
FROM psl_bowling_analysis 
ORDER BY bowling_rank 
LIMIT 10;




-- Team Performance
SELECT 
    team,
    matches,
    won,
    lost,
    drawn,
    tied,
    tie_won,
    tie_lost,
    no_result,
    ROUND((won / matches) * 100, 2) AS win_percentage,
    ROUND((lost / matches) * 100, 2) AS loss_percentage,
    ROUND((drawn / matches) * 100, 2) AS draw_percentage,
    ROUND((won / NULLIF(lost, 0)), 3) AS win_loss_ratio,
    ROUND((win_percentage * success_percentage) / 100, 2) AS consistency_index,
    ROUND(((won + tie_won + (tied * 0.5)) / (matches - no_result)) * 100, 2) AS success_percentage
FROM psl.team_result_summary;


-- Highest imapct on any Match by a bowler 
SELECT 
    player,
    wickets,
    runs_conceded,
    ROUND((wickets * 25) - runs_conceded, 2) AS match_impact_score,
    RANK() OVER (ORDER BY ((wickets * 25) - runs_conceded) DESC) AS impact_rank
FROM psl.best_bowling_figures_innings
ORDER BY impact_rank
LIMIT 10;
























-- Batting Average with the year 
SELECT 
    player,
    COUNT(DISTINCT year) AS active_years,
    AVG(batting_average) AS career_consistency
FROM (
    WITH RECURSIVE year_range AS (
        SELECT 2016 AS year
        UNION ALL
        SELECT year + 1 FROM year_range WHERE year < 2025
    )
    SELECT 
        p.player,
        y.year,
        p.average AS batting_average
    FROM 
        psl.most_runs_by_player p
    JOIN 
        year_range y
        ON y.year BETWEEN LEFT(p.span, 4) AND RIGHT(p.span, 4)
) yearly_stats
GROUP BY player
ORDER BY career_consistency DESC;


















-- Advanced Team Efficiency Metrics 

SELECT 
    team,
    ROUND((won / matches) * 100, 2) AS win_percentage,
    ROUND(((won + tie_won + (tied * 0.5)) / (matches - no_result)) * 100, 2) AS success_percentage,
    ROUND((win_percentage * success_percentage) / 100, 2) AS consistency_index,
    RANK() OVER (ORDER BY (win_percentage * success_percentage) / 100 DESC) AS consistency_rank
FROM psl.team_result_summary
ORDER BY consistency_rank;


-- Bowler Match Impact



-- 


SELECT 
    player,
    COUNT(DISTINCT year) AS active_years,
    AVG(batting_average) AS career_consistency
FROM (
    WITH RECURSIVE year_range AS (
        SELECT 2016 AS year
        UNION ALL
        SELECT year + 1 FROM year_range WHERE year < 2025
    )
    SELECT 
        p.player,
        y.year,
        p.average AS batting_average
    FROM 
        psl.most_runs_by_player p
    JOIN 
        year_range y
        ON y.year BETWEEN LEFT(p.span, 4) AND RIGHT(p.span, 4)
) yearly_stats
GROUP BY player
ORDER BY career_consistency DESC;














CREATE DATABASE EsportsChampionship;
GO
USE EsportsChampionship;
GO

-- =====================
-- Tables
-- =====<à=============
£P
CREATE TABLE dbo.Game (
    game_id     INT IDENTITY(1,1) PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    genre       VARCHAR(50)  NOT NULL,
    platform    VARCHAR(50)  NOT NULL
);
GO

CREATE TABLE dbo.Team (
    team_id      INT IDENTITY(1,1) PRIMARY KEY,
    name         VARCHAR(100) NOT NULL UNIQUE,
    country      VARCHAR(60)  NOT NULL,
    founded_year SMALLINT     NULL
);
GO

CREATE TABLE dbo.Player (
    player_id  INT IDENTITY(1,1) PRIMARY KEY,
    nickname   VARCHAR(60)  NOT NULL UNIQUE,
    full_name  VARCHAR(120) NULL,
    country    VARCHAR(60)  NOT NULL,
    birthdate  DATE         NULL
);
GO

CREATE TABLE dbo.TeamPlayer (
    team_id    INT         NOT NULL,
    player_id  INT         NOT NULL,
    join_date  DATE        NOT NULL,
    leave_date DATE        NULL,
    role       VARCHAR(50) NULL,
    CONSTRAINT PK_TeamPlayer PRIMARY KEY (team_id, player_id, join_date),
    CONSTRAINT FK_TeamPlayer_Team   FOREIGN KEY (team_id)   REFERENCES dbo.Team(team_id),
    CONSTRAINT FK_TeamPlayer_Player FOREIGN KEY (player_id) REFERENCES dbo.Player(player_id)
);
GO

CREATE TABLE dbo.Tournament (
    tournament_id  INT IDENTITY(1,1) PRIMARY KEY,
    name           VARCHAR(120)  NOT NULL,
    season_year    SMALLINT      NOT NULL,
    game_id        INT           NOT NULL,
    start_date     DATE          NOT NULL,
    end_date       DATE          NOT NULL,
    prize_pool_usd DECIMAL(12,2) NOT NULL,
    CONSTRAINT FK_Tournament_Game FOREIGN KEY (game_id) REFERENCES dbo.Game(game_id)
);
GO

CREATE TABLE dbo.Match (
    match_id       INT IDENTITY(1,1) PRIMARY KEY,
    tournament_id  INT          NOT NULL,
    match_date     DATETIME2    NOT NULL,
    stage          VARCHAR(40)  NOT NULL, -- Group, Quarterfinal, Semifinal, Final
    team1_id       INT          NOT NULL,
    team2_id       INT          NOT NULL,
    team1_score    TINYINT      NOT NULL,
    team2_score    TINYINT      NOT NULL,
    winner_team_id INT          NOT NULL,
    duration_min   INT          NULL,
    CONSTRAINT FK_Match_Tournament FOREIGN KEY (tournament_id)  REFERENCES dbo.Tournament(tournament_id),
    CONSTRAINT FK_Match_Team1      FOREIGN KEY (team1_id)       REFERENCES dbo.Team(team_id),
    CONSTRAINT FK_Match_Team2      FOREIGN KEY (team2_id)       REFERENCES dbo.Team(team_id),
    CONSTRAINT FK_Match_Winner     FOREIGN KEY (winner_team_id) REFERENCES dbo.Team(team_id),
    CONSTRAINT CK_Match_Score CHECK (team1_score >= 0 AND team2_score >= 0)
);
GO

-- =====================
-- Jeux
-- =====================
INSERT INTO dbo.Game (name, genre, platform) VALUES
('Valorant', 'FPS', 'PC'),
('League of Legends', 'MOBA', 'PC'),
('Rocket League', 'Sports/Arcade', 'PC/Console');

-- =====================
-- Équipes
-- =====================
INSERT INTO dbo.Team (name, country, founded_year) VALUES
('Falcon Esports',    'Tunisia', 2022),
('Atlas Titans',      'Morocco', 2021),
('Pharaoh Guardians', 'Egypt',   2020),
('Sahara Storm',      'Algeria', 2023),
('Carthage Knights',  'Tunisia', 2019),
('Nile Pharaohs',     'Egypt',   2022);

-- =====================
-- Joueurs
-- =====================
INSERT INTO dbo.Player (nickname, full_name, country, birthdate) VALUES
('IMN',   'Imen Zarai',         'Tunisia', '1996-08-22'),
('ZEN',   'Zine El Abidine',    'Tunisia', '1999-03-14'),
('MIDO',  'Ahmed Mostafa',      'Egypt',   '2000-12-05'),
('KHA',   'Khaled Ben Salah',   'Tunisia', '1998-06-11'),
('AYA',   'Aya Ben Youssef',    'Tunisia', '2001-01-30'),
('YASS',  'Yassine El Idrissi', 'Morocco', '1997-09-03'),
('OMAR',  'Omar El Sayed',      'Egypt',   '1995-10-19'),
('RAY',   'Rayane Hachemi',     'Algeria', '2002-05-27'),
('SAIF',  'Saif Khemiri',       'Tunisia', '2003-02-17'),
('MERY',  'Meriem Bensalem',    'Algeria', '2001-07-09'),
('SALMA', 'Salma El Arbi',      'Morocco', '2000-11-01');

-- =====================
-- Joueurs dans les équipes
-- =====================
INSERT INTO dbo.TeamPlayer (team_id, player_id, join_date, leave_date, role)
SELECT t.team_id, p.player_id, CAST('2024-01-01' AS DATE), NULL, r.role
FROM (VALUES
('Falcon Esports','IMN','IGL'),
('Falcon Esports','ZEN','Duelist'),
('Falcon Esports','AYA','Controller'),
('Atlas Titans','YASS','ADC'),
('Atlas Titans','SALMA','Support'),
('Pharaoh Guardians','MIDO','Mid'),
('Pharaoh Guardians','OMAR','Jungle'),
('Sahara Storm','RAY','Striker'),
('Sahara Storm','MERY','Defender'),
('Carthage Knights','KHA','Captain'),
('Carthage Knights','SAIF','Entry')
) AS r(team_name, nickname, role)
JOIN dbo.Team   t ON t.name = r.team_name
JOIN dbo.Player p ON p.nickname = r.nickname;

-- =====================
-- Tournois
-- =====================
INSERT INTO dbo.Tournament (name, season_year, game_id, start_date, end_date, prize_pool_usd)
SELECT v.tournament_name, v.season_year, g.game_id, v.start_date, v.end_date, v.prize_pool
FROM (VALUES
('Maghreb Valorant Cup', 2025, 'Valorant',           '2025-08-01', '2025-08-10', 20000.00),
('North Africa LoL Open', 2025, 'League of Legends', '2025-09-05', '2025-09-20', 35000.00),
('Sahara Rocket League',  2025, 'Rocket League',     '2025-07-15', '2025-07-22', 15000.00)
) AS v(tournament_name, season_year, game_name, start_date, end_date, prize_pool)
JOIN dbo.Game g ON g.name = v.game_name;

-- =====================
-- Variables tournois & équipes
-- =====================
DECLARE @val_t INT = (SELECT tournament_id FROM dbo.Tournament WHERE name = 'Maghreb Valorant Cup');
DECLARE @lol_t INT = (SELECT tournament_id FROM dbo.Tournament WHERE name = 'North Africa LoL Open');
DECLARE @rl_t  INT = (SELECT tournament_id FROM dbo.Tournament WHERE name = 'Sahara Rocket League');

DECLARE @Falcon   INT = (SELECT team_id FROM dbo.Team WHERE name='Falcon Esports');
DECLARE @Atlas    INT = (SELECT team_id FROM dbo.Team WHERE name='Atlas Titans');
DECLARE @PharaohG INT = (SELECT team_id FROM dbo.Team WHERE name='Pharaoh Guardians');
DECLARE @Sahara   INT = (SELECT team_id FROM dbo.Team WHERE name='Sahara Storm');
DECLARE @Carthage INT = (SELECT team_id FROM dbo.Team WHERE name='Carthage Knights');
DECLARE @Nile     INT = (SELECT team_id FROM dbo.Team WHERE name='Nile Pharaohs');

-- =====================
-- Matchs Valorant
-- =====================
INSERT INTO dbo.Match (tournament_id, match_date, stage, team1_id, team2_id, team1_score, team2_score, winner_team_id, duration_min) VALUES
(@val_t, '2025-08-02 18:00', 'Group',     @Falcon,   @Atlas,    13,  9, @Falcon,   45),
(@val_t, '2025-08-03 19:00', 'Group',     @PharaohG, @Sahara,    8, 13, @Sahara,   42),
(@val_t, '2025-08-05 18:00', 'Semifinal', @Falcon,   @Sahara,   13, 11, @Falcon,   49),
(@val_t, '2025-08-07 20:00', 'Final',     @Falcon,   @Atlas,     3,  2, @Falcon,   55);

-- =====================
-- Matchs LoL
-- =====================
INSERT INTO dbo.Match (tournament_id, match_date, stage, team1_id, team2_id, team1_score, team2_score, winner_team_id, duration_min) VALUES
(@lol_t, '2025-09-06 17:00', 'Group',     @Atlas,    @Carthage,  1,  0, @Atlas,   38),
(@lol_t, '2025-09-08 17:00', 'Group',     @Nile,     @PharaohG,  0,  1, @PharaohG,40),
(@lol_t, '2025-09-12 19:00', 'Semifinal', @Atlas,    @PharaohG,  1,  0, @Atlas,   41),
(@lol_t, '2025-09-18 20:00', 'Final',     @Atlas,    @Nile,      2,  1, @Atlas,   44);

-- =====================
-- Matchs Rocket League
-- =====================
INSERT INTO dbo.Match (tournament_id, match_date, stage, team1_id, team2_id, team1_score, team2_score, winner_team_id, duration_min) VALUES
(@rl_t,  '2025-07-16 16:00', 'Group',     @Sahara,   @Falcon,    3,  4, @Falcon,  35),
(@rl_t,  '2025-07-18 18:30', 'Final',     @Falcon,   @Carthage,  4,  1, @Falcon,  32);







/* =========================================================
   Target DB
   ========================================================= */
USE EsportsChampionship;
GO




-- 1) List all games with basic info
SELECT name, genre, platform
FROM dbo.Game;
GO

-- 2) Number of teams
SELECT COUNT(*) AS nb_teams
FROM dbo.Team;
GO

-- 3) Tunisian players (nickname + country)
SELECT nickname, country
FROM dbo.Player
WHERE country = 'Tunisia';
GO

-- 4) Teams founded in/after 2022
SELECT name, founded_year
FROM dbo.Team
WHERE founded_year >= 2022;
GO

-- 5) 2025 tournaments (start/end dates)
SELECT name, start_date, end_date
FROM dbo.Tournament
WHERE season_year = 2025;
GO

-- 6) Matches belonging to a specific tournament
SELECT m.*
FROM dbo.Match AS m
JOIN dbo.Tournament AS t
  ON t.tournament_id = m.tournament_id
WHERE t.name = 'Maghreb Valorant Cup';
GO

-- 7) Player count by country
SELECT country, COUNT(*) AS nb_players
FROM dbo.Player
GROUP BY country
ORDER BY country;
GO

-- 8) Teams (name + country), sorted by country then name
SELECT name, country
FROM dbo.Team
ORDER BY country, name;
GO

-- 9) All matches at the 'Final' stage
SELECT *
FROM dbo.Match
WHERE stage = 'Final';
GO

-- 10) First 5 players by ID
SELECT TOP (5) player_id, nickname
FROM dbo.Player
ORDER BY player_id;
GO



-- 11) Number of tournaments per game
SELECT g.name AS game, COUNT(*) AS nb_tournaments
FROM dbo.Tournament AS tt
JOIN dbo.Game AS g
  ON g.game_id = tt.game_id
GROUP BY g.name
ORDER BY g.name;
GO

-- 12) Match sheet (team1, team2, winner, date, stage)
--     (Fixed: winner join uses alias 'w' correctly)
SELECT
    m.match_id,
    t1.name AS team1,
    t2.name AS team2,
    w.name  AS winner,
    m.match_date,
    m.stage
FROM dbo.Match AS m
JOIN dbo.Team  AS t1 ON t1.team_id = m.team1_id
JOIN dbo.Team  AS t2 ON t2.team_id = m.team2_id
JOIN dbo.Team  AS w  ON w.team_id  = m.winner_team_id
ORDER BY m.match_date;
GO

-- 13) Current players per team (leave_date IS NULL)
SELECT
    t.name AS team,
    COUNT(*) AS current_players 
FROM dbo.Team AS t
LEFT JOIN dbo.TeamPlayer AS tp
  ON tp.team_id = t.team_id
 AND tp.leave_date IS NULL
GROUP BY t.name
ORDER BY current_players DESC, team;
GO

-- 14) Number of matches per tournament
SELECT
    tt.name AS tournament,
    COUNT(*) AS nb_matches 
FROM dbo.Tournament AS tt
JOIN dbo.Match AS m
  ON m.tournament_id = tt.tournament_id
GROUP BY tt.name
ORDER BY nb_matches DESC, tournament;
GO

-- 15) Matches played per team (only Tunisian teams)
SELECT
    t.name AS team,
    COUNT(*) AS matches_played
FROM dbo.Team AS t
JOIN dbo.Match AS m
  ON m.team1_id = t.team_id OR m.team2_id = t.team_id
WHERE t.country = 'Tunisia'
GROUP BY t.name
ORDER BY matches_played DESC, team;
GO

-- 16) Average match duration per tournament
SELECT
    m.tournament_id,
    t.name,
    AVG(CAST(m.duration_min AS FLOAT)) AS average_match_duration_min
FROM dbo.Match AS m
JOIN dbo.Tournament AS t
  ON t.tournament_id = m.tournament_id
GROUP BY m.tournament_id, t.name;
GO

-- 17) Winners in Finals (one row per final match)
SELECT
    t.name  AS tournament_name,
    te.name AS team_name
FROM dbo.Match AS m
JOIN dbo.Tournament AS t ON t.tournament_id = m.tournament_id
JOIN dbo.Team       AS te ON te.team_id      = m.winner_team_id
WHERE m.stage = 'Final'
GROUP BY m.tournament_id, m.winner_team_id, m.stage, t.name, te.name;
GO

-- 18) Number of teams and players per country
--     (Note: this counts memberships; use DISTINCT tp.player_id per country
--      if you want distinct people rather than rows in TeamPlayer.)
SELECT
    t.country,
    COUNT(t.team_id)          AS number_of_teams,
    COUNT(tp.player_id)       AS number_of_players
FROM dbo.Team AS t
JOIN dbo.TeamPlayer AS tp
  ON t.team_id = tp.team_id
GROUP BY t.country;
GO

-- 19) Player → current team mapping (all memberships)
SELECT
    p.nickname,
    p.full_name,
    t.name AS team_name
FROM dbo.Team       AS t
JOIN dbo.TeamPlayer AS tp ON t.team_id   = tp.team_id
JOIN dbo.Player     AS p  ON tp.player_id = p.player_id
GROUP BY tp.player_id, p.nickname, p.full_name, tp.team_id, t.name
ORDER BY tp.player_id;
GO


/* =========================================================
   SCORES & TOURNAMENT STATS
   ========================================================= */

-- 20) Total cumulative scores per tournament (team1 + team2)
SELECT 
    t.tournament_id,
    t.name        AS tournoi,
    t.season_year AS saison,
    SUM(m.team1_score + m.team2_score) AS total_scores
FROM dbo.Tournament AS t
JOIN dbo.Match      AS m 
  ON t.tournament_id = m.tournament_id
GROUP BY t.tournament_id, t.name, t.season_year
ORDER BY t.tournament_id;
GO

-- 21) Matches with score difference >= 3
--     (Casting to INT in case scores are stored as strings)
SELECT
    match_id,
    tournament_id,
    team1_score,
    team2_score,
    ABS(CAST(team1_score AS INT) - CAST(team2_score AS INT)) AS score_difference
FROM dbo.Match
WHERE ABS(CAST(team1_score AS INT) - CAST(team2_score AS INT)) >= 3;
GO

-- 22) Prize pools aggregated per game (with game metadata)
SELECT
    t.game_id,
    g.name,
    g.genre,
    g.platform,
    SUM(t.prize_pool_usd) AS sum_of_prizes
FROM dbo.Tournament AS t
JOIN dbo.Game      AS g ON g.game_id = t.game_id
GROUP BY t.game_id, g.name, g.genre, g.platform
ORDER BY sum_of_prizes DESC;
GO

-- 23) Distinct (tournament, team) participations
SELECT DISTINCT
    tt.name AS tournament,
    t.name  AS team
FROM dbo.Match AS m
JOIN dbo.Tournament AS tt
  ON tt.tournament_id = m.tournament_id
JOIN dbo.Team AS t
  ON t.team_id IN (m.team1_id, m.team2_id)
ORDER BY tournament, team;
GO

-- 24) Top 3 teams by total wins
WITH wins AS (
    SELECT winner_team_id AS team_id, COUNT(*) AS wins
    FROM dbo.Match
    GROUP BY winner_team_id
)
SELECT TOP (3) t.name, w.wins
FROM wins AS w
JOIN dbo.Team AS t ON t.team_id = w.team_id
ORDER BY w.wins DESC, t.name;
GO

-- 25) Win/Loss and win rate (%) per team
WITH stats AS (
    SELECT
        t.team_id,
        SUM(CASE WHEN m.winner_team_id = t.team_id THEN 1 ELSE 0 END) AS wins,
        SUM(
            CASE
                WHEN m.winner_team_id <> t.team_id
                 AND (m.team1_id = t.team_id OR m.team2_id = t.team_id)
                THEN 1 ELSE 0
            END
        ) AS losses
    FROM dbo.Team AS t
    LEFT JOIN dbo.Match AS m
      ON m.team1_id = t.team_id OR m.team2_id = t.team_id
    GROUP BY t.team_id
)
SELECT
    t.name,
    s.wins,
    s.losses,
    CAST(
        CASE WHEN (s.wins + s.losses) = 0 THEN 0.0
             ELSE (CAST(s.wins AS FLOAT) / (s.wins + s.losses)) * 100
        END AS DECIMAL(5,2)
    ) AS win_rate_pct
FROM stats AS s
JOIN dbo.Team AS t
  ON t.team_id = s.team_id
ORDER BY win_rate_pct DESC, t.name;
GO

-- 26) League points table (3 win, 1 draw, 0 loss)
;WITH team_matches AS (
    SELECT
        t.team_id,
        m.match_id,
        m.team1_score,
        m.team2_score, 
        m.winner_team_id
    FROM dbo.Team AS t
    JOIN dbo.Match AS m 
      ON m.team1_id = t.team_id OR m.team2_id = t.team_id
),
points AS (
    SELECT
        team_id,
        SUM(
            CASE
                WHEN winner_team_id = team_id THEN 3
                WHEN team1_score = team2_score THEN 1
                ELSE 0
            END
        ) AS pts
    FROM team_matches
    GROUP BY team_id
)
SELECT t.name, p.pts
FROM points AS p
JOIN dbo.Team AS t ON t.team_id = p.team_id
ORDER BY p.pts DESC, t.name;
GO

-- 27) Team win rate by game (0–100%)
;WITH base AS (
    SELECT m.*, tt.game_id
    FROM dbo.Match AS m
    JOIN dbo.Tournament AS tt
      ON tt.tournament_id = m.tournament_id
),
team_game AS ( 
    SELECT
        t.team_id,
        g.game_id,
        g.name AS game_name,
        SUM(CASE WHEN b.winner_team_id = t.team_id THEN 1 ELSE 0 END) AS wins,
        SUM(CASE WHEN (b.team1_id = t.team_id OR b.team2_id = t.team_id) THEN 1 ELSE 0 END) AS plays
    FROM dbo.Team AS t
    JOIN base AS b
      ON b.team1_id = t.team_id OR b.team2_id = t.team_id
    JOIN dbo.Game AS g
      ON g.game_id = b.game_id
    GROUP BY t.team_id, g.game_id, g.name
)
SELECT
    t.name AS team,
    tg.game_name,
    tg.wins,
    tg.plays,
    CAST(
        CASE WHEN tg.plays = 0 THEN 0.0 
             ELSE (CAST(tg.wins AS FLOAT) / tg.plays) * 100
        END AS DECIMAL(5,2)
    ) AS win_rate_pct
FROM team_game AS tg
JOIN dbo.Team AS t ON t.team_id = tg.team_id
ORDER BY team, win_rate_pct DESC;
GO

-- 28) Players who joined ≥ 2 distinct teams
;WITH affiliations AS (
    SELECT
        player_id,
        COUNT(DISTINCT team_id) AS nb_teams
    FROM dbo.TeamPlayer
    GROUP BY player_id
    HAVING COUNT(DISTINCT team_id) >= 2
)
SELECT
    p.nickname,
    p.full_name,
    a.nb_teams
FROM affiliations AS a
JOIN dbo.Player AS p ON p.player_id = a.player_id
ORDER BY a.nb_teams DESC, p.nickname;
GO

-- 29) First join & last activity per player (leave_date or today)
SELECT
    p.nickname,
    MIN(tp.join_date) AS first_join,
    MAX(COALESCE(tp.leave_date, CAST(GETDATE() AS DATE))) AS last_activity
FROM dbo.Player AS p
LEFT JOIN dbo.TeamPlayer AS tp
  ON tp.player_id = p.player_id
GROUP BY p.nickname
ORDER BY p.nickname;
GO

-- 30) Pairs of teams that faced each other ≥ 2 times (ID-based)
;WITH pairs AS (
    SELECT
        CASE WHEN m.team1_id < m.team2_id THEN m.team1_id ELSE m.team2_id END AS team_a,
        CASE WHEN m.team1_id < m.team2_id THEN m.team2_id ELSE m.team1_id END AS team_b,
        COUNT(*) AS nb_matches
    FROM dbo.Match AS m
    GROUP BY
        CASE WHEN m.team1_id < m.team2_id THEN m.team1_id ELSE m.team2_id END,
        CASE WHEN m.team1_id < m.team2_id THEN m.team2_id ELSE m.team1_id END
    HAVING COUNT(*) >= 2
)
SELECT
    ta.name AS team_a,
    tb.name AS team_b,
    p.nb_matches
FROM pairs AS p
JOIN dbo.Team AS ta ON ta.team_id = p.team_a
JOIN dbo.Team AS tb ON tb.team_id = p.team_b
ORDER BY p.nb_matches DESC, team_a, team_b;
GO

-- 31) Same as above but grouping on names directly
SELECT 
    CASE WHEN m.team1_id < m.team2_id THEN t1.team_id ELSE t2.team_id END AS equipe_A_id,
    CASE WHEN m.team1_id < m.team2_id THEN t2.team_id ELSE t1.team_id END AS equipe_B_id,
    CASE WHEN m.team1_id < m.team2_id THEN t1.name    ELSE t2.name    END AS equipe_A,
    CASE WHEN m.team1_id < m.team2_id THEN t2.name    ELSE t1.name    END AS equipe_B,
    COUNT(*) AS nb_matchs
FROM dbo.Match AS m
JOIN dbo.Team  AS t1 ON m.team1_id = t1.team_id
JOIN dbo.Team  AS t2 ON m.team2_id = t2.team_id
GROUP BY 
    CASE WHEN m.team1_id < m.team2_id THEN t1.team_id ELSE t2.team_id END,
    CASE WHEN m.team1_id < m.team2_id THEN t2.team_id ELSE t1.team_id END,
    CASE WHEN m.team1_id < m.team2_id THEN t1.name    ELSE t2.name    END,
    CASE WHEN m.team1_id < m.team2_id THEN t2.name    ELSE t1.name    END
HAVING COUNT(*) >= 2
ORDER BY nb_matchs DESC;
GO

create database ipl;#created databse
use ipl;
CREATE TABLE ipl_table(
    team1 VARCHAR(30),
    team2 VARCHAR(30),
    match_date DATE,
    toss_winner VARCHAR(30),
    toss_decision VARCHAR(10),
    winner VARCHAR(30),
    potm VARCHAR(30),
    venue VARCHAR(20)
);#created table 

desc ipl_table; # describe the table 
#checking the table
select *from ipl_table
limit 10;
-- counting the matches
select count(*) from ipl_table;
-- finding duplicates in tthis table
select match_date,team1,team2,count(*)
from ipl_table
group by match_date,team1,team2
having count(*)>1;
-- checking null values
SELECT
SUM(team1 IS NULL) AS team1_null,
SUM(team2 IS NULL) AS team2_null,
SUM(winner IS NULL) AS winner_null,
SUM(potm IS NULL) AS potm_null,
SUM(venue IS NULL) AS venue_null
FROM ipl_table;

-- understanding the  data 
select count(*)  as total_matches_done
from ipl_table;#total no of matches conducted
select count(distinct team1) as unique_team1
from ipl_table;#no.of teams that are unique in team1
select count(distinct team2) as unique_team2
from ipl_table;#no.of teams that are unique in team2
-- date_range..

SELECT
    MIN(match_date) AS first_match,
    MAX(match_date) AS last_match
FROM ipl_table;
-- basic businees analysis

#total matches played..
select count(*) as total_matches_played
from ipl_table;
#total wins by each team..
SELECT 
    winner, COUNT(*) AS total_wins
FROM
    ipl_table
WHERE
    winner IS NOT NULL
GROUP BY winner
ORDER BY total_wins DESC;
#toss win by each team..
SELECT 
    toss_winner, COUNT(*) AS total_toss_win
FROM
    ipl_table
WHERE
    toss_winner IS NOT NULL
GROUP BY toss_winner
ORDER BY total_toss_win DESC;
#team choosing bat vs field..
SELECT 
    toss_winner, toss_decision, COUNT(*) AS total_times
FROM
    ipl_table
GROUP BY toss_winner , toss_decision
ORDER BY toss_winner , toss_decision;
# most player of the matches 
SELECT
    potm,
    COUNT(*) AS awards
FROM ipl_table
GROUP BY potm
ORDER BY awards DESC;
]#most venues played matches
SELECT 
    venue, COUNT(venue) AS total_matches
FROM
    ipl_table
GROUP BY venue
ORDER BY total_matches DESC
LIMIT 10;
#matches played every year..
SELECT 
    YEAR(match_date) AS year, COUNT(*) AS matches_played
FROM
    ipl_table
GROUP BY YEAR(match_date)
ORDER BY year;

# INTERMEDIATE BUSINEES ANALYSIS
select * from ipl_table;
# TOSS WINNER ALSO WON THE MATCHES
SELECT 
    toss_winner, COUNT(*) AS matches_won_when_toss_wins
FROM
    ipl_table
GROUP BY toss_winner
ORDER BY matches_won_when_toss_wins DESC;
# tOSS WINNER LOST MATCHES
SELECT 
toss_winner , count(*) as toss_win_match_loss
from ipl_table
group by toss_winner
order by toss_win_match_loss;
# TOSS DESCISON(BAT/FILED) SUCCESS RATE
SELECT toss_winner,
       COUNT(*) AS toss_wins,
       SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) AS match_wins,
       ROUND(
           SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
           2
       ) AS win_percentage
FROM ipl_table
GROUP BY toss_winner
ORDER BY win_percentage DESC;
# WIN PERCENTAGE OF EVERT TEAM
SELECT
    p.team,
    p.matches_played,
    w.matches_won,
    ROUND((w.matches_won * 100.0) / p.matches_played, 2) AS win_percentage
FROM
(
    SELECT
        team,
        COUNT(*) AS matches_played
    FROM
    (
        SELECT team1 AS team FROM ipl_table
        UNION ALL
        SELECT team2 AS team FROM ipl_table
    ) AS teams
    GROUP BY team
) AS p

JOIN

(
    SELECT
        winner AS team,
        COUNT(*) AS matches_won
    FROM ipl_table
    GROUP BY winner
) AS w

ON p.team = w.team

ORDER BY win_percentage DESC;

# MOST SUCCESSFUL PALYER OF THE MATCH

select * from ipl_table;
SELECT potm,
       COUNT(*) AS total_awards
FROM ipl_table
GROUP BY potm
ORDER BY total_awards DESC
LIMIT 1;
#MOST SUCCESSFUL VENUE 
SELECT 
    venue, COUNT(*) AS most_successful_venue
FROM
    ipl_table
GROUP BY venue
ORDER BY most_successful_venue desc;
# MOST SUCCESSFUL VENUES FOR EACH TEAM 
with venue_rank as(
select winner,venue,count(*) as total_wins,
rank() over(partition by winner 
order by count(*) desc)as rnk
from ipl_table
group by winner ,venue
)
select winner,venue,total_wins
from venue_rank
where rnk =1
order by total_wins desc
limit 1;
# WHICH TEAMS WIN MORE OFTEN AFTER CHOOSING BAT FIRST 
SELECT * FROM IPL_TABLE;
select toss_winner, 
count(*) as wins_after_choosing_bat
from ipl_table
where toss_winner = winner
and toss_decision = "bat"
group by toss_winner
order by wins_after_choosing_bat desc;
#WHICH TEAMS WINS AFTER CHOOSING FIELD FIRST
select toss_winner,
count(*) as  wins_after_chossing_bowl
from ipl_table
where toss_winner = winner
and toss_decision = "field"
group by toss_winner
order by wins_after_chossing_bowl desc;
# TOP 5 TEAMS BY WINS
select * from ipl_table;
select winner ,count(*) as wins
from ipl_table
group by winner
order by wins desc
limit 5
;
#using rank
SELECT *
FROM (
    SELECT winner,
           wins,
           RANK() OVER (ORDER BY wins DESC) AS team_rank
    FROM (
        SELECT winner,
               COUNT(*) AS wins
        FROM ipl_table
        GROUP BY winner
    ) AS t
) AS ranked
WHERE team_rank <= 5;
#using dense rank
SELECT *
FROM (
    SELECT winner,
           wins,
           DENSE_RANK() OVER (ORDER BY wins DESC) AS team_rank
    FROM (
        SELECT winner,
               COUNT(*) AS wins
        FROM ipl_table
        GROUP BY winner
    ) AS t
) AS ranked
WHERE team_rank <= 5;
# using row_number()
SELECT *
FROM (
    SELECT winner,
           wins,
           ROW_NUMBER() OVER (ORDER BY wins DESC) AS team_rank
    FROM (
        SELECT winner,
               COUNT(*) AS wins
        FROM ipl_table
        GROUP BY winner
    ) AS t
) AS ranked
WHERE team_rank <= 5;
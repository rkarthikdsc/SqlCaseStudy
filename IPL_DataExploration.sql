
---Q1 find the total spending on players for each team
select * from IPLPlayers
select team,sum(price_in_cr)as 'Total Spending'
from IPLPlayers 
group by team 
order by team desc


---Q2 Find the top3 highest paid 'All rounders' across teams
select top 3 player,team,price_in_cr
from IPLPlayers 
where role='All-Rounder'
order by price_in_cr desc
--==============================================
--ROW NUMBER
WITH RANKED AS(
select player,team,price_in_cr,
row_number()over(order by price_in_cr desc)as rnk
from IPLPlayers
where role='All-Rounder')
select player,team,price_in_cr
from ranked where rnk=5;

WITH Ranked AS (
    SELECT player, team, price_in_cr,
           ROW_NUMBER() OVER (ORDER BY price_in_cr DESC) AS rn
    FROM IPLPlayers
    WHERE role = 'All-Rounder'
)
SELECT player, team, price_in_cr
FROM Ranked
WHERE rn <= 3;
--=========================================
--RANK
WITH RANKINGS AS(
SELECT player, team, price_in_cr,
RANK() OVER(ORDER BY price_in_cr DESC)AS RANKS
FROM IPLPlayers
WHERE role = 'All-Rounder')SELECT * FROM RANKINGS

WITH Ranked AS (
    SELECT player, team, price_in_cr,
           RANK() OVER (ORDER BY price_in_cr DESC) AS rnk
    FROM IPLPlayers
    WHERE role = 'All-Rounder'
)
SELECT player, team, price_in_cr
FROM Ranked
WHERE rnk <= 3;
----=======================================

--Q3: fIND THE HIGHEST PRICED PLAYER IN EACH TEAM
WITH HIGH_SAL AS(
SELECT team, MAX(price_in_cr) AS MAXPRICE
FROM IPLPlayers
GROUP BY TEAM )
SELECT player, I.team, H.MAXPRICE
FROM IPLPlayers I
JOIN HIGH_SAL H ON I.Team=H.Team
WHERE I.Price_in_cr=H.MAXPRICE
ORDER BY MAXPRICE DESC
=======================================================
--Q4: RANK PLAYERS BY THEIR PRICE WITHIN EACH TEAM AND LIST THE TOP 2 FOR EVERY TEAM

with pl_rank as(
select player,team,price_in_cr,
row_number()OVER(PARTITION BY TEAM ORDER BY PRICE_IN_CR DESC)as team_rnk
from IPLPlayers
)select player,team,price_in_cr,team_rnk from pl_rank where team_rnk<=2;
--====================================================================
--Q5: FIND THE MOST EXPENSIVE PLAYER FROM EACH TEAM,ALONG WITH THE SECOND-EXPENSIVE PLAYER'S NAME AND PRICE
--eXPECTED COLUMNS IN THE RESULT(TEAM,MOSTEXPENSIVEPLAYER,HIGHESTPRICE,SECONDEXPENSIVEPLAYER,SECONDHIGHESTPRICE)
with pl_rank as(
select player,team,price_in_cr,
row_number()OVER(PARTITION BY TEAM ORDER BY PRICE_IN_CR DESC)as team_rnk
from IPLPlayers)
SELECT TEAM,
MAX(CASE WHEN TEAM_RNK=1 THEN PLAYER END) AS MOSTEXPENSIVEPLAYER,
MAX(CASE WHEN TEAM_RNK=1 THEN PRICE_IN_CR END) AS HIGHESTPRICE,
MAX(CASE WHEN TEAM_RNK=2 THEN PLAYER END) AS SECONDEXPENSIVEPLAYER,
MAX(CASE WHEN TEAM_RNK=2 THEN PRICE_IN_CR END) AS SECONDHIGHESTPRICE
FROM pl_rank
GROUP BY TEAM
--====================================================================
--Q7: CLASSIFY PLAYERS AS 'HIGH','MEDIUM','LOW' PRICE BASED ON THE FOLLOWING RULES;
--HIGH; PRICE> 15CRORES
--MEDIUM; PRICE BETWEEN 5 CRORE AND 15CRORES
--LOW; PRICE < 5CRORES
--AND FIND OUT THE NUMBER OF PLAYERS IN EACH BRACKET

WITH CLASSIFY_CAT AS (SELECT TEAM,PLAYER,PRICE_IN_CR,
CASE
WHEN PRICE_IN_CR >15 THEN 'HIGH' 
WHEN PRICE_IN_CR BETWEEN 5 AND 15 THEN 'MEDIUM'
ELSE 'LOW' END AS PRICECATEGORY
FROM IPLPLAYERS)
SELECT TEAM,PRICECATEGORY,COUNT(*)AS 'BUCKET'
FROM CLASSIFY_CAT
GROUP BY TEAM,PRICECATEGORY
ORDER BY TEAM,PRICECATEGORY
--================================================================
--Q8: FIND THE AVERAGE PRICE OF INDIAN PLAUERS AND COMPARE IT WITH OVERSEAS PLAYERS USING SUBQUERY;

SELECT * FROM IPLPLAYERS

SELECT 'INDIAN' AS PLAYERS,
        (SELECT AVG(PRICE_IN_CR) FROM IPLPLAYERS WHERE TYPE LIKE 'INDIAN%')AS 'INDIAN PLAYERS'
UNION ALL
SELECT 'OVERSEAS' AS PLAYERS,
        (SELECT AVG(PRICE_IN_CR) FROM IPLPLAYERS WHERE TYPE LIKE 'OVERSEAS%')AS 'OVERSEAS PLAYERS'

--===========================================================
--Q9: IDENTIFY PLAYERS WHO EARN MORE THAN THE AVERAGE PRICE OF THEIR TEAM.
SELECT player,team,PRICE_IN_CR FROM IPLPLAYERS p
where PRICE_IN_CR >(
SELECT AVG(PRICE_IN_CR) FROM IPLPLAYERS
WHERE TEAM=p.team)

--USING WINDOWS FUNCTION
SELECT player, team, PRICE_IN_CR
FROM (
    SELECT player, team, PRICE_IN_CR,
           AVG(PRICE_IN_CR) OVER (PARTITION BY team) AS team_avg
    FROM IPLPLAYERS
) p
WHERE PRICE_IN_CR > team_avg;
--========================================================

--Q10: FOR EACH ROLE, FIND THE MOST EXPENSIVE PLAYER AND THEIR PRICE USING A CORRELATED SUQUERY
----CORRELATED SUBQUERY:
--THIS MEANS A COLUMN FROM THE SUBQUERY REFERS THE COLUMN FROM THE OUTER QUERY IS CALLED 
--CORRELATE SUBQUERY
SELECT PLAYER,ROLE,PRICE_IN_CR
FROM IPLPLAYERS P
WHERE PRICE_IN_CR=(
SELECT MAX(PRICE_IN_CR)
FROM IPLPLAYERS
WHERE ROLE=P.ROLE)
--===================================================================









--Найти команды, в которых более 3 игроков

SELECT team, COUNT(team) as player_count
FROM players
WHERE team IS NOT NULL
GROUP BY team
HAVING COUNT(team) > 3
ORDER BY player_count DESC;
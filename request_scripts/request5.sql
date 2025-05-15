--Ранжировать игроков по количеству полученных банов

SELECT p.nickname,
       COUNT(b.banned_uuid) as ban_count,
       RANK() OVER (ORDER BY COUNT(b.banned_uuid) DESC) as ban_rank
FROM players p
LEFT JOIN bans b ON p.uuid = b.banned_uuid
GROUP BY p.nickname
ORDER BY ban_count DESC
LIMIT 10;
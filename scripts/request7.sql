--Найти игроков, которые и банили других, и сами получали баны

SELECT DISTINCT p.nickname
FROM players p
JOIN bans b1 ON p.uuid = b1.adm_uuid
JOIN bans b2 ON p.uuid = b2.banned_uuid;
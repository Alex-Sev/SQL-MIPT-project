--Вывести топ-3 самых "нарушающих" игрока в каждой команде по общему количеству нарушений (баны + варны + мьюты + кики)

WITH violations AS (
  -- Собираем все нарушения в одну таблицу
  SELECT
    p.uuid,
    p.nickname,
    p.team,
    'ban' AS violation_type
  FROM bans b
  JOIN players p ON b.banned_uuid = p.uuid

  UNION ALL

  SELECT
    p.uuid,
    p.nickname,
    p.team,
    'warn' AS violation_type
  FROM warnings w
  JOIN players p ON w.warned_uuid = p.uuid

  UNION ALL

  SELECT
    p.uuid,
    p.nickname,
    p.team,
    'mute' AS violation_type
  FROM mutes m
  JOIN players p ON m.muted_uuid = p.uuid

  UNION ALL

  SELECT
    p.uuid,
    p.nickname,
    p.team,
    'kick' AS violation_type
  FROM kicks k
  JOIN players p ON k.kicked_uuid = p.uuid
),

team_violations AS (
  -- Считаем нарушения по игрокам
  SELECT
    team,
    nickname,
    COUNT(*) AS total_violations,
    -- Оконная функция: ранжируем игроков внутри команды по нарушениям
    ROW_NUMBER() OVER (PARTITION BY team ORDER BY COUNT(*) DESC) AS violation_rank
  FROM violations
  WHERE team IS NOT NULL  -- Игнорируем игроков без команды
  GROUP BY team, nickname
)

-- Выводим топ-3 нарушителя из каждой команды
SELECT
  team,
  nickname,
  total_violations,
  violation_rank AS "rank_in_team"
FROM team_violations
WHERE violation_rank <= 3
ORDER BY team, violation_rank;
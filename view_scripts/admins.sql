CREATE OR REPLACE VIEW admins_effectiveness AS
WITH admin_stats AS (
    SELECT
        adm_uuid AS admin_uuid,
        COUNT(*) AS bans_count,
        0 AS mutes_count,
        0 AS warnings_count,
        0 AS kicks_count
    FROM
        bans
    GROUP BY
        adm_uuid

    UNION ALL

    SELECT
        adm_uuid AS admin_uuid,
        0 AS bans_count,
        COUNT(*) AS mutes_count,
        0 AS warnings_count,
        0 AS kicks_count
    FROM
        mutes
    GROUP BY
        adm_uuid

    UNION ALL

    SELECT
        adm_uuid AS admin_uuid,
        0 AS bans_count,
        0 AS mutes_count,
        COUNT(*) AS warnings_count,
        0 AS kicks_count
    FROM
        warnings
    GROUP BY
        adm_uuid

    UNION ALL

    SELECT
        adm_uuid AS admin_uuid,
        0 AS bans_count,
        0 AS mutes_count,
        0 AS warnings_count,
        COUNT(*) AS kicks_count
    FROM
        kicks
    GROUP BY
        adm_uuid
)

SELECT
    p.uuid,
    p.nickname,
    COALESCE(SUM(s.bans_count), 0) AS total_bans,
    COALESCE(SUM(s.mutes_count), 0) AS total_mutes,
    COALESCE(SUM(s.warnings_count), 0) AS total_warnings,
    COALESCE(SUM(s.kicks_count), 0) AS total_kicks,
    COALESCE(SUM(s.bans_count + s.mutes_count + s.warnings_count + s.kicks_count), 0) AS total_punishments
FROM
    players p
LEFT JOIN
    admin_stats s ON p.uuid = s.admin_uuid
WHERE
    p.uuid IN (SELECT DISTINCT adm_uuid FROM bans
               UNION
               SELECT DISTINCT adm_uuid FROM mutes
               UNION
               SELECT DISTINCT adm_uuid FROM warnings
               UNION
               SELECT DISTINCT adm_uuid FROM kicks)
GROUP BY
    p.uuid, p.nickname
ORDER BY
    total_punishments DESC, total_bans DESC, total_mutes DESC;
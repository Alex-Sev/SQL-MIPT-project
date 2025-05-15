CREATE INDEX idx_bans_active ON bans(banned_uuid, exp_time)
WHERE exp_time > NOW();

CREATE INDEX idx_punishments_by_admin ON bans (adm_uuid, time DESC)
WHERE exp_time IS NULL OR exp_time > NOW();
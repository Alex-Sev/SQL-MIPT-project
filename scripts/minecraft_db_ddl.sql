-- Создаем базу данных
CREATE DATABASE minecraft_server_db;

-- Подключаемся к созданной базе данных
\c minecraft_server_db

-- Создаем перечисление для типов подписки
DROP TYPE IF EXISTS subscription_type CASCADE;
CREATE TYPE subscription_type AS ENUM (
    '1_month',
    '3_months',
    '1_year',
    'lifetime'
);

CREATE EXTENSION IF NOT EXISTS ltree;

-- Создаем таблицу игроков (основная сущность)
DROP TABLE IF EXISTS players CASCADE;
CREATE TABLE players (
    uuid UUID PRIMARY KEY,
    nickname VARCHAR(16) NOT NULL UNIQUE,
    first_entry_time TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    sub_type subscription_type NOT NULL,
    exp_time TIMESTAMP WITH TIME ZONE,
    team VARCHAR(32)
);

-- Создаем таблицу статей нарушений
DROP TABLE IF EXISTS violation_articles CASCADE;
CREATE TABLE violation_articles (
    number ltree NOT NULL PRIMARY KEY, -- формат типа "4.13.2"
    name VARCHAR(100) NOT NULL,
    description TEXT,
    rec_punishment VARCHAR(100)
);

-- Создаем таблицу банов
DROP TABLE IF EXISTS bans CASCADE;
CREATE TABLE bans (
    ban_id SERIAL PRIMARY KEY,
    banned_uuid UUID NOT NULL REFERENCES players(uuid),
    adm_uuid UUID NOT NULL REFERENCES players(uuid),
    article ltree NOT NULL REFERENCES violation_articles(number),
    time TIMESTAMP WITH TIME ZONE NOT NULL,
    exp_time TIMESTAMP WITH TIME ZONE NOT NULL,
    message TEXT,

    CONSTRAINT valid_ban_period CHECK (exp_time > time)
);

-- Создаем таблицу мьютов
DROP TABLE IF EXISTS mutes CASCADE;
CREATE TABLE mutes (
    mute_id SERIAL PRIMARY KEY,
    muted_uuid UUID NOT NULL REFERENCES players(uuid),
    adm_uuid UUID NOT NULL REFERENCES players(uuid),
    article ltree NOT NULL REFERENCES violation_articles(number),
    time TIMESTAMP WITH TIME ZONE NOT NULL,
    exp_time TIMESTAMP WITH TIME ZONE NOT NULL,
    message TEXT,

    CONSTRAINT valid_mute_period CHECK (exp_time > time)
);

-- Создаем таблицу варнов
DROP TABLE IF EXISTS warnings CASCADE;
CREATE TABLE warnings (
    warning_id SERIAL PRIMARY KEY,
    warned_uuid UUID NOT NULL REFERENCES players(uuid),
    adm_uuid UUID NOT NULL REFERENCES players(uuid),
    article ltree NOT NULL REFERENCES violation_articles(number),
    time TIMESTAMP WITH TIME ZONE NOT NULL,
    exp_time TIMESTAMP WITH TIME ZONE,
    message TEXT,

    CONSTRAINT valid_warning_exp_time CHECK (exp_time IS NULL OR exp_time > time)
);

-- Создаем таблицу киков
DROP TABLE IF EXISTS kicks CASCADE;
CREATE TABLE kicks (
    kick_id SERIAL PRIMARY KEY,
    kicked_uuid UUID NOT NULL REFERENCES players(uuid),
    adm_uuid UUID NOT NULL REFERENCES players(uuid),
    article ltree NOT NULL REFERENCES violation_articles(number),
    time TIMESTAMP WITH TIME ZONE NOT NULL,
    message TEXT
);
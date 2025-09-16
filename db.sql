CREATE DATABASE hp_api_db;

\c hp_api_db;

CREATE TABLE characters(
    id SERIAL PRIMARY KEY,
    fullname TEXT NOT NULL,
    nickname TEXT NOT NULL,
    house TEXT,
);
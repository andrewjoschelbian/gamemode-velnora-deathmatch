-- Velnora Deathmatch - Database Schema (Phase 1 - Phase 4)
-- Target: MySQL 5.7+ / MariaDB 10.x (Local Development)

CREATE DATABASE IF NOT EXISTS `velnora_dm`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE `velnora_dm`;

-- Player accounts, statistics, competitive Elo, progression & moderation
CREATE TABLE IF NOT EXISTS `players` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `username` VARCHAR(24) NOT NULL,
    `password_hash` CHAR(64) NOT NULL,
    `password_salt` VARCHAR(32) NOT NULL,
    `skin_id` SMALLINT UNSIGNED NOT NULL DEFAULT 299,
    `cash` INT NOT NULL DEFAULT 0,
    `score` INT NOT NULL DEFAULT 0,
    `kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `deaths` INT UNSIGNED NOT NULL DEFAULT 0,
    `headshots` INT UNSIGNED NOT NULL DEFAULT 0,
    `best_streak` INT UNSIGNED NOT NULL DEFAULT 0,
    `playtime_seconds` INT UNSIGNED NOT NULL DEFAULT 0,
    `hitmarker_enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `level` INT UNSIGNED NOT NULL DEFAULT 1,
    `xp` INT UNSIGNED NOT NULL DEFAULT 0,
    `elo` INT NOT NULL DEFAULT 1000,
    `duel_wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `duel_losses` INT UNSIGNED NOT NULL DEFAULT 0,
    `equipped_hat` SMALLINT NOT NULL DEFAULT 0,
    `unlocked_cosmetics` INT UNSIGNED NOT NULL DEFAULT 0,
    `admin_level` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `mute_until` INT UNSIGNED NOT NULL DEFAULT 0,
    `clan_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `clan_rank` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_login` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_players_username` (`username`),
    KEY `idx_players_kills` (`kills`),
    KEY `idx_players_score` (`score`),
    KEY `idx_players_elo` (`elo`),
    KEY `idx_players_level` (`level`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Persistent account & IP bans
CREATE TABLE IF NOT EXISTS `bans` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `username` VARCHAR(24) NOT NULL,
    `ip_address` VARCHAR(45) NOT NULL,
    `admin_name` VARCHAR(24) NOT NULL,
    `reason` VARCHAR(128) NOT NULL,
    `banned_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `expires_at` INT UNSIGNED NOT NULL DEFAULT 0,
    `active` TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (`id`),
    KEY `idx_bans_username` (`username`, `active`),
    KEY `idx_bans_ip` (`ip_address`, `active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Clan registry
CREATE TABLE IF NOT EXISTS `clans` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(32) NOT NULL,
    `tag` VARCHAR(8) NOT NULL,
    `owner_id` INT UNSIGNED NOT NULL,
    `kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_clans_name` (`name`),
    UNIQUE KEY `uq_clans_tag` (`tag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Schema version tracking
CREATE TABLE IF NOT EXISTS `schema_migrations` (
    `version` VARCHAR(32) NOT NULL,
    `applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `schema_migrations` (`version`) VALUES
    ('0001_initial_foundation'),
    ('0002_phase1_account_stats'),
    ('0003_phase3_competitive_progression'),
    ('0004_phase4_admin_bans'),
    ('0005_phase5_tdm_clans');

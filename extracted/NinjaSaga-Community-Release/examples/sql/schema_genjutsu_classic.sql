
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_claims` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `activity_post_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `activity_claims_activity_post_id_user_id_unique` (`activity_post_id`,`user_id`),
  KEY `activity_claims_user_id_created_at_index` (`user_id`,`created_at`),
  KEY `activity_claims_user_id_index` (`user_id`),
  CONSTRAINT `activity_claims_activity_post_id_foreign` FOREIGN KEY (`activity_post_id`) REFERENCES `activity_posts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_posts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `character_id` bigint unsigned NOT NULL,
  `type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reward` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `max_claims` smallint unsigned NOT NULL DEFAULT '10',
  `claims` smallint unsigned NOT NULL DEFAULT '0',
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `activity_posts_character_id_foreign` (`character_id`),
  KEY `activity_posts_type_index` (`type`),
  KEY `activity_posts_expires_at_index` (`expires_at`),
  KEY `activity_posts_created_at_index` (`created_at`),
  CONSTRAINT `activity_posts_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `battle_audits` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `kind` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ref` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `level` smallint unsigned NOT NULL,
  `ok` tinyint(1) NOT NULL,
  `reason` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `problems` json DEFAULT NULL,
  `rounds` smallint unsigned NOT NULL DEFAULT '0',
  `hits` smallint unsigned NOT NULL DEFAULT '0',
  `max_hit` int unsigned NOT NULL DEFAULT '0',
  `max_action` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `max_ratio` smallint unsigned NOT NULL DEFAULT '0',
  `seconds` decimal(8,2) NOT NULL DEFAULT '0.00',
  `gear` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `battle_audits_character_id_created_at_index` (`character_id`,`created_at`),
  KEY `battle_audits_user_id_index` (`user_id`),
  KEY `battle_audits_character_id_index` (`character_id`),
  KEY `battle_audits_ok_index` (`ok`),
  KEY `battle_audits_created_at_index` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `battle_finishes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `character_id` bigint unsigned NOT NULL,
  `kind` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `seconds` decimal(8,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `battle_finishes_character_id_created_at_index` (`character_id`,`created_at`),
  KEY `battle_finishes_created_at_index` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_friends` (
  `character_id` bigint unsigned NOT NULL,
  `friend_id` bigint unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`character_id`,`friend_id`),
  KEY `character_friends_friend_id_foreign` (`friend_id`),
  CONSTRAINT `character_friends_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE,
  CONSTRAINT `character_friends_friend_id_foreign` FOREIGN KEY (`friend_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_items` (
  `character_id` bigint unsigned NOT NULL,
  `category` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `item_id` int unsigned NOT NULL,
  `quantity` int unsigned NOT NULL DEFAULT '1',
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `bound` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`character_id`,`category`,`item_id`),
  CONSTRAINT `character_items_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_mails` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `character_id` bigint unsigned NOT NULL,
  `type` tinyint unsigned NOT NULL DEFAULT '0',
  `title` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci,
  `sender` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Genjutsu',
  `rewards` json DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `claimed_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `character_mails_character_id_claimed_at_index` (`character_id`,`claimed_at`),
  CONSTRAINT `character_mails_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_missions` (
  `character_id` bigint unsigned NOT NULL,
  `mission_id` int unsigned NOT NULL,
  `success` int unsigned NOT NULL DEFAULT '0',
  `fail` int unsigned NOT NULL DEFAULT '0',
  `last_time` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`character_id`,`mission_id`),
  CONSTRAINT `character_missions_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_pets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `character_id` bigint unsigned NOT NULL,
  `pet_id` int unsigned NOT NULL,
  `name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `level` smallint unsigned NOT NULL DEFAULT '1',
  `xp` bigint unsigned NOT NULL DEFAULT '0',
  `skills` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '0',
  `maturity` tinyint unsigned NOT NULL DEFAULT '0',
  `ep` int unsigned NOT NULL DEFAULT '0',
  `equipped` tinyint(1) NOT NULL DEFAULT '0',
  `train_status` json DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `character_pets_character_id_equipped_index` (`character_id`,`equipped`),
  CONSTRAINT `character_pets_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_presets` (
  `character_id` bigint unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `name` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `data` json NOT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`character_id`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_pvp` (
  `character_id` bigint unsigned NOT NULL,
  `play` int unsigned NOT NULL DEFAULT '0',
  `win` int unsigned NOT NULL DEFAULT '0',
  `lose` int unsigned NOT NULL DEFAULT '0',
  `disconnect` int unsigned NOT NULL DEFAULT '0',
  `level_diff_sum` bigint NOT NULL DEFAULT '0',
  `tickets` int unsigned NOT NULL DEFAULT '0',
  `season` int unsigned NOT NULL DEFAULT '0',
  `season_points` int unsigned NOT NULL DEFAULT '0',
  `season_win` int unsigned NOT NULL DEFAULT '0',
  `season_lose` int unsigned NOT NULL DEFAULT '0',
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`character_id`),
  KEY `character_pvp_season_season_points_index` (`season`,`season_points`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `character_states` (
  `character_id` bigint unsigned NOT NULL,
  `key` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` json DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`character_id`,`key`),
  CONSTRAINT `character_states_character_id_foreign` FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `characters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `name` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gender` tinyint unsigned NOT NULL,
  `level` smallint unsigned NOT NULL DEFAULT '1',
  `xp` bigint unsigned NOT NULL DEFAULT '0',
  `rank` tinyint unsigned NOT NULL DEFAULT '1',
  `gold` bigint unsigned NOT NULL DEFAULT '0',
  `hair_color` tinyint unsigned NOT NULL DEFAULT '0',
  `skin_color` tinyint unsigned NOT NULL DEFAULT '0',
  `face` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '01',
  `hair` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '01',
  `fire` smallint unsigned NOT NULL DEFAULT '0',
  `water` smallint unsigned NOT NULL DEFAULT '0',
  `wind` smallint unsigned NOT NULL DEFAULT '0',
  `earth` smallint unsigned NOT NULL DEFAULT '0',
  `lightning` smallint unsigned NOT NULL DEFAULT '0',
  `taijutsu` smallint unsigned NOT NULL DEFAULT '0',
  `genjutsu` smallint unsigned NOT NULL DEFAULT '0',
  `summon` smallint unsigned NOT NULL DEFAULT '0',
  `control` smallint unsigned NOT NULL DEFAULT '0',
  `bloodline` smallint unsigned NOT NULL DEFAULT '0',
  `senjutsu_spirit` int unsigned NOT NULL DEFAULT '0',
  `equipped_skills` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `equipped_weapon` int unsigned NOT NULL DEFAULT '1',
  `equipped_back_item` int unsigned NOT NULL DEFAULT '0',
  `equipped_accessory` int unsigned NOT NULL DEFAULT '0',
  `equipped_body_set` int unsigned NOT NULL DEFAULT '0',
  `active_npc` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `inv_slots` json DEFAULT NULL,
  `daily_task` json DEFAULT NULL,
  `pvp_point` bigint unsigned NOT NULL DEFAULT '0',
  `last_login_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `prestige` bigint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `characters_name_unique` (`name`),
  KEY `characters_user_id_deleted_at_index` (`user_id`,`deleted_at`),
  KEY `characters_level_xp_index` (`level`,`xp`),
  KEY `characters_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_messages` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `channel` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `clan_id` bigint unsigned DEFAULT NULL,
  `from_character_id` bigint unsigned NOT NULL,
  `to_character_id` bigint unsigned DEFAULT NULL,
  `text` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `deleted_by` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `chat_messages_channel_id_index` (`channel`,`id`),
  KEY `chat_messages_clan_id_id_index` (`clan_id`,`id`),
  KEY `chat_messages_from_character_id_id_index` (`from_character_id`,`id`),
  KEY `chat_messages_to_character_id_id_index` (`to_character_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clan_battles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `character_id` bigint unsigned NOT NULL,
  `clan_id` bigint unsigned NOT NULL,
  `target_clan_id` bigint unsigned NOT NULL,
  `defenders` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `recruits` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `quick` tinyint(1) NOT NULL DEFAULT '0',
  `result` tinyint NOT NULL DEFAULT '-1',
  `reputation` int unsigned NOT NULL DEFAULT '0',
  `prestige` int unsigned NOT NULL DEFAULT '0',
  `season` int unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `clan_battles_character_id_index` (`character_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clan_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `clan_id` bigint unsigned NOT NULL,
  `type` smallint unsigned NOT NULL,
  `type_data` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `clan_history_clan_id_index` (`clan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clan_members` (
  `character_id` bigint unsigned NOT NULL,
  `clan_id` bigint unsigned NOT NULL,
  `stamina` smallint unsigned NOT NULL DEFAULT '100',
  `max_stamina` smallint unsigned NOT NULL DEFAULT '100',
  `stamina_at` int unsigned NOT NULL DEFAULT '0',
  `season` int unsigned NOT NULL DEFAULT '0',
  `reputation_gain` bigint unsigned NOT NULL DEFAULT '0',
  `donated_gold` bigint unsigned NOT NULL DEFAULT '0',
  `donated_tokens` bigint unsigned NOT NULL DEFAULT '0',
  `joined_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`character_id`),
  KEY `clan_members_clan_id_index` (`clan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clan_requests` (
  `clan_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`clan_id`,`character_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clan_season_results` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `season` int unsigned NOT NULL,
  `rank` smallint unsigned NOT NULL,
  `clan_id` bigint unsigned NOT NULL,
  `name` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `master_id` bigint unsigned DEFAULT NULL,
  `master` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reputation` bigint unsigned NOT NULL,
  `members` smallint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `clan_season_results_season_rank_unique` (`season`,`rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clans` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `master_id` bigint unsigned NOT NULL,
  `season` int unsigned NOT NULL DEFAULT '0',
  `reputation` bigint unsigned NOT NULL DEFAULT '0',
  `gold` bigint unsigned NOT NULL DEFAULT '0',
  `tokens` bigint unsigned NOT NULL DEFAULT '0',
  `member_slots` smallint unsigned NOT NULL DEFAULT '20',
  `buildings` json DEFAULT NULL,
  `announcement` text COLLATE utf8mb4_unicode_ci,
  `tournament` int unsigned NOT NULL DEFAULT '0',
  `today` date DEFAULT NULL,
  `today_reputation` bigint unsigned NOT NULL DEFAULT '0',
  `today_bonus` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `clans_name_unique` (`name`),
  KEY `clans_season_reputation_index` (`season`,`reputation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `event_runs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `key` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ref` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `starts_at` timestamp NULL DEFAULT NULL,
  `ends_at` timestamp NULL DEFAULT NULL,
  `closing_at` timestamp NULL DEFAULT NULL,
  `state` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'scheduled',
  `rewarded_at` timestamp NULL DEFAULT NULL,
  `summary` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `event_runs_key_starts_at_unique` (`key`,`starts_at`),
  KEY `event_runs_state_ends_at_index` (`state`,`ends_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `event_transitions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `event_run_id` bigint unsigned NOT NULL,
  `from` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `to` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `at` timestamp NULL DEFAULT NULL,
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `event_transitions_event_run_id_index` (`event_run_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `friend_requests` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `from_character_id` bigint unsigned NOT NULL,
  `to_character_id` bigint unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `friend_requests_from_character_id_to_character_id_unique` (`from_character_id`,`to_character_id`),
  KEY `friend_requests_to_character_id_foreign` (`to_character_id`),
  CONSTRAINT `friend_requests_from_character_id_foreign` FOREIGN KEY (`from_character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE,
  CONSTRAINT `friend_requests_to_character_id_foreign` FOREIGN KEY (`to_character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_events` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `key` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `recurrence` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'once',
  `rule` json DEFAULT NULL,
  `starts_at` timestamp NULL DEFAULT NULL,
  `ends_at` timestamp NULL DEFAULT NULL,
  `params` json DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `game_events_key_index` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_ledger` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned DEFAULT NULL,
  `action` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gold` bigint NOT NULL DEFAULT '0',
  `tokens` bigint NOT NULL DEFAULT '0',
  `items` json DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `game_ledger_user_id_index` (`user_id`),
  KEY `game_ledger_character_id_index` (`character_id`),
  KEY `game_ledger_created_at_index` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_requests` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sender_id` bigint unsigned NOT NULL,
  `receiver_id` bigint unsigned NOT NULL,
  `type` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `data` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `controller` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `day` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `game_requests_once_a_day` (`sender_id`,`receiver_id`,`type`,`controller`,`day`),
  KEY `game_requests_receiver_id_expires_at_index` (`receiver_id`,`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_sessions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `session_key` char(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned DEFAULT NULL,
  `ip` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amf_seq` int unsigned NOT NULL DEFAULT '0',
  `last_seen_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `game_sessions_session_key_unique` (`session_key`),
  KEY `game_sessions_user_id_index` (`user_id`),
  KEY `game_sessions_character_id_index` (`character_id`),
  KEY `game_sessions_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gift_code_claims` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gift_code_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gift_code_claims_gift_code_id_user_id_unique` (`gift_code_id`,`user_id`),
  KEY `gift_code_claims_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gift_codes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code1` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code2` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rewards` json NOT NULL,
  `locked_to_user_id` bigint unsigned DEFAULT NULL,
  `batch_id` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `max_uses` int unsigned DEFAULT NULL,
  `uses` int unsigned NOT NULL DEFAULT '0',
  `min_level` smallint unsigned NOT NULL DEFAULT '1',
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `starts_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gift_codes_code1_code2_unique` (`code1`,`code2`),
  KEY `gift_codes_name_index` (`name`),
  KEY `gift_codes_locked_to_user_id_index` (`locked_to_user_id`),
  KEY `gift_codes_batch_id_index` (`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_battles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `season` int unsigned NOT NULL,
  `phase` tinyint unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `crew_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `target_crew_id` bigint unsigned DEFAULT NULL,
  `damage` int unsigned NOT NULL DEFAULT '0',
  `merit` int unsigned NOT NULL DEFAULT '0',
  `won` tinyint(1) NOT NULL DEFAULT '0',
  `note` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `gj_crew_battles_season_crew_id_index` (`season`,`crew_id`),
  KEY `gj_crew_battles_character_id_index` (`character_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_castles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `season` int unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner_crew_id` bigint unsigned DEFAULT NULL,
  `wall` int unsigned NOT NULL DEFAULT '0',
  `wall_max` int unsigned NOT NULL DEFAULT '0',
  `round` int unsigned NOT NULL DEFAULT '1',
  `captured_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gj_crew_castles_season_slot_unique` (`season`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_chars` (
  `character_id` bigint unsigned NOT NULL,
  `stamina` smallint unsigned NOT NULL DEFAULT '100',
  `max_stamina` smallint unsigned NOT NULL DEFAULT '100',
  `stamina_at` timestamp NULL DEFAULT NULL,
  `merit` int unsigned NOT NULL DEFAULT '0',
  `role_limit_at` timestamp NULL DEFAULT NULL,
  `left_at` timestamp NULL DEFAULT NULL,
  `recover_at` timestamp NULL DEFAULT NULL,
  `mg_day` date DEFAULT NULL,
  `mg_used` tinyint unsigned NOT NULL DEFAULT '0',
  `mg_bought` tinyint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`character_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_damage` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `season` int unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `crew_id` bigint unsigned NOT NULL,
  `phase` tinyint unsigned NOT NULL,
  `round` int unsigned NOT NULL DEFAULT '0',
  `damage` bigint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `gj_crew_damage_key` (`season`,`slot`,`crew_id`,`phase`,`round`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `crew_id` bigint unsigned NOT NULL,
  `text` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `gj_crew_history_crew_id_id_index` (`crew_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_members` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `crew_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `role` tinyint unsigned NOT NULL DEFAULT '2',
  `season` int unsigned NOT NULL DEFAULT '0',
  `damage` bigint unsigned NOT NULL DEFAULT '0',
  `boss_kill` int unsigned NOT NULL DEFAULT '0',
  `merit_earned` int unsigned NOT NULL DEFAULT '0',
  `gold_donated` bigint unsigned NOT NULL DEFAULT '0',
  `token_donated` int unsigned NOT NULL DEFAULT '0',
  `defender_hp` int unsigned NOT NULL DEFAULT '0',
  `defender_max` int unsigned NOT NULL DEFAULT '0',
  `joined_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gj_crew_members_character_id_unique` (`character_id`),
  KEY `gj_crew_members_crew_id_index` (`crew_id`),
  KEY `gj_crew_members_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_requests` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `crew_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `kind` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'request',
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gj_crew_requests_crew_id_character_id_unique` (`crew_id`,`character_id`),
  KEY `gj_crew_requests_character_id_index` (`character_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crew_seasons` (
  `season` int unsigned NOT NULL,
  `spent` bigint unsigned NOT NULL DEFAULT '0',
  `castles_at` timestamp NULL DEFAULT NULL,
  `rewarded_at` timestamp NULL DEFAULT NULL,
  `summary` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`season`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_crews` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `master_id` bigint unsigned NOT NULL,
  `elder_id` bigint unsigned DEFAULT NULL,
  `max_members` tinyint unsigned NOT NULL DEFAULT '20',
  `golds` bigint unsigned NOT NULL DEFAULT '0',
  `tokens` int unsigned NOT NULL DEFAULT '0',
  `kushi_dango` tinyint unsigned NOT NULL DEFAULT '0',
  `tea_house` tinyint unsigned NOT NULL DEFAULT '0',
  `bath_house` tinyint unsigned NOT NULL DEFAULT '0',
  `training_centre` tinyint unsigned NOT NULL DEFAULT '0',
  `announcement` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `renamed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gj_crews_name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_feed` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `character_name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reward` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `currency` varchar(8) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `draws` smallint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `gj_feed_kind_id_index` (`kind`,`id`),
  KEY `gj_feed_kind_character_id_id_index` (`kind`,`character_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_giveaway_draws` (
  `period` int unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `prize` json NOT NULL,
  `winners` json NOT NULL,
  `drawn_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`period`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_giveaway_entries` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `period` int unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `tickets` tinyint unsigned NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gj_giveaway_entries_period_slot_user_id_unique` (`period`,`slot`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_market_listings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `seller_user_id` bigint unsigned NOT NULL,
  `seller_character_id` bigint unsigned NOT NULL,
  `seller_name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `item` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` int unsigned NOT NULL,
  `status` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `buyer_character_id` bigint unsigned DEFAULT NULL,
  `buyer_name` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fee` int unsigned NOT NULL DEFAULT '0',
  `expires_at` timestamp NOT NULL,
  `closed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `gj_market_listings_status_expires_at_index` (`status`,`expires_at`),
  KEY `gj_market_listings_seller_character_id_status_index` (`seller_character_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gj_pet_villa` (
  `character_id` bigint unsigned NOT NULL,
  `slot` tinyint unsigned NOT NULL,
  `unlocked` tinyint(1) NOT NULL DEFAULT '0',
  `pet_id` bigint unsigned DEFAULT NULL,
  `ends_at` timestamp NULL DEFAULT NULL,
  `gold_spent` int unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`character_id`,`slot`),
  KEY `gj_pet_villa_pet_id_index` (`pet_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `monthly_package_claims` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `package` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `period` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `monthly_package_claims_character_id_package_unique` (`character_id`,`package`),
  KEY `monthly_package_claims_user_id_period_index` (`user_id`,`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `monthly_package_picks` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `period` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `package` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `delivery` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payment_order_id` bigint unsigned DEFAULT NULL,
  `claim_id` bigint unsigned DEFAULT NULL,
  `mailed_to` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `monthly_package_picks_payment_order_id_unique` (`payment_order_id`),
  KEY `monthly_package_picks_user_id_period_index` (`user_id`,`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pve_battles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `season` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `match_key` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quest` smallint unsigned NOT NULL,
  `members` json NOT NULL,
  `scores` json NOT NULL,
  `bonus` decimal(4,2) NOT NULL DEFAULT '1.00',
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pve_battles_match_key_unique` (`match_key`),
  KEY `pve_battles_season_index` (`season`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pve_scores` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `season` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `score` int unsigned NOT NULL DEFAULT '0',
  `battles` int unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pve_scores_season_character_id_unique` (`season`,`character_id`),
  KEY `pve_scores_season_score_index` (`season`,`score`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pve_seasons` (
  `season` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`season`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pvp_battles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `match_key` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mode` tinyint unsigned NOT NULL,
  `team_a` json NOT NULL,
  `team_b` json NOT NULL,
  `winners` json NOT NULL,
  `left` json DEFAULT NULL,
  `seconds` int unsigned NOT NULL DEFAULT '0',
  `rated` tinyint(1) NOT NULL DEFAULT '1',
  `season` int unsigned NOT NULL DEFAULT '0',
  `points` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pvp_battles_match_key_unique` (`match_key`),
  KEY `pvp_battles_created_at_index` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pvp_season_results` (
  `season` int unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `rank` int unsigned NOT NULL,
  `points` int unsigned NOT NULL,
  `wins` int unsigned NOT NULL,
  `loses` int unsigned NOT NULL,
  `league` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rewards` json NOT NULL,
  PRIMARY KEY (`season`,`character_id`),
  KEY `pvp_season_results_season_rank_index` (`season`,`rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pvp_seasons` (
  `season` int unsigned NOT NULL,
  `frozen_at` timestamp NULL DEFAULT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`season`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `season_appeals` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `audit_id` bigint unsigned NOT NULL,
  `entry_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `reply` text COLLATE utf8mb4_unicode_ci,
  `decided_by` bigint unsigned DEFAULT NULL,
  `decided_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `season_appeals_entry_id_user_id_unique` (`entry_id`,`user_id`),
  KEY `season_appeals_status_index` (`status`),
  KEY `season_appeals_audit_id_index` (`audit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `season_audits` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `kind` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ref` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'checking',
  `ended_at` timestamp NULL DEFAULT NULL,
  `review_until` timestamp NULL DEFAULT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  `summary` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `season_audits_kind_ref_unique` (`kind`,`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `season_entries` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `audit_id` bigint unsigned NOT NULL,
  `subject_type` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `subject_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `name` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `points` bigint NOT NULL,
  `deducted` bigint NOT NULL DEFAULT '0',
  `frozen_rank` int unsigned NOT NULL,
  `final_rank` int unsigned DEFAULT NULL,
  `excluded` tinyint(1) NOT NULL DEFAULT '0',
  `data` json DEFAULT NULL,
  `rewards` json DEFAULT NULL,
  `rewarded_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `season_entries_audit_id_subject_type_subject_id_unique` (`audit_id`,`subject_type`,`subject_id`),
  KEY `season_entries_audit_id_final_rank_index` (`audit_id`,`final_rank`),
  KEY `season_entries_audit_id_index` (`audit_id`),
  KEY `season_entries_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `season_entry_users` (
  `entry_id` bigint unsigned NOT NULL,
  `character_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`entry_id`,`character_id`),
  KEY `season_entry_users_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `season_findings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `audit_id` bigint unsigned NOT NULL,
  `entry_id` bigint unsigned NOT NULL,
  `rule` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `weight` tinyint unsigned NOT NULL DEFAULT '1',
  `points` bigint NOT NULL DEFAULT '0',
  `evidence` json DEFAULT NULL,
  `status` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `decided_by` bigint unsigned DEFAULT NULL,
  `decided_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `season_findings_audit_id_index` (`audit_id`),
  KEY `season_findings_entry_id_index` (`entry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `season_pass` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `run` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `xp` int unsigned NOT NULL DEFAULT '0',
  `day` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `day_xp` int unsigned NOT NULL DEFAULT '0',
  `plus` tinyint(1) NOT NULL DEFAULT '0',
  `claims` json DEFAULT NULL,
  `week` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `week_counts` json DEFAULT NULL,
  `week_done` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `season_pass_user_id_run_unique` (`user_id`,`run`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_states` (
  `user_id` bigint unsigned NOT NULL,
  `key` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` json DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`user_id`,`key`),
  KEY `user_states_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


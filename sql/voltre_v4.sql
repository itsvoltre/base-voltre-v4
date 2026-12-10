SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO';

CREATE TABLE IF NOT EXISTS `account_info` (
  `account_id` varchar(50) NOT NULL DEFAULT 'NULL',
  `license` varchar(50) NOT NULL,
  `steam` varchar(22) DEFAULT NULL,
  `xbl` varchar(50) DEFAULT NULL,
  `discord` varchar(50) DEFAULT NULL,
  `live` varchar(50) DEFAULT NULL,
  `fivem` varchar(50) DEFAULT NULL,
  `mail` varchar(265) DEFAULT NULL,
  `name` varchar(50) DEFAULT NULL,
  `ip` varchar(20) DEFAULT NULL,
  `guid` varchar(20) DEFAULT NULL,
  `first_connection` timestamp NULL DEFAULT current_timestamp(),
  `created_at` text DEFAULT NULL,
  PRIMARY KEY (`account_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `activity` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `recolte` varchar(255) NOT NULL,
  `itemrecolte` varchar(255) NOT NULL,
  `traitement` varchar(255) NOT NULL,
  `itemtraitement` varchar(255) NOT NULL,
  `vente` varchar(255) NOT NULL,
  `PrixVente` varchar(255) NOT NULL,
  `illegal` int(11) NOT NULL DEFAULT 0,
  `blipid` int(11) DEFAULT 682,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS `addon_account` (
  `name` varchar(60) NOT NULL,
  `label` varchar(100) NOT NULL,
  `shared` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `addon_account_data` (
  `id` int(11) NOT NULL,
  `account_name` varchar(255) DEFAULT NULL,
  `money` double NOT NULL,
  `owner` varchar(60) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `addon_inventory` (
  `name` varchar(60) NOT NULL,
  `label` varchar(100) NOT NULL,
  `shared` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `addon_inventory_items` (
  `id` int(11) NOT NULL,
  `inventory_name` varchar(100) NOT NULL,
  `name` varchar(100) NOT NULL,
  `count` int(11) NOT NULL,
  `owner` varchar(60) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `baninfo` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(50) DEFAULT NULL,
  `identifier` varchar(25) DEFAULT NULL,
  `liveid` varchar(21) DEFAULT NULL,
  `xblid` varchar(21) DEFAULT NULL,
  `discord` varchar(30) DEFAULT NULL,
  `playerip` varchar(25) DEFAULT NULL,
  `playername` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `banlist` (
  `banid` int(11) NOT NULL AUTO_INCREMENT,
  `idunique` int(11) DEFAULT NULL,
  `license` varchar(50) NOT NULL,
  `identifier` varchar(25) DEFAULT NULL,
  `liveid` varchar(21) DEFAULT NULL,
  `xblid` varchar(21) DEFAULT NULL,
  `discord` varchar(30) DEFAULT NULL,
  `playerip` varchar(25) DEFAULT NULL,
  `targetplayername` varchar(32) DEFAULT NULL,
  `sourceplayername` varchar(32) DEFAULT NULL,
  `reason` varchar(255) NOT NULL,
  `timeat` varchar(50) NOT NULL,
  `expiration` varchar(50) NOT NULL,
  `permanent` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`banid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `banlisthistory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(50) DEFAULT NULL,
  `identifier` varchar(25) DEFAULT NULL,
  `liveid` varchar(21) DEFAULT NULL,
  `xblid` varchar(21) DEFAULT NULL,
  `discord` varchar(30) DEFAULT NULL,
  `playerip` varchar(25) DEFAULT NULL,
  `targetplayername` varchar(32) DEFAULT NULL,
  `sourceplayername` varchar(32) DEFAULT NULL,
  `reason` varchar(255) NOT NULL,
  `timeat` int(11) NOT NULL,
  `added` varchar(40) NOT NULL,
  `expiration` int(11) NOT NULL,
  `permanent` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `billing` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL,
  `sender` varchar(255) NOT NULL,
  `target_type` varchar(50) NOT NULL,
  `target` varchar(255) NOT NULL,
  `label` varchar(255) NOT NULL,
  `amount` int(11) NOT NULL,
  `date` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `datastore_data` (
  `id` int(11) NOT NULL,
  `name` varchar(60) NOT NULL,
  `data` longtext DEFAULT NULL,
  `owner` varchar(60) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `dealership_purchases` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shop` varchar(50) NOT NULL,
  `buyer` varchar(100) NOT NULL,
  `model` varchar(50) NOT NULL,
  `plate` varchar(20) NOT NULL,
  `cost` int(11) NOT NULL DEFAULT 0,
  `purchase_date` varchar(50) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `dealership_sales` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shop` varchar(50) NOT NULL,
  `seller` varchar(100) NOT NULL,
  `buyer` varchar(100) NOT NULL,
  `vehicle_data` longtext NOT NULL,
  `sale_price` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `shop` (`shop`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `drugs_circuits` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` longtext DEFAULT NULL,
  `label` longtext DEFAULT NULL,
  `recolte` longtext DEFAULT NULL,
  `traitement` longtext DEFAULT NULL,
  `animtype` longtext DEFAULT NULL,
  `animdict` longtext DEFAULT NULL,
  `anim` longtext DEFAULT NULL,
  `animtime` int(11) DEFAULT NULL,
  `marker` tinyint(1) DEFAULT 0,
  `props` longtext DEFAULT NULL,
  `name_pooch` longtext DEFAULT NULL,
  `label_pooch` longtext DEFAULT NULL,
  `animtype_t` longtext DEFAULT NULL,
  `animdict_t` longtext DEFAULT NULL,
  `anim_t` longtext DEFAULT NULL,
  `animtime_t` int(11) DEFAULT NULL,
  `marker_t` tinyint(1) DEFAULT 0,
  `props_t` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `drugs_sell` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `position` varchar(255) DEFAULT NULL,
  `message` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `fine_types` (
  `id` int(11) NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `amount` int(11) DEFAULT NULL,
  `category` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `garage` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `pos` varchar(255) NOT NULL,
  `SpawnPoint` varchar(255) NOT NULL,
  `DeletePoint` varchar(255) NOT NULL,
  `blip` int(11) DEFAULT 0,
  `type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS `gofast_reputation` (
  `identifier` varchar(255) NOT NULL,
  `xp` int(11) NOT NULL DEFAULT 0,
  `total_missions` int(11) NOT NULL DEFAULT 0,
  `total_failed` int(11) NOT NULL DEFAULT 0,
  `blacklisted` tinyint(1) NOT NULL DEFAULT 0,
  `blacklisted_at` datetime DEFAULT NULL,
  `contact_trust` longtext DEFAULT NULL,
  `last_mission` datetime DEFAULT NULL,
  `stolen_cargo_value` int(11) NOT NULL DEFAULT 0,
  `was_crew_betrayal` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `gunfight_stats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(255) NOT NULL,
  `kills` int(11) NOT NULL,
  `deaths` int(11) NOT NULL,
  `ratio` float NOT NULL,
  `name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `illegal_laboratory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` longtext DEFAULT NULL,
  `type` longtext DEFAULT NULL,
  `interior` longtext DEFAULT NULL,
  `owner` longtext DEFAULT NULL,
  `pos` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `items` (
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  `weight` float NOT NULL DEFAULT 1,
  `rare` tinyint(1) NOT NULL DEFAULT 0,
  `can_remove` tinyint(1) NOT NULL DEFAULT 1,
  `unique` int(11) NOT NULL DEFAULT 0,
  `createAt` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `job_grades` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_name` varchar(50) DEFAULT NULL,
  `grade` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  `salary` int(11) NOT NULL DEFAULT 0,
  `mensuelpay` int(11) NOT NULL DEFAULT 0,
  `skin_male` longtext DEFAULT NULL,
  `skin_female` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `label` varchar(255) NOT NULL,
  `illegal` int(11) DEFAULT 0,
  `whitelisted` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `markers` (
  `name` varchar(255) NOT NULL,
  `label` varchar(255) NOT NULL,
  `position` varchar(255) DEFAULT NULL,
  `job` varchar(255) DEFAULT NULL,
  `actionname` varchar(255) DEFAULT NULL,
  `args1` varchar(255) DEFAULT NULL,
  `args2` varchar(255) DEFAULT NULL,
  `args3` varchar(255) DEFAULT NULL,
  `args4` varchar(255) DEFAULT NULL,
  `args5` varchar(255) DEFAULT NULL,
  `blip` tinyint(1) DEFAULT 0,
  `blipname` varchar(255) DEFAULT NULL,
  `blipsprit` int(11) DEFAULT NULL,
  `blipcolor` int(11) DEFAULT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `owned_vehicles` (
  `owner` varchar(50) NOT NULL,
  `datetoremove` datetime DEFAULT NULL,
  `plate` varchar(12) NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `vehicle` longtext NOT NULL,
  `coffre` text DEFAULT NULL,
  `type` varchar(20) NOT NULL DEFAULT 'car',
  `state` tinyint(1) NOT NULL DEFAULT 0,
  `boutique` tinyint(1) NOT NULL DEFAULT 0,
  `garage` int(11) NOT NULL DEFAULT 1,
  `glovebox` longtext DEFAULT NULL,
  `trunk` longtext DEFAULT NULL,
  `carseller` int(11) DEFAULT 0,
  PRIMARY KEY (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `pawnshop_listings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `seller_name` varchar(60) NOT NULL DEFAULT 'Inconnu',
  `item_name` varchar(100) NOT NULL,
  `item_label` varchar(100) NOT NULL,
  `count` int(11) NOT NULL DEFAULT 1,
  `price_per_unit` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `pawnshop_sales` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `playerstattoos` (
  `identifier` varchar(50) NOT NULL,
  `tattoos` longtext NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `police_casier` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_name` varchar(60) NOT NULL,
  `target_identifier` varchar(100) NOT NULL,
  `target_name` varchar(255) DEFAULT NULL,
  `target_idunique` varchar(60) DEFAULT NULL,
  `agent_identifier` varchar(100) DEFAULT NULL,
  `agent_name` varchar(255) DEFAULT NULL,
  `agent_matricule` varchar(50) DEFAULT NULL,
  `offenses` longtext DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `total_amount` int(11) DEFAULT 0,
  `total_jail` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_target` (`target_identifier`),
  KEY `idx_job` (`job_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `police_penal_code` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_name` varchar(60) NOT NULL,
  `category` varchar(120) NOT NULL,
  `label` varchar(255) NOT NULL,
  `price` int(11) DEFAULT 0,
  `jail_time` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_job` (`job_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `police_radio_codes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_name` varchar(60) NOT NULL,
  `code` varchar(20) NOT NULL,
  `label` varchar(255) NOT NULL,
  `priority` tinyint(4) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_job` (`job_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `properties_list` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` text DEFAULT NULL,
  `info` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `price` varchar(255) DEFAULT NULL,
  `coords` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `isBuy` varchar(255) DEFAULT '0',
  `owner` text DEFAULT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `parms` longtext DEFAULT NULL,
  `immeuble` varchar(50) DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `realtor_active_rentals` (
  `property_name` varchar(64) NOT NULL,
  `tenant_identifier` varchar(64) NOT NULL,
  `tenant_name` varchar(128) NOT NULL,
  `daily_price` int(11) NOT NULL,
  `started_at` int(11) NOT NULL,
  `expires_at` int(11) NOT NULL,
  PRIMARY KEY (`property_name`),
  KEY `idx_expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `realtor_constructions` (
  `property_name` varchar(64) NOT NULL,
  `owner_identifier` varchar(64) NOT NULL,
  `interior` varchar(32) NOT NULL,
  `finishes_at` int(11) NOT NULL,
  `notified` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`property_name`),
  KEY `idx_finishes_notified` (`finishes_at`,`notified`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `realtor_sales` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `property_name` varchar(64) NOT NULL,
  `property_label` varchar(128) NOT NULL,
  `interior` varchar(32) NOT NULL,
  `neighborhood` varchar(64) NOT NULL,
  `mode` enum('sell','rent') NOT NULL,
  `seller_identifier` varchar(64) NOT NULL,
  `seller_name` varchar(128) NOT NULL,
  `buyer_identifier` varchar(64) NOT NULL,
  `buyer_name` varchar(128) NOT NULL,
  `price` int(11) NOT NULL DEFAULT 0,
  `days` int(11) NOT NULL DEFAULT 0,
  `created_at` varchar(32) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_property` (`property_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `sanction_list` (
  `target_id` varchar(255) NOT NULL,
  `staff_name` varchar(255) NOT NULL,
  `target_name` varchar(255) NOT NULL,
  `type` varchar(255) NOT NULL,
  `raison` varchar(255) NOT NULL,
  `time` varchar(255) DEFAULT NULL,
  `date` varchar(255) NOT NULL,
  `id` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `society` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` longtext NOT NULL,
  `label` varchar(255) DEFAULT 'Aucun',
  `legal` tinyint(1) DEFAULT 1,
  `data` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `staff` (
  `idunique` int(11) NOT NULL,
  `discord` varchar(255) NOT NULL DEFAULT '0',
  `name` varchar(50) NOT NULL,
  `permission_group` varchar(50) NOT NULL,
  `date` varchar(250) NOT NULL,
  `nbrReport` int(11) NOT NULL DEFAULT 0,
  `nbrReport_take_week` int(11) DEFAULT 0,
  `nbrReport_close_week` int(11) DEFAULT 0,
  PRIMARY KEY (`idunique`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `starterpack` (
  `identifier` varchar(50) NOT NULL,
  `take` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `tebex_players_wallet` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifiers` text NOT NULL,
  `idunique` int(11) NOT NULL DEFAULT 0,
  `transaction` text DEFAULT NULL,
  `price` text NOT NULL,
  `currency` text DEFAULT NULL,
  `points` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `tebex_voltre_fidelite` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(255) NOT NULL DEFAULT '0',
  `havebuy` int(11) NOT NULL DEFAULT 0,
  `totalbuy` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `territoriesshop` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `territories_id` int(11) DEFAULT 0,
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  `type` varchar(24) NOT NULL DEFAULT 'item',
  `price` int(11) NOT NULL DEFAULT 100,
  `points` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `user_licenses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` varchar(60) NOT NULL,
  `owner` varchar(60) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `users` (
  `idunique` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(25) DEFAULT NULL,
  `eval_staff` int(11) DEFAULT NULL,
  `identifier` varchar(255) CHARACTER SET utf8 COLLATE utf8_unicode_ci DEFAULT NULL,
  `discord` varchar(255) DEFAULT NULL,
  `fivem` varchar(255) DEFAULT NULL,
  `permission_group` varchar(50) DEFAULT 'user',
  `permission_level` int(11) DEFAULT 0,
  `streamer` int(11) NOT NULL DEFAULT 0,
  `position` longtext DEFAULT NULL,
  `skin` longtext DEFAULT NULL,
  `accounts` longtext DEFAULT NULL,
  `inventory` longtext DEFAULT NULL,
  `loadout` longtext DEFAULT NULL,
  `job` varchar(50) DEFAULT 'unemployed',
  `job_grade` int(11) DEFAULT 0,
  `job2` varchar(50) DEFAULT 'unemployed2',
  `job2_grade` int(11) DEFAULT 0,
  `status` longtext DEFAULT NULL,
  `playtime` int(11) NOT NULL DEFAULT 0,
  `lastConnection` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `firstname` varchar(255) DEFAULT NULL,
  `lastname` varchar(255) DEFAULT NULL,
  `dateofbirth` varchar(255) DEFAULT NULL,
  `sex` varchar(255) DEFAULT NULL,
  `height` longtext DEFAULT NULL,
  `xp` int(11) DEFAULT 1,
  `clothes` varchar(1000) DEFAULT NULL,
  `smells` text DEFAULT NULL,
  `ata` int(11) DEFAULT NULL,
  `afk_point` int(11) DEFAULT 0,
  `afk_time` int(11) DEFAULT 0,
  `apps` text DEFAULT NULL,
  `widget` text DEFAULT NULL,
  `bt` text DEFAULT NULL,
  `charinfo` text DEFAULT NULL,
  `metadata` mediumtext DEFAULT NULL,
  `cryptocurrency` longtext DEFAULT NULL,
  `cryptocurrencytransfers` text DEFAULT NULL,
  `tattoo` longtext DEFAULT NULL,
  `tutorial_completed` tinyint(1) NOT NULL DEFAULT 0,
  `metabolism` longtext DEFAULT NULL,
  PRIMARY KEY (`idunique`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `users_tig` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(255) NOT NULL,
  `time` varchar(255) NOT NULL,
  `author` varchar(255) NOT NULL,
  `job` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vbackpacks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `clothe_id` int(11) NOT NULL,
  `bag_value` int(11) NOT NULL DEFAULT 0,
  `bag_texture` int(11) NOT NULL DEFAULT 0,
  `custom_name` varchar(255) DEFAULT NULL,
  `contents` longtext DEFAULT ('{}'),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_bag` (`identifier`,`clothe_id`),
  KEY `idx_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vbank` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(255) NOT NULL DEFAULT '0',
  `history` longtext NOT NULL,
  `bankid` longtext NOT NULL,
  `Virement` longtext DEFAULT NULL,
  `card_number` varchar(25) DEFAULT NULL,
  `credits` text DEFAULT ('[]'),
  `pending_transfers` text DEFAULT ('[]'),
  `created_at` bigint(20) DEFAULT 0,
  `pin` varchar(10) DEFAULT NULL,
  `has_card` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vbattlepass_progress` (
  `identifier` varchar(60) NOT NULL,
  `season_id` varchar(60) NOT NULL DEFAULT 'season_1',
  `level` int(11) NOT NULL DEFAULT 1,
  `xp` int(11) NOT NULL DEFAULT 0,
  `claimed_free` text DEFAULT NULL,
  `claimed_premium` text DEFAULT NULL,
  `last_xp_tick` bigint(20) DEFAULT 0,
  PRIMARY KEY (`identifier`,`season_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vbattlepass_seasons` (
  `season_id` varchar(60) NOT NULL,
  `name` varchar(120) NOT NULL,
  `start_date` bigint(20) NOT NULL,
  `end_date` bigint(20) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`season_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vclothes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` varchar(60) NOT NULL,
  `identifier` varchar(50) DEFAULT NULL,
  `name` longtext DEFAULT NULL,
  `label` varchar(255) DEFAULT NULL,
  `data` longtext DEFAULT NULL,
  `trunk` varchar(20) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vehicles` (
  `model` varchar(60) NOT NULL,
  `name` varchar(60) NOT NULL,
  `price` int(11) NOT NULL,
  `category` varchar(60) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `vfictifveh` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `model` varchar(25) NOT NULL,
  `color` varchar(255) DEFAULT NULL,
  `pos` text NOT NULL,
  `rotation` text NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vgangs` (
  `gangname` varchar(255) NOT NULL,
  `ganglabel` varchar(255) DEFAULT NULL,
  `posCoffre` varchar(255) DEFAULT NULL,
  `point` int(11) NOT NULL DEFAULT 0,
  `zone` text DEFAULT NULL,
  `KitArme` int(11) DEFAULT 0,
  `FabArme` int(11) NOT NULL DEFAULT 0,
  `perms_coffre` varchar(255) NOT NULL DEFAULT '{"2":false,"3":true,"0":false,"1":false}',
  `perms_recruter` varchar(255) NOT NULL DEFAULT '{"2":false,"3":true,"0":false,"1":false}',
  `perms_promouvoir` varchar(255) NOT NULL DEFAULT '{"2":false,"3":true,"0":false,"1":false}',
  `perms_gestionmembre` varchar(255) NOT NULL DEFAULT '{"2":false,"3":true,"0":false,"1":false}',
  `perms_vente` varchar(255) NOT NULL DEFAULT '{"2":false,"3":true,"0":false,"1":false}',
  `perms_fabrication` varchar(255) NOT NULL DEFAULT '{"2":false,"3":true,"0":false,"1":false}',
  `xp` int(11) NOT NULL DEFAULT 0,
  `level` int(11) NOT NULL DEFAULT 1,
  `missions` longtext DEFAULT NULL,
  `missions_reset_daily` varchar(20) DEFAULT NULL,
  `missions_reset_weekly` varchar(20) DEFAULT NULL,
  `total_territories_won` int(11) NOT NULL DEFAULT 0,
  `gangcolor` varchar(10) DEFAULT '#e74c3c',
  `tier` int(11) NOT NULL DEFAULT 1,
  `posFabrication` longtext DEFAULT NULL,
  PRIMARY KEY (`gangname`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vhistoevalstaff` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `idunique` int(11) NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `staffidunique` int(11) NOT NULL,
  `oldeval` int(11) DEFAULT NULL,
  `neweval` int(11) NOT NULL,
  `date` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vhistoriquesociety` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `society` text NOT NULL,
  `label` varchar(255) NOT NULL,
  `info` varchar(255) DEFAULT NULL,
  `time` datetime DEFAULT current_timestamp(),
  `count` int(11) DEFAULT NULL,
  `type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vinventory_slots` (
  `identifier` varchar(60) NOT NULL,
  `layout` longtext NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vinventory_slots_storage` (
  `cache_key` varchar(120) NOT NULL,
  `layout` longtext NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`cache_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vips` (
  `identifier` varchar(50) NOT NULL DEFAULT '0',
  `vip` tinyint(4) NOT NULL DEFAULT 0,
  `expiration` int(11) NOT NULL DEFAULT 0,
  `type` varchar(255) NOT NULL DEFAULT 'Basic',
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `visdead` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(255) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vjails` (
  `jailId` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(70) NOT NULL,
  `idunique` int(11) DEFAULT NULL,
  `time` int(11) DEFAULT 0,
  `raison` varchar(50) DEFAULT 'Raison introuvable',
  `update_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `staffname` varchar(50) DEFAULT NULL,
  `inventory` longtext DEFAULT NULL,
  `jailname` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`jailId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vkevlars` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `item_name` varchar(50) NOT NULL,
  `unique_id` varchar(100) NOT NULL,
  `durability` float NOT NULL DEFAULT 100,
  `equipped` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_unique_id` (`unique_id`),
  KEY `idx_identifier` (`identifier`),
  KEY `idx_equipped` (`identifier`,`equipped`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vlester` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `time` text NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vlogs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` tinytext NOT NULL,
  `data` text NOT NULL,
  `date` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `voltre_doorlock` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `label` varchar(64) DEFAULT NULL,
  `locked` tinyint(1) NOT NULL DEFAULT 1,
  `doors` longtext NOT NULL,
  `groups` longtext DEFAULT NULL,
  `items` longtext DEFAULT NULL,
  `code` varchar(32) DEFAULT NULL,
  `admin_rank` varchar(32) DEFAULT NULL,
  `lockpick` tinyint(1) NOT NULL DEFAULT 1,
  `autolock` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `voutfit` (
  `id` int(11) NOT NULL,
  `job` varchar(100) DEFAULT NULL,
  `label` varchar(100) DEFAULT NULL,
  `value` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vsafezone` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(20) NOT NULL,
  `pos` varchar(255) NOT NULL,
  `points` text NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vstorage` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `coffre` text DEFAULT ('\'{"cash":0,"items":[],"clothes":[],"loadout":[],"dirtycash":0,"maxWeight":1000}\''),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vtrunk` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` varchar(50) DEFAULT NULL,
  `plate` varchar(12) NOT NULL,
  `coffre` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `vusableitem` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `label` varchar(255) NOT NULL,
  `type` varchar(255) NOT NULL DEFAULT 'hunger',
  `number` varchar(255) NOT NULL,
  `metabolism` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `weedplants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` varchar(2555) DEFAULT NULL,
  `inLabo` int(11) NOT NULL DEFAULT 0,
  `coords` longtext NOT NULL,
  `rotation` text DEFAULT NULL,
  `time` int(11) NOT NULL,
  `fertilizer` longtext NOT NULL,
  `water` longtext NOT NULL,
  `gender` varchar(45) NOT NULL,
  `hasBase` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `world_props` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` longtext DEFAULT NULL,
  `owner` longtext DEFAULT NULL,
  `label` longtext DEFAULT NULL,
  `position` varchar(255) DEFAULT NULL,
  `instance` int(11) DEFAULT NULL,
  `heading` varchar(255) DEFAULT NULL,
  `iid` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `datastore` (
  `name` varchar(60) NOT NULL,
  `label` varchar(100) NOT NULL,
  `shared` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('280burger_packaged','280 Burger',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('2tomate','Tomate',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('3glace','Boule Glace',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('7up','7up-Taste',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('7upfinale','7up',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('BubbleTea','BubbleTea',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('CupCake','CupCake',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('acid-meth','Acide',1.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('acier','Acier',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('acierpur','Acier Pur',0.5,0,1,0,'2026-03-05 00:52:58');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('acierrecolte','Acier',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('aciertraitement','Acier Traité',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('aciertraiter','Acier Traité',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('alcoolbrut','Alcool Brut',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('alcooldecontrebande','Alcool de Contrebande',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ammo_pistol','Chargeur(s) Pistolet',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ammo_rifle','Chargeur(s) Fusil',0.12,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ammo_shotgun','Chargeur(s) Pompe',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ammo_smg','Chargeur(s) SMG',1,0,1,0,'2026-04-15 20:04:30');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ammo_sniper','Chargeur(s) Sniper',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('apple','Pomme',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('argent','Argent',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('armor','Kevlar Basic Noir',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('armor390','Kevlar Lourd Militaire',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('armor391','Kevlar Lourd Brun',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('armor392','Kevlar Lourd Noir',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bag','Bag',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bandage','Bandage',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bank_card','Carte Bancaire',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bankcard','Carte d\'accès Banque',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bankcard2','Carte d\'accès Banque',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('barreprot1','Barre Chocolat Intense',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('barreprot2','Barre Jungle Bite',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('barreprot3','Barre Sismo Choco',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('basevoltre','Base Voltre',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('basic_cuff','Menottes Basique',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('basic_key','Clefs de Menottes Basique',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bbt1','Matcha Émeraude',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bbt2','Blue Lagoon',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bbt3','Brown Sugar Deluxe',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bbt4','Purple Dream',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('beef_cuit','Steack cuit',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('beer','Bière',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('beer1','Bière Liberty',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('beer2','Bière Stronzo',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('blackphone','Boitier Darknet',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bleeder-burger','The Bleeder Burger',1,0,1,0,'2026-03-15 21:34:45');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bmx','BMX',1,0,1,0,'2026-04-25 11:53:13');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('boeufdrussi','Boeuf',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bois','Buche de Bois',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('boissoncola','Boisson Cola',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('boite_lettres','Carton de Lettres',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('boitepizza','Boite Pizza',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('boulesdetapioca','Boule de Tapioca',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bourbon','Bourbon Old Blood',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bread','Pain',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubble_tea','BubbleTea Tea',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubble_tea_bleu','BubbleTea Tea',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubble_tea_orange','Bubble Tea Orange',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubble_tea_violet','Bubble Tea Violet',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubbletea','Bubble Tea',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubbleteaargent','Bubble Tea Argent',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('bubbleteacitron','Bubble Tea Citron Vert',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('burger','Burger',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('burger_burgershot','Burger de BurgerShot',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('burgerdouble','Burger Double',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('burgersale','Burger Saleeeeeee',1,0,1,0,'2026-04-26 12:56:12');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cafe','Cafe',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cagoule','Cagoule',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_afk_gold','Caisse AFK Gold',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_afk_legendaire','Caisse AFK Legendaire',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_arme','Caisse Arme',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_diamond','Caisse Légendaire',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_fidelite','Caisse Fidéliter',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_gold','Caisse Gold',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('caisse_ruby','Caisse Ultime',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('camera','Panel Caméra',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('carokit','Kit carosserie',3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('carotool','Outils carosserie',4,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cayorecolte','Cayo',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cayotraitement','Pochon de Cayo',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ceinture_explosive','Ceinture Explosive',5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('champagne','Champagne',0.4,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('champignonrecolte','Champignon',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('champignontraitement','Champignon Traité',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chargeur','Chargeur',0.8,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cheese','Fromage',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chest_100','Grand Coffre',12,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chest_25','Petit Coffre',4,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chest_50','Coffre Moyen',7,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chips1','Chips BBQ Smoke',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chips2','Chips Choco Milk',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chips3','Green Onion Chips',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chips4','Chips Classic',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chips5','Red Spice Chips',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chips6','Salsa Party Chips',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('chocolat','Chocolat',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cigare','Cigare',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cigarette','Cigarette',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ciseaux','Ciseaux',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('classic_burger_burgershot','Classic Burger BurgerShot',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('classic_phone','Iphone Classic',-1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('classicburger','Classic Burger',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cleankit','Kit de nétoyage',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('coca','Coca-Cola',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocacola','Cola-Taste',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocafinale','Coca',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocafrais','Coca Frais',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocaine','Cocaine Pur',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocainerecolte','Cocaïne',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocainetraitement','Pochon de Cocaïne',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cocavanille','Coca Cola Vanille',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('codeine','Codéine Pure',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('codeinetraitement','Codeine',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('coke_brick','Brique de Coke',1,0,1,0,'2026-04-02 17:54:26');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('coke_pooch','Pochon de Coke',0.1,0,1,0,'2025-05-01 18:10:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cola','Coca',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('composant_electronique','Composant Électronique',0.1,0,1,0,'2026-03-15 22:09:56');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('composant_weapon','Composant d\'armes',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('copper','Cuivre',1,0,1,0,'2026-04-22 12:09:14');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cuivre','Cuivre',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('cuivreetamer','Cuivre étamé',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('defibrillateur','Défibrillateur',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('delivery_tablet','Tablette de livraison',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('deo','Déodorant',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('dessertfraise','Dessert Fraise',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('donuts1','Donut Choco Deluxe',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('donuts2','Donut Fraise Sweet',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('donuts3','Donut Pistache Crunch',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('donuts4','Donut Bubble Sky',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('donuts5','Donut Myrtille Royale',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('doublecheese_packaged','Double Cheese',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('doublechesse_burgershot','Double Chesse BurgerShot',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('drill','Perceuse',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('drive','Permis de conduire',0.2,0,1,1,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('drugs_scissors','Ciseau de jardinage',0.6,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('earthbag','Sac de terre',5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('eau','Eau Pure',0.01,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('empty_pooch','Pochon Vide',0.01,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('eng1','Fuego Boost',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('eng2','Holla Energy',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('eng3','Junk Xtreme',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fanta','Fanta',1.4,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fentanyl','Fentanyl',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fentanyltraitement','Fentanyl Traité',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fertilizer','Sac d\'engrais',5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('firstaidkit','Trousse premier secours',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fixkit','Kit réparation',1.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fixtool','Outils réparation',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('fraises','Fraises',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('frite','Frites',1,0,1,0,'2026-04-01 17:35:15');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('frites','Frites',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('gauffredrusillas','Gauffre',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('gofast_tablet','Tablette GoFast',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('grand_cru','Grand cru',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('grapperaisin','Grappe de raisin',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('hack_laptop','Ordinateur de Hack',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('handcuff','Serre câble ',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('hazmat','Combinaison Hazmat',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('heart-stopper-burger','Heart Stopper Burger',1,0,1,0,'2026-03-15 21:34:45');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('hotdog','Hot Dog',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ice','Glaçon',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('icetea','IceTea',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('id_card','ID Card',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('identity_card','Carte d\'identité',0.1,0,1,1,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jagerbomb','Jägermeister',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jagercerbere','Jäger Cerbère',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jetoncustom','Jeton Custom',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jewels','Bijou',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('juice1','Apple Juice Éclat',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('juice2','Grape Juice Royale',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('juice3','Lemon Juice Boost',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('juice4','Orange Juice Énergie',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('juice5','Berry Juice Fusion',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jumelles','Jumelles',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jus_coca','Jus de coca',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jus_raisin','Jus de raisin',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('jusfruit','Jus de fruits',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ketamine','Ketamine',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ketaminetraitement','Ketamine Traité',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('kevlar','Kevlar',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('kevlar_heavy','Kevlar Lourd',4,0,1,1,'2026-03-18 21:28:26');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('kevlar_light','Kevlar Léger',2,0,1,1,'2026-03-18 21:28:26');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('kevlar_medium','Kevlar Standard',3,0,1,1,'2026-03-18 21:28:26');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('lait','Lait',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('laptop','Laptop',-1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('lettre','Lettre',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('levier','Levier',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('lingotor','Lingot d\'or',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('lockpick','Pied de Biche',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('mdma','MDMA',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('mdmatraitement','MDMA Traite',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('medikit','Medikit',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('menthe','Menthe',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('menu_classic_burgershot','Menu Classic Burgershot',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('metal_brut','Métal Brut',0.1,0,1,0,'2026-03-15 22:09:56');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('metaux','Métaux',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('meth_barrel','Baril de Meth',20,0,1,0,'2026-04-02 17:52:38');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('meth_mixture','Mixture de Meth (Brute)',1.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('meth_pooch','Pochon de Meth',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('meth_tray','Plateau de Meth',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('mobilier','Mobilier',5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('nightvision','Casque de vision nocturne',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('noodle1','Chicken Bite Cup',2,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('noodle2','Ocean Bite Cup',2,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('noodle3','Reeves Spicy Bowl',2,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('opiumrecolte','Opium',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('opiumtraitement','Pochon d\'opium',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('orange','Orange Pop',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('oxygen_mask','Masque à Oxygène',0.6,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pack_of_frite','Packet de Frites',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pain_legume_legume','Burger Végé',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('painburger','Pain Burger',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('papier','Papier',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('parachute','Parachute',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pastis','Pastis 13',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('patefraiche','Pate Fraiche',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('patesaumon_packaged','Pate au saumon',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pelle','Pelle',0.7,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pepiteor','Pépite d\'or',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pepperspray','Gazeuse',1,0,-1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pepsi','Pepsi',0.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pepsi2','Pepsi-Taste',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pepsiingredient','Cola',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('permisconduire','Permis de Conduire',-1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('phone','Téléphone',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('phosphorus-meth','Phosphore rouge',1.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('piluleoubli','GHB',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pizzamargaritta_packaged','Pizza Margaritta',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('planche','Planche',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('plantpot','Pot de plante',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('plastique','Plastique',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pneu','Pneu',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('police_cuff','Menottes LSPD',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('police_key','Clefs de Menottes LSPD',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pomme','Pomme',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pommedeterre','Pomme de terre',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('poster','Poster Personalisée',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pot','Pot',1.2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('poudre_noire','Poudre Noire',0.1,0,1,0,'2026-03-15 22:09:56');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('pseudoephedrine','Pseudoéphédrine',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('radiateur','Radiateur',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('radio','Radio',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('radiobox','Enceinte Portative',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('raisin','Raisin',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('redbull','Redbull',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('repairkit','Repairkit',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ressort','Ressort',0.1,0,1,0,'2026-03-15 22:09:56');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('rhum','Rhum',1.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ring','Ring',-1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('rolex','Montre Rolex',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('ruban_adhesif','Ruban Adhésif',0.1,0,1,0,'2026-03-15 22:09:56');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('sacplein','Sac de Terre',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('sacvide','Sac Vide',0.3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('sake','Saké Natsuki',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('salade','Salade',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('saumon','Saumon',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('scissors','Ciseaux',1,0,1,0,'2026-04-01 17:58:50');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('seauplein','Seau d\'eau',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('sim','Carte Sim',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('sim_card','Sim Card',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('soda','Soda',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('solvant-meth','Solvant',1.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('spaghettibolo_packaged','Spaghetti Bolognaise',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('spunk','Green Fizz',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('steak','Steak',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('sucre','Sucre',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('tabac','Tabac',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('tablet_illegal','Tablette Illégale',0.5,0,1,0,'2026-06-18 23:53:08');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('tequila','Tequila',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('terresec','Sac de Terre Sec',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('the','The',0.01,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('tissu','Tissu',0.1,0,1,0,'2026-03-15 22:09:56');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('tomatedrusillas','Tomate',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('tomatemozza_packaged','Tomate Mozzarella',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('trash','Crasses',0.5,0,1,0,'2026-04-22 12:12:02');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('trash_bread','Pain usagée',0.5,0,1,0,'2026-04-22 12:11:31');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('triplecheese_packaged','Triple Cheese',1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('vanille','Vanille',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('vetement','Vêtement',0,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('vin','Bouteille de vin',0.25,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('vodka','Vodka',0.05,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('water','Bouteille d\'eau',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('water-canister','Bidon d\'eau',5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weapon','PPA',0.2,0,1,1,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed-seed-female','Graine Femelle',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed-seed-male','Graine male',0.1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_brick','Brique de Weed',1,0,1,0,'2026-04-02 17:54:10');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_bud','Tête de weed',0.02,0,1,0,'2026-03-29 12:24:52');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_bud_raw','Tête de weed non traitée',0.025,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_plant','Plant de Weed',3,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_plant_dry','Plant de weed sèche',2,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_pooch','Pochon de weed',0.02,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_recolte1','Plante de weed',1,0,1,0,'2026-05-21 21:38:19');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('weed_recolte1traitement','Pochon de Weed',1,0,1,0,'2026-05-21 21:38:19');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('whisky','Whisky',0.4,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('whiskycoca','Whisky-coca',0.5,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('wisky','Whisky Richard',1,0,1,0,'2026-04-26 13:18:32');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('wood','Bois',0.25,0,1,0,'2025-12-13 00:22:44');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('woodcutted','Bois coupé',0.25,0,1,0,'2025-12-13 00:22:44');
INSERT  IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `unique`, `createAt`) VALUES ('zetony','Jetons',-1,0,1,0,'2025-04-13 18:35:27');
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (24,'bikeshop','Concessionnaire Moto',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (28,'boatshop','Concessionnaire Bateaux',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (30,'carshop','Concessionnaire Voitures',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (47,'journalist','Weazel News',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (63,'planeshop','Concessionnaire Avions',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (66,'realestateagent','Agent immobilier',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (72,'taxi','Taxi',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (76,'unemployed2','Aucune',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (161,'unemployed','Chomeur',0,0);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (163,'police','LSPD',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (164,'burgershot','BurgerShot',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (165,'unicorn','Unicorn',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (166,'wingwangbar','Bar Wing Wang',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (167,'stokemaster','Strokemaster',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (168,'muffler','Mufflers Motors',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (171,'gouvernement','Gouvernement',0,0);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (172,'ambulance','EMS',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (173,'woodcutting','Wood Cutting',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (174,'bennys','Benny\'s',0,1);
INSERT  IGNORE INTO `jobs` (`id`, `name`, `label`, `illegal`, `whitelisted`) VALUES (175,'lsmc','LSMC',0,1);
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (14,'taxi',0,'recrue','Recrue',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (15,'taxi',1,'novice','Novice',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (16,'taxi',2,'experimente','Experimente',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (17,'taxi',3,'uber','Uber',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (18,'taxi',4,'boss','Patron',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (19,'unemployed',0,'unemployed','RSA',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (28,'realestateagent',0,'location','Location',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (29,'realestateagent',1,'vendeur','Vendeur',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (30,'realestateagent',2,'gestion','Gestion',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (31,'realestateagent',3,'boss','Patron',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (32,'unemployed2',0,'unemployed2','Citoyen',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (33,'journalist',0,'stagiaire','Stagiaire',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (34,'journalist',1,'reporter','Reporter',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (35,'journalist',2,'investigator','Investigateur',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (36,'journalist',3,'boss','Directeur',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (37,'carshop',0,'novice','Novice',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (38,'carshop',1,'sergeant','Intermediaire',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (39,'carshop',2,'experienced','Experimente',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (40,'carshop',3,'boss','Patron',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (231,'bikeshop',0,'novice','Novice',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (232,'bikeshop',1,'sergeant','Intermediaire',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (233,'bikeshop',2,'experienced','Experimente',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (234,'bikeshop',3,'boss','Patron',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (646,'police',6,'boss','Chef',10,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (647,'police',0,'recruit','Recrue',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (648,'police',5,'intendent','Capitaine',100,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (649,'police',4,'lieutenant','Lieutenant',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (650,'police',2,'sergeant','Caporal',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (651,'police',1,'officer','Officier',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (652,'police',3,'chef','Sergent',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (668,'burgershot',4,'boss','Directeur',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (669,'burgershot',3,'chef-cuisine','Chef de Cuisine',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (670,'burgershot',2,'cuisine','Cuisinier',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (671,'burgershot',0,'stage','Stagiere',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (672,'burgershot',1,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (685,'stokemaster',2,'boss','PDG',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (686,'stokemaster',1,'responsable','Responsable',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (687,'stokemaster',0,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (688,'wingwangbar',2,'boss','PDG',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (689,'wingwangbar',1,'responsable','Responsable',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (690,'wingwangbar',0,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (691,'unicorn',2,'boss','PDG',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (692,'unicorn',1,'responsable','Responsable',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (693,'unicorn',0,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (698,'muffler',2,'boss','PDG',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (699,'muffler',1,'responsable','Responsable',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (700,'muffler',0,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (710,'gouvernement',0,'employe','Employé',0,0,'','');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (711,'gouvernement',1,'garde','Garde du corp',0,0,'','');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (712,'gouvernement',2,'secretaire','Secrétaire',0,0,'','');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (713,'gouvernement',3,'ministre','Ministre',0,0,'','');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (714,'gouvernement',4,'vicepresident','Vice-Président',0,0,'','');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (715,'gouvernement',5,'boss','Président',14,1010,'','');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (716,'ambulance',3,'boss','Directeur',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (717,'ambulance',2,'chief','Médecin-Chef',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (718,'ambulance',1,'doctor','Médecin',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (719,'ambulance',0,'ambulance','Ambulancier',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (720,'woodcutting',2,'boss','PDG',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (721,'woodcutting',1,'responsable','Responsable',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (722,'woodcutting',0,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (723,'bennys',0,'employer','Employer',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (724,'bennys',2,'boss','PDG',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (727,'bennys',1,'responsable','Responsable',0,0,'[]','[]');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (728,'lsmc',3,'boss','Directeur',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (729,'lsmc',2,'chief','Médecin-Chef',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (730,'lsmc',1,'doctor','Médecin',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (731,'lsmc',0,'ambulance','Ambulancier',0,0,'{}','{}');
INSERT  IGNORE INTO `job_grades` (`id`, `job_name`, `grade`, `name`, `label`, `salary`, `mensuelpay`, `skin_male`, `skin_female`) VALUES (732,'police',7,'commandant','Commandant',1000,40000,'\"{}\"','\"{}\"');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (12,'bikeshop','Concessionnaire Motos',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (16,'carshop','Concessionnaire Voitures',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (18,'realestateagent','Agent Immoblier',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (101,'journaliste','Journaliste',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (135,'police','LSPD',1,'{\"politique\":{\"Politique d’arrestation\":true,\"Politique de gestion des armes\":true,\"Politique de contrôle des excès de force\":true,\"Politique de sécurité publique\":true,\"Politique de conservation de l\'environnement\":false,\"Politique de distribution des armes\":true},\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (136,'burgershot','BurgerShot',1,'{\"politique\":{\"Politique de Licence de Vente d\'Alcool\":false,\"Politique de Licence de Musique Live et Événements\":false,\"Politique de conservation de l\'environnement\":false},\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (143,'gouvernement','Gouvernement',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (144,'ambulance','EMS',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (146,'bennys','Benny\'s',1,'{\"politique\":{\"Politique de vérification\":false,\"Politique de conservation de l\'environnement\":false},\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (147,'taxi','Taxi',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (148,'boatshop','Concessionnaire Bateaux',1,'{\"politique\":[],\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `society` (`id`, `name`, `label`, `legal`, `data`) VALUES (149,'lsmc','LSMC',1,'{\"politique\":{\"Politique de priorité\":false,\"Politique de conservation de l\'environnement\":false},\"weapons\":[],\"items\":[],\"accounts\":{\"cash\":0,\"dirtycash\":0}}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (1,'coca','Coca Cola','water','60',NULL);
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (2,'cocafrais','Coca Frais','thirst','0.26',NULL);
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (3,'vodka','Vodka','drunk','0.14','{\"category\":\"alcohol\",\"calories\":240,\"protein\":0.0,\"vitamins\":-2.5,\"hydration\":-5.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (4,'champagne','Champagne','drunk','0.05',NULL);
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (5,'cola','Coca','thirst','0.28','{\"category\":\"soda\",\"calories\":180,\"protein\":0.0,\"vitamins\":-1.0,\"hydration\":5.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (6,'weed_pooch','Pochon de weed (1g)','drug','25',NULL);
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (7,'burgersale','Burger Saleeeeeee','hunger','40','{\"calories\":1500,\"hydration\":4,\"vitamins\":0,\"category\":\"junk\",\"protein\":1}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (8,'donuts1','Donut Choco Deluxe','hunger','8','{\"category\":\"junk\",\"calories\":310,\"protein\":1.0,\"vitamins\":0.0,\"hydration\":-0.8}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (9,'donuts2','Donut Fraise Sweet','hunger','8','{\"category\":\"junk\",\"calories\":290,\"protein\":0.5,\"vitamins\":0.0,\"hydration\":-0.8}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (10,'donuts3','Donut Pistache Crunch','hunger','8','{\"category\":\"junk\",\"calories\":300,\"protein\":1.5,\"vitamins\":0.5,\"hydration\":-0.8}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (11,'donuts4','Donut Bubble Sky','hunger','8','{\"category\":\"junk\",\"calories\":290,\"protein\":0.5,\"vitamins\":0.0,\"hydration\":-0.8}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (12,'donuts5','Donut Myrtille Royale','hunger','8','{\"category\":\"junk\",\"calories\":290,\"protein\":0.5,\"vitamins\":1.0,\"hydration\":-0.8}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (13,'barreprot1','Barre Chocolat Intense','hunger','12','{\"category\":\"snack\",\"calories\":210,\"protein\":8.0,\"vitamins\":0.5,\"hydration\":-0.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (14,'barreprot2','Barre Jungle Bite','hunger','12','{\"category\":\"snack\",\"calories\":220,\"protein\":9.0,\"vitamins\":1.0,\"hydration\":-0.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (15,'barreprot3','Barre Sismo Choco','hunger','12','{\"category\":\"snack\",\"calories\":230,\"protein\":10.0,\"vitamins\":0.5,\"hydration\":-0.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (16,'noodle1','Chicken Bite Cup','hunger','18','{\"category\":\"snack\",\"calories\":420,\"protein\":10.0,\"vitamins\":1.0,\"hydration\":2.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (17,'noodle2','Ocean Bite Cup','hunger','18','{\"category\":\"snack\",\"calories\":400,\"protein\":11.0,\"vitamins\":1.5,\"hydration\":2.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (18,'noodle3','Reeves Spicy Bowl','hunger','18','{\"category\":\"snack\",\"calories\":440,\"protein\":9.0,\"vitamins\":1.0,\"hydration\":1.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (19,'chips1','Chips BBQ Smoke','hunger','10','{\"category\":\"junk\",\"calories\":320,\"protein\":1.5,\"vitamins\":0.0,\"hydration\":-1.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (20,'chips2','Chips Choco Milk','hunger','10','{\"category\":\"junk\",\"calories\":340,\"protein\":1.0,\"vitamins\":0.0,\"hydration\":-1.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (21,'chips3','Green Onion Chips','hunger','10','{\"category\":\"junk\",\"calories\":310,\"protein\":1.0,\"vitamins\":0.5,\"hydration\":-1.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (22,'chips4','Chips Classic','hunger','10','{\"category\":\"junk\",\"calories\":320,\"protein\":1.0,\"vitamins\":0.0,\"hydration\":-1.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (23,'chips5','Red Spice Chips','hunger','10','{\"category\":\"junk\",\"calories\":320,\"protein\":1.0,\"vitamins\":0.0,\"hydration\":-1.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (24,'chips6','Salsa Party Chips','hunger','10','{\"category\":\"junk\",\"calories\":330,\"protein\":1.5,\"vitamins\":0.5,\"hydration\":-1.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (25,'water','Eau','thirst','20','{\"category\":\"drink\",\"calories\":0,\"protein\":0.0,\"vitamins\":1.0,\"hydration\":12.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (27,'orange','Orange Pop','thirst','15','{\"category\":\"soda\",\"calories\":170,\"protein\":0.0,\"vitamins\":-1.0,\"hydration\":5.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (28,'spunk','Green Fizz','thirst','15','{\"category\":\"soda\",\"calories\":160,\"protein\":0.0,\"vitamins\":-1.0,\"hydration\":5.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (29,'bbt1','Matcha Émeraude','thirst','15','{\"category\":\"soda\",\"calories\":260,\"protein\":1.0,\"vitamins\":2.0,\"hydration\":4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (30,'bbt2','Blue Lagoon','thirst','15','{\"category\":\"soda\",\"calories\":280,\"protein\":0.5,\"vitamins\":-0.5,\"hydration\":4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (31,'bbt3','Brown Sugar Deluxe','thirst','15','{\"category\":\"soda\",\"calories\":320,\"protein\":0.5,\"vitamins\":-1.0,\"hydration\":4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (32,'bbt4','Purple Dream','thirst','15','{\"category\":\"soda\",\"calories\":270,\"protein\":0.5,\"vitamins\":-0.5,\"hydration\":4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (33,'juice1','Apple Juice Éclat','thirst','15','{\"category\":\"drink\",\"calories\":120,\"protein\":0.5,\"vitamins\":7.0,\"hydration\":9.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (34,'juice2','Grape Juice Royale','thirst','15','{\"category\":\"drink\",\"calories\":130,\"protein\":0.5,\"vitamins\":6.5,\"hydration\":9.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (35,'juice3','Lemon Juice Boost','thirst','15','{\"category\":\"drink\",\"calories\":90, \"protein\":0.0,\"vitamins\":10.0,\"hydration\":9.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (36,'juice4','Orange Juice Énergie','thirst','15','{\"category\":\"drink\",\"calories\":110,\"protein\":0.5,\"vitamins\":11.0,\"hydration\":9.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (37,'juice5','Berry Juice Fusion','thirst','15','{\"category\":\"drink\",\"calories\":120,\"protein\":0.5,\"vitamins\":12.0,\"hydration\":9.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (38,'eng1','Fuego Boost','thirst','15','{\"category\":\"soda\",\"calories\":230,\"protein\":0.0,\"vitamins\":-1.5,\"hydration\":4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (39,'eng2','Holla Energy','thirst','15','{\"category\":\"soda\",\"calories\":240,\"protein\":0.0,\"vitamins\":-1.5,\"hydration\":4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (40,'eng3','Junk Xtreme','thirst','15','{\"category\":\"soda\",\"calories\":260,\"protein\":0.0,\"vitamins\":-2.0,\"hydration\":3.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (41,'beer1','Bière Liberty','drunk','10','{\"category\":\"alcohol\",\"calories\":210,\"protein\":1.0,\"vitamins\":-1.5,\"hydration\":-3.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (42,'beer2','Bière Stronzo','drunk','10','{\"category\":\"alcohol\",\"calories\":220,\"protein\":1.0,\"vitamins\":-1.5,\"hydration\":-3.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (43,'bourbon','Bourbon Old Blood','drunk','20','{\"category\":\"alcohol\",\"calories\":230,\"protein\":0.0,\"vitamins\":-2.5,\"hydration\":-5.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (44,'pastis','Pastis 13','drunk','18','{\"category\":\"alcohol\",\"calories\":210,\"protein\":0.0,\"vitamins\":-2.0,\"hydration\":-4.5}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (45,'sake','Saké Natsuki','drunk','15','{\"category\":\"alcohol\",\"calories\":190,\"protein\":0.0,\"vitamins\":-1.5,\"hydration\":-4.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (47,'wisky','Whisky Richard','drunk','20','{\"category\":\"alcohol\",\"calories\":230,\"protein\":0.0,\"vitamins\":-2.5,\"hydration\":-5.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (48,'bandage','Bandage','heal','20',NULL);
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (90,'bleeder-burger','The Bleeder Burger','hunger','25','{\"category\":\"meal\",\"calories\":500,\"vitamins\":5.0,\"protein\":8.0,\"hydration\":2.0}');
INSERT  IGNORE INTO `vusableitem` (`id`, `name`, `label`, `type`, `number`, `metabolism`) VALUES (91,'heart-stopper-burger','Heart Stopper Burger','hunger','25','{\"category\":\"meal\",\"calories\":500,\"vitamins\":5.0,\"protein\":8.0,\"hydration\":2.0}');
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (1,'Usage abusif du klaxon',50,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (2,'Franchir une ligne continue',100,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (3,'Circulation à contresens',150,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (4,'Demi-tour non autorisé',250,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (5,'Circulation hors-route',300,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (6,'Non-respect des distances de sécurité',100,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (7,'Arrêt dangereux / interdit',300,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (8,'Stationnement gênant / interdit',300,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (9,'Non respect  de la priorité à droite',200,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (10,'Non-respect à un véhicule prioritaire',300,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (11,'Non-respect d\'un stop',200,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (12,'Non-respect d\'un feu rouge',400,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (13,'Dépassement dangereux',500,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (14,'Véhicule non en état',600,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (15,'Conduite sans permis',2000,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (16,'Délit de fuite',19680,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (17,'Excès de vitesse < 5 kmh',2450,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (18,'Excès de vitesse 5-15 kmh',4800,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (19,'Excès de vitesse 15-30 kmh',8450,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (20,'Excès de vitesse > 30 kmh',9980,0);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (21,'Entrave de la circulation',2130,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (22,'Dégradation de la voie publique',1300,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (23,'Trouble à l\'ordre publique',1970,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (24,'Entrave opération de police',15630,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (25,'Insulte envers / entre civils',14300,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (26,'Outrage à agent de police',19600,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (27,'Menace verbale ou intimidation evers civils',9630,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (28,'Menace verbale ou intimidation envers policier',8600,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (29,'Manifestation illégale',4960,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (30,'Tentative de corruption',17800,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (31,'Arme blanche sortie en ville',21500,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (32,'Arme léthale sortie en ville',27830,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (33,'Port d\'arme non autorisé (défaut de license)',24600,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (34,'Port d\'arme illégal',28900,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (35,'Pris en flag lockpick',14600,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (36,'Vol de voiture',13300,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (37,'Vente de drogue',45600,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (38,'Fabriquation de drogue',34650,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (39,'Possession de drogue',39650,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (40,'Prise d\'ôtage civil',75000,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (41,'Prise d\'ôtage agent de l\'état',125000,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (42,'Braquage particulier',86000,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (43,'Braquage magasin',52000,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (44,'Braquage de banque',136000,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (45,'Tir sur civil',56300,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (46,'Tir sur agent de l\'état',65300,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (47,'Tentative de meurtre sur civil',65300,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (48,'Tentative de meurtre sur agent de l\'état',72300,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (49,'Meurtre sur civil',82300,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (50,'Meurte sur agent de l\'état',102300,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (51,'Meurtre involontaire',36000,3);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (52,'Escroquerie à l\'entreprise',82360,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (53,'Vol de Vehicule Aeriens',62220,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (54,'Default de permis Aeriens',28920,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (55,'Default de permis de BATEAU',22630,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (56,'Vol de Vehicule Aquatique',42560,1);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (57,'Refus d\'obtempérer',21300,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (58,'Usurpation d\'identité',22300,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (59,'Complice du meurtre ',35600,2);
INSERT  IGNORE INTO `fine_types` (`id`, `label`, `amount`, `category`) VALUES (60,'Tentative de kidnapping',36500,2);
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('adder','Adder',500000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('akuma','Akuma',102000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('alpha','Alpha',142500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('asbo','Asbo',68000,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('asea','Asea',18750,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('autarch','Autarch',900000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('avarus','Avarus',125000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bagger','Bagger',65000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('baller2','Baller',50000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('baller3','Baller Sport',75000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('banshee','Banshee',105000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('banshee2','Banshee 900R',125000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bati','Bati 801',128000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bestiagts','Bestia GTS',187500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bf400','BF400',100000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bfinjection','Bf Injection',15000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bifta','Bifta',15000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bison','Bison',45000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('blade','Blade',22500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('blazer','Blazer',60000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('blazer3','Blazer Hot Road',75000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('blazer4','Blazer Sport',100000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('blista','Blista',10500,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('blista2','Blista Sport',28000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bmx','BMX (velo)',150,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bobcatxl','Bobcat XL',32000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('brawler','Brawler',142500,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('brioso','Brioso R/A',30000,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('btype','Btype',110000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('btype2','Btype Hotroad',155000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('btype3','Btype Luxe',120000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('buccaneer','Buccaneer',27000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('buccaneer2','Buccaneer Rider',33750,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('buffalo','Buffalo',61500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('buffalo2','Buffalo S',90000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('bullet','Bullet',90000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('burrito3','Burrito',19000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('calico','Calico',65000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('camper','Camper',35000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('caracara2','Caracara',1500000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('carbonizzare','Carbonizzare',112500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('carbonrs','Carbon RS',120000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('casco','Casco',30000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cavalcade2','Cavalcade',40000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cheburek','Cheburek',24000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cheetah','Cheetah',22000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cheetah2','Cheetah Retro',440000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('chimera','Chimera',88500,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('chino','Chino',20250,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('chino2','Chino Luxe',27000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cliffhanger','Cliffhanger',90000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('club','Club',48000,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cogcabrio','Cognoscenti Cabrio',55000,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cognoscenti','Cognoscenti',52500,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('comet2','Comet',112500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('comet4','Comet Safari',600000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('comet5','Comet GT',1200000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('comet6','Comet 6',55000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('contender','Contender',135000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('coquette','Coquette',97500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('coquette2','Coquette Classic',40000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('coquette3','Coquette BlackFin',63750,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cruiser','Cruiser (velo)',180,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cyclone','Cyclone',1890000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('cypher','Cypher',90000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('daemon','Daemon',75000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('daemon2','Daemon High',28500,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('defiler','Defiler',75000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('diabolus','Diabolus',140000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('diabolus2','Diabolus Custom',150000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dinghy3','Dinghy',15000000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dominator','Dominator',88000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dominator3','Dominator GTX Vapid',292500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dominator7','Dominator 7',70000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('double','Double T',100500,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('drafter','8F Drafter',1500000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dubsta','Dubsta',45000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dubsta2','Dubsta Luxuary',60000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dubsta3','Bubsta 6x6',266250,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dukes','Dukes',31500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('dune','Dune Buggy',22500,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('elegy','Elegy Retro Custom',675000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('elegy2','Elegy',38500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('ellie','Ellie',64000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('emperor','Emperor',11250,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('enduro','Enduro',50000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('entityxf','Entity XF',210000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('esskey','Esskey',60000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('euros','Euros',80000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('everon','Everon',120000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('exemplar','Exemplar',52500,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('f620','F620',33000,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('faction','Faction',22500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('faction2','Faction Rider',33750,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('faction3','Faction XL',63750,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('faggio','Faggio',17500,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('faggio2','Vespa',15000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('fcr','FCR 1000',165000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('felon','Felon',47250,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('felon2','Felon GT',47250,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('feltzer2','Feltzer',57750,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('feltzer3','Stirling GT',65000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('fixter','Fixter (velo)',50,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('fmj','FMJ',185000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('fq2','Fhantom',12500,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('freecrawler','Freecrawler',120000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('fugitive','Fugitive',30000,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('furoregt','Furore GT',67500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('fusilade','Fusilade',60000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('futo','Futo',80000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('futo2','Futo 2',75000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gargoyle','Gargoyle',150000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gauntlet','Gauntlet',41250,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gauntlet3','Gauntlet Retro',48000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gb200','GB200',247500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gburrito','Gang Burrito',45000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gburrito2','Burrito',29000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('glendale','Glendale',18750,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('glendale2','Glendale Custom',26250,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('granger','Grabger',50000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gresley','Gresley',30000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('growler','Growler',80000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('gt500','GT 500',785000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('guardian','Guardian',187500,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('hakuchou','Hakuchou',180000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('hakuchou2','Hakuchou Sport',200000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('hermes','Hermes',607500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('hexer','Hexer',55000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('hotknife','Hotknife',142500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('huntley','Huntley S',40000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('hustler','Hustler',600000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('infernus','Infernus',180000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('innovation','Innovation',60000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('intruder','Intruder',18750,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('issi2','Issi',11250,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('italigto','Itali GTO',684000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('jackal','Jackal',47250,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('jester','Jester',97500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('jester2','Jester(Racecar)',202500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('jester4','Jester 4',90000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('jetmax','Jetmax',14000000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('journey','Journey',6500,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('jugular','Jugular',1200000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('kamacho','Kamacho',390000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('kanjo','Kanjo',120000,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('khamelion','Khamelion',112500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('komoda','Komoda',1125000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('kuruma','Kuruma',900000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('landstalker','Landstalker',35000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('le7b','RE-7B',325000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('locust','Locust',80000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('lynx','Lynx',60000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('mamba','Mamba',135000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('manana','Manana',12800,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('manana2','Manana Custom',44000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('manchez','Manchez',75000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('marquis','Marquis',11000000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('massacro','Massacro',97500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('massacro2','Massacro(Racecar)',195000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('mesa','Mesa',16000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('mesa3','Mesa Trail',32500,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('minivan','Minivan',8000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('minivan2','Minivan Custom',15000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('monroe','Monroe',55000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('moonbeam','Moonbeam',18000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('moonbeam2','Moonbeam Rider',35000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('nemesis','Nemesis',84000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('neon','Neon',900000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('nightblade','Nightblade',165000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('nightshade','Nightshade',127500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('ninef','9F',97500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('ninef2','9F Cabrio',120000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('novak','Novak',140000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('omnis','Omnis',120000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('oracle2','Oracle XS',29250,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('osiris','Osiris',190000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('outlaw','Outlaw',850000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('panto','Panto',4500,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('paradise','Paradise',10000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('pariah','Pariah',2137500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('patriot','Patriot',35000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('pcj','PCJ-600',90000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('penumbra','Penumbra',45000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('penumbra2','Penumbra FF',157500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('pfister811','Pfister',145000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('phoenix','Phoenix',22500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('picador','Picador',40500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('pigalle','Pigalle',20000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('prairie','Prairie',13500,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('premier','Premier',15000,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('previon','Previon',45000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('primo','Primo',22500,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('primo2','Primo Custom',33750,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('prototipo','X80 Proto',2500000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('radi','Radius',29000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('raiden','raiden',2100000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rapidgt','Rapid GT',82500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rapidgt2','Rapid GT Convertible',112500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rapidgt3','Rapid GT3',88500,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('raptor','Raptor',750000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('reaper','Reaper',150000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rebel2','Rebel',52500,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rebla','Rebla',964000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('regina','Regina',11250,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('remus','Remus',30000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('retinue','Retinue',61500,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('riata','riata',337500,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rocoto','Rocoto',33000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rrocket','Rocket',1250000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rt3000','RT3000',45000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('ruffian','Ruffian',105000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rumpo','Rumpo',15000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('rumpo3','Rumpo Trail',19500,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('ruston','Ruston',80000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sabregt','Sabre Turbo',20000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sabregt2','Sabre GT',41250,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sanchez','Sanchez',50000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sanchez2','Sanchez Sport',60000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sanctus','Sanctus',180000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sandking','Sandking',75000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('savestra','Savestra',990000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sc1','SC 1',800000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('schafter2','Schafter',90000,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('schafter3','Schafter V12',300000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('schlagen','Schlagen',1200000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('scorcher','Scorcher (velo)',100,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('seashark','SeaShark',11000000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('seashark2','Seashark2',12500000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('seminole','Seminole',150000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('seminole2','Seminole Frontiere',200000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sentinel','Sentinel',36000,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sentinel2','Sentinel XS',33750,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sentinel3','Sentinel Classique',48750,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('seven70','Seven 70',60000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sheava','ETR1',220000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('slamvan3','Slam Van',18750,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sovereign','Sovereign',130000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('speeder','Speeder',14000000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('squalo','Squalo',11000000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('stinger','Stinger',80000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('stingergt','Stinger GT',75000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('streiter','Streiter',900000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('stretch','Stretch (entreprise seulement)',101250,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('stryder','Stryder',80000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sugoi','Sugoï',400000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sultan','Sultan',90000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sultan2','Sultan Retro',562500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sultan3','Sultan 3',65000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('sultanrs','Sultan RS',200000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('suntrap','Stuntrap',12500000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('superd','Super Diamond',146250,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('surano','Surano',82500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('surfer','Surfer',12000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('t20','T20',500000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tailgater2','Tailgater 2',85000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tampa','Tampa',18750,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tampa2','Drift Tampa',120000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('thrust','Thrust',130000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tornado2','Tornado',36000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tornado5','Tornado Lowrider',28000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('toro','Toro',12500000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('toros','Toros',200000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tribike3','Tri bike (velo)',150,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('trophytruck','Trophy Truck',100000,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('trophytruck2','Trophy Truck Limited',127500,'offroad');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tropic','Tropic',11500000,'superboat');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tropos','Tropos',262500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tulip','Tulip',48000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('turismor','Turismo R',340000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('tyrus','Tyrus',600000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vacca','Vacca',120000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vader','Vader',66000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vagrant','Vagrant',1500000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vamos','Vamos',64000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vectre','Vectre',85000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('verlierer2','Verlierer',112500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vigero','Vigero',22500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('virgo','Virgo',22500,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('virgo2','Virgo Lowrider',40000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('virgo3','Virgo Luxe',52000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('viseris','Viseris',875000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('visione','Visione',2250000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('voltic','Voltic',900000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('voodoo','Voodoo',15000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vortex','Vortex',115000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('vstr','VSTR',637500,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('warrener','Warrener',7500,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('washington','Washington',9000,'sedans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('weevil','Weevil',52000,'compacts');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('windsor','Windsor',90000,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('windsor2','Windsor Drop',120000,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('wolfsbane','Woflsbane',90000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('xls','XLS',21000,'suvs');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('yosemite','Yosemite',135000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('yosemite2','Yosemite Lowrider',192000,'muscle');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('youga','Youga',10800,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('youga2','Youga Luxuary',6000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('youga3','Yougo Lowrider',80000,'vans');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('z190','Z190',90000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zentorno','Zentorno',700000,'super');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zion','Zion',40500,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zion2','Zion Cabrio',48000,'coupes');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zion3','Zion Classique',200000,'sportsclassics');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zombiea','Zombie',105000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zombieb','Zombie Luxuary',120000,'motorcycles');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('zr350','ZR350',80000,'sports');
INSERT  IGNORE INTO `vehicles` (`model`, `name`, `price`, `category`) VALUES ('ztype','Z-Type',22000,'sportsclassics');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (1,'garage pc publique','{\"x\":216.333649,\"y\":-810.221191,\"z\":30.71908950805664}\r\n','{\"x\":227.3116912841797,\"y\":-803.3009643554688,\"z\":30.58198356628418}','{\"x\":224.50521850585938,\"y\":-757.701171875,\"z\":30.82607269287109}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (56,'Parking Rouge','{\"x\":-359.2782287597656,\"y\":-689.1439819335938,\"z\":32.43617630004883}','{\"x\":-329.7677001953125,\"y\":-700.8095703125,\"z\":32.91249465942383}','{\"x\":-330.3623962402344,\"y\":-694.4468383789063,\"z\":32.95620346069336}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (57,'Casino Helico','{\"x\":965.9915161132813,\"y\":42.02810287475586,\"z\":123.126708984375}','{\"x\":965.8189086914063,\"y\":42.23862838745117,\"z\":123.1266860961914}','{\"x\":965.8189086914063,\"y\":42.23862838745117,\"z\":123.1266860961914}',0,'aircraft');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (61,'Avion Paleto','{\"x\":1758.372314453125,\"y\":3297.53564453125,\"z\":41.14773178100586}','{\"x\":1749.0032958984376,\"y\":3267.734375,\"z\":41.24822235107422}','{\"x\":1764.888427734375,\"y\":3268.42529296875,\"z\":41.40101623535156}',1,'aircraft');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (63,'Vagos','{\"x\":336.7958679199219,\"y\":-2029.237548828125,\"z\":21.64860534667968}','{\"x\":327.5935363769531,\"y\":-2034.8541259765626,\"z\":20.92280960083007}','{\"x\":335.7603759765625,\"y\":-2039.5595703125,\"z\":21.14973068237304}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (65,'Families','{\"x\":-69.47804260253906,\"y\":-1408.720458984375,\"z\":29.38216018676757}','{\"x\":-81.68330383300781,\"y\":-1411.2908935546876,\"z\":29.32081604003906}','{\"x\":-80.06929016113281,\"y\":-1403.42919921875,\"z\":29.32172203063965}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (66,'cayo','{\"x\":4519.830078125,\"y\":-4515.12060546875,\"z\":4.49329042434692}','{\"x\":4513.33251953125,\"y\":-4517.9765625,\"z\":4.15400171279907}','{\"x\":4502.64501953125,\"y\":-4537.15478515625,\"z\":4.1517276763916}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (67,'Ballas','{\"x\":100.2291259765625,\"y\":-1958.8291015625,\"z\":20.79295349121093}','{\"x\":104.98680877685547,\"y\":-1952.76171875,\"z\":20.60123634338379}','{\"x\":115.0957260131836,\"y\":-1946.2481689453126,\"z\":20.59533500671386}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (70,'Cayo Villa','{\"x\":4976.13525390625,\"y\":-5723.7080078125,\"z\":19.88018989562988}','{\"x\":4976.19921875,\"y\":-5730.82763671875,\"z\":19.88018989562988}','{\"x\":4971.75927734375,\"y\":-5739.05419921875,\"z\":19.88022232055664}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (73,'blood','{\"x\":-1560.7384033203126,\"y\":-381.3780517578125,\"z\":41.98134613037109}','{\"x\":-1566.513916015625,\"y\":-389.47698974609377,\"z\":41.98134613037109}','{\"x\":-1564.6627197265626,\"y\":-386.82720947265627,\"z\":41.98134613037109}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (74,'police','{\"x\":58.91922378540039,\"y\":-377.0555114746094,\"z\":39.12662506103515}','{\"x\":53.15455627441406,\"y\":-383.60736083984377,\"z\":39.12659454345703}','{\"x\":54.13269424438476,\"y\":-379.9327392578125,\"z\":39.12664413452148}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (75,'police','{\"x\":82.88471221923828,\"y\":-414.137451171875,\"z\":55.32618713378906}','{\"x\":86.78742980957031,\"y\":-404.3686218261719,\"z\":55.32625579833984}','{\"x\":86.78446197509766,\"y\":-404.3398742675781,\"z\":55.32625579833984}',0,'aircraft');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (81,'BCSO','{\"x\":-460.2940979003906,\"y\":6028.3564453125,\"z\":31.48981094360351}','{\"x\":-469.1943054199219,\"y\":6038.62353515625,\"z\":31.34040641784668}','{\"x\":-472.3817443847656,\"y\":6035.435546875,\"z\":31.34040641784668}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (82,'cayo_villa_heli','{\"x\":4897.9365234375,\"y\":-5739.0673828125,\"z\":26.35091590881347}','{\"x\":4890.31005859375,\"y\":-5736.3984375,\"z\":26.35091590881347}','{\"x\":4890.3017578125,\"y\":-5736.37646484375,\"z\":26.35091590881347}',0,'aircraft');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (84,'police','{\"x\":-1080.26513671875,\"y\":-832.0278930664063,\"z\":4.86836671829223}','{\"x\":-1096.5081787109376,\"y\":-843.7421264648438,\"z\":4.87606191635131}','{\"x\":-1096.07470703125,\"y\":-843.5022583007813,\"z\":4.87586736679077}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (86,'burgershot','{\"x\":-1192.2652587890626,\"y\":-904.6661987304688,\"z\":13.83451271057128}','{\"x\":-1200.06201171875,\"y\":-909.3009643554688,\"z\":13.63232517242431}','{\"x\":-1200.143310546875,\"y\":-909.6470336914063,\"z\":13.63232517242431}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (87,'LSMC - Heliport','{\"x\":317.5049743652344,\"y\":-1460.4462890625,\"z\":46.5089111328125}','{\"x\":313.0954284667969,\"y\":-1465.199462890625,\"z\":46.5089111328125}','{\"x\":313.3135986328125,\"y\":-1465.1966552734376,\"z\":46.5089111328125}',0,'aircraft');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (88,'LSMC - Heliport 2','{\"x\":304.0353698730469,\"y\":-1448.25048828125,\"z\":46.50891494750976}','{\"x\":299.3502502441406,\"y\":-1453.38134765625,\"z\":46.50891494750976}','{\"x\":299.3502502441406,\"y\":-1453.38134765625,\"z\":46.50891494750976}',0,'aircraft');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (89,'LSMC - Garage Employée','{\"x\":389.6579895019531,\"y\":-1438.119873046875,\"z\":29.44492149353027}','{\"x\":405.3103942871094,\"y\":-1431.6124267578126,\"z\":29.4355525970459}','{\"x\":409.1000671386719,\"y\":-1437.01513671875,\"z\":29.38076591491699}',0,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (90,'Strawberry Garage','{\"x\":428.08612060546877,\"y\":-1311.4384765625,\"z\":31.11757278442382}','{\"x\":409.9560852050781,\"y\":-1297.8731689453126,\"z\":33.43343734741211}','{\"x\":396.9617919921875,\"y\":-1294.57373046875,\"z\":33.55367279052734}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (91,' Pillbox Hill Garage','{\"x\":-8.03121376037597,\"y\":-1051.6134033203126,\"z\":38.15200805664062}','{\"x\":-8.81391906738281,\"y\":-1053.898681640625,\"z\":38.15200805664062}','{\"x\":-7.01212787628173,\"y\":-1048.5006103515626,\"z\":38.15200805664062}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (92,'Del Perro Garage','{\"x\":-1207.940185546875,\"y\":-650.0521850585938,\"z\":25.90130424499511}','{\"x\":-1213.644287109375,\"y\":-660.9078979492188,\"z\":25.90127182006836}','{\"x\":-1203.0089111328126,\"y\":-656.73876953125,\"z\":25.90129089355468}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (93,'Richman','{\"x\":-1688.4990234375,\"y\":50.9163703918457,\"z\":64.26898956298828}','{\"x\":-1691.006591796875,\"y\":45.75559616088867,\"z\":64.43163299560547}','{\"x\":-1696.5274658203126,\"y\":42.2398681640625,\"z\":65.02999877929688}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (94,'Vinewood Hills Garage','{\"x\":886.4447631835938,\"y\":-0.91422235965728,\"z\":78.76496124267578}','{\"x\":882.04638671875,\"y\":-5.30142450332641,\"z\":78.76412200927735}','{\"x\":898.3422241210938,\"y\":-7.02514743804931,\"z\":78.76408386230469}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (95,'El Burro Heights Garage','{\"x\":1171.7486572265626,\"y\":-1522.970703125,\"z\":34.84340286254883}','{\"x\":1181.385009765625,\"y\":-1505.8631591796876,\"z\":34.69232177734375}','{\"x\":1178.42236328125,\"y\":-1520.885498046875,\"z\":34.57295608520508}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (96,'Sandy Shores Garage','{\"x\":1409.017822265625,\"y\":3619.509765625,\"z\":34.89438247680664}','{\"x\":1418.7144775390626,\"y\":3614.988525390625,\"z\":34.93338775634765}','{\"x\":1420.287109375,\"y\":3623.924072265625,\"z\":34.85243988037109}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (97,'Mont Chiliad Garage','{\"x\":80.83663940429688,\"y\":6396.07373046875,\"z\":31.22576332092285}','{\"x\":84.57347106933594,\"y\":6373.59521484375,\"z\":31.22574234008789}','{\"x\":61.83080291748047,\"y\":6403.43994140625,\"z\":31.22472763061523}',1,'car');
INSERT  IGNORE INTO `garage` (`id`, `name`, `pos`, `SpawnPoint`, `DeletePoint`, `blip`, `type`) VALUES (98,'Lspd','{\"x\":453.9274597167969,\"y\":-981.7501831054688,\"z\":21.94403266906738}','{\"x\":455.3214416503906,\"y\":-968.0534057617188,\"z\":21.4498062133789}','{\"x\":455.24908447265627,\"y\":-961.3914794921875,\"z\":21.449800491333}',0,'car');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (1,'{\"x\":223.64340209960938,\"y\":361.93609619140627,\"z\":106.01580047607422}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (4,'{\"x\":744.7858276367188,\"y\":-1226.4090576171876,\"z\":24.76889991760254}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (5,'{\"x\":48.1136589050293,\"y\":-1617.7509765625,\"z\":29.35910987854004}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (6,'{\"x\":-337.1455993652344,\"y\":-1485.842041015625,\"z\":30.58897018432617}','J\'ai un paquet de fric pour toi, Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (7,'{\"x\":866.59130859375,\"y\":-1061.0830078125,\"z\":28.92093086242675}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (8,'{\"x\":1139.843994140625,\"y\":-793.9586791992188,\"z\":57.59371185302734}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (9,'{\"x\":1116.4549560546876,\"y\":-975.5618286132813,\"z\":46.4276008605957}','J\'ai un paquet de fric pour toi, Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (10,'{\"x\":1255.7490234375,\"y\":-728.9434814453125,\"z\":63.08428955078125}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (11,'{\"x\":1347.6109619140626,\"y\":-579.915283203125,\"z\":74.27182006835938}','Tu est où ? J\'ai besoin de ta dobe, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (12,'{\"x\":955.7034912109375,\"y\":-1060.512939453125,\"z\":36.9140510559082}','Tu as encore du produit magique ? Rejoins moi, je sais que je peux compter sur toi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (14,'{\"x\":-337.54510498046877,\"y\":-937.4935913085938,\"z\":31.08061027526855}','Tu as encore du produit magique ? Rejoins moi, je sais que je peux compter sur toi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (15,'{\"x\":-321.01458740234377,\"y\":-708.7540283203125,\"z\":32.90948867797851}','J\'ai besoin de ta dobe, rejoins moi à la position !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (16,'{\"x\":250.98289489746095,\"y\":-84.9937515258789,\"z\":69.94864654541016}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (17,'{\"x\":-529.8306274414063,\"y\":-28.73513031005859,\"z\":44.48300170898437}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (18,'{\"x\":-1447.862060546875,\"y\":-366.66900634765627,\"z\":43.54209899902344}','J\'ai un paquet de fric pour toi, Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (19,'{\"x\":-1665.5570068359376,\"y\":72.42794036865235,\"z\":63.42919158935547}','Tu est où ? J\'ai besoin de ta dobe, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (20,'{\"x\":-1089.6529541015626,\"y\":-303.50421142578127,\"z\":37.64749908447265}','Tu as encore un peu de produit pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (21,'{\"x\":67.83145904541016,\"y\":-582.4771728515625,\"z\":31.6286506652832}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (22,'{\"x\":508.6759948730469,\"y\":-609.5554809570313,\"z\":24.75115013122558}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (23,'{\"x\":460.6315002441406,\"y\":-761.1773071289063,\"z\":27.35788917541504}','Tu as encore un peu de produit pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (24,'{\"x\":469.0552062988281,\"y\":-585.181396484375,\"z\":28.49962997436523}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (25,'{\"x\":188.4803924560547,\"y\":-446.4894104003906,\"z\":41.65034103393555}','Tu as encore du produit magique ? Rejoins moi, je sais que je peux compter sur toi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (26,'{\"x\":-113.11299896240235,\"y\":-603.218994140625,\"z\":36.28079986572265}','J\'ai besoin de ta dobe, rejoins moi à la position !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (27,'{\"x\":171.55740356445313,\"y\":-1235.2259521484376,\"z\":29.31716918945312}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (28,'{\"x\":168.8957061767578,\"y\":-1074.22900390625,\"z\":29.19271087646484}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (29,'{\"x\":-1026.3599853515626,\"y\":-490.5504150390625,\"z\":36.95706939697265}','J\'ai un paquet de fric pour toi, Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (30,'{\"x\":-1187.1409912109376,\"y\":-561.4119262695313,\"z\":27.69302940368652}','Tu as encore un peu de produit pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (31,'{\"x\":-1625.845947265625,\"y\":-1013.4970092773438,\"z\":13.14282989501953}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (32,'{\"x\":-1478.70703125,\"y\":-1007.2210083007813,\"z\":6.27883720397949}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (33,'{\"x\":-1366.8370361328126,\"y\":-1118.6409912109376,\"z\":4.4401888847351}','J\'ai un paquet de fric pour toi, Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (34,'{\"x\":-1307.5059814453126,\"y\":-1310.718017578125,\"z\":4.88076877593994}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (35,'{\"x\":-1249.5250244140626,\"y\":-1432.083984375,\"z\":4.32881879806518}','J\'ai besoin de ta dobe, rejoins moi à la position !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (36,'{\"x\":-1105.416015625,\"y\":-1289.6519775390626,\"z\":5.40987110137939}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (37,'{\"x\":-862.0740966796875,\"y\":-1225.4300537109376,\"z\":6.1647138595581}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (38,'{\"x\":-770.1005859375,\"y\":-1068.8199462890626,\"z\":11.83907032012939}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (39,'{\"x\":-798.7150268554688,\"y\":372.9659118652344,\"z\":87.87606048583985}','J\'ai un paquet de fric pour toi, Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (40,'{\"x\":-612.0228881835938,\"y\":333.997802734375,\"z\":85.1166763305664}','Tu as encore un peu de produit pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (41,'{\"x\":-7.89298391342163,\"y\":-575.7495727539063,\"z\":37.74507904052734}','Tu est où ? J\'ai besoin de ta dobe, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (42,'{\"x\":295.7923889160156,\"y\":-569.9384765625,\"z\":43.26082992553711}','Tu as encore du produit magique ? Rejoins moi, je sais que je peux compter sur toi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (43,'{\"x\":382.614501953125,\"y\":-344.03131103515627,\"z\":46.81528091430664}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (44,'{\"x\":274.8113098144531,\"y\":-326.7182922363281,\"z\":44.91986083984375}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (46,'{\"x\":-29.66706085205078,\"y\":-92.48367309570313,\"z\":57.25431060791015}','J\'ai envie de m\'évader, rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (47,'{\"x\":-359.9700012207031,\"y\":79.45751190185547,\"z\":63.18901824951172}','Tu as encore un peu de produit pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (48,'{\"x\":-275.6081848144531,\"y\":201.5198974609375,\"z\":85.69867706298828}','Mon dealos préféré, tu aurais pas un peu de dobe pour moi ? Rejoins moi !');
INSERT  IGNORE INTO `drugs_sell` (`id`, `position`, `message`) VALUES (49,'{\"x\":-448.37420654296877,\"y\":177.04269409179688,\"z\":75.20374298095703}','Salut, je viens d\'avoir ton contact, rejoins moi !');
INSERT  IGNORE INTO `vsafezone` (`id`, `name`, `pos`, `points`) VALUES (1,'centralpark','{\"x\":223.05967712402345,\"y\":-808.9253540039063,\"z\":30.62263870239257}','[{\"x\":190.65597534179688,\"y\":-699.6787719726563},{\"x\":301.6822814941406,\"y\":-747.9944458007813},{\"x\":270.87542724609377,\"y\":-835.6273193359375},{\"x\":330.4577941894531,\"y\":-828.826171875},{\"x\":282.6182556152344,\"y\":-937.8915405273438},{\"x\":248.7435760498047,\"y\":-1026.21240234375},{\"x\":179.23532104492188,\"y\":-1005.5494995117188},{\"x\":135.75341796875,\"y\":-987.0179443359375},{\"x\":91.11309051513672,\"y\":-974.3184204101563}]');
INSERT  IGNORE INTO `vsafezone` (`id`, `name`, `pos`, `points`) VALUES (2,'Parking Rouge','{\"x\":-353.35595703125,\"y\":-821.8330078125,\"z\":31.49366950988769}','[{\"x\":-360.7058410644531,\"y\":-825.2479248046875},{\"x\":-334.5447692871094,\"y\":-824.9188842773438},{\"x\":-334.4112243652344,\"y\":-786.5838012695313},{\"x\":-319.6253356933594,\"y\":-773.88671875},{\"x\":-289.47039794921877,\"y\":-784.5670776367188},{\"x\":-285.9737243652344,\"y\":-779.1682739257813},{\"x\":-278.39068603515627,\"y\":-782.4354248046875},{\"x\":-274.20477294921877,\"y\":-777.580078125},{\"x\":-266.717041015625,\"y\":-752.6675415039063},{\"x\":-311.1621398925781,\"y\":-736.2266845703125},{\"x\":-305.5755310058594,\"y\":-719.9564208984375},{\"x\":-339.4119873046875,\"y\":-707.6029052734375},{\"x\":-355.7781982421875,\"y\":-707.8689575195313}]');
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (1,'police','10-1','Mauvaise réception radio',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (2,'police','10-2','Signal clair, bonne réception',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (3,'police','10-4','Bien reçu / OK',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (4,'police','10-9','Répéter le dernier message',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (5,'police','10-14','Escorte ou convoi',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (6,'police','10-15','Suspect détenu / transport du prisonnier',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (7,'police','10-3','Fin de transmission / silence radio',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (8,'police','10-6','Occupé / attendre avant de poursuivre sauf urgence',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (9,'police','10-12','Présence de visiteurs, peuvent entendre la radio',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (10,'police','10-5','Négatif',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (11,'police','10-8','En service / disponible pour appel',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (12,'police','10-13','Météo ou conditions routières',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (13,'police','10-10','Fin de service',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (14,'police','10-7','Hors service temporaire / indisponible pour appel',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (15,'police','10-17','Ajout de carburant',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (16,'police','10-19','En route vers… (préciser la localisation)',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (17,'police','10-20','Votre localisation',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (18,'police','10-22','Annuler ou ignorer la transmission radio / appel',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (19,'police','10-23','Standby / attente',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (20,'police','10-28','Vérification immatriculation',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (21,'police','10-29','Vérification mandats / dossier criminel',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (22,'police','10-31','Tirs d\'armes à feu',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (23,'police','10-35','Demande de renfort sur position de l\'officier',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (24,'police','10-37','Cambriolage en cours',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (25,'police','10-38','Contrôle routier / Traffic Stop',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (26,'police','10-40','Braquage de supérette',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (27,'police','10-41','Prise de patrouille',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (28,'police','10-50','Accident (préciser si blessure corporelle)',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (29,'police','10-51','Demande dépanneuse / Tow Truck',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (30,'police','10-52','Demande ambulance / Paramedics',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (31,'police','10-56','Refus d\'obtempérer',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (32,'police','10-57','Délit de fuite',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (33,'police','10-58','Braquage d\'ATM',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (34,'police','10-59','Vol de véhicule',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (35,'police','10-60','Vente de drogue',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (36,'police','10-91','Braquage de banque',1);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (37,'police','10-97','Arrivé sur scène',0);
INSERT  IGNORE INTO `police_radio_codes` (`id`, `job_name`, `code`, `label`, `priority`) VALUES (38,'police','10-99','Officier en danger',1);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (1,'police','Stupéfiants','Détention de stupéfiants',1500,20);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (2,'police','Stupéfiants','Trafic de stupéfiants',6000,75);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (3,'police','Stupéfiants','Consommation sur voie publique',400,0);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (4,'police','Atteinte aux biens','Vol simple',800,10);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (5,'police','Armes','Port d\'arme à feu illégal',4000,60);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (6,'police','Atteinte aux biens','Vol avec effraction',2200,30);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (7,'police','Atteinte aux biens','Recel d\'objet volé',1200,15);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (8,'police','Atteinte aux biens','Vol à main armée',5000,60);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (9,'police','Armes','Port d\'arme blanche illégal',1000,15);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (10,'police','Atteinte aux biens','Dégradation de bien public',600,5);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (11,'police','Armes','Trafic d\'arme à feu',12000,100);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (12,'police','Armes','Tir en zone urbaine',3500,40);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (13,'police','Routier','Excès de vitesse < 20 km/h',150,0);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (14,'police','Routier','Excès de vitesse 20-50 km/h',450,0);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (15,'police','Routier','Excès de vitesse > 50 km/h',900,5);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (16,'police','Routier','Conduite sans permis',1200,10);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (17,'police','Routier','Délit de fuite',1800,15);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (18,'police','Routier','Refus d\'obtempérer',2500,25);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (19,'police','Routier','Conduite en état d\'ivresse',1500,15);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (20,'police','Outrage et rébellion','Outrage à agent',800,5);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (21,'police','Outrage et rébellion','Rébellion',1500,20);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (22,'police','Outrage et rébellion','Violences sur agent',5000,70);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (23,'police','Outrage et rébellion','Évasion',4000,50);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (24,'police','Atteinte aux personnes','Violences légères',1000,15);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (25,'police','Atteinte aux personnes','Violences aggravées',3500,45);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (26,'police','Atteinte aux personnes','Tentative d\'homicide',8000,90);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (27,'police','Atteinte aux personnes','Homicide volontaire',15000,120);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (28,'police','Atteinte aux personnes','Menace de mort',1500,20);
INSERT  IGNORE INTO `police_penal_code` (`id`, `job_name`, `category`, `label`, `price`, `jail_time`) VALUES (29,'police','Atteinte aux personnes','Prise d\'otage',10000,90);

SET FOREIGN_KEY_CHECKS=1;

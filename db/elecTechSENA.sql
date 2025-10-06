-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 24-09-2025 a las 00:37:20
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `voting_system`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` int(11) NOT NULL,
  `actor_type` enum('user','voter') NOT NULL,
  `actor_id` int(11) NOT NULL,
  `action` varchar(100) NOT NULL,
  `entity` varchar(50) NOT NULL,
  `entity_id` int(11) NOT NULL,
  `ip` varchar(45) NOT NULL,
  `user_agent` varchar(255) NOT NULL,
  `location` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `actor_type`, `actor_id`, `action`, `entity`, `entity_id`, `ip`, `user_agent`, `location`, `created_at`) VALUES
(1, 'user', 0, 'create', 'events', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:12:22'),
(2, 'user', 0, 'create', 'candidates', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:12:46'),
(3, 'user', 0, 'create', 'voters', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:13:03'),
(4, 'user', 0, 'create', 'sites', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:13:12'),
(5, 'user', 0, 'create', 'events', 2, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:13:15'),
(6, 'user', 0, 'update', 'events', 2, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:14:01'),
(7, 'user', 0, 'update', 'events', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:14:28'),
(8, 'user', 0, 'update', 'events', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:14:29'),
(9, 'user', 0, 'create', 'voters', 2, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:16:11'),
(10, 'user', 0, 'create', 'candidates', 2, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:16:47'),
(11, 'user', 0, 'create', 'candidates', 3, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:16:53'),
(12, 'user', 0, 'update', 'events', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:16:59'),
(13, 'voter', 2, 'vote', 'votes', 1, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:17:12'),
(14, 'user', 0, 'create', 'voters', 3, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:18:06'),
(15, 'voter', 3, 'vote', 'votes', 3, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:18:15'),
(16, 'user', 0, 'update', 'events', 2, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:19:14'),
(17, 'user', 0, 'update', 'events', 2, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:22:39'),
(18, 'user', 0, 'create', 'voters', 4, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:25:08'),
(19, 'voter', 4, 'vote', 'votes', 4, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:25:19'),
(20, 'user', 0, 'update', 'events', 2, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:26:33'),
(21, 'user', 0, 'create', 'events', 3, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:35:05'),
(22, 'user', 0, 'update', 'events', 2, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:35:11'),
(23, 'user', 0, 'update', 'events', 2, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:35:16'),
(24, 'user', 0, 'create', 'candidates', 4, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:35:27'),
(25, 'user', 0, 'create', 'candidates', 5, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:35:38'),
(26, 'user', 0, 'create', 'voters', 5, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:37:24'),
(27, 'user', 0, 'create', 'voters', 6, '10.2.22.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:37:50'),
(28, 'user', 0, 'create', 'voters', 7, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:42:39'),
(29, 'voter', 7, 'vote', 'votes', 5, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:43:17'),
(30, 'user', 0, 'update', 'voters', 5, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:43:49'),
(31, 'user', 0, 'create', 'voters', 8, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:44:25'),
(32, 'voter', 8, 'vote', 'votes', 6, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:44:37'),
(33, 'user', 0, 'create', 'voters', 9, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 20:45:16'),
(34, 'user', 0, 'update', 'voters', 6, '10.156.5.197', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:53:55'),
(35, 'user', 0, 'delete', 'events', 3, '10.156.5.197', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 OPR/120.0.0.0', 'Local Network', '2025-09-11 20:54:02'),
(36, 'voter', 5, 'vote', 'votes', 7, '10.156.5.33', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:143.0) Gecko/20100101 Firefox/143.0', 'Local Network', '2025-09-11 20:54:58'),
(37, 'voter', 6, 'vote', 'votes', 8, '10.156.5.32', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36 Edg/140.0.0.0', 'Local Network', '2025-09-11 20:57:27'),
(38, 'user', 0, 'update', 'candidates', 3, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 21:15:51'),
(39, 'user', 0, 'update', 'candidates', 3, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 21:15:55'),
(40, 'user', 0, 'create', 'events', 4, '10.2.17.241', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-11 21:18:06'),
(41, 'user', 0, 'create', 'events', 5, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 18:48:06'),
(42, 'user', 0, 'create', 'candidates', 6, '10.2.24.198', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36 OPR/121.0.0.0', 'Local Network', '2025-09-16 18:48:38'),
(43, 'user', 0, 'create', 'voters', 10, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 18:49:46'),
(44, 'user', 0, 'update', 'voters', 10, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 18:49:58'),
(45, 'voter', 10, 'vote', 'votes', 9, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 18:50:16'),
(46, 'user', 0, 'create', 'voters', 11, '10.156.5.77', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 18:57:42'),
(47, 'voter', 11, 'vote', 'votes', 10, '10.156.5.77', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 18:57:56'),
(48, 'user', 0, 'create', 'events', 6, '10.156.5.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:09:05'),
(49, 'user', 0, 'create', 'voters', 12, '10.156.5.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:10:08'),
(50, 'user', 0, 'create', 'candidates', 7, '10.156.5.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:10:29'),
(51, 'voter', 12, 'vote', 'votes', 11, '10.156.5.77', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:10:36'),
(52, 'user', 0, 'create', 'voters', 13, '10.156.5.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:11:06'),
(53, 'user', 0, 'create', 'candidates', 8, '10.156.5.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:11:16'),
(54, 'voter', 13, 'vote', 'votes', 12, '10.156.5.77', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-16 22:11:35'),
(55, 'user', 0, 'create', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:05:29'),
(56, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:42:26'),
(57, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:42:26'),
(58, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:42:27'),
(59, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:42:27'),
(60, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:42:27'),
(61, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:42:27'),
(62, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:11'),
(63, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:12'),
(64, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:12'),
(65, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:12'),
(66, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:12'),
(67, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:13'),
(68, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:13'),
(69, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:13'),
(70, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:13'),
(71, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:14'),
(72, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:14'),
(73, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:14'),
(74, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:14'),
(75, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:14'),
(76, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:15'),
(77, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:15'),
(78, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:15'),
(79, 'user', 0, 'update', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:16'),
(80, 'user', 0, 'delete', 'events', 7, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 21:43:19'),
(81, 'user', 0, 'update', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:03:20'),
(82, 'user', 0, 'update', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:03:21'),
(83, 'user', 0, 'update', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:12:12'),
(84, 'user', 0, 'update', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:12:13'),
(85, 'user', 0, 'update', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:12:13'),
(86, 'user', 0, 'update', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:12:13'),
(87, 'user', 0, 'delete', 'events', 6, '10.2.30.219', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-18 22:12:17'),
(88, 'user', 0, 'update', 'events', 5, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 18:34:01'),
(89, 'user', 0, 'update', 'events', 5, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 18:34:01'),
(90, 'user', 0, 'create', 'events', 8, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:25:17'),
(91, 'user', 0, 'delete', 'candidates', 12, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:25:52'),
(92, 'user', 0, 'delete', 'candidates', 16, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:25:53'),
(93, 'user', 0, 'delete', 'candidates', 11, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:25:55'),
(94, 'user', 0, 'delete', 'candidates', 10, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:25:57'),
(95, 'user', 0, 'delete', 'candidates', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:25:59'),
(96, 'user', 0, 'update', 'events', 8, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:35:24'),
(97, 'user', 0, 'delete', 'candidates', 17, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:41:06'),
(98, 'user', 0, 'create', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:41:31'),
(99, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:41:40'),
(100, 'user', 0, 'create', 'candidates', 19, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 19:42:07'),
(101, 'user', 0, 'update', 'events', 9, '192.168.170.178', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36 Edg/140.0.0.0', 'Local Network', '2025-09-23 20:19:08'),
(102, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 20:28:18'),
(103, 'user', 0, 'update', 'events', 8, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 20:28:18'),
(104, 'user', 0, 'update', 'events', 5, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 20:28:19'),
(105, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 20:29:29'),
(106, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:12:54'),
(107, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:12:56'),
(108, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:13:00'),
(109, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:21:47'),
(110, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:21:50'),
(111, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:21:54'),
(112, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:21:56'),
(113, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:21:56'),
(114, 'user', 0, 'update', 'events', 8, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:24'),
(115, 'user', 0, 'update', 'events', 5, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:25'),
(116, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:26'),
(117, 'user', 0, 'update', 'events', 8, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:27'),
(118, 'user', 0, 'update', 'events', 5, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:28'),
(119, 'user', 0, 'update', 'events', 4, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:29'),
(120, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:35'),
(121, 'user', 0, 'update', 'events', 8, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:35'),
(122, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:38'),
(123, 'user', 0, 'update', 'events', 8, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:23:39'),
(124, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:24:58'),
(125, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:24:59'),
(126, 'user', 0, 'update', 'events', 9, '192.168.170.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:25:01'),
(127, 'user', 0, 'update', 'events', 8, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:45:22'),
(128, 'user', 0, 'update', 'events', 5, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:45:24'),
(129, 'user', 0, 'update', 'events', 4, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:45:25'),
(130, 'user', 0, 'update', 'events', 8, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:45:34'),
(131, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:45:35'),
(132, 'user', 0, 'update', 'events', 5, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:45:36'),
(133, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:48:15'),
(134, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:48:16'),
(135, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:48:17'),
(136, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:48:59'),
(137, 'user', 0, 'update', 'events', 9, '10.2.17.205', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36', 'Local Network', '2025-09-23 21:49:02');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `candidates`
--

CREATE TABLE `candidates` (
  `id` int(11) NOT NULL,
  `event_id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `foto_url` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `candidates`
--

INSERT INTO `candidates` (`id`, `event_id`, `nombre`, `foto_url`) VALUES
(1, 1, 'Candidato 1', NULL),
(2, 2, 'Josecito', NULL),
(3, 2, 'Carlos Loaiza', 'https://share.google/images/BQaQebUzhnu90mLLg'),
(6, 5, 'Ferney', NULL),
(18, 9, 'Voto en Blanco', NULL),
(19, 8, 'Germancito', NULL),
(20, 1, 'Voto en Blanco', NULL),
(21, 2, 'Voto en Blanco', NULL),
(22, 4, 'Voto en Blanco', NULL),
(23, 5, 'Voto en Blanco', NULL),
(24, 8, 'Voto en Blanco', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `events`
--

CREATE TABLE `events` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `fecha_inicio` datetime NOT NULL,
  `fecha_fin` datetime NOT NULL,
  `estado` enum('borrador','activo','cerrado') NOT NULL DEFAULT 'borrador'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `events`
--

INSERT INTO `events` (`id`, `nombre`, `fecha_inicio`, `fecha_fin`, `estado`) VALUES
(1, 'Votacion 1 Editado', '2025-09-11 13:00:00', '2025-09-11 18:00:00', 'activo'),
(2, 'Ejemplo Esss', '2025-09-11 15:13:00', '2025-09-12 15:13:00', 'activo'),
(4, 'Ejemplosss', '2025-09-11 16:18:00', '2025-09-12 16:18:00', 'activo'),
(5, 'danisss', '2025-09-16 13:47:00', '2025-09-17 13:47:00', 'cerrado'),
(8, 'w', '2025-09-23 14:25:00', '2025-09-24 14:25:00', 'cerrado'),
(9, 'Ejemploqqq', '2025-09-23 14:41:00', '2025-09-24 14:41:00', 'activo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `event_voters`
--

CREATE TABLE `event_voters` (
  `id` int(11) NOT NULL,
  `event_id` int(11) NOT NULL,
  `voter_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `event_voters`
--

INSERT INTO `event_voters` (`id`, `event_id`, `voter_id`) VALUES
(1, 1, 1),
(2, 2, 2),
(3, 2, 3),
(4, 2, 4),
(7, 2, 7),
(8, 2, 5),
(9, 2, 8),
(10, 2, 9),
(11, 2, 6),
(13, 5, 10),
(14, 5, 11);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sites`
--

CREATE TABLE `sites` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `ubicacion` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `sites`
--

INSERT INTO `sites` (`id`, `nombre`, `ubicacion`) VALUES
(1, 'Mesa 1', 'SENA');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `hash_password` varchar(255) NOT NULL,
  `rol` enum('admin','staff','editor','viewer') NOT NULL DEFAULT 'viewer',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `users`
--

INSERT INTO `users` (`id`, `nombre`, `email`, `hash_password`, `rol`, `created_at`) VALUES
(1, 'Administrador', 'admin@electech.com', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'admin', '2025-09-09 20:39:59'),
(3, 'Editor Principal', 'editor@electech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'editor', '2025-09-18 18:43:07'),
(4, 'Visualizador Reportes', 'viewer@electech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'viewer', '2025-09-18 18:43:07');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `voters`
--

CREATE TABLE `voters` (
  `id` int(11) NOT NULL,
  `document_number` varchar(50) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `voters`
--

INSERT INTO `voters` (`id`, `document_number`, `nombre`, `activo`, `created_at`) VALUES
(1, '12', 'Votante 1', 1, '2025-09-11 20:13:03'),
(2, '1028820219', 'Daniel Salazar Loaiza', 1, '2025-09-11 20:16:11'),
(3, '1059785233', 'Sebastian Zuluaga', 1, '2025-09-11 20:18:06'),
(4, '1234567890', 'Jose', 1, '2025-09-11 20:25:08'),
(5, '1053000000', 'Jose German', 1, '2025-09-11 20:37:24'),
(6, '75999425', 'Carlos Loaiza', 1, '2025-09-11 20:37:50'),
(7, '1058138926', 'Mateo Garcia', 1, '2025-09-11 20:42:39'),
(8, '1002652513', 'Andres Rivera', 1, '2025-09-11 20:44:25'),
(9, '123456', 'Dani', 1, '2025-09-11 20:45:16'),
(10, '1234', 'daniiii', 1, '2025-09-16 18:49:46'),
(11, '123437654', 'Mariecito', 1, '2025-09-16 18:57:42'),
(12, '111', 'ojo', 1, '2025-09-16 22:10:08'),
(13, '222', 'eee', 1, '2025-09-16 22:11:06');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `votes`
--

CREATE TABLE `votes` (
  `id` int(11) NOT NULL,
  `event_id` int(11) NOT NULL,
  `voter_id` int(11) NOT NULL,
  `candidate_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `ip_address` varchar(45) NOT NULL,
  `location` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `votes`
--

INSERT INTO `votes` (`id`, `event_id`, `voter_id`, `candidate_id`, `created_at`, `ip_address`, `location`) VALUES
(1, 2, 2, 2, '2025-09-11 20:17:12', '10.2.22.22', 'Local Network'),
(3, 2, 3, 3, '2025-09-11 20:18:15', '10.2.22.22', 'Local Network'),
(4, 2, 4, 3, '2025-09-11 20:25:19', '10.2.22.22', 'Local Network'),
(5, 2, 7, 3, '2025-09-11 20:43:17', '10.2.17.241', 'Local Network'),
(6, 2, 8, 2, '2025-09-11 20:44:37', '10.2.17.241', 'Local Network'),
(7, 2, 5, 2, '2025-09-11 20:54:58', '10.156.5.33', 'Local Network'),
(8, 2, 6, 2, '2025-09-11 20:57:27', '10.156.5.32', 'Local Network'),
(9, 5, 10, 6, '2025-09-16 18:50:16', '10.2.30.219', 'Local Network'),
(10, 5, 11, 6, '2025-09-16 18:57:56', '10.156.5.77', 'Local Network');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `candidates`
--
ALTER TABLE `candidates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `event_id` (`event_id`);

--
-- Indices de la tabla `events`
--
ALTER TABLE `events`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `event_voters`
--
ALTER TABLE `event_voters`
  ADD PRIMARY KEY (`id`),
  ADD KEY `event_id` (`event_id`),
  ADD KEY `voter_id` (`voter_id`);

--
-- Indices de la tabla `sites`
--
ALTER TABLE `sites`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indices de la tabla `voters`
--
ALTER TABLE `voters`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `document_number` (`document_number`);

--
-- Indices de la tabla `votes`
--
ALTER TABLE `votes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_vote` (`event_id`,`voter_id`),
  ADD KEY `voter_id` (`voter_id`),
  ADD KEY `candidate_id` (`candidate_id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=138;

--
-- AUTO_INCREMENT de la tabla `candidates`
--
ALTER TABLE `candidates`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT de la tabla `events`
--
ALTER TABLE `events`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `event_voters`
--
ALTER TABLE `event_voters`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT de la tabla `sites`
--
ALTER TABLE `sites`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `voters`
--
ALTER TABLE `voters`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT de la tabla `votes`
--
ALTER TABLE `votes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `candidates`
--
ALTER TABLE `candidates`
  ADD CONSTRAINT `candidates_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `event_voters`
--
ALTER TABLE `event_voters`
  ADD CONSTRAINT `event_voters_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `event_voters_ibfk_2` FOREIGN KEY (`voter_id`) REFERENCES `voters` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `votes`
--
ALTER TABLE `votes`
  ADD CONSTRAINT `votes_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `votes_ibfk_2` FOREIGN KEY (`voter_id`) REFERENCES `voters` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `votes_ibfk_3` FOREIGN KEY (`candidate_id`) REFERENCES `candidates` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

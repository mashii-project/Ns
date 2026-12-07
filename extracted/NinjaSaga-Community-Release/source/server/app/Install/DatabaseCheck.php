<?php

namespace App\Install;

/**
 * The wizard's database page: MySQL is reachable, new enough, both databases exist (made here
 * when the account may) and hold no Genjutsu data yet; Redis answers when it is used.
 * Each check returns null when fine, else the message for the page.
 */
final class DatabaseCheck
{
    public static function mysql(array $v): ?string
    {
        try {
            $pdo = new \PDO(
                'mysql:host=' . $v['host'] . ';port=' . (int) $v['port'] . ';charset=utf8mb4',
                (string) $v['username'],
                (string) ($v['password'] ?? ''),
                [\PDO::ATTR_ERRMODE => \PDO::ERRMODE_EXCEPTION, \PDO::ATTR_TIMEOUT => 5],
            );
        } catch (\PDOException $e) {
            return 'MySQL did not accept the connection: ' . self::short($e);
        }

        $version = (string) $pdo->query('SELECT VERSION()')->fetchColumn();
        if (stripos($version, 'mariadb') !== false) {
            return 'This is MariaDB ' . $version . '; Genjutsu needs MySQL ' . config('install.mysql_min') . ' or newer.';
        }
        $number = preg_replace('/[^0-9.].*$/', '', $version);
        if (version_compare($number, (string) config('install.mysql_min'), '<')) {
            return 'MySQL ' . $version . ' is too old; ' . config('install.mysql_min') . ' or newer is needed.';
        }

        foreach (['site_db' => 'users', 'game_db' => 'characters'] as $field => $table) {
            $name = (string) $v[$field]; // letters, digits and _ only (validated)
            try {
                $pdo->exec('CREATE DATABASE IF NOT EXISTS `' . $name . '` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci');
            } catch (\PDOException $e) {
                $exists = $pdo->query('SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = ' . $pdo->quote($name))->fetchColumn();
                if (!$exists) {
                    return 'Database ' . $name . ' does not exist and this account may not create it: create it first (utf8mb4).';
                }
            }
            $hasTable = $pdo->query('SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = ' . $pdo->quote($name)
                . ' AND TABLE_NAME = ' . $pdo->quote($table))->fetchColumn();
            if ($hasTable) {
                try {
                    $rows = (int) $pdo->query('SELECT COUNT(*) FROM `' . $name . '`.`' . $table . '`')->fetchColumn();
                } catch (\PDOException $e) {
                    return 'Database ' . $name . ' cannot be read with this account: ' . self::short($e);
                }
                if ($rows > 0) {
                    return 'Database ' . $name . ' already holds a Genjutsu installation. Use empty databases.';
                }
            }
            try {
                $pdo->exec('USE `' . $name . '`');
                $pdo->exec('CREATE TABLE IF NOT EXISTS `gj_install_probe` (id INT)');
                $pdo->exec('DROP TABLE `gj_install_probe`');
            } catch (\PDOException $e) {
                return 'This account may not create tables in ' . $name . ': ' . self::short($e);
            }
        }

        return null;
    }

    public static function redis(array $v): ?string
    {
        if (!extension_loaded('redis')) {
            return 'The PHP redis extension is not loaded: install it or leave Redis off.';
        }
        try {
            $r = new \Redis();
            if (!$r->connect((string) $v['redis_host'], (int) $v['redis_port'], 3.0)) {
                return 'Redis did not answer.';
            }
            if (($v['redis_password'] ?? '') !== '' && !$r->auth((string) $v['redis_password'])) {
                return 'Redis refused the password.';
            }
            $r->ping();
        } catch (\Throwable $e) {
            return 'Redis did not answer: ' . $e->getMessage();
        }

        return null;
    }

    private static function short(\Throwable $e): string
    {
        // the message, without the DSN or the user's password
        return mb_substr(preg_replace('/\s+/', ' ', $e->getMessage()), 0, 200);
    }
}

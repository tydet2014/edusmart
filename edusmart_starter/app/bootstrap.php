<?php
declare(strict_types=1);

define('BASE_PATH', dirname(__DIR__));

function env_value(string $key, ?string $default = null): ?string {
    static $env = null;
    if ($env === null) {
        $env = [];
        $file = BASE_PATH . '/.env';
        if (is_file($file)) {
            foreach (file($file, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
                $line = trim($line);
                if ($line === '' || str_starts_with($line, '#') || !str_contains($line, '=')) continue;
                [$name, $value] = explode('=', $line, 2);
                $env[trim($name)] = trim(trim($value), "\"'");
            }
        }
    }
    return $env[$key] ?? getenv($key) ?: $default;
}

date_default_timezone_set(env_value('APP_TIMEZONE', 'Africa/Addis_Ababa'));

if (env_value('APP_ENV', 'production') !== 'production' && env_value('APP_DEBUG', 'false') === 'true') {
    ini_set('display_errors', '1');
    error_reporting(E_ALL);
} else {
    ini_set('display_errors', '0');
    error_reporting(E_ALL);
}

if (session_status() !== PHP_SESSION_ACTIVE) {
    $secure = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
    session_set_cookie_params([
        'httponly' => true,
        'secure' => $secure,
        'samesite' => 'Lax',
        'path' => '/'
    ]);
    session_start();
}

require_once BASE_PATH . '/app/Database.php';
require_once BASE_PATH . '/app/helpers.php';

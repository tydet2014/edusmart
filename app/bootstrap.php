<?php
declare(strict_types=1);

const BASE_PATH = __DIR__ . '/..';
$envFile = BASE_PATH . '/.env';
if (is_file($envFile)) {
    foreach (file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
        $line = trim($line);
        if ($line === '' || str_starts_with($line, '#') || !str_contains($line, '=')) continue;
        [$key, $value] = explode('=', $line, 2);
        $key = trim($key); $value = trim(trim($value), "\"'");
        if (getenv($key) === false) putenv("{$key}={$value}");
    }
}
function env_value(string $key, ?string $default = null): ?string { $v = getenv($key); return $v === false ? $default : $v; }
date_default_timezone_set(env_value('APP_TIMEZONE', 'Africa/Addis_Ababa'));
$isProduction = env_value('APP_ENV', 'production') === 'production';
ini_set('display_errors', $isProduction ? '0' : '1');
error_reporting(E_ALL);
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_name('edusmart_session');
    session_set_cookie_params(['httponly'=>true,'secure'=>!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off','samesite'=>'Lax','path'=>'/']);
    session_start();
}
require_once BASE_PATH . '/app/Database.php';
require_once BASE_PATH . '/app/helpers.php';

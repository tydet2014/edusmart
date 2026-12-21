<?php
declare(strict_types=1);

function e(?string $value): string {
    return htmlspecialchars($value ?? '', ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function current_locale(): string {
    $allowed = ['en', 'am', 'om'];
    $locale = $_SESSION['locale'] ?? env_value('APP_DEFAULT_LOCALE', 'en');
    return in_array($locale, $allowed, true) ? $locale : 'en';
}

function set_locale(string $locale): void {
    if (in_array($locale, ['en', 'am', 'om'], true)) {
        $_SESSION['locale'] = $locale;
    }
}

function csrf_token(): string {
    if (empty($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function verify_csrf(?string $token): bool {
    return is_string($token)
        && isset($_SESSION['csrf_token'])
        && hash_equals($_SESSION['csrf_token'], $token);
}

function redirect(string $path): never {
    header('Location: ' . $path);
    exit;
}

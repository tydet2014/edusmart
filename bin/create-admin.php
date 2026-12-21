<?php
declare(strict_types=1);
if (PHP_SAPI !== 'cli') { http_response_code(404); exit; }
require dirname(__DIR__) . '/app/bootstrap.php';
$email = strtolower(trim(getenv('EDUSMART_ADMIN_EMAIL') ?: ''));
$name = trim(getenv('EDUSMART_ADMIN_NAME') ?: 'EduSmart Administrator');
$password = getenv('EDUSMART_ADMIN_PASSWORD') ?: '';
if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($password) < 14) {
    fwrite(STDERR, "Set EDUSMART_ADMIN_EMAIL and EDUSMART_ADMIN_PASSWORD (at least 14 characters) in your CLI environment.\n");
    exit(1);
}
$pdo = Database::connection();
$stmt = $pdo->prepare('SELECT id FROM users WHERE email=?');
$stmt->execute([$email]);
if ($stmt->fetch()) { fwrite(STDERR, "An account with that email already exists. No changes made.\n"); exit(1); }
$stmt = $pdo->prepare("INSERT INTO users(role_id,full_name,email,password_hash,preferred_locale,status) SELECT id,?,?,?,?, 'active' FROM roles WHERE name='super_admin'");
$stmt->execute([$name, $email, password_hash($password, PASSWORD_DEFAULT), 'en']);
fwrite(STDOUT, "Super administrator created. Remove the password from your shell environment and sign in.\n");

<?php
declare(strict_types=1);
function e(?string $s): string { return htmlspecialchars($s ?? '', ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function db(): PDO { return Database::connection(); }
function locale(): string { $v = $_SESSION['locale'] ?? 'en'; return in_array($v,['en','am','om'],true) ? $v : 'en'; }
function t(string $key): string { static $all=[]; $l=locale(); if (!isset($all[$l])) $all[$l]=require BASE_PATH."/lang/{$l}.php"; return $all[$l][$key] ?? $key; }
function csrf(): string { if (empty($_SESSION['_csrf'])) $_SESSION['_csrf']=bin2hex(random_bytes(32)); return $_SESSION['_csrf']; }
function verify_csrf(): void { if (!hash_equals($_SESSION['_csrf'] ?? '', $_POST['_csrf'] ?? '')) { http_response_code(419); exit('Invalid or expired form token. Please go back and try again.'); } }
function redirect(string $to): never { header('Location: '.$to); exit; }
function flash(string $type,string $message): void { $_SESSION['_flash'][]=[$type,$message]; }
function flashes(): array { $f=$_SESSION['_flash']??[]; unset($_SESSION['_flash']); return $f; }
function user(): ?array { return $_SESSION['user'] ?? null; }
function require_login(): void { if (!user()) { flash('warning','Please sign in to continue.'); redirect('?page=login'); } }
function require_role(array $roles): void { require_login(); if (!in_array(user()['role']??'', $roles,true)) { http_response_code(403); exit('You do not have permission to access this page.'); } }
function setting(string $key,string $default=''): string { static $cache=[]; if (!array_key_exists($key,$cache)) { try {$q=db()->prepare('SELECT setting_value FROM settings WHERE setting_key=?');$q->execute([$key]);$cache[$key]=(string)($q->fetchColumn() ?: $default);} catch(Throwable){$cache[$key]=$default;} } return $cache[$key]; }
function audit(string $action,?string $type=null,?int $id=null): void { try {$q=db()->prepare('INSERT INTO audit_logs(user_id,action,entity_type,entity_id,ip_address,user_agent) VALUES(?,?,?,?,?,?)');$q->execute([user()['id']??null,$action,$type,$id,substr($_SERVER['REMOTE_ADDR']??'',0,45),substr($_SERVER['HTTP_USER_AGENT']??'',0,500)]);} catch(Throwable){} }
function h(string $value): string { return e($value); }

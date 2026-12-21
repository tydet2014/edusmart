<?php
declare(strict_types=1);
final class Database {
    private static ?PDO $db = null;
    public static function connection(): PDO {
        if (self::$db) return self::$db;
        $dsn = sprintf('mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4', env_value('DB_HOST','127.0.0.1'), env_value('DB_PORT','3306'), env_value('DB_DATABASE','edusmart'));
        self::$db = new PDO($dsn, env_value('DB_USERNAME','root'), env_value('DB_PASSWORD',''), [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC, PDO::ATTR_EMULATE_PREPARES=>false]);
        return self::$db;
    }
}

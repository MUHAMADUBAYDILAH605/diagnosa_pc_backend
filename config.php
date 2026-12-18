<?php
// ====== Pengaturan database (Railway / environment variable) ======
$DB_HOST = getenv('MYSQLHOST') ?: getenv('DB_HOST') ?: 'localhost';
$DB_NAME = getenv('MYSQLDATABASE') ?: getenv('DB_NAME') ?: 'diagnosa_pc_fuzzy';
$DB_USER = getenv('MYSQLUSER') ?: getenv('DB_USER') ?: 'root';
$DB_PASS = getenv('MYSQLPASSWORD') ?: getenv('DB_PASS') ?: '';

header('Content-Type: application/json; charset=utf-8');
ini_set('display_errors', '0');

function kirim(bool $ok, string $msg, $data = null, int $code = 200): void {
    http_response_code($code);
    echo json_encode(['success' => $ok, 'message' => $msg, 'data' => $data],
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
function sukses($data = null, string $msg = 'OK'): void { kirim(true, $msg, $data); }
function gagal(string $msg, int $code = 400): void { kirim(false, $msg, null, $code); }

set_exception_handler(function ($e) {
    gagal('Kesalahan server: ' . $e->getMessage(), 500);
});

function db(): PDO {
    global $DB_HOST, $DB_NAME, $DB_USER, $DB_PASS;
    static $pdo = null;
    if (!$pdo) {
        $pdo = new PDO(
            'mysql:host=' . $DB_HOST . ';dbname=' . $DB_NAME . ';charset=utf8mb4',
            $DB_USER,
            $DB_PASS,
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]
        );
    }
    return $pdo;
}
function q(string $sql, array $p = []): PDOStatement {
    $s = db()->prepare($sql);
    $s->execute($p);
    return $s;
}
function body(): array {
    $r = json_decode(file_get_contents('php://input'), true);
    return is_array($r) ? $r : [];
}
function metode(): string { return $_SERVER['REQUEST_METHOD']; }

// ====== Autentikasi: satu akun = satu token aktif ======
function pengguna() {
    static $u = false;
    if ($u !== false) return $u;
    $t = $_SERVER['HTTP_X_AUTH_TOKEN'] ?? '';
    if ($t === '') return $u = null;
    $r = q('SELECT id,nama,email,role FROM users WHERE token=?', [$t])->fetch();
    return $u = ($r ?: null);
}
function wajibLogin(): array {
    $u = pengguna();
    if (!$u) gagal('Sesi habis, silakan login lagi', 401);
    return $u;
}
function wajibAdmin(): array {
    $u = wajibLogin();
    if ($u['role'] !== 'admin') gagal('Hanya pakar yang boleh melakukan ini', 403);
    return $u;
}

// ====== Helper umum ======
function pecahLangkah($t): array {
    $baris = preg_split('/\R/u', (string)$t);
    return array_values(array_filter(array_map('trim', $baris), fn($x) => $x !== ''));
}
function kode(string $awalan, int $id): string {
    return $awalan . str_pad((string)$id, 2, '0', STR_PAD_LEFT);
}
function idList($v): array {
    if (!is_array($v)) return [];
    return array_values(array_unique(array_map('intval', $v)));
}
function rapiKerusakan(array $r): array {
    $r['langkah_solusi'] = pecahLangkah($r['langkah_solusi']);
    return $r;
}
function inMarks(array $ids): string {
    return implode(',', array_fill(0, count($ids), '?'));
}
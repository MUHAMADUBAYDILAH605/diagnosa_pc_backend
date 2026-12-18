<?php
// Variabel dan himpunan fuzzy Mamdani. Semua kurva berbentuk trapesium (a,b,c,d);
// segitiga = trapesium dengan b = c.
require 'config.php';

function semuaVariabel(): array {
    $vars = q('SELECT * FROM fuzzy_variabel ORDER BY id')->fetchAll();
    $him = q('SELECT * FROM fuzzy_himpunan ORDER BY variabel_id, urutan')->fetchAll();
    $per = [];
    foreach ($him as $h) $per[$h['variabel_id']][] = $h;
    foreach ($vars as &$v) $v['himpunan'] = $per[$v['id']] ?? [];
    return $vars;
}
function ubahSatu(array $h): void {
    $id = (int)($h['id'] ?? 0);
    $row = q('SELECT h.*,v.batas_min,v.batas_maks FROM fuzzy_himpunan h
              JOIN fuzzy_variabel v ON v.id=h.variabel_id WHERE h.id=?', [$id])->fetch();
    if (!$row) gagal('Himpunan tidak ditemukan', 404);

    $a = (float)($h['a'] ?? 0); $b = (float)($h['b'] ?? 0);
    $c = (float)($h['c'] ?? 0); $d = (float)($h['d'] ?? 0);
    if (!($a <= $b && $b <= $c && $c <= $d)) gagal("Parameter {$row['nama']} harus berurutan a ≤ b ≤ c ≤ d");
    if ($a < $row['batas_min'] || $d > $row['batas_maks']) {
        gagal("Parameter {$row['nama']} harus di dalam semesta {$row['batas_min']}–{$row['batas_maks']}");
    }
    q('UPDATE fuzzy_himpunan SET a=?,b=?,c=?,d=? WHERE id=?', [$a, $b, $c, $d, $id]);
}

switch (metode()) {
    case 'GET':
        wajibLogin();
        sukses(semuaVariabel());

    case 'PUT': // satu himpunan {id,a,b,c,d} atau banyak {himpunan:[...]}
        wajibAdmin();
        $b = body();
        $daftar = isset($b['himpunan']) && is_array($b['himpunan']) ? $b['himpunan'] : [$b];
        db()->beginTransaction();
        foreach ($daftar as $h) ubahSatu($h);
        db()->commit();
        sukses(semuaVariabel(), 'Himpunan diubah');

    default:
        gagal('Metode tidak didukung', 405);
}

<?php
require 'config.php';

const DAMPAK = ['ringan', 'sedang', 'berat'];

function ambilKerusakan(int $id): array {
    $r = q('SELECT * FROM kerusakan WHERE id=?', [$id])->fetch();
    if (!$r) gagal('Kerusakan tidak ditemukan', 404);
    return rapiKerusakan($r);
}
function cek(array $b): array {
    $nama = trim($b['nama_kerusakan'] ?? '');
    $jelas = trim($b['penjelasan'] ?? '');
    $kat = (int)($b['kategori_id'] ?? 0);
    $dampak = strtolower(trim($b['dampak'] ?? 'sedang'));

    $langkah = $b['langkah_solusi'] ?? [];
    if (is_array($langkah)) $langkah = implode("\n", array_map('trim', $langkah));
    $langkah = implode("\n", pecahLangkah($langkah));

    if ($nama === '') gagal('Nama kerusakan wajib diisi');
    if ($langkah === '') gagal('Langkah solusi wajib diisi');
    if (!in_array($dampak, DAMPAK, true)) gagal('Dampak harus ringan, sedang, atau berat');
    if (!q('SELECT id FROM kategori WHERE id=?', [$kat])->fetch()) gagal('Kategori tidak valid');
    return [$nama, $jelas, $langkah, $kat, $dampak];
}

switch (metode()) {
    case 'GET':
        wajibLogin();
        $kat = (int)($_GET['kategori_id'] ?? 0);
        $r = $kat
            ? q('SELECT * FROM kerusakan WHERE kategori_id=? ORDER BY id', [$kat])->fetchAll()
            : q('SELECT * FROM kerusakan ORDER BY kategori_id, id')->fetchAll();
        sukses(array_map('rapiKerusakan', $r));

    case 'POST':
        wajibAdmin();
        [$nama, $jelas, $langkah, $kat, $dampak] = cek(body());
        q('INSERT INTO kerusakan (kode,nama_kerusakan,penjelasan,langkah_solusi,kategori_id,dampak)
           VALUES ("",?,?,?,?,?)', [$nama, $jelas, $langkah, $kat, $dampak]);
        $id = (int)db()->lastInsertId();
        q('UPDATE kerusakan SET kode=? WHERE id=?', [kode('K', $id), $id]);
        sukses(ambilKerusakan($id), 'Kerusakan ditambahkan');

    case 'PUT':
        wajibAdmin();
        $b = body();
        $id = (int)($b['id'] ?? 0);
        ambilKerusakan($id);
        [$nama, $jelas, $langkah, $kat, $dampak] = cek($b);
        q('UPDATE kerusakan SET nama_kerusakan=?, penjelasan=?, langkah_solusi=?, kategori_id=?, dampak=?
           WHERE id=?', [$nama, $jelas, $langkah, $kat, $dampak, $id]);
        sukses(ambilKerusakan($id), 'Kerusakan diubah');

    case 'DELETE':
        wajibAdmin();
        $id = (int)($_GET['id'] ?? 0);
        ambilKerusakan($id);
        q('DELETE FROM kerusakan WHERE id=?', [$id]);
        sukses(null, 'Kerusakan dihapus');

    default:
        gagal('Metode tidak didukung', 405);
}

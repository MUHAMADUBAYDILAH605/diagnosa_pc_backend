<?php
require 'config.php';

function ambilGejala(int $id): array {
    $r = q('SELECT * FROM gejala WHERE id=?', [$id])->fetch();
    if (!$r) gagal('Gejala tidak ditemukan', 404);
    return $r;
}
function cek(array $b): array {
    $nama = trim($b['nama_gejala'] ?? '');
    $kat = (int)($b['kategori_id'] ?? 0);
    if ($nama === '') gagal('Nama gejala wajib diisi');
    if (!q('SELECT id FROM kategori WHERE id=?', [$kat])->fetch()) gagal('Kategori tidak valid');
    return [$nama, $kat];
}

switch (metode()) {
    case 'GET':
        wajibLogin();
        $kat = (int)($_GET['kategori_id'] ?? 0);
        $r = $kat
            ? q('SELECT * FROM gejala WHERE kategori_id=? ORDER BY id', [$kat])->fetchAll()
            : q('SELECT * FROM gejala ORDER BY kategori_id, id')->fetchAll();
        sukses($r);

    case 'POST':
        wajibAdmin();
        [$nama, $kat] = cek(body());
        q('INSERT INTO gejala (kode,nama_gejala,kategori_id) VALUES ("",?,?)', [$nama, $kat]);
        $id = (int)db()->lastInsertId();
        q('UPDATE gejala SET kode=? WHERE id=?', [kode('G', $id), $id]);
        sukses(ambilGejala($id), 'Gejala ditambahkan');

    case 'PUT':
        wajibAdmin();
        $b = body();
        $id = (int)($b['id'] ?? 0);
        ambilGejala($id);
        [$nama, $kat] = cek($b);
        q('UPDATE gejala SET nama_gejala=?, kategori_id=? WHERE id=?', [$nama, $kat, $id]);
        sukses(ambilGejala($id), 'Gejala diubah');

    case 'DELETE':
        wajibAdmin();
        $id = (int)($_GET['id'] ?? 0);
        ambilGejala($id);
        q('DELETE FROM gejala WHERE id=?', [$id]); // aturan_gejala ikut terhapus (CASCADE)
        sukses(null, 'Gejala dihapus');

    default:
        gagal('Metode tidak didukung', 405);
}

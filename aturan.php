<?php
// Aturan Forward Chaining: IF gejala-1 AND gejala-2 ... THEN kerusakan
require 'config.php';

function semuaAturan(int $kat = 0, int $id = 0): array {
    $sql = 'SELECT a.id,a.kode,a.kerusakan_id,k.nama_kerusakan,k.kategori_id
            FROM aturan a JOIN kerusakan k ON k.id=a.kerusakan_id WHERE 1=1';
    $p = [];
    if ($kat) { $sql .= ' AND k.kategori_id=?'; $p[] = $kat; }
    if ($id)  { $sql .= ' AND a.id=?'; $p[] = $id; }
    $rows = q($sql . ' ORDER BY a.id', $p)->fetchAll();
    if (!$rows) return [];

    $ids = array_column($rows, 'id');
    $g = q('SELECT ag.aturan_id,g.id,g.kode,g.nama_gejala,g.kategori_id
            FROM aturan_gejala ag JOIN gejala g ON g.id=ag.gejala_id
            WHERE ag.aturan_id IN (' . inMarks($ids) . ') ORDER BY g.id', $ids)->fetchAll();
    $per = [];
    foreach ($g as $x) {
        $per[$x['aturan_id']][] = [
            'id' => $x['id'], 'kode' => $x['kode'],
            'nama_gejala' => $x['nama_gejala'], 'kategori_id' => $x['kategori_id'],
        ];
    }
    foreach ($rows as &$r) {
        $r['gejala'] = $per[$r['id']] ?? [];
        $r['gejala_ids'] = array_column($r['gejala'], 'id');
    }
    return $rows;
}
function simpanGejala(int $aturanId, array $gejalaIds): void {
    q('DELETE FROM aturan_gejala WHERE aturan_id=?', [$aturanId]);
    foreach ($gejalaIds as $g) {
        q('INSERT INTO aturan_gejala (aturan_id,gejala_id) VALUES (?,?)', [$aturanId, $g]);
    }
}
function cek(array $b): array {
    $kid = (int)($b['kerusakan_id'] ?? 0);
    $gids = idList($b['gejala_ids'] ?? []);
    if (!q('SELECT id FROM kerusakan WHERE id=?', [$kid])->fetch()) gagal('Kerusakan tidak valid');
    if (!$gids) gagal('Pilih minimal satu gejala');
    $n = q('SELECT COUNT(*) c FROM gejala WHERE id IN (' . inMarks($gids) . ')', $gids)->fetch()['c'];
    if ((int)$n !== count($gids)) gagal('Ada gejala yang tidak valid');
    return [$kid, $gids];
}

switch (metode()) {
    case 'GET':
        wajibLogin();
        sukses(semuaAturan((int)($_GET['kategori_id'] ?? 0)));

    case 'POST':
        wajibAdmin();
        [$kid, $gids] = cek(body());
        db()->beginTransaction();
        q('INSERT INTO aturan (kode,kerusakan_id) VALUES ("",?)', [$kid]);
        $id = (int)db()->lastInsertId();
        q('UPDATE aturan SET kode=? WHERE id=?', [kode('R', $id), $id]);
        simpanGejala($id, $gids);
        db()->commit();
        sukses(semuaAturan(0, $id)[0], 'Aturan ditambahkan');

    case 'PUT':
        wajibAdmin();
        $b = body();
        $id = (int)($b['id'] ?? 0);
        if (!semuaAturan(0, $id)) gagal('Aturan tidak ditemukan', 404);
        [$kid, $gids] = cek($b);
        db()->beginTransaction();
        q('UPDATE aturan SET kerusakan_id=? WHERE id=?', [$kid, $id]);
        simpanGejala($id, $gids);
        db()->commit();
        sukses(semuaAturan(0, $id)[0], 'Aturan diubah');

    case 'DELETE':
        wajibAdmin();
        $id = (int)($_GET['id'] ?? 0);
        if (!semuaAturan(0, $id)) gagal('Aturan tidak ditemukan', 404);
        q('DELETE FROM aturan WHERE id=?', [$id]);
        sukses(null, 'Aturan dihapus');

    default:
        gagal('Metode tidak didukung', 405);
}

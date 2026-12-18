<?php
require 'config.php';
$u = wajibLogin();
$admin = $u['role'] === 'admin';

const LABEL = ['Rendah', 'Sedang', 'Tinggi'];

function susunRiwayat(array $rows): array {
    if (!$rows) return [];
    $ids = array_column($rows, 'id');
    $m = inMarks($ids);

    $gej = [];
    foreach (q("SELECT rg.riwayat_id,g.id,g.kode,g.nama_gejala,g.kategori_id
                FROM riwayat_gejala rg JOIN gejala g ON g.id=rg.gejala_id
                WHERE rg.riwayat_id IN ($m) ORDER BY g.id", $ids)->fetchAll() as $x) {
        $rid = $x['riwayat_id']; unset($x['riwayat_id']);
        $gej[$rid][] = $x;
    }
    $has = [];
    foreach (q("SELECT rh.riwayat_id,rh.kecocokan,rh.skor,rh.label,k.*
                FROM riwayat_hasil rh JOIN kerusakan k ON k.id=rh.kerusakan_id
                WHERE rh.riwayat_id IN ($m) ORDER BY rh.skor DESC, rh.kecocokan DESC", $ids)->fetchAll() as $x) {
        $rid = $x['riwayat_id']; unset($x['riwayat_id']);
        $has[$rid][] = rapiKerusakan($x);
    }
    foreach ($rows as &$r) {
        $r['gejala'] = $gej[$r['id']] ?? [];
        $r['hasil'] = $has[$r['id']] ?? [];
        $r['terdeteksi'] = count($r['hasil']) > 0;
    }
    return $rows;
}

switch (metode()) {
    case 'GET':
        $sql = 'SELECT r.id,r.kategori_id,r.frekuensi,r.tanggal,k.nama_kategori,k.jenis,
                       us.nama AS nama_user
                FROM riwayat r
                JOIN kategori k ON k.id=r.kategori_id
                JOIN users us ON us.id=r.user_id';
        $rows = $admin
            ? q($sql . ' ORDER BY r.id DESC')->fetchAll()
            : q($sql . ' WHERE r.user_id=? ORDER BY r.id DESC', [$u['id']])->fetchAll();
        sukses(susunRiwayat($rows));

    case 'POST':
        $b = body();
        $kat = (int)($b['kategori_id'] ?? 0);
        $gids = idList($b['gejala_ids'] ?? []);
        $freq = trim((string)($b['frekuensi'] ?? ''));
        if (!q('SELECT id FROM kategori WHERE id=?', [$kat])->fetch()) gagal('Kategori tidak valid');
        if (!$gids) gagal('Gejala wajib diisi');
        if ($freq !== '' && !in_array($freq, ['Jarang', 'Sering', 'Selalu'], true)) gagal('Frekuensi tidak valid');

        // hasil: [{kerusakan_id, kecocokan, skor, label}]  (hasil hitung Forward Chaining + Mamdani)
        $hasil = [];
        foreach (($b['hasil'] ?? []) as $h) {
            $kid = (int)($h['kerusakan_id'] ?? 0);
            if (!$kid) continue;
            $label = in_array($h['label'] ?? '', LABEL, true) ? $h['label'] : null;
            $hasil[$kid] = [
                $kid,
                max(0, min(100, (float)($h['kecocokan'] ?? 0))),
                max(0, min(100, (float)($h['skor'] ?? 0))),
                $label,
            ];
        }
        // kompatibel dengan versi lama (hanya kerusakan_ids)
        foreach (idList($b['kerusakan_ids'] ?? []) as $kid) {
            if (!isset($hasil[$kid])) $hasil[$kid] = [$kid, 100, 0, null];
        }

        db()->beginTransaction();
        q('INSERT INTO riwayat (user_id,kategori_id,frekuensi) VALUES (?,?,?)',
            [$u['id'], $kat, $freq === '' ? null : $freq]);
        $id = (int)db()->lastInsertId();
        foreach ($gids as $g) {
            q('INSERT INTO riwayat_gejala (riwayat_id,gejala_id) VALUES (?,?)', [$id, $g]);
        }
        foreach ($hasil as $h) {
            q('INSERT INTO riwayat_hasil (riwayat_id,kerusakan_id,kecocokan,skor,label) VALUES (?,?,?,?,?)',
                [$id, $h[0], $h[1], $h[2], $h[3]]);
        }
        db()->commit();
        sukses(['id' => $id], 'Riwayat disimpan');

    case 'DELETE':
        $id = (int)($_GET['id'] ?? 0);
        $r = q('SELECT user_id FROM riwayat WHERE id=?', [$id])->fetch();
        if (!$r) gagal('Riwayat tidak ditemukan', 404);
        if (!$admin && (int)$r['user_id'] !== (int)$u['id']) gagal('Bukan riwayat milikmu', 403);
        q('DELETE FROM riwayat WHERE id=?', [$id]);
        sukses(null, 'Riwayat dihapus');

    default:
        gagal('Metode tidak didukung', 405);
}

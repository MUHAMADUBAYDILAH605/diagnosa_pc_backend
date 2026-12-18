<?php
// Aturan Mamdani: IF Kecocokan x AND Frekuensi y AND Dampak z THEN Kemungkinan w
require 'config.php';

function semuaAturanFuzzy(int $id = 0): array {
    $sql = 'SELECT fa.id,fa.kode,fa.hasil_himpunan_id,h.nama AS hasil
            FROM fuzzy_aturan fa JOIN fuzzy_himpunan h ON h.id=fa.hasil_himpunan_id';
    $rows = $id ? q($sql . ' WHERE fa.id=?', [$id])->fetchAll()
                : q($sql . ' ORDER BY fa.id')->fetchAll();
    if (!$rows) return [];

    $ids = array_column($rows, 'id');
    $kond = [];
    foreach (q('SELECT k.aturan_id,h.id,h.nama,v.nama AS variabel
                FROM fuzzy_aturan_kondisi k
                JOIN fuzzy_himpunan h ON h.id=k.himpunan_id
                JOIN fuzzy_variabel v ON v.id=h.variabel_id
                WHERE k.aturan_id IN (' . inMarks($ids) . ') ORDER BY v.id', $ids)->fetchAll() as $x) {
        $kond[$x['aturan_id']][] = $x;
    }
    foreach ($rows as &$r) {
        $k = $kond[$r['id']] ?? [];
        $r['kondisi_ids'] = array_map(fn($x) => (int)$x['id'], $k);
        $syarat = implode(' AND ', array_map(fn($x) => $x['variabel'] . ' ' . $x['nama'], $k));
        $r['teks'] = "IF $syarat THEN Kemungkinan {$r['hasil']}";
    }
    return $rows;
}
function cek(array $b): array {
    $kond = idList($b['kondisi_ids'] ?? []);
    $hasil = (int)($b['hasil_himpunan_id'] ?? 0);
    if (!$kond) gagal('Kondisi aturan wajib diisi');

    // satu kondisi per variabel input, hasil harus himpunan variabel output
    $rows = q('SELECT h.id,v.id AS vid,v.jenis FROM fuzzy_himpunan h
               JOIN fuzzy_variabel v ON v.id=h.variabel_id
               WHERE h.id IN (' . inMarks($kond) . ')', $kond)->fetchAll();
    if (count($rows) !== count($kond)) gagal('Ada himpunan yang tidak valid');
    $vars = [];
    foreach ($rows as $r) {
        if ($r['jenis'] !== 'input') gagal('Kondisi hanya boleh memakai variabel input');
        $vars[$r['vid']] = true;
    }
    if (count($vars) !== count($kond)) gagal('Satu variabel hanya boleh muncul sekali per aturan');

    $out = q('SELECT v.jenis FROM fuzzy_himpunan h JOIN fuzzy_variabel v ON v.id=h.variabel_id
              WHERE h.id=?', [$hasil])->fetch();
    if (!$out || $out['jenis'] !== 'output') gagal('Hasil harus berupa himpunan variabel output');
    return [$kond, $hasil];
}
function simpanKondisi(int $id, array $kond): void {
    q('DELETE FROM fuzzy_aturan_kondisi WHERE aturan_id=?', [$id]);
    foreach ($kond as $h) {
        q('INSERT INTO fuzzy_aturan_kondisi (aturan_id,himpunan_id) VALUES (?,?)', [$id, $h]);
    }
}

switch (metode()) {
    case 'GET':
        wajibLogin();
        sukses(semuaAturanFuzzy());

    case 'POST':
        wajibAdmin();
        [$kond, $hasil] = cek(body());
        db()->beginTransaction();
        q('INSERT INTO fuzzy_aturan (kode,hasil_himpunan_id) VALUES ("",?)', [$hasil]);
        $id = (int)db()->lastInsertId();
        q('UPDATE fuzzy_aturan SET kode=? WHERE id=?', ['F' . str_pad((string)$id, 2, '0', STR_PAD_LEFT), $id]);
        simpanKondisi($id, $kond);
        db()->commit();
        sukses(semuaAturanFuzzy($id)[0], 'Aturan fuzzy ditambahkan');

    case 'PUT':
        wajibAdmin();
        $b = body();
        $id = (int)($b['id'] ?? 0);
        if (!semuaAturanFuzzy($id)) gagal('Aturan tidak ditemukan', 404);
        [$kond, $hasil] = cek($b);
        db()->beginTransaction();
        q('UPDATE fuzzy_aturan SET hasil_himpunan_id=? WHERE id=?', [$hasil, $id]);
        simpanKondisi($id, $kond);
        db()->commit();
        sukses(semuaAturanFuzzy($id)[0], 'Aturan fuzzy diubah');

    case 'DELETE':
        wajibAdmin();
        $id = (int)($_GET['id'] ?? 0);
        if (!semuaAturanFuzzy($id)) gagal('Aturan tidak ditemukan', 404);
        q('DELETE FROM fuzzy_aturan WHERE id=?', [$id]);
        sukses(null, 'Aturan fuzzy dihapus');

    default:
        gagal('Metode tidak didukung', 405);
}

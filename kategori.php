<?php
require 'config.php';
wajibLogin();
if (metode() !== 'GET') gagal('Metode tidak didukung', 405);

// jenis = hardware | software, supaya aplikasi bisa memisahkan tampilannya
$jenis = $_GET['jenis'] ?? '';
if (in_array($jenis, ['hardware', 'software'], true)) {
    $r = q('SELECT * FROM kategori WHERE jenis=? ORDER BY id', [$jenis])->fetchAll();
} else {
    $r = q('SELECT * FROM kategori ORDER BY FIELD(jenis,"hardware","software"), id')->fetchAll();
}
sukses($r);

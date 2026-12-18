<?php
require 'config.php';
if (metode() !== 'POST') gagal('Metode tidak didukung', 405);

$b = body();
$nama = trim($b['nama'] ?? '');
$email = strtolower(trim($b['email'] ?? ''));
$pass = (string)($b['password'] ?? '');

if ($nama === '' || $email === '' || $pass === '') gagal('Semua kolom wajib diisi');
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) gagal('Format email tidak valid');
if (strlen($pass) < 6) gagal('Password minimal 6 karakter');
if (q('SELECT id FROM users WHERE email=?', [$email])->fetch()) gagal('Email sudah terdaftar', 409);

q('INSERT INTO users (nama,email,password,role) VALUES (?,?,?,"user")',
    [$nama, $email, password_hash($pass, PASSWORD_BCRYPT)]);
sukses(null, 'Akun berhasil dibuat');

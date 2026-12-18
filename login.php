<?php
require 'config.php';
if (metode() !== 'POST') gagal('Metode tidak didukung', 405);

$b = body();
$email = strtolower(trim($b['email'] ?? ''));
$pass = (string)($b['password'] ?? '');
if ($email === '' || $pass === '') gagal('Email dan password wajib diisi');

$u = q('SELECT * FROM users WHERE email=?', [$email])->fetch();
if (!$u || !password_verify($pass, $u['password'])) gagal('Email atau password salah', 401);

// Token baru menggantikan token lama (login di perangkat lain = sesi lama mati)
$token = bin2hex(random_bytes(32));
q('UPDATE users SET token=? WHERE id=?', [$token, $u['id']]);

sukses([
    'id' => (int)$u['id'],
    'nama' => $u['nama'],
    'email' => $u['email'],
    'role' => $u['role'],
    'is_admin' => $u['role'] === 'admin',
    'token' => $token,
], 'Login berhasil');

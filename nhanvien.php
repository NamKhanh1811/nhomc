<?php
header('Content-Type: text/html; charset=utf-8');
$cfg = require '/etc/nhomc/db.php';
try {
    $pdo = new PDO("mysql:host={$cfg['host']};dbname=congty;charset=utf8mb4",
        $cfg['user'], $cfg['pass'],
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_TIMEOUT => 3]);
} catch (PDOException $e) {
    error_log('Loi ket noi CSDL: ' . $e->getMessage());
    http_response_code(503);
    exit('<h1>CSDL tạm thời không truy cập được</h1>');
}
if ($_SERVER['REQUEST_METHOD'] === 'POST' && !empty($_POST['ho_ten'])) {
    $st = $pdo->prepare('INSERT INTO nhanvien (ho_ten, phong_ban, email, ngay_vao) VALUES (?, ?, ?, CURDATE())');
    $st->execute([$_POST['ho_ten'], $_POST['phong_ban'] ?? '', $_POST['email'] ?? '']);
    header('Location: nhanvien.php');
    exit;
}
$rows = $pdo->query('SELECT * FROM nhanvien ORDER BY id')->fetchAll();
$h = fn($s) => htmlspecialchars((string)($s ?? ''));
?>
<!doctype html>
<html lang="vi"><head><meta charset="utf-8"><title>Quản lý nhân viên</title></head>
<body>
<h1>Danh sách nhân viên</h1>
<p>Máy chủ web: <?= $h(gethostname()) ?> – CSDL: <?= $h($cfg['host']) ?> (MySQL <?= $h($pdo->query('SELECT VERSION()')->fetchColumn()) ?>)</p>
<table border="1" cellpadding="6">
<tr><th>ID</th><th>Họ tên</th><th>Phòng ban</th><th>Email</th><th>Ngày vào</th></tr>
<?php foreach ($rows as $r): ?>
<tr><td><?= $r['id'] ?></td><td><?= $h($r['ho_ten']) ?></td><td><?= $h($r['phong_ban']) ?></td>
<td><?= $h($r['email']) ?></td><td><?= $h($r['ngay_vao']) ?></td></tr>
<?php endforeach; ?>
</table>
<h2>Thêm nhân viên</h2>
<form method="post">
<input name="ho_ten" placeholder="Họ tên" required>
<input name="phong_ban" placeholder="Phòng ban">
<input name="email" type="email" placeholder="Email">
<button>Thêm</button>
</form>
</body></html>

<?php
// api.php: the web service of the app (PHP + MySQL).
// Put this file in:  C:\xampp\htdocs\abq\api.php
// The app calls it like:  http://10.0.2.2/abq/api.php?action=load
// Every action runs ONE SQL statement and sends the answer as JSON.

header('Content-Type: application/json; charset=utf-8');

// connect to the database 'abq' (XAMPP: user root, no password)
$db = new PDO('mysql:host=localhost;dbname=abq;charset=utf8mb4', 'root', '');
$db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

$action = $_GET['action'] ?? '';

if ($action == 'load') {
    // SELECT: all the rows of the 10 tables
    // (the table => the column that decides the order of its rows)
    $tables = [
        'students' => 'id',
        'accounts' => 'email',
        'registrations' => 'id',
        'activities' => 'name',
        'timetable' => 'id',
        'totals' => 'id',
        'grades' => 'id',
        'feedback' => 'id',
        'news' => 'id',
        'events' => 'id',
    ];
    $answer = [];
    foreach ($tables as $table => $order) {
        $answer[$table] = $db->query("SELECT * FROM $table ORDER BY $order")->fetchAll(PDO::FETCH_ASSOC);
    }
    echo json_encode($answer);

} else if ($action == 'insert_account') {
    $sql = $db->prepare('INSERT INTO accounts (email, password, name, role, student_ids) VALUES (?, ?, ?, ?, ?)');
    $sql->execute([$_POST['email'], $_POST['password'], $_POST['name'], $_POST['role'], $_POST['student_ids']]);
    echo json_encode(['ok' => true]);

} else if ($action == 'update_children') {
    $sql = $db->prepare('UPDATE accounts SET student_ids = ? WHERE email = ?');
    $sql->execute([$_POST['student_ids'], $_POST['email']]);
    echo json_encode(['ok' => true]);

} else if ($action == 'insert_registration') {
    $sql = $db->prepare('INSERT INTO registrations (id, student_id, activity, months, price, total) VALUES (?, ?, ?, ?, ?, ?)');
    $sql->execute([$_POST['id'], $_POST['student_id'], $_POST['activity'], $_POST['months'], $_POST['price'], $_POST['total']]);
    echo json_encode(['ok' => true]);

} else if ($action == 'update_registration') {
    $sql = $db->prepare('UPDATE registrations SET student_id = ?, activity = ?, months = ?, price = ?, total = ? WHERE id = ?');
    $sql->execute([$_POST['student_id'], $_POST['activity'], $_POST['months'], $_POST['price'], $_POST['total'], $_POST['id']]);
    echo json_encode(['ok' => true]);

} else if ($action == 'delete_registration') {
    $sql = $db->prepare('DELETE FROM registrations WHERE id = ?');
    $sql->execute([$_POST['id']]);
    echo json_encode(['ok' => true]);

} else {
    echo json_encode(['error' => 'unknown action']);
}

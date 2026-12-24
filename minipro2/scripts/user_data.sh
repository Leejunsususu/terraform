#!/bin/bash
set -e

dnf update -y || yum update -y
dnf install -y httpd php php-mysqli || yum install -y httpd php php-mysqli

cat <<'EOF' > /var/www/html/index.php
<?php
header('Content-Type: text/plain; charset=utf-8');
echo "3-Tier Web Server OK\n";
echo "Hostname: " . gethostname() . "\n";
?>
EOF

cat <<'EOF' > /var/www/html/db_test.php
<?php
header('Content-Type: text/plain; charset=utf-8');

$host = '';
$db   = 'appdb';
$user = 'admin';
$pass = 'TestPass1234';

$conn = @new mysqli($host, $user, $pass, $db, 3306);
if ($conn->connect_error) {
    http_response_code(500);
    echo "DB Connect Failed: " . $conn->connect_error . "\n";
    exit;
}

$row = $conn->query("SELECT VERSION() AS ver, NOW() AS now_time")->fetch_assoc();
echo "DB Connect OK\nHostname: " . gethostname() . "\nMySQL: " . $row['ver'] . "\nTime: " . $row['now_time'] . "\n";
$conn->close();
?>
EOF

systemctl enable --now httpd
#!/usr/bin/env bash
# Dung may web cho de tai 09.
# Cach dung: sudo ./deploy-web.sh <IP_CSDL> <MAT_KHAU_WEBAPP>
#   Tach 2 VM    : sudo ./deploy-web.sh 10.10.10.20 'MatKhau'
#   Tat ca 1 may : sudo ./deploy-web.sh localhost 'MatKhau'
set -euo pipefail
cd "$(dirname "$0")"
if [ "$#" -ne 2 ]; then echo "Can 2 tham so, xem dau file"; exit 1; fi
DB_HOST="$1"; WEB_PASS="$2"
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y nginx php-fpm php-mysql mysql-client

cp nginx-default.conf /etc/nginx/sites-available/default
install -d -m 750 -o root -g www-data /etc/nhomc
printf "<?php return ['host' => '%s', 'user' => 'webapp', 'pass' => '%s'];\n" "$DB_HOST" "$WEB_PASS" > /etc/nhomc/db.php
chown root:www-data /etc/nhomc/db.php
chmod 640 /etc/nhomc/db.php
cp index.html nhanvien.php /var/www/html/
nginx -t
systemctl reload nginx

ufw allow OpenSSH
ufw allow 'Nginx HTTP'
ufw --force enable
echo "Xong: mo http://<IP may nay>/nhanvien.php"

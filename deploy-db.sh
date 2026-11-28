#!/usr/bin/env bash
# Dung may CSDL cho de tai 09.
# Cach dung: sudo ./deploy-db.sh <IP_WEB> <IP_LANG_NGHE> <MAT_KHAU_WEBAPP>
#   Tach 2 VM    : sudo ./deploy-db.sh 10.10.10.10 10.10.10.20 'MatKhau'
#   Tat ca 1 may : sudo ./deploy-db.sh localhost 127.0.0.1 'MatKhau'
set -euo pipefail
cd "$(dirname "$0")"
if [ "$#" -ne 3 ]; then echo "Can 3 tham so, xem dau file"; exit 1; fi
WEB_HOST="$1"; BIND_IP="$2"; WEB_PASS="$3"
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y mysql-server

sed -i "s/^bind-address.*/bind-address = ${BIND_IP}/" /etc/mysql/mysql.conf.d/mysqld.cnf
systemctl restart mysql

mysql < congty.sql
mysql <<SQL
CREATE USER IF NOT EXISTS 'webapp'@'${WEB_HOST}' IDENTIFIED BY '${WEB_PASS}';
GRANT SELECT, INSERT, UPDATE, DELETE ON congty.* TO 'webapp'@'${WEB_HOST}';
FLUSH PRIVILEGES;
SQL

if [ "$WEB_HOST" != "localhost" ]; then
  ufw allow from "$WEB_HOST" to any port 22 proto tcp
  ufw allow from "$WEB_HOST" to any port 3306 proto tcp
  ufw delete allow OpenSSH || true
  ufw --force enable
fi
echo "Xong: MySQL lang nghe tai ${BIND_IP}, tai khoan webapp@${WEB_HOST}"

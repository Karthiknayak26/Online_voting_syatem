#!/bin/sh
set -e

# Render routes traffic to $PORT (10000 by default), not to port 80
PORT="${PORT:-80}"
sed -i "s/^Listen 80$/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld

# The image already has a database initialised; this is a safety net
if [ ! -d /var/lib/mysql/mysql ]; then
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql \
    --auth-root-authentication-method=normal >/tmp/install-db.log 2>&1
fi

mysqld_safe >/tmp/mariadb.log 2>&1 &

for i in $(seq 1 60); do
  if mysqladmin ping --silent >/dev/null 2>&1; then break; fi
  sleep 1
done

mysql -uroot -e "CREATE DATABASE IF NOT EXISTS voting CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"

TABLES=$(mysql -uroot -N -B -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='voting';")
if [ "$TABLES" = "0" ]; then
  mysql -uroot voting < /var/www/html/database/schema.sql
fi

exec apache2-foreground

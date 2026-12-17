FROM php:8.2-apache

# The app talks to MySQL through mysqli
RUN docker-php-ext-install mysqli pdo pdo_mysql

# Point PHP at the socket MariaDB uses inside this container.
# Without this, mysqli looks for a socket path that does not exist here.
RUN printf 'mysqli.default_socket=/run/mysqld/mysqld.sock\npdo_mysql.default_socket=/run/mysqld/mysqld.sock\n' \
    > /usr/local/etc/php/conf.d/mysql-socket.ini

# MariaDB server, so the localhost database the PHP expects exists in this container
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
 && chmod +x /usr/sbin/policy-rc.d \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends mariadb-server \
 && rm -f /usr/sbin/policy-rc.d \
 && rm -rf /var/lib/apt/lists/*

# Keep the database small so it fits alongside Apache in 512 MB
RUN printf '[mysqld]\ninnodb_buffer_pool_size=48M\nperformance_schema=OFF\nmax_connections=25\n' \
    > /etc/mysql/mariadb.conf.d/99-render.cnf

# Bake an empty database with a passwordless root into the image.
# root over the unix socket with no password is exactly what the PHP code asks for.
RUN rm -rf /var/lib/mysql \
 && mkdir -p /var/lib/mysql /run/mysqld \
 && chown -R mysql:mysql /var/lib/mysql /run/mysqld \
 && mariadb-install-db --user=mysql --datadir=/var/lib/mysql \
      --auth-root-authentication-method=normal

# App files into Apache's web root
COPY . /var/www/html/
RUN chown -R www-data:www-data /var/www/html \
 && chmod -R 755 /var/www/html

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80
CMD ["/usr/local/bin/docker-entrypoint.sh"]

FROM php:8.2-apache

RUN docker-php-ext-install pdo pdo_mysql

# Apache listen ke PORT dari Railway
RUN sed -ri 's/Listen 80/Listen ${PORT}/' /etc/apache2/ports.conf \
 && sed -ri 's#<VirtualHost \*:80>#<VirtualHost *:${PORT}>#' /etc/apache2/sites-available/000-default.conf

COPY . /var/www/html/
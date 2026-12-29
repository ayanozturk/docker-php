FROM php:8.5-apache

# PHP 8.5 builds OPcache into the binary; do not compile a shared extension.

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    curl \
    git \
    libfreetype6-dev \
    libgmp-dev \
    libicu-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libzip-dev \
    unzip \
    vim-tiny \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install bcmath gd gmp intl pdo_mysql sockets zip \
 && pecl install xdebug \
 && docker-php-ext-enable xdebug \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/* /var/cache/apt/*

COPY config/php.ini /usr/local/etc/php/conf.d/99-php-generic.ini
COPY config/vhost/ /etc/apache2/sites-available/

RUN a2enmod rewrite ssl \
 && a2dissite 000-default \
 && a2ensite php-app \
 && echo 'ServerName localhost' >> /etc/apache2/apache2.conf \
 && printf '\nServerTokens Prod\nServerSignature Off\nTraceEnable Off\n' >> /etc/apache2/conf-enabled/security.conf \
 && composer_installer="$(mktemp)" \
 && trap 'rm -f "$composer_installer"' EXIT \
 && expected_checksum="$(curl -fsSL https://composer.github.io/installer.sig)" \
 && curl -fsSL https://getcomposer.org/installer -o "$composer_installer" \
 && actual_checksum="$(php -r 'echo hash_file("sha384", $argv[1]);' "$composer_installer")" \
 && test "$expected_checksum" = "$actual_checksum" \
 && php "$composer_installer" --install-dir=/usr/bin --filename=composer

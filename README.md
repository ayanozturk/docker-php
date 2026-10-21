# Generic PHP Apache image

This repository builds `ayanozturk/php-generic`, a reusable Apache and PHP base image for PHP applications such as Symfony projects. It uses the official `php:8.5-apache` image and follows the PHP 8.5 release line.

## Included

- Apache with `rewrite` and `ssl` enabled and the `php-app` virtual host configured for `/var/www/html/public`
- PHP extensions: `bcmath`, `gd` (JPEG and FreeType support), `gmp`, `intl`, `opcache`, `pdo_mysql`, `sockets`, and `zip`
- Xdebug and Composer
- The PHP settings in `config/php.ini`

The image enables Xdebug for development, but disables PHP error display to avoid leaking paths or application details to visitors. PHP still reports all errors to the configured logs. Review the installed development tools and configuration before deploying to production.

## Security updates

Build with `--pull` and rebuild regularly so Docker can fetch updated PHP and Debian base layers:

```sh
docker build --pull -t ayanozturk/php-generic:latest .
```

On 2026-10-21, PHP 8.5.12 was released to fix two critical remote-code-execution vulnerabilities (CVE-2026-109618 and CVE-2026-109619). At the time this repository was audited, the official `php:8.5-apache` tag had not yet been republished with PHP 8.5.12. Do not deploy a newly built image until the official base tag contains PHP 8.5.12 or later, and rebuild/redeploy after it is available.

## Build

```sh
docker build --pull -t ayanozturk/php-generic:latest .
```

## Example use

Add a `docker-compose.yml` to the root of a Symfony project:

```yaml
services:
  web:
    image: ayanozturk/php-generic:latest
    volumes:
      - .:/var/www/html
    ports:
      - '8001:80'
    depends_on:
      - db

  db:
    image: mysql:5
    ports:
      - '3308:3306'
    environment:
      MYSQL_ROOT_PASSWORD: password
      MYSQL_DATABASE: myapp
```

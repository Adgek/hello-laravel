# syntax=docker/dockerfile:1
# Stages: base → vendor → assets → test (PCOV, dev dependencies) / prod (default).
ARG PHP_VERSION=8.4
ARG NODE_VERSION=24

FROM php:${PHP_VERSION}-apache-bookworm AS base
# Add extensions the app needs here (e.g. gd, zip), so test and prod stay the same.
RUN apt-get update \
  && apt-get install -y --no-install-recommends libicu-dev unzip \
  && docker-php-ext-install -j"$(nproc)" intl opcache pcntl pdo_mysql \
  && rm -rf /var/lib/apt/lists/*
WORKDIR /var/www/html

FROM base AS vendor
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
ENV COMPOSER_ALLOW_SUPERUSER=1
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --no-interaction --prefer-dist
COPY . .
RUN composer dump-autoload --no-dev --optimize

# Debian, not Alpine: the lockfile's native build tools are glibc ones.
FROM node:${NODE_VERSION}-bookworm-slim AS assets
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# Tailwind reads the Livewire/Flux styles and views from vendor/.
COPY --from=vendor /var/www/html/vendor ./vendor
RUN npm run build

FROM vendor AS test
RUN pecl install pcov && docker-php-ext-enable pcov
RUN composer install --no-interaction --prefer-dist
COPY --from=assets /app/public/build ./public/build
# A throwaway .env with its own key. DB_HOST comes from compose.dev.yml.
RUN cp .env.example .env && php artisan key:generate --quiet
CMD ["php", "artisan", "test"]

FROM base AS prod
# XDG_CONFIG_HOME: artisan tinker needs a folder www-data can write to.
ENV APP_ENV=production APP_DEBUG=false LOG_CHANNEL=stderr XDG_CONFIG_HOME=/tmp
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" && a2enmod rewrite
COPY docker/php.ini $PHP_INI_DIR/conf.d/app.ini
COPY docker/apache.conf /etc/apache2/sites-available/000-default.conf
RUN echo 'Listen 8080' > /etc/apache2/ports.conf
COPY --from=vendor /var/www/html ./
COPY --from=assets /app/public/build ./public/build
# The code stays root-owned (read-only to the app); only these two are writable.
RUN ln -sfn ../storage/app/public public/storage \
  && chown -R www-data:www-data storage bootstrap/cache
USER www-data
EXPOSE 8080
# The config cache needs the server's environment, so it is built at start, not here.
# Migrations are not run here: deploy.sh runs them after the database backup.
CMD ["sh", "-c", "php artisan optimize && exec apache2-foreground"]

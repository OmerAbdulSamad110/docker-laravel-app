FROM node:24-alpine AS node-builder

WORKDIR /app
COPY package*.json ./
RUN npm ci  # <-- installs prod + dev

COPY resources/js ./resources/js
COPY resources/css ./resources/css
COPY vite.config.js ./
# COPY tailwind.config.js ./
# COPY postcss.config.js ./

RUN npm run build

FROM php:8.4-fpm-alpine

# Install s6-overlay
ADD https://github.com/just-containers/s6-overlay/releases/download/v3.1.6.2/s6-overlay-noarch.tar.xz /tmp
ADD https://github.com/just-containers/s6-overlay/releases/download/v3.1.6.2/s6-overlay-x86_64.tar.xz /tmp
RUN tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz && \
    tar -C / -Jxpf /tmp/s6-overlay-x86_64.tar.xz

# Install system dependencies
RUN apk add --no-cache \
    nginx \
    supervisor \
    zip \
    unzip \
    git \
    curl \
    libpng-dev \
    libxml2-dev \
    libzip-dev \
    oniguruma-dev \
    postgresql-dev \
    icu-dev \
    freetype-dev \
    libjpeg-turbo-dev \
    libwebp-dev \
    redis \
    make \
    autoconf \
    g++ \
    pkgconfig \
    libtool \
    gettext-dev \
    zlib-dev \
    zlib

# Install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install \
    bcmath \
    ctype \
    fileinfo \
    mbstring \
    pdo \
    pdo_mysql \
    xml \
    zip \
    gd \
    intl \
    pcntl

# Install Redis extension
RUN pecl install redis && docker-php-ext-enable redis

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Create nginx user and directories
RUN mkdir -p /var/log/nginx /var/cache/nginx /tmp/nginx /var/log/supervisor && \
    chown -R nginx:nginx /var/log/nginx /var/cache/nginx /tmp/nginx /var/log/supervisor

# Create application directory
WORKDIR /var/www/html

# Copy application code (including composer.json/lock)
COPY . .
COPY --from=node-builder /app/public/build ./public/build

# Install dependencies
RUN composer install --no-dev --optimize-autoloader

# Migrate database
RUN php artisan migrate

# Optimize Laravel
RUN php artisan optimize:clear && php artisan optimize

# Set permissions
RUN chown -R nginx:nginx /var/www/html && \
    chmod -R 755 /var/www/html && \
    chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Copy S6 service definitions
COPY docker/s6-rc.d /etc/s6-overlay/s6-rc.d/

# Copy configuration files
COPY docker/nginx/nginx.conf /etc/nginx/nginx.conf
COPY docker/nginx/default.conf /etc/nginx/http.d/default.conf
COPY docker/php/php-fpm.conf /usr/local/etc/php-fpm.d/www.conf
COPY docker/php/php.ini /usr/local/etc/php/php.ini
COPY docker/supervisor/supervisord.conf /etc/supervisord.conf

# Expose port
EXPOSE 80

# Use s6-overlay as init
ENTRYPOINT ["/init"]

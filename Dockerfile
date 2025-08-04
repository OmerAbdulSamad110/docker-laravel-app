FROM php:8.3-fpm-alpine

# Install dependencies
RUN apk add --no-cache \
    nginx supervisor curl bash npm yarn zip unzip git && \
    docker-php-ext-install pdo_mysql opcache pcntl

# PHP configuration (production)
COPY . /var/www/html
WORKDIR /var/www/html

# Composer installation
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
RUN composer install --no-dev --optimize-autoloader --ignore-platform-reqs

# Vite Build for React frontend
RUN npm install && npm run build && rm -rf node_modules

# Supervisord configuration
COPY supervisord/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Nginx setup
COPY nginx/default.conf /etc/nginx/http.d/default.conf
RUN mkdir -p /run/nginx

# S6-overlay for supervision
ADD https://github.com/just-containers/s6-overlay/releases/download/v3.1.6.2/s6-overlay-noarch.tar.xz /tmp/
RUN tar -C / -Jxpf /tmp/s6-overlay-noarch.tar.xz && \
    rm /tmp/s6-overlay-noarch.tar.xz

ADD https://github.com/just-containers/s6-overlay/releases/download/v3.1.6.2/s6-overlay-x86_64.tar.xz /tmp/
RUN tar -C / -Jxpf /tmp/s6-overlay-x86_64.tar.xz && \
    rm /tmp/s6-overlay-x86_64.tar.xz

# S6 service directories
COPY s6-overlay/ /etc/services.d/
RUN chmod +x /etc/services.d/php-fpm-run /etc/services.d/nginx-run

# Permissions
RUN chown -R www-data:www-data /var/www/html/storage

EXPOSE 80

ENTRYPOINT ["/init"]

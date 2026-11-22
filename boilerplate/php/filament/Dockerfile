FROM php:8.3-cli

WORKDIR /app

RUN apt-get update && apt-get install -y unzip libicu-dev libzip-dev zip && rm -rf /var/lib/apt/lists/* \
    && docker-php-ext-install intl zip

COPY . .

RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
    && composer install --no-interaction --no-progress

RUN php artisan filament:assets

EXPOSE 8010

CMD ["sh", "-c", "php artisan migrate --seed --force && php artisan serve --host=0.0.0.0 --port=8010"]

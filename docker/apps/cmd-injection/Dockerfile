FROM php:8.2-apache
RUN apt-get update && apt-get install -y iputils-ping && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /var/www/config
COPY enlace_atm.ini /var/www/config/enlace_atm.ini
COPY src/ /var/www/html/
RUN chmod 644 /var/www/config/enlace_atm.ini
EXPOSE 80

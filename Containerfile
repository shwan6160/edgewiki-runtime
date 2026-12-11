FROM rockylinux:9

RUN cat <<EOF > /etc/yum.repos.d/nginx.repo
[nginx-mainline]
name=nginx mainline repo
baseurl=http://nginx.org/packages/mainline/centos/9/aarch64/
gpgcheck=1
enabled=1
gpgkey=https://nginx.org/keys/nginx_signing.key
module_hotfixes=true
EOF

RUN dnf install -y epel-release && \
    dnf module enable -y php:8.2 && \
    dnf install -y \
        nginx \
        php-fpm \
        php-cli \
        php-intl \
        php-xml \
        php-mbstring \
        php-gd \
        php-mysqlnd \
        php-pecl-apcu \
        compat-lua \
        ImageMagick \
        python3 \
        python3-pip \
        supervisor && \
    dnf clean all

RUN pip3 install Pygments

RUN mkdir -p /run/php-fpm /var/lib/nginx /var/lib/php/session /var/log/supervisor && \
    chown -R nginx:nginx /run/php-fpm /var/lib/php/session /var/log/nginx /var/lib/nginx && \
    chmod 755 /run/php-fpm

RUN rm -f /etc/nginx/conf.d/default.conf
COPY supervisord.conf /etc/supervisord.conf
COPY conf.d /etc/nginx/conf.d/
COPY php-fpm-www.conf /etc/php-fpm.d/www.conf
COPY php-file.ini /etc/php.d/99-custom.ini

WORKDIR /usr/share/nginx

EXPOSE 80

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]


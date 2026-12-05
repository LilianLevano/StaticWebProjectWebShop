# syntax=docker/dockerfile:1

# Telify en production : les pages HTML/CSS du dossier frontend, servies par nginx.
# Image non-root : nginx tourne avec un utilisateur sans droits et écoute sur le port 8080.
FROM nginxinc/nginx-unprivileged:alpine

COPY frontend/ /srv/telify/

# En-têtes de sécurité, inclus dans chaque bloc location : un add_header dans un location
# annule tous ceux hérités du bloc server.
COPY <<'EOF' /etc/nginx/snippets/telify-headers.conf
add_header Content-Security-Policy "default-src 'self'; script-src 'self' https://static.cloudflareinsights.com; style-src 'self' https://fonts.googleapis.com; font-src https://fonts.gstatic.com; img-src 'self' data:; connect-src 'self' https://cloudflareinsights.com; frame-ancestors 'self'; form-action 'self'; base-uri 'self'; object-src 'none'" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-Frame-Options "SAMEORIGIN" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
add_header Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=()" always;
add_header Cross-Origin-Opener-Policy "same-origin" always;
add_header Strict-Transport-Security $telify_hsts always;
EOF

COPY <<'EOF' /etc/nginx/conf.d/default.conf
# Aucun port n'est publié : seul cloudflared, sur le réseau Docker privé, joint ce conteneur.
# L'IP du visiteur qu'il transmet dans CF-Connecting-IP est donc fiable pour les logs.
set_real_ip_from 10.0.0.0/8;
set_real_ip_from 172.16.0.0/12;
set_real_ip_from 192.168.0.0/16;
real_ip_header CF-Connecting-IP;

# HSTS seulement quand le visiteur est arrivé en HTTPS chez Cloudflare (pas en test local).
map $http_x_forwarded_proto $telify_hsts {
    https   "max-age=31536000";
    default "";
}

server {
    listen 8080;
    server_name _;
    root /srv/telify;
    index index.html;
    server_tokens off;

    gzip on;
    gzip_vary on;
    gzip_comp_level 5;
    gzip_min_length 1024;
    gzip_types text/css image/svg+xml;

    # Fichiers cachés (.git, .env…) : jamais servis.
    location ~ /\. {
        return 404;
    }

    # Images et icônes : leurs noms ne changent pas, cache d'une semaine.
    location ~* \.(?:jpe?g|png|gif|webp|avif|svg|ico)$ {
        include /etc/nginx/snippets/telify-headers.conf;
        add_header Cache-Control "public, max-age=604800" always;
        try_files $uri =404;
    }

    # Pages et CSS : revalidés à chaque visite, pour qu'une mise à jour se voie tout de suite.
    location / {
        include /etc/nginx/snippets/telify-headers.conf;
        add_header Cache-Control "no-cache" always;
        try_files $uri $uri/ =404;
    }
}
EOF

RUN nginx -t

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s \
    CMD wget -qO /dev/null http://127.0.0.1:8080/ || exit 1

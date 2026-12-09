# Gestionale manualsweb (Symfony/Sonata) - dal 12/2026 su gestionale.manualswebapp.stagingrail.com.
# Prima era su manualsweb.stagingrail.com, che ora e' il sito istituzionale (vedi vhost del sito).
server {
    listen 443 ssl;
    server_name gestionale.manualswebapp.stagingrail.com;

    # Pacchetti dell'app offline lasciati in web/uploads dal vecchio codice: mai pubblici (09/12/2026)
    location ~ ^/uploads/[^/]+\.zip$ {
        return 404;
    }
    client_max_body_size 100m;
    # Il gestionale non deve finire nei motori di ricerca
    add_header X-Robots-Tag "noindex, nofollow" always;

    location = /login_check {
        limit_req zone=login burst=10 nodelay;
        include snippets/proxy-gestionale-staging.conf;
    }
    location ~ ^/(download-offline|download-sqlite-offline|download-only-sqlite-offline) {
        limit_req zone=offline burst=2 nodelay;
        limit_req_status 429;
        add_header X-Robots-Tag "noindex, nofollow" always;
        include snippets/proxy-gestionale-staging.conf;
    }
    location ~ ^/(pdf/external|etichetta-external)/ {
        limit_req zone=pubdocs burst=10 nodelay;
        limit_req_status 429;
        add_header X-Robots-Tag "noindex, nofollow" always;
        include snippets/proxy-gestionale-staging.conf;
    }
    location / {
        include snippets/proxy-gestionale-staging.conf;
    }

    ssl_certificate /etc/letsencrypt/live/manualswebapp.stagingrail.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/manualswebapp.stagingrail.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
}
server {
    listen 80;
    server_name gestionale.manualswebapp.stagingrail.com;
    return 301 https://$host$request_uri;
}

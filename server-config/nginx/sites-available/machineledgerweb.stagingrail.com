server {
    server_name machineledgerweb.stagingrail.com;
    # Copia di prova: fuori dai motori di ricerca
    add_header X-Robots-Tag "noindex, nofollow" always;
    location = /robots.txt {
        default_type text/plain;
        return 200 "User-agent: *\nDisallow: /\n";
    }

    location / {
        proxy_pass http://127.0.0.1:5002;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    listen 443 ssl; # managed by Certbot
    ssl_certificate /etc/letsencrypt/live/machineledgerweb.stagingrail.com/fullchain.pem; # managed by Certbot
    ssl_certificate_key /etc/letsencrypt/live/machineledgerweb.stagingrail.com/privkey.pem; # managed by Certbot
    include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot

}
server {
    if ($host = machineledgerweb.stagingrail.com) {
        return 301 https://$host$request_uri;
    } # managed by Certbot


    listen 80;
    server_name machineledgerweb.stagingrail.com;
    return 404; # managed by Certbot


}
# Vecchio indirizzo del sito istituzionale: ogni pagina rimanda (301) alla stessa
# pagina su https://manualsweb.stagingrail.com (dal 12/2026). Il pannello del sito ora e' su /cms.
server {
    listen 443 ssl;
    server_name site.stagingrail.com;
    location ~ ^/admin(/.*)?$ {
        return 301 https://manualsweb.stagingrail.com/cms$1;
    }
    location = /login {
        return 301 https://manualsweb.stagingrail.com/cms/login;
    }
    location / {
        return 301 https://manualsweb.stagingrail.com$request_uri;
    }
    ssl_certificate /etc/letsencrypt/live/site.stagingrail.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/site.stagingrail.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
}
server {
    listen 80;
    server_name site.stagingrail.com;
    return 301 https://manualsweb.stagingrail.com$request_uri;
}

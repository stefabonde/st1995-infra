# Sito istituzionale (ex www.st1995.it) su manualsweb.stagingrail.com - dal 12/2026.
# Il gestionale che stava qui e' ora su https://gestionale.manualswebapp.stagingrail.com: i suoi vecchi indirizzi
# restano validi (rimandi 301) e quelli usati da programmi (app offline Electron,
# link a PDF ed etichette, file in /uploads) sono ancora serviti da qui.
server {
    listen 443 ssl;
    server_name manualsweb.stagingrail.com;

    # Pacchetti dell'app offline lasciati in web/uploads dal vecchio codice: mai pubblici (09/12/2026)
    location ~ ^/uploads/[^/]+\.zip$ {
        return 404;
    }
    # Copia di prova: fuori dai motori di ricerca (le location con add_header proprio lo hanno già)
    add_header X-Robots-Tag "noindex, nofollow" always;
    client_max_body_size 100m;

    # 1. Usati da programmi e link gia' distribuiti: serviti dal gestionale come prima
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
    location = /login-app {
        limit_req zone=login burst=10 nodelay;
        add_header X-Robots-Tag "noindex, nofollow" always;
        include snippets/proxy-gestionale-staging.conf;
    }

    # 2. Pagine del gestionale (login, admin, manuali): rimando al nuovo indirizzo
    location ~ ^/(admin|login|login_check|logout|select-manuale|search|ajax|landing|download|etichetta|generate-pdf|pdf|pdf-special|test-pdf|test-pdf-5|servizi|manutenzione|manutenzioni|allegati|automanutenzione|balancing|cabinastrumentazione|calibrating|carrying|comandi|dati-tecnici|descrizione|disegni|informazioni-generali|informazioni-manutenzione|informazioni-uso|installationstartup|installazione|introduzione|istruzioniuso|machine-ledger|machinedescription|manutenzione-extra|manutenzioni-[a-z-]+|operatingconcept|overview|premessa|primainstallazione|procedure|qxqmmatrix|regolazioni|ricambi|scwitching|selectingmode|selectingwork|sicurezza|supplemental|tavole-tematiche|tool|transport|uso-previsto)(/|$) {
        return 301 https://gestionale.manualswebapp.stagingrail.com$request_uri;
    }

    # 3. File statici: prima il sito; se non li ha, il gestionale (immagini e allegati
    #    dei manuali linkati con l'indirizzo vecchio, es. /uploads/...)
    location ~ ^/(uploads|assets|bundles|images|fonts|libraries|components|favicon|liberation_sans|layout|settings|views)/ {
        include snippets/proxy-site-staging.conf;
        expires $scadenza_statici;
        proxy_intercept_errors on;
        error_page 404 = @gestionale;
    }
    location ~* \.(css|js|map|json|png|jpe?g|gif|svg|webp|ico|pdf|zip|exe|glb|woff2?|ttf|eot)$ {
        include snippets/proxy-site-staging.conf;
        expires $scadenza_statici;
        proxy_intercept_errors on;
        error_page 404 = @gestionale;
    }
    location @gestionale {
        add_header X-Robots-Tag "noindex, nofollow" always;
        include snippets/proxy-gestionale-staging.conf;
    }

    # 4. Tutto il resto: il sito (pannello del sito su /cms)
    location = /cms/login_check {
        limit_req zone=login burst=10 nodelay;
        include snippets/proxy-site-staging.conf;
    }
    location / {
        include snippets/proxy-site-staging.conf;
    }

    ssl_certificate /etc/letsencrypt/live/manualsweb.stagingrail.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/manualsweb.stagingrail.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
}
server {
    listen 80;
    server_name manualsweb.stagingrail.com;
    return 301 https://$host$request_uri;
}

# Spostamento domini (12/2026)

Sito istituzionale su www.manualsweb.it, gestionale su gestionale.manualswebapp.it,
www.st1995.it rimanda pagina per pagina a www.manualsweb.it.

- `staging-attivo/`: config attive su staging dal 03/12/2026.
- `prod-attivo/`: config attive in produzione dal 09/12/2026 (`sites-available/` e `snippets/` di /etc/nginx).

Ritorno indietro in produzione (rimette www.manualsweb.it al gestionale e st1995.it al sito,
lascia attivo gestionale.manualswebapp.it):

    ssh st1995 /root/rollback-spostamento-domini.sh

Backup della config nginx prima del passaggio: `/root/nginx-bak-prod-switch-20261209/` sul server.

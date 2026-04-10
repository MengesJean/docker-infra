# Traefik — Proxy global (Docker)

Ce dossier fait partie de la plateforme locale `~/docker/` (versionnée dans Git) et contient la configuration de **Traefik**, utilisé comme **reverse proxy global** pour router tes services Docker via des domaines locaux en HTTPS.

Exemples :
- https://app.dev.localhost
- https://api.dev.localhost

> Convention recommandée : utiliser `.dev.localhost` (plus stable dans Chrome qu’un wildcard direct sur `*.localhost`, et sans DNS/`/etc/hosts`).

---

## Prérequis

- Docker Desktop (macOS)
- Homebrew
- Les ports **80** et **443** doivent être libres (éviter MAMP/Apache/Nginx/Caddy qui écouteraient dessus)

Vérifier Docker :
```bash
docker --version
docker compose version
```
### 1) Réseau Docker partagé
Traefik et tes apps doivent partager un même réseau Docker (ici : proxy).

Créer le réseau (à faire une seule fois) :
```bash
docker network create proxy
```
Vérifier :
```bash
docker network ls | grep proxy
```
### 2) Certificats HTTPS (mkcert)

Installer mkcert :
```bash
brew install mkcert nss
mkcert -install
```

Le dossier `certs/` contient deux fichiers qui pilotent toute la génération :

- `domains.txt` — liste, une ligne par domaine, de tous les noms à couvrir
- `regen.sh` — script qui lit `domains.txt`, appelle `mkcert` et déclenche le hot-reload de Traefik

Générer (ou régénérer) le certificat partagé :
```bash
cd ~/docker/traefik/certs
./regen.sh
```

Le script écrit un **seul fichier** `_wildcard.dev.localhost.pem` (+ sa clé) contenant **toutes les SAN** listées dans `domains.txt`, puis touche `../dynamic/tls.yml` pour que Traefik recharge le cert sans redémarrage.

Vérifier que le cert contient bien les SAN attendus :
```bash
openssl x509 -in _wildcard.dev.localhost.pem -noout -ext subjectAltName
```

⚠️ Le dossier `certs/` est ignoré par Git (voir `.gitignore`). Sur une nouvelle machine, il faut relancer `./regen.sh` pour recréer les certificats.

#### Limitation des wildcards X.509 — important

Un wildcard TLS ne couvre **qu'un seul niveau de sous-domaine** (RFC 6125). Donc `*.dev.localhost` matche bien `api.dev.localhost` ou `foo.dev.localhost`, mais **pas** `api.ops-board.dev.localhost` (4 niveaux). Si tu démarres un projet avec des sous-sous-domaines (ex : `app.<projet>.dev.localhost` + `api.<projet>.dev.localhost`), tu dois ajouter un wildcard supplémentaire pour ce niveau.

C'est précisément le rôle de `domains.txt` : il te permet d'empiler autant de wildcards que nécessaire **dans le même certificat**, sans avoir à gérer un cert par projet.

#### Ajouter un nouveau projet multi-sous-domaines

Exemple pour un projet hébergé sur `app.mon-projet.dev.localhost` et `api.mon-projet.dev.localhost` :

1. Ajoute deux lignes à `certs/domains.txt` :
   ```text
   # Mon-projet
   *.mon-projet.dev.localhost
   mon-projet.dev.localhost
   ```
2. Régénère le cert et déclenche le reload :
   ```bash
   ~/docker/traefik/certs/regen.sh
   ```

C'est tout — Traefik sert immédiatement le nouveau cert, sans redémarrage, et les navigateurs l'acceptent puisque le CA racine mkcert est déjà de confiance sur la machine.

> **Rappel** : si Traefik sert encore son `TRAEFIK DEFAULT CERT` auto-signé après une régénération, c'est qu'il n'a pas détecté le changement. Le script déclenche un `touch ../dynamic/tls.yml` pour éviter ça, mais si tu éditais les fichiers autrement, pense à faire ce touch manuellement — Traefik surveille les YAML de `dynamic/`, pas le contenu des `.pem` qu'ils référencent.

### 3) Démarrer Traefik
```bash
cd ~/docker/traefik
docker compose up -d
```
Vérifier :
```bash
docker ps | grep traefik
```
## Dashboard
Dashboard Traefik :
- http://localhost:8080/dashboard/

## Utilisation dans un projet
Dans chaque projet Docker, connecter le service au réseau ```proxy``` et ajouter des labels Traefik.

Rappels importants :

- utiliser ```networks: [proxy]``` (réseau externe)

- éviter ```ports:``` (préférer ```expose:```) pour ne pas exposer des ports inutilement sur la machine

- router par Host(\`xxx.dev.localhost\`)

## Dépannage
### Ports 80/443 déjà utilisés
```bash
lsof -nP -iTCP:80 -sTCP:LISTEN
lsof -nP -iTCP:443 -sTCP:LISTEN
```
### Logs Traefik
```bash
docker logs traefik --tail 200
```
### Redémarrer Traefik
```bash
cd ~/docker/traefik
docker compose restart traefik
```
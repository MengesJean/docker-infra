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
Générer un certificat wildcard pour *.dev.localhost :
```bash
cd ~/docker/traefik
mkdir -p certs
mkcert \
  -key-file certs/_wildcard.dev.localhost-key.pem \
  -cert-file certs/_wildcard.dev.localhost.pem \
  "*.dev.localhost" "dev.localhost"
```
Vérifier que les fichiers sont bien présents :
```bash
ls -la certs
```
Vérifier que le SAN est correct :
```bash
openssl x509 -in certs/_wildcard.dev.localhost.pem -noout -ext subjectAltName
```
✅ Attendu :
```text
DNS:*.dev.localhost
DNS:dev.localhost
```

⚠️ Le dossier certs/ est ignoré par Git (voir .gitignore).
Il faut régénérer les certificats sur une nouvelle machine.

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
# Initialisation
Cloner le projet dans ~/docker/

Mettre en place le proxy
```
docker network create proxy
```
Vérifier que le proxy est bien installé
```
docker network ls | grep proxy
```

## Installation certificat
```
brew install mkcert nss
```
```
mkcert -install
```

On génère un certificat SSL pour *.localhost.
```
mkdir -p ~/docker/traefik/{certs,dynamic}
cd ~/docker/traefik
mkcert -key-file certs/_wildcard.localhost-key.pem -cert-file certs/_wildcard.localhost.pem "*.localhost" "localhost"
```

Vérifier que les 2 fichiers certificats sont présents
```
ls ~/docker/traefik/certs
```

## Démarrer
```
cd ~/docker/traefik
docker compose up -d
```

Vérifier
```
docker ps | grep traefik
```
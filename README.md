# Plateforme Docker locale

Ce dépôt contient ma **plateforme Docker locale** (services partagés entre plusieurs projets), versionnée dans Git.

Objectifs :
- Avoir des services “infra” réutilisables (proxy, mail, DB, etc.)
- Éviter de multiplier les ports en local
- Pouvoir réinstaller rapidement la plateforme sur une nouvelle machine

---

## Structure

- `docker/traefik/` : reverse proxy global (HTTP/HTTPS) + routage par domaines locaux
- `docker/<autre-service>/` : services additionnels à venir (mail, redis, etc.)

Chaque dossier contient son propre `README.md` avec l’installation et l’usage.

---

## Démarrage rapide

### 1) Pré-requis
- Docker Desktop (macOS)
- Homebrew

Vérifier :
```bash
docker --version
docker compose version
```
### 2) Réseau partagé
Certains services (ex: Traefik) nécessitent un réseau Docker partagé proxy :
```bash
docker network create proxy
docker network ls | grep proxy
```
## Services disponibles
- **Traefik (proxy global)**

Voir la doc : [Doc](traefik/README.md)

## Notes
- Les fichiers sensibles (certificats, secrets) ne sont pas versionnés.

- Sur une nouvelle machine, certains éléments devront être régénérés (ex: certificats mkcert).
# PAC-CI · Visiteurs

Terminal d'accueil : enregistrement des visiteurs, suivi des visites en cours et confirmation des départs. Client de l'API Django PAC-CI / CoPerm (`/api/visiteur/...`).

## Configuration

Même mécanisme que l'app de pointage HORA - COPERM : un fichier `.env` (non versionné) lu au démarrage.

1. Copier `.env.example` en `.env`.
2. Renseigner :
   - `API_BASE_URL` : racine de l'API, sans `/` final (ex. `http://192.168.1.10:8000/api`).
   - `TERMINAL_API_KEY` : clé du terminal, envoyée dans l'en-tête `X-Terminal-Key`.
3. Côté Django, ajouter cette clé à `POINTAGE_API_KEYS` dans `app/core/.env` (clés séparées par des virgules, une par terminal), puis redémarrer le serveur.

Sans clé valide, le serveur répond 403 et l'app affiche « Terminal non autorisé ».

Générer une clé : `python3 -c "import secrets; print(secrets.token_urlsafe(32))"`

## Lancer

```
flutter pub get
flutter run
```

Plus besoin de `--dart-define-from-file=.env`.

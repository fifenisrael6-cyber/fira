# FIRA — Tableau de bord réseau local

FIRA est un petit tableau de bord pédagogique pour consulter **les informations de ton propre appareil et les entrées déjà présentes dans son cache réseau local**.

## Important : comment la connexion fonctionne

GitHub héberge le code, mais une page GitHub Pages ne peut pas accéder librement à ton Wi-Fi. FIRA utilise donc un petit serveur Python lancé **sur l'appareil connecté au Wi-Fi**. Le navigateur ouvre ensuite le tableau de bord sur ce même appareil.

Le serveur écoute uniquement sur `127.0.0.1` : il n'est pas exposé aux autres appareils du réseau.

## Fonctions de cette première version

- Afficher le nom de l'appareil et son adresse IP locale quand le système la fournit.
- Afficher la passerelle par défaut si elle est disponible.
- Lire les entrées déjà connues dans le cache ARP du système (elles peuvent être incomplètes ou anciennes).
- Actualiser les informations à la demande.

Cette version **ne scanne pas le réseau**, ne teste pas les ports, ne tente aucune connexion aux autres appareils et ne collecte aucun mot de passe.

## Lancer sur Android avec Termux

1. Installer Python dans Termux : `pkg install python`
2. Télécharger/cloner ce dépôt dans Termux.
3. Entrer dans le dossier du projet.
4. Lancer : `python agent/app.py`
5. Ouvrir dans le navigateur : `http://127.0.0.1:8765`

## Lancer sur ordinateur

Avec Python 3.10 ou plus récent :

```bash
python agent/app.py
```

Puis ouvrir `http://127.0.0.1:8765`.

## Structure

- `agent/app.py` : serveur local et lecture d'informations système.
- `web/index.html` : interface web.
- `requirements.txt` : aucune dépendance externe pour cette version.

## Limites

Android peut restreindre l'accès à certaines informations réseau. Une table ARP vide ne signifie pas qu'aucun autre appareil n'est connecté. Pour obtenir une liste fiable des appareils, consulte l'interface d'administration de ton routeur ou une fonction officielle de ton fournisseur.

N'utilise FIRA que sur un appareil et un réseau que tu es autorisé à administrer.

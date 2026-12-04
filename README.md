# FIRA Parking

Application Flutter locale de gestion de parking, sans base de données ni serveur.

## Fonctions
- Tableau de bord et statistiques en direct.
- Visualisation des places libres et occupées.
- Enregistrement des entrées et sorties.
- Calcul indicatif des frais de stationnement.
- Liste des véhicules présents et historique.
- Interface adaptative mobile et ordinateur.

## Données
Les données sont conservées uniquement en mémoire pendant l'exécution et sont réinitialisées à la fermeture. Aucune connexion réseau, base de données ou authentification n'est utilisée.

## Préparer et lancer
```bash
flutter create --platforms=android --project-name fira_parking .
flutter pub get
flutter analyze
flutter run
```

## Générer un APK
```bash
flutter build apk --release
```

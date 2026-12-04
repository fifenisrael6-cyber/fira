# FIRA Parking

Application Flutter locale de gestion de parking, sans serveur, compte utilisateur ni base de données.

## Fonctionnalités
- Tableau de bord avec capacité, occupation, places libres et recettes du jour.
- Plan de 16 places (A01 à A16), filtrable par disponibilité.
- Enregistrement d'une entrée : conducteur, immatriculation, type et place.
- Enregistrement d'une sortie : libération automatique de la place.
- Calcul indicatif du stationnement à 500 FCFA par heure commencée.
- Liste des véhicules présents et historique des sorties.
- Interface adaptative pour téléphone et ordinateur.

## Limite importante : stockage local temporaire
Les données sont conservées en mémoire uniquement. Elles sont réinitialisées lorsque l'application est fermée. Cette version ne synchronise pas plusieurs appareils et ne constitue pas un système de caisse ou de paiement réel.

## Prérequis
- Flutter stable et son SDK Dart.
- Android Studio ou les outils Android SDK pour compiler un APK.

## Installation et lancement
À la racine du dépôt :

```bash
flutter create --platforms=android --project-name fira_parking .
flutter pub get
flutter analyze
flutter test
flutter run
```

## Générer l'APK Android

```bash
flutter build apk --release
```

APK généré : `build/app/outputs/flutter-apk/app-release.apk`.

Le workflow GitHub Actions exécute l'analyse, les tests et la compilation Android à chaque mise à jour de la branche `feat/parking-app`. L'APK est publié comme artefact du workflow lorsque toutes les étapes réussissent.

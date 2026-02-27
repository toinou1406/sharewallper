# Blueprint : Application de Fond d'Écran Dessiné Collaboratif

## 1. Vue d'ensemble

L'objectif est de créer une application permettant à plusieurs utilisateurs de partager un fond d'écran de téléphone qui est en réalité une toile de dessin collaborative. Les changements apportés par un utilisateur se reflètent en temps réel sur le fond d'écran de tous les participants.

L'expérience utilisateur est divisée en deux parties :
1.  **L'application "Éditeur" :** Une interface simple pour créer/rejoindre une session, choisir les outils de dessin, et dessiner.
2.  **Le Service de Fond d'Écran Animé (Android) :** Un service qui tourne en arrière-plan et affiche la toile de dessin partagée comme fond d'écran principal du téléphone.

---

## 2. Fonctionnalités Clés

*   **Sessions Anonymes :** Pas de création de compte requise.
*   **Création/Jonction de Session :**
    *   Un utilisateur peut créer une nouvelle session, ce qui génère un identifiant unique.
    *   Un autre utilisateur peut rejoindre cette session à l'aide de l'identifiant.
*   **Toile de Dessin Synchronisée via Fond d'Écran :**
    *   Les dessins effectués dans l'application apparaissent en temps réel sur le fond d'écran des utilisateurs participants.
    *   Le fond d'écran se met à jour automatiquement lorsque de nouveaux dessins sont ajoutés par n'importe quel membre de la session.
*   **Outils de Dessin (dans l'application) :**
    *   Changement de la couleur du pinceau.
    *   Changement de l'épaisseur du trait.
    *   Bouton pour effacer tout le dessin (ce qui efface aussi le fond d'écran).
*   **Activation du Fond d'Écran :**
    *   Un simple bouton dans l'application pour activer et définir le service comme fond d'écran animé.

---

## 3. Architecture Technique

*   **Framework :** Flutter.
*   **Backend & Synchronisation :** Firebase (Cloud Firestore).
*   **Composants Natifs (Android) :**
    *   **`WallpaperService` :** Un service natif Android (en Kotlin) qui écoute les mises à jour de Firestore et dessine sur le canevas du fond d'écran.
    *   **`Platform Channels` :** Un pont de communication pour que l'application Flutter puisse commander au système natif d'activer le service de fond d'écran.
*   **Persistance de l'ID de Session :** Utilisation de `shared_preferences` pour que le service natif en arrière-plan sache quelle session écouter.
*   **Packages Flutter :**
    *   `cloud_firestore` : Connexion à la base de données.
    *   `go_router` : Navigation.
    *   `provider` : Gestion d'état.
    *   `shared_preferences`: Stockage local simple.

---

## 4. Plan d'Action Actuel

1.  **Étape 1 : Créer le Service de Fond d'Écran Natif (Android).**
    *   Créer le fichier `WallpaperService.kt` dans le répertoire `android/`.
    *   Implémenter une version de base qui affiche une couleur unie pour prouver que le service fonctionne.
    *   Déclarer le service dans l'`AndroidManifest.xml`.

2.  **Étape 2 : Mettre en Place le Pont de Communication.**
    *   Ajouter un bouton "Activer le fond d'écran" dans l'interface Flutter (`drawing_page.dart`).
    *   Créer un `MethodChannel` en Dart.
    *   Implémenter la logique de réception dans `MainActivity.kt` pour lancer la demande d'activation du fond d'écran.

3.  **Étape 3 : Synchroniser la Session avec le Fond d'Écran.**
    *   Modifier l'application Flutter pour qu'elle sauvegarde l'ID de la session active dans `shared_preferences`.
    *   Ajouter les dépendances Firebase SDK au code natif Android (`build.gradle`).
    *   Modifier le `WallpaperService.kt` pour qu'il lise l'ID de session, se connecte à Firestore et écoute le `linesStream`.

4.  **Étape 4 : Implémenter le Dessin sur le Fond d'Écran.**
    *   Traduire la logique de dessin du `DrawingPainter` (Dart) en code natif (Kotlin) dans le `WallpaperService` pour dessiner les lignes sur le canevas du fond d'écran.

5.  **Étape 5 (Future) :**
    *   Explorer une solution pour iOS (probablement via des Widgets d'écran d'accueil avec des mises à jour périodiques).

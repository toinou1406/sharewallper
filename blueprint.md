# Blueprint: Application de Fond d'Écran Partagé

## 1. Vue d'ensemble

Cette application permet à deux utilisateurs de partager une "toile" en temps réel sur leurs appareils. La toile est composée d'une image de fond sur laquelle les deux utilisateurs peuvent dessiner simultanément. L'objectif est de créer une expérience collaborative simple, anonyme et instantanée.

## 2. Fonctionnalités Clés

*   **Sessions Anonymes :** Pas de création de compte requise.
*   **Création/Jonction de Session :**
    *   Un utilisateur peut créer une nouvelle session, ce qui génère un identifiant unique.
    *   Un autre utilisateur peut rejoindre cette session à l'aide de l'identifiant (via un code, un lien ou un QR code).
*   **Toile de Dessin Synchronisée :**
    *   Un fond d'écran (image) est partagé entre les utilisateurs de la session.
    *   Les utilisateurs peuvent dessiner sur l'image avec leurs doigts.
    *   Les dessins apparaissent en temps réel sur l'appareil de l'autre utilisateur.
*   **Outils de Dessin :**
    *   Changement de la couleur du pinceau.
    *   Changement de l'épaisseur du trait.
    *   Gomme pour effacer des traits.
    *   Bouton pour effacer tout le dessin.
*   **Changement du Fond d'Écran :**
    *   N'importe quel utilisateur de la session peut choisir une image depuis la galerie de son téléphone.
    *   Cette image devient le nouveau fond d'écran pour les deux utilisateurs.

## 3. Conception Technique (Plan d'Action)

*   **Framework :** Flutter
*   **Backend & Synchronisation :** Firebase
    *   **Cloud Firestore :** Pour stocker les données de la session en temps réel.
        *   Une collection `sessions`.
        *   Chaque document de session contiendra l'URL de l'image de fond et une sous-collection `paths` pour les traits dessinés.
        *   Chaque trait (`path`) contiendra les points, la couleur et l'épaisseur.
    *   **Firebase Storage :** Pour héberger les images de fond d'écran téléversées par les utilisateurs.
*   **Navigation :** `go_router`
    *   `/` : Écran d'accueil (créer ou rejoindre une session).
    *   `/session/:id` : Écran de dessin.
*   **Gestion de l'état :** `provider`
    *   Pour gérer l'état de l'interface de dessin (couleur sélectionnée, épaisseur, etc.).
*   **Dépendances Clés :**
    *   `firebase_core`: Base Firebase.
    *   `cloud_firestore`: Base de données temps réel.
    *   `firebase_storage`: Stockage de fichiers.
    *   `go_router`: Navigation.
    *   `provider`: Gestion d'état.
    *   `image_picker`: Sélectionner des images de la galerie.
    *   `qr_flutter`: Générer des QR codes pour le partage.

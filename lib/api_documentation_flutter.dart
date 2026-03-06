// =============================================================================
//  DOCUMENTATION DES APIs — EchoApp Backend avec laravel

//  Base URL de production : https://echoconstructions.com
//  Toutes les routes commencent par : /api/v1/
// =============================================================================
//
//  FORMAT DE RÉPONSE STANDARD (toutes les routes)
//  -----------------------------------------------
//  Succès :
//  {
//    "message": { "success": ["Message de succès"] },
//    "data": { ... },
//    "type": "success"
//  }
//
//  Erreur :
//  {
//    "message": { "error": ["Message d'erreur"] },
//    "data": {},
//    "type": "error"
//  }
//
//  AUTHENTIFICATION
//  -----------------------------------------------
//  Les routes protégées nécessitent le header :
//    Authorization: Bearer <token>
//  Le token est obtenu après login ou register.
//
//  HEADERS COMMUNS (à envoyer sur toutes les requêtes)
//  -----------------------------------------------
//    Content-Type: application/json
//    Accept: application/json
//
// =============================================================================


// =============================================================================
//  SECTION 1 — PARAMÈTRES INITIAUX DE L'APP (PUBLIC)
// =============================================================================

// -----------------------------------------------------------------------------
// [1] GET /api/v1/basic-settings
// -----------------------------------------------------------------------------
// Description : Récupère la configuration globale de l'application.
//               À appeler AU DÉMARRAGE de l'app pour initialiser les données.
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "basic_settings": {
//     "id": 1,
//     "site_name": "Echo Construction",
//     "site_title": "...",
//     "base_color": "#d7b047",       // couleur principale de l'app
//     "secondary_color": "#F5F6FC",  // couleur secondaire
//     "timezone": "Pacific/Guadalcanal"
//   },
//   "all_logo": {
//     "site_logo": "filename.webp",       // logo clair
//     "site_logo_dark": "filename.webp",  // logo sombre
//     "site_fav": "filename.webp",
//     "site_fav_dark": "filename.webp"
//   },
//   "web_links": {
//     "privacy-policy": "https://...",
//     "about-us": "https://...",
//     "contact-us": "https://...",
//     "blog": "https://..."
//   },
//   "languages": [
//     { "id": 1, "name": "English", "code": "en", "status": false },
//     { "id": 6, "name": "French/Canada", "code": "fr", "status": true }
//     // status: true = langue par défaut
//   ],
//   "splash_screen": [
//     { "image": "filename.webp", "version": "1.5.0" }
//   ],
//   "onboard_screens": [
//     { "title": null, "sub_title": null, "image": "filename.webp", "status": 1 }
//   ],
//   "image_paths": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "path_location": "backend/images/web-settings/image-assets",
//     "default_image": "backend/images/default/default.webp"
//   },
//   "app_image_paths": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "path_location": "backend/images/app",
//     "default_image": "backend/images/default/default.webp"
//   }
// }
//
// Construire l'URL d'une image :
//   String imageUrl = data["image_paths"]["base_url"]
//                   + data["image_paths"]["path_location"]
//                   + "/" + data["all_logo"]["site_logo"];
//   // => https://echoconstructions.com/storage/backend/images/web-settings/image-assets/filename.webp
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [2] GET /api/v1/splash-screen
// -----------------------------------------------------------------------------
// Description : Récupère l'image du splash screen et la version de l'app.
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "splash_screen": [
//     { "image": "filename.webp", "version": "1.5.0" }
//   ],
//   "image_paths": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "path_location": "backend/images/app",
//     "default_image": "backend/images/default/default.webp"
//   }
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [3] GET /api/v1/onboard-screen
// -----------------------------------------------------------------------------
// Description : Récupère les écrans d'onboarding (introduction à l'app).
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "onboard_screens": [
//     {
//       "title": "Titre de l'écran",
//       "sub_title": "Sous-titre",
//       "image": "filename.webp",
//       "status": 1   // 1 = actif
//     }
//   ],
//   "image_paths": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "path_location": "backend/images/app",
//     "default_image": "backend/images/default/default.webp"
//   }
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [4] GET /api/v1/languages
// -----------------------------------------------------------------------------
// Description : Récupère les langues disponibles dans l'application.
//               Fonctionne même en mode maintenance.
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "languages": [
//     { "id": 1, "name": "English", "code": "en", "status": false },
//     { "id": 6, "name": "French/Canada", "code": "fr", "status": true }
//   ]
// }
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 2 — AUTHENTIFICATION
// =============================================================================

// -----------------------------------------------------------------------------
// [5] POST /api/v1/register
// -----------------------------------------------------------------------------
// Description : Création d'un nouveau compte utilisateur.
//               Si la vérification email est activée, un code OTP est envoyé.
// Auth requise : NON (bloqué si déjà connecté)
// Paramètres body (JSON) :
// {
//   "firstname": "Jean",           // obligatoire, max 60 caractères
//   "lastname": "Dupont",          // obligatoire, max 60 caractères
//   "email": "jean@example.com",   // obligatoire, email valide, unique
//   "password": "MonPass123",      // obligatoire, min 6 caractères
//   "agree": "on"                  // optionnel (requis si CGU activées dans admin)
// }
//
// Réponse data (succès 200) :
// {
//   "token": "eyJ0eXAiOiJKV1Q...",   // Bearer token pour les requêtes suivantes
//   "user_info": {
//     "id": 1,
//     "firstname": "Jean",
//     "lastname": "Dupont",
//     "username": "jean_dupont",
//     "email": "jean@example.com",
//     "email_verified": false         // false = doit vérifier son email
//   },
//   "authorization": {
//     "status": true,                 // true = email de vérification envoyé
//     "token": "abc123token"          // token pour /mail/verify/code
//   }
// }
//
// Erreurs possibles :
//   400 - "User already exists!" (username déjà pris)
//   422 - Erreurs de validation (email déjà utilisé, mot de passe trop court, etc.)
//   500 - Erreur serveur
//
// Flux après register :
//   1. Sauvegarder le token Bearer
//   2. Si authorization.status == true → rediriger vers l'écran de vérification email
//   3. Utiliser authorization.token pour /mail/verify/code ou /mail/resend/code
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [6] POST /api/v1/login
// -----------------------------------------------------------------------------
// Description : Connexion d'un utilisateur existant.
//               Accepte email OU username dans le champ "credentials".
// Auth requise : NON (bloqué si déjà connecté)
// Paramètres body (JSON) :
// {
//   "credentials": "jean@example.com",  // email OU username (obligatoire)
//   "password": "MonPass123"            // obligatoire
// }
//
// Réponse data (succès 200) :
// {
//   "token": "eyJ0eXAiOiJKV1Q...",
//   "user_info": {
//     "id": 1,
//     "firstname": "Jean",
//     "lastname": "Dupont",
//     "username": "jean_dupont",
//     "email": "jean@example.com",
//     "email_verified": true
//   },
//   "authorization": {
//     "status": false,   // false = pas besoin de vérification email
//     "token": ""
//   }
// }
//
// Erreurs possibles :
//   404 - "Oops! User doesn't exists"
//   401 - "Credentials didn't match"
//   403 - "Your account is temporary banded. Please contact with system admin"
//   422 - Erreurs de validation
//
// Flux après login :
//   1. Sauvegarder le token Bearer
//   2. Si authorization.status == true → rediriger vers la vérification email
//   3. Si email_verified == false → même chose
//   4. Sinon → aller au dashboard
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [7] POST /api/v1/logout
// -----------------------------------------------------------------------------
// Description : Déconnexion — révoque le token Bearer actuel.
// Auth requise : OUI (Bearer token)
// Paramètres  : Aucun
//
// Réponse data (succès 200) : {}
//
// Action côté Flutter : Supprimer le token du stockage local (SharedPreferences).
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 3 — VÉRIFICATION EMAIL
// =============================================================================

// -----------------------------------------------------------------------------
// [8] POST /api/v1/mail/verify/code
// -----------------------------------------------------------------------------
// Description : Valide le code OTP envoyé par email pour vérifier le compte.
//               À appeler après register ou login si email_verified == false.
// Auth requise : NON
// Paramètres body (JSON) :
// {
//   "token": "abc123token",   // token reçu dans la réponse register/login (authorization.token)
//   "code": 123456            // code OTP à 6 chiffres reçu par email (integer)
// }
//
// Réponse data (succès 200) : {}
//
// Erreurs possibles :
//   400 - Token ou code invalide
//   404 - "Invalid OTP, Please try again"
//   440 - "Session expired. Please try again" (OTP expiré)
//   500 - Erreur serveur
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [9] GET /api/v1/mail/resend/code
// -----------------------------------------------------------------------------
// Description : Renvoie un nouveau code OTP par email.
//               Limité dans le temps (délai de renvoi configurable dans admin).
// Auth requise : NON
// Paramètres query string :
//   ?token=abc123token   // token d'autorisation (obligatoire)
//
// Réponse data (succès 200) :
// {
//   "token": "abc123token",
//   "wait_time": ""
// }
//
// Erreurs possibles :
//   400 - "You can resend verification code after X seconds"
//         + data: { "token": "...", "wait_time": "30" }
//   404 - "Request token is invalid"
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 4 — MOT DE PASSE OUBLIÉ
// =============================================================================

// -----------------------------------------------------------------------------
// [10] POST /api/v1/find/user
// -----------------------------------------------------------------------------
// Description : Étape 1 — Cherche l'utilisateur et envoie un code OTP par email.
// Auth requise : NON
// Paramètres body (JSON) :
// {
//   "credentials": "jean@example.com"  // email OU username (obligatoire, max 50)
// }
//
// Réponse data (succès 200) :
// {
//   "token": "reset_token_abc123",   // à sauvegarder pour les étapes suivantes
//   "wait_time": ""
// }
//
// Erreurs possibles :
//   404 - Utilisateur non trouvé
//   400 - Délai de renvoi pas encore écoulé (+ wait_time en secondes)
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [11] POST /api/v1/verify/code
// -----------------------------------------------------------------------------
// Description : Étape 2 — Valide le code OTP de réinitialisation.
// Auth requise : NON
// Paramètres body (JSON) :
// {
//   "token": "reset_token_abc123",   // token reçu à l'étape 1
//   "code": 123456                   // code OTP reçu par email (numeric)
// }
//
// Réponse data (succès 200) :
// {
//   "token": "reset_token_abc123",
//   "wait_time": ""
// }
//
// Erreurs possibles :
//   422 - Token ou code invalide
//   440 - OTP expiré
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [12] GET /api/v1/resend/code
// -----------------------------------------------------------------------------
// Description : Renvoie un nouveau code OTP de réinitialisation.
//               Attendre au moins 1 minute entre chaque renvoi.
// Auth requise : NON
// Paramètres query string :
//   ?token=reset_token_abc123   // obligatoire
//
// Réponse data (succès 200) :
// {
//   "token": "reset_token_abc123",
//   "wait_time": ""
// }
//
// Erreurs possibles :
//   400 - Trop tôt pour renvoyer (+ wait_time en secondes restantes)
//   404 - Token invalide
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [13] POST /api/v1/reset
// -----------------------------------------------------------------------------
// Description : Étape 3 (finale) — Réinitialise le mot de passe.
// Auth requise : NON
// Paramètres body (JSON) :
// {
//   "token": "reset_token_abc123",      // token validé à l'étape 2
//   "password": "NouveauPass123",       // nouveau mot de passe (min 6)
//   "password_confirmation": "NouveauPass123"  // confirmation (doit correspondre)
// }
//
// Réponse data (succès 200) : {}
//
// Erreurs possibles :
//   422 - Token invalide ou mots de passe ne correspondent pas
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 5 — DASHBOARD & CONTENU
// =============================================================================

// -----------------------------------------------------------------------------
// [14] GET /api/v1/dashboard
// -----------------------------------------------------------------------------
// Description : Récupère les données principales du dashboard.
//               Accessible sans connexion mais peut être enrichi si connecté.
// Auth requise : NON
// Paramètres query string (optionnel) :
//   ?lang=fr   // code de langue (ex: "fr", "en", "es")
//
// Réponse data :
// {
//   "next_show": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "image_path": "backend/images/schedules",
//     "nextShow": {    // prochain programme / émission
//       "id": 1,
//       "title": "...",
//       "image": "filename.webp",
//       "start_time": "14:00",
//       "end_time": "15:00",
//       ...
//     }
//   },
//   "banners": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "image_path": "backend/images/site-sections",
//     "banners": [
//       {
//         "title": "Titre du banner",
//         "image": "filename.webp",
//         "description": "...",
//         "button_name": "En savoir plus",
//         "button_link": "https://..."
//       }
//     ]
//   },
//   "videos": {
//     "base_url": "https://echoconstructions.com/storage/",
//     "image_path": "backend/images/site-sections",
//     "videos": [
//       {
//         "item_title": "Titre de la vidéo",
//         "image": "thumbnail.webp",
//         "created_at": "2024-01-15T10:30:00",
//         "item_description": "...",
//         "item__link": "https://youtube.com/..."
//       }
//     ]
//   }
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [15] GET /api/v1/notification
// -----------------------------------------------------------------------------
// Description : Récupère les 10 dernières notifications de l'utilisateur connecté.
// Auth requise : OUI (Bearer token)
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "notifications": [
//     {
//       "id": 1,
//       "type": "...",
//       "data": { ... },
//       "read_at": null,             // null = non lue
//       "created_at": "2024-01-15"
//     }
//   ]
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [16] GET /api/v1/live/show
// -----------------------------------------------------------------------------
// Description : Récupère le ou les programmes actuellement en direct.
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "schedule": [
//     {
//       "id": 1,
//       "title": "Nom de l'émission",
//       "image": "filename.webp",
//       "is_live": 1,
//       ...
//     }
//   ],
//   "base_url": "https://echoconstructions.com/storage/",
//   "image-path": "backend/images/schedules"
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [17] GET /api/v1/show/schedules
// -----------------------------------------------------------------------------
// Description : Récupère la grille complète des programmes / horaires.
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "schedules": [
//     {
//       "id": 1,
//       "title": "Nom de l'émission",
//       "image": "filename.webp",
//       "day_id": 1,
//       "start_time": "08:00",
//       "end_time": "10:00",
//       "status": 1
//     }
//   ],
//   "days": [
//     { "id": 1, "name": "Lundi", "short_name": "Lun" }
//   ],
//   "base_url": "https://echoconstructions.com/storage/",
//   "image-path": "backend/images/schedules"
// }
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 6 — CONTENU GLOBAL (PUBLIC)
// =============================================================================

// -----------------------------------------------------------------------------
// [18] GET /api/v1/team
// -----------------------------------------------------------------------------
// Description : Récupère les membres de l'équipe.
// Auth requise : NON
// Paramètres query string (optionnel) :
//   ?lang=fr   // code de langue
//
// Réponse data :
// {
//   "base_url": "https://echoconstructions.com/storage/",
//   "image_path": "backend/images/site-sections",
//   "teams": [
//     {
//       "id": 1,
//       "image": "filename.webp",
//       "item_name": "Nom du membre",
//       "item_designation": "Directeur Général",
//       "item_about": "Biographie...",
//       "social_links": [
//         { "icon_image": "facebook.png", "link": "https://facebook.com/..." },
//         { "icon_image": "twitter.png", "link": "https://twitter.com/..." }
//       ]
//     }
//   ]
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [19] GET /api/v1/gallery
// -----------------------------------------------------------------------------
// Description : Récupère les images de la galerie photo.
// Auth requise : NON
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "base_url": "https://echoconstructions.com/storage/",
//   "image_path": "backend/images/site-sections",
//   "galleries": [
//     { "id": 1, "image": "filename.webp" }
//   ]
// }
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 7 — PROFIL UTILISATEUR (AUTH REQUISE)
// =============================================================================

// -----------------------------------------------------------------------------
// [20] GET /api/v1/user/profile
// -----------------------------------------------------------------------------
// Description : Récupère le profil complet de l'utilisateur connecté.
// Auth requise : OUI (Bearer token)
// Paramètres  : Aucun
//
// Réponse data :
// {
//   "user_info": {
//     "id": 1,
//     "firstname": "Jean",
//     "lastname": "Dupont",
//     "username": "jean_dupont",
//     "email": "jean@example.com",
//     "email_verified": true,
//     "country": "Canada",
//     "state": "Québec",
//     "city": "Montréal",
//     "zip": "H1A 1A1",
//     "image": "filename.webp",
//     "status": 1,
//     "created_at": "2024-01-01T00:00:00"
//   },
//   "page_title": "User Profile"
// }
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [21] POST /api/v1/update
// -----------------------------------------------------------------------------
// Description : Met à jour le profil de l'utilisateur (nom, localisation, photo).
// Auth requise : OUI (Bearer token)
// Content-Type: multipart/form-data  (si envoi de photo)
//               application/json      (sans photo)
//
// Paramètres :
// {
//   "firstname": "Jean",         // obligatoire, max 60
//   "lastname": "Dupont",        // obligatoire, max 60
//   "country": "Canada",         // obligatoire, max 50
//   "state": "Québec",           // optionnel, max 50
//   "city": "Montréal",          // optionnel, max 50
//   "zip": "12345",              // optionnel, numérique
//   "image": <file>              // optionnel, formats: jpg/png/svg/webp, max 10 Mo
// }
//
// Réponse data (succès 200) :
// {
//   "user_info": { ...profil mis à jour... }
// }
//
// Erreurs possibles :
//   422 - Validation échouée
//   503 - Mode maintenance activé (app.mode middleware)
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [22] POST /api/v1/password/update
// -----------------------------------------------------------------------------
// Description : Change le mot de passe de l'utilisateur connecté.
// Auth requise : OUI (Bearer token)
// Paramètres body (JSON) :
// {
//   "current_password": "AncienPass123",     // obligatoire
//   "password": "NouveauPass456",            // obligatoire, min 6
//   "password_confirmation": "NouveauPass456" // obligatoire, doit correspondre
// }
//
// Réponse data (succès 200) : {}
//
// Erreurs possibles :
//   422 - Validation échouée
//   401 - Ancien mot de passe incorrect
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// [23] POST /api/v1/delete-account
// -----------------------------------------------------------------------------
// Description : Supprime (désactive) le compte de l'utilisateur connecté.
//               Le compte est marqué comme supprimé, pas définitivement effacé.
// Auth requise : OUI (Bearer token)
// Paramètres  : Aucun
//
// Réponse data (succès 200) :
// {
//   "user_object": { ...données de l'utilisateur supprimé... }
// }
//
// Action côté Flutter : Supprimer le token local et rediriger vers l'écran de connexion.
// -----------------------------------------------------------------------------


// =============================================================================
//  SECTION 8 — TABLEAU RÉCAPITULATIF
// =============================================================================
//
//  N°  | Méthode | Endpoint                   | Auth | Description
//  ----|---------|----------------------------|------|---------------------------
//   1  | GET     | /api/v1/basic-settings     | NON  | Config globale de l'app
//   2  | GET     | /api/v1/splash-screen      | NON  | Image splash screen
//   3  | GET     | /api/v1/onboard-screen     | NON  | Écrans d'introduction
//   4  | GET     | /api/v1/languages          | NON  | Langues disponibles
//   5  | POST    | /api/v1/register           | NON  | Créer un compte
//   6  | POST    | /api/v1/login              | NON  | Se connecter
//   7  | POST    | /api/v1/logout             | OUI  | Se déconnecter
//   8  | POST    | /api/v1/mail/verify/code   | NON  | Vérifier email (OTP)
//   9  | GET     | /api/v1/mail/resend/code   | NON  | Renvoyer OTP email
//  10  | POST    | /api/v1/find/user          | NON  | Mot de passe oublié (étape 1)
//  11  | POST    | /api/v1/verify/code        | NON  | Valider OTP reset (étape 2)
//  12  | GET     | /api/v1/resend/code        | NON  | Renvoyer OTP reset
//  13  | POST    | /api/v1/reset              | NON  | Nouveau mot de passe (étape 3)
//  14  | GET     | /api/v1/dashboard          | NON  | Dashboard / page d'accueil
//  15  | GET     | /api/v1/notification       | OUI  | Notifications utilisateur
//  16  | GET     | /api/v1/live/show          | NON  | Émission en direct
//  17  | GET     | /api/v1/show/schedules     | NON  | Grille des programmes
//  18  | GET     | /api/v1/team               | NON  | Membres de l'équipe
//  19  | GET     | /api/v1/gallery            | NON  | Galerie photos
//  20  | GET     | /api/v1/user/profile       | OUI  | Profil utilisateur
//  21  | POST    | /api/v1/update             | OUI  | Modifier le profil
//  22  | POST    | /api/v1/password/update    | OUI  | Changer le mot de passe
//  23  | POST    | /api/v1/delete-account     | OUI  | Supprimer le compte
//
// =============================================================================


// =============================================================================
//  SECTION 9 — NOTES IMPORTANTES POUR LE DÉVELOPPEMENT FLUTTER
// =============================================================================
//
//  1. CONSTRUCTION URL DES IMAGES
//     Toutes les images se construisent ainsi :
//       String fullUrl = baseUrl + pathLocation + "/" + imageFilename;
//       Ex: "https://echoconstructions.com/storage/"
//           + "backend/images/web-settings/image-assets"
//           + "/" + "uuid-filename.webp"
//
//  2. GESTION DU TOKEN
//     - Stocker le token avec SharedPreferences ou flutter_secure_storage
//     - L'envoyer dans TOUS les appels protégés :
//       headers: { "Authorization": "Bearer $token" }
//     - Supprimer le token local au logout
//
//  3. FLUX D'AUTHENTIFICATION COMPLET
//     Register/Login
//       → Si authorization.status == true
//           → Écran de vérification email (/mail/verify/code)
//       → Si email_verified == false
//           → Même écran de vérification
//       → Sinon → Dashboard
//
//  4. FLUX MOT DE PASSE OUBLIÉ
//     /find/user → (obtenir token)
//     → /verify/code → (valider OTP)
//     → /reset → (nouveau mot de passe)
//     → Rediriger vers Login
//
//  5. GESTION DES ERREURS HTTP
//     200 → Succès
//     400 → Mauvaise requête (lire message.error[0])
//     401 → Non autorisé (token expiré ou invalide)
//     403 → Accès refusé (compte banni)
//     404 → Ressource non trouvée
//     422 → Erreur de validation (afficher message.error)
//     440 → Session expirée (OTP expiré)
//     500 → Erreur serveur
//     503 → Mode maintenance
//
//  6. MULTIPART (pour upload photo de profil)
//     Utiliser MultipartRequest pour /api/v1/update avec un fichier image.
//     Formats acceptés : jpg, jpeg, png, svg, webp
//     Taille max : 10 Mo
//
//  7. LANGUE / LOCALISATION
//     Passer ?lang=fr (ou la langue active) sur les endpoints qui la supportent :
//       /api/v1/dashboard?lang=fr
//       /api/v1/team?lang=fr
//
// =============================================================================

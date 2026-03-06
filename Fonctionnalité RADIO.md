# Fonctionnalité RADIO — EchoApp

> Documentation complète du module Live Streaming / Radio
> Aucune modification du code source n'a été effectuée — lecture seule

---

## 1. Vue d'ensemble

La fonctionnalité Radio permet à l'utilisateur d'écouter un flux audio en direct (streaming radio).
Elle se compose de **3 points d'entrée UI** connectés au **même controller GetX** :

| Point d'entrée | Emplacement | Rôle |
|---|---|---|
| Écran Live Streaming | Tab central (index 2) | Player complet avec contrôles |
| Mini-player | BottomAppBar (sur index 0) | Lecture rapide + accès au player |
| Carte "Next Show" | Newsfeed (ShowTimeWidget) | Infos sur la prochaine émission |

---

## 2. Fichiers impliqués

```
lib/
├── controller/
│   └── live_streaming_controller/
│       └── live_streaming_controller.dart   ← Logique centrale
├── views/
│   ├── live_streaming_screen/
│   │   ├── live_streaming_screen.dart        ← Entrée responsive
│   │   └── live_streaming_screen_mobile.dart ← UI complète du player
│   ├── navigation/
│   │   └── navigation_screen_mobile.dart     ← Mini-player intégré
│   └── newsfeed_screen/
│       └── sub_screen_widget/
│           └── show_time_widget.dart          ← Carte "Next Show"
├── backend/
│   ├── services/
│   │   └── dashboard_services/
│   │       └── dashboard_service.dart         ← Mixin appel API /live/show
│   ├── model/
│   │   └── dashboard/
│   │       ├── live_show_model.dart           ← Modèle de données Live
│   │       └── dashboard_model.dart           ← Contient NextShowClass (partagé)
│   ├── utils/
│   │   └── api_method.dart                   ← Client HTTP GET/POST
│   └── services/
│       └── api_endpoint.dart                 ← URL de l'endpoint
```

---

## 3. Communication avec le Backend / API

### 3.1 Endpoint utilisé

```
GET https://echoconstructions.com/api/v1/live/show?lang={langue}
```

- **Authentification** : Bearer Token (stocké dans `GetStorage` via `LocalStorage.getToken()`)
- **Header** : `Authorization: Bearer <token>`, `Accept: application/json`
- **Timeout** : 15 secondes

### 3.2 Format de la réponse JSON attendue

```json
{
  "data": {
    "base_url": "https://echoconstructions.com",
    "image-path": "storage/images/show",
    "schedule": [
      {
        "id": 1,
        "admin_id": 1,
        "day_id": 3,
        "name": "Morning Show",
        "slug": "morning-show",
        "radio_link": "https://stream.zeno.fm/xxxxxxxx",
        "chat_link": "https://...",
        "host": "DJ Echo",
        "description": "Description de l'émission",
        "is_live": 1,
        "image": "show_image.png",
        "status": 1,
        "start_time": "08:00",
        "end_time": "12:00",
        "day": {
          "id": 3,
          "admin_id": 1,
          "name": "Wednesday",
          "slug": "wednesday"
        }
      }
    ]
  }
}
```

**Champ clé** : `schedule[0].radio_link` → URL du flux audio à streamer

### 3.3 Classe de mapping (modèle)

`live_show_model.dart` mappe la réponse JSON :

```
LiveShowModel
 └── Data
      ├── schedule : List<NextShowClass>   ← liste des émissions
      ├── baseUrl  : String                ← base URL des images
      └── imagePath: String                ← chemin relatif images

NextShowClass (défini dans dashboard_model.dart, réutilisé)
 ├── name       : String   ← nom de l'émission
 ├── host       : String   ← nom du présentateur
 ├── radioLink  : String   ← URL du flux audio  ⬅ clé du streaming
 ├── chatLink   : String   ← lien vers le chat
 ├── isLive     : int      ← 1 = en direct, 0 = hors ligne
 ├── image      : String   ← nom du fichier image
 ├── startTime  : String   ← heure de début
 ├── endTime    : String   ← heure de fin
 └── day        : Day      ← jour de diffusion
```

---

## 4. Workflow complet — étape par étape

### Phase 1 — Initialisation (chargement de l'écran Navigation)

```
NavigationScreen (tab index 2 sélectionné ou app ouverte)
    │
    ├── LiveStreamingScreen.build()
    │       └── Get.put(LiveStreamingController())
    │               │
    │               └── onInit() appelé automatiquement par GetX
    │                       └── liveShowProcess()  ← démarre le chargement
```

### Phase 2 — Appel API

```
LiveStreamingController.liveShowProcess()
    │
    ├── _isLoading.value = true  → l'UI affiche un spinner (CustomLoadingAPI)
    │
    └── liveShowProcessApi()     ← vient du mixin DashboardService
            │
            └── ApiMethod(isBasic: false).get(
                    "https://echoconstructions.com/api/v1/live/show?lang=en"
                )
                    │
                    ├── Ajoute header : Bearer <token>
                    ├── Timeout : 15 secondes
                    └── Retourne Map<String, dynamic>? ou null si erreur
```

### Phase 3 — Traitement de la réponse

```
Réponse reçue (HTTP 200)
    │
    ├── LiveShowModel.fromJson(mapResponse)   ← parsing JSON → objet Dart
    │
    ├── _liveShowModel = result               ← stocké dans le controller
    │
    ├── radioUrl.value = schedule.first.radioLink  ← URL du flux récupérée
    │
    ├── audioPlayer = AudioPlayer()           ← instance créée ICI (après l'API)
    │
    └── _isLoading.value = false  → l'UI affiche le player
```

### Phase 4 — Lecture du flux radio

```
Utilisateur appuie sur Play
    │
    └── liveStreamingController.playRadio()
            │
            ├── Si !isPlaying :
            │       └── audioPlayer.play(UrlSource(radioUrl.value))
            │               │
            │               └── audioplayers ouvre connexion TCP vers le flux
            │                   (ex: https://stream.zeno.fm/xxx)
            │                   et commence le décodage audio en temps réel
            │
            ├── Si isPlaying :
            │       └── audioPlayer.pause()
            │
            └── isPlaying.value mis à jour → UI réactive via Obx()
```

### Phase 5 — Contrôle du volume

```
Utilisateur bouge le Slider
    │
    └── controller.setVolume(double value)
            └── audioPlayer.setVolume(value)   ← 0.0 à 1.0
                (effet immédiat, pas d'appel API)
```

---

## 5. Logique du Mini-Player (NavigationBar)

Le mini-player apparaît **uniquement** sur l'onglet Newsfeed (index 0) quand une émission est disponible :

```
NavigationScreenMobile.build()
    │
    └── Obx() → surveille liveStreamingController.isLoading
            │
            ├── isLoading == true  → SizedBox.shrink() (rien affiché)
            │
            └── isLoading == false :
                    │
                    ├── schedule.isEmpty OU index != 0
                    │       └── FAB bouton central (icône micro → ouvre tab 2)
                    │
                    └── schedule.isNotEmpty ET index == 0
                            └── _payerBottomNavBarWidget()
                                    ├── Image de l'émission (NetworkImage)
                                    ├── Nom + hôte de l'émission
                                    ├── Bouton Play/Pause (CircularPercentIndicator)
                                    └── SwipeDetector → any swipe → index = 2
                                        (ouvre l'écran player complet)
```

**Le mini-player partage exactement le même `LiveStreamingController`** — aucun doublon de données ni d'état.

---

## 6. Logique d'affichage "Live / Offline"

```
schedule.first.isLive == 1  →  badge "LIVE" affiché (couleur primaire)
schedule.first.isLive == 0  →  badge "OFFLINE" affiché
```

Ce champ est renvoyé par le backend — l'app ne calcule pas elle-même l'état live, elle fait confiance à la valeur de l'API.

---

## 7. Gestion des erreurs réseau

```
ApiMethod.get()
    │
    ├── SocketException   → snackbar "Check your Internet Connection"
    ├── TimeoutException  → snackbar "Something Went Wrong! Try again"
    ├── HTTP 401          → LocalStorage.logout() + redirect login
    ├── HTTP 500          → snackbar "Server error"
    ├── HTTP 503          → MaintenanceDialog affiché (mode maintenance)
    └── Autre erreur      → log + retourne null (pas de snackbar générique)
```

Si `liveShowProcessApi()` retourne `null` :
- `_liveShowModel` n'est jamais assigné
- `audioPlayer` n'est jamais initialisé
- ⚠️ `dispose()` plantera avec `LateInitializationError` (bug connu)

---

## 8. Cycle de vie du Controller

```
Ouverture NavigationScreen
    └── Get.put(LiveStreamingController()) → onInit() → liveShowProcess()

Fermeture NavigationScreen
    └── dispose()
            ├── audioPlayer.stop()
            └── audioPlayer.dispose()
```

Le controller est créé dans `NavigationBinding` via `Get.put()` — il persiste **toute la durée de la session** dans l'écran de navigation.

---

## 9. Schéma global simplifié

```
┌─────────────────────────────────────────────────────────────────┐
│                        BACKEND (Laravel)                        │
│          GET /api/v1/live/show  →  JSON { schedule[] }         │
└───────────────────────────────┬─────────────────────────────────┘
                                │ HTTP + Bearer Token
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                    ApiMethod (http package)                      │
│         Timeout 15s · Gestion 401/500/503/SocketException       │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Map<String, dynamic>
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│               DashboardService.liveShowProcessApi()              │
│                    LiveShowModel.fromJson()                      │
└───────────────────────────────┬─────────────────────────────────┘
                                │ LiveShowModel
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│              LiveStreamingController (GetxController)            │
│  radioUrl.obs · isPlaying.obs · isLoading.obs · AudioPlayer     │
└──────────┬──────────────────────────────┬───────────────────────┘
           │                              │
           ▼                              ▼
┌──────────────────────┐     ┌────────────────────────────────────┐
│  LiveStreamingScreen  │     │  NavigationScreenMobile            │
│  (Player complet)     │     │  (Mini-player dans BottomAppBar)   │
└──────────┬───────────┘     └────────────────────────────────────┘
           │ audioPlayer.play(UrlSource(...))
           ▼
┌─────────────────────────────────────────────────────────────────┐
│              Serveur de streaming externe                        │
│         (ex: https://stream.zeno.fm/xxx)                        │
│         Flux audio TCP continu → décodé par audioplayers        │
└─────────────────────────────────────────────────────────────────┘
```

---

## 10. Résumé des dépendances techniques

| Dépendance | Version | Rôle dans la Radio |
|---|---|---|
| `audioplayers` | 6.5.1 | Lecture du flux audio en temps réel |
| `get` | 4.7.3 | State management + `Obx` réactif |
| `http` | 1.6.0 | Appel REST `GET /live/show` |
| `get_storage` | 2.1.1 | Récupération du Bearer Token |
| `percent_indicator` | 4.2.4 | Indicateur visuel circulaire Play/Pause |
| `carousel_slider` | 5.0.0 | Slides visuels dans l'écran player |
| `flutter_swipe_detector` | — | Swipe sur mini-player → ouvre player |

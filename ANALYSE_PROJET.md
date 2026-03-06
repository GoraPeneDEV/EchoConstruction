# ANALYSE_PROJET — EchoApp (adradio)

> Application Flutter de radio en streaming (echoconstructions.com)
> Version : 1.5.0+1 · SDK Flutter ≥ 3.38.5 · Dart ≥ 3.10

---

## 1. Vue d'ensemble de l'architecture

### Pattern

**GetX MVC** — separation en trois couches :
```
View (views/)  →  Controller (controller/)  →  Service mixin (backend/services/)  →  ApiMethod  →  REST API
```

Les Services sont implémentés en **mixins** (`mixin AuthService`, `mixin DashboardService`) et utilisés via `with` dans les controllers. Ce choix évite l'héritage mais peut rendre la traçabilité difficile.

### Organisation des dossiers (`lib/`)

```
lib/
├── backend/
│   ├── language/         # Strings de traduction (Strings class)
│   ├── local_storage/    # GetStorage wrapper (LocalStorage)
│   ├── model/            # Data models (fromJson)
│   │   ├── auth/
│   │   ├── common/
│   │   ├── dashboard/
│   │   └── settings/
│   ├── services/         # Mixins API (AuthService, DashboardService, BasicSettingsService)
│   └── utils/            # ApiMethod, CustomSnackBar, logger, maintenance, network
├── bindings/             # GetX Bindings (DI au chargement de route)
├── controller/           # GetxControllers par feature
├── routes/               # Routes (noms + liste GetPage)
├── utils/                # UI utils (couleurs, dimensions, imports barrel)
├── views/                # Écrans (pattern screen + screen_mobile)
└── widgets/              # Widgets réutilisables (appbar, buttons, inputs, text)
```

### Gestion d'état

- **GetX** (`GetxController`, `Obx`, `.obs`) — utilisé partout
- Pattern uniforme dans tous les controllers :
  ```dart
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  ```
- `update()` appelé systématiquement en duo avec `.value` — redondant dans la majorité des cas

### Gestion des dépendances

| Outil | Usage |
|---|---|
| `get` 4.7.3 | State, routing, DI |
| `get_storage` 2.1.1 | Persistance locale (token, prefs, thème) |
| `http` 1.6.0 | Appels REST via `ApiMethod` |
| `flutter_screenutil` 5.9.3 | Responsive design (design size 414×896) |
| `audioplayers` 6.5.1 | Streaming radio |
| `connectivity_plus` 7.0.0 | Surveillance réseau |
| `dynamic_languages` (git) | I18n dynamique via API |
| `flutter_inappwebview` 6.1.5 | WebView embarquée |
| `youtube_player_flutter` 9.1.3 | Lecteur vidéo |
| `image_picker` 1.2.1 | Photo de profil |
| `lottie` 3.3.2 | Animation "empty state" |

---

## 2. Analyse détaillée des fonctionnalités

### 2.1 Splash & Onboarding

- **Fichiers** : `views/splash_screen/`, `views/onboard_screen/`, `controller/splash_screen_controller.dart`, `controller/onboard_controller/`
- **Flux** : `SplashController.onReady()` → timer 3s → vérifie `LocalStorage.isLoggedIn()` → redirige vers `navigationScreen` ou `onboardScreen`
- `BasicSettingsController` (permanent) chargé en `initialBinding` dans `main.dart` → fournit logo, images splash, slides onboarding, couleurs primaires dynamiques

### 2.2 Authentification

- **Fichiers** : `controller/auth/login/`, `controller/auth/registration/`, `backend/services/auth_service/`
- **Flux Login** : `LoginScreen` → `LoginController.loginProcess()` → `AuthService.loginProcessApi()` → `ApiMethod.post()` → sauvegarde token + `LocalStorage.isLoginSuccess()` → redirect
- **Flux Register** : `RegistrationScreen` → `RegistrationController` → `AuthService.registrationProcessApi()` → email verification OTP → `EmailVerificationController`
- **Forgot Password** : 3 étapes — `sendCodeProcess()` → `ForgotPasswordOtpController.verifyCodeProcess()` → `ResetPasswordController.resetPasswordProcess()`
- Token Bearer stocké dans `GetStorage` et injecté automatiquement dans `bearerHeaderInfo()`

### 2.3 Navigation principale

- **Fichiers** : `views/navigation/`, `controller/navigation_controller/`, `bindings/navigation_screen_binding.dart`
- Navigation par onglets (3 tabs via `selectedIndex.obs`) :
  - Index 0 : Newsfeed
  - Index 1 : Show Schedule
  - Index 2 : Live Streaming (centre, FAB)
- `BottomAppBar` dynamique : mini-player si live actif sur index 0, bouton FAB sinon
- Swipe detector sur le mini-player → ouvre Live Streaming

### 2.4 Live Streaming (Radio)

- **Fichiers** : `controller/live_streaming_controller/`, `views/live_streaming_screen/`
- **Flux** : `onInit()` → `liveShowProcess()` → `DashboardService.liveShowProcessApi()` → `GET /live/show` → `AudioPlayer` initialisé avec `radioUrl`
- Contrôles : play/pause (`audioplayers`), volume (Slider → `audioPlayer.setVolume()`)
- UI : `CircularPercentIndicator` comme indicateur visuel de lecture
- Le mini-player dans la NavigationBar reflète le même état via le même controller

### 2.5 Newsfeed

- **Fichiers** : `controller/newsfeed_controller/`, `views/newsfeed_screen/`, `views/newsfeed_screen/sub_screen_widget/`
- **Flux** : `onInit()` → `newsfeedProcess()` → `GET /dashboard` → `NewsfeedModel`
- Composants UI : `MyCarouselSlider`, `ShowTimeWidget`, `VideoPlayListWidget` (YouTube via `youtube_player_flutter`)

### 2.6 Show Schedule

- **Fichiers** : `controller/show_schedule_controller/`, `views/show_schedule_screen/`, `views/show_shedule_detail_screen/`
- **Flux** : `GET /show/schedules` → liste des émissions → detail screen via route avec arguments
- Note : dossier avec faute de frappe `show_shedule_detail_screen` (manque un "c")

### 2.7 Profil utilisateur

- **Fichiers** : `controller/drawer/update_profile_controller/`, `views/drawer_menu_items/update_profile/`
- **Flux GET** : `onInit()` → `profileInfoProcess()` → `GET /user/profile` → pré-remplit les `TextEditingController`
- **Flux UPDATE** : sans image → `POST /update` (JSON), avec image → `multipart /update`
- **Flux DELETE** : `POST /delete-account` → `LocalStorage.logout()` → redirect login

### 2.8 Change Password

- **Fichiers** : `controller/drawer/change_password_controller/`, `views/drawer_menu_items/change_password/`
- `POST /password/update` avec `{old_password, password, password_confirmation}`

### 2.9 Galerie

- **Fichiers** : `controller/drawer/gallery_controller/`, `views/drawer_menu_items/gallery_screen/`
- `GET /gallery` → `GalleryModel` → `flutter_staggered_grid_view`

### 2.10 Équipe

- **Fichiers** : `controller/drawer/team_controller/`, `views/drawer_menu_items/team_screen/`, `views/drawer_menu_items/team_profile_screen/`
- `GET /team` → liste → page détail via `Get.toNamed()` avec arguments

### 2.11 Notifications

- **Fichiers** : `controller/navigation_controller/notification_controller.dart`, `views/notification_screen/`
- `GET /notification` → `NotificationModel`

### 2.12 Maintenance & Réseau

- **`SystemMaintenanceController`** (permanent) : intercepte les 503 → affiche `MaintenanceDialog`
- **`NetworkController`** : écoute `connectivity_plus` → snackbar "no internet" persistant
- **`InternetCheckDependencyInjection.init()`** appelé en `main()` avant `runApp()`

---

## 3. Analyse technique

### Séparation des responsabilités

| Couche | Responsabilité | Évaluation |
|---|---|---|
| View | UI pure, consomme controller | Correct |
| Controller | State + navigation + formatage body | Trop chargé (navigation + logique) |
| Service mixin | Appel API + parsing model | Correct |
| ApiMethod | HTTP + gestion erreurs génériques | Bon |
| LocalStorage | Persistance locale | Correct, mais anti-pattern singleton |

### Pattern responsive

Chaque écran suit le pattern :
```dart
// screen.dart  → détermine le device
// screen_mobile.dart → implémentation concrète
```
Actuellement une seule variante (mobile) est implémentée, le pattern est préparé pour tablette/web.

### Thème et couleurs

- Dark/Light géré via `GetStorage` + `Get.changeThemeMode()`
- `CustomColor.primaryLightColor` et `secondaryLightColor` sont `static Color` **mutables** — modifiés dynamiquement par `BasicSettingsController` depuis l'API
- Risque : la couleur est appliquée avant que `ScreenUtil.init()` soit appelé si le widget se construit trop tôt

### Gestion des erreurs

- `ApiMethod` intercepte : `SocketException`, `TimeoutException`, `ClientException`, code 401 (auto-logout), 500, 503
- Snackbar via `CustomSnackBar.error()` — affiché depuis la couche service
- Pas de retry automatique

### Barrel imports

`utils/basic_screen_imports.dart` et `utils/basic_widget_imports.dart` regroupent les imports communs — bonne pratique pour la maintenabilité.

---

## 4. Bugs identifiés

### 🔴 Critique

**Bug copy-paste dans `UpdateProfileController.profileUpdateProcess()`** (`controller/drawer/update_profile_controller/update_profile_controller.dart:100-104`)

```dart
// ACTUEL (faux) :
'state': countryController.text,   // devrait être sateController.text
'city':  countryController.text,   // devrait être cityController.text

// CORRECT :
'state': sateController.text,
'city':  cityController.text,
```
Les champs state et city sont écrasés par la valeur du pays. Idem dans `profileUpdateProcessWithImage()` (lignes 128-131).

**Crash potentiel dans `LiveStreamingController`** (`controller/live_streaming_controller/live_streaming_controller.dart`)
- `audioPlayer` est initialisé **à l'intérieur** de `liveShowProcess()` (callback du then)
- Si l'API échoue, `audioPlayer` n'est jamais initialisé
- `dispose()` appelle `audioPlayer.stop()` → `LateInitializationError`

### 🟡 Moyen

**`LocalStorage.saveLanguage()`** crée 3 instances `GetStorage()` distinctes au lieu d'une :
```dart
// Redondant
final box1 = GetStorage();
final box2 = GetStorage();
final box3 = GetStorage();
```

**`BottomItemWidget`** appelle `Get.put(NavigationController())` dans son `build` :
```dart
// Devrait être Get.find<NavigationController>()
final controller = Get.put(NavigationController());
```

**`NavigationController.logOutProcess()`** — si l'API de logout échoue (réseau coupé), le `catchError` loggue l'erreur mais ne redirige pas. L'utilisateur reste bloqué.

**`logout()` dans `LocalStorage`** ne nettoie pas `isDataLoadedKey`, `isScheduleEmptyKey`, `showAdKey` → données stale en session suivante.

### 🟠 Mineur

- `textScaler` hardcodé à `0.87` dans `main.dart` → viole l'accessibilité (paramètre taille de police ignoré)
- Faute de frappe dans le dossier : `show_shedule_detail_screen` (→ `show_schedule_detail_screen`)
- Variables globales `log` dupliquées dans `auth_service.dart` et `dashboard_service.dart` (même scope de fichier, pas de conflit réel mais confusion)
- Code commenté PDF export dans `navigation_screen_mobile.dart` (~20 lignes) à supprimer
- `showAdKey` dans `LocalStorage` : clé définie mais aucune feature publicitaire implémentée

---

## 5. Optimisations proposées

### 5.1 Réduire la duplication du pattern loading

Chaque controller répète :
```dart
final _isLoading = false.obs;
bool get isLoading => _isLoading.value;
// + _isLoading.value = true; update(); ... _isLoading.value = false; update();
```
**Recommandation** : extraire une classe de base `BaseController` avec un helper `runWithLoading(Future fn)`.

### 5.2 Supprimer les `update()` inutiles

Avec `Obx` et `.obs`, `update()` + `GetBuilder` ne sont pas nécessaires simultanément. Le projet mélange les deux approches. **Choisir un seul paradigme** : soit `Obx` (réactif), soit `GetBuilder` (update).

### 5.3 Unifier la gestion de `LocalStorage`

Remplacer les instanciations `GetStorage()` répétées par une instance singleton :
```dart
class LocalStorage {
  static final _box = GetStorage();
  // utiliser _box partout
}
```

### 5.4 Corriger les bindings incomplets

`NavigationBinding` n'enregistre pas `LiveStreamingController` ni `NewsfeedController` — ces derniers sont créés dans les views via `Get.put()`. Centraliser dans le binding.

### 5.5 `AudioPlayer` — initialisation défensive

```dart
@override
void onInit() {
  audioPlayer = AudioPlayer(); // Initialiser ici
  liveShowProcess();
  super.onInit();
}
```

### 5.6 Simplification de la navigation

Remplacer le pattern :
```dart
Routes.navigationScreen.offAllNamed; // getter appelé sans ()
```
Par :
```dart
Get.offAllNamed(Routes.navigationScreen);
```
(le getter `.offAllNamed` sur une `String` est une extension GetX — fonctionne mais peu lisible)

### 5.7 Scalabilité — découplage des services

À mesure que l'app grossit, `DashboardService` agrège trop de responsabilités (profil, galerie, équipe, live, schedule, newsfeed). **Recommandation** : scinder en `ProfileService`, `ContentService`, `StreamingService`.

### 5.8 Accessibilité

Retirer ou rendre configurable le `textScaler: TextScaler.linear(0.87)` qui ignore les préférences système d'accessibilité de l'utilisateur.

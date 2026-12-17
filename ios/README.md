# Carbo pour iPhone

Même principe que l'appli Android : la page `app/src/main/assets/index.html` (interface et calcul) s'affiche dans une WebView (`WKWebView`), sans modification. Un pont `window.CarboNative` lui donne les mêmes fonctions que sur Android :

| Android | iOS |
|---|---|
| `AlarmManager` + notification | notification locale (`UNUserNotificationCenter`), gardée par iOS après un redémarrage |
| `SharedPreferences` | `UserDefaults` |
| réglages des notifications | réglages de Carbo dans Réglages |

L'alarme est une notification avec le son par défaut, affichée même écran verrouillé. Elle ne sonne pas si l'iPhone est en mode silencieux ou si une concentration bloque les notifications.

## Installer

1. Télécharge **https://github.com/Nem0oo/carbo/releases/download/ios/Carbo.ipa**.
2. Installe-la avec Sideloadly ou AltStore (Apple ID gratuit, à réinstaller tous les 7 jours), ou TrollStore.
3. Au premier lancement, **autorise les notifications**, puis touche **Tester l'alarme** dans *Mes équipements*.

## Arborescence

- `Sources/Carbo/` : appli SwiftUI (WebView, notifications).
- `Sources/CarboCore/` : pont JS, décodage des messages de la page, stockage, sans UIKit.
- `Resources/` : `Info.plist`, icônes, `compat.js` (couleurs de la page sur iOS < 17.5, qui ne connaît pas `light-dark()`).
- `Makefile`, `control` : build Theos (Swift 5.8, SDK iOS 16.5). La page est copiée depuis `../app/src/main/assets/` au build.

## Commandes (Docker)

    ios/scripts/test.sh          # tests Swift (CarboCore) et JS (compat.js)
    ios/scripts/build.sh         # IPA -> ios/packages/

Sur GitHub, `.github/workflows/build-ipa.yml` lance les tests puis, s'ils passent, compile l'IPA avec l'image `docker.io/nem0oo/theos`. Sur `main`, l'IPA remplace celle de la release `ios`, qui n'est jamais marquée « latest » : le lien de l'APK reste valable.

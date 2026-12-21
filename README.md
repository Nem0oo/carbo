# Carbo – pression de carbonatation en fût

Appli Android gratuite pour les brasseurs amateurs : elle calcule la pression à mettre sur le fût pour atteindre la carbonatation voulue, puis **sonne quand c'est carbonaté** (ou quand il faut redescendre la pression).

## Télécharger

**https://github.com/julo2nc/carbo/releases/latest/download/Carbo.apk**

Ce lien donne toujours la dernière version. Android 8 et plus.

**iPhone (iOS 16 et plus)** : **https://github.com/Nem0oo/carbo/releases/download/ios/Carbo.ipa**. L'appli n'est pas sur l'App Store : l'IPA s'installe avec Sideloadly, AltStore ou TrollStore (voir [ios/README.md](ios/README.md)).

**Dans le navigateur** (ordinateur ou téléphone, sans installation) : **https://nem0oo.github.io/carbo/**. Sans l'appli, l'alarme passe par un événement Google Agenda.

## Installer

1. Ouvre le lien sur ton téléphone Android et télécharge **Carbo.apk**.
2. Ouvre le fichier. Android demande d'autoriser ton navigateur à installer des applis : accepte.
3. Si Play Protect affiche « Appli non reconnue » : *Plus de détails > Installer quand même*. L'appli n'est pas sur le Play Store, c'est normal.
4. Au premier lancement, **autorise les notifications** (sinon l'alarme ne peut pas s'afficher).
5. Dans *Mes équipements* : décris tes fûts et fermenteurs (diamètre intérieur, volumes), puis touche **Tester l'alarme**.

## Ce qu'elle calcule

- Carbonatation conseillée selon le style, ou la tienne.
- CO2 déjà présent à la mise en fût : fermentation sans ou sous pression (spunding), cold crash ouvert, fermé ou sous CO2, transfert.
- Carbonatation rapide (tu choisis la durée ou la pression) ou lente (pression de service) : pression à régler, durée, puis pression à garder.
- Pression de service et longueur de tuyau de tirage.

Modèle : formule de Zahm & Nagel pour l'équilibre CO2, cinétique du premier ordre pour le temps de carbonatation (fût immobile). Les durées sont des estimations : un facteur de calibration permet de les ajuster à ton matériel.

## Pour les curieux

- `app/src/main/assets/index.html` : interface et calcul.
- `app/src/main/java/nc/carbo/app/` : alarmes Android (exactes, même écran verrouillé, reprogrammées après un redémarrage).
- `.github/workflows/build-apk.yml` : GitHub compile l'APK à chaque modification et le publie dans *Releases*.
- `ios/` : appli iPhone, même page dans une WebView, alarmes en notifications iOS. `.github/workflows/build-ipa.yml` la compile avec Theos et publie l'IPA dans la release `ios`.
- `.github/workflows/pages.yml` : publie la même page sur GitHub Pages à chaque modification.

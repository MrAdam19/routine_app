# routine_app

Application de routines guidées, une étape à la fois — pour les personnes
TDAH et/ou autistes. Voir la spec produit pour les principes de conception
(une seule étape visible, zéro config au premier lancement, aucune notion de
streak brisé, etc.).

## État de la vérification statique

`android/`, `test/widget_test.dart` (le placeholder généré) et le reste du
squelette de plateforme ont été générés ici même via `flutter create
--platforms=android .`, et `flutter analyze` passe sans erreur (0 issue).

Contexte : cette machine tourne en Linux **arm64** (`aarch64`, kernel
Android). Le SDK Flutter *officiellement packagé* (le tarball
`flutter_linux_X.Y.Z-stable.tar.xz`) n'existe qu'en x64 pour Linux — voir
[flutter/flutter#56992](https://github.com/flutter/flutter/issues/56992).
Mais le script de bootstrap du dépôt `flutter/flutter` télécharge un Dart
SDK par architecture hôte détectée (`bin/internal/update_dart_sdk.sh`), et
un binaire `dart-sdk-linux-arm64.zip` existe bel et bien par version
d'engine — un détail non documenté qui n'apparaît pas dans le manifeste
`releases_linux.json` (celui-ci ne décrit que le tarball pré-empaqueté,
x64 uniquement). Résultat : un `git clone --branch <version> flutter/flutter`
suivi de `./bin/flutter --version` bootstrap un toolchain natif arm64
fonctionnel pour la CLI (`create`, `pub get`, `analyze`, et sans doute
`build apk` si un SDK Android est présent — non testé ici, aucun SDK
Android/JDK n'est installé dans cet environnement).

Ce toolchain arm64 est conservé dans `/home/droid/flutter` (voir mémoire de
session). Sur une machine de dev classique, ignore tout ça et utilise
l'installeur officiel :

```bash
# 1. Installer le SDK Flutter officiel si ce n'est pas déjà fait
#    https://docs.flutter.dev/get-started/install

# 2. flutter pub get (déjà fait ici, mais idempotent si tu re-clones ailleurs)
flutter pub get

# 3. Lancer sur un appareil/émulateur connecté
flutter run
```

Il reste à valider `flutter build apk` (nécessite un SDK Android + JDK,
absents de cet environnement) et un test réel sur appareil physique — rien
ne remplace ça avant publication.

## Reporté à une v2 (volontairement absent du MVP)

Widgets d'écran d'accueil, rappels programmés, statistiques d'usage,
thèmes visuels multiples, partage de routines entre utilisateurs.

## Licence

Apache License 2.0 — voir [LICENSE](LICENSE).

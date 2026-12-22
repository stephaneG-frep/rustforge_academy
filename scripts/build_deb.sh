#!/usr/bin/env bash
# Construit le paquet Debian/Ubuntu de RustForge Academy (amd64).
#
#   ./scripts/build_deb.sh
#
# Résultat : build/deb/rustforge-academy_<version>_amd64.deb
# Installation : sudo apt install ./build/deb/rustforge-academy_<version>_amd64.deb
set -euo pipefail

cd "$(dirname "$0")/.."

APP_ID="com.rustforge.rustforge_academy"
PACKAGE="rustforge-academy"
BINARY="rustforge_academy"
VERSION="$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' pubspec.yaml)"
ARCH="amd64"
STAGE="build/deb/${PACKAGE}_${VERSION}_${ARCH}"
OUTPUT="build/deb/${PACKAGE}_${VERSION}_${ARCH}.deb"

echo "==> Compilation Linux (release) de la version ${VERSION}"
flutter build linux --release

echo "==> Préparation de l'arborescence du paquet"
rm -rf "$STAGE" "$OUTPUT"
mkdir -p "$STAGE/DEBIAN" "$STAGE/opt/$PACKAGE" "$STAGE/usr/bin" "$STAGE/usr/share/applications"
cp -r build/linux/x64/release/bundle/. "$STAGE/opt/$PACKAGE/"
ln -s "/opt/$PACKAGE/$BINARY" "$STAGE/usr/bin/$PACKAGE"

# Icônes : celles de l'application Android, aux tailles du thème hicolor.
for size in 48:mdpi 72:hdpi 96:xhdpi 144:xxhdpi 192:xxxhdpi; do
  px="${size%%:*}"
  density="${size##*:}"
  dir="$STAGE/usr/share/icons/hicolor/${px}x${px}/apps"
  mkdir -p "$dir"
  cp "android/app/src/main/res/mipmap-${density}/ic_launcher.png" "$dir/${APP_ID}.png"
done

# Le nom du fichier .desktop doit correspondre à l'identifiant de
# l'application pour que GNOME associe la fenêtre à son icône.
cat > "$STAGE/usr/share/applications/${APP_ID}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=RustForge Academy
GenericName=Apprendre Rust
Comment=Apprendre Rust de zéro à expert, hors ligne
Exec=/usr/bin/${PACKAGE}
Icon=${APP_ID}
Terminal=false
Categories=Education;ComputerScience;
Keywords=rust;programmation;cours;apprendre;
StartupWMClass=${APP_ID}
EOF

# Permissions standard, indépendantes du umask de la machine de compilation.
find "$STAGE" -type d -exec chmod 755 {} +
find "$STAGE" -type f -exec chmod 644 {} +
chmod 755 "$STAGE/opt/$PACKAGE/$BINARY"

INSTALLED_SIZE="$(du -sk "$STAGE" --exclude=DEBIAN | cut -f1)"
cat > "$STAGE/DEBIAN/control" <<EOF
Package: ${PACKAGE}
Version: ${VERSION}
Section: education
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Depends: libc6, libstdc++6, libgtk-3-0, libglib2.0-0
Maintainer: Stephane Gaillet <stephaneG-frep@users.noreply.github.com>
Homepage: https://github.com/stephaneG-frep/rustforge_academy
Description: Apprendre Rust de zéro à expert, hors ligne
 RustForge Academy est un parcours d'apprentissage du langage Rust :
 20 niveaux de cours, des exercices variés, des mini-projets, une
 bibliothèque d'erreurs du compilateur expliquées, des fiches de révision,
 un aide-mémoire et un Playground pédagogique. Tout fonctionne hors ligne ;
 la progression est enregistrée dans ~/.local/share/rustforge_academy.
EOF

echo "==> Construction du paquet"
dpkg-deb --build --root-owner-group "$STAGE" "$OUTPUT"
echo "==> Paquet prêt : $OUTPUT ($(du -h "$OUTPUT" | cut -f1))"

#!/usr/bin/env bash
# Builds the Beyond the Bond x Draggle-Tail Utils Compat jar with plain javac
# (no Gradle needed).
#
# Compile-only dependencies are downloaded into build/deps:
#   - NeoForge 21.1.268 universal jar (net.neoforged.fml.common.Mod)
#   - FancyModLoader 4.0.45 loader jar
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${VERSION:-1.0.0}"
MODID="btb_dtucompatzeo"
DEPS="${DEPS_DIR:-$ROOT/build/deps}"
WORK="$ROOT/build/work"
STAGE="$WORK/stage"
OUT_DIR="${OUT_DIR:-$ROOT/dist}"
JAR_NAME="beyond-the-bond-draggletail-compat-$VERSION.jar"
OUT_JAR="$OUT_DIR/$JAR_NAME"

NF_VER="21.1.268"
FML_VER="4.0.45"
NF_URL="https://maven.neoforged.net/releases/net/neoforged/neoforge/$NF_VER/neoforge-$NF_VER-universal.jar"
FML_URL="https://maven.neoforged.net/releases/net/neoforged/fancymodloader/loader/$FML_VER/loader-$FML_VER.jar"
NF_JAR="$DEPS/neoforge-$NF_VER-universal.jar"
FML_JAR="$DEPS/loader-$FML_VER.jar"

mkdir -p "$DEPS" "$OUT_DIR"
if [ ! -s "$NF_JAR" ]; then
  curl -fsSL --retry 3 -o "$NF_JAR" "$NF_URL"
fi
if [ ! -s "$FML_JAR" ]; then
  curl -fsSL --retry 3 -o "$FML_JAR" "$FML_URL"
fi

rm -rf "$WORK"
mkdir -p "$STAGE" "$OUT_DIR"

# Compile the @Mod entry point against NeoForge + FML.
javac --release 21 \
  -cp "$NF_JAR:$FML_JAR" \
  -d "$STAGE" \
  $(find "$ROOT/src/main/java" -name '*.java')

# Add resources (neoforge.mods.toml + shadowed beyondthebond.mixins.json).
cp -r "$ROOT/src/main/resources/." "$STAGE/"

# Stamp the release version into the staged mods.toml.
sed -i -E "s/^version=\"[^\"]*\"$/version=\"$VERSION\"/" "$STAGE/META-INF/neoforge.mods.toml"

# Manifest metadata.
MANIFEST="$WORK/MANIFEST.MF"
cat > "$MANIFEST" <<EOF
Manifest-Version: 1.0
Implementation-Title: Beyond the Bond x Draggle-Tail Utils Compat
Implementation-Version: $VERSION
EOF

rm -f "$OUT_JAR"
jar --create --file "$OUT_JAR" --manifest "$MANIFEST" -C "$STAGE" .

echo "built $OUT_JAR"
sha256sum "$OUT_JAR"

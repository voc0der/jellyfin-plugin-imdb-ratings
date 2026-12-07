#!/usr/bin/env bash
# Builds the installable archive: the plugin's assembly and its meta.json, in the single
# top-level folder Jellyfin's installer extracts into the plugins directory. Jellyfin's own
# assemblies are compile-time references and must not ship. The tests run first, so an
# archive is never built from code that fails them.
#
# VERSION may be overridden by CI: VERSION=1.0.0.1 ./build.sh
# BUILD_TAG, when set, is written to BUILD_TAG.txt in the archive (develop builds).
#
# The release workflow in voc0der/jellyfin-plugins runs this on every pull request and
# release, and publishes the one archive it leaves in artifacts/.
set -euo pipefail

cd "$(dirname "$0")"

PROJECT="Jellyfin.Plugin.ImdbRatings.csproj"
TESTS="tests/Jellyfin.Plugin.ImdbRatings.Tests/Jellyfin.Plugin.ImdbRatings.Tests.csproj"
ARCHIVE_PREFIX="IMDb_Ratings"
OUT="artifacts"

property() {
    grep -oP "(?<=<$1>)[^<]+" "$PROJECT" | head -1 || true
}

ASSEMBLY="$(basename "$PROJECT" .csproj).dll"
FRAMEWORK="$(property TargetFramework)"
ABI="$(property JellyfinTargetAbi)"
VERSION="${VERSION:-$(property Version)}"
VERSION="${VERSION:-1.0.0.0}"

if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "ERROR: VERSION must have four numeric parts, got '$VERSION'." >&2
    exit 1
fi
if [ -z "$ABI" ]; then
    echo "ERROR: $PROJECT does not declare <JellyfinTargetAbi>." >&2
    exit 1
fi

rm -rf "$OUT"
mkdir -p "$OUT"

dotnet test "$TESTS" --configuration Release --nologo -v q

dotnet build "$PROJECT" --configuration Release --nologo -v q \
    -p:Version="$VERSION" -p:AssemblyVersion="$VERSION" -p:FileVersion="$VERSION"

folder="${ARCHIVE_PREFIX}_${VERSION}"
staging="$OUT/staging/$folder"
mkdir -p "$staging"
cp "bin/Release/$FRAMEWORK/$ASSEMBLY" "$staging/"

# What Jellyfin reads when the plugin is installed by hand. The description is the
# catalogue entry's, so the two cannot disagree; the version and ABI are this build's.
jq --arg version "$VERSION" --arg abi "$ABI" --arg timestamp "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    '.[0] | {guid, name, overview, description, owner, category,
             version: $version, targetAbi: $abi, timestamp: $timestamp,
             status: "Active", autoUpdate: true, imagePath: ""}' \
    manifest.json > "$staging/meta.json"

if [ -n "${BUILD_TAG:-}" ]; then
    echo "$BUILD_TAG" > "$staging/BUILD_TAG.txt"
fi

(cd "$OUT/staging" && zip -qr "../${folder}.zip" "$folder")
rm -rf "$OUT/staging"

echo
echo "==> $OUT/${folder}.zip (targetAbi $ABI)"
unzip -l "$OUT/${folder}.zip" | sed 's/^/    /'

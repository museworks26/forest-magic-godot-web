#!/usr/bin/env bash
# Fetch the CC0 binary assets that are intentionally not stored in this repo.
# Sources and licenses are documented in ASSETS.md.
set -euo pipefail
cd "$(dirname "$0")/.."

ADV="https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/672074b73ba276876a19e8816ecdc5241817ab47/addons/kaykit_character_pack_adventures"
SKE="https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0/15b62b9bad122f72926c10fb14d622c73819fa54/addons/kaykit_character_pack_skeletons"

mkdir -p game/assets/characters game/assets/enemies game/assets/nature game/assets/weapons

curl -fsSL "$ADV/Characters/gltf/Knight.glb" -o game/assets/characters/Knight.glb
curl -fsSL "$SKE/Characters/gltf/Skeleton_Minion.glb" -o game/assets/enemies/Skeleton_Minion.glb
curl -fsSL "$ADV/Assets/gltf/sword_1handed.bin" -o game/assets/weapons/sword_1handed.bin
curl -fsSL "$ADV/Assets/gltf/knight_texture.png" -o game/assets/weapons/knight_texture.png

# Kenney Nature Kit 2.1 (CC0). The old pinned media URL
# (kenney.nl/media/pages/assets/nature-kit/37ac38a37b-.../kenney_nature-kit.zip)
# is dead: it now 302-redirects to the asset's HTML page, so curl -f fails
# with 403. Kenney's site now hands out a signed, expiring download URL via
# its download-link endpoint, which requires the session cookies set by the
# asset page plus an XHR header. The zip bytes are unchanged, so the pinned
# SHA-256 below still verifies.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
ASSET_PAGE="https://kenney.nl/assets/nature-kit"

curl -fsSL -A "$UA" -c "$tmp/cookies.txt" "$ASSET_PAGE" -o "$tmp/nature-kit.html"
DLID="$(grep -oE "data-download-id='[0-9a-f]+'" "$tmp/nature-kit.html" | head -n 1 | sed "s/^data-download-id='//; s/'$//")"
if [ -z "$DLID" ]; then echo "could not find download id on $ASSET_PAGE" >&2; exit 1; fi

DLJSON="$(curl -fsSL -A "$UA" -b "$tmp/cookies.txt" \
  -H "X-Requested-With: XMLHttpRequest" -H "Referer: $ASSET_PAGE" \
  "https://kenney.nl/download-link/$DLID")"
# JSON looks like: {"url":"https:\/\/kenney.nl\/download\/...?expires=..."}
DLURL="$(printf '%s' "$DLJSON" | sed -n 's/.*"url":"\([^"]*\)".*/\1/p' | sed 's/\\//g')"
if [ -z "$DLURL" ]; then echo "could not obtain signed download URL" >&2; exit 1; fi

curl -fsSL -A "$UA" -b "$tmp/cookies.txt" "$DLURL" -o "$tmp/nature.zip"
echo "fa7974a0d342bfe63c38664ba9f8ec1a4aab8ea25f099bdc56870e33588c4d9d  $tmp/nature.zip" | sha256sum -c -
unzip -q "$tmp/nature.zip" -d "$tmp/nature"

for name in flower_purpleA flower_redA flower_yellowA grass_large log \
  mushroom_red mushroom_redGroup mushroom_tan plant_bush plant_bushLarge \
  rock_largeA rock_smallA rock_smallTopA stone_smallA stump_round \
  tree_default tree_detailed tree_fat tree_oak tree_pineTallA; do
  src="$(find "$tmp/nature" -name "$name.glb" -print -quit)"
  if [ -z "$src" ]; then echo "missing nature asset: $name.glb" >&2; exit 1; fi
  cp "$src" "game/assets/nature/$name.glb"
done

echo "assets fetched:"
find game/assets -type f ! -name '*.import' | sort

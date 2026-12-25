#!/system/bin/sh
REPO="dmk6091/piko-module"
TAG="release"
CURL=/system/bin/curl
KSUD=/data/adb/ksud
[ -x "$KSUD" ] || KSUD=/data/adb/ksu/bin/ksud
TMP="/data/local/tmp/pikopack.$$"
mkdir -p "$TMP"

echo ""
echo "== Piko Pack: installing all app modules =="
echo "Fetching asset list from $REPO [$TAG] ..."
API="https://api.github.com/repos/$REPO/releases/tags/$TAG"
URLS=$("$CURL" -sL -m 60 "$API" | grep -o '"browser_download_url": *"[^"]*\.zip"' | sed 's/.*"\(https[^"]*\)".*/\1/')
if [ -z "$URLS" ]; then
  echo "! Could not read release assets (check internet). Aborting."
  rm -rf "$TMP"; exit 1
fi

ok=0; fail=0
for u in $URLS; do
  name=$(basename "$u")
  case "$name" in *pikopack*) continue ;; esac
  f="$TMP/$name"
  echo ""
  echo "-> $name"
  echo "   downloading ..."
  if ! "$CURL" -sL -m 1800 -o "$f" "$u"; then
    echo "   ! download failed"; fail=$((fail+1)); continue
  fi
  echo "   installing ..."
  if "$KSUD" module install "$f"; then
    ok=$((ok+1))
  else
    echo "   ! install failed"; fail=$((fail+1))
  fi
  rm -f "$f"
done
rm -rf "$TMP"
echo ""
echo "== Done: $ok installed, $fail failed =="
echo "Reboot to finish activating the modules."

#!/usr/bin/env bash
# Shows whether everything in this Rex setup is up to date. With --apply, updates it.
#   ./update.sh          check only, changes nothing
#   ./update.sh --apply  update what's out of date, then check and reload the Rex config
# Plugins from GitHub are amber's (setup.lua). amber and leaf come from Homebrew, so `brew upgrade` covers those two as well.
set -uo pipefail

APPLY=0
case "${1:-}" in
  --apply) APPLY=1 ;;
  "" | --check) ;;
  -h | --help) sed -n '2,5s/^# \{0,1\}//p' "$0"; exit 0 ;;
  *) echo "unknown option: $1 (--apply or --help)" >&2; exit 2 ;;
esac

REX_DIR="$(cd "$(dirname "$0")" && pwd)"
NEOREX_HOME="$HOME/.local/share/neorex"
NEOREX_MARK="$NEOREX_HOME/.installed-version"   # the release tag this script last built and installed
NEOREX_SRC="$HOME/.local/src/neorex"             # a clone: release tags are built from source, with patches/neorex applied
PEEK_APP="/Applications/Peek.app"
PEEK_BIN="$HOME/.local/bin/peek"
PEEK_TEAM="UNCPWCR979"   # Apple Developer ID team that signed the Peek.app first installed; updates must match
# The last Peek release found ad-hoc signed (not notarized). It is skipped until a newer release comes out.
PEEK_SKIP="${XDG_STATE_HOME:-$HOME/.local/state}/rex-update/peek-unsigned"
REX_BIN="$(command -v rex || true)"
[ -n "$REX_BIN" ] || REX_BIN="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"

for c in amber gh git brew shasum; do
  command -v "$c" >/dev/null 2>&1 || { echo "required command missing: $c" >&2; exit 1; }
done

latest_tag() { gh release view -R "$1" --json tagName --jq .tagName 2>/dev/null || true; }
# The SHA-256 GitHub recorded when a release asset was uploaded: asset_sha <repo> <tag> <asset name>
asset_sha() { gh release view -R "$1" "$2" --json assets --jq ".assets[] | select(.name == \"$3\") | .digest" 2>/dev/null | sed 's/^sha256://'; }
team_id() { codesign -dv "$1" 2>&1 | sed -n 's/^TeamIdentifier=//p'; }
# Applies patches/neorex/*.patch to the neorex checkout. One already in the release is skipped and reported.
neorex_patches() {
  local p failed=0
  for p in "$REX_DIR"/patches/neorex/*.patch; do
    [ -e "$p" ] || continue
    if git -C "$NEOREX_SRC" apply --check "$p" 2>/dev/null; then
      git -C "$NEOREX_SRC" apply "$p" && echo "  · patch applied: $(basename "$p")"
    elif git -C "$NEOREX_SRC" apply --check -R "$p" 2>/dev/null; then
      echo "  · patch is now in this release, delete it from patches/neorex/: $(basename "$p")"
    else
      echo "  ✗ patch did not apply: $(basename "$p")"; failed=1
    fi
  done
  return $failed
}
strip_v() { echo "${1#v}"; }

TODO=""
SKIPPED=""
PLUGINS_FAILED=0
in_todo() { case " $TODO " in *" $1 "*) return 0 ;; esac; return 1; }
report() { # name installed latest [why the latest is skipped]
  local name=$1 cur=${2:-} new=${3:-} skip=${4:-} st
  [ -n "$cur" ] || cur="?"
  [ -n "$new" ] || new="?"
  if [ "$new" = "?" ]; then st="unknown (could not read the latest version)"
  elif [ "$cur" = "?" ]; then st="unknown (could not read the installed version, will reinstall)"; TODO="$TODO $name"
  elif [ "$cur" = "$new" ]; then st="up to date"
  elif [ -n "$skip" ]; then st="$skip"; SKIPPED="$SKIPPED $name"
  else st="UPDATE AVAILABLE"; TODO="$TODO $name"; fi
  printf "%-12s %-12s %-12s %s\n" "$name" "$cur" "$new" "$st"
}

echo "Checking…"
echo
printf "%-12s %-12s %-12s %s\n" "program" "installed" "latest" "status"

report amber "$(strip_v "$(amber --version 2>/dev/null | awk '{print $NF}')")" "$(strip_v "$(latest_tag rawnly/amber)")"

leaf_tag=$(latest_tag DeepanshuMishraa/leaf)
report leaf "$(leaf version 2>/dev/null | awk '{print $2}')" "$(strip_v "$leaf_tag")"

# neorex: its latest release tag, built with Zig plus patches/neorex. Compare the tag installed with the latest release.
git -C "$NEOREX_SRC" fetch -q --tags origin 2>/dev/null
neorex_tag=$(latest_tag alexrlocke/neorex)
report neorex "$(cat "$NEOREX_MARK" 2>/dev/null)" "$neorex_tag"

peek_tag=$(latest_tag terryops/peek)
peek_skip=""
[ -n "$peek_tag" ] && [ "$peek_tag" = "$(cat "$PEEK_SKIP" 2>/dev/null)" ] && peek_skip="skipped: unsigned release (terryops/peek#1)"
report peek "$(plutil -extract CFBundleShortVersionString raw "$PEEK_APP/Contents/Info.plist" 2>/dev/null)" "$(strip_v "$peek_tag")" "$peek_skip"

echo
echo "amber plugins"
if ! plugins=$(amber outdated --plain 2>&1); then PLUGINS_FAILED=1; fi
echo "$plugins"
case "$plugins" in *↑*) TODO="$TODO plugins" ;; esac

echo
[ "$PLUGINS_FAILED" -eq 0 ] || echo "✗ amber could not check some plugins (above). For details: amber doctor"
if [ -z "${TODO// /}" ]; then
  [ "$PLUGINS_FAILED" -eq 0 ] || exit 1
  if [ -z "${SKIPPED// /}" ]; then echo "All up to date."; else echo "Nothing to update (skipped:$SKIPPED)."; fi
  exit 0
fi
if [ "$APPLY" -eq 0 ]; then echo "To update: $0 --apply"; exit 0; fi

FAILED=""
fail() { echo "  ✗ $1: $2"; FAILED="$FAILED $1"; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if in_todo leaf; then
  echo "→ leaf"
  if brew upgrade deepanshumishraa/tap/leaf; then
    if [ "$(leaf version | awk '{print $2}')" = "$(strip_v "$leaf_tag")" ]; then
      leaf agent setup --yes >/dev/null && echo "  ✓ leaf $(leaf version | awk '{print $2}'), hooks and skills refreshed (the Rex plugin updates itself)"
    else
      echo "  ! the Homebrew tap may not have $leaf_tag yet; try again later"
    fi
  else fail leaf "brew upgrade failed"; fi
fi

if in_todo neorex; then
  echo "→ neorex"
  # Builds the latest release tag plus our fixes in patches/neorex/ (not upstream yet), on a local "build" branch.
  # Same flags as neorex's release workflow. --prefix keeps the release layout: bin/neorex, share/neorex/runtime.
  if ! command -v zig >/dev/null 2>&1; then fail neorex "zig is missing (brew install zig)"
  elif ! git -C "$NEOREX_SRC" checkout -q -f -B build "refs/tags/$neorex_tag"; then fail neorex "could not check out the $neorex_tag tag"
  elif ! neorex_patches; then fail neorex "a patch does not fit $neorex_tag, needs a manual look"
  elif ! (cd "$NEOREX_SRC" && zig build -Doptimize=ReleaseSafe -Dstrip --prefix "$NEOREX_HOME"); then fail neorex "zig build failed"
  else
    echo "$neorex_tag" > "$NEOREX_MARK"
    ln -sfn "$NEOREX_HOME/bin/neorex" "$HOME/.local/bin/neorex"
    echo "  ✓ neorex $neorex_tag + local patches (zig $(zig version))"
  fi
fi

if in_todo peek; then
  echo "→ peek"
  # Releases stopped shipping SHA256SUMS.txt (1.4.x), so the zip is checked against GitHub's own digest.
  zip="$tmp/Peek-arm64.zip"
  want_sha=$(asset_sha terryops/peek "$peek_tag" Peek-arm64.zip)
  if [ "$(uname -m)" != "arm64" ]; then fail peek "this script installs only the Apple Silicon build"
  elif [ -z "$want_sha" ]; then fail peek "GitHub gives no SHA-256 for Peek-arm64.zip in this release"
  elif ! gh release download -R terryops/peek "$peek_tag" --pattern Peek-arm64.zip --dir "$tmp"; then fail peek "download failed"
  elif [ "$(shasum -a 256 "$zip" | awk '{print $1}')" != "$want_sha" ]; then fail peek "SHA-256 does not match the one GitHub recorded"
  elif ! ditto -x -k "$zip" "$tmp/peek"; then fail peek "could not unzip"
  elif ! spctl -a "$tmp/peek/Peek.app" >/dev/null 2>&1; then
    # 1.4.4 and later are ad-hoc signed (upstream issue #1). Note the tag and skip it.
    if [ "$(codesign -dv "$tmp/peek/Peek.app" 2>&1 | sed -n 's/^Signature=//p')" = adhoc ]; then
      mkdir -p "$(dirname "$PEEK_SKIP")" && echo "$peek_tag" > "$PEEK_SKIP"
      echo "  ! peek $(strip_v "$peek_tag") not installed: no Developer ID signature and no Apple notarization (ad-hoc, terryops/peek#1)."
      echo "    The installed version stays. This release will be skipped; the next newer release is tried again."
    else fail peek "could not verify Apple notarization (spctl rejected it)"; fi
  elif [ "$(team_id "$tmp/peek/Peek.app")" != "$PEEK_TEAM" ]; then fail peek "the app was signed by a different developer ($(team_id "$tmp/peek/Peek.app"), expected $PEEK_TEAM)"
  else
    was_running=0; pgrep -x Peek >/dev/null && was_running=1
    "$PEEK_BIN" --quit >/dev/null 2>&1 || true
    rm -rf "$PEEK_APP" && ditto "$tmp/peek/Peek.app" "$PEEK_APP" && ln -sfn "$PEEK_APP/Contents/MacOS/Peek" "$PEEK_BIN"
    [ "$was_running" -eq 1 ] && open -g "$PEEK_APP"
    echo "  ✓ peek $(strip_v "$peek_tag") (SHA-256, notarization and developer identity verified)"
  fi
fi

if in_todo amber; then
  echo "→ amber"
  if brew upgrade rawnly/amber/amber-rex; then echo "  ✓ $(amber --version)"
  else fail amber "brew upgrade failed"; fi
fi

if in_todo plugins; then
  echo "→ amber eklentileri"
  amber update --plain || fail plugins "amber update failed"
fi

echo
echo "Checking the Rex config…"
if REX_CONFIG="$REX_DIR/init.lua" "$REX_BIN" config check >/dev/null; then
  "$REX_BIN" config reload >/dev/null && echo "  ✓ config check passed, Rex config reloaded"
else
  echo "  ✗ config check failed. For details: rex config check"; FAILED="$FAILED config"
fi

echo
echo "Note: update the version numbers in README.md, then copy the changed files to the repo: chezmoi -S ~/.config/rex/dev-environment re-add ~/.config/rex"
[ -z "${FAILED// /}" ] || { echo "Failed:$FAILED"; exit 1; }

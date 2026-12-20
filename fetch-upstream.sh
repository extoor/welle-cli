#!/bin/sh
# Fetches the welle.io release of upstream.env into ./src (git-ignored), checks the pinned commit and that the
# upstream files copied into upstream/ (license, upstream Dockerfile) are unchanged.
# Usage: ./fetch-upstream.sh
set -eu
cd "$(dirname "$0")"
# shellcheck source=upstream.env
. ./upstream.env
case "$WELLE_VERSION" in *[!0-9.]* | '') echo "bad WELLE_VERSION '$WELLE_VERSION'" >&2; exit 1 ;; esac
case "$WELLE_COMMIT" in *[!0-9a-f]* | '') echo "bad WELLE_COMMIT '$WELLE_COMMIT'" >&2; exit 1 ;; esac
rm -rf src
git -c advice.detachedHead=false clone --quiet --depth 1 --branch "v$WELLE_VERSION" \
  https://github.com/AlbrechtL/welle.io.git src
got=$(git -C src rev-parse HEAD)
if [ "$got" != "$WELLE_COMMIT" ]; then
  echo "tag v$WELLE_VERSION is commit $got, expected $WELLE_COMMIT (upstream.env)" >&2
  exit 1
fi
rc=0
for f in COPYING Dockerfile; do
  if ! cmp -s "src/$f" "upstream/$f"; then
    echo "upstream $f of $WELLE_VERSION differs from upstream/$f: compare, port the change, then cp src/$f upstream/" >&2
    diff -u "upstream/$f" "src/$f" >&2 || true
    rc=1
  fi
done
[ "$rc" = 0 ] || exit 1
echo "upstream welle.io $WELLE_VERSION ($WELLE_COMMIT) in ./src"

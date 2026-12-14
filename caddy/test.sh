#!/bin/sh
# Checks a Caddy image built from this folder: it runs, and has the cluster storage module, layer4 and the DNS
# providers given.
#
#   caddy/test.sh IMAGE [DNS_PROVIDER...]
set -eu
image=$1
shift
modules=$(docker run --rm "$image" caddy list-modules --skip-standard)
fail=0
for m in caddy.storage.uncloud layer4 "$@"; do
  case "$m" in caddy.* | layer4) want=$m ;; *) want=dns.providers.$m ;; esac
  if printf '%s\n' "$modules" | grep -Fxq "$want"; then echo "ok   $want"; else echo "MISSING  $want"; fail=1; fi
done
docker run --rm "$image" caddy version
exit $fail

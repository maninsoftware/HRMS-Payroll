#!/bin/bash
set +e
echo "=== registry name sweep"
for repo in karyadata/finora-ai-service karyadata/finora finora/finora mfinora/finora-ai-service karyadata/finora-ai karyadata/vanna karyadata/app karyadata/api; do
  T=$(curl -sk -m 12 "https://ghcr.io/token?scope=repository:$repo:pull" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("token","")[:40])' 2>/dev/null)
  S=$(curl -sk -m 12 -o /tmp/m.json -w '%{http_code}' -H "Authorization: Bearer $T" -H 'Accept: application/vnd.oci.image.index.v1+json,application/vnd.docker.distribution.manifest.list.v2+json,application/vnd.docker.distribution.manifest.v2+json' "https://ghcr.io/v2/$repo/manifests/latest")
  echo "ghcr $repo token=${T:0:12} manifest=$S $(head -c 120 /tmp/m.json | tr '\n' ' ')"
  L=$(curl -sk -m 12 -o /tmp/l.json -w '%{http_code}' -H "Authorization: Bearer $T" "https://ghcr.io/v2/$repo/tags/list"); echo "   tags=$L $(head -c 200 /tmp/l.json | tr '\n' ' ')"
done
echo "=== dockerhub sweep"
for repo in karyadata/finora-ai-service finora/finora karyadata/finora; do
  echo "-- $repo"; curl -sk -m 15 "https://hub.docker.com/v2/repositories/$repo/" | head -c 250; echo
done
echo "=== docker pull attempts"
for img in ghcr.io/karyadata/finora-ai-service:latest docker.io/karyadata/finora-ai-service:latest; do
  timeout 90 docker pull "$img" >/tmp/pull.log 2>&1; echo "$img rc=$? $(tail -2 /tmp/pull.log | tr '\n' ' ')"
  docker inspect --format '{{json .Config.Env}}' "$img" 2>/dev/null | head -c 600; echo
done
echo "=== anthropic api reachable from runner"
curl -sk -m 20 -X POST "https://api.anthropic.com/v1/messages" -H 'x-api-key: sk-ant-invalid-test' -H 'anthropic-version: 2023-06-01' -H 'content-type: application/json' -d '{"model":"claude-sonnet-4-5","max_tokens":8,"messages":[{"role":"user","content":"PING-KILO-JOHON-19272"}]}' -w '\n[%{http_code}]\n' | head -c 400

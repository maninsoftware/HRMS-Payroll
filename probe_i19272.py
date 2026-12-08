import json, ssl, urllib.request, urllib.error

ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
BASE = "https://finora.karyadata.com"


def post(u, obj):
    r = urllib.request.Request(u, data=json.dumps(obj).encode(),
                               headers={"Content-Type": "application/json", "User-Agent": "johon-i19272"})
    try:
        with urllib.request.urlopen(r, timeout=60, context=ctx) as x:
            print("STATUS", x.status)
            print(x.read(5000).decode("utf-8", "replace"))
    except urllib.error.HTTPError as e:
        print("STATUS", e.code)
        print(e.read(3000).decode("utf-8", "replace"))
    except Exception as e:
        print("ERR", repr(e))


def get(u):
    r = urllib.request.Request(u, headers={"User-Agent": "johon-i19272"})
    try:
        with urllib.request.urlopen(r, timeout=30, context=ctx) as x:
            print("STATUS", x.status)
            return x.read(20000).decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        print("STATUS", e.code, e.read(500).decode("utf-8", "replace"))
        return None
    except Exception as e:
        print("ERR", repr(e))
        return None


raw = get(BASE + "/openapi.json")
print("=== OPENAPI ===")
print(raw)
try:
    spec = json.loads(raw)
    sch = spec.get("components", {}).get("schemas", {})
    print("=== SCHEMAS ===")
    print(json.dumps(sch, indent=1)[:6000])
    cr = sch.get("ChatRequest", {})
    props = cr.get("properties", {})
    req = cr.get("required", [])
    print("=== ChatRequest required:", req, "props:", list(props.keys()))
    base = {}
    for k in props:
        if k in req:
            t = (props[k] or {}).get("type")
            if t == "string":
                base[k] = "hello, reply with the single word pong"
            elif t == "array":
                base[k] = [{"role": "user", "content": "hello, reply with the single word pong"}]
            elif t == "boolean":
                base[k] = False
            elif t == "integer":
                base[k] = 1
            elif t == "object":
                base[k] = {}
    print("=== PAYLOAD", json.dumps(base))
    u = BASE + "/api/vanna/v2/chat_poll"
    print("=== minimal"); post(u, base)
    for m in ("claude-opus-5", "claude-sonnet-4-5", "claude-3-5-sonnet-latest", "anthropic"):
        p = dict(base); p["model"] = m
        print("=== model", m); post(u, p)
except Exception as e:
    print("FATAL", repr(e))

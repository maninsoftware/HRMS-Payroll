import socket,struct
HOST='145.223.18.198'; PORT=5432
def startup(user,db='postgres',sslprobe=False):
    params=b'user\x00'+user.encode()+b'\0database\x00'+db.encode()+b'\0\x00'
    msg=struct.pack('!ii',8+len(params)+4,0x00030000)+params
    try:
        s=socket.create_connection((HOST,PORT),timeout=6)
    except Exception as e:
        return 'connect-err %r'%e
    if sslprobe:
        s.sendall(struct.pack('!ii',8,0x04D2162F)); d=s.recv(4)
    s.sendall(msg); d=s.recv(4096); s.close()
    if not d: return 'empty'
    t=d[0:1].decode('latin1'); return (t, repr(d[1:160]))
for u in ['postgres','vanna','finora','karyadata','admin','finora_app']:
    print(u,'plain',startup(u))
print('ssl',startup('postgres',sslprobe=True))

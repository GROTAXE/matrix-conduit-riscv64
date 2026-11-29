import os
import json
import time
import signal
import secrets
import pathlib
import tempfile
import subprocess
import urllib.request
import urllib.error
import urllib.parse

ROOT = pathlib.Path(tempfile.mkdtemp(prefix="conduit-test-"))
DB = ROOT / "database"
DB.mkdir()

CONFIG = ROOT / "conduit.toml"
LOG = ROOT / "server.log"

BASE = "http://127.0.0.1:18008"
API = "/_matrix/client/v3"
SERVER = "conduit-test.invalid"

PASSWORD = secrets.token_hex(16)
REG_TOKEN = secrets.token_hex(16)

CONFIG.write_text(f"""
[global]
server_name = "{SERVER}"
database_backend = "rocksdb"
database_path = "{DB}"
address = "127.0.0.1"
port = 18008
allow_registration = true
registration_token = "{REG_TOKEN}"
allow_federation = false
allow_check_for_updates = false
trusted_servers = []
db_cache_capacity_mb = 64.0
""")

proc = None
passed = 0

opener = urllib.request.build_opener(
    urllib.request.ProxyHandler({})
)

def check(name, condition):
    global passed
    if not condition:
        raise RuntimeError(f"FAILED: {name}")
    passed += 1
    print(f"PASS: {name}", flush=True)

def request(method, path, body=None, token=None):
    headers = {"Content-Type": "application/json"}

    if token:
        headers["Authorization"] = f"Bearer {token}"

    data = None if body is None else json.dumps(body).encode()

    req = urllib.request.Request(
        BASE + path,
        data=data,
        headers=headers,
        method=method
    )

    try:
        with opener.open(req, timeout=30) as response:
            return response.status, json.loads(response.read())
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read())

def api(method, path, body=None, token=None):
    status, result = request(method, path, body, token)
    if status != 200:
        raise RuntimeError(
            f"{method} {path}: HTTP {status}, "
            f"{result.get('errcode', 'unknown')}"
        )
    return result

def start():
    global proc

    env = {
        "PATH": "/usr/local/bin:/usr/bin:/bin",
        "HOME": str(ROOT),
        "CONDUIT_CONFIG": str(CONFIG),
        "RUST_BACKTRACE": "1"
    }

    with LOG.open("a") as log:
        proc = subprocess.Popen(
            ["/opt/conduit"],
            env=env,
            cwd=ROOT,
            stdout=log,
            stderr=subprocess.STDOUT
        )

    for _ in range(120):
        if proc.poll() is not None:
            raise RuntimeError(
                f"Server exited: {proc.returncode}"
            )

        try:
            status, result = request(
                "GET", "/_matrix/client/versions"
            )
            if status == 200 and result.get("versions"):
                return result
        except (OSError, ValueError):
            pass

        time.sleep(1)

    raise RuntimeError("Server startup timeout")

def stop():
    global proc

    if proc is None:
        return

    if proc.poll() is None:
        proc.send_signal(signal.SIGTERM)
        try:
            proc.wait(timeout=30)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()
            raise RuntimeError("Server shutdown timeout")

    print(f"Server exit code: {proc.returncode}", flush=True)
    proc = None

def register(username):
    body = {
        "username": username,
        "password": PASSWORD
    }

    status, challenge = request(
        "POST", API + "/register", body
    )

    if status == 401:
        body["auth"] = {
            "type": "m.login.registration_token",
            "token": REG_TOKEN,
            "session": challenge["session"]
        }

        return api("POST", API + "/register", body)

    if status == 200:
        return challenge

    raise RuntimeError(f"Registration failed: HTTP {status}")

def login(username):
    return api("POST", API + "/login", {
        "type": "m.login.password",
        "identifier": {
            "type": "m.id.user",
            "user": username
        },
        "password": PASSWORD
    })

def quote(value):
    return urllib.parse.quote(value, safe="")

try:
    versions = start()

    check("FT-01 Server startup", proc.poll() is None)
    check("FT-02 RocksDB initialization", any(DB.iterdir()))
    check("FT-03 Matrix Client API", bool(versions["versions"]))

    print("Matrix versions:", versions["versions"])

    alice = register("alice")
    bob = register("bob")

    check("FT-04 User registration",
          alice["user_id"] == f"@alice:{SERVER}" and
          bob["user_id"] == f"@bob:{SERVER}")

    alice_login = login("alice")
    bob_login = login("bob")

    A = alice_login["access_token"]
    B = bob_login["access_token"]

    check("FT-05 Password authentication", bool(A and B))

    who = api("GET", API + "/account/whoami", token=A)

    check("FT-06 Access token validation",
          who["user_id"] == alice["user_id"])

    room = api("POST", API + "/createRoom", {
        "name": "GROTAXE Release Validation",
        "preset": "private_chat"
    }, A)

    room_id = room["room_id"]
    room_path = API + "/rooms/" + quote(room_id)

    check("FT-07 Room creation", bool(room_id))

    api("POST", room_path + "/invite", {
        "user_id": bob["user_id"]
    }, A)

    check("FT-08 User invitation", True)

    joined = api(
        "POST",
        API + "/join/" + quote(room_id),
        {},
        B
    )

    check("FT-09 Room join",
          joined["room_id"] == room_id)

    sync_before = api(
        "GET", API + "/sync?timeout=0", token=B
    )

    text = "GROTAXE RISC-V release validation"

    sent = api(
        "PUT",
        room_path + "/send/m.room.message/validation001",
        {"msgtype": "m.text", "body": text},
        A
    )

    event_id = sent["event_id"]

    check("FT-10 Message sending", bool(event_id))

    event_path = room_path + "/event/" + quote(event_id)

    received = api("GET", event_path, token=B)

    check("FT-11 Message retrieval",
          received["content"]["body"] == text)

    sync_after = api(
        "GET",
        API + "/sync?" + urllib.parse.urlencode({
            "timeout": 5000,
            "since": sync_before["next_batch"]
        }),
        token=B
    )

    events = sync_after.get("rooms", {}).get(
        "join", {}
    ).get(room_id, {}).get("timeline", {}).get("events", [])

    check("FT-12 Matrix Sync API",
          any(e.get("event_id") == event_id for e in events))

    stop()
    start()

    check("FT-13 Server restart", proc.poll() is None)

    bob_after = login("bob")

    persisted = api(
        "GET", event_path,
        token=bob_after["access_token"]
    )

    check("FT-14 Database persistence",
          persisted["content"]["body"] == text)

    stop()

    print(f"FUNCTIONAL TEST SUMMARY: {passed}/14 PASS")

except Exception:
    if LOG.exists():
        print("========== SERVER LOG TAIL ==========")
        print("\n".join(LOG.read_text().splitlines()[-40:]))
    raise

finally:
    if proc is not None:
        stop()

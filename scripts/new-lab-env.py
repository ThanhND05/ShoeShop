from pathlib import Path
import base64
import os
import secrets

target = Path(".env")
content = "\n".join([
    "PUBLIC_ORIGIN=http://192.168.40.100:8080",
    "DB_USERNAME=shoeshop",
    "DB_PASSWORD=" + secrets.token_hex(24),
    "MYSQL_ROOT_PASSWORD=" + secrets.token_hex(24),
    "JWT_BASE64_SECRET=" + base64.b64encode(secrets.token_bytes(64)).decode(),
    "BOOTSTRAP_ADMIN_PASSWORD=Lab!Aa1_" + secrets.token_hex(16),
    "COOKIE_SECURE=false",
    "",
])
fd = os.open(target, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as stream:
    stream.write(content)
print("Created .env with generated credentials; edit PUBLIC_ORIGIN if needed.")

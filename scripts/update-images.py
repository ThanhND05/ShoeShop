from pathlib import Path
import re
import sys

if len(sys.argv) != 2 or not re.fullmatch(r"[a-f0-9]{40}", sys.argv[1]):
    raise SystemExit("Expected the full lowercase source commit SHA")
target = Path("gitops/environments/local/images.yaml")
target.parent.mkdir(parents=True, exist_ok=True)
target.write_text("imageTag: sha-" + sys.argv[1] + "\n", encoding="utf-8")
print("Updated local desired image tag")

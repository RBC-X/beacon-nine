"""Convert every model XML in tools/src to a binary .rbxm with Rojo, then read
the binary back to XML to prove it parses."""
import glob
import json
import os
import shutil
import subprocess
import sys
import tempfile

ROJO = "/tmp/rojo/rojo"
SRC = "tools/src"
OUT = "assets/models"
os.makedirs(OUT, exist_ok=True)

files = sorted(glob.glob(os.path.join(SRC, "*.rbxmx")))
if not files:
    sys.exit("no source models found")
failed = []
for path in files:
    name = os.path.splitext(os.path.basename(path))[0]
    out = os.path.join(OUT, name + ".rbxm")
    tmp = tempfile.mkdtemp()
    shutil.copy(path, os.path.join(tmp, "model.rbxmx"))
    with open(os.path.join(tmp, "default.project.json"), "w") as f:
        json.dump({"name": name, "tree": {"$path": "model.rbxmx"}}, f)
    r = subprocess.run([ROJO, "build", tmp, "-o", os.path.abspath(out)],
                       capture_output=True, text=True)
    if r.returncode != 0:
        failed.append((name, r.stderr.strip().splitlines()[-1:]))
        continue
    # read back: binary -> xml, proves the .rbxm is valid Roblox data
    back = tempfile.mkdtemp()
    shutil.copy(out, os.path.join(back, "model.rbxm"))
    with open(os.path.join(back, "default.project.json"), "w") as f:
        json.dump({"name": name, "tree": {"$path": "model.rbxm"}}, f)
    chk = subprocess.run([ROJO, "build", back, "-o", os.path.join(back, "back.rbxmx")],
                         capture_output=True, text=True)
    ok = chk.returncode == 0 and os.path.getsize(os.path.join(back, "back.rbxmx")) > 200
    print(f"{name:32s} {os.path.getsize(out):7d} bytes  reread={'ok' if ok else 'FAIL'}")
    if not ok:
        failed.append((name, chk.stderr.strip().splitlines()[-1:]))
    shutil.rmtree(tmp, ignore_errors=True)
    shutil.rmtree(back, ignore_errors=True)

if failed:
    print("\nFAILURES:")
    for n, e in failed:
        print(" ", n, e)
    sys.exit(1)
print(f"\nOK: {len(files)} binary .rbxm files")

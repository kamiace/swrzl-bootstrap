#!/data/data/com.termux/files/usr/bin/bash

set -e

echo "⚙️ SWRLZ BOOTSTRAP v2 STARTING..."

PROJECT="swrzl-core"

rm -rf "$PROJECT"
mkdir -p "$PROJECT"
cd "$PROJECT"

echo "📁 Creating structure..."

mkdir -p backend worker storage/uploads storage/workspace storage/output .github/workflows

# ---------------- BACKEND ----------------
cat > backend/main.py << 'PY'
from fastapi import FastAPI, UploadFile
import zipfile, os

app = FastAPI()

@app.get("/")
def root():
    return {"status": "SWRZL ONLINE"}

@app.post("/upload")
async def upload(file: UploadFile):
    os.makedirs("storage/uploads", exist_ok=True)

    path = "storage/uploads/source.zip"
    with open(path, "wb") as f:
        f.write(await file.read())

    with zipfile.ZipFile(path, 'r') as z:
        z.extractall("storage/workspace")

    return {"status": "uploaded"}

@app.get("/build")
def build():
    os.system("bash worker/runner.sh")
    return {"status": "build_started"}
PY

# ---------------- WORKER ----------------
cat > worker/runner.sh << 'SH'
#!/bin/bash

echo "BUILD START"

rm -rf storage/output
mkdir -p storage/output

cp -r storage/workspace/* storage/output/

echo "BUILD COMPLETE"
SH

chmod +x worker/runner.sh

# ---------------- REQUIREMENTS ----------------
cat > requirements.txt << 'REQ'
fastapi
uvicorn
python-multipart
REQ

# ---------------- GITHUB ACTIONS ----------------
cat > .github/workflows/build.yml << 'YML'
name: SWRLZ BUILD

on:
  push:
    paths:
      - 'storage/workspace/**'

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Run Build
        run: bash worker/runner.sh

      - name: Upload Artifact
        uses: actions/upload-artifact@v4
        with:
          name: swrzl-output
          path: storage/output/
YML

# ---------------- README ----------------
cat > README.md << 'MD'
# SWRLZ CORE

Upload ZIP → Build → Artifact Output System
MD

cd ..

zip -r swrzl-core.zip swrzl-core >/dev/null

echo "✅ DONE"
echo "📦 Project: swrzl-core"
echo "📦 ZIP: swrzl-core.zip"
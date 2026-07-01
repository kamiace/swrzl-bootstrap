#!/bin/bash

echo "⚙️ SWRLZ ONE-COMMAND BOOTSTRAP STARTING..."

PROJECT="swrzl-core"

rm -rf $PROJECT
mkdir -p $PROJECT
cd $PROJECT

echo "📁 Creating structure..."

mkdir -p backend worker storage/uploads storage/workspace storage/output .github/workflows

# ---------------- BACKEND ----------------
cat > backend/main.py << 'EOF'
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
EOF

@app.get("/build")
def build():
    os.system("bash worker/runner.sh")
    return {"status": "build_started"}
EOF

# ---------------- WORKER ----------------
cat > worker/runner.sh << 'EOF'
#!/bin/bash

echo "BUILD START"

rm -rf storage/output
mkdir -p storage/output

cp -r storage/workspace/* storage/output/

echo "BUILD COMPLETE"
EOF

chmod +x worker/runner.sh

# ---------------- REQUIREMENTS ----------------
cat > requirements.txt << 'EOF'
fastapi
uvicorn
python-multipart
EOF

# ---------------- GITHUB ACTIONS ----------------
cat > .github/workflows/build.yml << 'EOF'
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
EOF

# ---------------- README ----------------
cat > README.md << 'EOF'
# SWRLZ CORE

Upload ZIP → Build → Artifact Output System
EOF

cd ..

zip -r swrzl-core.zip swrzl-core

echo "✅ DONE"
echo "📦 Project: swrzl-core"
echo "📦 ZIP: swrzl-core.zip"

#!/data/data/com.termux/files/usr/bin/bash
set -e
cd "$(dirname "$0")"
if [ ! -d .venv ]; then python -m venv .venv; fi
. .venv/bin/activate
pip install -r requirements.txt
if [ ! -f .env ]; then
  echo "Create backend/.env from .env.example and add your API key first."
  exit 1
fi
set -a
. ./.env
set +a
exec uvicorn app.main:app --host 127.0.0.1 --port 8000

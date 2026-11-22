# __PROJECT_NAME__

FastAPI boilerplate — routers, Pydantic schemas, Pytest + httpx tests, auto-generated
docs at `/docs`.

## Prerequisites
- Python >= 3.12

## Install
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
cp .env.example .env
```

## Run
```bash
uvicorn app.main:app --reload --port 5002
# or
docker compose up --build
```
Visit http://localhost:5002 and http://localhost:5002/docs

## Test
```bash
PYTHONPATH=. pytest
```

## Lint
```bash
ruff check .
black --check .
```

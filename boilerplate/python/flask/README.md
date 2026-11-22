# __PROJECT_NAME__

Flask boilerplate — app-factory pattern, blueprint routing, Pytest tests.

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
python wsgi.py
# or
docker compose up --build
```
Visit http://localhost:5001

## Test
```bash
PYTHONPATH=. pytest
```

## Lint
```bash
ruff check .
black --check .
```

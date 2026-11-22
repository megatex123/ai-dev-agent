# __PROJECT_NAME__

React boilerplate, generated via `npm create vite@latest`, trimmed to a minimal starter.

## Prerequisites
- Node.js >= 22 (vitest/jsdom/testing-library require it; the Docker build itself only needs >= 20 since it never runs tests)

## Install
```bash
npm install
cp .env.example .env
```

## Run
```bash
npm run dev
```
Visit http://localhost:5173

## Build + serve via Docker
```bash
docker compose up --build
```
Visit http://localhost:5173

## Test
```bash
npm test
```

## Lint
```bash
npm run lint
```

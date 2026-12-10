# Project memory

## Product intent & audience

- Project: "Skyroot" — a self-hosted engineering academy web app.
- Architecture: Express + SQLite backend (Node 20), React 18 + TypeScript + Vite frontend.
- Intended run flow: `npm run install:all` → `npm run build` → `npm start`; serves on port 4000.

## Brand personality & voice

- Not yet observed; no rendered UI or design assets available.

## Visual design & UX direction

- No design context available — frontend source is missing from the imported project.

## Decisions, constraints & rationale

- User explicitly prohibits redesigning, rebuilding, or deleting existing code; work must be inspection/startup only.
- Import is incomplete: only docs/config files exist (README.md, START.md, PREVIEW.md, DEPLOY.md, TESTING.md, Dockerfile, fly.toml, render.yaml, live.sh, supervise.sh, package.json, near-empty lock files).
- `server/` folder is effectively empty (blank package-lock.json, no source); `client/` folder missing entirely.
- `npm install` and `npm start` fail because server's package.json and server/index.js don't exist.
- Deployment targets referenced: Fly.io (fly.toml), Render (render.yaml), Docker; includes a PUSH-TO-GITHUB.md guide.

## Open questions & assumptions

- Assumption: import filtered/dropped all source files; user needs to re-import complete project (e.g., via GitHub or full folder upload) before the dev server can start.
- Unresolved: whether original repo contains additional config (env vars, DB setup) beyond the visible docs.
- Awaiting user action: re-upload/re-import with `client/` and `server/` source included.
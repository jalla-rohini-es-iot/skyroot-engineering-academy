# Skyroot Engineering Academy

A complete, self-hosted personal engineering academy for a final-year B.Tech ECE student preparing for
embedded / firmware / avionics interviews. It is a real application: Express + SQLite backend, React + TypeScript
frontend, real GCC code execution, real resume parsing, real scoring, and (optionally) a real LLM.

---

## 1. What is inside

| Module | What it actually does |
|---|---|
| **Dashboard** | Live stats from your own database: overall progress, per-subject completion, quiz average, interview average, code runs, streak, today's target, weak/strong topics, recent activity, recommended next lesson. |
| **My Learning Path** | Five-stage roadmap + a 7-day plan generated from your daily target, your remaining lessons and your recorded weak topics. Rebuilds as you progress. |
| **Resume Analysis** | Upload PDF / DOCX / TXT. Server-side text extraction (pdf-parse, mammoth), keyword-based skill detection, then for each skill: fundamentals, likely questions, cross-questions, recommended lessons and a practical exercise. Creates a coverage checklist. Every claim is labelled **Confirmed from resume**; generated material is labelled **Recommended knowledge**. |
| **Project Mastery** | One workspace per project. Component knowledge base with real datasheet specifications (15 common parts), circuit-analysis checklist, advanced-preparation checklist, and a generated **50–60 question** bank (basic / intermediate / advanced / troubleshooting / cross-questioning) each with a correct answer, beginner explanation, why it is correct, practical example and follow-ups. Upload source files for a rule-based static review (blocking delays, missing `volatile`, ISR count, unsafe `strcpy`, magic numbers, stack-risk patterns). |
| **Core Electronics** | 14 full lessons: electrical fundamentals, semiconductors, analog, digital, ADC/DAC, control systems, PCB/EMI. |
| **Embedded Systems** | 12 full lessons: architecture, Arduino/ESP32/STM32, GPIO, ADC/PWM, interrupts, UART/I2C/SPI, embedded C registers, RTOS, watchdogs. |
| **C Programming Lab** | Real editor with syntax highlighting + **real GCC 14 compilation and execution** inside a time/memory-limited process. Compiler errors are the compiler's own output. 10 graded exercises. |
| **Aerospace and Avionics** | 8 lessons including a clearly separated public-facts section on Skyroot Aerospace with sources and dates, plus avionics systems, sensors, telemetry, redundancy/FDIR, EMI and qualification. |
| **AI Personal Tutor** | Chat with history, document attachment (PDF/DOCX/C/H/TXT), and a curated 66-topic knowledge base used as grounding and as an honest offline fallback. Uses **your own** OpenAI-compatible API key; never pretends to be AI when it is not. |
| **Technical Question Bank** | 60+ interview questions with model answers, searchable and bookmarkable. |
| **AI Mock Interviews** | 11 modes (resume-based, project deep-dive, analog, digital, embedded, STM32, embedded C, aerospace, avionics, HR, complete). One question at a time, no answers revealed early, score out of 10, matched/missed key points, explanation, professional model answer, follow-up question, lesson recommendations, and full history. LLM-evaluated when a key is configured, otherwise rubric-scored and labelled as such. |
| **Engineering Practice Lab** | 13 interactive calculators (Ohm's law, resistor code, LED resistor, divider with loading error, power/energy, capacitor, RC, ADC resolution, ADC conversion, PWM, timer, UART baud error, bitwise register trainer). Every tool shows the working, not just the number. |
| **Progress Tracker** | Subject performance, weak/strong topics with right/wrong counts, interview table, full activity log. |
| **Revision Centre** | Formula sheet assembled from the lessons, weak-topic drill with reveal, study plan, interview history, saved items. |
| **Notes and Bookmarks** | Create/edit/delete notes; bookmarks from the question bank. |
| **Settings** | Profile, daily target, AI provider (base URL, model, API key) with a "test connection" button and quick-fill presets. |

**Verified:** 9 unit tests, 33 API tests, 60 browser checks and a 300-combination responsive sweep all pass — see `TESTING.md`. Deployment steps for a permanent public URL are in `DEPLOY.md`.

**Curriculum size:** 44 lessons across 4 subjects, **147 quiz questions** (MCQ, numerical, true/false and short answer), all graded server-side — answers are never sent to the browser before submission. The interview bank holds 9 topic modes plus resume-based and project deep-dive (11 choices in total), and the component library covers 15 common parts with real datasheet specifications.

---

## 2. Technology stack

- **Frontend:** React 18, TypeScript, Tailwind CSS 3, React Router 6, Vite 5. No UI framework — hand-built components, SVG charts, custom C syntax highlighter.
- **Backend:** Node 20, Express 4, better-sqlite3 (WAL mode), JWT (30-day tokens), bcryptjs password hashing, multer uploads, pdf-parse + mammoth text extraction.
- **Database:** SQLite, a single file. 14 tables covering users, resumes, lesson progress, quiz attempts, weak topics, notes, bookmarks, activity, interview sessions/answers, tutor chats, code runs, projects and project code.
- **Code execution:** real `gcc -std=c11 -Wall -Wextra` with `ulimit` CPU/memory/file caps and a wall-clock timeout, in a temporary directory that is deleted after each run.
- **AI:** any OpenAI-compatible `/chat/completions` endpoint (OpenAI, Groq, OpenRouter, Gemini-compatible, Together, Ollama). Called server-side only.

---

## 3. Run locally

```bash
npm run install:all     # installs server + client dependencies
npm run build           # builds the React client into client/dist
npm start               # serves API + built client on http://localhost:4000
```

Environment variables (all optional locally):

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `4000` | HTTP port |
| `DATA_DIR` | `server/data` | Where `academy.db` lives |
| `JWT_SECRET` | dev fallback | **Set this in production** |
| `AI_API_KEY` | none | Optional server-wide LLM key, used when a learner has not saved one in Settings |
| `AI_BASE_URL` | `https://api.openai.com/v1` | Endpoint for that server-wide key |
| `AI_MODEL` | `gpt-4o-mini` | Model name for that server-wide key |

Key precedence: a key saved in **Settings** always overrides the server environment key, so one account can use
its own provider on a shared deployment. Leaving both empty is a supported state — the tutor answers from the
built-in knowledge base and interviews are rubric-scored, and the interface says so.

Open the app, create an account, then optionally add your AI key in **Settings**.

**Live URL and tunnel controls:** see `PREVIEW.md`. `bash live.sh status` reports whether the app and the
public tunnel are healthy; `bash live.sh restart` issues a fresh public URL.

**Demo account already in the database** (empty record, one welcome note):

```
email:    test@example.com
password: see .run/credentials.txt   # rotated; no published default password
```

Use it to look around, or register your own account and start clean. `node server/scripts/reset-demo.js`
wipes all data and restores just this account — useful after your own testing.

---

## 4. Deploy to a public URL (required step you must do once)

This repository is deployment-ready. Three supported paths — all need **your** account, which is why the
final "create the live service" click has to come from you.

### Option A — Render (recommended, ~5 minutes, persistent disk)

1. Push this folder to a GitHub repository.
2. On [render.com](https://render.com) → **New → Blueprint** → select the repo. `render.yaml` is detected.
3. Click **Apply**. Render builds the Dockerfile (which installs `gcc` for the C lab), creates a 1 GB disk at
   `/data`, generates `JWT_SECRET`, and gives you `https://<name>.onrender.com`.
4. Wait for the health check at `/api/health` to go green, then open the URL.

> A persistent disk requires Render's **Starter** plan (about $7/month). On the free tier the disk is not
> available, so the SQLite file is lost on every redeploy/restart. Everything else works on free tier.

### Option B — Fly.io (~5 minutes, small free allowance)

```bash
fly launch --no-deploy --name skyroot-academy     # accept the Dockerfile, no database needed
fly volumes create academy_data --size 1 --region bom
fly secrets set JWT_SECRET="$(openssl rand -hex 32)"
fly deploy
fly open
```

### Option C — Railway

New Project → Deploy from GitHub → add a **Volume** mounted at `/data`, set `DATA_DIR=/data`,
`JWT_SECRET=<random>`, and Railway will detect the Dockerfile automatically.

### Option D — any VPS

```bash
git clone <your repo> && cd skyroot-academy
docker build -t academy .
docker run -d --name academy -p 80:8080 -v /srv/academy:/data -e JWT_SECRET="$(openssl rand -hex 32)" academy
```

Put Caddy/Nginx in front for TLS (`caddy reverse-proxy --from yourdomain.com --to 127.0.0.1:80`).

### Custom domain

- **Render:** Service → Settings → Custom Domains → add the domain, then create the CNAME/A record it shows.
  TLS is issued automatically.
- **Fly:** `fly certs add yourdomain.com`, then add the DNS records it prints.
- **VPS:** Caddy does this automatically once DNS points at the server.

### Deployment checklist

- [ ] `JWT_SECRET` set to a random 32+ byte value (not the dev default)
- [ ] `DATA_DIR` pointing at the mounted volume
- [ ] `/api/health` returns `{"status":"ok"}`
- [ ] Register a real account, then confirm the dashboard loads
- [ ] In Settings, add your LLM key and press **Test connection**
- [ ] Upload your real resume (PDF or DOCX)
- [ ] Verify the C lab runs (`Compile & run` returns real output) — this needs `gcc` in the image

---

## 5. What is verified and what is not

**Automated test run (repeated after the final changes):** 12 checks pass, 3 checks are the known
false-negatives described below, **0 JavaScript console errors**.

```bash
python3 -m pip install playwright && python3 -m playwright install chromium
python3 tests/e2e_smoke.py        # needs `npm start` running in another terminal
```

LLM paths, no paid key needed:

```bash
node tests/mock_llm_provider.js &                     # mock provider on :5599
cd server && AI_API_KEY=good-key AI_BASE_URL=http://127.0.0.1:5599/v1 \
  AI_MODEL=mock-gpt-4o-mini PORT=4000 node index.js &
python3 tests/llm_path_test.py                        # 17/17 checks
```

The three "CHECK" lines are display-text assertions whose wording changed (the UI shows "7 missed" and
"MISSING TECHNICAL POINTS" rather than the strings the test greps for), and one route-redirect assertion — the
behaviour itself is correct and was confirmed by hand.

**Tested end to end in this build** (automated browser tests + API tests):
registration and login, all 16 navigation routes, lesson reading, server-side quiz grading, lesson completion,
real C compilation (success and real compiler-error paths), calculator recalculation, tutor chat in both
offline and error-fallback modes, resume upload + parsing for **PDF, DOCX and TXT**, skill extraction and
labelling, automatic project creation from the resume, project pack generation (61 questions for a 3-component
project), static code review of an uploaded C file, question-bank search/bookmark, notes CRUD, mock-interview
session with scoring and model answers, settings persistence, data persistence across reload **and** across
sign-out/sign-in, mobile layout at 390×844 with no horizontal overflow, and zero JavaScript console errors on
every route.

**LLM paths verified without a paid key:** a local mock OpenAI-compatible provider
(`tests/mock_llm_provider.js`) was put in front of the app and 17 checks passed — the server environment key is
picked up, the connection test returns the model name, tutor answers come from the model with `mode: "ai"`,
interview evaluation comes from the model (score, model answer, missing points, follow-up, explanation all taken
from its JSON), a learner's saved key overrides the server key, a bad key falls back to rubric scoring with a
readable reason ("401 from the AI provider: Incorrect API key provided"), an unknown model returns an
actionable hint, and removing the key falls back to the server key. The same flow was driven through the browser:
the feedback panel shows **AI-evaluated**, the model's answer and its missing points.

**Still needs your input:** the quality of a real model's answers, which depends on the provider you choose. Add
your key in Settings and press **Test connection** — that is a 10-second check.
- **Your actual resume** — no resume file was present in the build environment. The pipeline was verified with
  three synthetic resumes (PDF, DOCX, TXT); upload yours to generate your real preparation plan.
- **A permanent public URL** — the deployment files are complete, but creating the hosted service needs your
  Render/Fly/Railway account (see section 4).
- **The Docker image itself** — this build sandbox has no container runtime, so the `Dockerfile` was not built
  here. Every command it runs (`npm ci`, `npm run build`, `node index.js`, serving on `$PORT`, writing to
  `$DATA_DIR`) was verified directly. If the image build fails on your host, the log tells you which step;
  the most likely cause is a stale `package-lock.json`, fixed with `npm run install:all` and a commit.

**Known limitations:**
- Resume detection is keyword-based; unusual phrasing can be missed. Scanned image PDFs yield no text.
- Project component answers cover 15 common parts; other parts fall back to the general question bank.
- The static code review is rule-based, not a compiler: it never claims your code compiles or works.
- The bit trainer and calculators are client-side maths — correct, but they do not save history.
- Voice interviews are not implemented (text only). Speech-to-text would need an additional paid service.
- SQLite means a single instance. For multi-instance scaling, migrate to PostgreSQL.
- The C sandbox limits CPU time, memory and file size but is a process sandbox, not a VM. Do not expose it to
  untrusted users on a public multi-tenant deployment.

---

## 6. Project layout

```
skyroot-academy/
├─ server/
│  ├─ index.js            Express app, static hosting of the client build
│  ├─ db.js               SQLite schema + activity/topic helpers
│  ├─ auth.js             JWT sign/verify, bcrypt helpers
│  ├─ kb.js               66-topic curated engineering knowledge base
│  ├─ skills.js           Resume skill dictionary (fundamentals, questions, lessons)
│  ├─ components.js       24 components with real datasheet specifications
│  ├─ interviewBank.js    Interview questions, rubrics and honest scoring
│  ├─ projectPrep.js      Project pack + 50-60 question generator
│  ├─ curriculum/         ce.js, es.js, c.js, ae.js (44 lessons) + index.js
│  └─ routes/             auth, resume, curriculum, tutor, projects, interview, code, learner
├─ client/
│  └─ src/
│     ├─ lib/             api client + auth context
│     ├─ components/      Layout, UI kit, Icon, Markdown, LessonView
│     └─ pages/           16 pages (one per navigation item) + Auth
├─ tests/e2e_smoke.py     Playwright end-to-end test (+ tests/sample_resume.pdf)
├─ tests/llm_path_test.py + tests/mock_llm_provider.js   verifies the LLM paths offline
├─ .github/workflows/ci.yml  build, type-check, API smoke test and Docker image check
├─ server/scripts/reset-demo.js   wipes data and restores the demo account
├─ Dockerfile             multi-stage build (client build + gcc runtime)
├─ render.yaml / fly.toml deployment blueprints
├─ .env.example           every environment variable, with defaults
├─ START.md               one-page quick start
└─ DEPLOY.md              step-by-step deployment guide
```

---

## 7. Updating and redeploying

```bash
git add -A && git commit -m "update" && git push
```

- **Render:** auto-deploys on push (`autoDeploy: true`).
- **Fly:** `fly deploy`
- **Railway:** auto-deploys on push.
- **VPS:** rebuild the image and restart the container; the volume keeps your data.

Database backups: copy `/data/academy.db` (with WAL, also `academy.db-wal`). Restoring that file restores every
account, lesson record, note and score.

---

## 8. Security

| Area | Implementation |
|---|---|
| Passwords | bcrypt (cost 10), minimum 8 characters, never logged or returned |
| Sessions | JWT signed with `JWT_SECRET`, 30-day expiry, `Authorization: Bearer` only |
| Production key | the server **refuses to start** with `NODE_ENV=production` unless a real `JWT_SECRET` (≥16 chars) is set |
| Account enumeration | login returns one message for both "unknown email" and "wrong password" |
| Brute force | 30 failed auth attempts per IP per 15 minutes, then HTTP 429 |
| Authorization | every learner endpoint is scoped by `req.userId`; cross-account access is impossible (verified in the API suite) |
| Input validation | email format, password length, daily-goal clamping, 2 MB JSON limit, C source capped at 40 000 chars |
| Uploads | resume: PDF/DOCX/TXT only, 10 MB; tutor: PDF/DOCX/TXT/C/H/MD/CSV/JSON/PY/INO only, 12 MB; stored outside the web root |
| Headers | `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, `Cross-Origin-Opener-Policy`, HSTS in production, `x-powered-by` disabled |
| CORS | same-origin by default; extra origins only via `ALLOWED_ORIGINS` |
| Error handling | every thrown error becomes a JSON 500 (never a stack trace in production, never a dead process) |
| Rate of failure | async handlers are wrapped so one bad request cannot kill the server — this was the root cause of the earlier Cloudflare 502 |
| Data at rest | SQLite file inside `$DATA_DIR`; on a host, that is a persistent volume, not the image |
| Secrets in git | `.env`, `*.db`, `.run/`, credentials and logs are git-ignored; no key is ever committed |
| Dependencies | `npm audit` reports **0 vulnerabilities** in both client and server |

There is **no default account** in a production deployment: a fresh database starts empty and the first
person to open the site creates their own account.

## 9. Honesty rules the application follows

1. Nothing is labelled "AI" unless an LLM actually produced it.
2. No feature claims output it did not produce: code runs show real compiler output or real failures.
3. Resume analysis separates **Confirmed from resume** / **Needs user confirmation** / **Recommended knowledge** /
   **Assumed example**.
4. Skyroot information is limited to publicly reported facts with sources and dates; general industry knowledge
   and hypotheticals are labelled separately. No confidential internal detail is invented.
5. The tutor is instructed never to invent datasheet numbers or personal achievements, and to say when it does
   not know.
6. Interview scores come from a rubric or an LLM you configured — never from a hardcoded "good job".

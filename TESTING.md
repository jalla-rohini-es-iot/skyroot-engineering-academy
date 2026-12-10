# Testing

Three automated layers plus manual verification. Everything below was executed before this file was
written, on the exact code in this repository.

```bash
# backend (unit + full API integration, isolated database in /tmp, never touches real data)
cd server && npm test

# browser end-to-end (needs a running server; uses a throwaway account)
python3 -m pip install playwright && python3 -m playwright install chromium
BASE_URL=http://localhost:4000 python3 tests/e2e_full.py

# clean-room production rehearsal (what the Dockerfile does, without Docker)
#   npm ci → npm run build → npm ci --omit=dev → NODE_ENV=production node index.js
```

## Results (latest run)

| Suite | Checks | Result |
|---|---|---|
| `server/tests/unit.test.js` | 9 | **9 passed** |
| `server/tests/api.test.js` | 33 | **33 passed** |
| `tests/e2e_full.py` | 60 | **60 passed** |
| Responsive sweep (every page + all 44 lessons × 5 viewports) | 300 combinations | **0 overflows** |
| `tsc --noEmit` | client | **0 errors** |
| `npm audit` | client + server | **0 vulnerabilities** |
| Production rehearsal (fresh DB, `NODE_ENV=production`, generated secret) | 11 checks | **all passed** |

## What the unit tests cover

- The async-error wrapper and the Express bridge: a rejected async handler returns HTTP 500 and the
  server **keeps serving** (this is the bug that used to kill the process and cause Cloudflare 502).
- Curriculum integrity: 4 subjects, **44 lessons**, every lesson has sections and a quiz, every MCQ
  answer is one of its options, **147 questions** in total — content cannot silently disappear.
- Quiz grading: an all-correct submission scores 100 %, an all-wrong submission scores 0, an unknown
  lesson returns `null`.
- Interview scoring: spoken maths ("V equals I times R … P equals I squared R") scores ≥ 8/10, a blank
  answer scores 0.
- Interview bank: 9 topic modes, 8 question banks, every question has a rubric and a model answer.
- Resume analysis: detects skills (STM32, I2C …), extracts project lines.
- Knowledge base: answers "what is a pull-up resistor" with no API key; component library keeps specs.

## What the API tests cover (against a throwaway database)

Health (including DB ping) · SPA serving · security headers · JSON 404 · registration validation ·
duplicate registration · login success/failure with **no account enumeration** · bcrypt hashes in the
database · forged-token rejection · settings clamping and **API key never returned** · curriculum
catalogue · **all 44 lessons load and never ship their answers** · **all 147 questions graded
server-side** · wrong quiz → 0 % and no lesson completion · progress persistence · dashboard shape ·
7-day plan · notes CRUD · bookmarks · resume upload (TXT) with certification filtering · upload
rejection for wrong file types · projects + 50-question pack · real GCC compile · real compiler errors ·
C lab input validation · tutor offline mode labelled honestly · tutor without key returns a clean error ·
interview modes/bank · full interview session scored with model answer and follow-up · unknown session 404 ·
finished session refuses answers · progress summary · revision centre · weak topics ·
**throwing database write → 500 and the server survives** · malformed JSON handled.

## What the browser tests cover

Registration (including short-password rejection) → dashboard → every page renders (17 routes,
including the lesson viewer) → unknown route redirects → a real lesson + quiz submission → session
survives reload → notes create and persist → C lab compiles and shows real GCC output → interview
started, answered, scored, model answer shown → practice-lab calculators recalculate live →
mobile 390 px / tablet 768 px / laptop 1440 px with no horizontal overflow → **zero console errors and
zero unexpected HTTP errors**.

## Manual checks performed

- Restart with `SIGTERM`: listener closes, database closes cleanly (no WAL corruption).
- Boot in production **without** `JWT_SECRET`: refuses to start with an actionable message.
- Fresh production database: **0 users** — no demo account, no default password.
- The previously published sandbox password is now rejected (it was rotated to a random value stored only in `.run/credentials.txt`, which is git-ignored).
- Tunnel/public URL served the production build and passed the same browser suite.

## Honest gaps

- **No real LLM provider was called** (no API key in this environment). The AI paths were verified
  against a local mock OpenAI-compatible server: request shape, JSON contract, tolerant key parsing,
  fallback to the built-in knowledge base, fallback to rubric scoring, and the "wrong key" / "unknown
  model" error messages. See `tests/llm_path_test.py` + `tests/mock_llm_provider.js` (17/17 checks).
- **The Docker image was not built here** — this sandbox has no container runtime. The image steps were
  replayed exactly (`npm ci`, `npm run build`, `npm ci --omit=dev`, production env, health, GCC compile);
  GitHub Actions builds the real image and asserts `gcc` exists inside it.
- **No load test.** The app is a single Node process with SQLite; it is sized for one learner, not for
  concurrent multi-user traffic.

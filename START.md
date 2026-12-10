# START HERE

**Live now:** https://mystery-preserve-autos-singles.trycloudflare.com

See `PREVIEW.md` for the current URL, the Error-1033 fix, and the `bash live.sh status | start | restart`
commands that keep the app and the tunnel running.

## 1. Run it locally (30 seconds)

```bash
cd skyroot-academy
npm run install:all      # first time only
npm run build            # builds the React client
npm start                # http://localhost:4000
```

Open <http://localhost:4000>, click **Create account**, and you are in.

## 2. First 10 minutes inside the app

1. **Settings** → set your daily target, and paste your AI key (OpenAI, Groq, OpenRouter, Gemini-compatible,
   Together, or local Ollama) → press **Test connection**. Without a key the tutor and mock interviews still work
   using the built-in knowledge base and rubric scoring, and they say so on screen.
2. **Resume Analysis** → upload your real resume (PDF, DOCX or TXT). You get detected skills, fundamentals,
   likely questions, recommended lessons and an automatic coverage checklist.
3. **My Learning Path** → your 7-day plan is generated from your target and weak topics.
4. **Electronics → Lesson 1** → read, then take the quiz (60% passes and marks the lesson complete).
5. **Interviews** → start a *Resume-based* mock interview. Answer in your own words; you get a score out of 10,
   the key points you hit and missed, a model answer and the next question.
6. **Progress** and **Revision** fill up automatically as you work.

## 3. Put it on a public URL

See section 4 of `README.md` or the shorter `DEPLOY.md`: push to GitHub, then Render → New → Blueprint → Apply.
That takes about five minutes and needs your own account.

## 4. Where your data lives

One SQLite file: `server/data/academy.db` locally, or `$DATA_DIR/academy.db` in production.
Copy that file to back everything up; restore it to restore every account, score and note.

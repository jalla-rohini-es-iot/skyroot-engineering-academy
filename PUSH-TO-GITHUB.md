# Pushing this project to your GitHub repository

> ## ⚡ Current state (after the repair — read this first)
>
> Your repository exists but is **incomplete** (Bolt's import committed only 18 files). The repair is done
> locally: the full 87-file project is committed on top of **your** existing history, and the push is a
> clean **fast-forward** of 4 commits — nothing is overwritten, your `update from bolt agent` commit stays.
>
> **Fastest path (2 minutes):**
>
> 1. Unzip `skyroot-engineering-academy.zip`.
> 2. Open the folder in **GitHub Desktop** → *Add local repository* → **Push origin**.
>
> **Or from a terminal:**
>
> ```bash
> cd skyroot-engineering-academy
> git push origin main      # username: jalla-rohini-es-iot · password: your fine-grained token
> ```
>
> No `--force`, no `-f`, ever: if Git ever asks you to force-push, stop and tell me instead.
> Afterwards, check that the repo shows **87 files** and that `client/` and `server/` are visible.

**Target repository:** <https://github.com/jalla-rohini-es-iot/skyroot-engineering-academy>

The local Git repository is **ready and committed** (one clean commit, branch `main`, 84 files,
no secrets). The only thing that stopped the upload is authentication: GitHub refuses anonymous
writes, and I must never handle your password or token. Below are three ways to finish it — pick one.

---

## Before you start

The repository is currently **empty** (0 branches), verified with `git ls-remote`. That means your
first push simply creates `main` — there is nothing to merge and nothing of yours to overwrite.

---

## Option A — GitHub Desktop (easiest, no terminal, recommended)

1. Download and install **GitHub Desktop**: <https://desktop.github.com>, then sign in with your
   GitHub account (it stores the token securely in your system keychain, not in the project).
2. Unzip `skyroot-engineering-academy.zip` to a normal folder, e.g. `Documents\skyroot-engineering-academy`.
3. In GitHub Desktop: **File → Add local repository…**, choose that folder.
   It should say the repository is on branch `main` with nothing uncommitted.
4. Click **Publish repository** (top bar).
5. Set the name to `Skyroot-Engineering-Academy`, **untick “Keep this code private”** if you want it
   public, and click **Publish repository**.
   - If it complains the repository already exists, use **Repository → Repository settings → Remote**,
     set the remote URL to `https://github.com/jalla-rohini-es-iot/skyroot-engineering-academy.git`,
     then press **Push origin**.
6. Done — open the URL and confirm you see 84 files and README.md rendered.

---

## Option B — Command line with a personal access token (5 minutes)

A token is a password that only allows the actions you grant, and can be revoked at any time.

### 1. Create the token
1. GitHub → your avatar → **Settings**
2. Left sidebar, bottom: **Developer settings**
3. **Personal access tokens → Fine-grained tokens → Generate new token**
4. Fill in:
   - **Token name:** `skyroot-academy-push`
   - **Expiration:** 7 days
   - **Repository access:** *Only select repositories* → `skyroot-engineering-academy`
   - **Permissions → Repository permissions → Contents: Read and write**
     (this single permission is enough; leave everything else as “No access”)
5. **Generate token**, then copy it. It looks like `github_pat_11ABC…`. You will not see it again.

### 2. Push

```bash
cd skyroot-engineering-academy        # the unzipped folder
git push -u origin main
```

When Git asks:
- **Username:** your GitHub username (`jalla-rohini-es-iot`)
- **Password:** paste the token (not your GitHub password)

Your operating system then stores the token in its credential manager, so you only do this once.

### 3. Revoke the token
Once the push succeeded, delete the token in GitHub (same page → **Delete**). The credential already
stored by your OS keeps working locally; revoking only prevents further use of that token string.

**Never paste the token into a chat, an email, a screenshot, or a file inside the project.** If it ever
leaks, revoke it immediately and create a new one — nothing in the repository is affected.

---

## Option C — Upload through the browser (no tools at all)

1. Unzip the project.
2. Open <https://github.com/jalla-rohini-es-iot/skyroot-engineering-academy>.
3. Click **uploading an existing file** (or **Add file → Upload files**).
4. Open the unzipped folder, select everything **inside** it (Ctrl+A / Cmd+A), and drag it into the
   browser window. Chrome/Edge/Firefox preserve the folder structure, including `.github/workflows/`.
5. Commit message: `Skyroot Engineering Academy: complete application`.
6. Click **Commit changes**.

Caveat: browsers skip empty folders and sometimes skip dot-files on some systems. If `.github/` or
`.gitignore` is missing afterwards, use Option A or B — they upload everything.

---

## How to confirm the push worked

- The repository page shows **84 files** and the README rendered (not the “quick setup” screen).
- `https://github.com/jalla-rohini-es-iot/skyroot-engineering-academy/blob/main/render.yaml` opens.
- `https://github.com/jalla-rohini-es-iot/skyroot-engineering-academy/blob/main/Dockerfile` opens.
- The **Actions** tab shows the “ci” workflow running (it type-checks, builds, runs 42 tests and
  compiles every server file). A red X is worth reading before you deploy.
- Search the repository for `secret123`, `credentials`, `.env` → you should find **no file**
  containing real credentials.

---

## What is deliberately not in the repository

| Not uploaded | Why | Still safe locally |
|---|---|---|
| `.env` | would hold real keys | only a documented `.env.example` is committed |
| `server/data/*.db` | your private notes, scores, resume text | stays on your machine / the host's disk |
| `server/uploads/` | uploaded resumes | same |
| `.run/` (logs, `credentials.txt`, pid files) | runtime state and the sandbox password | stays local, git-ignored |
| `LIVE_URL.txt` | temporary tunnel URL, meaningless after the sandbox stops | stays local, git-ignored |
| `node_modules/`, `client/dist/` | rebuilt from the lockfiles by CI and Docker | regenerated by `npm ci` / `npm run build` |

`JWT_SECRET` has no value in the repository at all: it is generated by `render.yaml` in production,
or by you locally via `openssl rand -hex 32`.

---

## After the push (do not deploy yet, as instructed)

The repository is deploy-ready but nothing is deployed. When you decide to go live:
follow `DEPLOY.md` → Option A (Render → New → Blueprint → Apply). Nothing else needs to change.

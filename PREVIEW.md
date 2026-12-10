# Live app — current URL and how to keep it running

## Current public URL

**https://mystery-preserve-autos-singles.trycloudflare.com**

This is a **temporary preview tunnel**, not your production site. It stops when this sandbox stops.
For a permanent URL see `DEPLOY.md`.

Log in with the sandbox account (password is in `.run/credentials.txt` — it is no longer the old
published value), or create your own account:

```
email:    test@example.com
password: see .run/credentials.txt
```

The URL is also written to `LIVE_URL.txt` in this folder, so it is never lost. If you ever forget it, run:

```bash
cd /home/user/skyroot-academy && bash live.sh url
```

---

## What Error 1033 was

Cloudflare Error 1033 means *"the Cloudflare edge cannot find the tunnel connector"* — in plain words: the public
hostname still existed at Cloudflare, but the small program in this sandbox that carries traffic to your app was
no longer connected, so there was nobody to hand the request to.

Nothing was wrong with your app or your data. The server on port 4000 had stayed up the whole time
(`/api/health` returned 200 throughout). Only the tunnel had dropped — free quick tunnels are explicitly
"no uptime guarantee", and they die if the process is killed, the sandbox hiccups, or Cloudflare closes the
connection.

What I did, in order:

1. Checked the app on port 4000 — **running**, `/api/health` = 200. No restart needed.
2. Checked the frontend — served by the same process from `client/dist`, healthy.
3. Closed the dead tunnel process and opened a new one.
4. The first new tunnel was built on QUIC/UDP and dropped roughly one request in eight (intermittent blank
   pages). I restarted it with `--protocol http2`, which is steadier on this network: since then **14 out of 14
   sequential requests returned 200**.
5. Verified the new URL end to end (table below).

## Verified on this URL just now

| Check | Result |
|---|---|
| Page title | `Skyroot Engineering Academy` |
| `/`, `/practice-lab`, `/electronics`, `/embedded`, `/c-lab`, `/interviews`, `/tutor`, `/settings`, `/resume`, `/projects` | all 200 |
| JS bundle `/assets/index-*.js` | 200, 367,913 bytes |
| **Registration** with a new email | works → dashboard |
| Session after page reload | still logged in |
| **Sign out → sign in** again | works |
| **Sandbox account** `test@example.com` (password in `.run/credentials.txt`) | works |
| Opening lesson `ce-01` | renders, 3,627 characters |
| Mobile 390×844 | no horizontal overflow |
| Browser console / page errors | none |
| HTTP responses ≥ 400 | none |

## How to keep it running — three commands

Everything is wrapped in one small script, `live.sh`, in this folder. You only need these:

```bash
cd /home/user/skyroot-academy

bash live.sh status     # what is up, and the current working URL
bash live.sh start      # start whatever is down (app and/or tunnel), then print the URL
bash live.sh restart    # tunnel died or URL is stale -> fresh URL in ~1 minute
```

`bash live.sh url` prints just the URL, and is handy to copy. The script never touches your database — your
accounts, lessons, notes and scores stay in `server/data/academy.db`.

What it does behind the scenes:

- **App:** if `http://localhost:4000/api/health` does not answer, it starts `node index.js` in the background and
  waits until it is healthy.
- **Tunnel:** if the tunnel is not running, it requests a fresh trycloudflare hostname, waits for it to answer
  (new tunnels need 20–60 seconds to propagate), and saves it to `LIVE_URL.txt`. If trycloudflare rate-limits this
  machine, it automatically falls back to `localhost.run` and still gives you a working URL.

## If you see Error 1033 again

```bash
bash live.sh restart
```

That is the whole fix. Wait until it prints a URL, open it, and give the page 30 seconds if it is brand new.

## The permanent answer

A free quick tunnel is temporary by design: no uptime guarantee, and the hostname changes when it restarts. For a
link that never changes and never dies, deploy the app — `DEPLOY.md` has the five-minute Render path, and
`render.yaml` is already written. That also gives you a persistent disk, so your progress survives restarts.

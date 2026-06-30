# Deploying Tab to Cloudflare — step by step

Everything happens in your browser or a free cloud computer. Nothing
needs installing on your laptop.

---

## Step 1 — Put the project on GitHub

(Skip this if you already did it for the Render version.)

1. Go to **github.com** and sign up free.
2. Click **+** → **New repository** → name it `tab` → **Create repository**.
3. Click **uploading an existing file**, drag in the contents of this
   folder, click **Commit changes**.

---

## Step 2 — Open a free cloud computer (GitHub Codespaces)

Cloudflare's deployment tool (`wrangler`) needs to run somewhere. GitHub
Codespaces gives you a full computer in your browser for free — no
installs on your laptop.

1. On your `tab` GitHub repo, click the green **Code** button →
   **Codespaces** → **Create codespace on main**.
2. Wait about a minute. A code editor opens in your browser.
3. Click **Terminal** at the bottom.

---

## Step 3 — Log in to Cloudflare

In the terminal, type:
```
npm install
npx wrangler login
```
It'll open a browser tab asking you to log in to Cloudflare (sign up free
at cloudflare.com if you haven't). Approve it, come back to the terminal.

---

## Step 4 — Create the database

```
npx wrangler d1 create tab-db
```
This prints something like:
```
[[d1_databases]]
binding = "DB"
database_name = "tab-db"
database_id = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
```
Copy that **database_id**. Open `wrangler.toml` in the file list on the
left, find `REPLACE_WITH_YOUR_D1_DATABASE_ID`, replace it with the real
id, and save (`Ctrl+S`).

Then create the tables:
```
npm run db:init
```

---

## Step 5 — Add your secret settings

These are added one at a time as Cloudflare Secrets (encrypted, never
visible after you set them). Run each line, paste the value when prompted:

```
npx wrangler secret put PAYSTACK_SECRET_KEY
npx wrangler secret put PAYSTACK_PUBLIC_KEY
npx wrangler secret put SESSION_SECRET
npx wrangler secret put BASE_URL
```

| Secret | Value |
|---|---|
| `PAYSTACK_SECRET_KEY` | Paystack Dashboard → Settings → API Keys → **test** secret key |
| `PAYSTACK_PUBLIC_KEY` | same place, **test** public key |
| `SESSION_SECRET` | any long random sentence, e.g. `tab-purple-mango-92-river` |
| `BASE_URL` | leave blank for now — you'll fill this in after Step 6 |

Optional (email receipts — skip for now if you want):
```
npx wrangler secret put RESEND_API_KEY
npx wrangler secret put RESEND_FROM_EMAIL
```

For platform fee settings (defaults to 0 if you skip these):
```
npx wrangler secret put PLATFORM_FEE_PERCENT
npx wrangler secret put PLATFORM_FEE_FLAT
npx wrangler secret put PLATFORM_FEE_BEARER
```

---

## Step 6 — Deploy

```
npm run deploy
```

Wrangler will build and push to Cloudflare. At the end it prints your live
URL:
```
https://tab.your-account.workers.dev
```

Copy it. Now go back and set `BASE_URL`:
```
npx wrangler secret put BASE_URL
```
Paste the URL (no trailing slash). Then redeploy:
```
npm run deploy
```

---

## Step 7 — Set up the Paystack webhook

In your Paystack Dashboard → Settings → API Keys & Webhooks, paste:
```
https://tab.your-account.workers.dev/api/webhook
```
into the **Webhook URL** field and save.

---

## Step 8 — Test it on your phone

Open `https://tab.your-account.workers.dev` on your phone's browser. Sign
up a test business, open a tab, pay it with a Paystack test card:

| Card number | Expiry | CVV |
|---|---|---|
| 4084 0840 8408 4081 | any future date | any 3 digits |

Check the **Transactions** page in the dashboard — the payment should show
as "Settled" within a few seconds of the webhook firing.

---

## Why Cloudflare instead of Render

| | Render (free) | Cloudflare Workers (free) |
|---|---|---|
| Sleeps after inactivity | Yes — 30s cold start | Never — always-on |
| Free requests/month | Limited | 100,000/day |
| Database | File on disk (fragile) | D1 — real SQL, durable |
| Global speed | One region | Edge network, fast everywhere |

---

## When you're ready for real money

Switch the Paystack keys to your **live** keys:
```
npx wrangler secret put PAYSTACK_SECRET_KEY   ← paste live secret key
npx wrangler secret put PAYSTACK_PUBLIC_KEY   ← paste live public key
```
Update the webhook URL in Paystack's **live-mode** settings too (test and
live modes have separate webhook configs in Paystack's dashboard).

Then redeploy:
```
npm run deploy
```

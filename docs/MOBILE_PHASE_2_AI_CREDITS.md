# Mobile integration — Phase 2: AI credits & Stripe

## Overview

AI features consume **credits**. Users receive an **initial grant on registration**. Additional credits are purchased via **Stripe Checkout** (India-friendly when `STRIPE_CURRENCY=inr`). Cached or previously generated AI output does **not** charge again.

## Balance

- Computed as **sum of `AiCreditLedger.delta`** for the user (purchases, signup grant, usage, refunds).
- Returned as `aiCreditBalance` on **`GET /api/auth/profile`** (and on paid AI responses).

## Credit costs (defaults — override via server env)

| Feature | Env | Default |
|---------|-----|---------|
| Coach plan insights | `AI_CREDIT_COST_COACH` | 10 |
| Daily insight (create) | `AI_CREDIT_COST_DAILY` | 5 |
| Goal summary AI | `AI_CREDIT_COST_SUMMARY` | 15 |
| Signup grant | `AI_INITIAL_CREDITS` | 50 |

## Insufficient credits

**HTTP `402 Payment Required`**

```json
{
  "error": "Payment Required",
  "message": "Insufficient AI credits",
  "balance": 3,
  "required": 10
}
```

## Idempotency (safe retries)

| Endpoint | Charged when | Idempotency |
|----------|----------------|-------------|
| `POST /api/activity/get-plan-insights` | New coach JSON for same plan hash | Same plan + metrics → cached, `charged: false` |
| `POST /api/insight/create-daily-insight` | First commentary for that UTC date | Same `userId` + date → returns existing, `charged: false` |
| `GET /api/insight/get-daily-insight` | Never | Read-only |
| `GET /api/summary/get-summary-insight/:summaryId` | First AI generation for summary | Existing `aiSummary` → `charged: false` |

Background workers (daily insight after sync) **do not** deduct credits.

### Paid response fields

```json
{
  "summary": "...",
  "charged": true,
  "aiCreditBalance": 40
}
```

## Credits API (auth + `x-api-key` required)

### List packs

**`GET /api/credits/packs`**

```json
{
  "packs": [
    { "id": "starter", "label": "Starter", "credits": 100, "amountMinor": 499, "currency": "inr" }
  ]
}
```

### Balance

**`GET /api/credits/balance`**

```json
{ "balance": 50 }
```

### Purchase history

**`GET /api/credits/purchases?page=1&perPage=20`**

```json
{
  "page": 1,
  "perPage": 20,
  "total": 2,
  "purchases": [
    {
      "id": "uuid",
      "credits": 100,
      "amountMinor": 499,
      "currency": "inr",
      "status": "paid",
      "createdAt": "...",
      "paidAt": "..."
    }
  ]
}
```

Statuses: `pending`, `paid`, `failed`, `refunded`.

### Start checkout

**`POST /api/credits/checkout`**

```json
{ "packId": "starter" }
```

Response:

```json
{
  "purchaseId": "uuid",
  "checkoutUrl": "https://checkout.stripe.com/...",
  "sessionId": "cs_..."
}
```

**Mobile flow:**

1. Call `checkout` with chosen `packId`.
2. Open `checkoutUrl` in in-app browser / ASWebAuthenticationSession.
3. On return to app, poll `GET /api/credits/balance` or `GET /api/auth/profile`.
4. User receives confirmation email after successful payment (server webhook).

## Stripe webhook (server-only)

**`POST /api/credits/webhook`** — no API key; Stripe signature required. Configure in Stripe Dashboard to your production URL.

Local dev: `stripe listen --forward-to localhost:8000/api/credits/webhook`

## Server environment variables

```env
AI_INITIAL_CREDITS=50
AI_CREDIT_COST_COACH=10
AI_CREDIT_COST_DAILY=5
AI_CREDIT_COST_SUMMARY=15

STRIPE_SECRET_KEY=sk_...
STRIPE_WEBHOOK_SECRET=whsec_...
STRIPE_CURRENCY=inr
STRIPE_PACK_STARTER_AMOUNT=499
STRIPE_PACK_STANDARD_AMOUNT=1299
STRIPE_PACK_PRO_AMOUNT=2999
```

## Mobile UX recommendations

1. Show balance in profile / settings and before each paid AI action.
2. On `402`, show purchase CTA linking to credit packs screen.
3. Disable double-tap on “Generate insight” — server is idempotent but UX should wait for response.
4. After checkout, refresh balance; do not assume webhook latency is zero.

## Free vs paid summary

| Action | Credits |
|--------|---------|
| Build plan (`get-plan`) | Free |
| Read daily insight | Free |
| Read goal summary (non-AI fields) | Free |
| Generate coach / daily / summary AI | Paid (first time only per idempotency rules) |
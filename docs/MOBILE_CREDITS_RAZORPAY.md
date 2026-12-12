# Mobile integration — Credits & Razorpay

## Overview

**Credits** pay for **goal creation** and **AI features**. Users receive an **initial grant on registration**. Additional credits are purchased via **Razorpay Orders** and the **native Razorpay SDK** (recommended for iOS/Android). Cached or previously generated AI output does **not** charge again.

Balance is the **sum of ledger deltas** for the user (purchases, signup grant, usage, refunds).

## Breaking changes from Phase 2 (Stripe / AI credits)

| Before | After |
|--------|--------|
| Stripe Checkout `checkoutUrl` | Razorpay `razorpayOrderId` + SDK |
| `aiCreditBalance` in profile / AI responses | `creditBalance` |
| Goal create free | **10 credits** per successful create (configurable on server) |
| Product copy “AI credits” | **Credits** |

Coordinate app release with this API version.

## Balance

- Returned as **`creditBalance`** on **`GET /api/auth/profile`** and on paid AI / goal-create responses.
- **`GET /api/credits/balance`** → `{ "balance": 50 }`

## Credit costs (defaults — override via server env)

| Feature | Env | Default |
|---------|-----|---------|
| Signup grant | `CREDIT_INITIAL` | 50 |
| Create goal | `CREDIT_COST_GOAL_CREATE` | 10 |
| Coach plan insights | `CREDIT_COST_COACH` | 10 |
| Daily insight (create) | `CREDIT_COST_DAILY` | 5 |
| Goal summary AI | `CREDIT_COST_SUMMARY` | 15 |

## Insufficient credits

**HTTP `402 Payment Required`**

```json
{
  "error": "Payment Required",
  "message": "Insufficient credits",
  "balance": 3,
  "required": 10
}
```

Applies to **`POST /api/goal/create-goal`**, coach insights, daily insight create, and goal summary AI.

## Idempotency (safe retries)

| Endpoint | Charged when | Idempotency |
|----------|----------------|-------------|
| `POST /api/goal/create-goal` | Each successful new goal | One charge per `goal:{goalId}`; creating another goal deactivates the old one and **charges again** |
| `POST /api/activity/get-plan-insights` | New coach JSON for same plan hash | Cached plan → `charged: false` |
| `POST /api/insight/create-daily-insight` | First commentary for that UTC date | Same date → existing row, `charged: false` |
| `GET /api/summary/get-summary-insight/:summaryId` | First AI generation | Existing `aiSummary` → `charged: false` |

Background workers (e.g. daily insight after sync) **do not** deduct credits.

### Paid / charged response fields

```json
{
  "goal": { },
  "plans": [],
  "charged": true,
  "creditBalance": 40
}
```

Same `charged` / `creditBalance` pattern on coach, daily, and summary AI endpoints.

## Credits API (auth + `x-api-key` required)

### List packs

**`GET /api/credits/packs`**

```json
{
  "packs": [
    {
      "id": "starter",
      "label": "Starter",
      "credits": 100,
      "amountMinor": 499,
      "currency": "inr"
    }
  ]
}
```

`amountMinor` is in **paise** (smallest INR unit). Pass the same value to the Razorpay SDK as `amount`.

### Purchase history

**`GET /api/credits/purchases?page=1&perPage=20`**

Statuses: `pending`, `paid`, `failed`, `refunded`.

### Start checkout (create Razorpay order)

**`POST /api/credits/checkout`**

```json
{ "packId": "starter" }
```

Response (live):

```json
{
  "purchaseId": "uuid",
  "razorpayOrderId": "order_...",
  "amount": 499,
  "currency": "INR",
  "keyId": "rzp_live_...",
  "credits": 100
}
```

Test server (`RAZORPAY_CONFIG=test`): credits are granted immediately; response includes `"testMode": true`.

### Verify payment (recommended after SDK success)

**`POST /api/credits/verify`**

```json
{
  "purchaseId": "uuid",
  "razorpayOrderId": "order_...",
  "razorpayPaymentId": "pay_...",
  "razorpaySignature": "..."
}
```

Response:

```json
{
  "fulfilled": true,
  "duplicate": false,
  "credits": 100,
  "creditBalance": 150,
  "purchaseStatus": "paid",
  "paidAt": "2025-12-12T10:00:00.000Z"
}
```

Call this when the Razorpay SDK reports success so balance updates without waiting for the webhook.

**Server fulfillment requirements:** see [BACKEND_CREDITS_VERIFY_FULFILLMENT.md](BACKEND_CREDITS_VERIFY_FULFILLMENT.md) (synchronous ledger + extended fields; coordinated mobile release).

## Mobile purchase flow (Razorpay SDK)

1. `GET /api/credits/packs` — show options.
2. `POST /api/credits/checkout` with `packId`.
3. Open Razorpay checkout with:
   - `key`: `keyId` from step 2
   - `order_id`: `razorpayOrderId`
   - `amount`: `amount` (paise)
   - `currency`: `currency`
   - `prefill.email` from profile
4. On SDK success, run **confirmation**: retry `POST /api/credits/verify` (idempotent), apply `creditBalance` when present; if not confirmed, poll `GET /api/credits/balance` and `GET /api/credits/purchases` (match `purchaseId`, `status: paid`) with backoff for up to ~60s.
5. Refresh balance and purchase history; navigate to result (soft success if Razorpay paid but server confirmation timed out).
6. Webhook (`payment.captured`) also fulfills on the server (idempotent — no double grant); verify should not depend on webhook timing.

Official SDK docs: [Razorpay mobile integration](https://razorpay.com/docs/payments/payment-gateway/flutter-integration/standard/integration-steps/) (Flutter); equivalent guides exist for iOS/Android native and React Native wrappers.

## Goal create

**`POST /api/goal/create-goal`** — unchanged body; response includes `charged` and `creditBalance`. Show balance before “Save goal”; on **402**, open credits purchase flow. Prevent double-submit — each successful create costs credits even when replacing the active goal.

## Razorpay webhook (server-only)

**`POST /api/credits/webhook`** — no API key; `X-Razorpay-Signature` required. Configure in Razorpay Dashboard → Webhooks → `payment.captured` (and optionally `order.paid`).

## Server environment variables

```env
CREDIT_INITIAL=50
CREDIT_COST_GOAL_CREATE=10
CREDIT_COST_COACH=10
CREDIT_COST_DAILY=5
CREDIT_COST_SUMMARY=15

RAZORPAY_KEY_ID=rzp_...
RAZORPAY_KEY_SECRET=...
RAZORPAY_WEBHOOK_SECRET=...
RAZORPAY_CURRENCY=inr
RAZORPAY_PACK_STARTER_AMOUNT=499
RAZORPAY_PACK_STANDARD_AMOUNT=1299
RAZORPAY_PACK_PRO_AMOUNT=2999
RAZORPAY_CONFIG=test
```

`RAZORPAY_CONFIG=test` skips Razorpay and auto-fulfills purchases (local/dev).

## Mobile UX recommendations

1. Show **credit balance** in profile / settings and before goal save and each paid AI action.
2. On **402**, show purchase CTA to the credits screen.
3. Disable double-tap on **Save goal** and **Generate insight**.
4. After Razorpay success, call **verify** then refresh balance; do not assume instant webhook delivery.

## Free vs paid summary

| Action | Credits |
|--------|---------|
| Build plan (`get-plan`) | Free |
| Read daily insight | Free |
| Read goal summary (non-AI fields) | Free |
| **Create / save goal** | **Paid (10 default)** |
| Generate coach / daily / summary AI | Paid (first time only per idempotency rules) |
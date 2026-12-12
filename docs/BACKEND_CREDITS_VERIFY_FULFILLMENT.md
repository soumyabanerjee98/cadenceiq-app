# Credits: synchronous verify fulfillment (backend handoff)

**Audience:** CadenceIQ API / credits service maintainers  
**Mobile coordination:** Ship with the mobile release that implements the confirmation waiter and extended verify response parsing (December 2025).

## Summary

On live, the mobile app calls `POST /api/credits/verify` immediately after the Razorpay SDK reports payment success. If fulfillment only happens asynchronously (e.g. Razorpay webhook → internal job → database), the verify response can return `fulfilled: false` and `GET /api/credits/balance` can still show the pre-purchase balance. Users see a failed purchase or stale balance even though Razorpay captured payment.

The mobile app will retry verify and poll balance/purchase status as a safety net, but **this release requires the server to fulfill purchases synchronously inside the verify handler** so the common path is correct without waiting on webhooks.

## Required behavior

On `POST /api/credits/verify` with a **valid** Razorpay payment signature for the given order:

1. Validate `purchaseId` belongs to the authenticated user and matches the order.
2. Verify Razorpay signature (`razorpayOrderId`, `razorpayPaymentId`, `razorpaySignature`).
3. In a **single database transaction**:
   - Set purchase `status` to `paid`, set `paidAt` if applicable.
   - Append the credit ledger delta (same amount as checkout `credits`).
   - Commit before sending the HTTP response.
4. Return **200** with the extended JSON below.

The Razorpay webhook (`payment.captured`) must remain **idempotent**: if verify already fulfilled the purchase, the webhook must not grant credits again (`duplicate` handling).

Do **not** return `fulfilled: false` with the intent that the client should “wait for webhook.” Use `fulfilled: false` only when the payment **cannot** be confirmed (invalid signature, wrong order, purchase not pending, etc.).

## `POST /api/credits/verify`

### Request (unchanged)

```json
{
  "purchaseId": "uuid",
  "razorpayOrderId": "order_...",
  "razorpayPaymentId": "pay_...",
  "razorpaySignature": "..."
}
```

Auth: same as other credits routes (session/token + `x-api-key`).

### Response (extended contract — required for coordinated release)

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

| Field | Type | Required | Notes |
|-------|------|----------|--------|
| `fulfilled` | boolean | yes | `true` when this request granted credits or purchase was already fulfilled |
| `duplicate` | boolean | yes | `true` on idempotent retry for an already-fulfilled payment |
| `credits` | number | yes | Credits granted for this purchase (pack size) |
| `creditBalance` | number | **yes** | User’s balance **after** fulfillment; sum of ledger deltas |
| `purchaseStatus` | string | **yes** | `paid` on success; use `failed` only for terminal failure |
| `paidAt` | string (ISO 8601) | optional | When purchase moved to `paid` |

On the happy path after a valid signature, **`fulfilled` must be `true`**, **`purchaseStatus` must be `paid`**, and **`creditBalance` must reflect the new ledger total** in the same response. Avoid returning `purchaseStatus: "pending"` after verify succeeds.

### Error semantics

| HTTP | Meaning | Client behavior |
|------|---------|-----------------|
| 4xx | Invalid signature, wrong user, unknown purchase, not pending | Do not treat as paid; show error |
| 5xx | Transient server error | Safe to retry verify (idempotent) |

## `GET /api/credits/purchases`

Purchase list must be **consistent** with the ledger updated in verify:

- Checkout creates a row with `status: "pending"`.
- Successful verify sets `status: "paid"` in the same transaction as the ledger write.
- Mobile may poll this list by `purchaseId` during fallback confirmation.

Documented statuses: `pending`, `paid`, `failed`, `refunded`.

## `GET /api/credits/balance`

Returns `{ "balance": <int> }`. After successful verify, balance must match `creditBalance` from the verify response (same transaction / read-your-writes).

## Idempotency

| Scenario | Expected response |
|----------|---------------------|
| First successful verify | `fulfilled: true`, `duplicate: false`, updated `creditBalance` |
| Retry with same `razorpayPaymentId` / already `paid` purchase | `fulfilled: true`, `duplicate: true`, current `creditBalance` |
| Webhook after verify fulfilled | No additional ledger delta |

## Webhook (unchanged role)

`POST /api/credits/webhook` — `X-Razorpay-Signature`, events such as `payment.captured`.

- Backup path if mobile verify is never called.
- Must not double-grant when verify already fulfilled.

## Acceptance criteria (QA)

- [ ] After Razorpay test payment, **first** verify call returns within SLA (e.g. &lt; 2s) with `fulfilled: true`, `purchaseStatus: "paid"`, and correct `creditBalance`.
- [ ] `GET /api/credits/balance` immediately after verify matches `creditBalance`.
- [ ] Purchase appears as `paid` in `GET /api/credits/purchases` without delay.
- [ ] Delayed or replayed webhook does **not** increase balance twice.
- [ ] Repeating verify with same payment ids returns `duplicate: true` and stable balance.
- [ ] Invalid signature returns 4xx and does not change balance.
- [ ] Under load / slow DB, verify still commits ledger before HTTP 200 (no “async fulfill only”).

## Mobile behavior (reference)

After SDK success, the app will:

1. Call verify up to 5 times with exponential backoff on transient failures.
2. If needed, poll balance and purchases for up to ~60s.
3. Treat Razorpay success as “paid”; show soft success if server confirmation times out but payment succeeded at Razorpay.

Mobile depends on this contract for the coordinated release.
---
type: Reference
title: Swift and Zig API parity baseline
description: Compare both SDK endpoint trackers against a single dated OpenAPI snapshot and distinguish endpoint coverage from contract parity.
tags: [api, coverage, roadmap, parity]
sources:
  - resource: https://openrouter.ai/openapi.json
    title: OpenRouter OpenAPI specification
  - resource: ../../PLAN.md
    title: Prioritized cross-language API work
---

# Swift and Zig API parity baseline

The SDKs aim to support the same HTTP API with idiomatic language-specific
interfaces. [PLAN.md](../../PLAN.md) owns priorities; the
[endpoint tracker](endpoint-coverage.md) owns current Swift implementation status.

## Snapshot and method

The official specification was retrieved once on **2026-10-30**:

- SHA-256: `57f7ae9cfd167639fa0ed7692133d489db720a32eaab7d592fc16d65e372143c`.
- Unique method/path operations: **145**.
- Swift tracker baseline: commit `88d01dfd3b5b7bf74c352544000c7eaeb2f5786c`.
- Zig tracker baseline: commit `5ae5da52523c28cc8dcd7cf7cf971d9f32a64a70`,
  `docs/api/coverage.md` in the sibling Zig repository.

Counts expand combined HTTP verbs, deduplicate repeated summary/detail rows, and
normalize path parameter names, so `{id}` and `{workspace_ref}` do not create
false differences. Implemented sets come from tracker tables, not an independent
fresh source audit of every route. BYOK contracts and selected parity findings
were checked against source and the saved specification.

## Before the BYOK milestone

| Tracker inventory | Swift | Zig |
|---|---:|---:|
| Implemented current-snapshot operations | 57 | 137 |
| Missing current-snapshot operations | 88 | 8 |
| Retained implemented operations absent from snapshot | 1 | 13 |
| Total implemented tracker operations | 58 | 150 |

The trackers share **57** implemented operations. Zig has **93** operations absent
from Swift: 80 in the snapshot and 13 retained outside it. Swift alone retains
`POST /completions`. These are baseline figures, not a rolling claim about the
latest source. Adding the five BYOK operations increases Swift snapshot coverage
to 62/145 and reduces the Zig-only difference to 88; it does not add upstream
operations or establish schema parity.

### Shared snapshot gaps

Eight snapshot operations are absent from both baseline implemented inventories:

- `GET` / `POST /private-providers`.
- `GET` / `PATCH` / `DELETE /private-providers/{slug}`.
- `PUT /private-endpoints/{id}/parameters`.
- `GET /vault/interns/{internId}/connections`.
- `POST /credits/coinbase` (excluded by Zig's earlier deprecation audit).

An inventory entry is not a promise of account availability or a recommendation
to restore a deprecated operation. Recheck contract and lifecycle before adding it.

### Retained Zig operations outside the snapshot

The 13 retained operations are two benchmark dataset reads (Artificial Analysis
and Design Arena), intern list/create/get/update/delete, and intern chat, daemon,
daemon signing, invoke, provision, and suspend. Spec absence alone does not prove
server-side removal. Keep these separate from current-spec coverage targets.

### December 8 review of retained routes

The December 8 [OpenRouter OpenAPI download](https://openrouter.ai/openapi.json)
contains 198 HTTP operations. Its SHA-256 is
`806993f2526d4b61324f6b410f0f74ba89e54de08bb8fab40a9e2c9b67036fb9`.
This focused review leaves the dated coverage inventory intact.

| Zig routes | Evidence and parity decision |
|---|---|
| `GET/POST /interns`, `GET/PATCH/DELETE /interns/{id}`, `GET /interns/{id}/daemon`, and `POST /interns/{id}/{daemon/sign,invoke,provision,suspend,chat/completions}` | All 11 are absent from the December 8 spec. The official Go SDK tree at [3eec34a](https://github.com/OpenRouterTeam/go-sdk/tree/3eec34acea9eb420b48c1b09918e3b4a537902c2) contains Vault intern operations but no Interns resource, and the former intern-chat guide returned HTTP 404. Defer these routes in Swift and treat the Zig implementations as compatibility surface pending a confirmed upstream contract. Runtime availability for enrolled accounts was not tested. |
| `GET /datasets/benchmarks/artificial-analysis` and `GET /datasets/benchmarks/design-arena` | Both paths are absent from the December 8 spec. OpenRouter [documents the unified benchmark route](https://openrouter.ai/docs/api/api-reference/benchmarks/get-benchmarks) as the way to reproduce legacy per-source result shapes. Use the [unified benchmark API](../guides/benchmarks.md) in both SDKs, and keep the legacy paths as Zig compatibility surface. |

The Vault intern connections route is listed in the current spec and remains a
separate parity gap. Alpha Extractions is also listed and is the next planned
Swift addition. Both route families were reviewed without sending authenticated
requests or modifying Zig.

## October 31 guardrails milestone

The guardrails schema review used a fresh **2026-10-31** snapshot, SHA-256
`745ff17775804896bc882ec6655cb082cf45a9ba36628fc724cb44c5c556380d`.
It contains **146** operations: the sole route addition relative to October 30
is `POST /api/alpha/extractions`, with an `https://openrouter.ai` server override.
All 13 guardrail operation definitions are unchanged between the two snapshots.

With BYOK and all guardrail routes implemented, Swift's tracker covers **75/146**
operations, with 71 missing and one retained legacy operation. Against the same
Zig tracker revision above, the trackers share 75 operations; Zig has 75 remaining
tracker-only operations and Swift alone retains legacy completions. Zig covers
137/146 current-snapshot operations, with nine missing and 13 retained outside it.
These counts still measure endpoint presence, not complete policy-field parity.

## October 31 observability milestone

Observability support uses the verified October 31 snapshot and digest above.
A later download attempt failed validation and was not used as an audit source.
With all five destination routes added, Swift's tracker covers **80/146**
operations, with 66 missing and one retained legacy operation. The trackers now
share 80 operations; Zig has 70 remaining tracker-only operations, while Swift
alone retains legacy completions. Zig's snapshot coverage remains 137/146.

Common metadata and structured filters are typed; provider configs remain
extensible objects. Both request and response configs must be treated as
sensitive. Endpoint parity does not imply fully typed provider-schema parity or
verified forwarding behavior.

## October 31 presets milestone

The seven preset routes use the same verified snapshot. The POST descriptions
explicitly create configuration or new versions, not inference; non-overlapping
request fields are ignored server-side. Swift preserves the supplied body and
returns preset/version metadata using ordinary JSON transport.

Swift's tracker now covers **87/146** snapshot operations, with 59 missing and one
retained legacy operation. Against the Zig baseline, 87 operations are shared and
63 remain Zig-only; legacy completions remains Swift-only. This is route parity,
not proof of provider-field parity or live account authorization.

## November 3 external-user milestone

The five external-user routes use the verified October 31 snapshot above; a fresh
November 3 snapshot was not successfully saved and validated. The contract
explicitly defines repeatable soft deactivation, reactivation through PATCH,
and no inference-access enforcement. Swift's bodyless delete operation requires
HTTP 204 and shares existing auth, header, error, and opt-in retry handling.

Swift's tracker now covers **92/146** operations in that dated snapshot, with 54
missing and one retained legacy operation. Against the same Zig baseline, 92
operations are shared and 58 remain Zig-only; legacy completions remains
Swift-only. The reviewed Zig model uses floating-point totals where the schema
requires integers. No fresh-spec coverage or live-account verification is implied.

## November 3 organization-settings milestone

GET/PATCH organization settings use the same verified October 31 snapshot; a fresh
download returned HTTP 403 and was not used as a contract source. The only writable
field is the required filtered-dashboard-catalog Boolean. Swift transmits false
explicitly and does not invent nullable/omitted PATCH settings. The preference
does not change inference eligibility or API-key model-catalog filtering.

Swift's tracker now covers **94/146** operations in the dated snapshot, with 52
missing and one retained legacy operation. Against the same Zig baseline, 94
operations are shared and 56 remain Zig-only; legacy completions remains
Swift-only. Offline validation does not establish organization entitlements or
live dashboard behavior.

## December 9 coverage audit

The [OpenRouter OpenAPI snapshot](https://openrouter.ai/openapi.json) contains
139 paths and 198 operations. Its SHA-256 is
`6a53e9a530fcf9d32a4a3530afdcc74dce798ddd35a75b8c109812655d6df5f0`.
The comparison uses Swift `6c9a996feff991c4b19db4265aedcba87f79678b` and
[Zig `5ae5da5`](https://github.com/godsarmy/openrouter-zig-sdk/blob/5ae5da52523c28cc8dcd7cf7cf971d9f32a64a70/docs/api/coverage.md).

| Result | Swift | Zig |
|---|---:|---:|
| Documented current operations | 143 | 136 |
| Current operations missing | 55 | 62 |
| Implemented tracker entries outside the snapshot | 1 | 14 |

Both SDKs cover the same 136 current operations. Swift additionally covers
private provider management (five operations), Vault intern connections, and
alpha Extractions. Swift retains legacy completions. Zig retains the 13
[intern and benchmark operations](#december-8-review-of-retained-routes) and the
standalone private-endpoint pricing PUT. The current spec places pricing and
declared parameter updates on the main private-endpoint PATCH.

The [endpoint tracker](endpoint-coverage.md) lists all 55 Swift gaps. The
priorities below reflect contract dependencies and the existing SDK surface.

| Priority | Family | Missing operations | Scope |
|---|---|---:|---|
| 1 | Audio and rerank discovery | 5 | Add four audio catalog reads and one rerank model listing. The transcription contract accepts JSON and multipart, so the existing encoding difference alone is not a route gap. |
| 2 | Batch lifecycle, preset management, and async media | 8 | Add batch results and cancellation, preset deletion and restoration, and image and speech job creation and retrieval. |
| 3 | Guardrail policies and SCIM | 36 | Review the entitlement and authorization contracts for 33 guardrail policy and assignment operations and three SCIM organization-role mapping operations. |
| Deferred | Credits | 6 | Leave the deprecated Coinbase route deferred. Review the five machine-payment operations independently before adding purchase support. |

This comparison uses documented route presence. It does not validate request and
response field parity, account entitlements, or live behavior.

## Repeat the comparison

Save one official JSON snapshot, retain its digest with the audit, and run:

```bash
python3 scripts/compare_api_coverage.py \
  --spec /path/to/openapi.json \
  --swift docs/reference/endpoint-coverage.md \
  --zig ../openrouter-zig-sdk/docs/api/coverage.md
```

Use the historical tracker revisions above to reproduce baseline numbers; running
against current trackers intentionally reports subsequent implementation changes.
The original download lives in the review workspace, not in the repository;
refetching the URL may produce different bytes and is a new baseline.

This route comparison does not prove request/response field parity, auth-header
behavior, server overrides, streaming semantics, entitlements, or live availability.
The usual API base is `https://openrouter.ai/api/v1`; alpha Decisions and Extractions
override it with `https://openrouter.ai`. BYOK, guardrails, and observability inherit
the usual base and require management authentication, as do preset management
operations. Preset POST semantics are resolved; Zig's wording/body rewrite still
needs alignment. Audio encoding, Responses fields, and image streaming remain
separate contract work in the plan.

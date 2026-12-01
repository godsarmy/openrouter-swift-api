# Swift / Zig API parity TODOs

## Goal and review baseline

Both SDKs should implement the same OpenRouter HTTP API and observable wire
contracts, with idiomatic language-specific interfaces. Matching method names,
memory ownership, or async iteration syntax is not required. Endpoint presence
alone does not establish request, response, error, or streaming parity.

Source review on **2026-10-30**:

- Swift: `2532304ac772dc597477e829473787e9d6435732`.
- Zig: `5ae5da52523c28cc8dcd7cf7cf971d9f32a64a70`, reviewed locally at
  `/home/amyma/proj/openrouter-zig-sdk`.
- Zig evidence: `src/client.zig`, endpoint modules in `src/`, and
  `docs/api/coverage.md`. Paths prefixed with `Zig:` below refer to that repository.
- Swift evidence: [client construction](Sources/OpenRouter/Public/OpenRouterClient.swift),
  [endpoint implementations](Sources/OpenRouter/Public/Client/),
  and [endpoint coverage](docs/reference/endpoint-coverage.md).

This is a source-level planning review, not live-service authorization testing
or an exhaustive field-by-field audit. Zig is a useful implementation reference,
not the authority for upstream contracts. Keep the endpoint tracker canonical for
implemented status; this plan owns cross-language priorities and acceptance work.
No Zig files were changed by this review.

The client has since been modularized into same-module family extensions without
changing public API names or endpoint behavior; see
[client and model source layout](docs/development/client-layout.md). The legacy
model bundle is also extracted into domain files with unchanged declarations.
Continue new APIs in
their appropriate family files; endpoint coverage targets below are unchanged.

## P0 — Establish a comparable baseline

- [x] Compare both method/path inventories against the **same saved OpenAPI
  snapshot**, recording its date and digest. Normalize path parameter names and
  expand combined HTTP verbs. Distinguish current-spec, retained/non-spec,
  deprecated, and unimplemented operations rather than comparing headline counts.
  Results and limitations: [shared snapshot baseline](docs/reference/sdk-parity.md).
- [x] Record a repeatable cross-SDK route diff with
  `scripts/compare_api_coverage.py`; snapshot auth and the known server override
  are recorded in the baseline. This is an explicit review tool, not a CI gate
  or a full auth/server-override validator.
- [x] Resolve preset POST semantics: the verified October 31 specification says
  configuration writes/new versions, not inference. Zig's coverage wording and
  chat-body `stream = false` rewrite still need correction.
- [ ] Resolve audio request encoding: Zig transcription serializes JSON
  `input_audio` (`Zig: src/audio.zig`), whereas Swift constructs a multipart file
  upload. Check the current official contract, not whichever SDK was implemented first.
- [ ] Track common upstream gaps, not just differences: neither SDK implements
  `GET /vault/interns/{internId}/connections`, listed in Swift's dated spec
  inventory and acknowledged as missing in Zig's coverage. Reconfirm its contract
  and availability in the shared snapshot before scheduling implementation.

## P1 — Close coherent Swift management API gaps

These groups are implemented in Zig and absent from Swift at the review baseline.
BYOK, guardrails, observability destinations, presets, external-user management,
and organization settings are implemented. The server-tool catalog and analytics
meta/query are implemented, along with the unified benchmark catalog and task
classification market shares. Public app rankings and session costs are also implemented.
Generation feedback completes this data and discovery milestone.
Continue with private endpoints before expanding pagination convenience APIs.

- [x] **BYOK (5 operations):** list/create at `/byok`; get/update/delete at
  `/byok/{id}`. Reference: `Zig: src/byok.zig`, `ByokResource` in `src/client.zig`.
  Preserve management authentication, workspace/provider filters, explicit-null
  versus omitted update values, and request-only provider secrets.
  Swift follows the October 30 schema, including policy fields absent from the
  reviewed Zig models; Zig still needs a BYOK field-parity follow-up.
- [x] **Guardrails (13 operations):** CRUD, global key/member assignment reads,
  per-guardrail assignment reads, and bulk key/member assignment/removal.
  Reference: `Zig: src/guardrails.zig`, `GuardrailsResource`.
  Swift follows the October 31 schema, with typed filters, nullable PATCH fields,
  and current privacy/region/training policies. See [guardrails](docs/guides/guardrails.md).
- [x] **Observability destinations (5 operations):** list/create/get/update/delete.
  Reference: `Zig: src/observability.zig`, `ObservabilityDestinationsResource`.
  Swift uses the verified October 31 snapshot, common typed metadata and filters,
  extensible object configs, and config-redacted diagnostics. Provider-specific
  config validation remains server-owned; see [observability](docs/guides/observability.md).

For each group, add Swift resource aliases and models, request/response fixtures,
authentication/query/path tests, omission/null tests where applicable, and error
tests. Keep secrets out of descriptions and logs. Document destructive operations
and ambiguous-mutation retry risks. Update endpoint counts only when implemented.

## P2 — Close remaining Swift endpoint-family gaps

All groups below have Zig implementations; account access and contract stability
must be checked independently before implementation. Split these into bounded
milestones rather than one large port.

- [x] **Presets:** list/get, version list/get, and the three POST configuration
  routes. Configuration-only semantics confirmed from the verified specification.
  Reference: `Zig: src/presets.zig`.
  Swift offers typed and direct JSON-object write bodies, required-nullable version
  handling, safe slug/version escaping, and no stream/body rewriting.
- [x] **External users:** list/create/get/update/delete under `/external-users`.
  Preserve soft-deactivation and HTTP 204 semantics; do not describe deletion as
  revoking inference access. Reference: `Zig: src/end_users.zig`.
  Swift uses the verified October 31 snapshot, required registration fields,
  integer totals, explicit inactive filters, safe IDs/dot-segment rejection, and
  bodyless deletion through the existing authenticated transport execution path.
  Fresh November 3 snapshot retrieval was not successfully validated.
- [x] **Organization settings:** GET/PATCH `/organization/settings`.
  Reference: `Zig: src/organization.zig`.
  Swift preserves the required filtered-dashboard-catalog Boolean, including false;
  no null clearing or default omission is invented. Member APIs remain available.
  Contract source remains the verified October 31 snapshot, not a fresh download.
- [x] **Server-tool catalog:** GET `/tools` and `/tools/{name}`, typed models,
  optional offset/limit/API-format filters, native model details, safe name escaping,
  and offline fixtures. Focused November 4 schema review; cross-SDK field parity
  and live alias-redirect validation remain unverified. See [catalog guide](docs/guides/server-tools.md).
- [x] **Analytics meta/query:** GET `/analytics/meta` and POST `/analytics/query`,
  typed query and metadata models, classifier options, dynamic rows, and offline fixtures.
  Focused November 4 schema review; live management-key access and cross-SDK field
  parity remain unverified. See [analytics guide](docs/guides/analytics.md).
- [x] **Benchmarks:** GET `/benchmarks` with all documented filters, four typed
  result variants, and source attribution metadata. Reviewed the endpoint schema
  on November 30 and verified with offline fixtures. Live behavior and Zig field
  parity remain unverified. See [benchmark results](docs/guides/benchmarks.md).
- [x] **Task classifications:** GET `/classifications/task` with the optional
  seven-day window, typed market shares, and attribution guidance. Reviewed the
  November 30 OpenAPI schema and verified the wire behavior with offline fixtures.
- [x] **App rankings:** GET `/datasets/app-rankings` with date, category, sort,
  and offset filters, exact token counts, and attribution guidance. Reviewed the
  November 30 OpenAPI schema and verified wire behavior with offline fixtures.
- [x] **Session costs:** GET `/datasets/session-cost` with harness, model, turn
  range, and offset filters, typed median USD costs, and nullable snapshot
  metadata. Reviewed the November 30 OpenAPI schema and verified wire behavior
  with offline fixtures.
- [x] **Generation feedback:** POST `/generation/feedback` with management-key
  authentication, typed request and confirmation, and opt-in retries. Reviewed
  the November 30 OpenAPI schema and verified wire behavior, including HTTP 409
  and timeout handling, with offline fixtures.
- [ ] **Private endpoints:** list/get/create/update/delete, activate, disable,
  enable, validate, and pricing update. Preserve entitlement requirements,
  decimal-string pricing, and partial-failure draft data.
  Reference: `Zig: src/private_endpoints.zig`.
- [ ] **SCIM:** group listing, mapping CRUD/list, and sync-job create/get.
  Preserve explicit membership-retention choices and asynchronous job semantics.
  Reference: `Zig: src/scim.zig`.
- [ ] **Container files:** list/get/content/promote; preserve cursor behavior,
  buffered binary responses, and quota-affecting promotion semantics.
  Reference: `Zig: src/containers.zig`.
- [ ] **Vault:** workspace/intern secret metadata, put/delete, effective metadata,
  and secret copy. Preserve secret boundaries, workspace scope, and HTTP 204.
  Reference: `Zig: src/vault.zig`.
- [ ] **OAuth infrastructure:** public JWKS and token exchange, separate from the
  existing authorization-code exchange. Verify form encoding and suppression of
  client API-key headers. Reference: `Zig: src/oauth.zig`.
- [ ] **System One / alpha Decisions:** preserve the alpha operation's server
  override, rather than blindly using the normal `/api/v1` base.
  Reference: `Zig: src/decisions.zig`.
- [ ] **Retained Zig routes outside Swift's dated spec inventory:** evaluate intern
  lifecycle/chat/daemon/invoke/provision/suspend and the Artificial Analysis and
  Design Arena dataset routes. Decide explicitly whether to support them in both
  SDKs; absence from a newer spec alone does not prove removal.
  Reference: `Zig: src/interns.zig`, `src/datasets.zig`.

## P3 — Align behavior on shared endpoints

- [ ] **Zig follow-up: external-user totals.** The reviewed schema requires an
  integer `total_count`; Zig currently models it as `f64`. Align integer validation
  with Swift, without inventing hard-deletion or inference-access semantics.
- [ ] **Zig follow-up: preset semantics.** Correct inference labels for preset
  configuration writes and stop forcing chat `stream = false`. Preserve the
  supplied body, server-owned config selection, nullable version references, and
  required nonnull config objects; review path escaping and version-write retries.
- [ ] **Zig follow-up: observability policies.** Add regions and all four broadcast
  flags to request/response models, align required response/count fields and safe
  ID escaping, and review sensitive config/filter diagnostics. Preserve explicit
  clear semantics for API-key hashes and filters; config itself is not top-level
  nullable in the reviewed schema. Typed filter values must remain string/number.
- [ ] **Zig follow-up: guardrail policies.** Add the snapshot-backed region, xAI
  ZDR, safety-retention, publication/training, first-party-harness, and BYOK-budget
  fields missing from the reviewed Zig models. Align nullable PATCH clearing,
  required response/count fields, path escaping, and typed builtin scan scopes.
  Zig already accepts create `workspace_id`; do not treat that as an endpoint gap.
- [ ] **Zig follow-up: BYOK policies.** Match Swift's snapshot-backed fields:
  `allowed_api_key_hashes`, `is_required`, `is_byok_only`, `declared_region`, and
  `declared_zdr`, and nullable PATCH name/policy handling. Check required response
  fields as well; endpoint presence in both SDKs does not establish field parity.
- [ ] **Zig follow-up: image SSE.** Swift already supports incremental image
  events, terminal/error validation, and buffered JSON fallback; Zig currently
  forces buffered `stream: false`. Match observable behavior, not Swift types.
- [ ] **Both: Responses field/event parity.** Compare request/input/output fields,
  function tools, function-call/output and reasoning replay, event deltas, unknown
  fields, and completion/error handling. Keep additional beta Responses fields
  explicitly deferred until confirmed; raw payload access is not full typed parity.
- [ ] **Both: chat and embeddings models.** Compare routing/privacy/filter/price
  options, embedding options, tool calls, usage/cache metadata, and stream errors
  with shared JSON fixtures. Current review does not establish field-level parity.
- [ ] **Both: audio/files/batches.** Settle transcription encoding; compare binary
  Content-Type, provider file variants, nullability, batch serialization ordering,
  and deletion outcomes. Raw versus typed payloads may differ if wire behavior agrees.
- [ ] **Zig follow-up: fallback helpers.** Evaluate Swift's opt-in chat fallback
  behavior, especially forbidding fallback after stream output has been emitted.
- [ ] **Legacy policy:** Swift retains `POST /completions`, absent from Zig. Decide
  whether to add it to Zig or document it as an intentional compatibility exception.

## Completion and verification

- [ ] For each milestone, use equivalent offline fixtures in both SDKs to check
  method/path, auth, headers, query/body serialization, response/error decoding,
  and streaming termination where applicable. Do not infer parity from compilation.
- [ ] Run each SDK's relevant tests for implementations changed there. Live tests
  remain opt-in, account/entitlement-dependent, and potentially chargeable.
- [ ] Refresh both inventories at the same baseline and record any intentional
  exceptions. Do not mark parity complete while endpoint or contract gaps remain.

Pagination helpers for other offset-based resources and cursor-based files/batches
remain useful but secondary to API parity. Apple-platform validation remains a
Swift release requirement, independent of cross-language parity.

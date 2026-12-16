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

## Open baseline questions

The [shared snapshot baseline](docs/reference/sdk-parity.md) records the route
comparison, snapshot digest, and scope. Use `scripts/compare_api_coverage.py`
to repeat the route comparison.

- [x] **Audio request encoding:** the December 9 transcription contract accepts
  both JSON and multipart. Field and provider behavior parity remains a follow-up.
- [x] **Vault intern connections:** Swift implements connection listing and
  typed routing metadata. Zig parity remains open.

## Remaining Swift endpoint families

The management and data/discovery milestones shipped in v0.7.0. See the
[changelog](CHANGELOG.md) and [endpoint coverage](docs/reference/endpoint-coverage.md)
for completed work. Swift implements private endpoints and SCIM workspace mappings and sync jobs. Container files and Vault secret management are implemented. OAuth infrastructure, System One, and alpha Decisions are implemented. Alpha Extractions is implemented. Vault intern connections are implemented. Private provider management is implemented. The December 9 coverage audit is complete. Audio and rerank model discovery is implemented. Batch results and cancellation are implemented. Preset deletion and restoration are implemented. Async image and speech jobs are implemented. SCIM organization-role mappings are implemented. Account guardrail policies are implemented. Budget guardrail policies are implemented. Moderation guardrail policies are implemented. Model availability guardrail policies are implemented. Capacity guardrail policies are next.

Check upstream contracts and account access before each milestone. Add resource
aliases and typed models, with offline coverage for authentication, query/path
encoding, omission and null handling, and API errors. Keep secrets out of
diagnostics and document destructive operations and retry behavior.

- [x] **Private endpoints:** CRUD, activate, disable, enable, validate, and pricing
  updates. Swift follows the current OpenAPI PATCH contract for pricing and uses
  the typed HTTP 422 draft data for recovery.
  [Usage and retry guidance](docs/guides/resources.md#private-endpoints).
- [x] **SCIM:** group listing, workspace mapping CRUD/list, and sync-job create/get.
  [Usage and membership retention](docs/guides/resources.md#scim).
- [x] **SCIM organization-role mappings:** list, create, and delete.
- [x] **Container files:** list, metadata, buffered downloads, and promotion to
  durable workspace storage. [Usage and pagination](docs/guides/resources.md#container-files).
- [x] **Vault:** workspace and intern secret metadata, writes and deletes,
  effective metadata, and secret copy. [Usage and scope](docs/guides/resources.md#vault).
- [x] **OAuth infrastructure:** public JWKS and form-encoded token exchange.
  [Workload identity usage](docs/guides/resources.md#oauth-workload-identity).
- [x] **System One / alpha Decisions:** typed questions and answers on both routes,
  with the alpha server path resolved separately. [Usage](docs/guides/resources.md#decisions).
- [x] **Alpha Extractions:** typed fields and answers with shared alpha URL
  resolution. [Usage](docs/guides/resources.md#alpha-extractions).
- [x] **Private provider management:** list, create, get, update, and delete.
  [Usage](docs/guides/resources.md#private-providers).
- [x] **Coverage audit:** [December 9 Swift and Zig comparison](docs/reference/sdk-parity.md#december-9-coverage-audit).
- [x] **Audio and rerank discovery:** speech and transcription model list
  and detail routes and the rerank model list.
- [x] **Batch lifecycle:** paginated results and cancellation.
- [x] **Preset lifecycle:** archive and restore presets.
- [x] **Async media:** image and speech job creation and retrieval.
- [x] **Account guardrail policies:** list, create, replace, and delete.
- [x] **Budget guardrail policies:** list, create, get, replace, and delete.
- [x] **Moderation guardrail policies:** list, create, get, replace, and delete.
- [x] **Model availability guardrail policies:** list, create, get, replace, and delete.
- [ ] **Remaining guardrail policies:** verify the new policy and assignment contracts
  including SCIM group assignments and opt-outs.
- [ ] **Credits:** evaluate machine-payment support separately. Keep the
  deprecated Coinbase route deferred.
- [x] **Retained Zig routes:** defer the intern surface in Swift pending a
  confirmed upstream contract. Use unified benchmarks in both SDKs.
  [December 8 review](docs/reference/sdk-parity.md#december-8-review-of-retained-routes).

## Align behavior on shared endpoints

- [ ] **Zig follow-up: external-user totals.** The reviewed schema requires an
  integer `total_count`; Zig currently models it as `f64`. Align integer validation
  with Swift, without inventing hard-deletion or inference-access semantics.
- [ ] **Zig follow-up: preset semantics.** The October 31 specification defines
  preset POSTs as configuration writes. Correct inference labels and stop forcing chat `stream = false`. Preserve the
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

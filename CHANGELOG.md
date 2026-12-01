# Changelog

All notable changes to this package will be documented in this file.

This project follows semantic versioning once public releases are tagged.

## Unreleased

- Added management-key generation feedback with typed confirmation, optional comments, and opt-in retries.

- Added aggregate session costs with harness, model, turn-range, and pagination filters and typed snapshot metadata.

- Added public app rankings with date, category, sort, and pagination filters and exact token totals.

- Added task classification market shares with a typed seven-day window, macro-category totals, and top models per task.

- Added the unified benchmark catalog with typed results for Artificial Analysis, Design Arena, and OpenRouter evaluations and search benchmarks.

- Extracted the legacy API model bundle into 18 domain files in the same module, preserving all 142 declarations, public names, defaults, Codable behavior, and private helper access. Existing domain model files remain unchanged.
- Split client endpoints/resource facades into same-module family extensions and extracted configuration, options, errors, shared streaming, multipart, and path helpers. Public names, signatures, defaults, and declaration bodies are preserved; no endpoint coverage or behavior changes are intended.
- Added management-key organization settings GET/PATCH APIs with a required filtered-dashboard-catalog Boolean, explicit false encoding, and unchanged organization member APIs. Dated-snapshot coverage is now 94/146 operations.
- Added all five management-key external-user registration APIs, explicit inactive filtering, integer totals, safe tracking-ID paths, and HTTP 204 soft deactivation without JSON decoding. Registration state does not enforce inference access. Dated-snapshot coverage is now 92/146 operations.
- Added all seven preset configuration/version APIs with management authentication, typed or direct JSON-object write bodies, nullable version models, and no inference/SSE or body rewriting. Snapshot coverage is now 87/146 operations.
- Added all five management-key observability destination APIs, common typed metadata and filters, extensible provider config objects, nullable PATCH clearing, soft-deletion confirmation, and config-redacted diagnostics. Snapshot coverage is now 80/146 operations.
- Added all 13 management-key guardrail operations: policy CRUD, global/scoped key/member assignment listing, and bulk assignment/removal. Models include current privacy, region, budget, training, and typed content-filter settings with explicit nullable PATCH updates.
- Refreshed endpoint inventory to the October 31 146-operation snapshot; Swift implements 75 operations. Alpha Extractions remains unimplemented.
- Added management-key BYOK list/create/get/update/delete APIs, typed masked responses, secret-redacted requests, and explicit omit/null/value PATCH settings.
- Added a repeatable Swift/Zig tracker comparison tool and a shared 145-operation OpenAPI baseline; Swift now implements 62 operations in that snapshot.
- Added on-demand async member pagination via `workspaces.members` and `organization.members`, with independent iterators, cancellation checks, and terminal error propagation. Existing page methods remain available.

## 0.6.0 - 2026-10-29

### Added

- Native image SSE via `images.stream` and `createImageStream`, with typed raw-preserving events, provider errors, strict completion validation, cancellation, and buffered JSON fallback.
- Workspace create/update/delete and bulk member add/remove, with nullable settings and explicit default-workspace deletion confirmation.
- Organization member listing with typed profiles and offset/limit pagination.
- Workspace budget list/get/upsert/delete with typed intervals and optional workspace-wide BYOK configuration.
- Workspace member listing via `workspaces.listMembers` and `listWorkspaceMembers`, reusing typed workspace memberships with offset/limit pagination and total count.

### Compatibility and operational notes

- No source-breaking changes to existing public declarations were identified in the v0.5.0-to-v0.6.0 source review. Existing signatures and enum cases remain unchanged; this is not an ABI guarantee.
- Existing buffered image APIs retain their behavior. Native image SSE requires a valid completion and `[DONE]`; non-streaming providers yield a buffered synthetic event. Partial images are not concatenated or mapped to final-image identities. Cancellation does not guarantee that billing stops.
- Workspace, organization member, and budget operations require management keys. Pagination is manual. Default workspace member listing includes all organization members through implicit membership.
- Workspace updates distinguish omitted, null, and assigned settings with `WorkspaceField`. Workspace deletion is irreversible; default-workspace deletion requires explicit opt-in and disables unscoped inference keys. Active workspace keys and SCIM policies can restrict membership changes or deletion.
- Budget changes enforce immediately. Limits must satisfy the server's interval hierarchy; the BYOK setting applies workspace-wide. Deleting a budget removes only that interval and preserves the BYOK setting.
- Validation used offline tests; no paid generation or destructive live management calls were performed for this release.

### Documentation

- Added image streaming, workspace management, organization/member listing, and budget examples and limitations; endpoint coverage now records 57 of the 139 operations in the audited specification.

## 0.5.0 - 2026-10-28

### Added

- Read-only workspace list/get with typed settings, offset/limit pagination, and UUID-or-slug lookup.
- File listing, metadata retrieval, and buffered content downloads with native/OpenAI/Anthropic response shapes, pagination fields, and workspace/provider filters.
- Explicit irreversible file deletion with validated confirmation markers; unknown response shapes do not report confirmed success.
- Batch submission, listing, retrieval, and terminal artifact deletion, with inline requests, repeated status filters, raw endpoint-specific results, and separate OpenRouter/upstream cleanup outcomes.
- Image-model and provider-endpoint discovery with typed architecture/pricing fields and dynamic capability descriptors.
- Non-streaming image generation via `images.create` and `createImage`, with image references, provider options, base64 outputs, typed usage, and preserved raw payloads.

### Compatibility and operational notes

- No source-breaking changes to existing public declarations were identified in the v0.4.0-to-v0.5.0 review. Existing method signatures and enum cases are unchanged; this is not an ABI guarantee.
- Existing file uploads still return `FileMetadata`; provider-backed uploads remain unimplemented. Retrieval supports provider-shaped responses without changing upload behavior.
- Raw-backed response envelopes encode their authoritative `rawPayload`; changing typed snapshot properties alone does not rewrite that JSON.
- Batch creation submits real work and can incur charges. Submission uses ordered metadata before inline requests; HTTP 202 means accepted for asynchronous validation, not completed.
- File deletion is irreversible. Batch deletion purges terminal request/result artifacts, not running jobs or billing/audit records; upstream deletion may be unsupported. Neither runs automatically.
- Image generation always sends `stream: false` and buffers base64 output. Native image SSE remains unsupported; the SDK does not render, save, or download images automatically.
- Retries default to disabled. There is no automatic batch polling, cancellation, or webhook receiver. Paid generation/submission and real deletion were not used during testing.

### Documentation

- Reconciled the endpoint tracker with the official OpenAPI inventory and documented method-aware coverage, legacy compatibility, provider shapes, billing/retention limits, and new resource examples.

## 0.4.0 - 2026-10-25

### Added

- Unauthenticated authorization-code exchange with optional PKCE via `auth.keys.exchange` and `exchangeAuthCodeForAPIKey`, credential-redacted models, and keyless client initialization for exchange.
- `TypedChatTool` for typed chat function arguments and JSON tool results, with explicit schemas and application-controlled execution.
- Typed streaming tool-call deltas and a manual `ChatToolCallAccumulator`, with per-choice assembly and rejection of incomplete, conflicting, or duplicate-ID calls before typed decoding.
- `Content.null` to decode and replay chat messages with explicit null content; missing content remains rejected.

### Fixed

- Reject exchange before sending when an injected session has a session-level Authorization header; debug logging tests cover credential-free success and error events.
- Document cancellation checks before streamed tool-call finalization and retain tool schemas in follow-up request examples.

### Compatibility and limitations

- Exhaustive switches over `Content` must handle `.null`; exhaustive switches over `OpenRouterError` must handle `.unauthenticatedSessionRequired`.
- Existing `Delta(role:content:)` calls remain valid, but two-argument initializer references must use an explicit closure because the initializer now also accepts `toolCalls`; see the versioning guide for migration.
- Exchange needs a session without Authorization in `httpAdditionalHeaders`; configuring a client API key does not send that key with exchange.
- Streaming assembly is explicit and buffers arguments. Finalize only after normal stream exhaustion and an explicit cancellation check; the accumulator does not observe SSE `[DONE]` or execute tools.
- Responses API behavior remains beta. Pagination helpers and deferred administrative namespaces remain out of scope.

### Documentation

- Reorganized SDK guides and endpoint coverage into an OKF v0.2 documentation bundle, with typed-tool and streaming round-trip examples.

## 0.3.0 - 2026-08-13

- Added model detail, model count, and user-filtered model discovery APIs.
- Added file uploads with optional workspace targeting.
- Added user activity analytics and daily model-ranking datasets.
- Added current-key metadata and complete management API-key CRUD support.
- Added authorization-code creation with optional PKCE and redacted credential descriptions.
- Added reusable typed PATCH and DELETE transport support with safe dynamic path escaping.
- Improved request-body handling and cross-platform macOS/Linux test coverage.

## 0.2.0 - 2026-07-27

- Added Anthropic-compatible Messages creation and SSE streaming APIs.
- Expanded the beta Responses API with typed/raw events, function tools, stateless function-call/output replay, and reasoning replay support.
- Added reranking and embedding-model discovery APIs.
- Added audio speech synthesis and multipart audio transcription APIs.
- Added the complete video workflow: job creation, polling, buffered content download with Content-Type, and video-model capability discovery.

## 0.1.0-rc.1

- Initial release candidate for core OpenRouter Swift SDK functionality.
- Includes chat completions, streaming chat, embeddings, completions, generations, models, credits, providers, and endpoints.
- Includes reasoning, tool calling, structured output, prompt caching, response caching, web search, multimodal content, usage/cost fields, fallback routing, retries, request options, and typed API error mapping.
- Excludes beta Responses API pending compatibility confirmation.

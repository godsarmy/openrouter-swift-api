# Documentation update log

## 2026-12-15

- Added workspace model availability policy guidance. Swift covers 178 of 198 operations in the December 9 inventory.

## 2026-12-14

- Added workspace moderation guardrail policy guidance. Swift covers 173 of 198 operations in the December 9 inventory.

- Added workspace budget guardrail policy guidance. Swift covers 168 of 198 operations in the December 9 inventory.

## 2026-12-11

- Added account guardrail policy guidance. Swift covers 163 of 198 operations in the December 9 inventory.

- Added SCIM organization-role mapping guidance. Swift covers 159 of 198 operations in the December 9 inventory.

## 2026-12-10

- Added async image and speech job guidance. Swift covers 156 of 198 operations in the December 9 inventory.

- Added preset archive and restoration guidance. Swift covers 152 of 198 operations in the December 9 inventory.

- Added paginated batch results and cancellation guidance. Swift covers 150 of 198 operations in the December 9 inventory.

- Added audio catalog and rerank discovery guidance. Swift covers 148 of 198 operations in the December 9 inventory.

## 2026-12-09

- Refreshed endpoint coverage against the December 9 OpenAPI snapshot. Swift covers 143 of 198 operations and Zig covers 136.

- Added private provider management guidance. The Swift SDK covers 143 of 146 operations in the October 31 inventory.

- Added Vault intern connections guidance. The Swift SDK covers 138 of 146 operations in the October 31 inventory.

## 2026-12-08

- Added alpha Extractions usage and proxy routing guidance. The Swift SDK covers 137 of 146 operations in the October 31 inventory.

- Recorded the retained Zig intern and benchmark route review and scheduled alpha Extractions next.

## 2026-12-07

- Added Decisions examples and alpha URL guidance. The Swift SDK covers 136 of 146 operations in the October 31 inventory.

## 2026-12-05

- Added OAuth workload identity and public signing-key guidance. The Swift SDK covers 134 of 146 operations in the October 31 inventory.

- Added Vault secret scope, metadata, and write guidance. The Swift SDK covers 132 of 146 operations in the October 31 inventory.

## 2026-12-04

- Added container file cursor, binary download, and durable storage guidance. The Swift SDK covers 124 of 146 operations in the October 31 inventory.

- Added SCIM workspace mapping and sync job guidance. The Swift SDK covers 120 of 146 operations in the October 31 inventory.

## 2026-12-01

- Added private endpoint lifecycle, pricing, and draft recovery guidance. The Swift SDK covers 112 of 146 operations in the October 31 inventory.

- Updated the testing guide to record the Xcode toolchain used in macOS CI.

## 2026-11-30

- Added generation feedback usage and retry guidance. The SDK covers 103 of 146 operations in the October 31 inventory.

- Added session cost usage and attribution guidance. The SDK covers 102 of 146 operations in the October 31 inventory.

- Added app rankings usage and attribution guidance. The SDK covers 101 of 146 operations in the October 31 inventory.

- Added task classification examples and attribution guidance. The SDK covers 100 of the 146 operations in the October 31 inventory.

- Added the benchmark query and attribution guide. The SDK covers 99 of the 146 operations in the October 31 inventory.

## 2026-11-04

- **Update**: Added management-key analytics meta/query guidance, classifier grouping and filtering, dynamic rows, server defaults, and truncation/warning handling. Coverage on the dated inventory is now 98/146; benchmarks are the next data/discovery milestone.

- **Update**: Added server-tool catalog list/get guidance, typed discovery metadata, pagination/filter behavior, required nullable fields, and alias redirect limits, using a focused November 4 contract review. Coverage on the dated inventory is now 96/146; analytics is the next data/discovery milestone.

## 2026-11-03

- **Update**: Documented the 18-file legacy model extraction, removed the obsolete bundle assumption, and recorded unchanged public-symbol and whole-declaration token checks without claiming binary or Apple-platform verification.
- **Update**: Documented client family extensions and shared helper boundaries, updated source references, and recorded public-symbol/token preservation checks for the behavior-preserving client extraction.
- **Update**: Documented organization settings, the required Boolean PATCH field, dashboard-only catalog semantics, management-key requirements, and preservation of member APIs; retained the verified October 31 baseline.
- **Update**: Recorded two implemented settings operations (94/146 dated-snapshot coverage) and moved the next milestone to data/discovery APIs, beginning with the server-tool catalog.
- **Update**: Added external-user registration guidance, caller-supplied ID rules, dot-segment restrictions, HTTP 204 deactivation/reactivation, and the distinction from inference authorization; retained an explicitly dated October 31 contract baseline.
- **Update**: Recorded five implemented external-user operations (92/146 dated-snapshot coverage) and moved the next milestone to organization settings.

## 2026-10-31

- **Update**: Added preset configuration/version guidance, confirmed that API-shaped POSTs do not run inference, and documented nullable versions, direct JSON-object bodies, and ambiguous-write retry cautions.
- **Update**: Recorded seven implemented preset operations (87/146 snapshot coverage), split resolved preset semantics from deferred audio encoding, and moved the next milestone to external-user management.
- **Update**: Added observability destination guidance, config sensitivity and redaction limits, explicit forwarding controls, nullable filter updates, and soft-deletion cautions.
- **Update**: Recorded five implemented observability operations (80/146 snapshot coverage), moved the next milestone to presets, and retained Zig field-parity follow-ups.
- **Update**: Added guardrail policy and assignment guidance, nullable updates, content-filter and workspace-enforcement distinctions, mutation cautions, and current-schema parity follow-ups.
- **Update**: Refreshed the endpoint inventory to the 146-operation October 31 snapshot, recording 75 Swift implementations and deferred alpha Extractions; preserved the historical cross-SDK baseline.

## 2026-10-30

- **Update**: Documented BYOK management APIs, nullable PATCH policies, write-only secrets, mutation cautions, and 62/145 snapshot operation coverage; moved the next milestone to guardrails.
- **Update**: Recorded a shared 145-operation OpenAPI snapshot, normalized Swift/Zig tracker comparison, retained-route exceptions, and six newly inventoried management operations.
- **Update**: Added source-referenced Swift/Zig API parity TODOs, prioritized BYOK, guardrails, and observability gaps, and separated shared contract checks and Zig follow-ups from endpoint-presence claims.

## 2026-10-29

- **Update**: Documented on-demand workspace and organization member pagination, cancellation and termination rules, and offset consistency limits; retained deferred scope for other resources.

- **Update**: Finalized v0.6.0 release notes and source compatibility review for native image streaming, workspace management and membership, organization members, and budgets.

- **Update**: Documented workspace member listing, manual pagination, default-workspace implicit membership, typed membership fields, and refreshed endpoint counts.

- **Update**: Documented workspace budget list/get/upsert/delete, interval hierarchy, immediate enforcement, lifetime reset and workspace-wide BYOK semantics; refreshed supported scope and endpoint counts.
- **Update**: Documented organization member listing, management-key pagination and member IDs for workspace membership, corrected stale workspace scope, and refreshed endpoint counts.
- **Update**: Documented workspace create/update/delete and bulk member add/remove, nullable settings, management-key and server restrictions, explicit destructive default-workspace confirmation, and refreshed endpoint counts and deferred scope.

## 2026-10-28

- **Update**: Documented native image SSE, buffered JSON normalization, completion/error and cancellation rules, partial-image handling, and unchanged endpoint counts.
- **Update**: Finalized v0.5.0 release-date and compatibility documentation.
- **Update**: Prepared v0.5.0 release notes and operational compatibility guidance, consolidating feature scope and removing stale claims that file deletion and buffered image generation were still excluded.

## 2026-10-26

- **Update**: Documented buffered image generation, explicit costs, non-streaming enforcement, reference/provider options, base64/usage handling, and refreshed endpoint coverage.

## 2026-10-25

- **Update**: Documented read-only image discovery, provider capabilities/pricing, response preservation, and the distinction from unimplemented image generation; updated navigation and coverage.
- **Update**: Documented terminal batch deletion, distinct upstream cleanup outcomes, irreversible-operation cautions, and the non-cancellation/billing boundaries; updated endpoint coverage.
- **Creation**: Added batch processing guidance for inline requests, explicit costly submission, status/results, wire ordering, billing, and retention; updated navigation and endpoint coverage.
- **Update**: Documented explicit file deletion, approval and retry cautions, confirmation handling, and updated endpoint coverage.
- **Update**: Documented file retrieval, provider response shapes, pagination and download limits, and updated endpoint coverage without claiming provider-backed upload support.
- **Update**: Added workspace list/get examples, management-key and pagination guidance, and updated endpoint counts and deferred workspace scope.
- **Correction**: Reconciled endpoint coverage with the current official OpenAPI inventory, added 72 omitted operations, distinguished legacy completions, and corrected method-aware file coverage and the alpha decision server override. Removed stale Zig-tracker wording and documented audit limits.
- **Update**: Finalized v0.4.0 release-date and migration documentation.

## 2026-10-24

- **Update**: Prepared v0.4.0 compatibility and migration notes while retaining an explicit unreleased status.
- **Correction**: Added an explicit cancellation check before stream finalization, clarified per-choice call-ID uniqueness, and retained tool schemas in follow-up requests.
- **Update**: Documented streaming tool-call assembly, typed-helper integration, and completion/error boundaries; updated limitations and guide navigation.

## 2026-10-23

- **Correction**: Documented explicit null chat content support, preserved replay semantics, and the new `Content.null` switch case.
- **Update**: Added typed chat tool usage and an explicit tool-call round trip; updated roadmap status and tool limitations.
- **Correction**: Clarified exchange handling of session-level Authorization headers and the requirement for a session without them.
- **Update**: Documented unauthenticated authorization-code exchange, the PKCE flow, credential handling, and endpoint coverage.
- **Initialization**: Reorganized the README examples and API implementation tracker into an OKF v0.2 bundle.
- **Creation**: Added WSL development instructions and documentation validation guidance.
- **Correction**: Fixed the Responses replay example's initializer argument order after type-checking the migrated Swift snippets.
- **Update**: Retained root entry points for GitHub readers and kept package releases in `CHANGELOG.md` outside this bundle.

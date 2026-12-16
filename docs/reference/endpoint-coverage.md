---
type: Reference
title: Endpoint coverage
description: Track implemented OpenRouter endpoints, SDK aliases, and deferred endpoint work.
tags: [api, coverage, roadmap]
sources:
  - resource: https://openrouter.ai/openapi.json
    title: OpenRouter OpenAPI specification
  - resource: ../../Sources/OpenRouter/Public/OpenRouterClient.swift
    title: SDK client construction
  - resource: ../../Sources/OpenRouter/Public/Client/
    title: Endpoint implementations and resource facades
---

# OpenRouter API Implementation Tracker

See the [documentation index](../index.md), [resource examples](../guides/resources.md),
and [current limitations](limitations.md) for usage and compatibility context.

This file tracks which OpenRouter API endpoints are implemented by this Swift SDK.

For prioritized cross-language work, see the
[Swift / Zig API parity TODOs](../../PLAN.md). That source-level comparison is
separate from this dated OpenAPI inventory and does not change implemented status.

## Audit source and scope

Endpoint inventory checked on **2026-12-09** against the official OpenAPI
specification. See the [cross-SDK audit](sdk-parity.md#december-9-coverage-audit)
for the snapshot digest and tracker revisions.

| Inventory | Unique method/path operations |
|---|---:|
| Listed in the current specification | 198 |
| Current-spec operations implemented by the SDK | 178 |
| Current-spec operations not implemented | 20 |
| SDK legacy operations absent from the specification | 1 |

Repeated summary and detail rows count once. Coverage is matched by HTTP method
and path. For example, `POST /files` upload does not implement `GET /files`.
Older section headings identify when those routes first entered the tracker.

This is an endpoint-presence audit, not a complete request/response field-parity
or live authorization audit. Spec-listed alpha and specialized management APIs
are inventory entries, not a claim that every account can access them or that
their contracts are stable. Absence from the spec alone does not prove that an
existing endpoint was removed or deprecated.

Sources:

- API reference overview: <https://openrouter.ai/docs/api/reference/overview>
- OpenAPI spec: <https://openrouter.ai/openapi.json>
- Audio API announcement: <https://openrouter.ai/blog/announcing-audio-apis>
- Swift SDK source: `Sources/OpenRouter/Public/Client/`; construction remains in
  `Sources/OpenRouter/Public/OpenRouterClient.swift`. See [client layout](../development/client-layout.md).

Base URL:

```text
https://openrouter.ai/api/v1
```

Endpoint paths below are relative to the base URL, except
`POST /api/alpha/decisions` and `POST /api/alpha/extractions`: their server override is
`https://openrouter.ai`, so the full URLs are
`https://openrouter.ai/api/alpha/decisions` or `https://openrouter.ai/api/alpha/extractions`.

Status legend:

- `[x]` Implemented in the SDK
- `[ ]` Not implemented yet

## Implementation Summary

| Status | Method | Path | SDK API | Notes |
|---|---|---|---|---|
| [x] | POST | `/chat/completions` | `client.chat.send`, `client.chat.stream`, `client.createChatCompletion*` | Non-streaming and SSE streaming chat completions, plus client-side fallback helpers. |
| [x] | POST | `/responses` | `client.responses.create`, `client.responses.stream`, `client.createResponse*` | Non-streaming and beta SSE Responses API, including flat function tools and stateless function-call/output and reasoning replay. Raw typed events expose text and function argument deltas. |
| [x] | POST | `/messages` | `client.messages.create`, `client.messages.stream`, `client.createMessage*` | Anthropic-compatible messages with typed content/tools and SSE streaming. |
| [x] | POST | `/embeddings` | `client.embeddings.create`, `client.createEmbeddings` | Text embedding requests. |
| [x] | GET | `/embeddings/models` | `client.embeddings.listModels`, `client.listEmbeddingsModels` | Lists embedding models with pagination. |
| [x] | POST | `/rerank` | `client.rerank.create`, `client.createRerank` | Reranks documents by relevance. |
| [x] | POST | `/audio/speech` | `client.audio.speech`, `client.createAudioSpeech` | Creates speech and returns raw audio bytes. |
| [x] | POST | `/audio/transcriptions` | `client.audio.transcribe`, `client.createAudioTranscriptions` | Creates an audio transcription with multipart upload. |
| [x] | POST | `/files` | `client.files.upload`, `client.uploadFile` | Uploads a file with an optional workspace ID. |
| [x] | GET | `/files` | `client.files.list`, `client.listFiles` | Lists files with workspace/provider filters and explicit pagination fields. |
| [x] | GET | `/files/{file_id}` | `client.files.get`, `client.getFile` | Gets native or provider-shaped file metadata without changing the upload response type. |
| [x] | GET | `/files/{file_id}/content` | `client.files.content`, `client.downloadFileContent` | Downloads buffered bytes and an optional Content-Type. Only server-created files are downloadable. |
| [x] | DELETE | `/files/{file_id}` | `client.files.delete`, `client.deleteFile` | Irreversibly deletes a file with optional workspace/provider scoping and a typed confirmation. |
| [x] | POST | `/batches` | `client.batches.create`, `client.createBatch` | Submits inline requests for asynchronous validation/processing; HTTP 202. Can incur provider cost. |
| [x] | GET | `/batches` | `client.batches.list`, `client.listBatches` | Lists workspace-scoped jobs with cursor, repeated status, and creation-time filters. |
| [x] | GET | `/batches/{id}` | `client.batches.get`, `client.getBatch` | Retrieves typed metadata and endpoint-specific raw result bodies; payment/retention failures remain API errors. |
| [x] | DELETE | `/batches/{id}` | `client.batches.delete`, `client.deleteBatch` | Irreversibly purges terminal-job artifacts, not cancellation. Reports OpenRouter and upstream outcomes separately. |
| [x] | POST | `/videos` | `client.videos.create`, `client.createVideos` | Creates an asynchronous video generation job. |
| [x] | GET | `/videos/{jobId}` | `client.videos.get`, `client.getVideos` | Polls a video generation job. |
| [x] | GET | `/videos/{jobId}/content` | `client.videos.content`, `client.listVideosContent` | Downloads buffered video data and its Content-Type. |
| [x] | GET | `/videos/models` | `client.videos.models.list`, `client.listVideosModels` | Lists video generation model capabilities. |
| [x] | POST | `/completions` | `client.createCompletion` | Legacy SDK support; absent from the audited current OpenAPI specification. |
| [x] | GET | `/generation` | `client.generations.get`, `client.getGeneration`, `client.getGenerationRaw` | Gets request and usage metadata for a generation. |
| [x] | GET | `/generation/content` | `client.generations.content`, `client.listGenerationContent`, `client.listGenerationContentRaw` | Gets stored prompt/completion content for a generation. |
| [x] | GET | `/models` | `client.models.list`, `client.listModels` | Lists available models. |
| [x] | GET | `/models/user` | `client.models.listUser`, `client.listModelsUser` | Lists user-filtered models with optional `offset` and `limit` pagination. |
| [x] | GET | `/model/{author}/{slug}` | `client.models.get`, `client.getModel` | Gets full details for one model. |
| [x] | GET | `/models/count` | `client.models.count`, `client.listModelsCount` | Gets the total available model count, optionally filtered by output modalities. |
| [x] | GET | `/images/models` | `client.images.models.list`, `client.listImageModels` | Lists dedicated image models, architecture, coarse capabilities, and streaming metadata. |
| [x] | GET | `/images/models/{author}/{slug}/endpoints` | `client.images.models.endpoints`, `client.listImageModelEndpoints` | Lists definitive image-endpoint capabilities, passthrough parameters, and pricing lines. |
| [x] | POST | `/images` | `client.images.create`, `client.images.stream`, flat aliases | Buffered generation or native SSE with base64 outputs, typed usage, and JSON fallback. Can incur provider cost. |
| [x] | GET | `/credits` | `client.credits.get`, `client.getCredits` | Gets remaining credits and usage. Requires a management API key. |
| [x] | GET | `/key` | `client.keys.current`, `client.getCurrentKey` | Gets usage, limits, and lifecycle metadata for the current key using ordinary bearer key authentication. |
| [x] | GET | `/keys` | `client.keys.list`, `client.listAPIKeys` | Lists management API key metadata with optional disabled, offset, and workspace filters. Requires a management key. |
| [x] | GET | `/keys/{hash}` | `client.keys.get`, `client.getAPIKey` | Gets management API key metadata. Requires a management key; no plaintext secret is returned. |
| [x] | POST | `/keys` | `client.keys.create`, `client.createAPIKey` | Creates a management API key and returns its one-time plaintext secret response. Requires a management key. |
| [x] | PATCH | `/keys/{hash}` | `client.keys.update`, `client.updateAPIKey` | Updates management key metadata. Nullable `limit` and `limit_reset` can be explicitly cleared; no plaintext secret is returned. |
| [x] | DELETE | `/keys/{hash}` | `client.keys.delete`, `client.deleteAPIKey` | Permanently deletes a management API key and returns a typed deletion confirmation. Requires a management key. |
| [x] | POST | `/auth/keys/code` | `client.auth.keys.createCode`, `client.createAuthKeysCode` | Creates a management-key authorization code with optional PKCE; codes are single-use and expire after approximately 10 minutes. |
| [x] | POST | `/auth/keys` | `client.auth.keys.exchange`, `client.exchangeAuthCodeForAPIKey` | Exchanges a code with optional PKCE for a plaintext API key and nullable user ID. No bearer authentication is sent. |
| [x] | GET | `/activity` | `client.activity.get`, `client.getUserActivity` | Gets activity data for a management API key with optional filters and grouping. |
| [x] | GET | `/datasets/rankings-daily` | `client.datasets.rankingsDaily`, `client.getRankingsDaily` | Gets daily model rankings with optional filters and periods. |
| [x] | GET | `/providers` | `client.providers.list`, `client.listProviders` | Lists available providers. |
| [x] | GET | `/models/{author}/{slug}/endpoints` | `client.endpoints.list`, `client.listModelEndpoints` | Lists endpoints for a specific model. |
| [x] | GET | `/endpoints/zdr` | `client.endpoints.listZDR`, `client.listZDREndpoints` | Previews Zero Data Retention endpoint availability. |
| [x] | GET | `/workspaces` | `client.workspaces.list`, `client.listWorkspaces` | Lists workspaces with optional offset/limit pagination and a total count. Requires a management key. |
| [x] | GET | `/workspaces/{id}` | `client.workspaces.get`, `client.getWorkspace` | Gets a workspace by UUID or slug, safely encoded as one path segment. Requires a management key. |
| [x] | POST | `/workspaces` | `client.workspaces.create`, `client.createWorkspace` | Creates a workspace with optional settings. Requires a management key. |
| [x] | PATCH | `/workspaces/{id}` | `client.workspaces.update`, `client.updateWorkspace` | Partially updates settings with explicit nullable fields. Requires a management key. |
| [x] | DELETE | `/workspaces/{id}` | `client.workspaces.delete`, `client.deleteWorkspace` | Irreversible deletion with explicit default-workspace confirmation opt-in. Requires a management key. |
| [x] | POST | `/workspaces/{id}/members/add` | `client.workspaces.addMembers`, `client.addWorkspaceMembers` | Adds 1–100 users with organization roles. Requires a management key. |
| [x] | POST | `/workspaces/{id}/members/remove` | `client.workspaces.removeMembers`, `client.removeWorkspaceMembers` | Removes 1–100 users subject to server restrictions. Requires a management key. |
| [x] | GET | `/organization/members` | `client.organization.listMembers`, `client.listOrganizationMembers` | Lists organization members with optional offset/limit and a total count. Requires a management key. |
| [x] | GET | `/workspaces/{workspace_ref}/budgets` | `client.workspaces.listBudgets`, `client.listWorkspaceBudgets` | Lists budgets and optional workspace-wide BYOK setting. Requires a management key. |
| [x] | GET | `/workspaces/{workspace_ref}/budgets/{interval}` | `client.workspaces.getBudget`, `client.getWorkspaceBudget` | Gets a daily, weekly, monthly, or lifetime budget. Requires a management key. |
| [x] | PUT | `/workspaces/{workspace_ref}/budgets/{interval}` | `client.workspaces.upsertBudget`, `client.upsertWorkspaceBudget` | Sets a positive USD limit with immediate enforcement and optional workspace-wide BYOK setting. Requires a management key. |
| [x] | DELETE | `/workspaces/{workspace_ref}/budgets/{interval}` | `client.workspaces.deleteBudget`, `client.deleteWorkspaceBudget` | Removes only this interval, including when already absent; BYOK setting unchanged. Requires a management key. |
| [x] | GET | `/workspaces/{id}/members` | `client.workspaces.listMembers`, `client.listWorkspaceMembers` | Lists workspace memberships with offset/limit pagination and total count. Default workspaces include all organization members; management key required. |
| [x] | GET | `/byok` | `client.byok.list`, `client.listBYOKKeys` | Lists masked provider credentials with offset/limit and workspace/provider filters; management key required. |
| [x] | POST | `/byok` | `client.byok.create`, `client.createBYOKKey` | Creates a write-only provider credential with workspace and routing policies; management key required. |
| [x] | GET | `/byok/{id}` | `client.byok.get`, `client.getBYOKKey` | Gets masked metadata, never the provider secret. |
| [x] | PATCH | `/byok/{id}` | `client.byok.update`, `client.updateBYOKKey` | Rotates secrets or updates policies; nullable settings distinguish omission from explicit null. |
| [x] | DELETE | `/byok/{id}` | `client.byok.delete`, `client.deleteBYOKKey` | Soft-deletes the credential and wipes its secret; validates `deleted: true`. |
| [x] | GET | `/guardrails` | `client.guardrails.list`, `client.listGuardrails` | Lists policies with offset/limit and workspace filter; management key required. |
| [x] | POST | `/guardrails` | `client.guardrails.create`, `client.createGuardrail` | Creates a policy, not an assignment; HTTP 201. |
| [x] | GET | `/guardrails/{id}` | `client.guardrails.get`, `client.getGuardrail` | Gets policy metadata and settings. |
| [x] | PATCH | `/guardrails/{id}` | `client.guardrails.update`, `client.updateGuardrail` | Nullable settings distinguish omission/null/value. |
| [x] | DELETE | `/guardrails/{id}` | `client.guardrails.delete`, `client.deleteGuardrail` | Explicit deletion validates `deleted: true`. |
| [x] | GET | `/guardrails/{id}/assignments/keys` | `client.guardrails.listKeyAssignments(id:)`, `client.listGuardrailKeyAssignments` | Manually paginated scoped key assignments. |
| [x] | POST | `/guardrails/{id}/assignments/keys` | `client.guardrails.bulkAssignKeysToGuardrail`, flat alias | Assigns 1–500 nonempty key hashes; typed count. |
| [x] | POST | `/guardrails/{id}/assignments/keys/remove` | `client.guardrails.bulkUnassignKeysFromGuardrail`, flat alias | Removes key assignments; typed count. |
| [x] | GET | `/guardrails/{id}/assignments/members` | `client.guardrails.listMemberAssignments(id:)`, `client.listGuardrailMemberAssignments` | Manually paginated scoped member assignments. |
| [x] | POST | `/guardrails/{id}/assignments/members` | `client.guardrails.bulkAssignMembersToGuardrail`, flat alias | Assigns 1–500 nonempty member user IDs; typed count. |
| [x] | POST | `/guardrails/{id}/assignments/members/remove` | `client.guardrails.bulkUnassignMembersFromGuardrail`, flat alias | Removes member assignments; typed count. |
| [x] | GET | `/guardrails/assignments/keys` | `client.guardrails.listKeyAssignments`, `client.listKeyAssignments` | Global key assignments; omit scoped `id` argument. |
| [x] | GET | `/guardrails/assignments/members` | `client.guardrails.listMemberAssignments`, `client.listMemberAssignments` | Global member assignments; omit scoped `id` argument. |
| [x] | GET | `/observability/destinations` | `client.observability.destinations.list`, `client.listObservabilityDestinations` | Lists stable destinations with offset/limit, workspace filtering, and total count; management key required. |
| [x] | POST | `/observability/destinations` | `client.observability.destinations.create`, `client.createObservabilityDestination` | Creates a destination with explicit config and forwarding policies; HTTP 201. |
| [x] | GET | `/observability/destinations/{id}` | `client.observability.destinations.get`, `client.getObservabilityDestination` | Common typed metadata, extensible sensitive config object. |
| [x] | PATCH | `/observability/destinations/{id}` | `client.observability.destinations.update`, `client.updateObservabilityDestination` | Partial config and policy updates; nullable key/filter clearing. |
| [x] | DELETE | `/observability/destinations/{id}` | `client.observability.destinations.delete`, `client.deleteObservabilityDestination` | Explicit soft deletion validates `deleted: true`. |
| [x] | GET | `/presets` | `client.presets.list`, `client.listPresets` | Manually paginated metadata, most recently updated first; management key required. |
| [x] | GET | `/presets/{slug}` | `client.presets.get`, `client.getPreset` | Gets metadata with nullable designated version inline. |
| [x] | GET | `/presets/{slug}/versions` | `client.presets.listVersions`, `client.listPresetVersions` | Manually paginated version list, oldest first. |
| [x] | GET | `/presets/{slug}/versions/{version}` | `client.presets.getVersion`, `client.getPresetVersion` | Version number string selector; nullable version detail. |
| [x] | POST | `/presets/{slug}/chat/completions` | `client.presets.createFromChatCompletions`, `client.createPresetsChatCompletions` | Configuration/new-version write, not inference; typed/raw-object body, HTTP 200. |
| [x] | POST | `/presets/{slug}/messages` | `client.presets.createFromMessages`, `client.createPresetsMessages` | Configuration/new-version write, not inference; no body rewriting. |
| [x] | POST | `/presets/{slug}/responses` | `client.presets.createFromResponses`, `client.createPresetsResponses` | Configuration/new-version write, not inference; ordinary JSON transport. |
| [x] | GET | `/external-users` | `client.externalUsers.list`, `client.listExternalUsers` | Management-key listing with offset/limit, tracking-ID/inactive filters, and integer total count. |
| [x] | POST | `/external-users` | `client.externalUsers.create`, `client.createExternalUser` | Registers caller-supplied tracking ID; HTTP 201, no login account or credentials. |
| [x] | GET | `/external-users/{user}` | `client.externalUsers.get`, `client.getExternalUser` | Gets active or inactive registration by safely escaped tracking ID. |
| [x] | PATCH | `/external-users/{user}` | `client.externalUsers.update`, `client.updateExternalUser` | Required active-state boolean; does not enforce inference access. |
| [x] | DELETE | `/external-users/{user}` | `client.externalUsers.delete`, `client.deleteExternalUser` | Soft deactivation, exact HTTP 204/Void; no fabricated JSON confirmation. |
| [x] | GET | `/organization/settings` | `client.organization.getSettings`, `client.getOrganizationSettings` | Gets organization ID and required filtered-dashboard-catalog Boolean using a management key. |
| [x] | PATCH | `/organization/settings` | `client.organization.updateSettings`, `client.updateOrganizationSettings` | Required nonnullable Boolean, including explicit false; dashboard preference, not inference policy. |

## Core Inference Endpoints

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | POST | `/chat/completions` | `sendChatCompletionRequest` | Create a chat completion. | Implemented in `OpenRouterClient.createChatCompletion`; resource aliases: `client.chat.send` and `client.chat.stream`. Streaming uses the same endpoint with `stream: true`. |
| [x] | POST | `/responses` | `createResponses` | Create a response using the Responses API style. | Implemented in `OpenRouterClient.createResponse` and `createResponseStream`; resource aliases: `client.responses.create` and `client.responses.stream`. Supports flat function tools plus stateless function-call/output and reasoning replay, and beta SSE typed/raw events. |
| [x] | POST | `/messages` | `createMessages` | Create an Anthropic-compatible message. | Implemented in `OpenRouterClient.createMessage` and `createMessageStream`; resource aliases: `client.messages.create` and `client.messages.stream`. Supports typed native tools/content blocks and raw unknown extensions. |
| [x] | POST | `/embeddings` | `createEmbeddings` | Submit an embedding request. | Implemented in `OpenRouterClient.createEmbeddings`; resource alias: `client.embeddings.create`. |
| [x] | GET | `/embeddings/models` | `listEmbeddingsModels` | List embedding models. | Implemented in `OpenRouterClient.listEmbeddingsModels`; resource alias: `client.embeddings.listModels`. Supports optional `offset` and `limit` pagination parameters. |
| [x] | POST | `/rerank` | `createRerank` | Submit a rerank request. | Implemented in `OpenRouterClient.createRerank`; resource alias: `client.rerank.create`. |
| [x] | POST | `/audio/speech` | `createAudioSpeech` | Create speech from text. | Implemented in `OpenRouterClient.createAudioSpeech`; resource alias: `client.audio.speech`. Returns raw audio bytes. |
| [x] | POST | `/audio/transcriptions` | `createAudioTranscriptions` | Create a transcription from audio. | Implemented in `OpenRouterClient.createAudioTranscriptions`; resource alias: `client.audio.transcribe`. |
| [x] | POST | `/videos` | `createVideos` | Submit a video generation request. | Implemented in `OpenRouterClient.createVideos`; resource alias: `client.videos.create`. |
| [x] | GET | `/videos/{jobId}` | `getVideos` | Poll video generation job status. | Implemented in `OpenRouterClient.getVideos`; resource alias: `client.videos.get`. |
| [x] | GET | `/videos/{jobId}/content` | `listVideosContent` | Download generated video content. | Implemented in `OpenRouterClient.listVideosContent`; resource alias: `client.videos.content`. |
| [x] | GET | `/videos/models` | `listVideosModels` | List video generation models. | Implemented in `OpenRouterClient.listVideosModels`; resource alias: `client.videos.models.list`. |

## OpenAI-Compatible Legacy Endpoints

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | POST | `/completions` | `createCompletion` | Create a legacy text completion. | Implemented in `OpenRouterClient.createCompletion`. Absent from the OpenAPI specification audited on 2026-10-25; retained as SDK compatibility support. Spec absence alone is not proof of deprecation or removal. |

## Models, Providers, and Routing Discovery

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/models` | `getModels` | List all models and their properties. | Implemented in `OpenRouterClient.listModels`; resource alias: `client.models.list`. |
| [x] | GET | `/model/{author}/{slug}` | `getModelBySlug` | Get full details for one model. | Implemented in `OpenRouterClient.getModel`; resource alias: `client.models.get`. Distinct from `/models/{author}/{slug}/endpoints`. |
| [x] | GET | `/models/count` | `listModelsCount` | Get the total count of available models. | Implemented in `OpenRouterClient.listModelsCount`; resource alias: `client.models.count`. Supports optional `output_modalities`. |
| [x] | GET | `/models/user` | `listModelsUser` | List models filtered by user preferences, privacy, or guardrails. | Implemented in `OpenRouterClient.listModelsUser`; resource alias: `client.models.listUser`. Supports optional `offset` and `limit` pagination. |
| [x] | GET | `/models/{author}/{slug}/endpoints` | `listEndpoints` | List endpoints for a specific model. | Implemented in `OpenRouterClient.listModelEndpoints`; resource alias: `client.endpoints.list`. |
| [x] | GET | `/providers` | `listProviders` | List all providers. | Implemented in `OpenRouterClient.listProviders`; resource alias: `client.providers.list`. |
| [x] | GET | `/endpoints/zdr` | `listEndpointsZdr` | Preview Zero Data Retention impact on available endpoints. | Implemented in `OpenRouterClient.listZDREndpoints`; resource alias: `client.endpoints.listZDR`. |

## Usage, Billing, and Generation Metadata

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/credits` | `getCredits` | Get remaining credits. | Implemented in `OpenRouterClient.getCredits`; resource alias: `client.credits.get`. Requires a management API key. |
| [x] | GET | `/generation` | `getGeneration` | Get request and usage metadata for a generation. | Implemented in `OpenRouterClient.getGeneration`; resource alias: `client.generations.get`. Also has `getGenerationRaw`. |
| [x] | GET | `/generation/content` | `listGenerationContent` | Get stored prompt/completion content for a generation. | Implemented in `OpenRouterClient.listGenerationContent`; resource alias: `client.generations.content`. Also has `listGenerationContentRaw`. |
| [x] | GET | `/activity` | `getUserActivity` | Get user activity grouped by endpoint. Requires a management API key. | Implemented in `OpenRouterClient.getUserActivity`; resource alias: `client.activity.get`. Supports optional date, API key, user, workspace filters, and grouping. |
| [x] | GET | `/datasets/rankings-daily` | `getRankingsDaily` | Get daily token totals for top models. | Implemented in `OpenRouterClient.getRankingsDaily`; resource alias: `client.datasets.rankingsDaily`. Supports optional date, period, modality, context, category, and language filters. Valid inference keys are accepted and rate limited. |

## API Keys, Auth, and BYOK

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/key` | `getCurrentKey` | Get usage, limits, and lifecycle metadata for the current API key. | Implemented in `OpenRouterClient.getCurrentKey`; resource alias: `client.keys.current`. Supports ordinary bearer API keys and does not expose key material. |
| [x] | GET | `/keys` | `list` | List API key metadata. | Implemented in `OpenRouterClient.listAPIKeys`; resource alias: `client.keys.list`. Requires a management key and supports `include_disabled`, `offset`, and `workspace_id` filters. |
| [x] | POST | `/keys` | `create` | Create a new API key. | Implemented in `OpenRouterClient.createAPIKey`; resource alias: `client.keys.create`. Requires a management key; the plaintext key response is returned once and must be stored securely. |
| [x] | GET | `/keys/{hash}` | `get` | Get a single API key. | Implemented in `OpenRouterClient.getAPIKey`; resource alias: `client.keys.get`. Requires a management key and returns metadata only, never plaintext key material. |
| [x] | PATCH | `/keys/{hash}` | `update` | Update an API key. | Implemented in `OpenRouterClient.updateAPIKey`; resource alias: `client.keys.update`. Requires a management key, returns metadata only, and supports explicit null to clear nullable `limit` and `limit_reset`. |
| [x] | DELETE | `/keys/{hash}` | `delete` | Permanently delete an API key. | Implemented in `OpenRouterClient.deleteAPIKey`; resource alias: `client.keys.delete`. Requires a management key and returns `DeleteAPIKeyResponse(deleted: true)` on successful confirmation. |
| [x] | POST | `/auth/keys/code` | `createAuthKeysCode` | Create an authorization code. | Implemented in `OpenRouterClient.createAuthKeysCode`; resource alias: `client.auth.keys.createCode`. Requires a management key; supports PKCE and returns a single-use code that expires after approximately 10 minutes. |
| [x] | POST | `/auth/keys` | `exchangeAuthCodeForAPIKey` | Exchange an authorization code for an API key. | Implemented in `OpenRouterClient.exchangeAuthCodeForAPIKey`; resource alias: `client.auth.keys.exchange`. Supports optional PKCE verifier/method, requires no bearer key, and redacts credential descriptions. |
| [x] | GET | `/byok` | `listBYOKKeys` | List BYOK provider credentials. Requires management auth. | Alias: `client.byok.list`; offset/limit, workspace/provider filters and total count. |
| [x] | POST | `/byok` | `createBYOKKey` | Create a BYOK provider credential. | Alias: `client.byok.create`; raw key is request-only; HTTP 201. |
| [x] | GET | `/byok/{id}` | `getBYOKKey` | Get a BYOK provider credential. | Alias: `client.byok.get`; masked metadata. |
| [x] | PATCH | `/byok/{id}` | `updateBYOKKey` | Update a BYOK provider credential. | Alias: `client.byok.update`; nullable policies and optional secret rotation. |
| [x] | DELETE | `/byok/{id}` | `deleteBYOKKey` | Delete a BYOK provider credential. | Alias: `client.byok.delete`; explicit mutation, not automatic cleanup. |

## Guardrails

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/guardrails` | `listGuardrails` | List guardrails. Requires management auth. | Alias: `guardrails.list`; workspace filter, pagination and total count. |
| [x] | POST | `/guardrails` | `createGuardrail` | Create a guardrail. | Alias: `guardrails.create`; does not assign enforcement. |
| [x] | GET | `/guardrails/{id}` | `getGuardrail` | Get a guardrail. | Alias: `guardrails.get`; typed policies. |
| [x] | PATCH | `/guardrails/{id}` | `updateGuardrail` | Update a guardrail. | Alias: `guardrails.update`; scoped tri-state nullable fields. |
| [x] | DELETE | `/guardrails/{id}` | `deleteGuardrail` | Delete a guardrail. | Alias: `guardrails.delete`; validates confirmation. |
| [x] | GET | `/guardrails/{id}/assignments/keys` | `listGuardrailKeyAssignments` | List key assignments for a guardrail. | Alias: `guardrails.listKeyAssignments(id:)`. |
| [x] | POST | `/guardrails/{id}/assignments/keys` | `bulkAssignKeysToGuardrail` | Bulk assign keys to a guardrail. | Same-named resource method; typed assigned count. |
| [x] | POST | `/guardrails/{id}/assignments/keys/remove` | `bulkUnassignKeysFromGuardrail` | Bulk unassign keys from a guardrail. | Same-named resource method; typed unassigned count. |
| [x] | GET | `/guardrails/{id}/assignments/members` | `listGuardrailMemberAssignments` | List member assignments for a guardrail. | Alias: `guardrails.listMemberAssignments(id:)`. |
| [x] | POST | `/guardrails/{id}/assignments/members` | `bulkAssignMembersToGuardrail` | Bulk assign members to a guardrail. | Same-named resource method; typed assigned count. |
| [x] | POST | `/guardrails/{id}/assignments/members/remove` | `bulkUnassignMembersFromGuardrail` | Bulk unassign members from a guardrail. | Same-named resource method; typed unassigned count. |
| [x] | GET | `/guardrails/assignments/keys` | `listKeyAssignments` | List all key assignments. | Alias: `guardrails.listKeyAssignments()`; global scope. |
| [x] | GET | `/guardrails/assignments/members` | `listMemberAssignments` | List all member assignments. | Alias: `guardrails.listMemberAssignments()`; global scope. |

See [guardrail policies and assignments](../guides/guardrails.md) for nullable
settings, server-side validation, and enforcement limits.

## Workspaces and Organization

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/workspaces` | `listWorkspaces` | List workspaces. | Implemented in `OpenRouterClient.listWorkspaces`; alias: `client.workspaces.list`. Optional `offset` and `limit`; typed `WorkspacesResponse` includes `totalCount`. Requires a management key. |
| [x] | POST | `/workspaces` | `createWorkspace` | Create a workspace. | Alias: `client.workspaces.create`; required name/slug and optional settings; management key required. |
| [x] | GET | `/workspaces/{id}` | `getWorkspace` | Get a workspace. | Implemented in `OpenRouterClient.getWorkspace`; alias: `client.workspaces.get`. Accepts a UUID or slug string; returns `WorkspaceResponse`. Requires a management key. |
| [x] | PATCH | `/workspaces/{id}` | `updateWorkspace` | Update a workspace. | Alias: `client.workspaces.update`; partial settings preserve omission/null; management key required. |
| [x] | DELETE | `/workspaces/{id}` | `deleteWorkspace` | Delete a workspace. | Alias: `client.workspaces.delete`; explicit default-workspace confirmation opt-in; typed deletion result; management key required. See [restrictions](limitations.md). |
| [x] | POST | `/workspaces/{id}/members/add` | `bulkAddWorkspaceMembers` | Bulk add members to a workspace. | Implemented as `client.addWorkspaceMembers`; alias: `client.workspaces.addMembers`; 1–100 user IDs; typed memberships/count; management key required. |
| [x] | POST | `/workspaces/{id}/members/remove` | `bulkRemoveWorkspaceMembers` | Bulk remove members from a workspace. | Implemented as `client.removeWorkspaceMembers`; alias: `client.workspaces.removeMembers`; 1–100 user IDs; typed count; management key required. See [restrictions](limitations.md). |
| [x] | GET | `/organization/members` | `listOrganizationMembers` | List organization members. | Alias: `client.organization.listMembers`; optional offset/limit, typed members and total count; management key required. |
| [x] | GET | `/organization/settings` | `getOrganizationSettings` | Get authenticated organization settings. | Alias: `client.organization.getSettings`; no pagination or organization-ID parameter. |
| [x] | PATCH | `/organization/settings` | `updateOrganizationSettings` | Set the dashboard's filtered catalog preference. | Alias: `client.organization.updateSettings`; required Boolean, no omission/null update state. |

See [organization settings](../guides/resources.md#organization-settings) for
management-key requirements and the distinction from inference eligibility.

## Observability

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/observability/destinations` | `listObservabilityDestinations` | List observability destinations. | Alias: `observability.destinations.list`; optional offset/limit/workspace filter. |
| [x] | POST | `/observability/destinations` | `createObservabilityDestination` | Create an observability destination. | Alias: `observability.destinations.create`; required type/name/config, optional forwarding controls. |
| [x] | GET | `/observability/destinations/{id}` | `getObservabilityDestination` | Get an observability destination. | Alias: `observability.destinations.get`; sensitive configs are not assumed credential-free. |
| [x] | PATCH | `/observability/destinations/{id}` | `updateObservabilityDestination` | Update an observability destination. | Alias: `observability.destinations.update`; no automatic response-config replay. |
| [x] | DELETE | `/observability/destinations/{id}` | `deleteObservabilityDestination` | Delete an observability destination. | Alias: `observability.destinations.delete`; soft deletion, not external-data erasure. |

See [observability destinations](../guides/observability.md) for configuration,
filtering, credential sensitivity, and forwarding limits.

## Image-model Discovery

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | GET | `/images/models` | `listImageModels` | List image models. | Implemented in `OpenRouterClient.listImageModels`; alias: `client.images.models.list`. Typed image-specific response, not the generic models schema. No pagination/filter parameters. |
| [x] | GET | `/images/models/{author}/{slug}/endpoints` | `listImageModelEndpoints` | List provider endpoints. | Implemented in `OpenRouterClient.listImageModelEndpoints`; alias: `client.images.models.endpoints`. Safely escapes author/slug separately; exposes capability maps, nullable provider tags, and numeric pricing lines. |
| [x] | POST | `/images` | `createImages` | Generate or stream images. | `createImage` / `images.create` preserve buffered `stream: false`; `createImageStream` / `images.stream` send `stream: true`, validate SSE completion, and normalize buffered JSON fallback. Supports declared reference, routing, output, and tracing fields. No automatic output rendering/download. |

Dedicated `POST /images` supports buffered JSON and native SSE; streaming extends
this existing operation without changing endpoint counts. Discovery streaming
flags describe upstream capability, not a promise that every provider streams.

## Batch Processing

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | POST | `/batches` | `createBatches` | Submit a batch. | Implemented in `OpenRouterClient.createBatch`; alias: `client.batches.create`. Inline requests with one endpoint/model; not an uploaded input file. Submission can incur charges. |
| [x] | GET | `/batches` | `listBatches` | List jobs. | Implemented in `OpenRouterClient.listBatches`; alias: `client.batches.list`. Supports `limit`, `after`, repeated `status`, `created_after`, and `created_before`. |
| [x] | GET | `/batches/{id}` | `getBatches` | Retrieve a job. | Implemented in `OpenRouterClient.getBatch`; alias: `client.batches.get`. Uses a safely escaped ID. Results remain JSON per submitted endpoint; no automatic polling or deletion. |
| [x] | DELETE | `/batches/{id}` | `deleteBatch` | Purge terminal-job artifacts. | Implemented in `OpenRouterClient.deleteBatch`; alias: `client.batches.delete`. Not cancellation; billing/audit records remain. Typed per-target outcomes distinguish unsupported upstream deletion. |

## Files

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | POST | `/files` | `uploadFile` | Upload a file for later API calls. | Implemented in `OpenRouterClient.uploadFile`; resource alias: `client.files.upload`. |
| [x] | GET | `/files` | `listFiles` | List files. | Implemented in `OpenRouterClient.listFiles`; alias: `client.files.list`. Supports `limit`, `cursor`, `workspace_id`, `provider`, `after`, `after_id`, `before_id`, and `order`. |
| [x] | GET | `/files/{file_id}` | `getFileMetadata` | Retrieve metadata. | Implemented in `OpenRouterClient.getFile`; alias: `client.files.get`. Supports workspace/provider filters and typed response-shape variants. |
| [x] | GET | `/files/{file_id}/content` | `downloadFileContent` | Download file bytes. | Implemented in `OpenRouterClient.downloadFileContent`; alias: `client.files.content`. Supports workspace/provider filters; buffers the download and retains optional Content-Type. |
| [x] | DELETE | `/files/{file_id}` | `deleteFile` | Permanently delete a file. | Implemented in `OpenRouterClient.deleteFile`; alias: `client.files.delete`. Supports workspace/provider filters. Known response shapes validate deletion markers; unknown shapes are not confirmed success. |

File deletion is explicit and irreversible. Upload remains
native-storage-only in this SDK; the new retrieval provider option does not change
the existing upload API.

## Preset Configuration Endpoints

| Status | Method | Path | Operation | Description | SDK notes |
|---|---|---|---|---|---|
| [x] | POST | `/presets/{slug}/chat/completions` | `createPresetsChatCompletions` | Create a preset or new version from a chat-completions-shaped body. | Alias: `presets.createFromChatCompletions`; does not execute inference. |
| [x] | POST | `/presets/{slug}/messages` | `createPresetsMessages` | Create a preset or new version from a Messages-shaped body. | Alias: `presets.createFromMessages`; does not execute inference. |
| [x] | POST | `/presets/{slug}/responses` | `createPresetsResponses` | Create a preset or new version from a Responses-shaped body. | Alias: `presets.createFromResponses`; does not execute inference. |

All preset operations require management credentials. Reads are available through
`presets.list`, `presets.get`, `presets.listVersions`, and `presets.getVersion`;
see [preset configuration and versions](../guides/presets.md). Writes preserve the
submitted body; the server ignores fields that do not overlap saved configuration.

## Additional spec-listed operations

These operations were missing from the earlier tracker; checkboxes reflect
subsequent implementations. Names on unchecked rows are upstream operation IDs,
**not** existing Swift methods. Check each operation's schema, authentication,
availability, and server override before implementing it.

| Status | Method | Path | Upstream operation ID |
|---|---|---|---|
| [x] | DELETE | `/external-users/{user}` | `deleteExternalUser`; alias: `client.externalUsers.delete`; HTTP 204 soft deactivation |
| [x] | DELETE | `/private-endpoints/{id}` | `deletePrivateEndpoint`; alias: `client.privateEndpoints.delete` |
| [x] | DELETE | `/scim/group-mappings/{id}` | `deleteSCIMGroupMapping`; alias: `client.scim.deleteGroupMapping` |
| [x] | DELETE | `/vault/interns/{internId}/secrets/{name}` | `deleteInternVaultSecret`; alias: `client.vault.deleteInternSecret` |
| [x] | DELETE | `/vault/secrets/{name}` | `deleteVaultSecret`; alias: `client.vault.deleteSecret` |
| [x] | DELETE | `/workspaces/{workspace_ref}/budgets/{interval}` | `deleteWorkspaceBudget`; alias: `client.workspaces.deleteBudget` |
| [x] | GET | `/analytics/meta` | `getAnalyticsMeta`; alias: `client.analytics.getMeta` |
| [x] | GET | `/benchmarks` | `getBenchmarks`; alias `client.benchmarks.list`; [benchmark guide](../guides/benchmarks.md) |
| [x] | GET | `/classifications/task` | `getTaskClassifications`; alias `client.classifications.getTaskClassifications`; [usage and attribution](../guides/resources.md#task-classification-market-share) |
| [x] | GET | `/containers/{container_id}/files` | `listContainerFiles`; alias: `client.containers.files.list` |
| [x] | GET | `/containers/{container_id}/files/{file_id}` | `getContainerFile`; alias: `client.containers.files.get` |
| [x] | GET | `/containers/{container_id}/files/{file_id}/content` | `downloadContainerFileContent`; alias: `client.containers.files.content` |
| [x] | GET | `/datasets/app-rankings` | `getAppRankings`; alias `client.datasets.appRankings`; [usage and attribution](../guides/resources.md#app-rankings) |
| [x] | GET | `/datasets/session-cost` | `getSessionCost`; alias `client.datasets.sessionCost`; [usage and attribution](../guides/resources.md#session-costs) |
| [x] | GET | `/external-users` | `listExternalUsers`; alias: `client.externalUsers.list` |
| [x] | GET | `/external-users/{user}` | `getExternalUser`; alias: `client.externalUsers.get` |
| [x] | GET | `/oauth/jwks` | `getOAuthJWKS`; alias: `client.oauth.jwks` |
| [x] | GET | `/organization/settings` | `getOrganizationSettings`; alias: `client.organization.getSettings` |
| [x] | GET | `/presets` | `listPresets`; alias: `client.presets.list` |
| [x] | GET | `/presets/{slug}` | `getPreset`; alias: `client.presets.get` |
| [x] | GET | `/presets/{slug}/versions` | `listPresetVersions`; alias: `client.presets.listVersions` |
| [x] | GET | `/presets/{slug}/versions/{version}` | `getPresetVersion`; alias: `client.presets.getVersion` |
| [x] | GET | `/private-endpoints` | `listPrivateEndpoints`; alias: `client.privateEndpoints.list` |
| [x] | GET | `/private-endpoints/{id}` | `getPrivateEndpoint`; alias: `client.privateEndpoints.get` |
| [x] | GET | `/scim/group-mappings` | `listSCIMGroupMappings`; alias: `client.scim.listGroupMappings` |
| [x] | GET | `/scim/group-mappings/{id}` | `getSCIMGroupMapping`; alias: `client.scim.getGroupMapping` |
| [x] | GET | `/scim/groups` | `listSCIMGroups`; alias: `client.scim.listGroups` |
| [x] | GET | `/scim/sync-jobs/{id}` | `getSCIMSyncJob`; alias: `client.scim.getSyncJob` |
| [x] | GET | `/tools` | `listTools`; alias: `client.tools.list` |
| [x] | GET | `/tools/{name}` | `getTool`; alias: `client.tools.get` |
| [x] | GET | `/vault/interns/{internId}/connections` | `listInternConnections`; alias: `client.vault.listInternConnections` |
| [x] | GET | `/vault/interns/{internId}/effective-secrets` | `listInternEffectiveVaultSecrets`; alias: `client.vault.listEffectiveSecrets` |
| [x] | GET | `/vault/interns/{internId}/secrets` | `listInternVaultSecrets`; alias: `client.vault.listInternSecrets` |
| [x] | GET | `/vault/secrets` | `listVaultSecrets`; alias: `client.vault.listSecrets` |
| [x] | GET | `/workspaces/{workspace_ref}/budgets` | `listWorkspaceBudgets`; alias: `client.workspaces.listBudgets` |
| [x] | GET | `/workspaces/{workspace_ref}/budgets/{interval}` | `getWorkspaceBudget`; alias: `client.workspaces.getBudget` |
| [x] | GET | `/workspaces/{id}/members` | `listWorkspaceMembers`; alias: `client.workspaces.listMembers` |
| [x] | PATCH | `/external-users/{user}` | `updateExternalUser`; alias: `client.externalUsers.update` |
| [x] | PATCH | `/organization/settings` | `updateOrganizationSettings`; alias: `client.organization.updateSettings` |
| [x] | PATCH | `/private-endpoints/{id}` | `updatePrivateEndpoint`; alias: `client.privateEndpoints.update` |
| [x] | PATCH | `/scim/group-mappings/{id}` | `updateSCIMGroupMapping`; alias: `client.scim.updateGroupMapping` |
| [x] | POST | `/analytics/query` | `queryAnalytics`; alias: `client.analytics.query` |
| [x] | POST | `/api/alpha/decisions` | `createAlphaDecision`; alias: `client.alpha.decisions.create` |
| [x] | POST | `/containers/{container_id}/files/{file_id}/promote` | `promoteContainerFile`; alias: `client.containers.files.promote` |
| [ ] | POST | `/credits/coinbase` | `createCoinbaseCharge`; deprecated by OpenRouter |
| [x] | POST | `/external-users` | `createExternalUser`; alias: `client.externalUsers.create` |
| [x] | POST | `/generation/feedback` | `submitGenerationFeedback`; alias `client.generations.submitFeedback`; [usage and retries](../guides/resources.md#generation-feedback) |
| [x] | POST | `/oauth/token` | `exchangeOAuthToken`; alias: `client.oauth.exchangeToken` |
| [x] | POST | `/private-endpoints` | `createPrivateEndpoint`; alias: `client.privateEndpoints.create` |
| [x] | POST | `/private-endpoints/{id}/activate` | `activatePrivateEndpoint`; alias: `client.privateEndpoints.activate` |
| [x] | POST | `/private-endpoints/{id}/disable` | `disablePrivateEndpoint`; alias: `client.privateEndpoints.disable` |
| [x] | POST | `/private-endpoints/{id}/enable` | `enablePrivateEndpoint`; alias: `client.privateEndpoints.enable` |
| [x] | POST | `/private-endpoints/{id}/validate` | `validatePrivateEndpoint`; alias: `client.privateEndpoints.validate` |
| [x] | POST | `/scim/group-mappings` | `createSCIMGroupMapping`; alias: `client.scim.createGroupMapping` |
| [x] | POST | `/scim/sync-jobs` | `createSCIMSyncJob`; alias: `client.scim.createSyncJob` |
| [x] | POST | `/systemone` | `createSystemOne`; alias: `client.systemOne.create` |
| [x] | POST | `/vault/interns/{internId}/secrets/copy` | `copyVaultSecretsToIntern`; alias: `client.vault.copySecretsToIntern` |
| [x] | PUT | `/vault/interns/{internId}/secrets/{name}` | `storeInternVaultSecret`; alias: `client.vault.storeInternSecret` |
| [x] | PUT | `/vault/secrets/{name}` | `storeVaultSecret`; alias: `client.vault.storeSecret` |
| [x] | PUT | `/workspaces/{workspace_ref}/budgets/{interval}` | `upsertWorkspaceBudget`; alias: `client.workspaces.upsertBudget` |

## Additional operations in the October 30 snapshot

| Status | Method | Path | Upstream operation ID |
|---|---|---|---|
| [x] | GET | `/private-providers` | `listPrivateProviders`; alias: `client.privateProviders.list` |
| [x] | POST | `/private-providers` | `createPrivateProvider`; alias: `client.privateProviders.create` |
| [x] | GET | `/private-providers/{slug}` | `getPrivateProvider`; alias: `client.privateProviders.get` |
| [x] | PATCH | `/private-providers/{slug}` | `updatePrivateProvider`; alias: `client.privateProviders.update` |
| [x] | DELETE | `/private-providers/{slug}` | `deletePrivateProvider`; alias: `client.privateProviders.delete` |

## Additional operation in the October 31 snapshot

| Status | Method | Path | Upstream operation ID |
|---|---|---|---|
| [x] | POST | `/api/alpha/extractions` | `createAlphaExtraction`; alias: `client.alpha.extractions.create` |

## Additional operations in the December 9 snapshot

| Status | Method | Path | Upstream operation ID |
|---|---|---|---|
| [x] | POST | `/audio/speech/jobs` | `createAudioSpeechJob`; alias: `client.audio.createSpeechJob` |
| [x] | GET | `/audio/speech/jobs/{jobId}` | `getAudioSpeechJob`; alias: `client.audio.getSpeechJob` |
| [x] | GET | `/audio/speech/models` | `listSpeechModels`; alias: `client.audio.listSpeechModels` |
| [x] | GET | `/audio/speech/models/{author}/{slug}` | `getSpeechModel`; alias: `client.audio.getSpeechModel` |
| [x] | GET | `/audio/transcriptions/models` | `listTranscriptionModels`; alias: `client.audio.listTranscriptionModels` |
| [x] | GET | `/audio/transcriptions/models/{author}/{slug}` | `getTranscriptionModel`; alias: `client.audio.getTranscriptionModel` |
| [x] | POST | `/batches/{id}/cancel` | `cancelBatch`; alias: `client.batches.cancel` |
| [x] | GET | `/batches/{id}/results` | `getBatchResults`; alias: `client.batches.results` |
| [ ] | GET | `/credits/purchases` | `getCreditPurchasesSetupGuide` |
| [ ] | POST | `/credits/purchases` | `createCreditsPurchases` |
| [ ] | GET | `/credits/purchases/SKILL.md` | `listCreditsPurchasesSKILL.md` |
| [ ] | GET | `/credits/purchases/setup` | `listCreditsPurchasesSetup` |
| [ ] | GET | `/credits/purchases/{id}` | `listCreditsPurchases` |
| [x] | GET | `/guardrails/policies/account` | `listAccountPolicies`; alias: `client.guardrails.listAccountPolicies` |
| [x] | POST | `/guardrails/policies/account` | `createAccountPolicy`; alias: `client.guardrails.createAccountPolicy` |
| [x] | DELETE | `/guardrails/policies/account/{id}` | `deleteAccountPolicy`; alias: `client.guardrails.deleteAccountPolicy` |
| [x] | PUT | `/guardrails/policies/account/{id}` | `updateAccountPolicy`; alias: `client.guardrails.updateAccountPolicy` |
| [ ] | GET | `/guardrails/policies/assignments/api-keys/{hash}` | `getApiKeyPolicyAssignment` |
| [ ] | PUT | `/guardrails/policies/assignments/api-keys/{hash}` | `changeApiKeyPolicyAssignment` |
| [ ] | GET | `/guardrails/policies/assignments/members/{member_id}` | `getMemberPolicyAssignment` |
| [ ] | PUT | `/guardrails/policies/assignments/members/{member_id}` | `changeMemberPolicyAssignment` |
| [ ] | GET | `/guardrails/policies/assignments/scim-groups` | `listScimGroupPolicyAssignments` |
| [ ] | GET | `/guardrails/policies/assignments/scim-groups/{mapping_id}` | `getScimGroupPolicyAssignment` |
| [ ] | PATCH | `/guardrails/policies/assignments/scim-groups/{mapping_id}` | `updateScimGroupPolicyAssignment` |
| [ ] | DELETE | `/guardrails/policies/assignments/scim-groups/{mapping_id}/opt-outs` | `deleteScimGroupPolicyOptOut` |
| [ ] | GET | `/guardrails/policies/assignments/scim-groups/{mapping_id}/opt-outs` | `listScimGroupPolicyOptOuts` |
| [x] | GET | `/guardrails/policies/budget` | `listBudgetPolicies`; alias: `client.guardrails.listBudgetPolicies` |
| [x] | POST | `/guardrails/policies/budget` | `createBudgetPolicy`; alias: `client.guardrails.createBudgetPolicy` |
| [x] | DELETE | `/guardrails/policies/budget/{id}` | `deleteBudgetPolicy`; alias: `client.guardrails.deleteBudgetPolicy` |
| [x] | GET | `/guardrails/policies/budget/{id}` | `getBudgetPolicy`; alias: `client.guardrails.getBudgetPolicy` |
| [x] | PUT | `/guardrails/policies/budget/{id}` | `updateBudgetPolicy`; alias: `client.guardrails.updateBudgetPolicy` |
| [ ] | GET | `/guardrails/policies/capacity` | `listCapacityPolicies` |
| [ ] | POST | `/guardrails/policies/capacity` | `createCapacityPolicy` |
| [ ] | DELETE | `/guardrails/policies/capacity/{id}` | `deleteCapacityPolicy` |
| [ ] | GET | `/guardrails/policies/capacity/{id}` | `getCapacityPolicy` |
| [ ] | PUT | `/guardrails/policies/capacity/{id}` | `updateCapacityPolicy` |
| [x] | GET | `/guardrails/policies/model-availability` | `listModelAvailabilityPolicies`; alias: `client.guardrails.listModelAvailabilityPolicies` |
| [x] | POST | `/guardrails/policies/model-availability` | `createModelAvailabilityPolicy`; alias: `client.guardrails.createModelAvailabilityPolicy` |
| [x] | DELETE | `/guardrails/policies/model-availability/{id}` | `deleteModelAvailabilityPolicy`; alias: `client.guardrails.deleteModelAvailabilityPolicy` |
| [x] | GET | `/guardrails/policies/model-availability/{id}` | `getModelAvailabilityPolicy`; alias: `client.guardrails.getModelAvailabilityPolicy` |
| [x] | PUT | `/guardrails/policies/model-availability/{id}` | `updateModelAvailabilityPolicy`; alias: `client.guardrails.updateModelAvailabilityPolicy` |
| [x] | GET | `/guardrails/policies/moderation` | `listModerationPolicies`; alias: `client.guardrails.listModerationPolicies` |
| [x] | POST | `/guardrails/policies/moderation` | `createModerationPolicy`; alias: `client.guardrails.createModerationPolicy` |
| [x] | DELETE | `/guardrails/policies/moderation/{id}` | `deleteModerationPolicy`; alias: `client.guardrails.deleteModerationPolicy` |
| [x] | GET | `/guardrails/policies/moderation/{id}` | `getModerationPolicy`; alias: `client.guardrails.getModerationPolicy` |
| [x] | PUT | `/guardrails/policies/moderation/{id}` | `updateModerationPolicy`; alias: `client.guardrails.updateModerationPolicy` |
| [x] | POST | `/images/jobs` | `createImageJob`; alias: `client.images.createJob` |
| [x] | GET | `/images/jobs/{jobId}` | `getImageJob`; alias: `client.images.getJob` |
| [x] | DELETE | `/presets/{slug}` | `deletePreset`; alias: `client.presets.delete` |
| [x] | POST | `/presets/{slug}/restore` | `restorePreset`; alias: `client.presets.restore` |
| [x] | GET | `/rerank/models` | `listRerankModels`; alias: `client.rerank.listModels` |
| [x] | GET | `/scim/organization-role-mappings` | `listSCIMOrganizationRoleMappings`; alias: `client.scim.listOrganizationRoleMappings` |
| [x] | POST | `/scim/organization-role-mappings` | `createSCIMOrganizationRoleMapping`; alias: `client.scim.createOrganizationRoleMapping` |
| [x] | DELETE | `/scim/organization-role-mappings/{id}` | `deleteSCIMOrganizationRoleMapping`; alias: `client.scim.deleteOrganizationRoleMapping` |

## Notes

- Analytics meta/query use a focused November 4 contract review, including classifier options and unset-bucket filtering; see [analytics queries](../guides/analytics.md). Management-key access was not tested live.

- System One and alpha Decisions follow the December 7 contract review. See [Decisions](../guides/resources.md#decisions).
- OAuth workload identity follows the December 5 contract review. See [token exchange and signing keys](../guides/resources.md#oauth-workload-identity).
- Vault secret management follows the December 5 contract review. See [Vault](../guides/resources.md#vault).
- Container files follow the December 4 contract review. See [cursor handling, binary downloads, and promotion](../guides/resources.md#container-files).
- SCIM group listing, workspace mappings, and sync jobs follow the December 4 contract review. See [SCIM](../guides/resources.md#scim).
- Private endpoints follow the December 1 contract review. The Swift pricing helper uses `PATCH /private-endpoints/{id}`. The standalone PUT pricing and parameter paths appeared in the October inventory and are absent from the December 9 snapshot. See [private endpoints](../guides/resources.md#private-endpoints).
- Server-tool list/get use a focused November 4 contract review, including engine pricing, schemas, API-format filtering, and native models; see [server-tool catalog](../guides/server-tools.md).

- External-user lifecycle support uses the October 31 snapshot, reviewed on November 3. See [external-user registrations](../guides/external-users.md) for ID constraints, inactive filtering, reactivation, and no-content deletion.
- Update the status checkbox and SDK notes when implementing a new endpoint.
- Keep public method names and resource aliases in sync with the family extensions in `Sources/OpenRouter/Public/Client/`.
- OpenRouter-specific request features implemented inside existing endpoints, such as provider routing, reasoning, web search options, response caching, multimodal content parts, and fallback helpers, are not tracked as separate endpoints here.
- The OpenAPI spec is the best source of truth for endpoint inventory because it includes endpoints beyond chat and model listing.

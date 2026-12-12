---
type: Guide
title: Resource examples
description: Access generation metadata, discovery, files, workspaces, organization members, keys, BYOK, activity, and reranking.
tags: [resources, models, files, workspaces, organization, keys, byok, authentication, rerank]
sources:
  - resource: https://openrouter.ai/docs/use-cases/oauth-pkce
    title: OpenRouter OAuth PKCE guide
  - resource: https://openrouter.ai/openapi.json
    title: OpenRouter OpenAPI specification
---

# Resource examples

These snippets assume a [configured client](../getting-started/quick-start.md)
and an async context. Check [endpoint coverage](../reference/endpoint-coverage.md)
for aliases, supported filters, and authentication requirements.

For asynchronous provider work, see [batch processing](batches.md). The batch API
uses inline requests; it is not an uploaded-file workflow.

For management-key policy CRUD and key/member assignments, see
[guardrails](guardrails.md).

For external telemetry configuration and forwarding policies, see
[observability destinations](observability.md).

For saved configuration and version history, see [presets](presets.md).

For organization-scoped tracking-ID registrations and deactivation, see
[external users](external-users.md).

## Generation metadata

```swift
let generation = try await client.getGeneration(id: "gen_123")
let generationContent = try await client.listGenerationContent(id: "gen_123")

// Raw fallback JSON helpers.
let generationRaw = try await client.getGenerationRaw(id: "gen_123")
let generationContentRaw = try await client.listGenerationContentRaw(id: "gen_123")
```

## Generation feedback

Use a management key to submit structured feedback on a generation made by your
account.

```swift
let result = try await client.generations.submitFeedback(
  .init(generationID: "gen-example", category: "incorrect_response",
        comment: "The response repeated the same paragraph."))
print(result.data.success)
```

The same API is available as `client.submitGenerationFeedback(_:options:)`.
The comment is optional and can contain up to 1,000 characters. OpenRouter
validates the generation ID and category.

Requests use a single attempt by default. A timeout can leave the outcome
unknown. OpenRouter keeps the first submission per account and generation.
A repeat returns HTTP 409, which the SDK surfaces as an API error. A conflict
confirms that feedback already exists but does not identify the stored content.
[OpenRouter OpenAPI specification](https://openrouter.ai/openapi.json)

## Discovery, credits, and activity

```swift
let models = try await client.models.list()
let userModels = try await client.models.listUser(offset: 0, limit: 25)
let credits = try await client.credits.get()
let activity = try await client.activity.get(date: "2026-08-10", groupBy: "workspace")
let rankings = try await client.datasets.rankingsDaily(period: "week", modality: "text")
let providers = try await client.providers.list()
let endpoints = try await client.endpoints.list(author: "openai", slug: "gpt-4o-mini")
let zdrEndpoints = try await client.endpoints.listZDR()
```

Credits and activity require a management API key.

Dedicated image-model and provider-capability discovery is documented in
[Media APIs](media.md#image-model-discovery), separately from generic model discovery.

## App rankings

Use any valid OpenRouter API key to query public app rankings for an inclusive
UTC date window. Omit dates to use the server's default window ending on the
most recent completed UTC day. Read the resolved dates from `response.meta`.

```swift
let response = try await client.datasets.appRankings(
  category: "coding", subcategory: "cli-agent", sort: "trending",
  limit: 25, offset: 0)

for app in response.data {
  print(app.rank, app.appName, app.totalTokens)
}
```

The same API is available as `client.getAppRankings()`. The default
`popular` sort ranks by total token volume. The `trending` sort ranks by
growth over the average of the three preceding equal-length windows and may
return fewer rows than requested. Ranks are relative to the filtered list and
remain absolute across pages. Token totals are decimal strings to preserve
precision. Tokenizers vary by provider.

The dataset uses CC BY 4.0. When quoting or republishing it, credit OpenRouter
(openrouter.ai/apps) and include the timestamp from `response.meta.asOf`.
[OpenRouter OpenAPI specification](https://openrouter.ai/openapi.json)

## Private providers

Use an organization management key with the private endpoints entitlement.
Create an organization-private provider and pass its slug as `providerSlug`
when creating private endpoints for it.

```swift
let provider = try await client.privateProviders.create(
  .init(name: "Acme Inference", baseURL: "https://inference.example.com/v1"))
let slug = provider.data.slug
let updated = try await client.privateProviders.update(
  slug: slug, .init(displayName: "Acme Production"))
```

The provider's base URL is optional and acts as the default for its endpoints.
Update requests can change the display name or base URL. Omit a field to leave
it unchanged and supply at least one change. The name and slug are immutable.
Deletion returns the deleted slug. If private endpoints still use the
provider, OpenRouter returns HTTP 409.

## Private endpoints

Use an organization management key with the Private Endpoints Enterprise add-on.
OpenRouter requires a full organization read/write management key for
create-and-activate and requests that set an explicit upstream URL. Validation
sends a live request through the provider's BYOK credential in the selected
workspace.

```swift
let request = CreatePrivateEndpointRequest(
  modelPermaslug: "openai/gpt-4o-2024-08-06",
  providerSlug: "openai",
  upstreamModelID: "gpt-4o-2024-08-06",
  baseURL: "https://api.openai.com/v1",
  pricing: .init(prompt: "0.0000025", completion: "0.00001"),
  activate: .init(workspaceID: workspaceID)
)

do {
  let response = try await client.privateEndpoints.create(
    request, options: .init(extraHeaders: ["Idempotency-Key": stableCreateKey]))
  print(response.data.id)
} catch let error as OpenRouterError {
  guard let failure = error.privateEndpointValidationFailure else { throw error }
  // Keep the ID so you can update and validate the existing draft.
  print(failure.endpoint.id)
}
```

Reuse the same idempotency key and unchanged request when retrying a create.
A failed create-and-activate can retain the draft even though the API returns
HTTP 422. The error exposes the draft and any validation checks returned by the
server. For a separate validation call, inspect `response.data.passed` before
activating. Failed checks can arrive with HTTP 200.

Use `update` for partial changes. Nullable fields default to `.unchanged` and
accept `.value(...)` or `.null`. Use `updatePricing` to replace the pricing
schedule through the current PATCH route. Rates are decimal strings in USD
per token.

Disabling pauses routing and enabling resumes it. Deleting removes the endpoint
from routing. Pass `draftOnly: true` to delete only if the endpoint is still
a draft.

## SCIM

Use an organization management key for an Enterprise organization with SCIM
enabled. List directory groups and workspace mappings with `offset` and
`limit`. The group list supports exact-match `displayName` and `externalID`
filters. Both filters must match when supplied together. Read `totalCount` for
the number of matching records.

```swift
let mapping = try await client.scim.createGroupMapping(
  .init(scimGroupID: groupID, workspaceID: workspaceID, role: .member))

let job = try await client.scim.createSyncJob()
// Use the job ID to check progress in a subsequent request.
let current = try await client.scim.getSyncJob(id: job.data.id)
```

Creating an existing mapping with the same role reapplies it to group members.
The server returns HTTP 409 if the existing mapping has a different role. Use
`updateGroupMapping` to change that role.

Deleting a mapping requires an explicit `keepMembers` choice. Pass `false`
to revoke SCIM-managed workspace memberships that no surviving mapping grants.
Pass `true` to retain eligible members of an active group as manually managed.
Surviving mappings still control memberships they grant. Stale SCIM
memberships and memberships from soft-deleted groups can still be revoked.

Sync creation returns HTTP 202 when the server accepts the job. Check
`getSyncJob` until `status` is `succeeded` or `failed`. The job can be
`queued` or `running` in the meantime. Inspect `errorMessage` even on success
because it can identify optional work that failed after groups synchronized.
Retain the returned job ID to check progress without requesting another sync.

### Organization-role mappings

Use the same SCIM management client to map directory groups to organization
roles. The list response includes `roleMappingEnabled` and each mapping's
`precedence`. Lower precedence values win for members of multiple mapped
groups. An unsynced group can have a null SCIM group ID.

```swift
let mappings = try await client.scim.listOrganizationRoleMappings()
let created = try await client.scim.createOrganizationRoleMapping(
  .init(scimGroupID: groupID, role: .member))
```

Enable organization-role mapping in the dashboard before writing. A mapping
applies on the next SCIM sync. To delete one, pass the mapping ID to
`deleteOrganizationRoleMapping(id:)`. The server returns HTTP 409 when
mapping is disabled or when deletion would remove the last admin mapping.

## Vault

Use an API key for an active workspace with Intern API programme access and a
non-regional OpenRouter endpoint. The key selects the workspace. Intern
operations apply to an intern within that workspace. An intern's own key is
confined to that intern. Writes depend on the caller's Vault write access.

```swift
let vault = client.vault
let stored = try await vault.storeSecret(
  name: "service_token", .init(value: serviceToken, hosts: ["api.example.com"]))
let copied = try await vault.copySecretsToIntern(
  internID: internID, .init(names: [stored.data.name]))
let effective = try await vault.listEffectiveSecrets(internID: internID)
```

List operations return metadata only and support `limit` and `offset`. When
`hasMore` is true, advance the offset by the number of entries received. Effective
secrets report the winning scope for each name in precedence order from the
intern to its attached vault to the workspace.

Secret writes create or replace a value and bind it to exact hostnames. The SDK
redacts the value in request descriptions and omits server response text from
store errors, which retain the status and API code when available. Copying
replaces matching intern secrets and preserves host bindings. The copy fails as
a whole if a workspace secret is missing or lacks host bindings.

Delete operations require HTTP 204 on success. A repeated delete can return
HTTP 404 after the first succeeds. Some legacy secrets appear in metadata lists
but must be stored again through the API before they can be deleted or copied.

List the intern's visible, enabled connections with
`client.vault.listInternConnections(internID:)`. The response includes
connection keys such as `github` or `mcp:example.com`. When called with the
intern's own key, it can also include typed routing metadata and routing text.
Check `routing` and `routingText` independently for null. Connection keys can
still be present when routing metadata is unavailable.

## OAuth workload identity

Configure an OpenRouter federation policy that trusts your identity provider.
Supply the policy ID and an identity-provider JWT to exchange for a short-lived
OpenRouter access token. If supplied, `scope` must match the policy's target key.
Use the returned access token as a bearer credential and use `expiresIn` to
track its lifetime in seconds.

```swift
let token = try await client.oauth.exchangeToken(
  .init(subjectToken: identityProviderJWT, federationPolicyID: policyID,
        scope: .inference))
let scopedClient = OpenRouterClient(apiKey: token.accessToken)

let signingKeys = try await client.oauth.jwks()
```

The exchange sends a form body. Both operations omit the configured API key
and per-request Authorization headers. Use a session without a default
Authorization header. `jwks()` fetches public key material for a verifier.
The SDK leaves signature and claim verification to the caller. The subject and
access tokens are redacted from diagnostic descriptions. Exchange errors keep
the HTTP status and known OAuth error identifier while dropping response text.

## Decisions

Use `client.systemOne.create` for System One models or
`client.alpha.decisions.create` for the alpha Decisions API. Both accept named
questions for binary judgments (`noul`), choices, ordered scores, and bounding
boxes. The response maps those names to typed answers and can report a refusal
for an individual question.

```swift
let request = DecisionsRequest(
  model: modelID,
  state: .object(["ticket": .string(ticketText)]),
  questions: [
    "is_bug": .noul(instructions: .string("Is this a software defect?")),
    "urgency": .score(criteria: [.string("low"), .string("high")])
  ])
let result = try await client.alpha.decisions.create(request)
if case .noul(let probability, _)? = result.answers["is_bug"] {
  print(probability)
}
```

State accepts text or structured JSON. Alpha Decisions supports media parts in
state and optional named PNG or JPEG assets. Supported media and question types
depend on the provider.

The default alpha URL is `https://openrouter.ai/api/alpha/decisions`. With a
custom API base or per-request override, end the base path in `/v1` so the SDK
can resolve its sibling `/alpha/decisions` route while preserving any proxy
prefix.

## Alpha Extractions

Use `client.alpha.extractions.create` to extract named values from text or
image and PDF assets. Field types include text, numbers, dates, times,
durations, lists, estimates, and forecasts. The response maps names to typed
answers and can return a null value for an undetermined field.

```swift
let request = ExtractionsRequest(
  model: modelID,
  fields: [
    "invoice_date": .date(),
    "total": .number(decimals: 2, instructions: "Extract the amount due")
  ],
  state: invoiceText)
let result = try await client.alpha.extractions.create(request)
if case .number(let answer)? = result.answers["total"], let total = answer.value {
  print(total)
}
```

For image or PDF input, provide named `ExtractionAsset` values with Base64
data and the matching format. When supplied, text spans use Unicode code-point
offsets. The alpha route uses the same custom base URL rules as
[Decisions](#decisions).

## Session costs

Use any valid OpenRouter API key to read the weekly refreshed median USD
spend per sampled session for published harnesses.

```swift
let response = try await client.datasets.sessionCost(
  model: "example/example-model", turnRange: "10-49-turns", limit: 25)

for row in response.data {
  print(row.appName, row.modelPermaslug, row.medianSessionCostUSD)
}
```

The same call is available as `client.getSessionCost()`. Filter by `appSlug`
to select a single harness, or omit it to compare harnesses at a fixed model.
Use `limit` and `offset` to request a page. Each row is aggregated within one
harness and contains no individual sessions. The sample window is available
through `response.meta.windowDays` and `response.meta.windowEndDate`. Both
values are nil when there is no published snapshot.

The dataset uses CC BY 4.0. Credit OpenRouter when reusing or republishing it.
[OpenRouter OpenAPI specification](https://openrouter.ai/openapi.json)

## Task classification market share

Query the trailing seven-day snapshot with any valid OpenRouter API key.

```swift
let response = try await client.classifications.getTaskClassifications(window: .sevenDays)
for task in response.data.classifications {
  print(task.displayName, task.usageShare, task.tokenShare)
}
```

The same call is available as `client.getTaskClassifications()`. Omitting the
window uses the server default of seven days. The response contains per-task
shares, macro-category totals, and top models within each task. Shares are
fractions of classified sampled traffic and exclude the unclassified bucket.
Model shares use the task's sampled traffic as their denominator.

When republishing or quoting the data, credit OpenRouter (openrouter.ai/rankings)
and include the UTC snapshot date from `response.data.asOf`.
[OpenRouter OpenAPI specification](https://openrouter.ai/openapi.json)

## BYOK provider credentials

Use a client configured with a **management API key**. Read operations return
masked metadata, never the provider's raw secret:

```swift
let credentials = try await client.byok.list(offset: 0, limit: 25, provider: "openai")
let totalCredentials = credentials.totalCount
if let id = credentials.data.first?.id {
  let credential = try await client.byok.get(id: id)
  let maskedLabel = credential.data.label
}
```

List also accepts `workspaceID`. Omitted workspace filters resolve to the account's
default workspace; if deleted, pass an explicit workspace UUID or the server
returns HTTP 400. List pagination is manual, with defaults 0/50 and server bounds
offset >= 0 and limit 1–100. Returned `workspaceID == nil` means a global credential,
not the default workspace. IDs/workspace inputs are strings; the server validates
UUIDs. IDs are escaped as single path segments.

Creation, updates, and deletion change provider routing or credentials. Run only
after approving the intended change. Load `providerAPIKey` securely before this
example; never commit it or print the encoded request:

```swift
let created = try await client.byok.create(
  .init(provider: "openai", key: providerAPIKey, name: "Production")
)
let updated = try await client.byok.update(
  id: created.data.id,
  .init(allowedModels: .value(["openai/gpt-4o-mini"]), name: .null)
)
// Explicitly approve secret removal before uncommenting:
// let deleted = try await client.byok.delete(id: created.data.id)
```

Flat aliases are `listBYOKKeys`, `createBYOKKey`, `getBYOKKey`, `updateBYOKKey`,
and `deleteBYOKKey`; resource and flat methods accept `RequestOptions`. Create
requires `provider` and a nonempty `key`, and optionally scopes to `workspaceID`.
PATCH may rotate `key`, but cannot change provider/workspace. Nullable settings
use `BYOKField`: `.unchanged` omits, `.null` clears, `.value(...)` assigns. Create
optionals omit nil values. Secret-bearing request descriptions and reflection
are redacted; JSON encoding intentionally contains the secret for transmission.

Policies include `allowedModels`, `allowedUserIDs`, `allowedAPIKeyHashes`,
`isRequired`, `isBYOKOnly`, `isFallback`, `disabled`, `declaredRegion`, and
`declaredZDR`. Null allowlists remove restrictions; supplied API-key hash lists
require 1–100 account-owned hashes. The server validates policy combinations:
`isBYOKOnly` cannot be combined with `isFallback`. `isRequired` removes shared
provider capacity for the credential's model scope; `isBYOKOnly` removes it for
every model on that provider. Region/ZDR declarations are self-reported, not
independent privacy guarantees; null clears the declaration/inherits policy.
OpenAI/Fireworks key rotation may re-derive the region from key material.

Deletion soft-deletes the credential and wipes its secret; success requires
`deleted: true`. No mutation happens automatically. Retries default to disabled;
do not blindly retry ambiguous creation, rotation, or deletion failures. Normal
typed API errors expose authentication, permission, validation, not-found, and
conflict failures. No live management mutation was used to validate this support.

## Workspace discovery

Use a client configured with a **management API key** to list or retrieve
workspaces. Both operations are read-only:

```swift
let workspaces = try await client.workspaces.list(offset: 0, limit: 25)
let totalWorkspaces = workspaces.totalCount
let workspace = try await client.workspaces.get(id: "production")
// `id` accepts a workspace UUID string or a slug, not a path.
let workspaceID = workspace.data.id
```

Flat aliases are `client.listWorkspaces(offset:limit:options:)` and
`client.getWorkspace(id:options:)`. Omit pagination parameters to use server
defaults (offset 0, limit 50). The API accepts a nonnegative offset and a limit
from 1 through 100. Parameters are passed through; the server validates bounds.
`totalCount` is the total available count, not the size of the current page;
pagination is manual.

`Workspace` exposes names, defaults, logging settings, timestamps, and optional
budget/tool settings. Nullable values remain optional; the presence of settings
in this response does not imply that all settings are configurable. Workspace
create/update/delete and member list/add/remove are supported; budget APIs are
supported separately below. See [limitations](../reference/limitations.md)
for nullable request settings and destructive deletion restrictions. These operations
surface authentication/permission failures through the normal typed API errors;
retrieving an unknown workspace can return HTTP 404.

## Workspace members

Use a management key to list memberships by workspace UUID or slug:

```swift
let members = try await client.workspaces.listMembers(id: "production", offset: 0, limit: 25)
for member in members.data {
  let userID = member.userID
  let role = member.role
}
let totalMembers = members.totalCount
```

The flat alias is `client.listWorkspaceMembers(id:offset:limit:options:)`.
For a single page, omitted offset/limit use server defaults 0/50; the server
validates offset >= 0 and limit 1–100. `totalCount` describes all memberships,
including when the requested page is empty. IDs and slugs are encoded as one
path segment. Default workspaces return all organization members through implicit
membership. Each `WorkspaceMembership` contains its membership ID, workspace ID,
user ID, extensible role string, and creation timestamp. Authentication,
permission, and missing-workspace failures use the normal typed API errors.
See [member pagination](#member-pagination) to iterate across pages.

## Workspace budgets

These operations require a **management API key**. `workspaceRef` accepts a UUID
or slug, encoded as a single path segment. Intervals are `.daily`, `.weekly`,
`.monthly`, and `.lifetime`:

```swift
let budgets = try await client.workspaces.listBudgets(workspaceRef: "production")
let monthly = try await client.workspaces.getBudget(
  workspaceRef: "production", interval: .monthly
)
// Changes enforcement immediately; run only after approving the limit.
let updated = try await client.workspaces.upsertBudget(
  workspaceRef: "production", interval: .monthly,
  .init(limitUSD: 100, includeBYOKInBudgets: false)
)
// Removes this interval only; uncomment after confirming the intended change.
// let deletion = try await client.workspaces.deleteBudget(
//   workspaceRef: "production", interval: .monthly
// )
```

Flat aliases are `listWorkspaceBudgets`, `getWorkspaceBudget`,
`upsertWorkspaceBudget`, and `deleteWorkspaceBudget`. All accept `RequestOptions`.
The server requires `limitUSD > 0` and strictly decreasing limits as intervals
narrow: lifetime > monthly > weekly > daily. Enforcement is immediate. Models
contain the budget ID, workspace ID, USD limit, reset interval, and creation/update
timestamps, not usage or currency fields. A null `resetInterval` means lifetime.

List/get/upsert responses may include `includeBYOKInBudgets`. Upsert accepts an
optional nonnullable boolean: omit it to leave the current setting unchanged;
`false` explicitly excludes BYOK spend. This flag is **workspace-wide**, not per
interval. Delete returns `deleted`, true even for an already absent interval;
other intervals and the workspace BYOK setting are unchanged.

Official contracts: [list](https://openrouter.ai/docs/api/api-reference/workspaces/list-workspace-budgets.md),
[get](https://openrouter.ai/docs/api/api-reference/workspaces/get-a-workspace-budget.md),
[upsert](https://openrouter.ai/docs/api/api-reference/workspaces/create-or-update-a-workspace-budget.md),
and [delete](https://openrouter.ai/docs/api/api-reference/workspaces/delete-a-workspace-budget.md).

## Organization members

Use a client configured with a **management API key**:

```swift
let members = try await client.organization.listMembers(offset: 0, limit: 25)
let totalMembers = members.totalCount
// After selecting and approving an organization member to add:
if let member = members.data.first {
  let result = try await client.workspaces.addMembers(
    id: "production", .init(userIDs: [member.id])
  )
}
```

The flat alias is `client.listOrganizationMembers(offset:limit:options:)`.
Both surfaces accept per-request options. Omit pagination for server defaults
(offset 0, limit 50); the server validates offset >= 0 and limit 1–100. No filters
are supported. `totalCount` is the total available count, including on an empty
page. For automatic iteration, see [member pagination](#member-pagination). `OrganizationMember` exposes `id`, optional
`firstName`/`lastName`, `email`, and an extensible `role` string (currently
`org:admin` or `org:member`). Names that are null or absent decode as nil.
Authentication and permission failures use normal typed API errors. Organization
settings are supported separately below.

## Organization settings

Use a management API key associated with the organization:

```swift
let settings = try await client.organization.getSettings()
let organizationID = settings.data.id
let filteredDashboard = settings.data.isFilteredModelCatalogEnabled
// Changes the organization's dashboard catalog preference; run only after approval:
// let updated = try await client.organization.updateSettings(
//   .init(isFilteredModelCatalogEnabled: false)
// )
```

Flat aliases are `getOrganizationSettings(options:)` and
`updateOrganizationSettings(_:options:)`; both resource methods also accept
per-request options. The API uses the organization associated with the management
key, with no organization ID, workspace, pagination, or filter parameters.
Both operations return `OrganizationSettingsResponse` containing required `id`
and `isFilteredModelCatalogEnabled` fields. Neither field is nullable.

PATCH requires `UpdateOrganizationSettingsRequest(isFilteredModelCatalogEnabled:)`.
The Boolean is **required**, even though the verb is PATCH: false is transmitted
explicitly, not omitted. The SDK exposes no empty/default update or null-clearing
state for this field. No settings default is inferred from a missing response key.

When enabled, the signed-in dashboard lists only models the organization can use.
This is a catalog visibility preference, **not** a change to inference eligibility
or routing. API-key requests to `GET /models` already list only models that key
can use, regardless of this switch; anonymous requests receive the public catalog.
Do not use this preference as a substitute for guardrails or access controls.

Normal typed errors expose missing credentials, insufficient permissions,
unavailable organization settings (HTTP 404), and server failures; PATCH also
documents invalid-input errors. Retries remain opt-in. Existing organization
member listing and async pagination are unaffected.

Review used the verified October 31 OpenAPI snapshot, not a newly validated
November 3 download. Offline tests do not establish live account entitlements or
dashboard behavior; no live organization setting was changed for validation.

## Member pagination

Both member resources offer on-demand async sequences with management keys:

```swift
for try await member in client.workspaces.members(id: "production", limit: 25) {
  print(member.userID)
}
for try await member in client.organization.members(limit: 25) {
  print(member.email)
}
```

Both accept `offset` (default 0), `limit` (default 50), and per-request `options`.
The server validates offset >= 0 and limit 1–100. Existing `listMembers` methods
and flat aliases still return individual pages and their total counts.

`OffsetPaginatedSequence` fetches its first page on the first `next()` call and
buffers only the current page. Each iterator starts independently. No next page
is requested until the current page is consumed; breaking a loop starts no
background requests. Offsets advance by the number of members returned. A short
page continues if its total count indicates more members; an empty page or reaching
the reported total ends iteration. Errors terminate the iterator and propagate
to the caller without restarting pagination. Request-level retry policy still applies.

Cancellation is checked before requests, before yielding buffered members, and
after a request completes. In-flight requests use the existing transport's task
cancellation behavior. Offset pagination is not a snapshot: membership changes
between requests can cause duplicates or omissions. Helpers for other resources,
including cursor-based files and batches, remain deferred.

## File retrieval

Use an API key with access to the requested workspace and, when applicable, the
selected provider storage. These operations do not delete or modify files:

```swift
let filesPage = try await client.files.list(limit: 25, order: "asc")
if let fileID = filesPage.data.first?.id {
  let fileInfo = try await client.files.get(id: fileID)
  if case .openRouter(let file) = fileInfo, file.downloadable {
    let download = try await client.files.content(id: fileID)
    let bytes = download.data
    let contentType = download.contentType // May be absent.
    // Consume bytes without assuming UTF-8 text.
  }
}
if let nextCursor = filesPage.cursor {
  let nextPage = try await client.files.list(limit: 25, cursor: nextCursor, order: "asc")
  // Consume nextPage in your app; pagination is explicit.
}
```

Flat aliases are `listFiles`, `getFile`, and `downloadFileContent`. All accept
`RequestOptions`; each also accepts optional `workspaceID: UUID` and `provider`
filters. Omit `provider` for OpenRouter storage; provider-backed access uses your
configured provider credentials. This option selects storage, **not** response shape.

### Shapes and pagination

- Metadata is `FileResponse`: `.openRouter(FileMetadata)`,
  `.anthropic(FileMetadata)`, `.openAI(OpenAIFileMetadata)`, or `.unknown(JSONValue)`.
  `_shape` selects the response representation. Unknown string shapes retain raw
  JSON; malformed known shapes fail decoding rather than silently falling back.
- Untagged legacy payloads infer OpenAI from `object: "file"` or an integer
  `created_at`; otherwise they decode as native metadata. Untagged native and
  Anthropic payloads cannot be distinguished.
- `FileListResponse` retains `hasMore`, `firstID`, `lastID`, optional `cursor`,
  `shape`, `object`, and `rawPayload`. OpenRouter uses the opaque next-page cursor;
  provider shapes may instead use ID-based pagination. Do not assume `cursor`
  exists just because `hasMore` is true.
- List parameters include `limit` (1–1000), `cursor`, `after`, `afterID`,
  `beforeID`, and `order`. Parameters pass through unchanged. OpenRouter storage
  supports only ascending order and does not support `beforeID`.
- OpenAI metadata preserves integer `createdAt` and `bytes`; native metadata
  retains a timestamp string and `sizeBytes`. `purpose` and `status` are open strings.
- Raw-backed response models encode their `rawPayload`, matching existing
  `FileMetadata` behavior. Editing a typed property alone does not rewrite that
  payload. Known `FileResponse` cases emit the corresponding `_shape` on encoding.

**Content downloads buffer the entire file in memory.** The upstream contract
allows downloads only for server-created files; uploaded files return HTTP 400.
Treat `downloadable` as metadata, not a guarantee that a later request will succeed.
IDs are encoded as one path segment; the server validates the documented ID pattern
(`^[\w-]+$`, 1–256 characters). HTTP errors use normal `OpenRouterError.apiError`
handling. Existing `files.upload` still returns `FileMetadata` and does not expose
provider-backed uploads.

## Container files

Use the canonical container ID returned by the bash or shell tool and an API
key with access to that workspace. A restarted session returns a new container
ID. List files in path order and use `get` to fetch metadata for an individual
file ID.

```swift
let files = client.containers.files
var after: String?
repeat {
  let page = try await files.list(containerID: containerID, after: after)
  for file in page.data {
    print(file.path)
  }
  after = page.hasMore ? page.lastID : nil
} while after != nil

let download = try await files.content(containerID: containerID, fileID: fileID)
let durableFile = try await files.promote(containerID: containerID, fileID: fileID)
```

When `hasMore` is true, send the returned `lastID` as `after`. An empty
page can still contain a resume cursor when the server reaches a scan boundary.
The content call buffers raw bytes in memory and exposes the response content type.

Promotion copies the file to durable workspace storage and counts against the
workspace quota. The response contains a new Files API ID that you can use with
`client.files.content(id:)`. Promotion has no automatic retries by default.
An ambiguous failure can occur after the server copies the file, so check
workspace storage before repeating the request.

## File deletion

**Deletion is irreversible.** Verify the file identity, workspace, and provider,
and obtain explicit approval before calling `client.files.delete`. The SDK does
not prompt for confirmation or automatically delete files after download.

```swift
// Destructive: uncomment only after confirming the target file and storage scope.
// let deletion = try await client.files.delete(
//   id: "<confirmed-file-id>", options: .init(retries: RetryPolicy.none)
// )
```

The flat alias is `client.deleteFile(id:workspaceID:provider:options:)`.
Both forms accept optional `workspaceID: UUID`, `provider`, and `RequestOptions`,
using the same storage-scoping rules as retrieval. The `downloadable` flag limits
downloads, not deletion.

`FileDeleteResponse` distinguishes native, Anthropic, OpenAI, and unknown shapes.
Known responses require a native `type: "file_deleted"` or OpenAI
`object: "file", deleted: true` marker; malformed confirmations fail decoding.
Unknown shapes preserve raw JSON but have `isConfirmed == false`. Check the
returned `id` against the approved target before treating the response as its
confirmation. Untagged legacy native/OpenAI responses are also supported.

Retries are disabled by default. Do not automatically retry a destructive request
after a transport failure: the server may already have deleted the file even
though no confirmation reached the client. Inspect the result explicitly.

## Key management and authorization codes

Current-key metadata accepts an ordinary bearer key. Management operations and
authorization-code creation require a management key. **Creating/updating keys
changes account state. Deleting a key is permanent.**

```swift
let currentKey = try await client.keys.current()
let managedKeys = try await client.keys.list(includeDisabled: false, offset: 0)
let managedKey = try await client.keys.get(hash: "hash_example_metadata_only")
let disabledKey = try await client.keys.update(
  hash: "hash_example_metadata_only", .init(disabled: true)
)
// Destructive and permanent: only run after confirming the target key.
// let confirmation = try await client.keys.delete(hash: "hash_example_metadata_only")
let createdKey = try await client.keys.create(.init(name: "Service integration"))
// `createdKey.key` is returned once; store it securely without logging or printing it.
// Authorization codes require a management key. Prefer S256 PKCE; codes are short-lived and single-use.
let authCodeRequest = CreateAuthKeysCodeRequest(
  callbackURL: "https://example.com/openrouter/callback",
  codeChallenge: "base64url-sha256-challenge",
  codeChallengeMethod: "S256"
)
// Do not print or persist the returned authorization code.
// let authCode = try await client.auth.keys.createCode(authCodeRequest)
```

## Authorization-code exchange with PKCE

Exchange does **not** require a management key or any bearer key. Use
`OpenRouterClient()` before the user has connected their account. Exchange also
omits the Authorization header when a client API key or request-level extra
Authorization header is configured. If an injected `URLSession` has an
Authorization entry in its configuration's `httpAdditionalHeaders`, exchange
throws `OpenRouterError.unauthenticatedSessionRequired` before sending. Header
names are checked case-insensitively. Create a session without that entry for
exchange; changing the configuration after creating the session is insufficient.
Custom session delegates and protocols remain responsible for not adding credentials.

1. Generate a cryptographically random, per-attempt PKCE verifier (43–128
   URL-safe characters). Keep it private until exchange. Compute the S256
   challenge as base64url(SHA256(verifier)), without padding. The SDK does not
   generate these values or handle browser redirects.
2. Open `https://openrouter.ai/auth` with URL-encoded `callback_url`,
   `code_challenge`, `code_challenge_method=S256`, and an unpredictable `state`.
   Save the state locally and verify that the callback's state matches before
   accepting its `code`. Alternatively, a trusted backend can create a code
   using the management-key API above with the same challenge.
3. Exchange the code promptly using the **original verifier**, not the challenge:

```swift
let authClient = OpenRouterClient()
// Replace these placeholders with the validated callback code and saved verifier.
let exchanged = try await authClient.auth.keys.exchange(.init(
  code: "<code-from-callback>",
  codeVerifier: "<original-random-verifier>",
  codeChallengeMethod: "S256"
))
// Store exchanged.key securely (for example, in Keychain); never print it.
let userClient = OpenRouterClient(apiKey: exchanged.key)
```

The flat alias is `authClient.exchangeAuthCodeForAPIKey`. The response contains
`key` and optional `userID`. Codes are single-use and expire after approximately
10 minutes. Restart authorization if the code is expired or already consumed.
For codes created without PKCE, omit both optional PKCE fields; S256 is recommended.
The request/response descriptions redact codes, verifiers, and keys, but encoding
them to JSON still exposes their credentials. Do not log payloads.

Invalid parameters or challenge methods return HTTP 400; invalid/expired codes
or incorrect verifiers return HTTP 403, surfaced as `OpenRouterError.apiError`.
Exchange uses the normal request options; retries are disabled by default.
Avoid automatic retries because a code may have been consumed before a connection
failure. See [endpoint coverage](../reference/endpoint-coverage.md) for aliases.

## Reranking

```swift
let reranked = try await client.rerank.create(.init(
  model: "cohere/rerank-v3.5", query: "Swift concurrency",
  documents: [.text("Actors protect mutable state."), .object(.init(text: "Structured concurrency guide"))],
  topN: 2
))
```

For embeddings and legacy completions, see the [example CLI](../reference/example-cli.md).

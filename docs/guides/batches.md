---
type: Guide
title: Batch processing
description: Submit inline requests, retrieve batch results, and explicitly purge terminal jobs.
tags: [batches, asynchronous, inference, billing]
sources:
  - resource: https://openrouter.ai/openapi.json
    title: OpenRouter OpenAPI specification
  - resource: https://openrouter.ai/docs/batch-quickstart
    title: OpenRouter Batch API Quickstart
---

# Batch processing

Use a [configured client](../getting-started/quick-start.md) to create a batch,
list jobs, or retrieve one job. **Creating a batch submits real provider work and
can incur charges.** The SDK does not submit jobs, poll, or execute callbacks
automatically. Normal tests use mocked responses, not live submissions.

## Build and explicitly submit

The current API takes **inline request objects**, not an uploaded JSONL input
file. All requests in a batch share one model and endpoint. Each `customID` must
be nonempty and unique within that batch. If a request body includes `model`, it
must match the batch's model.

```swift
let batchRequest = CreateBatchRequest(
  endpoint: "/v1/embeddings",
  model: "openai/text-embedding-3-small",
  requests: [
    .init(customID: "embedding-1", body: ["input": .string("Hello, world")])
  ],
  completionWindow: "24h"
)
// Submits real work and may incur cost. Uncomment only when intentional:
// let submitted = try await client.batches.create(
//   batchRequest, options: .init(retries: RetryPolicy.none)
// )
```

Supported endpoint values are `/v1/chat/completions`, `/v1/responses`,
`/v1/messages`, and `/v1/embeddings`. Endpoint strings remain open for forward
compatibility; the server validates supported values and request contents.
Each request body is `[String: JSONValue]`, preserving endpoint-specific fields.

Optional `BatchProviderPreferences` exposes only `only` and `allowFallbacks`;
do not pass the broader synchronous provider-routing options. An optional
`callbackURL` must use HTTPS. The SDK does not implement a webhook receiver.
The current completion window is `"24h"` (also the server default when omitted).
The server validates these constraints and the 200 MB submission limit.

OpenRouter requires `endpoint`, `model`, `provider`, `completion_window`, and
`callback_url`, when present, to precede `requests` in the JSON document.
`createBatch` uses sorted-key encoding to satisfy this wire-order requirement.
Ordinary `JSONEncoder` encoding outside that API does not guarantee this order.

HTTP **202** returns a `BatchObject`, initially in `validating` status. Acceptance
does not mean provider validation or processing has succeeded. Retries default
to disabled; do not automatically resubmit after a transport failure because the
original batch may already have been accepted.

## List and retrieve

```swift
let batchesPage = try await client.batches.list(
  limit: 20, statuses: ["completed", "failed"], createdAfter: "2026-10-01"
)
if batchesPage.hasMore, let lastID = batchesPage.lastID {
  let nextPage = try await client.batches.list(
    limit: 20, after: lastID, statuses: ["completed", "failed"],
    createdAfter: "2026-10-01"
  )
  // Consume nextPage in your app; pagination is explicit.
}
// Replace this placeholder with an existing job ID:
let batch = try await client.batches.get(id: "batch_example")
let status = batch.status
let counts = batch.requestCounts
for result in batch.results ?? [] {
  let customID = result.customID
  let responseBody = result.response?.body // JSONValue for the submitted endpoint.
  let requestError = result.error
  // Correlate customID and inspect response/error explicitly.
}
```

Flat aliases are `createBatch`, `listBatches`, and `getBatch`. All accept
`RequestOptions` and use normal API-key authentication. Jobs are scoped to the
authenticating key's workspace; these operations do not take workspace/provider
query filters. The provider is selected through the creation body's routing
preferences and returned in job metadata.

Listing is newest-first. `limit` accepts 1–100, and `after` uses the previous
page's `lastID`. `statuses` becomes repeated `status` query parameters, not a
comma-separated string. Supported list filters are `validating`, `in_progress`,
`completed`, `failed`, `expired`, and `cancelled`. `createdAfter` and
`createdBefore` are strict bounds, passed through as digit timestamp strings,
dates, or date-times. Keep all filters when advancing to another page.

List items have no results (`results` is null); retrieve a job to access them.
Retrieved statuses also include `finalizing` and `cancelling`. Status and provider
strings remain open for future values. There is no automatic polling or terminal
state inference in the SDK.

## Results, billing, and retention

`BatchObject` exposes request counts, Unix timestamps, nullable usage/results,
provider information, and batch-level errors. Per-request results retain their
`customID`, HTTP status/request ID, raw `JSONValue` response body, and error
details. Do not assume every body is a chat completion: the batch endpoint may
instead produce Responses, Messages, or embedding results. Usage remains raw
JSON to preserve provider-specific accounting fields.

The object and list envelope retain `rawPayload`, including unmodeled fields.
Encoding uses that payload; editing a typed response property alone does not
rewrite the authoritative JSON. A successful HTTP response can still describe a
failed batch, so inspect `status`, the batch error, and each request result.

Creation can return HTTP 402 when the estimated cost exceeds the available
balance. Retrieval can also return **402 with batch metadata but withheld
results** until credits cover the finalized charge. This surfaces as
`OpenRouterError.apiError`; its `rawBody` retains the metadata, not a successful
`BatchObject` return. Do not resubmit the work to resolve that payment condition.

Save needed results: upstream requests/results expire 30 days after submission,
after which retrieval returns HTTP 410. `expiresAt` is instead the assigned
provider's processing deadline: it may exceed 24 hours or be null, and is not the
result-retention deadline.

## Paginated results

For a finished batch, call `client.batches.results(id:limit:cursor:)` to fetch
normalized result rows. Pass each page's `nextCursor` to the next request
while `hasMore` is true. The first request omits the cursor. Results preserve
each response body as JSON, and a row can carry an error independently of the
page's HTTP status. OpenRouter documents a 30-day artifact retention window.

## Cancellation

Call `client.batches.cancel(id:)` to ask the provider to stop a running batch.
Cancellation is enabled per organization. The returned batch can still be
`in_progress`. Poll `client.batches.get(id:)` until it reaches `cancelled`,
`completed`, `failed`, or `expired`. A cancellation request for a terminal
batch returns HTTP 409.

Completed requests can still be billed. For cancelled OpenAI batches, OpenRouter
can expose rows the provider already completed. Other providers' cancelled
batches return no normalized rows. If the provider wrote to your own storage,
the batch snapshot can still include the output location in its raw payload.

## Delete a terminal batch

**Deletion is irreversible and is not cancellation.** It removes a terminal job
from the API and purges OpenRouter-held request/result artifacts. Download needed
results first, verify the job ID, and obtain explicit approval. Billing, usage,
and audit records are retained; do not treat deletion as a refund.

```swift
// Destructive: uncomment only after approval and saving required results.
// let deletion = try await client.batches.delete(
//   id: "<approved-terminal-batch-id>", options: .init(retries: RetryPolicy.none)
// )
```

The flat alias is `client.deleteBatch(id:options:)`. Only `completed`, `failed`,
`expired`, and `cancelled` batches are eligible. The server checks eligibility
when handling DELETE; the SDK does not preflight the status or cancel active jobs.
HTTP 409 can mean a nonterminal job, an unavailable required provider key, or a
state change during deletion. HTTP 502 can mean an upstream batch/file cleanup
failure. Neither is a successful confirmation.

`BatchDeleteResponse` contains `id`, `object`, and `deletion`. Known responses
require `object: "batch"` and `deletion.openrouter: "deleted"`. Check that the
returned ID matches the approved target. Inspect `deletion.upstream` separately:

| Upstream status | Meaning |
|---|---|
| `deleted` | The upstream target was removed. |
| `unsupported` | The provider has no batch-delete API; supported file cleanup still runs. |
| `not_applicable` | The batch never reached that target. |
| Other string | Preserved for forward compatibility; do not infer upstream deletion. |

The upstream entry is omitted when no provider was assigned. A successful HTTP
200 confirms the reported OpenRouter cleanup, **not** that every provider target
was deleted. The response retains `rawPayload`, including nested extensions;
as with other raw-backed batch responses, typed mutations do not rewrite it.

Retries default to disabled. After a transport failure, inspect the state rather
than blindly repeating an irreversible request. The SDK never deletes jobs
automatically during retrieval, polling, or file cleanup.

See [endpoint coverage](../reference/endpoint-coverage.md) for current scope and
[file retrieval](resources.md#file-retrieval) for separate file operations.

---
type: Guide
title: Media APIs
description: Discover image models, generate or stream images, and use audio/video APIs.
tags: [audio, images, video, transcription, integration-tests]
sources:
  - resource: https://openrouter.ai/openapi.json
    title: OpenRouter OpenAPI specification
---

# Media APIs

With a [configured client](../getting-started/quick-start.md):

- `client.audio.speech(_:)` creates speech and returns audio `Data`.
- `client.audio.transcribe(_:)` uploads an `AudioTranscriptionFile` and returns typed text, usage, and the raw response payload.
- `client.videos.create(_:)` creates a job; `client.videos.get(jobId:)` polls it.
- `client.videos.models.list()` discovers video-model capabilities.
- `client.videos.content(_:)` downloads a completed video as buffered `Data` and preserves its response `Content-Type` in `VideoContentResponse`.

**Video downloads buffer the complete file in memory.** For large downloads,
prefer the completed job's unsigned URLs.

## Audio and rerank model discovery

The public speech and transcription catalogs list available models, their merged
capabilities, and the capabilities of each provider endpoint. Inspect the
provider endpoint when a particular combination of inputs or parameters matters.
The detail methods take the model author and slug separately.

```swift
let speech = try await client.audio.listSpeechModels()
let transcription = try await client.audio.listTranscriptionModels()
let rerank = try await client.rerank.listModels(offset: 0, limit: 20)
```

Use `getSpeechModel(author:slug:)` or `getTranscriptionModel(author:slug:)` on
`client.audio` for one model. Audio discovery sends no Authorization header.
Rerank discovery uses the client's API key and returns `totalCount` and
`links.next` for pagination. Modality descriptors preserve the original JSON
alongside named capability maps.

## Asynchronous image and speech jobs

Submit a job with the usual image or speech request. The server responds with
HTTP 202 and a job ID. Poll the job until its status is `completed` or `failed`.
Use the same OpenRouter regional host as the returned `pollingURL`. The SDK
get methods build the polling path from the job ID and configured API base.

```swift
let imageJob = try await client.images.createJob(imageRequest)
let imageStatus = try await client.images.getJob(id: imageJob.id)

let speechJob = try await client.audio.createSpeechJob(speechRequest)
let speechStatus = try await client.audio.getSpeechJob(id: speechJob.id)
```

Completed jobs deliver signed download URLs that work without an API key
until they expire. Treat these URLs as credentials. Speech callers with
status-only access can receive a completed job without a URL or expiry.
For failures, inspect the job's `error` field.

The server requires storage access for both job types and rejects jobs under
zero-data-retention settings. Image jobs also reject layer decomposition.
Speech jobs return one audio URL and reject SSE, timestamp granularities, and
track separation. The SDK performs no automatic polling.

## Image-model discovery

Use normal API-key authentication to discover image models and their provider
endpoints. Both operations are read-only; they do not generate images:

```swift
let imageModels = try await client.images.models.list()
let imageEndpoints = try await client.images.models.endpoints(
  author: "bytedance-seed", slug: "seedream-4.5"
)
for endpoint in imageEndpoints.endpoints {
  let providerTag = endpoint.providerTag // May be null in the API response.
  let capabilities = endpoint.supportedParameters
  let pricingLines = endpoint.pricing
  // Inspect per-endpoint capabilities and pricing; no generation is started.
}
```

Flat aliases are `client.listImageModels(options:)` and
`client.listImageModelEndpoints(author:slug:options:)`. Both forms accept
`RequestOptions`. There are no pagination or filter parameters in the current
discovery contract. Author and slug are each encoded as a single path segment.

`ImageModelsListResponse.data` contains typed IDs, names, descriptions, integer
creation timestamps, architecture modalities, streaming flags, capability maps,
and a relative `endpoints` URL string. That URL is metadata, not an automatically
followed link; use the endpoint method above rather than appending a URL that
already includes `/api/v1` to the client's base URL.

The model list's `supportedParameters` is a coarse union across endpoints. The
endpoint response is definitive for a particular provider and includes
`providerName`, `providerSlug`, nullable `providerTag`,
`allowedPassthroughParameters`, streaming support, and pricing lines. Each line
has open-string `billable`/`unit`, numeric `costUSD`, and an optional `variant`;
do not assume every endpoint has one flat per-image price.

Capability descriptors remain `[String: JSONValue]`, preserving enum, range,
support-flag, and future descriptor shapes without imposing closed Swift enums.
A descriptor's `type: "boolean"` indicates that a parameter is accepted; do not
infer that the request parameter necessarily takes a Boolean value. Modality and
pricing labels also remain open strings for forward compatibility.

The response envelopes retain `rawPayload`, including unmodeled nested fields.
Encoding uses that payload; changing typed properties alone does not rewrite it.
Inspect these fields as metadata, not a promise of availability or a fixed cost.

`supportsStreaming` describes upstream image endpoint capability. The SDK
supports buffered generation and native image SSE below. See
[endpoint coverage](../reference/endpoint-coverage.md).

## Buffered image generation

**Image generation starts real provider work and can incur charges.** Normal
tests use mocked responses and never generate images. Submit only intentionally:

```swift
let imageRequest = ImageGenerationRequest(
  model: "bytedance-seed/seedream-4.5",
  prompt: "A red panda astronaut floating in space, studio lighting",
  n: 1,
  outputFormat: "png"
)
// Paid request: uncomment only when intentional.
// let generated = try await client.images.create(
//   imageRequest, options: .init(retries: RetryPolicy.none)
// )
// Decode output explicitly; the SDK does not render or save it:
// let bytes = generated.data.first.flatMap { Data(base64Encoded: $0.b64JSON) }
```

The flat alias is `client.createImage(_:options:)`; both forms accept
`RequestOptions`. `ImageGenerationRequest` requires `model` and a nonempty
`prompt` (validated by the server). It **always encodes `stream: false`** and has
no writable streaming option. Decoding a request with `stream: true` fails rather
than silently enabling SSE. An unexpected SSE response is a decoding failure,
not a successful buffered result.

Optional fields cover `aspectRatio`, `background`, `inputReferences`, `n`,
`outputCompression`, `outputFormat`, `provider`, `quality`, `resolution`, `seed`,
`sessionID`, `size`, `trace`, and `user`; absent fields are omitted. Strings such
as format and quality remain open for future upstream values. No model, seed,
or image-count defaults are invented by the SDK.

- `ImageGenerationReference(url:)` represents an `image_url` input part. Reference
  strings may be HTTP(S) URLs or base64 data URLs; the API accepts up to 16. There
  is no multipart upload or automatic URL fetch by the SDK.
- `ImageGenerationProviderPreferences` exposes `only`, `ignore`, `order`,
  `allowFallbacks`, raw `sort` (string or configuration object), and per-provider
  `options`. Check the definitive endpoint's accepted passthrough keys. The
  server may drop unrecognized options; forwarding them is not a guarantee of
  provider support. `trace` is a raw JSON map for tracing fields.
- `n` is an upper bound from 1 through 10. Providers may return fewer images,
  and single-image providers can reject `n > 1`.
- A tier `size` combines with `aspectRatio`; explicit pixel dimensions are
  authoritative. Conflicting `resolution` or `aspectRatio` can return HTTP 400.
  Transparent backgrounds require an alpha-capable output format. Compression
  and quality support vary by provider; the server validates constraints.
- Reusing `seed` does not guarantee determinism for every provider.

The documented HTTP 200 response is `ImageGenerationResponse`: integer Unix
`created`, a `data` array, optional typed token counts/cost in `usage`, and
`rawPayload`. Each `ImageGenerationImage` requires `b64JSON` and may include
`mediaType`. **The buffered contract returns base64 bytes, not download URLs.**
Do not assume media type is present or output count equals `n`.

PNG/JPEG/WebP are raster outputs; vectorization models may return SVG as
base64-encoded UTF-8 markup. Decode base64 yourself and treat SVG as untrusted
content before rendering. The complete JSON response and base64 strings are
buffered in memory; this is not progressive image delivery.

The response and usage retain authoritative `rawPayload`, preserving unmodeled
image/usage fields. Typed-property edits alone do not rewrite those payloads.
Cost can be null and usage can be absent; detailed provider accounting remains
available in raw usage JSON. API errors, including payment/quota failures (402),
payload limits (413), and upstream failures, use `OpenRouterError.apiError`.
Do not blindly retry paid work after a transport failure: a provider may already
have processed the original request. Retries default to disabled.

## Streaming image generation

`client.images.stream(_:options:)` and its flat alias
`client.createImageStream(_:options:)` accept the same `ImageGenerationRequest`.
Only the streaming method sends `stream: true`; the request's public `stream`
property and buffered encoding remain false. **Streaming also starts paid work.**
The following function submits nothing until explicitly called:

```swift
func consumeImageStream(
  client: OpenRouterClient, request: ImageGenerationRequest
) async throws {
  for try await event in client.images.stream(request) {
    switch event.type {
    case "image_generation.partial_image":
      // An independent opaque preview, not a fragment to concatenate.
      _ = event.partialImageIndex
      _ = event.b64JSON
    case "image_generation.text_chunk":
      // Phase is an open string; content, reasoning, and draft are distinct.
      _ = event.phase
      _ = event.text
    case "image_generation.completed":
      // Completed base64 output; usage and media type can be absent.
      _ = event.b64JSON
      _ = event.usage
    case "image_generation.buffered_response":
      // A non-streaming provider returned JSON; retain every image.
      _ = event.bufferedResponse?.data
    default:
      _ = event.rawPayload // Unknown event types remain available.
    }
  }
  // Cancellation may end AsyncThrowingStream iteration without throwing.
  try Task.checkCancellation()
}
```

The documented SSE body is a JSON `data` envelope. Its `data.type` is authoritative;
optional SSE `event:` metadata is exposed as `eventName`, even if it differs.
Recognized variants validate their required fields. Unknown types preserve their
raw JSON without imposing known-event field types. Encoding an event uses its
authoritative `rawPayload`, not subsequent typed-property edits; `eventName` is
transport metadata and is not encoded into JSON.

Partial indices identify positions in a partial-image sequence. Do not infer
final-image identity, ordering, or that base64 previews concatenate. Multiple
completion events are allowed, and `n` is not an expected completion count.
Native SSE succeeds only after at least one valid `image_generation.completed`
event **and** `[DONE]`; otherwise normal EOF throws
`ImageGenerationStreamError.incompleteStream`. Keep consuming after a completed
event: a later provider error must still be observed.

An SSE `error` throws `ImageGenerationStreamError.provider` rather than being
yielded as an ordinary event. Its `ImageGenerationProviderError` retains the
message, nullable string `code`/`param`/`type`, and the nested error's raw JSON.
HTTP failures remain `OpenRouterError.apiError`; decoding and transport failures
are not replaced with truncation errors.

Providers without native streaming may ignore the flag and return
`application/json`. The SDK buffers that response and yields one synthetic
`image_generation.buffered_response` event with the full `bufferedResponse`.
Its `rawPayload` is the original buffered response JSON, not an invented SSE
envelope. This path requires no SSE sentinel and does not resubmit the request.

Cancellation terminates the underlying URL task but cannot guarantee provider
work or billing stops. The SDK never automatically renders, saves, downloads,
concatenates, or resubmits image output. Streams can contain large base64 payloads;
buffered fallback retains the whole response in memory. Tests cover mocked
protocol behavior only, not paid provider integration.

## Live video certification smoke test

The full workflow creates provider work, may take up to 10 minutes, and **incurs
provider cost**. It is opt-in and skipped by default, including during normal
`swift test` runs. Run it only with a supported configured model and an
intentional content download:

```bash
OPENROUTER_RUN_INTEGRATION=true \
OPENROUTER_RUN_VIDEO_INTEGRATION=true \
OPENROUTER_RUN_VIDEO_CONTENT_DOWNLOAD=true \
OPENROUTER_API_KEY="<your-key>" \
OPENROUTER_VIDEO_MODEL="<supported-video-model>" \
swift test --filter OpenRouterIntegrationTests/testIntegrationVideoWorkflow
```

Do not put real secrets in committed scripts or shared shell history. For general
test setup see [building and testing](../development/building-and-testing.md).
For media within chat messages, see [multimodal content](multimodal.md).

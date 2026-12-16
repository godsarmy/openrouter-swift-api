# OpenRouter Swift

Swift Package SDK for the OpenRouter API, inspired by
[`revrost/go-openrouter`](https://github.com/revrost/go-openrouter).

Requires **Swift 6.0+**. Supports Linux development and declares iOS 15/macOS 12
minimums. See [installation](docs/getting-started/installation.md) to add the
`OpenRouter` product to your application.

## Quick start

```swift
import OpenRouter

let client = OpenRouterClient(apiKey: "<OPENROUTER_API_KEY>")
let response = try await client.chat.send(.init(
  model: "openai/gpt-4o-mini",
  messages: [.user("Hello")]
))
```

Run requests in an async context. Load real credentials securely; never commit
API keys. Live requests may incur provider charges.

## Documentation

The [documentation index](docs/index.md) is an **Open Knowledge Format (OKF) v0.2**
bundle: linked Markdown concepts with YAML metadata, readable on GitHub without
special tooling.

- [Getting started](docs/getting-started/index.md): installation, first request, and WSL setup.
- [SDK guides](docs/guides/index.md): chat, streaming, tools, structured output, multimodal, Responses, Messages, and media APIs.
- [Example CLI](docs/reference/example-cli.md): run API examples from the terminal.
- [Endpoint coverage](docs/reference/endpoint-coverage.md): implemented APIs and remaining endpoint work.
- [Current limitations](docs/reference/limitations.md): beta behavior and compatibility constraints.
- [Development](docs/development/index.md): building, testing, formatting, and documentation maintenance.
- [Changelog](CHANGELOG.md): package release history.
- [Versioning policy](docs/development/versioning.md): compatibility and release conventions.

## Development

```bash
swift build
swift test
```

Normal tests do not require an API key. Live integration tests are opt-in and
can incur charges; see [building and testing](docs/development/building-and-testing.md).

Client methods, resource facades, and the former legacy model bundle are grouped
by domain; see [client and model source layout](docs/development/client-layout.md)
when adding APIs.

## Roadmap

Typed chat argument/result helpers are available; see
[tool calling](docs/guides/tool-calling.md) and
[streaming tool-call assembly](docs/guides/streaming.md#streaming-tool-calls).
Raw chat/tool APIs remain canonical,
and applications retain control of execution.

Endpoint coverage and deferred namespaces are tracked in
[Endpoint coverage](docs/reference/endpoint-coverage.md). The prioritized
[Swift / Zig API parity TODOs](PLAN.md) track the shared API goal and source-review
baseline. BYOK, [guardrails](docs/guides/guardrails.md),
[observability destinations](docs/guides/observability.md),
[preset configuration/version reads](docs/guides/presets.md), and
[external-user registrations](docs/guides/external-users.md) are implemented.
[Organization settings](docs/guides/resources.md#organization-settings) are also supported.
The [server-tool catalog](docs/guides/server-tools.md) is implemented.
[Analytics meta/query](docs/guides/analytics.md) is implemented.
[Benchmark results](docs/guides/benchmarks.md) are available through the unified catalog.
[Task classification market share](docs/guides/resources.md#task-classification-market-share) is available.
[Public app rankings](docs/guides/resources.md#app-rankings) are available.
[Session costs](docs/guides/resources.md#session-costs) are available.
[Generation feedback](docs/guides/resources.md#generation-feedback) is available.
[Private endpoints](docs/guides/resources.md#private-endpoints) are supported.
[SCIM workspace mappings and sync jobs](docs/guides/resources.md#scim) are supported.
[Container file listing, downloads, and promotion](docs/guides/resources.md#container-files) are supported.
[Vault secret management](docs/guides/resources.md#vault) is supported.
[OAuth signing keys and workload identity token exchange](docs/guides/resources.md#oauth-workload-identity) are supported.
[System One and alpha Decisions](docs/guides/resources.md#decisions) are supported.
[Alpha Extractions](docs/guides/resources.md#alpha-extractions) is supported.
[Vault intern connections](docs/guides/resources.md#vault) are supported.
[Private provider management](docs/guides/resources.md#private-providers) is supported.
[Audio and rerank model discovery](docs/guides/media.md#audio-and-rerank-model-discovery) is supported.
[Batch results and cancellation](docs/guides/batches.md#paginated-results) are supported.
[Preset archive and restoration](docs/guides/presets.md#archive-and-restore) are supported.
[Asynchronous image and speech jobs](docs/guides/media.md#asynchronous-image-and-speech-jobs) are supported.
[SCIM organization-role mappings](docs/guides/resources.md#scim) are supported.
[Account guardrail policies](docs/guides/guardrails.md#account-policies) are supported.
[Budget guardrail policies](docs/guides/guardrails.md#workspace-budget-policies) are supported.
[Moderation guardrail policies](docs/guides/guardrails.md#workspace-moderation-policies) are supported.
[Model availability guardrail policies](docs/guides/guardrails.md#workspace-model-availability-policies) are supported.
**Next in endpoint parity is capacity guardrail policies.**
The [December 9 audit](docs/reference/sdk-parity.md#december-9-coverage-audit) records 143 of 198 current operations in Swift.
The [retained Zig route review](docs/reference/sdk-parity.md#december-8-review-of-retained-routes) records the intern and benchmark compatibility decisions.
Broader pagination helpers are secondary to closing
API gaps. See the [shared snapshot baseline](docs/reference/sdk-parity.md).

Remaining follow-ups:

- Track additional beta Responses event fields as OpenRouter confirms them;
  provider-specific fields may still require raw payload access.
- Workspace and organization member async pagination helpers are available; see
  [member pagination](docs/guides/resources.md#member-pagination). Helpers for other
  offset-based resources and cursor-based files/batches remain deferred.
- Organization member listing is supported with management keys.
- Workspace budget list/get/upsert/delete is supported with management keys.
- Workspace member listing is supported with management keys and optional async pagination.
- Other organization APIs and
  other unimplemented namespaces remain deferred; see the tracker for details.

---
type: Guide
title: Benchmark results
description: Query the unified benchmark catalog and attribute scores to their sources.
tags: [benchmarks, discovery]
sources:
  - resource: https://openrouter.ai/docs/api/api-reference/benchmarks/get-benchmarks.md
    title: OpenRouter benchmark operation and OpenAPI schema
---

# Benchmark results

Use any valid OpenRouter API key to list model benchmarks. Omit filters for
results from all sources, or select the source and workload you need.

```swift
let results = try await client.benchmarks.list(
  filters: .init(
    source: "openrouter", taskType: "search", benchmarkType: "search_widesearch",
    includeRunConfig: true, maxResults: 10))

for case .search(let result) in results.data {
  print(result.modelPermaslug, result.primaryMetric, result.primaryScore)
}
```

The same call is available as `client.getBenchmarks(filters:)`. Filter values and
combinations are validated by OpenRouter. Design Arena supports `arena` and
`category`; OpenRouter search benchmarks support `searchEngine`, `searchSurface`,
and the optional published run configuration.

A mixed response can contain typed Artificial Analysis, Design Arena,
OpenRouter evaluation, and OpenRouter search entries. The SDK preserves entries
from unfamiliar sources as JSON. Search scores have an accompanying metric,
such as accuracy or item-weighted F1.

Use `results.meta.citation` when OpenRouter provides a single-source citation.
For mixed results, attribute each published score to its own source, including
Artificial Analysis and Design Arena where applicable.

See the [endpoint coverage](../reference/endpoint-coverage.md) for the SDK route
and the [official schema](https://openrouter.ai/docs/api/api-reference/benchmarks/get-benchmarks.md) for filter values and limits.

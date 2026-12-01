public struct BenchmarksResponse: Codable, Sendable, Equatable {
  public let data: [BenchmarkResult]
  public let meta: BenchmarksMetadata
}

/// A benchmark result with the payload for its originating source.
public enum BenchmarkResult: Codable, Sendable, Equatable {
  case artificialAnalysis(ArtificialAnalysisBenchmark)
  case designArena(DesignArenaBenchmark)
  case openRouter(OpenRouterBenchmark)
  case search(OpenRouterSearchBenchmark)
  case unknown([String: JSONValue])

  private enum CodingKeys: String, CodingKey {
    case source
    case benchmarkType = "benchmark_type"
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    switch try container.decode(String.self, forKey: .source) {
    case "artificial-analysis":
      self = try .artificialAnalysis(ArtificialAnalysisBenchmark(from: decoder))
    case "design-arena":
      self = try .designArena(DesignArenaBenchmark(from: decoder))
    case "openrouter":
      let type = try container.decode(String.self, forKey: .benchmarkType)
      if type.hasPrefix("search_") {
        self = try .search(OpenRouterSearchBenchmark(from: decoder))
      } else {
        self = try .openRouter(OpenRouterBenchmark(from: decoder))
      }
    default:
      self = try .unknown(decoder.singleValueContainer().decode([String: JSONValue].self))
    }
  }

  public func encode(to encoder: Encoder) throws {
    switch self {
    case .artificialAnalysis(let item): try item.encode(to: encoder)
    case .designArena(let item): try item.encode(to: encoder)
    case .openRouter(let item): try item.encode(to: encoder)
    case .search(let item): try item.encode(to: encoder)
    case .unknown(let item):
      var container = encoder.singleValueContainer()
      try container.encode(item)
    }
  }
}

public struct ArtificialAnalysisBenchmark: Codable, Sendable, Equatable {
  public let agenticIndex: Double?
  public let codingIndex: Double?
  public let cyberIndex: Double?
  public let decisionIndex: Double?
  public let displayName: String
  public let economicsIndex: Double?
  public let engineeringIndex: Double?
  public let financeAndAccountingIndex: Double?
  public let healthcareAndMedicalIndex: Double?
  public let intelligenceIndex: Double?
  public let legalIndex: Double?
  public let modelPermaslug: String
  public let multilingualIndex: Double?
  public let opennessIndex: Double?
  public let pricing: BenchmarkPricing?
  public let source: String
  public let strategyAndOpsIndex: Double?

  enum CodingKeys: String, CodingKey {
    case agenticIndex = "agentic_index"
    case codingIndex = "coding_index"
    case cyberIndex = "cyber_index"
    case decisionIndex = "decision_index"
    case displayName = "display_name"
    case economicsIndex = "economics_index"
    case engineeringIndex = "engineering_index"
    case financeAndAccountingIndex = "finance_and_accounting_index"
    case healthcareAndMedicalIndex = "healthcare_and_medical_index"
    case intelligenceIndex = "intelligence_index"
    case legalIndex = "legal_index"
    case modelPermaslug = "model_permaslug"
    case multilingualIndex = "multilingual_index"
    case opennessIndex = "openness_index"
    case pricing
    case source
    case strategyAndOpsIndex = "strategy_and_ops_index"
  }
}

public struct DesignArenaBenchmark: Codable, Sendable, Equatable {
  public let arena: String
  public let avgGenerationTimeMS: Double?
  public let category: String
  public let displayName: String
  public let elo: Double
  public let modelPermaslug: String
  public let pricing: BenchmarkPricing?
  public let source: String
  public let tournamentStats: BenchmarkTournamentStats
  public let winRate: Double

  enum CodingKeys: String, CodingKey {
    case arena
    case avgGenerationTimeMS = "avg_generation_time_ms"
    case category
    case displayName = "display_name"
    case elo
    case modelPermaslug = "model_permaslug"
    case pricing
    case source
    case tournamentStats = "tournament_stats"
    case winRate = "win_rate"
  }
}

public struct OpenRouterBenchmark: Codable, Sendable, Equatable {
  public let accuracy: Double
  public let accuracyStddev: Double?
  public let avgCostPerTask: Double?
  public let benchmarkType: String
  public let displayName: String
  public let lastRunTimestamp: String
  public let modelPermaslug: String
  public let source: String
  public let totalTasks: Int

  enum CodingKeys: String, CodingKey {
    case accuracy
    case accuracyStddev = "accuracy_stddev"
    case avgCostPerTask = "avg_cost_per_task"
    case benchmarkType = "benchmark_type"
    case displayName = "display_name"
    case lastRunTimestamp = "last_run_timestamp"
    case modelPermaslug = "model_permaslug"
    case source
    case totalTasks = "total_tasks"
  }
}

public struct OpenRouterSearchBenchmark: Codable, Sendable, Equatable {
  public let avgCostPerTask: Double?
  public let avgLatencyPerTaskMS: Double?
  public let benchmarkType: String
  public let displayName: String
  public let lastRunTimestamp: String
  public let modelPermaslug: String
  public let primaryMetric: String
  public let primaryScore: Double
  public let runConfig: BenchmarkSearchRunConfig?
  public let searchEngine: String
  public let searchSurface: String
  public let source: String
  public let totalTasks: Int

  enum CodingKeys: String, CodingKey {
    case avgCostPerTask = "avg_cost_per_task"
    case avgLatencyPerTaskMS = "avg_latency_per_task_ms"
    case benchmarkType = "benchmark_type"
    case displayName = "display_name"
    case lastRunTimestamp = "last_run_timestamp"
    case modelPermaslug = "model_permaslug"
    case primaryMetric = "primary_metric"
    case primaryScore = "primary_score"
    case runConfig = "run_config"
    case searchEngine = "search_engine"
    case searchSurface = "search_surface"
    case source
    case totalTasks = "total_tasks"
  }
}

public struct BenchmarksMetadata: Codable, Sendable, Equatable {
  public let asOf: String
  public let citation: String?
  public let modelCount: Int
  public let source: String?
  public let sourceURL: String?
  public let taskType: String?
  public let version: String

  enum CodingKeys: String, CodingKey {
    case asOf = "as_of"
    case citation
    case modelCount = "model_count"
    case source
    case sourceURL = "source_url"
    case taskType = "task_type"
    case version
  }
}

public struct BenchmarkPricing: Codable, Sendable, Equatable {
  public let completion: String
  public let prompt: String
}

public struct BenchmarkSearchRunConfig: Codable, Sendable, Equatable {
  public let maxAgentTurns: Int?
  public let reasoningEffort: String?
  public let temperature: Double?

  enum CodingKeys: String, CodingKey {
    case maxAgentTurns = "max_agent_turns"
    case reasoningEffort = "reasoning_effort"
    case temperature
  }
}

public struct BenchmarkTournamentStats: Codable, Sendable, Equatable {
  public let firstPlace: Int?
  public let fourthPlace: Int?
  public let secondPlace: Int?
  public let thirdPlace: Int?
  public let total: Int?

  enum CodingKeys: String, CodingKey {
    case firstPlace = "first_place"
    case fourthPlace = "fourth_place"
    case secondPlace = "second_place"
    case thirdPlace = "third_place"
    case total
  }
}

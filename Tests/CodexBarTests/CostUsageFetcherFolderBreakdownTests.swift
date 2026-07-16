import Foundation
import Testing
@testable import CodexBarCore

struct CostUsageFetcherFolderBreakdownTests {
    @Test
    func `fetcher summarizes codex token cost by folder`() async throws {
        let env = try CostUsageTestEnvironment()
        defer { env.cleanup() }

        let day = try env.makeLocalNoon(year: 2026, month: 4, day: 8)
        let model = "openai/gpt-5.4"

        _ = try env.writeCodexSessionFile(
            day: day,
            filename: "project-a.jsonl",
            contents: env.jsonl([
                [
                    "type": "session_meta",
                    "timestamp": env.isoString(for: day),
                    "payload": [
                        "session_id": "project-a-session",
                        "cwd": "/Users/test/Project A",
                    ],
                ],
                [
                    "type": "turn_context",
                    "timestamp": env.isoString(for: day),
                    "payload": ["model": model],
                ],
                [
                    "type": "event_msg",
                    "timestamp": env.isoString(for: day.addingTimeInterval(1)),
                    "payload": [
                        "type": "token_count",
                        "info": [
                            "total_token_usage": [
                                "input_tokens": 10,
                                "cached_input_tokens": 0,
                                "output_tokens": 0,
                            ],
                        ],
                    ],
                ],
            ]))
        _ = try env.writeCodexSessionFile(
            day: day,
            filename: "project-b.jsonl",
            contents: env.jsonl([
                [
                    "type": "session_meta",
                    "timestamp": env.isoString(for: day),
                    "payload": [
                        "session_id": "project-b-session",
                        "cwd": "/Users/test/Project B",
                    ],
                ],
                [
                    "type": "turn_context",
                    "timestamp": env.isoString(for: day),
                    "payload": ["model": model],
                ],
                [
                    "type": "event_msg",
                    "timestamp": env.isoString(for: day.addingTimeInterval(1)),
                    "payload": [
                        "type": "token_count",
                        "info": [
                            "total_token_usage": [
                                "input_tokens": 20,
                                "cached_input_tokens": 0,
                                "output_tokens": 0,
                            ],
                        ],
                    ],
                ],
            ]))

        let options = CostUsageScanner.Options(cacheRoot: env.cacheRoot)
        let snapshot = try await CostUsageFetcher.loadTokenSnapshot(
            provider: .codex,
            now: day,
            codexHomePath: env.codexHomeRoot.path,
            scannerOptions: options)

        #expect(snapshot.last30DaysTokens == 30)
        #expect(snapshot.folderBreakdowns.map(\.folderPath) == ["/Users/test/Project B", "/Users/test/Project A"])
        #expect(snapshot.folderBreakdowns.map(\.totalTokens) == [20, 10])
        #expect(abs((snapshot.folderBreakdowns.first?.costUSD ?? 0) - (20.0 * 2.5e-6)) < 0.000_000_001)
    }
}

import Foundation

@Observable
@MainActor
class SpeedTestViewModel {
    var latestResult: SpeedTest?
    var allTests: [SpeedTest] = []
    var isRunning = false
    var progress: Double = 0
    var error: String?

    private let speedTestService: SpeedTestService

    init(speedTestService: SpeedTestService) {
        self.speedTestService = speedTestService
    }

    func loadLatest(networkId: Int) async {
        do {
            latestResult = try await speedTestService.getLatestSpeedTest(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func loadHistory(networkId: Int) async {
        do {
            let tests: [SpeedTest] = try await speedTestService.getAllSpeedTests(networkId: networkId)
            allTests = tests
            if latestResult == nil {
                latestResult = tests.first
            }
        } catch {
            debugLog("Failed to load speed test history: \(error)")
        }
    }

    func runTest(networkId: Int) async {
        isRunning = true
        progress = 0
        error = nil

        // Start a progress animation task
        let progressTask = Task {
            for i in 1...30 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { break }
                progress = Double(i) / 30.0
            }
        }

        do {
            latestResult = try await speedTestService.runSpeedTestAndWait(networkId: networkId)
            await loadHistory(networkId: networkId)
        } catch {
            self.error = error.localizedDescription
        }

        progressTask.cancel()
        progress = 1.0
        isRunning = false
    }
}

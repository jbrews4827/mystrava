import Foundation
import Observation

@Observable
final class ActivityStore {
    var activities: [StravaActivity] = []
    var isConnected = false
    var isLoading = false
    var isConnecting = false
    var errorMessage: String?

    private let client = StravaClient.shared

    func bootstrap() async {
        isConnected = client.isConnected
        if isConnected {
            await loadRecentActivities()
        }
    }

    func connect() async {
        isConnecting = true
        errorMessage = nil
        defer { isConnecting = false }

        do {
            try await client.connect()
            isConnected = true
            await loadRecentActivities()
        } catch {
            errorMessage = error.localizedDescription
            isConnected = client.isConnected
        }
    }

    func disconnect() {
        do {
            try client.disconnect()
            activities = []
            isConnected = false
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadRecentActivities() async {
        guard client.isConnected else {
            isConnected = false
            errorMessage = StravaAPIError.notConnected.localizedDescription
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            activities = try await client.recentActivities()
            isConnected = true
        } catch {
            errorMessage = error.localizedDescription
            if case StravaAPIError.http(let status, _) = error, status == 401 {
                try? client.disconnect()
                isConnected = false
                activities = []
            }
        }
    }
}

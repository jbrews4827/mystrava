import Foundation

struct StravaTokens: Codable {
    var accessToken: String
    var refreshToken: String
    var expiresAt: Int
    var athleteId: Int

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresAt = "expires_at"
        case athleteId = "athlete_id"
    }

    var isFresh: Bool {
        expiresAt > Int(Date().timeIntervalSince1970) + 300
    }
}

struct StravaTokenResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: Int
    let athlete: StravaAthlete?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresAt = "expires_at"
        case athlete
    }
}

struct StravaAthlete: Decodable {
    let id: Int
}

struct StravaMap: Decodable, Hashable {
    let id: String?
    let polyline: String?
    let summaryPolyline: String?

    enum CodingKeys: String, CodingKey {
        case id, polyline
        case summaryPolyline = "summary_polyline"
    }

    var routePolyline: String? {
        let detailed = polyline?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !detailed.isEmpty { return detailed }
        let summary = summaryPolyline?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return summary.isEmpty ? nil : summary
    }
}

struct StravaActivity: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let description: String?
    let distance: Double
    let movingTime: Int
    let elapsedTime: Int
    let totalElevationGain: Double
    let type: String
    let sportType: String?
    let startDate: String
    let startDateLocal: String?
    let averageHeartrate: Double?
    let maxHeartrate: Double?
    let averageSpeed: Double?
    let averageWatts: Double?
    let map: StravaMap?

    enum CodingKeys: String, CodingKey {
        case id, name, description, distance, type, map
        case movingTime = "moving_time"
        case elapsedTime = "elapsed_time"
        case totalElevationGain = "total_elevation_gain"
        case sportType = "sport_type"
        case startDate = "start_date"
        case startDateLocal = "start_date_local"
        case averageHeartrate = "average_heartrate"
        case maxHeartrate = "max_heartrate"
        case averageSpeed = "average_speed"
        case averageWatts = "average_watts"
    }

    var resolvedSportType: String {
        sportType ?? type
    }

    var trimmedDescription: String? {
        let text = description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return text.isEmpty ? nil : text
    }

    var routePolyline: String? {
        map?.routePolyline
    }
}

enum StravaAPIError: LocalizedError {
    case missingCredentials
    case notConnected
    case cancelled
    case invalidCallback
    case http(Int, String)
    case decoding
    case message(String)

    var errorDescription: String? {
        switch self {
        case .missingCredentials:
            return "STRAVA_CLIENT_ID와 STRAVA_CLIENT_SECRET이 필요합니다."
        case .notConnected:
            return "스트라바 연결이 필요합니다."
        case .cancelled:
            return "스트라바 연결이 취소되었습니다."
        case .invalidCallback:
            return "스트라바 인증 코드를 받지 못했습니다."
        case .http(let status, let detail):
            if status == 401 { return "스트라바 인증이 만료되었습니다. 다시 연결해 주세요." }
            if status == 403 { return "스트라바 권한이 부족합니다. 활동 읽기 권한으로 다시 연결해 주세요." }
            return "스트라바 요청 실패 (\(status))\(detail.isEmpty ? "" : ": \(detail)")"
        case .decoding:
            return "스트라바 응답을 읽지 못했습니다."
        case .message(let text):
            return text
        }
    }
}

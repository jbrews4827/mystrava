import Foundation

@MainActor
final class StravaClient {
    static let shared = StravaClient()

    private let tokenAccount = "strava.tokens"
    private let decoder = JSONDecoder()
    private let authSession = StravaAuthSession()

    var isConnected: Bool {
        (try? loadTokens()) != nil
    }

    func connect() async throws {
        let code = try await authSession.authorize()
        let tokens = try await exchangeCode(code)
        try saveTokens(tokens)
    }

    func disconnect() throws {
        try KeychainStore.delete(account: tokenAccount)
    }

    func recentActivities(limit: Int = StravaConfig.recentActivityCount) async throws -> [StravaActivity] {
        let tokens = try await validTokens()
        var components = URLComponents(string: "https://www.strava.com/api/v3/athlete/activities")
        components?.queryItems = [
            URLQueryItem(name: "per_page", value: String(limit)),
            URLQueryItem(name: "page", value: "1"),
        ]
        guard let url = components?.url else {
            throw StravaAPIError.message("스트라바 활동 주소를 만들지 못했습니다.")
        }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        try throwIfNeeded(response: response, data: data)

        do {
            return try decoder.decode([StravaActivity].self, from: data)
        } catch {
            throw StravaAPIError.decoding
        }
    }

    func activity(id: Int) async throws -> StravaActivity {
        let tokens = try await validTokens()
        guard let url = URL(string: "https://www.strava.com/api/v3/activities/\(id)") else {
            throw StravaAPIError.message("스트라바 활동 주소를 만들지 못했습니다.")
        }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(tokens.accessToken)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        try throwIfNeeded(response: response, data: data)

        do {
            return try decoder.decode(StravaActivity.self, from: data)
        } catch {
            throw StravaAPIError.decoding
        }
    }

    private func validTokens() async throws -> StravaTokens {
        guard var tokens = try loadTokens() else { throw StravaAPIError.notConnected }
        if tokens.isFresh { return tokens }
        tokens = try await refresh(tokens)
        try saveTokens(tokens)
        return tokens
    }

    private func exchangeCode(_ code: String) async throws -> StravaTokens {
        let response = try await postToken([
            "client_id": StravaConfig.clientId,
            "client_secret": StravaConfig.clientSecret,
            "code": code,
            "grant_type": "authorization_code",
        ])
        guard let athleteId = response.athlete?.id else {
            throw StravaAPIError.message("스트라바 선수 번호를 받지 못했습니다.")
        }
        return StravaTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresAt: response.expiresAt,
            athleteId: athleteId
        )
    }

    private func refresh(_ current: StravaTokens) async throws -> StravaTokens {
        let response = try await postToken([
            "client_id": StravaConfig.clientId,
            "client_secret": StravaConfig.clientSecret,
            "grant_type": "refresh_token",
            "refresh_token": current.refreshToken,
        ])
        return StravaTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresAt: response.expiresAt,
            athleteId: current.athleteId
        )
    }

    private func postToken(_ fields: [String: String]) async throws -> StravaTokenResponse {
        guard StravaConfig.hasCredentials else { throw StravaAPIError.missingCredentials }
        guard let url = URL(string: "https://www.strava.com/oauth/token") else {
            throw StravaAPIError.message("스트라바 토큰 주소를 만들지 못했습니다.")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = fields
            .map { key, value in
                let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
                let encodedValue = value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? value
                return "\(encodedKey)=\(encodedValue)"
            }
            .joined(separator: "&")
            .data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: request)
        try throwIfNeeded(response: response, data: data)

        do {
            return try decoder.decode(StravaTokenResponse.self, from: data)
        } catch {
            throw StravaAPIError.decoding
        }
    }

    private func throwIfNeeded(response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200..<300).contains(http.statusCode) else {
            let detail = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])
                .flatMap { ($0["message"] as? String) ?? ($0["error"] as? String) } ?? ""
            throw StravaAPIError.http(http.statusCode, detail)
        }
    }

    private func loadTokens() throws -> StravaTokens? {
        guard let data = try KeychainStore.load(account: tokenAccount) else { return nil }
        return try decoder.decode(StravaTokens.self, from: data)
    }

    private func saveTokens(_ tokens: StravaTokens) throws {
        let data = try JSONEncoder().encode(tokens)
        try KeychainStore.save(data, account: tokenAccount)
    }
}

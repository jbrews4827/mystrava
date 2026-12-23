import Foundation

enum StravaConfig {
    nonisolated static let callbackScheme = "mystrava"
    nonisolated static let redirectURI = "mystrava://localhost/oauth"
    nonisolated static let scope = "activity:read_all"
    nonisolated static let recentActivityCount = 10

    static var clientId: String { StravaSecrets.clientId }
    static var clientSecret: String { StravaSecrets.clientSecret }

    static var hasCredentials: Bool {
        !clientId.isEmpty && !clientSecret.isEmpty
    }

    static var authorizationURL: URL? {
        var components = URLComponents(string: "https://www.strava.com/oauth/mobile/authorize")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "approval_prompt", value: "auto"),
            URLQueryItem(name: "scope", value: scope),
        ]
        return components?.url
    }
}

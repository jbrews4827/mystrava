import AuthenticationServices
import Foundation
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor
final class StravaAuthSession: NSObject, ASWebAuthenticationPresentationContextProviding {
    private var session: ASWebAuthenticationSession?

    func authorize() async throws -> String {
        guard StravaConfig.hasCredentials else { throw StravaAPIError.missingCredentials }
        guard let url = StravaConfig.authorizationURL else {
            throw StravaAPIError.message("스트라바 로그인 주소를 만들지 못했습니다.")
        }

        return try await withCheckedThrowingContinuation { continuation in
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: StravaConfig.callbackScheme
            ) { callbackURL, error in
                if let error {
                    let nsError = error as NSError
                    if nsError.domain == ASWebAuthenticationSessionErrorDomain,
                       nsError.code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                        continuation.resume(throwing: StravaAPIError.cancelled)
                    } else {
                        continuation.resume(throwing: StravaAPIError.message(error.localizedDescription))
                    }
                    return
                }

                guard
                    let callbackURL,
                    let components = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)
                else {
                    continuation.resume(throwing: StravaAPIError.invalidCallback)
                    return
                }

                if components.queryItems?.contains(where: { $0.name == "error" }) == true {
                    continuation.resume(throwing: StravaAPIError.cancelled)
                    return
                }

                guard let code = components.queryItems?.first(where: { $0.name == "code" })?.value,
                      !code.isEmpty
                else {
                    continuation.resume(throwing: StravaAPIError.invalidCallback)
                    return
                }

                continuation.resume(returning: code)
            }

            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            self.session = session

            if !session.start() {
                continuation.resume(throwing: StravaAPIError.message("스트라바 로그인 창을 열지 못했습니다."))
            }
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        #if os(iOS) || os(visionOS)
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let window = scenes.flatMap(\.windows).first(where: \.isKeyWindow) ?? scenes.flatMap(\.windows).first {
            return window
        }
        if let scene = scenes.first {
            return UIWindow(windowScene: scene)
        }
        preconditionFailure("스트라바 로그인 창을 띄울 화면이 없습니다.")
        #elseif os(macOS)
        if let window = NSApplication.shared.keyWindow ?? NSApplication.shared.windows.first {
            return window
        }
        preconditionFailure("스트라바 로그인 창을 띄울 화면이 없습니다.")
        #else
        return ASPresentationAnchor()
        #endif
    }
}

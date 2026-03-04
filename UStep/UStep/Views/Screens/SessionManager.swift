import Foundation
import Combine

@MainActor
final class SessionManager: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var token: String? = nil

    func setLoggedIn(token: String) {
        self.token = token
        self.isLoggedIn = true
    }

    func logout() {
        self.token = nil
        self.isLoggedIn = false
    }
}

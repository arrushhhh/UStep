import SwiftUI

@main
struct UStepApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            // ВРЕМЕННО: сразу показываем MainTabView
            MainTabView()
                .environmentObject(authViewModel)
                .onAppear {
                    // Авто-логин для тестирования
                    authViewModel.isAuthenticated = true
                }
        }
    }
}

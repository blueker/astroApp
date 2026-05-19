import SwiftUI

@main
struct AstroAppApp: App {

    @StateObject private var apiService = APIService()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(apiService)
                .preferredColorScheme(.dark)
        }
    }
}

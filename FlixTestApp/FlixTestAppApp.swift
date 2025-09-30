import SwiftUI
import FlixMediaSDK

@main
struct FlixTestAppApp: App {
    @State private var isInitialized = false
    
    var body: some Scene {
        WindowGroup {
            if isInitialized {
                ContentView()
            } else {
                ProgressView()
                    .task {
                        do {
                            // Insert your username and password here
                            try await FlixMedia.shared.initialize(username: "", password: "")
                            isInitialized = true
                        } catch {
                            print("Initialization failed: \(error)")
                        }
                    }
            }
        }
    }
}

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "iphone")
                .font(.system(size: 56))
            Text("Hello from GitHub Actions")
                .font(.title2)
                .multilineTextAlignment(.center)
            Text("Unsigned IPA for TrollStore")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

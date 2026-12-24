import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            OverviewView()
                .tabItem {
                    Label("概览", systemImage: "cpu")
                }

            NavigationStack {
                FileBrowserView(path: "/")
            }
            .tabItem {
                Label("文件", systemImage: "folder")
            }

            NavigationStack {
                AppListView()
            }
            .tabItem {
                Label("应用", systemImage: "square.grid.2x2")
            }
        }
    }
}

struct InfoValue: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.footnote)
                .textSelection(.enabled)
        }
        .padding(.vertical, 2)
    }
}

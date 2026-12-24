import SwiftUI

struct AppListView: View {
    @State private var apps: [InstalledApp] = []
    @State private var containers: [String: String] = [:]
    @State private var isLoading = true

    var body: some View {
        List {
            if isLoading {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("扫描应用中…")
                        .foregroundColor(.secondary)
                }
            } else if apps.isEmpty {
                Text("没有读取到应用。请确认是通过 TrollStore 安装，并且 entitlements 已生效。")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            } else {
                Section("\(apps.count) 个应用") {
                    ForEach(apps) { app in
                        NavigationLink(destination: AppDetailView(app: app, containerPath: containers[app.bundleID])) {
                            HStack(spacing: 10) {
                                Image(systemName: "app.fill")
                                    .foregroundColor(.accentColor)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(app.name)
                                        .lineLimit(1)
                                    Text(app.bundleID)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("已安装应用")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("刷新") {
                    load()
                }
            }
        }
        .task {
            load()
        }
    }

    private func load() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let result = AppScanner.scan()
            DispatchQueue.main.async {
                apps = result.apps
                containers = result.containers
                isLoading = false
            }
        }
    }
}

struct AppDetailView: View {
    let app: InstalledApp
    let containerPath: String?

    var body: some View {
        List {
            Section("应用") {
                InfoValue(label: "名称", value: app.name)
                InfoValue(label: "Bundle ID", value: app.bundleID)
                InfoValue(label: "版本", value: app.version.isEmpty ? "未知" : app.version)
            }

            Section("路径") {
                InfoValue(label: "App 包", value: app.path)
                InfoValue(label: "数据容器", value: containerPath ?? "未找到")
            }

            Section("浏览") {
                if let containerPath {
                    NavigationLink("打开数据容器", destination: FileBrowserView(path: containerPath))
                } else {
                    Text("未找到这个 App 的数据容器")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                NavigationLink("打开 App 包", destination: FileBrowserView(path: app.path))
            }
        }
        .navigationTitle(app.name)
    }
}

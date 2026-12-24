import SwiftUI
import UIKit

struct FileEntry: Identifiable {
    let name: String
    let path: String
    let isDirectory: Bool
    let size: Int64

    var id: String { path }
}

struct FileBrowserView: View {
    let path: String

    @State private var items: [FileEntry] = []
    @State private var errorMessage: String?
    @State private var isLoading = true

    var body: some View {
        List {
            Section {
                if isLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("读取中…")
                            .foregroundColor(.secondary)
                    }
                } else if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundColor(.red)
                } else if items.isEmpty {
                    Text("空目录")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(items) { item in
                        if item.isDirectory {
                            NavigationLink(destination: FileBrowserView(path: item.path)) {
                                FileRow(item: item)
                            }
                        } else {
                            NavigationLink(destination: FilePreviewView(path: item.path)) {
                                FileRow(item: item)
                            }
                        }
                    }
                }
            } header: {
                Text(path)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .textCase(nil)
                    .lineLimit(3)
            }
        }
        .navigationTitle(title)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    UIPasteboard.general.string = path
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .accessibilityLabel("复制路径")
            }
        }
        .task {
            load()
        }
        .refreshable {
            load()
        }
    }

    private var title: String {
        if path == "/" {
            return "根目录"
        }
        let name = (path as NSString).lastPathComponent
        return name.isEmpty ? path : name
    }

    private func load() {
        isLoading = true
        let manager = FileManager.default
        do {
            let names = try manager.contentsOfDirectory(atPath: path)
            var result: [FileEntry] = []
            result.reserveCapacity(names.count)
            for name in names {
                let fullPath = (path as NSString).appendingPathComponent(name)
                var isDirectory: ObjCBool = false
                guard manager.fileExists(atPath: fullPath, isDirectory: &isDirectory) else { continue }
                let attributes = try? manager.attributesOfItem(atPath: fullPath)
                let size = (attributes?[.size] as? NSNumber)?.int64Value ?? 0
                result.append(
                    FileEntry(
                        name: name,
                        path: fullPath,
                        isDirectory: isDirectory.boolValue,
                        size: size
                    )
                )
            }
            result.sort { lhs, rhs in
                if lhs.isDirectory != rhs.isDirectory {
                    return lhs.isDirectory
                }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
            items = result
            errorMessage = nil
        } catch {
            items = []
            errorMessage = "无法读取目录：\(error.localizedDescription)"
        }
        isLoading = false
    }
}

struct FileRow: View {
    let item: FileEntry

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: item.isDirectory ? "folder.fill" : "doc.text")
                .foregroundColor(item.isDirectory ? .accentColor : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .lineLimit(2)
                    .truncationMode(.middle)
                if !item.isDirectory {
                    Text(ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct FilePreviewView: View {
    let path: String

    @State private var content: String?
    @State private var sizeText = ""
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section("路径") {
                Text(path)
                    .font(.footnote)
                    .textSelection(.enabled)
            }
            Section("大小") {
                Text(sizeText)
            }
            Section("内容") {
                if let errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                } else if let content {
                    ScrollView {
                        Text(content)
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("读取中…")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle((path as NSString).lastPathComponent)
        .task {
            load()
        }
    }

    private func load() {
        let manager = FileManager.default
        let attributes = try? manager.attributesOfItem(atPath: path)
        let size = (attributes?[.size] as? NSNumber)?.int64Value ?? 0
        sizeText = ByteCountFormatter.string(fromByteCount: size, countStyle: .file)

        guard size <= 1_048_576 else {
            content = "文件超过 1MB，不在这里预览。"
            return
        }

        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            errorMessage = "无法读取文件"
            return
        }

        if let text = String(data: data, encoding: .utf8) {
            content = text
            return
        }

        if path.hasSuffix(".plist"),
           let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) {
            content = String(describing: plist)
            return
        }

        let prefix = data.prefix(256)
        let hex = prefix.map { String(format: "%02X", $0) }.joined(separator: " ")
        content = "二进制文件，显示前 \(prefix.count) 字节：\n\(hex)"
    }
}

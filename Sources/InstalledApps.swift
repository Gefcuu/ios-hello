import Foundation

struct InstalledApp: Identifiable, Hashable {
    let name: String
    let bundleID: String
    let version: String
    let path: String

    var id: String { path }
}

struct AppScanResult {
    let apps: [InstalledApp]
    let containers: [String: String]
}

enum AppScanner {
    static func scan() -> AppScanResult {
        AppScanResult(apps: installedApps(), containers: dataContainers())
    }

    static func installedApps() -> [InstalledApp] {
        let manager = FileManager.default
        var bundlePaths = Set<String>()
        let roots = [
            "/Applications",
            "/var/containers/Bundle/Application",
            "/var/mobile/Containers/Bundle/Application"
        ]

        for root in roots {
            guard let entries = try? manager.contentsOfDirectory(atPath: root) else { continue }
            for entry in entries {
                let full = (root as NSString).appendingPathComponent(entry)
                var isDirectory: ObjCBool = false
                guard manager.fileExists(atPath: full, isDirectory: &isDirectory), isDirectory.boolValue else {
                    continue
                }

                if entry.hasSuffix(".app") {
                    bundlePaths.insert(full)
                    continue
                }

                guard root != "/Applications" else { continue }
                guard let children = try? manager.contentsOfDirectory(atPath: full) else { continue }
                for child in children where child.hasSuffix(".app") {
                    let path = (full as NSString).appendingPathComponent(child)
                    var childIsDirectory: ObjCBool = false
                    if manager.fileExists(atPath: path, isDirectory: &childIsDirectory), childIsDirectory.boolValue {
                        bundlePaths.insert(path)
                    }
                }
            }
        }

        bundlePaths.insert(Bundle.main.bundlePath)

        return bundlePaths.compactMap { path in
            let infoPath = (path as NSString).appendingPathComponent("Info.plist")
            guard let info = NSDictionary(contentsOfFile: infoPath) as? [String: Any] else { return nil }
            let name = (info["CFBundleDisplayName"] as? String)
                ?? (info["CFBundleName"] as? String)
                ?? ((path as NSString).lastPathComponent)
            let bundleID = (info["CFBundleIdentifier"] as? String) ?? ""
            let version = (info["CFBundleShortVersionString"] as? String) ?? ""
            return InstalledApp(name: name, bundleID: bundleID, version: version, path: path)
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    static func dataContainers() -> [String: String] {
        let manager = FileManager.default
        let root = "/var/mobile/Containers/Data/Application"
        guard let entries = try? manager.contentsOfDirectory(atPath: root) else { return [:] }

        var result: [String: String] = [:]
        for entry in entries {
            let directory = (root as NSString).appendingPathComponent(entry)
            let metadata = (directory as NSString)
                .appendingPathComponent(".com.apple.mobile_container_manager.metadata.plist")
            guard let info = NSDictionary(contentsOfFile: metadata) as? [String: Any] else { continue }
            if let identifier = info["MCMMetadataIdentifier"] as? String, !identifier.isEmpty {
                result[identifier] = directory
            }
        }
        return result
    }
}

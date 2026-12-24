import Foundation
import UIKit
import Darwin

struct ProbeInfo {
    let deviceName: String
    let systemName: String
    let systemVersion: String
    let osBuild: String
    let modelIdentifier: String
    let uid: Int
    let pid: Int
    let uptime: String
    let memory: String
    let diskFree: String
    let diskTotal: String
    let bundlePath: String
    let installKind: String
    let battery: String

    static func load() -> ProbeInfo {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true

        let battery: String
        if device.batteryLevel < 0 {
            battery = "未知"
        } else {
            let state: String
            switch device.batteryState {
            case .charging:
                state = "充电中"
            case .full:
                state = "已充满"
            case .unplugged:
                state = "未充电"
            default:
                state = "未知"
            }
            battery = "\(Int((device.batteryLevel * 100).rounded()))% · \(state)"
        }

        let bundlePath = Bundle.main.bundlePath
        let installKind: String
        if bundlePath.hasPrefix("/Applications") {
            installKind = "Applications（TrollStore/系统应用）"
        } else if bundlePath.contains("/Bundle/Application/") {
            installKind = "Bundle/Application"
        } else {
            installKind = "其他"
        }

        let attributes = try? FileManager.default.attributesOfFileSystem(forPath: "/")
        let free = (attributes?[.systemFreeSize] as? NSNumber)?.int64Value ?? 0
        let total = (attributes?[.systemSize] as? NSNumber)?.int64Value ?? 0

        return ProbeInfo(
            deviceName: device.name,
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            osBuild: sysctlString("kern.osversion") ?? "未知",
            modelIdentifier: sysctlString("hw.machine") ?? "未知",
            uid: Int(getuid()),
            pid: Int(getpid()),
            uptime: formatUptime(ProcessInfo.processInfo.systemUptime),
            memory: formatBytes(Int64(ProcessInfo.processInfo.physicalMemory)),
            diskFree: formatBytes(free),
            diskTotal: formatBytes(total),
            bundlePath: bundlePath,
            installKind: installKind,
            battery: battery
        )
    }

    static let probePaths: [String] = [
        "/Applications",
        "/var/containers/Bundle/Application",
        "/var/mobile/Containers/Data/Application",
        "/var/mobile/Library/Preferences",
        "/var/mobile/Library/Caches",
        "/System/Library",
        "/private/var/mobile"
    ]

    static func pathProbes() -> [PathProbe] {
        probePaths.map { path in
            let manager = FileManager.default
            var isDirectory: ObjCBool = false
            guard manager.fileExists(atPath: path, isDirectory: &isDirectory) else {
                return PathProbe(path: path, readable: false, detail: "不存在")
            }
            guard isDirectory.boolValue else {
                return PathProbe(
                    path: path,
                    readable: manager.isReadableFile(atPath: path),
                    detail: "文件"
                )
            }
            do {
                let items = try manager.contentsOfDirectory(atPath: path)
                return PathProbe(path: path, readable: true, detail: "可读 · \(items.count) 项")
            } catch {
                return PathProbe(path: path, readable: false, detail: "无权限：\(error.localizedDescription)")
            }
        }
    }
}

struct PathProbe: Identifiable, Hashable {
    let path: String
    let readable: Bool
    let detail: String

    var id: String { path }
}

private func sysctlString(_ name: String) -> String? {
    var size: size_t = 0
    guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return nil }
    var buffer = [CChar](repeating: 0, count: size)
    guard sysctlbyname(name, &buffer, &size, nil, 0) == 0 else { return nil }
    return String(cString: buffer)
}

private func formatBytes(_ value: Int64) -> String {
    ByteCountFormatter.string(fromByteCount: value, countStyle: .file)
}

private func formatUptime(_ seconds: TimeInterval) -> String {
    let total = Int(seconds)
    let days = total / 86_400
    let hours = (total % 86_400) / 3_600
    let minutes = (total % 3_600) / 60
    if days > 0 {
        return "\(days)天 \(hours)小时 \(minutes)分"
    }
    if hours > 0 {
        return "\(hours)小时 \(minutes)分"
    }
    return "\(minutes)分"
}

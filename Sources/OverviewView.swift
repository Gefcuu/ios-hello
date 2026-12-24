import SwiftUI

struct OverviewView: View {
    @State private var info: ProbeInfo?
    @State private var probes: [PathProbe] = []

    var body: some View {
        NavigationStack {
            List {
                if let info {
                    Section("设备") {
                        InfoValue(label: "名称", value: info.deviceName)
                        InfoValue(label: "系统", value: "\(info.systemName) \(info.systemVersion)（\(info.osBuild)）")
                        InfoValue(label: "机型标识", value: info.modelIdentifier)
                        InfoValue(label: "运行身份", value: "uid \(info.uid) · pid \(info.pid)")
                        InfoValue(label: "电池", value: info.battery)
                        InfoValue(label: "运行时间", value: info.uptime)
                        InfoValue(label: "内存", value: info.memory)
                        InfoValue(label: "存储", value: "可用 \(info.diskFree) / 共 \(info.diskTotal)")
                        InfoValue(label: "安装位置", value: info.installKind)
                        InfoValue(label: "Bundle 路径", value: info.bundlePath)
                    }
                }

                Section("TrollStore 权限探针") {
                    ForEach(probes) { probe in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: probe.readable ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(probe.readable ? .green : .red)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(probe.path)
                                    .font(.footnote)
                                Text(probe.detail)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("说明") {
                    Text("本工具只读取文件，不修改系统。若大部分路径显示无权限，说明 entitlements 没有生效，或 App 不是通过 TrollStore 安装的。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("TrollProbe")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("刷新") {
                        load()
                    }
                }
            }
            .onAppear {
                load()
            }
        }
    }

    private func load() {
        info = ProbeInfo.load()
        probes = ProbeInfo.pathProbes()
    }
}

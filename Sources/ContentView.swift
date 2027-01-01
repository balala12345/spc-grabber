import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var m = AppModel()

    var body: some View {
        NavigationView {
            Form {
                Section("输入") {
                    TextField("HLS 地址（m3u8，可空）", text: $m.hlsURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Button("从 HLS 提取 skd URI") {
                        Task { await m.doFetchSkd() }
                    }
                    TextField("skd URI（contentIdentifier）", text: $m.skdURI)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("证书地址 /fps_cert", text: $m.certURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("中继 lic 地址 /fps_ksm", text: $m.licURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("adamId（可空）", text: $m.adamId)
                        .keyboardType(.numberPad)
                    TextField("svcId（可空）", text: $m.svcId)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Picker("App 证书", selection: $m.certChoice) {
                        Text("dev 1024（Apple 签发）").tag(0)
                        Text("fps2048（Apple 签发 2048）").tag(1)
                        Text("自签 2048（私钥自持，可解密）").tag(2)
                    }
                    Picker("protocolVersions", selection: $m.protoVersionChoice) {
                        Text("默认（nil）").tag(0)
                        Text("[1,2]").tag(1)
                        Text("[2]").tag(2)
                        Text("[1,2,3]").tag(3)
                    }
                }

                Section("操作") {
                    Button("① 生成 SPC（系统 AVContentKeySession）") {
                        Task { await m.doGenerateSPC() }
                    }
                    .disabled(m.busy)
                    Button("② 本地解密 SPC → TLLV 明文") {
                        Task { await m.doDecrypt() }
                    }
                    .disabled(m.busy)
                    Button("③ 发中继拿 CKC + 喂回系统") {
                        Task { await m.doPostLicense() }
                    }
                    .disabled(m.busy)
                    Button("复制 SPC base64") {
                        UIPasteboard.general.string = m.spcB64
                    }
                }

                Section("状态") {
                    Text(m.status).font(.callout)
                    if m.spcSize > 0 {
                        Text("SPC：\(m.spcSize) B").font(.caption).foregroundStyle(.secondary)
                    }
                }

                Section("SPC base64（明文）") {
                    Text(m.spcB64.isEmpty ? "（空）" : m.spcB64)
                        .font(.system(.caption2, design: .monospaced))
                        .textSelection(.enabled)
                }

                Section("解密后的 TLLV 明文") {
                    if m.tllvLines.isEmpty {
                        Text("（空）").foregroundStyle(.secondary)
                    } else {
                        ForEach(m.tllvLines.indices, id: \.self) { i in
                            Text(m.tllvLines[i])
                                .font(.system(.caption2, design: .monospaced))
                                .textSelection(.enabled)
                        }
                    }
                }

                Section("日志") {
                    ForEach(m.logs.indices, id: \.self) { i in
                        Text(m.logs[i])
                            .font(.system(.caption2, design: .monospaced))
                            .textSelection(.enabled)
                    }
                }
            }
            .navigationTitle("SPC Grabber")
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    ContentView()
}

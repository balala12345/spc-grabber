import Foundation
import Combine
import AVFoundation
import UIKit

// MARK: - AVContentKeySession driver：拿到一个可调 makeStreamingContentKeyRequestData 的请求

final class KeyRequestDriver: NSObject, AVContentKeySessionDelegate {
    private let session: AVContentKeySession
    private var cont: CheckedContinuation<AVContentKeyRequest, Error>?
    private var awaitingId: String?
    private var lastPending: AVContentKeyRequest?
    private var cancelledIds = Set<String>()
    private let lock = NSLock()

    override init() {
        session = AVContentKeySession(keySystem: .fairPlayStreaming)
        super.init()
    }

    /// 结束上一轮挂着的 keyRequest，避免 60s 后系统的 -19152 超时错误投给下一轮
    func endPendingIfAny() {
        lock.lock()
        let p = lastPending
        lastPending = nil
        if let p = p, let id = (p.identifier as? String) { cancelledIds.insert(id) }
        lock.unlock()
        if let p = p {
            p.processContentKeyResponseError(NSError(domain: "SpcGrabber", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "replaced by a new request"]))
        }
    }

    func request(identifier: String) async throws -> AVContentKeyRequest {
        endPendingIfAny()
        return try await withCheckedThrowingContinuation { (c: CheckedContinuation<AVContentKeyRequest, Error>) in
            self.lock.lock()
            self.cont = c
            self.awaitingId = identifier
            self.lock.unlock()
            self.session.setDelegate(self, queue: .main)
            self.session.processContentKeyRequest(withIdentifier: identifier,
                                                  initializationData: nil, options: nil)
        }
    }

    /// 授权响应处理后调用，清掉 pending 标记
    func markResponded() {
        lock.lock()
        if let p = lastPending, let id = (p.identifier as? String) { cancelledIds.remove(id) }
        lastPending = nil
        lock.unlock()
    }

    func contentKeySession(_ session: AVContentKeySession, didProvide keyRequest: AVContentKeyRequest) {
        lock.lock()
        let c = cont
        cont = nil
        awaitingId = nil
        lastPending = keyRequest
        lock.unlock()
        c?.resume(returning: keyRequest)
    }

    func contentKeySession(_ session: AVContentKeySession, contentKeyRequest keyRequest: AVContentKeyRequest,
                           didFailWithError error: Error) {
        let id = (keyRequest.identifier as? String) ?? ""
        lock.lock()
        if cancelledIds.contains(id) {
            cancelledIds.remove(id)
            lock.unlock()
            return
        }
        guard let c = cont, awaitingId == id || awaitingId == nil else {
            lock.unlock()
            return
        }
        cont = nil
        awaitingId = nil
        lock.unlock()
        c.resume(throwing: error)
    }
}

// MARK: - App 模型

final class AppModel: ObservableObject {
    @Published var hlsURL = ""
    @Published var skdURI = ""
    @Published var certURL = "http://192.168.1.101:8902/fps_cert"
    @Published var licURL = "http://192.168.1.101:8902/fps_ksm"
    @Published var adamId = ""
    @Published var svcId = ""
    @Published var certChoice = 0        // 0 = dev1024 (Apple 签发), 1 = fps2048 (Apple 签发), 2 = 自签 2048 (私钥自持，可解密)
    @Published var protoVersionChoice = 0 // 0=默认(nil) 1=[1,2] 2=[2] 3=[1,2,3]
    @Published var status = "就绪"
    @Published var spcB64 = ""
    @Published var spcSize = 0
    @Published var tllvLines: [String] = []
    @Published var logs: [String] = []
    @Published var busy = false

    private let driver = KeyRequestDriver()
    private var pending: AVContentKeyRequest?

    private func log(_ s: String) { logs.append(s) }

    private func certData() -> Data {
        switch certChoice {
        case 0: return EmbeddedCreds.dev1024Cert
        case 1: return EmbeddedCreds.fps2048Cert
        default: return EmbeddedCreds.self2048Cert
        }
    }

    private func keyData() -> Data {
        switch certChoice {
        case 0: return EmbeddedCreds.dev1024Key
        case 2: return EmbeddedCreds.self2048Key
        default: return Data()
        }
    }

    private var certName: String {
        switch certChoice {
        case 0: return "dev1024"
        case 1: return "fps2048"
        default: return "self2048"
        }
    }

    // MARK: ① 从 HLS 提取 skd URI

    static func findSkd(in text: String) -> String? {
        guard let re = try? NSRegularExpression(pattern: "URI=\"(skd://[^\"]+)\"") else { return nil }
        let ns = text as NSString
        if let m = re.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)),
           m.numberOfRanges > 1 {
            return ns.substring(with: m.range(at: 1))
        }
        return nil
    }

    static func firstVariant(in text: String, base: URL) -> URL? {
        let lines = text.components(separatedBy: .newlines)
        for (i, l) in lines.enumerated() where l.hasPrefix("#EXT-X-STREAM-INF") {
            if i + 1 < lines.count {
                let s = lines[i + 1].trimmingCharacters(in: .whitespaces)
                if !s.isEmpty, let u = URL(string: s, relativeTo: base) { return u }
            }
        }
        return nil
    }

    @MainActor
    func doFetchSkd() async {
        let raw = hlsURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: raw) else { log("HLS 地址无效"); return }
        busy = true; defer { busy = false }
        do {
            var text = try await httpGetText(url)
            log("m3u8 \(text.count) 字符")
            if text.contains("#EXT-X-STREAM-INF") {
                if let v = AppModel.firstVariant(in: text, base: url) {
                    text = try await httpGetText(v)
                    log("variant: \(v.absoluteString.prefix(90))")
                }
            }
            if let skd = AppModel.findSkd(in: text) {
                skdURI = skd
                log("skd: \(skd.prefix(80))…")
                status = "已取到 skd URI"
            } else {
                log("未在播放列表里找到 skd:// URI")
            }
        } catch {
            log("HLS 拉取失败: \(error.localizedDescription)")
        }
    }

    private func httpGetText(_ url: URL) async throws -> String {
        var r = URLRequest(url: url)
        r.setValue("ATVE/13.0.0 Android/10 build/1.0.0", forHTTPHeaderField: "User-Agent")
        let (d, _) = try await URLSession.shared.data(for: r)
        return String(data: d, encoding: .utf8) ?? ""
    }

    // MARK: ② 调系统生成 SPC

    @MainActor
    func doGenerateSPC() async {
        let cidStr = skdURI.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cidStr.isEmpty else { log("先填 skd URI（或从 HLS 提取）"); return }
        busy = true; defer { busy = false }
        do {
            let cert = certData()
            let req = try await driver.request(identifier: cidStr)
            let idStr = (req.identifier as? String) ?? cidStr
            var opts: [String: Any]? = nil
            switch protoVersionChoice {
            case 1: opts = [AVContentKeyRequestProtocolVersionsKey: [1, 2]]
            case 2: opts = [AVContentKeyRequestProtocolVersionsKey: [2]]
            case 3: opts = [AVContentKeyRequestProtocolVersionsKey: [1, 2, 3]]
            default: opts = nil
            }
            let spc = try await req.makeStreamingContentKeyRequestData(
                forApp: cert, contentIdentifier: Data(idStr.utf8), options: opts)
            pending = req
            spcB64 = spc.base64EncodedString()
            spcSize = spc.count
            tllvLines = []
            log("SPC \(spc.count) B 生成成功（证书: \(certName)）")
            status = "SPC 已生成 \(spc.count) B"
        } catch {
            log("SPC 生成失败: \(error.localizedDescription)")
            status = "SPC 失败"
        }
    }

    // MARK: ③ 本地解密 SPC → TLLV 明文

    @MainActor
    func doDecrypt() async {
        guard let spc = Data(base64Encoded: spcB64) else { log("还没有 SPC"); return }
        busy = true; defer { busy = false }
        guard let env = SpcTools.parseEnvelope(spc) else { log("SPC 容器解析失败（先确认已生成）"); return }
        log("容器 v\(env.version)  iv=\(env.iv.hex)")
        log("wrapped=\(env.wrapped.count)B  cert_sha1=\(env.certSha1.hex)")
        guard let spck = SpcTools.rsaOAEPDecrypt(env.wrapped, privateKeyDER: keyData()) else {
            log("RSA-OAEP 解 wrappedKey 失败：证书与私钥不匹配（换对应证书再生成？）"); return
        }
        log("SPCK = \(spck.hex)")
        guard spck.count == 16 else { log("SPCK 长度异常 \(spck.count)"); return }
        guard let pt = SpcTools.aes128CBCDecrypt(env.payload, key: spck, iv: env.iv) else {
            log("AES-CBC 解密 payload 失败"); return
        }
        log("明文 TLLV \(pt.count) B")
        guard let recs = SpcTools.parseTllv(pt) else { log("TLLV 解析失败（长度不对齐）"); return }
        tllvLines = recs.map { r in
            let v = r.value.hex
            let shown = v.count > 64 ? String(v.prefix(64)) + "…" : v
            return String(format: "0x%016llx", r.tag) + " " + SpcTools.name(r.tag)
                + " | \(r.vlen)B | " + shown
        }
        log("解密成功：\(recs.count) 条 TLLV")
        let pvu = recs.first { $0.tag == 0x5D81BCBCC7F61703 }?.value
        let hasV3 = recs.contains { $0.tag == 0x697AF6213858562F } || recs.contains { $0.tag == 0xDB30B89DCB5834B3 }
        let pvuStr = pvu.map { String(format: "%d", $0.count >= 4 ? $0.be32(0) : 0) } ?? "?"
        log("PVU=\(pvuStr) v3pair=\(hasV3 ? "YES" : "no")")
        status = "TLLV 解密完成（\(recs.count) 条，PVU=\(pvuStr)，v3pair=\(hasV3 ? "YES" : "no")）"
    }

    // MARK: ④ 发中继拿 CKC 并喂回系统

    @MainActor
    func doPostLicense() async {
        guard let spcData = Data(base64Encoded: spcB64) else { log("还没有 SPC"); return }
        _ = spcData
        guard var comps = URLComponents(string: licURL) else { log("lic 地址无效"); return }
        var q = comps.queryItems ?? []
        if !adamId.isEmpty { q.append(URLQueryItem(name: "adamId", value: adamId)) }
        if !svcId.isEmpty { q.append(URLQueryItem(name: "svcId", value: svcId)) }
        if !q.isEmpty { comps.queryItems = q }
        guard let url = comps.url else { log("lic 地址无效"); return }

        busy = true; defer { busy = false }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let spcEsc = spcB64.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? spcB64
        let aidEsc = skdURI.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? skdURI
        req.httpBody = "spc=\(spcEsc)&assetid=\(aidEsc)".data(using: .utf8)

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if text.hasPrefix("{") {
                log("中继返回错误: \(text.prefix(200))")
                status = "中继拒绝"
                return
            }
            guard let ckc = Data(base64Encoded: text) else {
                log("响应不是 base64: \(text.prefix(80))")
                return
            }
            log("拿到 CKC \(ckc.count) B")
            if let p = pending {
                p.processContentKeyResponse(AVContentKeyResponse(fairPlayStreamingKeyResponseData: ckc))
                log("processContentKeyResponse 完成（系统已接受 CKC）")
                driver.markResponded()
            } else {
                log("没有 pending keyRequest，只展示 CKC")
            }
            status = "CKC \(ckc.count) B"
        } catch {
            log("中继请求失败: \(error.localizedDescription)")
        }
    }
}
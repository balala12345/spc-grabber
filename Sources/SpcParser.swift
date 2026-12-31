import Foundation
import Security
import CommonCrypto

// MARK: - Data 辅助

extension Data {
    var hex: String { map { String(format: "%02x", $0) }.joined() }

    func be32(_ off: Int) -> UInt32 {
        guard off >= 0, off + 4 <= count else { return 0 }
        let i = startIndex + off
        return (UInt32(self[i]) << 24) | (UInt32(self[i + 1]) << 16)
            | (UInt32(self[i + 2]) << 8) | UInt32(self[i + 3])
    }

    func be64(_ off: Int) -> UInt64 {
        (UInt64(be32(off)) << 32) | UInt64(be32(off + 4))
    }

    func sub(_ range: Range<Int>) -> Data {
        subdata(in: startIndex + range.lowerBound ..< startIndex + range.upperBound)
    }
}

// MARK: - SPC 容器

struct SpcEnvelope {
    let version: Int
    let iv: Data
    let wrapped: Data
    let certSha1: Data
    let payload: Data
}

struct TllvRecord {
    let tag: UInt64
    let total: Int
    let vlen: Int
    let value: Data
}

enum SpcTools {

    /// SPC v1(RSA-1024)/v2(RSA-2048) 容器解析
    static func parseEnvelope(_ spc: Data) -> SpcEnvelope? {
        guard spc.count >= 24 else { return nil }
        let ver = Int(spc.be32(0))
        let hashOff: Int
        switch ver {
        case 1: hashOff = 152
        case 2: hashOff = 280
        default: return nil
        }
        guard spc.count >= hashOff + 24 else { return nil }
        let iv = spc.sub(8..<24)
        let wrapped = spc.sub(24..<hashOff)
        let certSha1 = spc.sub(hashOff..<(hashOff + 20))
        let plen = Int(spc.be32(hashOff + 20))
        guard plen > 0, plen % 16 == 0, hashOff + 24 + plen <= spc.count else { return nil }
        let payload = spc.sub((hashOff + 24)..<(hashOff + 24 + plen))
        return SpcEnvelope(version: ver, iv: iv, wrapped: wrapped,
                           certSha1: certSha1, payload: payload)
    }

    /// RSA-OAEP 解 wrappedKey → SPCK(16B)，先试 SHA256 再试 SHA1
    static func rsaOAEPDecrypt(_ data: Data, privateKeyDER: Data) -> Data? {
        let attrs: [CFString: Any] = [
            kSecAttrKeyType: kSecAttrKeyTypeRSA,
            kSecAttrKeyClass: kSecAttrKeyClassPrivate,
        ]
        var err: Unmanaged<CFError>?
        guard let key = SecKeyCreateWithData(privateKeyDER as CFData,
                                             attrs as CFDictionary, &err) else { return nil }
        for algo in [SecKeyAlgorithm.rsaEncryptionOAEPSHA256,
                     SecKeyAlgorithm.rsaEncryptionOAEPSHA1] {
            var e2: Unmanaged<CFError>?
            if let out = SecKeyCreateDecryptedData(key, algo, data as CFData, &e2) {
                return out as Data
            }
        }
        return nil
    }

    /// AES-128-CBC 解密（无填充，payload 已 16 对齐）
    static func aes128CBCDecrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        guard key.count == 16, iv.count == 16, data.count % 16 == 0 else { return nil }
        var out = Data(count: data.count)
        var outLen = 0
        let status = out.withUnsafeMutableBytes { (outPtr: UnsafeMutableRawBufferPointer) in
            key.withUnsafeBytes { (keyPtr: UnsafeRawBufferPointer) in
                iv.withUnsafeBytes { (ivPtr: UnsafeRawBufferPointer) in
                    data.withUnsafeBytes { (dataPtr: UnsafeRawBufferPointer) in
                        CCCrypt(CCOperation(kCCDecrypt),
                                CCAlgorithm(kCCAlgorithmAES),
                                CCOptions(0),
                                keyPtr.baseAddress, key.count,
                                ivPtr.baseAddress,
                                dataPtr.baseAddress, data.count,
                                outPtr.baseAddress, data.count,
                                &outLen)
                    }
                }
            }
        }
        guard status == kCCSuccess else { return nil }
        return out.sub(0..<outLen)
    }

    /// TLLV 流解析（tag 8B + total 4B + vlen 4B + value）
    static func parseTllv(_ data: Data) -> [TllvRecord]? {
        var out: [TllvRecord] = []
        var off = 0
        while off + 16 <= data.count {
            let tag = data.be64(off)
            let total = Int(data.be32(off + 8))
            let vlen = Int(data.be32(off + 12))
            guard total >= vlen, total % 16 == 0, off + 16 + total <= data.count else { return nil }
            out.append(TllvRecord(tag: tag, total: total, vlen: vlen,
                                  value: data.sub((off + 16)..<(off + 16 + vlen))))
            off += 16 + total
        }
        return off == data.count ? out : nil
    }

    static let tagNames: [UInt64: String] = [
        0xB18EE16EA50F6C02: "SecurityLevelReport",
        0x89C90F12204106B2: "AntiReplaySeed",
        0x1BF7F53F5D5D5A1F: "AssetID",
        0x47AA7AD3440577DE: "TransactionID",
        0x5D81BCBCC7F61703: "ProtocolVersionUsed",
        0x67B8FB79ECCE1A13: "ProtocolVersionsSupported",
        0x90AC153DACFF0416: "ExtClientVersion",
        0x82C2A59E989CD817: "ExtDeviceAuthBlock",
        0x19F9D4E5AB7609CB: "ReturnRequest",
        0xABB0256A31843974: "StreamingIndicator",
        0xA8F47E43AF7E84E8: "ExtBuildCapability",
        0xEB8EFDF2B25AB3A0: "MediaPlaybackState",
        0xC392EC5891EFA7D0: "ExtSessionNonce",
        0x77966DE1DC1083AD: "OfflineSync",
        0x9C02AF3253C07FB2: "ClientCapabilities",
        0xD43FC6ABC596AAE7: "DeviceInfo",
        0xB349D4809E910687: "SessionKeyR1Integrity",
        0x3D1A10B8BFFAC2EC: "SessionKeyR1",
        0x71B5595AC1521133: "R2",
        0x8D8E84FA6CC35EB7: "SupportedKeyFormats",
        0x70ECA6573388E329: "KextDenyList",
        0x94C17CD676C69B59: "DeviceIdentity",
        0x697AF6213858562F: "SessionKeyR1V3",
        0xDB30B89DCB5834B3: "R2V3",
        0xC7C67FDBAF10FB7E: "WindowsExtContext",
        0xCDE1413EB749A58C: "WindowsExtFlags",
        0x44D4A37A8E2A749E: "MacosPlatformExt",
        0x43EFAE046D5449A5: "AppleSiliconAttestation",
        0x756440E240499F70: "AppleSiliconChipId",
    ]

    static func name(_ tag: UInt64) -> String { tagNames[tag] ?? "decoy/padding" }
}

import CryptoKit
import Foundation
import Network
import Security

extension TLSConnection {
    /// TLS options that present our client certificate and capture (or pin) the TV's.
    func makeTLSOptions() -> NWProtocolTLS.Options {
        let options = NWProtocolTLS.Options()
        let security = options.securityProtocolOptions

        sec_protocol_options_set_min_tls_protocol_version(security, .TLSv12)
        sec_protocol_options_set_peer_authentication_required(security, true)

        if let secIdentity = sec_identity_create(identityRef) {
            sec_protocol_options_set_local_identity(security, secIdentity)
            sec_protocol_options_set_challenge_block(security, { _, complete in
                complete(secIdentity)
            }, .main)
        }

        sec_protocol_options_set_verify_block(security, { [weak self] _, trust, complete in
            let secTrust = sec_trust_copy_ref(trust).takeRetainedValue()
            guard let leaf = TLSConnection.leafCertificate(of: secTrust) else {
                complete(false)
                return
            }
            Task { @MainActor in
                guard let self else { return complete(false) }
                complete(self.accept(leaf))
            }
        }, .main)

        return options
    }

    /// The TV is self-signed, so the chain itself proves nothing. Either we are pairing, and we
    /// record whatever it sent, or we already know its fingerprint and require an exact match.
    private func accept(_ certificate: SecCertificate) -> Bool {
        storeServerCertificate(certificate)

        guard let pinned = pinnedFingerprintValue else {
            return true // pairing: trust on first use, fingerprint is saved by the caller
        }
        let actual = TLSConnection.fingerprint(of: certificate)
        guard actual == pinned else {
            logFingerprintMismatch(expected: pinned, actual: actual)
            return false
        }
        return true
    }

    /// SHA-256 over the DER encoding, which is what we persist between sessions.
    static func fingerprint(of certificate: SecCertificate) -> Data {
        let der = SecCertificateCopyData(certificate) as Data
        return Data(SHA256.hash(data: der))
    }

    private static func leafCertificate(of trust: SecTrust) -> SecCertificate? {
        guard let chain = SecTrustCopyCertificateChain(trust) as? [SecCertificate] else { return nil }
        return chain.first
    }
}

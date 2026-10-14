# Client certificate

The app presents a client certificate to the TV during pairing and on every
remote session. The TV hashes that certificate's RSA public numbers into the
pairing secret, so the same certificate must be used for pairing and for all
later connections.

`TvController/Resources/client.p12` is **not** in this repository: it holds an
RSA private key. Generate your own before building.

## Generate

```sh
cat > /tmp/tvcontroller-cert.cnf <<'CNF'
[req]
distinguished_name = dn
prompt = no
[dn]
CN = TvController
[v3]
basicConstraints = CA:TRUE, pathlen:0
subjectAltName = DNS:TvController
CNF

openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 3650 -set_serial 1000 \
  -config /tmp/tvcontroller-cert.cnf -extensions v3 \
  -keyout /tmp/tvcontroller-key.pem -out /tmp/tvcontroller-cert.pem

openssl pkcs12 -export -name TvController \
  -inkey /tmp/tvcontroller-key.pem -in /tmp/tvcontroller-cert.pem \
  -out TvController/Resources/client.p12 -passout pass:tvcontroller

rm /tmp/tvcontroller-cert.cnf /tmp/tvcontroller-key.pem /tmp/tvcontroller-cert.pem
```

The passphrase must match `ClientIdentity.passphrase`. It protects nothing —
the archive ships inside the app bundle — it only satisfies `SecPKCS12Import`.

These parameters mirror `generate_selfsigned_cert` in
`reference/androidtvremote2/src/androidtvremote2/certificate_generator.py`:
RSA 2048, SHA-256, serial 1000, ten years, `CA:TRUE, pathlen:0`, and a
subject alternative name matching the common name. The common name is what the
TV shows while pairing, and it must match `AppConstants.clientName`.

## Verify

A 2048-bit modulus must come out as 256 bytes once the DER sign byte is
stripped, because that is what the pairing hash consumes:

```sh
openssl x509 -in TvController/Resources/client.p12 -noout -modulus  # 512 hex chars
```

`ClientIdentityTests` asserts the same thing through `RSAPublicNumbers`.

## Known limitation

Shipping a fixed certificate in the bundle gives every install the same
identity, and anyone with the app can extract the key. The right fix is to
generate the key on first launch and keep it in the Keychain, which also
removes this file and this document. Tracked as a follow-up to STEP2.

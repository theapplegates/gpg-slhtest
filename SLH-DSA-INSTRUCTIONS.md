# SLH-DSA-256s Key Management Guide

Complete instructions for creating, signing, and verifying with post-quantum cryptographic keys using sq-cryptoki and Kryoptic.

## Setup

Set environment variables for convenience:

```bash
export KRYOPTIC_MODULE=/Users/thor3/Documents/mightbebest/kryoptic/target/release/libkryoptic_pkcs11.dylib
export SQ_CRYPTOKI=/Users/thor3/Documents/mightbebest/sequoia-cryptoki/target/release/sq-cryptoki
export USER_PIN_FILE=/tmp/user-pin.txt
```

---

## 1. Generate a New Key Pair

### Create a signing key (SLH-DSA-256s):

```bash
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key generate \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --algorithm slhdsa256s \
  --key-label "My-Signing-Key" \
  --new-cert \
  --can-certify \
  --can-sign \
  --userid "Your Name <your.email@example.com>" \
  > my-signing-key.pgp
```

### Available Post-Quantum Algorithms:

**Signature algorithms:**
- `slhdsa128s` - SLH-DSA-128s (small signature)
- `slhdsa128f` - SLH-DSA-128f (fast)
- `slhdsa256s` - SLH-DSA-256s (small signature, recommended)
- `mldsa65-ed25519` - ML-DSA-65 + Ed25519 composite
- `mldsa87-ed448` - ML-DSA-87 + Ed448 composite

**Encryption algorithms (for subkeys):**
- `mlkem768-x25519` - ML-KEM-768 + X25519 composite
- `mlkem1024-x448` - ML-KEM-1024 + X448 composite

**Traditional algorithms:**
- `eddsa`, `ed25519`, `ed448` - EdDSA
- `cv25519`, `x25519`, `x448` - Curve25519/448
- `rsa2k`, `rsa3k`, `rsa4k` - RSA

---

## 2. Sign a Message or File

### Create a detached signature:

```bash
# Create a test message
echo "This is my important message" > message.txt

# Sign it (detached signature)
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --signature-file message.txt.sig \
  < message.txt
```

The signature will be written to `message.txt.sig` (approximately 30KB for SLH-DSA-256s).

### Create an inline-signed message:

```bash
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --message \
  < message.txt \
  > message-signed.pgp
```

### Sign to stdout:

```bash
echo "Quick message" | $SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --signature-file - \
  > signature.sig
```

---

## 3. Verify a Signature

### Using sq packet dump to inspect:

```bash
# Inspect the signature structure
sq packet dump message.txt.sig
```

Output will show:
- Algorithm 34 (SLH-DSA-256s)
- Hash algorithm (typically SHA-512)
- Signature size (~30KB)
- Fingerprint of signing key

### Verify the signature matches the key:

```bash
# Export your public key
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key export \
  --slot 1 \
  --key-label "Paul-SLH-DSA-256s" \
  > my-public-key.pgp

# Inspect both and compare fingerprints
sq packet dump my-public-key.pgp | head -10
sq packet dump message.txt.sig | grep "Issuer Fingerprint"
```

**Note:** Full cryptographic verification requires a tool that supports PQC algorithms. The standard `sq` tool can inspect packets but doesn't verify algorithm 34 signatures.

---

## 4. Export and Share Your Public Key

### Export public key:

```bash
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key export \
  --slot 1 \
  --key-label "Paul-SLH-DSA-256s" \
  > Paul-SLH-DSA-256s-public.pgp
```

### View key information:

```bash
# Show fingerprint and basic info
sq inspect Paul-SLH-DSA-256s-public.pgp

# Show full packet details
sq packet dump Paul-SLH-DSA-256s-public.pgp
```

---

## 5. Token Management

### List all tokens:

```bash
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE token list
```

### Initialize a new token:

```bash
# Create PIN files first
echo -n "12345678" > /tmp/so-pin.txt
echo -n "12345678" > /tmp/user-pin.txt

# Initialize
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  token init \
  --slot 1 \
  --new-token-label "My-Token" \
  --so-pin-file /tmp/so-pin.txt \
  --pin-file /tmp/user-pin.txt
```

---

## 6. Complete Example Workflow

```bash
#!/bin/bash

# Setup
export KRYOPTIC_MODULE=/Users/thor3/Documents/mightbebest/kryoptic/target/release/libkryoptic_pkcs11.dylib
export SQ_CRYPTOKI=/Users/thor3/Documents/mightbebest/sequoia-cryptoki/target/release/sq-cryptoki
export USER_PIN_FILE=/tmp/user-pin.txt

# 1. Create a document to sign
cat > document.txt << 'EOF'
Dear Colleagues,

This document demonstrates the use of post-quantum
cryptography for digital signatures.

Sincerely,
Paul Applegate
EOF

echo "Document created"

# 2. Sign the document
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --signature-file document.txt.sig \
  < document.txt

echo "Document signed!"
echo "Signature size: $(ls -lh document.txt.sig | awk '{print $5}')"

# 3. Export public key for distribution
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key export \
  --slot 1 \
  --key-label "Paul-SLH-DSA-256s" \
  > paul-public-key.pgp

echo "Public key exported"

# 4. Inspect the signature
echo ""
echo "=== Signature Details ==="
sq packet dump document.txt.sig | head -15

# 5. Show key fingerprint
echo ""
echo "=== Key Fingerprint ==="
sq packet dump paul-public-key.pgp | grep "Fingerprint:"
```

---

## 7. Your Existing Key

You already have a key created:

- **File:** `/Users/thor3/Documents/mightbebest/Paul-slhdsa256s-pub.pgp`
- **Label on token:** `Paul-SLH-DSA-256s`
- **Fingerprint:** `D155E86A128352B8ED4F9CFB6DC9EBA50E33EE5AC341E2DF0CB52143A68D06FE`
- **Algorithm:** SLH-DSA-256s (PQC)
- **User ID:** Paul Applegate <me@paulapplegate.com>
- **Capabilities:** Certification and Signing

---

## 8. Important Notes

1. **Signature Size:** SLH-DSA-256s signatures are large (~30KB). This is normal for hash-based signatures.

2. **Compatibility:** These PQC keys are not yet widely supported. Recipients will need PQC-aware OpenPGP tools.

3. **Security:** SLH-DSA is quantum-resistant and based on conservative cryptographic assumptions (hash functions).

4. **PIN Security:** Keep your PIN file secure. In production, use a hardware token instead of a soft token.

5. **Backup:** The private key is stored in the Kryoptic database at `/tmp/kryoptic/token.sql`. Back this up securely if needed.

---

## 9. Troubleshooting

### Token not found:
```bash
# Check configuration
cat ~/.config/kryoptic/token.conf

# Verify module loads
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE token list
```

### PIN errors:
```bash
# Recreate PIN file
echo -n "12345678" > /tmp/user-pin.txt

# Verify it has no newline
hexdump -C /tmp/user-pin.txt
```

### Key not found:
```bash
# List what's available (check token list output for keys section)
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE token list --slot 1
```

# Quick Reference: SLH-DSA Key Operations

## Environment Setup (run first)
```bash
export KRYOPTIC_MODULE=/Users/thor3/Documents/mightbebest/kryoptic/target/release/libkryoptic_pkcs11.dylib
export SQ_CRYPTOKI=/Users/thor3/Documents/mightbebest/sequoia-cryptoki/target/release/sq-cryptoki
export USER_PIN_FILE=/tmp/user-pin.txt
```

## Common Commands

### List Tokens
```bash
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE token list
```

### Generate New Key
```bash
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE \
  key generate \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --algorithm slhdsa256s \
  --key-label "My-Key-Name" \
  --new-cert \
  --can-certify \
  --can-sign \
  --userid "Name <email@example.com>" \
  > my-key.pgp
```

### Sign a File (Detached Signature)
```bash
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --signature-file FILE.sig \
  < FILE
```

### Sign a File (Inline)
```bash
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --message \
  < FILE > FILE.pgp
```

### Export Public Key
```bash
$SQ_CRYPTOKI --module $KRYOPTIC_MODULE \
  key export \
  --slot 1 \
  --key-label "Paul-SLH-DSA-256s" \
  > public-key.pgp
```

### Inspect Signature
```bash
sq packet dump signature.sig
```

### Inspect Public Key
```bash
sq packet dump public-key.pgp
sq inspect public-key.pgp
```

## Your Current Key

- **Label:** Paul-SLH-DSA-256s
- **Slot:** 1
- **File:** /Users/thor3/Documents/mightbebest/Paul-slhdsa256s-pub.pgp
- **Fingerprint:** D155E86A128352B8ED4F9CFB6DC9EBA50E33EE5AC341E2DF0CB52143A68D06FE
- **User ID:** Paul Applegate <me@paulapplegate.com>

## Files Created

- `SLH-DSA-INSTRUCTIONS.md` - Complete detailed instructions
- `demo-signing.sh` - Demonstration script
- `QUICK-REFERENCE.md` - This file
- `Paul-slhdsa256s-pub.pgp` - Your public key
- `example.txt` + `example.txt.sig` - Example signed document

## Algorithm Options

**Post-Quantum Signatures:**
- slhdsa128s, slhdsa128f, slhdsa256s
- mldsa65-ed25519, mldsa87-ed448

**Post-Quantum Encryption:**
- mlkem768-x25519, mlkem1024-x448

**Traditional:**
- eddsa, ed25519, ed448
- rsa2k, rsa3k, rsa4k

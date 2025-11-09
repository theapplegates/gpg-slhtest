#!/bin/bash

# SLH-DSA-256s Signing Demonstration
# This script demonstrates signing with post-quantum cryptography

# Setup
export KRYOPTIC_MODULE=/Users/thor3/Documents/mightbebest/kryoptic/target/release/libkryoptic_pkcs11.dylib
export SQ_CRYPTOKI=/Users/thor3/Documents/mightbebest/sequoia-cryptoki/target/release/sq-cryptoki
export USER_PIN_FILE=/tmp/user-pin.txt

echo "=== SLH-DSA-256s Signing Demo ==="
echo ""

# 1. Create a test document
cat > test-document.txt << 'DOCUMENT'
This is a test document for demonstrating
post-quantum digital signatures using SLH-DSA-256s.

Date: $(date)
DOCUMENT

echo "✓ Created test document"

# 2. Sign the document
echo "✓ Signing document..."
$SQ_CRYPTOKI \
  --module $KRYOPTIC_MODULE \
  key sign \
  --slot 1 \
  --pin-file $USER_PIN_FILE \
  --key-label "Paul-SLH-DSA-256s" \
  --signature-file test-document.txt.sig \
  < test-document.txt

echo "✓ Document signed successfully!"
echo ""

# 3. Show file sizes
echo "=== File Information ==="
echo "Document size:  $(ls -lh test-document.txt | awk '{print $5}')"
echo "Signature size: $(ls -lh test-document.txt.sig | awk '{print $5}')"
echo ""

# 4. Display signature details
echo "=== Signature Details ==="
sq packet dump test-document.txt.sig | head -12
echo ""

# 5. Show fingerprint
echo "=== Signing Key Fingerprint ==="
sq packet dump test-document.txt.sig | grep "Issuer Fingerprint"
echo ""

echo "=== Files Created ==="
echo "  test-document.txt     - The original document"
echo "  test-document.txt.sig - The detached signature"
echo ""
echo "To share:"
echo "  1. Send both files to the recipient"
echo "  2. Share your public key: Paul-slhdsa256s-pub.pgp"
echo "  3. Recipient verifies signature matches your key fingerprint"

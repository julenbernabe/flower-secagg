#!/bin/bash
# This script will generate all certificates if ca.crt does not exist

set -e
# Change directory to the script's directory
cd "$(dirname "${BASH_SOURCE[0]}")"

CERT_DIR=certificates

# Generate directories if not exists
mkdir -p $CERT_DIR

# Clearing any existing files in the certificates directory
rm -f $CERT_DIR/*

# Automatically generate configuration for certificates
if [ ! -f "certificate.conf" ]; then
    printf "[req]\ndefault_bits = 4096\nprompt = no\ndefault_md = sha256\nreq_extensions = req_ext\ndistinguished_name = dn\n\n[dn]\nC = ES\nST = HH\nO = Flower\nCN = superlink\n\n[req_ext]\nsubjectAltName = @alt_names\n\n[alt_names]\nDNS.1 = superlink\nIP.1 = ::1\nIP.2 = 127.0.0.1\nIP.3 = 0.0.0.0\n" > certificate.conf
fi

# Generate the root certificate authority key and certificate based on key
openssl genrsa -out $CERT_DIR/ca.key 4096
openssl req \
    -new \
    -x509 \
    -key $CERT_DIR/ca.key \
    -sha256 \
    -subj "/C=DE/ST=HH/O=CA, Inc." \
    -days 365 -out $CERT_DIR/ca.crt

# Generate a new private key for the server
openssl genrsa -out $CERT_DIR/server.key 4096

# Create a signing CSR
openssl req \
    -new \
    -key $CERT_DIR/server.key \
    -out $CERT_DIR/server.csr \
    -config certificate.conf

# Generate a certificate for the server
openssl x509 \
    -req \
    -in $CERT_DIR/server.csr \
    -CA $CERT_DIR/ca.crt \
    -CAkey $CERT_DIR/ca.key \
    -CAcreateserial \
    -out $CERT_DIR/server.pem \
    -days 365 \
    -sha256 \
    -extfile certificate.conf \
    -extensions req_ext

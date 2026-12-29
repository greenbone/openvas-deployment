#!/usr/bin/env bash
set -euo pipefail
umask 077

# =============================================================================
# gen_support_keys()
# =============================================================================
# Generates the support recipient files and prints the two build settings.
gen_support_keys() {
    local file issuer_key issuer_cert digest

    for file in support.key support.pub support.crt support.sha256; do
        if [[ -e "${file}" || -L "${file}" ]]; then
            printf 'Error: Refusing to overwrite %s.\n' "${file}" >&2
            return 1
        fi
    done

    openssl genpkey -algorithm ML-KEM-768 -out support.key
    openssl pkey -in support.key -pubout -out support.pub

    # ML-KEM cannot sign certificates. Use a temporary Ed25519 issuer.
    issuer_key="$(openssl genpkey -algorithm ED25519)"
    issuer_cert="$(openssl req -new -x509 -key /dev/stdin -days 3650 \
        -subj '/CN=OpenVAS Support CA' <<< "${issuer_key}")"
    openssl x509 -new -subj '/CN=OpenVAS Support' -days 3650 \
        -force_pubkey support.pub -out support.crt \
        -CA <(printf '%s\n' "${issuer_cert}") -CAkey <(printf '%s\n' "${issuer_key}")

    digest="$(openssl pkey -pubin -in support.pub -outform DER | openssl dgst -sha256 -r)"
    printf '%s\n' "${digest%% *}" > support.sha256
    printf "readonly SUPPORT_RECIPIENT_CERT='%s'\n" "$(< support.crt)"
    printf "readonly SUPPORT_RECIPIENT_SPKI_SHA256='%s'\n" "${digest%% *}"
}

gen_support_keys

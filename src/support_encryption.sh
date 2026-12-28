# Provision both public values at build time (see README).
readonly SUPPORT_RECIPIENT_CERT='-----BEGIN CERTIFICATE-----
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
-----END CERTIFICATE-----'
readonly SUPPORT_RECIPIENT_SPKI_SHA256='4092e7eecd3a3e69c2100b0227ce5c2c2fc277e469d196de0c6bc450345b519d'

# =============================================================================
# support_encryption_available()
# =============================================================================
# Check both the OpenSSL CLI and the loaded library for CMS KEM support.
support_encryption_available() {
    local version release pattern='^OpenSSL ([34]\.[0-9]+\.[0-9]+) '
    version="$(openssl version)" || return 1
    for release in "${version}" "${version#*Library: }"; do
        [[ "${release}" =~ ${pattern} ]] || return 1
        case "${BASH_REMATCH[1]}" in
            3.*) semver_greater "${BASH_REMATCH[1]}" 3.6.3 || return 1 ;;
            4.*) semver_greater "${BASH_REMATCH[1]}" 4.0.1 || return 1 ;;
        esac
    done
}

# =============================================================================
# support_recipient_valid()
# =============================================================================
# Require one PEM certificate with the pinned ML-KEM-768 public key.
support_recipient_valid() {
    local cert="${SUPPORT_RECIPIENT_CERT}" canonical public_key digest
    [[ -n "${cert}" && "${SUPPORT_RECIPIENT_SPKI_SHA256}" =~ ^[0-9a-f]{64}$ ]] || return 1
    canonical="$(openssl x509 -outform PEM <<< "${cert}")" || return 1
    [[ "${canonical}" == "${cert}" ]] || return 1

    public_key="$(openssl x509 -pubkey -noout <<< "${cert}")" || return 1
    # The PEM prefix encodes the ML-KEM-768 algorithm identifier and key length.
    [[ "${public_key}" == $'-----BEGIN PUBLIC KEY-----\nMIIEsjALBglghkgBZQMEBAIDggSh'* ]] || return 1
    openssl pkey -pubin -pubcheck -noout <<< "${public_key}" >/dev/null || return 1
    digest="$(openssl pkey -pubin -outform DER <<< "${public_key}" | openssl dgst -sha256 -r)" || return 1
    [[ "${digest%% *}" == "${SUPPORT_RECIPIENT_SPKI_SHA256}" ]]
}

# =============================================================================
# support_encrypt_archive()
# =============================================================================
# Keep the original archive until a complete CMS file has been published.
support_encrypt_archive() (
    local archive="$1" destination="$1.cms" temporary=''
    umask 077
    trap 'exit 1' HUP INT TERM
    trap '
        printf "Error: Sensitive plaintext support archive retained: %s\n" "${archive}" >&2
        if [[ -n "${temporary}" ]]; then rm -f -- "${temporary}"; fi
    ' EXIT

    if ! support_encryption_available; then
        printf 'Error: Encryption requires OpenSSL 3.6.4+ (3.x) or 4.0.2+ (4.x).\n' >&2
        return 1
    fi
    if ! support_recipient_valid; then
        printf 'Error: Missing or invalid embedded support recipient certificate or pin.\n' >&2
        return 1
    fi

    temporary="$(mktemp "${destination}.tmp.XXXXXXXXXX")" || return 1
    # With pipefail, cat reports read and write errors independently of OpenSSL.
    cat -- "${archive}" |
        openssl cms -encrypt -binary -outform DER -aes-256-gcm -aes256-wrap \
            -recip <(printf '%s\n' "${SUPPORT_RECIPIENT_CERT}") \
            -recip_kdf HKDF-SHA256 -recip_ukm 4F56535001 |
        cat > "${temporary}" || return 1
    openssl cms -cmsout -inform DER -noout -in "${temporary}" || return 1
    ln -T -- "${temporary}" "${destination}" || return 1
    rm -- "${temporary}" || return 1
    rm -- "${archive}" || return 1
    trap - EXIT HUP INT TERM
    printf '%s\n' "${destination}"
)

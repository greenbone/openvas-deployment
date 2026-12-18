# Provision both public values at build time (see README). Never select a
# recipient from deployment settings, an environment variable or a CLI option.
readonly SUPPORT_RECIPIENT_CERT=''
readonly SUPPORT_RECIPIENT_SPKI_SHA256=''

# =============================================================================
# support_encryption_available()
# =============================================================================
# Returns 0 only for supported tools. Check both the CLI and loaded library:
# 3.5 lacks CMS KEM, and early CMS KEM releases could emit unverified plaintext
# during decryption. Actual provider support is checked by the CMS operation.
support_encryption_available() {
    local tool version release pattern='^OpenSSL ([34]\.[0-9]+\.[0-9]+) '
    for tool in openssl mktemp ln cat rm; do
        command -v "${tool}" >/dev/null || return 1
    done
    # GNU -T prevents a destination directory or symlink from redirecting ln.
    version="$(ln --version)" || return 1
    [[ "${version}" == 'ln (GNU coreutils)'* ]] || return 1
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
# Returns 0 only for one canonical X.509 PEM containing the pinned public
# ML-KEM-768 key. The pin, not a local CA store or the subject name, is trusted.
support_recipient_valid() {
    local cert="${SUPPORT_RECIPIENT_CERT}" canonical public_key digest
    [[ -n "${cert}" && "${SUPPORT_RECIPIENT_SPKI_SHA256}" =~ ^[0-9a-f]{64}$ ]] || return 1
    # x509 alone would silently ignore additional PEM blocks and trailing text.
    canonical="$(printf '%s\n' "${cert}" | openssl x509 -inform PEM -outform PEM)" || return 1
    [[ "${canonical}" == "${cert}" ]] || return 1
    public_key="$(printf '%s\n' "${cert}" | openssl x509 -pubkey -noout)" || return 1

    # Fixed DER SPKI header through the BIT STRING length, in PEM base64:
    # OID 2.16.840.1.101.3.4.4.2, absent parameters, 1184-byte public key.
    [[ "${public_key}" == $'-----BEGIN PUBLIC KEY-----\nMIIEsjALBglghkgBZQMEBAIDggSh'* ]] || return 1
    printf '%s\n' "${public_key}" | openssl pkey -pubin -pubcheck -noout >/dev/null || return 1
    digest="$(printf '%s\n' "${public_key}" | openssl pkey -pubin -outform DER |
        openssl dgst -sha256 -r)" || return 1
    [[ "${digest%% *}" == "${SUPPORT_RECIPIENT_SPKI_SHA256}" ]]
}

# =============================================================================
# support_encrypt_archive()
# =============================================================================
# $1: Absolute path of the completed tar. Prints the published CMS path only
# after unlinking the tar. Returns nonzero on failure; never removes a published
# envelope. The subshell scopes cleanup to this one encryption attempt.
support_encrypt_archive() (
    local archive="$1" destination="$1.cms" temporary='' published=n
    umask 077
    trap 'exit 1' HUP INT TERM
    trap '
        if [[ "${published}" == y ]]; then
            printf "Error: Encrypted support archive already published: %s\n" "${destination}" >&2
        fi
        printf "Error: Sensitive plaintext support archive retained: %s\n" "${archive}" >&2
        if [[ -n "${temporary}" ]]; then
            rm -f -- "${temporary}"
        fi
    ' EXIT

    if ! support_encryption_available; then
        printf 'Error: Encryption requires OpenSSL 3.6.4+ (3.x) or 4.0.2+ (4.x), mktemp and GNU ln.\n' >&2
        return 1
    fi
    if ! support_recipient_valid; then
        printf 'Error: Missing or invalid embedded support recipient certificate or pin.\n' >&2
        return 1
    fi

    if ! temporary="$(mktemp "${destination}.tmp.XXXXXXXXXX")"; then
        temporary=''
        return 1
    fi
    # With pipefail, independent readers/writers surface I/O failures even if
    # CMS treats a short read as EOF. Only OpenSSL handles the KEM secret and
    # content key. Public UKM "OVSP" + version 1 is bound into the wrapping KDF.
    cat -- "${archive}" |
        openssl cms -encrypt -binary -outform DER -aes-256-gcm -aes256-wrap \
            -recip <(printf '%s\n' "${SUPPORT_RECIPIENT_CERT}") \
            -recip_kdf HKDF-SHA256 -recip_ukm 4F56535001 |
        cat > "${temporary}" || return 1
    # Only the recipient can authenticate the tag. Reject empty or incomplete
    # encodings here before publishing with an atomic, no-replace hard link.
    [[ -s "${temporary}" ]] || return 1
    openssl cms -cmsout -inform DER -noout -in "${temporary}" || return 1
    ln -T -- "${temporary}" "${destination}" || return 1
    [[ ! -L "${destination}" && "${temporary}" -ef "${destination}" ]] || return 1
    published=y
    rm -- "${temporary}" || return 1
    temporary=''
    rm -- "${archive}" || return 1
    trap - EXIT HUP INT TERM
    printf '%s\n' "${destination}"
)

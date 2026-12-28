echo_task() {
    printf '\n\033[1;34m────────────────────────────────────────\033[0m\n'
    printf '\033[1;34m%s\033[0m\n' "$*"
    printf '\033[1;34m────────────────────────────────────────\033[0m\n\n'
}

echo_error() {
    printf '\033[1;31m%s\033[0m\n' "$*"
}

clean() {
    echo_task 'Test down volumes'
    openvas-deployment --down-volumes
    rm -rf product
}

list() {
    echo_task "Show docker container for $1"
    openvas-deployment --ps
    echo_task "Show docker logs for $1"
    openvas-deployment --logs >/dev/null 2>&1
    echo_task "List product folder for $1"
    tree product
}

# Call before cleanup removes the workspace and its command log.
print_docker_command_log() {
    echo_task 'Show Docker command log'
    if [ -f 'product/log/docker/command.log' ]; then
        cat 'product/log/docker/command.log'
    fi
}

update_ingress_certs() {
    echo_task 'Test update ingress certs'
    openvas-deployment --update-ingress-certs --update-ingress-cert-redeploy \
        --ingress-server-cert ./test_ingress_server.crt \
        --ingress-server-key ./test_ingress_server.key
}

gen_certs_ingress() {
    openssl genrsa -out "test_ingress_server.key" 2048
    openssl req -new -x509 -key "test_ingress_server.key" -out "test_ingress_server.crt" -days 365 \
       -addext "basicConstraints=CA:FALSE" -addext "extendedKeyUsage=serverAuth" -addext "keyUsage=digitalSignature,keyEncipherment" \
       -subj "/CN=openvas-enterprise-container"
}

change_domain_name() {
    echo_task 'Test change domain name'
    openvas-deployment --change-domain-name --domain-name test2.test
}

change_ingress_listen_addr() {
    echo_task 'Test change ingress listen address'
    openvas-deployment --change-ingress-listen-addr --ingress-listen-addr 127.0.0.1
}

change_ingress_listen_addr_ipv6() {
    echo_task 'Test change ingress listen IPv6 address'
    openvas-deployment --change-ingress-listen-addr-ipv6 --ingress-listen-addr-ipv6 ::1
}

change_ingress_listen_port() {
    echo_task 'Test change ingress listen port'
    openvas-deployment --change-ingress-listen-port --ingress-listen-port 8443
}

change_domain_ip() {
    echo_task 'Test change domain ip'
    openvas-deployment --change-domain-ip --domain-ip 127.0.0.1
}

change_bridge_backends() {
    echo_task 'Test change bridge backends'
    openvas-deployment --change-bridge-backends-subnet-ipv4 --bridge-backends-subnet-ipv4 '100.104.99.128/26'
    openvas-deployment --change-bridge-backends-subnet-ipv6 --bridge-backends-subnet-ipv6 'fd7a:9133:4e82:3::/64'
}

change_bridge_ingress() {
    echo_task 'Test change bridge backends'
    openvas-deployment --change-bridge-ingress-subnet-ipv4 --bridge-ingress-subnet-ipv4 '100.104.89.128/26'
    openvas-deployment --change-bridge-ingress-subnet-ipv6 --bridge-ingress-subnet-ipv6 'fd7a:9138:4e82:3::/64'
}

list_versions() {
    echo_task 'Test list versions'
    openvas-deployment --list-versions
}

list_local_versions() {
    echo_task 'Test list local versions'
    openvas-deployment --list-local-versions
}

certinfo() {
    local key="$1"
    local cert="$2"

    echo_task 'Test cert info'

    openssl pkey -in "$key" -text -noout >/dev/null
    openssl x509 -in "$cert" -text -noout >/dev/null
}

support_pkg() {
    echo_task 'Test support pkg'

    local archive
    archive="$(openvas-deployment --support-pkg | tail -n 1)"
    tar -tvzf "${archive}"
}

support_pkg_encrypted() (
    echo_task 'Test encrypted support pkg'

    local tmp archive extracted deployment tools="${PWD}/support-keys"
    local cert_key derived_key
    if [ -n "${SUPPORT_OPENSSL_DIR:-}" ]; then
        export PATH="${SUPPORT_OPENSSL_DIR}:${PATH}"
        export OPENSSL_CONF="${SUPPORT_OPENSSL_DIR}/openssl.cnf"
    fi
    deployment="$(command -v openvas-deployment)"
    tmp="$(mktemp -d)"
    trap 'rm -rf -- "${tmp}"' EXIT
    ln -s "${PWD}/product" "${tmp}/product"
    cd "${tmp}" || exit 1

    if [ -n "${SUPPORT_KEY_DIR:-}" ]; then
        # Compare the supplied recipient with the installed build before export.
        ln -s "${SUPPORT_KEY_DIR}"/support.{key,pub,crt,sha256} .
        {
            printf "readonly SUPPORT_RECIPIENT_CERT='%s'\n" "$(< support.crt)"
            printf "readonly SUPPORT_RECIPIENT_SPKI_SHA256='%s'\n" "$(< support.sha256)"
        } > expected-recipient
        if ! sed -n '/^readonly SUPPORT_RECIPIENT_CERT=/,/^readonly SUPPORT_RECIPIENT_SPKI_SHA256=/p' \
            "${deployment}" | cmp -s - expected-recipient; then
            echo_error 'Support certificate or fingerprint differs from the installed build!'
            exit 1
        fi
    else
        # Pull requests use a temporary recipient and a private test copy.
        bash "${tools}/gen_support_keys.sh" > recipient.sh
        sed -e '/^readonly SUPPORT_RECIPIENT_CERT=/r recipient.sh' \
            -e '/^readonly SUPPORT_RECIPIENT_CERT=/,/^readonly SUPPORT_RECIPIENT_SPKI_SHA256=/d' \
            "${deployment}" > test-deployment
        deployment=./test-deployment
    fi

    cert_key="$(openssl x509 -in support.crt -pubkey -noout)"
    derived_key="$(openssl pkey -in support.key -pubout)"
    if [[ "${cert_key}" != "$(< support.pub)" || "${derived_key}" != "${cert_key}" ]]; then
        echo_error 'Support keys do not match the certificate!'
        exit 1
    fi

    archive="$(bash "${deployment}" --support-pkg --encrypt | tail -n 1)"
    if [[ "${archive}" != *.tar.gz.cms || ! -s "${archive}" || -e "${archive%.cms}" ]]; then
        echo_error 'Error creating encrypted support pkg!'
        exit 1
    fi

    echo_task 'Test encrypted support pkg extraction'
    extracted="$(bash "${tools}/extract_support_pkg.sh" "${archive}")"
    diff -qr product/log/support_package "${extracted}/support_package"
)

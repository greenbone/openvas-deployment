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

support_pkg_encrypted() {
    echo_task 'Test encrypted support pkg'

    local archive extracted
    archive="$(openvas-deployment --support-pkg --encrypt | tail -n 1)"
    [[ "${archive}" == *.tar.gz.cms ]]
    extracted="$(bash support-keys/extract_support_pkg.sh "${archive}")"
    ls -l "${extracted}"
    rm -rf -- "${extracted}"
}

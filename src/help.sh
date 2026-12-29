# =============================================================================
# show_help()
# =============================================================================
# Prints help text. 
show_help() {
    less << EOF
OpenVAS Deployment

Support for enterprise-container and security-intelligence

Requires Bash 5.1+. Deployment operations and --support-pkg require the
Docker CLI, Docker Compose 2.40.3+, ORAS, and a reachable Docker daemon.

Info:
  There are several examples further down.
  You can move up and down with arrow keys. Press q to quit.
  Deployment state is stored in ./product relative to the current directory.
  Run subsequent commands from the directory used for initialization.


Usage:
  $0 ACTION [OPTIONS]
  $0 --gui
  $0 -h | --help

Interactive menu:
  --gui                          Open the terminal menu (requires dialog).
                                 Use on its own from the deployment directory.


Actions:
  Use one action per invocation.

  --init                         Initialize deployment, certificates, and
                                 deployment settings

  --init-openvasd-tar            Initialize OCI client certificates from an
                                 OpenVASD deployment archive created with
                                  --create-openvasd-tar
                                 Only enterprise-container

  --change-admin-password        Change the gvmd administrator password
                                 Only enterprise-container

  --change-feed-sync-hour        Set the daily hour for scheduled feed
                                 synchronization (0-23) and restart it immediately
                                 Only enterprise-container

  --force-feed-sync              Restart feed synchronization immediately
                                 Only enterprise-container
                                 It still waits for gvmd and openvasd to finish processing.
                                 To trigger a new feed sync immediately, run the script with --run.

  --change-domain-name
                                 Change domain name for product

  --change-domain-ip
                                 Change domain ip for enterprise-container

  --change-bridge-ingress-subnet-ipv4
                                  Change the bridge ingress IPv4 subnet

  --change-bridge-ingress-subnet-ipv6
                                  Change the bridge ingress IPv6 subnet

  --change-bridge-backends-subnet-ipv4
                                  Change the bridge backends IPv4 subnet

  --change-bridge-backends-subnet-ipv6
                                  Change the bridge backends IPv6 subnet

  --change-bridge-vi-proxy-subnet-ipv4
                                   Change and persist the VI-proxy bridge IPv4
                                   subnet (used by security-intelligence)

  --change-bridge-vi-proxy-subnet-ipv6
                                   Change and persist the VI-proxy bridge IPv6
                                   subnet (used by security-intelligence)

  --change-ingress-listen-addr
                                 All products/modes; requires --ingress-listen-addr IPv4
  --change-ingress-listen-port
                                 All products/modes; requires --ingress-listen-port PORT
  --change-ingress-listen-addr-ipv6
                                 All products/modes; requires --ingress-listen-addr-ipv6 IPv6
                                 Persist only; apply separately with --run.
                                 Existing installs: --init adds missing files
                                 without overwriting nonempty settings.

  --change-agent-enable         Save agent enable flag (EC scan only)
                                 Requires --agent-enable true|false; apply with --run
                                 Retains data; requires selector-capable artifacts

  --change-gvm-api-enable       Save GVM API flag (EC scan only)
                                 Requires --gvm-api-enable true|false; apply with --run

  --change-gmp-sshd-enable
                                 Change and persist whether GMP SSHD is enabled
                                 Requires --gmp-sshd-enable BOOL

  --change-openvas-gmp-sshd-listen-addr
                                 Change and persist the GMP SSHD IPv4 listen address
                                 Requires --openvas-gmp-sshd-listen-addr IPv4

  --change-openvas-gmp-sshd-listen-addr-ipv6
                                 Change and persist the GMP SSHD IPv6 listen address
                                 Requires --openvas-gmp-sshd-listen-addr-ipv6 IPv6

  --change-openvas-gmp-sshd-listen-port
                                 Change and persist the GMP SSHD listen port
                                 Requires --openvas-gmp-sshd-listen-port PORT

  --change-logging-backend
                                 All products/modes: persist the logging backend
                                 Requires --logging-backend BACKEND

  --change-logging-backend-json-file-max-size
                                 All products/modes: persist JSON log rotation size
                                 Requires --logging-backend-json-file-max-size VALUE

  --change-logging-backend-json-file-max-file
                                 All products/modes: persist JSON rotation file count
                                 Requires --logging-backend-json-file-max-file VALUE

  --update                       Download and extract the latest product version

  --list-versions                List valid remote product versions
                                  Uses the selected product and stage, and the
                                  configured OCI client certificate and key

  --list-local-versions          List valid locally downloaded product versions

  --run                          Start or redeploy the configured deployment
                                 Uses the latest locally downloaded version;
                                 run --update first to download a new version

  --logs                         Show deployment logs
                                 Optional: --service-name

  --ps                           Show deployment status

  --support-pkg                  Export local deployment diagnostics
                                 Optional: --encrypt

  --down                         Stop the deployment

  --down-volumes                 Stop the deployment and remove volumes

  --update-ingress-certs         Replace ingress TLS certificate and key

  --update-ingress-agent-control-certs
                                 Replace ingress Agent Control TLS certificate and key
                                 Only enterprise-container

  --create-openvasd-certs        Create TLS certificates for an OpenVASD scanner
                                 Only enterprise-container

  --create-openvasd-cert-tar     Create an OpenVASD certificate archive
                                 Only enterprise-container

  --create-openvasd-tar          Create an OpenVASD deployment archive
                                 Only enterprise-container

  --get-openvasds                List OpenVASD scanners registered in gvmd
                                 Only enterprise-container

  --add-openvasd                 Register an OpenVASD scanner in gvmd
                                 Only enterprise-container

  --del-openvasd                 Remove an OpenVASD scanner from gvmd
                                 Only enterprise-container


Deployment options:
  --product PRODUCT              Product to deploy:
                                   enterprise-container | security-intelligence

  --version VERSION              Select an artifact version using strict SemVer
                                   2.0.0 (optional lowercase "v" prefix accepted)
                                   Omitted: select the latest available version
                                   Explicit unavailable versions fail

  --domain-name NAME             Domain name for the deployment
                                  Required for --init with security-intelligence
                                  or enterprise-container scan mode
                                  Also used by --change-domain-name (OSI, or
                                  enterprise-container scan deployment)

  --domain-ip IP                 Domain IP for the deployment
                                  Required for --init in enterprise-container
                                  scan mode (including agent support)
                                  Also used by --change-domain-ip (enterprise-
                                  container scan deployment only)

  --bridge-ingress-subnet-ipv4 CIDR
                                  IPv4 subnet for the bridge ingress network

  --bridge-ingress-subnet-ipv6 CIDR
                                  IPv6 subnet for the bridge ingress network

  --bridge-backends-subnet-ipv4 CIDR
                                  IPv4 subnet for the bridge backends network

  --bridge-backends-subnet-ipv6 CIDR
                                  IPv6 subnet for the bridge backends network

  --bridge-vi-proxy-subnet-ipv4 CIDR
                                   IPv4 subnet for the VI-proxy bridge network
                                   Used by security-intelligence.

  --bridge-vi-proxy-subnet-ipv6 CIDR
                                   IPv6 subnet for the VI-proxy bridge network
                                   Used by security-intelligence.

  --metafeed-cert FILE           Metafeed client certificate
                                 Only security-intelligence

  --metafeed-key FILE            Metafeed client private key
                                 Only security-intelligence

  --deployment-mode MODE         Deployment mode:
                                   scan | openvasd
                                 Default: ${DEPLOYMENT_MODE}
                                 Only enterprise-container

  --openvasd-client-ca FILE      OpenVASD client CA certificate used for
                                 --init --deployment-mode openvasd
                                 Only enterprise-container

  --openvasd-server-cert FILE    OpenVASD server certificate used for
                                 --init --deployment-mode openvasd
                                 Only enterprise-container

  --openvasd-server-key FILE     OpenVASD server private key used for
                                 --init --deployment-mode openvasd
                                 Only enterprise-container

  --logging-backend BACKEND      Logging backend: default | json | journald
                                 Default: default
                                 Use with --init or the matching change action
                                 All products/modes; compatible Compose artifact required
                                 --init preserves existing nonempty settings
                                 Missing logging settings require explicit --init

  --ingress-listen-addr IPv4     All products/modes: IPv4 literal; default: 0.0.0.0
  --ingress-listen-port PORT     All products/modes: canonical decimal port 1–65535;
                                 default: 443
  --ingress-listen-addr-ipv6 IPv6
                                 All products/modes: IPv6 literal; default: ::
                                 Use with --init or corresponding change mode.

  --agent-enable                 Enable agents: true | false
                                 Default: true
                                 Use with --init or the matching change action
                                 Only enterprise-container scan

  --gvm-api-enable               Enable GVM API : true | false
                                 Default: true
                                 Use with --init or the matching change action
                                 Only enterprise-container scan

  --gmp-sshd-enable              Enable GMP SSHD: true | false
                                 Default: true
                                 Use with --init or the matching change action
                                 Only enterprise-container scan

  --openvas-gmp-sshd-listen-addr IPv4
                                 GMP SSHD IPv4 listen address (IPv4 literal)
                                 Default: 0.0.0.0
                                 Use with --init or the matching change action
                                 Only enterprise-container scan

  --openvas-gmp-sshd-listen-addr-ipv6 IPv6
                                 GMP SSHD IPv6 listen address (IPv6 literal)
                                 Default: ::
                                 Use with --init or the matching change action
                                 Only enterprise-container scan

  --openvas-gmp-sshd-listen-port PORT
                                 GMP SSHD listen port
                                 Default: 2222
                                 Use with --init or the matching change action
                                 Only enterprise-container scan

  --logging-backend-json-file-max-size VALUE
                                 All products/modes: rotation size, applies to json
                                 Default: 50m
                                 Use with --init or the matching change action
                                 --init preserves existing nonempty settings

  --logging-backend-json-file-max-file VALUE
                                 All products/modes: rotation count, applies to json
                                 Default: 3
                                 Use with --init or the matching change action
                                 --init preserves existing nonempty settings

  --feed-mode MODE               Feed mode:
                                   volume | service
                                 Default: ${FEED_MODE}
                                 Only enterprise-container

  --feed-key FILE                Feed key file used with volume or service mode
                                 Filename must end in .Base64 (case-sensitive)
                                 Only enterprise-container

  --feed-path PATH               Host feed directory used with mount mode
                                 Mount mode is currently not supported
                                 Only enterprise-container

  --feed-sync-hour HOUR          Scheduled feed synchronization hour (0-23)
                                 Default: ${GREENBONE_FEED_SYNC_JOB_HOUR}
                                 Only enterprise-container

  --feed-sync-force-no-log       Skip the prompt to follow feed-sync logs with
                                 --force-feed-sync or --change-feed-sync-hour
                                 Only enterprise-container

  --ccert-mode MODE              Client certificate mode:
                                   ca | cert
                                 Default: ${CCERT_MODE}
                                 Only enterprise-container

  --ccert-path PATH              Host client certificate directory used with
                                  mount mode
                                 Mount mode is currently not supported
                                 Only enterprise-container

  --skip-init-if-exist           Exit with status 0 if already initialized
                                  Deprecated!


Log options:
  --service-name SERVICE         Restrict --logs to one Docker Compose service

  --encrypt                      Only with --support-pkg, off by default.


Administrator options:
  --admin-password PASSWORD      Administrator password used during
                                 initialization or password changes
                                 Only enterprise-container


OCI client certificate options:
  --license-file FILE            License file containing OCI registry
                                 client certificate and key
                                 Filename must end in .toml (case-sensitive)
                                 [license] product must equal
                                 "OPENVAS Enterprise Container" for
                                 enterprise-container, or contain
                                 "OPENVAS Security Intelligence" for
                                 security-intelligence (case-sensitive)

  --oci-client-cert FILE         OCI registry client certificate

  --oci-client-key FILE          OCI registry client private key

  --init-docker-oci              Install OCI credentials into dockerd using sudo

  --skip-docker-oci              Do not install OCI credentials automatically,
                                 print required commands instead


Ingress certificate options:
  --ingress-server-cert FILE     Ingress server certificate

  --ingress-server-key FILE      Ingress server private key

  --ingress-agent-control-cert FILE
                                 Agent-control server certificate

  --ingress-agent-control-key FILE
                                 Agent-control server private key,
                                 an EC private key is required!

  During --init, existing certificate pairs are preserved unless replacement
  files are supplied. Missing pairs are generated separately as self-signed
  EC certificates valid for 365 days.

  --update-ingress-cert-redeploy
                                 Redeploy after updating ingress certificates

  --skip-update-ingress-cert-redeploy
                                 Do not redeploy after updating ingress
                                 certificates


OpenVASD options:
  --cn-openvasd NAME             OpenVASD common name and scanner hostname

  --openvasd-port PORT           OpenVASD scanner or exposed host port
                                 Deployment default: 443
                                 Required explicitly with --add-openvasd

  --openvasd-uuid UUID           Scanner UUID returned by --get-openvasds

  --openvasd-tar-with-images     Include Docker images in OpenVASD archive
                                 Default: disabled

  --openvasd-load-images-from-tar
                                 Load packaged Docker images before deployment
                                 Default: disabled


Development options:
  --dev                          Use development stage URL prefix:
                                 -dev/dev

  --integration                  Use development stage URL prefix:
                                 -dev/integration

  --testing                      Use development stage URL prefix:
                                 -dev/testing

  --staging                      Use development stage URL prefix:
                                 -dev/staging


Help:
  -h, --help                     Show this help message


Examples:

Initialize a security-intelligence deployment:
  $0 --init \\
    --product security-intelligence \\
    --license-file license.toml \\
    --domain-name osi.example.com

Initialize an enterprise-container scan deployment:
  $0 --init \\
    --product enterprise-container \\
    --license-file license.toml \\
    --feed-key /path/to/prod-feed.Base64 \\
    --domain-name oec.example.com \\
    --domain-ip IP

Initialize an enterprise-container scan deployment with a predefined administrator password:
  $0 --init \\
    --product enterprise-container \\
    --admin-password 'secure-password' \\
    --license-file license.toml \\
    --feed-key /path/to/prod-feed.Base64 \\
    --domain-name oec.example.com \\
    --domain-ip IP

Initialize an enterprise-container deployment with scheduled feed synchronization:
  $0 --init \\
    --product enterprise-container \\
    --feed-sync-hour 3 \\
    --license-file license.toml \\
    --feed-key /path/to/prod-feed.Base64 \\
    --domain-name oec.example.com \\
    --domain-ip IP

Initialize an enterprise-container with separate ingress and agent-control certificates:
  $0 --init \\
    --product enterprise-container \\
    --license-file license.toml \\
    --feed-key /path/to/prod-feed.Base64 \\
    --ingress-server-cert /path/to/ingress.crt \\
    --ingress-server-key /path/to/ingress.key \\
    --ingress-agent-control-cert /path/to/agent-control.crt \\
    --ingress-agent-control-key /path/to/agent-control.key \\
    --domain-name oec.example.com \\
    --domain-ip IP

Update and start the deployment:
  $0 --update
  $0 --run

Select an artifact version:
  $0 --update --version 1.2.3
  $0 --run --version v1.2.3

List remote and local versions:
  $0 --list-versions --product enterprise-container
  $0 --list-versions --product enterprise-container --staging
  $0 --list-local-versions --product enterprise-container


Change the gvmd administrator password:
  $0 --change-admin-password --admin-password 'new-secure-password'


Change the scheduled feed synchronization hour:
  $0 --change-feed-sync-hour --feed-sync-hour 4


Change the domain name and redeploy (initialized deployment required):
  $0 --change-domain-name --domain-name new.example.com

Change the enterprise-container scan domain IP and redeploy:
  $0 --change-domain-ip --domain-ip IP

Change and persist a VI-proxy bridge subnet for security-intelligence, then
apply it in a separate invocation:
  $0 --change-bridge-vi-proxy-subnet-ipv4 --bridge-vi-proxy-subnet-ipv4 CIDR
  $0 --run

Persist logging for any product/mode (creates an absent target setting).
Use --init to add missing common settings; apply separately with --run:
  $0 --change-logging-backend --logging-backend json
  $0 --run

Restart feed synchronization immediately:
  $0 --force-feed-sync


Show logs and status:
  $0 --logs
  $0 --logs --service-name SERVICE
  $0 --ps


Export a support package from an initialized workspace with a downloaded version:
  $0 --support-pkg

Export for the embedded support recipient (provision and rebuild first):
  $0 --support-pkg --encrypt


Stop the deployment:
  $0 --down


Restart the deployment:
  $0 --run


Stop deployment and remove Docker volumes:
  $0 --down-volumes


Update ingress certificates:
  $0 --update-ingress-certs \\
     --ingress-server-cert ./ingress.crt \\
     --ingress-server-key ./ingress.key


External OpenVASD sensor setup:

Option 1:

Create OpenVASD certificates:
  $0 --create-openvasd-certs --cn-openvasd sensor.example.com
  $0 --create-openvasd-cert-tar --cn-openvasd sensor.example.com

Copy the following files to the new host:
  - $0
  - ./sensor-example-com.tar
  - your feed key
  - your oci client certs


Initialize the remote OpenVASD deployment:
  $0 --init --deployment-mode openvasd \\
    --product enterprise-container \\
    --cn-openvasd sensor.example.com \\
    --license-file license.toml \\
    --feed-key key.Base64 \\
    --openvasd-server-cert server.crt \\
    --openvasd-server-key server.key \\
    --openvasd-client-ca ca.crt


Update and start the OpenVASD deployment:
  $0 --update
  $0 --run

Register an OpenVASD scanner:
  $0 --add-openvasd --cn-openvasd sensor.example.com --openvasd-port 443

Option 2:

Create OpenVASD certificates:
  $0 --create-openvasd-certs --cn-openvasd sensor.example.com


Create an OpenVASD deployment archive:
  $0 --create-openvasd-tar \\
     --cn-openvasd sensor.example.com \\
     --openvasd-tar-with-images

Create an OpenVASD deployment archive using a selected artifact:
  $0 --create-openvasd-tar \\
     --cn-openvasd sensor.example.com \\
     --version 1.2.3

--version selects the artifact included in the archive; it does not create an
archive by itself. Use --create-openvasd-tar to create the archive.


Install Docker OCI credentials from an extracted archive on the sensor host:
  $0 --init-openvasd-tar --init-docker-oci


Run an extracted OpenVASD archive on your OpenVASD sensor node/host:
  $0 --run --openvasd-load-images-from-tar


Run an extracted OpenVASD archive with a custom host port:
  $0 --run --openvasd-load-images-from-tar --openvasd-port PORT


Register an OpenVASD scanner:
  $0 --add-openvasd --cn-openvasd sensor.example.com --openvasd-port 443


List or remove registered OpenVASD scanners:
  $0 --get-openvasds

  $0 --del-openvasd --openvasd-uuid UUID


For CI workflows:
  Use --skip-init-if-exist with --skip-docker-oci or --init-docker-oci.


Support:
  https://www.greenbone.net/support/
EOF

    exit 0
}

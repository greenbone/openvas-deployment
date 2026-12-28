# openvas-deployment

Deployment utility for the Greenbone OpenVAS Enterprise Container and OpenVAS Security Intelligence.

This script is intended for demonstration purposes until the standard deployment tooling supports this product.
The utility initializes, updates, starts, stops, and manages an enterprise-container or security-intelligence deployment. It also supports feed synchronization, TLS certificate management, administrator password changes, deployment logs and status, and OpenVASD scanner registration.

> [!IMPORTANT]
> - After upgrading, please run --init again.
> - Requires Docker Compose version 2.40.3 or higher.
> - Requires Bash version 5.1 or higher.
> - Requires the IPv6 stack to be enabled.
> - /proc/sys/net/ipv6/bindv6only must be set to 0 to enable dual-stack operation by default.

> [!IMPORTANT]
> - OEC:
>   - ARM64 is not supported yet.
>   - Should have 16 GB of free RAM and 8 CPU cores.
>   - After deployment, check https://localhost/feed-status (adjust hostname if needed) and wait until the Status field shows Current.
>   - A forced feed sync still waits for gvmd and openvasd to finish processing. To trigger a new feed sync immediately, run the script with --run.
> - OSI:
>   - ARM64 is not supported yet.
>   - Should have 16 GB of free RAM and 8 CPU cores.
>   - OSI requires an accurate system clock. Verify the current system time with `date` and ensure that NTP synchronization is enabled, for example with `systemd-timesyncd`.
>   - OSI requires openvas-deployment version >= 0.0.8-rc1.

> [!IMPORTANT]
> - Starting with `openvas-deployment` version 0.0.8:
>   - On `--init` with product enterprise-container `--domain-name DOMAIN` and `--domain-ip IP` must be set. These options are not required for versions earlier than 0.0.8.
> - Requires OEC v0.11.0(not released) or higher for the following features:
>   - Support for OpenVAS Enterprise Container Agent component.
>   - Support for OpenVAS GMP-SSHD
>   - Support for Logging Backend
> - If you change the default IPv6 bridge addresses, use only ULA IPv6 addresses for internal container-to-container communication. Do not use other IPv6 address types. Not all containers have IPv6 listeners enabled, so IPv6 connectivity is not guaranteed for every container or service.

## Table of contents

- [Installation](#installation)
- [Download](#download)
- [Quick start](#quick-start)
- [Actions](#actions)
- [Deployment options](#deployment-options)
- [Log options](#log-options)
- [Support package](#support-package)
- [Administrator options](#administrator-options)
- [OCI client certificate options](#oci-client-certificate-options)
- [Ingress certificate options](#ingress-certificate-options)
- [OpenVASD options](#openvasd-options)
- [Development options](#development-options)
- [Product versions](#product-versions)
- [Examples](#examples)
- [Security considerations](#security-considerations)
- [Troubleshooting](#troubleshooting)
- [Support](#support)

## Installation

The utility requires Bash, OpenSSL, `tar`, `curl`, `less`, `awk`, and standard core utilities such as `install`, `grep`, `sed`, `sort`, `base64`, and `chmod`. Deployment operations and `--support-pkg` require ORAS, the Docker CLI, Docker Compose 2.40.3 or newer, and a reachable Docker daemon. The release archive also requires `zstd`/`unzstd` for extraction.

The deployment state is stored in `./product` relative to the directory from which `openvas-deployment` is run. Run subsequent `--update`, `--run`, `--logs`, `--ps`, `--support-pkg`, `--down`, and management commands from the same directory used for `--init`.

## Download

**[Releases](https://github.com/greenbone/openvas-deployment/releases)**

```bash
unzstd openvas-deployment.zst
chmod +x openvas-deployment
openvas-deployment --help
```

The help output is displayed in a pager. Use the arrow keys to move through it and press `q` to quit.

To build the executable from a source checkout:

```bash
make
./openvas-deployment --help
```

## Quick start

Initialize an enterprise-container scan deployment:

```bash
openvas-deployment --init \
  --product enterprise-container \
  --license-file license.toml \
  --feed-key /path/to/prod-feed.Base64 \
  --domain-name oec.example.com \
  --domain-ip IP
```

Or initialize a security-intelligence deployment:

```bash
openvas-deployment --init \
  --product security-intelligence \
  --license-file license.toml \
  --domain-name osi.example.com
```

After initialization, the selected product and its settings are read from `./product`, so `--product` does not need to be repeated for later commands when they are run from the same directory.

Download the latest product version:

```bash
openvas-deployment --update
```

Start or redeploy the configured deployment:

```bash
openvas-deployment --run
```

`--run` uses the latest locally downloaded product version. Run `--update` before the first deployment and whenever a newer product version should be downloaded.

Check the deployment status:

```bash
openvas-deployment --ps
```

View deployment logs:

```bash
openvas-deployment --logs
```

Stop the deployment:

```bash
openvas-deployment --down
```

> [!WARNING]
> `--down-volumes` stops the deployment and removes its Docker volumes. This can permanently delete persistent deployment data.


## Actions

Use one action per invocation.

| Action                    | Description                                                                                |
| ------------------------- | ------------------------------------------------------------------------------------------ |
| `--init`                  | Initialize the deployment, certificates, secrets, and deployment settings under `./product`. If `./product` already exists, confirmation is requested unless `--skip-init-if-exist` is used. |
| `--init-openvasd-tar`     | Install Docker OCI client credentials for an extracted OpenVASD deployment archive.        |
| `--create-openvasd-cert-tar` | Create an OpenVASD certificate archive in the current directory. Requires `--cn-openvasd`. Only enterprise-container. |
| `--change-admin-password` | Change the `gvmd` administrator password. Requires `--admin-password` and a running enterprise-container scan deployment. Only enterprise-container. |
| `--change-feed-sync-hour` | Change the daily scheduled feed synchronization hour and immediately restart feed synchronization. Requires `--feed-sync-hour`. Only enterprise-container. |
| `--change-domain-name` | Change the domain name setting and deploy. Requires `--domain-name`. |
| `--change-domain-ip` | Change the domain IP setting and deploy. Requires `--domain-ip`. Only enterprise-container |
| `--change-bridge-ingress-subnet-ipv4` | Save the selected product's ingress bridge IPv4 subnet; requires `--bridge-ingress-subnet-ipv4`. Run `--run` to apply. |
| `--change-bridge-ingress-subnet-ipv6` | Save the selected product's ingress bridge IPv6 subnet; requires `--bridge-ingress-subnet-ipv6`. Run `--run` to apply. |
| `--change-bridge-backends-subnet-ipv4` | Save the selected product's backends bridge IPv4 subnet; requires `--bridge-backends-subnet-ipv4`. Run `--run` to apply. |
| `--change-bridge-backends-subnet-ipv6` | Save the selected product's backends bridge IPv6 subnet; requires `--bridge-backends-subnet-ipv6`. Run `--run` to apply. |
| `--change-bridge-vi-proxy-subnet-ipv4` | Save the VI-proxy IPv4 subnet; requires `--bridge-vi-proxy-subnet-ipv4`. Only security-intelligence, run `--run` to apply. |
| `--change-bridge-vi-proxy-subnet-ipv6` | Save the VI-proxy IPv6 subnet; requires `--bridge-vi-proxy-subnet-ipv6`. Only security-intelligence, run `--run` to apply. |
| `--change-ingress-listen-addr` | All products/modes: persist IPv4; requires `--ingress-listen-addr`. Apply separately with `--run`. |
| `--change-ingress-listen-port` | All products/modes: persist port; requires `--ingress-listen-port`. Apply separately with `--run`. |
| `--change-ingress-listen-addr-ipv6` | All products/modes: persist IPv6; requires `--ingress-listen-addr-ipv6`. Apply separately with `--run`. |
| `--change-agent-enable` | EC scan only, save the agent flag; requires `--agent-enable` with `true` or `false`. Apply separately with `--run`. |
| `--change-gvm-api-enable` | EC scan only, save the GVM API flag; requires `--gvm-api-enable` with `true` or `false`. Apply separately with `--run`. |
| `--change-gmp-sshd-enable` | Save whether GMP SSHD is enabled; requires `--gmp-sshd-enable`. |
| `--change-openvas-gmp-sshd-listen-addr` | Save the GMP SSHD IPv4 listen address; requires `--openvas-gmp-sshd-listen-addr`. |
| `--change-openvas-gmp-sshd-listen-addr-ipv6` | Save the GMP SSHD IPv6 listen address; requires `--openvas-gmp-sshd-listen-addr-ipv6`. |
| `--change-openvas-gmp-sshd-listen-port` | Save the GMP SSHD listen port; requires `--openvas-gmp-sshd-listen-port`. |
| `--change-logging-backend` | Save the logging backend; requires `--logging-backend`. |
| `--change-logging-backend-json-file-max-size` | Save the JSON log rotation size; requires `--logging-backend-json-file-max-size`. |
| `--change-logging-backend-json-file-max-file` | Save the JSON log rotation file count; requires `--logging-backend-json-file-max-file`. |
| `--force-feed-sync`       | Restart feed synchronization immediately. Only enterprise-container. It still waits for gvmd and openvasd to finish processing. To trigger a new feed sync immediately, run the script with --run. |
| `--update`                | Download and extract the latest product version from the configured OCI registry. If the latest version is already present locally, no download is performed. |
| `--run`                   | Start or redeploy the configured deployment using the latest locally downloaded product version. |
| `--logs`                  | Show deployment logs. Optionally restrict the output to one service with `--service-name`. |
| `--ps`                    | Show the deployment status, including stopped containers.                                  |
| `--support-pkg`           | Export deployment diagnostics to a local support archive. Optional: [`--encrypt`](#optional-encrypted-support-package) with a provisioned build. |
| `--down`                  | Stop the deployment.                                                                       |
| `--down-volumes`          | Stop the deployment and remove its Docker volumes and orphaned containers.                 |
| `--update-ingress-certs`  | Replace the ingress TLS certificate and private key. Requires both ingress certificate options. |
| `--update-ingress-agent-control-certs`  | Replace the ingress Agent Control TLS certificate and private key. Requires both ingress certificate options. It is strongly advised not to use your own keys! Only enterprise-container. |
| `--create-openvasd-certs` | Create TLS certificates for an OpenVASD scanner using the enterprise-container scan CA. Requires `--cn-openvasd`. Only enterprise-container. |
| `--create-openvasd-tar`   | Create a portable OpenVASD deployment archive in the current directory. Requires `--cn-openvasd`. Only enterprise-container. |
| `--get-openvasds`         | List OpenVASD scanners registered in `gvmd`. Requires the enterprise-container scan `gvmd` container to be running. Only enterprise-container. |
| `--add-openvasd`          | Register an OpenVASD scanner in `gvmd`. Requires `--cn-openvasd`, `--openvasd-port`, and a reachable ready scanner. Only enterprise-container. |
| `--del-openvasd`          | Remove an OpenVASD scanner from `gvmd`. Requires `--openvasd-uuid`. Only enterprise-container. |
| `-h`, `--help`            | Display the command-line help.                                                             |

## Deployment options

| Option                   | Description                                                                  |
| ------------------------ | ---------------------------------------------------------------------------- |
| `--product PRODUCT`       | Product to deploy: `enterprise-container` or `security-intelligence`. Required for `--init`; stored in `./product/PRODUCT` for later commands. |
| `--version VERSION`       | Select an artifact version using strict SemVer 2.0.0, with an optional lowercase `v` prefix. Omitted selects the latest; an explicit unavailable version fails. Accepted and ignored by non-artifact actions. |
| `--domain-name NAME`      | Domain name for initialization and `--change-domain-name`. |
| `--domain-ip IP`          | IPv4 or IPv6 address literal for initialization and `--change-domain-ip`. |
| `--bridge-ingress-subnet-ipv4 CIDR` | Ingress bridge IPv4 subnet. Defaults: enterprise-container `100.104.0.0/26`; security-intelligence `100.104.1.0/26`. Use with `--init` or the matching `--change-bridge-ingress-subnet-ipv4` action. |
| `--bridge-ingress-subnet-ipv6 CIDR` | Ingress bridge IPv6 subnet. Defaults: enterprise-container `fd7a:91c3:4e82:1::/64`; security-intelligence `fd7a:91c3:4e83:1::/64`. Use with `--init` or the matching `--change-bridge-ingress-subnet-ipv6` action. |
| `--bridge-backends-subnet-ipv4 CIDR` | Backends bridge IPv4 subnet. Defaults: enterprise-container `100.104.0.64/26`; security-intelligence `100.104.1.64/26`. Use with `--init` or the matching `--change-bridge-backends-subnet-ipv4` action. |
| `--bridge-backends-subnet-ipv6 CIDR` | Backends bridge IPv6 subnet. Defaults: enterprise-container `fd7a:91c3:4e82:2::/64`; security-intelligence `fd7a:91c3:4e83:2::/64`. Use with `--init` or the matching `--change-bridge-backends-subnet-ipv6` action. |
| `--bridge-vi-proxy-subnet-ipv4 CIDR` | VI-proxy bridge IPv4 subnet. Default: `100.104.1.128/26`. Only security-intelligence. Use with `--init` or the matching `--change-bridge-vi-proxy-subnet-ipv4` action. |
| `--bridge-vi-proxy-subnet-ipv6 CIDR` | VI-proxy bridge IPv6 subnet. Default: `fd7a:91c3:4e83:3::/64`. Only security-intelligence. Use with `--init` or the matching `--change-bridge-vi-proxy-subnet-ipv6` action. |
| `--metafeed-cert FILE`    | Optional metafeed client certificate for security-intelligence. If omitted or missing, initialization continues with a warning. |
| `--metafeed-key FILE`     | Optional metafeed client private key for security-intelligence. If omitted or missing, initialization continues with a warning. |
| `--deployment-mode MODE` | Enterprise-container deployment mode: `scan` or `openvasd`. Default: `scan`. |
| `--logging-backend BACKEND` | All products/modes: `default`, `json`, or `journald`. Default: `default`. Requires a compatible downloaded Compose artifact. Use with `--init` or `--change-logging-backend`. Initialization preserves existing nonempty values. |
| `--ingress-listen-addr IPv4` | All products/modes: IPv4 literal, default `0.0.0.0`. Use with `--init` or `--change-ingress-listen-addr`. Existing installs of either product (including EC scan/openvasd) must run non-overwriting `--init` to add required ingress files; loading does not supply defaults. |
| `--ingress-listen-port PORT` | All products/modes: canonical decimal 1–65535, default `443`. Use with `--init` or `--change-ingress-listen-port`. |
| `--ingress-listen-addr-ipv6 IPv6` | All products/modes: IPv6 literal, default `::`. Use with `--init` or `--change-ingress-listen-addr-ipv6`. |
| `--agent-enable` | EC scan only, literal `true` or `false`. Use with `--init` or `--change-agent-enable`. |
| `--gvm-api-enable` | EC scan only, literal `true` or `false`. Omitted or empty at init defaults to `true`. Use with `--init` or `--change-gvm-api-enable`. |
| `--gmp-sshd-enable` | EC scan only, literal `true` or `false`. Default: `true`. Use with `--init` or `--change-gmp-sshd-enable`. |
| `--openvas-gmp-sshd-listen-addr IPv4` | EC scan only: IPv4 literal. Default: `0.0.0.0`. Use with `--init` or `--change-openvas-gmp-sshd-listen-addr`. |
| `--openvas-gmp-sshd-listen-addr-ipv6 IPv6` | EC scan only: IPv6 literal. Default: `::`. Use with `--init` or `--change-openvas-gmp-sshd-listen-addr-ipv6`. |
| `--openvas-gmp-sshd-listen-port PORT` | EC scan only: Default: `2222`. Use with `--init` or `--change-openvas-gmp-sshd-listen-port`. |
| `--logging-backend-json-file-max-size VALUE` | All products/modes: rotation size, applies to `json`. Default: `50m`. Use with `--init` or `--change-logging-backend-json-file-max-size`. During `--init`, existing nonempty settings are preserved. |
| `--logging-backend-json-file-max-file VALUE` | All products/modes: rotation file count, applies to `json`. Default: `3`. Use with `--init` or `--change-logging-backend-json-file-max-file`. During `--init`, existing nonempty settings are preserved. |
| `--openvasd-client-ca FILE` | OpenVASD client CA certificate required for `--init --deployment-mode openvasd`. Only enterprise-container. |
| `--openvasd-server-cert FILE` | OpenVASD server certificate required for `--init --deployment-mode openvasd`. Only enterprise-container. |
| `--openvasd-server-key FILE` | OpenVASD server private key required for `--init --deployment-mode openvasd`. Only enterprise-container. |
| `--feed-mode MODE`       | Feed mode: `volume` or `service`. Default: `volume`. Only enterprise-container. |
| `--feed-key FILE`        | Feed key filename must end in `.Base64` (case-sensitive). Required for enterprise-container initialization. Base64-encoded contents are decoded before storage; otherwise the contents are copied as-is. |
| `--feed-path PATH`       | Host feed directory for feed mode `mount`. The `mount` mode is currently not supported. Only enterprise-container. |
| `--feed-sync-hour HOUR`  | Daily scheduled feed synchronization hour from `0` to `23`. Default: `3`. Only enterprise-container. |
| `--ccert-mode MODE`      | Client certificate mode: `ca` or `cert`. Default: `ca`. Only enterprise-container. |
| `--ccert-path PATH`      | Host client-certificate directory for client certificate mode `mount`. The `mount` mode is currently not supported. Only enterprise-container. |
| `--feed-sync-force-no-log` | With `--force-feed-sync` or `--change-feed-sync-hour`, do not prompt to follow the `feed-sync` service logs. Only enterprise-container. |

The active runtime defaults are shown by:

```bash
openvas-deployment --help
```

## Log options

| Option                   | Description                                                   |
| ------------------------ | ------------------------------------------------------------- |
| `--service-name SERVICE` | Restrict `--logs` output to the specified Docker Compose service. |

Show all deployment logs:

```bash
openvas-deployment --logs
```

Show logs for one service:

```bash
openvas-deployment --logs \
  --service-name SERVICE
```

## Support package

Run this from an initialized workspace with a downloaded deployment:

```bash
openvas-deployment --support-pkg
```

This invocation uses the configured product's latest locally downloaded artifact. It collects container diagnostics with Compose from that artifact directory, using the same deployment settings as `--run`. Network diagnostics include only networks whose `com.docker.compose.project` label matches the selected product name; networks with other project labels are not included.

If the shared requirements check or initial `docker info` fails, the command exits without changing staged diagnostics or creating an archive. After those checks, Docker probes are best effort: later failures, including Compose errors or a daemon disconnect, can leave partial diagnostics and probe errors in the archive.

After preflight, the command removes and recreates `product/log/support_package/` with mode `0700`, then collects diagnostics there and leaves them in place. The archive includes all of `product/log/`, including any existing Docker command log and unrelated logs. Other log files are not changed, and symlinks are stored without following them. On success, the command prints the absolute path to `support-<UTC-timestamp>.tar.gz` in the directory where you invoked it. The archive is created with mode `0600`.

**Review the entire archive before sharing it.** Container inspection output and any included logs can contain credentials or other sensitive data.

### Optional encrypted support package

Encryption is **off by default**. Only use this option with a build provisioned for the intended support recipient:

```bash
openvas-deployment --support-pkg --encrypt
```

To provision a different recipient, run `bash /path/to/openvas-deployment/support-keys/gen_support_keys.sh` from an empty directory outside the repository. It writes `support.key`, `support.pub`, `support.crt` and `support.sha256` there. Keep the unencrypted private key `support.key` with the support recipient for decryption.

Replace the `SUPPORT_RECIPIENT_CERT` and `SUPPORT_RECIPIENT_SPKI_SHA256` assignments in `src/support_encryption.sh` with the script's printed output, then run `make` in the repository. Keep the previous private key to decrypt packages created for the previous recipient.

### Extract a support package

Run the standalone extractor from the directory where you want the logs. For encrypted packages, keep the matching `support.key` in that directory.

```bash
bash /path/to/openvas-deployment/support-keys/extract_support_pkg.sh support-20261228T120000Z.tar.gz.cms
```

The script also accepts plain `.tar.gz` packages without a key. Both formats extract to `./support-20261228T120000Z/` in this example. The script keeps the original package and refuses to overwrite an existing directory.

### Test support package encryption in CI

The full EC and OSI pull request tests generate temporary recipients. To test the embedded recipient, create a GitHub environment named `support-regression`, restrict deployments to the default branch and require reviewer approval. Add the complete contents of each file as an environment secret. Keep the private key out of repository-wide secrets.

| Environment secret | File |
| --- | --- |
| `SUPPORT_PRIVATE_KEY` | `support.key` |
| `SUPPORT_PUBLIC_KEY` | `support.pub` |
| `SUPPORT_CERT` | `support.crt` |
| `SUPPORT_SHA256` | `support.sha256` |

Run **Actions → CI → Run workflow** on the default branch. Use clean, isolated self-hosted runners for these jobs. CI mounts the four files read-only and removes them after the run. Both Debian 13 tests check the keys, certificate and fingerprint against the installed build, decrypt the package and compare the extracted diagnostics with the originals.

## Administrator options

| Option                      | Description                                                                          |
| --------------------------- | ------------------------------------------------------------------------------------ |
| `--admin-password PASSWORD` | Administrator password used during enterprise-container scan initialization or with `--change-admin-password`. If omitted during initialization, a random 32-character alphanumeric password is generated and printed. |

Avoid exposing passwords in shell history. Where practical, use an interactive shell with history disabled temporarily or another protected invocation mechanism.

## OCI client certificate options

| Option                   | Description                                                                        |
| ------------------------ | ---------------------------------------------------------------------------------- |
| `--license-file FILE`    | License filename must end in `.toml` (case-sensitive). Contains the OCI registry client certificate and private key. With `--init`, this is used instead of separate OCI certificate and key files. |
| `--oci-client-cert FILE` | OCI registry client certificate. Required with `--init` when `--license-file` is not used. |
| `--oci-client-key FILE`  | OCI registry client private key. Required with `--init` when `--license-file` is not used. |
| `--init-docker-oci`      | Install OCI credentials into `/etc/docker/certs.d/packages.greenbone.net` using `sudo`. |
| `--skip-docker-oci`      | Do not install OCI credentials automatically; print the required root commands instead. |

The OCI credentials can be supplied either through a license file or as separate certificate and key files. If neither `--init-docker-oci` nor `--skip-docker-oci` is supplied during initialization, the utility asks whether to install the Docker OCI credentials with `sudo`.

Protect private keys and license files with restrictive permissions:

```bash
chmod 0600 /path/to/product.key
chmod 0600 /path/to/license-file
```

## Ingress certificate options

| Option                       | Description                 |
| ---------------------------- | --------------------------- |
| `--ingress-server-cert FILE` | Ingress server certificate. During `--init`, provide this together with `--ingress-server-key`; otherwise a self-signed certificate pair is generated. |
| `--ingress-server-key FILE`  | Ingress server private key. During `--init`, provide this together with `--ingress-server-cert`; otherwise a self-signed certificate pair is generated. |
| `--ingress-agent-control-cert FILE` | Agent-control server certificate for `--init`. Supply together with `--ingress-agent-control-key`; otherwise a separate self-signed pair is generated if none exists. |
| `--ingress-agent-control-key FILE` | Agent-control server private key for `--init`. Supply together with `--ingress-agent-control-cert`. An EC private key is required for the Ingress Agent Control Service. The key must be a 256-bit key in SEC1 format, use the prime256v1 (NIST P-256) curve, and begin with -----BEGIN EC PRIVATE KEY-----. |
| `--update-ingress-cert-redeploy` | With `--update-ingress-certs`, redeploy the container immediately after replacing the certificates. |
| `--skip-update-ingress-cert-redeploy` | With `--update-ingress-certs`, replace the certificates without redeploying the container. |

If custom ingress certificates are not supplied during initialization, the utility generates a self-signed EC certificate and key valid for 365 days.

## OpenVASD options

| Option                            | Description                                                         |
| --------------------------------- | ------------------------------------------------------------------- |
| `--cn-openvasd NAME`              | OpenVASD common name and scanner hostname. Required for OpenVASD initialization, certificate/archive creation, and scanner registration. |
| `--openvasd-port PORT`            | OpenVASD scanner or exposed host port. Default for the OpenVASD deployment is `443`; the port must be supplied explicitly with `--add-openvasd`. |
| `--openvasd-uuid UUID`            | Scanner UUID returned by `--get-openvasds`. Required with `--del-openvasd`. |
| `--openvasd-tar-with-images`      | With `--create-openvasd-tar`, include locally available Docker images in the archive. Disabled by default. |
| `--openvasd-load-images-from-tar` | With `--run`, load packaged Docker images before deploying an OpenVASD archive. Disabled by default; missing packaged images are skipped. |

`--create-openvasd-cert-tar` writes `<cn-with-dots-replaced-by-hyphens>.tar`. `--create-openvasd-tar` writes `<cn-with-dots-replaced-by-hyphens>.tar.gz` and includes the OpenVASD deployment settings, certificates, feed key, downloaded product artifacts, OCI credentials, and the deployment executable. Use `--openvasd-tar-with-images` when the target host should also receive the required Docker images.

## Development options

| Option | Description |
| --- | --- |
| `--dev` | Use development stage URL prefix `-dev/dev` for the current registry operation, typically with `--update`. |
| `--integration` | Use development stage URL prefix `-dev/integration` for the current registry operation, typically with `--update`. |
| `--testing` | Use development stage URL prefix `-dev/testing` for the current registry operation, typically with `--update`. |
| `--staging` | Use development stage URL prefix `-dev/staging` for the current registry operation, typically with `--update`. |

## Product versions

The standalone `--list-versions` action lists valid strict SemVer tags from the remote OCI registry for the selected product and stage. The standalone `--list-local-versions` action lists local versions under that product's `ARTIFACT_DIR`.

List versions:

```bash
openvas-deployment --list-versions
```

List versions from the staging registry:

```bash
openvas-deployment --list-versions \
  --staging
```

List versions already downloaded:

```bash
openvas-deployment --list-local-versions 
```

Download a product in version:

```bash
openvas-deployment --update --version 1.2.3
```

Run a product in version:

```bash
openvas-deployment --run --version v1.2.3
```

Include the selected local artifact in an OpenVASD deployment archive.

```bash
openvas-deployment --create-openvasd-tar \
  --cn-openvasd sensor.example.com \
  --version 1.2.3
```


## Examples

### Initialize using a certs

```bash
openvas-deployment --init \
  --product enterprise-container \
  --oci-client-cert /path/to/product.crt \
  --oci-client-key /path/to/product.key \
  --feed-key /path/to/prod-feed.Base64 \
  --domain-name oec.example.com \
  --domain-ip IP
```

For non-interactive initialization, explicitly select how Docker OCI credentials should be handled:

```bash
openvas-deployment --init \
  --product enterprise-container \
  --oci-client-cert /path/to/product.crt \
  --oci-client-key /path/to/product.key \
  --feed-key /path/to/prod-feed.Base64 \
  --init-docker-oci \
  --domain-name oec.example.com \
  --domain-ip IP
```

Use `--skip-docker-oci` instead to print the root commands without executing them.

### Initialize with separate OCI credentials

```bash
openvas-deployment --init \
  --product enterprise-container \
  --license-file license.toml \
  --feed-key /path/to/prod-feed.Base64 \
  --domain-name oec.example.com \
  --domain-ip IP
```

### Initialize with a predefined administrator password

```bash
openvas-deployment --init \
  --product enterprise-container \
  --admin-password 'secure-password' \
  --license-file license.toml \
  --domain-name oec.example.com \
  --domain-ip IP
```

If `--admin-password` is omitted, initialization generates and prints a random password.

### Initialize security-intelligence with metafeed certificates

```bash
openvas-deployment --init \
  --product security-intelligence \
  --domain-name osi.example.com \
  --license-file license.toml \
  --metafeed-cert /path/to/metafeed.crt \
  --metafeed-key /path/to/metafeed.key
```

The metafeed certificate and key are optional; missing files produce warnings and the deployment is configured with empty metafeed certificate values.

### Change the logging backend

For all products and deployment modes, logging change actions persist only the
requested key (creating an absent target), then apply separately with `--run`.
Existing installations missing common logging settings must explicitly run
`--init`; it adds missing values without overwriting existing nonempty values.
Only `json` requires both rotation settings when loading. Actual logging behavior
requires a compatible downloaded Compose artifact; settings checks do not verify
runtime logging-driver behavior.

```bash
openvas-deployment --change-logging-backend --logging-backend json
openvas-deployment --run
```

### Configure the feed synchronization hour

During initialization:

```bash
openvas-deployment --init \
  --product enterprise-container \
  --feed-sync-hour 3 \
  --license-file license.toml \
  --feed-key /path/to/prod-feed.Base64
```

For an existing deployment:

```bash
openvas-deployment --change-feed-sync-hour \
  --feed-sync-hour 4
```

Change the domain name on a security-intelligence or enterprise-container scan
deployment:

```bash
openvas-deployment --change-domain-name \
  --domain-name new.example.com
```

Change the domain IP on an enterprise-container scan deployment:

```bash
openvas-deployment --change-domain-ip \
  --domain-ip IP
```

Changing the feed synchronization hour also restarts the feed synchronization service. To avoid the prompt to follow its logs:

```bash
openvas-deployment --change-feed-sync-hour \
  --feed-sync-hour 4 \
  --feed-sync-force-no-log
```

Trigger feed synchronization immediately:

```bash
openvas-deployment --force-feed-sync
```

Trigger it without the log prompt:

```bash
openvas-deployment --force-feed-sync \
  --feed-sync-force-no-log
```

### Change the administrator password

```bash
openvas-deployment --change-admin-password \
  --admin-password 'new-secure-password'
```

The enterprise-container scan deployment must be running because the command executes `gvmd` inside the `gvmd` container.

### Initialize with custom ingress certificates

```bash
openvas-deployment --init \
  --product enterprise-container \
  --license-file license.toml \
  --feed-key /path/to/prod-feed.Base64 \
  --ingress-server-cert /path/to/ingress.crt \
  --ingress-server-key /path/to/ingress.key
```

Both files must be supplied together. If either is missing, initialization creates a self-signed ingress certificate pair instead.

### Replace ingress certificates

Replace the files and choose interactively whether to redeploy the container:

```bash
openvas-deployment --update-ingress-certs \
  --ingress-server-cert /path/to/ingress.crt \
  --ingress-server-key /path/to/ingress.key
```

Replace the files and redeploy without prompting:

```bash
openvas-deployment --update-ingress-certs \
  --update-ingress-cert-redeploy \
  --ingress-server-cert /path/to/ingress.crt \
  --ingress-server-key /path/to/ingress.key
```

Replace the files without redeploying:

```bash
openvas-deployment --update-ingress-certs \
  --skip-update-ingress-cert-redeploy \
  --ingress-server-cert /path/to/ingress.crt \
  --ingress-server-key /path/to/ingress.key
```

### Inspect the deployment

Show deployment status:

```bash
openvas-deployment --ps
```

Show all deployment logs:

```bash
openvas-deployment --logs
```

Show logs for a specific service:

```bash
openvas-deployment --logs \
  --service-name SERVICE
```

### External OpenVASD sensor setup with certificate archive

Run these certificate creation commands from the directory of an initialized enterprise-container scan deployment so the scan CA is available:

```bash
openvas-deployment --create-openvasd-certs \
  --cn-openvasd sensor.example.com
openvas-deployment --create-openvasd-cert-tar \
  --cn-openvasd sensor.example.com
```

The second command creates `sensor-example-com.tar` in the current directory. Copy the archive, the deployment executable, the feed key, and the OCI client credentials to the target host, then extract the certificate archive.

Initialize the remote OpenVASD deployment:

```bash
openvas-deployment --init \
  --deployment-mode openvasd \
  --product enterprise-container \
  --cn-openvasd sensor.example.com \
  --license-file license.toml \
  --feed-key key.Base64 \
  --openvasd-server-cert server.crt \
  --openvasd-server-key server.key \
  --openvasd-client-ca ca.crt
```

Download and run the OpenVASD deployment, optionally exposing a different host port:

```bash
openvas-deployment --update
openvas-deployment --run \
  --openvasd-port 1337
```

### Create an OpenVASD deployment archive

Run the archive creation commands from the directory of an initialized enterprise-container scan deployment.

Create scanner certificates:

```bash
openvas-deployment --create-openvasd-certs \
  --cn-openvasd sensor.example.com
```

Create an archive using the already downloaded deployment artifacts:

```bash
openvas-deployment --create-openvasd-tar \
  --cn-openvasd sensor.example.com
```

Create an archive containing the deployment and locally available Docker images. **A brief connection to our registry is still required during the initial installation to retrieve and verify the container image digests**:

```bash
openvas-deployment --create-openvasd-tar \
  --cn-openvasd sensor.example.com \
  --openvasd-tar-with-images
```

The archive is written as `sensor-example-com.tar.gz`. On the target host:

```bash
mkdir sensor-example-com
cd sensor-example-com
tar xzf ../sensor-example-com.tar.gz
```

Docker daemon still needs the registry client certificate contained in the archive, install it with:

```bash
./openvas-deployment --init-openvasd-tar \
  --init-docker-oci
```

Use `--skip-docker-oci` instead of `--init-docker-oci` to print the required root commands.

Run an extracted archive. Because the product artifacts are already included, `--update` is not required before the first run:

```bash
./openvas-deployment --run
```

Run an extracted archive and load packaged images first:

```bash
./openvas-deployment --run \
  --openvasd-load-images-from-tar
```

Run an extracted archive with a different exposed host port:

```bash
./openvas-deployment --run \
  --openvasd-load-images-from-tar \
  --openvasd-port 2337
```

### Manage OpenVASD scanner registrations

The enterprise-container scan deployment must be running. `--add-openvasd` checks `https://HOST:PORT/health/ready` with the configured client certificate and CA and only registers the scanner when the endpoint returns HTTP 200.

Register a scanner:

```bash
openvas-deployment --add-openvasd \
  --cn-openvasd sensor.example.com \
  --openvasd-port 443
```

List registered scanners and obtain their UUIDs:

```bash
openvas-deployment --get-openvasds
```

Remove a scanner:

```bash
openvas-deployment --del-openvasd \
  --openvasd-uuid UUID
```

## Security considerations

* Protect the complete `./product` directory because it contains deployment settings, private keys, OCI credentials, feed keys, and generated secrets.
* Restrict private-key and license files to the deployment administrator.
* Treat deployment archives containing Docker images, certificates, credentials, or configuration as sensitive.
* Review commands printed by `--skip-docker-oci` before running them with elevated privileges.
* Use `--down-volumes` only when persistent deployment data is no longer required.

## Troubleshooting

Display all supported options and current defaults:

```bash
openvas-deployment --help
```

Verify that Docker and Docker Compose are available and that the Docker daemon is reachable:

```bash
docker version
docker compose version
docker ps
```

If a command reports that no product or settings were found under `./product`, run it from the same directory used for `--init`. If no product version is available locally, run:

```bash
openvas-deployment --update
```

Show the deployment status:

```bash
openvas-deployment --ps
```

Inspect deployment logs:

```bash
openvas-deployment --logs
```

Inspect a specific service when its compose service name is known:

```bash
openvas-deployment --logs \
  --service-name SERVICE
```

Inspect the underlying running containers:

```bash
docker ps
```

`feed-mode=mount` and `ccert-mode=mount` are currently not supported and fail during initialization.

For deployment-specific failures, preserve the command output and relevant container logs before restarting the deployment or removing volumes.

## Support

Greenbone support:

https://www.greenbone.net/support/

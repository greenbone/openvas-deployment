# =============================================================================
# check_requirements()
# =============================================================================
# Verifies that all required command-line tools and Docker services are
# available before running deployment operations.
#
# Checks the external tools used by the script, including tee for Docker
# logging. If a tool is missing, it prints example installation
# commands for several supported operating systems and terminates execution.
#
# Quiet, unlogged Docker CLI probes check Compose availability and daemon
# reachability before workspace log setup. Ask for the server version without
# enumerating containers.
#
# Arguments:
#   None.
#
# Returns:
#   0 if all checks pass.
#
# Exits:
#   1 with a diagnostic if a required tool or Compose is unavailable or
#   the Docker daemon is unreachable.
check_requirements() {
    echo "🚀 Checking system requirements..."
    
    for tool in docker tee oras openssl tar install grep sed sort tail ls curl cp less tar awk tr cat pwd base64 chmod; do
        if ! command -v $tool > /dev/null 2>&1; then
            cat <<EOF
Missing tool: $tool

These are just examples, they are subject to change at any time.

Fedora:
  sudo dnf install docker-cli docker-compose golang-oras openssl tar coreutils grep sed curl less gawk

Arch Linux:
  sudo pacman -S docker docker-compose openssl tar coreutils grep sed curl less gawk
  ORAS is available from the AUR, for example:
    yay -S oras

OpenBSD:
  doas pkg_add docker-cli docker-compose oras curl less
  Note: this installs the Docker CLI, not a native Docker daemon.
  Should work with:
    export DOCKER_HOST=ssh://user@remote-host
  to a Linux system running Docker.

SUSE/openSUSE:
  sudo zypper install docker docker-compose oras openssl tar coreutils grep sed curl less gawk

Debian:
  sudo apt-get update
  sudo apt-get install docker.io docker-compose oras openssl tar coreutils grep sed curl less gawk

Ubuntu:
  sudo apt-get update
  sudo apt-get install docker.io docker-compose-v2 oras openssl tar coreutils grep sed curl less gawk
  sudo snap install oras --classic
EOF
            exit 1
        fi
    done

    if ! command docker compose version > /dev/null 2>&1; then
        echo "Docker Compose not available"
        exit 1
    fi
    
    if ! command docker version --format '{{.Server.Version}}' > /dev/null 2>&1; then
        echo "Docker not running"
        exit 1
    fi
}

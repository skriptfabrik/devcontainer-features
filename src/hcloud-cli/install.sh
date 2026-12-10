#!/bin/sh

set -e

CLI_VERSION="${VERSION:-"latest"}"

if [ "$(id -u)" -ne 0 ]; then
    echo -e 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# Bring in ID, ID_LIKE, VERSION_ID, VERSION_CODENAME
. /etc/os-release

# Get an adjusted ID independent of distro variants
if [ "${ID}" != "debian" ] && [ "${ID_LIKE}" != "debian" ]; then
    echo "Linux distro ${ID} not supported."
    exit 1
fi

# Install prerequisites
apt-get -y update
apt-get -y install --no-install-recommends curl ca-certificates jq git

# Clean up
apt-get -y clean
rm -rf /var/lib/apt/lists/*

# Fetch latest version if needed
# Resolve it via the release page redirect instead of the GitHub API to avoid its rate limit
if [ "${CLI_VERSION}" = "latest" ]; then
    LATEST_URL=$(curl -fsSLI --retry 3 -o /dev/null -w '%{url_effective}' https://github.com/hetznercloud/cli/releases/latest)
    CLI_VERSION="${LATEST_URL##*/tag/v}"
    if [ -z "${CLI_VERSION}" ] || [ "${CLI_VERSION}" = "${LATEST_URL}" ]; then
        echo "Could not determine latest version from ${LATEST_URL}"
        exit 1
    fi
fi

# Detect current machine architecture
if [ "$(uname -m)" = "aarch64" ]; then
    ARCH="arm64"
else
    ARCH="amd64"
fi

# Download URL
DOWNLOAD_URL="https://github.com/hetznercloud/cli/releases/download/v${CLI_VERSION}/hcloud-linux-${ARCH}.tar.gz"

# Download and install hcloud
echo "Downloading hcloud from ${DOWNLOAD_URL}"
# Download to a temporary file first so curl errors are not masked by the pipe
# and retries cannot append partial data to the archive
DOWNLOAD_FILE=$(mktemp)
curl -fsSL --retry 3 -o "${DOWNLOAD_FILE}" "${DOWNLOAD_URL}"
tar -xzf "${DOWNLOAD_FILE}" -C /usr/local/bin hcloud
rm -f "${DOWNLOAD_FILE}"

# Install bash completion
hcloud completion bash > /etc/bash_completion.d/hcloud

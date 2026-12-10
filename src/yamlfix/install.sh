#!/bin/sh

set -e

YAMLFIX_VERSION="${VERSION:-"latest"}"
YAMLFIX_HOME="/usr/local/share/yamlfix"

# Bring in ID, ID_LIKE, VERSION_ID, VERSION_CODENAME
. /etc/os-release

# Install prerequisites if needed
if ! python3 -c 'import ensurepip, venv' >/dev/null 2>&1; then
    if [ -x /usr/bin/apt-get ]; then
        apt-get -y update
        apt-get -y install --no-install-recommends python3 python3-venv
        apt-get -y clean
        rm -rf /var/lib/apt/lists/*
    elif [ -x /sbin/apk ]; then
        apk add --no-cache python3
    else
        echo "Linux distro ${ID} not supported."
        exit 1
    fi
fi

# Install yamlfix into a dedicated virtual environment
if [ "${YAMLFIX_VERSION}" = "latest" ]; then
    YAMLFIX_PACKAGE="yamlfix"
else
    YAMLFIX_PACKAGE="yamlfix==${YAMLFIX_VERSION}"
fi

rm -rf "${YAMLFIX_HOME}"
python3 -m venv "${YAMLFIX_HOME}"
"${YAMLFIX_HOME}/bin/pip" install --disable-pip-version-check --no-cache-dir "${YAMLFIX_PACKAGE}"

ln -sf "${YAMLFIX_HOME}/bin/yamlfix" /usr/local/bin/yamlfix

echo 'Done!'

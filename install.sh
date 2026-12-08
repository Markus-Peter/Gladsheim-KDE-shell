#!/usr/bin/bash
# Installs the Gladsheim KDE shell into a root (the image build runs it with /).
#   ./install.sh <root>
set -euo pipefail

ROOT=${1:?usage: install.sh <root>}
SRC=$(cd "$(dirname "$0")" && pwd)

install -Dm755 -t "${ROOT}/usr/bin" "${SRC}"/bin/*
install -Dm755 -t "${ROOT}/usr/libexec" "${SRC}"/libexec/*
install -Dm644 -t "${ROOT}/usr/share/gladsheim/layouts" "${SRC}"/share/layouts/*.js
install -Dm644 -t "${ROOT}/etc/xdg/autostart" "${SRC}"/share/autostart/*.desktop
# Plasma widgets (plasmoids)
for p in "${SRC}"/plasmoid/*/; do
    id=$(basename "${p}")
    rm -rf "${ROOT}/usr/share/plasma/plasmoids/${id}"
    install -d "${ROOT}/usr/share/plasma/plasmoids"
    cp -r "${p%/}" "${ROOT}/usr/share/plasma/plasmoids/${id}"
    chmod -R u=rwX,go=rX "${ROOT}/usr/share/plasma/plasmoids/${id}"
done

echo "Gladsheim KDE shell installed into ${ROOT}"

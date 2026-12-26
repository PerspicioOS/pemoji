#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$(realpath -- "$0")")"
dpkg-checkbuilddeps
python3 tests/catalog_test.py
jobs=$(nproc); ((jobs>4)) && jobs=4
dpkg-buildpackage -us -uc -b -j"$jobs"
printf '\nPacote local gerado: %s\n' "$(realpath ../pemoji_0.1.0_$(dpkg --print-architecture).deb)"

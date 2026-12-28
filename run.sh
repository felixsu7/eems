#!/usr/bin/env bash
set -euo pipefail

make build
java -cp "out:app/lib/*" "com.wansi.eems.Main"

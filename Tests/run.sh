#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -f "$tmp/BatchIOTests"; rmdir "$tmp"' EXIT
swiftc -parse-as-library -swift-version 5 mac/BatchIO.swift Tests/BatchIOTests.swift -o "$tmp/BatchIOTests"
"$tmp/BatchIOTests"

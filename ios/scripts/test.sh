#!/usr/bin/env bash
# Tests de l'app iOS, dans Docker.
#   scripts/test.sh          tout
#   scripts/test.sh swift    CarboCore (swift test)
#   scripts/test.sh js       Resources/compat.js (node --test)
set -euo pipefail
ios=$(cd "$(dirname "$0")/.." && pwd)
repo=$(dirname "$ios")
what=${1:-all}

if [[ $what == all || $what == swift ]]; then
  docker run --rm -v "$ios":/code -w /code swift:5.10-jammy swift test --scratch-path /tmp/carbo-build
fi
if [[ $what == all || $what == js ]]; then
  docker run --rm -v "$repo":/w -w /w node:22-alpine node --test ios/Tests/compat.test.js
fi

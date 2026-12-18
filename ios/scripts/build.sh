#!/usr/bin/env bash
# Build de l'IPA avec l'image Theos, comme la CI -> ios/packages/fr.gcourtot.carbo_<version>.ipa
set -euo pipefail
ios=$(cd "$(dirname "$0")/.." && pwd)
repo=$(dirname "$ios")
docker run --rm -v "$repo":/home/builder/code -w /home/builder/code/ios \
  docker.io/nem0oo/theos make package PACKAGE_FORMAT=ipa FINALPACKAGE=1
ls "$ios"/packages/*.ipa

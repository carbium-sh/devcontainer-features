#!/bin/bash
# The Feature with no options: the latest carbium on npm.
set -e
# shellcheck source=/dev/null
source dev-container-features-test-lib

check "carbium is on PATH" test "$(command -v carbium)" = /usr/local/bin/carbium
check "it prints a version" bash -c "carbium --version | grep -Ex '[0-9]+[.][0-9]+[.][0-9]+'"
# shellcheck disable=SC2016
check "it is the latest on npm" bash -c 'curl -fsS https://registry.npmjs.org/-/package/carbium/dist-tags | grep -F "\"latest\":\"$(carbium --version)\""'
check "it lists the RPC methods" bash -c "carbium rpc list | grep -w getSlot"

reportResults

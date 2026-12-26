#!/bin/bash
# The version option pins the release.
set -e
# shellcheck source=/dev/null
source dev-container-features-test-lib

check "it is the pinned version" test "$(carbium --version)" = 0.2.7

reportResults

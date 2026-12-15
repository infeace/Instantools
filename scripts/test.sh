#!/usr/bin/env bash
# Runs the unit tests. With only the command line tools installed, SwiftPM does not find
# the bundled swift-testing framework on its own, so point the compiler and loader at it.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh

if [[ "$developer_dir" == *CommandLineTools* ]]; then
    frameworks="$developer_dir/Library/Developer/Frameworks"
    libs="$developer_dir/Library/Developer/usr/lib"
    exec swift test ${swift_flags[@]+"${swift_flags[@]}"} \
        -Xswiftc -F -Xswiftc "$frameworks" \
        -Xlinker -F -Xlinker "$frameworks" \
        -Xlinker -rpath -Xlinker "$frameworks" \
        -Xlinker -rpath -Xlinker "$libs" \
        "$@"
fi
exec swift test "$@"

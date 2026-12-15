# Sourced by build.sh and test.sh. Sets swift_flags, and SDKROOT when needed, so they build with the Xcode 27
# command line tools too. Each workaround checks for its own problem, so it stops applying once the tools are
# fixed, and none applies when Xcode is selected.
swift_flags=()
developer_dir="$(xcode-select -p)"

if [[ "$developer_dir" == *CommandLineTools* ]]; then
    # The macOS 27 SDK makes SwiftUI's @State a macro, and only Xcode ships its plugin.
    if [[ -z "${SDKROOT:-}" && ! -e "$developer_dir/usr/lib/swift/host/plugins/libSwiftUIMacros.dylib" ]]; then
        sdk_version="$(xcrun --show-sdk-version)"
        if [[ "${sdk_version%%.*}" -ge 27 ]]; then
            older_sdk="$(find "$developer_dir/SDKs" -maxdepth 1 -type d -name "MacOSX26.*.sdk" | sort -V | tail -1)"
            if [[ -z "$older_sdk" ]]; then
                echo "error: these command line tools cannot build SwiftUI with the macOS $sdk_version SDK, and there is no macOS 26 SDK to use instead. Install Xcode and select it with xcode-select." >&2
                exit 1
            fi
            echo "note: building with ${older_sdk##*/}, since these tools lack the SwiftUI plugin for macOS $sdk_version" >&2
            export SDKROOT="$older_sdk"
        fi
    fi

    # Swift 6.4's default build system can fail to start, even for an empty package.
    if ! swift build --show-bin-path >/dev/null 2>&1 && swift build --build-system native --show-bin-path >/dev/null 2>&1; then
        echo "note: using Swift's older build system, since the default one does not start" >&2
        swift_flags+=(--build-system native)
    fi
fi

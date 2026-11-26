#!/bin/bash
# Run the unit suite with the active Apple toolchain, including Command Line Tools.
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
developer_dir="$(xcode-select -p)"
swift_binary="$(xcrun --find swift)"
swift_bin_dir="${swift_binary%/*}"
testing_plugin="$swift_bin_dir/../lib/swift/host/plugins/testing/libTestingMacros.dylib"

test_options=(--package-path "$project_root" --disable-xctest)

# SwiftPM's swiftbuild backend in CLT 6.4 omits this plugin from its search paths.
# Keep the workaround here rather than embedding machine-specific flags in the package.
if [[ "$developer_dir" == */CommandLineTools && -f "$testing_plugin" ]]; then
    test_options+=(-Xswiftc -load-plugin-library -Xswiftc "$testing_plugin")
fi

exec "$swift_binary" test "${test_options[@]}" "$@"

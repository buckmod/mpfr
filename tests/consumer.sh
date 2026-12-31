#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
root=$PWD
work=$(mktemp -d)
cleanup() {
    (cd "$work" && "$root/buck2" kill) >/dev/null 2>&1 || true
    rm -rf "$work"
}
trap cleanup EXIT

mkdir -p "$work/vendor/port"
tar --exclude=.git --exclude=buck-out --exclude=.buckconfig.local -cf - . |
    tar -xf - -C "$work/vendor/port"
cp -r .buckconfig .buckconfig.d compilers.bzl toolchains tests/consumer.cc tests/indirect.cc "$work/"
cd "$work"
cat > MODULE.bzl <<'MODULE'
module(
    "consumer",
    deps = {"dep": local("vendor/port", package = "buckmod/mpfr")},
    dev_deps = {"cxx_rules": "buckmod/rules_cpp_toolchain@0.2.1"},
)
MODULE
cat > BUCK <<'BUCK'
[
    cxx_test(
        name = style,
        srcs = ["consumer.cc"],
        deps = ["dep//:mpfr"],
        link_style = style,
    )
    for style in ["static", "shared"]
]

cxx_test(
    name = "indirect",
    srcs = ["indirect.cc"],
    deps = ["dep//:mpfr"],
    link_style = "shared",
    linker_flags = ["-Wl,--as-needed"],
)
BUCK
"$root/buck2" mod resolve
"$root/buck2" mod check
"$root/buck2" mod inspect dep --targets > targets
diff -u - targets <<'TARGETS'
dep//:mpfr
TARGETS
args=(-c "cxx.compiler=$compiler" -j "${JOBS:-8}")
"$root/buck2" test //:static //:shared //:indirect "${args[@]}"
for style in static shared; do
    exe=$("$root/buck2" build "//:$style" "${args[@]}" --show-output | awk '{print $2}')
    readelf -d "$exe" > "$style.elf"
done
grep -F 'Shared library: [libmpfr.so.6]' shared.elf
if grep -F 'Shared library: [libmpfr.so.6]' static.elf; then
    echo "Unexpected shared dependency in the static consumer" >&2
    exit 1
fi

# Exercise only the top-level API. Direct calls to the sibling library
# would give it an entry in the executable's dynamic dependency table.
indirect=$("$root/buck2" build //:indirect "${args[@]}" --show-output | awk '{print $2}')
readelf -d "$indirect" > indirect.elf
if grep -F 'Shared library: [libgmp.so.10]' indirect.elf; then
    echo "Expected libgmp.so.10 to be an indirect dependency" >&2
    exit 1
fi
env -u LD_LIBRARY_PATH ldd "$indirect" > indirect.ldd
resolved=$(awk '$1 == "libgmp.so.10" {print $3}' indirect.ldd)
if [[ $resolved != "$work/buck-out/"* ]]; then
    echo "Expected libgmp.so.10 from the consumer build, got $resolved" >&2
    cat indirect.ldd >&2
    exit 1
fi

load(":tests.bzl", "CASES")

http_archive(
    name = "source",
    urls = ["https://ftp.gnu.org/gnu/mpfr/mpfr-4.2.2.tar.gz"],
    sha256 = "826cbb24610bd193f36fde172233fb8c009f3f5c2ad99f644d0dea2e16a20e42",
    strip_prefix = "mpfr-4.2.2",
    type = "tar.gz",
    sub_targets = {
        "tests": ["tests"],
        "src": ["src"],
        "support": ["tests/" + f + ".c" for f in ["memory", "rnd_mode", "tests", "cmp_str", "random2"]],
    } | {
        case: ["tests/" + case + ".c"] for case in CASES
    },
    visibility = ["//tests:"],
)

cxx_genrule(
    name = "build",
    srcs = ["build.sh"],
    cmd = """bash "$SRCDIR/build.sh" "$(location :source)" "$OUT" $(cc) $(ar) "$(location gmp//:sdk)" $(cppflags) $(cflags)""",
    outs = {
        "headers": ["include"],
        "internal": ["internal"],
        "mpfr": ["lib/libmpfr.a"],
        "mpfr_so": ["lib/libmpfr.so.6"],
    },
    visibility = ["//tests:"],
)

prebuilt_cxx_library(
    name = "mpfr",
    header_dirs = [":build[headers]"],
    static_lib = ":build[mpfr]",
    static_pic_lib = ":build[mpfr]",
    shared_lib = ":build[mpfr_so]",
    soname = "libmpfr.so.6",
    exported_deps = ["gmp//:gmp"],
    exported_linker_flags = ["-lm"],
    visibility = ["PUBLIC"],
)

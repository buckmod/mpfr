module(
    "mpfr",
    version = "4.2.2.1",
    deps = {
        "gmp": "buckmod/gmp@6.3.0.1",
    },
    dev_deps = {"cxx_rules": "buckmod/rules_cpp_toolchain@0.2.1"},
)

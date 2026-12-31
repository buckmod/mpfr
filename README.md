# buckmod/mpfr

Use `mpfr//:mpfr` for correctly rounded floating-point operations.
This target exports the same GMP package used by the configure probes.
Install GNU Make and M4 for the two upstream builds.

The test harness compiles the upstream MPFR tests with the library's
feature definitions and reads reference vectors from the source archive.
The C++ consumer crosses the GMP and MPFR APIs.

## Use the port

Add the exact release to your project's `deps` and use the selected target
in a Buck2 dependency list.

```python
deps = {"mpfr": "buckmod/mpfr@4.2.2.2"}
```

Buck2 downloads the [upstream sources](https://ftp.gnu.org/gnu/mpfr/mpfr-4.2.2.tar.gz) and checks the
SHA-256 in `BUCK`. The consuming workspace provides the C/C++ and genrule
toolchains. Use a native little-endian Linux x86-64 or AArch64 host with
a recent Clang or GCC and GNU binutils.

When packaging shared libraries, keep `libmpfr.so.6` and
`libgmp.so.10` in the same directory. The loader uses `$ORIGIN`
to find `libgmp.so.10` even when `--as-needed` removes it
from the executable's direct dependencies.

## Verify

Install DotSlash. The standalone workspace uses the compiler under
`/usr/bin`. The consumer test checks public targets and the ELF dependencies
of static and shared links in a separate workspace.

```sh
./buck2 mod check
for compiler in clang gcc; do
    ./buck2 test //tests: -c cxx.compiler=$compiler
    tests/consumer.sh "$compiler"
done
```

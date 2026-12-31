#include <mpfr.h>

int main() {
    mpz_t z;
    mpz_init_set_ui(z, 81);
    mpfr_t x;
    mpfr_init2(x, 256);
    mpfr_set_z(x, z, MPFR_RNDN);
    mpfr_sqrt(x, x, MPFR_RNDN);
    const int result = mpfr_cmp_ui(x, 9);
    mpfr_clear(x);
    mpz_clear(z);
    mpfr_free_cache();
    return result != 0;
}

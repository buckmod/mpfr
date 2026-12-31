#include <mpfr.h>

int main() {
    mpfr_t value;
    mpfr_init2(value, 100);
    mpfr_set_ui(value, 2, MPFR_RNDN);
    const int result = mpfr_cmp_ui(value, 2);
    mpfr_clear(value);
    return result != 0;
}

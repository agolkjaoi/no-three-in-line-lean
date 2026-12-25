// Shared library for audit.py: role-by-role chords for many (pivot, slope) pairs.
#include "risk.h"
extern "C" void risk_open(const char* dir) { risk::load(dir); risk::prepare(); }
// P: x,y. Q: i,j,upper,role. chart 0 is direction (1,t), chart 1 is (t,1), t signed. out: n*21.
extern "C" void risk_chords(int n, const double* P, const int* Q, const int* chart, const double* t, double* out) {
  #pragma omp parallel for schedule(dynamic, 256)
  for (int k = 0; k < n; k++) {
    risk::Pivot p = risk::pivot(P[2 * k], P[2 * k + 1], Q[4 * k], Q[4 * k + 1], Q[4 * k + 2], Q[4 * k + 3]);
    risk::chords(p, chart[k] ? t[k] : 1.0, chart[k] ? 1.0 : t[k], out + 21 * k);
  }
}

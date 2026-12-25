// Second implementation of the angular cost H_v(z) from PROOF.md, sections 2 and 3.
// Written from the definitions in that text. No code is taken from source/fullcheck.
// Double precision. Chords are exact up to rounding; only the slope integral is a midpoint rule.
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

namespace risk {
constexpr int K = 160, ROLES = 21;
constexpr int DIST[17] = {12, 14, 15, 16, 28, 30, 31, 32, 42, 44, 45, 46, 58, 60, 61, 62, 76};
constexpr double LEVEL[3] = {0.978, 1.052, 1.12};

static double G[K][K], T[K + 1][K + 1], U[K + 1][K + 1], S[K + 1][K + 1], W[ROLES];
static double A[ROLES][ROLES][ROLES], FEE[ROLES];  // A[v][i][j] = 1 + cushion - lambda_{v;ij}

inline int law(int role) { return role < 16 ? role / 4 : role; }

// Tables are raw doubles written by audit.py (values already divided by 10^12).
inline void load(const std::string& dir, double cushion = 1e-8) {
  auto rd = [&](const char* name, void* p, size_t bytes) {
    std::string f = dir + "/" + name + ".bin";
    FILE* h = fopen(f.c_str(), "rb");
    if (!h || fread(p, 1, bytes, h) != bytes) { fprintf(stderr, "cannot read %s\n", f.c_str()); exit(1); }
    fclose(h);
  };
  rd("G", G, sizeof G); rd("T", T, sizeof T); rd("U", U, sizeof U); rd("S", S, sizeof S); rd("W", W, sizeof W);
  for (int v = 0; v < ROLES; v++) {
    FEE[v] = (v < 16 ? W[4 * (v / 4)] : W[v]) + W[v];  // a_{C_v} + w_v
    for (int i = 0; i < ROLES; i++)
      for (int j = 0; j < ROLES; j++) {
        double m = std::min(W[i], W[j]), lam;
        if (law(i) == law(j) && law(i) == law(v)) lam = std::max(m / 2, std::min(W[v], m));
        else if (law(i) == law(j)) lam = m / 2;
        else lam = std::max(m / 3, std::min(W[v], m) / 2);
        A[v][i][j] = 1 + cushion - lam;
      }
  }
}

struct Affine { double c, x, y; double at(double X, double Y) const { return c + x * X + y * Y; } };

// upper: Y-j >= X-i, triangle (i,j),(i,j+1),(i+1,j+1). Otherwise (i,j),(i+1,j),(i+1,j+1).
inline Affine affine(const double F[K + 1][K + 1], int i, int j, bool upper) {
  double a = F[i][j], c = F[i + 1][j + 1], gx, gy;
  if (upper) { gy = F[i][j + 1] - a; gx = c - F[i][j + 1]; }
  else { gx = F[i + 1][j] - a; gy = c - F[i + 1][j]; }
  return {a - gx * i - gy * j, gx, gy};
}
inline int early_role(double distance) { int r = 0; while (r < 17 && distance >= DIST[r]) r++; return r; }
inline double centre_distance(int i, int j, bool up) {
  return std::fabs((i + (up ? 1.0 / 3 : 2.0 / 3)) - (j + (up ? 2.0 / 3 : 1.0 / 3)));
}

// The triangle is given with the point, so one-sided limits at edges can be evaluated.
struct Pivot { double x, y; int i, j; bool up, late; int v; double clock; };
inline Pivot pivot(double x, double y, int i, int j, bool up, int force_role = -1) {
  Pivot p{x, y, i, j, up, false, 0, 0};
  double t = affine(T, i, j, up).at(x, y);
  p.v = force_role >= 0 ? force_role
      : t < LEVEL[0] ? early_role(centre_distance(i, j, up))
      : 18 + (t >= LEVEL[1]) + (t >= LEVEL[2]);
  p.late = p.v >= 18;
  p.clock = affine(p.late ? S : U, i, j, up).at(x, y);
  return p;
}
inline double part_below(double ua, double ub, double len) {  // length where an affine function is negative
  if (ua < 0 && ub < 0) return len;
  if (ua >= 0 && ub >= 0) return 0;
  return len * (ua < 0 ? ua / (ua - ub) : ub / (ub - ua));
}

// Reference version: collect every crossing with X, Y and X-Y integer, sort, classify each piece.
inline void chords_reference(const Pivot& p, double dx, double dy, double* J) {
  std::fill(J, J + ROLES, 0.0);
  double lo = -1e18, hi = 1e18;
  auto clip = [&](double q, double d) {
    if (d == 0) return;
    double a = -q / d, b = (K - q) / d; if (a > b) std::swap(a, b);
    lo = std::max(lo, a); hi = std::min(hi, b);
  };
  clip(p.x, dx); clip(p.y, dy);
  if (!(hi > lo)) return;
  static thread_local std::vector<double> cut; cut.assign({lo, hi});
  auto lines = [&](double q, double d) {
    if (std::fabs(d) < 1e-15) return;
    double a = q + lo * d, b = q + hi * d; if (a > b) std::swap(a, b);
    for (int m = (int)std::floor(a); m <= (int)std::ceil(b); m++) { double r = (m - q) / d; if (r > lo && r < hi) cut.push_back(r); }
  };
  lines(p.x, dx); lines(p.y, dy); lines(p.x - p.y, dx - dy);
  std::sort(cut.begin(), cut.end());
  for (size_t k = 0; k + 1 < cut.size(); k++) {
    double a = cut[k], b = cut[k + 1]; if (b - a < 1e-13) continue;
    double m = (a + b) / 2, X = p.x + m * dx, Y = p.y + m * dy;
    int i = std::min(K - 1, std::max(0, (int)std::floor(X))), j = std::min(K - 1, std::max(0, (int)std::floor(Y)));
    if (G[i][j] == 0) continue;
    bool up = (Y - j) > (X - i);
    Affine t = affine(T, i, j, up);
    double ta = t.at(p.x + a * dx, p.y + a * dy), tb = t.at(p.x + b * dx, p.y + b * dy), c[8]; int n = 0;
    c[n++] = a; c[n++] = b;
    for (double l : LEVEL) if ((ta < l) != (tb < l)) c[n++] = a + (b - a) * (l - ta) / (tb - ta);
    std::sort(c, c + n);
    for (int q = 0; q + 1 < n; q++) {
      double u = c[q], w = c[q + 1]; if (w <= u) continue;
      double mid = (u + w) / 2, tm = ta + (tb - ta) * (mid - a) / (b - a), len = w - u; int role;
      const double (*clock)[K + 1];
      if (tm < LEVEL[0]) { role = early_role(std::fabs((p.x + mid * dx) - (p.y + mid * dy))); clock = p.late ? nullptr : U; }
      else { if (!p.late) continue; role = 18 + (tm >= LEVEL[1]) + (tm >= LEVEL[2]); clock = S; }
      if (clock) {
        Affine s = affine(clock, i, j, up);
        len = part_below(s.at(p.x + u * dx, p.y + u * dy) - p.clock, s.at(p.x + w * dx, p.y + w * dy) - p.clock, len);
      }
      J[role] += G[i][j] * len / K;
    }
  }
}

// Fast version: walk through the triangles. prepare() must have been called.
struct Tri { double g; Affine t, u, s; double tmin, tmax, umin, umax, smin, smax; int early, label; };
static Tri TRI[K][K][2];
inline void prepare() {
  for (int i = 0; i < K; i++) for (int j = 0; j < K; j++) for (int up = 0; up < 2; up++) {
    Tri& q = TRI[i][j][up];
    q.g = G[i][j] / K; q.t = affine(T, i, j, up); q.u = affine(U, i, j, up); q.s = affine(S, i, j, up);
    int a = up ? i : i + 1, b = up ? j + 1 : j;
    auto range = [&](double F[K + 1][K + 1], double& lo, double& hi) {
      lo = std::min(F[i][j], std::min(F[a][b], F[i + 1][j + 1])); hi = std::max(F[i][j], std::max(F[a][b], F[i + 1][j + 1]));
    };
    range(T, q.tmin, q.tmax); range(U, q.umin, q.umax); range(S, q.smin, q.smax);
    q.early = early_role(centre_distance(i, j, up));
    auto stage = [&](double t) { return t < LEVEL[0] ? 0 : 1 + (t >= LEVEL[1]) + (t >= LEVEL[2]); };
    int l0 = stage(q.tmin), l1 = stage(q.tmax);
    q.label = l0 != l1 ? -1 : l0 ? 17 + l0 : q.early;
  }
}
inline void chords(const Pivot& p, double dx, double dy, double* J) {
  for (int i = 0; i < ROLES; i++) J[i] = 0;
  double x = p.x, y = p.y, lo = -1e18, hi = 1e18;
  auto clip = [&](double q, double d) {
    if (d == 0) return;
    double a = -q / d, b = (K - q) / d; if (a > b) std::swap(a, b);
    lo = std::max(lo, a); hi = std::min(hi, b);
  };
  clip(x, dx); clip(y, dy);
  if (!(hi > lo)) return;
  double dd = dx - dy, r = lo, X = x + (r + 1e-10) * dx, Y = y + (r + 1e-10) * dy;
  int i = std::min(K - 1, std::max(0, (int)std::floor(X))), j = std::min(K - 1, std::max(0, (int)std::floor(Y)));
  int m = (int)std::floor(X - Y), sx = dx > 0 ? 1 : -1, sy = dy > 0 ? 1 : -1, sd = dd > 0 ? 1 : -1;
  const double INF = 1e18;
  auto first = [&](double q, double d, int c, int s) { return std::fabs(d) < 1e-14 ? INF : ((s > 0 ? c + 1 : c) - q) / d; };
  auto step = [&](double d) { return std::fabs(d) < 1e-14 ? INF : 1 / std::fabs(d); };
  double x0 = first(x, dx, i, sx), y0 = first(y, dy, j, sy), d0 = first(x - y, dd, m, sd);
  double hx = step(dx), hy = step(dy), hd = step(dd), rx = x0, ry = y0, rd = d0; int kx = 0, ky = 0, kd = 0;
  while (r < hi) {
    double b = std::min(hi, std::min(rx, std::min(ry, rd)));
    const Tri& q = TRI[i][j][m < i - j];
    if (b > r + 1e-13 && q.g > 0) {
      double a = r, len = b - a;
      auto early_part = [&](const Affine& f, double u, double w) {
        return part_below(f.at(x + u * dx, y + u * dy) - p.clock, f.at(x + w * dx, y + w * dy) - p.clock, w - u);
      };
      if (q.label >= 0) {
        if (q.label < 18 && p.late) J[q.label] += q.g * len;
        else if (p.late == (q.label >= 18)) {
          double cmin = p.late ? q.smin : q.umin, cmax = p.late ? q.smax : q.umax;
          if (cmax <= p.clock) J[q.label] += q.g * len;
          else if (cmin < p.clock) J[q.label] += q.g * early_part(p.late ? q.s : q.u, a, b);
        }
      } else {
        double ta = q.t.at(x + a * dx, y + a * dy), tb = q.t.at(x + b * dx, y + b * dy), c[8]; int n = 0;
        c[n++] = a; c[n++] = b;
        for (double l : LEVEL) if ((ta < l) != (tb < l)) c[n++] = a + (b - a) * (l - ta) / (tb - ta);
        std::sort(c, c + n);
        for (int w = 0; w + 1 < n; w++) {
          double u = c[w], v = c[w + 1]; if (v <= u) continue;
          double tm = ta + (tb - ta) * ((u + v) / 2 - a) / (b - a);
          if (tm < LEVEL[0]) J[q.early] += q.g * (p.late ? v - u : early_part(q.u, u, v));
          else if (p.late) J[18 + (tm >= LEVEL[1]) + (tm >= LEVEL[2])] += q.g * early_part(q.s, u, v);
        }
      }
    }
    if (b >= hi) break;
    r = b;
    if (rx <= b) { i += sx; rx = x0 + ++kx * hx; }
    if (ry <= b) { j += sy; ry = y0 + ++ky * hy; }
    if (rd <= b) { m += sd; rd = d0 + ++kd * hd; }
    if (i < 0 || i >= K || j < 0 || j >= K) break;
  }
}

inline double form(int v, const double* J) {
  int id[ROLES], n = 0; double s = 0;
  for (int i = 0; i < ROLES; i++) if (J[i] != 0) id[n++] = i;
  for (int a = 0; a < n; a++) { double r = 0; for (int b = 0; b < n; b++) r += A[v][id[a]][id[b]] * J[id[b]]; s += r * J[id[a]]; }
  return s;
}
// H_v(z) with N midpoints in each of the four charts (1,t),(1,-t),(t,1),(t,-1), 0<t<1.
template <class Chord> double cost(const Pivot& p, int N, Chord chord) {
  double total = 0, J[ROLES];
  for (int c = 0; c < 4; c++) for (int k = 0; k < N; k++) {
    double t = (k + 0.5) / N;
    if (c < 2) chord(p, 1.0, c ? -t : t, J); else chord(p, t, c == 2 ? 1.0 : -1.0, J);
    total += form(p.v, J);
  }
  return FEE[p.v] + 3 / (M_PI * M_PI) * total / N;
}
}  // namespace risk

// risk_cli TABLE_DIR N [compare|uncushioned]   reads "x y i j upper role" lines (cell coordinates; role -1 = decide from T).
// Prints H and the role. With "compare" it also runs the reference chords and reports the largest difference.
#include "risk.h"
using namespace risk;
int main(int argc, char** argv) {
  if (argc < 3) { fprintf(stderr, "usage: risk_cli TABLE_DIR N [compare|uncushioned] < points\n"); return 2; }
  const std::string mode = argc > 3 ? argv[3] : "";
  load(argv[1], mode == "uncushioned" ? 0.0 : 1e-8); prepare();
  int N = atoi(argv[2]); bool compare = mode == "compare";
  if (N < 1) return 2;
  struct Row { double x, y; int i, j, up, role; };
  std::vector<Row> q; Row r;
  while (scanf("%lf %lf %d %d %d %d", &r.x, &r.y, &r.i, &r.j, &r.up, &r.role) == 6) {
    if (r.i < 0 || r.j < 0 || r.i >= K || r.j >= K || r.role < -1 || r.role >= ROLES) return 2;
    q.push_back(r);
  }
  std::vector<double> h(q.size()), g(q.size()); std::vector<int> v(q.size());
  #pragma omp parallel for schedule(dynamic, 1)
  for (size_t k = 0; k < q.size(); k++) {
    Pivot p = pivot(q[k].x, q[k].y, q[k].i, q[k].j, q[k].up, q[k].role);
    v[k] = p.v; h[k] = cost(p, N, chords); if (compare) g[k] = cost(p, N, chords_reference);
  }
  double gap = 0;
  for (size_t k = 0; k < q.size(); k++) { printf("%.12f %d\n", h[k], v[k]); if (compare) gap = std::max(gap, std::fabs(h[k] - g[k])); }
  if (compare) fprintf(stderr, "fast and reference chords: largest difference in H %.2e over %zu points\n", gap, q.size());
}

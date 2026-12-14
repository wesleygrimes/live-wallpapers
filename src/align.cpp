#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <dispatch/dispatch.h>
#include <png.h>
#include <string>
#include <vector>
using namespace std;
constexpr int W = 1585, H = 992, N = W * H, step = 8, GW = (W - 1) / step + 2,
              GH = (H - 1) / step + 2, NG = GW * GH;
using V = float __attribute__((ext_vector_type(4)));
using Pix = vector<V>;
using F = vector<float>;
using SS = vector<double>;
Pix readpng(string path) {
    png_image im{};
    im.version = PNG_IMAGE_VERSION;
    if (!png_image_begin_read_from_file(&im, path.c_str()) || im.width != W || im.height != H) {
        fprintf(stderr, "%s %d %d\n", path.c_str(), im.width, im.height);
        exit(1);
    }
    im.format = PNG_FORMAT_RGB;
    vector<unsigned char> b(3 * N);
    if (!png_image_finish_read(&im, nullptr, b.data(), 0, nullptr))
        exit(2);
    Pix r(N);
    for (int i = 0; i < N; i++)
        r[i] = V{(float)b[3 * i], (float)b[3 * i + 1], (float)b[3 * i + 2], 0.f};
    return r;
}
inline int at(int x, int y) { return clamp(y, 0, H - 1) * W + clamp(x, 0, W - 1); }
SS integral(const F &a, const F &b, int dx, int dy) {
    SS t(N);
    for (int y = 0; y < H; y++) {
        double s = 0;
        for (int x = 0; x < W; x++) {
            int i = y * W + x;
            s += a[i] * b[at(x + dx, y + dy)];
            t[i] = s + (y ? t[i - W] : 0.0);
        }
    }
    return t;
}
float box(const SS &s, int x, int y, int r) {
    return (s[at(x + r, y + r)] - s[at(x - r, y + r)]) -
           (s[at(x + r, y - r)] - s[at(x - r, y - r)]);
}
// Remove broad changes in exposure so the engraved edges drive the alignment.
F signal(const Pix &a) {
    F lum(N), p(N), unit(N, 1.f);
    for (int i = 0; i < N; i++) {
        V c = a[i];
        lum[i] = logf(12 + c.x * .28f + c.y * .58f + c.z * .14f);
    }
    auto s = integral(lum, unit, 0, 0);
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            int i = y * W + x;
            float avg = box(s, x, y, 5) /
                        ((min(x + 5, W - 1) - max(x - 5, 0)) * (min(y + 5, H - 1) - max(y - 5, 0)));
            p[i] = tanhf(4.f * (lum[i] - avg));
        }
    return p;
}
// Match overlapping patches against the morning scene, with a small penalty for motion.
Pix offsets(const F &a, const F &b) {
    const int r = 18, R = 4, D = R * 2 + 1;
    auto aa = integral(a, a, 0, 0), bb = integral(b, b, 0, 0);
    vector<array<float, D * D>> cost(NG);
    for (int dy = -R; dy <= R; dy++)
        for (int dx = -R; dx <= R; dx++) {
            auto s = integral(a, b, dx, dy);
            for (int j = 0; j < NG; j++) {
                int x = (j % GW) * step, y = (j / GW) * step;
                float norm = sqrtf(1.f + box(aa, x, y, r) * box(bb, x + dx, y + dy, r));
                cost[j][(dy + R) * D + dx + R] =
                    box(s, x, y, r) / norm - .007f * (dx * dx + dy * dy);
            }
        }
    // Fit subpixel displacements near each peak and smooth the grid by confidence.
    Pix grid(NG);
    F scores;
    for (int j = 0; j < NG; j++) {
        auto &c = cost[j];
        int k = max_element(c.begin(), c.end()) - c.begin();
        int x = k % D - R, y = k / D - R;
        auto sub = [&](int s) {
            return .5f * (c[k + s] - c[k - s]) / max(.0001f, 2.f * c[k] - c[k - s] - c[k + s]);
        };
        float dx = x + (abs(x) < R ? sub(1) : 0.f), dy = y + (abs(y) < R ? sub(D) : 0.f);
        float w = clamp((c[k] - .14f) * 1.55f, .0f, 1.f);
        w = w * w;
        grid[j] = V{dx * w, dy * w, w, c[k]};
        scores.push_back(c[k]);
    }
    sort(scores.begin(), scores.end());
    for (int p = 0; p < 2; p++) {
        Pix g2(NG);
        for (int j = 0; j < NG; j++) {
            int x = j % GW, y = j / GW;
            V sum = 0;
            float wt = 0;
            for (int v = -2; v <= 2; v++)
                for (int u = -2; u <= 2; u++) {
                    int k = clamp(y + v, 0, GH - 1) * GW + clamp(x + u, 0, GW - 1);
                    float a = expf(-.52f * (u * u + v * v));
                    sum += a * grid[k];
                    wt += a;
                }
            g2[j] = sum / wt;
        }
        grid.swap(g2);
    }
    F ds;
    for (auto &p : grid) {
        p.xy /= (p.z + .036f);
        ds.push_back(hypotf(p.x, p.y));
    }
    sort(ds.begin(), ds.end());
    printf(" NCC median %.3f | offsets px median %.2f p95 %.2f p99 %.2f\n", scores[NG / 2],
           ds[NG / 2], ds[NG * 95 / 100], ds[NG * 99 / 100]);
    fflush(stdout);
    return grid;
}

const int WW = 3840, HH = 2400;
constexpr int TH = 1024;
float taps[TH][6];
// Precompute six-tap Lanczos weights for subpixel sampling.
void table() {
    for (int i = 0; i < TH; i++) {
        float sum = 0;
        for (int a = 0; a < 6; a++) {
            double d = M_PI * (a - 2 - (double)i / TH);
            sum += taps[i][a] = d == 0. ? 1.f : sin(d) * sin(d / 3.) * 3. / (d * d);
        }
        for (float &k : taps[i])
            k /= sum;
    }
}
V blend(V a, V b, float t) { return a + t * (b - a); }
float gray(V c) { return .27f * c.x + .59f * c.y + .14f * c.z; }
float sat(float x) { return clamp(x, 0.f, 1.f); }
float smooth(float x) {
    x = sat(x);
    return x * x * (3 - 2 * x);
}

struct Frame {
    Pix pix, delta;
    inline V operator()(float x, float y) const {
        float gx = max(0.f, x / step), gy = max(0.f, y / step);
        int u = (int)gx, v = (int)gy;
        const V *p = &delta[v * GW + u];
        gx -= u;
        gy -= v;
        V off = blend(blend(p[0], p[1], gx), blend(p[GW], p[GW + 1], gx), gy);
        x = clamp(x + off.x, 0.f, float(W - 1));
        y = clamp(y + off.y, 0.f, float(H - 1));
        u = (int)x;
        v = (int)y;
        float *xx = taps[(int)((x - u) * TH)], *yy = taps[(int)((y - v) * TH)];
        V col = 0;
        for (int j = 0; j < 6; j++) {
            V row = 0;
            const V *ln = &pix[clamp(v - 2 + j, 0, H - 1) * W];
            for (int i = 0; i < 6; i++)
                row += xx[i] * ln[clamp(u - 2 + i, 0, W - 1)];
            col += yy[j] * row;
        }
        V a = pix[v * W + u], b = pix[at(u + 1, v)], c = pix[at(u, v + 1)],
          d = pix[at(u + 1, v + 1)];

        // Limit overshoot at dark muntins and at the fine engraved edges.
        for (int i = 0; i < 3; i++) {
            float lo = min(min(a[i], b[i]), min(c[i], d[i])),
                  hi = max(max(a[i], b[i]), max(c[i], d[i]));
            float extra = min(4.f, .05f * (hi - lo));
            col[i] = clamp(col[i], lo - extra, hi + extra);
        }
        return col;
    }
};
float noise(int i) {
    unsigned n = i * 0x9e3779b9u;
    n ^= n >> 16;
    n *= 0x7feb352dU;
    n ^= n >> 15;
    n *= 0x846ca68bU;
    n ^= n >> 16;
    return ((n & 255) + ((n >> 8) & 255) + ((n >> 16) & 255)) / 255.f - 1.5f;
}
void render(const string &name, const F &reference) {
    Frame frame{readpng(name + ".png"), {}};
    frame.delta = offsets(reference, signal(frame.pix));
    vector<V> buf(WW * HH);
    vector<uint8_t> out(WW * HH * 4);
    V *raw = buf.data();
    uint8_t *bytes = out.data();
    const Frame *src = &frame;
    dispatch_apply(HH, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(size_t j) {
      float y = (j + .5f) * W / WW - .5f + (H - HH * float(W) / WW) * .5f;
      for (int i = 0; i < WW; i++) {
          float x = (i + .5f) * W / WW - .5f;
          raw[j * WW + i] = (*src)(x, y);
      }
    });
    dispatch_apply(HH, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(size_t jj) {
      int j = (int)jj;
      for (int i = 0; i < WW; i++) {
          int k = j * WW + i;
          V c = raw[k];
          float l = gray(c);
          if (i >= 2 && i < WW - 2 && j >= 2 && j < HH - 2) {
              const V *p = raw + k;
              float near = gray(p[-1] + p[1] + p[-WW] + p[WW]) * .25f;
              float far = gray(p[-2] + p[2] + p[-2 * WW] + p[2 * WW]) * .25f;
              float detail = .61f * (l - near) + .075f * (l - far);
              float limit = min(8.f, max(1.f, .12f * min(l, 255.f - l)));
              float sharp = detail / (1.f + abs(detail) / limit);
              c += sharp;
          }
          c += noise(k) * (.6f + 1.7f * smooth(l / 55.f) * smooth((255.f - l) / 45.f));
          for (int ch = 0; ch < 3; ch++)
              bytes[k * 4 + ch] = clamp(int(c[ch] + .5f), 0, 255);
          bytes[k * 4 + 3] = 255;
      }
    });
    auto f = fopen(("renders/" + name + ".rgba").c_str(), "wb");
    if (!f || fwrite(out.data(), 1, out.size(), f) != out.size() || fclose(f) != 0) {
        perror(name.c_str());
        exit(3);
    }
    printf("%s complete\n", name.c_str());
    fflush(stdout);
}
int main(int argc, char **argv) {
    table();
    const auto reference = signal(readpng("day.png"));
    for (int i = 1; i < argc; i++)
        render(argv[i], reference);
    return 0;
}

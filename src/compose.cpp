#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <dispatch/dispatch.h>
#include <map>
#include <string>
#include <vector>
using namespace std;
constexpr int W = 3840, H = 2400, N = W * H;
using V = float __attribute__((ext_vector_type(4)));
using B = unsigned char __attribute__((ext_vector_type(4)));
using Plane = vector<B>;
map<string, Plane> buffers;
const B *load(string name) {
    if (!buffers.count(name)) {
        auto f = fopen(("renders/" + name + ".rgba").c_str(), "rb");
        auto &p = buffers[name];
        p.resize(N);
        if (!f || fread(p.data(), 4, N, f) != N)
            exit(4);
        fclose(f);
    }
    return buffers[name].data();
}
inline float sat(float t) { return clamp(t, 0.f, 1.f); }
inline float sm(float t) {
    t = sat(t);
    return t * t * (3 - 2 * t);
}
inline float sq(float t) { return t * t; }
inline V mix(V a, V b, float t) { return a + t * (b - a); }
inline float gray(V c) { return .26f * c.x + .61f * c.y + .13f * c.z; }
inline V pixel(B a) { return __builtin_convertvector(a, V); }
inline V tone(V c, float contrast, float gain, float saturation) {
    float l = gray(c);
    V color = (l + (c - l) * saturation);
    return color * (gain + contrast * (l - 130.f) / 150.f);
}
int main() {
    const B *morning = load("day"), *high = load("high"), *noon = load("noon"),
            *afternoon = load("afternoon"), *night = load("night"), *early = load("early"),
            *sunset = load("sunset"), *gold = load("gold"), *before = load("before"),
            *after = load("after"), *dawn = load("dawn"), *twilight = load("twilight");
    vector<Plane> out(16);
    for (auto &p : out)
        p.resize(N);
    array<B *, 16> pix;
    for (int i = 0; i < 16; i++)
        pix[i] = out[i].data();
    dispatch_apply(H, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(size_t j) {
      float y = (j + .5f) * 1585.f / W + .69f;
      for (int i = 0; i < W; i++) {
          int k = W * j + i;
          float x = (i + .5f) * 1585.f / W - .5f;
          // Shape the blends in source coordinates so the lamp and sun retain their outlines.
          float lamp = sm(2.3f - 1.3f * (sq((x - 1142) / 51.f) + sq((y - 150) / 39.f)));
          float backWall =
              sm((x - 612) / 22) * sm((769 - x) / 39) * sm((y - 102) / 51) * sm((390 - y) / 55);
          float window =
              sm((x - 276) / 20) * sm((626 - x) / 20) * sm((y - 147) / 21) * sm((374 - y) / 17);
          float sun = sm(1.55f - .7f * (sq((x - 349) / 60.f) + sq((y - 281) / 35.f)));
          float hazy = sm((y - 320) / 65.f) * sm((605 - y) / 50.f) * sm((x - 270) / 80.f) *
                       sm((760 - x) / 80.f);
          float side = sm((x - 370) / 690);
          // Frame zero is the Finder thumbnail. The sequence wraps from early morning to
          // midmorning.
          V C[16];
          V n = pixel(night[k]);
          C[0] = tone(pixel(morning[k]), .021f, .989f, .97f);
          C[2] = tone(mix(pixel(high[k]), pixel(noon[k]), .13f + .14f * hazy), .005f, 1.013f, .98f);
          C[4] = mix(pixel(afternoon[k]), pixel(high[k]), .84f * backWall);
          C[5] = mix(pixel(gold[k]), pixel(high[k]) * (V){.92f, .78f, .64f, 1.f}, .88f * backWall);
          C[6] = pixel(sunset[k]);
          C[7] = mix(pixel(after[k]), n, lamp);
          C[8] = mix(mix(pixel(twilight[k]), n, side * .22f), n, lamp);
          C[10] = n;
          C[12] = mix(pixel(before[k]), n, lamp);
          C[15] = tone(pixel(early[k]), .04f, .951f, .98f);
          C[13] = mix(tone(pixel(dawn[k]), .18f, .935f, 1.04f), C[15], .125f * (1.f - window));
          C[14] = mix(C[13], C[15], .5f - .36f * sun);
          C[1] = mix(C[0], C[2], .54f + .08f * window);
          C[3] = mix(C[2], C[4], .52f);
          C[9] = mix(C[8], n, .57f - .10f * window);
          C[11] = mix(n, C[12], .405f + .095f * window);
          for (int frame = 0; frame < 16; frame++) {
              V a = C[frame];
              a.w = 255.f;
              for (int h = 0; h < 3; h++)
                  a[h] = clamp(a[h] + .5f, 0.f, 255.f);
              pix[frame][k] = __builtin_convertvector(a, B);
          }
      }
    });
    for (int i = 0; i < 16; i++) {
        auto f = fopen(("frames/" + to_string(i) + ".rgba").c_str(), "wb");
        if (!f || fwrite(out[i].data(), 4, N, f) != N || fclose(f) != 0) {
            perror("frame");
            exit(3);
        }
    }
}

// Moving average over 8 samples, like smoothing a noisy sensor.
// Keeps the last 8 samples in variables, so it juggles about 12 values.
int in[64], out[64];
volatile int seed = 7;

__attribute__((noinline)) void smooth(const int *x, int *y, int count) {
    int a = 0, b = 0, c = 0, d = 0, e = 0, f = 0, g = 0, h = 0;
    for (int i = 0; i < count; i++) {
        h = g; g = f; f = e; e = d; d = c; c = b; b = a; a = x[i];
        y[i] = (a + b + c + d + e + f + g + h) >> 3;
    }
}

int main(void) {
    unsigned s = seed;          // make 64 fake sensor readings
    for (int i = 0; i < 64; i++) {
        s ^= s << 13; s ^= s >> 17; s ^= s << 5;
        in[i] = s & 1023;
    }
    smooth(in, out, 64);
    unsigned total = 0;
    for (int i = 0; i < 64; i++) total = (total << 1 | total >> 31) ^ out[i];
    return total;
}

// The mixing step from ChaCha20 encryption. Juggles 16 values at once,
// so it should struggle when the CPU only has 16 registers.
typedef unsigned int u32;

#define ROTL(x, n) (((x) << (n)) | ((x) >> (32 - (n))))
#define QR(a, b, c, d)                   \
    a += b; d ^= a; d = ROTL(d, 16);     \
    c += d; b ^= c; b = ROTL(b, 12);     \
    a += b; d ^= a; d = ROTL(d, 8);      \
    c += d; b ^= c; b = ROTL(b, 7);

volatile u32 s[16] = {0x61707865, 0x3320646e, 0x79622d32, 0x6b206574,
                      1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12};

int main(void) {
    u32 x0 = s[0],  x1 = s[1],  x2 = s[2],   x3 = s[3];
    u32 x4 = s[4],  x5 = s[5],  x6 = s[6],   x7 = s[7];
    u32 x8 = s[8],  x9 = s[9],  x10 = s[10], x11 = s[11];
    u32 x12 = s[12], x13 = s[13], x14 = s[14], x15 = s[15];

    for (int i = 0; i < 10; i++) {
        QR(x0, x4, x8,  x12)  QR(x1, x5, x9,  x13)
        QR(x2, x6, x10, x14)  QR(x3, x7, x11, x15)
        QR(x0, x5, x10, x15)  QR(x1, x6, x11, x12)
        QR(x2, x7, x8,  x13)  QR(x3, x4, x9,  x14)
    }
    // Squash everything into one number so we can compare answers
    return x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7
         + x8 + x9 + x10 + x11 + x12 + x13 + x14 + x15;
}

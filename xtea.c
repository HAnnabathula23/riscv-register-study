// XTEA: small encryption, 32 rounds. Juggles about 8 values at once.
typedef unsigned int u32;
volatile u32 key[4]  = {0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f};
volatile u32 text[2] = {0x41424344, 0x45464748};

int main(void) {
    u32 k[4] = {key[0], key[1], key[2], key[3]};
    u32 v0 = text[0], v1 = text[1], sum = 0;
    for (int i = 0; i < 32; i++) {
        v0 += (((v1 << 4) ^ (v1 >> 5)) + v1) ^ (sum + k[sum & 3]);
        sum += 0x9e3779b9;
        v1 += (((v0 << 4) ^ (v0 >> 5)) + v0) ^ (sum + k[(sum >> 11) & 3]);
    }
    return v0 ^ v1;             // standard test output: 497df3d0 72612cb5
}

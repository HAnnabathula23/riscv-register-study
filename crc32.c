// CRC32: the error check used by ZIP and PNG files. Juggles about 5 values.
typedef unsigned int u32;
volatile unsigned char msg[9] = {'1','2','3','4','5','6','7','8','9'};

int main(void) {
    u32 crc = 0xffffffff;
    for (int i = 0; i < 9; i++) {
        crc ^= msg[i];
        for (int bit = 0; bit < 8; bit++)
            crc = (crc & 1) ? (crc >> 1) ^ 0xedb88320 : crc >> 1;
    }
    return ~crc;                // the standard test answer is cbf43926
}

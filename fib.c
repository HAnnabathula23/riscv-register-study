// Fibonacci: the 40th number, done 10 times. Juggles about 4 values at once.
volatile int n = 40;

__attribute__((noinline)) unsigned fib(int count) {
    unsigned a = 0, b = 1;
    for (int i = 0; i < count; i++) {
        unsigned next = a + b;
        a = b;
        b = next;
    }
    return a;
}

int main(void) {
    unsigned answer = 0;
    for (int r = 0; r < 10; r++) answer = fib(n);
    return answer;              // should be 102334155 (06197ecb in hex)
}

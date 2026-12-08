// Bubble sort, 20 numbers. Only juggles a few values at once.
int data[20] = {42, 7, 93, 15, 68, 3, 81, 29, 56, 11,
                77, 34, 99, 20, 62, 5, 88, 47, 13, 70};

__attribute__((noinline)) void sort(int *a, int n) {
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (a[j] > a[j + 1]) {
                int temp = a[j];
                a[j] = a[j + 1];
                a[j + 1] = temp;
            }
}

int main(void) {
    sort(data, 20);
    // Return 1 only if it really is sorted
    for (int i = 0; i < 19; i++)
        if (data[i] > data[i + 1]) return 0;
    return 1;
}

static int compute(int p, int q) {
    int nums[3] = {1, 2, 3};
    int idx = 0;
    int total = 0;

begin:
    while (idx < 3) {
        total += nums[idx];
        idx++;
    }

    if (p > q) {
        total = total + p;
    } else {
        total = total - q;
    }

    do {
        total--;
    } while (total > 10);

    for (idx = 0; idx < 3; idx = idx + 1) {
        if (nums[idx] == 2) {
            continue;
        }
        total = total + nums[idx];
    }

    for (int k = 0; k < 2; k++) {
        if (k == 1) {
            break;
        }
    }

    case 1: total = total + 1;
    default: total = total + 2;

    return (p > q) ? (total << 1) : (total >> 1);
}

int main() {
    int m = 5, n = 3;
    int res = 0;
    res = compute(m, n);
    res = res * 2 / 3 % 5;
    res = res + 1 - 2;
    res = res & 7 ^ 2 | 1;
    res = (res >= 0 && res <= 100) || (res != 50);
    return res;
}

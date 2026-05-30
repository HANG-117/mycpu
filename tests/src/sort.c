// ==============================================================================
// test_sort.c - 多种排序算法对比测试
// 测试重点：密集的比较-分支、大量数组索引寻址、循环嵌套、
//          多种排序算法的不同内存访问模式、间接跳转
// ==============================================================================

#include <stdint.h>

#pragma GCC push_options
#pragma GCC optimize ("O0")

#define N 40

int32_t arr_orig[N];  // 原始数组 (固定值)
int32_t arr[N];       // 工作数组

// ==========================================
// 1. 冒泡排序 (O(N^2), 密集 Load/Store + 比较)
// ==========================================
void bubble_sort(int32_t a[], int n) {
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < n - 1 - i; j++) {
            if (a[j] > a[j + 1]) {
                int32_t t = a[j];
                a[j] = a[j + 1];
                a[j + 1] = t;
            }
        }
    }
}

// ==========================================
// 2. 插入排序
// ==========================================
void insertion_sort(int32_t a[], int n) {
    for (int i = 1; i < n; i++) {
        int32_t key = a[i];
        int j = i - 1;
        while (j >= 0 && a[j] > key) {
            a[j + 1] = a[j];
            j--;
        }
        a[j + 1] = key;
    }
}

// ==========================================
// 3. 选择排序
// ==========================================
void selection_sort(int32_t a[], int n) {
    for (int i = 0; i < n - 1; i++) {
        int min_idx = i;
        for (int j = i + 1; j < n; j++) {
            if (a[j] < a[min_idx]) {
                min_idx = j;
            }
        }
        if (min_idx != i) {
            int32_t t = a[i];
            a[i] = a[min_idx];
            a[min_idx] = t;
        }
    }
}

// ==========================================
// 4. 希尔排序 (变步长插入排序)
// ==========================================
void shell_sort(int32_t a[], int n) {
    for (int gap = n / 2; gap > 0; gap /= 2) {
        for (int i = gap; i < n; i++) {
            int32_t key = a[i];
            int j = i;
            while (j >= gap && a[j - gap] > key) {
                a[j] = a[j - gap];
                j -= gap;
            }
            a[j] = key;
        }
    }
}

// ==========================================
// 5. 验证排序结果
// ==========================================
int verify_sorted(int32_t a[], int n) {
    for (int i = 0; i < n - 1; i++) {
        if (a[i] > a[i + 1]) return 0;
    }
    return 1;
}

// ==========================================
// 6. 拷贝数组
// ==========================================
void copy_array(int32_t dst[], int32_t src[], int n) {
    for (int i = 0; i < n; i++) {
        dst[i] = src[i];
    }
}

// ==========================================
// 主函数
// ==========================================
// 排序初始值 (全局，避免 memcpy)
int32_t init_vals[N] = {
    42, 17, 89, 3, 56, 99, 24, 78, 12, 65,
    42, 17, 89, 3, 56, 99, 24, 78, 12, 65,
    100, 0, -5, 33, 71, 50, 88, 19, 44, 61,
    -100, 127, 1, 200, -50, 75, 90, 11, 55, 81
};

int main() {
    int all_passed = 1;

    copy_array(arr_orig, init_vals, N);

    // ---------- 冒泡排序 ----------
    copy_array(arr, arr_orig, N);
    bubble_sort(arr, N);
    if (!verify_sorted(arr, N)) all_passed = 0;
    if (arr[0] != -100 || arr[N - 1] != 200) all_passed = 0;

    // ---------- 插入排序 ----------
    copy_array(arr, arr_orig, N);
    insertion_sort(arr, N);
    if (!verify_sorted(arr, N)) all_passed = 0;
    if (arr[0] != -100 || arr[N - 1] != 200) all_passed = 0;

    // ---------- 选择排序 ----------
    copy_array(arr, arr_orig, N);
    selection_sort(arr, N);
    if (!verify_sorted(arr, N)) all_passed = 0;
    if (arr[0] != -100 || arr[N - 1] != 200) all_passed = 0;

    // ---------- 希尔排序 ----------
    copy_array(arr, arr_orig, N);
    shell_sort(arr, N);
    if (!verify_sorted(arr, N)) all_passed = 0;
    if (arr[0] != -100 || arr[N - 1] != 200) all_passed = 0;

    // ---------- 结果输出 ----------
    if (all_passed) {
        __asm__ volatile ("li gp, 1");
    } else {
        __asm__ volatile ("li gp, 2");
    }

    __asm__ volatile (
        "li a7, 93\n"
        "li a0, 0\n"
        "ecall"
    );

    while(1);
    return 0;
}

#pragma GCC pop_options

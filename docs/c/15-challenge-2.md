# Chapter 15 도전! 프로그래밍 2

## 학습 목표

- 함수가 데이터를 읽기만 하는지, 바꾸는지, 결과를 몇 개 내는지에 따라 매개변수 모양(`int`, `const int *`, `int *`, 결과용 포인터)을 고를 수 있다.
- 배열 안의 칸 하나를 찾아 그 주소를 돌려주고, 못 찾으면 `NULL`을 돌려주는 함수를 만들 수 있다.
- 입력 → 처리 → 출력을 함수 원형 목록으로 먼저 설계한 뒤, 배열과 길이를 넘기는 함수들로 성적 통계와 정렬 프로그램을 완성할 수 있다.
- 포인터를 `'\0'`까지 한 칸씩 옮기며 문자열의 길이를 세고, 글자를 바꾸고, 회문인지 판별할 수 있다.
- 문자열 포인터 배열과 정수 배열을 함께 써서 메뉴로 움직이는 아이템 가방 프로그램을 만들 수 있다.
- 포인터 매개변수에 `&` 빠뜨리기, 함수 안에서 `sizeof`로 배열 길이 구하기, `const` 칸 바꾸기, 지역 변수 주소 돌려주기를 찾아 고칠 수 있다.

## 본문

### 15-1 매개변수 모양 고르기

함수를 만들 때 가장 먼저 정할 것은 그 함수가 받은 데이터를 **읽기만 하는지, 바꾸는지**, 그리고 **결과가 몇 개인지**입니다. 이 답에 따라 매개변수의 모양이 정해집니다.

| 함수가 하는 일 | 매개변수 모양 | 호출 모양 | 쓰는 곳 |
|---|---|---|---|
| 값을 받아 계산하고 결과 하나를 돌려줌 | `int x` | `f(x)` | 제곱, 평균 |
| 배열을 읽기만 함 | `const int *arr, int n` | `f(a, n)` | 출력, 합계, 최댓값 |
| 배열의 칸을 바꿈 | `int *arr, int n` | `f(a, n)` | 입력받아 채우기, 정렬 |
| 변수 하나를 바꿈 | `int *p` | `f(&x)` | 레벨 올리기, 두 값 바꾸기 |
| 결과를 두 개 이상 냄 | 결과를 받을 변수마다 `int *` | `f(a, n, &min, &max)` | 최솟값과 최댓값 |
| 문자열을 읽기만 함 | `const char *s` | `f(word)` | 길이 세기, 글자 세기 |
| 문자열을 바꿈 | `char *s` | `f(word)` | 대문자로 바꾸기 |

표를 읽을 때 기억할 점은 세 가지입니다.

- 배열 이름 `a`는 첫 칸의 주소이므로 `&` 없이 넘깁니다. 함수는 주소만 받아서 칸이 몇 개인지 모르므로 칸 개수 `n`을 따로 함께 넘깁니다.
- 변수 하나를 함수가 바꾸게 하려면 변수의 주소를 `&x`로 넘기고, 함수 안에서는 `*p`로 그 칸에 씁니다. 값만 넘기면 복사본이 바뀔 뿐 원래 변수는 그대로입니다.
- `const`는 "이 함수는 가리키는 칸을 바꾸지 않는다"는 표시입니다. 읽기만 하는 함수에 `const`를 붙여 두면, 실수로 칸을 바꾸는 코드를 썼을 때 컴파일러가 오류로 알려 줍니다(15-8).

세 가지 모양을 한 프로그램에서 써 보면 다음과 같습니다.

```c
#include <stdio.h>

void print_array(const int *arr, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

void add_all(int *arr, int n, int amount)
{
    int i;

    for (i = 0; i < n; i++)
    {
        arr[i] += amount;
    }
}

void level_up(int *p)
{
    *p = *p + 1;
}

int main(void)
{
    int stats[3] = { 10, 20, 30 };
    int level = 1;

    print_array(stats, 3);
    add_all(stats, 3, 5);
    print_array(stats, 3);

    level_up(&level);
    printf("레벨: %d\n", level);
    return 0;
}
```

**출력**

```text
10 20 30
15 25 35
레벨: 2
```

**코드 해석**

- `print_array`는 칸을 읽어서 출력만 하므로 `const int *arr`입니다. 첫 줄 `10 20 30`이 그 결과입니다.
- `add_all`은 칸마다 `amount`를 더해야 하므로 `const`가 없는 `int *arr`입니다. `arr`에는 `stats`의 첫 칸 주소가 들어 있어서, `arr[i] += amount;`는 `main`의 `stats[i]`를 직접 바꿉니다. 그래서 다시 출력한 둘째 줄이 `15 25 35`입니다.
- `level_up`은 변수 하나를 바꾸므로 `level`의 주소 `&level`을 받습니다. `*p = *p + 1;`은 `p`가 가리키는 칸, 즉 `main`의 `level`을 1에서 2로 바꿉니다.

`level_up(&level)`을 호출했을 때의 메모리를 그리면 다음과 같습니다.

```text
main                            level_up
+-------+---+                   +---+-----------------+
| level | 1 |  <--------------- | p | level의 주소      |
+-------+---+                   +---+-----------------+

*p = *p + 1;  실행 뒤

+-------+---+                   +---+-----------------+
| level | 2 |  <--------------- | p | level의 주소      |
+-------+---+                   +---+-----------------+
```

`p`도 매개변수라서 복사본이지만, 복사된 것이 **주소**입니다. 주소를 따라가면 `main`의 `level` 칸에 닿기 때문에 함수 안에서 원래 변수를 바꿀 수 있습니다.

### 15-2 칸의 주소를 돌려주는 함수

함수는 값뿐 아니라 주소도 돌려줄 수 있습니다. 배열에서 조건에 맞는 칸을 찾아 **그 칸의 주소**를 돌려주면, 호출한 쪽이 그 주소로 칸을 바로 바꿀 수 있습니다. 찾지 못했을 때는 "아무 칸도 가리키지 않음"을 뜻하는 `NULL`을 돌려줍니다.

아래 프로그램은 몬스터 4마리의 HP 배열에서 HP가 0인 첫 번째 몬스터를 찾아 HP를 100으로 되살립니다.

```c
#include <stdio.h>

int *find_value(int *arr, int n, int target)
{
    int i;

    for (i = 0; i < n; i++)
    {
        if (arr[i] == target)
        {
            return &arr[i];
        }
    }
    return NULL;
}

int main(void)
{
    int hp[4] = { 30, 0, 45, 0 };
    int *p = find_value(hp, 4, 0);

    if (p != NULL)
    {
        *p = 100;
    }
    printf("%d %d %d %d\n", hp[0], hp[1], hp[2], hp[3]);

    p = find_value(hp, 4, 999);
    if (p == NULL)
    {
        printf("999는 없습니다.\n");
    }
    return 0;
}
```

**출력**

```text
30 100 45 0
999는 없습니다.
```

**코드 해석**

- 반환형 `int *`는 "`int` 칸의 주소를 돌려준다"는 뜻입니다.
- 첫 호출에서 `i`가 1일 때 `arr[1] == 0`이 참이므로 `&arr[1]`, 즉 `hp[1]`의 주소를 돌려주고 함수가 바로 끝납니다. 3번 칸의 0은 보지 않습니다.
- `main`은 받은 주소를 `p`에 담고 `*p = 100;`으로 `hp[1]`을 100으로 바꿉니다. 그래서 `30 100 45 0`이 출력됩니다.
- 두 번째 호출은 999가 어느 칸에도 없어서 반복이 끝까지 돈 뒤 `return NULL;`에 닿습니다.
- 돌려받은 포인터는 반드시 `NULL`인지 먼저 확인하고 씁니다. `NULL`인 포인터로 `*p = 100;`을 실행하면 프로그램이 비정상 종료됩니다.

```text
hp      [0]   [1]   [2]   [3]
       | 30 |  0  | 45 |  0  |
               ^
               |
p  -----------+   find_value가 돌려준 &arr[1]
```

이 함수가 주소를 돌려줘도 안전한 이유는, 돌려주는 칸이 함수 안의 지역 변수가 아니라 `main`의 배열 `hp`에 있기 때문입니다. 함수가 끝나도 `hp`는 그대로 남아 있습니다. 함수 안의 지역 변수 주소를 돌려주면 안 되는 이유는 15-8에서 다시 봅니다.

### 15-3 예제 1: 성적 통계

**문제**: 학생 수 `n`(1 이상 100 이하)과 점수 `n`개를 입력받아 최고 점수, 최저 점수, 평균(소수 둘째 자리까지), 평균 이상인 학생 수를 출력합니다.

**입력**

```text
5
80 95 70 100 65
```

**출력**

```text
최고: 100
최저: 65
평균: 82.00
평균 이상: 2명
```

#### 설계: 함수 원형부터 적기

프로그램이 조금 길어지면 코드를 바로 쓰지 않고 다음 순서로 설계합니다.

1. 입력과 출력의 예를 먼저 적습니다. 위의 입력과 출력이 그것입니다.
2. 처리 과정을 단계로 나눕니다. 점수 입력, 최고와 최저 찾기, 평균 구하기, 평균 이상 세기의 네 단계입니다.
3. 단계마다 함수 원형을 적습니다. 매개변수 모양은 15-1의 표로 고릅니다.
4. `main`에서는 함수를 순서대로 호출만 하고, 함수 내용은 하나씩 채웁니다.

| 단계 | 함수 원형 | 이렇게 정한 이유 |
|---|---|---|
| 점수 입력 | `void read_scores(int *arr, int n);` | 배열의 칸에 값을 써야 하므로 `const`가 없습니다 |
| 최고와 최저 | `void find_min_max(const int *arr, int n, int *minOut, int *maxOut);` | 결과가 두 개라서 결과를 받을 변수의 주소를 두 개 받습니다 |
| 평균 | `double get_average(const int *arr, int n);` | 결과가 하나라서 `return`으로 돌려줍니다 |
| 평균 이상 세기 | `int count_at_least(const int *arr, int n, double limit);` | 읽기만 하고 개수 하나를 돌려줍니다 |

#### 완성 코드

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void read_scores(int *arr, int n);
void find_min_max(const int *arr, int n, int *minOut, int *maxOut);
double get_average(const int *arr, int n);
int count_at_least(const int *arr, int n, double limit);

int main(void)
{
    int scores[100];
    int n = 0;
    int min = 0;
    int max = 0;
    double avg;

    scanf("%d", &n);
    read_scores(scores, n);

    find_min_max(scores, n, &min, &max);
    avg = get_average(scores, n);

    printf("최고: %d\n", max);
    printf("최저: %d\n", min);
    printf("평균: %.2f\n", avg);
    printf("평균 이상: %d명\n", count_at_least(scores, n, avg));
    return 0;
}

void read_scores(int *arr, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        scanf("%d", arr + i);
    }
}

void find_min_max(const int *arr, int n, int *minOut, int *maxOut)
{
    int i;

    *minOut = arr[0];
    *maxOut = arr[0];
    for (i = 1; i < n; i++)
    {
        if (arr[i] < *minOut)
        {
            *minOut = arr[i];
        }
        if (arr[i] > *maxOut)
        {
            *maxOut = arr[i];
        }
    }
}

double get_average(const int *arr, int n)
{
    int i;
    int sum = 0;

    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return (double)sum / n;
}

int count_at_least(const int *arr, int n, double limit)
{
    int i;
    int count = 0;

    for (i = 0; i < n; i++)
    {
        if (arr[i] >= limit)
        {
            count++;
        }
    }
    return count;
}
```

**입력 1**

```text
5
80 95 70 100 65
```

**출력 1**

```text
최고: 100
최저: 65
평균: 82.00
평균 이상: 2명
```

**입력 2** (학생이 한 명일 때)

```text
1
77
```

**출력 2**

```text
최고: 77
최저: 77
평균: 77.00
평균 이상: 1명
```

**코드 해석**

- 맨 위 네 줄은 함수 원형입니다. 원형이 목차 역할을 하므로 `main`을 위에 두고 프로그램 전체 흐름을 먼저 읽을 수 있습니다.
- `read_scores`의 `scanf("%d", arr + i);`에서 `arr + i`는 `arr`에서 `i`칸 뒤의 주소이므로 `&arr[i]`와 같습니다. `scanf`는 주소를 받는 함수라서 `arr + i`를 그대로 넘깁니다.
- `main`의 `scores`는 초기화하지 않았지만 `read_scores`가 `n`칸을 모두 채운 뒤에 읽으므로 쓰레기값이 쓰이지 않습니다.
- `get_average`는 `(double)sum / n`으로 실수 나눗셈을 합니다. 410을 5로 나눈 82.0을 `%.2f`로 출력해 `82.00`입니다.
- `count_at_least`의 `arr[i] >= limit`에서 정수 `arr[i]`는 자동으로 실수로 바뀌어 82.0과 비교됩니다. 82.0 이상인 95와 100, 두 명입니다.
- 입력 2처럼 한 명뿐이면 `find_min_max`의 반복은 `i = 1`에서 `1 < 1`이 거짓이라 한 번도 돌지 않고, 최고와 최저가 모두 첫 칸의 77입니다.

`find_min_max`가 결과 두 개를 돌려주는 방법을 그림으로 보면 다음과 같습니다. `minOut`과 `maxOut`에는 `main`의 `min`과 `max`의 주소가 들어 있어서, `*minOut`에 쓰는 것이 곧 `min`에 쓰는 것입니다.

```text
main                              find_min_max
+-----+-----+                     +--------+-------------+
| min |  65 |  <----------------- | minOut | min의 주소    |
+-----+-----+                     +--------+-------------+
| max | 100 |  <----------------- | maxOut | max의 주소    |
+-----+-----+                     +--------+-------------+
```

`return`으로는 값을 하나만 돌려줄 수 있습니다. 결과가 둘 이상이면 이렇게 결과를 담을 변수의 주소를 받아서 함수가 직접 써 넣습니다. 입력 1에서 반복이 도는 동안 두 칸은 이렇게 바뀝니다.

| `i` | `arr[i]` | 비교 뒤 `*minOut` (`min`) | 비교 뒤 `*maxOut` (`max`) |
|---|---|---|---|
| 시작 | 80 | 80 | 80 |
| 1 | 95 | 80 | 95 |
| 2 | 70 | 70 | 95 |
| 3 | 100 | 70 | 100 |
| 4 | 65 | 65 | 100 |

### 15-4 예제 2: 정렬 함수 만들기

**문제**: 개수 `n`(1 이상 100 이하)과 정수 `n`개를 입력받아, 정렬 전 배열과 작은 값부터 큰 값 순서(오름차순)로 정렬한 배열을 출력합니다.

**입력**

```text
5
29 10 14 37 13
```

**출력**

```text
정렬 전: 29 10 14 37 13
정렬 후: 10 13 14 29 37
```

#### 정렬 방법: 선택 정렬

0번 칸부터 차례로, **그 칸부터 끝까지에서 가장 작은 값을 찾아 그 칸과 맞바꿉니다.** 한 번 바꿀 때마다 맨 앞의 한 칸이 제자리를 찾습니다. 이 방법을 **선택 정렬**이라고 합니다.

| 단계 `i` | 찾는 범위 | 찾은 최솟값 (위치) | 바꾸는 칸 | 바꾼 뒤 배열 |
|---|---|---|---|---|
| 시작 | | | | 29 10 14 37 13 |
| 0 | 0~4번 칸 | 10 (1) | 0번과 1번 | 10 29 14 37 13 |
| 1 | 1~4번 칸 | 13 (4) | 1번과 4번 | 10 13 14 37 29 |
| 2 | 2~4번 칸 | 14 (2) | 2번과 2번 (그대로) | 10 13 14 37 29 |
| 3 | 3~4번 칸 | 29 (4) | 3번과 4번 | 10 13 14 29 37 |

칸이 5개면 4단계면 충분합니다. 마지막 칸은 남은 값이 하나뿐이라 저절로 가장 큰 값이 됩니다.

이 과정을 함수 네 개로 나눕니다.

| 함수 | 하는 일 | 매개변수 모양 |
|---|---|---|
| `swap` | 두 칸의 값을 맞바꿈 | 바꿀 두 칸의 주소 `int *a, int *b` |
| `find_min_index` | `start`번 칸부터 끝까지에서 가장 작은 값의 위치를 돌려줌 | 읽기만 하므로 `const int *arr` |
| `sort_ascending` | 위 두 함수로 배열 전체를 정렬 | 칸을 바꾸므로 `int *arr` |
| `print_array` | 제목과 배열을 한 줄에 출력 | 제목 `const char *label`, 배열 `const int *arr` |

#### 완성 코드

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

int find_min_index(const int *arr, int start, int n)
{
    int i;
    int minIndex = start;

    for (i = start + 1; i < n; i++)
    {
        if (arr[i] < arr[minIndex])
        {
            minIndex = i;
        }
    }
    return minIndex;
}

void sort_ascending(int *arr, int n)
{
    int i;
    int minIndex;

    for (i = 0; i < n - 1; i++)
    {
        minIndex = find_min_index(arr, i, n);
        swap(&arr[i], &arr[minIndex]);
    }
}

void print_array(const char *label, const int *arr, int n)
{
    int i;

    printf("%s", label);
    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

int main(void)
{
    int nums[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }

    print_array("정렬 전: ", nums, n);
    sort_ascending(nums, n);
    print_array("정렬 후: ", nums, n);
    return 0;
}
```

**출력**

```text
정렬 전: 29 10 14 37 13
정렬 후: 10 13 14 29 37
```

**코드 해석**

- `sort_ascending`은 아무것도 돌려주지 않는데도 `main`의 `nums`가 정렬되었습니다. `nums`를 넘기면 첫 칸의 주소가 넘어가서, 함수가 `main`의 칸들을 직접 바꾸기 때문입니다.
- `swap(&arr[i], &arr[minIndex]);`는 배열의 두 칸의 주소를 넘깁니다. `swap` 안의 `a`와 `b`는 배열 칸을 가리키므로 `*a`와 `*b`를 바꾸면 배열의 두 칸이 바뀝니다.
- `find_min_index`는 `int *`인 `arr`를 `const int *` 매개변수로 받습니다. 바꿀 수 있는 칸을 "읽기만 하겠다"는 함수에 넘기는 것은 문제가 없습니다.
- 단계 2처럼 `minIndex`가 `i`와 같으면 `swap`의 `a`와 `b`가 같은 칸을 가리킵니다. `temp`에 값을 보관하고 같은 칸에 같은 값을 다시 넣으므로 배열은 그대로입니다.
- `print_array`의 첫 매개변수 `const char *label`은 문자열 리터럴 `"정렬 전: "`의 첫 글자 주소를 받아 `%s`로 출력합니다. 제목만 바꿔서 같은 함수를 두 번 썼습니다.

단계 1에서 `swap`이 1번 칸과 4번 칸을 바꾸는 순간의 메모리는 이렇습니다.

```text
arr     [0]   [1]   [2]   [3]   [4]
       | 10 |  29 |  14 |  37 |  13 |
               ^                 ^
               |                 |
swap의  a -----+                 |
swap의  b -----------------------+

temp = *a;   temp = 29
*a = *b;     [1]에 13
*b = temp;   [4]에 29   ->  10 13 14 37 29
```

호출의 흐름은 `main` → `sort_ascending` → (`find_min_index`, `swap`)을 단계마다 반복하는 모양입니다.

```text
main
 ├─ print_array("정렬 전: ", ...)
 ├─ sort_ascending(nums, 5)
 │    ├─ i = 0: find_min_index → 1, swap(&arr[0], &arr[1])
 │    ├─ i = 1: find_min_index → 4, swap(&arr[1], &arr[4])
 │    ├─ i = 2: find_min_index → 2, swap(&arr[2], &arr[2])
 │    └─ i = 3: find_min_index → 4, swap(&arr[3], &arr[4])
 └─ print_array("정렬 후: ", ...)
```

### 15-5 예제 3: 포인터로 단어 분석하기

**문제**: 소문자로 된 영어 단어 하나(띄어쓰기 없음, 99글자 이하)를 입력받아 글자 수, 모음(a, e, i, o, u)의 개수, 대문자로 바꾼 단어를 출력합니다.

**입력**

```text
banana
```

**출력**

```text
길이: 6
모음: 3개
대문자: BANANA
```

#### 포인터로 문자열 걷기

문자열을 받은 함수는 첫 글자의 주소 `s`를 가지고 있습니다. `*s`로 지금 글자를 읽고, `s++`로 다음 글자로 옮기기를 `*s`가 `'\0'`이 될 때까지 반복하면 문자열 전체를 한 번 지나갑니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int str_length(const char *s)
{
    int len = 0;

    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int is_vowel(char c)
{
    return c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u';
}

int count_vowels(const char *s)
{
    int count = 0;

    while (*s != '\0')
    {
        if (is_vowel(*s))
        {
            count++;
        }
        s++;
    }
    return count;
}

void to_upper(char *s)
{
    while (*s != '\0')
    {
        if (*s >= 'a' && *s <= 'z')
        {
            *s = *s - 'a' + 'A';
        }
        s++;
    }
}

int main(void)
{
    char word[100];

    scanf("%s", word);
    printf("길이: %d\n", str_length(word));
    printf("모음: %d개\n", count_vowels(word));
    to_upper(word);
    printf("대문자: %s\n", word);
    return 0;
}
```

**입력 1**

```text
banana
```

**출력 1**

```text
길이: 6
모음: 3개
대문자: BANANA
```

**입력 2**

```text
programming
```

**출력 2**

```text
길이: 11
모음: 3개
대문자: PROGRAMMING
```

**코드 해석**

`str_length(word)`에서 `s`가 움직이는 모습을 표로 보면 다음과 같습니다.

| `s`가 가리키는 칸 | `*s` | `*s != '\0'` | 동작 뒤 `len` |
|---|---|---|---|
| `word[0]` | `'b'` | 참 | 1 |
| `word[1]` | `'a'` | 참 | 2 |
| `word[2]` | `'n'` | 참 | 3 |
| `word[3]` | `'a'` | 참 | 4 |
| `word[4]` | `'n'` | 참 | 5 |
| `word[5]` | `'a'` | 참 | 6 |
| `word[6]` | `'\0'` | 거짓 | 반복 끝, 6을 돌려줌 |

```text
word    [0]  [1]  [2]  [3]  [4]  [5]  [6]
        'b'  'a'  'n'  'a'  'n'  'a'  '\0'
         ^    ^    ^    ^    ^    ^    ^
   s:  처음  s++  s++  s++  s++  s++  여기서 멈춤
```

- `const char *s`는 "`s`가 가리키는 **글자**를 바꾸지 않는다"는 뜻입니다. `s` 자체를 다음 칸으로 옮기는 `s++`는 글자를 바꾸는 것이 아니므로 할 수 있습니다.
- `s`는 `word`의 첫 칸 주소를 복사해 받은 매개변수입니다. 함수 안에서 `s`를 옮겨도 `main`의 `word`에는 아무 영향이 없습니다. 그래서 `count_vowels(word)`는 다시 첫 글자부터 셉니다.
- `is_vowel`은 `||`로 이은 비교식의 결과(참이면 1, 거짓이면 0)를 그대로 돌려줍니다. `banana`의 모음은 `a` 세 개, `programming`의 모음은 `o`, `a`, `i` 세 개입니다.
- `to_upper`는 글자를 바꿔야 하므로 `const`가 없는 `char *s`입니다. `*s = *s - 'a' + 'A';`가 `main`의 `word` 칸에 대문자를 씁니다.

`main`에서 호출 순서도 중요합니다. `to_upper(word);`를 `count_vowels`보다 먼저 호출하면 단어가 `BANANA`로 바뀐 뒤에 모음을 세게 됩니다. `is_vowel`은 소문자만 모음으로 보므로 출력이 `모음: 0개`가 됩니다. 문자열을 바꾸는 함수는 그 문자열을 읽는 함수들을 다 부른 뒤에 부릅니다.

### 15-6 예제 4: 회문 판별

**문제**: 띄어쓰기 없는 영어 단어 하나를 입력받아, 앞에서 읽어도 뒤에서 읽어도 같은 단어(**회문**)인지 판별합니다.

포인터 두 개를 씁니다. `left`는 첫 글자에서 시작해 한 칸씩 오른쪽으로, `right`는 마지막 글자에서 시작해 한 칸씩 왼쪽으로 옮기면서 두 글자를 비교합니다. 한 번이라도 다르면 회문이 아닙니다.

```text
인덱스   [0]  [1]  [2]  [3]  [4]  [5]
s        'l'  'e'  'v'  'e'  'l'  '\0'
          ^                   ^
         left               right        첫 비교: 'l'과 'l'
               ^         ^
              left     right             둘째 비교: 'e'와 'e'
```

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int str_length(const char *s)
{
    int len = 0;

    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int is_palindrome(const char *s)
{
    int len = str_length(s);
    const char *left = s;
    const char *right = s + len - 1;
    int i;

    for (i = 0; i < len / 2; i++)
    {
        if (*left != *right)
        {
            return 0;
        }
        left++;
        right--;
    }
    return 1;
}

int main(void)
{
    char word[100];

    scanf("%s", word);
    if (is_palindrome(word))
    {
        printf("%s은(는) 회문입니다.\n", word);
    }
    else
    {
        printf("%s은(는) 회문이 아닙니다.\n", word);
    }
    return 0;
}
```

**입력 1**

```text
level
```

**출력 1**

```text
level은(는) 회문입니다.
```

**입력 2**

```text
hello
```

**출력 2**

```text
hello은(는) 회문이 아닙니다.
```

**입력 3**

```text
abba
```

**출력 3**

```text
abba은(는) 회문입니다.
```

**코드 해석**

- `s + len - 1`은 첫 글자에서 `len - 1`칸 뒤, 즉 마지막 글자의 주소입니다. `s + len`은 `'\0'`의 자리이므로 1을 뺍니다.
- `right--`는 포인터에서 1을 빼서 한 칸 앞의 글자로 옮깁니다. `char`는 1바이트라 주소가 1 줄어듭니다.
- 비교는 `len / 2`번이면 충분합니다. `level`은 5글자라 2번 비교하고, 가운데 `'v'`는 자기 자신과 짝이라 보지 않습니다. `abba`는 4글자라 `a`와 `a`, `b`와 `b`를 2번 비교합니다.
- `hello`는 첫 비교에서 `'h'`와 `'o'`가 달라 `return 0;`으로 바로 끝납니다. 나머지 글자는 볼 필요가 없습니다.
- `left`와 `right`는 글자를 읽기만 하므로 `const char *`입니다.

### 15-7 예제 5: 아이템 가방 메뉴

**문제**: 플레이어의 HP와 아이템 가방을 메뉴로 다루는 프로그램을 만듭니다. 아이템은 포션, 폭탄, 열쇠 세 가지이고, 처음 개수는 2개, 1개, 0개, HP는 50(최대 100)입니다.

| 메뉴 | 동작 |
|---|---|
| 1 | 가방의 아이템과 개수를 모두 보여 줌 |
| 2 | 아이템 번호를 입력받아 하나 사용. 개수가 0이면 사용할 수 없음. 포션을 쓰면 HP가 30 오르되 100을 넘지 않음 |
| 3 | 아이템 번호를 입력받아 하나 주움 |
| 0 | 종료 |

데이터는 배열 두 개로 둡니다. 아이템 이름은 문자열 포인터 배열 `names`, 개수는 정수 배열 `counts`입니다. 같은 인덱스끼리 한 아이템입니다.

```text
인덱스          [0]       [1]       [2]
names     |  "포션"   |  "폭탄"   |  "열쇠"   |   각 칸은 문자열 리터럴의 주소
counts    |    2      |    1      |    0      |
```

| 함수 | 하는 일 | 매개변수 모양 |
|---|---|---|
| `print_item` | 아이템 한 줄 출력 | 번호, 이름 `const char *name`, 개수 |
| `read_item` | 아이템 번호를 입력받아 돌려줌. 범위 밖이면 -1 | 아이템 종류 수 `int n` |
| `use_item` | 개수가 있으면 1 줄이고 1을, 없으면 0을 돌려줌 | 개수 칸의 주소 `int *count` |
| `heal` | HP를 올리되 최대를 넘지 않게 함 | HP의 주소 `int *hp` |

`use_item`은 결과가 두 가지입니다. 개수를 줄이는 일은 포인터로 `main`의 칸에 직접 하고, 성공했는지는 `return`으로 알립니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_item(int number, const char *name, int count)
{
    printf("  %d) %s x%d\n", number, name, count);
}

int read_item(int n)
{
    int item = -1;

    printf("아이템 번호 > ");
    scanf("%d", &item);
    if (item < 0 || item >= n)
    {
        printf("없는 번호입니다.\n");
        return -1;
    }
    return item;
}

int use_item(int *count)
{
    if (*count <= 0)
    {
        return 0;
    }
    *count = *count - 1;
    return 1;
}

void heal(int *hp, int amount, int maxHp)
{
    *hp = *hp + amount;
    if (*hp > maxHp)
    {
        *hp = maxHp;
    }
}

int main(void)
{
    const char *names[3] = { "포션", "폭탄", "열쇠" };
    int counts[3] = { 2, 1, 0 };
    int hp = 50;
    int menu = -1;
    int item = -1;
    int i;

    while (1)
    {
        printf("[HP %d] 1.가방 2.사용 3.줍기 0.종료 > ", hp);
        scanf("%d", &menu);

        if (menu == 0)
        {
            break;
        }

        switch (menu)
        {
        case 1:
            for (i = 0; i < 3; i++)
            {
                print_item(i, names[i], counts[i]);
            }
            break;
        case 2:
            item = read_item(3);
            if (item != -1)
            {
                if (use_item(&counts[item]))
                {
                    printf("%s을(를) 사용했습니다.\n", names[item]);
                    if (item == 0)
                    {
                        heal(&hp, 30, 100);
                    }
                }
                else
                {
                    printf("%s이(가) 없습니다.\n", names[item]);
                }
            }
            break;
        case 3:
            item = read_item(3);
            if (item != -1)
            {
                counts[item]++;
                printf("%s을(를) 주웠습니다.\n", names[item]);
            }
            break;
        default:
            printf("없는 메뉴입니다.\n");
            break;
        }
    }

    printf("게임을 마칩니다.\n");
    return 0;
}
```

**실행 화면** (`>` 뒤의 숫자는 키보드로 입력하고 Enter를 누른 것)

```text
[HP 50] 1.가방 2.사용 3.줍기 0.종료 > 1
  0) 포션 x2
  1) 폭탄 x1
  2) 열쇠 x0
[HP 50] 1.가방 2.사용 3.줍기 0.종료 > 2
아이템 번호 > 0
포션을(를) 사용했습니다.
[HP 80] 1.가방 2.사용 3.줍기 0.종료 > 2
아이템 번호 > 0
포션을(를) 사용했습니다.
[HP 100] 1.가방 2.사용 3.줍기 0.종료 > 2
아이템 번호 > 0
포션이(가) 없습니다.
[HP 100] 1.가방 2.사용 3.줍기 0.종료 > 3
아이템 번호 > 2
열쇠을(를) 주웠습니다.
[HP 100] 1.가방 2.사용 3.줍기 0.종료 > 2
아이템 번호 > 7
없는 번호입니다.
[HP 100] 1.가방 2.사용 3.줍기 0.종료 > 1
  0) 포션 x0
  1) 폭탄 x1
  2) 열쇠 x1
[HP 100] 1.가방 2.사용 3.줍기 0.종료 > 0
게임을 마칩니다.
```

**코드 해석**

- `names[i]`는 `i`번 아이템 이름의 첫 글자 주소이고, `print_item`의 `const char *name`이 그 주소를 받아 `%s`로 출력합니다.
- `use_item(&counts[item])`은 개수 배열의 칸 하나의 주소를 넘깁니다. `*count = *count - 1;`이 `main`의 `counts[item]`을 직접 줄입니다.
- 첫 번째 포션 사용: `counts[0]`이 2에서 1이 되고 1을 돌려주므로 `heal(&hp, 30, 100)`이 불려 HP가 50에서 80이 됩니다.
- 두 번째 포션 사용: HP가 80 + 30 = 110이 되었다가 `if (*hp > maxHp)`에 걸려 100으로 맞춰집니다.
- 세 번째 포션 사용: `counts[0]`이 0이라 `use_item`이 개수를 건드리지 않고 0을 돌려주므로 "포션이(가) 없습니다."가 나옵니다.
- 아이템 번호 7은 `read_item`의 `item >= n` 검사에 걸려 -1이 돌아옵니다. 이 검사가 없으면 `counts[7]`처럼 배열 밖의 칸을 바꾸게 됩니다.
- 메뉴 0을 입력하면 `break`로 `while (1)`을 빠져나와 마지막 문장을 출력합니다. `switch` 안의 `break`는 `switch`만 끝내므로, 종료는 `switch` 앞의 `if`에서 따로 처리했습니다.
- 이름 배열 `names` 전체를 함수 하나에 통째로 넘기지 않고 `names[i]`를 하나씩 넘겼습니다. 문자열 포인터 배열을 통째로 함수에 넘기는 방법은 Chapter 17에서 다룹니다.

### 15-8 자주 하는 실수 고치기

포인터와 함수를 함께 쓰면 컴파일은 되는데 결과가 틀리거나, 경고만 나오고 실행 중에 멈추는 경우가 많습니다. 자주 나오는 네 가지를 원인과 함께 고쳐 봅니다.

#### 실수 1: 포인터 매개변수에 `&` 빠뜨리기

```c
int x = 3;
int y = 7;

swap(x, y);
```

`swap`은 `int *`(주소)를 받는데 `int` 값 3과 7을 넘겼습니다. Visual Studio는 이 줄에 경고 두 가지를 인자마다 한 번씩, 모두 네 개 보여 줍니다.

- **경고 C4047**: 매개변수는 `int *`인데 넘긴 것은 `int`라서 간접 참조 수준이 다르다는 뜻입니다. 주소 자리에 값을 넣었다는 말입니다.
- **경고 C4024**: `swap`의 매개변수와 실제로 넘긴 인자의 자료형이 다르다는 뜻입니다.

경고를 무시하고 실행하면 `swap`은 3과 7을 주소로 보고 그 번호의 메모리에 값을 쓰려다가 프로그램이 비정상 종료됩니다. 고치는 방법은 주소를 넘기는 것입니다.

```c
swap(&x, &y);
```

포인터 매개변수를 가진 함수를 호출할 때는 "함수 원형에 `*`가 있는 자리에는 주소를 넘긴다"를 확인합니다. 배열 이름은 그 자체가 주소이므로 `&`를 붙이지 않고, 변수 하나나 배열의 칸 하나는 `&`를 붙입니다.

#### 실수 2: 함수 안에서 `sizeof`로 배열 길이 구하기

`sizeof(a) / sizeof(a[0])`은 배열을 선언한 곳에서만 칸 개수를 구합니다. 함수의 매개변수는 배열이 아니라 포인터이므로 같은 식을 쓰면 틀린 값이 나옵니다.

```c
#include <stdio.h>

int sum_wrong(const int *arr)
{
    int n = (int)(sizeof(arr) / sizeof(arr[0]));
    int sum = 0;
    int i;

    printf("함수 안 sizeof(arr): %zu\n", sizeof(arr));
    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return sum;
}

int main(void)
{
    int nums[5] = { 1, 2, 3, 4, 5 };

    printf("main의 sizeof(nums): %zu\n", sizeof(nums));
    printf("합: %d\n", sum_wrong(nums));
    return 0;
}
```

**출력**

```text
main의 sizeof(nums): 20
함수 안 sizeof(arr): 8
합: 3
```

**코드 해석**

- `main`의 `nums`는 `int` 5칸짜리 배열이라 20바이트입니다.
- 함수 안의 `arr`는 포인터 변수입니다. 64비트 Windows에서 포인터는 8바이트이므로 `sizeof(arr)`는 8이고, `8 / 4 = 2`라서 `n`이 2가 됩니다. 그래서 앞의 두 칸만 더해 `1 + 2 = 3`이 나왔습니다.
- `printf("합: %d\n", sum_wrong(nums));`는 `sum_wrong`을 먼저 실행해 값을 얻은 뒤 출력하므로, 함수 안의 출력이 `합:` 줄보다 먼저 나옵니다.

고치는 방법은 칸 개수를 배열을 선언한 `main`에서 구해 매개변수로 넘기는 것입니다.

```c
#include <stdio.h>

int sum_array(const int *arr, int n)
{
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return sum;
}

int main(void)
{
    int nums[5] = { 1, 2, 3, 4, 5 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));

    printf("합: %d\n", sum_array(nums, n));
    return 0;
}
```

**출력**

```text
합: 15
```

#### 실수 3: `const` 매개변수로 칸 바꾸기

읽기만 한다고 `const`를 붙인 함수 안에서 칸을 바꾸면 빌드가 되지 않습니다.

```c
void reset_all(const int *arr, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        arr[i] = 0;
    }
}
```

Visual Studio는 `arr[i] = 0;` 줄에 **오류 C2166**을 냅니다. 대입의 왼쪽(l-value)이 `const`로 정한, 바꿀 수 없는 대상을 가리킨다는 뜻입니다. 고치는 방법은 함수가 하는 일에 따라 둘 중 하나입니다.

- 칸을 바꾸는 것이 함수의 일이라면 `const`를 지워 `void reset_all(int *arr, int n)`으로 만듭니다.
- 읽기만 해야 하는 함수라면 칸을 바꾸는 코드가 실수이므로 그 줄을 지웁니다.

이 오류는 `const`가 제 역할을 한 결과입니다. 출력이나 합계처럼 읽기만 하는 함수에 `const`를 붙여 두면 이런 실수를 실행하기 전에 잡을 수 있습니다.

#### 실수 4: 지역 변수의 주소 돌려주기

```c
int *make_bonus(int score)
{
    int bonus = score + 10;
    return &bonus;
}
```

`bonus`는 `make_bonus`의 지역 변수라서 함수가 끝나면 그 칸이 사라집니다. 사라진 칸의 주소를 돌려받아 읽으면 어떤 값이 나올지 정해져 있지 않습니다. 우연히 맞는 값이 나오다가 다른 함수를 한 번 호출한 뒤에는 엉뚱한 값으로 바뀌기도 합니다. Visual Studio는 `return &bonus;` 줄에 **경고 C4172**(지역 변수의 주소를 돌려준다는 뜻)를 보여 줍니다.

고치는 방법은 두 가지입니다.

- 결과가 하나라면 주소가 아니라 값을 돌려줍니다. `int make_bonus(int score) { return score + 10; }`
- 결과를 어딘가에 써야 한다면, 결과를 담을 변수를 호출하는 쪽에 만들고 그 주소를 받아서 씁니다. `void make_bonus(int score, int *out) { *out = score + 10; }`

15-2의 `find_value`가 주소를 돌려줘도 되는 이유가 여기에 있습니다. 돌려준 주소가 함수가 끝나도 남아 있는 `main`의 배열 칸이기 때문입니다.

## 연습문제

`scanf`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다. 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다. 문제에 적힌 함수 원형을 그대로 만들어 `main`에서 호출합니다.

### 쉬움

#### 1. 세 배로 만들기

정수 하나를 입력받아, 함수 `void triple(int *p)`로 그 변수의 값을 세 배로 바꾼 뒤 출력하세요.

**입력 예**

```text
5
```

**출력 예**

```text
15
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void triple(int *p)
{
    *p = *p * 3;
}

int main(void)
{
    int x = 0;

    scanf("%d", &x);
    triple(&x);
    printf("%d\n", x);
    return 0;
}
```

`x`의 주소를 넘겼으므로 `*p = *p * 3;`이 `main`의 `x`를 5에서 15로 바꿉니다. 앞의 `*`는 가리키는 칸, 가운데 `*`는 곱셈입니다.

</details>

#### 2. 두 값 바꾸기

정수 두 개를 입력받아 `void swap(int *a, int *b)`로 두 변수의 값을 맞바꾼 뒤 출력하세요.

**입력 예**

```text
3 7
```

**출력 예**

```text
7 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

int main(void)
{
    int x = 0;
    int y = 0;

    scanf("%d %d", &x, &y);
    swap(&x, &y);
    printf("%d %d\n", x, y);
    return 0;
}
```

`temp`에 `x`의 값 3을 보관한 뒤 `x`에 7, `y`에 3을 넣습니다.

</details>

#### 3. 작은 값을 앞으로

정수 두 개를 입력받아, 함수 `void order(int *a, int *b)`로 작은 값이 첫 번째 변수에, 큰 값이 두 번째 변수에 오게 한 뒤 출력하세요. 이미 그렇게 되어 있으면 그대로 둡니다.

**입력 예 1**

```text
9 4
```

**출력 예 1**

```text
4 9
```

**입력 예 2**

```text
2 8
```

**출력 예 2**

```text
2 8
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void order(int *a, int *b)
{
    int temp;

    if (*a > *b)
    {
        temp = *a;
        *a = *b;
        *b = temp;
    }
}

int main(void)
{
    int x = 0;
    int y = 0;

    scanf("%d %d", &x, &y);
    order(&x, &y);
    printf("%d %d\n", x, y);
    return 0;
}
```

앞의 값이 더 클 때만 맞바꿉니다. 입력 예 2는 `2 > 8`이 거짓이라 아무것도 바꾸지 않습니다.

</details>

#### 4. 배열 출력 함수

함수 `void print_array(const int *arr, int n)`을 만들어 배열 `{ 5, 10, 15, 20 }`을 한 줄에 출력하세요.

**입력 예**: 없음

**출력 예**

```text
5 10 15 20
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void print_array(const int *arr, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

int main(void)
{
    int a[4] = { 5, 10, 15, 20 };

    print_array(a, 4);
    return 0;
}
```

출력만 하므로 `const int *`로 받습니다. 배열 이름 `a`는 첫 칸의 주소라서 `&` 없이 넘깁니다.

</details>

#### 5. 포인터 연산으로 합 구하기

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 합을 출력하세요. 함수 `int sum_array(const int *arr, int n)`에서 칸은 `arr[i]` 대신 `*(arr + i)`로 읽으세요.

**입력 예**

```text
4
2 5 8 1
```

**출력 예**

```text
16
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int sum_array(const int *arr, int n)
{
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += *(arr + i);
    }
    return sum;
}

int main(void)
{
    int nums[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }
    printf("%d\n", sum_array(nums, n));
    return 0;
}
```

`arr + i`는 `i`칸 뒤의 주소이고, `*(arr + i)`는 그 칸의 값입니다. `arr[i]`와 같은 칸입니다.

</details>

#### 6. 최댓값 함수

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 가장 큰 값을 출력하세요. 함수 `int max_of(const int *arr, int n)`을 만드세요.

**입력 예**

```text
5
3 9 2 7 4
```

**출력 예**

```text
9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int max_of(const int *arr, int n)
{
    int max = arr[0];
    int i;

    for (i = 1; i < n; i++)
    {
        if (arr[i] > max)
        {
            max = arr[i];
        }
    }
    return max;
}

int main(void)
{
    int nums[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }
    printf("%d\n", max_of(nums, n));
    return 0;
}
```

`max`를 첫 칸으로 시작해 1번 칸부터 비교합니다. 음수만 입력되어도 올바르게 동작합니다.

</details>

#### 7. 평균 함수

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 점수 `n`개를 입력받아 평균을 소수 둘째 자리까지 출력하세요. 함수 `double average(const int *arr, int n)`을 만드세요.

**입력 예**

```text
4
80 90 70 100
```

**출력 예**

```text
85.00
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

double average(const int *arr, int n)
{
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return (double)sum / n;
}

int main(void)
{
    int scores[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &scores[i]);
    }
    printf("%.2f\n", average(scores, n));
    return 0;
}
```

합 340을 `(double)`로 바꿔 4로 나누므로 85.0이 되고, `%.2f`로 `85.00`이 출력됩니다.

</details>

#### 8. 모두 두 배로

함수 `void double_all(int *arr, int n)`으로 배열 `{ 1, 2, 3 }`의 모든 칸을 두 배로 바꾼 뒤 `main`에서 출력하세요.

**입력 예**: 없음

**출력 예**

```text
2 4 6
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void double_all(int *arr, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        arr[i] = arr[i] * 2;
    }
}

int main(void)
{
    int a[3] = { 1, 2, 3 };
    int i;

    double_all(a, 3);
    for (i = 0; i < 3; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

칸을 바꾸는 함수이므로 `const` 없이 `int *arr`로 받습니다. 함수가 `main`의 `a`를 직접 바꿨기 때문에 `main`에서 출력해도 바뀐 값이 나옵니다.

</details>

#### 9. 특정 값 세기

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개, 셋째 줄에 찾을 값 `target`을 입력받아 `target`이 몇 번 나오는지 출력하세요. 함수 `int count_value(const int *arr, int n, int target)`을 만드세요.

**입력 예**

```text
6
1 4 1 4 1 2
1
```

**출력 예**

```text
3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int count_value(const int *arr, int n, int target)
{
    int count = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        if (arr[i] == target)
        {
            count++;
        }
    }
    return count;
}

int main(void)
{
    int nums[100];
    int n = 0;
    int target = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }
    scanf("%d", &target);
    printf("%d\n", count_value(nums, n, target));
    return 0;
}
```

0번, 2번, 4번 칸이 1이라 3이 출력됩니다. 하나도 없으면 `count`가 0 그대로입니다.

</details>

#### 10. 포인터를 옮기며 출력

함수 `void print_by_pointer(const int *p, int n)`을 만들어 배열 `{ 10, 20, 30, 40 }`을 한 줄에 출력하세요. 함수 안에서는 인덱스를 쓰지 말고 `*p`를 출력한 뒤 `p++`로 다음 칸으로 옮기세요.

**입력 예**: 없음

**출력 예**

```text
10 20 30 40
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void print_by_pointer(const int *p, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        printf("%d ", *p);
        p++;
    }
    printf("\n");
}

int main(void)
{
    int a[4] = { 10, 20, 30, 40 };

    print_by_pointer(a, 4);
    return 0;
}
```

`int`는 4바이트라서 `p++`는 주소를 4 늘려 다음 칸을 가리키게 합니다. `i`는 몇 번 출력했는지 세는 데만 씁니다.

</details>

#### 11. 문자열 길이 함수

띄어쓰기 없는 영어 단어 하나(99글자 이하)를 입력받아 글자 수를 출력하세요. 함수 `int str_length(const char *s)`에서 포인터를 `'\0'`까지 옮기며 세세요.

**입력 예**

```text
hello
```

**출력 예**

```text
5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int str_length(const char *s)
{
    int len = 0;

    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int main(void)
{
    char word[100];

    scanf("%s", word);
    printf("%d\n", str_length(word));
    return 0;
}
```

`s`가 `'h'`, `'e'`, `'l'`, `'l'`, `'o'`를 지나는 동안 `len`이 5가 되고, `'\0'`에서 멈춥니다.

</details>

#### 12. 특정 글자 세기

첫 줄에 띄어쓰기 없는 영어 단어(99글자 이하), 둘째 줄에 글자 하나를 입력받아 그 글자가 단어에 몇 번 나오는지 출력하세요. 함수 `int count_char(const char *s, char c)`를 만드세요.

**입력 예**

```text
banana
a
```

**출력 예**

```text
3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int count_char(const char *s, char c)
{
    int count = 0;

    while (*s != '\0')
    {
        if (*s == c)
        {
            count++;
        }
        s++;
    }
    return count;
}

int main(void)
{
    char word[100];
    char c;

    scanf("%s", word);
    scanf(" %c", &c);
    printf("%d\n", count_char(word, c));
    return 0;
}
```

`" %c"`의 앞 공백이 단어 뒤에 남은 Enter를 건너뜁니다. 공백이 없으면 `c`에 줄바꿈 문자가 들어가 0이 출력됩니다.

</details>

#### 13. 대문자로 바꾸기

소문자로 된 영어 단어 하나(99글자 이하)를 입력받아 함수 `void to_upper(char *s)`로 모두 대문자로 바꾼 뒤 출력하세요.

**입력 예**

```text
game
```

**출력 예**

```text
GAME
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void to_upper(char *s)
{
    while (*s != '\0')
    {
        if (*s >= 'a' && *s <= 'z')
        {
            *s = *s - 'a' + 'A';
        }
        s++;
    }
}

int main(void)
{
    char word[100];

    scanf("%s", word);
    to_upper(word);
    printf("%s\n", word);
    return 0;
}
```

글자를 바꾸는 함수라서 `const` 없이 `char *s`로 받습니다. `'g' - 'a' + 'A'`는 `103 - 97 + 65 = 71`, 즉 `'G'`입니다.

</details>

#### 14. 요일 이름

0부터 6까지의 번호를 입력받아 요일 이름을 출력하세요. 0은 월요일, 6은 일요일입니다. 범위 밖이면 `잘못된 번호입니다.`를 출력합니다. 함수 `void print_day(int number)` 안에 문자열 포인터 배열 `const char *days[7]`을 두세요.

**입력 예 1**

```text
2
```

**출력 예 1**

```text
수요일
```

**입력 예 2**

```text
9
```

**출력 예 2**

```text
잘못된 번호입니다.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_day(int number)
{
    const char *days[7] = { "월요일", "화요일", "수요일", "목요일", "금요일", "토요일", "일요일" };

    if (number < 0 || number > 6)
    {
        printf("잘못된 번호입니다.\n");
        return;
    }
    printf("%s\n", days[number]);
}

int main(void)
{
    int number = 0;

    scanf("%d", &number);
    print_day(number);
    return 0;
}
```

`days`의 각 칸은 요일 문자열의 첫 글자 주소입니다. 범위를 먼저 검사해야 `days[9]`처럼 배열 밖을 읽지 않습니다. 반환값이 없는 `void` 함수에서 `return;`은 함수를 바로 끝냅니다.

</details>

#### 15. 최솟값과 최댓값 한 번에

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 최솟값과 최댓값을 출력하세요. 함수 `void min_max(const int *arr, int n, int *minOut, int *maxOut)` 하나로 두 결과를 구하세요.

**입력 예**

```text
5
4 -2 9 0 7
```

**출력 예**

```text
최솟값: -2
최댓값: 9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void min_max(const int *arr, int n, int *minOut, int *maxOut)
{
    int i;

    *minOut = arr[0];
    *maxOut = arr[0];
    for (i = 1; i < n; i++)
    {
        if (arr[i] < *minOut)
        {
            *minOut = arr[i];
        }
        if (arr[i] > *maxOut)
        {
            *maxOut = arr[i];
        }
    }
}

int main(void)
{
    int nums[100];
    int n = 0;
    int min = 0;
    int max = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }
    min_max(nums, n, &min, &max);
    printf("최솟값: %d\n", min);
    printf("최댓값: %d\n", max);
    return 0;
}
```

`return`은 값을 하나만 돌려주므로, 결과 두 개는 `main`의 `min`과 `max`의 주소를 받아 함수가 직접 써 넣습니다.

</details>

### 보통

#### 16. 몫과 나머지

정수 두 개 `a`, `b`(`b`는 0이 아님)를 입력받아 몫과 나머지를 출력하세요. 함수 `void divide(int a, int b, int *q, int *r)` 하나가 몫은 `*q`에, 나머지는 `*r`에 넣습니다.

**입력 예**

```text
17 5
```

**출력 예**

```text
몫: 3, 나머지: 2
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void divide(int a, int b, int *q, int *r)
{
    *q = a / b;
    *r = a % b;
}

int main(void)
{
    int a = 0;
    int b = 1;
    int q = 0;
    int r = 0;

    scanf("%d %d", &a, &b);
    divide(a, b, &q, &r);
    printf("몫: %d, 나머지: %d\n", q, r);
    return 0;
}
```

`a`와 `b`는 읽기만 하므로 값으로 받고, 결과를 담을 `q`와 `r`만 주소로 받습니다. 17 / 5는 3, 17 % 5는 2입니다.

</details>

#### 17. 배열 뒤집기 함수

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 배열을 제자리에서 뒤집은 뒤 출력하세요. 함수 `void swap(int *a, int *b)`와 `void reverse(int *arr, int n)`을 만들고, 다른 배열은 쓰지 마세요.

**입력 예 1**

```text
5
1 2 3 4 5
```

**출력 예 1**

```text
5 4 3 2 1
```

**입력 예 2**

```text
4
10 20 30 40
```

**출력 예 2**

```text
40 30 20 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

void reverse(int *arr, int n)
{
    int i;

    for (i = 0; i < n / 2; i++)
    {
        swap(&arr[i], &arr[n - 1 - i]);
    }
}

int main(void)
{
    int nums[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }

    reverse(nums, n);
    for (i = 0; i < n; i++)
    {
        printf("%d ", nums[i]);
    }
    printf("\n");
    return 0;
}
```

`i`번 칸과 그 짝인 `n - 1 - i`번 칸을 바꾸는 일을 `n / 2`번 합니다. 5칸이면 2번 바꾸고 가운데 칸은 그대로, 4칸이면 2번 바꿉니다.

</details>

#### 18. 내림차순 정렬

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 큰 값부터 작은 값 순서(내림차순)로 정렬해 출력하세요. 함수 `int find_max_index(const int *arr, int start, int n)`과 `void sort_descending(int *arr, int n)`을 만드세요.

**입력 예**

```text
5
29 10 14 37 13
```

**출력 예**

```text
37 29 14 13 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

int find_max_index(const int *arr, int start, int n)
{
    int maxIndex = start;
    int i;

    for (i = start + 1; i < n; i++)
    {
        if (arr[i] > arr[maxIndex])
        {
            maxIndex = i;
        }
    }
    return maxIndex;
}

void sort_descending(int *arr, int n)
{
    int i;

    for (i = 0; i < n - 1; i++)
    {
        swap(&arr[i], &arr[find_max_index(arr, i, n)]);
    }
}

int main(void)
{
    int nums[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }

    sort_descending(nums, n);
    for (i = 0; i < n; i++)
    {
        printf("%d ", nums[i]);
    }
    printf("\n");
    return 0;
}
```

15-4의 선택 정렬에서 "가장 작은 값"을 "가장 큰 값"으로 바꿨습니다. 단계마다 남은 칸 중 가장 큰 값이 맨 앞으로 옵니다.

| 단계 `i` | 찾은 최댓값 (위치) | 바꾼 뒤 배열 |
|---|---|---|
| 시작 | | 29 10 14 37 13 |
| 0 | 37 (3) | 37 10 14 29 13 |
| 1 | 29 (3) | 37 29 14 10 13 |
| 2 | 14 (2) | 37 29 14 10 13 |
| 3 | 13 (4) | 37 29 14 13 10 |

</details>

#### 19. 찾아서 바꾸기

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개, 셋째 줄에 찾을 값을 입력받으세요. 함수 `int *find_value(int *arr, int n, int target)`으로 그 값이 처음 나오는 칸의 주소를 받아 그 칸을 0으로 바꾸고 배열 전체를 출력합니다. 값이 없으면 함수는 `NULL`을 돌려주고, `main`은 `값은(는) 없습니다.` 모양으로 출력합니다.

**입력 예 1**

```text
5
3 8 5 8 1
8
```

**출력 예 1**

```text
3 0 5 8 1
```

**입력 예 2**

```text
5
3 8 5 8 1
9
```

**출력 예 2**

```text
9은(는) 없습니다.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int *find_value(int *arr, int n, int target)
{
    int i;

    for (i = 0; i < n; i++)
    {
        if (arr[i] == target)
        {
            return &arr[i];
        }
    }
    return NULL;
}

int main(void)
{
    int nums[100];
    int n = 0;
    int target = 0;
    int *p;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }
    scanf("%d", &target);

    p = find_value(nums, n, target);
    if (p == NULL)
    {
        printf("%d은(는) 없습니다.\n", target);
    }
    else
    {
        *p = 0;
        for (i = 0; i < n; i++)
        {
            printf("%d ", nums[i]);
        }
        printf("\n");
    }
    return 0;
}
```

8은 1번과 3번 칸에 있지만 함수는 처음 찾은 1번 칸의 주소를 돌려주고 끝나므로 1번 칸만 0이 됩니다. 돌려받은 포인터는 `NULL`인지 먼저 확인한 뒤에 `*p`로 씁니다.

</details>

#### 20. 문자열 뒤집기

띄어쓰기 없는 영어 단어 하나(99글자 이하)를 입력받아 제자리에서 뒤집은 뒤 출력하세요. 함수 `void reverse_string(char *s)`에서 첫 글자와 마지막 글자를 가리키는 포인터 두 개를 가운데로 옮기며 글자를 맞바꾸세요.

**입력 예**

```text
hello
```

**출력 예**

```text
olleh
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void reverse_string(char *s)
{
    int len = 0;
    char *left = s;
    char *right;
    char temp;
    int i;

    while (s[len] != '\0')
    {
        len++;
    }

    right = s + len - 1;
    for (i = 0; i < len / 2; i++)
    {
        temp = *left;
        *left = *right;
        *right = temp;
        left++;
        right--;
    }
}

int main(void)
{
    char word[100];

    scanf("%s", word);
    reverse_string(word);
    printf("%s\n", word);
    return 0;
}
```

| 단계 | `*left` | `*right` | 바꾼 뒤 |
|---|---|---|---|
| 시작 | | | hello |
| `i = 0` | `'h'` | `'o'` | oellh |
| `i = 1` | `'e'` | `'l'` | olleh |

`hello`는 5글자라 2번 바꾸고, 가운데 `'l'`은 그대로입니다. `'\0'`은 움직이지 않으므로 뒤집은 뒤에도 문자열의 끝이 그대로 표시됩니다.

</details>

#### 21. 원본을 남기고 점수 보정

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 점수 `n`개를 입력받으세요. 함수 `void copy_array(int *dst, const int *src, int n)`으로 사본을 만들고, 함수 `void add_bonus(int *arr, int n, int bonus)`로 사본의 점수에만 5점씩 더하세요. 100점을 넘으면 100으로 맞춥니다. 원본과 보정 점수를 출력하세요.

**입력 예**

```text
4
90 97 80 100
```

**출력 예**

```text
원본: 90 97 80 100
보정: 95 100 85 100
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void copy_array(int *dst, const int *src, int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        dst[i] = src[i];
    }
}

void add_bonus(int *arr, int n, int bonus)
{
    int i;

    for (i = 0; i < n; i++)
    {
        arr[i] += bonus;
        if (arr[i] > 100)
        {
            arr[i] = 100;
        }
    }
}

void print_array(const char *label, const int *arr, int n)
{
    int i;

    printf("%s", label);
    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

int main(void)
{
    int original[100];
    int adjusted[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &original[i]);
    }

    copy_array(adjusted, original, n);
    add_bonus(adjusted, n, 5);

    print_array("원본: ", original, n);
    print_array("보정: ", adjusted, n);
    return 0;
}
```

`copy_array`는 `src`를 읽기만 하고 `dst`에 쓰므로 `src`에만 `const`를 붙입니다. 두 배열은 서로 다른 칸이라 `adjusted`를 바꿔도 `original`은 그대로입니다. 97 + 5 = 102는 100으로, 100 + 5 = 105도 100으로 맞춰집니다.

</details>

#### 22. 골드로 포션 사기

가진 골드, 포션 한 개의 가격, 구매 시도 횟수를 한 줄에 입력받으세요. 함수 `int buy(int *gold, int *potions, int price)`는 골드가 가격 이상이면 골드를 빼고 포션을 1 늘린 뒤 1을, 모자라면 아무것도 바꾸지 않고 0을 돌려줍니다. 시도할 때마다 결과를 출력하고, 마지막에 포션 개수와 남은 골드를 출력하세요. 포션은 0개에서 시작합니다.

**입력 예**

```text
100 40 3
```

**출력 예**

```text
구매 성공, 남은 골드 60
구매 성공, 남은 골드 20
구매 실패, 골드 부족
포션 2개, 골드 20
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int buy(int *gold, int *potions, int price)
{
    if (*gold < price)
    {
        return 0;
    }
    *gold = *gold - price;
    *potions = *potions + 1;
    return 1;
}

int main(void)
{
    int gold = 0;
    int price = 0;
    int tries = 0;
    int potions = 0;
    int i;

    scanf("%d %d %d", &gold, &price, &tries);

    for (i = 0; i < tries; i++)
    {
        if (buy(&gold, &potions, price))
        {
            printf("구매 성공, 남은 골드 %d\n", gold);
        }
        else
        {
            printf("구매 실패, 골드 부족\n");
        }
    }

    printf("포션 %d개, 골드 %d\n", potions, gold);
    return 0;
}
```

`buy`는 골드와 포션 두 변수를 바꾸고, 성공 여부는 `return`으로 알립니다. 세 번째 시도에서는 골드 20이 가격 40보다 작아 아무것도 바뀌지 않습니다.

</details>

### 어려움

#### 23. 등수 매기기

첫 줄에 학생 수 `n`(1 이상 100 이하), 둘째 줄에 점수 `n`개를 입력받아, 입력 순서대로 각 학생의 점수와 등수를 출력하세요. 등수는 "나보다 점수가 높은 학생 수 + 1"이며, 같은 점수는 같은 등수입니다. 함수 `void make_ranks(const int *scores, int *ranks, int n)`이 등수를 배열 `ranks`에 채웁니다.

**입력 예**

```text
5
72 95 88 60 95
```

**출력 예**

```text
72점 4등
95점 1등
88점 3등
60점 5등
95점 1등
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void make_ranks(const int *scores, int *ranks, int n)
{
    int i, j;

    for (i = 0; i < n; i++)
    {
        ranks[i] = 1;
        for (j = 0; j < n; j++)
        {
            if (scores[j] > scores[i])
            {
                ranks[i]++;
            }
        }
    }
}

int main(void)
{
    int scores[100];
    int ranks[100];
    int n = 0;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &scores[i]);
    }

    make_ranks(scores, ranks, n);
    for (i = 0; i < n; i++)
    {
        printf("%d점 %d등\n", scores[i], ranks[i]);
    }
    return 0;
}
```

학생마다 다른 모든 학생과 비교해 자기보다 높은 점수의 수를 셉니다. 점수는 읽기만 하므로 `const int *scores`, 등수는 채워야 하므로 `int *ranks`입니다.

| 학생 | 점수 | 더 높은 점수 | 등수 |
|---|---|---|---|
| 0 | 72 | 95, 88, 95 (3개) | 4 |
| 1 | 95 | 없음 | 1 |
| 2 | 88 | 95, 95 (2개) | 3 |
| 3 | 60 | 72, 95, 88, 95 (4개) | 5 |
| 4 | 95 | 없음 | 1 |

`>`로 비교하므로 같은 95점끼리는 서로 세지 않아 둘 다 1등입니다.

</details>

#### 24. 중복 없애기

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아, 같은 값이 두 번 이상 나오면 처음 나온 것만 남기고 순서를 유지해 출력하세요. 함수 `int remove_duplicates(int *arr, int n)`이 배열 앞쪽에 남길 값들을 모으고, 남은 개수를 돌려줍니다. 다른 배열은 쓰지 마세요.

**입력 예**

```text
8
3 1 3 2 1 5 2 3
```

**출력 예**

```text
남은 개수: 4
3 1 2 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int contains(const int *arr, int n, int value)
{
    int i;

    for (i = 0; i < n; i++)
    {
        if (arr[i] == value)
        {
            return 1;
        }
    }
    return 0;
}

int remove_duplicates(int *arr, int n)
{
    int newLen = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        if (!contains(arr, newLen, arr[i]))
        {
            arr[newLen] = arr[i];
            newLen++;
        }
    }
    return newLen;
}

int main(void)
{
    int nums[100];
    int n = 0;
    int newLen;
    int i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }

    newLen = remove_duplicates(nums, n);
    printf("남은 개수: %d\n", newLen);
    for (i = 0; i < newLen; i++)
    {
        printf("%d ", nums[i]);
    }
    printf("\n");
    return 0;
}
```

배열의 앞쪽 `newLen`칸이 "지금까지 남긴 값"입니다. `arr[i]`가 그 안에 없을 때만 `arr[newLen]`에 옮기고 `newLen`을 늘립니다. `newLen`은 언제나 `i` 이하라서, 아직 읽지 않은 칸을 덮어쓰지 않습니다.

| `i` | `arr[i]` | 앞쪽에 있나? | 앞쪽 `newLen`칸 |
|---|---|---|---|
| 0 | 3 | 없음, 남김 | 3 |
| 1 | 1 | 없음, 남김 | 3 1 |
| 2 | 3 | 있음 | 3 1 |
| 3 | 2 | 없음, 남김 | 3 1 2 |
| 4 | 1 | 있음 | 3 1 2 |
| 5 | 5 | 없음, 남김 | 3 1 2 5 |
| 6 | 2 | 있음 | 3 1 2 5 |
| 7 | 3 | 있음 | 3 1 2 5 |

</details>

#### 25. 정렬된 두 배열 합치기

오름차순으로 정렬된 배열 두 개를 입력받아, 하나의 오름차순 배열로 합쳐 출력하세요. 입력은 첫 배열의 개수와 값, 둘째 배열의 개수와 값 순서이며 개수는 각각 1 이상 100 이하입니다. 함수 `void merge(const int *a, int na, const int *b, int nb, int *out)`을 만드세요. 합친 뒤 다시 정렬하지 말고, 두 배열의 앞에서부터 작은 값을 하나씩 골라 `out`에 넣으세요.

**입력 예**

```text
3
1 4 9
4
2 3 8 10
```

**출력 예**

```text
1 2 3 4 8 9 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void merge(const int *a, int na, const int *b, int nb, int *out)
{
    int i = 0;
    int j = 0;
    int k = 0;

    while (i < na && j < nb)
    {
        if (a[i] <= b[j])
        {
            out[k] = a[i];
            i++;
        }
        else
        {
            out[k] = b[j];
            j++;
        }
        k++;
    }

    while (i < na)
    {
        out[k] = a[i];
        i++;
        k++;
    }

    while (j < nb)
    {
        out[k] = b[j];
        j++;
        k++;
    }
}

int main(void)
{
    int a[100];
    int b[100];
    int out[200];
    int na = 0;
    int nb = 0;
    int i;

    scanf("%d", &na);
    for (i = 0; i < na; i++)
    {
        scanf("%d", &a[i]);
    }
    scanf("%d", &nb);
    for (i = 0; i < nb; i++)
    {
        scanf("%d", &b[i]);
    }

    merge(a, na, b, nb, out);
    for (i = 0; i < na + nb; i++)
    {
        printf("%d ", out[i]);
    }
    printf("\n");
    return 0;
}
```

`i`는 `a`에서, `j`는 `b`에서 다음에 볼 칸이고, `k`는 `out`에 다음에 쓸 칸입니다. 두 배열 모두 남아 있는 동안 앞의 값 중 작은 쪽을 옮기고, 한쪽이 끝나면 다른 쪽의 나머지를 그대로 붙입니다.

| `a[i]` | `b[j]` | 옮긴 값 | `out` |
|---|---|---|---|
| 1 | 2 | 1 | 1 |
| 4 | 2 | 2 | 1 2 |
| 4 | 3 | 3 | 1 2 3 |
| 4 | 8 | 4 | 1 2 3 4 |
| 9 | 8 | 8 | 1 2 3 4 8 |
| 9 | 10 | 9 | 1 2 3 4 8 9 |
| `a` 끝 | 10 | 10 | 1 2 3 4 8 9 10 |

`a`와 `b`는 읽기만 하므로 `const int *`, 결과를 쓰는 `out`만 `int *`입니다. `out`은 두 배열의 칸을 모두 담아야 하므로 200칸입니다.

</details>

---

[<< 이전 문서](./14-pointer-function.md) / [다음 문서 >>](./16-multi-dimensional-array.md)

[상위 문서로 돌아가기](./README.md)

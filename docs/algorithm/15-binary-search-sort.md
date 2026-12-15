# Chapter 15 이진 탐색과 List 정렬

## 학습 목표
- 정렬된 배열에서 찾을 범위를 반씩 줄이는 이진 탐색을 반복문으로 구현할 수 있다.
- 순차 탐색과 이진 탐색의 비교 횟수를 세어 차이를 설명할 수 있다.
- "이 값이면 가능한가"를 판정하는 메서드를 만들고, 가능한 답의 범위를 반씩 버려 조건을 만족하는 가장 작은 값이나 가장 큰 값을 찾을 수 있다.
- 답이나 중간 계산이 `int` 범위를 넘는 곳을 찾아 `long`으로 바꿀 수 있다.
- `List.Sort()`로 정렬하고, 람다로 점수 내림차순과 같은 점수일 때 이름순 같은 기준을 정할 수 있다.

## 본문

> **먼저 읽고 오세요.** 이 장의 15-10부터 람다 `(a, b) => …`를 씁니다. C# 과정 Chapter 19 **람다**를 아직 읽지 않았다면 먼저 읽고 오세요. 15-9까지는 람다 없이 따라 할 수 있습니다.

### 15-1 처음부터 하나씩 찾기

아이템 번호가 작은 순서로 정렬된 배열이 있습니다. 이 안에서 56번 아이템이 몇 번 칸에 있는지 찾으려면 어떻게 할까요? 가장 쉬운 방법은 0번 칸부터 하나씩 보며 같은 값이 나올 때까지 비교하는 것입니다. 이것을 **순차 탐색**이라고 하고, Chapter 02에서 만든 `Find`가 바로 이 방법이었습니다. 끝까지 봐도 없으면 "없음"을 뜻하는 `-1`을 돌려주기로 약속합니다.

비교 횟수도 함께 알고 싶으므로 C# Chapter 08의 `out` 매개변수로 하나 더 돌려줍니다. 아래를 실행해 있는 값과 없는 값을 찾을 때 비교가 몇 번인지 확인해 보세요.

```csharp
using System;

class Program
{
    static int LinearSearch(int[] a, int target, out int compares)
    {
        compares = 0;
        for (int i = 0; i < a.Length; i++)
        {
            compares++;
            if (a[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] items = { 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 };

        int index = LinearSearch(items, 56, out int c1);
        Console.WriteLine($"56 찾기: {index}번 칸, 비교 {c1}번");

        index = LinearSearch(items, 50, out int c2);
        Console.WriteLine($"50 찾기: {index}번 칸, 비교 {c2}번");
    }
}
```

**예상 출력**

```text
56 찾기: 7번 칸, 비교 8번
50 찾기: -1번 칸, 비교 10번
```

**코드 해석**
- 같은 값을 만나면 `return i;`로 칸 번호를 돌려주고 바로 끝납니다.
- 없는 값 50은 10칸을 모두 비교한 뒤 `-1`을 돌려줍니다. 칸이 100만 개이면 100만 번입니다.
- `out int c1`은 호출하면서 변수를 바로 만들고, 메서드가 넣어 준 비교 횟수를 받습니다.

### 15-2 반씩 줄이는 아이디어

"1부터 100 사이 숫자 맞히기" 게임을 떠올려 봅시다. 답을 말하면 상대가 "업" 또는 "다운"만 알려 줍니다. 1, 2, 3 순서로 부르면 최대 100번이 걸리지만, 가운데인 50부터 부르면 한 번에 절반이 지워집니다. "업"이면 51~100만 남고, 다시 가운데 75를 부르면 또 절반이 지워집니다. 이렇게 하면 7번 안에 반드시 맞힙니다.

15-1의 배열도 정렬되어 있으므로 같은 방법을 쓸 수 있습니다. 찾을 범위의 왼쪽 끝을 `low`, 오른쪽 끝을 `high`, 가운데를 `mid`라고 합시다. `a[mid]`가 찾는 값보다 작으면 답은 오른쪽 절반에 있으므로 `low = mid + 1`로, 크면 왼쪽 절반에 있으므로 `high = mid - 1`로 범위를 줄입니다. `low`가 `high`보다 커지면 범위가 비었으므로 값이 없는 것입니다. 범위를 매번 둘로 나눈다고 해서 **이진 탐색**이라고 부릅니다.

50을 찾는 과정을 표로 따라가 봅시다. 배열은 `{ 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 }`입니다.

| 비교 | `low` | `high` | `mid` | `a[mid]` | 판단 |
|---|---|---|---|---|---|
| 1 | 0 | 9 | 4 | 25 | 50보다 작다. `low = 5` |
| 2 | 5 | 9 | 7 | 56 | 50보다 크다. `high = 6` |
| 3 | 5 | 6 | 5 | 31 | 50보다 작다. `low = 6` |
| 4 | 6 | 6 | 6 | 42 | 50보다 작다. `low = 7` |
| 끝 | 7 | 6 | | | `low > high`, 없음 |

순차 탐색은 10번 비교했지만 이진 탐색은 4번 만에 "없다"고 결론 냅니다. 단, 배열이 **정렬되어 있을 때만** 씁니다. 뒤섞인 배열에서는 "가운데보다 작으니 왼쪽은 볼 필요 없다"는 판단이 틀리기 때문입니다.

### 15-3 반복문으로 이진 탐색 만들기

표의 한 줄을 반복 한 번으로 옮기면 됩니다. 가운데는 `low + (high - low) / 2`로 구합니다. `(low + high) / 2`와 값은 같지만, 칸 번호가 아주 클 때 두 수를 더하다가 `int` 범위를 넘는 일을 막아 줍니다. 아래를 실행해 15-2의 표와 같은 비교 횟수가 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int BinarySearch(int[] a, int target, out int compares)
    {
        compares = 0;
        int low = 0;
        int high = a.Length - 1;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            compares++;

            if (a[mid] == target)
            {
                return mid;
            }
            else if (a[mid] < target)
            {
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] items = { 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 };

        int index = BinarySearch(items, 56, out int c1);
        Console.WriteLine($"56 찾기: {index}번 칸, 비교 {c1}번");

        index = BinarySearch(items, 50, out int c2);
        Console.WriteLine($"50 찾기: {index}번 칸, 비교 {c2}번");
    }
}
```

**예상 출력**

```text
56 찾기: 7번 칸, 비교 2번
50 찾기: -1번 칸, 비교 4번
```

**코드 해석**
- `while (low <= high)`는 "찾을 범위에 칸이 하나라도 남아 있는 동안"입니다. 칸이 하나 남았을 때도 `low == high`이므로 검사합니다.
- `a[mid] < target`이면 `mid`를 포함한 왼쪽은 모두 작으므로 `low = mid + 1`로 건너뜁니다. 반대쪽도 같은 이유로 `high = mid - 1`입니다.
- `mid + 1`, `mid - 1`의 `1`을 빼먹고 `low = mid`라고 쓰면 범위가 줄지 않아 끝나지 않을 수 있습니다. 이진 탐색에서 가장 흔한 실수입니다.

### 15-4 비교 횟수 비교

칸 수가 커질수록 차이가 얼마나 벌어질까요? 0, 2, 4, …처럼 짝수 100만 개를 담은 배열을 만들고, 맨 앞 값, 가운데 값, 맨 끝 값, 없는 값을 두 방법으로 찾아봅시다. 아래는 15-1의 `LinearSearch`와 15-3의 `BinarySearch`를 한 `Program`에 모으고 `Main`만 새로 쓴 코드입니다. 그대로 실행해 보세요.

```csharp
using System;

class Program
{
    static int LinearSearch(int[] a, int target, out int compares)
    {
        compares = 0;
        for (int i = 0; i < a.Length; i++)
        {
            compares++;
            if (a[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static int BinarySearch(int[] a, int target, out int compares)
    {
        compares = 0;
        int low = 0;
        int high = a.Length - 1;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            compares++;

            if (a[mid] == target)
            {
                return mid;
            }
            else if (a[mid] < target)
            {
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] big = new int[1000000];
        for (int i = 0; i < big.Length; i++)
        {
            big[i] = i * 2;
        }

        int[] targets = { 0, 1000000, 1999998, 7 };
        foreach (int t in targets)
        {
            LinearSearch(big, t, out int linear);
            BinarySearch(big, t, out int binary);
            Console.WriteLine($"{t} 찾기: 순차 {linear}번, 이진 {binary}번");
        }
    }
}
```

**예상 출력**

```text
0 찾기: 순차 1번, 이진 19번
1000000 찾기: 순차 500001번, 이진 19번
1999998 찾기: 순차 1000000번, 이진 20번
7 찾기: 순차 1000000번, 이진 20번
```

**코드 해석**
- `big[i] = i * 2`로 0부터 1999998까지 짝수를 정렬된 순서로 채웠습니다. 7은 홀수라 없습니다.
- 순차 탐색은 맨 앞 값 0에서만 빠르고, 뒤쪽 값이나 없는 값은 100만 번 가까이 비교합니다.
- 이진 탐색은 어느 값이든 20번을 넘지 않습니다. 메서드가 돌려주는 칸 번호는 쓰지 않으므로 받지 않았습니다.

이진 탐색의 비교 횟수는 "칸 수를 반으로 몇 번 나누면 1칸이 되는가"와 같습니다. 100만은 반으로 약 20번 나누면 1이 됩니다. 칸 수가 2배가 되어도 비교는 1번만 늘어나므로, 이런 증가를 **O(log n)**이라고 씁니다. log는 "몇 번 나누면 1이 되는가"를 세는 수학 기호라고 기억하면 됩니다.

| 칸 수 n | 순차 탐색 최대 | 이진 탐색 최대 |
|---|---|---|
| 1,000 | 1,000번 | 10번 |
| 1,000,000 | 1,000,000번 | 20번 |
| 1,000,000,000 | 1,000,000,000번 | 30번 |

배열을 정렬하는 데에는 한 번 찾는 것보다 시간이 더 듭니다. 그래서 한 번만 찾을 거라면 순차 탐색이 낫고, 정렬해 둔 표에서 **여러 번** 찾을 때 이진 탐색이 이득입니다.

### 15-5 「이 값이면 가능한가」를 묻는 메서드

이진 탐색은 배열에 든 값만 찾는 방법이 아닙니다. 배열이 없어도 "절반을 버려도 된다"는 판단만 설 수 있으면 쓸 수 있습니다.

대장간 세 곳에 검 10자루를 주문합니다. 검 한 자루를 만드는 데 첫째 대장간은 4분, 둘째는 6분, 셋째는 9분이 걸리고, 세 곳이 동시에 일합니다. 10자루가 모두 나오는 **가장 짧은 시간**은 몇 분일까요?

답을 바로 계산하는 식은 떠오르지 않습니다. 하지만 질문을 뒤집어 "20분을 주면 10자루가 나오는가?"라고 물으면 쉽게 답할 수 있습니다. 20분 동안 첫째는 `20 / 4`로 5자루, 둘째는 `20 / 6`으로 3자루, 셋째는 `20 / 9`로 2자루를 만듭니다. 합이 10자루이므로 가능합니다. 이렇게 후보 값 하나를 받아 가능한지 `true`, `false`로 답하는 메서드를 **판정 메서드**라고 부르겠습니다.

아래는 판정 메서드 `CanMake`로 16분부터 23분까지를 하나씩 물어보는 코드입니다. 실행해 가능과 불가능이 어떤 모양으로 늘어서는지 확인해 보세요.

```csharp
using System;

class Program
{
    static bool CanMake(int[] minutes, int need, int time)
    {
        int made = 0;
        for (int i = 0; i < minutes.Length; i++)
        {
            made += time / minutes[i];
        }
        return made >= need;
    }

    static void Main()
    {
        int[] minutes = { 4, 6, 9 };
        int need = 10;

        for (int time = 16; time <= 23; time++)
        {
            if (CanMake(minutes, need, time))
            {
                Console.WriteLine($"{time}분: 가능");
            }
            else
            {
                Console.WriteLine($"{time}분: 불가능");
            }
        }
    }
}
```

**예상 출력**

```text
16분: 불가능
17분: 불가능
18분: 불가능
19분: 불가능
20분: 가능
21분: 가능
22분: 가능
23분: 가능
```

**코드 해석**
- `time / minutes[i]`는 정수 나눗셈이라 만들다 만 검은 버려집니다. 19분 동안 4분짜리 대장간은 4자루만 완성합니다.
- `CanMake`는 답을 구하지 않습니다. 받은 `time`이 되는지 안 되는지만 답합니다.
- 출력은 불가능이 이어지다가 20분에서 가능으로 바뀌고, 그 뒤로는 다시 불가능이 나오지 않습니다. 구하려는 답은 **처음으로 가능이 되는 값** 20입니다.

한 번 가능해지면 계속 가능한 까닭은, 시간을 더 줘서 만든 검이 줄어드는 대장간은 없기 때문입니다. 그래서 어떤 시간이 불가능이면 그보다 짧은 시간은 물어볼 필요 없이 모두 불가능이고, 어떤 시간이 가능이면 그보다 긴 시간은 모두 가능입니다. 15-2에서 정렬된 배열의 가운데 값을 보고 한쪽 절반을 버린 것과 같은 판단을 할 수 있습니다.

판정 결과가 이렇게 한 번만 바뀌는지는 문제마다 직접 따져 봐야 합니다. 가능과 불가능이 뒤섞여 나오는 문제에는 이 방법을 쓸 수 없습니다.

### 15-6 가능한 답의 범위를 반씩 버리기

1분부터 차례로 `CanMake`에 물어봐도 답은 나옵니다. 하지만 답이 20이면 20번, 답이 100만이면 100만 번을 물어야 합니다. 15-3의 `low`, `high`, `mid`를 칸 번호가 아니라 **답의 후보**로 바꾸면 훨씬 적게 물어도 됩니다.

- `low`는 답이 될 수 있는 가장 작은 값입니다. 0분에는 한 자루도 못 만들므로 1에서 시작합니다.
- `high`는 **틀림없이 가능한 값**이어야 합니다. 가장 느린 9분짜리 대장간이 혼자 10자루를 다 만들어도 `9 * 10`으로 90분이면 끝나므로 90으로 둡니다.
- `mid`가 가능하면 `mid`를 답 후보로 적어 두고, 더 짧은 시간도 되는지 보려고 `high = mid - 1`로 줄입니다.
- `mid`가 불가능하면 `mid` 이하는 모두 불가능이므로 `low = mid + 1`로 올립니다.

15-3과 다른 점은 가능한 값을 만났을 때 바로 끝내지 않는다는 것입니다. 가능한 값은 여러 개이고 그중 가장 작은 것을 찾아야 하므로, 답 후보 `answer`만 고쳐 적고 범위가 빌 때까지 계속 줄입니다. 아래를 실행해 범위가 어떻게 줄어드는지 확인해 보세요.

```csharp
using System;

class Program
{
    static bool CanMake(int[] minutes, int need, int time)
    {
        int made = 0;
        for (int i = 0; i < minutes.Length; i++)
        {
            made += time / minutes[i];
        }
        return made >= need;
    }

    static int FindMinTime(int[] minutes, int need, out int checks)
    {
        int slowest = minutes[0];
        for (int i = 1; i < minutes.Length; i++)
        {
            if (minutes[i] > slowest)
            {
                slowest = minutes[i];
            }
        }

        checks = 0;
        int low = 1;
        int high = slowest * need;
        int answer = high;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            checks++;

            if (CanMake(minutes, need, mid))
            {
                Console.WriteLine($"{low}분부터 {high}분, 가운데 {mid}분: 가능");
                answer = mid;
                high = mid - 1;
            }
            else
            {
                Console.WriteLine($"{low}분부터 {high}분, 가운데 {mid}분: 불가능");
                low = mid + 1;
            }
        }
        return answer;
    }

    static void Main()
    {
        int[] minutes = { 4, 6, 9 };

        int answer = FindMinTime(minutes, 10, out int checks);
        Console.WriteLine($"가장 짧은 시간: {answer}분, 판정 {checks}번");
    }
}
```

**예상 출력**

```text
1분부터 90분, 가운데 45분: 가능
1분부터 44분, 가운데 22분: 가능
1분부터 21분, 가운데 11분: 불가능
12분부터 21분, 가운데 16분: 불가능
17분부터 21분, 가운데 19분: 불가능
20분부터 21분, 가운데 20분: 가능
가장 짧은 시간: 20분, 판정 6번
```

**코드 해석**
- 앞쪽 반복문은 가장 느린 대장간의 시간 `slowest`를 구합니다. `high`를 틀림없이 가능한 값으로 잡는 데에만 씁니다.
- `answer`의 처음 값은 `high`입니다. `high`는 가능한 값이므로 답 후보로 삼아도 됩니다.
- 45분이 가능이라는 답 한 번으로 46분부터 90분까지 45개 후보를 물어보지 않고 버렸습니다. 11분이 불가능이라는 답으로는 1분부터 11분까지를 버렸습니다.
- 마지막에 20분이 가능이어서 `high`가 19가 되고, `low`인 20보다 작아져 반복이 끝납니다. 그때까지 적어 둔 `answer`가 가능한 값 중 가장 작은 값입니다.

1분부터 차례로 물었다면 20번이 걸렸을 것을 6번에 끝냈습니다. 후보가 90개가 아니라 10억 개여도 30번쯤이면 됩니다. 판정 한 번이 대장간 수만큼 반복하므로, 전체 일의 양은 "판정 횟수 × 대장간 수"입니다.

이 방법을 쓸 때 정할 것은 세 가지입니다.

| 정할 것 | 대장간 문제에서 |
|---|---|
| 무엇을 후보로 삼아 물을 것인가 | 시간 |
| 후보 하나를 어떻게 판정할 것인가 | 그 시간에 만든 검을 모두 더해 필요한 수와 비교 |
| `low`와 `high`를 얼마로 시작할 것인가 | 1분, 가장 느린 대장간 혼자 다 만드는 시간 |

### 15-7 `int` 범위를 넘는 답과 `long`

후보의 범위가 넓어도 판정 횟수는 조금밖에 늘지 않으므로, 이 방법은 아주 큰 수가 답인 문제에 자주 쓰입니다. 그런데 큰 수를 다루면 `int`가 담을 수 있는 약 21억을 넘는 곳이 생깁니다.

서버 전체 이벤트로 화살 20억 개를 모읍니다. 제작소 두 곳이 화살 하나를 만드는 데 3분, 5분이 걸립니다. 15-6처럼 `high`를 "가장 느린 제작소 혼자 다 만드는 시간"으로 잡으면 `5 * 2000000000`으로 100억입니다. 이 곱셈을 `int`로 하면 어떻게 되는지 실행해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int slowest = 5;
        int need = 2000000000;

        int wrong = slowest * need;
        long right = (long)slowest * need;

        Console.WriteLine($"int로 곱한 값: {wrong}");
        Console.WriteLine($"long으로 곱한 값: {right}");
    }
}
```

**예상 출력**

```text
int로 곱한 값: 1410065408
long으로 곱한 값: 10000000000
```

**코드 해석**
- `int`끼리 곱한 결과는 `int`입니다. 100억은 `int`에 들어가지 않아 엉뚱한 값 1410065408이 되었습니다. C# Chapter 04의 오버플로입니다. 오류도 경고도 없이 틀린 값으로 계속 실행됩니다.
- `(long)slowest * need`는 곱하기 **전에** `slowest`를 C# Chapter 02의 `long`으로 바꿉니다. 한쪽이 `long`이면 곱셈도 `long`으로 계산되어 100억이 그대로 나옵니다.
- `(long)(slowest * need)`처럼 쓰면 안 됩니다. 괄호 안의 곱셈이 먼저 `int`로 계산되어 이미 틀린 값을 `long`에 옮겨 담을 뿐입니다.

`high`가 1410065408이 되면 진짜 답이 그보다 클 때 범위 안에 답이 없으므로, 반복은 멀쩡히 끝나지만 틀린 값을 돌려줍니다. `int`를 넘을 수 있는 곳을 모두 `long`으로 바꾼 코드를 실행해 보세요.

```csharp
using System;

class Program
{
    static bool CanMake(int[] minutes, long need, long time)
    {
        long made = 0;
        for (int i = 0; i < minutes.Length; i++)
        {
            made += time / minutes[i];
            if (made >= need)
            {
                return true;
            }
        }
        return false;
    }

    static long FindMinTime(int[] minutes, long need, out int checks)
    {
        int slowest = minutes[0];
        for (int i = 1; i < minutes.Length; i++)
        {
            if (minutes[i] > slowest)
            {
                slowest = minutes[i];
            }
        }

        checks = 0;
        long low = 1;
        long high = (long)slowest * need;
        long answer = high;

        while (low <= high)
        {
            long mid = low + (high - low) / 2;
            checks++;

            if (CanMake(minutes, need, mid))
            {
                answer = mid;
                high = mid - 1;
            }
            else
            {
                low = mid + 1;
            }
        }
        return answer;
    }

    static void Main()
    {
        int[] minutes = { 3, 5 };

        long answer = FindMinTime(minutes, 2000000000, out int checks);
        Console.WriteLine($"가장 짧은 시간: {answer}분, 판정 {checks}번");
    }
}
```

**예상 출력**

```text
가장 짧은 시간: 3750000000분, 판정 34번
```

**코드 해석**
- 답 37억 5천만은 `int`에 들어가지 않습니다. 그래서 `low`, `high`, `mid`, `answer`와 `FindMinTime`의 반환형이 모두 `long`입니다.
- `CanMake`가 받는 `time`과 그 안에서 더해 가는 `made`도 `long`입니다. 시간이 100억 분일 때 3분짜리 제작소 한 곳만 해도 33억 개를 만들어 `int`를 넘습니다.
- `made >= need`가 되면 남은 제작소는 보지 않고 바로 `true`를 돌려줍니다. 제작소가 수만 곳이고 시간이 아주 길면 끝까지 더한 합이 `long`의 범위마저 넘을 수 있는데, 필요한 수를 채운 순간 멈추면 합이 그렇게까지 커지지 않습니다.
- 후보가 100억 개인데 판정은 34번뿐입니다.

`long`으로 바꿀 곳을 찾을 때는 "가장 큰 입력을 넣으면 이 변수에 얼마가 들어가는가"를 변수마다 따져 봅니다. 곱셈과 누적 합이 먼저 볼 곳입니다. 칸 번호나 반복 횟수처럼 21억을 넘을 일이 없는 값은 `int`로 둡니다.

### 15-8 가능한 값 중 가장 큰 값 찾기

15-6은 불가능이 이어지다 가능으로 바뀌는 줄에서 **처음 가능한 값**을 찾았습니다. 반대로 가능이 이어지다 불가능으로 바뀌는 문제에서는 **마지막으로 가능한 값**을 찾습니다. 범위를 줄이는 방향만 뒤집으면 됩니다.

던전 복도 벽에 횃불을 걸 수 있는 자리가 7곳 있고, 입구에서 잰 거리는 `{ 31, 2, 18, 9, 25, 40, 12 }`입니다. 횃불 4개를 걸되 너무 몰리지 않게, **가장 가까운 두 횃불 사이의 거리**가 최대한 멀어지게 하려고 합니다. 그 거리는 얼마까지 벌릴 수 있을까요?

후보로 삼을 값은 "횃불 사이를 적어도 얼마나 띄울 것인가"인 간격입니다. 판정 메서드는 "모든 횃불을 간격 `gap` 이상 띄워서 4개를 걸 수 있는가"에 답합니다. 판정은 자리를 가까운 순서로 정렬한 뒤 이렇게 합니다.

1. 맨 앞자리에 첫 횃불을 겁니다.
2. 다음 자리로 가면서, 마지막으로 건 자리에서 `gap` 이상 떨어진 첫 자리를 만나면 겁니다.
3. 끝까지 가서 건 횃불이 4개 이상이면 가능입니다.

걸 수 있는 자리가 나오면 미루지 않고 바로 거는 쪽이 뒤에 남는 복도가 가장 길어서, 이 방법으로 4개를 못 걸면 다른 어떤 방법으로도 못 겁니다. 간격을 좁게 잡을수록 걸기 쉬우므로 판정 결과는 가능이 이어지다 불가능으로 한 번 바뀝니다.

자리 배열은 뒤섞여 있으므로 C# Chapter 07의 `Array.Sort`로 먼저 정렬합니다. 아래를 실행해 판정 결과가 바뀌는 곳과 답을 확인해 보세요.

```csharp
using System;

class Program
{
    static bool CanPlace(int[] spots, int torches, int gap)
    {
        int placed = 1;
        int last = spots[0];

        for (int i = 1; i < spots.Length; i++)
        {
            if (spots[i] - last >= gap)
            {
                placed++;
                last = spots[i];
            }
        }
        return placed >= torches;
    }

    static int FindMaxGap(int[] spots, int torches)
    {
        int low = 1;
        int high = spots[spots.Length - 1] - spots[0];
        int answer = 0;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;

            if (CanPlace(spots, torches, mid))
            {
                answer = mid;
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return answer;
    }

    static void Main()
    {
        int[] spots = { 31, 2, 18, 9, 25, 40, 12 };
        Array.Sort(spots);
        Console.WriteLine($"정렬한 자리: {string.Join(" ", spots)}");

        for (int gap = 8; gap <= 13; gap++)
        {
            if (CanPlace(spots, 4, gap))
            {
                Console.WriteLine($"간격 {gap}: 가능");
            }
            else
            {
                Console.WriteLine($"간격 {gap}: 불가능");
            }
        }

        Console.WriteLine($"가장 넓은 간격: {FindMaxGap(spots, 4)}");
    }
}
```

**예상 출력**

```text
정렬한 자리: 2 9 12 18 25 31 40
간격 8: 가능
간격 9: 가능
간격 10: 가능
간격 11: 불가능
간격 12: 불가능
간격 13: 불가능
가장 넓은 간격: 10
```

**코드 해석**
- `last`는 마지막으로 횃불을 건 자리입니다. `spots[i] - last >= gap`일 때만 걸고 `last`를 그 자리로 옮깁니다. 걸지 않고 지나친 자리에서는 `last`가 그대로입니다. 지나친 자리의 수는 `spots.Length - placed`입니다.
- 간격 10이면 2, 12, 25, 40에 걸어 4개가 됩니다. 간격 11이면 2, 18, 31에 걸고 나서 40이 31에서 9밖에 떨어져 있지 않아 3개에서 끝납니다.
- `high`의 처음 값은 맨 앞자리와 맨 끝자리 사이의 거리 38입니다. 이보다 넓은 간격으로는 횃불을 2개도 걸 수 없습니다.
- 가능이면 더 넓은 간격도 되는지 보려고 `low = mid + 1`로 올리고, 불가능이면 `high = mid - 1`로 내립니다. 15-6과 두 줄의 자리가 서로 바뀌었습니다.

어느 쪽을 버릴지 헷갈리면 "가능일 때 더 욕심낼 방향이 어디인가"를 생각합니다. 가장 짧은 시간을 찾을 때는 가능이면 더 작은 쪽을 보고, 가장 넓은 간격을 찾을 때는 가능이면 더 큰 쪽을 봅니다.

자리를 정렬하지 않으면 `spots[i] - last`가 음수가 되기도 해서 판정이 틀립니다. 판정 메서드가 "앞에서부터 차례로 본다"는 생각을 쓰면 먼저 정렬해야 합니다.

### 15-9 `List.Sort()`로 정렬하기

Chapter 06의 정렬은 O(n²)이라 칸이 많으면 느립니다. C# Chapter 18의 `List<T>`에는 훨씬 빠른 방법으로 짠 정렬 메서드 **`Sort()`**가 이미 들어 있습니다. `scores.Sort();`처럼 괄호를 비워 부르면 숫자는 작은 순서, 문자열은 사전 순서로 리스트 안의 값을 직접 다시 늘어놓습니다. 내림차순이 필요하면 정렬한 뒤 순서를 뒤집는 **`Reverse()`**를 부릅니다.

아래를 실행해 숫자와 이름이 정렬되는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> scores = new List<int> { 820, 1250, 970, 640 };
        scores.Sort();
        Console.WriteLine(string.Join(" ", scores));

        scores.Reverse();
        Console.WriteLine(string.Join(" ", scores));

        List<string> names = new List<string> { "하은", "도윤", "서연", "민준" };
        names.Sort();
        Console.WriteLine(string.Join(" ", names));
    }
}
```

**예상 출력**

```text
640 820 970 1250
1250 970 820 640
도윤 민준 서연 하은
```

**코드 해석**
- `new List<int> { … }`는 C# Chapter 20처럼 리스트를 만들면서 값을 바로 넣습니다.
- `scores.Sort();`는 새 리스트를 만들지 않고 `scores` 안의 순서를 바꿉니다. `Reverse()`도 같습니다.
- `string.Join(" ", scores)`는 리스트 값을 공백으로 이어 한 줄 문자열로 만듭니다. `foreach`로 하나씩 찍는 것과 같은 결과를 짧게 씁니다.
- 한글 이름은 가나다순으로 정렬됩니다.

### 15-10 람다로 정렬 기준 정하기

랭킹은 숫자 하나가 아니라 이름과 점수를 함께 가진 객체의 목록입니다. `List<Player>`에 `Sort()`만 부르면 C#은 `Player` 두 개 중 무엇이 앞인지 알 수 없어 실행 중에 오류를 냅니다. 그래서 **비교하는 방법**을 람다로 넘겨줍니다. `players.Sort((a, b) => …)`의 람다는 두 사람 `a`, `b`를 받아 정수 하나를 돌려줍니다. 음수이면 `a`가 앞, 양수이면 `b`가 앞, `0`이면 둘이 같다는 뜻입니다.

이 규칙은 C# Chapter 18의 `CompareTo`가 돌려주는 값과 똑같습니다. `a.Score.CompareTo(b.Score)`는 `a` 점수가 작을 때 음수이므로 **오름차순**이 됩니다. 두 자리를 바꿔 `b.Score.CompareTo(a.Score)`라고 쓰면 점수가 큰 쪽이 앞으로 오는 **내림차순**이 됩니다. C# Chapter 19의 `Array.Sort`에 넘긴 람다와 같은 모양입니다.

아래를 실행해 점수가 높은 순서로 정렬되는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Player
{
    public string Name;
    public int Score;

    public Player(string name, int score)
    {
        Name = name;
        Score = score;
    }
}

class Program
{
    static void Main()
    {
        List<Player> players = new List<Player>
        {
            new Player("민준", 820),
            new Player("서연", 1250),
            new Player("도윤", 970),
            new Player("지호", 640)
        };

        players.Sort((a, b) => b.Score.CompareTo(a.Score));

        for (int i = 0; i < players.Count; i++)
        {
            Console.WriteLine($"{i + 1}위 {players[i].Name} {players[i].Score}");
        }
    }
}
```

**예상 출력**

```text
1위 서연 1250
2위 도윤 970
3위 민준 820
4위 지호 640
```

**코드 해석**
- `(a, b) => b.Score.CompareTo(a.Score)`는 "두 사람을 받아 `b` 점수와 `a` 점수를 비교한 값을 돌려준다"는 람다입니다.
- `a`가 820점, `b`가 1250점이면 `1250.CompareTo(820)`이 양수이므로 `b`인 서연이 앞으로 갑니다.
- 리스트 길이는 배열의 `Length`가 아니라 `Count`입니다.

### 15-11 점수가 같으면 이름순으로

Chapter 06의 삽입 정렬은 같은 점수끼리 원래 순서를 지키는 안정 정렬이었습니다. 그런데 `List.Sort`는 **안정 정렬이 아닙니다**. 점수가 같은 두 사람의 순서는 원래 순서와 상관없이 바뀔 수 있습니다. 랭킹이 볼 때마다 달라 보이면 안 되므로, "점수가 같으면 이름 가나다순" 같은 두 번째 기준을 직접 정해 줍니다.

조건이 둘이라 람다 본문이 한 줄로 끝나지 않습니다. 이럴 때는 `=>` 뒤에 중괄호 `{ }`를 열고 메서드 본문처럼 여러 줄을 쓴 뒤 `return`으로 값을 돌려줍니다. C# Chapter 19에서 배운 **문 람다**입니다. 15-10 코드에서 명단과 람다만 바뀌었습니다. 아래를 실행해 점수가 같은 두 쌍이 이름순으로 놓이는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Player
{
    public string Name;
    public int Score;

    public Player(string name, int score)
    {
        Name = name;
        Score = score;
    }
}

class Program
{
    static void Main()
    {
        List<Player> players = new List<Player>
        {
            new Player("하은", 1250),
            new Player("민준", 820),
            new Player("서연", 1250),
            new Player("도윤", 970),
            new Player("가온", 820)
        };

        players.Sort((a, b) =>
        {
            if (a.Score != b.Score)
            {
                return b.Score.CompareTo(a.Score);
            }
            return a.Name.CompareTo(b.Name);
        });

        for (int i = 0; i < players.Count; i++)
        {
            Console.WriteLine($"{i + 1}위 {players[i].Name} {players[i].Score}");
        }
    }
}
```

**예상 출력**

```text
1위 서연 1250
2위 하은 1250
3위 도윤 970
4위 가온 820
5위 민준 820
```

**코드 해석**
- `(a, b) => { … }`의 중괄호 안은 메서드 본문과 같습니다. 모든 갈래에서 `return`으로 정수를 돌려줘야 합니다.
- 점수가 다르면 15-10과 같은 내림차순 결과를 돌려주고, 같을 때만 다음 줄로 내려가 이름을 비교합니다.
- `a.Name.CompareTo(b.Name)`은 문자열의 사전 순서를 비교합니다. 이름은 `a`, `b` 순서 그대로 썼으므로 오름차순, 곧 가나다순입니다.
- 하은이 서연보다 먼저 들어 있었지만, 이름 기준 덕분에 서연이 언제나 위에 옵니다.

### 15-12 두 가지 순서로 놓아 보고 비교하기

비교 람다가 꼭 값 하나씩을 꺼내 견줄 필요는 없습니다. 람다가 답할 것은 "`a`와 `b` 중 누가 앞인가"뿐이므로, 두 값을 **실제로 두 가지 순서로 놓아 본 결과**를 견주어도 됩니다.

숫자가 적힌 열쇠 조각 `"21"`, `"2"`, `"19"`, `"7"`을 모두 이어 붙여 금고 번호를 만듭니다. 만들 수 있는 번호 중 가장 작은 번호가 정답입니다. 조각을 사전 순서로 정렬해 이으면 될 것 같지만 그렇지 않습니다. `"2"`와 `"21"`은 사전 순서로 `"2"`가 앞이라 `221`이 되는데, 순서를 바꾼 `212`가 더 작습니다.

두 조각 `a`, `b` 중 누가 앞에 와야 하는지는 `a + b`와 `b + a`를 직접 만들어 비교하면 알 수 있습니다. `a + b`가 더 작으면 `a`가 앞입니다. 이것을 그대로 람다로 옮기면 `(a + b).CompareTo(b + a)`입니다. 아래를 실행해 두 정렬의 결과를 비교해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> pieces = new List<string> { "21", "2", "19", "7" };

        pieces.Sort();
        Console.WriteLine($"사전 순서: {string.Join("", pieces)}");

        pieces.Sort((a, b) => (a + b).CompareTo(b + a));
        Console.WriteLine($"놓아 보고 비교: {string.Join("", pieces)}");
    }
}
```

**예상 출력**

```text
사전 순서: 192217
놓아 보고 비교: 192127
```

**코드 해석**
- `a + b`와 `b + a`는 문자열을 잇는 `+`입니다. 조각을 `int`가 아니라 문자열로 둔 까닭입니다. `a`가 `"21"`, `b`가 `"2"`이면 `"212"`와 `"221"`을 비교합니다.
- `a + b`와 `b + a`는 길이가 같습니다. 길이가 같은 숫자 문자열은 사전 순서가 곧 수의 크기 순서이므로 `CompareTo`로 비교해도 됩니다.
- `(a + b).CompareTo(b + a)`는 이은 결과가 작아지는 순서가 앞으로 옵니다. 가장 큰 번호를 만들려면 `(b + a).CompareTo(a + b)`로 두 자리를 바꿉니다.
- `string.Join("", pieces)`는 사이에 아무것도 넣지 않고 이어 붙입니다.

조각이 `int` 배열로 주어지면 C# Chapter 04의 `ToString()`으로 하나씩 문자열로 바꿔 리스트에 담은 뒤 정렬합니다. 가장 큰 번호를 만들 때 조각이 모두 `"0"`이면 결과가 `"000"`처럼 나오므로, 정렬한 뒤 맨 앞 조각이 `"0"`인지 보고 그때는 `"0"` 하나만 답으로 삼습니다.

> **Unity에서는** 같은 C#이므로 랭킹 UI, 인벤토리 정렬 버튼, "가까운 적부터 공격" 목록에 이 장의 `List.Sort`와 람다를 그대로 씁니다. 거리순 정렬이면 `(a, b) => a.distance.CompareTo(b.distance)` 모양입니다. 레벨별 필요 경험치처럼 정렬된 표에서 "지금 경험치가 어느 구간인가"를 찾을 때 이진 탐색을 씁니다. C#의 `List`에도 `BinarySearch` 메서드가 들어 있습니다.

### 15-13 프로그래머스에서 풀어 보기

- [가장 큰 수](https://school.programmers.co.kr/learn/courses/30/lessons/42746): 15-12의 두 가지 순서로 이어 보고 비교하는 람다를 씁니다.
- [입국심사](https://school.programmers.co.kr/learn/courses/30/lessons/43238): 15-5의 판정 메서드와 15-6의 가장 작은 가능한 값 찾기를 쓰고, 15-7처럼 `long`으로 계산합니다.
- [징검다리](https://school.programmers.co.kr/learn/courses/30/lessons/43236): 15-8처럼 정렬한 뒤 앞에서부터 세는 판정으로 가장 큰 가능한 값을 찾습니다. 출발 지점과 도착 지점도 간격을 재는 자리이므로, 마지막으로 남긴 바위에서 도착 지점까지의 거리도 같은 기준으로 검사합니다.

## 연습문제

### 1. 숫자 맞히기 자동 플레이

1부터 100 사이의 비밀 숫자 73을 컴퓨터가 이진 탐색으로 맞히게 하세요. 부를 때마다 숫자와 결과를 출력합니다. 입력은 없고, 비밀 숫자는 `int secret = 73;`으로 둡니다. `low = 1`, `high = 100`에서 시작하고 `mid = low + (high - low) / 2`로 가운데를 구합니다.

```text
50 업
75 다운
62 업
68 업
71 업
73 정답
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int secret = 73;
        int low = 1;
        int high = 100;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;

            if (mid == secret)
            {
                Console.WriteLine($"{mid} 정답");
                break;
            }
            else if (mid < secret)
            {
                Console.WriteLine($"{mid} 업");
                low = mid + 1;
            }
            else
            {
                Console.WriteLine($"{mid} 다운");
                high = mid - 1;
            }
        }
    }
}
```

`mid`가 비밀 숫자와 같으면 `정답`을 출력하고 `break`로 반복을 끝냅니다. 작으면 `업`과 `low = mid + 1`, 크면 `다운`과 `high = mid - 1`로 15-3과 같이 범위를 줄입니다.

</details>

### 2. 몬스터 이름 정렬

몬스터 이름 리스트를 **글자 수가 적은 순서**로, 글자 수가 같으면 가나다순으로 정렬하세요. 입력은 없고, 리스트는 `{ "슬라임", "해골병사", "용", "고블린", "박쥐" }`입니다. `List<string>`과 `Sort`에 문 람다를 쓰고, 글자 수는 `.Length`로 구합니다.

```text
용 박쥐 고블린 슬라임 해골병사
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> names = new List<string> { "슬라임", "해골병사", "용", "고블린", "박쥐" };

        names.Sort((a, b) =>
        {
            if (a.Length != b.Length)
            {
                return a.Length.CompareTo(b.Length);
            }
            return a.CompareTo(b);
        });

        Console.WriteLine(string.Join(" ", names));
    }
}
```

15-11과 같은 모양입니다. 첫 기준인 글자 수가 다를 때는 `a.Length.CompareTo(b.Length)`로 오름차순을 돌려주고, 같을 때만 `a.CompareTo(b)`로 이름을 비교합니다. 고블린과 슬라임은 둘 다 세 글자라 가나다순으로 놓입니다.

</details>

### 3. 경험치로 레벨 찾기

레벨별 필요 누적 경험치 표 `{ 0, 100, 250, 450, 700, 1000 }`에서 0번 칸이 레벨 1입니다. 경험치를 받아 현재 레벨을 출력하세요. 경험치 이하인 값 중 **가장 오른쪽 칸 번호 + 1**이 레벨입니다. 입력은 없고, 경험치 `0`, `520`, `1000`, `5000`을 차례로 검사합니다. 순차 탐색이 아니라 이진 탐색을 쓰고, `a[mid] <= exp`이면 `mid`를 답 후보로 적어 두고 `low = mid + 1`로 오른쪽을 더 찾습니다.

```text
경험치 0: 레벨 1
경험치 520: 레벨 4
경험치 1000: 레벨 6
경험치 5000: 레벨 6
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int FindLevel(int[] a, int exp)
    {
        int low = 0;
        int high = a.Length - 1;
        int answer = 0;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;

            if (a[mid] <= exp)
            {
                answer = mid;
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return answer + 1;
    }

    static void Main()
    {
        int[] table = { 0, 100, 250, 450, 700, 1000 };
        int[] exps = { 0, 520, 1000, 5000 };

        foreach (int exp in exps)
        {
            Console.WriteLine($"경험치 {exp}: 레벨 {FindLevel(table, exp)}");
        }
    }
}
```

같은 값을 찾아도 바로 끝내지 않고, 조건을 만족하는 칸 `answer`를 적어 둔 채 오른쪽을 계속 봅니다. 520은 450(3번 칸)까지 만족하므로 레벨 4입니다. 표의 마지막 값보다 큰 5000은 끝 칸인 5번 칸이 답이 되어 레벨 6입니다.

</details>

### 4. 가장 약한 위력 찾기

몬스터 네 마리의 HP가 `{ 120, 45, 300, 80 }`입니다. 위력이 `power`인 공격으로 HP가 `hp`인 몬스터를 잡으려면 `hp / power`를 올림한 횟수만큼 때려야 합니다. 네 마리를 모두 잡는 공격 횟수의 합이 `limit` 이하가 되는 **가장 작은 위력**을 출력하세요. 입력은 없고, `limit`이 `4`, `9`, `20`일 때를 차례로 구합니다. 위력 하나를 받아 가능한지 답하는 판정 메서드를 만들고, 위력의 범위를 반씩 버립니다. 올림 나눗셈은 Chapter 03의 `(hp + power - 1) / power`를 씁니다.

```text
공격 4번 이하: 위력 300
공격 9번 이하: 위력 75
공격 20번 이하: 위력 30
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static bool CanClear(int[] hps, int limit, int power)
    {
        int hits = 0;
        for (int i = 0; i < hps.Length; i++)
        {
            hits += (hps[i] + power - 1) / power;
        }
        return hits <= limit;
    }

    static int FindMinPower(int[] hps, int limit)
    {
        int low = 1;
        int high = hps[0];
        for (int i = 1; i < hps.Length; i++)
        {
            if (hps[i] > high)
            {
                high = hps[i];
            }
        }
        int answer = high;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;

            if (CanClear(hps, limit, mid))
            {
                answer = mid;
                high = mid - 1;
            }
            else
            {
                low = mid + 1;
            }
        }
        return answer;
    }

    static void Main()
    {
        int[] hps = { 120, 45, 300, 80 };
        int[] limits = { 4, 9, 20 };

        foreach (int limit in limits)
        {
            Console.WriteLine($"공격 {limit}번 이하: 위력 {FindMinPower(hps, limit)}");
        }
    }
}
```

위력이 셀수록 때리는 횟수는 줄어들므로, 판정 결과는 불가능이 이어지다 가능으로 한 번 바뀝니다. 15-6과 같은 방향으로 가능이면 `high = mid - 1`, 불가능이면 `low = mid + 1`입니다. `high`의 처음 값은 가장 큰 HP 300입니다. 위력이 300이면 모든 몬스터가 한 번에 잡혀 합이 4번이므로 틀림없이 가능한 값입니다. 위력 75는 2 + 1 + 4 + 2로 9번이고, 74는 300을 다섯 번 때려야 해서 10번이 됩니다.

</details>

---

[<< 이전 문서](./14-heap-priority-queue.md) / [다음 문서 >>](./16-permutation-backtracking.md)

[상위 문서로 돌아가기](./README.md)

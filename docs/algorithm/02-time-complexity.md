# Chapter 02 반복 횟수로 보는 시간 복잡도

## 학습 목표
- 코드 안에 카운터 변수를 두어 반복이 몇 번 도는지 셀 수 있다.
- 입력 크기 `n`이 커질 때 반복 횟수가 어떻게 늘어나는지 O(1)·O(n)·O(n²)로 구분할 수 있다.
- `Stopwatch`로 코드 실행 시간을 재고, 측정값이 PC와 실행마다 달라지는 이유를 설명할 수 있다.

## 본문

### 02-1 같은 답, 다른 속도

Chapter 01에서 같은 문제를 순서도로 그리면 길이 여러 갈래로 나올 수 있다는 것을 봤습니다. 답이 같아도 **얼마나 많은 일을 하느냐**는 알고리즘마다 다릅니다. 적이 10마리일 때는 차이가 안 느껴지다가, 1000마리가 되면 한쪽은 부드럽게 돌고 다른 쪽은 화면이 뚝뚝 끊깁니다.

"1부터 n까지 더하기"로 차이를 봅시다. 하나는 `for`로 하나씩 더하는 방법이고, 다른 하나는 수학 공식 `n × (n + 1) ÷ 2`를 쓰는 방법입니다. 시간을 초로 재기 전에, 먼저 **몇 번 일했는지**를 셉니다. 반복문 안에 `count++`를 넣어 두면 반복이 돈 횟수가 `count`에 남습니다.

아래를 실행해 두 방법의 답과 일한 횟수를 비교해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 100;

        int count = 0;
        int sum = 0;
        for (int i = 1; i <= n; i++)
        {
            sum += i;
            count++;
        }
        Console.WriteLine($"반복으로 더하기: 합 {sum}, 반복 {count}번");

        int formula = n * (n + 1) / 2;
        Console.WriteLine($"공식으로 계산: 합 {formula}, 계산 1번");
    }
}
```

**예상 출력**

```text
반복으로 더하기: 합 5050, 반복 100번
공식으로 계산: 합 5050, 계산 1번
```

**코드 해석**
- `count`는 일한 횟수를 세는 **카운터 변수**입니다. 반복 본문이 한 번 실행될 때마다 `1`씩 늘어납니다.
- 반복으로 더하면 `n`이 `100`일 때 `100`번 일합니다. 공식은 `n`이 얼마든 곱하기·더하기·나누기 한 줄로 끝납니다.
- 둘 다 답은 `5050`입니다. 답이 같아도 일하는 양이 다르다는 것이 이 장의 출발점입니다.

### 02-2 입력 크기 n에 따라 늘어나는 반복

일하는 양은 보통 **처리할 데이터의 개수**에 따라 바뀝니다. 적 10마리를 검사하는 코드는 적이 100마리가 되면 더 많이 일합니다. 이 데이터 개수를 **입력 크기**라 하고, 흔히 `n`으로 적습니다.

같은 `n`이라도 반복문이 한 겹이냐 두 겹이냐에 따라 늘어나는 속도가 크게 다릅니다. 두 겹 반복은 바깥이 한 번 돌 때마다 안쪽이 `n`번을 통째로 돕니다. 아래를 실행해 `n`을 10배씩 키울 때 두 횟수가 어떻게 변하는지 보세요.

```csharp
using System;

class Program
{
    static int CountLinear(int n)
    {
        int count = 0;
        for (int i = 0; i < n; i++)
        {
            count++;
        }
        return count;
    }

    static int CountSquare(int n)
    {
        int count = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                count++;
            }
        }
        return count;
    }

    static void Main()
    {
        int[] sizes = { 10, 100, 1000 };
        foreach (int n in sizes)
        {
            Console.WriteLine($"n={n}: 한 겹 {CountLinear(n)}번, 두 겹 {CountSquare(n)}번");
        }
    }
}
```

**예상 출력**

```text
n=10: 한 겹 10번, 두 겹 100번
n=100: 한 겹 100번, 두 겹 10000번
n=1000: 한 겹 1000번, 두 겹 1000000번
```

**코드 해석**
- `CountLinear`는 반복이 한 겹이라 `n`번 돕니다. `n`이 10배가 되면 횟수도 10배입니다.
- `CountSquare`는 반복이 두 겹이라 `n × n`번 돕니다. `n`이 10배가 되면 횟수는 `10 × 10`, 즉 100배가 됩니다.
- `n`이 `1000`일 때 두 겹 쪽은 벌써 백만 번입니다. 작은 `n`에서는 차이가 작아 보여도, `n`이 커질수록 벌어지는 폭이 점점 커집니다.

### 02-3 O(1)과 O(n)

반복 횟수를 매번 정확한 숫자로 말하기는 번거롭습니다. 그래서 "`n`이 커질 때 일하는 양이 **어떤 모양으로** 늘어나는가"만 짧게 적는 표기를 씁니다. 이것을 **시간 복잡도**라 하고, `O(…)` 모양으로 적어 "빅 오"라고 읽습니다.

**O(1)**은 `n`이 아무리 커져도 일하는 양이 그대로인 경우입니다. 배열의 첫 칸 읽기, 02-1의 공식 계산이 여기에 속합니다. **O(n)**은 `n`에 비례해 늘어나는 경우입니다. 배열을 처음부터 끝까지 한 번 훑는 반복이 대표적입니다.

배열에서 값을 찾을 때는 운이 좋으면 첫 칸에서 바로 찾고, 운이 나쁘면 끝까지 봐야 합니다. 시간 복잡도는 보통 **가장 운이 나쁜 경우**를 기준으로 말합니다. 아래를 실행해 찾는 값에 따라 비교 횟수가 어떻게 달라지는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int First(int[] items)
    {
        return items[0];
    }

    static int Find(int[] items, int target, out int steps)
    {
        steps = 0;
        for (int i = 0; i < items.Length; i++)
        {
            steps++;
            if (items[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] ids = { 7, 3, 9, 1, 5, 8, 2, 6 };

        Console.WriteLine($"첫 칸: {First(ids)}");

        int steps;
        int index = Find(ids, 7, out steps);
        Console.WriteLine($"7 찾기: 위치 {index}, 비교 {steps}번");

        index = Find(ids, 6, out steps);
        Console.WriteLine($"6 찾기: 위치 {index}, 비교 {steps}번");

        index = Find(ids, 4, out steps);
        Console.WriteLine($"4 찾기: 위치 {index}, 비교 {steps}번");
    }
}
```

**예상 출력**

```text
첫 칸: 7
7 찾기: 위치 0, 비교 1번
6 찾기: 위치 7, 비교 8번
4 찾기: 위치 -1, 비교 8번
```

**코드 해석**
- `First`는 배열이 8칸이든 8만 칸이든 `items[0]` 하나만 읽습니다. O(1)입니다.
- `Find`는 앞에서부터 하나씩 비교합니다. C# 과정 Chapter 08의 `out`으로 비교 횟수 `steps`를 함께 돌려받습니다.
- `7`은 첫 칸이라 `1`번, `6`은 마지막 칸이라 `8`번, 없는 `4`도 끝까지 봐야 하므로 `8`번입니다. 가장 나쁜 경우가 칸 수 `n`번이므로 `Find`는 O(n)입니다.
- 찾지 못하면 `-1`을 돌려줍니다. 배열 위치는 `0`부터라 `-1`은 "없음" 표시로 쓰기 좋습니다.

### 02-4 O(n²): 두 겹 반복

**O(n²)**은 `n`이 2배가 되면 일하는 양이 4배, 10배가 되면 100배로 늘어나는 경우입니다. 02-2의 두 겹 반복이 이 모양입니다. "n제곱"이라고 읽습니다.

게임에서 O(n²)는 "모든 적끼리 서로 부딪쳤는지 검사"처럼 **둘씩 짝을 지어 보는 일**에서 자주 나옵니다. 이때 A와 B를 검사했으면 B와 A는 다시 볼 필요가 없으므로, 안쪽 반복을 `j = i + 1`부터 시작합니다. 아래를 실행해 적 수를 두 배씩 늘릴 때 검사 횟수가 몇 배가 되는지 보세요.

```csharp
using System;

class Program
{
    static int CountPairChecks(int enemyCount)
    {
        int checks = 0;
        for (int i = 0; i < enemyCount; i++)
        {
            for (int j = i + 1; j < enemyCount; j++)
            {
                checks++;
            }
        }
        return checks;
    }

    static void Main()
    {
        int[] sizes = { 10, 20, 40, 80 };
        foreach (int n in sizes)
        {
            Console.WriteLine($"적 {n}마리: 쌍 검사 {CountPairChecks(n)}번");
        }
    }
}
```

**예상 출력**

```text
적 10마리: 쌍 검사 45번
적 20마리: 쌍 검사 190번
적 40마리: 쌍 검사 780번
적 80마리: 쌍 검사 3160번
```

**코드 해석**
- `j = i + 1`로 이미 본 짝을 건너뛰어 검사 횟수가 `n × n`의 절반쯤인 `n × (n - 1) ÷ 2`가 됩니다.
- 그래도 적이 2배가 될 때 검사 횟수는 약 4배씩 늡니다. `45 → 190 → 780 → 3160`입니다.
- 절반으로 줄여도 늘어나는 **모양**은 그대로 제곱입니다. 시간 복잡도는 모양만 보므로 앞에 붙은 `÷ 2` 같은 숫자는 떼고 O(n²)라고 씁니다.

세 가지를 한 표로 정리하면 다음과 같습니다.

| 표기 | n이 2배가 되면 | 코드 모양 | 게임 예 |
|---|---|---|---|
| O(1) | 그대로 | 반복 없음 | 배열 칸 하나 읽기, 공식 계산 |
| O(n) | 2배 | 한 겹 반복 | 모든 적의 체력 깎기, 값 찾기 |
| O(n²) | 4배 | 두 겹 반복 | 모든 적끼리 충돌 검사 |

### 02-5 Stopwatch로 시간 재기

반복 횟수는 어느 컴퓨터에서 세도 같은 숫자가 나옵니다. 하지만 실제로 게임이 느려지는지는 **시간**을 재 봐야 압니다. C#에는 초시계처럼 시간을 재는 **`Stopwatch`** 클래스가 있습니다. 파일 맨 위에 `using System.Diagnostics;`를 적어야 쓸 수 있습니다.

| 사용형 | 뜻 |
|---|---|
| `Stopwatch watch = Stopwatch.StartNew();` | 새 초시계를 만들고 바로 잰다 |
| `watch.Stop();` | 재기를 멈춘다 |
| `watch.Elapsed.TotalMilliseconds` | 잰 시간을 **밀리초**로 돌려준다. 1밀리초는 1000분의 1초이고, 자료형은 `double` |

출력할 때 `{값:F3}`처럼 중괄호 안 값 뒤에 `:F3`을 붙이면 소수 셋째 자리까지만 반올림해 보여 줍니다. `:F1`이면 첫째 자리까지입니다.

아래를 실행해 O(n)과 O(n²) 코드에 걸린 시간을 비교해 보세요. 숫자는 컴퓨터와 실행마다 다르게 나옵니다.

```csharp
using System;
using System.Diagnostics;

class Program
{
    static int Linear(int n)
    {
        int count = 0;
        for (int i = 0; i < n; i++)
        {
            count++;
        }
        return count;
    }

    static int Square(int n)
    {
        int count = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                count++;
            }
        }
        return count;
    }

    static void Main()
    {
        int[] sizes = { 2000, 4000, 8000 };

        foreach (int n in sizes)
        {
            Stopwatch watch = Stopwatch.StartNew();
            Linear(n);
            watch.Stop();
            double linearMs = watch.Elapsed.TotalMilliseconds;

            watch = Stopwatch.StartNew();
            Square(n);
            watch.Stop();
            double squareMs = watch.Elapsed.TotalMilliseconds;

            Console.WriteLine($"n={n}: O(n) {linearMs:F3}ms, O(n²) {squareMs:F1}ms");
        }
    }
}
```

**예상 출력**

한 번 실행한 예입니다. 숫자는 실행할 때마다 다릅니다.

```text
n=2000: O(n) 0.044ms, O(n²) 2.4ms
n=4000: O(n) 0.002ms, O(n²) 9.3ms
n=8000: O(n) 0.004ms, O(n²) 39.0ms
```

**코드 해석**
- `Stopwatch.StartNew()`와 `watch.Stop()` 사이에 둔 코드만 시간이 잡힙니다. 재고 싶은 코드 바로 앞뒤에 둡니다.
- 같은 변수 `watch`에 새 초시계를 다시 넣어 두 번째 측정을 합니다.
- O(n²) 쪽은 `n`이 2배가 될 때 시간이 대략 4배씩 늡니다. 02-4에서 센 횟수와 같은 모양입니다.
- O(n) 쪽은 너무 빨라 `0.00…ms` 수준입니다. 이렇게 짧은 시간은 잴 때마다 크게 흔들려서 비교하기 어렵습니다.

### 02-6 측정값이 PC마다 다른 이유

02-5의 예상 출력을 자세히 보면 이상한 곳이 있습니다. `n=2000`의 O(n)이 `n=4000`보다 **더 오래** 걸렸습니다. 같은 프로그램을 다시 실행하면 숫자가 또 달라집니다. 시간 측정은 코드 말고도 여러 가지에 영향을 받기 때문입니다.

| 원인 | 설명 |
|---|---|
| 컴퓨터 성능 | 계산을 하는 부품인 CPU가 빠른 PC일수록 같은 코드도 빨리 끝난다 |
| 다른 프로그램 | 브라우저, 메신저가 함께 돌면 컴퓨터가 일을 나눠 하느라 느려진다 |
| 첫 실행 준비 | C# 코드는 메서드를 처음 부를 때 실행할 준비를 하느라 시간이 더 든다. 첫 측정이 유난히 큰 이유 |
| 너무 짧은 시간 | 1밀리초보다 훨씬 짧으면 초시계 자체의 오차가 더 커진다 |

그래서 시간을 비교할 때는 몇 가지를 지킵니다. 같은 PC에서, 여러 번 재고, 한 번 재기에 충분히 오래 걸리도록 `n`을 키웁니다. 그리고 숫자 하나보다 **`n`을 키울 때 몇 배가 되는지**를 봅니다. 다른 사람 PC에서 `39ms`가 `20ms`로 나와도, `n`이 2배일 때 4배가 된다는 모양은 똑같습니다. 반복 횟수 세기와 시간 재기를 함께 쓰는 이유가 이것입니다.

| 방법 | 장점 | 한계 |
|---|---|---|
| 반복 횟수 세기 | 어느 PC에서나 같은 숫자. 시간 복잡도와 바로 연결됨 | 실제로 몇 초 걸리는지는 모름 |
| `Stopwatch`로 재기 | 실제 걸린 시간을 앎 | PC·실행마다 숫자가 흔들림 |

> **Unity에서는** 게임이 1초에 수십 번 화면을 다시 그리고, 그때마다 스크립트의 `Update` 메서드를 부릅니다. 적 100마리가 서로 충돌을 검사하는 O(n²) 코드를 `Update`에 넣으면 한 번 그릴 때마다 약 5000번, 1초에 수십만 번을 검사합니다. Unity에는 어느 코드가 시간을 많이 쓰는지 보여 주는 **Profiler** 창이 있는데, 이 장의 `Stopwatch`를 게임 전체에 붙여 둔 것과 같습니다. 3D 과정 Chapter 24에서 Profiler를 직접 열어 봅니다.

## 연습문제

### 1. 시간 복잡도 고르기

아래 세 코드 조각의 시간 복잡도를 O(1), O(n), O(n²) 중에서 고르고, 이유를 한 줄로 쓰세요. 가장 운이 나쁜 경우를 기준으로 판단합니다.

```csharp
// (가)
int last = items[items.Length - 1];

// (나)
int total = 0;
foreach (int v in items) { total += v; }

// (다)
for (int i = 0; i < items.Length; i++)
    for (int j = 0; j < items.Length; j++)
        if (i != j && items[i] == items[j]) Console.WriteLine("중복");
```

```text
(가) O(1) - 반복 없이 칸 하나만 읽음
```

<details><summary>정답</summary>

```text
(가) O(1) - 반복 없이 마지막 칸 하나만 읽음
(나) O(n) - 모든 칸을 한 번씩 봄
(다) O(n²) - 두 겹 반복으로 모든 짝을 봄
```

(가)는 `items`가 몇 칸이든 `items[items.Length - 1]` 하나만 읽습니다. (다)는 바깥이 한 번 돌 때마다 안쪽이 `n`번을 통째로 돌아 `n × n`번 비교합니다.

</details>

### 2. 합이 31인 짝 찾기

배열 `{ 4, 8, 15, 16, 23, 42 }`에서 두 수를 골라 더한 값이 `31`이 되는 짝을 모두 찾아 출력하고, 비교한 횟수도 출력하세요. 02-4처럼 안쪽 반복을 `j = i + 1`부터 시작하고, 카운터 변수로 비교 횟수를 셉니다.

```text
8 + 23
15 + 16
비교 15번
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] numbers = { 4, 8, 15, 16, 23, 42 };
        int target = 31;

        int count = 0;
        for (int i = 0; i < numbers.Length; i++)
        {
            for (int j = i + 1; j < numbers.Length; j++)
            {
                count++;
                if (numbers[i] + numbers[j] == target)
                {
                    Console.WriteLine($"{numbers[i]} + {numbers[j]}");
                }
            }
        }

        Console.WriteLine($"비교 {count}번");
    }
}
```

```text
8 + 23
15 + 16
비교 15번
```

6칸이면 짝의 수는 `6 × 5 ÷ 2 = 15`이므로 비교도 `15`번입니다.

</details>

### 3. 세 번 재서 배수 비교하기

02-5의 코드에서 `sizes`를 `{ 1000, 2000, 4000, 8000 }`로 바꾸고 프로그램을 세 번 실행하세요. 실행마다 `n=8000`의 O(n²) 시간과, `n=4000` 대비 몇 배인지를 표로 적으세요. 숫자가 실행마다 다른 이유를 02-6의 표에서 하나 이상 골라 함께 씁니다.

```text
1회 39.0ms, 4.2배
```

<details><summary>정답</summary>

02-5의 `Main`에서 첫 줄만 바꿉니다.

```csharp
int[] sizes = { 1000, 2000, 4000, 8000 };
```

한 PC에서 세 번 실행한 예입니다. 시간은 PC와 실행마다 다르지만 배수는 4 근처로 나옵니다.

| 실행 | n=4000 | n=8000 | 배수 |
|---|---|---|---|
| 1회 | 9.5ms | 39.9ms | 4.2배 |
| 2회 | 13.4ms | 58.2ms | 4.3배 |
| 3회 | 11.3ms | 54.0ms | 4.8배 |

숫자가 흔들리는 이유는 함께 돌던 다른 프로그램, 첫 실행 준비 같은 것입니다. `n=1000`의 O(n)이 유난히 큰 것도 첫 실행 준비 때문입니다. 정확한 숫자보다 `n`을 2배로 키울 때 약 4배가 된다는 모양을 봅니다.

</details>

---

[<< 이전 문서](./01-algorithm-flowchart.md) / [다음 문서 >>](./18-math-basics.md)

[상위 문서로 돌아가기](./README.md)

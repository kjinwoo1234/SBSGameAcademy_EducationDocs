# Chapter 18 표를 채워 푸는 문제

## 학습 목표
- 재귀와 `memo` 배열로 풀던 문제를 반복문으로 표를 앞에서부터 채워 풀 수 있다.
- 새 문제를 만나면 칸의 뜻, 처음 칸, 채우는 식을 정해 표를 세울 수 있다.
- 1차원 표, 격자 표, 값을 칸 번호로 쓰는 표, 구간을 나누는 표를 구별해 쓸 수 있다.
- 가장자리 칸, 원형 배치, 너무 큰 답을 각각 어떻게 다루는지 설명할 수 있다.

## 본문

### 18-1 기억해 둔 답을 앞에서부터 채우기

Chapter 05의 05-7에서는 피보나치 수를 구할 때 `memo` 배열에 답을 적어 두어 같은 계산을 두 번 하지 않았습니다. 그때 `Fib(90)`을 부르면 재귀가 `Fib(89)`, `Fib(88)`, …로 내려갔다가, 바닥인 `Fib(2)`와 `Fib(1)`에서 돌아오면서 `memo[3]`, `memo[4]`, …, `memo[90]` 순서로 칸이 채워졌습니다.

칸이 채워지는 순서가 결국 3번부터 90번까지라면, 재귀로 내려갔다 올 필요 없이 **처음부터 3번 칸, 4번 칸, … 순서로 채우면** 됩니다. `memo[i]`를 채울 때 필요한 `memo[i - 1]`과 `memo[i - 2]`는 바로 앞에서 이미 채웠기 때문입니다.

```text
칸 번호   1   2   3   4   5   6   7   8
값        1   1   2   3   5   8  13  21
                  ↑
          앞의 두 칸(1, 1)을 더해 채운다. 다음 칸도 같은 방법으로 채운다.
```

아래를 실행해 05-7과 같은 답이 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static long Fib(int n)
    {
        long[] table = new long[n + 2];
        table[1] = 1;
        table[2] = 1;

        for (int i = 3; i <= n; i++)
        {
            table[i] = table[i - 1] + table[i - 2];
        }
        return table[n];
    }

    static void Main()
    {
        for (int n = 1; n <= 10; n++)
        {
            Console.Write(Fib(n) + " ");
        }
        Console.WriteLine();
        Console.WriteLine($"Fib(90) = {Fib(90)}");
    }
}
```

**예상 출력**

```text
1 1 2 3 5 8 13 21 34 55 
Fib(90) = 2880067194370816120
```

**코드 해석**
- `long[] table = new long[n + 2];`는 `n`이 1이어도 `table[2]`에 값을 넣을 수 있도록 칸을 하나 더 만든 것입니다.
- `table[1] = 1; table[2] = 1;`은 재귀의 종료 조건이 하던 일입니다. 다른 칸에 기대지 않고 바로 답을 아는 칸을 먼저 채웁니다.
- `for` 문은 3번 칸부터 `n`번 칸까지 한 칸씩 채웁니다. 재귀의 `Fib(n - 1) + Fib(n - 2)`가 `table[i - 1] + table[i - 2]`로 바뀌었을 뿐입니다.
- 메서드가 자기 자신을 부르지 않으므로 05-8의 스택 오버플로를 걱정할 필요가 없습니다. `n`이 100만이어도 반복문이 100만 번 돌 뿐입니다.

이렇게 **큰 문제의 답을 작은 문제의 답으로 만들고, 작은 문제의 답을 표에 적어 두어 한 번씩만 구하는 방법**을 **동적 계획법**이라고 합니다. 영어 Dynamic Programming을 줄여 **DP**라고도 부릅니다. 이름은 어렵지만 하는 일은 "표를 순서대로 채운다"가 전부입니다. 05-7처럼 재귀에 기억을 붙이는 것도, 지금처럼 반복문으로 채우는 것도 모두 동적 계획법입니다.

표를 채워 풀 수 있는 문제에는 두 가지 성질이 있습니다.

| 성질 | 피보나치에서는 |
|---|---|
| 큰 문제의 답이 더 작은 문제의 답만으로 정해진다 | `Fib(n)`은 `Fib(n - 1)`과 `Fib(n - 2)`만 알면 된다 |
| 같은 작은 문제가 여러 번 필요하다 | 05-6의 그림에서 `Fib(3)`이 여러 번 나왔다 |

### 18-2 표를 세울 때 정하는 세 가지

새 문제를 표로 풀려면 세 가지를 정해야 합니다.

| 정할 것 | 묻는 말 |
|---|---|
| 칸의 뜻 | `table[i]`에 무엇을 적는가 |
| 처음 칸 | 다른 칸 없이 바로 답을 아는 칸은 어디인가 |
| 채우는 식 | 이미 채운 칸들로 새 칸을 어떻게 만드는가 |

발판 건너기로 연습해 봅시다. 캐릭터가 0번 발판에 서 있고, 한 번에 **1칸, 2칸, 3칸** 중 하나를 골라 앞으로 점프합니다. 7번 발판에 닿는 방법은 모두 몇 가지일까요? `1칸 → 2칸`과 `2칸 → 1칸`은 다른 방법으로 셉니다.

**칸의 뜻.** `ways[i]`는 "0번에서 출발해 `i`번 발판에 닿는 방법의 수"입니다. 구하려는 답은 `ways[7]`입니다.

**처음 칸.** `ways[0] = 1`입니다. 출발 발판에는 "아무 점프도 하지 않는다"는 한 가지 방법으로 이미 서 있습니다.

**채우는 식.** `i`번 발판에 닿는 **마지막 점프**가 무엇이었는지로 나누어 생각합니다. 마지막 점프는 1칸, 2칸, 3칸 중 하나입니다.

```text
마지막 점프가 1칸  →  그 직전에 i-1번 발판에 있었다  →  ways[i-1]가지
마지막 점프가 2칸  →  그 직전에 i-2번 발판에 있었다  →  ways[i-2]가지
마지막 점프가 3칸  →  그 직전에 i-3번 발판에 있었다  →  ways[i-3]가지
```

세 경우는 서로 겹치지 않고, 이 밖의 경우는 없습니다. 그래서 `ways[i] = ways[i - 1] + ways[i - 2] + ways[i - 3]`입니다. 이렇게 "마지막 한 걸음이 무엇이었나"로 경우를 나누는 것이 채우는 식을 찾는 가장 흔한 방법입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 7;
        long[] ways = new long[n + 1];
        ways[0] = 1;

        for (int i = 1; i <= n; i++)
        {
            ways[i] = ways[i - 1];
            if (i >= 2)
            {
                ways[i] += ways[i - 2];
            }
            if (i >= 3)
            {
                ways[i] += ways[i - 3];
            }
        }

        for (int i = 0; i <= n; i++)
        {
            Console.WriteLine($"{i}번 발판: {ways[i]}가지");
        }
    }
}
```

**예상 출력**

```text
0번 발판: 1가지
1번 발판: 1가지
2번 발판: 2가지
3번 발판: 4가지
4번 발판: 7가지
5번 발판: 13가지
6번 발판: 24가지
7번 발판: 44가지
```

**코드 해석**
- `if (i >= 2)`와 `if (i >= 3)`은 표 밖을 읽지 않게 막습니다. 1번 발판에는 2칸 점프로 올 수 없으므로 `ways[-1]`을 더하면 안 됩니다.
- 3번 발판의 4가지는 `1+1+1`, `1+2`, `2+1`, `3`입니다. 손으로 센 것과 표가 맞는지 작은 칸에서 꼭 확인합니다.
- 점프 종류가 바뀌어도 칸의 뜻은 그대로이고 채우는 식의 더하는 칸만 바뀝니다. 1칸과 2칸만 뛸 수 있다면 `ways[i - 1] + ways[i - 2]`가 되어 피보나치와 같은 식이 됩니다.

### 18-3 답이 너무 커질 때 나머지로 줄이기

방법의 수는 발판이 늘 때마다 두 배 가까이 불어납니다. 18-2의 표를 `long`으로 80번 발판까지 채워 봅시다.

```csharp
using System;

class Program
{
    static long CountWays(int n)
    {
        long[] ways = new long[n + 1];
        ways[0] = 1;

        for (int i = 1; i <= n; i++)
        {
            ways[i] = ways[i - 1];
            if (i >= 2)
            {
                ways[i] += ways[i - 2];
            }
            if (i >= 3)
            {
                ways[i] += ways[i - 3];
            }
        }
        return ways[n];
    }

    static void Main()
    {
        int[] values = { 30, 60, 72, 73, 80 };

        foreach (int n in values)
        {
            Console.WriteLine($"{n}번 발판: {CountWays(n)}가지");
        }
    }
}
```

**예상 출력**

```text
30번 발판: 53798080가지
60번 발판: 4680045560037375가지
72번 발판: 7015254043203144209가지
73번 발판: -5543680227583415947가지
80번 발판: -3499197788614132815가지
```

73번부터 음수가 나왔습니다. `long`이 담을 수 있는 가장 큰 값은 약 922경인데 방법의 수가 그것을 넘었기 때문입니다. C# Chapter 04에서 `int.MaxValue`에 1을 더하면 음수가 되던 것과 같은 일입니다.

이렇게 답이 어떤 타입에도 담기지 않을 만큼 커지는 문제는 보통 **답을 정해진 수로 나눈 나머지**를 구하라고 합니다. 이때 쓰는 성질이 하나 있습니다.

> 두 수를 더한 뒤 나머지를 구한 값은, 각각 나머지를 구해 더한 뒤 다시 나머지를 구한 값과 같다.

10으로 나눈 나머지로 확인해 봅시다. `(27 + 48) % 10`은 `75 % 10`이므로 5입니다. 먼저 나머지를 내면 `27 % 10`은 7, `48 % 10`은 8이고, `(7 + 8) % 10`은 `15 % 10`이므로 역시 5입니다. 일의 자리만 알면 합의 일의 자리를 알 수 있는 것과 같은 이치입니다.

그러므로 표의 칸마다 **더할 때마다 나머지를 내어** 작은 수로 유지해도 마지막 답의 나머지는 달라지지 않습니다. 반대로 끝까지 다 구한 뒤 한 번만 나머지를 내면, 그 전에 이미 값이 넘쳐 틀린 답이 나옵니다. 나누는 수를 1000007로 정하고 두 방법을 비교해 봅시다. 나누는 수는 C# 02-11의 `const`로 이름을 붙여 둡니다.

```csharp
using System;

class Program
{
    const int Mod = 1000007;

    static long CountWays(int n)
    {
        long[] ways = new long[n + 1];
        ways[0] = 1;

        for (int i = 1; i <= n; i++)
        {
            ways[i] = ways[i - 1];
            if (i >= 2)
            {
                ways[i] += ways[i - 2];
            }
            if (i >= 3)
            {
                ways[i] += ways[i - 3];
            }
        }
        return ways[n];
    }

    static int CountWaysMod(int n)
    {
        int[] ways = new int[n + 1];
        ways[0] = 1;

        for (int i = 1; i <= n; i++)
        {
            ways[i] = ways[i - 1];
            if (i >= 2)
            {
                ways[i] = (ways[i] + ways[i - 2]) % Mod;
            }
            if (i >= 3)
            {
                ways[i] = (ways[i] + ways[i - 3]) % Mod;
            }
        }
        return ways[n];
    }

    static void Main()
    {
        Console.WriteLine($"30번, 다 구한 뒤 나머지: {CountWays(30) % Mod}");
        Console.WriteLine($"30번, 더할 때마다 나머지: {CountWaysMod(30)}");
        Console.WriteLine($"80번, 다 구한 뒤 나머지: {CountWays(80) % Mod}");
        Console.WriteLine($"80번, 더할 때마다 나머지: {CountWaysMod(80)}");
        Console.WriteLine($"5000번, 더할 때마다 나머지: {CountWaysMod(5000)}");
    }
}
```

**예상 출력**

```text
30번, 다 구한 뒤 나머지: 797709
30번, 더할 때마다 나머지: 797709
80번, 다 구한 뒤 나머지: -72008
80번, 더할 때마다 나머지: 917077
5000번, 더할 때마다 나머지: 635433
```

**코드 해석**
- 30번 발판은 값이 넘치지 않으므로 두 방법의 답이 같습니다. 더할 때마다 나머지를 내도 답이 달라지지 않는다는 확인입니다.
- 80번 발판은 `CountWays`가 이미 넘친 값을 돌려주므로 "다 구한 뒤 나머지"가 음수로 틀렸습니다. 더할 때마다 나머지를 낸 쪽이 옳은 답입니다.
- `ways[i] = (ways[i] + ways[i - 2]) % Mod;`처럼 **더하기 한 번마다** 나머지를 냅니다. 칸의 값이 늘 `Mod`보다 작으므로 두 칸을 더해도 `int` 범위를 넘지 않고, 표를 `long`이 아닌 `int`로 만들 수 있습니다.
- 5000번 발판처럼 실제 값의 자릿수가 천 자리가 넘는 경우에도 나머지는 바로 구해집니다.

나머지로 줄이는 방법은 **개수를 세는 표**에만 씁니다. 가장 큰 값이나 가장 작은 값을 고르는 표에서는 쓰면 안 됩니다. 나머지를 낸 뒤에는 어느 쪽이 원래 더 컸는지 알 수 없기 때문입니다.

### 18-4 고르거나 건너뛰기: 가장 큰 값을 적는 표

표에는 개수뿐 아니라 "지금까지 얻을 수 있는 가장 좋은 값"도 적을 수 있습니다.

던전 복도에 보물 상자가 일렬로 놓여 있고 상자마다 든 골드가 다릅니다. 그런데 상자 하나를 열면 **바로 옆 상자들이 잠깁니다**. 즉 이웃한 두 상자를 모두 열 수는 없습니다. 골드를 가장 많이 얻으려면 어떤 상자를 열어야 할까요?

Chapter 17의 탐욕법처럼 "골드가 가장 많은 상자부터 연다"로는 풀리지 않습니다. 상자가 `6, 9, 5`일 때 9를 먼저 열면 양옆이 잠겨 9골드로 끝나지만, 양 끝의 6과 5를 열면 11골드입니다. 지금 가장 좋은 선택이 뒤의 선택을 막기 때문에 모든 경우를 따져야 하고, 표가 그 일을 빠르게 해 줍니다.

**칸의 뜻.** `best[i]`는 "0번부터 `i`번 상자까지만 있다고 할 때 얻을 수 있는 가장 많은 골드"입니다.

**채우는 식.** 마지막 상자인 `i`번을 **여는 경우**와 **열지 않는 경우**로 나눕니다.

```text
i번을 열지 않는다  →  i-1번까지에서 얻은 최대와 같다          →  best[i-1]
i번을 연다         →  i-1번은 못 연다. i-2번까지의 최대에 더한다  →  best[i-2] + gold[i]
```

둘 중 큰 쪽이 `best[i]`입니다. 둘 중 큰 값은 C# 04-16의 `Math.Max`로 고릅니다.

**처음 칸.** `best[0]`은 상자가 하나뿐이니 `gold[0]`이고, `best[1]`은 상자 둘 중 하나만 열 수 있으니 둘 중 큰 값입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] gold = { 7, 3, 4, 9, 2, 8 };
        int[] best = new int[gold.Length];

        best[0] = gold[0];
        best[1] = Math.Max(gold[0], gold[1]);

        for (int i = 2; i < gold.Length; i++)
        {
            int skip = best[i - 1];
            int open = best[i - 2] + gold[i];
            best[i] = Math.Max(skip, open);
        }

        for (int i = 0; i < gold.Length; i++)
        {
            Console.WriteLine($"{i}번 상자까지: {best[i]}골드");
        }
    }
}
```

**예상 출력**

```text
0번 상자까지: 7골드
1번 상자까지: 7골드
2번 상자까지: 11골드
3번 상자까지: 16골드
4번 상자까지: 16골드
5번 상자까지: 24골드
```

**코드 해석**
- `best[1]`이 7인 것은 0번(7골드)과 1번(3골드) 중 0번만 연 것입니다.
- `best[3]`의 16은 `best[1] + gold[3]`, 즉 7 + 9입니다. 3번을 열지 않는 경우인 `best[2]`의 11보다 큽니다.
- `best[4]`는 4번(2골드)을 열면 `best[2] + 2`로 13이고, 열지 않으면 `best[3]`의 16이므로 16입니다. 표는 "열지 않는 쪽이 낫다"는 판단도 스스로 합니다.
- 마지막 칸 `best[5]`의 24골드는 0번, 3번, 5번을 연 7 + 9 + 8입니다.

표의 한 칸은 "여기까지의 가장 좋은 답"만 기억합니다. 어떤 상자를 열어서 그 값이 되었는지는 적지 않아도 다음 칸을 채우는 데 지장이 없습니다. 칸의 뜻을 정할 때는 이렇게 **다음 칸을 채우는 데 꼭 필요한 것만** 담습니다.

### 18-5 원형을 일렬 두 번으로

이번에는 상자가 방 한가운데를 둘러싸고 **원형**으로 놓여 있습니다. 마지막 상자의 옆이 첫 상자이므로, 첫 상자와 마지막 상자도 같이 열 수 없습니다.

18-4의 표를 그대로 쓰면 곤란합니다. `best[i]`를 채울 때 "0번 상자를 열었는지"를 모르는데, 마지막 상자를 열 수 있는지는 거기에 달려 있기 때문입니다.

이럴 때는 원을 끊어 **일렬 문제 두 개**로 바꿉니다. 첫 상자와 마지막 상자를 둘 다 여는 답은 없으므로, 답은 반드시 아래 둘 중 하나에 들어 있습니다.

```text
마지막 상자를 열지 않는 답  →  0번부터 n-2번까지만 놓인 일렬 문제
첫 상자를 열지 않는 답      →  1번부터 n-1번까지만 놓인 일렬 문제
```

한쪽 끝 상자를 아예 없는 셈 치면 남은 상자들은 양 끝이 이어지지 않은 일렬입니다. 일렬 문제를 두 번 풀어 큰 쪽을 고르면 됩니다. 둘 다 열지 않는 답은 양쪽에 모두 들어 있지만, 큰 값을 고르는 것이라 두 번 따져도 답은 달라지지 않습니다.

18-4의 코드를 "배열의 `from`번부터 `to`번까지만 본다"는 메서드로 바꾸어 두 번 부릅니다.

```csharp
using System;

class Program
{
    static int BestLine(int[] gold, int from, int to)
    {
        int count = to - from + 1;
        int[] best = new int[count];
        best[0] = gold[from];

        for (int i = 1; i < count; i++)
        {
            int skip = best[i - 1];
            int open = gold[from + i];
            if (i >= 2)
            {
                open += best[i - 2];
            }
            best[i] = Math.Max(skip, open);
        }
        return best[count - 1];
    }

    static int BestCircle(int[] gold)
    {
        int n = gold.Length;
        if (n == 1)
        {
            return gold[0];
        }

        int withoutLast = BestLine(gold, 0, n - 2);
        int withoutFirst = BestLine(gold, 1, n - 1);
        return Math.Max(withoutLast, withoutFirst);
    }

    static void Main()
    {
        int[] gold = { 7, 3, 4, 9, 2, 8 };

        Console.WriteLine($"일렬: {BestLine(gold, 0, gold.Length - 1)}골드");
        Console.WriteLine($"마지막 상자를 뺀 일렬: {BestLine(gold, 0, gold.Length - 2)}골드");
        Console.WriteLine($"첫 상자를 뺀 일렬: {BestLine(gold, 1, gold.Length - 1)}골드");
        Console.WriteLine($"원형: {BestCircle(gold)}골드");
    }
}
```

**예상 출력**

```text
일렬: 24골드
마지막 상자를 뺀 일렬: 16골드
첫 상자를 뺀 일렬: 20골드
원형: 20골드
```

**코드 해석**
- `BestLine` 안의 `best[i]`는 "`from`번부터 세어 `i`번째 상자까지의 최대"입니다. 실제 상자 번호는 `from + i`입니다.
- `if (i >= 2)`로 가장자리를 처리했으므로 18-4처럼 `best[1]`을 따로 채우지 않아도 됩니다. `i`가 1일 때는 `open`이 그 상자의 골드뿐입니다.
- 일렬일 때의 24골드는 0번과 5번을 모두 연 답이라 원형에서는 쓸 수 없습니다. 원형의 답은 20골드로 줄었습니다.
- `if (n == 1)`은 상자가 하나뿐일 때입니다. 이때는 `BestLine(gold, 0, -1)`처럼 빈 범위가 되어 버리므로 따로 답합니다.

조건 하나 때문에 표를 세우기 어려울 때, 그 조건을 **경우로 나누어 없애고** 쉬운 문제를 여러 번 푸는 방법은 다른 문제에서도 자주 쓰입니다.

### 18-6 격자 표와 가장자리 칸

칸 번호가 둘인 표도 같은 방법으로 채웁니다. 표는 Chapter 04에서 쓴 2차원 배열(C# 07-16)로 만듭니다.

피라미드 모양 던전이 있습니다. 꼭대기 층에는 방이 하나, 그 아래층에는 둘, 그 아래층에는 셋으로 한 층 내려갈 때마다 방이 하나씩 늘어납니다. 방마다 골드가 있고, 한 층 내려갈 때는 **바로 아래 방**이나 **오른쪽 아래 방**으로만 갈 수 있습니다. 꼭대기에서 맨 아래층까지 내려가며 모을 수 있는 골드의 최대는 얼마일까요?

```text
0층        5
1층      2   7
2층    9   1   3
3층  4   6   8   2
```

배열에는 왼쪽으로 붙여 `gold[y, x]`에 `y`층의 `x`번째 방을 담습니다. `y`층에는 방이 0번부터 `y`번까지 있습니다. 이렇게 담으면 `[y, x]` 방에서 갈 수 있는 곳은 `[y + 1, x]`와 `[y + 1, x + 1]`입니다.

**칸의 뜻.** `best[y, x]`는 "꼭대기에서 `[y, x]` 방까지 오면서 모을 수 있는 가장 많은 골드"입니다.

**채우는 식.** `[y, x]` 방에 오기 **직전에 어느 방에 있었는지**로 나눕니다. 올 수 있는 곳은 바로 위 `[y - 1, x]`와 왼쪽 위 `[y - 1, x - 1]`입니다. 둘 중 더 많이 모아 온 쪽에 이 방의 골드를 더합니다.

**가장자리 칸.** 층의 맨 왼쪽 방(`x`가 0)에는 왼쪽 위 방이 없고, 맨 오른쪽 방(`x`가 `y`)에는 바로 위 방이 없습니다. 이 두 종류의 방은 올 수 있는 길이 하나뿐이므로 따로 처리합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[,] gold =
        {
            { 5, 0, 0, 0 },
            { 2, 7, 0, 0 },
            { 9, 1, 3, 0 },
            { 4, 6, 8, 2 },
        };
        int floors = gold.GetLength(0);
        int[,] best = new int[floors, floors];

        best[0, 0] = gold[0, 0];

        for (int y = 1; y < floors; y++)
        {
            for (int x = 0; x <= y; x++)
            {
                int fromAbove;
                if (x == 0)
                {
                    fromAbove = best[y - 1, 0];
                }
                else if (x == y)
                {
                    fromAbove = best[y - 1, x - 1];
                }
                else
                {
                    fromAbove = Math.Max(best[y - 1, x - 1], best[y - 1, x]);
                }
                best[y, x] = gold[y, x] + fromAbove;
            }
        }

        for (int y = 0; y < floors; y++)
        {
            for (int x = 0; x <= y; x++)
            {
                Console.Write($"{best[y, x],3}");
            }
            Console.WriteLine();
        }

        int answer = 0;
        for (int x = 0; x < floors; x++)
        {
            answer = Math.Max(answer, best[floors - 1, x]);
        }
        Console.WriteLine($"가장 많이 모으면 {answer}골드");
    }
}
```

**예상 출력**

```text
  5
  7 12
 16 13 15
 20 22 23 17
가장 많이 모으면 23골드
```

**코드 해석**
- `gold`의 0은 방이 없는 자리를 채운 것입니다. 안쪽 `for`가 `x <= y`까지만 돌므로 그 자리는 읽지 않습니다.
- `if (x == 0)`과 `else if (x == y)`가 가장자리 칸입니다. 이 구분이 없으면 `best[y - 1, -1]`을 읽어 예외가 나거나, 방이 없는 자리의 0을 읽게 됩니다.
- 위층을 모두 채운 뒤 아래층을 채우므로 `best[y - 1, …]`은 늘 채워져 있습니다. **필요한 칸이 먼저 채워지는 순서**로 도는 것이 표 채우기의 조건입니다.
- 답은 한 칸에 있지 않습니다. 맨 아래층의 어느 방에서 끝나도 되므로 마지막 줄에서 가장 큰 값을 고릅니다. 출력된 표의 23은 5 → 7 → 3 → 8로 내려온 길입니다.
- `{best[y, x],3}`의 `,3`은 C# 02-15에서 배운 칸 너비 맞추기입니다.

### 18-7 격자에서 길의 수 세기

이번에는 격자 맵에서 길의 수를 셉니다. 왼쪽 위 칸에서 출발해 오른쪽 아래 칸까지 가는데, **오른쪽이나 아래로만** 움직일 수 있고 `#` 칸은 벽이라 지나갈 수 없습니다. 갈 수 있는 길은 모두 몇 가지일까요?

**칸의 뜻.** `ways[y, x]`는 "출발 칸에서 `[y, x]` 칸까지 오는 길의 수"입니다.

**채우는 식.** 어떤 칸에 오기 직전에는 **위 칸**이나 **왼쪽 칸**에 있었습니다. 그래서 `ways[y, x] = ways[y - 1, x] + ways[y, x - 1]`입니다. 벽 칸은 올 수 없으니 0입니다. 0으로 두면 그 칸을 거치는 길은 아래 칸과 오른쪽 칸에 저절로 더해지지 않습니다.

**가장자리 칸.** 맨 윗줄에는 위 칸이 없고 맨 왼쪽 줄에는 왼쪽 칸이 없습니다. 18-6처럼 `if`로 나누어도 되지만, 이번에는 다른 방법을 씁니다. 표를 **가로세로 한 줄씩 더 크게** 만들고 맵의 `[0, 0]` 칸을 표의 `[1, 1]` 칸에 대응시킵니다. 그러면 표의 0번 줄과 0번 칸은 아무도 채우지 않은 0으로 남아 맵 바깥을 둘러쌉니다.

```text
표      x=0  1  2  3
y=0       0  0  0  0     ← 맵 바깥. 늘 0
y=1       0  ·  ·  ·
y=2       0  ·  ·  ·     · 이 맵의 칸
```

맨 윗줄 칸이 `ways[y - 1, x]`를 읽으면 바깥의 0이 더해질 뿐이므로 가장자리를 따로 나눌 필요가 없습니다. 답이 커질 수 있으므로 18-3처럼 더할 때마다 나머지를 냅니다.

```csharp
using System;

class Program
{
    const int Mod = 1000007;

    static void Main()
    {
        string[] map =
        {
            ".....",
            ".#...",
            "...#.",
            ".....",
        };
        int height = map.Length;
        int width = map[0].Length;
        int[,] ways = new int[height + 1, width + 1];

        for (int y = 1; y <= height; y++)
        {
            for (int x = 1; x <= width; x++)
            {
                if (map[y - 1][x - 1] == '#')
                {
                    ways[y, x] = 0;
                }
                else if (y == 1 && x == 1)
                {
                    ways[y, x] = 1;
                }
                else
                {
                    ways[y, x] = (ways[y - 1, x] + ways[y, x - 1]) % Mod;
                }
            }
        }

        for (int y = 1; y <= height; y++)
        {
            for (int x = 1; x <= width; x++)
            {
                Console.Write($"{ways[y, x],3}");
            }
            Console.WriteLine();
        }
        Console.WriteLine($"도착 칸까지 {ways[height, width]}가지");
    }
}
```

**예상 출력**

```text
  1  1  1  1  1
  1  0  1  2  3
  1  1  2  0  3
  1  2  4  4  7
도착 칸까지 7가지
```

**코드 해석**
- 표의 `[y, x]` 칸은 맵의 `map[y - 1][x - 1]` 글자에 해당합니다. 한 칸씩 밀려 있다는 점만 조심하면 됩니다. `map[y][x]`로 글자 하나를 꺼내는 것은 Chapter 04의 04-2에서 한 방법입니다.
- 출발 칸은 `ways[1, 1] = 1`로 직접 정합니다. 식대로 계산하면 바깥의 0끼리 더해 0이 되기 때문입니다.
- 출력의 둘째 줄 `1 0 1 2 3`에서 0이 벽입니다. 벽 오른쪽 칸은 위에서 온 1가지만 받았습니다.
- 맨 아래 오른쪽의 7은 위 칸의 3과 왼쪽 칸의 4를 더한 값입니다.

가장자리 칸을 다루는 방법은 이렇게 두 가지입니다. `if`로 가장자리를 가르는 방법과, 바깥에 해가 없는 값을 한 겹 둘러 두는 방법입니다. 개수를 세는 표에서는 0이, 가장 큰 값을 고르는 표에서는 아주 작은 값이 해가 없는 값입니다.

### 18-8 값을 칸 번호로 쓰는 표

지금까지는 칸 번호가 "몇 번째 발판", "몇 번째 상자", "어느 위치"였습니다. 그런데 위치만으로는 다음 칸을 채울 수 없는 문제가 있습니다.

모험가가 방 4개를 차례로 지나갑니다. 방마다 몬스터가 있어 둘 중 하나를 골라야 합니다.

- **싸운다.** 시간은 들지 않지만 그 방의 피해만큼 체력을 잃습니다.
- **돌아간다.** 체력은 그대로지만 그 방의 우회 시간만큼 시간이 듭니다.

우회에 쓴 시간의 합이 제한 시간을 넘으면 안 됩니다. 잃는 체력을 가장 적게 하려면 어느 방에서 돌아가야 할까요?

| 방 | 0번 | 1번 | 2번 | 3번 |
|---|---|---|---|---|
| 싸울 때 잃는 체력 | 30 | 10 | 25 | 40 |
| 돌아갈 때 드는 시간(분) | 4 | 1 | 2 | 5 |

`table[i]`를 "방 `i`개를 지났을 때 잃은 체력의 최솟값"으로만 두면 막힙니다. 체력을 똑같이 30 잃었어도 **시간을 이미 4분 쓴 경우와 하나도 안 쓴 경우**는 앞으로 할 수 있는 선택이 다릅니다. 다음 칸을 채우는 데 필요한 정보가 칸에 빠져 있는 것입니다.

빠진 정보는 **칸 번호에 넣습니다.** 표를 2차원으로 만들고 둘째 번호를 "지금까지 쓴 시간"으로 씁니다.

**칸의 뜻.** `table[i, t]`는 "앞의 방 `i`개를 지났고 우회에 시간을 정확히 `t`분 썼을 때, 잃은 체력의 최솟값"입니다. 그렇게 될 수 없는 칸에는 아주 큰 수 `Impossible`을 적어 둡니다.

**처음 칸.** `table[0, 0] = 0`입니다. 방을 하나도 안 지났고 시간도 안 썼고 체력도 안 잃었습니다. 0번 줄의 나머지 칸은 될 수 없는 경우입니다.

**채우는 식.** 이번에는 방향을 바꾸어, 채워진 칸 `table[i, t]`에서 **다음 줄의 두 칸으로 값을 보냅니다.**

```text
i번 방에서 싸운다    →  table[i+1, t]            에  table[i, t] + damage[i]  를 보낸다
i번 방에서 돌아간다  →  table[i+1, t + time[i]]  에  table[i, t]              를 보낸다
```

한 칸에 값이 여러 번 올 수 있으므로, 올 때마다 이미 적힌 값과 비교해 작은 쪽만 남깁니다. 제한 시간이 5분일 때 표는 이렇게 채워집니다. `-`는 될 수 없는 칸입니다.

| | 0분 | 1분 | 2분 | 3분 | 4분 | 5분 |
|---|---|---|---|---|---|---|
| 방 0개 | 0 | - | - | - | - | - |
| 방 1개 | 30 | - | - | - | 0 | - |
| 방 2개 | 40 | 30 | - | - | 10 | 0 |
| 방 3개 | 65 | 55 | 40 | 30 | 35 | 25 |
| 방 4개 | 105 | 95 | 80 | 70 | 75 | 65 |

"방 1개" 줄의 두 칸은 0번 방에서 싸운 경우(0분, 체력 30)와 돌아간 경우(4분, 체력 0)입니다. 답은 마지막 줄에서 가장 작은 값인 65입니다.

```csharp
using System;

class Program
{
    const int Impossible = 1000000;

    static int LeastDamage(int[] damage, int[] time, int limit)
    {
        int rooms = damage.Length;
        int[,] table = new int[rooms + 1, limit + 1];

        for (int i = 0; i <= rooms; i++)
        {
            for (int t = 0; t <= limit; t++)
            {
                table[i, t] = Impossible;
            }
        }
        table[0, 0] = 0;

        for (int i = 0; i < rooms; i++)
        {
            for (int t = 0; t <= limit; t++)
            {
                if (table[i, t] == Impossible)
                {
                    continue;
                }

                int fight = table[i, t] + damage[i];
                table[i + 1, t] = Math.Min(table[i + 1, t], fight);

                int late = t + time[i];
                if (late <= limit)
                {
                    table[i + 1, late] = Math.Min(table[i + 1, late], table[i, t]);
                }
            }
        }

        int best = Impossible;
        for (int t = 0; t <= limit; t++)
        {
            best = Math.Min(best, table[rooms, t]);
        }
        return best;
    }

    static void Main()
    {
        int[] damage = { 30, 10, 25, 40 };
        int[] time = { 4, 1, 2, 5 };

        Console.WriteLine($"제한 시간 0분: 체력 {LeastDamage(damage, time, 0)} 잃음");
        Console.WriteLine($"제한 시간 5분: 체력 {LeastDamage(damage, time, 5)} 잃음");
        Console.WriteLine($"제한 시간 7분: 체력 {LeastDamage(damage, time, 7)} 잃음");
        Console.WriteLine($"제한 시간 12분: 체력 {LeastDamage(damage, time, 12)} 잃음");
    }
}
```

**예상 출력**

```text
제한 시간 0분: 체력 105 잃음
제한 시간 5분: 체력 65 잃음
제한 시간 7분: 체력 40 잃음
제한 시간 12분: 체력 0 잃음
```

**코드 해석**
- 표의 크기는 `[rooms + 1, limit + 1]`입니다. 둘째 번호가 0분부터 `limit`분까지 가능하기 때문입니다. 시간이 칸 번호가 되려면 시간이 0 이상의 정수이고 범위가 너무 크지 않아야 합니다.
- `if (table[i, t] == Impossible) continue;`는 될 수 없는 칸에서는 아무것도 보내지 않게 합니다. `continue`는 C# 06-11에서 배웠습니다.
- `if (late <= limit)`은 제한 시간을 넘는 선택을 버립니다. 넘는 칸은 표에 아예 없으므로, 표 안에 남은 값은 모두 제한을 지킨 경우입니다.
- 답은 마지막 줄 전체에서 고릅니다. 시간을 꼭 다 쓸 필요는 없기 때문입니다.
- 제한 시간 0분은 전부 싸우는 105, 12분은 전부 돌아가는 0입니다. 양 끝의 뻔한 경우로 코드가 맞는지 확인할 수 있습니다.

18-2부터 18-7까지는 새 칸이 앞의 칸을 **읽어 와서** 채웠고, 여기서는 채워진 칸이 뒤의 칸으로 **보냈습니다.** 어느 쪽으로 써도 같은 표가 만들어집니다. "이 칸에 오기 직전은 어디인가"가 쉽게 떠오르면 읽어 오는 쪽을, "이 칸에서 다음에 어디로 갈 수 있는가"가 쉽게 떠오르면 보내는 쪽을 씁니다.

### 18-9 구간을 나누는 표

칸의 뜻이 "여기부터 여기까지"인 표도 있습니다.

슬라임들이 일렬로 서 있습니다. **이웃한 두 슬라임**을 합치면 크기가 두 크기의 합인 슬라임 하나가 되고, 합칠 때마다 합쳐진 크기만큼 마력이 듭니다. 모두 합쳐 하나로 만들 때 드는 마력의 합을 가장 적게 하고 싶습니다.

크기가 `4, 2, 6`일 때 합치는 순서에 따라 마력이 달라집니다.

```text
(4, 2)를 먼저:  6이 되며 마력 6   →  (6, 6)을 합쳐 12가 되며 마력 12  →  합 18
(2, 6)을 먼저:  8이 되며 마력 8   →  (4, 8)을 합쳐 12가 되며 마력 12  →  합 20
```

**칸의 뜻.** `cost[i, j]`는 "`i`번부터 `j`번까지의 슬라임을 하나로 합치는 데 드는 가장 적은 마력"입니다. 구하려는 답은 `cost[0, n - 1]`입니다.

**처음 칸.** `cost[i, i]`는 0입니다. 슬라임 하나는 합칠 것이 없습니다.

**채우는 식.** `i`번부터 `j`번까지를 하나로 만드는 **마지막 합치기**를 생각합니다. 마지막 순간에는 슬라임이 둘 남아 있고, 이웃끼리만 합쳐 왔으므로 왼쪽 것은 `i`번부터 `k`번까지를, 오른쪽 것은 `k + 1`번부터 `j`번까지를 합친 것입니다.

```text
i ........ k | k+1 ........ j
 왼쪽 덩어리     오른쪽 덩어리

드는 마력 = cost[i, k] + cost[k+1, j] + (i번부터 j번까지 크기의 합)
```

마지막 항은 마지막 합치기에 드는 마력입니다. 어디서 나누든 마지막에 만들어지는 슬라임의 크기는 구간 전체의 합입니다. 나누는 자리 `k`를 `i`부터 `j - 1`까지 모두 시험해 가장 작은 값을 적습니다.

**채우는 순서.** `cost[i, j]`를 채우려면 그보다 **짧은 구간**의 칸이 먼저 채워져 있어야 합니다. 그래서 줄 순서가 아니라 구간의 길이 순서로 채웁니다. 길이 2인 구간을 모두 채우고, 길이 3인 구간을 모두 채우고, 이렇게 길이를 늘려 갑니다.

```csharp
using System;

class Program
{
    static int Sum(int[] size, int from, int to)
    {
        int sum = 0;
        for (int i = from; i <= to; i++)
        {
            sum += size[i];
        }
        return sum;
    }

    static void Main()
    {
        int[] size = { 4, 2, 6, 3 };
        int n = size.Length;
        int[,] cost = new int[n, n];

        for (int len = 2; len <= n; len++)
        {
            for (int i = 0; i + len - 1 < n; i++)
            {
                int j = i + len - 1;
                cost[i, j] = int.MaxValue;

                for (int k = i; k < j; k++)
                {
                    int total = cost[i, k] + cost[k + 1, j] + Sum(size, i, j);
                    cost[i, j] = Math.Min(cost[i, j], total);
                }
                Console.WriteLine($"{i}번부터 {j}번까지: {cost[i, j]}");
            }
        }

        Console.WriteLine($"전부 합치는 가장 적은 마력: {cost[0, n - 1]}");
    }
}
```

**예상 출력**

```text
0번부터 1번까지: 6
1번부터 2번까지: 8
2번부터 3번까지: 9
0번부터 2번까지: 18
1번부터 3번까지: 19
0번부터 3번까지: 30
전부 합치는 가장 적은 마력: 30
```

**코드 해석**
- 바깥 `for`의 `len`이 구간의 길이, 가운데 `for`의 `i`가 구간의 시작, 안쪽 `for`의 `k`가 나누는 자리입니다. `j = i + len - 1`은 구간의 끝입니다.
- `cost[i, j] = int.MaxValue;`로 시작해 더 작은 값이 나올 때마다 바꿉니다. 가장 작은 값을 찾을 때 쓰는 방법입니다.
- 길이 1인 칸 `cost[i, i]`는 배열을 만들 때의 0 그대로이므로 따로 채우지 않았습니다.
- `0번부터 2번까지: 18`은 위에서 손으로 구한 `4, 2, 6`의 답과 같습니다.
- 마지막 줄의 30은 `(4, 2)`와 `(6, 3)`을 각각 합친 뒤(6 + 9) 둘을 합친(15) 경우입니다. 0번부터 2번까지를 먼저 다 합치는 순서는 18 + 15로 33이 되어 더 큽니다.

구간 표는 반복이 세 겹입니다. 구간의 수가 대략 n × n개이고 구간마다 나누는 자리를 최대 n번 시험하기 때문입니다. 슬라임이 수백 마리를 넘으면 느려지므로 입력이 작을 때 쓰는 방법입니다.

### 18-10 칸에 값의 묶음을 적는 표

칸에 꼭 수 하나만 적어야 하는 것은 아닙니다. 칸마다 **만들 수 있는 값의 묶음**을 적는 표도 있습니다.

위력이 3인 룬이 여러 개 있습니다. 룬 둘을 합성하면 두 위력을 **더한 값, 뺀 값, 곱한 값, 나눈 몫** 중 하나를 골라 그 위력의 룬 하나로 만들 수 있고, 합성한 룬끼리 다시 합성할 수도 있습니다. 위력 24인 룬을 만들려면 처음 룬이 적어도 몇 개 필요할까요?

**칸의 뜻.** `sets[count]`는 "처음 룬을 정확히 `count`개 써서 만들 수 있는 위력을 모두 모은 묶음"입니다. 같은 위력이 여러 방법으로 만들어져도 한 번만 담으면 되므로 Chapter 12의 set, 즉 `HashSet<int>`(C# 20-15)가 알맞습니다. 묶음 여러 개는 `List`(Chapter 07, C# 18-11)에 차례로 담습니다.

**처음 칸.** `sets[1]`에는 3 하나만 들어 있습니다.

**채우는 식.** 룬 `count`개로 만든 룬의 **마지막 합성**을 생각합니다. 마지막에 합친 두 룬 중 왼쪽이 처음 룬 `left`개로 만든 것이라면 오른쪽은 `count - left`개로 만든 것입니다. 그러므로 `sets[left]`의 값 하나와 `sets[count - left]`의 값 하나를 꺼내 네 가지 계산을 한 결과를 모두 `sets[count]`에 넣습니다. `left`는 1부터 `count - 1`까지 모두 시험합니다. 18-9에서 나누는 자리를 모두 시험한 것과 같은 생각입니다.

```text
sets[1] = { 3 }
sets[2] = sets[1]과 sets[1]로 계산  →  3+3, 3-3, 3×3, 3÷3  →  { 6, 0, 9, 1 }
sets[3] = sets[1]과 sets[2], sets[2]와 sets[1]로 계산
sets[4] = sets[1]과 sets[3], sets[2]와 sets[2], sets[3]과 sets[1]로 계산
```

개수가 적은 묶음부터 만들어 가다가 목표 위력이 처음 들어 있는 묶음을 만나면, 그 개수가 답입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int LeastRunes(int power, int target, int maxRunes)
    {
        List<HashSet<int>> sets = new List<HashSet<int>>();
        sets.Add(new HashSet<int>());

        for (int count = 1; count <= maxRunes; count++)
        {
            HashSet<int> made = new HashSet<int>();
            if (count == 1)
            {
                made.Add(power);
            }

            for (int left = 1; left < count; left++)
            {
                int right = count - left;
                foreach (int a in sets[left])
                {
                    foreach (int b in sets[right])
                    {
                        made.Add(a + b);
                        made.Add(a - b);
                        made.Add(a * b);
                        if (b != 0)
                        {
                            made.Add(a / b);
                        }
                    }
                }
            }

            Console.WriteLine($"룬 {count}개: {made.Count}가지 위력");
            if (made.Contains(target))
            {
                return count;
            }
            sets.Add(made);
        }
        return -1;
    }

    static void Main()
    {
        int answer = LeastRunes(3, 24, 6);
        Console.WriteLine($"위력 24를 만드는 가장 적은 룬: {answer}개");
    }
}
```

**예상 출력**

```text
룬 1개: 1가지 위력
룬 2개: 4가지 위력
룬 3개: 12가지 위력
룬 4개: 31가지 위력
위력 24를 만드는 가장 적은 룬: 4개
```

**코드 해석**
- `sets.Add(new HashSet<int>());`은 0번 자리를 빈 묶음으로 채워, `sets[1]`이 룬 1개의 묶음이 되도록 번호를 맞춘 것입니다.
- `if (b != 0)`은 0으로 나누는 것을 막습니다. `sets[2]`에 `3 - 3`인 0이 들어 있으므로 꼭 필요합니다. 0으로 나누면 C# Chapter 04에서 본 `DivideByZeroException`이 납니다.
- 빼기와 나누기는 순서를 바꾸면 값이 달라집니다. `left`가 1부터 `count - 1`까지 모두 돌기 때문에 `a - b`와 `b - a`가 둘 다 만들어집니다.
- `made.Contains(target)`은 묶음에 목표가 있는지 묻습니다. 개수가 적은 쪽부터 확인하므로 처음 찾은 개수가 가장 적은 개수입니다.
- 룬 4개로 만들 수 있는 위력은 31가지뿐입니다. 식을 만드는 방법은 훨씬 많지만 같은 값은 묶음에 한 번만 들어가므로 묶음이 작게 유지됩니다.
- `maxRunes`개까지 만들어도 목표가 없으면 `-1`을 돌려줍니다.

### 18-11 프로그래머스에서 풀어 보기

아래 문제는 이 장의 표로 풀 수 있습니다. 문제마다 칸의 뜻, 처음 칸, 채우는 식을 먼저 종이에 적은 뒤 코드를 쓰세요.

| 문제 | 주소 | 쓰는 생각 |
|---|---|---|
| 멀리 뛰기 | https://school.programmers.co.kr/learn/courses/30/lessons/12914 | 18-2의 "마지막 한 걸음"으로 식을 세우고, 18-3처럼 더할 때마다 나머지를 냅니다. |
| 피보나치 수 | https://school.programmers.co.kr/learn/courses/30/lessons/12945 | 18-1의 표에 18-3의 나머지를 붙입니다. |
| 스티커 모으기(2) | https://school.programmers.co.kr/learn/courses/30/lessons/12971 | 18-4의 고르거나 건너뛰는 표를 18-5처럼 원형에서 일렬 두 번으로 풉니다. 하나뿐일 때를 따로 답합니다. |
| 완전범죄 | https://school.programmers.co.kr/learn/courses/30/lessons/389480 | 18-8처럼 한쪽 값을 칸 번호로 쓰고 다른 쪽 값의 최솟값을 칸에 적습니다. |
| N으로 표현 | https://school.programmers.co.kr/learn/courses/30/lessons/42895 | 18-10의 묶음 표입니다. 같은 숫자를 나란히 이어 붙인 수도 각 묶음에 넣어야 합니다. |

## 연습문제

### 1. 부서진 발판

캐릭터가 0번 발판에서 출발해 한 번에 1칸이나 2칸씩 점프합니다. 부서진 발판은 밟을 수 없습니다. `n`번 발판에 닿는 방법의 수를 1000007로 나눈 나머지를 돌려주는 `CountWays(int n, int[] brokenList)`를 만드세요. `brokenList`에는 부서진 발판의 번호가 들어 있습니다. 아래 세 경우를 출력합니다.

```text
10번, 부서진 발판 없음: 89가지
10번, 3번과 8번이 부서짐: 6가지
200번, 3번과 8번이 부서짐: 603269가지
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    const int Mod = 1000007;

    static int CountWays(int n, int[] brokenList)
    {
        bool[] broken = new bool[n + 1];
        foreach (int b in brokenList)
        {
            broken[b] = true;
        }

        int[] ways = new int[n + 1];
        ways[0] = 1;

        for (int i = 1; i <= n; i++)
        {
            if (broken[i])
            {
                ways[i] = 0;
                continue;
            }

            ways[i] = ways[i - 1];
            if (i >= 2)
            {
                ways[i] = (ways[i] + ways[i - 2]) % Mod;
            }
        }
        return ways[n];
    }

    static void Main()
    {
        int[] none = { };
        int[] broken = { 3, 8 };

        Console.WriteLine($"10번, 부서진 발판 없음: {CountWays(10, none)}가지");
        Console.WriteLine($"10번, 3번과 8번이 부서짐: {CountWays(10, broken)}가지");
        Console.WriteLine($"200번, 3번과 8번이 부서짐: {CountWays(200, broken)}가지");
    }
}
```

부서진 발판은 닿는 방법이 0가지입니다. 0으로 두면 그 발판을 거치는 방법이 뒤 칸에 더해지지 않습니다. 18-7의 벽 칸과 같은 처리입니다. 부서진 발판 번호는 `bool` 배열에 옮겨 두면 `broken[i]`로 바로 물을 수 있습니다.

</details>

### 2. 사흘 연속은 사냥할 수 없다

날마다 사냥하면 얻는 골드가 `reward` 배열에 들어 있습니다. 피로 때문에 **사흘 연속**으로는 사냥할 수 없습니다. 이틀 연속은 괜찮습니다. 얻을 수 있는 골드의 최대를 돌려주는 `BestReward(int[] reward)`를 만드세요. `{ 50, 80, 60, 70, 20, 90 }`과 `{ 10, 30, 20 }`의 답을 출력합니다.

```text
6일: 290골드
3일: 50골드
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int BestReward(int[] reward)
    {
        int days = reward.Length;
        int[] best = new int[days + 1];

        for (int i = 1; i <= days; i++)
        {
            int today = reward[i - 1];

            int rest = best[i - 1];

            int oneDay = today;
            if (i >= 2)
            {
                oneDay += best[i - 2];
            }

            int twoDays = today;
            if (i >= 2)
            {
                twoDays += reward[i - 2];
            }
            if (i >= 3)
            {
                twoDays += best[i - 3];
            }

            best[i] = Math.Max(rest, Math.Max(oneDay, twoDays));
        }
        return best[days];
    }

    static void Main()
    {
        int[] reward = { 50, 80, 60, 70, 20, 90 };
        int[] three = { 10, 30, 20 };

        Console.WriteLine($"6일: {BestReward(reward)}골드");
        Console.WriteLine($"3일: {BestReward(three)}골드");
    }
}
```

`best[i]`는 "앞의 `i`일 동안 얻을 수 있는 최대"이고, `best[0]`은 0입니다. 마지막 날을 기준으로 세 경우로 나눕니다. 마지막 날을 쉬면 `best[i - 1]`입니다. 마지막 날만 사냥하고 그 전날을 쉬면 `best[i - 2]`에 마지막 날 골드를 더합니다. 마지막 이틀을 사냥하고 그 전날을 쉬면 `best[i - 3]`에 이틀 치 골드를 더합니다. 18-4에서 경우가 하나 늘어난 모양입니다. 표를 한 칸 크게 만들어 `best[0]`을 "아무 날도 없음"으로 두면 가장자리 처리가 줄어듭니다.

</details>

### 3. 격자에서 골드 가장 많이 줍기

격자 맵의 왼쪽 위 칸에서 오른쪽 아래 칸까지 **오른쪽이나 아래로만** 움직이며 지나는 칸의 골드를 모두 줍습니다. 칸의 값이 `-1`이면 벽이라 지나갈 수 없습니다. 아래 맵에서 칸마다 "그 칸까지 모을 수 있는 최대 골드"를 표로 출력하고, 마지막 줄에 답을 출력하세요. 갈 수 없는 칸은 `-1`로 출력합니다.

```csharp
int[,] gold =
{
    { 1, 3, 0, 2 },
    { 2, -1, 4, 1 },
    { 5, 1, -1, 3 },
    { 0, 6, 2, 1 },
};
```

```text
  1  4  4  6
  3 -1  8  9
  8  9 -1 12
  8 15 17 18
도착 칸까지 가장 많이 모으면 18골드
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int[,] gold =
        {
            { 1, 3, 0, 2 },
            { 2, -1, 4, 1 },
            { 5, 1, -1, 3 },
            { 0, 6, 2, 1 },
        };
        int height = gold.GetLength(0);
        int width = gold.GetLength(1);
        int[,] best = new int[height + 1, width + 1];

        for (int y = 0; y <= height; y++)
        {
            for (int x = 0; x <= width; x++)
            {
                best[y, x] = -1;
            }
        }

        for (int y = 1; y <= height; y++)
        {
            for (int x = 1; x <= width; x++)
            {
                if (gold[y - 1, x - 1] == -1)
                {
                    continue;
                }
                if (y == 1 && x == 1)
                {
                    best[y, x] = gold[0, 0];
                    continue;
                }

                int before = Math.Max(best[y - 1, x], best[y, x - 1]);
                if (before != -1)
                {
                    best[y, x] = before + gold[y - 1, x - 1];
                }
            }
        }

        for (int y = 1; y <= height; y++)
        {
            for (int x = 1; x <= width; x++)
            {
                Console.Write($"{best[y, x],3}");
            }
            Console.WriteLine();
        }
        Console.WriteLine($"도착 칸까지 가장 많이 모으면 {best[height, width]}골드");
    }
}
```

18-7처럼 표를 한 줄씩 크게 만들었습니다. 다만 가장 큰 값을 고르는 표라서 바깥을 0이 아닌 `-1`로 채워 "올 수 없는 칸"으로 표시합니다. 위 칸과 왼쪽 칸이 모두 `-1`이면 그 칸도 올 수 없는 칸으로 남깁니다.

</details>

### 4. 가방에 담기

아이템마다 무게와 가치가 있고, 가방에는 정해진 무게까지만 담을 수 있습니다. 아이템은 종류마다 하나씩뿐입니다. 담은 아이템의 가치 합을 가장 크게 하는 `BestValue(int[] weight, int[] value, int capacity)`를 만드세요. 무게 `{ 6, 4, 3, 5 }`, 가치 `{ 130, 80, 60, 100 }`일 때 가방이 7칸, 9칸, 2칸인 경우를 출력합니다.

```text
가방 7칸: 가치 140
가방 9칸: 가치 190
가방 2칸: 가치 0
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int BestValue(int[] weight, int[] value, int capacity)
    {
        int items = weight.Length;
        int[,] table = new int[items + 1, capacity + 1];

        for (int i = 0; i <= items; i++)
        {
            for (int w = 0; w <= capacity; w++)
            {
                table[i, w] = -1;
            }
        }
        table[0, 0] = 0;

        for (int i = 0; i < items; i++)
        {
            for (int w = 0; w <= capacity; w++)
            {
                if (table[i, w] == -1)
                {
                    continue;
                }

                table[i + 1, w] = Math.Max(table[i + 1, w], table[i, w]);

                int heavier = w + weight[i];
                if (heavier <= capacity)
                {
                    table[i + 1, heavier] = Math.Max(table[i + 1, heavier], table[i, w] + value[i]);
                }
            }
        }

        int best = 0;
        for (int w = 0; w <= capacity; w++)
        {
            best = Math.Max(best, table[items, w]);
        }
        return best;
    }

    static void Main()
    {
        int[] weight = { 6, 4, 3, 5 };
        int[] value = { 130, 80, 60, 100 };

        Console.WriteLine($"가방 7칸: 가치 {BestValue(weight, value, 7)}");
        Console.WriteLine($"가방 9칸: 가치 {BestValue(weight, value, 9)}");
        Console.WriteLine($"가방 2칸: 가치 {BestValue(weight, value, 2)}");
    }
}
```

`table[i, w]`는 "앞의 아이템 `i`개를 살폈고 담은 무게가 정확히 `w`일 때 가치의 최댓값"입니다. 될 수 없는 칸은 `-1`로 둡니다. 18-8처럼 채워진 칸에서 "담지 않는다"와 "담는다" 두 칸으로 값을 보냅니다. 가방이 7칸일 때 가치가 가장 높은 130짜리(무게 6)를 담는 것보다 80과 60을 담는 쪽이 낫다는 것을 표가 찾아냅니다.

</details>

### 5. 괄호를 쳐서 가장 크게

수와 그 사이의 `+`, `-` 연산자가 차례로 주어집니다. 괄호를 마음대로 쳐서 계산 순서를 정할 수 있을 때 만들 수 있는 가장 큰 결과를 돌려주는 `BestResult(int[] nums, char[] ops)`를 만드세요. `ops[k]`는 `nums[k]`와 `nums[k + 1]` 사이의 연산자입니다. `9 - 4 + 2 - 6 + 3`과 `5 - 8 - 1`의 답을 출력합니다.

구간의 가장 큰 값만 적어서는 풀 수 없습니다. `왼쪽 - 오른쪽`을 가장 크게 하려면 오른쪽은 **가장 작아야** 하기 때문입니다. 구간마다 가장 큰 값과 가장 작은 값을 둘 다 적으세요.

```text
가장 큰 결과: 12
가장 큰 결과: -2
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int BestResult(int[] nums, char[] ops)
    {
        int n = nums.Length;
        int[,] max = new int[n, n];
        int[,] min = new int[n, n];

        for (int i = 0; i < n; i++)
        {
            max[i, i] = nums[i];
            min[i, i] = nums[i];
        }

        for (int len = 2; len <= n; len++)
        {
            for (int i = 0; i + len - 1 < n; i++)
            {
                int j = i + len - 1;
                max[i, j] = int.MinValue;
                min[i, j] = int.MaxValue;

                for (int k = i; k < j; k++)
                {
                    int high;
                    int low;
                    if (ops[k] == '+')
                    {
                        high = max[i, k] + max[k + 1, j];
                        low = min[i, k] + min[k + 1, j];
                    }
                    else
                    {
                        high = max[i, k] - min[k + 1, j];
                        low = min[i, k] - max[k + 1, j];
                    }
                    max[i, j] = Math.Max(max[i, j], high);
                    min[i, j] = Math.Min(min[i, j], low);
                }
            }
        }
        return max[0, n - 1];
    }

    static void Main()
    {
        int[] nums = { 9, 4, 2, 6, 3 };
        char[] ops = { '-', '+', '-', '+' };

        Console.WriteLine($"가장 큰 결과: {BestResult(nums, ops)}");

        int[] nums2 = { 5, 8, 1 };
        char[] ops2 = { '-', '-' };

        Console.WriteLine($"가장 큰 결과: {BestResult(nums2, ops2)}");
    }
}
```

18-9처럼 구간의 길이 순서로 채우고, 마지막으로 계산하는 연산자의 자리 `k`를 모두 시험합니다. 더하기는 큰 것끼리 더해야 가장 크고 작은 것끼리 더해야 가장 작습니다. 빼기는 큰 것에서 작은 것을 빼야 가장 크고, 작은 것에서 큰 것을 빼야 가장 작습니다. 첫 식의 12는 `9 - (4 + 2 - (6 + 3))`입니다.

</details>

---

[<< 이전 문서](./17-greedy.md) / [다음 문서 >>](./19-graph-dfs.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 05 재귀

## 학습 목표
- 메서드가 자기 자신을 부르는 재귀 메서드를 종료 조건과 함께 만들 수 있다.
- 재귀 호출이 쌓였다가 돌아오는 순서를 표로 추적할 수 있다.
- 팩토리얼과 피보나치를 재귀로 구현하고, 피보나치의 중복 계산을 호출 횟수로 확인할 수 있다.
- 배열에 결과를 기억해 중복 계산을 없애고, StackOverflow가 나는 상황을 설명할 수 있다.
- 갈래가 둘 이상인 재귀로 가능한 모든 경우를 만들고, 조건에 맞는 경우를 셀 수 있다.
- 경우를 순서대로 세다가 찾는 것이 나오면 남은 갈래를 보지 않고 멈출 수 있다.

## 본문

### 05-1 자기 자신을 부르는 메서드

Chapter 04의 유클리드 호제법은 "`a`와 `b`의 최대공약수는 `b`와 `a % b`의 최대공약수와 같다"는 규칙이었습니다. 최대공약수를 설명하는데 그 안에 다시 최대공약수가 나옵니다. 다만 다시 나오는 쪽은 숫자가 더 작습니다. 이렇게 **같은 문제의 더 작은 판**으로 답을 설명하는 방식은 수학과 게임 곳곳에 있습니다.

C# Chapter 08에서 메서드 안에서 다른 메서드를 불렀습니다. 메서드는 **자기 자신**도 부를 수 있습니다. 메서드가 자기 자신을 다시 부르는 것을 **재귀**라고 하고, 그런 메서드를 재귀 메서드라고 합니다.

로켓 발사 카운트다운을 재귀로 만들어 봅시다. "n을 외친 다음, n-1부터 카운트다운한다"가 규칙이고, 0이 되면 발사합니다. 아래를 실행해 3, 2, 1 다음에 발사가 찍히는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void CountDown(int n)
    {
        if (n == 0)
        {
            Console.WriteLine("발사!");
            return;
        }

        Console.WriteLine(n);
        CountDown(n - 1);
    }

    static void Main()
    {
        CountDown(3);
    }
}
```

**예상 출력**

```text
3
2
1
발사!
```

**코드 해석**
- `CountDown(n - 1)`이 재귀 호출입니다. `CountDown` 안에서 `CountDown`을 부르는데, 이번에는 1 작은 수를 넘깁니다.
- `CountDown(3)` 안에서 `CountDown(2)`, 그 안에서 `CountDown(1)`, 그 안에서 `CountDown(0)`이 차례로 불립니다.
- `n == 0`일 때는 더 부르지 않고 `return`으로 끝냅니다. 이 자리가 있어서 호출이 끝없이 이어지지 않습니다.

### 05-2 종료 조건

재귀 메서드에는 꼭 **멈추는 자리**가 있어야 합니다. 더 부르지 않고 바로 답을 돌려주는 조건을 **종료 조건**이라고 합니다. 05-1에서는 `n == 0`이 종료 조건이었습니다. 종료 조건이 없으면 메서드가 끝없이 자기 자신을 부르다가 프로그램이 멈춥니다. 어떻게 멈추는지는 05-8에서 직접 봅니다.

종료 조건이 있어도 하나를 더 지켜야 합니다. 재귀 호출에 넘기는 값이 **매번 종료 조건에 가까워져야** 합니다. `CountDown(n - 1)`은 호출할 때마다 `n`이 1씩 줄어 언젠가 0에 닿습니다. 실수로 `CountDown(n + 1)`이라고 쓰면 종료 조건이 있어도 영원히 닿지 못합니다.

Chapter 04의 `Gcd`를 재귀로 바꿔 봅시다. 종료 조건은 `b == 0`이고, 호출할 때마다 `b` 자리에 더 작은 나머지 `a % b`가 들어가므로 언젠가 0에 닿습니다. 아래를 실행해 Chapter 04와 같은 단계가 찍히는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int Gcd(int a, int b)
    {
        if (b == 0)
        {
            return a;
        }

        Console.WriteLine($"Gcd({a}, {b}) -> Gcd({b}, {a % b})");
        return Gcd(b, a % b);
    }

    static void Main()
    {
        Console.WriteLine($"답: {Gcd(1920, 1080)}");
    }
}
```

**예상 출력**

```text
Gcd(1920, 1080) -> Gcd(1080, 840)
Gcd(1080, 840) -> Gcd(840, 240)
Gcd(840, 240) -> Gcd(240, 120)
Gcd(240, 120) -> Gcd(120, 0)
답: 120
```

**코드 해석**
- `if (b == 0) return a;`가 종료 조건입니다. 여기서는 더 부르지 않고 답을 바로 돌려줍니다.
- `return Gcd(b, a % b);`는 더 작은 문제의 답을 그대로 자기 답으로 돌려줍니다.
- Chapter 04의 `while` 버전과 결과가 같습니다. 반복문의 "조건 검사 → 값 갱신"이 재귀에서는 "종료 조건 → 작은 값으로 다시 호출"이 됩니다.

### 05-3 호출이 쌓이는 모습 추적하기

재귀를 처음 볼 때 가장 헷갈리는 것은 "돌아오는 순서"입니다. 1부터 `n`까지 더하는 `Sum(n)`을 생각해 봅시다. 규칙은 `Sum(n) = n + Sum(n - 1)`이고 종료 조건은 `Sum(0) = 0`입니다. `Sum(3)`은 `Sum(2)`의 답이 나와야 덧셈을 끝낼 수 있으므로, 그동안 **기다리며 쌓여 있습니다**.

프로그램은 아직 끝나지 않은 메서드 호출을 접시처럼 위로 쌓아 둡니다. 이 쌓인 더미를 **호출 스택**이라고 합니다. 맨 위 접시를 먼저 꺼내듯 마지막에 올라간 호출이 가장 먼저 끝나고 내려옵니다. 이렇게 쌓는 구조는 C# Chapter 20의 `Stack`에서 다시 만납니다.

| 순서 | 일어난 일 | 쌓여 있는 호출 |
|---|---|---|
| 1 | `Sum(3)` 시작, `Sum(2)`를 부르고 기다림 | `Sum(3)` |
| 2 | `Sum(2)` 시작, `Sum(1)`을 부르고 기다림 | `Sum(3)` `Sum(2)` |
| 3 | `Sum(1)` 시작, `Sum(0)`을 부르고 기다림 | `Sum(3)` `Sum(2)` `Sum(1)` |
| 4 | `Sum(0)`은 종료 조건, 0을 돌려줌 | `Sum(3)` `Sum(2)` `Sum(1)` |
| 5 | `Sum(1)`이 1 + 0 = 1을 돌려줌 | `Sum(3)` `Sum(2)` |
| 6 | `Sum(2)`가 2 + 1 = 3을 돌려줌 | `Sum(3)` |
| 7 | `Sum(3)`이 3 + 3 = 6을 돌려줌 | 없음 |

표를 코드로 직접 찍어 봅시다. 들여쓰기 문자열 `indent`를 호출마다 두 칸씩 늘려서 넘기면 깊이가 눈에 보입니다. 아래를 실행해 표와 같은 순서인지 확인해 보세요.

```csharp
using System;

class Program
{
    static int Sum(int n, string indent)
    {
        Console.WriteLine($"{indent}Sum({n}) 시작");

        if (n == 0)
        {
            Console.WriteLine($"{indent}Sum(0) = 0 돌려줌");
            return 0;
        }

        int rest = Sum(n - 1, indent + "  ");
        int result = n + rest;
        Console.WriteLine($"{indent}Sum({n}) = {n} + {rest} = {result} 돌려줌");
        return result;
    }

    static void Main()
    {
        Console.WriteLine($"답: {Sum(3, "")}");
    }
}
```

**예상 출력**

```text
Sum(3) 시작
  Sum(2) 시작
    Sum(1) 시작
      Sum(0) 시작
      Sum(0) = 0 돌려줌
    Sum(1) = 1 + 0 = 1 돌려줌
  Sum(2) = 2 + 1 = 3 돌려줌
Sum(3) = 3 + 3 = 6 돌려줌
답: 6
```

**코드 해석**
- `indent + "  "`는 지금 들여쓰기에 공백 두 칸을 더한 문자열입니다. 한 단계 깊이 들어갈수록 오른쪽으로 밀립니다.
- "시작" 줄은 위에서 아래로 깊어지고, "돌려줌" 줄은 가장 깊은 `Sum(0)`부터 거꾸로 올라옵니다. 마지막에 들어간 호출이 먼저 끝나는 것이 보입니다.
- `int rest = Sum(n - 1, ...)` 줄에서 메서드는 멈춰 기다립니다. 아래 줄 `n + rest`는 안쪽 호출이 모두 끝난 뒤에 실행됩니다.

### 05-4 팩토리얼

카드 5장을 한 줄로 늘어놓는 방법은 몇 가지일까요? 첫 자리에 올 수 있는 카드가 5장, 둘째 자리에 남은 4장, 셋째 자리에 3장 식이므로 `5 × 4 × 3 × 2 × 1 = 120`가지입니다. 1부터 `n`까지 모두 곱한 값을 `n`의 **팩토리얼**이라고 하고 `n!`로 씁니다.

팩토리얼도 더 작은 판으로 설명됩니다. `5! = 5 × 4!`, `4! = 4 × 3!`입니다. 종료 조건은 `1! = 1`이고, 수학에서는 `0! = 1`로도 정해 둡니다. 그래서 `n <= 1`이면 1을 돌려줍니다. 값이 아주 빨리 커지므로 `int` 대신 `long`을 씁니다. 아래를 실행해 몇 가지 팩토리얼을 확인해 보세요.

```csharp
using System;

class Program
{
    static long Factorial(int n)
    {
        if (n <= 1)
        {
            return 1;
        }
        return n * Factorial(n - 1);
    }

    static void Main()
    {
        int[] values = { 0, 1, 5, 10, 20 };

        foreach (int n in values)
        {
            Console.WriteLine($"{n}! = {Factorial(n)}");
        }
    }
}
```

**예상 출력**

```text
0! = 1
1! = 1
5! = 120
10! = 3628800
20! = 2432902008176640000
```

**코드 해석**
- `n * Factorial(n - 1)`은 "`n` 곱하기 하나 작은 팩토리얼"이라는 정의를 그대로 옮긴 줄입니다.
- `Factorial(5)`는 05-3의 `Sum`처럼 `Factorial(1)`까지 쌓였다가 1, 2, 6, 24, 120 순서로 곱하며 돌아옵니다.
- `long`도 `20!`까지만 담을 수 있습니다. `Factorial(21)`을 부르면 범위를 넘어 `-4249290049419214848`이라는 엉뚱한 음수가 나옵니다. 오류 없이 틀린 값이 나오므로 더 주의해야 합니다.

### 05-5 피보나치 수열

`1, 1, 2, 3, 5, 8, 13, …`처럼 앞의 두 수를 더해 다음 수를 만드는 수열을 **피보나치 수열**이라고 합니다. `n`번째 수를 `Fib(n)`이라고 하면 `Fib(n) = Fib(n - 1) + Fib(n - 2)`이고, 처음 두 개 `Fib(1)`과 `Fib(2)`는 1로 정합니다. 계단을 한 번에 1칸이나 2칸씩 오를 때 오르는 방법의 수, 레벨마다 필요한 경험치 표처럼 게임에도 자주 나옵니다.

이번 재귀는 자기 자신을 **두 번** 부릅니다. 종료 조건도 `n`이 1일 때와 2일 때 두 경우입니다. 아래를 실행해 처음 10개가 맞는지 확인해 보세요.

```csharp
using System;

class Program
{
    static long Fib(int n)
    {
        if (n <= 2)
        {
            return 1;
        }
        return Fib(n - 1) + Fib(n - 2);
    }

    static void Main()
    {
        for (int n = 1; n <= 10; n++)
        {
            Console.Write(Fib(n) + " ");
        }
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
1 1 2 3 5 8 13 21 34 55 
```

**코드 해석**
- `if (n <= 2) return 1;`이 `Fib(1)`과 `Fib(2)` 두 종료 조건을 한 번에 처리합니다.
- `Fib(n - 1) + Fib(n - 2)`는 왼쪽 호출이 모두 끝난 뒤 오른쪽 호출을 시작합니다.
- 코드는 정의를 그대로 옮겨 짧고 읽기 쉽습니다. 그런데 이 코드에는 큰 낭비가 숨어 있습니다.

### 05-6 중복 계산과 호출 횟수

`Fib(5)`가 무엇을 부르는지 그려 봅시다. 들여쓰기가 같은 줄은 같은 깊이입니다.

```text
Fib(5)
├─ Fib(4)
│  ├─ Fib(3)
│  │  ├─ Fib(2)
│  │  └─ Fib(1)
│  └─ Fib(2)
└─ Fib(3)
   ├─ Fib(2)
   └─ Fib(1)
```

`Fib(3)`을 두 번, `Fib(2)`를 세 번 계산합니다. 이미 구한 답을 잊고 처음부터 다시 구하는 것을 **중복 계산**이라고 합니다. `n`이 커지면 이 낭비가 눈덩이처럼 불어납니다. 호출 횟수를 C# Chapter 11의 `static` 필드로 세어 확인해 봅시다.

```csharp
using System;

class Program
{
    static int calls = 0;

    static long Fib(int n)
    {
        calls++;
        if (n <= 2)
        {
            return 1;
        }
        return Fib(n - 1) + Fib(n - 2);
    }

    static void Main()
    {
        int[] values = { 5, 10, 20, 30 };

        foreach (int n in values)
        {
            calls = 0;
            long answer = Fib(n);
            Console.WriteLine($"Fib({n}) = {answer}, 호출 {calls}번");
        }
    }
}
```

**예상 출력**

```text
Fib(5) = 5, 호출 9번
Fib(10) = 55, 호출 109번
Fib(20) = 6765, 호출 13529번
Fib(30) = 832040, 호출 1664079번
```

**코드 해석**
- `calls++`를 메서드 맨 앞에 두었으므로 `Fib`가 불릴 때마다 1씩 늘어납니다.
- 매 측정 전에 `calls = 0;`으로 되돌려 각 `n`의 호출 횟수만 셉니다.
- `Fib(10)`부터는 `n`이 10 늘 때마다 호출이 100배 넘게 늘었습니다. `Fib(50)`은 호출이 250억 번을 넘어 한참을 기다려야 합니다. Chapter 02의 O(n²)보다도 훨씬 빠르게 늘어나는 모양입니다.

### 05-7 배열에 기억해 두기

해결 아이디어는 간단합니다. 한 번 구한 답은 **적어 두었다가** 다시 물으면 적어 둔 값을 바로 돌려줍니다. `memo`라는 배열을 만들고 `memo[n]`에 `Fib(n)`의 답을 넣습니다. 피보나치 값은 0이 될 일이 없으므로 `memo[n]`이 `0`이면 "아직 안 구함"으로 봅니다. 이렇게 계산 결과를 저장해 다시 쓰는 방법을 **메모이제이션**이라고 합니다.

아래를 실행해 같은 답이 나오면서 호출 횟수가 크게 줄어드는지 확인해 보세요.

```csharp
using System;

class Program
{
    static long[] memo;
    static int calls = 0;

    static long Fib(int n)
    {
        calls++;
        if (n <= 2)
        {
            return 1;
        }
        if (memo[n] != 0)
        {
            return memo[n];
        }

        memo[n] = Fib(n - 1) + Fib(n - 2);
        return memo[n];
    }

    static void Main()
    {
        int[] values = { 30, 90 };

        foreach (int n in values)
        {
            memo = new long[n + 1];
            calls = 0;
            long answer = Fib(n);
            Console.WriteLine($"Fib({n}) = {answer}, 호출 {calls}번");
        }
    }
}
```

**예상 출력**

```text
Fib(30) = 832040, 호출 57번
Fib(90) = 2880067194370816120, 호출 177번
```

**코드 해석**
- `memo = new long[n + 1];`은 0번부터 `n`번까지 칸을 만듭니다. C# 배열의 새 칸은 모두 `0`입니다.
- `if (memo[n] != 0) return memo[n];`이 "적어 둔 답이 있으면 바로 돌려준다"입니다. 이 줄 덕분에 같은 `n`은 한 번만 계산합니다.
- `Fib(30)`의 호출이 166만 번에서 57번으로 줄었습니다. 이전 코드로는 호출이 500경 번을 넘어 100년 넘게 걸릴 `Fib(90)`도 177번 만에 끝납니다.

### 05-8 StackOverflow

05-3에서 호출 스택에 호출이 쌓인다고 했습니다. 이 더미를 놓을 공간은 크기가 정해져 있습니다. 호출이 너무 많이 쌓여 공간을 넘치면 프로그램이 그 자리에서 강제로 끝납니다. 이것을 **스택 오버플로**라고 하고, C#에서는 `StackOverflow`라는 이름으로 알립니다.

넘치는 경우는 두 가지입니다. 하나는 05-2에서 말한 대로 종료 조건이 없거나 종료 조건에 다가가지 않는 경우이고, 다른 하나는 종료 조건은 맞지만 **너무 깊이** 들어가는 경우입니다. 05-3의 `Sum`을 들여쓰기 없이 다시 쓰고 큰 수를 넣어 봅시다. 아래를 실행하면 첫 줄은 나오고 둘째 호출에서 프로그램이 멈춥니다.

```csharp
using System;

class Program
{
    static long Sum(int n)
    {
        if (n == 0)
        {
            return 0;
        }
        return n + Sum(n - 1);
    }

    static void Main()
    {
        Console.WriteLine(Sum(10000));
        Console.WriteLine(Sum(1000000));
    }
}
```

**예상 출력**

```text
50005000
Stack overflow.
Repeated 19285 times:
--------------------------------
   at Program.Sum(Int32)
--------------------------------
   at Program.Main()
```

**코드 해석**
- `Sum(10000)`은 호출이 1만 개 쌓여도 공간이 남아 정상으로 끝납니다.
- `Sum(1000000)`은 100만 개를 쌓으려다 넘쳐서 `Stack overflow.`를 찍고 프로그램이 끝납니다. `Repeated` 뒤의 숫자는 PC와 실행 방식마다 다릅니다.
- C# Chapter 16에서 배울 `try-catch`로 감싸도 스택 오버플로는 잡히지 않습니다. 넘치기 전에 막아야 합니다.

해결 방법은 깊이가 커질 수 있는 문제를 반복문으로 바꾸는 것입니다. `Sum`은 `for` 한 번으로 바로 바뀝니다. 재귀와 반복은 같은 일을 할 수 있으니 상황에 맞게 고릅니다.

| 방식 | 장점 | 주의할 점 | 이럴 때 |
|---|---|---|---|
| 재귀 | 정의를 그대로 옮겨 짧고 읽기 쉽다 | 깊으면 스택 오버플로, 중복 계산 | 깊이가 수천 이하이고 구조가 갈라질 때 |
| 반복문 | 깊이 제한이 없다 | 갈라지는 문제는 코드가 길어진다 | 한 줄로 쭉 진행하는 계산 |

> **Unity에서는** Hierarchy 창의 오브젝트가 부모 아래 자식, 그 아래 또 자식으로 이어집니다. "이름이 `Hand`인 자식을 깊이와 상관없이 찾기"는 `transform.childCount`와 `transform.GetChild(i)`로 자식마다 같은 메서드를 다시 부르는 재귀로 만듭니다. 재귀 안에서 `Debug.Log`를 찍으며 따라가면 이 장의 들여쓰기 출력과 같은 모양을 볼 수 있습니다.

### 05-9 갈래마다 다른 선택을 하는 재귀

05-5의 `Fib`는 자기 자신을 두 번 불렀습니다. 두 번 부르는 재귀에는 쓸모가 하나 더 있습니다. 두 호출에 **서로 다른 선택**을 하나씩 맡기면, 재귀가 끝까지 내려가는 길 하나하나가 선택을 이어 붙인 **경우** 하나가 됩니다. 그래서 가능한 경우를 빠짐없이 만들 수 있습니다.

강화 주문서가 힘, 민첩, 행운 세 장 있습니다. 주문서마다 "쓴다"와 "안 쓴다" 둘 중 하나를 고릅니다. 쓸 수 있는 조합을 전부 나열하려면 어떻게 해야 할까요? 주문서가 세 장으로 정해져 있다면 `for`를 세 겹으로 쓸 수 있지만, 열 장이 되면 열 겹을 써야 합니다. 재귀는 "몇 번째 주문서를 정할 차례인지"를 매개변수로 들고 다니므로 장수가 바뀌어도 코드가 그대로입니다.

규칙은 이렇습니다. `index`번째 주문서를 **쓰기로 하고** 다음 주문서로 넘어가는 호출 하나, **안 쓰기로 하고** 다음 주문서로 넘어가는 호출 하나를 차례로 부릅니다. `index`가 주문서 수와 같아지면 모든 주문서를 정한 것이므로 그때까지 고른 것을 출력합니다. 아래를 실행해 조합이 몇 개 나오는지 세어 보세요.

```csharp
using System;

class Program
{
    static string[] scrolls = { "힘", "민첩", "행운" };

    static void Choose(int index, string picked)
    {
        if (index == scrolls.Length)
        {
            Console.WriteLine($"쓴 주문서:{picked}");
            return;
        }

        Choose(index + 1, picked + " " + scrolls[index]);
        Choose(index + 1, picked);
    }

    static void Main()
    {
        Choose(0, "");
    }
}
```

**예상 출력**

```text
쓴 주문서: 힘 민첩 행운
쓴 주문서: 힘 민첩
쓴 주문서: 힘 행운
쓴 주문서: 힘
쓴 주문서: 민첩 행운
쓴 주문서: 민첩
쓴 주문서: 행운
쓴 주문서:
```

**코드 해석**
- `index`는 지금 정할 주문서의 번호이고, `picked`는 여기까지 오면서 쓰기로 한 주문서 이름을 이어 붙인 문자열입니다.
- 첫 번째 재귀 호출은 `picked` 뒤에 이름을 붙여서 넘기고, 두 번째 재귀 호출은 `picked`를 그대로 넘깁니다. 두 호출의 차이는 이것 하나입니다.
- 종료 조건 `index == scrolls.Length`에 닿을 때마다 한 줄이 찍힙니다. 한 줄이 경우 하나입니다. 마지막 줄은 아무것도 안 쓴 경우입니다.

호출이 갈라지는 모습을 그리면 아래와 같습니다. 왼쪽 가지가 "쓴다", 오른쪽 가지가 "안 쓴다"이고, 맨 아래 여덟 칸이 출력된 여덟 줄입니다.

```text
                       Choose(0)
              ┌───────────┴───────────┐
           힘 쓴다                 힘 안 쓴다
        ┌─────┴─────┐           ┌─────┴─────┐
    민첩 쓴다   민첩 안 쓴다   민첩 쓴다   민첩 안 쓴다
     ┌──┴──┐     ┌──┴──┐     ┌──┴──┐     ┌──┴──┐
    행운   -    행운   -    행운   -    행운   -
```

첫 번째 재귀 호출이 **완전히 끝난 뒤에** 두 번째 재귀 호출이 시작됩니다. 그래서 출력의 위 네 줄은 모두 힘을 쓴 경우이고, 아래 네 줄은 모두 힘을 안 쓴 경우입니다.

`picked`를 되돌리는 코드가 없는데도 "안 쓴다" 쪽에 앞 갈래의 이름이 섞이지 않습니다. C# Chapter 08-9에서 본 대로 인자는 값이 복사되어 넘어가고, `picked + " " + scrolls[index]`는 새 문자열을 만들어 넘길 뿐 지금 호출의 `picked`를 바꾸지 않기 때문입니다. 첫 번째 호출이 끝나고 돌아왔을 때 이 호출의 `picked`는 처음 그대로입니다.

경우의 수는 주문서가 한 장 늘 때마다 두 배가 됩니다.

| 주문서 수 | 경우의 수 |
|---|---|
| 3 | 8 |
| 10 | 1,024 |
| 20 | 1,048,576 |
| 30 | 1,073,741,824 |

모든 경우를 만드는 방법은 빠뜨리는 것이 없어 믿을 수 있지만, 고를 것이 30개쯤 되면 10억 가지를 넘습니다. 고를 것이 스무 개 안팎일 때까지 쓰는 방법입니다.

### 05-10 조건에 맞는 경우 세기

모든 경우를 출력하는 대신 **조건에 맞는 경우가 몇 개인지** 알고 싶을 때가 많습니다. 상점에 가격이 3, 5, 2, 7, 4, 1골드인 물건이 하나씩 있고, 가진 돈은 10골드입니다. 돈을 남기지 않고 딱 맞게 쓰는 방법은 몇 가지일까요?

물건마다 "산다"와 "안 산다" 두 갈래로 내려가는 것은 05-9와 같습니다. 달라지는 것은 두 가지입니다.

- 고른 이름 대신 **지금까지 쓴 돈** `sum`을 들고 내려갑니다.
- 끝에 닿으면 출력하는 대신 조건에 맞으면 1, 아니면 0을 돌려줍니다. 중간 호출은 두 갈래가 돌려준 수를 더해 돌려줍니다.

`Sum(n)`이 `n + Sum(n - 1)`로 아래에서 올라온 값을 더했듯이, 여기서는 "산 쪽에서 찾은 개수 + 안 산 쪽에서 찾은 개수"가 올라옵니다. 아래를 실행해 방법이 몇 가지인지 확인해 보세요.

```csharp
using System;

class Program
{
    static int CountWays(int[] prices, int target, int index, int sum)
    {
        if (index == prices.Length)
        {
            if (sum == target)
            {
                return 1;
            }
            return 0;
        }

        int buy = CountWays(prices, target, index + 1, sum + prices[index]);
        int skip = CountWays(prices, target, index + 1, sum);
        return buy + skip;
    }

    static void Main()
    {
        int[] prices = { 3, 5, 2, 7, 4, 1 };

        Console.WriteLine($"10골드를 딱 맞게 쓰는 방법: {CountWays(prices, 10, 0, 0)}가지");
        Console.WriteLine($"22골드를 딱 맞게 쓰는 방법: {CountWays(prices, 22, 0, 0)}가지");
        Console.WriteLine($"30골드를 딱 맞게 쓰는 방법: {CountWays(prices, 30, 0, 0)}가지");
    }
}
```

**예상 출력**

```text
10골드를 딱 맞게 쓰는 방법: 5가지
22골드를 딱 맞게 쓰는 방법: 1가지
30골드를 딱 맞게 쓰는 방법: 0가지
```

**코드 해석**
- 매개변수 네 개 가운데 `prices`와 `target`은 내려가는 동안 바뀌지 않는 문제 자체이고, `index`와 `sum`이 "지금 어디까지 정했고 그 결과가 얼마인지"입니다. 재귀를 만들 때는 이 두 종류를 먼저 정합니다.
- `Main`에서는 `CountWays(prices, 10, 0, 0)`처럼 "0번 물건부터, 쓴 돈 0에서" 시작합니다.
- 끝에 닿은 호출은 경우 하나를 뜻하므로 1 또는 0만 돌려줍니다. 물건이 6개이므로 끝에 닿는 호출은 64번이고, 그 가운데 1을 돌려준 것이 5번입니다.
- 10골드가 되는 다섯 가지는 `3+5+2`, `3+7`, `3+2+4+1`, `5+4+1`, `2+7+1`입니다. 22골드는 전부 사는 한 가지뿐이고, 전부 사도 22골드이므로 30골드는 0가지입니다.

두 갈래가 꼭 "고른다/안 고른다"일 필요는 없습니다. "더한다/뺀다", "왼쪽으로 간다/오른쪽으로 간다"처럼 차례마다 둘 중 하나를 정하는 문제는 모두 같은 틀입니다. 두 재귀 호출에 넘기는 값만 달라집니다.

### 05-11 갈래가 여럿일 때

차례마다 고를 수 있는 것이 셋 이상이면 재귀 호출을 그만큼 늘려 적는 대신 **반복문 안에서** 재귀 호출을 합니다. 반복문이 한 바퀴 돌 때마다 갈래가 하나 생깁니다.

격투 게임에 버튼이 `D`(대시), `J`(점프), `K`(킥) 세 개 있고, 버튼을 한 개 이상 차례로 눌러 만드는 입력을 콤보라고 합시다. 길이가 2 이하인 콤보를 전부 만들어 번호를 붙여 봅니다. 번호는 사전에 실리는 순서대로 붙입니다. 사전에서는 앞 글자가 같으면 짧은 것이 먼저 나오므로 `D` 다음이 `DD`, `DJ`, `DK`이고 그다음이 `J`입니다.

이 순서는 재귀가 내려가는 순서와 똑같습니다. 지금까지 만든 콤보를 **먼저 세고**, 그 뒤에 버튼을 하나씩 더 붙인 콤보로 내려가면 됩니다. 번호는 05-6처럼 `static` 필드 `count`로 셉니다. 아래를 실행해 순서를 확인해 보세요.

```csharp
using System;

class Program
{
    static string buttons = "DJK";
    static int count = 0;

    static void MakeCombos(string current, int maxLength)
    {
        if (current.Length > 0)
        {
            count++;
            Console.WriteLine($"{count}번: {current}");
        }

        if (current.Length == maxLength)
        {
            return;
        }

        foreach (char b in buttons)
        {
            MakeCombos(current + b, maxLength);
        }
    }

    static void Main()
    {
        MakeCombos("", 2);
    }
}
```

**예상 출력**

```text
1번: D
2번: DD
3번: DJ
4번: DK
5번: J
6번: JD
7번: JJ
8번: JK
9번: K
10번: KD
11번: KJ
12번: KK
```

**코드 해석**
- `foreach (char b in buttons)`는 C# Chapter 07-13에서 본 대로 문자열의 글자를 하나씩 꺼냅니다. `current + b`는 지금 콤보 뒤에 버튼 하나를 붙인 새 문자열입니다.
- 처음 호출의 `current`는 빈 문자열 `""`입니다. 버튼을 하나도 안 누른 것은 콤보가 아니므로 `current.Length > 0`일 때만 셉니다.
- 종료 조건은 `current.Length == maxLength`입니다. 길이가 다 찼으면 더 붙이지 않고 돌아갑니다.
- `D`를 센 다음 반복문이 `DD`, `DJ`, `DK`로 내려갔다가 모두 돌아온 뒤에야 처음 호출의 반복문이 다음 글자 `J`로 넘어갑니다. `buttons`에 글자를 사전 순서로 적어 두었기 때문에 만들어지는 순서가 곧 사전 순서입니다.

"세는 줄"을 재귀 호출보다 **앞에** 두었다는 점이 중요합니다. 세는 줄을 반복문 뒤로 옮기면 `DD`, `DJ`, `DK`가 먼저 번호를 받고 `D`가 4번이 됩니다. 재귀에서는 같은 줄이라도 재귀 호출의 앞에 있느냐 뒤에 있느냐에 따라 실행 순서가 달라집니다. 05-3에서 "시작" 줄과 "돌려줌" 줄의 순서가 달랐던 것과 같은 이유입니다.

갈래가 셋이면 경우의 수는 더 빨리 늘어납니다. 길이가 정확히 `n`인 콤보는 3을 `n`번 곱한 만큼 있습니다. 길이 5 이하를 모두 합치면 `3 + 9 + 27 + 81 + 243 = 363`개입니다.

### 05-12 찾으면 멈추기

"콤보 `DKJ`는 사전 순서로 몇 번째인가"를 알고 싶다면 363개를 전부 만들 필요가 없습니다. 순서대로 세어 가다가 `DKJ`가 나오는 순간의 `count`가 답이고, 그 뒤의 콤보는 볼 이유가 없습니다.

반복문이라면 `break` 한 번으로 멈춥니다. 재귀에서는 멈추기가 조금 더 까다롭습니다. `DKJ`를 찾은 호출이 `return`해도, 그 호출을 부르고 **기다리던 바깥 호출들**은 자기 반복문을 계속 돌리기 때문입니다. 찾았다는 사실을 바깥 호출에 차례로 전해야 합니다.

방법은 반환값을 쓰는 것입니다. 메서드가 `bool`을 돌려주게 하고, 찾았으면 `true`를 돌려줍니다. 재귀 호출이 `true`를 돌려주면 받은 쪽도 남은 갈래를 보지 않고 곧바로 `true`를 돌려줍니다. 이렇게 `true`가 호출 스택을 타고 맨 위까지 올라갑니다. 아래를 실행해 콤보마다 몇 번째인지 확인해 보세요.

```csharp
using System;

class Program
{
    static string buttons = "DJK";
    static int count = 0;

    static bool Find(string current, string target, int maxLength)
    {
        if (current.Length > 0)
        {
            count++;
            if (current == target)
            {
                return true;
            }
        }

        if (current.Length == maxLength)
        {
            return false;
        }

        foreach (char b in buttons)
        {
            if (Find(current + b, target, maxLength))
            {
                return true;
            }
        }
        return false;
    }

    static void Main()
    {
        string[] targets = { "DD", "DKJ", "K", "KKKKK", "DJX" };

        foreach (string target in targets)
        {
            count = 0;
            bool found = Find("", target, 5);

            if (found)
            {
                Console.WriteLine($"{target}: {count}번");
            }
            else
            {
                Console.WriteLine($"{target}: 없음, {count}개를 모두 확인함");
            }
        }
    }
}
```

**예상 출력**

```text
DD: 2번
DKJ: 96번
K: 243번
KKKKK: 363번
DJX: 없음, 363개를 모두 확인함
```

**코드 해석**
- `count++` 바로 다음에 `current == target`을 검사합니다. 같으면 지금의 `count`가 그 콤보의 번호이므로 더 내려가지 않고 `true`를 돌려줍니다.
- `if (Find(current + b, target, maxLength)) return true;`가 멈춤을 위로 전하는 줄입니다. 안쪽에서 찾았다면 반복문의 남은 글자를 보지 않습니다.
- 맨 아래 `return false;`는 이 호출 아래의 모든 갈래를 보았는데 없었다는 뜻입니다. 이때는 부른 쪽의 반복문이 다음 글자로 넘어갑니다.
- `DD`는 콤보를 2개만 만들고 끝났습니다. 맨 마지막 콤보인 `KKKKK`와 목록에 없는 `DJX`는 363개를 모두 만들었습니다.

`K`가 243번인 이유는 손으로도 확인할 수 있습니다. `D`로 시작하는 콤보는 `D` 하나와 그 뒤에 버튼을 1개에서 4개 더 붙인 것들이므로 `1 + 3 + 9 + 27 + 81 = 121`개입니다. `J`로 시작하는 콤보도 121개이므로 `K`는 `121 + 121 + 1 = 243`번입니다.

세기와 멈추기는 반환형과 돌려주는 값이 다릅니다.

| 하려는 일 | 반환형 | 끝에서 하는 일 | 중간 호출이 하는 일 |
|---|---|---|---|
| 조건에 맞는 경우 세기 | `int` | 맞으면 1, 아니면 0을 돌려줌 | 갈래들이 돌려준 수를 더해 돌려줌 |
| 찾으면 멈추기 | `bool` | 찾았으면 `true`를 돌려줌 | 한 갈래라도 `true`면 바로 `true`를 돌려줌 |

### 05-13 프로그래머스에서 풀어 보기

- 타겟 넘버: <https://school.programmers.co.kr/learn/courses/30/lessons/43165> 05-10처럼 차례마다 두 갈래로 내려가며 `index`와 지금까지의 합을 매개변수로 넘기고, 끝에서 1이나 0을 돌려주어 셉니다.
- 모음사전: <https://school.programmers.co.kr/learn/courses/30/lessons/84512> 05-11의 순서대로 단어를 만들면서 세고, 05-12처럼 찾는 단어가 나오면 멈춥니다.

## 연습문제

### 1. 거듭제곱

`b`를 `e`번 곱하는 `static long Power(long b, int e)`를 재귀로 만들어 `Power(2, 10)`과 `Power(3, 4)`를 출력하세요. 종료 조건은 `e == 0`이면 1이고, 재귀 호출은 `b * Power(b, e - 1)`입니다.

```text
1024
81
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static long Power(long b, int e)
    {
        if (e == 0)
        {
            return 1;
        }
        return b * Power(b, e - 1);
    }

    static void Main()
    {
        Console.WriteLine(Power(2, 10));
        Console.WriteLine(Power(3, 4));
    }
}
```

`Power(2, 10)`은 `Power(2, 0)`까지 11번 쌓였다가 1, 2, 4, …, 1024 순서로 곱하며 돌아옵니다.

</details>

### 2. 재귀로 자릿수 합

Chapter 04-2의 자릿수 합을 `while` 없이 재귀로 바꾸세요. `DigitSum(1234)`는 `4 + DigitSum(123)`입니다. 종료 조건은 `n == 0`이면 0입니다. `DigitSum(1234)`와 `DigitSum(9999)`를 출력합니다.

```text
10
36
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int DigitSum(int n)
    {
        if (n == 0)
        {
            return 0;
        }
        return n % 10 + DigitSum(n / 10);
    }

    static void Main()
    {
        Console.WriteLine(DigitSum(1234));
        Console.WriteLine(DigitSum(9999));
    }
}
```

`n % 10`이 마지막 자리, `n / 10`이 마지막 자리를 버린 더 작은 수입니다. 04-2의 `while` 한 바퀴가 재귀 호출 한 번이 됩니다.

</details>

### 3. 계단 오르기

계단을 한 번에 1칸이나 2칸씩 오를 때 `n`칸을 오르는 방법의 수 `Stairs(n)`을 구하세요. `Stairs(1) = 1`, `Stairs(2) = 2`, 그 뒤는 `Stairs(n - 1) + Stairs(n - 2)`입니다. 05-7처럼 `long[] memo` 배열로 기억해 두어 40칸이 바로 나와야 합니다. 10칸과 40칸을 출력합니다.

```text
10칸: 89가지
40칸: 165580141가지
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static long[] memo;

    static long Stairs(int n)
    {
        if (n == 1)
        {
            return 1;
        }
        if (n == 2)
        {
            return 2;
        }
        if (memo[n] != 0)
        {
            return memo[n];
        }

        memo[n] = Stairs(n - 1) + Stairs(n - 2);
        return memo[n];
    }

    static void Main()
    {
        int[] values = { 10, 40 };

        foreach (int n in values)
        {
            memo = new long[n + 1];
            Console.WriteLine($"{n}칸: {Stairs(n)}가지");
        }
    }
}
```

05-7의 `Fib`와 종료 조건만 다릅니다. 측정마다 `memo = new long[n + 1];`로 새 배열을 만듭니다.

</details>

### 4. 발판 건너기

캐릭터가 위치 0에서 출발해 발판 다섯 개를 차례로 밟습니다. 발판에는 `2, 1, 3, 2, 4`가 적혀 있고, 발판을 밟을 때마다 적힌 칸 수만큼 오른쪽(+)이나 왼쪽(-)으로 움직여야 합니다. 다섯 번을 모두 움직인 뒤 위치가 `goal`인 경우의 수를 돌려주는 `static int CountPaths(int[] steps, int goal, int index, int position)`을 05-10처럼 재귀로 만드세요. `goal`이 2, 0, 12, 5일 때를 차례로 출력합니다.

```text
4
4
1
0
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int CountPaths(int[] steps, int goal, int index, int position)
    {
        if (index == steps.Length)
        {
            if (position == goal)
            {
                return 1;
            }
            return 0;
        }

        int right = CountPaths(steps, goal, index + 1, position + steps[index]);
        int left = CountPaths(steps, goal, index + 1, position - steps[index]);
        return right + left;
    }

    static void Main()
    {
        int[] steps = { 2, 1, 3, 2, 4 };

        Console.WriteLine(CountPaths(steps, 2, 0, 0));
        Console.WriteLine(CountPaths(steps, 0, 0, 0));
        Console.WriteLine(CountPaths(steps, 12, 0, 0));
        Console.WriteLine(CountPaths(steps, 5, 0, 0));
    }
}
```

05-10과 틀이 같고 두 갈래가 "산다/안 산다"에서 "더한다/뺀다"로 바뀌었습니다. 12는 다섯 번 모두 오른쪽으로 가는 한 가지뿐입니다. 발판 숫자의 합이 12로 짝수이고 한 발판의 방향을 바꾸면 위치가 짝수만큼 달라지므로, 홀수인 5에는 닿을 수 없습니다.

</details>

### 5. 이름 번호 찾기

글자 `가`, `나`, `다`, `라`를 한 개 이상 네 개 이하로 늘어놓아 만든 이름을 사전 순서로 셉니다. `가`가 1번, `가가`가 2번, `가가가`가 3번입니다. 05-12처럼 찾으면 멈추는 재귀로 `가가나`, `나다`, `라라라라`가 각각 몇 번인지 출력하세요.

```text
가가나: 8번
나다: 129번
라라라라: 340번
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static string letters = "가나다라";
    static int count = 0;

    static bool Find(string current, string target, int maxLength)
    {
        if (current.Length > 0)
        {
            count++;
            if (current == target)
            {
                return true;
            }
        }

        if (current.Length == maxLength)
        {
            return false;
        }

        foreach (char c in letters)
        {
            if (Find(current + c, target, maxLength))
            {
                return true;
            }
        }
        return false;
    }

    static void Main()
    {
        string[] targets = { "가가나", "나다", "라라라라" };

        foreach (string target in targets)
        {
            count = 0;
            Find("", target, 4);
            Console.WriteLine($"{target}: {count}번");
        }
    }
}
```

갈래가 넷으로 늘고 최대 길이가 4로 바뀌었을 뿐 05-12와 같습니다. 전체 이름은 `4 + 16 + 64 + 256 = 340`개이고, 마지막 이름인 `라라라라`가 340번입니다. 찾을 때마다 `count = 0;`으로 되돌려야 앞에서 센 수가 섞이지 않습니다.

</details>

---

[<< 이전 문서](./04-math-basics.md) / [다음 문서 >>](./06-simple-sort.md)

[상위 문서로 돌아가기](./README.md)

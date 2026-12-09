# Chapter 18 수학 기초 문제

## 학습 목표
- `%` 나머지 연산으로 짝수·홀수와 배수를 판정하고, 음수에서 생기는 함정을 피할 수 있다.
- 약수를 √n까지만 검사해 구하고, 검사 횟수가 얼마나 줄어드는지 설명할 수 있다.
- 유클리드 호제법으로 최대공약수를 구하고, 그 값으로 최소공배수를 계산할 수 있다.
- 10진수와 2진수를 서로 바꾸는 메서드를 직접 만들고 `Convert`로 결과를 확인할 수 있다.

## 본문

### 18-1 나머지로 짝수·홀수와 배수 판정하기

나머지 연산자 `%`는 C# Chapter 04에서 배웠습니다. 수학 문제를 코드로 풀 때 가장 자주 쓰는 연산자입니다.

턴제 게임에서 "짝수 턴마다 적이 움직인다", "3턴마다 독 피해를 입는다" 같은 규칙을 자주 만듭니다. 이런 규칙은 모두 **나머지**로 판정합니다. `turn % 2`가 `0`이면 2로 나누어 떨어지므로 짝수이고, `turn % 3`이 `0`이면 3의 배수입니다. 어떤 수 `k`로 나눈 나머지가 `0`이면 그 수는 **k의 배수**라고 부릅니다.

아래를 실행해 1턴부터 6턴까지 규칙이 맞게 찍히는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        for (int turn = 1; turn <= 6; turn++)
        {
            string line = $"{turn}턴";

            if (turn % 2 == 0)
            {
                line += " 적 이동";
            }

            if (turn % 3 == 0)
            {
                line += " 독 피해";
            }

            Console.WriteLine(line);
        }
    }
}
```

**예상 출력**

```text
1턴
2턴 적 이동
3턴 독 피해
4턴 적 이동
5턴
6턴 적 이동 독 피해
```

**코드 해석**
- `turn % 2 == 0`은 2로 나눈 나머지가 `0`인지 묻습니다. 참이면 짝수 턴입니다.
- 두 `if`를 `else if`로 잇지 않았기 때문에 6턴처럼 두 조건이 모두 참이면 두 문장이 다 붙습니다.
- `line += " 적 이동"`은 문자열 끝에 글자를 이어 붙입니다.

홀수 판정에는 함정이 하나 있습니다. C#의 `%`는 나누어지는 왼쪽 수가 음수일 때 **결과도 음수**가 됩니다. `-3 % 2`는 `1`이 아니라 `-1`입니다. 맵 좌표를 `-3`처럼 음수까지 쓰는 게임에서 `n % 2 == 1`로 홀수를 판정하면 음수 홀수를 놓칩니다. 이어서 확인해 봅시다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine(7 % 2);
        Console.WriteLine(-3 % 2);
        Console.WriteLine(-4 % 2);

        int n = -3;
        Console.WriteLine(n % 2 == 1);
        Console.WriteLine(n % 2 != 0);
    }
}
```

**예상 출력**

```text
1
-1
0
False
True
```

**코드 해석**
- `-3 % 2`는 `-1`입니다. 그래서 `n % 2 == 1`은 `-3`을 홀수로 보지 못하고 `False`가 됩니다.
- `n % 2 != 0`은 나머지가 `1`이든 `-1`이든 0이 아니면 홀수로 봅니다. 홀수 판정은 이 형태로 씁니다.
- 짝수 판정 `n % 2 == 0`은 음수에서도 그대로 맞습니다.

### 18-2 `% 10`과 `/ 10`으로 자릿수 떼어 내기

점수 `1234`를 한 자리씩 큰 글씨로 그리거나, 자릿수를 모두 더하는 문제를 생각해 봅시다. 숫자에서 한 자리씩 꺼내는 데에도 나머지를 씁니다. `n % 10`은 10으로 나눈 나머지이므로 **마지막 자리**이고, `n / 10`은 정수 나눗셈이라 **마지막 자리를 버린 수**입니다. 이 두 줄을 `n`이 `0`이 될 때까지 되풀이하면 뒤에서부터 한 자리씩 나옵니다.

| 반복 | `n` | `n % 10` | `n / 10` |
|---|---|---|---|
| 1 | 1234 | 4 | 123 |
| 2 | 123 | 3 | 12 |
| 3 | 12 | 2 | 1 |
| 4 | 1 | 1 | 0 |

아래를 실행해 표와 같은 순서로 자리가 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 1234;
        int sum = 0;

        while (n > 0)
        {
            int digit = n % 10;
            Console.Write(digit + " ");
            sum += digit;
            n /= 10;
        }

        Console.WriteLine();
        Console.WriteLine($"자릿수 합: {sum}");
    }
}
```

**예상 출력**

```text
4 3 2 1 
자릿수 합: 10
```

**코드 해석**
- `digit = n % 10`으로 마지막 자리를 꺼내고, `n /= 10`으로 그 자리를 버립니다.
- `n`이 `0`이 되면 꺼낼 자리가 없으므로 `while`이 끝납니다.
- 자리가 **뒤에서부터** 나온다는 점을 기억해 두세요. 18-7의 2진수 변환이 이 모양을 그대로 씁니다.

### 18-3 약수를 하나씩 나눠 보며 구하기

몬스터 24마리를 여러 줄로 똑같이 나누어 세우려고 합니다. 한 줄에 몇 마리씩 세울 수 있을까요? 24를 나누어 떨어지게 하는 수만 가능합니다. 어떤 수 `n`을 나머지 없이 나누는 수를 `n`의 **약수**라고 합니다.

가장 쉬운 방법은 1부터 `n`까지 모두 나눠 보는 것입니다. 아래를 실행해 24의 약수와 검사 횟수를 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 24;
        int checks = 0;

        for (int i = 1; i <= n; i++)
        {
            checks++;
            if (n % i == 0)
            {
                Console.Write(i + " ");
            }
        }

        Console.WriteLine();
        Console.WriteLine($"검사 횟수: {checks}");
    }
}
```

**예상 출력**

```text
1 2 3 4 6 8 12 24 
검사 횟수: 24
```

**코드 해석**
- `n % i == 0`이면 `i`가 `n`을 나누어 떨어지게 하므로 약수입니다.
- `checks`는 나눠 본 횟수입니다. `n`이 24이면 24번, 100만이면 100만 번 나눕니다.
- 반복 횟수가 `n`에 비례하므로 시간 복잡도는 O(n)입니다.

### 18-4 √n까지만 검사하기

24의 약수를 곱셈 짝으로 적어 보면 규칙이 보입니다. `1 × 24`, `2 × 12`, `3 × 8`, `4 × 6`처럼 약수는 늘 **짝**으로 나옵니다. 짝의 작은 쪽은 언제나 `√24`, 약 4.9보다 작거나 같습니다. 작은 쪽이 4.9보다 크다면 큰 쪽도 4.9보다 커서 둘을 곱하면 24를 넘기 때문입니다. **√n**은 제곱해서 `n`이 되는 수이고, 루트 n이라고 읽습니다.

그래서 `i`를 √n까지만 키우면서 약수 `i`를 찾을 때마다 짝 `n / i`도 함께 얻으면 됩니다. 반복 조건은 `i <= Math.Sqrt(n)` 대신 `i * i <= n`으로 씁니다. 실수 계산을 피하고 정수끼리만 비교하는 편이 안전합니다. `36 = 6 × 6`처럼 짝이 같은 수이면 한 번만 넣어야 한다는 점도 챙깁니다.

작은 약수는 `small` 배열에 차례로 쌓이고, 짝인 큰 약수는 `big` 배열에 큰 것부터 쌓입니다. 그래서 출력할 때 `big`은 뒤에서부터 읽습니다. `n`의 약수는 많아도 `n`개이므로 두 배열은 `n`칸으로 만들고, 지금까지 몇 칸을 채웠는지는 `smallCount`와 `bigCount`로 셉니다. 아래를 실행해 36의 약수가 작은 순으로 나오고 검사 횟수가 6번인지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 36;
        int checks = 0;
        int[] small = new int[n];
        int[] big = new int[n];
        int smallCount = 0;
        int bigCount = 0;

        for (int i = 1; i * i <= n; i++)
        {
            checks++;
            if (n % i == 0)
            {
                small[smallCount] = i;
                smallCount++;
                if (i != n / i)
                {
                    big[bigCount] = n / i;
                    bigCount++;
                }
            }
        }

        for (int k = 0; k < smallCount; k++)
        {
            Console.Write(small[k] + " ");
        }
        for (int k = bigCount - 1; k >= 0; k--)
        {
            Console.Write(big[k] + " ");
        }

        Console.WriteLine();
        Console.WriteLine($"검사 횟수: {checks}");
    }
}
```

**예상 출력**

```text
1 2 3 4 6 9 12 18 36 
검사 횟수: 6
```

**코드 해석**
- `i * i <= n`은 `i`가 √n 이하인 동안만 반복합니다. 36이면 `i`는 1부터 6까지입니다.
- `small[smallCount] = i`로 작은 쪽을, `big[bigCount] = n / i`로 짝인 큰 쪽을 다음 빈칸에 넣고, 넣을 때마다 개수를 1 늘립니다. `i != n / i` 검사 덕분에 6은 한 번만 들어갑니다.
- 배열은 `n`칸이지만 값이 든 칸은 앞쪽 `smallCount`칸, `bigCount`칸뿐입니다. 그래서 출력할 때 `Length`가 아니라 두 개수까지만 읽습니다.
- `big`에는 36, 18, 12, 9 순서로 들어갔으므로 `for`를 뒤에서부터 돌려 9, 12, 18, 36 순서로 찍습니다.
- `i * i`는 `n`이 21억 가까이 크면 `int` 범위를 넘습니다. 그만큼 큰 수를 다룰 때는 `long`을 씁니다.

검사 횟수를 비교하면 차이가 분명합니다.

| n | 1부터 n까지 | √n까지 |
|---|---|---|
| 36 | 36번 | 6번 |
| 10,000 | 10,000번 | 100번 |
| 1,000,000 | 1,000,000번 | 1,000번 |

### 18-5 최대공약수와 유클리드 호제법

가로 1920칸, 세로 1080칸인 화면을 같은 크기의 정사각형 타일로 빈틈없이 덮으려고 합니다. 타일 한 변은 1920도 나누고 1080도 나누어야 하므로 두 수의 **공약수**여야 합니다. 그중 가장 큰 수를 **최대공약수**라고 하고, 영어 앞 글자를 따서 GCD라고 씁니다.

18-3처럼 1080부터 1까지 내려가며 두 수를 모두 나눠 보면 120에서 멈추기까지 961번을 검사합니다. 2,000여 년 전부터 쓰인 더 빠른 방법이 **유클리드 호제법**입니다. 규칙은 한 줄입니다. "`a`와 `b`의 최대공약수는 `b`와 `a % b`의 최대공약수와 같다." 이것을 `b`가 `0`이 될 때까지 되풀이하면 그때의 `a`가 답입니다. `a`와 `b`를 함께 나누는 수는 `a`에서 `b`를 몇 번 뺀 나머지도 나누기 때문에 이 규칙이 성립합니다.

| 단계 | `a` | `b` | `a % b` |
|---|---|---|---|
| 1 | 1920 | 1080 | 840 |
| 2 | 1080 | 840 | 240 |
| 3 | 840 | 240 | 120 |
| 4 | 240 | 120 | 0 |
| 끝 | 120 | 0 | |

아래를 실행해 표와 같은 단계를 거쳐 120이 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int Gcd(int a, int b)
    {
        while (b != 0)
        {
            int r = a % b;
            Console.WriteLine($"{a} % {b} = {r}");
            a = b;
            b = r;
        }
        return a;
    }

    static void Main()
    {
        int tile = Gcd(1920, 1080);
        Console.WriteLine($"타일 한 변: {tile}");
        Console.WriteLine($"타일 개수: {1920 / tile} x {1080 / tile}");
    }
}
```

**예상 출력**

```text
1920 % 1080 = 840
1080 % 840 = 240
840 % 240 = 120
240 % 120 = 0
타일 한 변: 120
타일 개수: 16 x 9
```

**코드 해석**
- `r = a % b`로 나머지를 구한 뒤 `a = b`, `b = r`로 한 칸씩 당깁니다. 표의 한 줄이 반복 한 번입니다.
- `b`가 `0`이 되면 `while`이 끝나고, 그때의 `a`가 최대공약수입니다.
- 961번 걸리던 검사가 4번으로 줄었습니다. 두 수가 커져도 단계 수는 아주 천천히 늘어납니다.

### 18-6 최소공배수

적 A는 3턴마다, 적 B는 4턴마다 공격합니다. 둘이 처음으로 같은 턴에 공격하는 것은 몇 턴일까요? 3의 배수이면서 4의 배수인 수, 곧 **공배수** 가운데 가장 작은 수입니다. 이것을 **최소공배수**라고 하고 LCM이라고 씁니다. 3과 4는 12입니다.

최소공배수는 최대공약수로 바로 구합니다. 공식은 `a * b / Gcd(a, b)`입니다. 6과 8이면 `48 / 2`로 24입니다. 다만 `a * b`를 먼저 곱하면 큰 수에서 `int` 범위를 넘을 수 있으므로 `a / Gcd(a, b) * b` 순서로 계산합니다. 나눗셈을 먼저 해도 나누어 떨어지므로 결과는 같습니다.

아래를 실행해 공식으로 구한 값과 실제로 턴을 돌려 찾은 값이 같은지 확인해 보세요.

```csharp
using System;

class Program
{
    static int Gcd(int a, int b)
    {
        while (b != 0)
        {
            int r = a % b;
            a = b;
            b = r;
        }
        return a;
    }

    static int Lcm(int a, int b)
    {
        return a / Gcd(a, b) * b;
    }

    static void Main()
    {
        Console.WriteLine($"Lcm(3, 4) = {Lcm(3, 4)}");
        Console.WriteLine($"Lcm(6, 8) = {Lcm(6, 8)}");

        for (int turn = 1; turn <= 50; turn++)
        {
            if (turn % 6 == 0 && turn % 8 == 0)
            {
                Console.WriteLine($"{turn}턴에 6턴 적과 8턴 적이 함께 공격");
            }
        }
    }
}
```

**예상 출력**

```text
Lcm(3, 4) = 12
Lcm(6, 8) = 24
24턴에 6턴 적과 8턴 적이 함께 공격
48턴에 6턴 적과 8턴 적이 함께 공격
```

**코드 해석**
- `Lcm`은 18-5에서 만든 `Gcd`를 그대로 부릅니다. 이번에는 단계 출력을 뺐습니다.
- `for` 쪽은 1턴부터 50턴까지 직접 돌려 보며 두 조건이 함께 참인 턴을 찾습니다. 첫 값 24가 공식과 같습니다.
- 함께 공격하는 턴은 24, 48처럼 최소공배수의 배수마다 반복됩니다.

### 18-7 10진수를 2진수로 바꾸기

우리가 쓰는 수는 **10진수**입니다. 0부터 9까지 열 가지 숫자를 쓰고, 자리가 하나 올라갈 때마다 1, 10, 100처럼 10배가 됩니다. 컴퓨터 안의 전기 신호는 켜짐과 꺼짐 두 가지뿐이라 0과 1 두 숫자만 쓰는 **2진수**로 값을 저장합니다. 2진수는 자리가 올라갈 때마다 1, 2, 4, 8처럼 2배가 됩니다. 2진수 `1101`은 `8 + 4 + 0 + 1`이므로 10진수 13입니다.

10진수를 2진수로 바꾸는 방법은 18-2와 같은 모양입니다. 10 대신 2로 나누면 됩니다. `n % 2`가 마지막 자리이고 `n / 2`가 남은 수입니다. 자리가 뒤에서부터 나오므로 새 자리를 문자열 **앞**에 붙입니다.

| 반복 | `n` | `n % 2` | `n / 2` | 지금까지 문자열 |
|---|---|---|---|---|
| 1 | 13 | 1 | 6 | `1` |
| 2 | 6 | 0 | 3 | `01` |
| 3 | 3 | 1 | 1 | `101` |
| 4 | 1 | 1 | 0 | `1101` |

아래를 실행해 직접 만든 `ToBinary`와 C#이 제공하는 `Convert.ToString(값, 2)`의 결과가 같은지 확인해 보세요.

```csharp
using System;

class Program
{
    static string ToBinary(int n)
    {
        if (n == 0)
        {
            return "0";
        }

        string result = "";
        while (n > 0)
        {
            result = (n % 2) + result;
            n /= 2;
        }
        return result;
    }

    static void Main()
    {
        int[] values = { 0, 5, 13, 255 };

        foreach (int v in values)
        {
            Console.WriteLine($"{v} -> {ToBinary(v)} / Convert: {Convert.ToString(v, 2)}");
        }
    }
}
```

**예상 출력**

```text
0 -> 0 / Convert: 0
5 -> 101 / Convert: 101
13 -> 1101 / Convert: 1101
255 -> 11111111 / Convert: 11111111
```

**코드 해석**
- `result = (n % 2) + result`는 숫자 `0`이나 `1`을 문자열 **앞**에 붙입니다. 숫자와 문자열을 `+`하면 문자열 잇기가 됩니다.
- `n`이 처음부터 `0`이면 `while`이 한 번도 돌지 않아 빈 문자열이 되므로, 맨 앞에서 `"0"`을 따로 돌려줍니다.
- `Convert.ToString(v, 2)`의 두 번째 인자 `2`는 "2진수로 써 달라"는 뜻입니다. 직접 만든 결과를 확인하는 용도로 씁니다.

### 18-8 2진수를 10진수로 바꾸기

거꾸로 `"1101"` 같은 문자열을 10진수로 바꿔 봅시다. 왼쪽 글자부터 읽으면서 "지금까지 값에 2를 곱하고 이번 자리를 더한다"를 되풀이합니다. 2를 곱하면 지금까지 읽은 자리들이 한 칸씩 왼쪽으로 밀려 자리값이 2배가 되기 때문입니다.

| 읽은 글자 | 계산 | `value` |
|---|---|---|
| `1` | 0 × 2 + 1 | 1 |
| `1` | 1 × 2 + 1 | 3 |
| `0` | 3 × 2 + 0 | 6 |
| `1` | 6 × 2 + 1 | 13 |

아래를 실행해 직접 만든 `FromBinary`와 `Convert.ToInt32(문자열, 2)`가 같은 값을 내는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int FromBinary(string text)
    {
        int value = 0;
        foreach (char c in text)
        {
            value = value * 2;
            if (c == '1')
            {
                value += 1;
            }
        }
        return value;
    }

    static void Main()
    {
        string[] texts = { "101", "1101", "11111111", "10000000000" };

        foreach (string t in texts)
        {
            Console.WriteLine($"{t} -> {FromBinary(t)} / Convert: {Convert.ToInt32(t, 2)}");
        }
    }
}
```

**예상 출력**

```text
101 -> 5 / Convert: 5
1101 -> 13 / Convert: 13
11111111 -> 255 / Convert: 255
10000000000 -> 1024 / Convert: 1024
```

**코드 해석**
- `foreach (char c in text)`는 문자열을 왼쪽 글자부터 하나씩 꺼냅니다. `'1'`처럼 작은따옴표는 글자 하나인 `char`입니다.
- `value * 2` 뒤에 글자가 `'1'`일 때만 1을 더합니다. 표의 한 줄이 반복 한 번입니다.
- `Convert.ToInt32(t, 2)`의 `2`도 "이 문자열은 2진수"라는 뜻입니다.

> **Unity에서는** `%`를 그대로 씁니다. `Time.frameCount % 60 == 0`처럼 "60프레임마다 한 번" 같은 규칙을 만들고, 체스판 무늬 바닥을 `(x + y) % 2`로 칠합니다. 2진수는 Unity의 **LayerMask**에서 만납니다. Inspector에서 여러 레이어를 체크하면, 레이어마다 2진수 한 자리를 켜고 끈 정수 하나로 저장됩니다. 최대공약수·최소공배수 메서드는 Unity에 따로 없어서 이 장처럼 직접 만들어 씁니다.

## 연습문제

### 1. 체스판 무늬 찍기

가로 8칸, 세로 4칸 격자에 체스판 무늬를 찍으세요. `(x + y) % 2 == 0`인 칸은 `#`, 나머지는 `.`입니다. `for` 두 개를 겹쳐 쓰고, 바깥이 `y`, 안쪽이 `x`입니다.

```text
#.#.#.#.
.#.#.#.#
#.#.#.#.
.#.#.#.#
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        for (int y = 0; y < 4; y++)
        {
            for (int x = 0; x < 8; x++)
            {
                if ((x + y) % 2 == 0)
                {
                    Console.Write('#');
                }
                else
                {
                    Console.Write('.');
                }
            }
            Console.WriteLine();
        }
    }
}
```

안쪽 `for`가 한 줄의 칸을 찍고, 안쪽 `for`가 끝나면 `Console.WriteLine()`으로 줄을 바꿉니다.

</details>

### 2. 50 이하의 소수

약수가 1과 자기 자신 둘뿐인 수를 **소수**라고 합니다. `static bool IsPrime(int n)`을 만들어 2부터 50까지의 소수를 한 줄에 출력하세요. 18-4처럼 `i * i <= n`까지만 검사하고, 2 이상에서 나누어 떨어지는 수가 하나라도 있으면 소수가 아닙니다.

```text
2 3 5 7 11 13 17 19 23 29 31 37 41 43 47
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static bool IsPrime(int n)
    {
        if (n < 2)
        {
            return false;
        }

        for (int i = 2; i * i <= n; i++)
        {
            if (n % i == 0)
            {
                return false;
            }
        }
        return true;
    }

    static void Main()
    {
        for (int n = 2; n <= 50; n++)
        {
            if (IsPrime(n))
            {
                Console.Write(n + " ");
            }
        }
        Console.WriteLine();
    }
}
```

나누어 떨어지는 `i`를 찾는 순간 `return false`로 끝내고, 반복을 끝까지 지나면 소수이므로 `return true`입니다.

</details>

### 3. 최대공약수, 최소공배수, 2진수

두 정수를 `Console.ReadLine()`으로 한 줄에 하나씩 입력받아 최대공약수, 최소공배수, 두 수의 2진수를 출력하세요. `Gcd`, `Lcm`, `ToBinary`를 직접 만들어 쓰고, 2진수는 `Convert.ToString(값, 2)`와 같은지 눈으로 확인합니다.

```text
12
18
최대공약수: 6
최소공배수: 36
12 = 1100
18 = 10010
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int Gcd(int a, int b)
    {
        while (b != 0)
        {
            int r = a % b;
            a = b;
            b = r;
        }
        return a;
    }

    static int Lcm(int a, int b)
    {
        return a / Gcd(a, b) * b;
    }

    static string ToBinary(int n)
    {
        if (n == 0)
        {
            return "0";
        }

        string result = "";
        while (n > 0)
        {
            result = (n % 2) + result;
            n /= 2;
        }
        return result;
    }

    static void Main()
    {
        int a = int.Parse(Console.ReadLine());
        int b = int.Parse(Console.ReadLine());

        Console.WriteLine($"최대공약수: {Gcd(a, b)}");
        Console.WriteLine($"최소공배수: {Lcm(a, b)}");
        Console.WriteLine($"{a} = {ToBinary(a)}");
        Console.WriteLine($"{b} = {ToBinary(b)}");
        Console.WriteLine($"Convert: {Convert.ToString(a, 2)}, {Convert.ToString(b, 2)}");
    }
}
```

```text
12
18
최대공약수: 6
최소공배수: 36
12 = 1100
18 = 10010
Convert: 1100, 10010
```

`Lcm`은 18-6처럼 `a / Gcd(a, b) * b` 순서로 계산합니다. 마지막 줄은 `ToBinary`의 결과를 `Convert.ToString`과 비교하기 위한 출력입니다.

</details>

---

[<< 이전 문서](./02-time-complexity.md) / [다음 문서 >>](./19-recursion.md)

[상위 문서로 돌아가기](./README.md)

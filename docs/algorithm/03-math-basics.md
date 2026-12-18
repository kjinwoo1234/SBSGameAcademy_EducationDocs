# Chapter 03 수학 기초 문제

## 학습 목표
- `%` 나머지 연산으로 짝수·홀수와 배수를 판정하고, 음수에서 생기는 함정을 피할 수 있다.
- 약수를 √n까지만 검사해 구하고, 검사 횟수가 얼마나 줄어드는지 설명할 수 있다.
- 유클리드 호제법으로 최대공약수를 구하고, 그 값으로 최소공배수를 계산할 수 있다.
- 10진수와 2진수를 서로 바꾸는 메서드를 직접 만들고 `Convert`로 결과를 확인할 수 있다.
- 되풀이되는 패턴을 배열 하나에 적어 두고 `i % 길이`로 몇 번째 칸인지 읽을 수 있다.
- 올림 나눗셈을 정수 계산만으로 쓰고, `int` 범위를 넘는 곱과 합을 `long`으로 계산할 수 있다.
- 돌려도 되는 물건의 크기를 긴 변과 짧은 변으로 정리해 비교할 수 있다.

## 본문

### 03-1 나머지로 짝수·홀수와 배수 판정하기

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

### 03-2 `% 10`과 `/ 10`으로 자릿수 떼어 내기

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
- 자리가 **뒤에서부터** 나온다는 점을 기억해 두세요. 03-7의 2진수 변환이 이 모양을 그대로 씁니다.

### 03-3 약수를 하나씩 나눠 보며 구하기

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

### 03-4 √n까지만 검사하기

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

### 03-5 최대공약수와 유클리드 호제법

가로 1920칸, 세로 1080칸인 화면을 같은 크기의 정사각형 타일로 빈틈없이 덮으려고 합니다. 타일 한 변은 1920도 나누고 1080도 나누어야 하므로 두 수의 **공약수**여야 합니다. 그중 가장 큰 수를 **최대공약수**라고 하고, 영어 앞 글자를 따서 GCD라고 씁니다.

03-3처럼 1080부터 1까지 내려가며 두 수를 모두 나눠 보면 120에서 멈추기까지 961번을 검사합니다. 2,000여 년 전부터 쓰인 더 빠른 방법이 **유클리드 호제법**입니다. 규칙은 한 줄입니다. "`a`와 `b`의 최대공약수는 `b`와 `a % b`의 최대공약수와 같다." 이것을 `b`가 `0`이 될 때까지 되풀이하면 그때의 `a`가 답입니다. `a`와 `b`를 함께 나누는 수는 `a`에서 `b`를 몇 번 뺀 나머지도 나누기 때문에 이 규칙이 성립합니다.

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

### 03-6 최소공배수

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
- `Lcm`은 03-5에서 만든 `Gcd`를 그대로 부릅니다. 이번에는 단계 출력을 뺐습니다.
- `for` 쪽은 1턴부터 50턴까지 직접 돌려 보며 두 조건이 함께 참인 턴을 찾습니다. 첫 값 24가 공식과 같습니다.
- 함께 공격하는 턴은 24, 48처럼 최소공배수의 배수마다 반복됩니다.

### 03-7 10진수를 2진수로 바꾸기

우리가 쓰는 수는 **10진수**입니다. 0부터 9까지 열 가지 숫자를 쓰고, 자리가 하나 올라갈 때마다 1, 10, 100처럼 10배가 됩니다. 컴퓨터 안의 전기 신호는 켜짐과 꺼짐 두 가지뿐이라 0과 1 두 숫자만 쓰는 **2진수**로 값을 저장합니다. 2진수는 자리가 올라갈 때마다 1, 2, 4, 8처럼 2배가 됩니다. 2진수 `1101`은 `8 + 4 + 0 + 1`이므로 10진수 13입니다.

10진수를 2진수로 바꾸는 방법은 03-2와 같은 모양입니다. 10 대신 2로 나누면 됩니다. `n % 2`가 마지막 자리이고 `n / 2`가 남은 수입니다. 자리가 뒤에서부터 나오므로 새 자리를 문자열 **앞**에 붙입니다.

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

### 03-8 2진수를 10진수로 바꾸기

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

### 03-9 나머지로 되풀이되는 패턴 읽기

보스가 "베기, 베기, 찌르기, 방어"를 차례로 쓰고, 끝나면 처음으로 돌아가 같은 순서를 되풀이합니다. 100번째 턴에 보스가 무엇을 하는지 알려면 패턴을 100칸짜리 배열로 늘려 적어야 할까요? 그럴 필요가 없습니다. 패턴은 4칸만 적어 두고, 턴 번호를 4로 나눈 **나머지**를 칸 번호로 쓰면 됩니다.

어떤 수를 4로 나눈 나머지는 0, 1, 2, 3 넷뿐이고, 수가 1씩 커지면 나머지도 0, 1, 2, 3, 0, 1, 2, 3으로 돕니다. 길이가 4인 배열의 칸 번호도 0부터 3까지이므로 나머지가 그대로 칸 번호가 됩니다.

| 턴 | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| 턴 `% 4` | 0 | 1 | 2 | 3 | 0 | 1 | 2 | 3 | 0 | 1 |
| 행동 | 베기 | 베기 | 찌르기 | 방어 | 베기 | 베기 | 찌르기 | 방어 | 베기 | 베기 |

아래를 실행해 표와 같은 순서로 행동이 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] pattern = { "베기", "베기", "찌르기", "방어" };

        for (int turn = 0; turn < 10; turn++)
        {
            int index = turn % pattern.Length;
            Console.WriteLine($"{turn}턴: {index}번 칸 {pattern[index]}");
        }
    }
}
```

**예상 출력**

```text
0턴: 0번 칸 베기
1턴: 1번 칸 베기
2턴: 2번 칸 찌르기
3턴: 3번 칸 방어
4턴: 0번 칸 베기
5턴: 1번 칸 베기
6턴: 2번 칸 찌르기
7턴: 3번 칸 방어
8턴: 0번 칸 베기
9턴: 1번 칸 베기
```

**코드 해석**
- `turn % pattern.Length`는 언제나 `0` 이상 `pattern.Length` 미만입니다. 그래서 `turn`이 아무리 커져도 배열 범위를 벗어나지 않습니다.
- 4를 직접 적지 않고 `pattern.Length`로 나눴습니다. 패턴에 행동을 하나 더 넣어도 이 줄은 고칠 필요가 없습니다.
- 턴을 1부터 센다면 1턴이 0번 칸이어야 하므로 `(turn - 1) % pattern.Length`로 씁니다. 0부터 세는지 1부터 세는지를 먼저 정하고 식을 씁니다.

패턴이 여러 개이고 길이가 서로 달라도 방법은 같습니다. 패턴마다 **자기 길이**로 나눈 나머지를 쓰면 됩니다. 보스가 위나 아래로 10번 공격한 기록이 있습니다. 자동 방패 A는 "위, 아래"를, 자동 방패 B는 "위, 위, 아래"를 되풀이해 막습니다. 방패가 막는 방향과 공격 방향이 같으면 막은 것입니다.

| 공격 번호 `i` | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|---|
| 공격 | 위 | 아래 | 아래 | 위 | 위 | 아래 | 위 | 위 | 아래 | 아래 |
| 방패 A, `i % 2`번 칸 | 위 | 아래 | 위 | 아래 | 위 | 아래 | 위 | 아래 | 위 | 아래 |
| 방패 B, `i % 3`번 칸 | 위 | 위 | 아래 | 위 | 위 | 아래 | 위 | 위 | 아래 | 위 |

아래를 실행해 표에서 공격과 같은 칸을 센 수가 그대로 나오는지 확인해 보세요. 배열을 메서드에 넘기는 방법은 C# Chapter 08-10에서 배웠습니다.

```csharp
using System;

class Program
{
    static int CountBlocks(string[] shield, string[] attacks)
    {
        int blocks = 0;

        for (int i = 0; i < attacks.Length; i++)
        {
            if (shield[i % shield.Length] == attacks[i])
            {
                blocks++;
            }
        }
        return blocks;
    }

    static void Main()
    {
        string[] attacks = { "위", "아래", "아래", "위", "위", "아래", "위", "위", "아래", "아래" };
        string[] shieldA = { "위", "아래" };
        string[] shieldB = { "위", "위", "아래" };

        Console.WriteLine($"방패 A가 막은 횟수: {CountBlocks(shieldA, attacks)}");
        Console.WriteLine($"방패 B가 막은 횟수: {CountBlocks(shieldB, attacks)}");
    }
}
```

**예상 출력**

```text
방패 A가 막은 횟수: 6
방패 B가 막은 횟수: 8
```

**코드 해석**
- `for`는 공격 기록의 길이만큼 돕니다. 기록은 `attacks[i]`로 그대로 읽고, 방패만 `shield[i % shield.Length]`로 돌려 읽습니다.
- `CountBlocks`는 방패의 길이를 `shield.Length`로 알아냅니다. 그래서 길이가 2인 방패 A와 길이가 3인 방패 B를 같은 메서드로 셉니다.
- 방패 A는 0, 1, 4, 5, 6, 9번 공격을 막아 6번이고, 방패 B는 1번과 9번만 놓쳐 8번입니다.

### 03-10 올림 나눗셈

가방 한 쪽에 아이템이 12칸 들어갑니다. 아이템이 25개이면 가방은 몇 쪽이 필요할까요? `25 / 12`는 정수 나눗셈이라 `2`입니다. 하지만 2쪽에는 24개만 들어가고 1개가 남으므로 3쪽이 필요합니다. 이렇게 "나누어 떨어지지 않으면 하나 더"가 필요한 계산을 **올림 나눗셈**이라고 합니다. 몬스터를 몇 번 때려야 쓰러지는지, 병사 37명을 4명씩 태우면 수레가 몇 대 필요한지도 같은 계산입니다.

나머지가 있는지 `if`로 물어 1을 더해도 되지만, 식 하나로 쓰는 방법이 있습니다. 나누는 수를 `b`라고 할 때 나누기 전에 `b - 1`을 먼저 더합니다.

```text
올림 나눗셈 = (a + b - 1) / b
```

`b - 1`은 "하나만 더 있으면 한 묶음이 되는 양"입니다. `a`가 나누어 떨어지는 수이면 `b - 1`을 더해도 다음 묶음에 못 미쳐 몫이 그대로입니다. `a`에 남는 것이 하나라도 있으면 `b - 1`을 더한 순간 다음 묶음을 채워 몫이 1 커집니다.

| 아이템 `a` | `a / 12` | 남는 아이템 | `a + 11` | `(a + 11) / 12` |
|---|---|---|---|---|
| 24 | 2 | 0 | 35 | 2 |
| 25 | 2 | 1 | 36 | 3 |
| 35 | 2 | 11 | 46 | 3 |
| 36 | 3 | 0 | 47 | 3 |
| 37 | 3 | 1 | 48 | 4 |

아래를 실행해 표의 마지막 칸과 같은 값이 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int CeilDiv(int a, int b)
    {
        return (a + b - 1) / b;
    }

    static void Main()
    {
        int[] counts = { 24, 25, 35, 36, 37 };

        foreach (int count in counts)
        {
            Console.WriteLine($"아이템 {count}개: 버림 {count / 12}쪽, 올림 {CeilDiv(count, 12)}쪽");
        }

        Console.WriteLine($"체력 100, 공격력 30: {CeilDiv(100, 30)}번");
        Console.WriteLine($"체력 90, 공격력 30: {CeilDiv(90, 30)}번");
    }
}
```

**예상 출력**

```text
아이템 24개: 버림 2쪽, 올림 2쪽
아이템 25개: 버림 2쪽, 올림 3쪽
아이템 35개: 버림 2쪽, 올림 3쪽
아이템 36개: 버림 3쪽, 올림 3쪽
아이템 37개: 버림 3쪽, 올림 4쪽
체력 100, 공격력 30: 4번
체력 90, 공격력 30: 3번
```

**코드 해석**
- `CeilDiv(25, 12)`는 `(25 + 11) / 12`, 곧 `36 / 12`로 3입니다. `CeilDiv(24, 12)`는 `35 / 12`로 2입니다.
- 체력 100인 몬스터는 30씩 세 번 때려도 10이 남으므로 4번, 체력 90이면 딱 3번입니다.
- 이 식은 `a`가 0 이상이고 `b`가 1 이상일 때 맞습니다. 개수나 횟수를 셀 때 쓰는 식입니다.
- C# Chapter 03-16의 `Math.Ceiling`으로도 올림을 할 수 있지만, 그러려면 정수를 실수로 바꿔 나눠야 합니다. 정수끼리만 계산하면 실수 오차를 걱정할 일이 없습니다.

### 03-11 `int` 범위를 넘을 때 `long`

`int`가 담을 수 있는 가장 큰 값은 2,147,483,647, 약 21억입니다. 이 값을 넘으면 오류 없이 엉뚱한 수로 바뀐다는 것을 C# Chapter 03-15에서 **오버플로**로 배웠습니다. 값 하나하나는 작아도 **곱하거나 여러 번 더하면** 21억을 쉽게 넘습니다. 가로 5만 칸, 세로 5만 칸인 맵의 칸 수는 25억입니다.

이럴 때는 약 922경까지 담는 `long`을 씁니다. `long`은 C# Chapter 02-5에서 배웠습니다. 그런데 결과를 `long` 변수에 받는 것만으로는 부족합니다. `int`와 `int`를 곱하면 곱셈 자체가 `int`로 계산되어, `long` 변수에 담기기 전에 이미 값이 틀어집니다. 곱하기 전에 한쪽을 `(long)`으로 바꿔야 곱셈이 `long`으로 계산됩니다. `(long)`처럼 괄호 안에 자료형을 적어 바꾸는 캐스트는 C# Chapter 03-13에서 배웠습니다.

아래를 실행해 세 줄 가운데 마지막 줄만 25억이 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int width = 50000;
        int height = 50000;

        int wrong = width * height;
        long stillWrong = width * height;
        long right = (long)width * height;

        Console.WriteLine($"int에 담기: {wrong}");
        Console.WriteLine($"long에 담기만 하기: {stillWrong}");
        Console.WriteLine($"곱하기 전에 long으로: {right}");
    }
}
```

**예상 출력**

```text
int에 담기: -1794967296
long에 담기만 하기: -1794967296
곱하기 전에 long으로: 2500000000
```

**코드 해석**
- `width * height`는 두 쪽이 모두 `int`라서 `int`로 계산됩니다. 25억은 `int`에 담기지 않아 `-1794967296`이 됩니다.
- `long stillWrong = width * height`는 이미 틀어진 `int` 값을 `long` 변수에 옮겨 담을 뿐입니다.
- `(long)width * height`는 `width`를 먼저 `long`으로 바꿉니다. 한쪽이 `long`이면 곱셈이 `long`으로 계산되어 25억이 그대로 나옵니다.

여러 번 더할 때도 같습니다. 합계를 담는 변수를 처음부터 `long`으로 만듭니다. 매일 3,000만 골드를 100일 동안 모으면 30억입니다. 03-4의 `i * i <= n`도 `n`이 21억에 가까우면 `i * i`가 넘칩니다. 아래를 실행해 `int`로 계산한 줄만 음수가 되는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int intTotal = 0;
        long longTotal = 0;

        for (int day = 1; day <= 100; day++)
        {
            intTotal += 30000000;
            longTotal += 30000000;
        }

        Console.WriteLine($"int 합계: {intTotal}");
        Console.WriteLine($"long 합계: {longTotal}");

        int i = 46341;
        Console.WriteLine($"i * i: {i * i}");
        Console.WriteLine($"(long)i * i: {(long)i * i}");
    }
}
```

**예상 출력**

```text
int 합계: -1294967296
long 합계: 3000000000
i * i: -2147479015
(long)i * i: 2147488281
```

**코드 해석**
- `intTotal`은 72일째에 21억을 넘어 음수로 바뀌고, 100일 뒤에는 `-1294967296`이 됩니다. `longTotal`은 30억을 그대로 담습니다.
- 46341을 두 번 곱하면 2,147,488,281로 `int`의 최댓값을 넘습니다. 그래서 `i * i`는 음수가 됩니다.
- 03-4의 반복 조건을 `i * i <= n`으로 두면, 음수가 된 `i * i`가 `n`보다 작아 멈춰야 할 곳에서 반복이 멈추지 않습니다. `(long)i * i <= n`으로 쓰면 `n`이 `int`의 최댓값이어도 안전합니다.

코드를 쓰기 전에 값이 가장 클 때를 어림해 봅니다. 두 수의 곱, 넓이, 긴 시간 동안의 합계처럼 21억을 넘을 수 있는 값은 변수, 계산, 메서드의 반환형을 모두 `long`으로 맞춥니다.

### 03-12 돌려도 되는 물건은 긴 변과 짧은 변으로 정리하기

방패 보관함의 칸은 가로 8, 세로 5입니다. 가로 3, 세로 7인 방패는 그대로는 세로가 넘치지만, 눕히면 가로 7, 세로 3이 되어 들어갑니다. 물건을 돌려도 된다면 "가로"와 "세로"라는 이름은 의미가 없습니다. 돌려도 바뀌지 않는 것은 **긴 변**과 **짧은 변**입니다.

그래서 비교하기 전에 두 값을 긴 변과 짧은 변으로 정리합니다. 긴 변은 `Math.Max(가로, 세로)`, 짧은 변은 `Math.Min(가로, 세로)`입니다. 방패의 긴 변이 칸의 긴 변 이하이고 짧은 변이 칸의 짧은 변 이하이면 들어갑니다. 반대로 방패의 긴 변이 칸의 긴 변보다 길면 어느 쪽으로 돌려도 들어가지 않습니다. `Math.Max`와 `Math.Min`은 C# Chapter 03-16에서 배웠습니다.

| 방패 | 긴 변 | 짧은 변 | 가로 8, 세로 5 칸에 |
|---|---|---|---|
| 3 x 7 | 7 | 3 | 들어감 |
| 6 x 4 | 6 | 4 | 들어감 |
| 9 x 2 | 9 | 2 | 긴 변이 넘침 |
| 5 x 5 | 5 | 5 | 들어감 |

방패 여러 개의 크기는 한 줄이 방패 하나인 2차원 배열에 담습니다. 아래를 실행해 표와 같은 판정이 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[,] shields = { { 3, 7 }, { 6, 4 }, { 9, 2 }, { 5, 5 } };
        int slotLong = 8;
        int slotShort = 5;
        int longest = 0;

        for (int i = 0; i < shields.GetLength(0); i++)
        {
            int big = Math.Max(shields[i, 0], shields[i, 1]);
            int small = Math.Min(shields[i, 0], shields[i, 1]);
            bool fits = big <= slotLong && small <= slotShort;

            Console.WriteLine($"{shields[i, 0]} x {shields[i, 1]}: 긴 변 {big}, 짧은 변 {small}, 들어감 {fits}");
            longest = Math.Max(longest, big);
        }

        Console.WriteLine($"가장 긴 변: {longest}");
    }
}
```

**예상 출력**

```text
3 x 7: 긴 변 7, 짧은 변 3, 들어감 True
6 x 4: 긴 변 6, 짧은 변 4, 들어감 True
9 x 2: 긴 변 9, 짧은 변 2, 들어감 False
5 x 5: 긴 변 5, 짧은 변 5, 들어감 True
가장 긴 변: 9
```

**코드 해석**
- `shields.GetLength(0)`은 줄 수, 곧 방패의 개수 4입니다. `shields[i, 0]`이 `i`번 방패의 가로, `shields[i, 1]`이 세로입니다.
- `big`과 `small`로 정리하고 나면 3 x 7 방패와 7 x 3 방패가 같은 값이 됩니다. 그래서 돌린 경우를 따로 검사하지 않습니다.
- `longest = Math.Max(longest, big)`은 지금까지의 최댓값과 이번 값을 견주어 큰 쪽을 남깁니다. Chapter 01-6의 최댓값 찾기를 `if` 없이 한 줄로 쓴 것입니다.
- 모든 방패가 들어가는 칸을 새로 만든다면 칸의 긴 변은 9 이상이어야 한다는 것을 `longest`가 알려 줍니다.

> **Unity에서는** `%`를 그대로 씁니다. `Time.frameCount % 60 == 0`처럼 "60프레임마다 한 번" 같은 규칙을 만들고, 체스판 무늬 바닥을 `(x + y) % 2`로 칠합니다. 2진수는 Unity의 **LayerMask**에서 만납니다. Inspector에서 여러 레이어를 체크하면, 레이어마다 2진수 한 자리를 켜고 끈 정수 하나로 저장됩니다. 최대공약수·최소공배수 메서드는 Unity에 따로 없어서 이 장처럼 직접 만들어 씁니다.

### 03-13 프로그래머스에서 풀어 보기

- [최소직사각형](https://school.programmers.co.kr/learn/courses/30/lessons/86491): 03-12처럼 물건마다 긴 변과 짧은 변으로 정리하고 `Math.Max`로 최댓값을 남깁니다.
- [모의고사](https://school.programmers.co.kr/learn/courses/30/lessons/42840): 03-9처럼 길이가 다른 패턴을 `i % 길이`로 읽어 맞은 수를 셉니다.
- [카펫](https://school.programmers.co.kr/learn/courses/30/lessons/42842): 03-4처럼 전체 칸 수의 약수 짝을 하나씩 꺼내 조건에 맞는 가로와 세로를 찾습니다.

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

약수가 1과 자기 자신 둘뿐인 수를 **소수**라고 합니다. 2부터 50까지의 소수를 아래 두 방법으로 구해 한 줄씩 출력하세요. 두 줄이 같아야 합니다.

- **하나씩 검사하기**: `static bool IsPrime(int n)`을 만들어 수마다 소수인지 묻습니다. 03-4처럼 `i * i <= n`까지만 검사하고, 2 이상에서 나누어 떨어지는 수가 하나라도 있으면 소수가 아닙니다.
- **에라토스테네스의 체**: 2부터 50까지 늘어놓고, 아직 지워지지 않은 가장 작은 수를 소수로 남긴 뒤 그 수의 배수를 모두 지웁니다. 이 일을 되풀이하면 끝까지 남은 수가 소수입니다. `bool[] crossed = new bool[51]`로 수마다 지웠는지 표시합니다. 배수는 `i * i`부터 지우고, 바깥 반복은 `i * i <= 50`인 동안만 돕니다.

```text
2 3 5 7 11 13 17 19 23 29 31 37 41 43 47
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
        int max = 50;

        for (int n = 2; n <= max; n++)
        {
            if (IsPrime(n))
            {
                Console.Write(n + " ");
            }
        }
        Console.WriteLine();

        bool[] crossed = new bool[max + 1];

        for (int i = 2; i * i <= max; i++)
        {
            if (!crossed[i])
            {
                for (int j = i * i; j <= max; j += i)
                {
                    crossed[j] = true;
                }
            }
        }

        for (int n = 2; n <= max; n++)
        {
            if (!crossed[n])
            {
                Console.Write(n + " ");
            }
        }
        Console.WriteLine();
    }
}
```

- `IsPrime`은 나누어 떨어지는 `i`를 찾는 순간 `return false`로 끝내고, 반복을 끝까지 지나면 소수이므로 `return true`입니다.
- `new bool[max + 1]`은 0번부터 50번까지 51칸이고, 처음에는 모두 `false`입니다. 칸 번호를 수 그대로 쓰려고 한 칸을 더 만듭니다.
- 차례가 왔을 때 `crossed[i]`가 아직 `false`이면 `i`는 더 작은 어떤 수의 배수도 아니므로 소수입니다. 이미 지워진 수는 배수를 지울 필요가 없습니다. 4의 배수는 2의 배수를 지울 때 함께 지워졌습니다.
- 배수를 `i * i`부터 지우는 까닭은 그보다 작은 배수가 이미 지워졌기 때문입니다. 7이면 14, 21, 28, 35, 42는 `7 × 2`, `7 × 3`, `7 × 4`, `7 × 5`, `7 × 6`이라 2, 3, 5를 처리할 때 지워졌고, 49부터 지우면 됩니다.
- 바깥 반복을 `i * i <= max`에서 멈추는 까닭은 03-4와 같습니다. 50 이하에서 소수가 아닌 수는 √50, 약 7.07 이하의 약수를 반드시 하나 가집니다. 그래서 2, 3, 5, 7의 배수만 지우면 남은 수는 모두 소수입니다.
- 수 하나가 소수인지만 물을 때는 `IsPrime`으로 충분합니다. 어느 범위의 소수를 모두 구할 때는 체가 유리합니다. 수마다 나눗셈을 되풀이하지 않고 배수 칸에 표시만 하기 때문입니다.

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

`Lcm`은 03-6처럼 `a / Gcd(a, b) * b` 순서로 계산합니다. 마지막 줄은 `ToBinary`의 결과를 `Convert.ToString`과 비교하기 위한 출력입니다.

</details>

### 4. 타일 48장으로 만드는 직사각형

정사각형 타일 48장을 남김없이 써서 직사각형 바닥을 깝니다. 가로가 세로보다 길거나 같은 모든 경우를 세로가 짧은 것부터 출력하고, 둘레가 가장 짧은 경우를 마지막에 출력하세요. 03-4처럼 `i * i <= n`까지만 검사하면 약수 `i`가 세로, 짝 `n / i`가 가로입니다. 둘레는 `(가로 + 세로) * 2`입니다.

```text
48 x 1 둘레 98
24 x 2 둘레 52
16 x 3 둘레 38
12 x 4 둘레 32
8 x 6 둘레 28
둘레가 가장 짧은 바닥: 8 x 6
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 48;
        int bestWidth = n;
        int bestHeight = 1;

        for (int i = 1; i * i <= n; i++)
        {
            if (n % i != 0)
            {
                continue;
            }

            int height = i;
            int width = n / i;
            int around = (width + height) * 2;
            Console.WriteLine($"{width} x {height} 둘레 {around}");

            if (around < (bestWidth + bestHeight) * 2)
            {
                bestWidth = width;
                bestHeight = height;
            }
        }

        Console.WriteLine($"둘레가 가장 짧은 바닥: {bestWidth} x {bestHeight}");
    }
}
```

`i`가 √n 이하이므로 `i`는 언제나 짝 `n / i`보다 작거나 같습니다. 그래서 `i`를 세로로, `n / i`를 가로로 두면 가로가 세로보다 길거나 같은 경우만 한 번씩 나옵니다. 약수 짝을 꺼낼 때마다 둘레를 계산해 지금까지의 가장 짧은 둘레와 견줍니다.

</details>

### 5. 가장 많이 막은 방패

보스가 `위, 아래, 아래, 위, 위, 아래, 위, 아래` 순서로 8번 공격했습니다. 방패 A는 `위, 아래`, 방패 B는 `위, 위, 아래`, 방패 C는 `아래, 위`를 되풀이해 막습니다. 03-9의 `CountBlocks`로 방패마다 막은 횟수를 출력하고, 가장 많이 막은 방패의 이름을 모두 출력하세요. 횟수가 같은 방패가 여럿이면 A, B, C 순서로 모두 나와야 합니다.

```text
방패 A: 6
방패 B: 6
방패 C: 2
가장 많이 막은 방패: A B
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int CountBlocks(string[] shield, string[] attacks)
    {
        int blocks = 0;

        for (int i = 0; i < attacks.Length; i++)
        {
            if (shield[i % shield.Length] == attacks[i])
            {
                blocks++;
            }
        }
        return blocks;
    }

    static void Main()
    {
        string[] attacks = { "위", "아래", "아래", "위", "위", "아래", "위", "아래" };
        string[] shieldA = { "위", "아래" };
        string[] shieldB = { "위", "위", "아래" };
        string[] shieldC = { "아래", "위" };

        string[] names = { "A", "B", "C" };
        int[] scores = new int[3];
        scores[0] = CountBlocks(shieldA, attacks);
        scores[1] = CountBlocks(shieldB, attacks);
        scores[2] = CountBlocks(shieldC, attacks);

        int best = 0;
        for (int i = 0; i < scores.Length; i++)
        {
            Console.WriteLine($"방패 {names[i]}: {scores[i]}");
            best = Math.Max(best, scores[i]);
        }

        Console.Write("가장 많이 막은 방패:");
        for (int i = 0; i < scores.Length; i++)
        {
            if (scores[i] == best)
            {
                Console.Write(" " + names[i]);
            }
        }
        Console.WriteLine();
    }
}
```

최댓값을 먼저 구한 다음, 배열을 처음부터 다시 돌며 점수가 최댓값과 **같은** 칸을 모두 출력합니다. 최댓값을 구하면서 이름 하나만 기억해 두면 점수가 같은 방패를 놓칩니다.

</details>

---

[<< 이전 문서](./02-time-complexity.md) / [다음 문서 >>](./04-grid-map.md)

[상위 문서로 돌아가기](./README.md)

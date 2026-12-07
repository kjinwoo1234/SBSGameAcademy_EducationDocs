# Chapter 04 연산자

## 학습 목표

- 산술, 대입, 복합 대입, 증감 연산자로 값을 계산하고 바꿀 수 있다.
- 정수 나눗셈과 실수 나눗셈의 차이를 설명하고 캐스트로 고칠 수 있다.
- 비교 연산자와 논리 연산자로 `bool` 값을 만들 수 있다.
- 단락 평가가 무엇인지 실행 결과로 설명할 수 있다.
- 암시적 변환과 명시적 변환을 구분하고 `Convert`를 쓸 수 있다.
- 연산자 우선순위를 알고 괄호로 순서를 정할 수 있다.
- `Math`의 기본 메서드를 쓸 수 있다.

## 본문

### 04-1 연산자와 피연산자

게임은 끊임없이 계산합니다. 공격력에서 방어력을 빼 피해를 구하고, 체력에서 피해를 깎고, 체력이 0보다 큰지 확인합니다. 이런 계산을 코드로 적을 때 쓰는 기호가 연산자입니다.

- **연산자**: `+`, `-`, `*`처럼 값을 가지고 계산하는 기호입니다.
- **피연산자**: 연산자가 계산에 쓰는 값입니다. 숫자 리터럴일 수도 있고 변수일 수도 있습니다.
- **식**: 연산자와 피연산자를 이어 적어 값 하나를 만들어 내는 코드 조각입니다. `atk * 2`도 식이고, `30` 하나도 식입니다.

`atk * 2`를 나누어 보면 다음과 같습니다.

```text
   atk      *      2
   ───     ───    ───
 피연산자  연산자  피연산자
```

대부분의 연산자는 `atk * 2`처럼 피연산자 두 개를 양옆에 둡니다. `-5`의 `-`처럼 피연산자 하나 앞에 붙는 연산자도 있습니다.

연산자는 하는 일에 따라 다섯 종류로 나뉩니다.

| 종류 | 연산자 | 만들어 내는 값 | 다루는 절 |
|---|---|---|---|
| 산술 연산자 | `+` `-` `*` `/` `%` | 숫자 | 04-2\~04-5 |
| 대입·복합 대입 연산자 | `=` `+=` `-=` `*=` `/=` `%=` | 변수에 값을 저장 | 04-6 |
| 증감 연산자 | `++` `--` | 변수를 1 늘리거나 줄임 | 04-7 |
| 비교 연산자 | `==` `!=` `<` `>` `<=` `>=` | `bool` | 04-8 |
| 논리 연산자 | `&&` `\|\|` `!` | `bool` | 04-9, 04-10 |

연산자가 계산한 값은 새로 만들어진 값입니다. 피연산자로 쓴 변수는 바뀌지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int atk = 30;

        Console.WriteLine(atk * 2);
        Console.WriteLine(atk);
        Console.WriteLine(-atk);
        Console.WriteLine(atk);
    }
}
```

**실행 결과**

```text
60
30
-30
30
```

- `atk * 2`는 60을 만들었지만 `atk`는 여전히 30입니다. 계산 결과는 출력하고 나면 사라집니다.
- `-atk`는 피연산자가 하나인 연산자입니다. 부호를 바꾼 -30을 만들 뿐, `atk`는 그대로입니다.
- 변수에 든 값을 바꾸려면 계산 결과를 변수에 다시 넣어야 합니다. 이 일을 하는 대입 연산자는 04-6에서 다룹니다.

### 04-2 산술 연산자 `+ - *`

**산술 연산자**는 숫자를 계산하는 연산자입니다. 다섯 개가 있습니다.

| 연산자 | 뜻 | 예 | 결과 |
|---|---|---|---|
| `+` | 더하기 | `30 + 12` | `42` |
| `-` | 빼기 | `30 - 12` | `18` |
| `*` | 곱하기 | `30 * 12` | `360` |
| `/` | 나누기 | `30 / 12` | `2` |
| `%` | 나머지 | `30 % 12` | `6` |

곱하기는 수학의 `×` 대신 `*`를 씁니다. 키보드에 `×`가 없기 때문입니다. `/`와 `%`는 정수에서 수학과 다르게 움직이므로 04-3과 04-4에서 따로 봅니다. 여기서는 `+`, `-`, `*`를 씁니다.

용사의 공격력 `atk`와 슬라임의 방어력 `def`로 계산해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int atk = 30;
        int def = 12;
        double speed = 1.5;

        Console.WriteLine($"atk + def = {atk + def}");
        Console.WriteLine($"atk - def = {atk - def}");
        Console.WriteLine($"def - atk = {def - atk}");
        Console.WriteLine($"atk * def = {atk * def}");
        Console.WriteLine($"atk * 2 - def = {atk * 2 - def}");
        Console.WriteLine($"speed * 3 = {speed * 3}");
    }
}
```

**실행 결과**

```text
atk + def = 42
atk - def = 18
def - atk = -18
atk * def = 360
atk * 2 - def = 48
speed * 3 = 4.5
```

- `{ }` 안에는 변수뿐 아니라 식도 적을 수 있습니다. 식을 계산한 값이 그 자리에 들어갑니다.
- `def - atk`처럼 작은 수에서 큰 수를 빼면 음수가 나옵니다.
- `atk * 2 - def`는 곱하기를 먼저 해서 `60 - 12`가 되므로 48입니다. 계산 순서는 04-11에서 정리합니다.
- `double` 값도 같은 연산자로 계산합니다. `1.5 * 3`은 4.5입니다.

`+`는 문자열과 함께 쓰면 Chapter 02의 문자열 연결이 됩니다. `"HP: " + 30`은 덧셈이 아니라 `"HP: 30"`이라는 문자열을 만듭니다. 피연산자의 타입이 연산자가 하는 일을 정합니다.

### 04-3 나눗셈 `/`

`/`는 피연산자의 타입에 따라 다르게 계산합니다.

- **정수 나눗셈**: 피연산자가 둘 다 정수이면 결과도 정수입니다. 소수점 아래는 버립니다. `7 / 2`는 3.5가 아니라 3입니다.
- **실수 나눗셈**: 피연산자 중 하나라도 실수이면 결과는 실수입니다. `7 / 2.0`은 3.5입니다.

정수 나눗셈이 소수점을 버리는 이유는 `int`가 정수만 담는 타입이기 때문입니다. 정수끼리 계산한 결과도 `int`이므로 3.5를 담을 수 없고, 소수점 아래를 잘라 3을 만듭니다.

변수끼리 나눌 때 실수 나눗셈을 하려면 한쪽을 실수로 바꿔야 합니다. 값 앞에 괄호로 타입 이름을 적으면 그 값을 그 타입으로 바꿉니다. 이것을 **캐스트**라고 합니다. `(double)a`는 `a`의 값을 `double`로 바꾼 값입니다. 캐스트는 04-13에서 자세히 다룹니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = 7;
        int b = 2;

        Console.WriteLine($"7 / 2 = {7 / 2}");
        Console.WriteLine($"7 / 2.0 = {7 / 2.0}");
        Console.WriteLine($"-7 / 2 = {-7 / 2}");
        Console.WriteLine($"a / b = {a / b}");
        Console.WriteLine($"(double)a / b = {(double)a / b}");
        Console.WriteLine($"(double)(a / b) = {(double)(a / b)}");
    }
}
```

**실행 결과**

```text
7 / 2 = 3
7 / 2.0 = 3.5
-7 / 2 = -3
a / b = 3
(double)a / b = 3.5
(double)(a / b) = 3
```

- `7 / 2`는 정수끼리라 3, `7 / 2.0`은 한쪽이 실수라 3.5입니다.
- `-7 / 2`는 -3.5의 소수점 아래를 버린 -3입니다. 정수 나눗셈은 0 쪽으로 버립니다.
- `(double)a / b`는 `a`를 7.0으로 바꾼 뒤 나누므로 실수 나눗셈입니다.
- `(double)(a / b)`는 괄호 안의 `a / b`를 먼저 계산합니다. 이미 3이 된 값을 `double`로 바꾸므로 3.0이 되고, `double` 3.0은 `3`으로 출력됩니다.

두 캐스트가 계산되는 순서를 비교하면 다음과 같습니다.

```text
(double)a / b            (double)(a / b)
  ① a → 7.0                ① a / b → 3   (정수 나눗셈)
  ② 7.0 / 2 → 3.5          ② 3 → 3.0
  결과 3.5                  결과 3
```

**평균 구하기**

세 과목 점수의 평균은 정수 나눗셈 때문에 틀린 값이 가장 자주 나오는 곳입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int kor = 90;
        int eng = 85;
        int sci = 78;
        int sum = kor + eng + sci;

        Console.WriteLine($"합계: {sum}");
        Console.WriteLine($"sum / 3: {sum / 3}");
        Console.WriteLine($"(double)(sum / 3): {(double)(sum / 3)}");
        Console.WriteLine($"(double)sum / 3: {(double)sum / 3}");
        Console.WriteLine($"sum / 3.0: {sum / 3.0}");

        double average = (double)sum / 3;
        Console.WriteLine($"평균: {average:F2}");
    }
}
```

**실행 결과**

```text
합계: 253
sum / 3: 84
(double)(sum / 3): 84
(double)sum / 3: 84.33333333333333
sum / 3.0: 84.33333333333333
평균: 84.33
```

- 253을 3으로 나눈 진짜 평균은 84.333...입니다. `sum / 3`은 정수 나눗셈이라 84가 나옵니다. 빌드 오류도 경고도 없이 틀린 값이 나오므로 눈치채기 어렵습니다.
- `(double)(sum / 3)`도 84입니다. 나눈 뒤에 바꾸면 늦습니다.
- 나누기 전에 한쪽을 실수로 만들면 바른 값이 나옵니다. `(double)sum / 3`과 `sum / 3.0` 둘 다 됩니다.
- 결과를 `double` 변수에 담고 Chapter 02의 `{average:F2}`로 소수점 둘째 자리까지 출력했습니다.

### 04-4 나머지 `%`

`%`는 나눗셈의 **나머지**를 구하는 연산자입니다. 퍼센트 기호이지만 퍼센트와는 관계가 없습니다. `7 % 2`는 7을 2로 나눈 나머지 1입니다.

```text
7 = 2 × 3 + 1         7 / 2 → 3 (몫)      7 % 2 → 1 (나머지)
125 = 60 × 2 + 5      125 / 60 → 2        125 % 60 → 5
```

정수 나눗셈 `/`로 몫을, `%`로 나머지를 구하면 함께 쓸 일이 많습니다.

- **짝수와 홀수**: 2로 나눈 나머지가 0이면 짝수입니다.
- **배수**: `n % 3`이 0이면 `n`은 3의 배수입니다.
- **단위 나누기**: 125초는 `125 / 60`분 `125 % 60`초, 곧 2분 5초입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 17;
        int totalSeconds = 125;
        int minutes = totalSeconds / 60;
        int seconds = totalSeconds % 60;

        Console.WriteLine($"7 % 2 = {7 % 2}");
        Console.WriteLine($"8 % 2 = {8 % 2}");
        Console.WriteLine($"{n} % 2 = {n % 2}");
        Console.WriteLine($"{n}은 짝수인가: {n % 2 == 0}");
        Console.WriteLine($"{totalSeconds}초 = {minutes}분 {seconds}초");
    }
}
```

**실행 결과**

```text
7 % 2 = 1
8 % 2 = 0
17 % 2 = 1
17은 짝수인가: False
125초 = 2분 5초
```

- 8을 2로 나누면 나머지가 0이고, 17을 2로 나누면 나머지가 1입니다.
- `n % 2 == 0`의 `==`는 두 값이 같은지 묻는 연산자입니다. 나머지 1이 0과 같지 않으므로 `False`가 나왔습니다. `==`는 04-8에서 다룹니다.
- `/`로 분을, `%`로 남은 초를 구해 125초를 2분 5초로 바꿨습니다.

음수에 `%`를 쓰면 결과의 부호는 왼쪽 피연산자를 따릅니다. `-7 % 2`는 -1입니다. `%`는 실수에도 쓸 수 있어서 `7.5 % 2`는 1.5입니다.

### 04-5 0으로 나누기

수학에서 0으로 나누는 것은 정해져 있지 않습니다. C#은 타입에 따라 다르게 처리합니다.

먼저 `int`를 0으로 나눠 봅니다. 골드 100을 0명이 나눠 갖는 상황입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 100;
        int people = 0;

        Console.WriteLine("나눠 갖기 시작");
        Console.WriteLine(gold / people);
        Console.WriteLine("끝");
    }
}
```

**실행 결과**

```text
나눠 갖기 시작
Unhandled exception. System.DivideByZeroException: Attempted to divide by zero.
   at Program.Main() in ...\Program.cs:line 11
```

- 빌드는 성공했지만 실행 중 11번째 줄 `gold / people`에서 프로그램이 멈췄습니다. Chapter 03의 `FormatException`과 같은 **예외**입니다.
- `DivideByZeroException`은 "0으로 나누려 했다"는 예외이고, `Attempted to divide by zero.`가 그 설명입니다.
- `끝`은 출력되지 않았습니다. 예외가 난 줄 뒤의 문은 실행되지 않습니다.
- `%`도 나눗셈이므로 `gold % people`도 같은 예외를 냅니다.

`Console.WriteLine(100 / 0);`처럼 숫자를 직접 적으면 실행하기 전에 빌드 오류 `error CS0020: 상수 0으로 나누었습니다.`가 납니다. 컴파일러가 값을 미리 알 수 있기 때문입니다. 변수에 든 값은 실행해 봐야 알 수 있으므로 실행 중에 예외가 납니다.

이번에는 `double`을 0으로 나눠 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        double gold = 100.0;
        double people = 0.0;

        Console.WriteLine(gold / people);
        Console.WriteLine(-gold / people);
        Console.WriteLine(people / people);
        Console.WriteLine("끝");
    }
}
```

**실행 결과**

```text
∞
-∞
NaN
끝
```

- `double`을 0으로 나누면 예외가 나지 않고 무한대 `∞`가 나옵니다. 음수를 나누면 `-∞`입니다.
- 0.0을 0.0으로 나누면 `NaN`이 나옵니다. Not a Number, 곧 "숫자가 아님"이라는 뜻입니다.
- 프로그램이 멈추지 않으므로 `끝`까지 출력됩니다. 대신 `∞`나 `NaN`이 다음 계산으로 넘어가 엉뚱한 값을 만들 수 있습니다.

| 타입 | `0이 아닌 수 / 0` | `0 / 0` |
|---|---|---|
| `int` | `DivideByZeroException`으로 멈춤 | `DivideByZeroException`으로 멈춤 |
| `double` | `∞` 또는 `-∞` | `NaN` |

어느 쪽이든 나누는 값이 0이 아닌지 먼저 확인하는 것이 안전합니다. 확인하는 방법은 04-10에서 봅니다. 예외를 잡는 방법은 Chapter 14에서 다룹니다.

### 04-6 대입과 복합 대입

**대입 연산자** `=`는 오른쪽 값을 왼쪽 변수에 넣습니다. Chapter 02부터 써 온 `int hp = 100;`의 `=`가 이것입니다. 수학의 "같다"가 아니라 "넣어라"라는 뜻입니다.

대입은 항상 다음 순서로 실행됩니다.

1. 오른쪽 식을 계산합니다.
2. 계산한 값을 왼쪽 변수에 넣습니다. 변수에 있던 값은 사라집니다.

그래서 `hp = hp - 10;`처럼 같은 변수가 양쪽에 있어도 됩니다. 수학으로는 말이 안 되는 식이지만, C#에서는 "지금 `hp`에서 10을 뺀 값을 `hp`에 다시 넣어라"라는 뜻입니다.

```text
hp = hp - 10;        hp가 100일 때

① 오른쪽 계산: hp - 10 → 100 - 10 → 90
② 왼쪽에 넣기: hp ← 90
```

변수 자기 자신을 계산해 다시 넣는 일은 아주 많아서 줄여 쓰는 연산자가 있습니다. 이것을 **복합 대입 연산자**라고 합니다.

| 복합 대입 | 같은 뜻 | 하는 일 |
|---|---|---|
| `gold += 30;` | `gold = gold + 30;` | 30 늘림 |
| `gold -= 80;` | `gold = gold - 80;` | 80 줄임 |
| `gold *= 3;` | `gold = gold * 3;` | 3배 |
| `gold /= 7;` | `gold = gold / 7;` | 7로 나눔 |
| `gold %= 10;` | `gold = gold % 10;` | 10으로 나눈 나머지 |

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 100;
        Console.WriteLine($"처음: {gold}");

        gold = gold + 50;
        Console.WriteLine($"gold = gold + 50 뒤: {gold}");

        gold += 30;
        Console.WriteLine($"gold += 30 뒤: {gold}");

        gold -= 80;
        Console.WriteLine($"gold -= 80 뒤: {gold}");

        gold *= 3;
        Console.WriteLine($"gold *= 3 뒤: {gold}");

        gold /= 7;
        Console.WriteLine($"gold /= 7 뒤: {gold}");

        gold %= 10;
        Console.WriteLine($"gold %= 10 뒤: {gold}");
    }
}
```

**실행 결과**

```text
처음: 100
gold = gold + 50 뒤: 150
gold += 30 뒤: 180
gold -= 80 뒤: 100
gold *= 3 뒤: 300
gold /= 7 뒤: 42
gold %= 10 뒤: 2
```

문이 실행될 때마다 `gold`가 어떻게 바뀌는지 표로 따라가면 다음과 같습니다.

| 문 | 오른쪽 계산 | 실행 뒤 `gold` |
|---|---|---|
| `int gold = 100;` | | 100 |
| `gold = gold + 50;` | 100 + 50 | 150 |
| `gold += 30;` | 150 + 30 | 180 |
| `gold -= 80;` | 180 - 80 | 100 |
| `gold *= 3;` | 100 × 3 | 300 |
| `gold /= 7;` | 300 / 7 | 42 |
| `gold %= 10;` | 42 % 10 | 2 |

- 각 문은 바로 앞 문이 남긴 값을 가지고 계산합니다.
- `gold /= 7;`은 정수 나눗셈이라 42.857...이 아니라 42가 됩니다. 복합 대입도 04-3의 규칙을 그대로 따릅니다.

대입의 왼쪽에는 값을 넣을 수 있는 변수만 옵니다. `100 = gold;`라고 쓰면 `error CS0131: 할당식의 왼쪽은 변수, 속성 또는 인덱서여야 합니다.`가 납니다. 숫자 100에는 값을 넣을 수 없기 때문입니다.

### 04-7 증감 연산자

변수를 1 늘리거나 1 줄이는 일은 복합 대입보다도 더 자주 나옵니다. 처치한 몬스터 수 세기, 남은 포션 하나 쓰기가 그렇습니다. 이때 쓰는 연산자가 **증감 연산자**입니다.

| 연산자 | 같은 뜻 | 하는 일 |
|---|---|---|
| `count++;` | `count += 1;` | 1 늘림 |
| `count--;` | `count -= 1;` | 1 줄임 |

`++`와 `--`는 변수 앞에 붙일 수도 있고 뒤에 붙일 수도 있습니다.

- **후위**: `i++`. 식의 값은 늘리기 **전** 값이고, 그다음에 `i`를 늘립니다.
- **전위**: `++i`. `i`를 **먼저** 늘리고, 식의 값은 늘린 뒤의 값입니다.

`i++;`처럼 한 줄에 혼자 쓰면 두 가지는 차이가 없습니다. 둘 다 `i`가 1 늘어날 뿐입니다. 차이는 `int a = i++;`처럼 다른 식 안에서 쓸 때 드러납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int killCount = 0;
        killCount++;
        killCount++;
        Console.WriteLine($"killCount++ 두 번 뒤: {killCount}");

        int potion = 3;
        potion--;
        Console.WriteLine($"potion-- 한 번 뒤: {potion}");

        int i = 5;
        int a = i++;
        Console.WriteLine($"int a = i++; 뒤 a: {a}, i: {i}");

        int b = ++i;
        Console.WriteLine($"int b = ++i; 뒤 b: {b}, i: {i}");
    }
}
```

**실행 결과**

```text
killCount++ 두 번 뒤: 2
potion-- 한 번 뒤: 2
int a = i++; 뒤 a: 5, i: 6
int b = ++i; 뒤 b: 7, i: 7
```

`int a = i++;`과 `int b = ++i;`가 실행되는 순서는 다음과 같습니다.

| 문 | 실행 순서 | 실행 뒤 |
|---|---|---|
| `int i = 5;` | | `i` = 5 |
| `int a = i++;` | ① `i`의 지금 값 5를 꺼냄 ② `i`를 6으로 늘림 ③ 꺼낸 5를 `a`에 넣음 | `a` = 5, `i` = 6 |
| `int b = ++i;` | ① `i`를 7로 늘림 ② 늘린 값 7을 `b`에 넣음 | `b` = 7, `i` = 7 |

- 후위 `i++`를 대입하면 `a`에는 늘리기 전 값 5가 들어갑니다. `i`는 그래도 6으로 늘어났습니다.
- 전위 `++i`를 대입하면 `b`에는 늘린 뒤의 값 7이 들어갑니다.

한 줄에 대입과 증감을 섞으면 읽는 사람이 순서를 따져야 합니다. 이 과정의 코드는 `++`와 `--`를 `killCount++;`처럼 **혼자 한 줄**에만 씁니다. 늘린 값을 다른 변수에 넣고 싶으면 두 줄로 나눕니다.

```text
int a = i++;      →    int a = i;
                       i++;
```

`++`와 `--`는 반복문에서 회차를 셀 때 가장 많이 쓰입니다. 반복문은 Chapter 06에서 다룹니다.

### 04-8 비교 연산자

**비교 연산자**는 두 값을 비교해 결과를 `bool` 값 `true` 또는 `false`로 만듭니다. "체력이 0보다 큰가?", "레벨이 10 이상인가?"처럼 예 또는 아니요로 답하는 질문을 식으로 적는 것입니다.

| 연산자 | 뜻 | `atk`가 30, `def`가 20일 때 |
|---|---|---|
| `==` | 같다 | `atk == def` → `false` |
| `!=` | 같지 않다 | `atk != def` → `true` |
| `<` | 작다 | `atk < def` → `false` |
| `>` | 크다 | `atk > def` → `true` |
| `<=` | 작거나 같다 | `atk <= def` → `false` |
| `>=` | 크거나 같다 | `atk >= def` → `true` |

`<=`와 `>=`는 수학의 `≤`, `≥`입니다. 두 글자를 붙여 쓰고, 순서를 바꿔 `=<`로 쓰면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int atk = 30;
        int def = 20;

        Console.WriteLine($"atk == def : {atk == def}");
        Console.WriteLine($"atk != def : {atk != def}");
        Console.WriteLine($"atk < def  : {atk < def}");
        Console.WriteLine($"atk > def  : {atk > def}");
        Console.WriteLine($"atk <= 30  : {atk <= 30}");
        Console.WriteLine($"atk >= 31  : {atk >= 31}");

        string name = "Kim";
        bool sameName = name == "Kim";
        bool sameLower = name == "kim";
        bool sameAfterLower = name.ToLower() == "kim";
        Console.WriteLine($"name == \"Kim\" : {sameName}");
        Console.WriteLine($"name == \"kim\" : {sameLower}");
        Console.WriteLine($"name.ToLower() == \"kim\" : {sameAfterLower}");

        bool charLess = 'A' < 'B';
        Console.WriteLine($"'A' < 'B' : {charLess}");
    }
}
```

**실행 결과**

```text
atk == def : False
atk != def : True
atk < def  : False
atk > def  : True
atk <= 30  : True
atk >= 31  : False
name == "Kim" : True
name == "kim" : False
name.ToLower() == "kim" : True
'A' < 'B' : True
```

- 비교 결과는 `bool`입니다. 출력하면 `True`, `False`로 나옵니다. 코드에서는 소문자 `true`, `false`로 적습니다.
- `atk <= 30`은 30이 30과 같으므로 `True`입니다. `<=`는 "작거나 같다"입니다.
- 문자열도 `==`로 같은지 비교합니다. 글자가 하나도 빠짐없이 같아야 `True`이고, 대문자와 소문자는 다른 글자로 봅니다. 대소문자를 무시하려면 Chapter 03의 `ToLower`로 맞춘 뒤 비교합니다.
- 문자 `char`도 크기를 비교할 수 있습니다. 문자마다 번호가 정해져 있고 그 번호로 비교합니다. `'A'`는 65, `'B'`는 66이라 `'A' < 'B'`는 `True`입니다. 문자 번호는 04-13에서 봅니다.
- 문자열은 `==`와 `!=`만 쓸 수 있습니다. `"Kim" < "Lee"`처럼 `<`를 쓰면 빌드 오류 CS0019가 납니다.

**`=`와 `==`를 헷갈리는 실수**

`=`는 대입이고 `==`는 비교입니다. 체력이 꽉 찼는지 묻는다면서 `==` 대신 `=`를 쓰면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 100;
        bool isFull = hp = 100;
        Console.WriteLine(hp);
        Console.WriteLine(isFull);
    }
}
```

**빌드 오류**

```text
Program.cs(8,23): error CS0029: 암시적으로 'int' 형식을 'bool' 형식으로 변환할 수 없습니다.
```

- `hp = 100`은 "같은가?"가 아니라 "`hp`에 100을 넣어라"입니다. 대입식의 값은 넣은 값 100, 곧 `int`입니다.
- `int` 값 100을 `bool` 변수 `isFull`에 넣으려 했으므로 "`int`를 `bool`로 바꿀 수 없다"는 오류가 났습니다. 변환은 04-12에서 다룹니다.
- `bool isFull = hp == 100;`으로 고치면 `True`가 출력됩니다.

### 04-9 논리 연산자 `&&`, `||`, `!`

"체력이 남아 있고 무적 상태가 아니면 맞는다"처럼 조건 여러 개를 묶어야 할 때가 있습니다. **논리 연산자**는 `bool` 값을 묶거나 뒤집어 새 `bool` 값을 만듭니다.

| 연산자 | 이름 | 뜻 | 결과가 `true`인 경우 |
|---|---|---|---|
| `&&` | 그리고, AND | 둘 다 | 양쪽이 모두 `true`일 때만 |
| `\|\|` | 또는, OR | 하나라도 | 둘 중 하나라도 `true`일 때 |
| `!` | 아니다, NOT | 반대로 | 피연산자가 `false`일 때 |

`||`는 Enter 키 위에 있는 `\` 키를 Shift와 함께 두 번 눌러 적습니다. 한국어 키보드에서는 이 키에 원화 기호 `₩`가 적혀 있습니다.

가능한 경우를 모두 적은 표를 **진리표**라고 합니다.

| `a` | `b` | `a && b` | `a \|\| b` |
|---|---|---|---|
| `true` | `true` | `true` | `true` |
| `true` | `false` | `false` | `true` |
| `false` | `true` | `false` | `true` |
| `false` | `false` | `false` | `false` |

| `a` | `!a` |
|---|---|
| `true` | `false` |
| `false` | `true` |

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 50;
        bool isInvincible = false;
        bool canBeHit = hp > 0 && !isInvincible;
        Console.WriteLine($"맞을 수 있는가: {canBeHit}");

        int score = 85;
        double attendance = 0.75;
        bool pass = score >= 60 && attendance >= 0.8;
        bool retest = score < 60 || attendance < 0.8;
        Console.WriteLine($"합격: {pass}");
        Console.WriteLine($"재시험 대상: {retest}");
        Console.WriteLine($"합격이 아님: {!pass}");

        int level = 5;
        bool isBeginner = level >= 1 && level <= 10;
        Console.WriteLine($"초보 구간: {isBeginner}");
    }
}
```

**실행 결과**

```text
맞을 수 있는가: True
합격: False
재시험 대상: True
합격이 아님: True
초보 구간: True
```

- `hp > 0`은 `true`, `!isInvincible`은 `false`를 뒤집은 `true`입니다. 둘 다 `true`이므로 `canBeHit`는 `True`입니다.
- 합격 조건은 "점수 60 이상 **그리고** 출석률 0.8 이상"입니다. 점수는 넘었지만 출석률 0.75가 모자라 `&&`의 결과는 `False`입니다.
- 재시험 조건은 "점수 60 미만 **또는** 출석률 0.8 미만"입니다. 출석률 쪽이 `true`이므로 `||`의 결과는 `True`입니다.
- `!pass`는 `pass`를 뒤집은 값입니다.
- "레벨이 1 이상 10 이하"는 비교 두 개를 `&&`로 묶어 적습니다.

수학처럼 `1 <= level <= 10`이라고 쓰면 빌드 오류 CS0019가 납니다. 왼쪽의 `1 <= level`이 먼저 계산되어 `bool`이 되고, `bool`과 숫자 10은 크기를 비교할 수 없기 때문입니다. 범위는 항상 `level >= 1 && level <= 10`처럼 비교 두 개를 묶어 씁니다.

`bool` 값은 출력하거나 변수에 담는 것 말고도 쓸 곳이 많습니다. 조건에 따라 다른 문을 실행하는 `if`는 Chapter 05에서 다룹니다.

### 04-10 단락 평가

`&&`의 결과는 양쪽이 모두 `true`일 때만 `true`입니다. 그러면 왼쪽이 `false`인 순간 오른쪽을 보지 않아도 결과는 `false`로 정해집니다. 마찬가지로 `||`는 왼쪽이 `true`이면 오른쪽과 상관없이 `true`입니다.

C#의 `&&`와 `||`는 이럴 때 **오른쪽 식을 아예 계산하지 않습니다**. 왼쪽만 보고 결과가 정해지면 계산을 거기서 끊는다는 뜻으로 이것을 **단락 평가**라고 합니다.

| 식 | 왼쪽 값 | 오른쪽 계산 | 결과 |
|---|---|---|---|
| `왼쪽 && 오른쪽` | `false` | 하지 않음 | `false` |
| `왼쪽 && 오른쪽` | `true` | 함 | 오른쪽 값 |
| `왼쪽 \|\| 오른쪽` | `true` | 하지 않음 | `true` |
| `왼쪽 \|\| 오른쪽` | `false` | 함 | 오른쪽 값 |

단락 평가 덕분에 "앞의 조건이 맞을 때만 뒤를 계산하는" 안전한 식을 만들 수 있습니다. 04-5에서 본 0으로 나누기를 막아 봅니다. 골드를 사람 수로 나눈 몫이 10보다 큰지 확인하는데, 사람 수가 0일 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 100;
        int people = 0;

        bool enough = people != 0 && gold / people > 10;
        Console.WriteLine($"한 사람 몫이 10보다 큰가: {enough}");

        bool skip = people == 0 || gold / people < 10;
        Console.WriteLine($"나누지 않아도 되는가: {skip}");

        Console.WriteLine("끝");
    }
}
```

**실행 결과**

```text
한 사람 몫이 10보다 큰가: False
나누지 않아도 되는가: True
끝
```

- `people != 0`이 `false`이므로 `&&`의 오른쪽 `gold / people > 10`은 계산되지 않았습니다. 0으로 나누는 일이 일어나지 않아 프로그램이 멈추지 않았습니다.
- `people == 0`이 `true`이므로 `||`의 오른쪽 `gold / people < 10`도 계산되지 않았습니다.
- `끝`까지 출력되었습니다.

같은 조건을 순서만 바꿔 적어 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 100;
        int people = 0;

        bool enough = gold / people > 10 && people != 0;
        Console.WriteLine($"한 사람 몫이 10보다 큰가: {enough}");
    }
}
```

**실행 결과**

```text
Unhandled exception. System.DivideByZeroException: Attempted to divide by zero.
   at Program.Main() in ...\Program.cs:line 10
```

- 이번에는 왼쪽 `gold / people > 10`부터 계산합니다. 이 계산에서 0으로 나누게 되어 예외가 났습니다.
- `&&`와 `||`의 두 조건은 수학에서는 순서를 바꿔도 뜻이 같지만, 코드에서는 계산 순서가 달라집니다. **확인하는 조건을 왼쪽에, 그 확인이 있어야 안전한 계산을 오른쪽에** 둡니다.

```text
people != 0  &&  gold / people > 10
───────────      ──────────────────
 먼저 확인         확인이 통과했을 때만 계산
```

### 04-11 연산자 우선순위

식 하나에 연산자가 여러 개 있으면 어느 것을 먼저 계산할지 정해져 있어야 합니다. 이 순서를 **연산자 우선순위**라고 합니다. 수학에서 곱하기를 더하기보다 먼저 하는 것과 같은 규칙입니다.

| 순위 | 연산자 | 종류 |
|---|---|---|
| 1 (가장 먼저) | `( )` | 괄호 |
| 2 | `!` `-`(부호) `++` `--` `(int)` | 피연산자가 하나인 연산자, 캐스트 |
| 3 | `*` `/` `%` | 곱하기, 나누기, 나머지 |
| 4 | `+` `-` | 더하기, 빼기 |
| 5 | `<` `>` `<=` `>=` | 크기 비교 |
| 6 | `==` `!=` | 같음 비교 |
| 7 | `&&` | 그리고 |
| 8 | `\|\|` | 또는 |
| 9 (가장 나중) | `=` `+=` `-=` `*=` `/=` `%=` | 대입 |

순위가 같은 연산자가 이어지면 왼쪽부터 계산합니다. `10 - 4 - 3`은 `(10 - 4) - 3`이라 3입니다. 대입만은 예외로 오른쪽부터 계산합니다.

이 표 덕분에 `hp > 0 && !isInvincible`은 괄호 없이도 `(hp > 0) && (!isInvincible)`로 계산됩니다. 비교가 `&&`보다 먼저이고, `!`는 그보다 더 먼저이기 때문입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine($"2 + 3 * 4 = {2 + 3 * 4}");
        Console.WriteLine($"(2 + 3) * 4 = {(2 + 3) * 4}");
        Console.WriteLine($"10 - 4 - 3 = {10 - 4 - 3}");

        Console.WriteLine("합: " + 1 + 2);
        Console.WriteLine("합: " + (1 + 2));

        bool hasKey = true;
        bool isAdmin = false;
        int level = 3;
        bool canEnter1 = hasKey || isAdmin && level >= 10;
        bool canEnter2 = (hasKey || isAdmin) && level >= 10;
        Console.WriteLine($"괄호 없음: {canEnter1}");
        Console.WriteLine($"괄호 있음: {canEnter2}");
    }
}
```

**실행 결과**

```text
2 + 3 * 4 = 14
(2 + 3) * 4 = 20
10 - 4 - 3 = 3
합: 12
합: 3
괄호 없음: True
괄호 있음: False
```

- `2 + 3 * 4`는 곱하기를 먼저 해서 `2 + 12`, 곧 14입니다. 더하기를 먼저 하려면 괄호를 씁니다.
- `"합: " + 1 + 2`는 같은 `+`가 이어지므로 왼쪽부터 계산합니다. `"합: " + 1`이 문자열 `"합: 1"`이 되고, 여기에 `2`를 이어 붙여 `"합: 12"`가 됩니다. 숫자를 먼저 더하려면 `(1 + 2)`로 묶습니다.
- `hasKey || isAdmin && level >= 10`에서 `&&`가 `||`보다 먼저입니다. 그래서 `hasKey || (isAdmin && level >= 10)`, 곧 `true || false`로 `True`입니다.
- "열쇠가 있거나 관리자이고, 게다가 레벨 10 이상"이 원래 뜻이었다면 `(hasKey || isAdmin) && level >= 10`으로 묶어야 합니다. 결과는 `False`로 달라집니다.

우선순위 표를 모두 외울 필요는 없습니다. **곱하기·나누기가 더하기·빼기보다 먼저**라는 것만 기억하고, 나머지는 괄호로 순서를 직접 적습니다. 괄호는 계산을 느리게 하지 않고, 읽는 사람이 순서를 따질 필요를 없애 줍니다. 특히 `&&`와 `||`가 한 식에 함께 나오면 항상 괄호로 묶습니다.

### 04-12 암시적 변환

**형 변환**은 값을 다른 타입의 값으로 바꾸는 일입니다. 형 변환에는 컴파일러가 알아서 하는 것과 코드에 직접 적어야 하는 것이 있습니다.

**암시적 변환**은 코드에 아무것도 적지 않아도 컴파일러가 알아서 하는 형 변환입니다. 값을 잃을 걱정이 없는 방향, 곧 작은 그릇에서 큰 그릇으로 옮길 때만 일어납니다.

```text
           암시적 변환은 이 방향으로만 저절로 일어난다
  int  ─────▶  long  ─────▶  float  ─────▶  double
  정수          큰 정수        실수           더 정밀한 실수
```

- `int`의 모든 값은 `long`에 들어갑니다. `long`이 더 넓은 범위를 담기 때문입니다.
- 정수는 실수 타입에 들어갑니다. 10은 10.0으로 담기면 됩니다.
- 반대 방향, 예를 들어 `double`을 `int`에 넣는 것은 3.7의 .7을 잃으므로 저절로 일어나지 않습니다. 이것은 04-13에서 다룹니다.

암시적 변환은 대입할 때와 계산할 때 일어납니다.

- **대입**: `double d = 10;`은 `int` 10이 `double` 10.0으로 바뀌어 들어갑니다.
- **계산**: 타입이 다른 두 값을 계산하면 작은 쪽이 큰 쪽 타입으로 바뀐 뒤 계산합니다. `int`와 `double`을 더하면 `int`가 `double`로 바뀌고, 결과도 `double`입니다. 04-3에서 `7 / 2.0`이 3.5가 된 이유가 이것입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = 10;
        long bigLevel = level;
        float floatLevel = level;
        double doubleLevel = level;
        Console.WriteLine($"long: {bigLevel}, float: {floatLevel}, double: {doubleLevel}");
        Console.WriteLine($"float / 3: {floatLevel / 3}");
        Console.WriteLine($"double / 3: {doubleLevel / 3}");

        int count = 3;
        double price = 2.5;
        double total = count * price;
        Console.WriteLine($"count * price = {total}");

        long maxGold = 3000000000;
        long newGold = maxGold + count;
        Console.WriteLine($"maxGold + count = {newGold}");
    }
}
```

**실행 결과**

```text
long: 10, float: 10, double: 10
float / 3: 3.3333333
double / 3: 3.3333333333333335
count * price = 7.5
maxGold + count = 3000000003
```

- `int` 변수 `level`을 `long`, `float`, `double` 변수에 그대로 넣었습니다. 캐스트를 적지 않았는데도 빌드 오류가 없습니다.
- `float`와 `double`에 담긴 10은 소수점 아래가 0이라 `10`으로 출력됩니다.
- 둘 다 실수라 나눗셈 결과는 3.333...입니다. `float`는 7자리 정도, `double`은 15\~16자리 정도까지 정확합니다. Chapter 02에서 실수에 보통 `double`을 쓰는 이유입니다.
- `count * price`는 `int` 3이 `double` 3.0으로 바뀐 뒤 계산되어 7.5입니다.
- `long`과 `int`를 더하면 `int`가 `long`으로 바뀌어 계산됩니다.

결과 타입이 `double`인 계산을 `int` 변수에 담으려 하면 빌드 오류가 납니다. `int total = count * price;`는 `double`을 `int`로 바꿔야 하는데, 이 방향은 저절로 일어나지 않기 때문입니다.

### 04-13 명시적 변환 캐스트

값을 잃을 수 있는 방향의 형 변환은 컴파일러가 알아서 하지 않습니다. 실수 3.7을 `int` 변수에 넣어 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 3.7;
        Console.WriteLine(n);
    }
}
```

**빌드 오류**

```text
Program.cs(7,17): error CS0266: 암시적으로 'double' 형식을 'int' 형식으로 변환할 수 없습니다. 명시적 변환이 있습니다. 캐스트가 있는지 확인하세요.
```

- `int`에는 .7을 담을 곳이 없습니다. 컴파일러는 값이 잘리는 것을 프로그래머가 모르고 지나치지 않도록 빌드를 멈춥니다.
- 메시지 뒷부분은 "바꾸는 방법은 있으니 직접 적으라"는 뜻입니다. 이렇게 코드에 직접 적는 형 변환을 **명시적 변환**이라고 하고, 04-3에서 쓴 **캐스트** `(타입)값`이 그 방법입니다.

캐스트를 적으면 "값이 잘려도 괜찮다"는 뜻을 밝히는 것이 되어 빌드가 됩니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = (int)3.7;
        int m = (int)3.99;
        int k = (int)-3.99;
        Console.WriteLine($"(int)3.7 = {n}");
        Console.WriteLine($"(int)3.99 = {m}");
        Console.WriteLine($"(int)-3.99 = {k}");

        double pi = 3.14159265358979;
        float shortPi = (float)pi;
        Console.WriteLine($"(float)pi = {shortPi}");

        int code = 'A';
        Console.WriteLine($"(int)'A' = {(int)'A'}");
        Console.WriteLine($"int code = 'A' → {code}");
        Console.WriteLine($"(char)66 = {(char)66}");
        Console.WriteLine($"'A' + 1 = {'A' + 1}");
        Console.WriteLine($"(char)('A' + 1) = {(char)('A' + 1)}");
    }
}
```

**실행 결과**

```text
(int)3.7 = 3
(int)3.99 = 3
(int)-3.99 = -3
(float)pi = 3.1415927
(int)'A' = 65
int code = 'A' → 65
(char)66 = B
'A' + 1 = 66
(char)('A' + 1) = B
```

- 실수를 `(int)`로 바꾸면 반올림하지 않고 소수점 아래를 **버립니다**. 3.99도 4가 아니라 3입니다.
- 음수도 소수점 아래를 버리므로 -3.99는 -3이 됩니다. 0 쪽으로 버린다고 기억합니다.
- `(float)`로 바꾼 `pi`는 `float`가 담을 수 있는 자리까지만 남아 3.1415927이 되었습니다.
- 컴퓨터는 문자도 번호로 저장합니다. 이 번호를 **문자 코드**라고 하고, `'A'`는 65, `'B'`는 66입니다. `(int)'A'`로 번호를 보고, `(char)66`으로 번호에 해당하는 문자를 얻습니다.
- `char`에서 `int`로는 값을 잃지 않으므로 `int code = 'A';`처럼 암시적 변환도 됩니다. 반대로 `int`에서 `char`는 캐스트가 필요합니다.
- `'A' + 1`은 문자 `'A'`가 `int` 65로 바뀐 뒤 더해져 66입니다. 문자 `B`를 얻으려면 결과를 `(char)`로 바꿉니다.

| 바꾸기 | 방법 | 예 |
|---|---|---|
| 작은 타입 → 큰 타입 | 암시적 변환 | `double d = 10;` |
| 실수 → 정수 | 캐스트, 소수점 아래 버림 | `(int)3.7` → 3 |
| `double` → `float` | 캐스트, 뒷자리 잘림 | `(float)pi` |
| 문자 → 문자 코드 | 암시적 변환 또는 캐스트 | `(int)'A'` → 65 |
| 문자 코드 → 문자 | 캐스트 | `(char)66` → `B` |

캐스트는 숫자와 숫자, 숫자와 문자 사이에서 씁니다. 문자열 `"42"`를 `(int)"42"`로 바꿀 수는 없습니다. 문자열은 Chapter 03의 `int.Parse`나 04-14의 `Convert`로 바꿉니다.

### 04-14 `Convert`와 `ToString`

`Convert`는 여러 타입 사이의 변환 메서드를 모아 둔 것입니다. 바꾸고 싶은 타입에 따라 메서드 이름이 정해져 있습니다.

| 메서드 | 결과 타입 | 예 |
|---|---|---|
| `Convert.ToInt32(값)` | `int` | `Convert.ToInt32("42")` → 42 |
| `Convert.ToDouble(값)` | `double` | `Convert.ToDouble("3.5")` → 3.5 |

`Int32`는 32비트 정수, 곧 `int`의 다른 이름입니다. `Convert`는 문자열도 받고 숫자도 받습니다. 실수를 `Convert.ToInt32`로 바꾸면 캐스트와 달리 **반올림**합니다.

반대로 숫자를 문자열로 바꿀 때는 `ToString()`을 씁니다. 변수 이름 뒤에 `.ToString()`을 붙이면 그 값을 글자로 적은 문자열이 나옵니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = Convert.ToInt32("42");
        double b = Convert.ToDouble("3.5");
        Console.WriteLine($"a + 8 = {a + 8}");
        Console.WriteLine($"b * 2 = {b * 2}");

        Console.WriteLine($"(int)3.7 = {(int)3.7}");
        Console.WriteLine($"Convert.ToInt32(3.7) = {Convert.ToInt32(3.7)}");
        Console.WriteLine($"Convert.ToInt32(3.5) = {Convert.ToInt32(3.5)}");
        Console.WriteLine($"Convert.ToInt32(2.5) = {Convert.ToInt32(2.5)}");

        int score = 95;
        string text = score.ToString();
        Console.WriteLine(score + 5);
        Console.WriteLine(text + 5);
        Console.WriteLine($"text.Length = {text.Length}");
    }
}
```

**실행 결과**

```text
a + 8 = 50
b * 2 = 7
(int)3.7 = 3
Convert.ToInt32(3.7) = 4
Convert.ToInt32(3.5) = 4
Convert.ToInt32(2.5) = 2
100
955
text.Length = 2
```

- 문자열 `"42"`와 `"3.5"`가 숫자로 바뀌어 계산되었습니다. `int.Parse`, `double.Parse`와 같은 일을 합니다.
- `(int)3.7`은 버려서 3, `Convert.ToInt32(3.7)`은 반올림해서 4입니다.
- 3.5는 4가 되었는데 2.5는 3이 아니라 2가 되었습니다. `Convert.ToInt32`는 딱 .5일 때 가장 가까운 **짝수** 쪽으로 반올림합니다. 2.5는 2와 3 사이에서 짝수인 2로, 3.5는 3과 4 사이에서 짝수인 4로 갑니다. 이 규칙은 04-16의 `Math.Round`도 같습니다.
- `score + 5`는 숫자 덧셈이라 100, `text + 5`는 문자열 연결이라 `"955"`입니다. `text`는 숫자가 아니라 글자 `9`, `5`로 된 문자열이므로 Chapter 03의 `Length`로 길이 2를 잴 수 있습니다.

지금까지 나온 변환 방법을 정리하면 다음과 같습니다.

| 방법 | 무엇을 무엇으로 | 예 | 실수를 정수로 바꿀 때 | 바꿀 수 없을 때 |
|---|---|---|---|---|
| 암시적 변환 | 작은 타입 → 큰 타입 | `double d = 10;` | 해당 없음 | 빌드 오류 |
| 캐스트 `(int)` | 숫자 ↔ 숫자, 문자 ↔ 숫자 | `(int)3.7` → 3 | 버림 | 빌드 오류 |
| `int.Parse` | 문자열 → 숫자 | `int.Parse("42")` | 해당 없음 | `FormatException` |
| `Convert.ToInt32` | 문자열·숫자 → `int` | `Convert.ToInt32(3.7)` → 4 | 반올림 | `FormatException` |
| `ToString()` | 값 → 문자열 | `score.ToString()` → `"95"` | 해당 없음 | 해당 없음 |

- 입력받은 문자열을 숫자로 바꿀 때는 이 과정에서 `int.Parse`, `double.Parse`를 씁니다. `Convert.ToInt32("abc")`도 `int.Parse("abc")`처럼 `FormatException`으로 멈춥니다.
- 실수를 정수로 바꿀 때는 버릴지 반올림할지 먼저 정하고 캐스트와 `Convert` 가운데 고릅니다.

### 04-15 오버플로와 실수 오차

변수는 정해진 크기의 칸이라 담을 수 있는 값에 한계가 있습니다. 그 한계를 넘으면 계산 결과가 엉뚱해집니다. 빌드 오류도 예외도 나지 않으므로 알고 있어야 피할 수 있습니다.

**오버플로**

Chapter 02에서 `int`의 가장 큰 값은 `int.MaxValue`, 곧 2147483647이었습니다. 여기에 1을 더해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int big = int.MaxValue;
        Console.WriteLine($"int.MaxValue: {big}");

        big = big + 1;
        Console.WriteLine($"1을 더하면: {big}");

        long bigLong = int.MaxValue;
        bigLong = bigLong + 1;
        Console.WriteLine($"long에 1을 더하면: {bigLong}");

        double sum = 0.1 + 0.2;
        Console.WriteLine($"0.1 + 0.2 = {sum}");
        Console.WriteLine($"0.1 + 0.2 == 0.3 : {sum == 0.3}");
    }
}
```

**실행 결과**

```text
int.MaxValue: 2147483647
1을 더하면: -2147483648
long에 1을 더하면: 2147483648
0.1 + 0.2 = 0.30000000000000004
0.1 + 0.2 == 0.3 : False
```

- 가장 큰 값에 1을 더했더니 가장 작은 값 -2147483648이 되었습니다. 계산 결과가 타입이 담을 수 있는 범위를 넘는 것을 **오버플로**라고 합니다. `int`는 범위를 넘으면 반대쪽 끝으로 돌아갑니다.
- 같은 계산을 `long`으로 하면 범위가 넓어 2147483648이 바르게 나옵니다.

자동차의 네 자리 주행거리계를 떠올리면 됩니다. 9999 다음에 1km를 더 가면 10000을 적을 자리가 없어 0000으로 돌아갑니다. `int`도 같은 일이 일어나는데, 돌아가는 곳이 0이 아니라 가장 작은 음수입니다.

```text
       ... 2147483646 → 2147483647 ─┐  +1
                                    │
  ┌─────────────────────────────────┘
  └→ -2147483648 → -2147483647 → ...
```

골드나 점수처럼 계속 커지는 값이 20억을 넘을 수 있다면 처음부터 `long`으로 만듭니다. `int.MaxValue + 1`처럼 컴파일러가 미리 계산할 수 있는 식은 실행 전에 빌드 오류 `error CS0220: checked 모드에서 컴파일하면 작업이 오버플로됩니다.`로 알려 줍니다. 변수로 계산하는 경우는 실행해 봐야 알 수 있어서 알려 주지 않습니다.

**실수 오차**

- `0.1 + 0.2`가 0.3이 아니라 0.30000000000000004로 나왔습니다. 그래서 `== 0.3`은 `False`입니다.
- 컴퓨터는 실수를 2진수로 저장합니다. 10진수에서 1/3을 0.333...으로 끝없이 적어야 하듯이, 2진수에서는 0.1이 끝나지 않는 수입니다. 정해진 자리에서 잘라 저장하므로 아주 작은 차이가 생기고, 계산을 거치면 그 차이가 드러납니다.
- 이것은 C#만의 문제가 아니라 실수를 쓰는 모든 언어에서 생깁니다.

그래서 실수는 `==`로 비교하지 않습니다. 두 값의 차이가 아주 작은지 비교하는 방법은 04-16의 `Math.Abs`로 봅니다. 돈처럼 소수점이 정확해야 하는 값은 정수로 바꿔 다룹니다. 예를 들어 12.50달러는 1250센트로 저장합니다.

### 04-16 `Math`

제곱근이나 거듭제곱처럼 연산자로 적기 어려운 계산은 `Math`의 메서드로 합니다. `Math.메서드이름(값)`으로 부르고, 계산한 값이 그 자리에 들어갑니다. `Console.WriteLine`을 쓰는 방법과 같습니다.

| 메서드 | 하는 일 | 예 | 결과 |
|---|---|---|---|
| `Math.Abs(x)` | 절댓값, 부호를 뗀 값 | `Math.Abs(-15)` | 15 |
| `Math.Max(a, b)` | 둘 중 큰 값 | `Math.Max(3, 8)` | 8 |
| `Math.Min(a, b)` | 둘 중 작은 값 | `Math.Min(3, 8)` | 3 |
| `Math.Pow(x, y)` | x의 y제곱 | `Math.Pow(2, 10)` | 1024 |
| `Math.Sqrt(x)` | 제곱근 | `Math.Sqrt(16)` | 4 |
| `Math.Round(x)` | 반올림, .5는 짝수 쪽 | `Math.Round(3.6)` | 4 |
| `Math.Round(x, n)` | 소수점 n자리로 반올림 | `Math.Round(3.14159, 2)` | 3.14 |
| `Math.Floor(x)` | 내림, 작거나 같은 정수 | `Math.Floor(3.7)` | 3 |
| `Math.Ceiling(x)` | 올림, 크거나 같은 정수 | `Math.Ceiling(3.2)` | 4 |

`Pow`, `Sqrt`, `Round`, `Floor`, `Ceiling`은 결과가 `double`입니다. 정수가 필요하면 `(int)Math.Pow(2, 10)`처럼 캐스트합니다. 캐스트 없이 `int n = Math.Pow(2, 10);`이라고 쓰면 04-13의 CS0266 오류가 납니다.

게임에서 가장 많이 쓰는 것은 `Math.Max`와 `Math.Min`입니다. 피해를 `공격력 - 방어력`으로 정하면 방어력이 높을 때 피해가 음수가 되어 오히려 체력이 늘어납니다. `Math.Max(atk - def, 1)`로 쓰면 계산 결과가 1보다 작을 때 1을 고르므로 피해는 항상 1 이상입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine($"Math.Abs(-15) = {Math.Abs(-15)}");
        Console.WriteLine($"Math.Max(3, 8) = {Math.Max(3, 8)}");
        Console.WriteLine($"Math.Min(3, 8) = {Math.Min(3, 8)}");
        Console.WriteLine($"Math.Pow(2, 10) = {Math.Pow(2, 10)}");
        Console.WriteLine($"Math.Sqrt(16) = {Math.Sqrt(16)}");
        Console.WriteLine($"Math.Round(3.14159, 2) = {Math.Round(3.14159, 2)}");
        Console.WriteLine($"Math.Round(2.5) = {Math.Round(2.5)}");
        Console.WriteLine($"Math.Floor(2.5 + 0.5) = {Math.Floor(2.5 + 0.5)}");
        Console.WriteLine($"Math.Floor(3.7) = {Math.Floor(3.7)}");
        Console.WriteLine($"Math.Ceiling(3.2) = {Math.Ceiling(3.2)}");

        bool closeEnough = Math.Abs(0.1 + 0.2 - 0.3) < 0.000001;
        Console.WriteLine($"0.1 + 0.2가 0.3에 충분히 가까운가: {closeEnough}");

        int atk = 30;
        int slimeDef = 12;
        int dragonDef = 50;
        int slimeDamage = Math.Max(atk - slimeDef, 1);
        int dragonDamage = Math.Max(atk - dragonDef, 1);
        Console.WriteLine($"슬라임에게 준 피해: {slimeDamage}");
        Console.WriteLine($"드래곤에게 준 피해: {dragonDamage}");

        int hp = 25;
        int potionHeal = 40;
        int maxHp = 50;
        int newHp = Math.Min(hp + potionHeal, maxHp);
        Console.WriteLine($"포션을 마신 뒤 체력: {newHp}");
    }
}
```

**실행 결과**

```text
Math.Abs(-15) = 15
Math.Max(3, 8) = 8
Math.Min(3, 8) = 3
Math.Pow(2, 10) = 1024
Math.Sqrt(16) = 4
Math.Round(3.14159, 2) = 3.14
Math.Round(2.5) = 2
Math.Floor(2.5 + 0.5) = 3
Math.Floor(3.7) = 3
Math.Ceiling(3.2) = 4
0.1 + 0.2가 0.3에 충분히 가까운가: True
슬라임에게 준 피해: 18
드래곤에게 준 피해: 1
포션을 마신 뒤 체력: 50
```

- `Math.Round(2.5)`는 04-14의 `Convert.ToInt32`처럼 짝수 쪽으로 반올림해 2입니다. 학교에서 배운 반올림처럼 .5를 항상 올리려면 양수일 때 `Math.Floor(x + 0.5)`로 씁니다. 2.5 + 0.5 = 3.0을 내림해 3이 됩니다.
- `0.1 + 0.2 - 0.3`은 0이 아니지만 그 절댓값이 0.000001보다 작으므로 "충분히 같다"고 봅니다. 실수는 이렇게 비교합니다.
- 슬라임에게는 `30 - 12` = 18의 피해를 줍니다. 드래곤은 `30 - 50` = -20이지만 `Math.Max`가 1을 골라 피해가 1입니다.
- 포션은 체력 25에 40을 더해 65가 되지만, `Math.Min`이 최대 체력 50을 골라 체력이 50을 넘지 않습니다.

`Math.Max`는 "적어도 이만큼", `Math.Min`은 "많아야 이만큼"을 정할 때 씁니다. 값이 범위를 벗어나지 않게 막는 일을 `if` 없이 한 줄로 할 수 있습니다.

## 연습문제

모든 정답 프로그램에서 `Console.ReadLine()` 줄에 나오는 초록 물결선 경고는 그대로 둡니다. 숫자를 입력받는 문제에는 숫자만 입력합니다.

### 쉬움

#### 1. 두 정수의 산술 연산

정수 두 개를 입력받아 `+`, `-`, `*`, `/`, `%`의 결과를 한 줄씩 출력하세요.

**입력 예**

```text
17
5
```

**출력 예**

```text
첫 번째 수: 17
두 번째 수: 5
17 + 5 = 22
17 - 5 = 12
17 * 5 = 85
17 / 5 = 3
17 % 5 = 2
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("첫 번째 수: ");
        int a = int.Parse(Console.ReadLine());
        Console.Write("두 번째 수: ");
        int b = int.Parse(Console.ReadLine());

        Console.WriteLine($"{a} + {b} = {a + b}");
        Console.WriteLine($"{a} - {b} = {a - b}");
        Console.WriteLine($"{a} * {b} = {a * b}");
        Console.WriteLine($"{a} / {b} = {a / b}");
        Console.WriteLine($"{a} % {b} = {a % b}");
    }
}
```

`a`와 `b`가 둘 다 `int`라서 `17 / 5`는 정수 나눗셈 3이고, 나머지 2는 `%`로 구합니다. 두 번째 수에 0을 넣으면 `DivideByZeroException`이 나므로 0은 넣지 않습니다.

</details>

#### 2. 세 과목 평균

국어, 영어, 수학 점수를 정수로 입력받아 합계와 평균을 출력하세요. 평균은 소수점 둘째 자리까지 출력합니다.

**입력 예**

```text
90
85
78
```

**출력 예**

```text
국어: 90
영어: 85
수학: 78
합계: 253
평균: 84.33
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("국어: ");
        int kor = int.Parse(Console.ReadLine());
        Console.Write("영어: ");
        int eng = int.Parse(Console.ReadLine());
        Console.Write("수학: ");
        int mat = int.Parse(Console.ReadLine());

        int sum = kor + eng + mat;
        double average = (double)sum / 3;

        Console.WriteLine($"합계: {sum}");
        Console.WriteLine($"평균: {average:F2}");
    }
}
```

`sum / 3`으로 나누면 정수 나눗셈이 되어 84가 됩니다. 나누기 전에 `(double)sum`으로 바꿔야 84.333...이 나오고, `:F2`가 소수점 둘째 자리까지 보여 줍니다. `sum / 3.0`으로 써도 됩니다.

</details>

#### 3. 초를 분과 초로

플레이 시간을 초 단위 정수로 입력받아 몇 분 몇 초인지 출력하세요.

**입력 예**

```text
200
```

**출력 예**

```text
플레이 시간(초): 200
3분 20초
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("플레이 시간(초): ");
        int totalSeconds = int.Parse(Console.ReadLine());

        int minutes = totalSeconds / 60;
        int seconds = totalSeconds % 60;

        Console.WriteLine($"{minutes}분 {seconds}초");
    }
}
```

1분은 60초이므로 정수 나눗셈 `200 / 60`이 분 3이고, 나머지 `200 % 60`이 남은 초 20입니다.

</details>

#### 4. 합격 판정

점수(정수)와 출석률(실수)을 입력받아 다음 세 가지를 `bool`로 출력하세요.

- 합격: 점수 60 이상 그리고 출석률 0.8 이상
- 재시험 대상: 점수 60 미만 또는 출석률 0.8 미만
- 합격이 아님: 합격을 뒤집은 값

**입력 예**

```text
85
0.75
```

**출력 예**

```text
점수: 85
출석률: 0.75
합격: False
재시험 대상: True
합격이 아님: True
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수: ");
        int score = int.Parse(Console.ReadLine());
        Console.Write("출석률: ");
        double attendance = double.Parse(Console.ReadLine());

        bool pass = score >= 60 && attendance >= 0.8;
        bool retest = score < 60 || attendance < 0.8;

        Console.WriteLine($"합격: {pass}");
        Console.WriteLine($"재시험 대상: {retest}");
        Console.WriteLine($"합격이 아님: {!pass}");
    }
}
```

"그리고"는 `&&`, "또는"은 `||`, "뒤집기"는 `!`입니다. 85점은 기준을 넘었지만 출석률 0.75가 0.8보다 작아서 합격은 `False`, 재시험 대상은 `True`입니다.

</details>

#### 5. 실수를 정수로 바꾸는 네 가지 방법

실수 하나를 입력받아 캐스트, `Convert.ToInt32`, `Math.Floor`, `Math.Ceiling`의 결과를 출력하세요.

**입력 예**

```text
3.7
```

**출력 예**

```text
실수: 3.7
캐스트: 3
Convert: 4
Floor: 3
Ceiling: 4
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("실수: ");
        double x = double.Parse(Console.ReadLine());

        Console.WriteLine($"캐스트: {(int)x}");
        Console.WriteLine($"Convert: {Convert.ToInt32(x)}");
        Console.WriteLine($"Floor: {Math.Floor(x)}");
        Console.WriteLine($"Ceiling: {Math.Ceiling(x)}");
    }
}
```

캐스트는 소수점 아래를 버리고, `Convert.ToInt32`는 반올림합니다. `Math.Floor`는 작거나 같은 정수, `Math.Ceiling`은 크거나 같은 정수입니다. 3.2를 넣으면 `Convert`만 3으로 바뀌고, -3.7을 넣으면 캐스트는 -3, `Floor`는 -4가 되어 두 방법이 달라집니다.

</details>

### 보통

#### 6. 거스름돈 동전 개수

물건값과 낸 돈을 입력받아 거스름돈을 500원, 100원, 50원, 10원 동전으로 줄 때 각각 몇 개인지 출력하세요. 큰 동전부터 최대한 많이 씁니다. 금액은 10원 단위입니다.

**입력 예**

```text
1260
5000
```

**출력 예**

```text
물건값: 1260
낸 돈: 5000
거스름돈: 3740원
500원: 7개
100원: 2개
50원: 0개
10원: 4개
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("물건값: ");
        int price = int.Parse(Console.ReadLine());
        Console.Write("낸 돈: ");
        int paid = int.Parse(Console.ReadLine());

        int change = paid - price;
        Console.WriteLine($"거스름돈: {change}원");

        int coin500 = change / 500;
        change %= 500;
        int coin100 = change / 100;
        change %= 100;
        int coin50 = change / 50;
        change %= 50;
        int coin10 = change / 10;

        Console.WriteLine($"500원: {coin500}개");
        Console.WriteLine($"100원: {coin100}개");
        Console.WriteLine($"50원: {coin50}개");
        Console.WriteLine($"10원: {coin10}개");
    }
}
```

`/`로 그 동전을 몇 개 쓸 수 있는지 구하고, `%=`로 그 동전으로 주고 남은 금액만 `change`에 남깁니다. 3740 → 500원 7개, 남은 240 → 100원 2개, 남은 40 → 50원 0개, 남은 40 → 10원 4개입니다.

</details>

#### 7. 경험치 퍼센트

현재 경험치와 다음 레벨까지 필요한 경험치를 정수로 입력받아, 몇 퍼센트 모았는지 소수점 첫째 자리까지 출력하고 남은 경험치도 출력하세요.

**입력 예**

```text
350
1200
```

**출력 예**

```text
현재 경험치: 350
필요 경험치: 1200
진행률: 29.2%
남은 경험치: 850
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("현재 경험치: ");
        int exp = int.Parse(Console.ReadLine());
        Console.Write("필요 경험치: ");
        int maxExp = int.Parse(Console.ReadLine());

        double percent = (double)exp / maxExp * 100;
        int remain = maxExp - exp;

        Console.WriteLine($"진행률: {percent:F1}%");
        Console.WriteLine($"남은 경험치: {remain}");
    }
}
```

`exp / maxExp`를 그대로 쓰면 350 / 1200이 정수 나눗셈 0이 되어 진행률이 0%로 나옵니다. `(double)exp`로 먼저 바꾸면 0.291666...이 되고, 100을 곱해 29.1666...이 됩니다. `:F1`이 소수점 둘째 자리에서 반올림해 29.2를 보여 줍니다. `exp * 100 / maxExp`로 순서를 바꾸면 정수 나눗셈이라 29가 나와 소수점이 사라집니다.

</details>

#### 8. 피해 계산

용사의 공격력, 몬스터의 방어력, 몬스터의 체력을 입력받아 다음을 출력하세요.

- 피해: `공격력 - 방어력`이지만 1보다 작으면 1
- 남은 체력: `체력 - 피해`이지만 0보다 작으면 0
- 쓰러졌는가: 남은 체력이 0이면 `True`

**입력 예**

```text
30
8
20
```

**출력 예**

```text
공격력: 30
방어력: 8
몬스터 체력: 20
피해: 22
남은 체력: 0
쓰러졌는가: True
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("공격력: ");
        int atk = int.Parse(Console.ReadLine());
        Console.Write("방어력: ");
        int def = int.Parse(Console.ReadLine());
        Console.Write("몬스터 체력: ");
        int hp = int.Parse(Console.ReadLine());

        int damage = Math.Max(atk - def, 1);
        int remainHp = Math.Max(hp - damage, 0);
        bool isDead = remainHp == 0;

        Console.WriteLine($"피해: {damage}");
        Console.WriteLine($"남은 체력: {remainHp}");
        Console.WriteLine($"쓰러졌는가: {isDead}");
    }
}
```

`Math.Max(값, 1)`은 값이 1보다 작을 때 1을 고르므로 피해의 최솟값을 정합니다. 체력도 `Math.Max(값, 0)`으로 음수가 되지 않게 막습니다. 20 - 22 = -2 대신 0이 남습니다. 방어력에 50을 넣으면 피해 1, 남은 체력 19, `False`가 나옵니다.

</details>

### 어려움

#### 9. 초를 일·시·분·초로

총 플레이 시간을 초 단위 정수로 입력받아 며칠 몇 시간 몇 분 몇 초인지 출력하세요. 하루는 86400초, 한 시간은 3600초입니다.

**입력 예**

```text
200000
```

**출력 예**

```text
총 플레이 시간(초): 200000
2일 7시간 33분 20초
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("총 플레이 시간(초): ");
        int total = int.Parse(Console.ReadLine());

        int days = total / 86400;
        int rest = total % 86400;
        int hours = rest / 3600;
        rest %= 3600;
        int minutes = rest / 60;
        int seconds = rest % 60;

        Console.WriteLine($"{days}일 {hours}시간 {minutes}분 {seconds}초");
    }
}
```

큰 단위부터 `/`로 몫을 구하고 `%`로 남은 초를 다음 단위로 넘깁니다.

| 단계 | 계산 | 결과 | 남은 초 |
|---|---|---|---|
| 일 | 200000 / 86400 | 2 | 200000 % 86400 = 27200 |
| 시간 | 27200 / 3600 | 7 | 27200 % 3600 = 2000 |
| 분 | 2000 / 60 | 33 | 2000 % 60 = 20 |
| 초 | | 20 | |

</details>

#### 10. 윤년 판별

연도를 입력받아 윤년인지 `bool`로 출력하세요. 윤년 규칙은 다음과 같습니다. 판별 과정을 보이도록 4, 100, 400의 배수인지도 함께 출력합니다.

- 4의 배수이고 100의 배수가 아니면 윤년입니다.
- 400의 배수이면 윤년입니다.
- 나머지는 윤년이 아닙니다.

**입력 예**

```text
2024
```

**출력 예**

```text
연도: 2024
4의 배수: True
100의 배수: False
400의 배수: False
윤년: True
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("연도: ");
        int year = int.Parse(Console.ReadLine());

        bool by4 = year % 4 == 0;
        bool by100 = year % 100 == 0;
        bool by400 = year % 400 == 0;
        bool isLeapYear = (by4 && !by100) || by400;

        Console.WriteLine($"4의 배수: {by4}");
        Console.WriteLine($"100의 배수: {by100}");
        Console.WriteLine($"400의 배수: {by400}");
        Console.WriteLine($"윤년: {isLeapYear}");
    }
}
```

"나머지가 0"을 `% ... == 0`으로 적고, 규칙 두 줄을 `||`로 묶었습니다. 첫 규칙 "4의 배수이고 100의 배수가 아님"은 `by4 && !by100`입니다. `&&`가 `||`보다 먼저 계산되므로 괄호가 없어도 결과는 같지만, 뜻을 분명히 하려고 괄호로 묶었습니다. 변수 없이 한 줄로 적으면 `bool isLeapYear = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;`입니다.

| 연도 | 4의 배수 | 100의 배수 | 400의 배수 | 윤년 |
|---|---|---|---|---|
| 2024 | True | False | False | True |
| 1900 | True | True | False | False |
| 2000 | True | True | True | True |
| 2023 | False | False | False | False |

</details>

---

[<< 이전 문서](./03-input.md) / [다음 문서 >>](./05-condition-branch.md)

[상위 문서로 돌아가기](./README.md)

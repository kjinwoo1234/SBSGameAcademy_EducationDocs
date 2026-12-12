# Chapter 02 변수와 자료형

## 학습 목표

- 변수를 선언하고 초기화하고 값을 바꿀 수 있다.
- `int`, `long`, `float`, `double`, `bool`, `char`, `string`을 값에 맞게 고를 수 있다.
- 자료형마다 담을 수 있는 범위와 크기를 확인할 수 있다.
- `const`로 상수를 만들 수 있고 `var`의 뜻을 설명할 수 있다.
- 문자열 연결과 문자열 보간으로 변수 값을 문장에 넣어 출력할 수 있다.
- 소수 자릿수와 칸 너비를 지정해 출력할 수 있다.

## 본문

### 02-1 변수가 필요한 이유

용사의 체력 100을 화면 여러 곳에 출력하는 프로그램입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("=== 용사 정보 ===");
        Console.WriteLine("체력: 100");
        Console.WriteLine("=== 전투 시작 ===");
        Console.WriteLine("용사의 체력은 100입니다.");
        Console.WriteLine("=== 전투 종료 ===");
        Console.WriteLine("남은 체력: 100");
    }
}
```

**실행 결과**

```text
=== 용사 정보 ===
체력: 100
=== 전투 시작 ===
용사의 체력은 100입니다.
=== 전투 종료 ===
남은 체력: 100
```

체력을 120으로 바꾸려면 문자열 세 곳을 모두 찾아 고쳐야 합니다. 한 곳이라도 빠뜨리면 화면마다 체력이 다르게 나옵니다. 체력이 전투 중에 줄어드는 값이라면 문제는 더 커집니다. 프로그램을 만들 때는 어떤 값이 될지 모르는데, 문자열 안에 `100`을 미리 적어 둘 수는 없습니다.

그래서 값을 한곳에 담아 두고 이름으로 부르는 방법이 필요합니다. 이것이 **변수**입니다. 변수는 값을 담아 두는 **이름 붙은 상자**입니다. 상자는 컴퓨터의 **메모리** 안에 만들어집니다. 메모리는 프로그램이 실행되는 동안 값을 기억해 두는 곳입니다.

```text
          hp
     ┌──────────┐
     │   100    │   ← 상자 안에 든 값
     └──────────┘
   int 상자: 정수만 담는다
```

`hp`라는 이름의 상자에 100을 넣어 두면, 그 뒤로는 `hp`라고만 써도 100을 꺼내 쓸 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 100;

        Console.WriteLine("=== 용사 정보 ===");
        Console.Write("체력: ");
        Console.WriteLine(hp);
        Console.WriteLine("=== 전투 시작 ===");
        Console.Write("용사의 체력은 ");
        Console.Write(hp);
        Console.WriteLine("입니다.");
        Console.WriteLine("=== 전투 종료 ===");
        Console.Write("남은 체력: ");
        Console.WriteLine(hp);
    }
}
```

**실행 결과**

```text
=== 용사 정보 ===
체력: 100
=== 전투 시작 ===
용사의 체력은 100입니다.
=== 전투 종료 ===
남은 체력: 100
```

- `int hp = 100;`은 정수를 담는 상자 `hp`를 만들고 100을 넣는 문입니다.
- `Console.WriteLine(hp);`처럼 괄호 안에 큰따옴표 없이 이름을 쓰면, 글자 `hp`가 아니라 상자에 든 값 100이 출력됩니다.
- `Console.Write`도 변수 값을 출력할 수 있습니다. 줄을 바꾸지 않으므로 `Write("체력: ")`과 `WriteLine(hp)`가 한 줄에 이어집니다.

이제 체력을 120으로 바꾸려면 첫 줄만 `int hp = 120;`으로 고치면 됩니다. 다시 실행하면 세 곳이 모두 `120`으로 바뀝니다.

| | 값을 문자열에 직접 적을 때 | 변수에 담을 때 |
|---|---|---|
| 값을 바꾸는 곳 | 출력하는 곳마다 | 변수를 만드는 한 줄 |
| 실행 중에 값이 바뀌면 | 반영할 수 없음 | 변수 값만 바꾸면 됨 |

### 02-2 선언, 초기화, 대입

변수를 다루는 동작은 세 가지입니다.

| 용어 | 뜻 | 예 |
|---|---|---|
| **선언** | 변수를 새로 만든다. 자료형과 이름을 정한다 | `int hp;` |
| **대입** | 변수에 값을 넣는다 | `hp = 100;` |
| **초기화** | 변수를 만들면서 첫 값을 넣는다 | `int hp = 100;` |

**자료형**(타입)은 변수에 어떤 종류의 값을 담을지 정한 것입니다. `int`는 정수를 담는 자료형입니다. 자료형의 종류는 02-4에서 표로 정리합니다.

```text
int   hp   =   100   ;
 │    │    │    │    └─ 문의 끝
 │    │    │    └────── 처음 넣을 값
 │    │    └─────────── 오른쪽 값을 왼쪽 변수에 넣는다
 │    └──────────────── 변수 이름
 └───────────────────── 자료형: 정수
```

수학에서 `=`는 양쪽이 같다는 뜻이지만, C#의 `=`는 **오른쪽 값을 왼쪽 변수에 넣어라**는 명령입니다. 그래서 왼쪽에는 항상 값을 받을 변수가 옵니다. `100 = hp;`처럼 쓸 수는 없습니다.

변수에는 언제든 새 값을 대입할 수 있습니다. 새 값이 들어가면 이전 값은 사라집니다. 선언, 대입, 값 바꾸기를 차례로 해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp;
        hp = 100;
        Console.Write("처음 체력: ");
        Console.WriteLine(hp);

        hp = 80;
        Console.Write("공격받은 뒤 체력: ");
        Console.WriteLine(hp);

        int level = 1, gold = 500;
        Console.Write("레벨: ");
        Console.WriteLine(level);
        Console.Write("골드: ");
        Console.WriteLine(gold);
    }
}
```

**실행 결과**

```text
처음 체력: 100
공격받은 뒤 체력: 80
레벨: 1
골드: 500
```

문이 한 줄씩 실행될 때 `hp`에 든 값을 따라가 보면 다음과 같습니다.

| 실행한 문 | `hp`의 값 |
|---|---|
| `int hp;` | 아직 없음 |
| `hp = 100;` | 100 |
| `hp = 80;` | 80 |

- `int hp;`는 상자만 만듭니다. `hp = 100;`이 상자에 100을 넣습니다. 자료형은 선언할 때 한 번만 쓰고, 대입할 때는 이름만 씁니다.
- 같은 `Console.WriteLine(hp);`라도 실행되는 순간 상자에 든 값을 출력합니다. 상자에는 값이 하나만 들어가므로 80을 넣으면 100은 남지 않습니다.
- `int level = 1, gold = 500;`처럼 자료형이 같은 변수는 쉼표로 이어 한 줄에 선언할 수 있습니다. `int level = 1;`과 `int gold = 500;` 두 줄과 같습니다. 한 줄에 하나씩 쓰는 편이 읽기 쉬우므로 이 과정은 한 줄에 변수 하나를 씁니다.

값을 바꿀 때 `int hp = 80;`처럼 자료형까지 다시 쓰면 같은 이름의 변수를 또 만들라는 뜻이 되어 빌드 오류 CS0128이 납니다. 값을 바꿀 때는 `hp = 80;`처럼 이름만 씁니다.

`=`의 오른쪽에는 다른 변수도 쓸 수 있습니다. `int hp = maxHp;`는 `maxHp`에 든 값을 **복사**해 `hp`에 넣습니다. 두 변수는 각자 자기 상자를 가지므로, 그 뒤에 `hp`를 바꿔도 `maxHp`는 그대로입니다.

### 02-3 초기화하지 않은 변수

선언만 하고 값을 넣지 않은 변수를 출력하면 어떻게 될까요?

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold;
        Console.WriteLine(gold);
    }
}
```

**빌드 오류**

```text
Program.cs(8,27): error CS0165: 할당되지 않은 'gold' 지역 변수를 사용했습니다.
```

- `int gold;`로 상자는 만들었지만 아무 값도 넣지 않았습니다. 빈 상자의 값을 읽으려 했으므로 빌드가 실패합니다.
- 메시지의 "할당"은 대입과 같은 말입니다. "지역 변수"는 `Main` 안에서 만든 변수를 가리키며, 뜻은 Chapter 08에서 다룹니다.
- 어떤 언어는 이런 변수를 읽으면 메모리에 남아 있던 아무 값이나 꺼내 줍니다. C#은 그런 실수를 빌드 단계에서 막습니다.

고치는 방법은 읽기 전에 값을 넣는 것입니다. 처음부터 초기화하는 것이 가장 확실합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 0;
        Console.Write("골드: ");
        Console.WriteLine(gold);
    }
}
```

**실행 결과**

```text
골드: 0
```

변수를 만들 때는 처음 값을 함께 정하는 습관을 들입니다. 아직 의미 있는 값이 없으면 `0`처럼 시작값을 넣습니다.

### 02-4 자료형 한눈에

값에는 종류가 있습니다. 레벨 `5`는 정수이고, 명중률 `0.8`은 소수점이 있는 수이며, 닉네임 `"Jinwoo"`는 글자입니다. 변수를 만들 때는 담을 값의 종류에 맞는 자료형을 고릅니다. 이 과정에서 쓰는 자료형은 다음 일곱 가지입니다.

| 자료형 | 담는 값 | 리터럴 예 | 게임에서 쓰는 곳 |
|---|---|---|---|
| `int` | 정수 | `5`, `-3`, `1000` | 레벨, 골드, 공격력, 개수 |
| `long` | 큰 정수 | `5000000000L` | 누적 경험치, 전체 점수 |
| `float` | 실수 | `1.5f` | 이동 속도, 좌표 |
| `double` | 실수 | `0.8`, `3.14` | 명중률, 평균 |
| `bool` | 참 또는 거짓 | `true`, `false` | 생존 여부, 열쇠 보유 여부 |
| `char` | 문자 한 개 | `'A'`, `'가'` | 등급, 키 한 글자 |
| `string` | 문자열 | `"Jinwoo"`, `""` | 닉네임, 대사, 아이템 이름 |

- **정수**는 소수점이 없는 수, **실수**는 소수점이 있는 수입니다.
- **리터럴**은 코드에 직접 적은 값입니다. `100`, `0.8`, `'A'`, `"Kim"`이 모두 리터럴입니다. 리터럴도 자료형이 있습니다. `100`은 `int`, `0.8`은 `double`, `"Kim"`은 `string` 리터럴입니다.
- `decimal`이라는 실수 자료형도 있습니다. 소수 계산 오차가 없어야 하는 돈 계산에 쓰는 자료형이며, 이 과정에서는 쓰지 않습니다.

일곱 가지 자료형의 변수를 하나씩 만들어 출력합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = 5;
        long totalExp = 5000000000L;
        float speed = 1.5f;
        double hitRate = 0.8;
        bool isAlive = true;
        char grade = 'A';
        string nick = "Jinwoo";

        Console.Write("레벨: ");
        Console.WriteLine(level);
        Console.Write("누적 경험치: ");
        Console.WriteLine(totalExp);
        Console.Write("이동 속도: ");
        Console.WriteLine(speed);
        Console.Write("명중률: ");
        Console.WriteLine(hitRate);
        Console.Write("생존: ");
        Console.WriteLine(isAlive);
        Console.Write("등급: ");
        Console.WriteLine(grade);
        Console.Write("닉네임: ");
        Console.WriteLine(nick);
    }
}
```

**실행 결과**

```text
레벨: 5
누적 경험치: 5000000000
이동 속도: 1.5
명중률: 0.8
생존: True
등급: A
닉네임: Jinwoo
```

- 출력 결과에는 `L`, `f`, 작은따옴표, 큰따옴표가 보이지 않습니다. 이런 표시는 코드에서 리터럴의 자료형을 알려 주는 기호일 뿐 값의 일부가 아닙니다.
- `bool` 값은 코드에서 `true`로 쓰지만 화면에는 `True`로 나옵니다.

### 02-5 정수 `int`와 `long`

`int`는 가장 많이 쓰는 정수 자료형입니다. 레벨, 골드, 체력, 공격력처럼 소수점이 필요 없는 수는 `int`에 담습니다. 음수도 담을 수 있습니다.

상자의 크기가 정해져 있으므로 `int`에 담을 수 있는 수에도 한계가 있습니다. `int.MaxValue`는 `int`가 담을 수 있는 가장 큰 값, `int.MinValue`는 가장 작은 값입니다. `int`와 `MaxValue` 사이의 점은 `Console.WriteLine`의 점처럼 "`int`에 딸린 `MaxValue`"라는 뜻입니다.

누적 경험치처럼 21억을 넘을 수 있는 정수는 **`long`**에 담습니다. `long` 리터럴은 숫자 뒤에 `L`을 붙여 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = 12;
        long totalExp = 5000000000L;

        Console.Write("레벨: ");
        Console.WriteLine(level);
        Console.Write("누적 경험치: ");
        Console.WriteLine(totalExp);

        Console.Write("int 최댓값: ");
        Console.WriteLine(int.MaxValue);
        Console.Write("int 최솟값: ");
        Console.WriteLine(int.MinValue);
        Console.Write("long 최댓값: ");
        Console.WriteLine(long.MaxValue);
    }
}
```

**실행 결과**

```text
레벨: 12
누적 경험치: 5000000000
int 최댓값: 2147483647
int 최솟값: -2147483648
long 최댓값: 9223372036854775807
```

- `int`는 약 -21억부터 21억까지 담습니다. 누적 경험치 50억은 `int`에 들어가지 않으므로 `long`에 담았습니다.
- `long`은 약 -922경부터 922경까지 담습니다. 게임에서 쓰는 수로는 사실상 끝이 없습니다.
- `L`은 "이 숫자는 `long` 리터럴"이라는 표시입니다. 소문자 `l`도 되지만 숫자 `1`과 헷갈리므로 대문자 `L`을 씁니다.
- 그렇다고 모든 정수를 `long`으로 만들지는 않습니다. `long`은 `int`보다 메모리를 두 배 쓰므로 보통은 `int`를 쓰고 범위가 모자랄 때만 `long`을 씁니다.

**범위를 넘는 값을 `int`에 넣으면**

50억을 `int` 변수에 넣어 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 5000000000;
        Console.WriteLine(gold);
    }
}
```

**빌드 오류**

```text
Program.cs(7,20): error CS0266: 암시적으로 'long' 형식을 'int' 형식으로 변환할 수 없습니다. 명시적 변환이 있습니다. 캐스트가 있는지 확인하세요.
```

- 정수 리터럴은 보통 `int`입니다. 하지만 `5000000000`은 `int`에 들어가지 않으므로 컴파일러가 이 리터럴을 `long`으로 봅니다.
- 메시지는 "`long` 값을 `int` 변수에 저절로 넣을 수 없다"는 뜻입니다. 큰 상자의 값을 작은 상자에 넣으면 값이 잘릴 수 있기 때문입니다. 메시지 뒷부분의 명시적 변환과 캐스트는 Chapter 04에서 다룹니다.
- 고치는 방법은 변수를 `long gold = 5000000000L;`처럼 `long`으로 만드는 것입니다.

### 02-6 실수 `double`과 `float`

소수점이 있는 값은 실수 자료형에 담습니다. 기본 실수 자료형은 **`double`**입니다. `0.8`처럼 소수점이 있는 리터럴은 `double` 리터럴입니다.

**`float`**도 실수 자료형입니다. `double`보다 정밀도가 낮은 대신 메모리를 절반만 씁니다. `float` 리터럴은 숫자 뒤에 `f`를 붙입니다.

두 자료형의 변수를 만들고, 끝없이 이어지는 소수 `1 ÷ 3`을 각각 계산해 출력합니다. `/`는 나눗셈 기호이며, 계산과 형 변환은 Chapter 04에서 다룹니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        double hitRate = 0.8;
        float speed = 1.5f;

        Console.Write("명중률: ");
        Console.WriteLine(hitRate);
        Console.Write("이동 속도: ");
        Console.WriteLine(speed);

        Console.Write("1.0 / 3  = ");
        Console.WriteLine(1.0 / 3);
        Console.Write("1.0f / 3 = ");
        Console.WriteLine(1.0f / 3);
    }
}
```

**실행 결과**

```text
명중률: 0.8
이동 속도: 1.5
1.0 / 3  = 0.3333333333333333
1.0f / 3 = 0.33333334
```

- `double`로 계산한 값은 3이 16개 나옵니다. `double`은 유효 숫자를 약 15\~16자리까지 기억합니다.
- `float`로 계산한 값은 3이 7개 나온 뒤 마지막 자리가 `4`로 반올림되었습니다. `float`는 유효 숫자를 약 7자리까지만 기억합니다.

**`f`를 빠뜨리면**

```csharp
using System;

class Program
{
    static void Main()
    {
        float speed = 1.5;
        Console.WriteLine(speed);
    }
}
```

**빌드 오류**

```text
Program.cs(7,23): error CS0664: double 형식의 리터럴을 암시적으로 'float' 형식으로 변환할 수 없습니다. 이 형식의 리터럴을 만들려면 'F' 접미사를 사용하세요.
```

- `1.5`는 `double` 리터럴입니다. `double` 값을 정밀도가 낮은 `float` 변수에 넣으면 자릿수가 잘릴 수 있으므로 컴파일러가 막습니다.
- 메시지대로 `1.5f`로 고치면 됩니다. 대문자 `F`도 같은 뜻입니다.

| | `double` | `float` |
|---|---|---|
| 리터럴 | `0.8` | `0.8f` |
| 유효 숫자 | 약 15\~16자리 | 약 7자리 |
| 크기 | 8바이트 | 4바이트 |
| 주로 쓰는 곳 | 일반 계산 | 게임 엔진의 위치, 속도 |

C#의 실수 계산은 보통 `double`로 하지만, Unity는 위치·속도·시간 같은 값을 모두 `float`로 다루므로 Unity 스크립트에서는 `f`가 붙은 리터럴을 자주 보게 됩니다.

### 02-7 자료형의 크기

변수는 메모리를 차지합니다. 메모리의 양은 **바이트**로 셉니다.

- **비트**는 0 또는 1 하나를 담는 가장 작은 단위입니다.
- **바이트**는 비트 8개입니다. 1바이트로는 0과 1을 8개 늘어놓는 방법, 곧 2를 8번 곱한 256가지 값을 나타낼 수 있습니다.

`sizeof(자료형)`은 그 자료형의 변수가 몇 바이트를 차지하는지 알려 줍니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("int   : ");
        Console.WriteLine(sizeof(int));
        Console.Write("long  : ");
        Console.WriteLine(sizeof(long));
        Console.Write("float : ");
        Console.WriteLine(sizeof(float));
        Console.Write("double: ");
        Console.WriteLine(sizeof(double));
        Console.Write("char  : ");
        Console.WriteLine(sizeof(char));
        Console.Write("bool  : ");
        Console.WriteLine(sizeof(bool));
    }
}
```

**실행 결과**

```text
int   : 4
long  : 8
float : 4
double: 8
char  : 2
bool  : 1
```

C#에서 이 크기는 컴퓨터나 운영체제에 상관없이 항상 같습니다. 크기와 범위를 함께 정리하면 다음과 같습니다.

| 자료형 | 크기 | 비트 수 | 담을 수 있는 값 |
|---|---|---|---|
| `bool` | 1바이트 | 8 | `true`, `false` |
| `char` | 2바이트 | 16 | 문자 한 개. 글자마다 0\~65535의 번호가 붙어 있다 |
| `int` | 4바이트 | 32 | -2,147,483,648 \~ 2,147,483,647 |
| `long` | 8바이트 | 64 | -9,223,372,036,854,775,808 \~ 9,223,372,036,854,775,807 |
| `float` | 4바이트 | 32 | 유효 숫자 약 7자리 |
| `double` | 8바이트 | 64 | 유효 숫자 약 15\~16자리 |

- `int`는 32비트이므로 2를 32번 곱한 약 43억 가지 값을 나타냅니다. 그중 절반을 음수에 쓰므로 범위가 약 -21억 \~ 21억이 됩니다.
- `long`은 비트가 두 배인 64비트라서 범위가 훨씬 넓습니다.
- `bool`은 참과 거짓만 구분하면 되므로 1비트면 충분하지만, 메모리를 다루는 최소 단위가 바이트이므로 1바이트를 씁니다.
- `string`은 글자 수에 따라 크기가 달라지므로 정해진 크기가 없습니다.

### 02-8 `bool`

**`bool`**은 참(`true`)과 거짓(`false`) 두 값만 담는 자료형입니다. "살아 있는가", "열쇠를 가졌는가"처럼 예 또는 아니요로 답하는 상태를 나타냅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        bool isAlive = true;
        bool hasKey = false;

        Console.Write("생존: ");
        Console.WriteLine(isAlive);
        Console.Write("열쇠 보유: ");
        Console.WriteLine(hasKey);

        hasKey = true;
        Console.Write("열쇠를 주운 뒤: ");
        Console.WriteLine(hasKey);
    }
}
```

**실행 결과**

```text
생존: True
열쇠 보유: False
열쇠를 주운 뒤: True
```

- 코드에서는 소문자 `true`, `false`로 쓰고, 출력은 첫 글자가 대문자인 `True`, `False`로 나옵니다.
- 출력을 보고 코드에 `True`라고 쓰면 C#이 모르는 이름이 되어 CS0103 오류가 납니다. 참을 `1`로 써도 CS0029 오류가 납니다. C#에서 `bool`과 정수는 서로 다른 자료형입니다.
- `bool` 변수 이름은 `is`, `has`, `can`으로 시작하면 "~인가?"라는 질문처럼 읽혀 뜻이 분명합니다.

두 값을 비교해 `bool` 값을 만드는 방법은 Chapter 04에서 다룹니다.

### 02-9 `char`와 `string`

**`char`**는 **문자** 한 개를 담는 자료형입니다. 리터럴은 작은따옴표로 감쌉니다. 영어, 숫자, 기호, 한글 모두 한 글자면 담을 수 있습니다.

**`string`**은 **문자열**, 곧 문자 여러 개를 이어 놓은 값을 담는 자료형입니다. Chapter 01부터 `Console.WriteLine`에 넣어 온 큰따옴표 값이 문자열입니다. `""`처럼 큰따옴표 사이에 아무것도 없는 문자열은 **빈 문자열**이라고 합니다. 글자가 0개인 문자열이며, 아직 정해지지 않은 메모나 이름의 시작값으로 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        char grade = 'A';
        char key = '7';
        char hangul = '가';
        string nick = "Jinwoo";
        string memo = "";

        Console.WriteLine(grade);
        Console.WriteLine(key);
        Console.WriteLine(hangul);
        Console.WriteLine(nick);
        Console.Write("[");
        Console.Write(memo);
        Console.WriteLine("]");
    }
}
```

**실행 결과**

```text
A
7
가
Jinwoo
[]
```

- `'7'`은 숫자 7이 아니라 글자 `7`입니다. 작은따옴표 안에 든 것은 무엇이든 문자입니다.
- 빈 문자열은 출력해도 보이지 않으므로 앞뒤에 대괄호를 찍어 확인했습니다. `[]` 사이에 아무것도 없습니다.
- 문자열 안에서도 Chapter 01의 이스케이프 시퀀스 `\"`, `\n`, `\t`, `\\`를 그대로 쓸 수 있습니다.

**`'A'`와 `"A"`는 다르다**

한 글자라도 큰따옴표로 감싸면 문자열입니다. 문자열 리터럴을 `char` 변수에 넣으면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        char grade = "A";
        Console.WriteLine(grade);
    }
}
```

**빌드 오류**

```text
Program.cs(7,22): error CS0029: 암시적으로 'string' 형식을 'char' 형식으로 변환할 수 없습니다.
```

반대로 작은따옴표 안에 두 글자 이상을 넣으면 CS1012 오류가 납니다.

| 표기 | 자료형 | 담기는 것 |
|---|---|---|
| `'A'` | `char` | 문자 정확히 한 개 |
| `"A"` | `string` | 문자 한 개로 된 문자열 |
| `"AB"` | `string` | 문자 두 개로 된 문자열 |
| `""` | `string` | 문자 0개인 빈 문자열 |
| `'AB'` | 없음 | 빌드 오류 CS1012: 문자 리터럴에 문자가 너무 많습니다 |

### 02-10 값과 자료형이 맞지 않을 때

변수에는 그 자료형에 맞는 값만 넣을 수 있습니다. 세 가지 흔한 실수를 한 프로그램에 모았습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 3.5;
        string s = 10;
        int x = "10";

        Console.WriteLine(n);
        Console.WriteLine(s);
        Console.WriteLine(x);
    }
}
```

**빌드 오류**

```text
Program.cs(7,17): error CS0266: 암시적으로 'double' 형식을 'int' 형식으로 변환할 수 없습니다. 명시적 변환이 있습니다. 캐스트가 있는지 확인하세요.
Program.cs(8,20): error CS0029: 암시적으로 'int' 형식을 'string' 형식으로 변환할 수 없습니다.
Program.cs(9,17): error CS0029: 암시적으로 'string' 형식을 'int' 형식으로 변환할 수 없습니다.
```

세 메시지는 모두 같은 틀입니다.

```text
암시적으로 'A' 형식을 'B' 형식으로 변환할 수 없습니다.
            │            └─ 왼쪽 변수의 자료형
            └────────────── 오른쪽 값의 자료형
```

"암시적으로 변환할 수 없다"는 "A 자료형의 값을 B 자료형 변수에 저절로 넣을 수 없다"는 뜻입니다.

| 줄 | 코드 | 오른쪽 값 | 왼쪽 변수 | 왜 안 되는가 |
|---|---|---|---|---|
| 7 | `int n = 3.5;` | `double` | `int` | `int`는 소수점 아래를 담지 못해 `.5`가 사라진다 |
| 8 | `string s = 10;` | `int` | `string` | 수 10과 글자 `"10"`은 다른 값이다 |
| 9 | `int x = "10";` | `string` | `int` | 글자는 수로 저절로 바뀌지 않는다 |

고치는 방법은 값을 변수의 자료형에 맞추거나 변수의 자료형을 값에 맞추는 것입니다. `double n = 3.5;`, `string s = "10";`, `int x = 10;`으로 고치면 빌드됩니다. 이때 `s`와 `x`는 화면에서 똑같이 `10`으로 보이지만, `s`는 글자 `1`과 `0`이 든 문자열이고 `x`는 계산할 수 있는 수 10입니다. 입력받은 문자열 `"10"`을 수 10으로 바꾸는 방법은 Chapter 03에서, `3.5`를 `int`로 바꾸는 캐스트는 Chapter 04에서 다룹니다.

C# 컴파일러는 빌드할 때 모든 대입의 자료형을 검사합니다. 실행해 보기 전에 실수를 찾아 주므로, 게임을 한참 플레이한 뒤에야 체력에 글자가 들어 있다는 것을 발견하는 일이 생기지 않습니다. 오류 메시지의 "A 형식을 B 형식으로"를 읽으면 어느 쪽을 고칠지 바로 알 수 있습니다.

### 02-11 `const`

게임 곳곳에서 최대 체력 `100`을 쓴다고 해 봅니다. 코드에 `100`이 여러 번 나오면 그 `100`이 최대 체력인지, 포션 가격인지, 점수인지 숫자만 보고는 알 수 없습니다. 이렇게 뜻을 알 수 없게 코드에 박힌 숫자를 **매직 넘버**라고 합니다.

자료형 앞에 `const`를 붙이면 값을 바꿀 수 없는 **상수**가 됩니다. 숫자에 이름을 붙여 뜻을 드러내고, 실수로 바꾸는 일을 막습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        const int MaxHp = 100;
        const int MaxLevel = 99;
        const double CriticalRate = 1.5;
        const string GameTitle = "용사의 모험";

        Console.WriteLine(GameTitle);
        Console.Write("최대 체력: ");
        Console.WriteLine(MaxHp);
        Console.Write("최대 레벨: ");
        Console.WriteLine(MaxLevel);
        Console.Write("치명타 배율: ");
        Console.WriteLine(CriticalRate);
    }
}
```

**실행 결과**

```text
용사의 모험
최대 체력: 100
최대 레벨: 99
치명타 배율: 1.5
```

- 상수 이름은 `MaxHp`처럼 단어마다 첫 글자를 대문자로 씁니다. 이 표기법을 **PascalCase**라고 합니다.
- 최대 체력을 120으로 바꾸려면 `const int MaxHp = 120;` 한 줄만 고치면 됩니다.

**상수에 다시 대입하면**

```csharp
using System;

class Program
{
    static void Main()
    {
        const int MaxHp = 100;
        Console.WriteLine(MaxHp);

        MaxHp = 200;
        Console.WriteLine(MaxHp);
    }
}
```

**빌드 오류**

```text
Program.cs(10,9): error CS0131: 할당식의 왼쪽은 변수, 속성 또는 인덱서여야 합니다.
```

- "할당식의 왼쪽"은 `=`의 왼쪽입니다. `MaxHp`는 변수가 아니라 상수이므로 `=`의 왼쪽에 올 수 없다는 뜻입니다.
- 실행 중에 바뀌어야 하는 값이면 상수가 아니라 변수로 만듭니다.

상수는 나중에 대입할 수 없으므로 선언하는 그 줄에서 값을 넣어야 합니다. `const int MaxHp;`처럼 값을 빼면 CS0145 오류가 납니다.

| | 변수 | 상수 |
|---|---|---|
| 선언 | `int hp = 100;` | `const int MaxHp = 100;` |
| 값 바꾸기 | 된다 | CS0131 |
| 선언할 때 값 생략 | 된다 | CS0145 |
| 이름 표기 | `hp` | `MaxHp` |
| 쓰는 곳 | 실행 중에 바뀌는 값 | 최대치, 설정값, 게임 제목 |

### 02-12 `var`

자료형 자리에 `var`를 쓰면 컴파일러가 초기값을 보고 자료형을 정합니다. 이것을 **타입 추론**이라고 합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        var nick = "Kim";
        var level = 5;
        var hitRate = 0.8;
        var speed = 1.5f;
        var isAlive = true;

        Console.WriteLine(nick);
        Console.WriteLine(level);
        Console.WriteLine(hitRate);
        Console.WriteLine(speed);
        Console.WriteLine(isAlive);
    }
}
```

**실행 결과**

```text
Kim
5
0.8
1.5
True
```

| 코드 | 초기값의 리터럴 | 컴파일러가 정한 자료형 |
|---|---|---|
| `var nick = "Kim";` | 문자열 | `string` |
| `var level = 5;` | 정수 | `int` |
| `var hitRate = 0.8;` | 소수점 있는 수 | `double` |
| `var speed = 1.5f;` | `f`가 붙은 수 | `float` |
| `var isAlive = true;` | 참 | `bool` |

`var`는 "아무 값이나 담는 변수"가 아닙니다. 자료형이 빌드할 때 정해지고, 그 뒤로는 바뀌지 않습니다. 문자열로 정해진 `nick`에 수를 넣고, 초기값 없이 `var`를 선언해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        var nick = "Kim";
        nick = 10;
        var x;
        x = 10;

        Console.WriteLine(nick);
        Console.WriteLine(x);
    }
}
```

**빌드 오류**

```text
Program.cs(8,16): error CS0029: 암시적으로 'int' 형식을 'string' 형식으로 변환할 수 없습니다.
Program.cs(9,13): error CS0818: 암시적으로 형식화된 지역 변수는 초기화해야 합니다.
```

- CS0029는 `string nick = "Kim";`으로 쓴 뒤 수를 넣었을 때와 똑같은 오류입니다. `var nick`의 자료형은 `string`이기 때문입니다.
- CS0818의 "암시적으로 형식화된 지역 변수"는 `var`로 선언한 변수를 가리킵니다. 초기값이 없으면 컴파일러가 자료형을 정할 근거가 없으므로 `var`는 반드시 초기화와 함께 씁니다.

Visual Studio에서 `var` 위에 마우스를 올리면 컴파일러가 정한 자료형이 표시됩니다.

`var`를 쓰면 코드가 짧아지지만, 오른쪽 값을 읽어야 자료형을 알 수 있습니다. 자료형을 처음 익히는 동안에는 `int hp = 100;`처럼 자료형을 직접 쓰는 편이 읽기 쉽습니다. 이 과정의 예제는 자료형을 직접 쓰고, `var`는 Chapter 21의 LINQ 결과처럼 자료형 이름이 아주 길어질 때만 씁니다.

### 02-13 문자열 연결 `+`

지금까지는 설명과 값을 한 줄에 출력하려고 `Console.Write`와 `Console.WriteLine`을 번갈아 썼습니다. 문자열 사이에 `+`를 쓰면 두 문자열을 이어 붙인 새 문자열이 만들어집니다. 이것을 **문자열 연결**이라고 합니다. `+`의 한쪽이 문자열이면 다른 쪽이 수나 `bool`, `char`여도 글자로 바뀌어 이어 붙습니다.

그런데 `+`의 양쪽이 모두 수이면 이어 붙이지 않고 더합니다. `+`는 왼쪽부터 차례로 계산하므로, 문자열과 수가 섞이면 순서에 따라 결과가 달라집니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string nick = "Jinwoo";
        int hp = 100;
        char grade = 'A';

        Console.WriteLine("닉네임: " + nick);
        Console.WriteLine("HP " + hp + " / 등급 " + grade);

        Console.WriteLine("합: " + 1 + 2);
        Console.WriteLine("합: " + (1 + 2));
        Console.WriteLine(1 + 2 + "점");
    }
}
```

**실행 결과**

```text
닉네임: Jinwoo
HP 100 / 등급 A
합: 12
합: 3
3점
```

- 첫째 줄과 둘째 줄: `Write`와 `WriteLine` 두 줄로 쓰던 출력이 한 줄로 줄었습니다. 띄어쓰기도 `" / 등급 "`처럼 문자열 안에 직접 넣어야 합니다.
- 셋째 줄: 왼쪽의 `"합: " + 1`이 먼저 계산되어 문자열 `"합: 1"`이 되고, 여기에 `2`가 이어 붙습니다. 1과 2가 더해지지 않았습니다.
- 넷째 줄: 괄호 안의 `1 + 2`가 먼저 계산되어 3이 된 뒤 이어 붙습니다.
- 다섯째 줄: 왼쪽의 `1 + 2`는 양쪽이 수이므로 3이 되고, 그다음 `"점"`과 이어 붙습니다.

```text
"합: " + 1 + 2              1 + 2 + "점"
= "합: 1" + 2               = 3 + "점"
= "합: 12"                  = "3점"
```

문자열 사이에서 수를 계산하려면 계산 부분을 괄호로 묶습니다. 계산하는 연산자는 Chapter 04에서 다룹니다.

연결이 길어지면 따옴표와 `+`가 많아져 읽기 어렵고 띄어쓰기를 빠뜨리기 쉽습니다. 이럴 때 쓰는 것이 문자열 보간입니다.

### 02-14 문자열 보간

문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다. 이것을 **문자열 보간**이라고 합니다. 중괄호 안에는 변수 이름뿐 아니라 `hp - 10` 같은 식도 쓸 수 있습니다. `-`는 빼기 기호이며, 연산자는 Chapter 04에서 다룹니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string nick = "Jinwoo";
        int score = 1500;
        int hp = 100;

        Console.WriteLine($"닉네임: {nick}, 점수: {score}");
        Console.WriteLine("닉네임: {nick}, 점수: {score}");
        Console.WriteLine($"10 피해를 받으면 {hp - 10}");
        Console.WriteLine($"현재 체력: {hp}");
    }
}
```

**실행 결과**

```text
닉네임: Jinwoo, 점수: 1500
닉네임: {nick}, 점수: {score}
10 피해를 받으면 90
현재 체력: 100
```

- 첫째 줄: `{nick}` 자리에 `nick`의 값 `Jinwoo`가, `{score}` 자리에 `1500`이 들어갑니다. 완성될 문장의 모양이 코드에 그대로 보이므로 `+`로 이어 붙일 때보다 읽기 쉽습니다.
- 둘째 줄: `$`를 빠뜨리면 중괄호도 그냥 글자입니다. 빌드 오류 없이 중괄호가 그대로 출력되므로, 출력에 중괄호가 보이면 `$`를 확인합니다.
- 셋째 줄: `{hp - 10}`은 `hp`의 값에서 10을 뺀 90을 넣습니다.
- 넷째 줄: 식을 계산해서 출력했을 뿐 `hp`의 값은 바뀌지 않았습니다. `hp`는 여전히 100입니다.

같은 문장을 두 방법으로 쓰면 차이가 잘 보입니다. 보간 문자열 안에서도 `\n`, `\t` 같은 이스케이프 시퀀스를 쓸 수 있습니다.

| 방법 | 코드 |
|---|---|
| 연결 | `"닉네임: " + nick + ", 점수: " + score` |
| 보간 | `$"닉네임: {nick}, 점수: {score}"` |

### 02-15 출력 모양 다듬기

보간의 중괄호 안에서 변수 이름 뒤에 서식을 붙이면 출력 모양을 정할 수 있습니다.

| 서식 | 쓰는 법 | 뜻 | 예 | 결과 |
|---|---|---|---|---|
| `F` + 숫자 | `{값:F2}` | 소수점 아래 자릿수 | `{0.8567:F2}` | `0.86` |
| `N0` | `{값:N0}` | 천 단위마다 쉼표 | `{1234567:N0}` | `1,234,567` |
| `,` + 숫자 | `{값,5}` | 칸 너비, 오른쪽 정렬 | `{7,5}` | `    7` |
| `,` + 음수 | `{값,-5}` | 칸 너비, 왼쪽 정렬 | `{"Kim",-5}` | `Kim  ` |

**소수 자릿수 `F`와 천 단위 쉼표 `N0`**

`F` 뒤의 숫자만큼 소수점 아래 자리를 보여 주고, 잘리는 자리는 반올림합니다. `N0`는 세 자리마다 쉼표를 넣고 소수점 아래는 보여 주지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        double hitRate = 0.8567;
        double average = 72.5;
        int gold = 1234567;

        Console.WriteLine($"그대로: {hitRate}");
        Console.WriteLine($"F0: {hitRate:F0}");
        Console.WriteLine($"F1: {hitRate:F1}");
        Console.WriteLine($"F2: {hitRate:F2}");
        Console.WriteLine($"평균: {average:F2}");
        Console.WriteLine($"골드: {gold}");
        Console.WriteLine($"골드: {gold:N0}");
    }
}
```

**실행 결과**

```text
그대로: 0.8567
F0: 1
F1: 0.9
F2: 0.86
평균: 72.50
골드: 1234567
골드: 1,234,567
```

- `F2`는 소수점 아래 둘째 자리까지 보여 주므로 셋째 자리에서 반올림해 `0.86`이 됩니다. `F0`는 소수점 아래를 보여 주지 않아 `1`이 됩니다.
- `72.5`를 `F2`로 출력하면 모자란 자리를 0으로 채워 `72.50`이 됩니다.
- 서식은 출력 모양만 바꿉니다. 변수 `hitRate`의 값은 그대로 `0.8567`입니다.
- 쉼표 모양은 Windows의 지역 설정을 따릅니다. 한국어 Windows에서는 위와 같이 나옵니다.

**칸 너비와 정렬**

`{값,5}`는 값을 5칸짜리 자리에 넣습니다. 값이 5칸보다 짧으면 왼쪽을 공백으로 채워 오른쪽에 붙입니다. `{값,-5}`처럼 음수로 쓰면 오른쪽을 공백으로 채워 왼쪽에 붙입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string nick = "Kim";
        int level = 7;

        Console.WriteLine($"[{nick}]");
        Console.WriteLine($"[{nick,8}]");
        Console.WriteLine($"[{nick,-8}]");
        Console.WriteLine($"[{level,3}]");
        Console.WriteLine($"[{level,-3}]");
    }
}
```

**실행 결과**

```text
[Kim]
[     Kim]
[Kim     ]
[  7]
[7  ]
```

- `{nick,8}`: `Kim`은 3칸이므로 앞에 공백 5칸을 채워 8칸을 만듭니다. `{nick,-8}`은 뒤에 공백 5칸을 채웁니다.
- 대괄호는 공백이 어디에 생겼는지 보려고 찍은 것입니다.

**세 몬스터의 상태표**

칸 너비는 여러 줄의 세로줄을 맞출 때 씁니다. `{hp1,10:N0}`처럼 쉼표 뒤에 너비, 콜론 뒤에 서식을 함께 쓸 수 있습니다. 칸 너비는 글자 수로 세는데, 콘솔에서 한글 한 글자는 영어 두 글자만큼 넓게 표시되므로 한글이 든 값을 너비로 맞추면 세로줄이 어긋날 수 있습니다. 그래서 한글 이름은 맨 오른쪽 칸에 두고, 수만 너비를 맞춥니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string name1 = "슬라임";
        int level1 = 1;
        int hp1 = 30;
        double hitRate1 = 0.5;

        string name2 = "고블린";
        int level2 = 5;
        int hp2 = 120;
        double hitRate2 = 0.65;

        string name3 = "드래곤";
        int level3 = 50;
        int hp3 = 12000;
        double hitRate3 = 0.9;

        Console.WriteLine("레벨      체력  명중률  이름");
        Console.WriteLine($"{level1,4}{hp1,10:N0}{hitRate1,8:F2}  {name1}");
        Console.WriteLine($"{level2,4}{hp2,10:N0}{hitRate2,8:F2}  {name2}");
        Console.WriteLine($"{level3,4}{hp3,10:N0}{hitRate3,8:F2}  {name3}");
    }
}
```

**실행 결과**

```text
레벨      체력  명중률  이름
   1        30    0.50  슬라임
   5       120    0.65  고블린
  50    12,000    0.90  드래곤
```

- 수가 오른쪽 정렬되어 일의 자리끼리 세로로 맞습니다. 체력은 `N0`로 쉼표를 넣고, 명중률은 `F2`로 자릿수를 맞췄습니다.
- 제목 줄은 콘솔에서 보이는 너비에 맞춰 공백을 직접 넣었습니다. `레벨`은 화면에서 4칸, `체력`과 앞의 공백은 10칸, `명중률`과 앞의 공백은 8칸을 차지합니다.

### 02-16 이름 짓기

변수와 상수의 이름에는 규칙이 있습니다. 규칙을 어기면 빌드 오류가 나고, 관례를 어기면 빌드는 되지만 읽기 어려운 코드가 됩니다.

| 규칙 | 되는 예 | 안 되는 예 |
|---|---|---|
| 글자, 숫자, 밑줄 `_`로 짓는다 | `hp`, `player2`, `max_hp` | `my hp`, `hp!` |
| 숫자로 시작할 수 없다 | `round2` | `2nd` |
| 예약어는 쓸 수 없다 | `className` | `class`, `int` |
| 대소문자를 구분한다 | `hp`와 `Hp`는 다른 이름 | |

**예약어**는 C#이 문법에 쓰려고 정해 둔 단어입니다. 지금까지 나온 예약어는 `using`, `class`, `static`, `void`, `int`, `long`, `float`, `double`, `bool`, `char`, `string`, `true`, `false`, `sizeof`, `const`입니다. Visual Studio는 예약어를 파란색으로 표시합니다.

**숫자로 시작하는 이름**

```csharp
using System;

class Program
{
    static void Main()
    {
        int 2nd = 1;
    }
}
```

**빌드 오류**

```text
Program.cs(7,13): error CS1001: 식별자가 필요합니다.
Program.cs(7,13): error CS1002: ;이 필요합니다.
Program.cs(7,14): error CS1002: ;이 필요합니다.
```

- **식별자**는 변수, 상수처럼 프로그래머가 붙이는 이름입니다. 컴파일러는 `int` 다음에 이름이 올 것으로 기대했는데 숫자 `2`가 와서 "식별자가 필요하다"고 알립니다.
- 숫자로 시작하는 순간 컴파일러는 그것을 이름이 아니라 수로 읽습니다. 그 뒤에 이어지는 CS1002 오류들은 첫 오류 때문에 문장을 잘못 읽어 생긴 것입니다.

**예약어를 이름으로 쓰면**

```csharp
using System;

class Program
{
    static void Main()
    {
        int class = 1;
    }
}
```

**빌드 오류**

```text
Program.cs(7,13): error CS1001: 식별자가 필요합니다.
Program.cs(7,13): error CS1002: ;이 필요합니다.
Program.cs(7,13): error CS1513: }가 필요합니다.
Program.cs(7,19): error CS1001: 식별자가 필요합니다.
Program.cs(7,19): error CS1514: {가 필요합니다.
Program.cs(7,19): error CS1513: }가 필요합니다.
Program.cs(7,19): error CS1519: 멤버 선언에 잘못된 토큰 '='이(가) 있습니다.
Program.cs(9,1): error CS1022: 형식이나 네임스페이스 정의 또는 파일 끝(EOF)이 필요합니다.
```

- 한 줄을 잘못 썼을 뿐인데 오류가 여덟 개 나왔습니다. 컴파일러가 `class`를 보고 새 클래스가 시작된다고 읽어서 뒤따르는 코드를 모두 엉뚱하게 해석했기 때문입니다.
- 오류가 여러 개 나오면 맨 위의 첫 오류부터 봅니다. 첫 오류 CS1001이 가리키는 7번째 줄 13번째 칸이 바로 `class`입니다. 이름을 `className` 같은 다른 이름으로 바꾸면 여덟 개가 모두 사라집니다.

**대소문자와 한글 이름**

`hp`와 `Hp`는 서로 다른 이름이므로 둘 다 변수로 만들 수 있습니다. 빌드는 되지만 이름 하나 차이로 다른 변수를 쓰게 되므로, 대소문자만 다른 이름은 만들지 않습니다. 반대로 `int hp = 100;`으로 선언하고 `Console.WriteLine(HP);`라고 쓰면 `HP`는 선언된 적이 없는 이름이라 Chapter 01에서 본 CS0103 오류가 납니다.

`int 체력 = 100;`처럼 한글 이름도 빌드는 됩니다. 하지만 C# 코드의 이름은 영어로 짓는 것이 관례입니다. Unity나 다른 사람의 코드도 모두 영어 이름을 쓰므로 이 과정도 영어로 짓습니다.

**관례**

| 무엇의 이름 | 표기법 | 예 |
|---|---|---|
| 변수 | **camelCase**: 첫 단어는 소문자, 다음 단어부터 첫 글자 대문자 | `hp`, `playerHp`, `totalExp` |
| 상수 | **PascalCase**: 모든 단어의 첫 글자 대문자 | `MaxHp`, `GameTitle` |
| `bool` 변수 | `is`, `has`, `can`으로 시작 | `isAlive`, `hasKey` |

- `a`, `b`, `x`보다 `gold`, `hitRate`처럼 무엇을 담는지 드러나는 이름을 짓습니다.
- `max_hp`처럼 밑줄로 단어를 잇는 방식도 규칙상 되지만, C#에서는 `maxHp`처럼 camelCase로 씁니다.

## 연습문제

모든 문제는 입력이 없습니다. 출력 예와 똑같이 출력되도록 작성하세요.

### 쉬움

#### 1. 일곱 가지 자료형

아래 값을 알맞은 자료형의 변수에 하나씩 담고 출력 예처럼 출력하세요. 변수는 `int`, `long`, `float`, `double`, `bool`, `char`, `string`을 한 번씩 씁니다.

레벨 7, 누적 경험치 3000000000, 이동 속도 2.5, 명중률 0.75, 생존 여부 참, 등급 S, 닉네임 Kim

**입력 예**

없음

**출력 예**

```text
레벨: 7
누적 경험치: 3000000000
이동 속도: 2.5
명중률: 0.75
생존: True
등급: S
닉네임: Kim
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = 7;
        long totalExp = 3000000000L;
        float speed = 2.5f;
        double hitRate = 0.75;
        bool isAlive = true;
        char grade = 'S';
        string nick = "Kim";

        Console.WriteLine($"레벨: {level}");
        Console.WriteLine($"누적 경험치: {totalExp}");
        Console.WriteLine($"이동 속도: {speed}");
        Console.WriteLine($"명중률: {hitRate}");
        Console.WriteLine($"생존: {isAlive}");
        Console.WriteLine($"등급: {grade}");
        Console.WriteLine($"닉네임: {nick}");
    }
}
```

누적 경험치 30억은 `int`의 최댓값 약 21억을 넘으므로 `long`에 담습니다. 이동 속도는 `float`, 명중률은 `double`로 나누어 담았습니다.

</details>

#### 2. 두 값 맞바꾸기

`int first = 10;`과 `int second = 20;`의 값을 서로 바꾸세요. 세 번째 변수 `temp`를 써서 바꾸고, 바꾸기 전과 후를 출력합니다. `first = 20;`처럼 수를 직접 대입하지 않습니다.

**입력 예**

없음

**출력 예**

```text
바꾸기 전: first = 10, second = 20
바꾼 뒤: first = 20, second = 10
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int first = 10;
        int second = 20;

        Console.WriteLine($"바꾸기 전: first = {first}, second = {second}");

        int temp = first;
        first = second;
        second = temp;

        Console.WriteLine($"바꾼 뒤: first = {first}, second = {second}");
    }
}
```

| 실행한 문 | `first` | `second` | `temp` |
|---|---|---|---|
| `int temp = first;` | 10 | 20 | 10 |
| `first = second;` | 20 | 20 | 10 |
| `second = temp;` | 20 | 10 | 10 |

`first = second;`를 먼저 하면 `first`에 있던 10이 사라집니다. 그래서 10을 `temp`에 먼저 옮겨 둡니다.

</details>

#### 3. 따옴표 고치기

아래 프로그램은 빌드되지 않습니다. 따옴표를 고쳐 출력 예처럼 나오게 하세요. 변수의 자료형은 바꾸지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        char grade = "B";
        string job = '전사';

        Console.WriteLine($"등급: {grade}");
        Console.WriteLine($"직업: {job}");
    }
}
```

**입력 예**

없음

**출력 예**

```text
등급: B
직업: 전사
```

<details><summary>정답</summary>

처음 빌드하면 8줄의 오류 하나만 나옵니다.

```text
Program.cs(8,22): error CS1012: 문자 리터럴에 문자가 너무 많습니다.
```

8줄을 고치고 다시 빌드하면 7줄의 오류가 나옵니다.

```text
Program.cs(7,22): error CS0029: 암시적으로 'string' 형식을 'char' 형식으로 변환할 수 없습니다.
```

컴파일러는 따옴표 안의 글자를 먼저 읽어 나눕니다. 이 단계에서 CS1012가 나오면 자료형을 맞춰 보는 다음 단계로 넘어가지 않아서, CS0029는 8줄을 고친 뒤에야 보입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        char grade = 'B';
        string job = "전사";

        Console.WriteLine($"등급: {grade}");
        Console.WriteLine($"직업: {job}");
    }
}
```

`char`에는 작은따옴표로 감싼 문자 한 개를, `string`에는 큰따옴표로 감싼 문자열을 넣습니다.

</details>

#### 4. 문자열 연결

닉네임 `Jinwoo`와 레벨 12를 변수에 담고, 문자열 연결 `+`로 한 문장을 만들어 출력하세요. 문자열 보간은 쓰지 않습니다.

**입력 예**

없음

**출력 예**

```text
Jinwoo의 레벨은 12입니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string nick = "Jinwoo";
        int level = 12;

        Console.WriteLine(nick + "의 레벨은 " + level + "입니다.");
    }
}
```

`"의 레벨은 "` 끝의 공백이 없으면 `레벨은12`처럼 붙어 출력됩니다.

</details>

#### 5. 소수 자리 맞추기

명중률 `0.87654`를 `double` 변수에 담고, 소수점 아래 한 자리, 두 자리, 세 자리로 출력하세요.

**입력 예**

없음

**출력 예**

```text
F1: 0.9
F2: 0.88
F3: 0.877
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        double hitRate = 0.87654;

        Console.WriteLine($"F1: {hitRate:F1}");
        Console.WriteLine($"F2: {hitRate:F2}");
        Console.WriteLine($"F3: {hitRate:F3}");
    }
}
```

잘리는 자리에서 반올림하므로 `F2`는 `0.876...`의 셋째 자리 6을 올려 `0.88`이 됩니다.

</details>

### 보통

#### 6. 캐릭터 정보창

여섯 변수에 캐릭터 정보를 담고 출력 예처럼 출력하세요. 체력은 천 단위 쉼표, 치명타 확률은 소수점 아래 한 자리로 출력합니다.

닉네임 Jinwoo, 직업 전사, 레벨 15, 체력 1250, 공격력 87, 치명타 확률 12.5

**입력 예**

없음

**출력 예**

```text
==== 캐릭터 정보 ====
닉네임 : Jinwoo
직업   : 전사
레벨   : 15
체력   : 1,250
공격력 : 87
치명타 : 12.5%
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string nick = "Jinwoo";
        string job = "전사";
        int level = 15;
        int hp = 1250;
        int atk = 87;
        double criticalRate = 12.5;

        Console.WriteLine("==== 캐릭터 정보 ====");
        Console.WriteLine($"닉네임 : {nick}");
        Console.WriteLine($"직업   : {job}");
        Console.WriteLine($"레벨   : {level}");
        Console.WriteLine($"체력   : {hp:N0}");
        Console.WriteLine($"공격력 : {atk}");
        Console.WriteLine($"치명타 : {criticalRate:F1}%");
    }
}
```

`%`는 보간 문자열 안에서 특별한 뜻이 없으므로 글자 그대로 출력됩니다.

</details>

#### 7. 자료형 오류 다섯 개 고치기

아래 프로그램은 빌드 오류가 다섯 개 납니다. 각 줄의 오류 코드와 원인을 적고, 변수의 자료형은 그대로 둔 채 값을 고쳐 출력 예처럼 나오게 하세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = 3.0;
        long gold = "500";
        float speed = 2.5;
        char grade = "A";
        bool isBoss = "false";

        Console.WriteLine($"{level} {gold} {speed} {grade} {isBoss}");
    }
}
```

**입력 예**

없음

**출력 예**

```text
3 500 2.5 A False
```

<details><summary>정답</summary>

고치기 전의 빌드 오류는 다음과 같습니다.

```text
Program.cs(7,21): error CS0266: 암시적으로 'double' 형식을 'int' 형식으로 변환할 수 없습니다. 명시적 변환이 있습니다. 캐스트가 있는지 확인하세요.
Program.cs(8,21): error CS0029: 암시적으로 'string' 형식을 'long' 형식으로 변환할 수 없습니다.
Program.cs(9,23): error CS0664: double 형식의 리터럴을 암시적으로 'float' 형식으로 변환할 수 없습니다. 이 형식의 리터럴을 만들려면 'F' 접미사를 사용하세요.
Program.cs(10,22): error CS0029: 암시적으로 'string' 형식을 'char' 형식으로 변환할 수 없습니다.
Program.cs(11,23): error CS0029: 암시적으로 'string' 형식을 'bool' 형식으로 변환할 수 없습니다.
```

| 줄 | 오류 | 원인 | 고친 값 |
|---|---|---|---|
| 7 | CS0266 | `3.0`은 소수점이 있어 `double` 리터럴 | `3` |
| 8 | CS0029 | `"500"`은 문자열 | `500L` |
| 9 | CS0664 | `2.5`는 `double` 리터럴 | `2.5f` |
| 10 | CS0029 | `"A"`는 문자열 | `'A'` |
| 11 | CS0029 | `"false"`는 문자열 | `false` |

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = 3;
        long gold = 500L;
        float speed = 2.5f;
        char grade = 'A';
        bool isBoss = false;

        Console.WriteLine($"{level} {gold} {speed} {grade} {isBoss}");
    }
}
```

`3.0`은 값으로는 3과 같지만 소수점이 있으므로 `double` 리터럴입니다. 컴파일러는 값이 아니라 리터럴의 자료형을 봅니다.

</details>

#### 8. 연결 결과 예측

아래 프로그램의 출력 다섯 줄을 예측하세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("a" + 1 + 2);
        Console.WriteLine(1 + 2 + "a");
        Console.WriteLine("a" + (1 + 2));
        Console.WriteLine(1 + "a" + 2);
        Console.WriteLine(1 + 2 + "a" + 1 + 2);
    }
}
```

**입력 예**

없음

**출력 예**

출력을 직접 적어 보세요.

<details><summary>정답</summary>

```text
a12
3a
a3
1a2
3a12
```

| 줄 | 계산 순서 |
|---|---|
| 1 | `"a" + 1` → `"a1"`, `"a1" + 2` → `"a12"` |
| 2 | `1 + 2` → `3`, `3 + "a"` → `"3a"` |
| 3 | 괄호 `1 + 2` → `3`, `"a" + 3` → `"a3"` |
| 4 | `1 + "a"` → `"1a"`, `"1a" + 2` → `"1a2"` |
| 5 | `1 + 2` → `3`, `3 + "a"` → `"3a"`, 그 뒤는 문자열에 이어 붙여 `"3a12"` |

`+`는 왼쪽부터 계산합니다. 양쪽이 수일 때만 더하고, 한쪽이라도 문자열이면 이어 붙입니다.

</details>

### 어려움

#### 9. 상태창 그리기

일곱 변수에 용사의 상태를 담고, 테두리가 있는 상태창을 출력하세요. 모든 줄의 오른쪽 테두리 `|`가 세로로 맞아야 합니다.

닉네임 Jinwoo, 레벨 15, 체력 820, 최대 체력 1000, 공격력 87, 방어력 40, 골드 1234500

- 닉네임은 13칸 왼쪽 정렬, 수는 13칸 오른쪽 정렬합니다.
- 체력 줄은 `{hp,6} / {maxHp,4}`처럼 두 값을 합쳐 13칸을 만듭니다.
- 골드는 천 단위 쉼표를 넣습니다.

**입력 예**

없음

**출력 예**

```text
+------------------------+
|         상태창         |
+------------------------+
| 닉네임 : Jinwoo        |
| 레벨   :            15 |
| 체력   :    820 / 1000 |
| 공격력 :            87 |
| 방어력 :            40 |
| 골드   :     1,234,500 |
+------------------------+
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string nick = "Jinwoo";
        int level = 15;
        int hp = 820;
        int maxHp = 1000;
        int atk = 87;
        int def = 40;
        int gold = 1234500;

        Console.WriteLine("+------------------------+");
        Console.WriteLine("|         상태창         |");
        Console.WriteLine("+------------------------+");
        Console.WriteLine($"| 닉네임 : {nick,-13} |");
        Console.WriteLine($"| 레벨   : {level,13} |");
        Console.WriteLine($"| 체력   : {hp,6} / {maxHp,4} |");
        Console.WriteLine($"| 공격력 : {atk,13} |");
        Console.WriteLine($"| 방어력 : {def,13} |");
        Console.WriteLine($"| 골드   : {gold,13:N0} |");
        Console.WriteLine("+------------------------+");
    }
}
```

화면에서 한 줄의 너비를 세면 다음과 같습니다.

```text
|  공백  이름 칸  " : "  값 칸  공백  |
1   1      6       3      13     1    1   = 26칸
```

- 이름 칸은 `닉네임`, `공격력`처럼 한글 세 글자이면 6칸입니다. `레벨`, `체력`, `골드`는 두 글자라 4칸이므로 뒤에 공백 두 칸을 넣어 6칸을 맞췄습니다.
- 값 칸은 13칸입니다. 체력 줄은 `{hp,6}` 6칸, `" / "` 3칸, `{maxHp,4}` 4칸을 더해 13칸입니다.
- 테두리 줄은 `+` 두 개 사이에 `-` 24개를 넣어 26칸입니다. 제목 줄도 `상태창` 6칸 양쪽에 공백 9칸씩을 넣어 26칸을 맞췄습니다.

</details>

#### 10. 자료형 고르기

다음 열 가지 게임 값에 알맞은 자료형을 고르고 이유를 적으세요. 그다음 모든 값을 변수나 상수에 담아 출력 예처럼 출력하는 프로그램을 작성하세요.

1. 닉네임 `Kim`
2. 레벨 23
3. 누적 경험치 8500000000
4. 이동 속도 3.5, Unity 스크립트로 옮길 값
5. 치명타 확률 0.15
6. 보스 몬스터인지 여부, 거짓
7. 등급 한 글자 `B`
8. 골드 45000
9. 최대 레벨 99, 게임 중에 절대 바뀌지 않음
10. 무기 이름 `불꽃의 검`

**입력 예**

없음

**출력 예**

```text
닉네임: Kim
레벨: 23
누적 경험치: 8,500,000,000
이동 속도: 3.5
치명타 확률: 0.15
보스 여부: False
등급: B
골드: 45,000
최대 레벨: 99
무기: 불꽃의 검
```

<details><summary>정답</summary>

| 값 | 자료형 | 이유 |
|---|---|---|
| 닉네임 | `string` | 여러 글자 |
| 레벨 | `int` | 정수, 21억을 넘지 않음 |
| 누적 경험치 | `long` | 85억은 `int` 범위를 넘음 |
| 이동 속도 | `float` | 실수, Unity는 `float`를 씀 |
| 치명타 확률 | `double` | 실수 |
| 보스 여부 | `bool` | 참 또는 거짓 |
| 등급 | `char` | 문자 한 개 |
| 골드 | `int` | 정수 |
| 최대 레벨 | `const int` | 바뀌지 않는 정수 |
| 무기 이름 | `string` | 여러 글자, 공백 포함 |

```csharp
using System;

class Program
{
    static void Main()
    {
        const int MaxLevel = 99;

        string nick = "Kim";
        int level = 23;
        long totalExp = 8500000000L;
        float speed = 3.5f;
        double criticalRate = 0.15;
        bool isBoss = false;
        char grade = 'B';
        int gold = 45000;
        string weaponName = "불꽃의 검";

        Console.WriteLine($"닉네임: {nick}");
        Console.WriteLine($"레벨: {level}");
        Console.WriteLine($"누적 경험치: {totalExp:N0}");
        Console.WriteLine($"이동 속도: {speed}");
        Console.WriteLine($"치명타 확률: {criticalRate}");
        Console.WriteLine($"보스 여부: {isBoss}");
        Console.WriteLine($"등급: {grade}");
        Console.WriteLine($"골드: {gold:N0}");
        Console.WriteLine($"최대 레벨: {MaxLevel}");
        Console.WriteLine($"무기: {weaponName}");
    }
}
```

치명타 확률은 `float`로 담아도 출력은 같습니다. Unity로 옮길 값이라는 조건이 있는 이동 속도만 `float`로 정하고, 나머지 실수는 C#의 기본 실수 자료형인 `double`을 썼습니다.

</details>

---

[<< 이전 문서](./01-output.md) / [다음 문서 >>](./03-input.md)

[상위 문서로 돌아가기](./README.md)

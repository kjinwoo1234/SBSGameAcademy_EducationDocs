# Chapter 05 조건문

## 학습 목표

- `if`, `if-else`, `else if`로 조건에 따라 다른 문을 실행할 수 있다.
- 조건의 순서가 결과를 바꾸는 이유를 설명할 수 있다.
- `if` 안에 `if`를 넣거나 논리 연산자로 조건을 합칠 수 있다.
- 블록 안에서 만든 변수의 유효 범위를 설명할 수 있다.
- 조건 연산자 `? :`로 값을 고를 수 있다.
- `switch`와 `case`, `default`, `break`를 쓸 수 있다.

## 본문

### 05-1 조건문이 필요한 이유

지금까지 만든 프로그램은 위에서 아래로 모든 문을 한 번씩 실행했습니다. 입력이 무엇이든 실행되는 문은 같았습니다. 점수를 입력받아 60점 이상이면 합격을 알려 주는 프로그램을 지금까지 배운 것만으로 만들어 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        Console.WriteLine("합격입니다.");
    }
}
```

**실행 결과** (입력: 90)

```text
점수 입력: 90
합격입니다.
```

**실행 결과** (입력: 30)

```text
점수 입력: 30
합격입니다.
```

- 90점을 넣어도, 30점을 넣어도 `합격입니다.`가 나옵니다.
- `Console.WriteLine("합격입니다.");`는 점수와 상관없이 언제나 실행되는 문이기 때문입니다.

`int.Parse(Console.ReadLine())` 줄에는 초록 물결선 경고 CS8604가 보일 수 있습니다. Chapter 03의 03-6에서 본 경고로, 입력이 없을 수도 있다는 알림이고 실행에는 문제가 없습니다. 뜻은 Chapter 26에서 다룹니다.

원하는 동작은 "점수가 60 이상이면 합격, 아니면 불합격"입니다. 실행할 문을 상황에 따라 고르는 문법이 필요합니다. 이것이 **조건문**입니다. 조건문은 **조건식**을 검사해서, 그 결과에 따라 실행할 문을 고르는 문입니다. 조건식은 `score >= 60`처럼 결과가 `bool`(`true` 또는 `false`)인 식입니다. Chapter 04의 비교 연산자와 논리 연산자가 바로 조건식을 만드는 도구입니다.

프로그램의 흐름을 그림으로 그리면 다음과 같습니다.

```text
          점수 입력
              │
              ▼
       ┌─────────────┐
       │ score >= 60 │
       └─────────────┘
     true │       │ false
          ▼       ▼
     "합격입니다." "불합격입니다."
          │       │
          └───┬───┘
              ▼
          다음 문 실행
```

길이 둘로 갈라졌다가 다시 만납니다. 이렇게 실행 흐름이 여러 갈래로 나뉘는 것을 **분기**라고 합니다. 조건문을 다른 말로 분기문이라고도 부릅니다. 게임에는 분기가 끝없이 나옵니다. 체력이 0 이하면 게임 오버, 골드가 충분하면 구매, 레벨이 10 이상이면 전직처럼 모든 판정이 조건문입니다.

### 05-2 조건문 한눈에

C#의 조건문은 다섯 가지 모양으로 씁니다. 하나씩 차례로 다룹니다.

| 모양 | 하는 일 | 쓰는 곳의 예 |
|---|---|---|
| `if` | 조건식이 `true`일 때만 블록을 실행하고, `false`면 건너뜀 | 체력이 0 이하일 때만 쓰러짐 처리 |
| `if-else` | `true`면 `if` 블록, `false`면 `else` 블록. 둘 중 하나만 실행 | 합격 또는 불합격 |
| `else if` | 위에서부터 조건식을 차례로 검사하고, 처음 `true`인 블록 하나만 실행 | 점수 구간별 등급 A, B, C, F |
| `? :` | 조건식에 따라 두 값 중 하나를 고름 | `"생존"`과 `"사망"` 중 하나를 변수에 넣기 |
| `switch` | 값 하나가 어느 `case`와 같은지 보고 그 `case`를 실행 | 메뉴 번호 1, 2, 3 |

### 05-3 `if`

**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다. 모양은 다음과 같습니다.

```text
if (조건식)
{
    조건식이 true일 때 실행할 문
}
```

- `if` 뒤의 괄호 `( )` 안에 조건식을 적습니다. 괄호는 생략할 수 없습니다.
- 중괄호 `{ }`로 묶은 부분을 **블록**이라고 합니다. 블록 안의 문은 모두 함께 실행되거나 함께 건너뜁니다.
- 블록 안의 문은 한 단계(공백 4칸) 들여 씁니다. 들여쓰기는 사람이 읽기 위한 것이고, 실행에 영향을 주지는 않습니다.

체력을 입력받아 0 이하일 때만 쓰러짐 메시지를 출력하는 예입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("용사의 HP: ");
        int hp = int.Parse(Console.ReadLine());

        if (hp <= 0)
        {
            Console.WriteLine("용사가 쓰러졌다!");
            Console.WriteLine("게임 오버");
        }

        Console.WriteLine("턴 종료");
    }
}
```

**실행 결과** (입력: 0)

```text
용사의 HP: 0
용사가 쓰러졌다!
게임 오버
턴 종료
```

**실행 결과** (입력: 30)

```text
용사의 HP: 30
턴 종료
```

- 0을 넣으면 `0 <= 0`이 `true`이므로 블록 안의 두 줄이 모두 실행됩니다.
- 30을 넣으면 `30 <= 0`이 `false`이므로 블록 안의 두 줄을 통째로 건너뜁니다.
- `턴 종료`는 블록 밖에 있으므로 조건식과 상관없이 언제나 실행됩니다. `if` 문이 끝나면 블록 다음 문으로 이어서 실행합니다.

실행 순서를 그림으로 보면 다음과 같습니다.

```text
hp = 0                         hp = 30
──────                         ───────
if (0 <= 0)  → true            if (30 <= 0)  → false
  "용사가 쓰러졌다!" 실행          블록 건너뜀
  "게임 오버" 실행
"턴 종료" 실행                  "턴 종료" 실행
```

**`bool` 변수를 조건식으로 쓰기**

조건식 자리에는 결과가 `bool`인 것이면 무엇이든 올 수 있습니다. `bool` 변수 하나도 조건식이 됩니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("보유 골드: ");
        int gold = int.Parse(Console.ReadLine());

        bool canBuy = gold >= 300;
        Console.WriteLine($"검을 살 수 있는가: {canBuy}");

        if (canBuy)
        {
            Console.WriteLine("검을 구매했습니다.");
        }
    }
}
```

**실행 결과** (입력: 500)

```text
보유 골드: 500
검을 살 수 있는가: True
검을 구매했습니다.
```

**실행 결과** (입력: 100)

```text
보유 골드: 100
검을 살 수 있는가: False
```

- `gold >= 300`의 결과를 `bool` 변수 `canBuy`에 담았다가 `if (canBuy)`로 검사합니다.
- `if (canBuy)`는 `if (canBuy == true)`와 같은 뜻입니다. `bool` 변수는 `== true`를 붙이지 않고 그대로 쓰는 것이 보통입니다.
- 조건이 복잡할 때 이렇게 이름 붙은 `bool` 변수에 먼저 담으면 조건식이 무엇을 뜻하는지 읽기 쉬워집니다.

**자주 하는 실수: `==` 자리에 `=` 쓰기**

"체력이 0과 같다"를 `hp = 0`으로 쓰는 실수가 많습니다. `=`는 비교가 아니라 대입입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 30;

        if (hp = 0)
        {
            Console.WriteLine("용사가 쓰러졌다!");
        }

        Console.WriteLine(hp);
    }
}
```

**빌드 오류**

```text
Program.cs(9,13): error CS0029: 암시적으로 'int' 형식을 'bool' 형식으로 변환할 수 없습니다.
```

- `hp = 0`은 `hp`에 0을 넣는 대입식이고, 그 결과는 `int` 값 0입니다.
- `if`의 조건식은 반드시 `bool`이어야 하므로 컴파일러가 "`int`를 `bool`로 바꿀 수 없다"고 알립니다.
- `if (hp == 0)`으로 고치면 빌드됩니다. 같은 이유로 `if (hp)`처럼 숫자를 그대로 조건식에 써도 같은 CS0029 오류가 납니다.

### 05-4 블록과 세미콜론 실수

`if`를 쓸 때 초보자가 가장 많이 하는 실수 두 가지를 실행해서 확인합니다.

**`if (조건식)` 뒤에 세미콜론 붙이기**

문 끝에 `;`를 붙이는 습관 때문에 `if (조건식)` 뒤에도 `;`를 붙이기 쉽습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 30;

        if (hp <= 0);
        {
            Console.WriteLine("용사가 쓰러졌다!");
        }

        Console.WriteLine("턴 종료");
    }
}
```

**빌드 경고**

```text
Program.cs(9,21): warning CS0642: 빈 문에 오류가 있는 것 같습니다.
```

**실행 결과**

```text
용사가 쓰러졌다!
턴 종료
```

- HP가 30인데도 `용사가 쓰러졌다!`가 출력됩니다.
- `;` 하나만 있는 것은 아무 일도 하지 않는 **빈 문**입니다. `if (hp <= 0);`는 "조건이 참이면 빈 문을 실행하라"는 뜻이 되어 `if`가 거기서 끝납니다.
- 그 아래 `{ }` 블록은 `if`와 상관없는 보통 블록이 되어 언제나 실행됩니다.
- 빌드 오류가 아니라 **빌드 경고**이므로 프로그램은 실행됩니다. 컴파일러가 "실수 같다"고 알려 주는 경고는 무시하지 말고 고칩니다. `if (hp <= 0)` 뒤의 `;`를 지우면 됩니다.

**중괄호 없이 쓰기**

`if` 뒤에 실행할 문이 하나뿐이면 중괄호를 생략해도 빌드됩니다. 그런데 이때 `if`에 딸린 문은 바로 다음 문 **하나**뿐입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 30;

        if (hp <= 0)
            Console.WriteLine("용사가 쓰러졌다!");
            Console.WriteLine("게임 오버");

        Console.WriteLine("턴 종료");
    }
}
```

**실행 결과**

```text
게임 오버
턴 종료
```

- `용사가 쓰러졌다!`는 `if`에 딸린 문이라 건너뛰었습니다.
- `게임 오버`는 들여쓰기로는 `if` 안에 있는 것처럼 보이지만, 실제로는 `if`와 상관없는 다음 문이라서 실행되었습니다.
- 컴파일러는 들여쓰기를 보지 않습니다. 어디까지가 `if`에 딸린 문인지는 중괄호로만 정해집니다.

두 실수를 막는 규칙은 하나입니다. **`if` 뒤에는 문이 하나뿐이어도 언제나 중괄호를 붙입니다.** 이 과정의 모든 코드는 이 규칙을 따릅니다.

| 코드 모양 | `if`에 딸린 문 |
|---|---|
| `if (조건식);` | 빈 문 `;` 하나. 아래 블록은 언제나 실행 |
| `if (조건식)` 다음 줄에 문 두 개, 중괄호 없음 | 첫 번째 문 하나 |
| `if (조건식) { 문 두 개 }` | 블록 안의 문 두 개 모두 |

### 05-5 `if-else`

`if`만 쓰면 조건식이 `false`일 때는 아무것도 하지 않습니다. 합격이 아니면 "불합격"이라고 알려 주고 싶다면 **`else`**를 붙입니다. `else`는 "그렇지 않으면"이라는 뜻으로, `if`의 조건식이 `false`일 때 실행할 블록입니다.

```text
if (조건식)
{
    조건식이 true일 때 실행할 문
}
else
{
    조건식이 false일 때 실행할 문
}
```

05-1의 합격 프로그램을 고칩니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score >= 60)
        {
            Console.WriteLine("합격입니다.");
        }
        else
        {
            Console.WriteLine("불합격입니다.");
        }

        Console.WriteLine("채점 끝");
    }
}
```

**실행 결과** (입력: 75)

```text
점수 입력: 75
합격입니다.
채점 끝
```

**실행 결과** (입력: 50)

```text
점수 입력: 50
불합격입니다.
채점 끝
```

**실행 결과** (입력: 60)

```text
점수 입력: 60
합격입니다.
채점 끝
```

- 75는 `75 >= 60`이 `true`라서 `if` 블록만, 50은 `false`라서 `else` 블록만 실행됩니다.
- 60은 `>=`이므로 `true`입니다. 경계에 있는 값은 `>`와 `>=` 중 무엇을 썼는지에 따라 결과가 달라지므로 꼭 따로 실행해 봅니다.
- `if-else`에서는 두 블록 중 **정확히 하나**만 실행됩니다. 둘 다 실행되거나 둘 다 건너뛰는 경우는 없습니다.
- `else`에는 조건식을 쓰지 않습니다. `if`의 조건식이 `false`인 모든 경우가 `else`로 갑니다.

**짝수와 홀수**

Chapter 04의 나머지 연산자 `%`를 조건식에 쓰면 짝수와 홀수를 나눌 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("정수 입력: ");
        int n = int.Parse(Console.ReadLine());

        if (n % 2 == 0)
        {
            Console.WriteLine($"{n}은(는) 짝수입니다.");
        }
        else
        {
            Console.WriteLine($"{n}은(는) 홀수입니다.");
        }
    }
}
```

**실행 결과** (입력: 8)

```text
정수 입력: 8
8은(는) 짝수입니다.
```

**실행 결과** (입력: 7)

```text
정수 입력: 7
7은(는) 홀수입니다.
```

- 2로 나눈 나머지가 0이면 짝수이고, 그 밖의 경우는 모두 홀수입니다.
- 정수는 짝수 아니면 홀수이므로 두 갈래로 충분합니다. 이렇게 경우가 딱 둘로 나뉠 때 `if-else`를 씁니다.

### 05-6 `else if`

경우가 셋 이상이면 **`else if`**로 갈래를 이어 붙입니다. `else if`는 "위의 조건식이 `false`였다면, 이 조건식을 검사하라"는 뜻입니다.

```text
if (조건식1)
{
    조건식1이 true일 때
}
else if (조건식2)
{
    조건식1이 false이고 조건식2가 true일 때
}
else if (조건식3)
{
    조건식1, 2가 false이고 조건식3이 true일 때
}
```

검사는 언제나 위에서 아래로 진행합니다. `true`인 조건식을 만나면 그 블록 하나만 실행하고, 아래에 남은 `else if`는 검사하지 않고 전체를 빠져나갑니다.

점수로 등급을 매깁니다. 90점 이상은 A, 80점 이상은 B, 70점 이상은 C입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score >= 90)
        {
            Console.WriteLine("등급: A");
        }
        else if (score >= 80)
        {
            Console.WriteLine("등급: B");
        }
        else if (score >= 70)
        {
            Console.WriteLine("등급: C");
        }

        Console.WriteLine("판정 끝");
    }
}
```

**실행 결과** (입력: 85)

```text
점수 입력: 85
등급: B
판정 끝
```

**실행 결과** (입력: 50)

```text
점수 입력: 50
판정 끝
```

- 85는 `85 >= 90`이 `false`라서 다음 `else if`로 갑니다. `85 >= 80`이 `true`이므로 `등급: B`를 출력하고 나머지 `else if (score >= 70)`은 검사하지 않습니다.
- 85는 `>= 70`도 만족하지만 C가 출력되지 않습니다. 처음 `true`가 된 블록 하나만 실행되기 때문입니다.
- 50은 세 조건식이 모두 `false`입니다. 실행되는 블록이 하나도 없어서 등급 줄이 아예 나오지 않습니다.

마지막 실행처럼 `else` 없이 `else if`로 끝나면, 모든 조건식이 `false`일 때 아무 일도 일어나지 않습니다. 이렇게 처리하지 못한 경우가 남는 것이 의도한 동작이 아니라면 `else`를 붙여야 합니다.

### 05-7 `else`로 나머지 처리

`else if` 사슬의 맨 끝에 `else`를 붙이면, 위의 조건식이 모두 `false`일 때 실행할 블록이 생깁니다. 05-6의 프로그램에 `else`를 붙여 70점 미만을 F로 처리합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score >= 90)
        {
            Console.WriteLine("등급: A");
        }
        else if (score >= 80)
        {
            Console.WriteLine("등급: B");
        }
        else if (score >= 70)
        {
            Console.WriteLine("등급: C");
        }
        else
        {
            Console.WriteLine("등급: F");
        }

        Console.WriteLine("판정 끝");
    }
}
```

**실행 결과** (입력: 95)

```text
점수 입력: 95
등급: A
판정 끝
```

**실행 결과** (입력: 85)

```text
점수 입력: 85
등급: B
판정 끝
```

**실행 결과** (입력: 72)

```text
점수 입력: 72
등급: C
판정 끝
```

**실행 결과** (입력: 55)

```text
점수 입력: 55
등급: F
판정 끝
```

네 번의 실행에서 어떤 조건식이 검사되었는지 표로 따라가 봅니다. "검사 안 함"은 위에서 이미 `true`가 나와 그 조건식까지 내려가지 않았다는 뜻입니다.

| 입력 | `score >= 90` | `score >= 80` | `score >= 70` | 실행된 블록 |
|---|---|---|---|---|
| 95 | `true` | 검사 안 함 | 검사 안 함 | A |
| 85 | `false` | `true` | 검사 안 함 | B |
| 72 | `false` | `false` | `true` | C |
| 55 | `false` | `false` | `false` | `else`의 F |

- 표의 각 줄에서 `true`는 많아야 하나입니다. 첫 `true`에서 검사가 멈추기 때문입니다.
- `else`가 있으므로 어떤 점수를 넣어도 블록 하나는 반드시 실행됩니다. 등급 줄이 빠지는 일이 없습니다.
- `else if`의 조건식에는 "위의 조건식이 모두 `false`였다"는 사실이 숨어 있습니다. `else if (score >= 80)`까지 내려왔다면 `score`는 이미 90 미만이므로, 이 블록은 실제로 "80 이상 90 미만"을 처리합니다.

`else`는 사슬의 맨 끝에 한 번만 올 수 있습니다. `else` 다음에 `else if`를 쓰면 빌드 오류가 납니다.

### 05-8 조건의 순서

`else if` 사슬은 첫 `true`에서 멈추므로 조건식의 순서가 결과를 바꿉니다. 05-7과 같은 기준을 순서만 바꿔서, 낮은 점수 기준부터 검사해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score >= 70)
        {
            Console.WriteLine("등급: C");
        }
        else if (score >= 80)
        {
            Console.WriteLine("등급: B");
        }
        else if (score >= 90)
        {
            Console.WriteLine("등급: A");
        }
        else
        {
            Console.WriteLine("등급: F");
        }
    }
}
```

**실행 결과** (입력: 95)

```text
점수 입력: 95
등급: C
```

- 95점인데 C가 나옵니다. 빌드 오류도 경고도 없지만 결과가 틀렸습니다.
- 95는 첫 조건식 `95 >= 70`에서 이미 `true`가 되어 `등급: C`를 출력하고 사슬을 빠져나갑니다.
- 70 이상인 점수는 모두 첫 블록에 잡히므로 `등급: B`와 `등급: A` 블록은 어떤 점수를 넣어도 실행되지 않습니다.

```text
점수 0 ────────── 70 ────── 80 ────── 90 ────── 100
                  [ score >= 70 이 전부 가져감  ]
                            [ >= 80 차례가 안 옴 ]
                                      [>= 90 도]
```

`>=`로 구간을 나눌 때는 **기준이 높은 조건식부터** 씁니다. 좁은 구간을 먼저 걸러 내야 넓은 조건식이 나머지를 받습니다. 05-7의 코드가 맞는 순서입니다.

순서와 상관없이 맞게 만들려면 구간의 양쪽 끝을 모두 적는 방법도 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score >= 70 && score < 80)
        {
            Console.WriteLine("등급: C");
        }
        else if (score >= 80 && score < 90)
        {
            Console.WriteLine("등급: B");
        }
        else if (score >= 90)
        {
            Console.WriteLine("등급: A");
        }
        else
        {
            Console.WriteLine("등급: F");
        }
    }
}
```

**실행 결과** (입력: 95)

```text
점수 입력: 95
등급: A
```

- 각 조건식이 자기 구간만 정확히 가리키므로 순서를 바꿔도 결과가 같습니다.
- 대신 식이 길어지고, 경계 숫자를 두 번씩 적어야 해서 오타가 생기기 쉽습니다. 보통은 높은 기준부터 쓰는 05-7의 방식을 씁니다.

### 05-9 `if`를 따로 여러 개 쓸 때와의 차이

`else if` 사슬 대신 `if`를 따로 세 개 쓰면 어떻게 될까요?

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score >= 90)
        {
            Console.WriteLine("등급: A");
        }
        if (score >= 80)
        {
            Console.WriteLine("등급: B");
        }
        if (score >= 70)
        {
            Console.WriteLine("등급: C");
        }
    }
}
```

**실행 결과** (입력: 95)

```text
점수 입력: 95
등급: A
등급: B
등급: C
```

**실행 결과** (입력: 75)

```text
점수 입력: 75
등급: C
```

- 95점에 등급이 세 줄 나옵니다.
- 따로 쓴 `if` 세 개는 서로 상관없는 세 개의 조건문입니다. 앞의 `if`가 `true`였든 `false`였든, 다음 `if`는 언제나 자기 조건식을 검사합니다.
- 95는 세 조건식을 모두 만족하므로 세 블록이 모두 실행됩니다.

| 모양 | 검사하는 조건식 | 실행되는 블록 수 |
|---|---|---|
| `if` - `else if` - `else if` | 첫 `true`까지만 | 0개 또는 1개 |
| `if` - `if` - `if` | 언제나 전부 | 0개에서 3개까지 |

그렇다고 따로 쓴 `if`가 틀린 문법은 아닙니다. 조건들이 서로 상관없어서 **여러 개가 함께 적용될 수 있을 때**는 따로 쓰는 것이 맞습니다. 레벨과 골드에 따라 보상을 주는데 두 보상을 함께 받을 수 있다면 다음처럼 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine());
        Console.Write("골드: ");
        int gold = int.Parse(Console.ReadLine());

        if (level >= 10)
        {
            Console.WriteLine("칭호 '숙련된 모험가'를 얻었습니다.");
        }
        if (gold >= 1000)
        {
            Console.WriteLine("상점 VIP 할인이 적용됩니다.");
        }

        Console.WriteLine("보상 확인 끝");
    }
}
```

**실행 결과** (입력: 12, 1500)

```text
레벨: 12
골드: 1500
칭호 '숙련된 모험가'를 얻었습니다.
상점 VIP 할인이 적용됩니다.
보상 확인 끝
```

**실행 결과** (입력: 3, 1500)

```text
레벨: 3
골드: 1500
상점 VIP 할인이 적용됩니다.
보상 확인 끝
```

- 레벨 조건과 골드 조건은 서로 상관이 없습니다. 하나를 받았다고 다른 하나를 못 받을 이유가 없으므로 `if`를 따로 씁니다.
- 고르는 기준은 이렇습니다. 여러 경우 중 **하나만** 골라야 하면 `else if`, 각 조건을 **각각** 확인해야 하면 따로 쓴 `if`입니다.

### 05-10 논리 연산자로 조건 합치기

Chapter 04의 논리 연산자 `&&`, `||`, `!`를 쓰면 여러 조건을 조건식 하나로 합칠 수 있습니다.

| 연산자 | 뜻 | 조건식의 예 |
|---|---|---|
| `&&` | 그리고. 둘 다 `true`일 때만 `true` | `level >= 10 && gold >= 500` |
| `\|\|` | 또는. 하나라도 `true`면 `true` | `score < 0 \|\| score > 100` |
| `!` | 아니다. `true`와 `false`를 뒤집음 | `!isAlive` |

**`&&`: 두 조건을 모두 만족해야 할 때**

전직하려면 레벨이 10 이상이고, 골드가 500 이상이어야 합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine());
        Console.Write("골드: ");
        int gold = int.Parse(Console.ReadLine());

        if (level >= 10 && gold >= 500)
        {
            Console.WriteLine("전직할 수 있습니다.");
        }
        else
        {
            Console.WriteLine("전직 조건이 부족합니다.");
        }
    }
}
```

**실행 결과** (입력: 12, 800)

```text
레벨: 12
골드: 800
전직할 수 있습니다.
```

**실행 결과** (입력: 12, 300)

```text
레벨: 12
골드: 300
전직 조건이 부족합니다.
```

- 레벨 12, 골드 800은 두 조건이 모두 `true`라서 전직할 수 있습니다.
- 레벨 12, 골드 300은 레벨 조건은 `true`지만 골드 조건이 `false`라서 전체가 `false`입니다.

**`||`: 둘 중 하나만 맞아도 될 때**

점수는 0에서 100 사이여야 합니다. 0보다 작거나, 100보다 크면 잘못된 점수입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("점수 입력: ");
        int score = int.Parse(Console.ReadLine());

        if (score < 0 || score > 100)
        {
            Console.WriteLine("잘못된 점수입니다.");
        }
        else
        {
            Console.WriteLine($"점수 {score}점을 저장했습니다.");
        }
    }
}
```

**실행 결과** (입력: 120)

```text
점수 입력: 120
잘못된 점수입니다.
```

**실행 결과** (입력: -5)

```text
점수 입력: -5
잘못된 점수입니다.
```

**실행 결과** (입력: 85)

```text
점수 입력: 85
점수 85점을 저장했습니다.
```

- 120은 `score > 100`이, -5는 `score < 0`이 `true`라서 둘 다 잘못된 점수입니다.
- 85는 두 조건이 모두 `false`라서 `else`로 갑니다.

**`!`: 조건을 뒤집을 때**

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("용사의 HP: ");
        int hp = int.Parse(Console.ReadLine());

        bool isAlive = hp > 0;

        if (!isAlive)
        {
            Console.WriteLine("용사가 쓰러졌습니다. 마을에서 부활합니다.");
        }
        else
        {
            Console.WriteLine("모험을 계속합니다.");
        }
    }
}
```

**실행 결과** (입력: 0)

```text
용사의 HP: 0
용사가 쓰러졌습니다. 마을에서 부활합니다.
```

**실행 결과** (입력: 45)

```text
용사의 HP: 45
모험을 계속합니다.
```

- HP가 0이면 `isAlive`는 `false`이고, `!isAlive`는 `true`가 되어 부활 메시지가 나옵니다.
- `!isAlive`는 "살아 있지 않다면"이라고 읽습니다.

**자주 하는 실수: 수학식처럼 범위 쓰기**

"점수가 0 이상 100 이하"를 수학처럼 `0 <= score <= 100`으로 쓰면 빌드되지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = 50;

        if (0 <= score <= 100)
        {
            Console.WriteLine("올바른 점수입니다.");
        }
    }
}
```

**빌드 오류**

```text
Program.cs(9,13): error CS0019: '<=' 연산자는 'bool' 및 'int' 형식의 피연산자에 적용할 수 없습니다.
```

- 컴파일러는 왼쪽부터 `0 <= score`를 먼저 계산합니다. 결과는 `bool`인 `true`입니다.
- 그다음 `true <= 100`을 계산하려는데, `bool`과 `int`는 크기를 비교할 수 없어서 오류가 납니다.
- 범위는 두 비교를 `&&`로 이어서 `score >= 0 && score <= 100`이라고 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = 50;

        if (score >= 0 && score <= 100)
        {
            Console.WriteLine("올바른 점수입니다.");
        }
    }
}
```

**실행 결과**

```text
올바른 점수입니다.
```

`&&`와 `||`가 한 조건식에 함께 나오면 Chapter 04의 우선순위대로 `&&`를 먼저 계산합니다. 헷갈리지 않도록 묶고 싶은 부분에 괄호를 칩니다. `(level >= 10 && gold >= 500) || hasTicket`처럼 씁니다.

### 05-11 중첩 `if`

`if`의 블록 안에도 문을 쓸 수 있으므로, 블록 안에 또 다른 `if`를 넣을 수 있습니다. 이것을 **중첩 `if`**라고 합니다. 먼저 확인할 것을 바깥 `if`로, 그 조건이 맞았을 때만 확인할 것을 안쪽 `if`로 씁니다.

포션을 사용하는 과정을 생각해 봅니다.

```text
포션이 있는가?
├─ 아니요 → "포션이 없습니다."
└─ 예 → 체력이 가득 찼는가?
         ├─ 예     → "체력이 이미 가득 찼습니다."
         └─ 아니요 → 체력 30 회복, 포션 1개 사용
```

체력이 가득 찼는지는 포션이 있을 때만 물어볼 의미가 있습니다. 그래서 두 번째 질문은 첫 번째 질문의 "예" 쪽 안에 들어갑니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        const int MaxHp = 100;

        Console.Write("포션 개수: ");
        int potion = int.Parse(Console.ReadLine());
        Console.Write("현재 HP: ");
        int hp = int.Parse(Console.ReadLine());

        if (potion > 0)
        {
            if (hp == MaxHp)
            {
                Console.WriteLine("체력이 이미 가득 찼습니다.");
            }
            else
            {
                int before = hp;
                hp = Math.Min(hp + 30, MaxHp);
                potion--;
                Console.WriteLine($"HP {before} → {hp}, 남은 포션: {potion}");
            }
        }
        else
        {
            Console.WriteLine("포션이 없습니다.");
        }
    }
}
```

**실행 결과** (입력: 0, 50)

```text
포션 개수: 0
현재 HP: 50
포션이 없습니다.
```

**실행 결과** (입력: 2, 100)

```text
포션 개수: 2
현재 HP: 100
체력이 이미 가득 찼습니다.
```

**실행 결과** (입력: 2, 50)

```text
포션 개수: 2
현재 HP: 50
HP 50 → 80, 남은 포션: 1
```

**실행 결과** (입력: 2, 85)

```text
포션 개수: 2
현재 HP: 85
HP 85 → 100, 남은 포션: 1
```

- 포션이 0개면 바깥 `if`가 `false`라서 안쪽 `if`는 검사하지도 않고 `else`의 `포션이 없습니다.`로 갑니다.
- 포션이 있으면 안쪽 `if`가 체력을 확인합니다. 가득 찼으면 포션을 쓰지 않습니다.
- `Math.Min(hp + 30, MaxHp)`는 회복한 값이 최대 체력을 넘지 않게 합니다. 85에 30을 더한 115 대신 100이 됩니다.
- 안쪽 `if`는 한 단계 더 들여 씁니다. 들여쓰기 깊이를 보면 어느 `if` 안에 있는지 한눈에 보입니다.

**`else if`로 펼친 모양과 비교**

같은 판정을 중첩 없이 `else if` 사슬로도 쓸 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        const int MaxHp = 100;

        Console.Write("포션 개수: ");
        int potion = int.Parse(Console.ReadLine());
        Console.Write("현재 HP: ");
        int hp = int.Parse(Console.ReadLine());

        if (potion <= 0)
        {
            Console.WriteLine("포션이 없습니다.");
        }
        else if (hp == MaxHp)
        {
            Console.WriteLine("체력이 이미 가득 찼습니다.");
        }
        else
        {
            int before = hp;
            hp = Math.Min(hp + 30, MaxHp);
            potion--;
            Console.WriteLine($"HP {before} → {hp}, 남은 포션: {potion}");
        }
    }
}
```

**실행 결과** (입력: 2, 50)

```text
포션 개수: 2
현재 HP: 50
HP 50 → 80, 남은 포션: 1
```

- 결과는 중첩 `if`와 같습니다. `else if (hp == MaxHp)`까지 내려왔다면 이미 "포션이 있다"가 정해져 있기 때문입니다.
- 실패하는 경우를 먼저 걸러 내고 마지막에 성공하는 경우를 두면 들여쓰기가 깊어지지 않습니다.

| 모양 | 장점 | 알맞은 때 |
|---|---|---|
| 중첩 `if` | 질문의 순서와 포함 관계가 코드 모양에 그대로 보임 | 바깥 조건이 맞은 뒤에 따로 할 일이 있을 때 |
| `else if`로 펼치기 | 들여쓰기가 얕고 경우가 한 줄씩 나열됨 | 각 경우가 결과 하나로 끝날 때 |

중첩이 세 단계, 네 단계로 깊어지면 읽기 어려워집니다. 그럴 때는 `&&`로 조건을 합치거나 `else if`로 펼칠 수 있는지 먼저 살핍니다.

### 05-12 블록과 유효 범위

변수는 선언한 위치에 따라 쓸 수 있는 곳이 정해집니다. 변수를 쓸 수 있는 코드의 범위를 **유효 범위**라고 합니다. 블록 안에서 선언한 변수의 유효 범위는 선언한 줄부터 그 블록의 `}`까지입니다.

**블록 안에서 만든 변수를 밖에서 쓰기**

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 0;

        if (hp <= 0)
        {
            string message = "용사가 쓰러졌다!";
            Console.WriteLine(message);
        }

        Console.WriteLine(message);
    }
}
```

**빌드 오류**

```text
Program.cs(15,27): error CS0103: 'message' 이름이 현재 컨텍스트에 없습니다.
```

- `message`는 `if` 블록 안에서 선언했으므로 그 블록의 `}`에서 사라집니다.
- 15번 줄은 블록 밖이라 `message`라는 이름이 없습니다. Chapter 01에서 본 CS0103과 같은 오류입니다.

```text
static void Main()
{
    int hp = 0;                       ─┐ hp의 유효 범위
                                       │
    if (hp <= 0)                       │
    {                                  │
        string message = "...";  ─┐    │
        Console.WriteLine(message);│ message의 유효 범위
    }                             ─┘   │
                                       │
    Console.WriteLine(message);   ← 여기는 message 범위 밖
}                                     ─┘
```

블록 밖에서도 쓸 변수는 블록 **앞에서** 선언합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("용사의 HP: ");
        int hp = int.Parse(Console.ReadLine());
        string message;

        if (hp <= 0)
        {
            message = "용사가 쓰러졌다!";
        }
        else
        {
            message = "용사가 버티고 있다.";
        }

        Console.WriteLine(message);
    }
}
```

**실행 결과** (입력: 0)

```text
용사의 HP: 0
용사가 쓰러졌다!
```

**실행 결과** (입력: 70)

```text
용사의 HP: 70
용사가 버티고 있다.
```

- `message`를 `Main`의 블록에서 선언했으므로 `if` 블록 안에서도, 밖에서도 쓸 수 있습니다.
- 바깥 블록의 변수는 안쪽 블록에서 쓸 수 있지만, 안쪽 블록의 변수는 바깥에서 쓸 수 없습니다.

**한쪽 갈래에서만 값을 넣으면**

위 코드에서 `else`를 빼면 어떻게 될까요?

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = 75;
        string result;

        if (score >= 60)
        {
            result = "합격";
        }

        Console.WriteLine(result);
    }
}
```

**빌드 오류**

```text
Program.cs(15,27): error CS0165: 할당되지 않은 'result' 지역 변수를 사용했습니다.
```

- Chapter 02에서 본 CS0165입니다. `score >= 60`이 `false`인 경우에는 `result`에 아무 값도 들어가지 않은 채 출력하게 됩니다.
- 컴파일러는 변수에 실제로 어떤 값이 들어 있는지와 상관없이, 값이 들어가지 않는 **갈래가 하나라도 있으면** 오류로 알립니다.
- 고치는 방법은 둘입니다. `else`를 붙여 모든 갈래에서 값을 넣거나, `string result = "불합격";`처럼 선언할 때 초기값을 줍니다.

**같은 이름을 안쪽 블록에서 다시 선언하기**

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 300;

        if (gold >= 100)
        {
            int gold = 100;
            Console.WriteLine(gold);
        }
    }
}
```

**빌드 오류**

```text
Program.cs(11,17): error CS0136: 이름이 'gold'인 지역 또는 매개 변수는 이 범위에서 선언될 수 없습니다. 해당 이름이 지역 또는 매개 변수를 정의하기 위해 바깥쪽 지역 범위에서 사용되었습니다.
```

- 바깥 블록의 `gold`는 안쪽 블록에서도 유효합니다. 그 안에서 `gold`를 또 선언하면 어느 `gold`를 말하는지 헷갈리므로 C#은 오류로 막습니다.
- 안쪽에서 바깥 `gold`의 값을 바꾸려던 것이라면 `int`를 빼고 `gold = 100;`으로 대입합니다. 다른 값이 필요하다면 `price`처럼 다른 이름을 씁니다.

**나란히 있는 블록은 같은 이름을 써도 된다**

서로 겹치지 않는 두 블록에서는 같은 이름을 각각 선언해도 됩니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("획득 경험치: ");
        int exp = int.Parse(Console.ReadLine());

        if (exp >= 100)
        {
            string text = "레벨 업!";
            Console.WriteLine(text);
        }
        else
        {
            string text = $"레벨 업까지 {100 - exp} 남았습니다.";
            Console.WriteLine(text);
        }
    }
}
```

**실행 결과** (입력: 120)

```text
획득 경험치: 120
레벨 업!
```

**실행 결과** (입력: 40)

```text
획득 경험치: 40
레벨 업까지 60 남았습니다.
```

- `if` 블록의 `text`는 그 블록의 `}`에서 사라지므로, `else` 블록에서 새 `text`를 선언해도 겹치지 않습니다.
- 두 `text`는 이름만 같을 뿐 서로 다른 변수입니다.

| 상황 | 결과 |
|---|---|
| 안쪽 블록의 변수를 블록 밖에서 사용 | CS0103 |
| 바깥 변수를 안쪽 블록에서 사용 | 정상 |
| 바깥 변수와 같은 이름을 안쪽 블록에서 선언 | CS0136 |
| 나란히 있는 두 블록에서 같은 이름을 각각 선언 | 정상 |
| 일부 갈래에서만 값을 넣은 변수를 사용 | CS0165 |

메서드와 함께 쓰는 **지역 변수**의 유효 범위는 Chapter 08에서 다룹니다.

### 05-13 조건 연산자 `? :`

조건에 따라 변수에 넣을 값만 달라지는 경우가 많습니다. `if-else`로 쓰면 다음과 같습니다.

```text
string result;
if (hp > 0)
{
    result = "생존";
}
else
{
    result = "사망";
}
```

여섯 줄이 넘지만 하는 일은 "둘 중 하나를 고른다" 하나뿐입니다. 이럴 때 **조건 연산자** `? :`를 씁니다.

```text
조건식 ? 참일 때의 값 : 거짓일 때의 값
```

- 조건식이 `true`면 `?` 뒤의 값이, `false`면 `:` 뒤의 값이 식 전체의 결과가 됩니다.
- 피연산자가 셋이라서 **삼항 연산자**라고도 부릅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("용사의 HP: ");
        int hp = int.Parse(Console.ReadLine());

        string result = hp > 0 ? "생존" : "사망";
        Console.WriteLine($"상태: {result}");
    }
}
```

**실행 결과** (입력: 30)

```text
용사의 HP: 30
상태: 생존
```

**실행 결과** (입력: 0)

```text
용사의 HP: 0
상태: 사망
```

- `hp > 0`이 `true`면 `"생존"`, `false`면 `"사망"`이 `result`에 들어갑니다.
- `? :`는 **문**이 아니라 값을 만드는 **식**입니다. 그래서 `=`의 오른쪽, 출력하는 괄호 안처럼 값이 필요한 자리에 바로 쓸 수 있습니다.

**숫자 고르기**

두 값의 타입이 같으면 숫자도 고를 수 있습니다. 치명타일 때 공격력의 두 배를 피해로 주는 예입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int atk = 15;

        Console.Write("치명타인가(1: 예, 0: 아니요): ");
        int critical = int.Parse(Console.ReadLine());

        int damage = critical == 1 ? atk * 2 : atk;
        Console.WriteLine($"슬라임에게 {damage}의 피해!");
    }
}
```

**실행 결과** (입력: 1)

```text
치명타인가(1: 예, 0: 아니요): 1
슬라임에게 30의 피해!
```

**실행 결과** (입력: 0)

```text
치명타인가(1: 예, 0: 아니요): 0
슬라임에게 15의 피해!
```

- `critical == 1`이 `true`면 `atk * 2`인 30, `false`면 `atk`인 15가 `damage`에 들어갑니다.
- 두 수 중 큰 값을 고르는 `int bigger = a > b ? a : b;`도 같은 모양입니다.

**문자열 보간 안에서 쓰기**

`? :`를 `$"..."`의 중괄호 안에 바로 쓸 수도 있습니다. 이때 괄호로 감싸지 않으면 빌드되지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 50;

        Console.WriteLine($"상태: {hp > 0 ? "생존" : "사망"}");
    }
}
```

**빌드 오류**

```text
Program.cs(9,32): error CS8076: {'로 시작하는 보간된 식의 닫는 구분 기호 '}'가 없습니다.
Program.cs(9,34): error CS8361: ':'은 보간을 끝내므로 조건식을 문자열 보간에 직접 사용할 수 없습니다. 조건식을 괄호를 묶으세요.
Program.cs(9,51): error CS1003: 구문 오류입니다. ','이(가) 필요합니다.
Program.cs(9,53): error CS1003: 구문 오류입니다. ','이(가) 필요합니다.
```

- Chapter 02에서 `{hitRate:F2}`처럼 중괄호 안의 `:`는 출력 형식을 정하는 표시였습니다. 그래서 컴파일러가 `? :`의 `:`를 형식 표시로 읽어 버립니다.
- 두 번째 줄의 CS8361이 원인과 해결책을 그대로 알려 줍니다. 조건식을 괄호로 묶습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 50;

        Console.WriteLine($"상태: {(hp > 0 ? "생존" : "사망")}");
    }
}
```

**실행 결과**

```text
상태: 생존
```

**중첩하지 않기**

`? :`의 값 자리에 또 `? :`를 넣을 수 있습니다. 빌드도 되고 결과도 맞습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = 85;

        string grade = score >= 90 ? "A" : score >= 80 ? "B" : score >= 70 ? "C" : "F";
        Console.WriteLine($"등급: {grade}");
    }
}
```

**실행 결과**

```text
등급: B
```

- 결과는 맞지만 어느 `:`가 어느 `?`와 짝인지 한눈에 보이지 않습니다.
- 경우가 셋 이상이면 05-7처럼 `else if`를 씁니다. `? :`는 **두 값 중 하나를 고르는 간단한 경우**에만 씁니다.

### 05-14 `switch`

메뉴 번호처럼 **값 하나**가 정해진 몇 개의 값 중 어느 것과 같은지에 따라 갈래를 나눌 때는 **`switch` 문**을 씁니다.

```text
switch (검사할 값)
{
    case 값1:
        검사할 값이 값1과 같을 때 실행할 문
        break;
    case 값2:
        검사할 값이 값2와 같을 때 실행할 문
        break;
    default:
        어느 case와도 같지 않을 때 실행할 문
        break;
}
```

| 부분 | 뜻 |
|---|---|
| `switch (검사할 값)` | 괄호 안의 값 하나를 아래 `case`들과 비교함 |
| `case 값:` | 검사할 값이 이 값과 같으면 여기부터 실행함. 끝에 콜론 `:`을 씀 |
| `break;` | `switch` 전체를 빠져나감 |
| `default:` | 어느 `case`와도 같지 않을 때 실행함. 없어도 됨 |

게임 시작 메뉴입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("=== 용사의 모험 ===");
        Console.WriteLine("1. 시작");
        Console.WriteLine("2. 설정");
        Console.WriteLine("3. 종료");
        Console.Write("번호 선택: ");
        int menu = int.Parse(Console.ReadLine());

        switch (menu)
        {
            case 1:
                Console.WriteLine("모험을 시작합니다.");
                Console.WriteLine("슬라임이 나타났다!");
                break;
            case 2:
                Console.WriteLine("설정 화면입니다.");
                break;
            case 3:
                Console.WriteLine("게임을 종료합니다.");
                break;
            default:
                Console.WriteLine("없는 메뉴입니다.");
                break;
        }

        Console.WriteLine("메뉴 처리 끝");
    }
}
```

**실행 결과** (입력: 1)

```text
=== 용사의 모험 ===
1. 시작
2. 설정
3. 종료
번호 선택: 1
모험을 시작합니다.
슬라임이 나타났다!
메뉴 처리 끝
```

**실행 결과** (입력: 2)

```text
=== 용사의 모험 ===
1. 시작
2. 설정
3. 종료
번호 선택: 2
설정 화면입니다.
메뉴 처리 끝
```

**실행 결과** (입력: 9)

```text
=== 용사의 모험 ===
1. 시작
2. 설정
3. 종료
번호 선택: 9
없는 메뉴입니다.
메뉴 처리 끝
```

- 1을 넣으면 `case 1:` 아래의 두 줄을 실행하고 `break`를 만나 `switch`를 빠져나갑니다. 한 `case` 아래에는 문을 여러 개 쓸 수 있고, 중괄호는 쓰지 않아도 됩니다.
- 2를 넣으면 `case 1:`은 건너뛰고 `case 2:` 아래만 실행합니다.
- 9는 어느 `case`와도 같지 않으므로 `default:` 아래를 실행합니다.
- 어떤 경우든 `switch`가 끝나면 그 다음 문 `메뉴 처리 끝`으로 이어집니다.

`break`는 "여기서 `switch`를 끝내라"는 뜻입니다. `break`를 만나면 아래에 있는 `case`는 보지 않고 `switch`의 닫는 중괄호 다음으로 갑니다.

```text
menu = 2
switch (menu)
{
    case 1:  ← 1과 2는 다름, 건너뜀
    case 2:  ← 같음, 여기부터 실행
        "설정 화면입니다." 출력
        break;  ──────────────┐
    case 3:                    │
    default:                   │
}                              │
"메뉴 처리 끝" 출력  ◀─────────┘
```

같은 메뉴를 `else if`로 쓰면 다음과 같습니다.

```text
if (menu == 1) { ... }
else if (menu == 2) { ... }
else if (menu == 3) { ... }
else { ... }
```

결과는 같지만 `menu ==`가 줄마다 반복됩니다. `switch`는 무엇을 검사하는지가 맨 위에 한 번만 나오고 선택지가 `case`로 나란히 놓여서, 값 하나로 고르는 경우에 더 읽기 쉽습니다. `default:`는 어디에 두어도 동작이 같지만, 보통 맨 끝에 둡니다.

### 05-15 `switch`의 규칙

`switch`에는 C#만의 규칙이 몇 가지 있습니다. 어기면 빌드 오류가 나므로 실제 메시지와 함께 확인합니다.

**`case`는 반드시 `break`로 끝낸다**

```csharp
using System;

class Program
{
    static void Main()
    {
        int menu = 1;

        switch (menu)
        {
            case 1:
                Console.WriteLine("모험을 시작합니다.");
            case 2:
                Console.WriteLine("설정 화면입니다.");
                break;
        }
    }
}
```

**빌드 오류**

```text
Program.cs(11,13): error CS0163: 한 case 레이블('case 1:')에서 다른 case 레이블로 제어를 이동할 수 없습니다.
```

- `case 1:` 아래에 `break`가 없어서, 실행이 그대로 `case 2:` 아래로 흘러 내려갈 수 있습니다.
- 프로그래밍 언어 중에는 이렇게 다음 `case`로 이어서 실행하는 언어도 있습니다. 그런데 `break`를 빠뜨린 실수인 경우가 대부분이라 C#은 아예 빌드 오류로 막습니다.
- `case 1:`의 `Console.WriteLine` 다음 줄에 `break;`를 넣으면 고쳐집니다.

**마지막 `default`에도 `break`가 필요하다**

맨 마지막 갈래는 아래에 더 내려갈 `case`가 없지만 그래도 `break`를 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int menu = 9;

        switch (menu)
        {
            case 1:
                Console.WriteLine("게임을 시작합니다.");
                break;
            default:
                Console.WriteLine("잘못된 번호입니다.");
        }
    }
}
```

**빌드 오류**

```text
Program.cs(14,13): error CS8070: 최종 case 레이블('default:')의 스위치에서 제어를 이동할 수 없습니다.
```

- 마지막 `default:`도 `break`로 끝나야 합니다. 모든 `case`와 `default`는 `break`로 끝낸다고 기억합니다.

**같은 `case` 값을 두 번 쓸 수 없다**

```csharp
using System;

class Program
{
    static void Main()
    {
        int menu = 1;

        switch (menu)
        {
            case 1:
                Console.WriteLine("게임을 시작합니다.");
                break;
            case 1:
                Console.WriteLine("설정 화면입니다.");
                break;
        }
    }
}
```

**빌드 오류**

```text
Program.cs(14,13): error CS0152: switch 문에 '1' 레이블 값을 사용하는 경우가 여러 개 포함되어 있습니다.
```

- `menu`가 1일 때 어느 `case`를 실행할지 정할 수 없으므로 오류입니다. 메뉴를 복사해 붙여 넣고 번호를 고치지 않았을 때 자주 납니다.

**`case`를 겹쳐 쓰기**

여러 값에서 같은 일을 해야 한다면 `case` 줄을 위아래로 겹쳐 씁니다. 1부터 7까지 요일 번호를 받아 평일과 주말을 나눕니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("요일 번호(1: 월요일 ~ 7: 일요일): ");
        int day = int.Parse(Console.ReadLine());

        switch (day)
        {
            case 1:
            case 2:
            case 3:
            case 4:
            case 5:
                Console.WriteLine("평일: 일일 퀘스트가 열립니다.");
                break;
            case 6:
            case 7:
                Console.WriteLine("주말: 경험치 두 배 이벤트!");
                break;
            default:
                Console.WriteLine("1부터 7까지만 입력하세요.");
                break;
        }
    }
}
```

**실행 결과** (입력: 3)

```text
요일 번호(1: 월요일 ~ 7: 일요일): 3
평일: 일일 퀘스트가 열립니다.
```

**실행 결과** (입력: 7)

```text
요일 번호(1: 월요일 ~ 7: 일요일): 7
주말: 경험치 두 배 이벤트!
```

**실행 결과** (입력: 8)

```text
요일 번호(1: 월요일 ~ 7: 일요일): 8
1부터 7까지만 입력하세요.
```

- `case 1:`부터 `case 5:`까지는 아래에 문이 하나도 없는 빈 `case`입니다. 문이 없는 `case`는 바로 아래 `case`와 같은 갈래가 되므로 CS0163 오류가 나지 않습니다.
- 3을 넣으면 `case 3:`에 걸리고, 그 갈래의 문인 `평일: ...`을 실행합니다.
- `case 1: case 2:`처럼 한 줄에 이어 써도 되지만, 한 줄에 하나씩 쓰는 편이 읽기 쉽습니다.

`case` 값에는 문자도 쓸 수 있습니다. 대문자와 소문자를 같은 뜻으로 받을 때 겹쳐 쓰기가 자주 쓰입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        char answer = 'Y';

        switch (answer)
        {
            case 'y':
            case 'Y':
                Console.WriteLine("저장했습니다.");
                break;
            case 'n':
            case 'N':
                Console.WriteLine("저장하지 않았습니다.");
                break;
            default:
                Console.WriteLine("y 또는 n으로 답하세요.");
                break;
        }
    }
}
```

**실행 결과**

```text
저장했습니다.
```

- `'Y'`는 `case 'Y':`와 같으므로 `case 'y':`와 함께 묶인 갈래를 실행합니다.
- `answer`를 `'n'`으로 바꾸면 `저장하지 않았습니다.`가, `'q'`로 바꾸면 `default`의 문장이 나옵니다.

**`case` 값은 상수여야 한다**

`case` 뒤에는 빌드할 때 값이 정해지는 것만 올 수 있습니다. 리터럴(`1`, `'Y'`)과 `const` 상수가 그렇습니다. 실행 중에 값이 바뀔 수 있는 변수는 쓸 수 없습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int menu = 1;
        int start = 1;

        switch (menu)
        {
            case start:
                Console.WriteLine("게임을 시작합니다.");
                break;
        }
    }
}
```

**빌드 오류**

```text
Program.cs(12,18): error CS9135: 'int' 형식의 상수 값이 필요
```

`start`를 Chapter 02의 `const` 상수로 바꾸면 빌드됩니다. 상수 이름은 PascalCase로 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        const int Start = 1;
        const int Quit = 2;
        int menu = 1;

        switch (menu)
        {
            case Start:
                Console.WriteLine("게임을 시작합니다.");
                break;
            case Quit:
                Console.WriteLine("게임을 종료합니다.");
                break;
        }
    }
}
```

**실행 결과**

```text
게임을 시작합니다.
```

- `const`로 만든 `Start`는 값이 1로 고정되어 바뀌지 않으므로 `case`에 쓸 수 있습니다.
- `case 1:`보다 `case Start:`가 무엇을 뜻하는지 잘 보입니다. 숫자마다 이름을 붙이는 더 좋은 방법인 `enum`과 `switch`를 함께 쓰는 방법은 Chapter 29에서 다룹니다.

| 규칙 | 어기면 |
|---|---|
| 문이 있는 `case`는 `break`로 끝냄 | CS0163 |
| 마지막 `case`나 `default`도 `break`로 끝냄 | CS8070 |
| 같은 `case` 값은 한 번만 | CS0152 |
| `case` 값은 리터럴이나 `const` 상수 | CS9135 |
| 문이 없는 `case`는 아래 `case`와 겹쳐짐 | 정상 |

### 05-16 문자열 `switch`와 선택 기준

`switch`의 검사할 값으로 문자열도 쓸 수 있습니다. 전투에서 명령어를 글자로 입력받습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("명령 입력(attack, heal, run): ");
        string command = Console.ReadLine();
        command = command.ToLower();

        switch (command)
        {
            case "attack":
                Console.WriteLine("용사가 슬라임을 공격했다!");
                break;
            case "heal":
                Console.WriteLine("용사가 포션을 마셨다.");
                break;
            case "run":
                Console.WriteLine("용사가 도망쳤다.");
                break;
            default:
                Console.WriteLine($"'{command}'은(는) 없는 명령입니다.");
                break;
        }
    }
}
```

**실행 결과** (입력: attack)

```text
명령 입력(attack, heal, run): attack
용사가 슬라임을 공격했다!
```

**실행 결과** (입력: HEAL)

```text
명령 입력(attack, heal, run): HEAL
용사가 포션을 마셨다.
```

**실행 결과** (입력: jump)

```text
명령 입력(attack, heal, run): jump
'jump'은(는) 없는 명령입니다.
```

- 문자열 `case`는 Chapter 04의 문자열 `==`처럼 글자가 하나도 빠짐없이 같을 때만 일치합니다.
- `HEAL`은 Chapter 03의 `ToLower()`로 `heal`이 된 뒤 비교되므로 `case "heal":`에 걸립니다.
- 입력 줄과 `ToLower()` 줄의 초록 물결선 경고는 Chapter 03에서 본 것과 같은 종류의 null 알림입니다. 실행에는 문제가 없습니다.

`ToLower()` 줄을 빼고 `Attack`을 넣으면 어떻게 되는지 확인합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("명령 입력(attack, heal, run): ");
        string command = Console.ReadLine();

        switch (command)
        {
            case "attack":
                Console.WriteLine("용사가 슬라임을 공격했다!");
                break;
            default:
                Console.WriteLine($"'{command}'은(는) 없는 명령입니다.");
                break;
        }
    }
}
```

**실행 결과** (입력: Attack)

```text
명령 입력(attack, heal, run): Attack
'Attack'은(는) 없는 명령입니다.
```

- `"Attack"`과 `"attack"`은 대문자 하나가 달라서 다른 문자열입니다.
- 사람이 입력하는 글자는 대소문자와 앞뒤 공백이 제멋대로이므로, 비교하기 전에 `Trim()`과 `ToLower()`로 모양을 맞춰 두는 것이 좋습니다.

**`if` 계열과 `switch` 고르기**

| 기준 | `if`, `else if` | `switch` |
|---|---|---|
| 검사하는 것 | 결과가 `bool`인 조건식이면 무엇이든 | 값 하나가 어느 `case` 값과 같은지 |
| 범위 검사 (`>= 90`) | 할 수 있음 | 이 과정에서는 쓰지 않음 |
| 여러 변수를 함께 검사 (`level >= 10 && gold >= 500`) | 할 수 있음 | 할 수 없음 |
| 정해진 값 여러 개 중 고르기 | 할 수 있지만 `x ==`가 반복됨 | 선택지가 나란히 보여 읽기 쉬움 |
| 알맞은 예 | 점수 등급, 체력 판정, 구매 조건 | 메뉴 번호, 명령어, 요일, y/n 대답 |

- C#에는 `case` 자리에 범위를 쓰는 문법도 있지만 이 과정에서는 쓰지 않습니다. 범위는 `else if`로 나눕니다.
- 판단 순서는 간단합니다. "이 값이 1이냐, 2냐, 3이냐"처럼 **같은지**를 묻는다면 `switch`, "얼마 이상이냐", "그리고/또는"을 묻는다면 `if` 계열입니다.

메뉴에서 잘못된 번호를 넣었을 때 다시 입력받게 하는 반복은 Chapter 06에서 다룹니다.

## 연습문제

입력은 한 줄에 값 하나씩 받습니다. 정답 코드는 입력 안내 문구 없이 결과만 출력하므로, 출력 예는 프로그램이 출력하는 내용 그대로입니다.

### 쉬움

#### 1. 짝수와 홀수

정수 하나를 입력받아 `7: 홀수`처럼 짝수인지 홀수인지 함께 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
7: 홀수
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = int.Parse(Console.ReadLine());

        if (n % 2 == 0)
        {
            Console.WriteLine($"{n}: 짝수");
        }
        else
        {
            Console.WriteLine($"{n}: 홀수");
        }
    }
}
```

2로 나눈 나머지가 0인지로 나눕니다. 경우가 둘뿐이므로 `if-else`를 씁니다.

</details>

#### 2. 등급 매기기

점수를 입력받아 90점 이상 `A`, 80점 이상 `B`, 70점 이상 `C`, 60점 이상 `D`, 그 밖에는 `F`를 출력하세요.

**입력 예**

```text
64
```

**출력 예**

```text
등급: D
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int score = int.Parse(Console.ReadLine());

        if (score >= 90)
        {
            Console.WriteLine("등급: A");
        }
        else if (score >= 80)
        {
            Console.WriteLine("등급: B");
        }
        else if (score >= 70)
        {
            Console.WriteLine("등급: C");
        }
        else if (score >= 60)
        {
            Console.WriteLine("등급: D");
        }
        else
        {
            Console.WriteLine("등급: F");
        }
    }
}
```

기준이 높은 조건식부터 씁니다. 64는 위의 세 조건식이 `false`이고 `score >= 60`에서 `true`가 됩니다.

</details>

#### 3. 던전 입장

레벨과 골드를 차례로 입력받아, 레벨이 10 이상이고 골드가 500 이상이면 `던전에 입장합니다.`, 아니면 `입장 조건이 부족합니다.`를 출력하세요.

**입력 예**

```text
15
300
```

**출력 예**

```text
입장 조건이 부족합니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int level = int.Parse(Console.ReadLine());
        int gold = int.Parse(Console.ReadLine());

        if (level >= 10 && gold >= 500)
        {
            Console.WriteLine("던전에 입장합니다.");
        }
        else
        {
            Console.WriteLine("입장 조건이 부족합니다.");
        }
    }
}
```

레벨 15는 조건을 만족하지만 골드 300이 부족하므로 `&&` 전체가 `false`입니다.

</details>

#### 4. 조건 연산자로 큰 수 고르기

정수 두 개를 입력받아 큰 수를 출력하세요. `if` 대신 조건 연산자 `? :`를 쓰세요.

**입력 예**

```text
8
3
```

**출력 예**

```text
큰 수: 8
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = int.Parse(Console.ReadLine());
        int b = int.Parse(Console.ReadLine());

        int max = a > b ? a : b;
        Console.WriteLine($"큰 수: {max}");
    }
}
```

`a > b`가 `true`면 `a`, `false`면 `b`가 `max`에 들어갑니다.

</details>

#### 5. 메뉴 선택

메뉴 번호를 입력받아 `1`이면 `새 게임`, `2`면 `이어하기`, `3`이면 `종료`, 그 밖의 번호면 `잘못된 번호`를 출력하세요. `switch`를 쓰세요.

**입력 예**

```text
2
```

**출력 예**

```text
이어하기
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int menu = int.Parse(Console.ReadLine());

        switch (menu)
        {
            case 1:
                Console.WriteLine("새 게임");
                break;
            case 2:
                Console.WriteLine("이어하기");
                break;
            case 3:
                Console.WriteLine("종료");
                break;
            default:
                Console.WriteLine("잘못된 번호");
                break;
        }
    }
}
```

`default`를 포함해 모든 갈래를 `break`로 끝냅니다.

</details>

### 보통

#### 6. 세 수 중 가장 큰 수

정수 세 개를 입력받아 가장 큰 수를 출력하세요. `Math.Max` 없이 `if`만 쓰세요.

**입력 예**

```text
4
9
7
```

**출력 예**

```text
가장 큰 수: 9
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = int.Parse(Console.ReadLine());
        int b = int.Parse(Console.ReadLine());
        int c = int.Parse(Console.ReadLine());

        int max = a;

        if (b > max)
        {
            max = b;
        }
        if (c > max)
        {
            max = c;
        }

        Console.WriteLine($"가장 큰 수: {max}");
    }
}
```

처음에는 `a`를 가장 큰 수로 두고, `b`와 `c`를 차례로 비교해 더 크면 바꿉니다. 두 비교는 각각 확인해야 하므로 `else if`가 아니라 따로 쓴 `if`입니다.

</details>

#### 7. 가위바위보

두 플레이어의 선택을 `가위`, `바위`, `보` 중 하나로 한 줄씩 입력받아 결과를 출력하세요. 비기면 `무승부`, 첫 번째가 이기면 `플레이어 1 승리`, 두 번째가 이기면 `플레이어 2 승리`입니다.

**입력 예**

```text
가위
보
```

**출력 예**

```text
플레이어 1 승리
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string p1 = Console.ReadLine();
        string p2 = Console.ReadLine();

        if (p1 == p2)
        {
            Console.WriteLine("무승부");
        }
        else if ((p1 == "가위" && p2 == "보") || (p1 == "바위" && p2 == "가위") || (p1 == "보" && p2 == "바위"))
        {
            Console.WriteLine("플레이어 1 승리");
        }
        else
        {
            Console.WriteLine("플레이어 2 승리");
        }
    }
}
```

비기는 경우를 먼저 걸러 내면, 남은 경우는 1번이 이기거나 2번이 이기거나 둘 중 하나입니다. 1번이 이기는 세 경우만 `||`로 묶고 나머지는 `else`로 처리합니다.

</details>

#### 8. 윤년 판별

연도를 입력받아 윤년인지 출력하세요. 4로 나누어떨어지고 100으로 나누어떨어지지 않거나, 400으로 나누어떨어지면 윤년입니다.

**입력 예**

```text
1900
```

**출력 예**

```text
1900년은 평년입니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int year = int.Parse(Console.ReadLine());

        if ((year % 4 == 0 && year % 100 != 0) || year % 400 == 0)
        {
            Console.WriteLine($"{year}년은 윤년입니다.");
        }
        else
        {
            Console.WriteLine($"{year}년은 평년입니다.");
        }
    }
}
```

1900은 4로 나누어떨어지지만 100으로도 나누어떨어지고, 400으로는 나누어떨어지지 않으므로 평년입니다. 2000은 400으로 나누어떨어져 윤년이고, 2024는 첫 괄호가 `true`라서 윤년입니다.

</details>

### 어려움

#### 9. 전투 한 턴 판정

용사의 HP, 포션 개수, 슬라임의 HP, 행동 번호를 한 줄씩 입력받아 한 턴의 결과를 출력하세요. 용사의 공격력은 20, 최대 HP는 100입니다.

| 행동 | 상황 | 출력 |
|---|---|---|
| 1 공격 | 공격 후 슬라임 HP가 0 이하 | `슬라임을 쓰러뜨렸다!` |
| 1 공격 | 슬라임 HP가 남음 | `슬라임에게 20의 피해! 남은 HP: 값` |
| 2 포션 | 포션이 없음 | `포션이 없다!` |
| 2 포션 | 용사 HP가 가득 참 | `HP가 이미 가득 찼다!` |
| 2 포션 | 그 밖 | `HP 회복: 이전 → 이후`, HP는 30 회복하고 100을 넘지 않음 |
| 3 도망 | 용사 HP가 30 이상 | `무사히 도망쳤다!` |
| 3 도망 | 용사 HP가 30 미만 | `다리가 풀려 도망치지 못했다!` |
| 그 밖 | | `잘못된 행동이다!` |

**입력 예 1**

```text
40
0
15
2
```

**출력 예 1**

```text
포션이 없다!
```

**입력 예 2**

```text
60
1
35
1
```

**출력 예 2**

```text
슬라임에게 20의 피해! 남은 HP: 15
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        const int Atk = 20;
        const int MaxHp = 100;

        int hp = int.Parse(Console.ReadLine());
        int potion = int.Parse(Console.ReadLine());
        int slimeHp = int.Parse(Console.ReadLine());
        int action = int.Parse(Console.ReadLine());

        switch (action)
        {
            case 1:
                slimeHp -= Atk;
                if (slimeHp <= 0)
                {
                    Console.WriteLine("슬라임을 쓰러뜨렸다!");
                }
                else
                {
                    Console.WriteLine($"슬라임에게 {Atk}의 피해! 남은 HP: {slimeHp}");
                }
                break;
            case 2:
                if (potion <= 0)
                {
                    Console.WriteLine("포션이 없다!");
                }
                else if (hp == MaxHp)
                {
                    Console.WriteLine("HP가 이미 가득 찼다!");
                }
                else
                {
                    int before = hp;
                    hp = Math.Min(hp + 30, MaxHp);
                    Console.WriteLine($"HP 회복: {before} → {hp}");
                }
                break;
            case 3:
                Console.WriteLine(hp >= 30 ? "무사히 도망쳤다!" : "다리가 풀려 도망치지 못했다!");
                break;
            default:
                Console.WriteLine("잘못된 행동이다!");
                break;
        }
    }
}
```

행동 번호처럼 정해진 값으로 고르는 것은 `switch`로, 각 행동 안의 상황 판정은 `if`로 나눕니다. 결과가 두 문장 중 하나인 도망은 `? :`로 짧게 썼습니다. 행동 2 안의 `int before`는 `case 2:`의 `else` 블록 안에서만 쓰는 변수입니다.

</details>

#### 10. 날짜 유효성 검사

연도, 월, 일을 한 줄씩 입력받아 실제로 있는 날짜인지 출력하세요. 1, 3, 5, 7, 8, 10, 12월은 31일, 4, 6, 9, 11월은 30일까지 있고, 2월은 윤년이면 29일, 아니면 28일까지 있습니다. 1부터 12가 아닌 월은 없는 날짜입니다.

**입력 예 1**

```text
2023
2
29
```

**출력 예 1**

```text
2023년 2월 29일은 없는 날짜입니다.
```

**입력 예 2**

```text
2024
2
29
```

**출력 예 2**

```text
2024년 2월 29일은 있는 날짜입니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int year = int.Parse(Console.ReadLine());
        int month = int.Parse(Console.ReadLine());
        int day = int.Parse(Console.ReadLine());

        bool isLeap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
        int lastDay;

        switch (month)
        {
            case 1:
            case 3:
            case 5:
            case 7:
            case 8:
            case 10:
            case 12:
                lastDay = 31;
                break;
            case 4:
            case 6:
            case 9:
            case 11:
                lastDay = 30;
                break;
            case 2:
                lastDay = isLeap ? 29 : 28;
                break;
            default:
                lastDay = 0;
                break;
        }

        if (day >= 1 && day <= lastDay)
        {
            Console.WriteLine($"{year}년 {month}월 {day}일은 있는 날짜입니다.");
        }
        else
        {
            Console.WriteLine($"{year}년 {month}월 {day}일은 없는 날짜입니다.");
        }
    }
}
```

`switch`로 그 달의 마지막 날 `lastDay`를 먼저 정하고, `if`로 일이 1부터 `lastDay` 사이인지 확인합니다. 없는 월은 `lastDay`를 0으로 두어 어떤 일을 넣어도 범위 검사에서 걸러지게 했습니다. `default`까지 모든 갈래에서 `lastDay`에 값을 넣으므로 CS0165가 나지 않습니다.

</details>

---

[<< 이전 문서](./04-operators.md) / [다음 문서 >>](./06-loops.md)

[상위 문서로 돌아가기](./README.md)

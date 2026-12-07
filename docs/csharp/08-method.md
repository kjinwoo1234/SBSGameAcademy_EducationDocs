# Chapter 08 메서드

## 학습 목표

- 메서드를 정의하고 호출할 수 있다.
- 매개변수와 반환값으로 값을 주고받을 수 있다.
- 지역 변수의 유효 범위를 설명할 수 있다.
- 값 전달, `ref`, `out`의 차이를 실행 결과로 설명할 수 있다.
- `int.TryParse`로 잘못된 입력을 걸러 낼 수 있다.
- 오버로딩, 선택적 매개변수, 명명된 인자를 쓸 수 있다.

## 본문

### 08-1 메서드가 필요한 이유

용사가 슬라임, 고블린, 오크를 차례로 공격합니다. 피해는 "공격력 - 방어력, 단 최소 1"로 정합니다. Chapter 04의 `Math.Max`를 쓰면 이 규칙을 한 줄로 쓸 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int heroAtk = 12;

        int slimeDamage = Math.Max(heroAtk - 2, 1);
        Console.WriteLine($"슬라임에게 {slimeDamage} 피해");

        int goblinDamage = Math.Max(heroAtk - 5, 1);
        Console.WriteLine($"고블린에게 {goblinDamage} 피해");

        int orcDamage = Math.Max(heroAtk - 15, 1);
        Console.WriteLine($"오크에게 {orcDamage} 피해");
    }
}
```

**실행 결과**

```text
슬라임에게 10 피해
고블린에게 7 피해
오크에게 1 피해
```

- 슬라임의 방어력은 2, 고블린은 5, 오크는 15입니다.
- 오크는 `12 - 15`가 음수라서 `Math.Max`가 최소값 1을 고릅니다.

프로그램은 잘 돌아갑니다. 그런데 같은 규칙 `Math.Max(공격력 - 방어력, 1)`이 세 군데에 적혀 있습니다. 게임을 고치다가 규칙이 "공격력 × 2 - 방어력, 최소 1"로 바뀌면 세 줄을 모두 고쳐야 합니다. 한 줄이라도 빠뜨리면 어떻게 되는지 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int heroAtk = 12;

        int slimeDamage = Math.Max(heroAtk * 2 - 2, 1);
        Console.WriteLine($"슬라임에게 {slimeDamage} 피해");

        int goblinDamage = Math.Max(heroAtk * 2 - 5, 1);
        Console.WriteLine($"고블린에게 {goblinDamage} 피해");

        int orcDamage = Math.Max(heroAtk - 15, 1);
        Console.WriteLine($"오크에게 {orcDamage} 피해");
    }
}
```

**실행 결과**

```text
슬라임에게 22 피해
고블린에게 19 피해
오크에게 1 피해
```

- 슬라임과 고블린은 새 규칙으로 계산했습니다.
- 오크 줄은 고치지 않아서 옛 규칙 그대로 1이 나옵니다. 새 규칙이라면 `24 - 15 = 9`여야 합니다.
- 빌드 오류도 경고도 없습니다. 컴파일러는 어느 줄이 같은 규칙이어야 하는지 모르기 때문입니다.

같은 계산을 여러 곳에 복사해 두면 고칠 곳도 여러 곳이 되고, 하나를 빠뜨려도 아무도 알려 주지 않습니다. 계산을 **한곳에 한 번만 적고 이름을 붙여 두었다가, 필요한 곳에서 이름으로 불러 쓰면** 이 문제가 사라집니다.

**수학의 함수와 비교하기**

수학 시간에 본 함수 f(x) = 2x + 1을 떠올려 봅니다.

```text
f(x) = 2x + 1      ← 규칙을 한 번 적어 둔다
f(3)  = 7          ← 이름 f에 3을 넣으면 결과 7이 나온다
f(10) = 21         ← 같은 규칙을 몇 번이든 다시 쓴다
```

규칙은 한 번만 적었고, 쓸 때는 `f(3)`, `f(10)`처럼 이름 뒤 괄호에 값만 넣습니다. 규칙이 바뀌면 f(x)의 정의 한 줄만 고치면 됩니다. C#에서 이런 묶음을 **메서드**(method)라고 합니다. 메서드는 하나의 일을 하는 문들을 묶어 이름을 붙인 것입니다.

| 수학의 함수 | C#의 메서드 | 뜻 |
|---|---|---|
| f | 메서드 이름 | 묶음을 부르는 이름 |
| x | 매개변수 | 넣어 준 값을 받는 변수 |
| f(3)의 3 | 인자 | 부를 때 넣는 값 |
| f(3)의 결과 7 | 반환값 | 메서드가 돌려주는 값 |

**이미 써 온 메서드**

메서드는 처음 보는 것이 아닙니다. 지금까지 써 온 `Console.WriteLine`, `int.Parse`, `Math.Max`가 모두 메서드입니다. .NET을 만든 사람들이 미리 만들어 둔 메서드를 우리는 이름과 괄호로 불러 썼습니다.

| 호출 | 괄호에 넣는 값 | 하는 일 | 돌려주는 값 |
|---|---|---|---|
| `Console.WriteLine("안녕")` | 문자열 하나 | 콘솔에 출력하고 줄을 바꿈 | 없음 |
| `int.Parse("42")` | 문자열 하나 | 정수로 변환 | `42` |
| `Math.Max(3, 7)` | 수 두 개 | 큰 쪽을 고름 | `7` |
| `name.ToUpper()` | 없음 | 대문자로 바꾼 문자열을 만듦 | 새 문자열 |

`Math.Max` 안에서 어떤 문이 실행되는지 몰라도 우리는 이 메서드를 잘 써 왔습니다. 이름과 넣을 값, 돌려받을 값만 알면 되기 때문입니다. 이제 메서드를 직접 만듭니다. 직접 만든 메서드도 똑같이 이름과 괄호로 부릅니다.

메서드를 쓰면 얻는 것은 세 가지입니다.

- **고칠 곳이 한곳**: 규칙이 바뀌면 메서드 한 곳만 고칩니다.
- **이름이 설명**: `CalcDamage(12, 5)`라는 이름만 보고도 피해를 계산한다는 것을 압니다.
- **다시 쓰기**: 한 번 만든 메서드를 몇 번이든 부릅니다.

### 08-2 메서드 정의와 호출

메서드를 만드는 것을 **정의**한다고 하고, 만든 메서드를 이름으로 불러 실행하는 것을 **호출**한다고 합니다. 가장 간단한 메서드부터 만듭니다. 구분선을 출력하는 `PrintLine` 메서드입니다.

```csharp
using System;

class Program
{
    static void PrintLine()
    {
        Console.WriteLine("====================");
    }

    static void Main()
    {
        PrintLine();
        Console.WriteLine("용사의 모험");
        PrintLine();
        Console.WriteLine("1. 시작");
        Console.WriteLine("2. 종료");
        PrintLine();
    }
}
```

**실행 결과**

```text
====================
용사의 모험
====================
1. 시작
2. 종료
====================
```

- 구분선을 출력하는 `Console.WriteLine`은 한 번만 적었는데 구분선은 세 번 나옵니다. `PrintLine();`을 세 번 호출했기 때문입니다.
- 구분선 모양을 `-`로 바꾸고 싶으면 `PrintLine` 안의 한 줄만 고치면 됩니다.

**정의의 모양**

```text
static  void  PrintLine  ( )
  │      │       │       └── 매개변수 목록: 지금은 비어 있음
  │      │       └────────── 메서드 이름
  │      └────────────────── 반환형: void는 돌려주는 값이 없다는 뜻
  └───────────────────────── 지금은 그대로 붙입니다
{
    Console.WriteLine("====================");   ← 본문: 호출될 때 실행할 문
}
```

- 첫 줄을 **메서드 머리**라고 부르고, 그 아래 `{ }` 안을 **메서드 본문**이라고 부릅니다.
- `static`은 지금은 그대로 붙입니다. 뜻은 Chapter 11에서 다룹니다.
- `void`는 "돌려주는 값이 없다"는 뜻입니다. 값을 돌려주는 메서드는 08-4에서 만듭니다.
- 이름 뒤의 `( )`는 비어 있어도 반드시 적습니다.
- 머리 끝에는 `;`를 붙이지 않습니다. 머리 바로 아래에 본문 `{ }`가 옵니다.

**메서드를 적는 자리**

메서드는 `class Program`의 `{ }` 안, `Main` 바깥에 `Main`과 나란히 적습니다. 사실 `Main`도 메서드입니다. Chapter 01부터 써 온 `static void Main()`이 `Main`이라는 이름의 메서드 머리였고, 프로그램은 언제나 `Main` 메서드부터 실행을 시작합니다.

```text
class Program
{
    static void PrintLine()      ┐
    {                            │ 메서드 하나
        ...                      │
    }                            ┘

    static void Main()           ┐
    {                            │ 메서드 하나: 프로그램이 여기서 시작
        ...                      │
    }                            ┘
}
```

**호출의 흐름**

`PrintLine();`을 만나면 실행이 `PrintLine`의 본문으로 건너가 그 안의 문을 실행합니다. 본문의 닫는 `}`에 닿으면 호출했던 자리로 돌아와 다음 문을 이어서 실행합니다.

```text
Main                                  PrintLine
① PrintLine(); ────────────────────▶  Console.WriteLine("====...");
                ◀────────────────────  } 에 닿으면 돌아옴
② Console.WriteLine("용사의 모험");
③ PrintLine(); ────────────────────▶  Console.WriteLine("====...");
                ◀────────────────────  }
④ Console.WriteLine("1. 시작");
⑤ Console.WriteLine("2. 종료");
⑥ PrintLine(); ────────────────────▶  Console.WriteLine("====...");
                ◀────────────────────  }
⑦ Main의 } 에 닿으면 프로그램 끝
```

**정의만 하고 호출하지 않으면**

메서드를 정의해 두기만 하면 그 안의 문은 실행되지 않습니다. 호출해야 실행됩니다.

```csharp
using System;

class Program
{
    static void PrintTitle()
    {
        Console.WriteLine("*** 용사의 모험 ***");
    }

    static void Main()
    {
        Console.WriteLine("프로그램 시작");
        Console.WriteLine("프로그램 끝");
    }
}
```

**실행 결과**

```text
프로그램 시작
프로그램 끝
```

- `PrintTitle`은 정의만 되어 있고 어디에서도 호출하지 않았습니다. 그래서 `*** 용사의 모험 ***`은 출력되지 않습니다.
- 메서드 정의는 "이런 일을 할 수 있다"는 준비일 뿐이고, 실제 실행은 호출하는 순간에 일어납니다.

**정의하는 순서**

메서드를 `Main` 아래에 정의해도 됩니다. 컴파일러는 클래스 안의 메서드를 모두 알고 나서 호출을 확인하기 때문입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("모험을 시작합니다.");
        PrintEnding();
    }

    static void PrintEnding()
    {
        Console.WriteLine("모험이 끝났습니다.");
    }
}
```

**실행 결과**

```text
모험을 시작합니다.
모험이 끝났습니다.
```

실행 순서는 적은 순서가 아니라 호출한 순서입니다. 이 과정의 예제는 읽기 쉽도록 메서드를 `Main` 위에 적습니다.

**자주 하는 실수**

메서드 이름을 잘못 적으면 그런 이름이 없다는 오류가 납니다.

```csharp
using System;

class Program
{
    static void PrintLine()
    {
        Console.WriteLine("====================");
    }

    static void Main()
    {
        PrintLnie();
    }
}
```

**빌드 결과**

```text
Program.cs(12,9): error CS0103: 'PrintLnie' 이름이 현재 컨텍스트에 없습니다.
```

- `PrintLine`을 `PrintLnie`로 잘못 적었습니다. Chapter 01에서 본 CS0103과 같은 오류입니다.
- 대소문자도 구분하므로 `printLine();`도 같은 오류가 납니다.

호출할 때 괄호를 빠뜨려도 오류가 납니다.

```csharp
using System;

class Program
{
    static void PrintLine()
    {
        Console.WriteLine("====================");
    }

    static void Main()
    {
        PrintLine;
    }
}
```

**빌드 결과**

```text
Program.cs(12,9): error CS0201: 대입, 호출, 증가, 감소 및 새 개체 식만 문으로 사용할 수 있습니다.
```

- 괄호가 없으면 호출이 아니라 메서드 이름만 적은 것이 됩니다. 이름만으로는 아무 일도 하지 않는 문이라서 오류가 납니다.
- 넣을 값이 없어도 호출에는 `PrintLine();`처럼 빈 괄호를 붙입니다.

**메서드 이름 짓기**

메서드 이름은 하는 일을 나타내는 동사로 시작하고, 단어마다 첫 글자를 대문자로 쓰는 PascalCase로 적습니다. 변수 이름(camelCase)과 첫 글자로 구분됩니다.

| 좋은 이름 | 하는 일 | 피할 이름 |
|---|---|---|
| `PrintLine` | 구분선 출력 | `Line`, `printline` |
| `CalcDamage` | 피해 계산 | `Damage1`, `Func` |
| `ReadMenu` | 메뉴 번호 입력 | `Input` |
| `IsAlive` | 살아 있는지 검사 | `Check` |

### 08-3 매개변수와 인자

`PrintLine`은 늘 같은 일만 합니다. 호출할 때마다 다른 값으로 일을 시키려면 값을 넘겨받을 자리가 필요합니다. 메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고, 호출할 때 괄호 안에 넣는 값을 **인자**(argument)라고 합니다.

```csharp
using System;

class Program
{
    static void PrintHp(string name, int hp)
    {
        Console.WriteLine($"{name}의 HP: {hp}");
    }

    static void Main()
    {
        PrintHp("슬라임", 20);
        PrintHp("고블린", 35);

        string boss = "드래곤";
        int bossHp = 300;
        PrintHp(boss, bossHp);
        PrintHp(boss, bossHp - 50);
    }
}
```

**실행 결과**

```text
슬라임의 HP: 20
고블린의 HP: 35
드래곤의 HP: 300
드래곤의 HP: 250
```

- `PrintHp`는 매개변수 두 개 `string name`, `int hp`를 받습니다. 매개변수는 변수 선언처럼 타입과 이름을 적고, 여러 개면 `,`로 구분합니다.
- 호출할 때마다 다른 인자를 넣었더니 같은 메서드가 다른 줄을 출력했습니다.
- 인자에는 값, 변수, 식을 모두 쓸 수 있습니다. `bossHp - 50`은 먼저 계산되어 `250`이 넘어갑니다.

인자는 적힌 순서대로 매개변수에 들어갑니다. 첫 번째 인자는 첫 번째 매개변수로, 두 번째 인자는 두 번째 매개변수로 갑니다.

```text
호출:  PrintHp(  "슬라임"   ,   20   );
                    │            │
                    ▼            ▼
정의:  PrintHp(string name , int hp)
                    │            │
본문:  name = "슬라임",  hp = 20 인 상태로 본문을 실행
```

매개변수는 메서드 본문 안에서 보통 변수처럼 씁니다. 다른 점은 값을 직접 대입하지 않아도 호출될 때 인자 값이 들어와 있다는 것입니다.

**매개변수로 반복 횟수 받기**

매개변수는 반복문의 횟수로도 쓸 수 있습니다. 별을 `count`개 출력하는 메서드를 만들고 `Main`에서 반복문으로 부릅니다.

```csharp
using System;

class Program
{
    static void PrintStars(int count)
    {
        for (int i = 0; i < count; i++)
        {
            Console.Write("*");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        for (int row = 1; row <= 4; row++)
        {
            PrintStars(row);
        }
    }
}
```

**실행 결과**

```text
*
**
***
****
```

- `row`가 1, 2, 3, 4로 바뀌며 `PrintStars(1)`, `PrintStars(2)`, `PrintStars(3)`, `PrintStars(4)`가 차례로 호출됩니다.
- Chapter 06의 중첩 반복문으로 그리던 직각삼각형을, 안쪽 반복을 메서드로 떼어 내 그렸습니다. `Main`에는 "줄마다 별을 찍는다"는 뜻만 남았습니다.

**매개변수마다 타입을 적는다**

변수 선언에서는 `int x = 1, y = 2;`처럼 타입을 한 번만 적을 수 있었지만, 매개변수는 하나하나 타입을 적어야 합니다.

```csharp
using System;

class Program
{
    static void PrintSum(int a, b)
    {
        Console.WriteLine(a + b);
    }

    static void Main()
    {
        PrintSum(3, 4);
    }
}
```

**빌드 결과**

```text
Program.cs(5,34): error CS1001: 식별자가 필요합니다.
```

`(int a, b)`를 `(int a, int b)`로 고치면 `7`이 출력됩니다.

**인자의 개수, 순서, 타입**

호출할 때 넣는 인자는 매개변수와 개수가 같아야 하고, 순서대로 타입이 맞아야 합니다. 세 가지를 틀린 호출을 한 프로그램에 모았습니다.

```csharp
using System;

class Program
{
    static void PrintHp(string name, int hp)
    {
        Console.WriteLine($"{name}의 HP: {hp}");
    }

    static void Main()
    {
        PrintHp("슬라임");
        PrintHp("슬라임", 20, 5);
        PrintHp(20, "슬라임");
    }
}
```

**빌드 결과**

```text
Program.cs(12,9): error CS7036: 'Program.PrintHp(string, int)'의 필수 매개 변수 'hp'에 해당하는 인수가 없습니다.
Program.cs(13,9): error CS1501: 인수 3개를 사용하는 'PrintHp' 메서드에 대한 오버로드가 없습니다.
Program.cs(14,17): error CS1503: 1 인수: 'int'에서 'string'(으)로 변환할 수 없습니다.
Program.cs(14,21): error CS1503: 2 인수: 'string'에서 'int'(으)로 변환할 수 없습니다.
```

- 12행: 인자가 하나뿐이라 두 번째 매개변수 `hp`에 넣을 값이 없습니다. 오류 메시지에서는 인자를 "인수"라고 부릅니다.
- 13행: 매개변수는 두 개인데 인자를 세 개 넣었습니다. "오버로드"는 08-14에서 다룹니다.
- 14행: 개수는 맞지만 순서가 바뀌어서, 첫 번째 인자 `20`을 `string` 매개변수에 넣을 수 없고 두 번째 인자 `"슬라임"`을 `int` 매개변수에 넣을 수 없습니다.

| 규칙 | 틀리면 |
|---|---|
| 인자 개수 = 매개변수 개수 | CS7036(모자람), CS1501(남음) |
| 인자 순서 = 매개변수 순서 | CS1503 |
| 인자 타입이 매개변수 타입으로 바뀔 수 있어야 함 | CS1503 |

마지막 규칙의 "바뀔 수 있어야"는 Chapter 04의 암시적 변환을 뜻합니다. `int`는 `double`로 저절로 바뀌므로 `double` 매개변수에 `int` 인자를 넣을 수 있습니다. 반대로 `double` 인자를 `int` 매개변수에 넣으면 CS1503이 납니다.

```csharp
using System;

class Program
{
    static void PrintSpeed(double speed)
    {
        Console.WriteLine($"이동 속도: {speed}");
    }

    static void Main()
    {
        PrintSpeed(1.5);
        PrintSpeed(3);
    }
}
```

**실행 결과**

```text
이동 속도: 1.5
이동 속도: 3
```

- `PrintSpeed(3)`의 `int` 값 `3`은 `double` 값 `3`으로 바뀌어 매개변수 `speed`에 들어갑니다.

### 08-4 반환값과 `return`

`PrintHp`는 받은 값으로 출력만 했습니다. 08-1의 피해 계산처럼 계산한 결과를 호출한 쪽에 **돌려주는** 메서드를 만들려면 두 가지가 필요합니다.

- 메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다. 이것을 **반환형**이라고 합니다.
- 본문에서 `return 값;`으로 값을 돌려줍니다. 돌려주는 값을 **반환값**이라고 합니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        int damage = Math.Max(atk - def, 1);
        return damage;
    }

    static void Main()
    {
        int damage = CalcDamage(12, 2);
        Console.WriteLine($"슬라임에게 {damage} 피해");
    }
}
```

**실행 결과**

```text
슬라임에게 10 피해
```

```text
static  int  CalcDamage  (int atk, int def)
         │                 └── 매개변수: 공격력과 방어력을 받는다
         └──────────────────── 반환형: int 값 하나를 돌려준다
{
    int damage = Math.Max(atk - def, 1);
    return damage;      ← damage의 값을 호출한 자리로 돌려주고 메서드를 끝낸다
}
```

호출식 `CalcDamage(12, 2)`는 메서드가 끝나면 반환값으로 바뀐다고 생각하면 됩니다.

```text
int damage = CalcDamage(12, 2);
                  │
                  │ ① atk = 12, def = 2로 본문 실행
                  │ ② return damage; → 10을 돌려줌
                  ▼
int damage = 10;
```

**반환값을 쓰는 여러 자리**

반환값은 값이므로 값을 쓸 수 있는 곳이면 어디에나 호출식을 쓸 수 있습니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        int damage = Math.Max(atk - def, 1);
        return damage;
    }

    static void Main()
    {
        int slimeHp = 20;

        int damage = CalcDamage(12, 2);
        Console.WriteLine($"변수에 담기: {damage}");

        slimeHp = slimeHp - CalcDamage(12, 2);
        Console.WriteLine($"식 안에서 쓰기: 남은 HP {slimeHp}");

        Console.WriteLine($"보간 안에서 쓰기: {CalcDamage(12, 5)}");

        int total = CalcDamage(12, 2) + CalcDamage(12, 5);
        Console.WriteLine($"두 호출을 더하기: {total}");

        int bigger = Math.Max(CalcDamage(12, 5), CalcDamage(9, 1));
        Console.WriteLine($"다른 메서드의 인자로 쓰기: {bigger}");
    }
}
```

**실행 결과**

```text
변수에 담기: 10
식 안에서 쓰기: 남은 HP 10
보간 안에서 쓰기: 7
두 호출을 더하기: 17
다른 메서드의 인자로 쓰기: 8
```

- `slimeHp - CalcDamage(12, 2)`는 `20 - 10`이 되어 10입니다.
- `CalcDamage(12, 2) + CalcDamage(12, 5)`는 메서드를 두 번 호출해 `10 + 7`을 계산합니다.
- `Math.Max(CalcDamage(12, 5), CalcDamage(9, 1))`는 안쪽 호출 두 개가 먼저 실행되어 `Math.Max(7, 8)`이 되고, 결과는 8입니다.

`return` 뒤에는 변수뿐 아니라 식을 바로 적어도 됩니다. 아래 두 정의는 같은 일을 합니다.

| 변수에 담아 돌려주기 | 식을 바로 돌려주기 |
|---|---|
| `int damage = Math.Max(atk - def, 1);`<br>`return damage;` | `return Math.Max(atk - def, 1);` |

**08-1의 프로그램을 메서드로 고치기**

피해 규칙을 `CalcDamage` 한곳에만 적고 세 번 호출합니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        return Math.Max(atk * 2 - def, 1);
    }

    static void Main()
    {
        int heroAtk = 12;

        Console.WriteLine($"슬라임에게 {CalcDamage(heroAtk, 2)} 피해");
        Console.WriteLine($"고블린에게 {CalcDamage(heroAtk, 5)} 피해");
        Console.WriteLine($"오크에게 {CalcDamage(heroAtk, 15)} 피해");
    }
}
```

**실행 결과**

```text
슬라임에게 22 피해
고블린에게 19 피해
오크에게 9 피해
```

- 규칙을 "공격력 × 2 - 방어력"으로 바꾸면서 `CalcDamage` 안의 한 줄만 고쳤습니다. 세 몬스터 모두 새 규칙으로 계산되어 오크도 9가 나옵니다.
- 호출하는 줄은 "누구에게 얼마의 피해"라는 뜻만 남아 읽기 쉬워졌습니다.

**`int`가 아닌 반환형**

반환형에는 지금까지 배운 어떤 타입이든 쓸 수 있습니다. 세 수의 평균을 `double`로, 살아 있는지를 `bool`로, 칭호를 `string`으로 돌려주는 메서드입니다.

```csharp
using System;

class Program
{
    static double Average(int a, int b, int c)
    {
        return (a + b + c) / 3.0;
    }

    static bool IsAlive(int hp)
    {
        return hp > 0;
    }

    static string GetTitle(int level)
    {
        if (level >= 10)
        {
            return "베테랑";
        }
        return "견습";
    }

    static void Main()
    {
        double avg = Average(80, 95, 70);
        Console.WriteLine($"평균 점수: {avg:F2}");

        Console.WriteLine($"HP 30이면 생존: {IsAlive(30)}");
        Console.WriteLine($"HP 0이면 생존: {IsAlive(0)}");

        if (IsAlive(5))
        {
            Console.WriteLine("아직 싸울 수 있다!");
        }

        Console.WriteLine($"레벨 12의 칭호: {GetTitle(12)}");
        Console.WriteLine($"레벨 3의 칭호: {GetTitle(3)}");
    }
}
```

**실행 결과**

```text
평균 점수: 81.67
HP 30이면 생존: True
HP 0이면 생존: False
아직 싸울 수 있다!
레벨 12의 칭호: 베테랑
레벨 3의 칭호: 견습
```

- `Average`는 `3.0`으로 나누어 실수 나눗셈을 합니다. `3`으로 나누면 Chapter 04에서 본 정수 나눗셈이 되어 81이 나옵니다.
- `IsAlive`는 비교식 `hp > 0`의 결과 `true`/`false`를 그대로 돌려줍니다. `bool`을 돌려주는 메서드는 `if (IsAlive(5))`처럼 조건식 자리에 바로 쓸 수 있습니다.
- `bool`을 돌려주는 메서드 이름은 `IsAlive`, `IsEven`처럼 `Is`로 시작하면 "~인가?"라는 질문으로 읽힙니다.
- `GetTitle`처럼 `return`이 두 군데 있어도 됩니다. 실행되는 것은 그중 하나입니다. 이 모양은 08-6에서 자세히 다룹니다.

**반환값을 쓰지 않는 호출**

반환값이 있는 메서드를 호출하고 반환값을 쓰지 않아도 오류는 아닙니다. 돌려준 값은 그냥 버려집니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        Console.WriteLine("피해를 계산합니다.");
        return Math.Max(atk - def, 1);
    }

    static void Main()
    {
        CalcDamage(12, 2);
        Console.WriteLine("반환값을 쓰지 않았습니다.");
    }
}
```

**실행 결과**

```text
피해를 계산합니다.
반환값을 쓰지 않았습니다.
```

- `CalcDamage` 본문은 실행되었지만 돌려준 10은 어디에도 담지 않아 사라졌습니다.
- 계산 결과가 필요해서 만든 메서드라면 반환값을 변수에 담거나 식에 써야 합니다.

### 08-5 `void`와 반환형

메서드 머리의 맨 앞에는 반드시 반환형을 적습니다. 돌려줄 값이 없으면 `void`를 적습니다.

| 반환형 | 뜻 | 본문의 `return` | 예 |
|---|---|---|---|
| `void` | 돌려주는 값이 없음 | 없거나 `return;` | `PrintLine`, `PrintHp` |
| `int` | 정수 하나를 돌려줌 | `return 정수식;` | `CalcDamage` |
| `double` | 실수 하나를 돌려줌 | `return 실수식;` | `Average` |
| `bool` | 참/거짓을 돌려줌 | `return 조건식;` | `IsAlive` |
| `string` | 문자열을 돌려줌 | `return 문자열식;` | `GetTitle` |
| `int[]` | 배열을 돌려줌 | `return 배열;` | 08-10 |

**`void` 메서드의 결과를 담으면**

`void` 메서드는 돌려주는 값이 없으므로 그 호출을 변수에 담거나 출력할 수 없습니다.

```csharp
using System;

class Program
{
    static void PrintLine()
    {
        Console.WriteLine("====================");
    }

    static void Main()
    {
        int result = PrintLine();
        Console.WriteLine(PrintLine());
    }
}
```

**빌드 결과**

```text
Program.cs(12,22): error CS0029: 암시적으로 'void' 형식을 'int' 형식으로 변환할 수 없습니다.
Program.cs(13,27): error CS1503: 1 인수: 'void'에서 'bool'(으)로 변환할 수 없습니다.
```

- 12행: `void`는 "값 없음"이라 `int` 변수에 담을 값이 없습니다.
- 13행: `Console.WriteLine`에 넘길 값이 없습니다. 메시지의 `bool`은 컴파일러가 `WriteLine`의 여러 모양 가운데 하나에 맞춰 본 결과입니다. 이 여러 모양은 08-14에서 다룹니다.
- `void` 메서드는 `PrintLine();`처럼 호출만 하는 문으로 씁니다.

**반환값의 타입이 반환형과 다르면**

`return` 뒤의 값은 반환형으로 바뀔 수 있어야 합니다. `int`를 돌려준다고 해 놓고 `double` 값을 돌려주면 오류가 납니다.

```csharp
using System;

class Program
{
    static int Half(int n)
    {
        return n / 2.0;
    }

    static void Main()
    {
        Console.WriteLine(Half(7));
    }
}
```

**빌드 결과**

```text
Program.cs(7,16): error CS0266: 암시적으로 'double' 형식을 'int' 형식으로 변환할 수 없습니다. 명시적 변환이 있습니다. 캐스트가 있는지 확인하세요.
```

- `n / 2.0`은 `double`입니다. Chapter 04의 `int n = 3.5;`와 같은 이유로 오류가 납니다.
- 3.5를 돌려주고 싶으면 반환형을 `double`로 바꾸고, 정수 몫을 원하면 `return n / 2;`로 씁니다. 무엇을 돌려줄지 먼저 정하고 반환형을 고릅니다.

**`return`이 없는 길이 있으면**

반환형이 `void`가 아니면 메서드가 끝나는 모든 길에 `return 값;`이 있어야 합니다. `return`을 아예 빠뜨린 경우부터 봅니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        int damage = Math.Max(atk - def, 1);
    }

    static void Main()
    {
        Console.WriteLine(CalcDamage(12, 2));
    }
}
```

**빌드 결과**

```text
Program.cs(5,16): error CS0161: 'Program.CalcDamage(int, int)': 코드 경로 중 일부만 값을 반환합니다.
```

계산은 했지만 돌려주지 않았습니다. `damage`는 메서드 안의 변수일 뿐이라 `return damage;`가 있어야 밖으로 나갑니다.

`return`이 있어도 `if` 안에만 있으면 같은 오류가 납니다.

```csharp
using System;

class Program
{
    static string GetResult(int hp)
    {
        if (hp > 0)
        {
            return "생존";
        }
    }

    static void Main()
    {
        Console.WriteLine(GetResult(30));
    }
}
```

**빌드 결과**

```text
Program.cs(5,19): error CS0161: 'Program.GetResult(int)': 코드 경로 중 일부만 값을 반환합니다.
```

`hp > 0`이 거짓이면 `if` 블록을 건너뛰고 메서드 끝 `}`에 닿습니다. 이때 돌려줄 값이 없습니다. 컴파일러는 실행해 보지 않고도 이런 길이 있다는 것을 찾아냅니다. `if` 뒤에 `return "사망";`을 더하면 모든 길에 `return`이 생깁니다.

```csharp
using System;

class Program
{
    static string GetResult(int hp)
    {
        if (hp > 0)
        {
            return "생존";
        }
        return "사망";
    }

    static void Main()
    {
        Console.WriteLine(GetResult(30));
        Console.WriteLine(GetResult(0));
    }
}
```

**실행 결과**

```text
생존
사망
```

```text
GetResult(hp)
   │
   ├─ hp > 0 이 참  ──▶ return "생존";
   │
   └─ hp > 0 이 거짓 ─▶ return "사망";      ← 이 길이 없으면 CS0161
```

### 08-6 `return`으로 일찍 끝내기

`return`은 값을 돌려주는 일과 함께 **메서드를 그 자리에서 끝내는** 일을 합니다. `return`이 실행되면 그 아래 문은 실행되지 않고 바로 호출한 자리로 돌아갑니다. 이 성질을 쓰면 `else`를 쓰지 않고도 조건을 차례로 검사할 수 있습니다.

```csharp
using System;

class Program
{
    static string GetGrade(int score)
    {
        if (score >= 90)
        {
            return "A";
        }
        if (score >= 80)
        {
            return "B";
        }
        if (score >= 70)
        {
            return "C";
        }
        return "F";
    }

    static void Main()
    {
        Console.WriteLine($"95점: {GetGrade(95)}");
        Console.WriteLine($"85점: {GetGrade(85)}");
        Console.WriteLine($"72점: {GetGrade(72)}");
        Console.WriteLine($"55점: {GetGrade(55)}");
    }
}
```

**실행 결과**

```text
95점: A
85점: B
72점: C
55점: F
```

| `score` | `>= 90` | `>= 80` | `>= 70` | 실행된 `return` |
|---|---|---|---|---|
| 95 | 참 | 검사 안 함 | 검사 안 함 | `return "A";` |
| 85 | 거짓 | 참 | 검사 안 함 | `return "B";` |
| 72 | 거짓 | 거짓 | 참 | `return "C";` |
| 55 | 거짓 | 거짓 | 거짓 | `return "F";` |

- 95점은 첫 `if`에서 `return "A";`가 실행되어 메서드가 끝납니다. 아래의 `if`는 검사하지 않습니다.
- Chapter 05의 `if`를 따로 여러 개 쓰면 여러 줄이 출력되는 문제가 있었지만, 여기서는 `return`이 메서드를 끝내므로 `if`가 따로 있어도 하나만 실행됩니다. `else if` 사슬과 같은 결과입니다.
- 마지막 `return "F";`는 위의 조건이 모두 거짓일 때만 닿습니다. 이 줄이 있어서 모든 길에 `return`이 있습니다.

**`return` 아래의 문**

같은 블록 안에서 `return` 바로 아래에 적은 문은 절대 실행될 수 없습니다. 컴파일러는 이것을 경고로 알려 줍니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        return Math.Max(atk - def, 1);
        Console.WriteLine("계산 끝");
    }

    static void Main()
    {
        Console.WriteLine(CalcDamage(12, 2));
    }
}
```

**빌드 결과**

```text
Program.cs(8,9): warning CS0162: 접근할 수 없는 코드가 있습니다.
```

**실행 결과**

```text
10
```

- 경고라서 실행은 됩니다. 하지만 `계산 끝`은 출력되지 않습니다. `return`에서 이미 메서드가 끝났기 때문입니다.
- 출력하고 싶은 문은 `return`보다 위에 적습니다.

**`void` 메서드의 `return;`**

`void` 메서드에서도 `return;`을 쓸 수 있습니다. 값 없이 `return;`만 적으면 메서드를 그 자리에서 끝냅니다. 할 수 없는 일을 맨 앞에서 걸러 내고 일찍 끝낼 때 씁니다.

```csharp
using System;

class Program
{
    static void UsePotion(int potionCount, int hp, int maxHp)
    {
        if (potionCount == 0)
        {
            Console.WriteLine("포션이 없습니다.");
            return;
        }
        if (hp == maxHp)
        {
            Console.WriteLine("체력이 이미 가득합니다.");
            return;
        }

        int newHp = Math.Min(hp + 30, maxHp);
        Console.WriteLine($"포션 사용! HP {hp} → {newHp}");
    }

    static void Main()
    {
        UsePotion(0, 40, 100);
        UsePotion(2, 100, 100);
        UsePotion(2, 40, 100);
        UsePotion(1, 90, 100);
    }
}
```

**실행 결과**

```text
포션이 없습니다.
체력이 이미 가득합니다.
포션 사용! HP 40 → 70
포션 사용! HP 90 → 100
```

- 첫 호출은 포션이 0개라서 첫 `if`의 `return;`에서 끝납니다.
- 둘째 호출은 체력이 가득해서 둘째 `if`의 `return;`에서 끝납니다.
- 셋째, 넷째 호출만 두 검사를 통과해 회복합니다. `Math.Min`으로 최대 체력을 넘지 않게 했습니다.
- 할 수 없는 경우를 위에서 먼저 끝내 두면, 아래에는 할 일만 남아 `if`가 깊게 겹치지 않습니다. Chapter 05의 중첩 `if`로 쓴 포션 사용과 비교해 보면 들여쓰기가 한 단계 얕습니다.

`void` 메서드에 `return 값;`을 쓰거나, 값을 돌려주는 메서드에 `return;`만 쓰면 빌드 오류가 납니다. 반환형과 `return`의 모양은 항상 짝을 맞춥니다.

### 08-7 지역 변수와 유효 범위

메서드 안에서 선언한 변수를 **지역 변수**(local variable)라고 합니다. 매개변수도 지역 변수입니다. 지역 변수는 선언한 메서드 안에서만 쓸 수 있습니다. Chapter 05에서 블록 안에서 만든 변수를 블록 밖에서 쓸 수 없었던 것과 같은 규칙입니다. 메서드 본문도 `{ }` 블록이기 때문입니다.

**다른 메서드의 변수는 보이지 않는다**

`Main`에서 만든 변수를 다른 메서드에서 쓰면 오류가 납니다.

```csharp
using System;

class Program
{
    static void ShowGold()
    {
        Console.WriteLine($"골드: {gold}");
    }

    static void Main()
    {
        int gold = 500;
        ShowGold();
    }
}
```

**빌드 결과**

```text
Program.cs(7,34): error CS0103: 'gold' 이름이 현재 컨텍스트에 없습니다.
Program.cs(12,13): warning CS0219: 'gold' 변수가 할당되었지만 해당 값이 사용되지 않았습니다.
```

- `gold`는 `Main`의 지역 변수입니다. `ShowGold`의 본문에서는 그런 이름이 보이지 않습니다.
- 경고 CS0219는 `Main`의 `gold`에 값을 넣기만 하고 `Main` 안에서는 한 번도 쓰지 않았다는 알림입니다. 컴파일러는 `ShowGold` 안의 `gold`를 `Main`의 `gold`로 보지 않습니다.
- `ShowGold`가 `Main`에서 호출되더라도 `Main`의 변수를 볼 수 없습니다. 어디서 호출되는지와 상관없이, 메서드는 자기 본문에 선언된 이름만 봅니다.

다른 메서드의 값이 필요하면 매개변수로 넘깁니다.

```csharp
using System;

class Program
{
    static void ShowGold(int gold)
    {
        Console.WriteLine($"골드: {gold}");
    }

    static void Main()
    {
        int gold = 500;
        ShowGold(gold);
    }
}
```

**실행 결과**

```text
골드: 500
```

**이름이 같아도 다른 변수**

두 메서드에 같은 이름의 지역 변수가 있으면 둘은 이름만 같은 다른 변수입니다.

```csharp
using System;

class Program
{
    static void ResetHp()
    {
        int hp = 50;
        Console.WriteLine($"ResetHp의 hp: {hp}");
    }

    static void Main()
    {
        int hp = 100;
        ResetHp();
        Console.WriteLine($"Main의 hp: {hp}");
    }
}
```

**실행 결과**

```text
ResetHp의 hp: 50
Main의 hp: 100
```

```text
Main                     ResetHp
┌────────┐               ┌────────┐
│  100   │ hp            │   50   │ hp
└────────┘               └────────┘
  Main만 쓰는 칸            ResetHp만 쓰는 칸
```

- `ResetHp`의 `int hp = 50;`은 `Main`의 `hp`를 바꾸는 문이 아니라, `ResetHp` 안에 새 변수를 만드는 선언입니다.
- 그래서 `Main`의 `hp`는 그대로 100입니다. 메서드마다 자기 변수 칸을 따로 가집니다.
- 같은 메서드 안에서는 Chapter 05의 CS0136처럼 같은 이름을 두 번 선언할 수 없지만, 다른 메서드끼리는 같은 이름을 자유롭게 씁니다.

**지역 변수는 호출할 때마다 새로 만들어진다**

지역 변수는 메서드가 호출될 때 만들어지고, 메서드가 끝나면 사라집니다. 다음 호출에서는 처음부터 다시 만들어집니다.

```csharp
using System;

class Program
{
    static void CountVisit()
    {
        int count = 0;
        count++;
        Console.WriteLine($"방문 횟수: {count}");
    }

    static void Main()
    {
        CountVisit();
        CountVisit();
        CountVisit();
    }
}
```

**실행 결과**

```text
방문 횟수: 1
방문 횟수: 1
방문 횟수: 1
```

- 세 번 호출했지만 1, 2, 3이 아니라 1이 세 번 나옵니다.
- 호출할 때마다 `int count = 0;`으로 새 `count`가 만들어지고, 1을 더해 출력한 뒤 메서드가 끝나면서 사라집니다. 지난 호출의 값은 남지 않습니다.

호출과 호출 사이에 값을 이어 가려면 값을 호출한 쪽의 변수에 두고, 메서드에는 매개변수로 넘기고 반환값으로 받습니다.

```csharp
using System;

class Program
{
    static int CountVisit(int count)
    {
        count++;
        Console.WriteLine($"방문 횟수: {count}");
        return count;
    }

    static void Main()
    {
        int visits = 0;
        visits = CountVisit(visits);
        visits = CountVisit(visits);
        visits = CountVisit(visits);
    }
}
```

**실행 결과**

```text
방문 횟수: 1
방문 횟수: 2
방문 횟수: 3
```

- 값은 `Main`의 `visits`에 남아 있고, 호출할 때마다 넘겼다가 1 늘어난 값을 돌려받아 다시 담습니다.
- 메서드 안에서 바꾼 매개변수가 왜 저절로 `visits`에 들어가지 않는지는 08-9에서 다룹니다.

| 구분 | 만들어지는 때 | 사라지는 때 | 쓸 수 있는 곳 |
|---|---|---|---|
| 지역 변수 | 선언문이 실행될 때 | 선언한 블록이 끝날 때 | 선언한 블록 안 |
| 매개변수 | 메서드가 호출될 때 | 메서드가 끝날 때 | 그 메서드 본문 |

### 08-8 메서드가 메서드를 부른다

메서드 안에서 다른 메서드를 호출할 수 있습니다. `Main`이 `PrintLine`을 부른 것처럼, 우리가 만든 메서드도 다른 메서드를 부릅니다. 공격 한 번을 처리하는 `Attack`이 피해 계산은 `CalcDamage`에게, 체력 출력은 `PrintHp`에게 맡기는 예입니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        return Math.Max(atk - def, 1);
    }

    static void PrintHp(string name, int hp)
    {
        Console.WriteLine($"  {name}의 HP: {hp}");
    }

    static int Attack(string targetName, int targetHp, int atk, int def)
    {
        int damage = CalcDamage(atk, def);
        int newHp = Math.Max(targetHp - damage, 0);
        Console.WriteLine($"용사의 공격! {targetName}에게 {damage} 피해");
        PrintHp(targetName, newHp);
        return newHp;
    }

    static void Main()
    {
        int slimeHp = 20;
        slimeHp = Attack("슬라임", slimeHp, 12, 2);
        slimeHp = Attack("슬라임", slimeHp, 12, 2);
        Console.WriteLine($"최종 슬라임 HP: {slimeHp}");
    }
}
```

**실행 결과**

```text
용사의 공격! 슬라임에게 10 피해
  슬라임의 HP: 10
용사의 공격! 슬라임에게 10 피해
  슬라임의 HP: 0
최종 슬라임 HP: 0
```

- `Attack`은 계산과 출력을 직접 하지 않고 `CalcDamage`와 `PrintHp`를 호출합니다.
- `Attack`은 남은 체력을 돌려주고, `Main`은 그 값을 `slimeHp`에 다시 담습니다.
- 체력이 음수가 되지 않도록 `Math.Max(..., 0)`을 썼습니다.

첫 번째 `Attack` 호출을 따라가면 다음과 같습니다. 호출하면 한 칸 안으로 들어가고, 끝나면 부른 자리로 돌아옵니다.

```text
Main
 │ Attack("슬라임", 20, 12, 2) 호출
 ├──▶ Attack
 │     │ CalcDamage(12, 2) 호출
 │     ├──▶ CalcDamage
 │     │     return 10
 │     ◀──┘ damage = 10
 │     │ newHp = 10, "용사의 공격! ..." 출력
 │     │ PrintHp("슬라임", 10) 호출
 │     ├──▶ PrintHp
 │     │     "  슬라임의 HP: 10" 출력
 │     ◀──┘ (void라 돌려받는 값 없음)
 │     │ return 10
 ◀──┘ slimeHp = 10
 │ 두 번째 Attack 호출 ...
```

호출이 겹쳐도 규칙은 같습니다. **가장 나중에 들어간 메서드가 가장 먼저 끝나고**, 끝나면 언제나 자기를 부른 자리로 돌아갑니다.

**호출 순서를 출력으로 확인하기**

들어가고 나오는 순간을 출력해 보면 순서가 더 분명하게 보입니다.

```csharp
using System;

class Program
{
    static void C()
    {
        Console.WriteLine("    C 실행");
    }

    static void B()
    {
        Console.WriteLine("  B 시작");
        C();
        Console.WriteLine("  B 끝");
    }

    static void A()
    {
        Console.WriteLine("A 시작");
        B();
        C();
        Console.WriteLine("A 끝");
    }

    static void Main()
    {
        A();
        Console.WriteLine("Main 끝");
    }
}
```

**실행 결과**

```text
A 시작
  B 시작
    C 실행
  B 끝
    C 실행
A 끝
Main 끝
```

- `A`가 `B`를 부르면 `B`가 끝날 때까지 `A`는 기다립니다. `B` 안에서 `C`를 부르면 `C`가 끝날 때까지 `B`가 기다립니다.
- `B 끝`은 `C`가 돌아온 뒤에 출력되고, `A 끝`은 `B`와 두 번째 `C`가 모두 돌아온 뒤에 출력됩니다.
- `C`는 `B`에서도 `A`에서도 불렸습니다. 한 메서드를 여러 곳에서 부를 수 있습니다.

### 08-9 값 전달

메서드를 호출하면 인자의 **값이 복사되어** 매개변수에 들어갑니다. 이 방식을 **값 전달**(pass by value)이라고 합니다. 매개변수는 복사본이므로 메서드 안에서 매개변수를 바꿔도 호출한 쪽의 변수는 바뀌지 않습니다.

```csharp
using System;

class Program
{
    static void TryDouble(int n)
    {
        n = n * 2;
        Console.WriteLine($"TryDouble 안의 n: {n}");
    }

    static void Main()
    {
        int x = 10;
        TryDouble(x);
        Console.WriteLine($"Main의 x: {x}");
    }
}
```

**실행 결과**

```text
TryDouble 안의 n: 20
Main의 x: 10
```

- `TryDouble` 안에서는 `n`이 20이 되었습니다.
- 그런데 `Main`의 `x`는 10 그대로입니다. 두 배가 된 것은 복사본 `n`뿐입니다.

```text
① TryDouble(x) 호출          ② n = n * 2;               ③ TryDouble이 끝남

 Main       TryDouble         Main       TryDouble        Main
 x ┌────┐   n ┌────┐          x ┌────┐   n ┌────┐        x ┌────┐
   │ 10 │ ──▶ │ 10 │            │ 10 │     │ 20 │          │ 10 │
   └────┘복사 └────┘            └────┘     └────┘          └────┘
                                 그대로      복사본만 바뀜      n은 사라짐
```

매개변수 이름을 `x`로 지어도 결과는 같습니다. 08-7에서 본 것처럼 이름이 같아도 메서드마다 다른 변수이고, 호출할 때 넘어가는 것은 변수가 아니라 그 안의 값 10입니다.

메서드에서 바꾼 값을 호출한 쪽에서 쓰려면 08-7의 `CountVisit`처럼 반환값으로 돌려받아 다시 담습니다.

| 하고 싶은 일 | 쓰는 방법 |
|---|---|
| 값을 넘겨 계산만 시킨다 | 값 전달 `TryDouble(x)` |
| 바꾼 값을 받아 온다 | 반환값 `visits = CountVisit(visits);` |
| 호출한 쪽의 변수를 직접 바꾼다 | `ref`, `out` 매개변수, 08-11과 08-12 |

### 08-10 배열을 넘기면

배열을 인자로 넘기면 결과가 다릅니다. 메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다. 파티원 모두의 체력을 10씩 올리는 `HealAll`과, 새 배열을 만들어 돌려주는 `CreateHps`입니다.

```csharp
using System;

class Program
{
    static void HealAll(int[] hps)
    {
        for (int i = 0; i < hps.Length; i++)
        {
            hps[i] = hps[i] + 10;
        }
    }

    static int[] CreateHps(int count, int hp)
    {
        int[] hps = new int[count];
        for (int i = 0; i < count; i++)
        {
            hps[i] = hp;
        }
        return hps;
    }

    static void Main()
    {
        int[] party = { 30, 55, 80 };
        HealAll(party);
        Console.WriteLine($"회복 후 파티 HP: {string.Join(", ", party)}");

        int[] slimes = CreateHps(4, 20);
        Console.WriteLine($"슬라임 {slimes.Length}마리 HP: {string.Join(", ", slimes)}");
    }
}
```

**실행 결과**

```text
회복 후 파티 HP: 40, 65, 90
슬라임 4마리 HP: 20, 20, 20, 20
```

- `HealAll`은 아무것도 돌려주지 않았는데 `Main`의 `party`가 40, 65, 90으로 바뀌었습니다.
- `CreateHps`는 `int[]`를 반환형으로 적고, 만든 배열을 `return`으로 돌려주었습니다.

Chapter 07의 07-12에서 배열 변수에는 칸들이 아니라 "칸들이 어디 있는지"가 들어 있다고 했습니다. 인자를 넘길 때도 값 전달이라 배열 변수의 내용이 복사되는데, 복사되는 것이 바로 이 위치입니다. 그래서 `hps`와 `party`는 같은 배열을 부르는 두 이름이 됩니다.

```text
 Main                        HealAll
 party ──┐                 ┌── hps      위치만 복사됨
         ▼                 ▼
        ┌────┬────┬────┐
        │ 40 │ 65 │ 90 │   배열은 하나
        └────┴────┴────┘
```

- `hps[i]`를 바꾸는 것은 하나뿐인 그 배열을 바꾸는 것이므로 `party`로 보아도 바뀌어 있습니다.
- `CreateHps` 안의 지역 변수 `hps`는 메서드가 끝나면 사라지지만, 위치를 돌려받은 `slimes`가 배열을 계속 부르므로 배열은 남아 있습니다.
- 배열을 넘기는 메서드는 호출한 쪽의 배열을 바꿀 수 있습니다. 바꾸면 안 되는 배열이라면 메서드 안에서 요소에 대입하지 않습니다.

### 08-11 `ref`

`int` 같은 변수도 메서드가 직접 바꾸게 하고 싶을 때가 있습니다. 매개변수 앞에 `ref`를 붙이면 값을 복사하지 않고 **호출한 쪽의 변수 자체**를 넘깁니다. 이런 매개변수를 **`ref` 매개변수**라고 합니다. 매개변수는 호출한 쪽 변수의 다른 이름이 되어, 매개변수를 바꾸면 원래 변수가 바뀝니다.

```csharp
using System;

class Program
{
    static void DoubleValue(ref int n)
    {
        n = n * 2;
    }

    static void Swap(ref int a, ref int b)
    {
        int temp = a;
        a = b;
        b = temp;
    }

    static void Main()
    {
        int gold = 150;
        DoubleValue(ref gold);
        Console.WriteLine($"골드 두 배: {gold}");

        int first = 3;
        int second = 8;
        Swap(ref first, ref second);
        Console.WriteLine($"바꾼 뒤: first = {first}, second = {second}");
    }
}
```

**실행 결과**

```text
골드 두 배: 300
바꾼 뒤: first = 8, second = 3
```

- 08-9의 `TryDouble`과 달리 `Main`의 `gold`가 300으로 바뀌었습니다.
- `Swap`은 두 변수의 값을 맞바꿉니다. `ref`가 없으면 복사본끼리만 바뀌어 `first`와 `second`는 그대로입니다.
- `ref`는 정의의 매개변수 앞과 호출의 인자 앞, **양쪽에 모두** 적습니다. 호출하는 줄만 보고도 "이 변수가 바뀔 수 있다"는 것을 알 수 있게 하려는 규칙입니다.

```text
값 전달 TryDouble(x)               ref 전달 DoubleValue(ref gold)

 x ┌────┐   n ┌────┐               gold ┌─────┐ ◀── n
   │ 10 │   │ 10 │                      │ 150 │     n은 gold의 다른 이름
   └────┘   └────┘                      └─────┘
 칸이 두 개                          칸이 하나
```

**`ref`를 쓸 때의 규칙**

`ref` 인자에는 지켜야 할 규칙이 세 가지 있습니다. 세 규칙을 어긴 호출을 한 프로그램에 모았습니다.

```csharp
using System;

class Program
{
    static void DoubleValue(ref int n)
    {
        n = n * 2;
    }

    static void Main()
    {
        int gold = 150;
        DoubleValue(gold);
        DoubleValue(ref 150);
        int bonus;
        DoubleValue(ref bonus);
    }
}
```

**빌드 결과**

```text
Program.cs(13,21): error CS1620: 1 인수는 'ref' 키워드와 함께 전달해야 합니다.
Program.cs(14,25): error CS1510: ref 또는 out 값은 할당 가능한 변수여야 합니다.
Program.cs(16,25): error CS0165: 할당되지 않은 'bonus' 지역 변수를 사용했습니다.
```

- 13행: 호출에 `ref`를 빠뜨렸습니다. 양쪽에 모두 적어야 합니다.
- 14행: `150`은 변수가 아니라 값이라 바꿀 칸이 없습니다. `ref` 인자는 변수여야 합니다.
- 16행: `bonus`에 아직 값이 없습니다. `ref` 매개변수는 들어온 값을 읽을 수 있으므로, 넘기기 전에 값을 넣어 두어야 합니다. Chapter 02의 CS0165와 같은 오류입니다.

### 08-12 `out`

`return`으로는 값을 하나만 돌려줄 수 있습니다. 골드를 여러 명이 나눌 때 한 사람 몫과 남는 골드를 함께 알려 주려면 결과가 두 개 필요합니다. 이럴 때 **`out` 매개변수**를 씁니다. `out` 매개변수도 `ref`처럼 호출한 쪽의 변수를 넘기지만, 값을 받는 쪽이 아니라 **결과를 내보내는 쪽**으로 씁니다.

```csharp
using System;

class Program
{
    static void Divide(int gold, int people, out int share, out int left)
    {
        share = gold / people;
        left = gold % people;
    }

    static void Main()
    {
        int share;
        int left;
        Divide(170, 4, out share, out left);
        Console.WriteLine($"골드 170을 4명이 나누면 1인당 {share}, 남는 골드 {left}");

        Divide(500, 3, out int share2, out int left2);
        Console.WriteLine($"골드 500을 3명이 나누면 1인당 {share2}, 남는 골드 {left2}");
    }
}
```

**실행 결과**

```text
골드 170을 4명이 나누면 1인당 42, 남는 골드 2
골드 500을 3명이 나누면 1인당 166, 남는 골드 2
```

- `Divide`는 `void`인데도 몫과 나머지 두 결과를 `Main`의 변수에 넣어 주었습니다.
- 첫 호출은 `share`, `left`를 값 없이 선언해 두고 넘겼습니다. `out`은 메서드가 값을 넣어 주므로 미리 값을 넣어 둘 필요가 없습니다.
- 둘째 호출은 `out int share2`처럼 **호출하는 자리에서 변수를 선언**했습니다. 따로 선언하는 줄이 줄어서 이 모양을 더 자주 씁니다. 이렇게 선언한 변수는 호출 다음 줄부터 보통 변수처럼 씁니다.

| | `ref` | `out` |
|---|---|---|
| 넘기기 전에 값이 있어야 하나 | 있어야 함 | 없어도 됨 |
| 메서드 안에서 들어온 값을 읽나 | 읽을 수 있음 | 대입하기 전에는 읽을 수 없음 |
| 메서드가 반드시 대입해야 하나 | 안 해도 됨 | 끝나기 전에 반드시 대입 |
| 쓰는 곳 | 있는 값을 고쳐 달라고 할 때 | 결과를 여러 개 받을 때 |

**`out`에 대입하지 않으면**

`out` 매개변수는 메서드가 끝나기 전에 반드시 값을 넣어야 합니다. `left`에 대입하는 줄을 빠뜨려 봅니다.

```csharp
using System;

class Program
{
    static void Divide(int gold, int people, out int share, out int left)
    {
        share = gold / people;
    }

    static void Main()
    {
        Divide(170, 4, out int share, out int left);
        Console.WriteLine($"{share} {left}");
    }
}
```

**빌드 결과**

```text
Program.cs(5,17): error CS0177: 제어가 현재 메서드를 벗어나기 전에 'left' out 매개 변수를 할당해야 합니다.
```

- 호출한 쪽은 `out`으로 넘긴 변수에 메서드가 끝나면 값이 들어 있다고 믿고 씁니다. 그래서 컴파일러가 대입을 빠뜨린 메서드를 미리 막습니다.
- `if`로 길이 나뉘는 메서드라면 모든 길에서 `out` 매개변수에 대입해야 합니다.

### 08-13 `int.TryParse`

Chapter 03의 03-8에서 `int.Parse`에 `abc`를 넣으면 `FormatException`으로 프로그램이 멈췄습니다. **`int.TryParse`**는 변환을 "시도"하고, 성공했는지를 `bool`로 돌려줍니다. 변환한 수는 `out` 매개변수로 내보냅니다.

```text
bool ok = int.TryParse(input, out int value);
           │            │       └── 변환에 성공하면 그 수, 실패하면 0이 들어감
           │            └────────── 변환할 문자열
           └─────────────────────── 성공하면 true, 실패하면 false
```

변환에 실패해도 프로그램은 멈추지 않습니다. 여러 문자열을 넣어 본 결과입니다.

| `input` | 반환값 | `value` |
|---|---|---|
| `"42"` | `True` | 42 |
| `"-7"` | `True` | -7 |
| `" 15 "` | `True` | 15 |
| `"abc"` | `False` | 0 |
| `"3.5"` | `False` | 0 |
| `""` | `False` | 0 |
| `"99999999999"` | `False` | 0 |

- 앞뒤 공백은 무시합니다. 소수점이 있는 수와 빈 문자열은 실패합니다.
- `int`의 범위를 넘는 수도 실패합니다.

반환값이 `bool`이므로 `if`나 반복문의 조건식에 바로 쓸 수 있습니다. 숫자를 넣을 때까지 다시 묻는 `ReadInt` 메서드를 만들어 레벨과 골드를 입력받습니다.

```csharp
using System;

class Program
{
    static int ReadInt(string prompt)
    {
        while (true)
        {
            Console.Write(prompt);
            string input = Console.ReadLine();
            if (int.TryParse(input, out int value))
            {
                return value;
            }
            Console.WriteLine("숫자가 아닙니다. 다시 입력하세요.");
        }
    }

    static void Main()
    {
        int level = ReadInt("레벨: ");
        int gold = ReadInt("골드: ");
        Console.WriteLine($"시작 레벨 {level}, 시작 골드 {gold}");
    }
}
```

**실행 결과** (입력: abc, 7, 3.5, 300)

```text
레벨: abc
숫자가 아닙니다. 다시 입력하세요.
레벨: 7
골드: 3.5
숫자가 아닙니다. 다시 입력하세요.
골드: 300
시작 레벨 7, 시작 골드 300
```

- `abc`와 `3.5`를 넣어도 프로그램이 멈추지 않고 다시 물었습니다.
- 변환에 성공하면 `return value;`가 반복과 메서드를 함께 끝내고 그 수를 돌려줍니다.
- `while (true)` 뒤에 `return`이 없어도 CS0161이 나지 않습니다. 반복이 끝나는 길은 `return`뿐이라 메서드 끝 `}`에 닿을 수 없기 때문입니다.
- 입력 검사를 `ReadInt` 한곳에 두었으므로, 입력을 몇 번 받든 `ReadInt("...")` 한 줄이면 됩니다.

실수는 같은 모양의 `double.TryParse(input, out double speed)`로 변환합니다. 예외를 잡아서 처리하는 `try-catch`는 Chapter 14에서 다룹니다. 입력처럼 틀린 값이 자주 들어오는 곳에는 `TryParse`가 잘 맞습니다.

### 08-14 오버로딩

`Console.WriteLine`에는 문자열도, 정수도, 실수도 넣을 수 있었습니다. 이름이 같은 메서드가 매개변수만 다르게 여러 개 정의되어 있기 때문입니다. 이처럼 **이름은 같고 매개변수가 다른 메서드를 여러 개 정의하는 것**을 **오버로딩**(overloading)이라고 합니다.

```csharp
using System;

class Program
{
    static void Print(string text)
    {
        Console.WriteLine($"[문자열] {text}");
    }

    static void Print(int number)
    {
        Console.WriteLine($"[정수] {number}");
    }

    static void Print(string name, int hp)
    {
        Console.WriteLine($"[이름과 HP] {name}: {hp}");
    }

    static void Main()
    {
        Print("슬라임");
        Print(20);
        Print("고블린", 35);
    }
}
```

**실행 결과**

```text
[문자열] 슬라임
[정수] 20
[이름과 HP] 고블린: 35
```

- 세 호출 모두 이름은 `Print`지만 실행된 메서드는 서로 다릅니다.
- 컴파일러는 인자의 개수와 타입을 보고 맞는 `Print`를 고릅니다. `"슬라임"`은 `string` 하나라 첫 번째, `20`은 `int` 하나라 두 번째, `"고블린", 35`는 둘이라 세 번째입니다.
- 하는 일이 같은데 받는 값만 다를 때 이름을 하나로 쓸 수 있어 `PrintString`, `PrintInt`처럼 이름을 여러 개 외우지 않아도 됩니다.

**시그니처**

메서드의 이름과 매개변수 목록, 곧 매개변수의 개수, 타입, 순서를 합쳐 **시그니처**(signature)라고 합니다. 한 클래스 안의 메서드는 시그니처가 서로 달라야 합니다.

| 메서드 | 시그니처 |
|---|---|
| `static void Print(string text)` | `Print(string)` |
| `static void Print(int number)` | `Print(int)` |
| `static void Print(string name, int hp)` | `Print(string, int)` |

반환형과 매개변수 이름은 시그니처에 들어가지 않습니다. 그래서 반환형만 다른 두 메서드는 정의할 수 없습니다.

```csharp
using System;

class Program
{
    static int CalcDamage(int atk, int def)
    {
        return Math.Max(atk - def, 1);
    }

    static double CalcDamage(int atk, int def)
    {
        return Math.Max(atk - def, 1) * 1.5;
    }

    static void Main()
    {
        Console.WriteLine(CalcDamage(12, 2));
    }
}
```

**빌드 결과**

```text
Program.cs(10,19): error CS0111: 'Program' 형식은 동일한 매개 변수 형식을 사용하여 'CalcDamage'(이)라는 멤버를 이미 정의합니다.
```

- 두 `CalcDamage`의 시그니처가 모두 `CalcDamage(int, int)`입니다. `CalcDamage(12, 2)`라는 호출만 보고는 어느 쪽인지 고를 수 없으므로 정의 자체를 막습니다.
- 08-3의 CS1501 메시지 "인수 3개를 사용하는 'PrintHp' 메서드에 대한 오버로드가 없습니다"는 "그 이름의 메서드 가운데 인자 세 개를 받는 시그니처가 없다"는 뜻이었습니다.
- 08-5의 CS1503 메시지에 `bool`이 나온 것도 `Console.WriteLine`이 오버로딩되어 있어서입니다. 컴파일러는 `WriteLine(bool)`, `WriteLine(int)`, `WriteLine(string)` 같은 여러 시그니처를 맞춰 보다가 하나를 골라 알려 준 것입니다.

### 08-15 선택적 매개변수와 명명된 인자

**선택적 매개변수**는 기본값을 가진 매개변수입니다. 매개변수 뒤에 `= 기본값`을 적으면, 호출할 때 그 인자를 빼도 기본값이 들어갑니다. **명명된 인자**는 호출할 때 `매개변수이름: 값`으로 어느 매개변수에 넣을지 이름으로 정하는 인자입니다.

```csharp
using System;

class Program
{
    static int Heal(int hp, int amount = 10)
    {
        return hp + amount;
    }

    static void CreateMonster(string name, int hp = 20, int atk = 5)
    {
        Console.WriteLine($"{name} 등장! HP {hp}, 공격력 {atk}");
    }

    static void Main()
    {
        Console.WriteLine($"기본 회복: {Heal(50)}");
        Console.WriteLine($"큰 회복: {Heal(50, 40)}");

        CreateMonster("슬라임");
        CreateMonster("고블린", 35);
        CreateMonster("오크", 60, 12);
        CreateMonster("박쥐", atk: 8);
        CreateMonster(hp: 300, name: "드래곤", atk: 40);
    }
}
```

**실행 결과**

```text
기본 회복: 60
큰 회복: 90
슬라임 등장! HP 20, 공격력 5
고블린 등장! HP 35, 공격력 5
오크 등장! HP 60, 공격력 12
박쥐 등장! HP 20, 공격력 8
드래곤 등장! HP 300, 공격력 40
```

| 호출 | `name` | `hp` | `atk` | 설명 |
|---|---|---|---|---|
| `CreateMonster("슬라임")` | 슬라임 | 20 | 5 | 둘 다 기본값 |
| `CreateMonster("고블린", 35)` | 고블린 | 35 | 5 | `atk`만 기본값 |
| `CreateMonster("오크", 60, 12)` | 오크 | 60 | 12 | 기본값을 쓰지 않음 |
| `CreateMonster("박쥐", atk: 8)` | 박쥐 | 20 | 8 | `hp`를 건너뛰고 `atk`만 지정 |
| `CreateMonster(hp: 300, name: "드래곤", atk: 40)` | 드래곤 | 300 | 40 | 이름으로 넣어 순서가 달라도 됨 |

- `Heal(50)`은 `amount`를 빼서 기본값 10이 들어가 60입니다. `Heal(50, 40)`처럼 인자를 주면 기본값 대신 그 값을 씁니다.
- 인자는 앞에서부터 차례로 들어가므로, 이름 없이는 `hp`를 건너뛰고 `atk`만 줄 수 없습니다. `atk: 8`처럼 이름을 붙이면 원하는 매개변수에만 값을 줄 수 있습니다.
- 명명된 인자는 값이 무엇인지 호출하는 줄에 드러나서 읽기도 쉽습니다. `CreateMonster("박쥐", 20, 8)`보다 `CreateMonster("박쥐", atk: 8)`이 뜻이 분명합니다.
- 선택적 매개변수는 필수 매개변수 뒤에만 둘 수 있습니다. `(int hp = 20, string name)`처럼 앞에 두면 CS1737 오류가 납니다.

### 08-16 메서드로 프로그램 나누기

Chapter 06의 전투 반복을 메서드로 나눕니다. 용사와 슬라임이 번갈아 공격하고, 플레이어는 턴마다 공격, 회복, 도망 중 하나를 고릅니다. 일을 다음과 같이 나눕니다.

| 메서드 | 하는 일 | 받는 값 | 돌려주는 값 |
|---|---|---|---|
| `ShowMenu` | 턴 번호, 체력, 메뉴 출력 | 턴, 두 체력 | 없음 |
| `ReadMenu` | 0\~2 중 하나를 받을 때까지 입력 | 없음 | 고른 번호 |
| `CalcDamage` | 피해 계산 | 공격력, 방어력 | 피해 |
| `Attack` | 공격 한 번 처리와 출력 | 공격자, 대상, 대상 체력, 공격력, 방어력 | 남은 체력 |
| `Heal` | 포션으로 회복 | 체력 | 회복한 체력 |
| `IsAlive` | 살아 있는지 검사 | 체력 | `bool` |

```csharp
using System;

class Program
{
    static void ShowMenu(int turn, int heroHp, int slimeHp)
    {
        Console.WriteLine($"[{turn}턴] 용사 HP {heroHp} / 슬라임 HP {slimeHp}");
        Console.Write("1: 공격, 2: 회복, 0: 도망 > ");
    }

    static int ReadMenu()
    {
        while (true)
        {
            string input = Console.ReadLine();
            if (int.TryParse(input, out int menu) && menu >= 0 && menu <= 2)
            {
                return menu;
            }
            Console.Write("0, 1, 2 중에서 고르세요 > ");
        }
    }

    static int CalcDamage(int atk, int def)
    {
        return Math.Max(atk - def, 1);
    }

    static int Attack(string attacker, string target, int targetHp, int atk, int def)
    {
        int damage = CalcDamage(atk, def);
        Console.WriteLine($"{attacker}의 공격! {target}에게 {damage} 피해");
        return Math.Max(targetHp - damage, 0);
    }

    static int Heal(int hp)
    {
        int newHp = Math.Min(hp + 15, 40);
        Console.WriteLine($"포션 사용! 용사 HP {hp} → {newHp}");
        return newHp;
    }

    static bool IsAlive(int hp)
    {
        return hp > 0;
    }

    static void Main()
    {
        int heroHp = 40;
        int slimeHp = 30;
        int turn = 0;

        while (IsAlive(heroHp) && IsAlive(slimeHp))
        {
            turn++;
            ShowMenu(turn, heroHp, slimeHp);
            int menu = ReadMenu();
            if (menu == 0)
            {
                Console.WriteLine("용사는 도망쳤다!");
                return;
            }

            if (menu == 1)
            {
                slimeHp = Attack("용사", "슬라임", slimeHp, 12, 2);
            }
            else
            {
                heroHp = Heal(heroHp);
            }

            if (IsAlive(slimeHp))
            {
                heroHp = Attack("슬라임", "용사", heroHp, 9, 3);
            }
        }

        Console.WriteLine(IsAlive(heroHp) ? "슬라임을 물리쳤다!" : "용사가 쓰러졌다...");
    }
}
```

**실행 결과** (입력: 1, x, 1, 2, 1)

```text
[1턴] 용사 HP 40 / 슬라임 HP 30
1: 공격, 2: 회복, 0: 도망 > 1
용사의 공격! 슬라임에게 10 피해
슬라임의 공격! 용사에게 6 피해
[2턴] 용사 HP 34 / 슬라임 HP 20
1: 공격, 2: 회복, 0: 도망 > x
0, 1, 2 중에서 고르세요 > 1
용사의 공격! 슬라임에게 10 피해
슬라임의 공격! 용사에게 6 피해
[3턴] 용사 HP 28 / 슬라임 HP 10
1: 공격, 2: 회복, 0: 도망 > 2
포션 사용! 용사 HP 28 → 40
슬라임의 공격! 용사에게 6 피해
[4턴] 용사 HP 34 / 슬라임 HP 10
1: 공격, 2: 회복, 0: 도망 > 1
용사의 공격! 슬라임에게 10 피해
슬라임을 물리쳤다!
```

- `x`를 넣어도 `ReadMenu`가 다시 물어서 전투가 이어집니다.
- `Attack` 하나를 용사의 공격과 슬라임의 공격에 함께 썼습니다. 공격자와 대상, 능력치를 인자로 바꿔 넣었을 뿐입니다.
- 4턴에 슬라임의 체력이 0이 되자 `IsAlive(slimeHp)`가 거짓이라 반격하지 않고, 반복 조건도 거짓이 되어 전투가 끝납니다.
- 0을 고르면 `Main`의 `return;`이 `Main`을 끝내므로 프로그램이 끝납니다. `Main`도 `void` 메서드이기 때문입니다.

**`Main`은 목차처럼**

`Main`에는 "턴을 세고, 메뉴를 보여 주고, 고른 것에 따라 공격하거나 회복하고, 살아 있으면 반격당한다"는 흐름만 남았습니다. 피해를 어떻게 계산하는지, 입력을 어떻게 검사하는지는 각 메서드 안에 있습니다. 책의 목차를 보고 원하는 장을 펼치듯, `Main`에서 흐름을 읽고 궁금한 메서드만 찾아 읽으면 됩니다.

| 고치고 싶은 것 | 고칠 곳 |
|---|---|
| 피해 규칙 | `CalcDamage` |
| 메뉴 문구 | `ShowMenu` |
| 잘못된 입력 처리 | `ReadMenu` |
| 포션 회복량 | `Heal` |

메서드로 나눌 때는 다음을 기준으로 삼습니다.

- 메서드 하나는 일 하나만 합니다. 이름을 "\~하고 \~한다"로 지어야 한다면 둘로 나눌 때입니다.
- 이름만 보고 하는 일을 알 수 있게 동사로 짓습니다.
- 같은 코드가 두 번 이상 나오면 메서드로 만듭니다.

## 연습문제

입력은 한 줄에 값 하나씩 받습니다. 정답 코드는 입력 안내 문구 없이 결과만 출력하므로, 출력 예는 프로그램이 출력하는 내용 그대로입니다.

### 쉬움

#### 1. 두 수 중 큰 수

두 정수를 받아 더 큰 수를 돌려주는 메서드 `Max2(int a, int b)`를 만드세요. `Math.Max`는 쓰지 않습니다. `Main`에서 정수 두 개를 입력받아 `Max2`의 결과를 출력하세요.

**입력 예**

```text
17
42
```

**출력 예**

```text
큰 수: 42
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int Max2(int a, int b)
    {
        if (a > b)
        {
            return a;
        }
        return b;
    }

    static void Main()
    {
        int a = int.Parse(Console.ReadLine());
        int b = int.Parse(Console.ReadLine());
        Console.WriteLine($"큰 수: {Max2(a, b)}");
    }
}
```

`a`가 크면 첫 `return`에서 끝나고, 아니면 마지막 `return b;`에 닿습니다. 두 수가 같으면 `b`를 돌려주지만 값은 같습니다.

</details>

#### 2. 짝수 판별

정수가 짝수이면 `true`, 홀수이면 `false`를 돌려주는 메서드 `IsEven(int n)`을 만드세요. `Main`에서 정수 하나를 입력받아 `짝수` 또는 `홀수`를 출력하세요.

**입력 예**

```text
14
```

**출력 예**

```text
짝수
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static bool IsEven(int n)
    {
        return n % 2 == 0;
    }

    static void Main()
    {
        int n = int.Parse(Console.ReadLine());
        if (IsEven(n))
        {
            Console.WriteLine("짝수");
        }
        else
        {
            Console.WriteLine("홀수");
        }
    }
}
```

`n % 2 == 0`의 결과가 곧 `bool`이므로 `if` 없이 그대로 돌려줍니다. `bool`을 돌려주는 메서드는 `if (IsEven(n))`처럼 조건식에 바로 씁니다.

</details>

#### 3. 점수로 학점 구하기

점수를 받아 학점 문자열을 돌려주는 메서드 `GetGrade(int score)`를 만드세요. 90 이상 `A`, 80 이상 `B`, 70 이상 `C`, 60 이상 `D`, 나머지는 `F`입니다. 점수가 0보다 작거나 100보다 크면 `잘못된 점수`를 돌려줍니다. 맨 앞에서 잘못된 점수를 먼저 걸러 내고, `else` 없이 `return`으로 일찍 끝내세요. 점수 세 개를 입력받아 각각의 학점을 출력합니다.

**입력 예**

```text
95
68
120
```

**출력 예**

```text
A
D
잘못된 점수
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static string GetGrade(int score)
    {
        if (score < 0 || score > 100)
        {
            return "잘못된 점수";
        }
        if (score >= 90)
        {
            return "A";
        }
        if (score >= 80)
        {
            return "B";
        }
        if (score >= 70)
        {
            return "C";
        }
        if (score >= 60)
        {
            return "D";
        }
        return "F";
    }

    static void Main()
    {
        for (int i = 0; i < 3; i++)
        {
            int score = int.Parse(Console.ReadLine());
            Console.WriteLine(GetGrade(score));
        }
    }
}
```

120은 첫 `if`에서 `잘못된 점수`를 돌려주고 끝나므로 `score >= 90`까지 내려가지 않습니다. 마지막 `return "F";`가 있어서 모든 길에 `return`이 있습니다.

</details>

#### 4. 배열의 합계와 평균

`int[]`를 받아 합계를 돌려주는 `Sum`과, `Sum`을 호출해 평균을 `double`로 돌려주는 `Average`를 만드세요. `Main`에서 배열 `{ 30, 55, 80, 45 }`의 합계와 평균을 출력합니다. 평균은 소수 둘째 자리까지 출력합니다.

**입력 예**

없음

**출력 예**

```text
합계: 210
평균: 52.50
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int Sum(int[] numbers)
    {
        int total = 0;
        foreach (int n in numbers)
        {
            total += n;
        }
        return total;
    }

    static double Average(int[] numbers)
    {
        return (double)Sum(numbers) / numbers.Length;
    }

    static void Main()
    {
        int[] scores = { 30, 55, 80, 45 };
        Console.WriteLine($"합계: {Sum(scores)}");
        Console.WriteLine($"평균: {Average(scores):F2}");
    }
}
```

`Average`는 합계를 직접 구하지 않고 `Sum`에 맡깁니다. `(double)`로 바꾼 뒤 나누어야 정수 나눗셈이 되지 않습니다.

</details>

#### 5. 오버로딩으로 값 출력하기

이름이 모두 `PrintValue`인 메서드 세 개를 만드세요. `int`를 받으면 `정수: 값`, `double`을 받으면 `실수: 값`, `string`을 받으면 `문자열: 값`을 출력합니다. `Main`에서 `PrintValue(7)`, `PrintValue(3.5)`, `PrintValue("포션")`을 차례로 호출하세요.

**입력 예**

없음

**출력 예**

```text
정수: 7
실수: 3.5
문자열: 포션
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void PrintValue(int value)
    {
        Console.WriteLine($"정수: {value}");
    }

    static void PrintValue(double value)
    {
        Console.WriteLine($"실수: {value}");
    }

    static void PrintValue(string value)
    {
        Console.WriteLine($"문자열: {value}");
    }

    static void Main()
    {
        PrintValue(7);
        PrintValue(3.5);
        PrintValue("포션");
    }
}
```

세 메서드의 시그니처는 `PrintValue(int)`, `PrintValue(double)`, `PrintValue(string)`으로 서로 다릅니다. 컴파일러가 인자의 타입을 보고 맞는 메서드를 고릅니다. `7`은 `double`로도 바뀔 수 있지만, 타입이 정확히 맞는 `PrintValue(int)`가 있으면 그쪽을 고릅니다.

</details>

### 보통

#### 6. 범위 안의 정수 입력받기

`min`과 `max`를 받아, 그 사이의 정수가 입력될 때까지 다시 입력받고 그 수를 돌려주는 메서드 `ReadIntInRange(int min, int max)`를 만드세요. 숫자가 아니거나 범위를 벗어나면 `1부터 3 사이의 수를 입력하세요.`처럼 범위를 넣어 안내합니다. `Main`에서 `ReadIntInRange(1, 3)`으로 메뉴 번호를 받아 `선택: 번호`를 출력하세요.

**입력 예**

```text
abc
5
2
```

**출력 예**

```text
1부터 3 사이의 수를 입력하세요.
1부터 3 사이의 수를 입력하세요.
선택: 2
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int ReadIntInRange(int min, int max)
    {
        while (true)
        {
            string input = Console.ReadLine();
            if (int.TryParse(input, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max} 사이의 수를 입력하세요.");
        }
    }

    static void Main()
    {
        int menu = ReadIntInRange(1, 3);
        Console.WriteLine($"선택: {menu}");
    }
}
```

`&&`는 단락 평가를 하므로 `TryParse`가 실패하면 범위 검사는 하지 않습니다. `abc`는 변환에 실패해서, `5`는 범위를 벗어나서 다시 묻습니다.

</details>

#### 7. 세 수 정렬하기

두 변수의 값을 맞바꾸는 `Swap(ref int a, ref int b)`를 만들고, 이것을 써서 세 변수를 작은 수부터 정렬하는 `Sort3(ref int a, ref int b, ref int c)`를 만드세요. 정수 세 개를 입력받아 정렬한 결과를 한 줄에 출력합니다.

**입력 예**

```text
9
2
5
```

**출력 예**

```text
2 5 9
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Swap(ref int a, ref int b)
    {
        int temp = a;
        a = b;
        b = temp;
    }

    static void Sort3(ref int a, ref int b, ref int c)
    {
        if (a > b)
        {
            Swap(ref a, ref b);
        }
        if (b > c)
        {
            Swap(ref b, ref c);
        }
        if (a > b)
        {
            Swap(ref a, ref b);
        }
    }

    static void Main()
    {
        int x = int.Parse(Console.ReadLine());
        int y = int.Parse(Console.ReadLine());
        int z = int.Parse(Console.ReadLine());
        Sort3(ref x, ref y, ref z);
        Console.WriteLine($"{x} {y} {z}");
    }
}
```

9, 2, 5에서 첫 비교로 2, 9, 5가 되고, 둘째 비교로 가장 큰 9가 맨 뒤로 가 2, 5, 9가 됩니다. 셋째 비교는 앞의 두 수를 한 번 더 맞춥니다. `Sort3`의 `a`, `b`, `c`는 `x`, `y`, `z`의 다른 이름이고, 이것을 다시 `ref`로 `Swap`에 넘기므로 `Swap`이 바꾼 값이 `x`, `y`, `z`에 그대로 남습니다.

</details>

#### 8. 반복 출력 메서드

문자열 `text`를 `count`번 이어 붙여 한 줄로 출력하는 `Repeat(string text, int count = 3, string separator = " ")`를 만드세요. 반복 사이에는 `separator`를 넣습니다. `Main`에서 아래 네 가지로 호출하세요.

- `text`만 주기: `"야호"`
- `text`와 `count` 주기: `"공격!"`, 2번
- `count`를 건너뛰고 `separator`만 이름으로 주기: `"하"`, 구분 문자열 `""`
- 세 인자를 모두 이름으로, `count`, `text`, `separator` 순서로 주기: 5번, `"*"`, `""`

**입력 예**

없음

**출력 예**

```text
야호 야호 야호
공격! 공격!
하하하
*****
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Repeat(string text, int count = 3, string separator = " ")
    {
        for (int i = 0; i < count; i++)
        {
            if (i > 0)
            {
                Console.Write(separator);
            }
            Console.Write(text);
        }
        Console.WriteLine();
    }

    static void Main()
    {
        Repeat("야호");
        Repeat("공격!", 2);
        Repeat("하", separator: "");
        Repeat(count: 5, text: "*", separator: "");
    }
}
```

`if (i > 0)`으로 첫 번째 앞에는 구분 문자열을 넣지 않습니다. `Repeat("하", separator: "")`는 `count`를 건너뛰었으므로 `count`에 기본값 3이 들어갑니다. 모든 인자에 이름을 붙이면 순서를 바꿔 적어도 됩니다.

</details>

### 어려움

#### 9. 배열 통계 한 번에

공백으로 구분한 점수들을 한 줄로 입력받아 `int[]`로 바꾸고, 최저점, 최고점, 평균을 **메서드 한 번 호출로** 구하세요. 메서드는 `static void GetStats(int[] scores, out int min, out int max, out double average)`입니다. 평균은 소수 둘째 자리까지 출력합니다.

**입력 예**

```text
70 85 92 64 88
```

**출력 예**

```text
최저: 64
최고: 92
평균: 79.80
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int[] ParseScores(string line)
    {
        string[] parts = line.Split(' ');
        int[] scores = new int[parts.Length];
        for (int i = 0; i < parts.Length; i++)
        {
            scores[i] = int.Parse(parts[i]);
        }
        return scores;
    }

    static void GetStats(int[] scores, out int min, out int max, out double average)
    {
        min = scores[0];
        max = scores[0];
        int sum = 0;
        foreach (int score in scores)
        {
            if (score < min)
            {
                min = score;
            }
            if (score > max)
            {
                max = score;
            }
            sum += score;
        }
        average = (double)sum / scores.Length;
    }

    static void Main()
    {
        string line = Console.ReadLine();
        int[] scores = ParseScores(line);
        GetStats(scores, out int min, out int max, out double average);
        Console.WriteLine($"최저: {min}");
        Console.WriteLine($"최고: {max}");
        Console.WriteLine($"평균: {average:F2}");
    }
}
```

결과가 세 개라 `return` 하나로는 돌려줄 수 없으므로 `out` 매개변수 세 개로 내보냅니다. `min`과 `max`는 첫 요소로 시작해야 합니다. 0으로 시작하면 점수가 모두 양수일 때 최저가 0으로 남습니다. 문자열을 배열로 바꾸는 일은 `ParseScores`로 따로 떼어 `Main`을 짧게 했습니다.

</details>

#### 10. 메뉴 계산기

메뉴 번호를 입력받아 계산하는 계산기를 만드세요. `1` 더하기, `2` 빼기, `3` 곱하기, `4` 나누기, `0` 종료입니다. 1\~4를 고르면 정수 두 개를 더 입력받아 `결과: 값`을 출력하고 다시 메뉴 번호를 받습니다. 다음 조건을 지키세요.

- 정수 입력은 모두 메서드 `ReadInt()` 하나로 받고, 숫자가 아니면 `숫자를 다시 입력하세요.`를 출력한 뒤 다시 받습니다.
- 계산마다 메서드를 하나씩 만듭니다. 나누기는 `static bool TryDivide(int a, int b, out int result)`로 만들어, 나누는 수가 0이면 `false`를 돌려줍니다. 이때 `0으로 나눌 수 없습니다.`를 출력합니다.
- 0\~4가 아닌 번호에는 `없는 메뉴입니다.`를 출력합니다.

**입력 예**

```text
1
12
30
4
17
5
4
7
0
x
9
3
6
8
0
```

**출력 예**

```text
결과: 42
결과: 3
0으로 나눌 수 없습니다.
숫자를 다시 입력하세요.
없는 메뉴입니다.
결과: 48
계산기를 종료합니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int ReadInt()
    {
        while (true)
        {
            string input = Console.ReadLine();
            if (int.TryParse(input, out int value))
            {
                return value;
            }
            Console.WriteLine("숫자를 다시 입력하세요.");
        }
    }

    static int Add(int a, int b)
    {
        return a + b;
    }

    static int Subtract(int a, int b)
    {
        return a - b;
    }

    static int Multiply(int a, int b)
    {
        return a * b;
    }

    static bool TryDivide(int a, int b, out int result)
    {
        if (b == 0)
        {
            result = 0;
            return false;
        }
        result = a / b;
        return true;
    }

    static void Calculate(int menu)
    {
        int a = ReadInt();
        int b = ReadInt();
        switch (menu)
        {
            case 1:
                Console.WriteLine($"결과: {Add(a, b)}");
                break;
            case 2:
                Console.WriteLine($"결과: {Subtract(a, b)}");
                break;
            case 3:
                Console.WriteLine($"결과: {Multiply(a, b)}");
                break;
            case 4:
                if (TryDivide(a, b, out int result))
                {
                    Console.WriteLine($"결과: {result}");
                }
                else
                {
                    Console.WriteLine("0으로 나눌 수 없습니다.");
                }
                break;
        }
    }

    static void Main()
    {
        while (true)
        {
            int menu = ReadInt();
            if (menu == 0)
            {
                Console.WriteLine("계산기를 종료합니다.");
                return;
            }
            if (menu < 0 || menu > 4)
            {
                Console.WriteLine("없는 메뉴입니다.");
                continue;
            }
            Calculate(menu);
        }
    }
}
```

`TryDivide`는 `int.TryParse`와 같은 모양입니다. 성공 여부를 `bool`로 돌려주고 결과는 `out`으로 내보내며, 실패할 때도 `out` 매개변수에 0을 대입해 CS0177을 피합니다. `17 / 5`는 정수 나눗셈이라 3입니다. `Main`에는 메뉴를 받고 종료나 잘못된 번호를 거르는 흐름만 있고, 계산은 `Calculate`가 맡습니다.

</details>

---

[<< 이전 문서](./07-array.md) / [다음 문서 >>](./09-class-object.md)

[상위 문서로 돌아가기](./README.md)

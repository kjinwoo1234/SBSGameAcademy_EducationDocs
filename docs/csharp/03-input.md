# Chapter 03 입력

## 학습 목표

- 입력이 왜 필요한지 설명하고, 안내 출력부터 입력값이 돌아오기까지의 흐름을 말할 수 있다.
- `Console.ReadLine()`으로 키보드에서 한 줄을 입력받아 변수에 담을 수 있다.
- `Console.ReadLine()` 줄에 나오는 초록 물결선 경고가 무엇인지 알고, 빌드 경고와 빌드 오류를 구분할 수 있다.
- 입력은 항상 문자열이라는 점을 실행 결과로 설명할 수 있다.
- `int.Parse`, `double.Parse`로 문자열을 숫자로 바꿔 계산에 쓸 수 있다.
- 숫자가 아닌 글자를 변환하면 어떤 일이 생기는지 실행 결과를 읽고 설명할 수 있다.
- `Length`, `Trim`, `ToUpper`, `ToLower`, `Contains`, `Replace`로 입력받은 문자열을 다룰 수 있다.

## 본문

### 03-1 입력이 필요한 이유

지금까지 만든 프로그램은 출력할 값이 모두 소스 코드 안에 적혀 있었습니다. 닉네임을 변수에 담아 환영 인사를 출력하는 프로그램을 보겠습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string nickname = "Jinwoo";
        Console.WriteLine($"{nickname}님, 용사의 모험에 오신 것을 환영합니다!");
    }
}
```

**실행 결과**

```text
Jinwoo님, 용사의 모험에 오신 것을 환영합니다!
```

- 몇 번을 실행해도 `Jinwoo`만 나옵니다.
- 다른 사람이 이 게임을 하려면 소스 코드의 `"Jinwoo"`를 고치고 다시 빌드해야 합니다.

게임은 플레이어마다 다른 닉네임을 씁니다. 그래서 닉네임은 코드를 쓸 때 정하지 않고, 프로그램이 **실행되는 동안** 플레이어에게 물어서 받아야 합니다. 이렇게 프로그램이 실행 중에 키보드 등으로 값을 받는 것을 **입력**이라고 합니다.

입력을 받는 프로그램은 다음 순서로 움직입니다.

```text
① 안내 문구 출력     콘솔에 "닉네임 입력: "이 나옵니다.
        │
        ▼
② 입력 대기          프로그램이 멈추고 커서가 깜빡입니다.
        │
        ▼
③ 사용자가 입력      키보드로 Kim을 치고 Enter를 누릅니다.
        │
        ▼
④ 문자열이 돌아옴    "Kim"이 프로그램으로 돌아와 변수에 담깁니다.
        │
        ▼
⑤ 다음 문 실행       "Kim님, 환영합니다!"를 출력합니다.
```

- ①이 없으면 사용자는 프로그램이 무엇을 기다리는지 알 수 없습니다. 그래서 입력 앞에는 늘 안내 문구를 출력합니다.
- ②에서 프로그램은 Enter가 눌릴 때까지 다음 문으로 넘어가지 않습니다.
- ④에서 돌아오는 값은 언제나 **문자열**입니다. 이 점은 03-5에서 자세히 다룹니다.

### 03-2 `Console.ReadLine()`

키보드로 한 줄을 입력받을 때는 **`Console.ReadLine()`**을 씁니다. ReadLine은 "한 줄(Line)을 읽는다(Read)"는 뜻입니다.

```text
string name = Console.ReadLine();
  │      │       │       │      └─ 괄호 안에 넣을 것이 없어도 ()는 꼭 씁니다.
  │      │       │       └──────── 한 줄을 읽는 메서드
  │      │       └──────────────── 콘솔 기능 모음 (WriteLine과 같은 Console)
  │      └──────────────────────── 입력값을 담을 변수
  └─────────────────────────────── 입력값은 문자열이므로 string
```

`Console.ReadLine()`이 실행되면 프로그램은 사용자가 Enter를 누를 때까지 기다립니다. Enter를 누르면 그때까지 친 글자들이 문자열 하나로 돌아오고, `=`가 그 문자열을 왼쪽 변수에 넣습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름 입력: ");
        string name = Console.ReadLine();
        Console.WriteLine($"안녕하세요, {name}님!");
    }
}
```

**실행 결과** (입력: Jinwoo)

```text
이름 입력: Jinwoo
안녕하세요, Jinwoo님!
```

실행하면 다음 순서로 진행됩니다.

1. `Ctrl + F5`로 실행하면 콘솔 창에 `이름 입력: `이 나오고, 그 뒤에서 커서가 깜빡이며 멈춰 있습니다.
2. 키보드로 `Jinwoo`를 칩니다. 친 글자는 안내 문구 바로 뒤에 나타납니다.
3. Enter를 누르면 `"Jinwoo"`가 `name`에 담기고, 다음 줄의 `WriteLine`이 인사를 출력합니다.

- 실행 결과의 `Jinwoo`는 프로그램이 출력한 것이 아니라 사용자가 친 글자입니다. 입력이 있는 실행 결과에는 사용자가 친 글자도 콘솔에 보이는 자리에 그대로 적습니다.
- `{name}`에는 실행할 때마다 사용자가 친 이름이 들어갑니다. 코드를 고치지 않아도 `Kim`을 치면 `안녕하세요, Kim님!`이 나옵니다.

**안내 문구에 `Write`를 쓰는 이유**

안내 문구를 `WriteLine`으로 출력하면 줄이 바뀐 뒤에 입력을 받습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("이름을 입력하세요.");
        string name = Console.ReadLine();
        Console.WriteLine($"안녕하세요, {name}님!");
    }
}
```

**실행 결과** (입력: Jinwoo)

```text
이름을 입력하세요.
Jinwoo
안녕하세요, Jinwoo님!
```

| 안내 문구 | 입력하는 자리 | 어울리는 경우 |
|---|---|---|
| `Console.Write("이름 입력: ");` | 안내 문구와 같은 줄 | 짧은 값 하나를 받을 때 |
| `Console.WriteLine("이름을 입력하세요.");` | 다음 줄 | 안내가 길거나 여러 줄일 때 |

둘 다 동작은 같습니다. 이 과정은 짧은 안내를 `Write`로 출력하고, 안내 끝에 `: `처럼 공백을 하나 두어 입력한 글자와 붙지 않게 합니다.

**Enter와 공백은 어떻게 들어갈까**

입력값의 앞뒤에 `[`와 `]`를 붙여 출력하면 변수에 정확히 무엇이 들어 있는지 볼 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("한 줄 입력: ");
        string line = Console.ReadLine();
        Console.WriteLine($"[{line}]");
    }
}
```

**실행 결과** (입력: 용사 Kim)

```text
한 줄 입력: 용사 Kim
[용사 Kim]
```

- `]`가 `Kim` 바로 뒤에 붙어 있습니다. 마지막에 누른 Enter는 입력을 끝내는 신호일 뿐, 문자열에 들어가지 않습니다.
- `용사`와 `Kim` 사이의 공백은 그대로 들어 있습니다. `ReadLine`은 공백이 있어도 Enter까지의 한 줄을 통째로 읽습니다.

### 03-3 초록 물결선 CS8600

03-2의 프로그램을 Visual Studio에 입력하면 `Console.ReadLine()` 아래에 초록색 물결선이 생깁니다. 마우스를 물결선 위에 올리면 설명 상자가 뜨고, 같은 내용이 오류 목록 창에도 나옵니다.

**빌드 경고**

```text
Program.cs(8,23): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

- `(8,23)`은 8번째 줄 23번째 칸, 곧 `Console.ReadLine()`이 시작하는 자리입니다.
- `error`가 아니라 **`warning`**입니다. 이런 알림을 **빌드 경고**라고 합니다.

뜻은 "입력이 없을 수도 있다"는 알림입니다. 키보드로 입력을 받는 지금의 프로그램에서는 실행에 문제가 없습니다. 이 경고의 정확한 뜻과 없애는 방법은 Chapter 28에서 다룹니다. 그때까지 이 과정의 예제는 `string name = Console.ReadLine();`을 이 모양 그대로 쓰고, 경고는 그대로 둡니다.

Visual Studio에서 확인하는 순서는 다음과 같습니다.

1. `Console.ReadLine()` 아래의 초록 물결선에 마우스를 올립니다. `CS8600`과 위의 설명이 적힌 상자가 뜹니다.
2. 메뉴 **보기 → 오류 목록**을 엽니다. 위쪽의 **경고** 버튼이 눌려 있으면 `CS8600` 줄이 보입니다.
3. `Ctrl + F5`를 누르면 경고가 있어도 프로그램이 실행됩니다.

Chapter 01에서 본 빌드 오류와 비교하면 다음과 같습니다.

| 구분 | 빌드 오류 | 빌드 경고 |
|---|---|---|
| 출력 모양 | `error CS1002` | `warning CS8600` |
| 편집기 표시 | 빨간 물결선 | 초록 물결선 |
| 실행 | 실행 파일이 만들어지지 않아 실행할 수 없음 | 실행 파일이 만들어지고 실행됨 |
| 뜻 | C# 문법에 맞지 않아 번역할 수 없음 | 번역은 되지만 문제가 생길 수 있는 곳 |
| 할 일 | 반드시 고친다 | 이유를 읽고 판단한다 |

경고는 무시해도 되는 메시지가 아닙니다. 대부분의 경고는 실제 실수를 알려 주므로 처음 보는 경고는 항상 읽어 봅니다. `ReadLine`의 CS8600은 그 뜻을 알고 남겨 두는 경우입니다.

### 03-4 여러 번 입력받기

`Console.ReadLine()`은 한 번 실행될 때 한 줄만 읽습니다. 값 세 개가 필요하면 `ReadLine`을 세 번 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string name = Console.ReadLine();
        Console.Write("직업: ");
        string job = Console.ReadLine();
        Console.Write("한마디: ");
        string words = Console.ReadLine();

        Console.WriteLine();
        Console.WriteLine($"[{job}] {name}: \"{words}\"");
    }
}
```

**실행 결과** (입력: Jinwoo, 전사, 드래곤을 쓰러뜨리겠다!)

```text
이름: Jinwoo
직업: 전사
한마디: 드래곤을 쓰러뜨리겠다!

[전사] Jinwoo: "드래곤을 쓰러뜨리겠다!"
```

문은 위에서 아래로 하나씩 실행되므로, 프로그램은 세 번 멈춰서 기다립니다.

| 순서 | 실행되는 문 | 콘솔에서 일어나는 일 | 변수 |
|---|---|---|---|
| 1 | `Console.Write("이름: ");` | `이름: ` 출력 | |
| 2 | `string name = Console.ReadLine();` | 멈춤, `Jinwoo` 입력 후 Enter | `name`은 `"Jinwoo"` |
| 3 | `Console.Write("직업: ");` | `직업: ` 출력 | |
| 4 | `string job = Console.ReadLine();` | 멈춤, `전사` 입력 후 Enter | `job`은 `"전사"` |
| 5 | `Console.Write("한마디: ");` | `한마디: ` 출력 | |
| 6 | `string words = Console.ReadLine();` | 멈춤, 문장 입력 후 Enter | `words`는 `"드래곤을 쓰러뜨리겠다!"` |
| 7 | `Console.WriteLine();` | 빈 줄 출력 | |
| 8 | 마지막 `WriteLine` | 세 변수를 넣은 문장 출력 | |

- 입력값마다 변수를 따로 두었기 때문에 마지막 줄에서 셋을 원하는 순서로 섞어 쓸 수 있습니다.
- `\"`는 Chapter 01의 이스케이프 시퀀스로, 문자열 안에 큰따옴표를 넣습니다.

**같은 변수에 다시 입력받으면**

입력값도 변수에 대입된 값이므로, 같은 변수에 다시 `ReadLine`의 결과를 대입하면 앞의 값은 사라집니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("첫 번째 입력: ");
        string text = Console.ReadLine();
        Console.Write("두 번째 입력: ");
        text = Console.ReadLine();

        Console.WriteLine($"text: {text}");
    }
}
```

**실행 결과** (입력: 슬라임, 고블린)

```text
첫 번째 입력: 슬라임
두 번째 입력: 고블린
text: 고블린
```

- 두 번째 `ReadLine` 줄은 선언이 아니라 대입이므로 `string`을 붙이지 않습니다.
- `text`에는 마지막에 들어간 `"고블린"`만 남습니다. 두 값을 모두 쓰려면 변수를 두 개 만듭니다.

### 03-5 입력은 문자열이다

나이를 입력받아 10년 뒤의 나이를 출력해 보겠습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("나이 입력: ");
        string ageText = Console.ReadLine();
        Console.WriteLine($"10년 뒤 나이: {ageText + 10}");
    }
}
```

**실행 결과** (입력: 20)

```text
나이 입력: 20
10년 뒤 나이: 2010
```

30이 아니라 `2010`이 나왔습니다. 키보드로 친 `20`은 숫자 20이 아니라 문자 `'2'`와 `'0'`으로 된 문자열 `"20"`이기 때문입니다.

```text
키보드로 친 것:   2   0   Enter
                  │   │
ageText에 든 값:  "20"   ← 숫자 20이 아니라 글자 두 개
```

Chapter 02에서 문자열에 `+`로 다른 값을 붙이면 **문자열 연결**이 된다고 했습니다. 그래서 `ageText + 10`은 `"20"` 뒤에 `10`을 이어 붙인 `"2010"`입니다.

두 입력을 모두 문자열로 받아 더하면 결과가 더 분명하게 보입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("첫 번째 수: ");
        string a = Console.ReadLine();
        Console.Write("두 번째 수: ");
        string b = Console.ReadLine();

        Console.WriteLine($"a + b: {a + b}");
    }
}
```

**실행 결과** (입력: 3, 4)

```text
첫 번째 수: 3
두 번째 수: 4
a + b: 34
```

- `"3" + "4"`는 문자열 두 개를 이어 붙인 `"34"`입니다. 덧셈 7이 아닙니다.

**`int` 변수에 바로 담으면**

숫자가 필요하니 처음부터 `int` 변수에 담으면 될 것 같지만, 컴파일러가 막습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("나이 입력: ");
        int age = Console.ReadLine();
        Console.WriteLine(age);
    }
}
```

**빌드 오류**

```text
Program.cs(8,19): error CS0029: 암시적으로 'string' 형식을 'int' 형식으로 변환할 수 없습니다.
```

- Chapter 02에서 본 CS0029와 같은 오류입니다. `Console.ReadLine()`이 돌려주는 값은 `string`이고, `string` 값은 `int` 변수에 그냥 넣을 수 없습니다.
- 이 프로그램은 빌드되지 않으므로 실행할 수 없습니다.

```text
Console.ReadLine() ──▶ string "20" ──✕──▶ int age
                                   바로 넣을 수 없음
```

문자열 `"20"`을 숫자 20으로 바꾸는 단계가 따로 필요합니다. 이렇게 값을 다른 타입의 값으로 바꾸는 것을 **변환**이라고 합니다.

### 03-6 `int.Parse`

**`int.Parse(문자열)`**은 숫자 모양의 문자열을 `int` 값으로 바꿔 돌려줍니다. Parse는 "글을 읽어 뜻을 풀다"라는 뜻입니다.

```text
int age = int.Parse(ageText);
 │    │    │    │      └─ 바꿀 문자열 (예: "20")
 │    │    │    └──────── 문자열을 읽어 숫자로 바꾸는 메서드
 │    │    └───────────── int 타입이 가진 기능
 │    └────────────────── 결과를 담을 변수
 └─────────────────────── 결과는 int
```

먼저 입력 없이, 문자열 리터럴을 바꿔 결과에 1을 더해 봅니다. 숫자로 바뀌었다면 덧셈이 되고, 문자열 그대로라면 뒤에 `1`이 붙습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = int.Parse("100");
        int b = int.Parse("-15");
        int c = int.Parse(" 42 ");

        Console.WriteLine(a + 1);
        Console.WriteLine(b + 1);
        Console.WriteLine(c + 1);
    }
}
```

**실행 결과**

```text
101
-14
43
```

- `"100"`은 정수 100이 되어 `a + 1`이 101입니다. 이어 붙인 `1001`이 아닙니다.
- `"-15"`처럼 앞에 `-`가 붙은 음수도 바뀝니다.
- `" 42 "`처럼 숫자 앞뒤에 공백이 있어도 공백을 빼고 42로 바꿉니다.

이제 03-5의 나이 프로그램을 고칩니다. 입력은 문자열 변수에 받고, `int.Parse`로 바꾼 값을 `int` 변수에 담습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("나이 입력: ");
        string ageText = Console.ReadLine();
        int age = int.Parse(ageText);

        Console.WriteLine($"지금 나이: {age}");
        Console.WriteLine($"10년 뒤 나이: {age + 10}");
    }
}
```

**실행 결과** (입력: 20)

```text
나이 입력: 20
지금 나이: 20
10년 뒤 나이: 30
```

| 변수 | 타입 | 값 | `+ 10`의 결과 |
|---|---|---|---|
| `ageText` | `string` | `"20"` | `"2010"` (문자열 연결) |
| `age` | `int` | `20` | `30` (덧셈) |

- 출력하면 `ageText`와 `age` 모두 `20`으로 보이지만, 타입이 달라서 `+`의 동작이 다릅니다.
- `int.Parse`는 `ageText`를 바꾸지 않습니다. 바꾼 결과를 새로 돌려줄 뿐이므로 `ageText`에는 여전히 `"20"`이 들어 있습니다.

이 프로그램을 빌드하면 03-3의 CS8600 외에 경고가 하나 더 나옵니다.

**빌드 경고**

```text
Program.cs(8,26): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(9,29): warning CS8604: 'int int.Parse(string s)'의 매개 변수 's'에 대한 가능한 null 참조 인수입니다.
```

CS8604도 CS8600과 같은 뜻으로, "입력이 없을 수도 있는 값을 `int.Parse`에 넘긴다"는 알림입니다. 실행에는 문제가 없으며 Chapter 28에서 함께 다룹니다.

**줄여 쓰기**

입력받은 문자열을 다른 곳에 쓰지 않는다면, `ReadLine`의 결과를 변수에 담지 않고 바로 `int.Parse`에 넘길 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨 입력: ");
        int level = int.Parse(Console.ReadLine());

        Console.WriteLine($"현재 레벨: {level}");
        Console.WriteLine($"다음 레벨: {level + 1}");
    }
}
```

**실행 결과** (입력: 9)

```text
레벨 입력: 9
현재 레벨: 9
다음 레벨: 10
```

`int.Parse(Console.ReadLine())`처럼 괄호가 겹쳐 있으면 안쪽부터 실행됩니다.

```text
int level = int.Parse(Console.ReadLine());
                      └──────①──────────┘   입력을 기다렸다가 "9"를 돌려줌
            └────────────②──────────────┘   "9"를 받아 9로 바꿈
└──③──┘                                     9를 level에 넣음
```

- 이 줄에서는 CS8600 대신 CS8604 경고 하나가 나옵니다. 뜻은 같습니다.
- 숫자 하나만 받을 때는 이 짧은 모양을 많이 씁니다. 입력한 글자를 그대로 다시 출력해야 한다면 앞의 나이 예처럼 문자열 변수에 먼저 담습니다.

### 03-7 `double.Parse`

소수점이 있는 값을 입력받을 때는 **`double.Parse`**로 `double` 값으로 바꿉니다. 쓰는 방법은 `int.Parse`와 같습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이동 속도 입력: ");
        double speed = double.Parse(Console.ReadLine());

        Console.WriteLine($"현재 속도: {speed}");
        Console.WriteLine($"신발 장착 후: {speed + 1.5}");
        Console.WriteLine($"소수 둘째 자리까지: {speed:F2}");
    }
}
```

**실행 결과** (입력: 3.2)

```text
이동 속도 입력: 3.2
현재 속도: 3.2
신발 장착 후: 4.7
소수 둘째 자리까지: 3.20
```

- `"3.2"`가 실수 3.2로 바뀌었으므로 `speed + 1.5`는 덧셈 4.7입니다.
- Chapter 02의 `{speed:F2}`로 소수 둘째 자리까지 출력할 수 있습니다.

`double.Parse`는 소수점이 없는 문자열도 바꿉니다. 정수도 실수의 한 가지이기 때문입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("키 입력: ");
        double height = double.Parse(Console.ReadLine());

        Console.WriteLine($"키: {height}");
        Console.WriteLine($"신발을 신은 키: {height + 2.5}");
    }
}
```

**실행 결과** (입력: 175)

```text
키 입력: 175
키: 175
신발을 신은 키: 177.5
```

- `"175"`도 실수 175로 바뀝니다. `double` 값 175는 소수 부분이 없으므로 `175`로 출력됩니다.
- 반대로 `int.Parse("3.5")`처럼 소수점이 있는 문자열을 `int.Parse`에 넣으면 바꿀 수 없습니다. 이때 일어나는 일은 03-8에서 봅니다.

**타입마다 있는 `Parse`**

Chapter 02에서 배운 숫자 타입은 모두 같은 모양의 `Parse`를 가지고 있습니다. 담을 변수의 타입과 같은 이름을 씁니다.

| 결과 타입 | 변환 | 예 |
|---|---|---|
| `int` | `int.Parse(문자열)` | `int.Parse("20")` → `20` |
| `long` | `long.Parse(문자열)` | `long.Parse("5000000000")` → `5000000000` |
| `float` | `float.Parse(문자열)` | `float.Parse("2.5")` → `2.5f` |
| `double` | `double.Parse(문자열)` | `double.Parse("3.2")` → `3.2` |

```csharp
using System;

class Program
{
    static void Main()
    {
        long totalExp = long.Parse("5000000000");
        float moveSpeed = float.Parse("2.5");

        Console.WriteLine(totalExp + 1);
        Console.WriteLine(moveSpeed + 0.5f);
    }
}
```

**실행 결과**

```text
5000000001
3
```

- `"5000000000"`은 `int`의 범위를 넘으므로 `long.Parse`로 바꿔 `long` 변수에 담습니다.
- `float.Parse`의 결과는 `float`이므로 `float` 리터럴 `0.5f`와 더합니다. 2.5 + 0.5 = 3이고, 소수 부분이 없어 `3`으로 출력됩니다.

### 03-8 숫자가 아닌 글자를 넣으면

`int.Parse`는 숫자로 읽을 수 있는 문자열만 바꿀 수 있습니다. 03-6의 나이 프로그램에 숫자가 아닌 글자를 넣어 보겠습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("나이 입력: ");
        string ageText = Console.ReadLine();
        int age = int.Parse(ageText);

        Console.WriteLine($"10년 뒤 나이: {age + 10}");
    }
}
```

**실행 결과** (입력: abc)

```text
나이 입력: abc
Unhandled exception. System.FormatException: The input string 'abc' was not in a correct format.
   at System.Number.ThrowFormatException[TChar](ReadOnlySpan`1 value)
   at System.Int32.Parse(String s)
   at Program.Main() in ...\Program.cs:line 9
```

빌드는 성공했고 프로그램도 실행되었지만, 9번째 줄에서 프로그램이 멈췄습니다. 이렇게 실행 중에 문제가 생겨 프로그램이 더 진행할 수 없는 상황을 **예외**라고 합니다. 출력은 다음과 같이 읽습니다.

| 부분 | 뜻 |
|---|---|
| `Unhandled exception.` | 처리되지 않은 예외가 생겨 프로그램이 멈췄습니다. |
| `System.FormatException` | 예외의 종류입니다. Format은 "형식"이라는 뜻으로, 값의 모양이 맞지 않는다는 예외입니다. |
| `The input string 'abc' was not in a correct format.` | 입력 문자열 `'abc'`의 형식이 올바르지 않다는 설명입니다. |
| `at System.Int32.Parse(String s)` | 예외가 생긴 메서드입니다. `Int32`는 `int`의 다른 이름입니다. |
| `at Program.Main() in ...\Program.cs:line 9` | 우리 코드에서 문제가 된 줄입니다. 9번째 줄 `int.Parse(ageText)`입니다. |

- `10년 뒤 나이:` 줄은 출력되지 않았습니다. 예외가 생긴 줄에서 프로그램이 끝나므로 그 뒤의 문은 실행되지 않습니다.
- `...\Program.cs` 자리에는 실제로 프로젝트 폴더의 전체 경로가 나옵니다.

같은 프로그램에서 다른 입력도 실패합니다.

**실행 결과** (입력: Enter만 누름)

```text
나이 입력: 
Unhandled exception. System.FormatException: The input string '' was not in a correct format.
   at System.Number.ThrowFormatException[TChar](ReadOnlySpan`1 value)
   at System.Int32.Parse(String s)
   at Program.Main() in ...\Program.cs:line 9
```

- 아무것도 치지 않고 Enter를 누르면 `ReadLine`은 글자가 하나도 없는 빈 문자열 `""`을 돌려줍니다. 빈 문자열은 숫자로 읽을 수 없으므로 `''`라는 설명과 함께 같은 예외가 납니다.

**실행 결과** (입력: 3.5)

```text
나이 입력: 3.5
Unhandled exception. System.FormatException: The input string '3.5' was not in a correct format.
   at System.Number.ThrowFormatException[TChar](ReadOnlySpan`1 value)
   at System.Int32.Parse(String s)
   at Program.Main() in ...\Program.cs:line 9
```

- `"3.5"`는 숫자이지만 정수가 아닙니다. `int.Parse`는 소수점이 있는 문자열을 바꾸지 못합니다. 실수를 받으려면 03-7의 `double.Parse`를 씁니다.

**실행 결과** (입력: 3000000000)

```text
나이 입력: 3000000000
Unhandled exception. System.OverflowException: Value was either too large or too small for an Int32.
   at System.Number.ThrowOverflowException[TInteger]()
   at System.Int32.Parse(String s)
   at Program.Main() in ...\Program.cs:line 9
```

- 모양은 정수이지만 Chapter 02의 `int.MaxValue`(2147483647)보다 큽니다. 이번에는 종류가 `OverflowException`으로, "`int`에 담기에 너무 크거나 작다"는 예외입니다.

| 입력 | 결과 |
|---|---|
| `20` | 20으로 바뀜 |
| ` 20 ` | 앞뒤 공백을 빼고 20으로 바뀜 |
| `-5` | -5로 바뀜 |
| `abc` | `FormatException` |
| Enter만 누름 | `FormatException` |
| `3.5` | `FormatException` |
| `3000000000` | `OverflowException` |

잘못된 입력에도 멈추지 않는 프로그램을 만드는 방법은 두 가지가 있습니다. 잘못된 입력을 걸러 내는 `int.TryParse`는 Chapter 08에서, 예외를 잡는 `try-catch`는 Chapter 16에서 다룹니다. 그때까지 숫자를 입력받는 예제에서는 **숫자만 입력합니다**.

### 03-9 두 수 입력받아 계산하기

숫자 두 개를 입력받아 계산하는 전형적인 모양입니다. 공격력과 방어력을 입력받아 피해를 구합니다. 피해는 공격력에서 방어력을 뺀 값으로 정합니다.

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

        Console.WriteLine($"능력치 합: {atk + def}");
        Console.WriteLine($"피해: {atk - def}");
    }
}
```

**실행 결과** (입력: 30, 12)

```text
공격력: 30
방어력: 12
능력치 합: 42
피해: 18
```

- 두 값을 모두 `int.Parse`로 바꿨기 때문에 `+`는 덧셈, `-`는 뺄셈으로 계산됩니다.
- `{ }` 안에 계산식을 바로 적으면 계산한 결과가 출력됩니다. 곱셈, 나눗셈 같은 다른 연산자는 Chapter 04에서 다룹니다.

**변환을 빠뜨리면**

두 값을 문자열 그대로 두고 빼면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("공격력: ");
        string atkText = Console.ReadLine();
        Console.Write("방어력: ");
        string defText = Console.ReadLine();

        Console.WriteLine($"피해: {atkText - defText}");
    }
}
```

**빌드 오류**

```text
Program.cs(12,34): error CS0019: '-' 연산자는 'string' 및 'string' 형식의 피연산자에 적용할 수 없습니다.
```

- 문자열에는 `-`가 없습니다. 그래서 컴파일러가 빌드 단계에서 막아 줍니다.
- `+`는 문자열 연결이라는 뜻이 있어서 빌드 오류가 나지 않습니다. 03-5에서 본 것처럼 `"30" + "12"`는 조용히 `"3012"`가 됩니다. 그래서 `-`보다 `+`의 실수가 더 찾기 어렵습니다.

**계산 결과를 변수에 담아 이어 쓰기**

계산 결과를 변수에 담아 두면 다음 계산에 이어서 쓸 수 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = 100;

        Console.Write("슬라임의 공격력: ");
        int atk = int.Parse(Console.ReadLine());
        Console.Write("용사의 방어력: ");
        int def = int.Parse(Console.ReadLine());

        int damage = atk - def;
        hp = hp - damage;

        Console.WriteLine($"용사가 {damage}의 피해를 입었다.");
        Console.WriteLine($"남은 HP: {hp}");
    }
}
```

**실행 결과** (입력: 25, 7)

```text
슬라임의 공격력: 25
용사의 방어력: 7
용사가 18의 피해를 입었다.
남은 HP: 82
```

| 줄 | `atk` | `def` | `damage` | `hp` |
|---|---|---|---|---|
| `int hp = 100;` | | | | 100 |
| 공격력 입력 | 25 | | | 100 |
| 방어력 입력 | 25 | 7 | | 100 |
| `int damage = atk - def;` | 25 | 7 | 18 | 100 |
| `hp = hp - damage;` | 25 | 7 | 18 | 82 |

- `hp = hp - damage;`는 Chapter 02의 대입입니다. 오른쪽에서 100 - 18 = 82를 계산한 뒤 그 값을 `hp`에 넣습니다.

### 03-10 문자열의 길이 `Length`

입력받은 문자열도 Chapter 02의 문자열과 똑같은 `string` 값입니다. `string` 값에는 글자를 다루는 기능이 여러 가지 들어 있고, 변수 이름 뒤에 점 `.`을 찍고 기능의 이름을 적어서 씁니다. `Console.WriteLine`이 "`Console`의 `WriteLine`"인 것처럼, `nickname.Length`는 "`nickname`의 `Length`"라고 읽습니다.

**`Length`**는 문자열에 든 글자 수입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("닉네임 입력: ");
        string nickname = Console.ReadLine();

        Console.WriteLine($"닉네임: {nickname}");
        Console.WriteLine($"글자 수: {nickname.Length}");
    }
}
```

**실행 결과** (입력: Jinwoo)

```text
닉네임 입력: Jinwoo
닉네임: Jinwoo
글자 수: 6
```

**실행 결과** (입력: 용사)

```text
닉네임 입력: 용사
닉네임: 용사
글자 수: 2
```

**실행 결과** (입력: 용사 Kim)

```text
닉네임 입력: 용사 Kim
닉네임: 용사 Kim
글자 수: 6
```

**실행 결과** (입력: Enter만 누름)

```text
닉네임 입력: 
닉네임: 
글자 수: 0
```

- 영어 `Jinwoo`는 6글자입니다.
- 한글도 한 글자를 1로 셉니다. `용사`는 2입니다.
- 공백도 글자입니다. `용사 Kim`은 `용`, `사`, 공백, `K`, `i`, `m`으로 6입니다.
- Enter만 누르면 빈 문자열 `""`이 들어오고 길이는 0입니다.

**`Length` 뒤에는 괄호가 없다**

`Length`는 계산을 시키는 메서드가 아니라 문자열이 가진 값이어서 괄호 없이 씁니다. 이렇게 괄호 없이 값을 읽는 멤버는 Chapter 10의 프로퍼티에서 다룹니다. 습관처럼 괄호를 붙이면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string nickname = "Kim";
        Console.WriteLine(nickname.Length());
    }
}
```

**빌드 오류**

```text
Program.cs(8,36): error CS1955: 호출할 수 없는 멤버인 'string.Length'은(는) 메서드처럼 사용할 수 없습니다.
```

- "메서드처럼 사용할 수 없다"는 말은 `()`를 붙이지 말라는 뜻입니다. `nickname.Length`로 고치면 `3`이 출력됩니다.

**CS8602 경고**

입력받은 문자열에 처음으로 `.Length`를 쓰는 줄에도 초록 물결선이 생깁니다.

**빌드 경고**

```text
Program.cs(8,27): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(11,36): warning CS8602: null 가능 참조에 대한 역참조입니다.
```

- 11번째 줄은 `{nickname.Length}`가 있는 줄입니다. CS8602도 "입력이 없을 수도 있는 값의 기능을 쓴다"는 같은 종류의 알림입니다.
- 실행에는 문제가 없으며, 뜻은 CS8600, CS8604와 함께 Chapter 28에서 다룹니다.

| 경고 | 나오는 곳 | 예 |
|---|---|---|
| CS8600 | `ReadLine`의 결과를 `string` 변수에 담는 줄 | `string name = Console.ReadLine();` |
| CS8604 | 입력값을 `int.Parse` 같은 메서드에 넘기는 줄 | `int.Parse(Console.ReadLine())` |
| CS8602 | 입력값에 처음으로 `.`을 찍어 기능을 쓰는 줄 | `name.Length` |

### 03-11 `Trim`

사용자는 실수로 입력 앞뒤에 공백을 넣기도 합니다. 눈에는 잘 보이지 않지만 공백도 글자이므로, 닉네임 `Kim` 앞뒤에 공백이 붙으면 다른 문자열이 됩니다.

**`Trim()`**은 문자열의 맨 앞과 맨 뒤에 있는 공백을 모두 뺀 문자열을 돌려줍니다. Trim은 "다듬다"라는 뜻입니다. `Length`와 달리 일을 시키는 메서드이므로 `()`를 붙입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("닉네임 입력: ");
        string raw = Console.ReadLine();
        string nickname = raw.Trim();

        Console.WriteLine($"[{raw}] 글자 수 {raw.Length}");
        Console.WriteLine($"[{nickname}] 글자 수 {nickname.Length}");
    }
}
```

**실행 결과** (입력: 앞뒤에 공백을 두 칸씩 넣은 Kim)

```text
닉네임 입력:   Kim  
[  Kim  ] 글자 수 7
[Kim] 글자 수 3
```

```text
raw       : [ · · K i m · · ]   7글자   (· 은 공백)
              └┬┘       └┬┘
               └ 앞뒤 공백 ┘ 을 뺌
nickname  : [ K i m ]           3글자
```

- `raw`는 공백 네 개와 `Kim`으로 7글자이고, `Trim()`의 결과인 `nickname`은 3글자입니다.
- 첫 줄에서 `raw`에는 여전히 공백이 남아 있습니다. `Trim()`은 `raw`를 바꾸지 않고, 공백을 뺀 **새 문자열**을 만들어 돌려줍니다. 그래서 결과를 쓰려면 `string nickname = raw.Trim();`처럼 변수에 담아야 합니다.

**가운데 공백은 그대로**

`Trim()`은 맨 앞과 맨 뒤의 공백만 뺍니다. 글자 사이의 공백은 남깁니다.

**실행 결과** (입력: 앞에 공백 두 칸, 뒤에 공백 한 칸을 넣은 용사 Kim)

```text
닉네임 입력:   용사 Kim 
[  용사 Kim ] 글자 수 9
[용사 Kim] 글자 수 6
```

- `용사`와 `Kim` 사이의 공백은 남아 있습니다. 글자 사이의 공백까지 지우는 방법은 03-13의 `Replace`에서 봅니다.

닉네임, 명령어처럼 정확히 비교하거나 저장할 입력은 받자마자 `Trim()`을 해 두는 것이 안전합니다.

### 03-12 `ToUpper`와 `ToLower`

`yes`를 입력하라고 해도 사용자는 `Yes`, `YES`, `yEs`처럼 대소문자를 섞어 칩니다. C#은 대소문자를 구분하므로 이 넷은 모두 다른 문자열입니다. 이럴 때 모두 한 가지 모양으로 맞추면 다루기 쉽습니다.

- **`ToUpper()`**: 영어 소문자를 모두 대문자로 바꾼 새 문자열을 돌려줍니다.
- **`ToLower()`**: 영어 대문자를 모두 소문자로 바꾼 새 문자열을 돌려줍니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("계속할까요? yes 또는 no: ");
        string answer = Console.ReadLine();
        string lower = answer.ToLower();
        string upper = answer.ToUpper();

        Console.WriteLine($"입력  : {answer}");
        Console.WriteLine($"ToLower: {lower}");
        Console.WriteLine($"ToUpper: {upper}");
    }
}
```

**실행 결과** (입력: Yes)

```text
계속할까요? yes 또는 no: Yes
입력  : Yes
ToLower: yes
ToUpper: YES
```

**실행 결과** (입력: yEs)

```text
계속할까요? yes 또는 no: yEs
입력  : yEs
ToLower: yes
ToUpper: YES
```

- `Yes`와 `yEs`는 다른 입력이지만 `ToLower()`의 결과는 둘 다 `yes`입니다. 이렇게 맞춰 두면 입력을 한 가지 모양으로만 다루면 됩니다.

**영어가 아닌 글자는 그대로**

대소문자가 없는 한글, 숫자, 기호는 바뀌지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string name = "Kim용사 Lv3!";

        Console.WriteLine(name.ToUpper());
        Console.WriteLine(name.ToLower());
    }
}
```

**실행 결과**

```text
KIM용사 LV3!
kim용사 lv3!
```

**결과를 담지 않으면 아무것도 바뀌지 않는다**

`Trim()`과 마찬가지로 `ToUpper()`도 원래 문자열을 바꾸지 않고 새 문자열을 돌려줍니다. 돌려받은 결과를 어디에도 담지 않으면 그 결과는 그냥 버려집니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string command = "Attack";

        command.ToUpper();
        Console.WriteLine(command);

        command = command.ToUpper();
        Console.WriteLine(command);
    }
}
```

**실행 결과**

```text
Attack
ATTACK
```

- 첫 번째 `command.ToUpper();`는 `"ATTACK"`을 만들었지만 아무 변수에도 담지 않았습니다. 그래서 `command`는 그대로 `Attack`입니다.
- 두 번째 줄은 결과를 `command`에 다시 대입했으므로 `command`가 `ATTACK`이 됩니다.
- 이 실수는 빌드 오류도 경고도 나오지 않습니다. 문자열 기능을 쓴 줄에는 결과를 받는 `=`가 있는지 확인합니다.

**이어서 부르기**

`Trim()`의 결과도 문자열이므로, 그 결과에 바로 점을 찍어 `ToLower()`를 이어서 부를 수 있습니다. 왼쪽부터 차례로 실행됩니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("명령 입력: ");
        string input = Console.ReadLine();
        string command = input.Trim().ToLower();

        Console.WriteLine($"[{input}]");
        Console.WriteLine($"[{command}]");
    }
}
```

**실행 결과** (입력: 앞뒤에 공백을 두 칸씩 넣은 ATTACK)

```text
명령 입력:   ATTACK  
[  ATTACK  ]
[attack]
```

```text
"  ATTACK  " ──Trim()──▶ "ATTACK" ──ToLower()──▶ "attack"
```

- `input.Trim()`이 먼저 실행되어 `"ATTACK"`을 돌려주고, 그 결과에 `ToLower()`가 실행되어 `"attack"`이 됩니다.
- 두 줄로 나눠 `string trimmed = input.Trim();` 다음에 `string command = trimmed.ToLower();`라고 써도 결과는 같습니다.

### 03-13 `Contains`와 `Replace`

**`Contains(찾을 문자열)`**은 문자열 안에 찾을 문자열이 들어 있는지 검사해 `bool` 값 `true` 또는 `false`를 돌려줍니다. Contains는 "포함하다"라는 뜻입니다. 채팅에 금지어가 있는지 검사해 보겠습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("채팅 입력: ");
        string chat = Console.ReadLine();

        bool hasBadWord = chat.Contains("바보");
        bool hasDragon = chat.Contains("드래곤");

        Console.WriteLine($"금지어 포함: {hasBadWord}");
        Console.WriteLine($"드래곤 언급: {hasDragon}");
    }
}
```

**실행 결과** (입력: 너 진짜 바보구나)

```text
채팅 입력: 너 진짜 바보구나
금지어 포함: True
드래곤 언급: False
```

**실행 결과** (입력: 드래곤 잡으러 갈 사람)

```text
채팅 입력: 드래곤 잡으러 갈 사람
금지어 포함: False
드래곤 언급: True
```

- `Contains`의 결과는 Chapter 02의 `bool`이므로 `bool` 변수에 담을 수 있고, 출력하면 `True`나 `False`로 나옵니다.
- `바보구나`처럼 다른 글자에 붙어 있어도 `바보`가 들어 있으면 `True`입니다.
- 결과에 따라 다른 문장을 출력하는 방법은 Chapter 05의 조건문에서 다룹니다.

**대소문자를 구분한다**

`Contains`도 대소문자를 구분합니다. 대소문자와 상관없이 찾으려면 `ToLower()`로 맞춘 뒤 소문자로 찾습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string chat = "Hello KIM";

        Console.WriteLine(chat.Contains("kim"));
        Console.WriteLine(chat.ToLower().Contains("kim"));
    }
}
```

**실행 결과**

```text
False
True
```

- `"Hello KIM"`에는 대문자 `KIM`만 있으므로 소문자 `kim`을 찾으면 `False`입니다.
- `chat.ToLower()`는 `"hello kim"`이므로 `kim`이 들어 있어 `True`입니다.

**`Replace`**

**`Replace(찾을 문자열, 바꿀 문자열)`**은 찾을 문자열을 모두 바꿀 문자열로 바꾼 새 문자열을 돌려줍니다. Replace는 "바꾸다"라는 뜻입니다. 금지어를 `***`로 가려 보겠습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("채팅 입력: ");
        string chat = Console.ReadLine();
        string clean = chat.Replace("바보", "***");

        Console.WriteLine($"원래 채팅: {chat}");
        Console.WriteLine($"걸러 낸 채팅: {clean}");
    }
}
```

**실행 결과** (입력: 바보야 진짜 바보)

```text
채팅 입력: 바보야 진짜 바보
원래 채팅: 바보야 진짜 바보
걸러 낸 채팅: ***야 진짜 ***
```

- `바보`가 두 번 나오는데 두 곳이 모두 바뀌었습니다. `Replace`는 처음 하나가 아니라 찾은 것을 모두 바꿉니다.
- `chat`은 그대로이고, 바뀐 문자열은 `clean`에 담겨 있습니다. `Trim`, `ToUpper`와 같은 규칙입니다.

**공백 지우기**

바꿀 문자열에 빈 문자열 `""`을 넣으면 찾은 글자를 지운 것과 같습니다. 공백 `" "`을 `""`로 바꾸면 글자 사이의 공백까지 모두 지웁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("닉네임 입력: ");
        string raw = Console.ReadLine();
        string nickname = raw.Replace(" ", "");

        Console.WriteLine($"[{raw}] 글자 수 {raw.Length}");
        Console.WriteLine($"[{nickname}] 글자 수 {nickname.Length}");
    }
}
```

**실행 결과** (입력: 용 사 K i m)

```text
닉네임 입력: 용 사 K i m
[용 사 K i m] 글자 수 9
[용사Kim] 글자 수 5
```

- 공백 네 개가 모두 지워져 9글자가 5글자가 되었습니다.
- 앞뒤 공백만 지울 때는 `Trim()`, 모든 공백을 지울 때는 `Replace(" ", "")`를 씁니다.

**문자열 기능 정리**

| 쓰는 모양 | 결과 | 예 (`s`가 `" Kim "`일 때) |
|---|---|---|
| `s.Length` | 글자 수 (`int`) | `5` |
| `s.Trim()` | 앞뒤 공백을 뺀 새 문자열 | `"Kim"` |
| `s.ToUpper()` | 대문자로 바꾼 새 문자열 | `" KIM "` |
| `s.ToLower()` | 소문자로 바꾼 새 문자열 | `" kim "` |
| `s.Contains("Ki")` | 들어 있는지 (`bool`) | `True` |
| `s.Replace(" ", "")` | 모두 바꾼 새 문자열 | `"Kim"` |

- `Length`만 괄호가 없고, 나머지는 모두 `()`를 붙이는 메서드입니다.
- 새 문자열을 돌려주는 기능은 원래 문자열을 바꾸지 않습니다. 결과를 쓰려면 변수에 담습니다.
- 문자열에서 글자 하나를 꺼내거나 한 부분만 잘라 내는 방법은 Chapter 07에서 다룹니다.

## 연습문제

모든 정답 프로그램에서 `Console.ReadLine()` 줄에 나오는 초록 물결선 경고(CS8600, CS8604, CS8602)는 그대로 둡니다. 숫자를 입력받는 문제에는 숫자만 입력합니다.

### 쉬움

#### 1. 인사하기

`이름: `을 출력하고 이름을 입력받아 `반가워요, 이름!`을 출력하세요.

**입력 예**

```text
Kim
```

**출력 예**

```text
이름: Kim
반가워요, Kim!
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string name = Console.ReadLine();
        Console.WriteLine($"반가워요, {name}!");
    }
}
```

</details>

#### 2. 두 정수의 합

정수 두 개를 입력받아 합을 출력하세요.

**입력 예**

```text
15
27
```

**출력 예**

```text
첫 번째 수: 15
두 번째 수: 27
합: 42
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

        Console.WriteLine($"합: {a + b}");
    }
}
```

</details>

#### 3. 앞뒤 공백 지우기

닉네임을 입력받아 앞뒤 공백을 지운 결과를 `[`와 `]` 사이에 출력하세요. 입력 예는 `Kim` 앞뒤에 공백이 두 칸씩 있습니다.

**입력 예**

```text
  Kim  
```

**출력 예**

```text
닉네임:   Kim  
[Kim]
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("닉네임: ");
        string raw = Console.ReadLine();
        string nickname = raw.Trim();
        Console.WriteLine($"[{nickname}]");
    }
}
```

`Trim()`의 결과를 `nickname`에 담아서 출력합니다. `raw`에는 공백이 그대로 남아 있습니다.

</details>

#### 4. 드래곤이 있나

채팅을 입력받아 `드래곤`이 들어 있는지 `True`/`False`로 출력하세요.

**입력 예**

```text
드래곤을 잡으러 가자
```

**출력 예**

```text
채팅: 드래곤을 잡으러 가자
드래곤 포함: True
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("채팅: ");
        string chat = Console.ReadLine();
        bool hasDragon = chat.Contains("드래곤");
        Console.WriteLine($"드래곤 포함: {hasDragon}");
    }
}
```

</details>

#### 5. 빠진 변환 고치기

아래 프로그램은 빌드 오류가 납니다. 오류 번호와 이유를 쓰고, 레벨을 입력받아 다음 레벨을 출력하도록 고치세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨: ");
        int level = Console.ReadLine();
        Console.WriteLine($"다음 레벨: {level + 1}");
    }
}
```

**입력 예**

```text
4
```

**출력 예**

```text
레벨: 4
다음 레벨: 5
```

<details><summary>정답</summary>

오류는 `error CS0029: 암시적으로 'string' 형식을 'int' 형식으로 변환할 수 없습니다.`입니다. `Console.ReadLine()`의 결과는 `string`이어서 `int` 변수에 바로 넣을 수 없습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine());
        Console.WriteLine($"다음 레벨: {level + 1}");
    }
}
```

</details>

### 보통

#### 6. 캐릭터 만들기

이름, 직업, 레벨을 차례로 입력받아 아래와 같은 캐릭터 카드를 출력하세요. 다음 레벨은 입력한 레벨에 1을 더한 값입니다.

**입력 예**

```text
Jinwoo
마법사
7
```

**출력 예**

```text
이름: Jinwoo
직업: 마법사
레벨: 7

===== 캐릭터 =====
이름      : Jinwoo
직업      : 마법사
레벨      : 7
다음 레벨 : 8
==================
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string name = Console.ReadLine();
        Console.Write("직업: ");
        string job = Console.ReadLine();
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine());

        Console.WriteLine();
        Console.WriteLine("===== 캐릭터 =====");
        Console.WriteLine($"이름      : {name}");
        Console.WriteLine($"직업      : {job}");
        Console.WriteLine($"레벨      : {level}");
        Console.WriteLine($"다음 레벨 : {level + 1}");
        Console.WriteLine("==================");
    }
}
```

이름과 직업은 문자열 그대로 쓰고, 계산이 필요한 레벨만 `int.Parse`로 바꿉니다.

</details>

#### 7. 세 과목 점수의 합

국어, 영어, 수학 점수를 정수로 입력받아 합계를 출력하세요.

**입력 예**

```text
85
92
78
```

**출력 예**

```text
국어: 85
영어: 92
수학: 78
합계: 255
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("국어: ");
        int korean = int.Parse(Console.ReadLine());
        Console.Write("영어: ");
        int english = int.Parse(Console.ReadLine());
        Console.Write("수학: ");
        int math = int.Parse(Console.ReadLine());

        int total = korean + english + math;
        Console.WriteLine($"합계: {total}");
    }
}
```

</details>

#### 8. 닉네임 정리하기

닉네임을 입력받아 다음 순서로 정리한 결과를 출력하세요. ① 앞뒤 공백을 지운다. ② 모두 소문자로 바꾼다. ③ 가운데 공백을 밑줄 `_`로 바꾼다. 입력 예는 `Dark Knight` 앞뒤에 공백이 두 칸씩 있습니다.

**입력 예**

```text
  Dark Knight  
```

**출력 예**

```text
닉네임:   Dark Knight  
정리한 닉네임: dark_knight
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("닉네임: ");
        string raw = Console.ReadLine();
        string nickname = raw.Trim().ToLower().Replace(" ", "_");
        Console.WriteLine($"정리한 닉네임: {nickname}");
    }
}
```

`Trim()`을 먼저 해야 합니다. 순서를 바꿔 `Replace`를 먼저 하면 앞뒤 공백까지 밑줄이 되어 `__dark_knight__`가 됩니다.

</details>

### 어려움

#### 9. 상점 영수증

손님 이름, 포션 가격, 검 가격, 쿠폰 할인 금액, 가진 골드를 차례로 입력받아 영수증을 출력하세요. 합계는 포션 가격과 검 가격의 합, 결제 금액은 합계에서 쿠폰 할인을 뺀 값, 남은 골드는 가진 골드에서 결제 금액을 뺀 값입니다. 금액은 모두 세 자리마다 쉼표를 넣습니다.

**입력 예**

```text
Kim
1500
32000
2500
50000
```

**출력 예**

```text
손님 이름: Kim
포션 가격: 1500
검 가격: 32000
쿠폰 할인: 2500
가진 골드: 50000

========== 영수증 ==========
손님: Kim
포션      : 1,500 골드
검        : 32,000 골드
합계      : 33,500 골드
쿠폰 할인 : -2,500 골드
결제 금액 : 31,000 골드
남은 골드 : 19,000 골드
============================
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("손님 이름: ");
        string name = Console.ReadLine();
        Console.Write("포션 가격: ");
        int potion = int.Parse(Console.ReadLine());
        Console.Write("검 가격: ");
        int sword = int.Parse(Console.ReadLine());
        Console.Write("쿠폰 할인: ");
        int coupon = int.Parse(Console.ReadLine());
        Console.Write("가진 골드: ");
        int gold = int.Parse(Console.ReadLine());

        int total = potion + sword;
        int pay = total - coupon;
        int left = gold - pay;

        Console.WriteLine();
        Console.WriteLine("========== 영수증 ==========");
        Console.WriteLine($"손님: {name}");
        Console.WriteLine($"포션      : {potion:N0} 골드");
        Console.WriteLine($"검        : {sword:N0} 골드");
        Console.WriteLine($"합계      : {total:N0} 골드");
        Console.WriteLine($"쿠폰 할인 : -{coupon:N0} 골드");
        Console.WriteLine($"결제 금액 : {pay:N0} 골드");
        Console.WriteLine($"남은 골드 : {left:N0} 골드");
        Console.WriteLine("============================");
    }
}
```

- 계산 결과를 `total`, `pay`, `left`에 차례로 담고, `pay`를 구할 때 앞에서 구한 `total`을 씁니다.
- 할인 줄의 `-`는 계산이 아니라 문자열 안의 글자입니다. `{coupon:N0}` 앞에 붙어 `-2,500`처럼 보입니다.

</details>

#### 10. 닉네임 검사 보고서

닉네임을 입력받아 아래 항목을 출력하는 검사 보고서를 만드세요.

- 입력 그대로의 글자 수
- 앞뒤 공백을 지운 닉네임과 그 글자 수
- 앞뒤 공백을 지운 닉네임에 가운데 공백이 들어 있는지
- 대소문자와 상관없이 금지어 `admin`이 들어 있는지
- 모두 대문자로 바꾼 표시용 이름

입력 예는 `Super Admin` 앞에 공백이 한 칸 있습니다.

**입력 예**

```text
 Super Admin
```

**출력 예**

```text
닉네임:  Super Admin
===== 닉네임 검사 =====
입력 글자 수   : 12
정리한 닉네임  : [Super Admin]
정리 후 글자 수: 11
공백 포함      : True
금지어 포함    : True
표시용 이름    : SUPER ADMIN
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("닉네임: ");
        string raw = Console.ReadLine();

        string trimmed = raw.Trim();
        bool hasSpace = trimmed.Contains(" ");
        bool hasBanned = trimmed.ToLower().Contains("admin");
        string display = trimmed.ToUpper();

        Console.WriteLine("===== 닉네임 검사 =====");
        Console.WriteLine($"입력 글자 수   : {raw.Length}");
        Console.WriteLine($"정리한 닉네임  : [{trimmed}]");
        Console.WriteLine($"정리 후 글자 수: {trimmed.Length}");
        Console.WriteLine($"공백 포함      : {hasSpace}");
        Console.WriteLine($"금지어 포함    : {hasBanned}");
        Console.WriteLine($"표시용 이름    : {display}");
    }
}
```

- 공백 검사는 `Trim()`을 한 뒤에 해야 가운데 공백만 셉니다. `raw.Contains(" ")`는 앞쪽 공백 때문에 가운데 공백이 없어도 `True`가 됩니다.
- 입력에는 `Admin`이 들어 있고 금지어는 `admin`이므로, `ToLower()`로 맞춘 뒤 `Contains`로 찾아야 `True`가 나옵니다.

</details>

---

[<< 이전 문서](./02-variables.md) / [다음 문서 >>](./04-operators.md)

[상위 문서로 돌아가기](./README.md)

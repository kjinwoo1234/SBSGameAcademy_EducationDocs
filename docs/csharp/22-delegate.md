# Chapter 22 delegate

## 학습 목표

- 델리게이트가 메서드를 값으로 담는 타입이라는 것을 `Func`, `Action`과 연결해 설명할 수 있다.
- 델리게이트 타입을 선언하고 메서드를 담아 호출할 수 있다.
- 시그니처가 맞는 메서드만 델리게이트에 담긴다는 것을 설명하고, 맞지 않을 때 나오는 빌드 오류를 고칠 수 있다.
- 정적 메서드와 인스턴스 메서드를 델리게이트에 담고, 델리게이트가 대상 객체를 함께 기억한다는 것을 설명할 수 있다.
- 델리게이트를 매개변수로 받아 동작을 바꿔 끼울 수 있다.
- `+=`, `-=`로 여러 메서드를 잇고 호출 순서를 설명할 수 있다.
- 빈 델리게이트를 호출할 때 생기는 문제를 막을 수 있다.
- `Func`, `Action`과 직접 만든 델리게이트의 관계를 설명하고 상황에 맞게 고를 수 있다.
- 공개된 델리게이트 필드가 위험한 이유를 설명할 수 있다.

## 본문

### 22-1 `Func`과 `Action`의 정체

Chapter 17에서 `Func<int, bool> isEven = IsEven;`처럼 메서드를 변수에 담았습니다. `int` 변수에는 정수가, `string` 변수에는 문자열이 담기듯 `Func<int, bool>` 변수에는 "`int`를 받아 `bool`을 돌려주는 메서드"가 담깁니다.

이렇게 **메서드를 값으로 담는 타입**을 **델리게이트**(delegate)라고 합니다. delegate는 "대리인"이라는 뜻입니다. 델리게이트 변수를 호출하면 그 안에 담아 둔 메서드가 대신 불려 나옵니다.

```csharp
using System;

class Program
{
    static bool IsEven(int x)
    {
        return x % 2 == 0;
    }

    static bool IsPositive(int x)
    {
        return x > 0;
    }

    static void PrintLog(string message)
    {
        Console.WriteLine("[LOG] " + message);
    }

    static void Main()
    {
        Func<int, bool> check = IsEven;
        Console.WriteLine($"check(4) = {check(4)}");

        check = IsPositive;
        Console.WriteLine($"check(-3) = {check(-3)}");

        Action<string> log = PrintLog;
        log("슬라임 등장");
    }
}
```

**실행 결과**

```text
check(4) = True
check(-3) = False
[LOG] 슬라임 등장
```

- `check(4)`는 `check`에 담긴 `IsEven`을 `4`로 부른 것과 같습니다. 그래서 `True`가 나옵니다.
- 같은 변수 `check`에 `IsPositive`를 다시 담자 `check(-3)`은 `IsPositive(-3)`을 불러 `False`가 됩니다. 변수 이름은 그대로인데 하는 일이 바뀌었습니다.
- `Action<string>`도 같은 종류입니다. `string`을 받고 반환값이 없는 메서드를 담습니다.

`Func`과 `Action`은 .NET이 미리 만들어 둔 델리게이트 타입입니다. C#에서는 `delegate` 키워드로 같은 종류의 타입을 직접 만들 수 있습니다. 직접 만들면 `LogHandler`, `DamageFormula`처럼 게임에 맞는 이름을 붙일 수 있습니다.

### 22-2 델리게이트 타입 선언

델리게이트 타입은 다음 한 줄로 만듭니다. 이 줄을 **델리게이트 타입 선언**이라고 합니다.

```text
delegate  void  LogHandler( string message );
   │       │        │              │
   │       │        │              └ 담을 메서드의 매개변수
   │       │        └ 새로 만드는 타입의 이름
   │       └ 담을 메서드의 반환형
   └ 델리게이트 타입을 만든다는 키워드
```

모양은 메서드 선언과 비슷하지만 본문 `{ }`가 없고 `;`로 끝납니다. 이 줄에는 하는 일이 하나도 들어 있지 않습니다. "`string` 하나를 받고 반환값이 없는 메서드를 담는 타입을 `LogHandler`라고 부른다"는 약속만 정합니다. Chapter 08에서 배운 시그니처에 반환형을 더한 것이 이 약속의 내용입니다.

선언은 클래스를 쓰는 자리, 곧 `class Program` 바깥 위쪽에 씁니다. 클래스와 마찬가지로 하나의 타입이기 때문입니다. 타입 이름은 클래스처럼 PascalCase로 짓고, `~Handler`, `~Formula`처럼 무엇을 담는지 드러나게 짓습니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine(message);
    }

    static void ShoutLog(string message)
    {
        Console.WriteLine(message + "!!!");
    }

    static void Main()
    {
        LogHandler normal = ConsoleLog;
        LogHandler loud = ShoutLog;

        normal("슬라임 등장");
        loud("드래곤 등장");
    }
}
```

**실행 결과**

```text
슬라임 등장
드래곤 등장!!!
```

- `LogHandler`는 `int`, `Player`처럼 변수의 타입으로 씁니다. `LogHandler normal`, `LogHandler loud`처럼 같은 타입의 변수를 여러 개 만들 수 있습니다.
- `normal`에는 `ConsoleLog`가, `loud`에는 `ShoutLog`가 담겨 있어서 같은 타입인데도 출력이 다릅니다.

`LogHandler`는 타입이지 메서드가 아닙니다. 그래서 `LogHandler("전투 시작");`처럼 타입 이름을 메서드처럼 바로 부르면 빌드 오류 CS1955가 납니다. `Player` 클래스만으로는 공격할 수 없고 `new Player(...)`로 객체를 만들어야 하듯, `LogHandler`도 변수를 만들고 메서드를 담은 뒤에 그 변수를 호출합니다.

| 구분 | 클래스 | 델리게이트 |
|---|---|---|
| 선언 | `class Player { ... }` | `delegate void LogHandler(string message);` |
| 변수 | `Player player` | `LogHandler handler` |
| 담는 값 | `Player` 객체 | 시그니처가 맞는 메서드 |

### 22-3 메서드를 담고 호출하기

델리게이트 변수에 메서드를 담을 때는 메서드 이름만 씁니다. 괄호를 붙이지 않습니다. 담은 뒤에는 변수 이름 뒤에 괄호와 인자를 붙여 메서드처럼 호출합니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void Main()
    {
        LogHandler handler = ConsoleLog;

        handler("전투 시작");
        handler.Invoke("전투 종료");
        ConsoleLog("직접 호출");
    }
}
```

**실행 결과**

```text
[화면] 전투 시작
[화면] 전투 종료
[화면] 직접 호출
```

- `LogHandler handler = ConsoleLog;`는 `ConsoleLog`를 실행하지 않습니다. 메서드 자체를 `handler`에 넣어 둘 뿐입니다.
- `handler("전투 시작")`은 담긴 `ConsoleLog`를 `"전투 시작"`으로 호출합니다.
- `handler.Invoke("전투 종료")`도 같은 호출입니다. **Invoke**는 "호출하다"라는 뜻의 메서드로, 모든 델리게이트에 들어 있습니다. 보통은 짧은 `handler(...)`를 쓰고, `Invoke`는 "델리게이트를 호출하고 있다"는 점을 드러내고 싶을 때 씁니다.
- 세 줄 모두 결국 `ConsoleLog`가 실행되어 출력 모양이 같습니다.

담을 때 괄호를 붙이면 뜻이 완전히 달라집니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void Main()
    {
        LogHandler handler = ConsoleLog("전투 시작");
        handler("전투 종료");
    }
}
```

**빌드 오류**

```text
Program.cs(14,30): error CS0029: 암시적으로 'void' 형식을 'LogHandler' 형식으로 변환할 수 없습니다.
```

`ConsoleLog("전투 시작")`은 메서드를 그 자리에서 실행하라는 식이고, 그 결과값을 `handler`에 넣으려 합니다. `ConsoleLog`의 반환형은 `void`라서 넣을 값이 없으므로 "`void`를 `LogHandler`로 바꿀 수 없다"는 오류가 납니다. 이름만 쓴 `ConsoleLog`는 메서드 자체이고, 괄호를 붙인 `ConsoleLog(...)`는 메서드를 지금 호출한 결과입니다.

### 22-4 시그니처가 맞아야 담긴다

델리게이트에는 선언에 적은 모양과 똑같은 메서드만 담깁니다. 따지는 항목은 다음과 같습니다.

| 항목 | 같아야 하는가 |
|---|---|
| 매개변수의 개수, 순서, 타입 | 같아야 함 |
| 반환형 | 같아야 함 |
| 매개변수 이름 | 달라도 됨 |
| 메서드 이름 | 달라도 됨 |

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void QuestLog(string text)
    {
        Console.WriteLine("[퀘스트] " + text);
    }

    static void Main()
    {
        LogHandler handler = ConsoleLog;
        handler("고블린 처치");

        handler = QuestLog;
        handler("고블린 3마리 처치 1/3");
    }
}
```

**실행 결과**

```text
[화면] 고블린 처치
[퀘스트] 고블린 3마리 처치 1/3
```

- `QuestLog`의 매개변수 이름은 `message`가 아니라 `text`인데도 담깁니다. 델리게이트는 이름이 아니라 타입만 봅니다.
- 메서드 이름도 상관없어서 `ConsoleLog`와 `QuestLog`를 번갈아 담을 수 있습니다.

모양이 다른 메서드를 담으면 빌드 오류가 납니다. `int`를 받는 메서드와 `string`을 돌려주는 메서드를 `LogHandler`에 담아 봅니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ShowHp(int hp)
    {
        Console.WriteLine("HP: " + hp);
    }

    static string MakeLog(string message)
    {
        return "[LOG] " + message;
    }

    static void Main()
    {
        LogHandler first = ShowHp;
        LogHandler second = MakeLog;
    }
}
```

**빌드 오류**

```text
Program.cs(19,28): error CS0123: 'LogHandler' 대리자와 일치하는 'ShowHp'에 대한 오버로드가 없습니다.
Program.cs(20,29): error CS0407: 'string Program.MakeLog(string)'에 잘못된 반환 형식이 있습니다.
```

- **대리자**는 델리게이트를 우리말로 옮긴 말입니다. 오류 메시지에서는 이 말을 씁니다.
- CS0123은 매개변수가 맞지 않을 때 나옵니다. `ShowHp`는 `int`를 받지만 `LogHandler`는 `string`을 받는 메서드를 원합니다.
- CS0407은 매개변수는 맞는데 반환형이 다를 때 나옵니다. `MakeLog`는 `string`을 돌려주지만 `LogHandler`의 반환형은 `void`입니다.

고칠 때는 메서드를 델리게이트 모양에 맞추거나, 그 메서드에 맞는 델리게이트 타입을 따로 선언합니다.

### 22-5 인스턴스 메서드 담기

지금까지 담은 메서드는 모두 `static` 메서드였습니다. 정적 메서드는 클래스에 하나뿐이라 이름만 쓰면 됩니다. 인스턴스 메서드는 객체마다 필드 값이 다르므로 "어느 객체의 메서드인지"까지 정해야 합니다. 그래서 `객체.메서드이름` 형태로 담습니다.

```csharp
using System;

delegate void LogHandler(string message);

class Logger
{
    private string prefix;

    public Logger(string prefix)
    {
        this.prefix = prefix;
    }

    public void Write(string message)
    {
        Console.WriteLine(prefix + " " + message);
    }
}

class Program
{
    static void Main()
    {
        Logger battle = new Logger("[전투]");
        Logger shop = new Logger("[상점]");

        LogHandler handler = battle.Write;
        handler("슬라임 등장");

        handler = shop.Write;
        handler("포션 구매");

        LogHandler saved = battle.Write;
        battle = new Logger("[새 로그]");
        saved("고블린 등장");
        battle.Write("오크 등장");
    }
}
```

**실행 결과**

```text
[전투] 슬라임 등장
[상점] 포션 구매
[전투] 고블린 등장
[새 로그] 오크 등장
```

- `handler = battle.Write;`를 담고 호출하면 `battle` 객체의 `prefix`인 `[전투]`가 붙습니다.
- 같은 `Write` 메서드라도 `shop.Write`를 담으면 `[상점]`이 붙습니다. 델리게이트는 메서드만이 아니라 **대상 객체**도 함께 담습니다.
- `saved`에 `battle.Write`를 담은 뒤 `battle` 변수에 새 객체를 넣었습니다. 그래도 `saved`는 담을 때의 객체를 계속 가리켜 `[전투] 고블린 등장`을 출력합니다. 변수 `battle`이 바뀐 것이지 처음 객체가 바뀐 것은 아닙니다.

델리게이트 안에 들어 있는 정보를 그림으로 그리면 다음과 같습니다.

```text
saved
┌──────────────────────────┐        ┌──────────────────────┐
│ 대상 객체 ───────────────┼──────▶ │ Logger  prefix=[전투] │
│ 메서드    Logger.Write   │        └──────────────────────┘
└──────────────────────────┘
                                    ┌────────────────────────┐
battle ───────────────────────────▶ │ Logger  prefix=[새 로그] │
                                    └────────────────────────┘
```

정적 메서드를 담으면 대상 객체 칸은 비어 있고, 인스턴스 메서드를 담으면 그 칸에 객체의 참조가 들어갑니다. Chapter 21에서 본 참조 복사와 같은 원리입니다.

### 22-6 다른 메서드로 갈아 끼우기

델리게이트를 쓰면 "무엇을 할지"를 실행 중에 바꿀 수 있습니다. 공격력과 방어력으로 피해를 계산하는 방식이 셋 있다고 해 봅니다.

| 방식 | 계산 | 공격력 30, 방어력 12일 때 |
|---|---|---|
| 일반 | 공격력 - 방어력, 최소 1 | 18 |
| 치명타 | 공격력 × 2 - 방어력, 최소 1 | 48 |
| 관통 | 방어력을 무시하고 공격력 그대로 | 30 |

세 방식은 모두 "`int` 두 개를 받아 `int`를 돌려준다"는 같은 모양입니다. 이 모양을 델리게이트 타입으로 만들고, 메뉴에서 고른 메서드를 담습니다.

```csharp
using System;

delegate int DamageFormula(int atk, int def);

class Program
{
    static int Normal(int atk, int def)
    {
        return Math.Max(1, atk - def);
    }

    static int Critical(int atk, int def)
    {
        return Math.Max(1, atk * 2 - def);
    }

    static int Pierce(int atk, int def)
    {
        return atk;
    }

    static void Main()
    {
        int atk = 30;
        int def = 12;

        Console.WriteLine("공격 방식을 고르세요. 1: 일반  2: 치명타  3: 관통");
        Console.Write("선택: ");
        string input = Console.ReadLine();
        int choice = int.Parse(input);

        DamageFormula formula;
        string name;
        switch (choice)
        {
            case 2:
                formula = Critical;
                name = "치명타";
                break;
            case 3:
                formula = Pierce;
                name = "관통";
                break;
            default:
                formula = Normal;
                name = "일반";
                break;
        }

        int damage = formula(atk, def);
        Console.WriteLine($"{name} 공격! 오크에게 {damage}의 피해");
    }
}
```

**실행 결과** (입력: 2)

```text
공격 방식을 고르세요. 1: 일반  2: 치명타  3: 관통
선택: 2
치명타 공격! 오크에게 48의 피해
```

- `switch`는 어떤 메서드를 `formula`에 담을지만 정합니다. 계산은 `formula(atk, def)` 한 줄이 맡습니다.
- 2를 입력하면 `Critical`이 담겨 `30 * 2 - 12 = 48`이 나옵니다. 1이나 3을 입력하면 같은 줄이 `Normal`이나 `Pierce`를 불러 18이나 30이 나옵니다.
- 새 공격 방식을 더할 때는 메서드 하나와 `case` 하나만 추가하면 됩니다. 피해를 계산하고 출력하는 코드는 그대로 둡니다. 무기마다 다른 피해 공식, 난이도마다 다른 몬스터 행동도 같은 방식으로 만듭니다.

### 22-7 매개변수로 넘기기

델리게이트도 타입이므로 메서드의 매개변수 타입으로 쓸 수 있습니다. Chapter 17에서 `Count(int[] arr, Func<int, bool> condition)`에 람다를 넘겨 세는 조건을 바꿨습니다. 같은 일을 직접 만든 델리게이트 타입으로 해 봅니다.

```csharp
using System;

delegate void TickHandler(int remaining);

class Program
{
    static void Countdown(int from, TickHandler onTick)
    {
        for (int i = from; i >= 1; i--)
        {
            onTick(i);
        }
        Console.WriteLine("전투 시작!");
    }

    static void ShowNumber(int remaining)
    {
        Console.WriteLine(remaining + "...");
    }

    static void ShowSeconds(int remaining)
    {
        Console.WriteLine($"보스 등장까지 {remaining}초");
    }

    static void Main()
    {
        Countdown(3, ShowNumber);
        Console.WriteLine();
        Countdown(2, ShowSeconds);
    }
}
```

**실행 결과**

```text
3...
2...
1...
전투 시작!

보스 등장까지 2초
보스 등장까지 1초
전투 시작!
```

- `Countdown`은 숫자를 세는 일과 `전투 시작!`을 출력하는 일만 압니다. 매 회차에 무엇을 보여 줄지는 모르고, 받은 `onTick`을 부를 뿐입니다.
- `Countdown(3, ShowNumber)`는 `onTick`에 `ShowNumber`를 넘겨 `3...`처럼 출력합니다. `Countdown(2, ShowSeconds)`는 같은 `Countdown`인데 출력 모양이 다릅니다.

호출 흐름은 다음과 같습니다.

```text
Main ── Countdown(3, ShowNumber) ──▶ Countdown
                                      i = 3 → onTick(3) ──▶ ShowNumber(3) → "3..."
                                      i = 2 → onTick(2) ──▶ ShowNumber(2) → "2..."
                                      i = 1 → onTick(1) ──▶ ShowNumber(1) → "1..."
                                      "전투 시작!"
```

이렇게 넘겨받아 나중에 불리는 메서드를 Chapter 17에서 **콜백**이라고 했습니다. `Countdown`은 언제 부를지를 정하고, 호출하는 쪽은 무엇을 할지를 정합니다. 매개변수 이름 `onTick`처럼 콜백에는 "~할 때"라는 뜻의 `on`을 붙이는 경우가 많습니다.

### 22-8 `+=`로 여러 메서드 잇기

델리게이트 하나에는 메서드를 여러 개 담을 수 있습니다. 담겨 있는 델리게이트에 `+=`로 메서드를 더하면 목록 끝에 붙고, 한 번 호출하면 목록에 있는 메서드가 **더한 순서대로** 모두 실행됩니다. 이렇게 메서드 여러 개를 한꺼번에 부르는 델리게이트를 **멀티캐스트** 델리게이트라고 합니다.

전투 기록을 화면에도 보여 주고 파일에도 남기는 예입니다. 파일 쓰기는 Chapter 15의 `File.AppendAllText`를 씁니다.

```csharp
using System;
using System.IO;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void FileLog(string message)
    {
        File.AppendAllText("battle-log.txt", message + "\n");
        Console.WriteLine("[파일] " + message + " 저장");
    }

    static void Main()
    {
        if (File.Exists("battle-log.txt"))
        {
            File.Delete("battle-log.txt");
        }

        LogHandler handler = ConsoleLog;
        handler += FileLog;

        handler("전투 시작");
        handler("슬라임 처치");

        Console.WriteLine("--- battle-log.txt ---");
        Console.Write(File.ReadAllText("battle-log.txt"));
    }
}
```

**실행 결과**

```text
[화면] 전투 시작
[파일] 전투 시작 저장
[화면] 슬라임 처치
[파일] 슬라임 처치 저장
--- battle-log.txt ---
전투 시작
슬라임 처치
```

- `handler("전투 시작")` 한 번에 `ConsoleLog`와 `FileLog`가 모두 실행되었습니다. 먼저 담은 `ConsoleLog`가 먼저 불립니다.
- 두 메서드는 같은 인자 `"전투 시작"`을 받습니다.
- 파일에는 두 번의 호출이 남긴 두 줄이 들어 있습니다. Visual Studio에서 실행하면 이 파일은 프로젝트의 `bin\Debug\net…\` 폴더에 생깁니다.

델리게이트 안에는 메서드 목록이 들어 있다고 생각하면 됩니다. 이 목록을 **호출 목록**이라고 합니다.

```text
handler = ConsoleLog;     handler ──▶ [ ConsoleLog ]
handler += FileLog;       handler ──▶ [ ConsoleLog ] → [ FileLog ]

handler("전투 시작")  →  ConsoleLog("전투 시작")  →  FileLog("전투 시작")
```

`+=`와 `=`는 다릅니다. `handler = FileLog;`라고 쓰면 목록을 통째로 버리고 `FileLog` 하나만 남깁니다. 메서드를 더할 때는 반드시 `+=`를 씁니다.

### 22-9 `-=`로 빼기

목록에서 메서드를 빼려면 `-=`를 씁니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void SoundLog(string message)
    {
        Console.WriteLine("[소리] " + message);
    }

    static void QuestLog(string message)
    {
        Console.WriteLine("[퀘스트] " + message);
    }

    static void Main()
    {
        LogHandler handler = ConsoleLog;
        handler += SoundLog;
        handler += QuestLog;
        handler("1번 호출");

        handler -= SoundLog;
        handler("2번 호출");

        handler -= SoundLog;
        handler("3번 호출");

        handler -= ConsoleLog;
        handler -= QuestLog;
        Console.WriteLine($"모두 뺀 뒤 handler == null: {handler == null}");
    }
}
```

**빌드 경고**

```text
Program.cs(29,9): warning CS8601: 가능한 null 참조 할당입니다.
Program.cs(30,9): warning CS8602: null 가능 참조에 대한 역참조입니다.
Program.cs(32,9): warning CS8601: 가능한 null 참조 할당입니다.
Program.cs(33,9): warning CS8602: null 가능 참조에 대한 역참조입니다.
Program.cs(35,9): warning CS8601: 가능한 null 참조 할당입니다.
Program.cs(36,9): warning CS8601: 가능한 null 참조 할당입니다.
```

**실행 결과**

```text
[화면] 1번 호출
[소리] 1번 호출
[퀘스트] 1번 호출
[화면] 2번 호출
[퀘스트] 2번 호출
[화면] 3번 호출
[퀘스트] 3번 호출
모두 뺀 뒤 handler == null: True
```

- 1번 호출에서는 세 메서드가 더한 순서대로 불립니다.
- `handler -= SoundLog;` 뒤의 2번 호출에서는 `[소리]` 줄이 사라졌습니다. 나머지 둘의 순서는 그대로입니다.
- 이미 빠진 `SoundLog`를 한 번 더 빼도 오류가 나지 않고 아무 일도 일어나지 않습니다. 3번 호출 결과가 2번과 같습니다.
- 남은 둘까지 모두 빼면 델리게이트에는 아무 메서드도 없고, 값은 `null`이 됩니다.
- 경고 CS8601, CS8602는 `-=`로 빼고 나면 델리게이트가 `null`이 될 수 있다는 알림입니다. 실행에는 문제가 없고, 뜻은 Chapter 26에서 다룹니다.

`-=`의 규칙을 표로 정리합니다. 마지막 줄처럼 같은 메서드를 두 번 더하면 목록에 두 번 들어가 두 번 불리고, `-=`는 나중에 더한 쪽 하나만 뺍니다.

| 상황 | 결과 |
|---|---|
| 목록에 있는 메서드를 뺀다 | 그 메서드만 빠지고 나머지 순서는 그대로 |
| 목록에 없는 메서드를 뺀다 | 아무 일도 일어나지 않음, 오류 없음 |
| 마지막 하나까지 뺀다 | 델리게이트가 `null`이 됨 |
| 같은 메서드를 두 번 더한 뒤 한 번 뺀다 | 나중에 더한 하나만 빠짐 |

### 22-10 반환값이 있는 멀티캐스트

반환형이 `void`가 아닌 델리게이트에도 `+=`로 여러 메서드를 담을 수 있습니다. 그런데 호출 결과로 돌아오는 값은 하나뿐입니다.

```csharp
using System;

delegate int ScoreRule(int score);

class Program
{
    static int DoubleScore(int score)
    {
        int result = score * 2;
        Console.WriteLine($"DoubleScore: {score} -> {result}");
        return result;
    }

    static int AddBonus(int score)
    {
        int result = score + 10;
        Console.WriteLine($"AddBonus: {score} -> {result}");
        return result;
    }

    static void Main()
    {
        ScoreRule rule = DoubleScore;
        rule += AddBonus;

        int final = rule(5);
        Console.WriteLine($"받은 값: {final}");
    }
}
```

**실행 결과**

```text
DoubleScore: 5 -> 10
AddBonus: 5 -> 15
받은 값: 15
```

- 두 메서드가 모두 실행되었습니다. 둘 다 같은 인자 `5`를 받았습니다. `DoubleScore`의 결과 `10`이 `AddBonus`로 넘어가지 않습니다.
- `rule(5)`가 돌려준 값은 마지막에 실행된 `AddBonus`의 `15`입니다. `DoubleScore`가 돌려준 `10`은 어디에도 남지 않고 버려집니다.

```text
rule(5) ─┬─▶ DoubleScore(5) → 10   버려짐
         └─▶ AddBonus(5)    → 15   ◀ 이 값만 돌아옴
```

그래서 여러 메서드를 잇는 델리게이트는 반환형을 `void`로 만듭니다. 값이 필요하면 메서드를 하나씩 따로 담아 호출하거나, 각 메서드가 결과를 필드나 출력으로 남기게 합니다.

### 22-11 빈 델리게이트 호출

메서드가 하나도 담기지 않은 델리게이트 변수의 값은 `null`입니다. `null`인 델리게이트를 호출하면 프로그램이 멈춥니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void Main()
    {
        LogHandler handler = null;

        Console.WriteLine("호출 전");
        handler("전투 시작");
        Console.WriteLine("호출 후");
    }
}
```

**빌드 경고**

```text
Program.cs(9,30): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(12,9): warning CS8602: null 가능 참조에 대한 역참조입니다.
```

**실행 결과**

```text
호출 전
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in C:\...\Program.cs:line 12
```

- `호출 전`은 출력되지만 `호출 후`는 출력되지 않습니다. 12번째 줄 `handler("전투 시작")`에서 `NullReferenceException`이 발생했습니다.
- 경고 CS8600, CS8602는 `handler`가 `null`일 수 있다는 알림입니다. 바로 그 상황이 실행 중에 터진 것입니다.

빈 델리게이트는 이 예처럼 `null`을 직접 넣을 때 말고도, 필드에 아직 아무것도 `+=` 하지 않았을 때나 `-=`로 모두 뺐을 때 생깁니다. 그래서 델리게이트를 호출하기 전에는 `null`인지 확인합니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void SafeLog(LogHandler handler, string message)
    {
        if (handler != null)
        {
            handler(message);
        }
        else
        {
            Console.WriteLine("등록된 로그 메서드가 없습니다.");
        }
    }

    static void Main()
    {
        LogHandler handler = null;
        SafeLog(handler, "전투 시작");

        handler += ConsoleLog;
        SafeLog(handler, "전투 시작");
    }
}
```

**실행 결과**

```text
등록된 로그 메서드가 없습니다.
[화면] 전투 시작
```

- `SafeLog`는 받은 델리게이트가 `null`인지 먼저 확인하고, 메서드가 담겨 있을 때만 호출합니다.
- 처음에는 `handler`가 `null`이라 `else` 쪽이 실행되고 프로그램은 멈추지 않습니다.
- `null`인 델리게이트에도 `+=`는 쓸 수 있습니다. `null`에 `ConsoleLog`를 더하면 `ConsoleLog` 하나가 담긴 델리게이트가 되고, 두 번째 호출에서는 `ConsoleLog`가 실행됩니다.

이 확인을 한 줄로 줄여 쓰는 `?.Invoke`는 Chapter 26에서 다룹니다.

### 22-12 람다 담기

Chapter 17의 람다 식은 직접 만든 델리게이트에도 담을 수 있습니다. 람다의 매개변수 타입은 델리게이트 선언에서 정해집니다.

```csharp
using System;

delegate void LogHandler(string message);
delegate int DamageFormula(int atk, int def);

class Program
{
    static void Main()
    {
        LogHandler handler = msg => Console.WriteLine("[화면] " + msg);
        handler += msg =>
        {
            string line = $"[{msg.Length}글자] {msg}";
            Console.WriteLine(line);
        };
        handler("드래곤 등장");

        DamageFormula formula = (atk, def) => Math.Max(1, atk - def);
        Console.WriteLine($"피해: {formula(30, 12)}");
    }
}
```

**실행 결과**

```text
[화면] 드래곤 등장
[6글자] 드래곤 등장
피해: 18
```

- `LogHandler`가 `string`을 받는 델리게이트이므로 `msg`의 타입은 `string`입니다. 그래서 `msg.Length`를 쓸 수 있습니다.
- 두 번째 람다는 중괄호를 쓴 문 람다입니다. `+=`로 더하면 메서드 이름을 더할 때와 똑같이 호출 목록에 붙습니다. `드래곤 등장`은 띄어쓰기까지 6글자입니다.
- `DamageFormula`에 담은 `(atk, def) => ...`의 `atk`, `def`는 `int`이고, 결과도 `int`여야 합니다.

메서드 이름을 담을지 람다를 담을지는 Chapter 17에서 정리한 기준대로 고릅니다. 한 줄로 끝나는 짧은 동작은 람다, 길거나 여러 곳에서 쓰는 동작은 메서드로 만듭니다.

### 22-13 `Func`, `Action`과 직접 만든 델리게이트

22-1에서 `Func`과 `Action`도 델리게이트라고 했습니다. .NET 안에는 이 타입들이 `delegate` 키워드로 선언되어 있습니다. 간단히 줄이면 다음과 같습니다.

```csharp
delegate void Action<T>(T obj);
delegate TResult Func<T, TResult>(T arg);
delegate bool Predicate<T>(T obj);
delegate int Comparison<T>(T x, T y);
```

실제 선언에는 `in`, `out`이라는 말이 더 붙어 있는데 이 과정에서는 쓰지 않습니다. 매개변수 개수에 따라 `Action<T1, T2>`, `Func<T1, T2, TResult>`처럼 여러 개가 미리 만들어져 있습니다. Chapter 17에서 이름만 본 `Predicate<T>`와 `Comparison<T>`도 같은 종류의 델리게이트입니다.

모양이 같으면 같은 메서드를 직접 만든 델리게이트에도, `Func`/`Action`에도 담을 수 있습니다.

```csharp
using System;

delegate void LogHandler(string message);

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void Main()
    {
        LogHandler log1 = ConsoleLog;
        Action<string> log2 = ConsoleLog;
        log1("LogHandler로 호출");
        log2("Action<string>으로 호출");
    }
}
```

**실행 결과**

```text
[화면] LogHandler로 호출
[화면] Action<string>으로 호출
```

- `ConsoleLog`는 `LogHandler`에도 `Action<string>`에도 담깁니다. 둘 다 "`string` 하나를 받고 반환값이 없는 메서드"를 담는 타입이기 때문입니다.
- 같은 이유로 22-6의 `Normal`은 `DamageFormula`에도 `Func<int, int, int>`에도 담깁니다.
- 모양은 같아도 타입은 다릅니다. `Action<string>` 변수를 `LogHandler` 변수에 그대로 대입하면 오류 CS0029가 납니다. 메서드를 담을 때 어느 타입에 담을지 정해 두고 그 타입으로 통일합니다.

둘 중 무엇을 쓸지는 다음 기준으로 고릅니다.

| 기준 | 직접 만든 델리게이트 | `Func`, `Action` |
|---|---|---|
| 선언 | 한 줄이 더 필요함 | 필요 없음 |
| 이름이 설명이 되는가 | `DamageFormula`만 보고 용도를 앎 | `Func<int, int, int>`는 모양만 알려 줌 |
| 매개변수 이름이 보이는가 | 선언에 `atk`, `def`가 보임 | `arg1`, `arg2`로만 보임 |
| `ref`, `out` 매개변수 | 쓸 수 있음 | 쓸 수 없음 |

잠깐 쓰고 마는 콜백이나 람다를 넘길 매개변수에는 `Func`, `Action`이 간편합니다. 게임 안에서 여러 곳에 쓰이는 약속이라 이름이 중요하거나, `ref`, `out` 매개변수가 필요하면 직접 선언합니다.

### 22-14 공개된 델리게이트 필드의 위험

델리게이트를 클래스의 필드로 두면 객체에 무슨 일이 생겼을 때 바깥에 알릴 수 있습니다. `Player`가 피해를 받을 때마다 `OnLog`에 담긴 메서드들을 부르는 예입니다. 바깥 코드가 `+=`로 메서드를 더할 수 있도록 필드를 `public`으로 열어 둡니다.

```csharp
using System;

delegate void LogHandler(string message);

class Player
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public LogHandler OnLog;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }

        if (OnLog != null)
        {
            OnLog($"{Name} {damage} 피해, 남은 HP {Hp}");
        }
    }
}

class Program
{
    static void ConsoleLog(string message)
    {
        Console.WriteLine("[화면] " + message);
    }

    static void QuestLog(string message)
    {
        Console.WriteLine("[퀘스트] " + message);
    }

    static void Main()
    {
        Player player = new Player("용사", 100);
        player.OnLog += ConsoleLog;
        player.OnLog += QuestLog;
        player.TakeDamage(30);

        Console.WriteLine("--- 실수 1: += 대신 = ---");
        player.OnLog = ConsoleLog;
        player.TakeDamage(20);

        Console.WriteLine("--- 실수 2: 밖에서 직접 호출 ---");
        player.OnLog("용사 쓰러짐");
        Console.WriteLine($"실제 HP: {player.Hp}");
    }
}
```

**빌드 경고**

```text
Program.cs(11,12): warning CS8618: null을 허용하지 않는 필드 'OnLog'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 필드을(를) nullable로 선언하는 것이 좋습니다.
```

**실행 결과**

```text
[화면] 용사 30 피해, 남은 HP 70
[퀘스트] 용사 30 피해, 남은 HP 70
--- 실수 1: += 대신 = ---
[화면] 용사 20 피해, 남은 HP 50
--- 실수 2: 밖에서 직접 호출 ---
[화면] 용사 쓰러짐
실제 HP: 50
```

- 경고 CS8618은 `OnLog`에 처음에는 아무 메서드도 없을 수 있다는 알림입니다. 실제로 그럴 수 있으므로 `TakeDamage`에서 `null`인지 확인하고 부릅니다. 실행에는 문제가 없고, 뜻은 Chapter 26에서 다룹니다.
- 처음 피해에서는 `+=`로 더한 두 메서드가 모두 불립니다. 여기까지는 의도한 대로입니다.
- 실수 1: 바깥 코드가 `+=` 대신 `=`를 쓰자 `QuestLog`가 목록에서 사라졌습니다. 다른 코드가 더해 둔 메서드를 아무 경고 없이 지울 수 있습니다. `player.OnLog = null;`로 목록을 통째로 비울 수도 있습니다.
- 실수 2: 바깥 코드가 `OnLog`를 직접 호출해 `용사 쓰러짐`을 알렸습니다. 실제 HP는 50인데 화면에는 쓰러졌다고 나옵니다. 알림은 `Player` 안에서 일이 생겼을 때만 나가야 하는데 아무나 보낼 수 있습니다.

| 바깥 코드가 하는 일 | 필요한가 | 공개 델리게이트 필드에서 |
|---|---|---|
| `+=`로 메서드 더하기 | 필요함 | 할 수 있음 |
| `-=`로 메서드 빼기 | 필요함 | 할 수 있음 |
| `=`로 목록 덮어쓰기 | 필요 없음 | 할 수 있어서 위험함 |
| 직접 호출하기 | 필요 없음 | 할 수 있어서 위험함 |

바깥에는 위의 두 줄만 허락하고 아래 두 줄은 막아야 합니다. 밖에서는 구독과 해지만 할 수 있게 막는 `event`는 Chapter 23에서 다룹니다.

## 연습문제

정답 코드 가운데 `Console.ReadLine()`이나 `-=`를 쓰는 코드는 nullable 경고 CS8600, CS8601, CS8602, CS8604가 나올 수 있습니다. 모두 값이 `null`일 수 있다는 알림이고 실행에는 문제가 없습니다.

### 쉬움

#### 1. 알림 델리게이트

`string` 하나를 받고 반환값이 없는 델리게이트 타입 `AlertHandler`를 선언하세요. 메시지 앞에 `[알림] `을 붙여 출력하는 메서드 `ShowAlert`를 담고, 한 번은 괄호로, 한 번은 `Invoke`로 호출하세요.

**입력 예**

없음

**출력 예**

```text
[알림] 레벨 업!
[알림] 새 스킬을 배웠습니다.
```

<details><summary>정답</summary>

```csharp
using System;

delegate void AlertHandler(string message);

class Program
{
    static void ShowAlert(string message)
    {
        Console.WriteLine("[알림] " + message);
    }

    static void Main()
    {
        AlertHandler alert = ShowAlert;
        alert("레벨 업!");
        alert.Invoke("새 스킬을 배웠습니다.");
    }
}
```

- 델리게이트 타입 선언은 `class Program` 바깥에 씁니다.
- 담을 때는 `ShowAlert`처럼 괄호 없이 이름만 씁니다. `alert(...)`과 `alert.Invoke(...)`는 같은 호출입니다.

</details>

#### 2. 시그니처 맞추기

다음 프로그램은 빌드되지 않습니다. `Main`과 델리게이트 선언은 그대로 두고 `Heal` 메서드만 고쳐서 출력 예처럼 나오게 하세요.

```csharp
using System;

delegate int HealHandler(int hp);

class Program
{
    static void Heal(int hp)
    {
        Console.WriteLine(hp + 30);
    }

    static void Main()
    {
        HealHandler heal = Heal;
        Console.WriteLine($"회복 후 HP: {heal(50)}");
    }
}
```

**빌드 오류**

```text
Program.cs(14,28): error CS0407: 'void Program.Heal(int)'에 잘못된 반환 형식이 있습니다.
```

**입력 예**

없음

**출력 예**

```text
회복 후 HP: 80
```

<details><summary>정답</summary>

```csharp
using System;

delegate int HealHandler(int hp);

class Program
{
    static int Heal(int hp)
    {
        return hp + 30;
    }

    static void Main()
    {
        HealHandler heal = Heal;
        Console.WriteLine($"회복 후 HP: {heal(50)}");
    }
}
```

`HealHandler`는 `int`를 받아 `int`를 돌려주는 메서드를 담습니다. 처음 `Heal`은 반환형이 `void`라서 CS0407이 났습니다. 반환형을 `int`로 바꾸고 출력 대신 `return hp + 30;`으로 값을 돌려주면 `heal(50)`이 `80`이 됩니다.

</details>

#### 3. 상점 인사

`private string name` 필드와 생성자, 인사 메서드 `Greet(string customer)`를 가진 클래스 `Shop`을 만드세요. `Greet`는 `가게이름: 어서 오세요, 손님이름님`을 출력합니다. `delegate void GreetHandler(string customer);` 변수 하나에 `무기점` 객체의 `Greet`를 담아 `Jinwoo`로 부르고, 이어서 `잡화점` 객체의 `Greet`로 바꿔 `Kim`으로 부르세요.

**입력 예**

없음

**출력 예**

```text
무기점: 어서 오세요, Jinwoo님
잡화점: 어서 오세요, Kim님
```

<details><summary>정답</summary>

```csharp
using System;

delegate void GreetHandler(string customer);

class Shop
{
    private string name;

    public Shop(string name)
    {
        this.name = name;
    }

    public void Greet(string customer)
    {
        Console.WriteLine($"{name}: 어서 오세요, {customer}님");
    }
}

class Program
{
    static void Main()
    {
        Shop weaponShop = new Shop("무기점");
        Shop itemShop = new Shop("잡화점");

        GreetHandler greet = weaponShop.Greet;
        greet("Jinwoo");

        greet = itemShop.Greet;
        greet("Kim");
    }
}
```

`weaponShop.Greet`를 담은 델리게이트는 `weaponShop` 객체도 함께 기억하므로 `무기점`이 출력됩니다. 같은 `Greet` 메서드라도 `itemShop.Greet`를 담으면 대상 객체가 바뀌어 `잡화점`이 출력됩니다.

</details>

#### 4. 호출 순서 예측

다음 프로그램의 실행 결과를 적어 보세요.

```csharp
using System;

delegate void StepHandler(string name);

class Program
{
    static void Walk(string name)
    {
        Console.WriteLine(name + " 걷기");
    }

    static void Jump(string name)
    {
        Console.WriteLine(name + " 점프");
    }

    static void Attack(string name)
    {
        Console.WriteLine(name + " 공격");
    }

    static void Main()
    {
        StepHandler steps = Walk;
        steps += Jump;
        steps += Attack;
        steps += Jump;
        steps("슬라임");
        Console.WriteLine("==");

        steps -= Jump;
        steps -= Walk;
        steps("고블린");
        Console.WriteLine("==");

        steps -= Attack;
        steps -= Jump;
        if (steps != null)
        {
            steps("오크");
        }
        else
        {
            Console.WriteLine("남은 메서드 없음");
        }
    }
}
```

<details><summary>정답</summary>

```text
슬라임 걷기
슬라임 점프
슬라임 공격
슬라임 점프
==
고블린 점프
고블린 공격
==
남은 메서드 없음
```

- 처음 호출 목록은 `Walk → Jump → Attack → Jump`입니다. `Jump`를 두 번 더했으므로 두 번 불립니다.
- `-= Jump`는 나중에 더한 `Jump` 하나만 빼서 `Walk → Jump → Attack`이 되고, `-= Walk` 뒤에는 `Jump → Attack`이 남습니다.
- `Attack`과 `Jump`까지 빼면 `steps`는 `null`이 되어 `else` 쪽이 실행됩니다.

</details>

#### 5. `Func`, `Action`으로 바꾸기

다음 프로그램에서 `delegate` 선언 두 줄을 지우고, 두 변수의 타입을 `Action`, `Func`로 바꿔 같은 결과가 나오게 하세요.

```csharp
using System;

delegate void PrintHandler(string text);
delegate int GoldBonus(int gold, int level);

class Program
{
    static void Print(string text)
    {
        Console.WriteLine(text);
    }

    static int Bonus(int gold, int level)
    {
        return gold + level * 10;
    }

    static void Main()
    {
        PrintHandler print = Print;
        GoldBonus bonus = Bonus;

        print("퀘스트 완료");
        print($"받은 골드: {bonus(100, 5)}");
    }
}
```

**입력 예**

없음

**출력 예**

```text
퀘스트 완료
받은 골드: 150
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Print(string text)
    {
        Console.WriteLine(text);
    }

    static int Bonus(int gold, int level)
    {
        return gold + level * 10;
    }

    static void Main()
    {
        Action<string> print = Print;
        Func<int, int, int> bonus = Bonus;

        print("퀘스트 완료");
        print($"받은 골드: {bonus(100, 5)}");
    }
}
```

- `PrintHandler`는 `string`을 받고 반환값이 없으므로 `Action<string>`과 모양이 같습니다.
- `GoldBonus`는 `int` 두 개를 받아 `int`를 돌려주므로 `Func<int, int, int>`입니다. `Func`의 마지막 타입이 반환형입니다.

</details>

### 보통

#### 6. 델리게이트 배열 계산기

`delegate double Op(double a, double b);`를 선언하세요. 덧셈, 뺄셈, 곱셈, 나눗셈 네 계산을 람다로 `Op[]` 배열에, 기호 `+`, `-`, `*`, `/`를 `string[]` 배열에 같은 순서로 넣고, 두 수를 한 줄씩 입력받아 반복문 하나로 네 계산 결과를 출력하세요.

**입력 예**

```text
7
2
```

**출력 예**

```text
7 + 2 = 9
7 - 2 = 5
7 * 2 = 14
7 / 2 = 3.5
```

<details><summary>정답</summary>

```csharp
using System;

delegate double Op(double a, double b);

class Program
{
    static void Main()
    {
        string first = Console.ReadLine();
        string second = Console.ReadLine();
        double a = double.Parse(first);
        double b = double.Parse(second);

        Op[] ops =
        {
            (x, y) => x + y,
            (x, y) => x - y,
            (x, y) => x * y,
            (x, y) => x / y
        };
        string[] symbols = { "+", "-", "*", "/" };

        for (int i = 0; i < ops.Length; i++)
        {
            Console.WriteLine($"{a} {symbols[i]} {b} = {ops[i](a, b)}");
        }
    }
}
```

- 델리게이트도 타입이므로 `Op[]`처럼 배열을 만들 수 있습니다. 배열의 각 요소에 람다 하나씩이 담깁니다.
- `Main`의 변수 `a`, `b`와 헷갈리지 않도록 람다의 매개변수 이름은 `x`, `y`로 지었습니다.
- `ops[i]`는 `Op` 하나이므로 `ops[i](a, b)`로 호출합니다. 계산 방식이 늘어나도 배열에 람다와 기호만 더하면 반복문은 그대로입니다.

</details>

#### 7. 기준을 받는 몬스터 정렬

`Name`, `Hp` 프로퍼티를 가진 `Monster` 클래스와 `delegate int Compare(Monster a, Monster b);`를 만드세요. `static void BubbleSort(Monster[] monsters, Compare compare)`는 이웃한 두 몬스터 `monsters[j]`, `monsters[j + 1]`을 `compare`로 비교해 결과가 0보다 크면 두 자리를 바꾸는 일을 배열 길이 - 1번 되풀이합니다. HP 낮은 순 기준 `ByHp`와 높은 순 기준 `ByHpDesc`를 차례로 넘겨 정렬하고 출력하세요. 몬스터는 슬라임 20, 오크 60, 박쥐 8, 고블린 35입니다.

**입력 예**

없음

**출력 예**

```text
HP 낮은 순: 박쥐(8) 슬라임(20) 고블린(35) 오크(60)
HP 높은 순: 오크(60) 고블린(35) 슬라임(20) 박쥐(8)
```

<details><summary>정답</summary>

```csharp
using System;

delegate int Compare(Monster a, Monster b);

class Monster
{
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void BubbleSort(Monster[] monsters, Compare compare)
    {
        for (int i = 0; i < monsters.Length - 1; i++)
        {
            for (int j = 0; j < monsters.Length - 1 - i; j++)
            {
                if (compare(monsters[j], monsters[j + 1]) > 0)
                {
                    Monster temp = monsters[j];
                    monsters[j] = monsters[j + 1];
                    monsters[j + 1] = temp;
                }
            }
        }
    }

    static int ByHp(Monster a, Monster b)
    {
        return a.Hp - b.Hp;
    }

    static int ByHpDesc(Monster a, Monster b)
    {
        return b.Hp - a.Hp;
    }

    static void Print(string title, Monster[] monsters)
    {
        Console.Write(title + ":");
        foreach (Monster m in monsters)
        {
            Console.Write($" {m.Name}({m.Hp})");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 20),
            new Monster("오크", 60),
            new Monster("박쥐", 8),
            new Monster("고블린", 35)
        };

        BubbleSort(monsters, ByHp);
        Print("HP 낮은 순", monsters);

        BubbleSort(monsters, ByHpDesc);
        Print("HP 높은 순", monsters);
    }
}
```

- `compare(a, b)`가 양수이면 `a`가 뒤로 가야 한다는 뜻입니다. `ByHp`는 `a.Hp`가 클 때 양수를 돌려주므로 HP가 큰 몬스터가 뒤로 밀립니다.
- `ByHpDesc`는 빼는 순서를 뒤집어 반대 순서가 됩니다. 정렬하는 `BubbleSort`는 한 글자도 바꾸지 않고 기준만 바꿔 끼웠습니다.

</details>

#### 8. 피해 계산 파이프라인

`delegate void DamageModifier(ref int damage);`를 선언하고, 받은 피해를 바꾼 뒤 그 단계를 출력하는 메서드 세 개를 만드세요.

- `AddStrength`: 5를 더함
- `Critical`: 2배로 만듦
- `Armor`: 8을 빼되 1보다 작아지면 1로 만듦

첫 줄에 기본 피해, 둘째 줄에 치명타 여부 `y` 또는 `n`을 입력받습니다. `AddStrength`를 담고, `y`일 때만 `Critical`을 더한 뒤, 마지막으로 `Armor`를 더한 델리게이트를 한 번 호출해 최종 피해를 출력하세요.

**입력 예**

```text
20
y
```

**출력 예**

```text
기본 피해: 20
힘 보너스 +5 -> 25
치명타 x2 -> 50
방어구 -8 -> 42
최종 피해: 42
```

<details><summary>정답</summary>

```csharp
using System;

delegate void DamageModifier(ref int damage);

class Program
{
    static void AddStrength(ref int damage)
    {
        damage += 5;
        Console.WriteLine($"힘 보너스 +5 -> {damage}");
    }

    static void Critical(ref int damage)
    {
        damage *= 2;
        Console.WriteLine($"치명타 x2 -> {damage}");
    }

    static void Armor(ref int damage)
    {
        damage -= 8;
        if (damage < 1)
        {
            damage = 1;
        }
        Console.WriteLine($"방어구 -8 -> {damage}");
    }

    static void Main()
    {
        string first = Console.ReadLine();
        string second = Console.ReadLine();
        int damage = int.Parse(first);

        DamageModifier pipeline = AddStrength;
        if (second == "y")
        {
            pipeline += Critical;
        }
        pipeline += Armor;

        Console.WriteLine($"기본 피해: {damage}");
        pipeline(ref damage);
        Console.WriteLine($"최종 피해: {damage}");
    }
}
```

- 반환값으로 결과를 넘기면 22-10처럼 마지막 값만 남습니다. 대신 `ref` 매개변수를 쓰면 호출 목록의 모든 메서드가 같은 변수 `damage`를 고치므로, 앞 단계의 결과가 다음 단계로 이어집니다.
- 호출할 때도 `pipeline(ref damage)`처럼 `ref`를 붙입니다. `ref` 매개변수는 `Func`, `Action`으로 표현할 수 없어 델리게이트를 직접 선언했습니다.
- `n`을 입력하면 `Critical`이 빠져 `20 → 25 → 17`이 됩니다.

</details>

### 어려움

#### 9. 스킬 슬롯

`delegate void Skill(string target);`과 스킬 메서드 `Slash`, `Fireball`, `Heal`을 만들고, 크기 4인 `Skill[]` 배열을 스킬 슬롯으로 씁니다. 처음에는 1번 슬롯에 `Slash`, 2번 슬롯에 `Heal`이 있고 3, 4번은 비어 있습니다. 명령을 한 줄씩 입력받아 `end`가 나올 때까지 처리하세요.

- `use N`: N번 슬롯의 스킬을 대상 `슬라임`에게 씁니다. 비어 있으면 `[N번] 비어 있는 슬롯입니다.`를 출력합니다.
- `set N 이름`: N번 슬롯에 `베기`, `화염구`, `치유` 가운데 이름이 맞는 스킬을 넣습니다. 없는 이름이면 `이름: 없는 스킬입니다.`를 출력합니다.
- N은 1\~4만 들어온다고 가정합니다.

**입력 예**

```text
use 1
use 3
set 3 화염구
use 3
set 1 치유
use 1
set 2 번개
end
```

**출력 예**

```text
[1번] 베기! 슬라임에게 15의 피해
[3번] 비어 있는 슬롯입니다.
3번 슬롯에 화염구 등록
[3번] 화염구! 슬라임에게 30의 피해
1번 슬롯에 치유 등록
[1번] 치유! 용사의 HP가 20 회복
번개: 없는 스킬입니다.
```

<details><summary>정답</summary>

```csharp
using System;

delegate void Skill(string target);

class Program
{
    static void Slash(string target)
    {
        Console.WriteLine($"베기! {target}에게 15의 피해");
    }

    static void Fireball(string target)
    {
        Console.WriteLine($"화염구! {target}에게 30의 피해");
    }

    static void Heal(string target)
    {
        Console.WriteLine("치유! 용사의 HP가 20 회복");
    }

    static bool SetSlot(Skill[] slots, int index, string name)
    {
        switch (name)
        {
            case "베기":
                slots[index] = Slash;
                return true;
            case "화염구":
                slots[index] = Fireball;
                return true;
            case "치유":
                slots[index] = Heal;
                return true;
            default:
                return false;
        }
    }

    static void Main()
    {
        Skill[] slots = new Skill[4];
        slots[0] = Slash;
        slots[1] = Heal;

        while (true)
        {
            string line = Console.ReadLine();
            if (line == "end")
            {
                break;
            }

            string[] parts = line.Split(' ');
            int index = int.Parse(parts[1]) - 1;

            if (parts[0] == "use")
            {
                if (slots[index] != null)
                {
                    Console.Write($"[{index + 1}번] ");
                    slots[index]("슬라임");
                }
                else
                {
                    Console.WriteLine($"[{index + 1}번] 비어 있는 슬롯입니다.");
                }
            }
            else if (parts[0] == "set")
            {
                if (SetSlot(slots, index, parts[2]))
                {
                    Console.WriteLine($"{index + 1}번 슬롯에 {parts[2]} 등록");
                }
                else
                {
                    Console.WriteLine($"{parts[2]}: 없는 스킬입니다.");
                }
            }
        }
    }
}
```

- `new Skill[4]`로 만든 배열의 요소는 처음에 모두 `null`입니다. 객체 배열처럼 델리게이트 배열도 기본값이 `null`이라서 `use`에서 `slots[index] != null`을 먼저 확인합니다.
- `SetSlot`은 이름에 맞는 메서드를 슬롯에 담습니다. 배열은 참조로 전달되므로 메서드 안에서 담은 값이 `Main`의 `slots`에 그대로 남습니다.
- 실행 중에 슬롯의 내용이 바뀌어도 `slots[index]("슬라임")` 줄은 그대로입니다. 어떤 스킬이 나갈지는 그 순간 슬롯에 담긴 메서드가 정합니다.

</details>

#### 10. 미니 이벤트 버스

메시지를 여러 곳에 전달하는 `EventBus` 클래스를 만드세요. `delegate void MessageHandler(string message);` 타입의 `private` 필드 하나에 받는 메서드들을 모으고, 다음 세 메서드만 공개합니다.

- `Subscribe(MessageHandler handler)`: 받는 메서드를 더함
- `Unsubscribe(MessageHandler handler)`: 받는 메서드를 뺌
- `Publish(string message)`: `발행: 메시지`를 출력하고 모든 받는 메서드를 호출함. 하나도 없으면 `  받는 곳이 없습니다.`를 출력

받는 쪽은 메시지를 그대로 보여 주는 `UiPanel`의 `Show`와 효과음 `띠링`을 출력하는 `SoundPlayer`의 `Play`입니다. 둘을 구독하고 `슬라임 처치`를 발행한 뒤, `sound.Play`를 해지하고 `고블린 처치`를, `ui.Show`도 해지하고 `오크 처치`를 발행하세요.

**입력 예**

없음

**출력 예**

```text
발행: 슬라임 처치
  [UI] 슬라임 처치
  [소리] 띠링
발행: 고블린 처치
  [UI] 고블린 처치
발행: 오크 처치
  받는 곳이 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;

delegate void MessageHandler(string message);

class EventBus
{
    private MessageHandler handlers;

    public void Subscribe(MessageHandler handler)
    {
        handlers += handler;
    }

    public void Unsubscribe(MessageHandler handler)
    {
        handlers -= handler;
    }

    public void Publish(string message)
    {
        Console.WriteLine("발행: " + message);
        if (handlers != null)
        {
            handlers(message);
        }
        else
        {
            Console.WriteLine("  받는 곳이 없습니다.");
        }
    }
}

class UiPanel
{
    public void Show(string message)
    {
        Console.WriteLine("  [UI] " + message);
    }
}

class SoundPlayer
{
    public void Play(string message)
    {
        Console.WriteLine("  [소리] 띠링");
    }
}

class Program
{
    static void Main()
    {
        EventBus bus = new EventBus();
        UiPanel ui = new UiPanel();
        SoundPlayer sound = new SoundPlayer();

        bus.Subscribe(ui.Show);
        bus.Subscribe(sound.Play);
        bus.Publish("슬라임 처치");

        bus.Unsubscribe(sound.Play);
        bus.Publish("고블린 처치");

        bus.Unsubscribe(ui.Show);
        bus.Publish("오크 처치");
    }
}
```

- 필드 `handlers`가 `private`이므로 바깥 코드는 `=`로 덮어쓰거나 직접 호출할 수 없고, `Subscribe`, `Unsubscribe`, `Publish`만 쓸 수 있습니다. 22-14의 위험을 메서드로 막은 모양입니다.
- `bus.Unsubscribe(sound.Play)`에서 넘긴 `sound.Play`는 구독할 때와 다른 새 델리게이트지만, 대상 객체와 메서드가 같으면 같은 것으로 보고 목록에서 뺍니다.
- 빌드하면 `handlers`에 처음에는 아무것도 없을 수 있다는 경고 CS8618과 `-=`의 CS8601이 나옵니다. 그래서 `Publish`에서 `null`을 확인한 뒤 호출합니다.

</details>

---

[<< 이전 문서](./21-memory-management.md) / [다음 문서 >>](./23-event.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 14 예외 처리

## 학습 목표

- 예외가 무엇이고 처리하지 않으면 어떻게 되는지 설명할 수 있다.
- 예외 메시지와 호출 스택을 읽고 오류가 난 줄을 찾을 수 있다.
- `try`, `catch`, `finally`의 실행 순서를 설명할 수 있다.
- 예외 종류에 따라 다르게 처리할 수 있다.
- `throw`로 예외를 던지고 사용자 정의 예외를 만들 수 있다.
- 사전 검사와 `try-catch` 중 맞는 것을 고를 수 있다.

## 본문

### 14-1 지금까지 만난 예외

빌드가 성공해도 실행 중에 프로그램이 멈추는 일이 있었습니다. 지금까지 만난 경우를 모아 보면 다음과 같습니다.

| 예외 타입 | 만난 곳 | 일으킨 코드 | 뜻 |
|---|---|---|---|
| `FormatException` | Chapter 03 | `int.Parse("abc")` | 문자열의 모양이 숫자가 아니다 |
| `OverflowException` | Chapter 03 | `int.Parse("3000000000")` | 값이 `int`에 담기에 너무 크다 |
| `IndexOutOfRangeException` | Chapter 07 | 길이 5인 배열의 `arr[5]` | 인덱스가 배열 범위 밖이다 |
| `NullReferenceException` | Chapter 09 | `null`이 든 변수의 멤버 사용 | 가리키는 객체가 없다 |

이 네 가지는 모두 컴파일러가 미리 막을 수 없는 문제입니다. `int.Parse`에 어떤 글자가 들어올지는 실행해 봐야 알고, 배열의 인덱스나 변수에 든 참조도 실행 중에 정해집니다. 이렇게 실행 중에 생겨서 "이대로는 계속할 수 없다"는 상황을 **예외**라고 합니다.

배열 범위 밖을 읽는 프로그램으로 예외가 났을 때 무슨 일이 생기는지 다시 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] hp = { 100, 80, 50 };
        Console.WriteLine("몬스터 수: " + hp.Length);
        Console.WriteLine("마지막 몬스터 HP: " + hp[3]);
        Console.WriteLine("전투 시작");
    }
}
```

**실행 결과**

```text
몬스터 수: 3
Unhandled exception. System.IndexOutOfRangeException: Index was outside the bounds of the array.
   at Program.Main() in ...\Program.cs:line 9
```

- 첫 줄은 정상으로 출력됩니다.
- 9번 줄의 `hp[3]`에서 예외가 생기자 프로그램이 그 자리에서 멈춥니다. 10번 줄의 `전투 시작`은 출력되지 않습니다.
- `Unhandled exception.`은 **처리되지 않은 예외**라는 뜻입니다. 아무도 이 예외를 받아 주지 않아서 프로그램 전체가 끝났습니다.

예외는 단순한 오류 글자가 아니라 **객체**입니다. 예외가 생기면 .NET이 `IndexOutOfRangeException` 클래스의 인스턴스를 하나 만들고, 그 안에 예외의 종류, 설명 메시지, 예외가 난 위치를 담습니다. 위 출력은 이 객체에 담긴 정보를 화면에 찍은 것입니다.

예외를 처리한다는 것은 이 객체를 받아서 프로그램이 멈추지 않고 이어 가도록 하는 일입니다. 이렇게 예외에 대응하는 코드를 쓰는 것을 **예외 처리**라고 합니다. 예외 객체를 받는 문법이 `try`와 `catch`이고, 직접 예외 객체를 만들어 알리는 문법이 `throw`입니다.

| 용어 | 뜻 |
|---|---|
| 예외 | 실행 중에 생겨 정상 흐름을 이어 갈 수 없는 상황, 또는 그 정보를 담은 객체 |
| 예외 처리 | 예외를 받아 메시지를 보이거나 다른 값으로 이어 가는 일 |
| 예외를 던지다 | `throw`로 예외 객체를 만들어 알리는 일 |
| 예외를 잡다 | `catch`로 던져진 예외를 받아 처리하는 일 |

### 14-2 예외 메시지 읽기

예외로 프로그램이 멈추면 무엇이 어디서 잘못됐는지 알려 주는 글이 출력됩니다. 이 글을 읽을 수 있으면 고칠 줄을 바로 찾을 수 있습니다. 메서드 안에서 예외가 나도록 해 봅니다.

```csharp
using System;

class Program
{
    static int ReadLevel(string text)
    {
        int level = int.Parse(text);
        return level;
    }

    static void Main()
    {
        Console.WriteLine("세이브 불러오기");
        int level = ReadLevel("abc");
        Console.WriteLine("레벨: " + level);
    }
}
```

**실행 결과**

```text
세이브 불러오기
Unhandled exception. System.FormatException: The input string 'abc' was not in a correct format.
   at System.Number.ThrowFormatException[TChar](ReadOnlySpan`1 value)
   at System.Int32.Parse(String s)
   at Program.ReadLevel(String text) in ...\Program.cs:line 7
   at Program.Main() in ...\Program.cs:line 14
```

`...` 자리에는 프로젝트 폴더의 전체 경로가 나옵니다. 출력은 세 부분으로 나눠 읽습니다.

| 부분 | 내용 | 읽는 법 |
|---|---|---|
| 예외 타입 | `System.FormatException` | 어떤 종류의 문제인가. `System.`은 .NET이 제공하는 타입이라는 표시입니다. |
| 메시지 | `The input string 'abc' was not in a correct format.` | 무엇이 문제인가. 입력 문자열 `'abc'`의 형식이 맞지 않습니다. |
| `at ...` 줄 | 메서드 이름과 `Program.cs:line 7` | 어디서 생겼고 누가 불렀는가 |

`at`으로 시작하는 줄들을 **호출 스택**이라고 합니다. 예외가 생긴 순간에 실행 중이던 메서드들을 "누가 누구를 불렀는지" 순서대로 쌓아 둔 목록입니다. 맨 위가 가장 나중에 불린 메서드이고, 아래로 갈수록 그 메서드를 부른 쪽입니다.

```text
호출 스택 (위가 가장 나중에 불린 메서드)
┌───────────────────────────────────────┐
│ System.Number.ThrowFormatException    │ ← .NET 내부
│ System.Int32.Parse                    │ ← int.Parse
│ Program.ReadLevel      line 7         │ ← 우리 코드: 예외가 난 줄
│ Program.Main           line 14        │ ← ReadLevel을 부른 줄
└───────────────────────────────────────┘
          ▲
          │ 아래가 위를 호출함
```

- `System.Int32`는 `int`의 다른 이름입니다. 맨 위 두 줄은 .NET 안의 코드라서 고칠 수 없습니다.
- 위에서부터 내려오다 처음 만나는 `Program.` 줄이 우리 코드에서 예외가 난 곳입니다. 7번 줄 `int level = int.Parse(text);`입니다.
- 그 아래 줄은 그 메서드를 부른 곳입니다. 14번 줄의 `ReadLevel("abc")`가 `"abc"`를 넘겼습니다. 잘못된 값이 어디서 왔는지 따라갈 때 이 줄을 봅니다.
- 줄 번호는 파일 맨 위의 `using System;`을 1번 줄로 셉니다. Visual Studio 편집기 왼쪽의 줄 번호와 같습니다.

예외 메시지를 만났을 때는 다음 순서로 읽습니다.

1. 첫 줄에서 예외 타입과 메시지를 읽어 무엇이 문제인지 압니다.
2. `at` 줄을 위에서부터 읽다가 처음 나오는 `Program.` 줄의 줄 번호로 갑니다.
3. 그 줄에 들어간 값이 이상하면 한 줄 아래의 호출한 곳으로 가서 값이 어디서 왔는지 봅니다.

### 14-3 `try`와 `catch`

예외가 날 수 있는 코드를 `try` 블록에 넣고, 예외가 났을 때 할 일을 `catch` 블록에 적습니다.

```text
try
{
    예외가 날 수 있는 코드
}
catch (예외타입)
{
    그 타입의 예외가 났을 때 실행할 코드
}
```

- **`try`** 블록은 "일단 실행해 본다"는 뜻입니다. 예외가 나지 않으면 끝까지 실행되고 `catch`는 건너뜁니다.
- **`catch`** 블록은 괄호 안 타입의 예외가 `try` 안에서 났을 때만 실행됩니다. 예외가 난 줄 아래의 `try` 안 코드는 실행되지 않고 곧바로 `catch`로 넘어갑니다.
- `catch`가 끝나면 프로그램은 멈추지 않고 `try-catch` 다음 줄부터 이어서 실행됩니다.

레벨을 입력받아 변환하는 부분을 `try`로 감쌉니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("1. 시작");
        Console.Write("레벨을 입력하세요: ");
        string text = Console.ReadLine();

        try
        {
            Console.WriteLine("2. 변환 전");
            int level = int.Parse(text);
            Console.WriteLine("3. 변환 후: " + level);
        }
        catch (FormatException)
        {
            Console.WriteLine("4. 숫자가 아니라서 레벨을 1로 정합니다.");
        }

        Console.WriteLine("5. 끝");
    }
}
```

**실행 결과** (입력: 12)

```text
1. 시작
레벨을 입력하세요: 12
2. 변환 전
3. 변환 후: 12
5. 끝
```

**실행 결과** (입력: abc)

```text
1. 시작
레벨을 입력하세요: abc
2. 변환 전
4. 숫자가 아니라서 레벨을 1로 정합니다.
5. 끝
```

| 줄 | 입력 12 | 입력 abc |
|---|---|---|
| `1. 시작` | 실행 | 실행 |
| `2. 변환 전` | 실행 | 실행 |
| `int.Parse(text)` | 성공 | `FormatException` 발생 |
| `3. 변환 후` | 실행 | 건너뜀 |
| `catch` 블록의 `4.` | 건너뜀 | 실행 |
| `5. 끝` | 실행 | 실행 |

- `12`를 넣으면 예외가 없으므로 `try` 블록이 끝까지 실행되고 `catch`는 실행되지 않습니다.
- `abc`를 넣으면 `int.Parse`에서 예외가 납니다. 바로 아래의 `3.` 줄을 건너뛰고 `catch`로 갑니다.
- 두 경우 모두 `5. 끝`이 출력됩니다. 예외를 잡았으므로 프로그램이 멈추지 않았습니다.

`catch` 괄호 안의 타입이 실제로 난 예외와 다르면 그 `catch`는 실행되지 않습니다. 이 프로그램에 `99999999999`를 넣으면 `OverflowException`이 나는데, `catch`는 `FormatException`만 받으므로 14-1처럼 `Unhandled exception.`으로 멈춥니다. 여러 종류를 받는 방법은 14-5에서 봅니다.

`try` 블록도 블록이므로 Chapter 05의 유효 범위 규칙을 따릅니다. `try` 안에서 선언한 `level`은 `catch`나 `try-catch` 바깥에서 쓸 수 없습니다. 밖에서도 써야 하는 변수는 `try` 앞에서 선언합니다.

### 14-4 `catch`에서 예외 정보 쓰기

`catch` 괄호 안에 타입과 함께 변수 이름을 적으면 잡은 예외 객체를 그 변수로 받습니다. 이름은 보통 `ex`라고 짓습니다.

```text
catch (FormatException ex)
{
    ex.Message   ← 예외의 설명 메시지
}
```

`ex`는 `FormatException` 타입의 변수이고, Chapter 09에서 본 것처럼 예외 객체를 가리키는 참조가 들어 있습니다. 모든 예외 객체에는 설명 문자열을 돌려주는 **`Message`** 프로퍼티가 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] inputs = { "120", "12a", "" };

        foreach (string text in inputs)
        {
            try
            {
                int gold = int.Parse(text);
                Console.WriteLine($"골드 {gold} 획득");
            }
            catch (FormatException ex)
            {
                Console.WriteLine($"[{text}] 변환 실패: {ex.Message}");
            }
        }
    }
}
```

**실행 결과**

```text
골드 120 획득
[12a] 변환 실패: The input string '12a' was not in a correct format.
[] 변환 실패: The input string '' was not in a correct format.
```

- `try-catch`가 `foreach` 안에 있으므로 한 번 실패해도 다음 문자열로 넘어가서 세 개를 모두 처리합니다.
- `ex.Message`에는 14-2의 첫 줄에서 본 메시지가 그대로 들어 있습니다. 어떤 문자열이 문제였는지도 메시지 안에 나옵니다.
- 빈 문자열 `""`도 숫자가 아니므로 `FormatException`입니다.

`Message`는 개발자가 원인을 찾는 데 쓰는 영어 문장입니다. 게임 화면에는 `"숫자를 입력하세요."`처럼 사용자가 알아듣는 말을 보여 주고, `ex.Message`는 로그나 개발 중 확인용으로 출력하는 것이 보통입니다.

`ex`를 쓰지 않을 때는 14-3처럼 `catch (FormatException)`으로 이름을 생략합니다. `Console.WriteLine(ex);`처럼 예외 객체 자체를 출력하면 Chapter 13의 `ToString()`이 불려 타입, 메시지, 호출 스택이 14-2의 모양으로 한꺼번에 나옵니다.

### 14-5 예외 종류별로 처리하기

한 `try` 블록에서 여러 종류의 예외가 날 수 있습니다. `catch`를 여러 개 이어 붙이면 종류마다 다르게 처리할 수 있습니다. 골드를 파티 인원으로 나누는 프로그램에서는 세 가지 예외가 날 수 있습니다.

| 입력 | 예외 | 원인 |
|---|---|---|
| `abc` | `FormatException` | 숫자 모양이 아님 |
| `99999999999` | `OverflowException` | `int` 범위를 넘음 |
| 인원 `0` | **`DivideByZeroException`** | 정수를 0으로 나눔 |

`DivideByZeroException`은 정수를 0으로 나누거나 0으로 나머지를 구할 때 나는 예외입니다. 실수 나눗셈 `10.0 / 0`은 예외가 아니라 무한대를 뜻하는 값이 되므로 정수 나눗셈에서만 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        try
        {
            Console.Write("나눌 골드: ");
            string goldText = Console.ReadLine();
            int gold = int.Parse(goldText);

            Console.Write("파티 인원: ");
            string countText = Console.ReadLine();
            int count = int.Parse(countText);

            Console.WriteLine($"1인당 {gold / count}골드");
        }
        catch (FormatException)
        {
            Console.WriteLine("숫자만 입력하세요.");
        }
        catch (DivideByZeroException)
        {
            Console.WriteLine("파티 인원은 0명일 수 없습니다.");
        }
        catch (OverflowException)
        {
            Console.WriteLine("수가 너무 큽니다.");
        }

        Console.WriteLine("분배 종료");
    }
}
```

**실행 결과** (입력: 100, 4)

```text
나눌 골드: 100
파티 인원: 4
1인당 25골드
분배 종료
```

**실행 결과** (입력: 100, 0)

```text
나눌 골드: 100
파티 인원: 0
파티 인원은 0명일 수 없습니다.
분배 종료
```

**실행 결과** (입력: abc)

```text
나눌 골드: abc
숫자만 입력하세요.
분배 종료
```

**실행 결과** (입력: 99999999999)

```text
나눌 골드: 99999999999
수가 너무 큽니다.
분배 종료
```

- 예외가 나면 위의 `catch`부터 차례로 보면서 타입이 맞는 첫 번째 `catch` 하나만 실행합니다.
- 골드에서 예외가 나면 `파티 인원:`은 출력되지 않습니다. 예외가 난 줄 아래의 `try` 안 코드는 모두 건너뜁니다.
- 어떤 예외가 나든 마지막에 `분배 종료`가 출력됩니다.

예외 클래스들은 Chapter 12의 상속으로 이어져 있습니다. 모든 예외의 맨 위 기반 클래스는 **`Exception`**입니다.

```text
Exception
 └─ SystemException
     ├─ FormatException
     ├─ IndexOutOfRangeException
     ├─ NullReferenceException
     ├─ InvalidOperationException
     ├─ ArgumentException
     │   └─ ArgumentOutOfRangeException
     └─ ArithmeticException
         ├─ DivideByZeroException
         └─ OverflowException
```

`catch (기반 클래스)`는 그 파생 클래스의 예외도 모두 잡습니다. Chapter 12에서 본 것처럼 파생 클래스 객체는 기반 클래스 변수에 담을 수 있기 때문입니다. 그래서 `catch (ArithmeticException)` 하나로 `DivideByZeroException`과 `OverflowException`을 함께 잡을 수 있습니다.

이 때문에 `catch`의 순서가 중요합니다. 기반 클래스를 먼저 쓰고 파생 클래스를 뒤에 쓰면 어떻게 되는지 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        try
        {
            int gold = 100;
            int count = 0;
            Console.WriteLine(gold / count);
        }
        catch (ArithmeticException)
        {
            Console.WriteLine("계산 오류");
        }
        catch (DivideByZeroException)
        {
            Console.WriteLine("0으로 나눌 수 없습니다.");
        }
    }
}
```

**빌드 오류**

```text
Program.cs(17,16): error CS0160: 이전의 catch 절에서 이 형식이나 상위 형식('ArithmeticException')의 예외를 모두 catch합니다.
```

- `DivideByZeroException`은 `ArithmeticException`의 파생 클래스라서 앞의 `catch (ArithmeticException)`이 먼저 다 잡아 갑니다. 두 번째 `catch`는 절대 실행될 수 없으므로 컴파일러가 빌드를 막습니다.
- 고치는 방법은 순서를 바꾸는 것입니다. **구체적인 파생 클래스를 위에, 넓은 기반 클래스를 아래에** 둡니다.

### 14-6 `Exception`으로 모두 잡기와 그 위험

`Exception`은 모든 예외의 기반 클래스이므로 `catch (Exception)`은 어떤 예외든 잡습니다. 편해 보이지만 미처 생각하지 못한 버그까지 조용히 삼켜 버립니다.

세이브 문자열 `"90,85,70"`의 점수를 더하는 메서드에 버그가 하나 있습니다. 반복 조건이 `<`가 아니라 `<=`입니다.

```csharp
using System;

class Program
{
    static int SumScores(string data)
    {
        string[] parts = data.Split(',');
        int sum = 0;
        for (int i = 0; i <= parts.Length; i++)
        {
            sum += int.Parse(parts[i]);
        }
        return sum;
    }

    static void Main()
    {
        try
        {
            int total = SumScores("90,85,70");
            Console.WriteLine("합계: " + total);
        }
        catch (Exception)
        {
            Console.WriteLine("세이브 데이터가 잘못되었습니다.");
        }
    }
}
```

**실행 결과**

```text
세이브 데이터가 잘못되었습니다.
```

- 세이브 데이터 `"90,85,70"`에는 아무 문제가 없습니다. 실제 원인은 `i`가 3일 때 `parts[3]`을 읽는 코드의 버그이고, 예외도 `IndexOutOfRangeException`입니다.
- 그런데 `catch (Exception)`이 이 예외까지 받아서 엉뚱한 메시지를 출력했습니다. 프로그램은 멈추지 않았지만 무엇이 잘못됐는지는 사라졌습니다.

`catch` 줄만 `catch (FormatException)`으로 바꾸어 실행하면 다음과 같이 나옵니다.

```text
Unhandled exception. System.IndexOutOfRangeException: Index was outside the bounds of the array.
   at Program.SumScores(String data) in ...\Program.cs:line 11
   at Program.Main() in ...\Program.cs:line 20
```

프로그램은 멈추지만 예외 타입과 11번 줄이 정확히 나옵니다. 11번 줄을 보면 `parts[i]`의 인덱스가 범위를 넘는다는 것을 알 수 있고, `<=`를 `<`로 고치면 `합계: 245`가 나옵니다. 숫자가 아닌 점수가 섞인 진짜 잘못된 세이브는 `FormatException`으로 여전히 잡힙니다.

예외를 잡을 때는 다음 규칙을 지킵니다.

| 규칙 | 이유 |
|---|---|
| 처리할 수 있는 예외만 구체적인 타입으로 잡는다 | 예상한 문제만 처리하고 버그는 드러나게 한다 |
| `IndexOutOfRangeException`, `NullReferenceException`은 잡지 않고 코드를 고친다 | 이 둘은 거의 언제나 코드의 버그다 |
| `catch (Exception ex)`를 쓴다면 맨 아래에 두고 `ex.Message`를 출력한다 | 아무것도 남기지 않으면 원인을 찾을 수 없다 |
| 빈 `catch` 블록을 만들지 않는다 | 예외가 났다는 사실까지 사라진다 |

괄호 없이 `catch`만 쓰는 형태도 있습니다. `catch (Exception)`과 같이 모든 예외를 잡으므로 같은 위험이 있습니다.

### 14-7 `finally`

**`finally`** 블록은 `try`나 마지막 `catch` 뒤에 `finally { ... }`로 붙이며, 예외가 났든 안 났든 `try-catch`를 빠져나가기 직전에 항상 실행됩니다. 성공했을 때도, 예외를 잡았을 때도, `return`으로 메서드를 끝낼 때도 실행되므로 "무슨 일이 있어도 마지막에 해야 하는 일"을 둡니다.

`catch` 없이 `try`와 `finally`만 쓸 수도 있습니다. 이때는 예외를 잡지 않고 `finally`만 실행한 뒤 예외가 그대로 바깥으로 나갑니다.

세 가지 경우에 `finally`가 언제 실행되는지 출력으로 확인합니다.

```csharp
using System;

class Program
{
    static int ParseOrZero(string text)
    {
        try
        {
            Console.WriteLine($"  [{text}] 변환 시도");
            int value = int.Parse(text);
            return value;
        }
        catch (FormatException)
        {
            Console.WriteLine("  형식 오류, 0으로 정함");
            return 0;
        }
        finally
        {
            Console.WriteLine("  finally 실행");
        }
    }

    static void Main()
    {
        Console.WriteLine("결과: " + ParseOrZero("15"));
        Console.WriteLine("결과: " + ParseOrZero("abc"));

        try
        {
            Console.WriteLine("결과: " + ParseOrZero("99999999999"));
        }
        catch (OverflowException)
        {
            Console.WriteLine("Main에서 OverflowException 잡음");
        }
    }
}
```

**실행 결과**

```text
  [15] 변환 시도
  finally 실행
결과: 15
  [abc] 변환 시도
  형식 오류, 0으로 정함
  finally 실행
결과: 0
  [99999999999] 변환 시도
  finally 실행
Main에서 OverflowException 잡음
```

| 경우 | 실행 순서 |
|---|---|
| `"15"`: 성공하고 `try` 안에서 `return` | `try` → `finally` → 메서드 끝, 15 반환 |
| `"abc"`: `FormatException`을 잡음 | `try` → `catch` → `finally` → 메서드 끝, 0 반환 |
| `"99999999999"`: 잡지 못한 `OverflowException` | `try` → `finally` → 예외가 `Main`으로 나감 |

- 첫 번째 경우 `return value;`가 먼저 실행됐는데도 `finally 실행`이 `결과: 15`보다 먼저 나옵니다. `return`은 돌려줄 값을 정해 두고, `finally`를 실행한 다음 메서드를 빠져나갑니다.
- 두 번째 경우 `catch` 안의 `return 0;`도 마찬가지로 `finally`를 거친 뒤에 끝납니다.
- 세 번째 경우 `ParseOrZero`에는 `OverflowException`을 받는 `catch`가 없습니다. 그래도 `finally`가 실행된 다음에 예외가 `Main`의 `catch`로 넘어갑니다.

`finally`는 "전투 종료 로그 남기기"처럼 성공과 실패에 상관없이 꼭 해야 하는 마무리에 씁니다. 실제 프로그램에서는 열어 둔 파일을 닫는 데 많이 씁니다. `finally` 없이 자원을 닫아 주는 `using`은 Chapter 21에서 다룹니다.

### 14-8 예외의 전파

예외가 난 메서드 안에 맞는 `catch`가 없으면 그 메서드는 즉시 끝나고, 예외는 그 메서드를 호출한 곳으로 넘어갑니다. 거기에도 `catch`가 없으면 또 그 위의 호출한 곳으로 넘어갑니다. 이렇게 예외가 호출 스택을 따라 위로 올라가는 것을 **전파**라고 합니다. `Main`까지 올라가도 잡히지 않으면 14-1처럼 프로그램이 멈춥니다.

`Main`이 `LoadGame`을 부르고, `LoadGame`이 `ParseLevel`을 부릅니다. 예외는 가장 안쪽의 `ParseLevel`에서 나고, `catch`는 `Main`에만 있습니다.

```csharp
using System;

class Program
{
    static int ParseLevel(string text)
    {
        Console.WriteLine("    ParseLevel 시작");
        int level = int.Parse(text);
        Console.WriteLine("    ParseLevel 끝");
        return level;
    }

    static void LoadGame(string data)
    {
        Console.WriteLine("  LoadGame 시작");
        int level = ParseLevel(data);
        Console.WriteLine($"  레벨 {level} 불러옴");
        Console.WriteLine("  LoadGame 끝");
    }

    static void Main()
    {
        Console.WriteLine("Main 시작");
        try
        {
            LoadGame("5");
            LoadGame("다섯");
            Console.WriteLine("모두 불러옴");
        }
        catch (FormatException ex)
        {
            Console.WriteLine("Main에서 잡음: " + ex.Message);
        }
        Console.WriteLine("Main 끝");
    }
}
```

**실행 결과**

```text
Main 시작
  LoadGame 시작
    ParseLevel 시작
    ParseLevel 끝
  레벨 5 불러옴
  LoadGame 끝
  LoadGame 시작
    ParseLevel 시작
Main에서 잡음: The input string '다섯' was not in a correct format.
Main 끝
```

`LoadGame("다섯")`을 부른 뒤에 일어난 일을 그림으로 보면 다음과 같습니다.

```text
Main        try { LoadGame("다섯"); ... }        catch (FormatException ex)  ← ④ 여기서 잡힘
              │ 호출                                    ▲
              ▼                                         │ ③ LoadGame도 catch가 없어 위로
LoadGame    int level = ParseLevel(data);  ─────────────┘
              │ 호출                                    ▲
              ▼                                         │ ② ParseLevel에 catch가 없어 위로
ParseLevel  int level = int.Parse(text);   ─────────────┘
              ① 예외 발생
```

- 첫 번째 호출 `LoadGame("5")`는 예외 없이 시작부터 끝까지 모두 출력됩니다.
- 두 번째 호출에서는 `ParseLevel 끝`, `레벨 ... 불러옴`, `LoadGame 끝`이 하나도 출력되지 않습니다. 예외가 지나간 메서드는 남은 줄을 실행하지 않고 그 자리에서 끝납니다.
- `Main`의 `try` 안에서도 `모두 불러옴`이 건너뛰어지고, `catch`가 실행된 뒤 `Main 끝`이 출력됩니다.

전파 덕분에 예외를 어디서 처리할지 고를 수 있습니다. `ParseLevel`은 문자열을 숫자로 바꾸는 일만 하고, 실패했을 때 "새 게임을 시작할지, 다시 불러올지"는 그 결정을 내릴 수 있는 `Main`이 정합니다. 예외는 **처리 방법을 아는 곳에서** 잡습니다.

### 14-9 `throw`

지금까지는 .NET이 던진 예외를 잡았습니다. 우리가 만든 메서드도 예외를 던질 수 있습니다. 메서드가 받은 값이나 객체의 상태 때문에 일을 할 수 없을 때 **`throw`** 문으로 예외 객체를 던집니다.

```text
throw new 예외타입("메시지");
```

- `new 예외타입("메시지")`는 Chapter 09의 `new`와 같이 예외 객체를 만듭니다. 생성자에 넘긴 문자열이 그 객체의 `Message`가 됩니다.
- `throw`가 실행되면 그 메서드는 그 자리에서 끝나고, 예외는 14-8처럼 호출한 쪽으로 전파됩니다. `throw` 아래 줄은 실행되지 않습니다.

`Player`의 레벨을 바꾸는 `SetLevel`은 1보다 작은 레벨을 받으면 일을 할 수 없습니다. 조용히 무시하거나 0을 그대로 저장하면 나중에 엉뚱한 곳에서 문제가 생깁니다. 그 자리에서 예외를 던지면 잘못 부른 쪽이 바로 알 수 있습니다.

```csharp
using System;

class Player
{
    public string Name { get; private set; }
    public int Level { get; private set; }
    public int Potions { get; private set; }

    public Player(string name)
    {
        Name = name;
        Level = 1;
        Potions = 1;
    }

    public void SetLevel(int level)
    {
        if (level < 1)
        {
            throw new ArgumentException("레벨은 1 이상이어야 합니다.");
        }
        Level = level;
    }

    public void UsePotion()
    {
        if (Potions == 0)
        {
            throw new InvalidOperationException("포션이 없습니다.");
        }
        Potions--;
        Console.WriteLine($"포션 사용, 남은 포션 {Potions}개");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("Kim");

        try
        {
            player.SetLevel(5);
            Console.WriteLine($"레벨 {player.Level}");
            player.SetLevel(0);
            Console.WriteLine($"레벨 {player.Level}");
        }
        catch (ArgumentException ex)
        {
            Console.WriteLine("설정 실패: " + ex.Message);
        }
        Console.WriteLine($"현재 레벨 {player.Level}");

        try
        {
            player.UsePotion();
            player.UsePotion();
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine("사용 실패: " + ex.Message);
        }
    }
}
```

**실행 결과**

```text
레벨 5
설정 실패: 레벨은 1 이상이어야 합니다.
현재 레벨 5
포션 사용, 남은 포션 0개
사용 실패: 포션이 없습니다.
```

- `SetLevel(0)`에서 `throw`가 실행되어 `Level = level;`은 실행되지 않습니다. 그래서 레벨은 5 그대로입니다.
- `Main`의 `catch (ArgumentException ex)`가 받은 `ex.Message`는 `throw`할 때 생성자에 넘긴 문장입니다.
- 포션이 1개라서 두 번째 `UsePotion()`에서 `InvalidOperationException`이 납니다. 인자는 없지만 객체의 상태 때문에 할 수 없는 일이기 때문입니다.

어떤 예외를 던질지는 "무엇이 잘못됐는가"로 고릅니다. .NET에 이미 있는 예외 타입 가운데 자주 쓰는 것은 다음과 같습니다.

| 상황 | 예외 타입 | 예 |
|---|---|---|
| 인자 값이 규칙에 맞지 않음 | `ArgumentException` | 이름이 빈 문자열, 레벨 0 |
| 인자 값이 허용 범위 밖 | `ArgumentOutOfRangeException` | 슬롯 번호 7인데 슬롯은 1\~5 |
| 인자는 괜찮지만 지금 상태에서는 할 수 없음 | `InvalidOperationException` | 포션 0개인데 사용, 죽은 몬스터 공격 |

`ArgumentOutOfRangeException`은 `ArgumentException`의 파생 클래스이므로 `catch (ArgumentException)`으로도 잡힙니다. 이 예외는 `new ArgumentOutOfRangeException("slot", "슬롯 번호는 1~5입니다.")`처럼 첫 번째 인자로 매개변수 이름을 받고, `Message`는 `슬롯 번호는 1~5입니다. (Parameter 'slot')`처럼 끝에 매개변수 이름이 붙습니다.

모든 경로가 `throw`로 끝나는 메서드는 그 경로에 `return`이 없어도 됩니다. `throw`를 만나면 메서드가 값을 돌려주지 않고 끝나기 때문입니다.

### 14-10 다시 던지기 `throw;`

예외를 잡은 곳에서 처리를 끝내지 못할 때가 있습니다. 중간 메서드에서 "어디서 실패했는지" 기록만 남기고, 실제 처리는 호출한 쪽에 맡기고 싶을 때입니다. 이때 `catch` 블록 안에서 **`throw;`**라고 쓰면 잡은 예외를 그대로 다시 던집니다.

```csharp
using System;

class Program
{
    static int LoadLevel(string text)
    {
        try
        {
            return int.Parse(text);
        }
        catch (FormatException)
        {
            Console.WriteLine($"[로그] 레벨 읽기 실패: \"{text}\"");
            throw;
        }
    }

    static void Main()
    {
        try
        {
            int level = LoadLevel("abc");
            Console.WriteLine("레벨: " + level);
        }
        catch (FormatException ex)
        {
            Console.WriteLine("세이브가 손상되어 새 게임을 시작합니다.");
            Console.WriteLine("원인: " + ex.Message);
        }
    }
}
```

**실행 결과**

```text
[로그] 레벨 읽기 실패: "abc"
세이브가 손상되어 새 게임을 시작합니다.
원인: The input string 'abc' was not in a correct format.
```

- `LoadLevel`의 `catch`가 먼저 실행되어 로그 한 줄을 남깁니다.
- `throw;`가 같은 예외 객체를 다시 던지므로 예외는 `Main`으로 전파됩니다. `Main`의 `catch`가 받은 `ex.Message`는 처음 `int.Parse`가 만든 메시지 그대로입니다.
- `throw;`를 지우면 `catch`를 지난 뒤 돌려줄 값이 없으므로 `error CS0161: 'Program.LoadLevel(string)': 코드 경로 중 일부만 값을 반환합니다.`라는 빌드 오류가 납니다. 이 `catch`에서는 레벨 값을 정할 수 없으니 예외를 다시 던지는 것이 맞습니다.

`throw;`는 `catch` 블록 안에서만 쓸 수 있습니다. 비슷해 보이는 `throw ex;`도 같은 객체를 던지지만, 호출 스택이 `throw ex;`가 있는 줄부터 다시 기록됩니다. 처음 예외가 난 `int.Parse` 줄의 위치가 사라지므로 다시 던질 때는 `throw;`를 씁니다.

### 14-11 사용자 정의 예외

.NET에 있는 예외 타입으로 게임의 규칙을 다 표현하기는 어렵습니다. "골드가 부족하다"는 `InvalidOperationException`으로도 던질 수 있지만, 그러면 `catch`에서 골드 부족과 다른 상태 오류를 구별할 수 없고 "얼마나 부족한지" 같은 정보도 담을 수 없습니다.

`Exception`을 상속한 클래스를 만들면 나만의 예외 타입이 됩니다. 이것을 **사용자 정의 예외**라고 합니다.

- 이름은 `NotEnoughGoldException`처럼 `Exception`으로 끝냅니다.
- 생성자에서 Chapter 12의 `: base(메시지)`로 기반 클래스 `Exception`의 생성자에 메시지를 넘깁니다. 그러면 그 문자열이 `Message`가 됩니다.
- 예외와 함께 전할 정보는 프로퍼티로 추가합니다.

```csharp
using System;

class NotEnoughGoldException : Exception
{
    public int Needed { get; private set; }

    public NotEnoughGoldException(int needed)
        : base($"골드가 {needed} 부족합니다.")
    {
        Needed = needed;
    }
}

class Player
{
    public int Gold { get; private set; }

    public Player(int gold)
    {
        Gold = gold;
    }

    public void Buy(string item, int price)
    {
        if (Gold < price)
        {
            throw new NotEnoughGoldException(price - Gold);
        }
        Gold -= price;
        Console.WriteLine($"{item} 구매, 남은 골드 {Gold}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player(100);

        try
        {
            player.Buy("포션", 30);
            player.Buy("검", 300);
            player.Buy("방패", 50);
        }
        catch (NotEnoughGoldException ex)
        {
            Console.WriteLine(ex.Message);
            Console.WriteLine($"사냥으로 {ex.Needed}골드를 더 모으세요.");
        }
    }
}
```

**실행 결과**

```text
포션 구매, 남은 골드 70
골드가 230 부족합니다.
사냥으로 230골드를 더 모으세요.
```

- 골드 70으로 300짜리 검을 사려 하자 `Buy`가 `NotEnoughGoldException`을 던집니다. 부족한 양 230이 생성자로 전달됩니다.
- `catch (NotEnoughGoldException ex)`는 이 타입만 정확히 골라 잡습니다. `ex.Message`는 `base(...)`로 넘긴 문장이고, `ex.Needed`는 직접 만든 프로퍼티입니다.
- 검 구매에서 예외가 났으므로 그 아래의 `방패` 구매는 실행되지 않습니다.

사용자 정의 예외도 `Exception`의 파생 클래스이므로 `catch (Exception)`에 잡힙니다. 다른 `catch`와 함께 쓸 때는 14-5의 규칙대로 사용자 정의 예외의 `catch`를 위에 둡니다.

### 14-12 입력을 다시 받는 반복

사용자가 잘못 입력했을 때 프로그램을 끝내지 않고 다시 묻는 것이 보통입니다. Chapter 06의 `while (true)` 반복 안에 `try-catch`를 넣고, 실패하면 `continue`로 처음부터 다시 묻습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int count;
        while (true)
        {
            Console.Write("포션 구매 수량(1~10): ");
            string text = Console.ReadLine();
            try
            {
                count = int.Parse(text);
            }
            catch (FormatException)
            {
                Console.WriteLine("숫자를 입력하세요.");
                continue;
            }
            catch (OverflowException)
            {
                Console.WriteLine("수가 너무 큽니다.");
                continue;
            }

            if (count < 1 || count > 10)
            {
                Console.WriteLine("1에서 10 사이로 입력하세요.");
                continue;
            }
            break;
        }
        Console.WriteLine($"포션 {count}개를 샀습니다.");
    }
}
```

**실행 결과** (입력: abc, 0, 3)

```text
포션 구매 수량(1~10): abc
숫자를 입력하세요.
포션 구매 수량(1~10): 0
1에서 10 사이로 입력하세요.
포션 구매 수량(1~10): 3
포션 3개를 샀습니다.
```

- `abc`는 `FormatException`이라 `catch`에서 `continue`로 반복의 처음으로 돌아갑니다.
- `0`은 숫자로는 바뀌지만 범위 밖입니다. 범위는 예외가 아니라 `if`로 검사합니다.
- `3`은 두 검사를 모두 통과해 `break`로 반복을 빠져나갑니다.
- `count`를 `while` 앞에서 선언했으므로 반복이 끝난 뒤에도 쓸 수 있습니다.

같은 일을 Chapter 08의 `int.TryParse`로 하면 `try-catch` 없이 `if` 하나로 됩니다. `TryParse`는 변환에 실패해도 예외를 던지지 않고 `false`를 돌려주며, 숫자가 아닌 경우와 범위를 넘는 경우를 모두 `false`로 알려 줍니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int count;
        while (true)
        {
            Console.Write("포션 구매 수량(1~10): ");
            string text = Console.ReadLine();
            if (!int.TryParse(text, out count))
            {
                Console.WriteLine("숫자를 입력하세요.");
                continue;
            }

            if (count < 1 || count > 10)
            {
                Console.WriteLine("1에서 10 사이로 입력하세요.");
                continue;
            }
            break;
        }
        Console.WriteLine($"포션 {count}개를 샀습니다.");
    }
}
```

같은 입력 `abc`, `0`, `3`을 넣으면 실행 결과도 위와 똑같습니다.

- 코드는 더 짧습니다. `catch` 두 개가 `if` 하나로 바뀌었습니다.
- `99999999999`를 넣어도 `TryParse`가 `false`를 돌려주므로 `숫자를 입력하세요.`가 나옵니다.

### 14-13 검사할까 잡을까

같은 문제를 미리 `if`나 `TryParse`로 검사할 수도 있고, 일단 실행한 뒤 `catch`로 잡을 수도 있습니다. 두 방법으로 같은 문자열들을 변환해 봅니다.

```csharp
using System;

class Program
{
    static int ParseWithCatch(string text)
    {
        try
        {
            return int.Parse(text);
        }
        catch (FormatException)
        {
            return -1;
        }
        catch (OverflowException)
        {
            return -1;
        }
    }

    static int ParseWithTryParse(string text)
    {
        int value;
        if (int.TryParse(text, out value))
        {
            return value;
        }
        return -1;
    }

    static void Main()
    {
        string[] inputs = { "42", "abc", "99999999999" };
        foreach (string text in inputs)
        {
            Console.WriteLine($"{text}: catch {ParseWithCatch(text)}, TryParse {ParseWithTryParse(text)}");
        }
    }
}
```

**실행 결과**

```text
42: catch 42, TryParse 42
abc: catch -1, TryParse -1
99999999999: catch -1, TryParse -1
```

- 두 메서드의 결과는 같습니다.
- `ParseWithCatch`는 어떤 예외가 날 수 있는지 모두 알고 `catch`를 빠짐없이 적어야 합니다. 하나라도 빠뜨리면 프로그램이 멈춥니다.
- `ParseWithTryParse`는 성공과 실패를 `bool`로 받으므로 `if` 하나로 끝납니다. 예외 객체를 만들고 호출 스택을 기록하는 일도 없어서 더 빠릅니다.

사용자가 숫자 대신 글자를 넣는 일은 "예외적인" 일이 아니라 늘 일어나는 일입니다. 이렇게 미리 알 수 있고 자주 생기는 실패는 검사로 처리합니다. `try-catch`는 미리 검사할 수 없는 실패에 씁니다. 파일이 있는지 확인한 직후에 다른 프로그램이 파일을 지울 수도 있고, 네트워크는 검사한 순간과 쓰는 순간의 상태가 다를 수 있습니다. 파일을 다룰 때 나는 예외는 Chapter 15에서 다룹니다.

| 방법 | 쓰는 곳 | 예 |
|---|---|---|
| `if`, `TryParse`로 미리 검사 | 미리 확인할 수 있고 자주 생기는 잘못된 입력 | 숫자가 아닌 입력, 범위 밖 수량, `null` 확인, 배열 길이 확인 |
| `try-catch`로 잡기 | 미리 막을 수 없는 실패 | 파일 읽기 실패, 네트워크 끊김, 다른 사람이 만든 메서드가 던지는 예외 |
| `throw`로 던지기 | 내 메서드를 호출한 쪽이 규칙을 어겼거나 지금 할 수 없는 일을 요청함 | `SetLevel(0)`, 포션 0개인데 사용, 골드 부족 |

`NullReferenceException`과 `IndexOutOfRangeException`은 표의 첫 줄에 해당합니다. `if (player != null)`, `if (i < arr.Length)`처럼 미리 검사하거나 코드를 고칠 문제이고, `catch`로 잡을 문제가 아닙니다.

## 연습문제

모든 정답 프로그램에서 `Console.ReadLine()` 줄에 나오는 초록 물결선 경고(CS8600, CS8604)는 그대로 둡니다.

### 쉬움

#### 1. 형식 오류 잡기

`골드 입력: `을 출력하고 문자열을 입력받아 정수로 바꾸세요. 성공하면 `골드 N을 받았습니다.`를 출력하고, `FormatException`이 나면 `숫자가 아닙니다.`와 `이유: `에 이어 예외 메시지를 출력하세요.

**입력 예**

```text
abc
```

**출력 예**

```text
골드 입력: abc
숫자가 아닙니다.
이유: The input string 'abc' was not in a correct format.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("골드 입력: ");
        string text = Console.ReadLine();
        try
        {
            int gold = int.Parse(text);
            Console.WriteLine($"골드 {gold}을 받았습니다.");
        }
        catch (FormatException ex)
        {
            Console.WriteLine("숫자가 아닙니다.");
            Console.WriteLine("이유: " + ex.Message);
        }
    }
}
```

`int.Parse`가 실패하면 아래의 출력 줄을 건너뛰고 `catch`로 갑니다. `ex.Message`에 .NET이 만든 메시지가 들어 있습니다. `250`을 넣으면 `골드 250을 받았습니다.`가 나옵니다.

</details>

#### 2. 0으로 나누기

처치한 몬스터 수와 전투 횟수를 입력받아 전투당 처치 수(정수 나눗셈)를 출력하세요. 전투 횟수가 0이면 `DivideByZeroException`을 잡아 `전투 횟수는 0일 수 없습니다.`를 출력하세요. 입력은 정수만 넣습니다.

**입력 예**

```text
12
0
```

**출력 예**

```text
처치한 몬스터 수: 12
전투 횟수: 0
전투 횟수는 0일 수 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("처치한 몬스터 수: ");
        int kills = int.Parse(Console.ReadLine());
        Console.Write("전투 횟수: ");
        int battles = int.Parse(Console.ReadLine());

        try
        {
            Console.WriteLine($"전투당 {kills / battles}마리");
        }
        catch (DivideByZeroException)
        {
            Console.WriteLine("전투 횟수는 0일 수 없습니다.");
        }
    }
}
```

예외가 날 수 있는 줄은 나눗셈이 있는 줄이므로 그 줄을 `try`에 넣습니다. `12`와 `4`를 넣으면 `전투당 3마리`가 나옵니다.

</details>

#### 3. 실행 순서 예상하기

다음 프로그램의 출력을 예상해 적으세요.

```csharp
using System;

class Program
{
    static void Attack(int defense)
    {
        try
        {
            Console.WriteLine("A");
            int damage = 100 / defense;
            Console.WriteLine("B " + damage);
        }
        finally
        {
            Console.WriteLine("C");
        }
        Console.WriteLine("D");
    }

    static void Main()
    {
        try
        {
            Attack(5);
            Attack(0);
            Console.WriteLine("E");
        }
        catch (DivideByZeroException)
        {
            Console.WriteLine("F");
        }
        Console.WriteLine("G");
    }
}
```

**입력 예**

없음

<details><summary>정답</summary>

```text
A
B 20
C
D
A
C
F
G
```

- `Attack(5)`는 예외 없이 `A`, `B 20`, `C`, `D`를 출력합니다. `finally`는 성공해도 실행됩니다.
- `Attack(0)`은 `100 / 0`에서 `DivideByZeroException`이 납니다. `B`를 건너뛰고, `Attack`에 `catch`가 없지만 `finally`의 `C`는 출력됩니다.
- 예외가 `Main`으로 전파되므로 `D`와 `E`는 출력되지 않고 `F`, 그다음 `G`가 출력됩니다.

</details>

#### 4. 음수 HP 막기

`Player` 클래스의 `Hp` 프로퍼티 `set` 접근자에서 0보다 작은 값이 들어오면 `ArgumentException("HP는 0 이상이어야 합니다.")`를 던지세요. `Main`에서 HP를 입력받아 대입하고, 예외를 잡아 `오류: `와 메시지를 출력하세요.

**입력 예**

```text
-10
```

**출력 예**

```text
HP 입력: -10
오류: HP는 0 이상이어야 합니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int hp;

    public int Hp
    {
        get { return hp; }
        set
        {
            if (value < 0)
            {
                throw new ArgumentException("HP는 0 이상이어야 합니다.");
            }
            hp = value;
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        Console.Write("HP 입력: ");
        int input = int.Parse(Console.ReadLine());

        try
        {
            player.Hp = input;
            Console.WriteLine($"HP가 {player.Hp}이 되었습니다.");
        }
        catch (ArgumentException ex)
        {
            Console.WriteLine("오류: " + ex.Message);
        }
    }
}
```

`throw`가 실행되면 `hp = value;`는 실행되지 않으므로 HP는 0 그대로입니다. `80`을 넣으면 `HP가 80이 되었습니다.`가 나옵니다.

</details>

#### 5. `catch` 순서 고치기

다음 프로그램은 빌드되지 않습니다. 나오는 오류 코드를 적고, 실행되도록 고치세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨 입력: ");
        string text = Console.ReadLine();
        try
        {
            int level = int.Parse(text);
            Console.WriteLine($"레벨 {level}");
        }
        catch (Exception ex)
        {
            Console.WriteLine("알 수 없는 오류: " + ex.Message);
        }
        catch (FormatException)
        {
            Console.WriteLine("숫자가 아닙니다.");
        }
    }
}
```

**입력 예**

```text
abc
```

**출력 예**

```text
레벨 입력: abc
숫자가 아닙니다.
```

<details><summary>정답</summary>

```text
Program.cs(18,16): error CS0160: 이전의 catch 절에서 이 형식이나 상위 형식('Exception')의 예외를 모두 catch합니다.
```

`FormatException`은 `Exception`의 파생 클래스라서 앞의 `catch (Exception ex)`가 먼저 잡아 갑니다. 구체적인 타입을 위로 올립니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("레벨 입력: ");
        string text = Console.ReadLine();
        try
        {
            int level = int.Parse(text);
            Console.WriteLine($"레벨 {level}");
        }
        catch (FormatException)
        {
            Console.WriteLine("숫자가 아닙니다.");
        }
        catch (Exception ex)
        {
            Console.WriteLine("알 수 없는 오류: " + ex.Message);
        }
    }
}
```

`99999999999`를 넣으면 `FormatException`이 아니므로 아래의 `catch (Exception ex)`가 받아 `알 수 없는 오류: Value was either too large or too small for an Int32.`를 출력합니다.

</details>

### 보통

#### 6. 안전한 나눗셈 계산기

`끝`을 입력할 때까지 두 정수를 입력받아 몫과 나머지를 출력하는 계산기를 만드세요. 첫 번째 수에서 `끝`을 받으면 `계산기를 끝냅니다.`를 출력하고 끝냅니다. 숫자가 아니면 `숫자를 입력하세요.`, `int` 범위를 넘으면 `수가 너무 큽니다.`, 0으로 나누면 `0으로 나눌 수 없습니다.`를 출력하고 다음 계산으로 넘어갑니다.

**입력 예**

```text
10
3
8
0
abc
99999999999
끝
```

**출력 예**

```text
나눌 수(끝 입력 시 종료): 10
나누는 수: 3
10 / 3 = 3 나머지 1
나눌 수(끝 입력 시 종료): 8
나누는 수: 0
0으로 나눌 수 없습니다.
나눌 수(끝 입력 시 종료): abc
숫자를 입력하세요.
나눌 수(끝 입력 시 종료): 99999999999
수가 너무 큽니다.
나눌 수(끝 입력 시 종료): 끝
계산기를 끝냅니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        while (true)
        {
            Console.Write("나눌 수(끝 입력 시 종료): ");
            string first = Console.ReadLine();
            if (first == "끝")
            {
                break;
            }

            try
            {
                int a = int.Parse(first);
                Console.Write("나누는 수: ");
                int b = int.Parse(Console.ReadLine());
                Console.WriteLine($"{a} / {b} = {a / b} 나머지 {a % b}");
            }
            catch (FormatException)
            {
                Console.WriteLine("숫자를 입력하세요.");
            }
            catch (OverflowException)
            {
                Console.WriteLine("수가 너무 큽니다.");
            }
            catch (DivideByZeroException)
            {
                Console.WriteLine("0으로 나눌 수 없습니다.");
            }
        }
        Console.WriteLine("계산기를 끝냅니다.");
    }
}
```

`try-catch`가 `while` 안에 있으므로 예외가 나도 반복은 계속됩니다. 첫 번째 수에서 예외가 나면 `나누는 수:`를 묻지 않고 바로 다음 계산으로 갑니다. `끝`은 `int.Parse`에 넘기기 전에 검사합니다.

</details>

#### 7. 횟수 제한이 있는 입력

`static int ReadInt(string prompt, int maxTries)` 메서드를 만드세요. `prompt`를 출력하고 입력받아 `int.TryParse`로 변환합니다. 성공하면 그 값을 반환하고, 실패하면 `숫자가 아닙니다. (실패 횟수/maxTries)`를 출력하고 다시 묻습니다. `maxTries`번 모두 실패하면 `InvalidOperationException("입력을 N번 잘못해 취소합니다.")`를 던집니다. `Main`은 `ReadInt("시작 레벨: ", 3)`을 부르고, 예외를 잡으면 메시지를 출력한 뒤 레벨을 1로 정합니다. 마지막에 `레벨 N로 시작합니다.`를 출력합니다.

**입력 예**

```text
a
b
c
```

**출력 예**

```text
시작 레벨: a
숫자가 아닙니다. (1/3)
시작 레벨: b
숫자가 아닙니다. (2/3)
시작 레벨: c
숫자가 아닙니다. (3/3)
입력을 3번 잘못해 취소합니다.
레벨 1로 시작합니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int ReadInt(string prompt, int maxTries)
    {
        for (int tries = 1; tries <= maxTries; tries++)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            int value;
            if (int.TryParse(text, out value))
            {
                return value;
            }
            Console.WriteLine($"숫자가 아닙니다. ({tries}/{maxTries})");
        }
        throw new InvalidOperationException($"입력을 {maxTries}번 잘못해 취소합니다.");
    }

    static void Main()
    {
        int level;
        try
        {
            level = ReadInt("시작 레벨: ", 3);
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine(ex.Message);
            level = 1;
        }
        Console.WriteLine($"레벨 {level}로 시작합니다.");
    }
}
```

- 잘못된 입력은 `TryParse`로 검사하고, "횟수를 다 써서 값을 돌려줄 수 없다"는 상황만 `throw`로 알립니다.
- 반복이 끝난 뒤의 경로는 `throw`로 끝나므로 `return`이 없어도 빌드됩니다.
- `x`, `7`을 넣으면 한 번 실패한 뒤 `레벨 7로 시작합니다.`가 나옵니다.

</details>

#### 8. 인벤토리에서 빼기

칸이 3개인 `Inventory` 클래스를 만드세요. `Add(string name)`은 칸이 가득 차 있으면 `InvalidOperationException("인벤토리가 가득 찼습니다.")`를 던지고, 아니면 넣은 뒤 `이름 넣음`을 출력합니다. `Remove(string name)`은 그 아이템이 없으면 `InvalidOperationException("이름이(가) 인벤토리에 없습니다.")`를 던지고, 있으면 뒤의 아이템을 한 칸씩 앞으로 당긴 뒤 `이름 뺌`을 출력합니다. `Print()`는 `인벤토리:` 뒤에 남은 아이템을 한 칸씩 띄워 출력합니다. `Main`에서 `"+포션", "+검", "+방패", "+열쇠", "-검", "-검"`을 차례로 처리하세요. `+`로 시작하면 넣고 `-`로 시작하면 뺍니다. 실패하면 `실패: `와 메시지를 출력하고, 모두 처리한 뒤 `Print()`를 부르세요.

**입력 예**

없음

**출력 예**

```text
포션 넣음
검 넣음
방패 넣음
실패: 인벤토리가 가득 찼습니다.
검 뺌
실패: 검이(가) 인벤토리에 없습니다.
인벤토리: 포션 방패
```

<details><summary>정답</summary>

```csharp
using System;

class Inventory
{
    private string[] items = new string[3];
    private int count = 0;

    public void Add(string name)
    {
        if (count == items.Length)
        {
            throw new InvalidOperationException("인벤토리가 가득 찼습니다.");
        }
        items[count] = name;
        count++;
        Console.WriteLine(name + " 넣음");
    }

    public void Remove(string name)
    {
        int index = -1;
        for (int i = 0; i < count; i++)
        {
            if (items[i] == name)
            {
                index = i;
                break;
            }
        }
        if (index == -1)
        {
            throw new InvalidOperationException(name + "이(가) 인벤토리에 없습니다.");
        }

        for (int i = index; i < count - 1; i++)
        {
            items[i] = items[i + 1];
        }
        count--;
        items[count] = "";
        Console.WriteLine(name + " 뺌");
    }

    public void Print()
    {
        Console.Write("인벤토리:");
        for (int i = 0; i < count; i++)
        {
            Console.Write(" " + items[i]);
        }
        Console.WriteLine();
    }
}

class Program
{
    static void Main()
    {
        Inventory inventory = new Inventory();
        string[] actions = { "+포션", "+검", "+방패", "+열쇠", "-검", "-검" };

        foreach (string action in actions)
        {
            string name = action.Substring(1);
            try
            {
                if (action[0] == '+')
                {
                    inventory.Add(name);
                }
                else
                {
                    inventory.Remove(name);
                }
            }
            catch (InvalidOperationException ex)
            {
                Console.WriteLine("실패: " + ex.Message);
            }
        }
        inventory.Print();
    }
}
```

- 가득 찬 인벤토리에 넣기, 없는 아이템 빼기는 인자 값보다 인벤토리의 현재 상태 때문에 할 수 없는 일이므로 `InvalidOperationException`을 씁니다.
- `try-catch`가 `foreach` 안에 있어서 한 동작이 실패해도 다음 동작을 이어서 처리합니다.

</details>

### 어려움

#### 9. 상점 구매 처리

골드 150을 가진 `Player`가 상점에서 번호로 물건을 삽니다. 상품은 포션(30골드, 재고 2), 검(120골드, 재고 1), 방패(80골드, 재고 0)입니다. 다음 규칙을 지키세요.

- 사용자 정의 예외 `NotEnoughGoldException`과 `OutOfStockException`을 만듭니다. `NotEnoughGoldException`은 부족한 골드를 `Needed` 프로퍼티에 담고 메시지는 `골드가 N 부족합니다.`입니다. `OutOfStockException`의 메시지는 `이름의 재고가 없습니다.`입니다.
- `Shop.Buy(Player player, int number)`는 번호가 1\~3이 아니면 `ArgumentOutOfRangeException`, 재고가 0이면 `OutOfStockException`, 골드가 모자라면 `NotEnoughGoldException`을 던집니다. 성공하면 골드와 재고를 줄이고 `이름 구매, 남은 골드 N`을 출력합니다.
- `Main`은 `0`을 입력할 때까지 번호를 입력받습니다. 숫자가 아니면 `TryParse`로 걸러 `번호를 숫자로 입력하세요.`를 출력합니다. 잘못된 번호는 `없는 상품 번호입니다.`, 재고 없음은 메시지, 골드 부족은 메시지와 `N골드를 더 모으세요.`를 한 줄에 출력합니다. `0`을 받으면 `상점을 나갑니다. 골드 N`을 출력하고 끝냅니다.

**입력 예**

```text
1
4
3
abc
2
1
0
```

**출력 예**

```text
상품 번호(1 포션, 2 검, 3 방패, 0 종료): 1
포션 구매, 남은 골드 120
상품 번호(1 포션, 2 검, 3 방패, 0 종료): 4
없는 상품 번호입니다.
상품 번호(1 포션, 2 검, 3 방패, 0 종료): 3
방패의 재고가 없습니다.
상품 번호(1 포션, 2 검, 3 방패, 0 종료): abc
번호를 숫자로 입력하세요.
상품 번호(1 포션, 2 검, 3 방패, 0 종료): 2
검 구매, 남은 골드 0
상품 번호(1 포션, 2 검, 3 방패, 0 종료): 1
골드가 30 부족합니다. 30골드를 더 모으세요.
상품 번호(1 포션, 2 검, 3 방패, 0 종료): 0
상점을 나갑니다. 골드 0
```

<details><summary>정답</summary>

```csharp
using System;

class NotEnoughGoldException : Exception
{
    public int Needed { get; private set; }

    public NotEnoughGoldException(int needed)
        : base($"골드가 {needed} 부족합니다.")
    {
        Needed = needed;
    }
}

class OutOfStockException : Exception
{
    public OutOfStockException(string item)
        : base($"{item}의 재고가 없습니다.")
    {
    }
}

class Player
{
    public int Gold { get; private set; }

    public Player(int gold)
    {
        Gold = gold;
    }

    public void Pay(int amount)
    {
        Gold -= amount;
    }
}

class Shop
{
    private string[] names = { "포션", "검", "방패" };
    private int[] prices = { 30, 120, 80 };
    private int[] stocks = { 2, 1, 0 };

    public void Buy(Player player, int number)
    {
        if (number < 1 || number > names.Length)
        {
            throw new ArgumentOutOfRangeException("number");
        }

        int i = number - 1;
        if (stocks[i] == 0)
        {
            throw new OutOfStockException(names[i]);
        }
        if (player.Gold < prices[i])
        {
            throw new NotEnoughGoldException(prices[i] - player.Gold);
        }

        player.Pay(prices[i]);
        stocks[i]--;
        Console.WriteLine($"{names[i]} 구매, 남은 골드 {player.Gold}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player(150);
        Shop shop = new Shop();

        while (true)
        {
            Console.Write("상품 번호(1 포션, 2 검, 3 방패, 0 종료): ");
            string text = Console.ReadLine();
            int number;
            if (!int.TryParse(text, out number))
            {
                Console.WriteLine("번호를 숫자로 입력하세요.");
                continue;
            }
            if (number == 0)
            {
                break;
            }

            try
            {
                shop.Buy(player, number);
            }
            catch (ArgumentOutOfRangeException)
            {
                Console.WriteLine("없는 상품 번호입니다.");
            }
            catch (OutOfStockException ex)
            {
                Console.WriteLine(ex.Message);
            }
            catch (NotEnoughGoldException ex)
            {
                Console.WriteLine($"{ex.Message} {ex.Needed}골드를 더 모으세요.");
            }
        }
        Console.WriteLine($"상점을 나갑니다. 골드 {player.Gold}");
    }
}
```

- 입력이 숫자인지는 사용자가 자주 틀리는 일이라 `TryParse`로 검사하고, 구매 규칙 위반은 `Buy`가 던지는 예외로 알립니다.
- `Buy`는 검사를 모두 통과한 뒤에만 골드와 재고를 바꿉니다. 예외가 나면 아무것도 바뀌지 않습니다.
- 세 예외는 서로 상속 관계가 없으므로 `catch` 순서는 상관없습니다.

</details>

#### 10. 세이브 문자열 검증기

세이브 한 줄은 `Kim,5,120`처럼 `이름,레벨,골드` 모양입니다. `Exception`을 상속한 `SaveDataException`을 만들고, `static Player ParseSave(string line)`이 줄을 검사해 `Player` 객체를 돌려주게 하세요. 문제가 있으면 다음 메시지로 `SaveDataException`을 던집니다.

| 문제 | 메시지 |
|---|---|
| 항목 수가 3이 아님 | `항목이 N개입니다. 이름,레벨,골드 3개가 필요합니다.` |
| 이름이 비어 있음 | `이름이 비어 있습니다.` |
| 레벨이 숫자가 아님 | `레벨 '값'은(는) 숫자가 아닙니다.` |
| 레벨이 1\~99가 아님 | `레벨 N은(는) 1에서 99 사이가 아닙니다.` |
| 골드가 숫자가 아님 | `골드 '값'은(는) 숫자가 아닙니다.` |
| 골드가 음수 | `골드 N은(는) 음수입니다.` |

`Main`은 `끝`을 입력할 때까지 한 줄씩 읽어 정상이면 `[정상] 이름, 레벨 N, 골드 N`, 오류면 `[오류] 원래 줄 : 메시지`를 출력합니다.

**입력 예**

```text
Kim,5,120
Lee,abc,50
Park,3
,7,10
Choi,100,10
Jung,8,-5
끝
```

**출력 예**

```text
Kim,5,120
[정상] Kim, 레벨 5, 골드 120
Lee,abc,50
[오류] Lee,abc,50 : 레벨 'abc'은(는) 숫자가 아닙니다.
Park,3
[오류] Park,3 : 항목이 2개입니다. 이름,레벨,골드 3개가 필요합니다.
,7,10
[오류] ,7,10 : 이름이 비어 있습니다.
Choi,100,10
[오류] Choi,100,10 : 레벨 100은(는) 1에서 99 사이가 아닙니다.
Jung,8,-5
[오류] Jung,8,-5 : 골드 -5은(는) 음수입니다.
끝
```

<details><summary>정답</summary>

```csharp
using System;

class SaveDataException : Exception
{
    public SaveDataException(string message)
        : base(message)
    {
    }
}

class Player
{
    public string Name { get; private set; }
    public int Level { get; private set; }
    public int Gold { get; private set; }

    public Player(string name, int level, int gold)
    {
        Name = name;
        Level = level;
        Gold = gold;
    }
}

class Program
{
    static Player ParseSave(string line)
    {
        string[] parts = line.Split(',');
        if (parts.Length != 3)
        {
            throw new SaveDataException($"항목이 {parts.Length}개입니다. 이름,레벨,골드 3개가 필요합니다.");
        }

        string name = parts[0].Trim();
        if (name.Length == 0)
        {
            throw new SaveDataException("이름이 비어 있습니다.");
        }

        int level;
        if (!int.TryParse(parts[1], out level))
        {
            throw new SaveDataException($"레벨 '{parts[1]}'은(는) 숫자가 아닙니다.");
        }
        if (level < 1 || level > 99)
        {
            throw new SaveDataException($"레벨 {level}은(는) 1에서 99 사이가 아닙니다.");
        }

        int gold;
        if (!int.TryParse(parts[2], out gold))
        {
            throw new SaveDataException($"골드 '{parts[2]}'은(는) 숫자가 아닙니다.");
        }
        if (gold < 0)
        {
            throw new SaveDataException($"골드 {gold}은(는) 음수입니다.");
        }

        return new Player(name, level, gold);
    }

    static void Main()
    {
        while (true)
        {
            string line = Console.ReadLine();
            if (line == "끝")
            {
                break;
            }

            try
            {
                Player player = ParseSave(line);
                Console.WriteLine($"[정상] {player.Name}, 레벨 {player.Level}, 골드 {player.Gold}");
            }
            catch (SaveDataException ex)
            {
                Console.WriteLine($"[오류] {line} : {ex.Message}");
            }
        }
    }
}
```

- `ParseSave` 안에서는 `TryParse`와 `if`로 모든 경우를 검사하고, 문제를 찾으면 원인을 담은 메시지로 `SaveDataException`을 던집니다. 그래서 `Main`은 `catch` 하나로 모든 세이브 오류를 처리합니다.
- 검사 순서가 메시지를 정합니다. `Park,3`은 항목 수 검사에서 먼저 걸리므로 레벨이나 골드는 보지 않습니다.
- `ParseSave`가 예외를 던지면 `Player`가 만들어지지 않으므로 잘못된 값을 가진 객체가 생길 일이 없습니다.

</details>

---

[<< 이전 문서](./30-struct-value-type.md) / [다음 문서 >>](./15-file-io.md)

[상위 문서로 돌아가기](./README.md)

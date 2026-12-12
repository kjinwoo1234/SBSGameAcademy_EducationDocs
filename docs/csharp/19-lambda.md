# Chapter 19 람다

## 학습 목표

- 람다 식의 여러 모양을 읽고 쓸 수 있다.
- `Func`과 `Action` 변수에 람다를 담아 호출할 수 있다.
- 메서드의 매개변수로 동작을 넘길 수 있다.
- 람다가 바깥 변수를 캡처한다는 것을 실행 결과로 설명할 수 있다.
- 람다로 배열과 리스트를 정렬하고 조건에 맞는 요소를 찾을 수 있다.
- 식 본문 멤버를 읽고 쓸 수 있다.

## 본문

### 22-1 동작을 값처럼 넘기고 싶을 때

정수 배열에서 조건에 맞는 값이 몇 개인지 세는 메서드를 만듭니다. 짝수의 개수, 60 이상인 값의 개수, 음수의 개수를 각각 세려면 지금까지 배운 방법으로는 메서드가 세 개 필요합니다.

```csharp
using System;

class Program
{
    static int CountEven(int[] arr)
    {
        int count = 0;
        foreach (int x in arr)
        {
            if (x % 2 == 0)
            {
                count++;
            }
        }
        return count;
    }

    static int CountOver60(int[] arr)
    {
        int count = 0;
        foreach (int x in arr)
        {
            if (x >= 60)
            {
                count++;
            }
        }
        return count;
    }

    static int CountNegative(int[] arr)
    {
        int count = 0;
        foreach (int x in arr)
        {
            if (x < 0)
            {
                count++;
            }
        }
        return count;
    }

    static void Main()
    {
        int[] numbers = { 72, 45, -3, 88, 60, 17, -10 };

        Console.WriteLine($"짝수: {CountEven(numbers)}개");
        Console.WriteLine($"60 이상: {CountOver60(numbers)}개");
        Console.WriteLine($"음수: {CountNegative(numbers)}개");
    }
}
```

**실행 결과**

```text
짝수: 4개
60 이상: 3개
음수: 2개
```

- 짝수는 72, 88, 60, -10의 4개입니다. -10을 2로 나눈 나머지도 0입니다.
- 60 이상은 72, 88, 60의 3개이고, 음수는 -3, -10의 2개입니다.

결과는 맞습니다. 그런데 세 메서드를 나란히 놓으면 다른 곳은 단 한 줄입니다.

```text
CountEven      ...  if (x % 2 == 0)  ...
CountOver60    ...  if (x >= 60)     ...
CountNegative  ...  if (x < 0)       ...
                    └ 이 줄만 다르고 나머지 열한 줄은 똑같습니다
```

"50 미만의 개수"가 필요해지면 열두 줄짜리 메서드를 또 복사해야 합니다. 세는 방법에 실수가 있으면 네 메서드를 모두 고쳐야 합니다.

다른 부분이 숫자라면 매개변수로 받으면 됩니다. `CountOver(numbers, 60)`처럼 기준값을 넘기는 방법은 Chapter 08에서 배웠습니다. 그런데 여기서 다른 것은 숫자가 아니라 **조건**입니다. 조건은 "정수 `x`를 받아서 참인지 거짓인지 돌려주는 일"이므로, 값이 아니라 **동작**입니다.

만들고 싶은 모양은 다음과 같습니다.

```text
Count(numbers, 짝수인지 검사하는 동작)
Count(numbers, 60 이상인지 검사하는 동작)
Count(numbers, 음수인지 검사하는 동작)
```

이렇게 하려면 두 가지가 필요합니다.

1. 동작을 담을 수 있는 타입. 정수는 `int`에, 문자열은 `string`에 담듯이 동작을 담는 타입이 있어야 매개변수로 받을 수 있습니다.
2. 동작을 짧게 적는 방법. 조건 하나마다 메서드를 따로 만들면 결국 메서드가 다시 늘어납니다.

1번이 `Func`이고, 2번이 **람다 식**입니다.

### 22-2 메서드를 담는 타입 `Func`

`Func`은 메서드를 담는 타입입니다. 변수에 정수 대신 메서드를 넣어 두고, 그 변수를 메서드처럼 호출할 수 있습니다. `Func`은 `System` 네임스페이스에 들어 있으므로 맨 위의 `using System;`만 있으면 쓸 수 있습니다.

`Func` 뒤의 `< >`에는 Chapter 18의 제네릭처럼 타입 인자를 적습니다. 앞쪽은 입력, 즉 매개변수의 타입이고 **맨 마지막 하나가 결과, 즉 반환형**입니다.

```text
Func<int, bool>
     ───  ────
     입력  결과       int 하나를 받아 bool을 돌려주는 메서드를 담는다

Func<int, int, int>
     ────────  ───
     입력 2개   결과   int 두 개를 받아 int를 돌려주는 메서드를 담는다
```

| 타입 | 입력 | 결과 | 담을 수 있는 메서드의 예 |
|---|---|---|---|
| `Func<int, bool>` | `int` 하나 | `bool` | `static bool IsEven(int x)` |
| `Func<int, int, int>` | `int` 두 개 | `int` | `static int Add(int a, int b)` |
| `Func<string, int>` | `string` 하나 | `int` | `static int CountChars(string s)` |
| `Func<int>` | 없음 | `int` | `static int GetAnswer()` |

이름이 있는 보통 메서드를 `Func` 변수에 담아 봅니다.

```csharp
using System;

class Program
{
    static bool IsEven(int x)
    {
        return x % 2 == 0;
    }

    static bool IsNegative(int x)
    {
        return x < 0;
    }

    static int Add(int a, int b)
    {
        return a + b;
    }

    static void Main()
    {
        Func<int, bool> check = IsEven;
        Console.WriteLine($"check(4): {check(4)}");
        Console.WriteLine($"check(7): {check(7)}");

        check = IsNegative;
        Console.WriteLine($"check(-3): {check(-3)}");

        Func<int, int, int> add = Add;
        Console.WriteLine($"add(3, 5): {add(3, 5)}");
    }
}
```

**실행 결과**

```text
check(4): True
check(7): False
check(-3): True
add(3, 5): 8
```

- `Func<int, bool> check = IsEven;`은 `IsEven` 메서드를 `check` 변수에 담습니다. `IsEven` 뒤에 `()`를 붙이지 않습니다. `()`를 붙이면 메서드를 호출한 결과인 `bool` 값이 되고, 이름만 쓰면 메서드 자체가 됩니다.
- `check(4)`는 `check`에 든 메서드, 곧 `IsEven(4)`를 호출합니다. 그래서 `True`가 나옵니다.
- `check = IsNegative;`로 변수에 든 메서드를 바꿨습니다. 같은 `check(-3)` 호출이 이번에는 `IsNegative(-3)`을 실행합니다. 변수에 든 정수를 바꾸듯 변수에 든 동작을 바꾼 것입니다.
- `Func<int, int, int>`에는 매개변수가 두 개인 `Add`를 담았습니다.

`Func` 변수에는 모양이 맞는 메서드만 담을 수 있습니다. `Func<int, bool>` 변수에 `Add`처럼 매개변수가 두 개인 메서드를 넣으면 빌드 오류가 납니다.

`Func`처럼 메서드를 담는 타입을 **델리게이트**라고 합니다. 델리게이트 타입을 직접 만드는 방법은 Chapter 25에서 다룹니다. `Func`과 뒤에 나올 `Action`은 C#에 이미 만들어져 있는 델리게이트 타입이라 바로 쓸 수 있습니다.

### 22-3 람다 식

19-2에서는 `IsEven`이라는 메서드를 먼저 만들고 그 이름을 `Func` 변수에 넣었습니다. `x % 2 == 0` 한 줄을 위해 메서드 하나를 만든 셈입니다. **람다 식**은 이 메서드를 이름 없이 그 자리에서 바로 적는 방법입니다.

```csharp
Func<int, bool> isEven = x => x % 2 == 0;
```

메서드와 람다 식을 위아래로 놓고 비교하면 무엇이 빠졌는지 보입니다.

```text
메서드   static bool IsEven(int x) { return x % 2 == 0; }
람다 식                     x  =>   x % 2 == 0
                            │  │    └ 본문: 계산한 값이 그대로 결과가 됩니다
                            │  └ 람다 연산자
                            └ 매개변수
```

| 메서드에 있던 것 | 람다 식에서 | 이유 |
|---|---|---|
| `static`, 이름 `IsEven` | 없음 | 변수 `isEven`에 담아 쓰므로 이름이 필요 없습니다 |
| 반환형 `bool` | 없음 | 왼쪽의 `Func<int, bool>`이 결과가 `bool`이라고 알려 줍니다 |
| 매개변수 타입 `int` | 없음 | 왼쪽의 `Func<int, bool>`이 입력이 `int`라고 알려 줍니다 |
| `{ return ...; }` | 없음 | 식 하나의 값이 곧 결과입니다 |

`=>`는 **람다 연산자**입니다. 왼쪽에 매개변수, 오른쪽에 본문을 적고, "`x`를 받아 `x % 2 == 0`을 돌려준다"라고 읽습니다.

매개변수에 타입을 적지 않아도 컴파일러가 왼쪽의 `Func<int, bool>`을 보고 `x`가 `int`라고 정합니다. Chapter 02의 `var`처럼 타입을 알아서 정하는 **타입 추론**입니다. 타입을 직접 적고 싶으면 `(int x) => x % 2 == 0`처럼 괄호 안에 씁니다. 두 모양은 같은 람다입니다.

19-2의 프로그램을 메서드 없이 람다로만 다시 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Func<int, bool> isEven = x => x % 2 == 0;
        Func<int, bool> isNegative = x => x < 0;
        Func<int, bool> isOver60 = (int x) => x >= 60;

        Console.WriteLine($"isEven(4): {isEven(4)}");
        Console.WriteLine($"isEven(7): {isEven(7)}");
        Console.WriteLine($"isNegative(-3): {isNegative(-3)}");
        Console.WriteLine($"isOver60(75): {isOver60(75)}");
    }
}
```

**실행 결과**

```text
isEven(4): True
isEven(7): False
isNegative(-3): True
isOver60(75): True
```

- 결과가 19-2와 같습니다. `IsEven`, `IsNegative` 메서드를 만들지 않았는데도 같은 동작을 `Func` 변수에 담았습니다.
- `isOver60`은 매개변수 타입을 적은 모양입니다. 타입을 생략한 두 람다와 똑같이 동작합니다.
- 람다를 담은 변수도 호출하는 방법은 메서드와 같습니다. `isEven(4)`처럼 이름 뒤에 괄호와 인자를 씁니다.

### 22-4 람다의 여러 모양

람다 식은 매개변수의 개수와 본문의 길이에 따라 모양이 조금씩 다릅니다. 먼저 모양을 표로 봅니다.

| 모양 | 예 | 담는 타입 | 규칙 |
|---|---|---|---|
| 매개변수 0개 | `() => 42` | `Func<int>` | 빈 괄호 `()`를 꼭 씁니다 |
| 매개변수 1개 | `x => x * 2` | `Func<int, int>` | 괄호를 생략할 수 있습니다 |
| 매개변수 2개 이상 | `(a, b) => a + b` | `Func<int, int, int>` | 괄호로 묶고 쉼표로 나눕니다 |
| 문 람다 | `x => { ...; return ...; }` | `Func<int, string>` 등 | 본문이 블록이고 `return`으로 결과를 돌려줍니다 |

`=>` 오른쪽이 식 하나인 람다를 **식 람다**라고 하고, `{ }` 블록인 람다를 **문 람다**라고 합니다. 식 람다는 식의 값이 곧 결과입니다. 문 람다는 메서드 본문처럼 문을 여러 줄 쓸 수 있고, 결과는 `return`으로 돌려줍니다.

네 모양을 한 프로그램에서 써 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Func<int> getAnswer = () => 42;
        Func<int, int> twice = x => x * 2;
        Func<int, int, int> add = (a, b) => a + b;
        Func<int, string> grade = score =>
        {
            if (score >= 90)
            {
                return "A";
            }
            if (score >= 70)
            {
                return "B";
            }
            return "C";
        };

        Console.WriteLine($"getAnswer(): {getAnswer()}");
        Console.WriteLine($"twice(7): {twice(7)}");
        Console.WriteLine($"add(3, 5): {add(3, 5)}");
        Console.WriteLine($"grade(95): {grade(95)}");
        Console.WriteLine($"grade(80): {grade(80)}");
        Console.WriteLine($"grade(40): {grade(40)}");
    }
}
```

**실행 결과**

```text
getAnswer(): 42
twice(7): 14
add(3, 5): 8
grade(95): A
grade(80): B
grade(40): C
```

- `getAnswer`는 매개변수가 없으므로 호출할 때도 `getAnswer()`처럼 빈 괄호를 씁니다.
- `add`의 `(a, b)`는 `Func<int, int, int>`의 앞쪽 두 `int`에 차례로 맞춰집니다.
- `grade`는 문 람다입니다. `if`가 여러 개라 식 하나로 쓰기 어려우므로 블록 안에 메서드처럼 적었습니다. 95는 첫 `if`에서, 80은 두 번째 `if`에서 결과가 정해지고, 40은 마지막 `return "C";`까지 내려갑니다.

문 람다를 쓸 때 자주 하는 실수가 두 가지 있습니다.

- 블록 안의 `return`을 빠뜨리는 것. 결과가 있는 `Func`의 문 람다는 모든 경로에서 `return`이 있어야 합니다. 식 람다와 달리 마지막 식의 값이 저절로 결과가 되지 않습니다.
- 끝의 `;`를 빠뜨리는 것. `Func<int, string> grade = ... ;` 전체가 변수 선언문 하나이므로 닫는 중괄호 뒤에 `};`처럼 세미콜론이 붙습니다.

### 22-5 `Action`

`Func`은 결과가 있는 동작을 담습니다. 화면에 출력만 하고 돌려줄 값이 없는 동작, 즉 반환형이 `void`인 동작은 **`Action`**에 담습니다. `Action`의 `< >`에는 매개변수 타입만 적고, 매개변수가 없으면 `< >`도 쓰지 않습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Action line = () => Console.WriteLine("----------");
        Action<string> log = msg => Console.WriteLine($"[LOG] {msg}");
        Action<string, int> showHp = (name, hp) => Console.WriteLine($"{name}의 HP: {hp}");

        line();
        log("게임을 시작합니다");
        showHp("용사", 100);
        showHp("슬라임", 30);
        line();
    }
}
```

**실행 결과**

```text
----------
[LOG] 게임을 시작합니다
용사의 HP: 100
슬라임의 HP: 30
----------
```

- `Action line`은 매개변수도 결과도 없는 동작입니다. `line()`을 부를 때마다 구분선이 한 줄 찍힙니다.
- `Action<string> log`는 문자열 하나를 받아 앞에 `[LOG]`를 붙여 출력합니다.
- `Action<string, int> showHp`는 매개변수가 두 개입니다. 같은 동작을 다른 인자로 두 번 불렀습니다.
- 세 람다 모두 `Console.WriteLine(...)`을 실행할 뿐 값을 돌려주지 않습니다. 그래서 `Func`이 아니라 `Action`에 담았습니다.

`Func`과 `Action`의 차이를 표로 정리합니다.

| | `Func` | `Action` |
|---|---|---|
| 결과 | 있음 | 없음, `void` |
| `< >`에 적는 것 | 매개변수 타입들, 맨 끝에 결과 타입 | 매개변수 타입들만 |
| 매개변수가 없을 때 | `Func<int>` | `Action` |
| 쓰는 곳 | 계산, 검사, 변환 | 출력, 값 바꾸기처럼 실행만 하는 일 |
| 예 | `Func<int, int> twice = x => x * 2;` | `Action<int> print = x => Console.WriteLine(x);` |

`Func<int, bool>`과 `Action<int>`처럼 `< >` 안이 비슷해 보여도, `Func`은 마지막 타입이 결과이고 `Action`은 모든 타입이 매개변수입니다. `Action<int>`는 "`int` 하나를 받고 결과는 없다"는 뜻입니다.

### 22-6 메서드에 동작 넘기기

이제 19-1의 목표를 이룰 수 있습니다. `Count` 메서드가 조건을 `Func<int, bool>` 매개변수로 받으면, 조건마다 메서드를 만들 필요가 없습니다.

```csharp
static int Count(int[] arr, Func<int, bool> condition)
```

`condition`은 정수를 받아 `bool`을 돌려주는 동작입니다. `Count`는 무엇을 검사하는지 모른 채 요소마다 `condition(x)`를 불러 보고, 참이면 셉니다. 무엇을 검사할지는 `Count`를 부르는 쪽이 람다로 정해서 넘깁니다.

같은 방법으로 "어떤 동작을 정해진 횟수만큼 실행하는" 메서드도 만들 수 있습니다. 이때 넘기는 동작은 결과가 없으므로 `Action`입니다.

```csharp
using System;

class Program
{
    static int Count(int[] arr, Func<int, bool> condition)
    {
        int count = 0;
        foreach (int x in arr)
        {
            if (condition(x))
            {
                count++;
            }
        }
        return count;
    }

    static void Repeat(int times, Action action)
    {
        for (int i = 0; i < times; i++)
        {
            action();
        }
    }

    static void Main()
    {
        int[] numbers = { 72, 45, -3, 88, 60, 17, -10 };

        Console.WriteLine($"짝수: {Count(numbers, x => x % 2 == 0)}개");
        Console.WriteLine($"60 이상: {Count(numbers, x => x >= 60)}개");
        Console.WriteLine($"음수: {Count(numbers, x => x < 0)}개");
        Console.WriteLine($"50 미만: {Count(numbers, x => x < 50)}개");

        Repeat(3, () => Console.WriteLine("슬라임을 공격합니다!"));
    }
}
```

**실행 결과**

```text
짝수: 4개
60 이상: 3개
음수: 2개
50 미만: 4개
슬라임을 공격합니다!
슬라임을 공격합니다!
슬라임을 공격합니다!
```

- 처음 세 줄은 19-1과 같은 결과입니다. 메서드 세 개가 `Count` 하나와 람다 세 개로 줄었습니다.
- "50 미만"은 새 메서드를 만들지 않고 람다 `x => x < 50`만 넘겨서 세었습니다. 45, -3, 17, -10의 4개입니다.
- `Repeat(3, ...)`은 넘겨받은 `Action`을 세 번 불러 같은 줄이 세 번 찍혔습니다.

`Count(numbers, x => x < 0)`이 실행되는 순서는 다음과 같습니다.

```text
Main                                 Count
Count(numbers, x => x < 0)  ───────▶ condition에 x => x < 0 이 담김
                                     foreach로 72를 꺼냄
                    람다 실행  ◀───── condition(72)
                    72 < 0 → False ─▶ 세지 않음
                                     foreach로 -3을 꺼냄
                    람다 실행  ◀───── condition(-3)
                    -3 < 0 → True  ─▶ count++
                                     ... 마지막 요소까지 반복
결과 2  ◀──────────────────────────── return count
```

이렇게 메서드에 넘겨서, 받은 쪽이 필요한 때에 대신 불러 주는 동작을 **콜백**이라고 합니다. `Count`에 넘긴 람다는 `Count` 안에서 요소마다 한 번씩 다시 불립니다. 정렬 기준, 검색 조건, 버튼을 눌렀을 때 할 일처럼 "언제 실행할지는 받은 쪽이 정하고, 무엇을 할지는 넘기는 쪽이 정하는" 곳에 콜백을 씁니다.

`Func<int, bool>` 매개변수에는 람다 대신 모양이 맞는 메서드의 이름을 넘겨도 됩니다. 19-2의 `IsEven` 메서드가 있다면 `Count(numbers, IsEven)`도 같은 결과를 냅니다.

### 22-7 바깥 변수 캡처

람다 본문에서는 매개변수뿐 아니라 람다 바깥에 선언된 지역 변수도 쓸 수 있습니다. 람다가 바깥 변수를 붙잡아 두고 쓰는 것을 **캡처**라고 합니다.

중요한 점은 람다가 변수의 **값을 복사해 두는 것이 아니라 변수 자체를 붙잡는다**는 것입니다. 그래서 람다를 만든 뒤에 변수를 바꾸면, 람다를 다시 부를 때 바뀐 값이 쓰입니다. 실행해서 확인합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int threshold = 60;
        Func<int, bool> pass = x => x >= threshold;

        Console.WriteLine($"기준 {threshold}점, 65점 합격? {pass(65)}");
        threshold = 70;
        Console.WriteLine($"기준 {threshold}점, 65점 합격? {pass(65)}");

        int hitCount = 0;
        Action hit = () => hitCount++;
        hit();
        hit();
        hit();
        Console.WriteLine($"공격 횟수: {hitCount}");
    }
}
```

**실행 결과**

```text
기준 60점, 65점 합격? True
기준 70점, 65점 합격? False
공격 횟수: 3
```

- `pass`는 `threshold`가 60일 때 만들었습니다. 그런데 `threshold`를 70으로 바꾼 뒤 같은 `pass(65)`를 부르니 `False`가 나왔습니다. 람다가 60이라는 값을 기억한 것이 아니라, 부를 때마다 `threshold` 변수를 다시 읽기 때문입니다.
- `hit`은 바깥 변수 `hitCount`를 1씩 늘리는 람다입니다. 세 번 부른 뒤 `Main`에서 `hitCount`를 읽으니 3입니다. 람다 안에서 바꾼 값이 바깥 변수에 그대로 남았습니다.

그림으로 보면 람다는 변수 상자를 가리키고 있습니다.

```text
          threshold
          ┌──────┐
          │  60  │  ──  threshold = 70;  ──▶  │  70  │
          └──────┘
              ▲
              │ 부를 때마다 이 상자를 읽음
pass = x => x >= threshold
```

캡처 덕분에 람다의 매개변수로 넘길 수 없는 정보도 람다 안에서 쓸 수 있습니다. 19-6의 `Count`는 조건을 `Func<int, bool>`로만 받으므로 기준값을 따로 넘길 자리가 없습니다. 그래도 `Count(numbers, x => x >= threshold)`처럼 바깥 변수 `threshold`를 캡처하면 기준값을 바꿔 가며 셀 수 있습니다.

반대로, 값이 바뀌는 변수를 캡처했다는 것을 잊으면 예상과 다른 결과가 나옵니다. 람다를 만든 시점이 아니라 **부르는 시점**의 값이 쓰인다는 점을 기억합니다.

### 22-8 `Array.Sort`에 정렬 기준 넘기기

Chapter 07의 `Array.Sort(arr)`는 배열을 작은 값부터 정렬했습니다. 내림차순으로 정렬하거나, 문자열을 글자 수로 정렬하거나, `Monster` 객체를 HP로 정렬하려면 **정렬 기준**을 알려 줘야 합니다. `Array.Sort`의 두 번째 인자로 "두 요소를 비교하는 람다"를 넘기면 그 기준으로 정렬합니다.

비교 람다는 요소 두 개 `a`, `b`를 받아 정수 하나를 돌려줍니다. 그 정수의 부호가 순서를 정합니다. Chapter 18의 `CompareTo`와 같은 약속입니다.

| 람다의 결과 | 뜻 | 정렬 후 순서 |
|---|---|---|
| 음수 | `a`가 `b`보다 앞에 와야 한다 | `a`, `b` |
| 0 | 순서가 같다 | 정해지지 않음 |
| 양수 | `a`가 `b`보다 뒤에 와야 한다 | `b`, `a` |

`a.CompareTo(b)`는 `a`가 작으면 음수를 돌려주므로 작은 값이 앞에 오는 오름차순이 됩니다. `a`와 `b`를 바꾼 `b.CompareTo(a)`는 큰 값이 앞에 오는 내림차순이 됩니다.

```text
(a, b) => b.CompareTo(a)   a = 45, b = 88 일 때
          88.CompareTo(45) → 양수 → a(45)가 b(88)보다 뒤로 → 88, 45
```

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        int[] scores = { 72, 45, 88, 60, 17 };

        Array.Sort(scores, (a, b) => a.CompareTo(b));
        Console.WriteLine($"오름차순: {string.Join(" ", scores)}");

        Array.Sort(scores, (a, b) => b.CompareTo(a));
        Console.WriteLine($"내림차순: {string.Join(" ", scores)}");

        string[] names = { "고블린 주술사", "오크", "슬라임 왕", "드래곤" };
        Array.Sort(names, (a, b) => a.Length.CompareTo(b.Length));
        Console.WriteLine($"글자 수 순: {string.Join(", ", names)}");

        Monster[] monsters =
        {
            new Monster("오크", 50),
            new Monster("슬라임", 30),
            new Monster("드래곤", 300),
            new Monster("박쥐", 12)
        };
        Array.Sort(monsters, (a, b) => a.Hp.CompareTo(b.Hp));
        foreach (Monster m in monsters)
        {
            Console.WriteLine($"{m.Name} HP {m.Hp}");
        }
    }
}
```

**실행 결과**

```text
오름차순: 17 45 60 72 88
내림차순: 88 72 60 45 17
글자 수 순: 오크, 드래곤, 슬라임 왕, 고블린 주술사
박쥐 HP 12
슬라임 HP 30
오크 HP 50
드래곤 HP 300
```

- 같은 배열이 넘긴 람다에 따라 오름차순, 내림차순으로 정렬되었습니다. 바뀐 것은 `a`와 `b`의 자리뿐입니다.
- 문자열 배열은 `a.Length.CompareTo(b.Length)`로 글자 수를 비교했습니다. 띄어쓰기도 한 글자로 세므로 `"슬라임 왕"`은 5글자, `"고블린 주술사"`는 7글자입니다.
- `Monster` 배열은 `a.Hp.CompareTo(b.Hp)`로 HP를 비교해 HP가 낮은 몬스터부터 정렬되었습니다. 객체 자체가 아니라 객체의 프로퍼티를 꺼내 비교하는 것이 요점입니다.

`Monster`에는 크기를 비교하는 방법이 없으므로, 람다 없이 `Array.Sort(monsters)`만 부르면 정렬하지 못하고 `InvalidOperationException`이 발생합니다. 객체 배열은 무엇으로 비교할지를 람다로 알려 줘야 합니다.

비교 결과가 0인 두 요소, 예를 들어 HP가 같은 두 몬스터는 정렬 후 어느 쪽이 앞에 올지 정해져 있지 않습니다. 같을 때의 순서까지 정하는 방법은 19-12에서 봅니다.

`Array.Sort`의 두 번째 매개변수 타입은 `Func`이 아니라 `Comparison<T>`라는 이름입니다. "`T` 두 개를 받아 `int`를 돌려주는 동작"을 담는 타입으로, 모양은 `Func<T, T, int>`와 같습니다. 람다를 바로 넘기면 컴파일러가 알맞은 타입으로 만들어 주므로 이름을 직접 쓸 일은 거의 없습니다.

### 22-9 `Array.FindAll`, `Array.Find`, `Array.Exists`

배열에서 조건에 맞는 요소를 찾는 메서드도 조건을 람다로 받습니다. 조건 람다는 요소 하나를 받아 `bool`을 돌려줍니다.

| 메서드 | 하는 일 | 결과 |
|---|---|---|
| `Array.FindAll(배열, 조건)` | 조건이 참인 요소를 모두 모읍니다 | 새 배열. 하나도 없으면 길이 0인 배열 |
| `Array.Find(배열, 조건)` | 조건이 참인 첫 요소를 찾습니다 | 그 요소. 없으면 타입의 기본값, 객체는 `null`, `int`는 0 |
| `Array.Exists(배열, 조건)` | 조건이 참인 요소가 하나라도 있는지 봅니다 | `bool` |

세 메서드가 받는 조건의 타입 이름은 `Predicate<T>`입니다. "`T` 하나를 받아 `bool`을 돌려주는 동작"이므로 모양은 `Func<T, bool>`과 같습니다.

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        int[] numbers = { 3, 8, 15, 4, 22, 7 };
        int[] evens = Array.FindAll(numbers, x => x % 2 == 0);
        Console.WriteLine($"짝수: {string.Join(" ", evens)}");

        Monster[] monsters =
        {
            new Monster("슬라임", 30),
            new Monster("고블린", 8),
            new Monster("오크", 0),
            new Monster("박쥐", 5)
        };

        Monster weak = Array.Find(monsters, m => m.Hp > 0 && m.Hp < 10);
        if (weak != null)
        {
            Console.WriteLine($"처음 찾은 약한 몬스터: {weak.Name} (HP {weak.Hp})");
        }

        Monster boss = Array.Find(monsters, m => m.Hp >= 100);
        if (boss == null)
        {
            Console.WriteLine("HP 100 이상인 몬스터: 없음");
        }

        bool anyDead = Array.Exists(monsters, m => m.Hp <= 0);
        Console.WriteLine($"쓰러진 몬스터가 있나요? {anyDead}");
    }
}
```

**빌드 경고**

```text
Program.cs(31,24): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(37,24): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

**실행 결과**

```text
짝수: 8 4 22
처음 찾은 약한 몬스터: 고블린 (HP 8)
HP 100 이상인 몬스터: 없음
쓰러진 몬스터가 있나요? True
```

- `FindAll`은 짝수 8, 4, 22를 원래 순서대로 새 배열 `evens`에 모았습니다. `numbers`는 그대로입니다.
- 약한 몬스터의 조건은 "HP가 0보다 크고 10보다 작다"입니다. 고블린과 박쥐가 모두 맞지만 `Find`는 **처음** 맞는 요소 하나만 돌려주므로 고블린이 나왔습니다. HP가 0인 오크는 `m.Hp > 0`에서 걸러졌습니다.
- HP 100 이상인 몬스터는 없으므로 `Find`가 `null`을 돌려주었습니다. 그래서 `boss == null` 쪽이 실행되었습니다.
- `Exists`는 HP가 0인 오크를 보고 `True`를 돌려주었습니다.

`Find`의 결과는 찾지 못하면 `null`이므로, 결과를 쓰기 전에 반드시 `null`인지 검사합니다. 검사 없이 `boss.Name`을 읽으면 Chapter 09에서 본 `NullReferenceException`이 발생합니다. 빌드 경고 CS8600은 "`Find`의 결과가 `null`일 수도 있다"는 알림이고, 위 코드처럼 `null`을 검사하면 실행에는 문제가 없습니다. 이 경고를 없애는 방법은 Chapter 28에서 다룹니다.

`int` 배열에서 `Find`가 아무것도 찾지 못하면 0을 돌려줍니다. 배열에 진짜 0이 들어 있었는지 구분할 수 없으므로, 있는지 없는지가 중요하면 `Exists`로 먼저 확인합니다.

### 22-10 `List<T>`와 람다

Chapter 18의 `List<T>`에도 람다를 받는 메서드가 있습니다. 배열의 메서드는 `Array.Sort(배열, ...)`처럼 `Array`를 앞에 쓰고 배열을 인자로 넘기지만, 리스트의 메서드는 `list.Sort(...)`처럼 리스트 변수 뒤에 점을 찍고 부릅니다.

| 하는 일 | 배열 | `List<T>` | 넘기는 람다 |
|---|---|---|---|
| 정렬 | `Array.Sort(arr, 비교)` | `list.Sort(비교)` | `(a, b) => int` |
| 모두 찾기 | `Array.FindAll(arr, 조건)` → 배열 | `list.FindAll(조건)` → 리스트 | `x => bool` |
| 첫 요소 찾기 | `Array.Find(arr, 조건)` | `list.Find(조건)` | `x => bool` |
| 있는지 검사 | `Array.Exists(arr, 조건)` | `list.Exists(조건)` | `x => bool` |
| 조건에 맞는 요소 지우기 | 없음, 배열은 길이가 고정 | `list.RemoveAll(조건)` → 지운 개수 | `x => bool` |
| 요소마다 실행 | `foreach` 문 | `list.ForEach(동작)` | `x => 실행할 일` |

`RemoveAll`은 조건이 참인 요소를 모두 지우고 **지운 개수**를 돌려줍니다. `ForEach`는 요소마다 `Action<T>`을 한 번씩 부릅니다.

전투가 끝난 뒤 몬스터 리스트를 정리하는 프로그램입니다.

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        List<Monster> monsters = new List<Monster>();
        monsters.Add(new Monster("슬라임", 30));
        monsters.Add(new Monster("고블린", 0));
        monsters.Add(new Monster("오크", 50));
        monsters.Add(new Monster("박쥐", 0));
        monsters.Add(new Monster("드래곤", 300));

        int removed = monsters.RemoveAll(m => m.Hp <= 0);
        Console.WriteLine($"쓰러진 몬스터 {removed}마리를 치웠습니다. 남은 수: {monsters.Count}");

        monsters.Sort((a, b) => b.Hp.CompareTo(a.Hp));
        Console.WriteLine("HP 높은 순:");
        monsters.ForEach(m => Console.WriteLine($"  {m.Name} HP {m.Hp}"));

        List<Monster> strong = monsters.FindAll(m => m.Hp >= 50);
        Console.WriteLine($"HP 50 이상: {strong.Count}마리");

        Monster weak = monsters.Find(m => m.Hp < 40);
        if (weak != null)
        {
            Console.WriteLine($"HP 40 미만 첫 몬스터: {weak.Name}");
        }
    }
}
```

**실행 결과**

```text
쓰러진 몬스터 2마리를 치웠습니다. 남은 수: 3
HP 높은 순:
  드래곤 HP 300
  오크 HP 50
  슬라임 HP 30
HP 50 이상: 2마리
HP 40 미만 첫 몬스터: 슬라임
```

- `RemoveAll`이 HP가 0인 고블린과 박쥐를 지우고 2를 돌려주었습니다. 다섯 마리 중 세 마리가 남았습니다.
- `Sort`에 `b.Hp.CompareTo(a.Hp)`를 넘겨 HP가 높은 몬스터부터 정렬했습니다. `Array.Sort`처럼 새 리스트를 만들지 않고 `monsters` 자신의 순서를 바꿉니다.
- `ForEach`에 넘긴 람다가 남은 세 마리마다 한 번씩 불려 한 줄씩 출력했습니다.
- `FindAll`은 조건에 맞는 드래곤과 오크를 새 리스트 `strong`에 담았습니다. `monsters`에서 지우지는 않습니다.
- `Find`도 19-9와 같은 CS8600 경고가 나오고, 결과를 쓰기 전에 `null`을 검사합니다.

람다를 여러 개 이어 붙여 리스트와 배열에서 데이터를 조회하는 LINQ는 Chapter 21에서 다룹니다.

### 22-11 식 본문 멤버

람다의 `=>`는 클래스의 메서드와 프로퍼티에도 쓸 수 있습니다. 본문이 식 하나뿐인 멤버는 `{ return ...; }` 대신 `=> 식;`으로 짧게 적을 수 있고, 이렇게 쓴 멤버를 **식 본문 멤버**라고 합니다.

| 멤버 | 블록 본문 | 식 본문 |
|---|---|---|
| 메서드 | `static int Double(int x) { return x * 2; }` | `static int Double(int x) => x * 2;` |
| `void` 메서드 | `public void Hello() { Console.WriteLine("안녕"); }` | `public void Hello() => Console.WriteLine("안녕");` |
| 계산 프로퍼티 | `public bool IsAlive { get { return Hp > 0; } }` | `public bool IsAlive => Hp > 0;` |
| `ToString` 재정의 | `public override string ToString() { return $"{Name} HP {Hp}"; }` | `public override string ToString() => $"{Name} HP {Hp}";` |

식 본문 멤버는 람다처럼 생겼지만 람다가 아닙니다. 이름, 반환형, 매개변수 타입을 모두 적는 보통 멤버이고, 본문을 적는 방법만 짧아졌습니다. 그래서 `Func` 변수에 담지 않아도 되고, 지금까지처럼 이름으로 호출합니다.

프로퍼티의 `=>`는 Chapter 10의 계산 프로퍼티, 곧 `get`만 있는 프로퍼티를 줄여 쓴 것입니다. `set`은 없습니다.

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public bool IsAlive => Hp > 0;

    public void TakeDamage(int damage) => Hp = Math.Max(Hp - damage, 0);

    public override string ToString() => $"{Name} HP {Hp}";
}

class Program
{
    static int Double(int x) => x * 2;

    static void Main()
    {
        Console.WriteLine($"Double(21): {Double(21)}");

        Monster slime = new Monster("슬라임", 30);
        Console.WriteLine($"{slime}, 살아 있음: {slime.IsAlive}");

        slime.TakeDamage(Double(10));
        Console.WriteLine($"{slime}, 살아 있음: {slime.IsAlive}");

        slime.TakeDamage(15);
        Console.WriteLine($"{slime}, 살아 있음: {slime.IsAlive}");
    }
}
```

**실행 결과**

```text
Double(21): 42
슬라임 HP 30, 살아 있음: True
슬라임 HP 10, 살아 있음: True
슬라임 HP 0, 살아 있음: False
```

- `Double(21)`은 식 본문 메서드입니다. 블록 본문으로 쓴 메서드와 똑같이 42를 돌려줍니다.
- `{slime}`은 식 본문으로 재정의한 `ToString`을 불러 `슬라임 HP 30`이 되었습니다.
- `IsAlive`는 읽을 때마다 `Hp > 0`을 계산합니다. HP가 10일 때는 `True`, 0이 된 뒤에는 `False`입니다.
- `TakeDamage`는 결과가 없는 `void` 메서드도 식 본문으로 쓸 수 있다는 예입니다. 30에서 20을 빼 10이 되고, 다시 15를 빼면 음수 대신 `Math.Max`가 0을 고릅니다.

식 본문은 본문이 정말 식 하나일 때만 씁니다. `if`나 반복문이 필요한 메서드는 지금까지처럼 블록 본문으로 씁니다.

### 22-12 람다를 쓸 때와 메서드로 뺄 때

람다는 짧은 동작을 그 자리에서 넘길 때 편합니다. 하지만 모든 동작을 람다로 쓰면 오히려 읽기 어려워집니다. 몬스터를 "HP가 높은 순, HP가 같으면 이름 순"으로 정렬하는 기준을 람다로 쓰면 다음과 같습니다.

```csharp
Array.Sort(monsters, (a, b) =>
{
    int byHp = b.Hp.CompareTo(a.Hp);
    if (byHp != 0)
    {
        return byHp;
    }
    return a.Name.CompareTo(b.Name);
});
```

`Array.Sort(...)` 한 줄 안에 여덟 줄짜리 블록이 들어가 무엇을 정렬하는지 한눈에 보이지 않습니다. 이 기준을 다른 곳에서 또 쓰려면 같은 블록을 복사해야 합니다. 이럴 때는 기준을 이름 있는 메서드로 빼고, 19-6에서처럼 메서드 이름을 넘깁니다.

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static int CompareByHpThenName(Monster a, Monster b)
    {
        int byHp = b.Hp.CompareTo(a.Hp);
        if (byHp != 0)
        {
            return byHp;
        }
        return a.Name.CompareTo(b.Name);
    }

    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 30),
            new Monster("오크", 50),
            new Monster("박쥐", 30),
            new Monster("고블린", 50)
        };

        Array.Sort(monsters, CompareByHpThenName);
        foreach (Monster m in monsters)
        {
            Console.WriteLine($"{m.Name} HP {m.Hp}");
        }
    }
}
```

**실행 결과**

```text
고블린 HP 50
오크 HP 50
박쥐 HP 30
슬라임 HP 30
```

- HP 50인 두 몬스터가 앞에, HP 30인 두 몬스터가 뒤에 왔습니다. `byHp`가 0이 아니면 HP 비교 결과로 순서가 정해집니다.
- HP가 같으면 `byHp`가 0이므로 이름을 비교합니다. 그래서 고블린이 오크보다, 박쥐가 슬라임보다 앞에 왔습니다. 19-8에서 정해지지 않았던 "같을 때의 순서"가 정해졌습니다.
- `Array.Sort(monsters, CompareByHpThenName)` 한 줄만 읽어도 무엇으로 정렬하는지 알 수 있습니다.

어느 쪽을 고를지는 다음 표를 기준으로 정합니다.

| 상황 | 고를 것 | 이유 |
|---|---|---|
| 조건이나 계산이 한 줄로 끝난다 | 람다 | `x => x % 2 == 0`은 메서드 이름보다 짧고 뜻이 바로 보입니다 |
| 그 자리에서 한 번만 쓴다 | 람다 | 따로 이름을 지을 필요가 없습니다 |
| 바깥 지역 변수를 써야 한다 | 람다 | 캡처로 매개변수에 없는 값도 쓸 수 있습니다 |
| `if`나 반복문이 들어가 여러 줄이 된다 | 메서드 | 호출하는 줄이 짧아지고 블록을 따로 읽을 수 있습니다 |
| 같은 동작을 여러 곳에서 쓴다 | 메서드 | 한 곳만 고치면 모두 바뀝니다 |
| 이름을 붙이면 뜻이 더 잘 드러난다 | 메서드 | `CompareByHpThenName`처럼 이름이 설명이 됩니다 |

## 연습문제

입력을 받는 문제의 정답 코드는 안내 문구를 출력하지 않고 값만 읽습니다.

### 쉬움

#### 1. 두 배와 더하기

정수 두 개를 한 줄에 하나씩 입력받습니다. 람다로 `Func<int, int> twice`와 `Func<int, int, int> add`를 만들고, 첫 번째 수의 두 배와 두 수의 합을 출력하세요.

**입력 예**

```text
7
5
```

**출력 예**

```text
7 * 2 = 14
7 + 5 = 12
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Func<int, int> twice = x => x * 2;
        Func<int, int, int> add = (a, b) => a + b;

        string line1 = Console.ReadLine();
        string line2 = Console.ReadLine();
        int first = int.Parse(line1);
        int second = int.Parse(line2);

        Console.WriteLine($"{first} * 2 = {twice(first)}");
        Console.WriteLine($"{first} + {second} = {add(first, second)}");
    }
}
```

`twice`는 매개변수가 하나라 괄호 없이, `add`는 두 개라 `(a, b)`로 적었습니다. 변수에 담은 람다는 메서드처럼 `twice(first)`로 부릅니다.

</details>

#### 2. 환영 메시지

이름을 입력받습니다. 구분선을 출력하는 `Action line`과 환영 문구를 출력하는 `Action<string> greet`를 람다로 만들고, 구분선, 환영 문구, 구분선 순서로 출력하세요.

**입력 예**

```text
Jinwoo
```

**출력 예**

```text
==========
어서 오세요, Jinwoo 님!
==========
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Action line = () => Console.WriteLine("==========");
        Action<string> greet = name => Console.WriteLine($"어서 오세요, {name} 님!");

        string input = Console.ReadLine();

        line();
        greet(input);
        line();
    }
}
```

두 동작 모두 출력만 하고 돌려주는 값이 없으므로 `Func`이 아니라 `Action`입니다. 매개변수가 없는 `line`은 `Action`, 문자열 하나를 받는 `greet`는 `Action<string>`입니다.

</details>

#### 3. HP 상태 판정

HP 세 개를 한 줄에 하나씩 입력받습니다. HP를 받아 상태 문자열을 돌려주는 `Func<int, string> state`를 문 람다로 만드세요. HP가 30 미만이면 `위험`, 70 미만이면 `주의`, 그 밖에는 `양호`입니다.

**입력 예**

```text
25
50
90
```

**출력 예**

```text
HP 25: 위험
HP 50: 주의
HP 90: 양호
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Func<int, string> state = hp =>
        {
            if (hp < 30)
            {
                return "위험";
            }
            if (hp < 70)
            {
                return "주의";
            }
            return "양호";
        };

        for (int i = 0; i < 3; i++)
        {
            string input = Console.ReadLine();
            int hp = int.Parse(input);
            Console.WriteLine($"HP {hp}: {state(hp)}");
        }
    }
}
```

`if`가 두 개 필요하므로 블록 본문을 쓰는 문 람다로 적었습니다. 결과가 있는 문 람다는 모든 경로에 `return`이 있어야 하고, 선언문 끝에 `};`가 붙습니다.

</details>

#### 4. 바뀐 보너스

`int bonus = 10;`을 선언하고, 점수에 `bonus`를 더해 돌려주는 람다 `Func<int, int> addBonus`를 만드세요. `addBonus(50)`을 출력한 뒤 `bonus`를 30으로 바꾸고 다시 `addBonus(50)`을 출력합니다. 실행하기 전에 두 번째 줄이 무엇일지 먼저 예측해 보세요.

**입력 예**

없음

**출력 예**

```text
보너스 10: 60
보너스 30: 80
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int bonus = 10;
        Func<int, int> addBonus = x => x + bonus;

        Console.WriteLine($"보너스 {bonus}: {addBonus(50)}");
        bonus = 30;
        Console.WriteLine($"보너스 {bonus}: {addBonus(50)}");
    }
}
```

람다는 바깥 변수 `bonus`를 캡처합니다. 캡처는 값 10을 복사해 두는 것이 아니라 변수 자체를 붙잡는 것이므로, 두 번째 호출에서는 바뀐 값 30이 더해져 80이 나옵니다.

</details>

#### 5. 점수 정렬과 고르기

공백으로 구분된 점수 여러 개를 한 줄로 입력받습니다. `Array.Sort`에 람다를 넘겨 내림차순으로 정렬해 출력하고, `Array.FindAll`로 80점 이상만 골라 출력하세요.

**입력 예**

```text
55 82 47 91 78 85
```

**출력 예**

```text
내림차순: 91 85 82 78 55 47
80점 이상: 91 85 82
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string input = Console.ReadLine();
        string[] parts = input.Split(' ');
        int[] scores = new int[parts.Length];
        for (int i = 0; i < parts.Length; i++)
        {
            scores[i] = int.Parse(parts[i]);
        }

        Array.Sort(scores, (a, b) => b.CompareTo(a));
        Console.WriteLine($"내림차순: {string.Join(" ", scores)}");

        int[] high = Array.FindAll(scores, x => x >= 80);
        Console.WriteLine($"80점 이상: {string.Join(" ", high)}");
    }
}
```

`b.CompareTo(a)`는 큰 값이 앞에 오게 합니다. `FindAll`은 이미 정렬된 `scores`에서 순서를 지키며 고르므로 결과도 큰 점수부터 나옵니다.

</details>

### 보통

#### 6. Map 만들기

정수 배열과 `Func<int, int>`를 받아, 모든 요소에 그 동작을 적용한 새 배열을 돌려주는 `static int[] Map(int[] arr, Func<int, int> f)`를 만드세요. `{ 1, 2, 3, 4, 5 }`에 두 배, 제곱, 10 더하기를 각각 적용해 출력합니다.

**입력 예**

없음

**출력 예**

```text
원래: 1 2 3 4 5
두 배: 2 4 6 8 10
제곱: 1 4 9 16 25
10 더하기: 11 12 13 14 15
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int[] Map(int[] arr, Func<int, int> f)
    {
        int[] result = new int[arr.Length];
        for (int i = 0; i < arr.Length; i++)
        {
            result[i] = f(arr[i]);
        }
        return result;
    }

    static void Main()
    {
        int[] numbers = { 1, 2, 3, 4, 5 };

        Console.WriteLine($"원래: {string.Join(" ", numbers)}");
        Console.WriteLine($"두 배: {string.Join(" ", Map(numbers, x => x * 2))}");
        Console.WriteLine($"제곱: {string.Join(" ", Map(numbers, x => x * x))}");
        Console.WriteLine($"10 더하기: {string.Join(" ", Map(numbers, x => x + 10))}");
    }
}
```

`Map`은 요소를 어떻게 바꿀지 모른 채 `f(arr[i])`를 부르기만 합니다. 무엇으로 바꿀지는 호출하는 쪽의 람다가 정합니다. 새 배열을 만들어 돌려주므로 `numbers`는 바뀌지 않습니다.

</details>

#### 7. 공격력 순 몬스터 목록

`Name`과 `Atk`를 가진 `Monster` 클래스를 만들고, `ToString`을 식 본문으로 재정의해 `드래곤 공격력 40` 모양의 문자열을 돌려주게 하세요. 아래 다섯 몬스터를 `List<Monster>`에 넣고, 공격력이 높은 순으로, 공격력이 같으면 이름 순으로 정렬해 출력합니다.

| 이름 | 공격력 |
|---|---|
| 슬라임 | 5 |
| 오크 | 12 |
| 박쥐 | 5 |
| 고블린 | 12 |
| 드래곤 | 40 |

**입력 예**

없음

**출력 예**

```text
드래곤 공격력 40
고블린 공격력 12
오크 공격력 12
박쥐 공격력 5
슬라임 공격력 5
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Atk { get; set; }

    public Monster(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }

    public override string ToString() => $"{Name} 공격력 {Atk}";
}

class Program
{
    static void Main()
    {
        List<Monster> monsters = new List<Monster>();
        monsters.Add(new Monster("슬라임", 5));
        monsters.Add(new Monster("오크", 12));
        monsters.Add(new Monster("박쥐", 5));
        monsters.Add(new Monster("고블린", 12));
        monsters.Add(new Monster("드래곤", 40));

        monsters.Sort((a, b) =>
        {
            int byAtk = b.Atk.CompareTo(a.Atk);
            if (byAtk != 0)
            {
                return byAtk;
            }
            return a.Name.CompareTo(b.Name);
        });

        monsters.ForEach(m => Console.WriteLine(m));
    }
}
```

공격력은 `b`와 `a`의 자리를 바꿔 내림차순으로, 이름은 `a.Name.CompareTo(b.Name)`로 오름차순으로 비교합니다. 공격력이 다르면 첫 비교 결과로 끝나고, 같을 때만 이름을 비교합니다. 이 비교 람다가 여러 곳에서 필요해지면 19-12처럼 메서드로 빼는 것이 좋습니다.

</details>

#### 8. 연산자 고르기 계산기

수, 연산자, 수를 한 줄에 하나씩 입력받습니다. 연산자는 `+`, `-`, `*`, `/` 중 하나입니다. `switch`로 연산자에 맞는 람다를 골라 `Func<double, double, double> op`에 담은 뒤, `op`를 한 번만 호출해 결과를 출력하세요. 그 밖의 연산자이면 `지원하지 않는 연산자입니다.`를 출력합니다.

**입력 예**

```text
8
*
3
```

**출력 예**

```text
8 * 3 = 24
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string line1 = Console.ReadLine();
        string symbol = Console.ReadLine();
        string line2 = Console.ReadLine();
        double a = double.Parse(line1);
        double b = double.Parse(line2);

        Func<double, double, double> op;
        switch (symbol)
        {
            case "+":
                op = (x, y) => x + y;
                break;
            case "-":
                op = (x, y) => x - y;
                break;
            case "*":
                op = (x, y) => x * y;
                break;
            case "/":
                op = (x, y) => x / y;
                break;
            default:
                Console.WriteLine("지원하지 않는 연산자입니다.");
                return;
        }

        Console.WriteLine($"{a} {symbol} {b} = {op(a, b)}");
    }
}
```

`switch`는 계산을 하지 않고 어떤 동작을 쓸지만 고릅니다. 계산은 마지막 줄의 `op(a, b)` 한 곳에서 합니다. `default`에서 `return`으로 `Main`을 끝내므로, 마지막 줄에 도착했을 때 `op`에는 항상 람다가 들어 있습니다.

</details>

### 어려움

#### 9. 나만의 Where와 Select

다음 두 제네릭 메서드를 만드세요.

- `static List<T> MyWhere<T>(List<T> items, Func<T, bool> keep)`: `keep`이 참인 요소만 모은 새 리스트를 돌려줍니다.
- `static List<R> MySelect<T, R>(List<T> items, Func<T, R> pick)`: 요소마다 `pick`을 적용한 결과를 모은 새 리스트를 돌려줍니다.

`Name`과 `Hp`를 가진 몬스터 슬라임 30, 고블린 0, 오크 50, 박쥐 12, 드래곤 300을 리스트에 넣고, 두 메서드로 아래 세 줄을 출력하세요.

**입력 예**

없음

**출력 예**

```text
살아 있는 몬스터: 슬라임, 오크, 박쥐, 드래곤
이름 글자 수: 3, 2, 2, 3
HP 40 이상: 오크, 드래곤
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static List<T> MyWhere<T>(List<T> items, Func<T, bool> keep)
    {
        List<T> result = new List<T>();
        foreach (T item in items)
        {
            if (keep(item))
            {
                result.Add(item);
            }
        }
        return result;
    }

    static List<R> MySelect<T, R>(List<T> items, Func<T, R> pick)
    {
        List<R> result = new List<R>();
        foreach (T item in items)
        {
            result.Add(pick(item));
        }
        return result;
    }

    static void Main()
    {
        List<Monster> monsters = new List<Monster>();
        monsters.Add(new Monster("슬라임", 30));
        monsters.Add(new Monster("고블린", 0));
        monsters.Add(new Monster("오크", 50));
        monsters.Add(new Monster("박쥐", 12));
        monsters.Add(new Monster("드래곤", 300));

        List<Monster> alive = MyWhere(monsters, m => m.Hp > 0);
        List<string> aliveNames = MySelect(alive, m => m.Name);
        Console.WriteLine($"살아 있는 몬스터: {string.Join(", ", aliveNames)}");

        List<int> lengths = MySelect(alive, m => m.Name.Length);
        Console.WriteLine($"이름 글자 수: {string.Join(", ", lengths)}");

        List<string> strongNames = MySelect(MyWhere(monsters, m => m.Hp >= 40), m => m.Name);
        Console.WriteLine($"HP 40 이상: {string.Join(", ", strongNames)}");
    }
}
```

`MyWhere`는 요소의 개수를 줄이고, `MySelect`는 요소의 모양을 바꿉니다. `MySelect(alive, m => m.Name)`에서 `T`는 `alive`를 보고 `Monster`로, `R`은 람다의 결과를 보고 `string`으로 추론됩니다. 마지막 줄처럼 `MyWhere`의 결과를 `MySelect`에 바로 넘기면 "거르고 나서 바꾸기"를 한 줄에 쓸 수 있습니다. Chapter 21의 LINQ `Where`, `Select`가 이 일을 하는 메서드입니다.

</details>

#### 10. 스킬 테이블

`Name`과 피해 공식 `Func<int, int> Formula`를 프로퍼티로 가진 `Skill` 클래스를 만드세요. 공격력을 받아 피해를 돌려주는 `public int GetDamage(int atk) => Formula(atk);`도 넣습니다. 공격력을 입력받아 아래 세 스킬의 피해를 출력하고, 피해가 가장 큰 스킬을 출력하세요.

| 스킬 | 피해 공식 |
|---|---|
| 베기 | 공격력 + 5 |
| 강타 | 공격력 × 2 |
| 회오리 | 공격력 × 3 / 2 + 3 |

**입력 예**

```text
20
```

**출력 예**

```text
베기: 25
강타: 40
회오리: 33
가장 강한 스킬: 강타 (40)
```

<details><summary>정답</summary>

```csharp
using System;

class Skill
{
    public string Name { get; set; }
    public Func<int, int> Formula { get; set; }

    public Skill(string name, Func<int, int> formula)
    {
        Name = name;
        Formula = formula;
    }

    public int GetDamage(int atk) => Formula(atk);
}

class Program
{
    static void Main()
    {
        string input = Console.ReadLine();
        int atk = int.Parse(input);

        Skill[] skills =
        {
            new Skill("베기", a => a + 5),
            new Skill("강타", a => a * 2),
            new Skill("회오리", a => a * 3 / 2 + 3)
        };

        foreach (Skill s in skills)
        {
            Console.WriteLine($"{s.Name}: {s.GetDamage(atk)}");
        }

        Array.Sort(skills, (x, y) => y.GetDamage(atk).CompareTo(x.GetDamage(atk)));
        Console.WriteLine($"가장 강한 스킬: {skills[0].Name} ({skills[0].GetDamage(atk)})");
    }
}
```

스킬마다 다른 공식을 메서드로 만들지 않고, 람다를 객체의 프로퍼티에 담았습니다. `GetDamage`는 담긴 공식을 부르기만 하므로 스킬이 늘어도 `Skill` 클래스는 바뀌지 않습니다. 정렬 람다는 바깥 변수 `atk`를 캡처해 입력한 공격력으로 피해를 비교하고, 내림차순이므로 `skills[0]`이 가장 강한 스킬입니다. 람다의 매개변수 이름을 `atk`가 아닌 `a`로 지은 것은 바깥 변수 `atk`와 헷갈리지 않게 하려는 것입니다.

</details>

---

[<< 이전 문서](./18-generics.md) / [다음 문서 >>](./20-collections-advanced.md)

[상위 문서로 돌아가기](./README.md)

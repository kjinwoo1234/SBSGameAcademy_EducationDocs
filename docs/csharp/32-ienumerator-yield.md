# Chapter 32 IEnumerator와 yield

## 학습 목표

- `foreach`가 `GetEnumerator`, `MoveNext`, `Current`로 동작한다는 것을 설명할 수 있다.
- `IEnumerable<T>`와 `IEnumerator<T>`의 역할을 구분할 수 있다.
- `yield return`, `yield break`로 값을 하나씩 내어 주는 메서드를 만들 수 있다.
- 이터레이터가 필요한 만큼만 실행된다는 것을 실행 결과로 설명할 수 있다.
- `yield`로 멈췄다가 이어서 실행되는 메서드를 만들고 한 단계씩 진행시킬 수 있다.
- 콘솔 코루틴 실행기를 만들어 Unity 코루틴의 원리를 설명할 수 있다.

## 본문

### 32-1 foreach의 속

`foreach`는 Chapter 07부터 배열과 리스트를 돌 때 써 왔습니다. `foreach`는 "처음부터 끝까지 하나씩 꺼내 줘"라고만 적으면 되는 편리한 문법인데, 실제로 하나씩 꺼내는 일은 **열거자**(enumerator)라는 객체가 합니다. 열거자는 모음 안에서 "지금 몇 번째 요소를 보고 있는지"를 기억하는 객체입니다.

리스트에게 `GetEnumerator()`를 부르면 그 리스트를 도는 열거자를 하나 받습니다. 열거자의 타입은 `IEnumerator<T>` 인터페이스이고, 쓰는 멤버는 둘뿐입니다.

| 멤버 | 하는 일 |
|---|---|
| `bool MoveNext()` | 다음 요소로 한 칸 이동합니다. 이동했으면 `true`, 더 이상 요소가 없으면 `false`를 돌려줍니다. |
| `T Current` | 지금 칸의 요소입니다. 읽기 전용 프로퍼티입니다. |

갓 받은 열거자는 첫 요소의 **앞**에 서 있습니다. 그래서 `Current`를 읽기 전에 반드시 `MoveNext()`를 먼저 불러야 합니다. 아래 프로그램은 같은 리스트를 `foreach`로 한 번, 열거자를 직접 써서 한 번 돕니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> items = new List<string> { "검", "방패", "포션" };

        Console.WriteLine("[foreach]");
        foreach (string item in items)
        {
            Console.WriteLine(item);
        }

        Console.WriteLine("[열거자]");
        IEnumerator<string> e = items.GetEnumerator();
        while (e.MoveNext())
        {
            Console.WriteLine(e.Current);
        }
        Console.WriteLine($"한 번 더 MoveNext: {e.MoveNext()}");
    }
}
```

**실행 결과**

```text
[foreach]
검
방패
포션
[열거자]
검
방패
포션
한 번 더 MoveNext: False
```

- 두 방법의 출력이 똑같습니다. `while (e.MoveNext())`는 "다음 칸으로 갈 수 있는 동안 계속"이라는 뜻이고, 본문에서 `e.Current`로 그 칸의 값을 읽습니다.
- `MoveNext()`는 `검`, `방패`, `포션` 칸으로 갈 때 세 번 `true`를 돌려주고, 네 번째 호출에서 `false`를 돌려주어 `while`이 끝납니다.
- 끝난 뒤에 `MoveNext()`를 다시 불러도 계속 `False`입니다. 열거자는 한 방향으로만 가고 처음으로 되돌아가지 않습니다. 처음부터 다시 돌려면 `GetEnumerator()`로 새 열거자를 받습니다.

`foreach`는 컴파일러가 이 `while` 코드로 바꿔서 빌드합니다. 바뀐 모양을 간단히 나타내면 다음과 같습니다.

```text
우리가 쓴 코드
    foreach (string item in items)
    {
        Console.WriteLine(item);
    }

컴파일러가 바꾼 코드
    IEnumerator<string> e = items.GetEnumerator();
    try
    {
        while (e.MoveNext())
        {
            string item = e.Current;
            Console.WriteLine(item);
        }
    }
    finally
    {
        e.Dispose();
    }
```

- 반복 변수 `item`은 매 회차 `e.Current`를 담는 지역 변수입니다.
- 끝에 `e.Dispose()`가 붙어 있습니다. `IEnumerator<T>`는 Chapter 21의 `IDisposable`도 구현하므로, `foreach`는 반복이 끝나거나 중간에 `break`, 예외로 빠져나갈 때 열거자를 정리해 줍니다. 직접 `while`로 돌 때는 이 정리를 생략해도 리스트 열거자에서는 문제가 없습니다.

### 32-2 `IEnumerable<T>`와 `IEnumerator<T>`

이름이 비슷한 두 인터페이스가 있습니다. 하나는 "돌 수 있는 것"이고, 다른 하나는 "도는 중인 위치"입니다.

| 인터페이스 | 비유 | 가진 것 | 예 |
|---|---|---|---|
| `IEnumerable<T>` | 책 | `GetEnumerator()` 하나 | 배열, `List<T>`, LINQ 결과 |
| `IEnumerator<T>` | 책갈피 | `MoveNext()`, `Current` | `GetEnumerator()`가 돌려준 객체 |

**`IEnumerable<T>`**는 "열거할 수 있는 것"이라는 뜻입니다. 이 인터페이스를 구현한 타입은 `GetEnumerator()`로 열거자를 내어 줄 수 있고, 그래서 `foreach`에 넣을 수 있습니다. **`IEnumerator<T>`**는 열거자 자신입니다. 책 한 권에 책갈피를 여러 개 꽂을 수 있듯, 리스트 하나에서 열거자를 여러 개 받아 서로 다른 위치를 기억하게 할 수 있습니다.

지금까지 `foreach`로 돈 모음은 모두 `IEnumerable<T>`를 구현합니다.

| 타입 | `foreach`로 꺼내는 요소 |
|---|---|
| `int[]` 같은 배열 | 요소 `int` |
| `List<T>`, `Queue<T>`, `Stack<T>`, `HashSet<T>` | 요소 `T` |
| `Dictionary<TKey, TValue>` | `KeyValuePair<TKey, TValue>` |
| `string` | 글자 `char` |
| LINQ의 `Where`, `Select`, `Take` 결과 | 고른 요소나 바꾼 요소 |

Chapter 18의 18-2에서 `Where`의 결과 타입을 `IEnumerable<int>`라고만 보고 넘어갔습니다. 그 결과가 `foreach`에 들어갈 수 있었던 까닭이 바로 이 인터페이스입니다.

매개변수 타입을 `IEnumerable<int>`로 두면 배열, 리스트, LINQ 결과를 모두 받는 메서드 하나를 만들 수 있습니다. 아래 프로그램의 끝부분은 한 리스트에서 열거자 두 개를 받아 따로 움직여 봅니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static int Sum(IEnumerable<int> numbers)
    {
        int total = 0;
        foreach (int n in numbers)
        {
            total += n;
        }
        return total;
    }

    static void Main()
    {
        int[] goldArray = { 10, 20, 30 };
        List<int> goldList = new List<int> { 5, 15, 25 };

        Console.WriteLine($"배열 합: {Sum(goldArray)}");
        Console.WriteLine($"리스트 합: {Sum(goldList)}");
        Console.WriteLine($"20 이상만 합: {Sum(goldArray.Where(x => x >= 20))}");

        IEnumerator<int> first = goldList.GetEnumerator();
        IEnumerator<int> second = goldList.GetEnumerator();
        first.MoveNext();
        first.MoveNext();
        second.MoveNext();
        Console.WriteLine($"first: {first.Current}, second: {second.Current}");
    }
}
```

**실행 결과**

```text
배열 합: 60
리스트 합: 45
20 이상만 합: 50
first: 15, second: 5
```

- `Sum`은 배열 `int[]`, `List<int>`, `Where`의 결과를 모두 받았습니다. 세 타입이 모두 `IEnumerable<int>`를 구현하기 때문입니다. 메서드 안에서는 `foreach`만 쓰므로 무엇이 들어오든 상관없습니다.
- `first`는 `MoveNext()`를 두 번 불러 두 번째 요소 15에 있고, `second`는 한 번 불러 첫 요소 5에 있습니다. 같은 리스트에서 받았지만 위치는 따로 기억합니다. 책은 하나이고 책갈피가 둘인 셈입니다.
- 매개변수를 `int[]`로 두었다면 리스트는 넣을 수 없고, `List<int>`로 두었다면 배열을 넣을 수 없습니다. "하나씩 꺼내기만 하면 되는" 메서드는 `IEnumerable<T>`로 받는 것이 가장 넓습니다.

내가 만든 클래스, 예를 들어 `Inventory`가 `IEnumerable<Item>`을 구현하면 `foreach (Item item in inventory)`처럼 쓸 수도 있습니다. 이 과정에서는 그 방법까지 다루지 않습니다.

### 32-3 열거자를 직접 만들면

열거자는 인터페이스이므로 직접 클래스로 구현할 수도 있습니다. 3, 2, 1을 차례로 내어 주는 열거자를 만들어 보면 열거자 안에서 무슨 일이 일어나는지 보입니다.

`IEnumerator<int>`를 구현하려면 다섯 가지를 채워야 합니다.

| 멤버 | 이 예에서 하는 일 |
|---|---|
| `int Current` | 지금 숫자를 돌려줍니다. |
| `object IEnumerator.Current` | 같은 숫자를 `object`로 돌려줍니다. |
| `bool MoveNext()` | 숫자를 하나 줄이고, 아직 0보다 크면 `true`를 돌려줍니다. |
| `void Reset()` | 처음 위치로 되돌리는 메서드입니다. 이 예에서는 비워 둡니다. |
| `void Dispose()` | 정리할 자원이 없으므로 비워 둡니다. |

`IEnumerator<int>`는 제네릭이 생기기 전부터 있던 옛 인터페이스 `IEnumerator`도 함께 물려받습니다. 옛 `IEnumerator`의 `Current`는 `object` 타입이라 이름이 같은 `Current`가 둘이 됩니다. `object IEnumerator.Current`처럼 앞에 인터페이스 이름을 붙이면 "옛 `IEnumerator`를 통해 부를 때만 쓰이는 `Current`"라는 뜻이 되어 둘을 구분할 수 있습니다. 옛 `IEnumerator`는 `System.Collections` 네임스페이스에 있으므로 `using System.Collections;`를 추가합니다.

```csharp
using System;
using System.Collections;
using System.Collections.Generic;

class CountdownEnumerator : IEnumerator<int>
{
    private int current;

    public CountdownEnumerator(int from)
    {
        current = from + 1;
    }

    public int Current
    {
        get { return current; }
    }

    object IEnumerator.Current
    {
        get { return current; }
    }

    public bool MoveNext()
    {
        current--;
        return current > 0;
    }

    public void Reset()
    {
    }

    public void Dispose()
    {
    }
}

class Program
{
    static void Main()
    {
        IEnumerator<int> e = new CountdownEnumerator(3);
        while (e.MoveNext())
        {
            Console.WriteLine(e.Current);
        }
    }
}
```

**실행 결과**

```text
3
2
1
```

- 생성자에서 `current`를 `from + 1`, 곧 4로 둡니다. 열거자는 첫 요소의 앞에 서 있어야 하므로, 첫 `MoveNext()`에서 1을 빼 3이 되게 하려는 것입니다.
- `MoveNext()`가 불릴 때마다 `current`가 4 → 3 → 2 → 1 → 0으로 줄고, 0이 되는 네 번째 호출에서 `false`가 되어 반복이 끝납니다.
- 열거자의 핵심은 필드 `current`입니다. "어디까지 내어 주었는가"를 필드에 적어 두었다가 다음 `MoveNext()`에서 이어 갑니다.

숫자 세 개를 내어 주는 데 클래스 하나, 필드 하나, 멤버 다섯 개가 들었습니다. 게다가 이 열거자를 `foreach`에 넣으려면 `GetEnumerator()`에서 이 열거자를 돌려주는 `IEnumerable<int>` 클래스를 하나 더 만들어야 합니다. 이 수고를 컴파일러에게 맡기는 문법이 `yield return`입니다.

### 32-4 `yield return`

메서드의 반환형을 `IEnumerable<T>`로 두고, 값을 내어 줄 자리에 **`yield return 값;`**을 쓰면 컴파일러가 열거자 클래스를 대신 만들어 줍니다. 이렇게 `yield return`으로 값을 하나씩 내어 주는 메서드를 **이터레이터**(iterator)라고 합니다.

32-3과 같은 3, 2, 1을 이터레이터로 만들면 다음과 같습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<int> Countdown(int from)
    {
        for (int i = from; i > 0; i--)
        {
            yield return i;
        }
    }

    static void Main()
    {
        foreach (int n in Countdown(3))
        {
            Console.WriteLine(n);
        }

        IEnumerator<int> e = Countdown(2).GetEnumerator();
        while (e.MoveNext())
        {
            Console.WriteLine($"직접 꺼냄: {e.Current}");
        }
    }
}
```

**실행 결과**

```text
3
2
1
직접 꺼냄: 2
직접 꺼냄: 1
```

- `Countdown`은 리스트를 만들어 `return`하지 않습니다. `for`를 돌며 `yield return i;`로 값을 하나씩 내어 줄 뿐인데, `foreach`에 바로 넣을 수 있습니다. 32-3의 30줄 남짓한 클래스가 메서드 몸체 여섯 줄로 줄었습니다.
- 반환형이 `IEnumerable<int>`이므로 `GetEnumerator()`로 열거자를 받아 `MoveNext()`와 `Current`로 직접 돌 수도 있습니다. 컴파일러가 만든 열거자도 32-1의 리스트 열거자와 똑같이 움직입니다.
- 컴파일러가 만든 클래스에는 32-3의 `current`처럼 "어디까지 실행했는가"를 기억하는 필드가 들어 있습니다. 이 기억 덕분에 메서드가 중간에 멈췄다가 이어서 실행될 수 있습니다.

이터레이터의 반환형은 다음 넷 가운데 하나여야 합니다.

| 반환형 | 쓰는 곳 |
|---|---|
| `IEnumerable<T>` | `foreach`나 LINQ에 넣을 값의 흐름 |
| `IEnumerator<T>` | 열거자를 바로 돌려줄 때 |
| `IEnumerable`, `IEnumerator` | 제네릭이 아닌 옛 인터페이스. 32-9부터 씁니다. |

### 32-5 값을 달라고 할 때만 실행된다

이터레이터는 값을 한꺼번에 만들어 두지 않습니다. 열거자의 `MoveNext()`가 불릴 때마다 다음 `yield return`까지만 실행하고 **그 자리에서 멈춥니다.** 그다음 `MoveNext()`가 불리면 멈춘 줄의 바로 다음 줄부터 이어서 실행합니다.

이터레이터 안과 `foreach` 본문에 출력을 넣으면 실행 순서가 그대로 보입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<int> Countdown(int from)
    {
        int made = 0;
        for (int i = from; i > 0; i--)
        {
            made++;
            Console.WriteLine($"[만드는 중] {i} ({made}번째)");
            yield return i;
        }
        Console.WriteLine("[끝]");
    }

    static void Main()
    {
        IEnumerable<int> numbers = Countdown(3);
        Console.WriteLine("Countdown(3) 호출 끝");

        foreach (int n in numbers)
        {
            Console.WriteLine($"[받음] {n}");
        }
    }
}
```

**실행 결과**

```text
Countdown(3) 호출 끝
[만드는 중] 3 (1번째)
[받음] 3
[만드는 중] 2 (2번째)
[받음] 2
[만드는 중] 1 (3번째)
[받음] 1
[끝]
```

- 첫 줄이 `Countdown(3) 호출 끝`입니다. `Countdown(3)`을 호출했는데 `[만드는 중]`이 하나도 나오지 않았습니다. 이터레이터를 호출하면 몸체는 한 줄도 실행되지 않고, 몸체를 실행할 준비가 된 객체만 돌아옵니다.
- `[만드는 중]`과 `[받음]`이 번갈아 나옵니다. 세 값을 다 만든 뒤에 넘기는 것이 아니라, 하나 만들어 넘기고 멈췄다가 다음 값을 달라고 하면 그때 다음 값을 만듭니다.
- 지역 변수 `made`와 `i`는 멈춰 있는 동안에도 값을 잃지 않습니다. 그래서 `made`가 1, 2, 3으로 이어지고, `i`도 3 다음에 2가 됩니다. 일반 메서드의 지역 변수는 `return`과 함께 사라지지만, 이터레이터의 지역 변수는 컴파일러가 만든 객체의 필드로 옮겨져 살아 있습니다.
- `[끝]`은 마지막에 나옵니다. 1을 넘긴 뒤 `foreach`가 한 번 더 `MoveNext()`를 부르면 `for`의 조건이 거짓이 되어 `[끝]`을 출력하고 메서드가 끝나며, 이때 `MoveNext()`가 `false`를 돌려줍니다.

`foreach`가 부른 `MoveNext()`마다 이터레이터 안에서 실행된 부분을 표로 정리하면 다음과 같습니다.

| `MoveNext()` 호출 | 이터레이터 안에서 실행된 부분 | 돌려준 값 | `Current` |
|---|---|---|---|
| 1번째 | 처음부터 `yield return 3`까지 | `true` | 3 |
| 2번째 | `i--`부터 `yield return 2`까지 | `true` | 2 |
| 3번째 | `i--`부터 `yield return 1`까지 | `true` | 1 |
| 4번째 | `i--`, 조건 거짓, `[끝]` 출력, 메서드 끝 | `false` | 없음 |

### 32-6 `yield break`

이터레이터를 중간에 끝내고 싶을 때는 **`yield break;`**를 씁니다. `yield break;`를 만나면 이터레이터는 그 자리에서 끝나고, 그때 불린 `MoveNext()`는 `false`를 돌려줍니다. 일반 메서드에서 `return;`으로 일찍 빠져나오던 것과 같은 역할입니다.

아래 `UntilNegative`는 배열을 앞에서부터 내어 주다가 처음으로 음수를 만나면 멈춥니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<int> UntilNegative(int[] values)
    {
        foreach (int v in values)
        {
            if (v < 0)
            {
                Console.WriteLine($"  {v}을 만나 멈춤");
                yield break;
            }
            yield return v;
        }
        Console.WriteLine("  끝까지 읽음");
    }

    static void Main()
    {
        int[] damages = { 30, 50, -1, 70 };
        foreach (int d in UntilNegative(damages))
        {
            Console.WriteLine($"피해 {d}");
        }

        int[] heals = { 10, 20 };
        foreach (int h in UntilNegative(heals))
        {
            Console.WriteLine($"회복 {h}");
        }
    }
}
```

**실행 결과**

```text
피해 30
피해 50
  -1을 만나 멈춤
회복 10
회복 20
  끝까지 읽음
```

- `damages`에서는 30, 50을 내어 준 뒤 -1을 만나 `yield break;`로 끝났습니다. 그 뒤의 70은 나오지 않고, 메서드 끝의 `끝까지 읽음`도 실행되지 않았습니다.
- `heals`에는 음수가 없어서 `yield break;`를 만나지 않고, 배열을 다 돈 뒤 `끝까지 읽음`을 출력하며 끝났습니다. 몸체의 끝에 닿아도 이터레이터는 끝납니다.

이터레이터 안에서는 일반 메서드처럼 `return 값;`을 쓸 수 없습니다. 위 코드에서 `yield break;` 자리에 `return 0;`을 쓰고 빌드하면 다음 오류가 납니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<int> UntilNegative(int[] values)
    {
        foreach (int v in values)
        {
            if (v < 0)
            {
                return 0;
            }
            yield return v;
        }
    }

    static void Main()
    {
        int[] damages = { 30, 50, -1, 70 };
        foreach (int d in UntilNegative(damages))
        {
            Console.WriteLine($"피해 {d}");
        }
    }
}
```

**빌드 오류**

```text
Program.cs(12,17): error CS1622: 반복기에서 값을 반환할 수 없습니다. yield return 문을 사용하여 값을 반환하거나 yield break 문을 사용하여 반복을 끝내세요.
```

- 오류 메시지는 이터레이터를 **반복기**라고 부릅니다.
- 메서드 안에 `yield`가 하나라도 있으면 그 메서드는 이터레이터가 됩니다. 이터레이터는 값을 `yield return`으로만 내어 주고, 끝낼 때는 `yield break;`를 씁니다. 메시지가 알려 주는 두 방법이 바로 이것입니다.

| 할 일 | 일반 메서드 | 이터레이터 |
|---|---|---|
| 값 하나를 돌려주기 | `return 값;` 한 번으로 메서드 끝 | `yield return 값;`, 멈췄다가 이어 감 |
| 중간에 끝내기 | `return;` | `yield break;` |

### 32-7 끝없는 수열

이터레이터는 달라고 할 때만 값을 만들기 때문에 **끝이 없는 수열**도 표현할 수 있습니다. `while (true)` 안에서 `yield return`을 하면, 값을 달라고 하는 한 계속 다음 값을 내어 줍니다.

끝없는 수열에는 Chapter 18의 18-10에서 배운 `Take`로 필요한 개수만 꺼냅니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static IEnumerable<int> Naturals()
    {
        int n = 1;
        while (true)
        {
            Console.WriteLine($"  만듦: {n}");
            yield return n;
            n++;
        }
    }

    static void Main()
    {
        Console.WriteLine("앞에서 3개");
        foreach (int n in Naturals().Take(3))
        {
            Console.WriteLine($"받음: {n}");
        }

        Console.WriteLine("4의 배수 2개");
        foreach (int n in Naturals().Where(x => x % 4 == 0).Take(2))
        {
            Console.WriteLine($"받음: {n}");
        }
    }
}
```

**실행 결과**

```text
앞에서 3개
  만듦: 1
받음: 1
  만듦: 2
받음: 2
  만듦: 3
받음: 3
4의 배수 2개
  만듦: 1
  만듦: 2
  만듦: 3
  만듦: 4
받음: 4
  만듦: 5
  만듦: 6
  만듦: 7
  만듦: 8
받음: 8
```

- `Naturals()`는 `while (true)`인데도 프로그램이 멈추지 않고 끝났습니다. `Take(3)`이 세 개를 받은 뒤 더는 `MoveNext()`를 부르지 않으므로, `Naturals()`는 `yield return 3`에서 멈춘 채로 버려집니다.
- `만듦:`이 딱 필요한 만큼만 나옵니다. 처음에는 3까지, 두 번째에는 4의 배수 둘을 찾을 때까지인 8까지만 만들었습니다.
- `Where`도 같은 방식으로 하나씩 받아 검사합니다. 1, 2, 3은 조건에 맞지 않아 버리고 4를 넘긴 뒤, 다시 달라고 할 때 5부터 이어 갑니다.

끝없는 수열에 끝까지 꺼내는 메서드를 붙이면 프로그램이 영원히 끝나지 않습니다. `Naturals().ToList()`, `Naturals().Count()`, `Naturals().Sum()`, `Take` 없는 `foreach`는 모든 요소를 받으려고 `MoveNext()`를 끝없이 부릅니다. 실행하면 콘솔 창을 닫아야만 멈추므로 이런 코드는 실행하지 않습니다. 끝없는 수열은 항상 `Take`나 `break`처럼 멈출 곳과 함께 씁니다.

### 32-8 나만의 `Where` 만들기

Chapter 18의 18-11에서 `Where`가 호출될 때는 아무것도 검사하지 않고 `foreach`가 꺼낼 때 검사한다는 **지연 실행**을 보았습니다. 그때는 어떻게 그렇게 되는지 설명하지 않았는데, 답은 이터레이터입니다. `Where`와 같은 일을 하는 `MyWhere`를 이터레이터로 직접 만들어 18-11과 같은 실험을 해 봅니다.

`MyWhere`는 Chapter 16의 제네릭 메서드이고, 조건은 Chapter 17의 `Func<T, bool>`로 받습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<T> MyWhere<T>(IEnumerable<T> source, Func<T, bool> keep)
    {
        Console.WriteLine("  [MyWhere 시작]");
        foreach (T item in source)
        {
            Console.WriteLine($"  검사: {item}");
            if (keep(item))
            {
                yield return item;
            }
        }
        Console.WriteLine("  [MyWhere 끝]");
    }

    static void Main()
    {
        int[] scores = { 50, 90, 70 };

        IEnumerable<int> passed = MyWhere(scores, x => x >= 60);
        Console.WriteLine("MyWhere 호출 끝");

        scores[0] = 100;
        Console.WriteLine("scores[0]을 100으로 바꿈");

        foreach (int s in passed)
        {
            Console.WriteLine($"결과: {s}");
        }
    }
}
```

**실행 결과**

```text
MyWhere 호출 끝
scores[0]을 100으로 바꿈
  [MyWhere 시작]
  검사: 100
결과: 100
  검사: 90
결과: 90
  검사: 70
결과: 70
  [MyWhere 끝]
```

18-11에서 본 지연 실행의 특징이 `MyWhere`에서도 그대로 나타납니다.

- **호출할 때는 아무것도 검사하지 않습니다.** `MyWhere`가 이터레이터이므로 호출하면 몸체가 실행되지 않습니다. 그래서 `[MyWhere 시작]`보다 `MyWhere 호출 끝`이 먼저 나옵니다.
- **꺼내는 순간의 데이터를 봅니다.** 몸체는 `foreach`가 첫 `MoveNext()`를 부를 때 시작합니다. 그때는 이미 `scores[0]`이 100으로 바뀌었으므로 `검사: 100`이 나옵니다.
- **검사와 결과가 번갈아 나옵니다.** 조건에 맞는 요소를 하나 찾으면 `yield return`으로 넘기고 멈춥니다. `foreach` 본문이 실행된 뒤 다음 요소를 달라고 하면 그때 다음 검사를 합니다.
- `passed`를 `foreach`로 한 번 더 돌면 `GetEnumerator()`가 새 열거자를 만들어 몸체를 처음부터 다시 실행합니다. 18-11에서 두 번째 `foreach`가 검사를 다시 한 까닭입니다.

LINQ의 `Where`, `Select`, `Take`도 이와 같은 방식으로 동작합니다. 그래서 여러 개를 이어 붙여도 요소 하나가 체인 전체를 통과한 뒤에 다음 요소가 출발합니다.

### 32-9 멈췄다 이어 가는 메서드

지금까지는 이터레이터가 내어 주는 **값**에 관심을 두었습니다. 관점을 바꾸어 이터레이터를 **"`yield`에서 멈췄다가, 다음에 불리면 이어서 실행되는 메서드"**로 볼 수도 있습니다. 한 번에 끝까지 실행되는 일반 메서드와 달리, 실행을 여러 조각으로 나눠 조금씩 진행시킬 수 있는 메서드입니다.

이렇게 쓸 때는 내어 주는 값이 중요하지 않으므로 `yield return null;`로 "여기서 일단 멈춤"만 표시합니다. 값의 타입이 정해져 있지 않으므로 반환형은 제네릭이 아닌 `IEnumerator`를 씁니다. `IEnumerator`는 `System.Collections`에 있으므로 `using System.Collections;`가 필요합니다.

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Door()
    {
        Console.WriteLine("문 열기 시작");
        yield return null;
        Console.WriteLine("문 반쯤 열림");
        yield return null;
        Console.WriteLine("문 다 열림");
    }

    static void Main()
    {
        IEnumerator door = Door();
        int step = 1;
        while (door.MoveNext())
        {
            Console.WriteLine($"-- {step}단계 끝, 멈춤 --");
            step++;
        }
        Console.WriteLine("-- Door 끝 --");
    }
}
```

**실행 결과**

```text
문 열기 시작
-- 1단계 끝, 멈춤 --
문 반쯤 열림
-- 2단계 끝, 멈춤 --
문 다 열림
-- Door 끝 --
```

- `Door()`는 `yield return null;` 두 개로 세 조각으로 나뉩니다. `MoveNext()`를 한 번 부를 때마다 한 조각씩 실행됩니다.
- 조각과 조각 사이에 `Main`의 코드(`-- 1단계 끝, 멈춤 --`)가 끼어들었습니다. `Door()`가 멈춰 있는 동안 다른 일을 할 수 있다는 뜻입니다.
- 반환형이 `IEnumerator`이므로 `GetEnumerator()`를 거치지 않고 `Door()`가 돌려준 객체에 바로 `MoveNext()`를 부릅니다.

| 반환형 | 호출해서 받는 것 | 돌리는 방법 |
|---|---|---|
| `IEnumerable<T>` | 책 | `foreach`, LINQ, 또는 `GetEnumerator()` 뒤 `MoveNext()` |
| `IEnumerator` | 책갈피 | `MoveNext()`를 직접 부름 |

### 32-10 부르기만 해서는 실행되지 않는다

32-5에서 본 대로 이터레이터는 호출만 해서는 몸체가 실행되지 않습니다. `IEnumerator`를 돌려주는 메서드도 똑같습니다. 이 성질은 32-14에서 흔한 실수의 원인이 되므로 따로 확인해 둡니다.

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Door()
    {
        Console.WriteLine("문 열기 시작");
        yield return null;
        Console.WriteLine("문 반쯤 열림");
        yield return null;
        Console.WriteLine("문 다 열림");
    }

    static void Main()
    {
        Door();
        Console.WriteLine("Door()만 불렀다");

        IEnumerator door = Door();
        Console.WriteLine("Door()를 변수에 담았다");

        Console.WriteLine(door.MoveNext());
        Console.WriteLine(door.MoveNext());
        Console.WriteLine(door.MoveNext());
    }
}
```

**실행 결과**

```text
Door()만 불렀다
Door()를 변수에 담았다
문 열기 시작
True
문 반쯤 열림
True
문 다 열림
False
```

- `Door();`만 쓴 줄은 아무것도 출력하지 않았습니다. 열거자 객체가 만들어졌지만 아무도 `MoveNext()`를 부르지 않았고, 결과를 변수에 담지도 않았으므로 그대로 버려졌습니다. 빌드 오류도 경고도 나지 않습니다.
- 변수에 담은 `door`는 `MoveNext()`를 부를 때마다 한 조각씩 실행됩니다. 첫 두 번은 `yield return null;`에서 멈추며 `True`를 돌려주고, 세 번째는 마지막 조각을 실행한 뒤 몸체가 끝나 `False`를 돌려줍니다.
- `True`가 나온 횟수는 `yield return`을 지난 횟수와 같습니다. 조각은 셋이지만 `True`는 둘입니다.

### 32-11 프레임과 실행기

게임은 화면을 1초에 수십 번 새로 그리며 돌아갑니다. 화면을 한 번 그리는 단위를 **프레임**(frame)이라고 합니다. 1초에 60번 그리면 한 프레임은 약 0.017초입니다. 게임 프로그램은 프레임마다 입력을 읽고, 상태를 바꾸고, 화면을 그리는 일을 반복합니다. Chapter 19, 24에서 만든 게임 루프의 한 바퀴가 한 프레임입니다.

"문을 열기 시작하고, 다음 프레임에 반쯤 열고, 그다음 프레임에 다 연다"처럼 **여러 프레임에 걸친 일**은 한 번에 끝까지 실행되는 일반 메서드로 쓰기 어렵습니다. 진행 상황을 필드에 적어 두고 프레임마다 `if`로 나눠야 합니다. 32-9의 `Door()`를 쓰면 쉬워집니다. 게임 루프가 프레임마다 `MoveNext()`를 한 번씩 불러 주기만 하면, `Door()`는 한 프레임에 한 조각씩 진행됩니다.

이렇게 여러 프레임에 걸쳐 조금씩 실행되는 메서드를 **코루틴**(coroutine)이라고 하고, 코루틴의 `MoveNext()`를 프레임마다 불러 주는 쪽을 **실행기**라고 부르겠습니다. 아래 `for` 한 바퀴를 한 프레임으로 봅니다.

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Door()
    {
        Console.WriteLine("  문 열기 시작");
        yield return null;
        Console.WriteLine("  문 반쯤 열림");
        yield return null;
        Console.WriteLine("  문 다 열림");
    }

    static void Main()
    {
        IEnumerator door = Door();
        bool running = true;

        for (int frame = 1; frame <= 5; frame++)
        {
            Console.WriteLine($"프레임 {frame}");
            if (running)
            {
                running = door.MoveNext();
            }
        }
    }
}
```

**실행 결과**

```text
프레임 1
  문 열기 시작
프레임 2
  문 반쯤 열림
프레임 3
  문 다 열림
프레임 4
프레임 5
```

- 프레임마다 `Door()`가 한 조각씩 진행되었습니다. `yield return null;`은 "이번 프레임은 여기까지, 다음 프레임에 이어서"라는 뜻이 됩니다.
- 프레임 3에서 `MoveNext()`가 `false`를 돌려주어 `running`이 `false`가 되었습니다. 그 뒤로는 끝난 코루틴의 `MoveNext()`를 부르지 않습니다.
- `Door()` 안에는 프레임 번호나 진행 상황을 기억하는 코드가 없습니다. "어디까지 했는가"는 이터레이터가 스스로 기억하고, "언제 다음 조각을 실행할까"는 실행기가 정합니다.

### 32-12 기다림을 값으로 알리기

맞았을 때 캐릭터를 빨갛게 칠하고 **2프레임 뒤에** 원래 색으로 되돌리고 싶다고 합시다. `yield return null;`을 두 번 더 써도 되지만, 기다리는 프레임이 많아지면 줄이 끝없이 늘어납니다.

`yield return`이 내어 주는 값을 신호로 쓰면 깔끔해집니다. 코루틴은 "2프레임 기다려 줘"라는 뜻의 객체를 `yield return`으로 내어 주고, 실행기는 `Current`로 그 객체를 읽어 그만큼 `MoveNext()`를 건너뜁니다. 기다림을 나타내는 클래스 `WaitFrames`를 만들어 씁니다.

```csharp
using System;
using System.Collections;

class WaitFrames
{
    public int Count;

    public WaitFrames(int count)
    {
        Count = count;
    }
}

class Program
{
    static IEnumerator Flash()
    {
        Console.WriteLine("  빨간색으로 칠함");
        yield return new WaitFrames(2);
        Console.WriteLine("  흰색으로 되돌림");
    }

    static void Main()
    {
        IEnumerator routine = Flash();
        bool running = true;
        int wait = 0;

        for (int frame = 1; frame <= 5; frame++)
        {
            Console.WriteLine($"프레임 {frame}");

            if (!running)
            {
                continue;
            }
            if (wait > 0)
            {
                wait--;
                Console.WriteLine($"  기다리는 중, 남은 프레임 {wait}");
                continue;
            }

            running = routine.MoveNext();
            if (running && routine.Current is WaitFrames w)
            {
                wait = w.Count;
            }
        }
    }
}
```

**실행 결과**

```text
프레임 1
  빨간색으로 칠함
프레임 2
  기다리는 중, 남은 프레임 1
프레임 3
  기다리는 중, 남은 프레임 0
프레임 4
  흰색으로 되돌림
프레임 5
```

- 프레임 1에서 `Flash()`가 `빨간색으로 칠함`을 출력하고 `WaitFrames(2)`를 내어 준 채 멈춥니다. 실행기는 `routine.Current`로 그 객체를 읽어 `wait`를 2로 둡니다.
- 프레임 2, 3에서는 `wait`가 남아 있으므로 `MoveNext()`를 부르지 않고 `wait`만 하나씩 줄입니다.
- 프레임 4에서 `wait`가 0이므로 `MoveNext()`를 다시 부르고, `Flash()`가 멈춘 줄 다음인 `흰색으로 되돌림`부터 이어집니다. 몸체가 끝나 `running`이 `false`가 되므로 프레임 5에서는 아무것도 하지 않습니다.

실행기의 판단은 프레임마다 다음 순서로 이루어집니다.

```text
코루틴이 끝났나?            예 → 이번 프레임은 할 일 없음
        │ 아니오
기다릴 프레임이 남았나?      예 → wait를 1 줄이고 끝
        │ 아니오
MoveNext()로 한 조각 실행
        │
Current가 WaitFrames인가?    예 → wait = Count
```

- `routine.Current is WaitFrames w`는 Chapter 13의 13-8에서 배운 `is` 패턴입니다. "`Current`가 `WaitFrames`이면 `w`라는 이름으로 꺼낸다"는 뜻입니다. 제네릭이 아닌 `IEnumerator`의 `Current`는 `object` 타입이라 무엇이든 담겨 올 수 있으므로 이렇게 타입을 확인합니다.
- `yield return null;`이면 `Current`가 `null`이라 `is WaitFrames`가 거짓입니다. 그래서 `wait`가 0으로 남고, 다음 프레임에 바로 이어집니다.
- `running &&`를 앞에 둔 까닭은 끝난 열거자의 `Current`를 읽지 않기 위해서입니다.

`Flash()` 쪽에는 프레임을 세는 코드가 하나도 없습니다. 코루틴은 "얼마나 기다릴지"만 알리고, 실제로 세는 일은 실행기가 맡습니다.

### 32-13 여러 코루틴 함께 돌리기

게임에서는 여러 일이 동시에 진행됩니다. 플레이어가 깜빡이는 동안 문이 열리고, 몬스터도 움직입니다. 32-12의 실행기는 코루틴 하나만 돌리므로, 코루틴 여러 개를 맡아 프레임마다 모두 한 조각씩 진행시키는 `CoroutineRunner` 클래스로 바꿉니다.

| 멤버 | 하는 일 |
|---|---|
| `List<IEnumerator> routines` | 실행 중인 코루틴 목록 |
| `List<int> waits` | 각 코루틴이 기다릴 남은 프레임 수. `routines`와 같은 인덱스끼리 짝입니다. |
| `Start(IEnumerator routine)` | 코루틴을 목록에 넣어 실행을 시작합니다. |
| `Tick()` | 한 프레임에 한 번 불러, 모든 코루틴을 한 조각씩 진행시킵니다. |
| `Count` | 실행 중인 코루틴 수 |

```csharp
using System;
using System.Collections;
using System.Collections.Generic;

class WaitFrames
{
    public int Count;

    public WaitFrames(int count)
    {
        Count = count;
    }
}

class CoroutineRunner
{
    private List<IEnumerator> routines = new List<IEnumerator>();
    private List<int> waits = new List<int>();

    public int Count
    {
        get { return routines.Count; }
    }

    public void Start(IEnumerator routine)
    {
        routines.Add(routine);
        waits.Add(0);
    }

    public void Tick()
    {
        for (int i = 0; i < routines.Count; i++)
        {
            if (waits[i] > 0)
            {
                waits[i]--;
                continue;
            }

            IEnumerator routine = routines[i];
            if (routine.MoveNext())
            {
                if (routine.Current is WaitFrames w)
                {
                    waits[i] = w.Count;
                }
            }
            else
            {
                waits[i] = -1;
            }
        }

        for (int i = routines.Count - 1; i >= 0; i--)
        {
            if (waits[i] == -1)
            {
                routines.RemoveAt(i);
                waits.RemoveAt(i);
            }
        }
    }
}

class Program
{
    static IEnumerator Flash()
    {
        Console.WriteLine("  [Flash] 빨간색");
        yield return new WaitFrames(2);
        Console.WriteLine("  [Flash] 흰색");
    }

    static IEnumerator Blink(int times)
    {
        for (int i = 0; i < times; i++)
        {
            Console.WriteLine("  [Blink] 켜짐");
            yield return null;
            Console.WriteLine("  [Blink] 꺼짐");
            yield return null;
        }
    }

    static void Main()
    {
        CoroutineRunner runner = new CoroutineRunner();
        runner.Start(Flash());
        runner.Start(Blink(2));

        for (int frame = 1; frame <= 6; frame++)
        {
            Console.WriteLine($"프레임 {frame}");
            runner.Tick();
            Console.WriteLine($"  실행 중인 코루틴 {runner.Count}개");
        }
    }
}
```

**실행 결과**

```text
프레임 1
  [Flash] 빨간색
  [Blink] 켜짐
  실행 중인 코루틴 2개
프레임 2
  [Blink] 꺼짐
  실행 중인 코루틴 2개
프레임 3
  [Blink] 켜짐
  실행 중인 코루틴 2개
프레임 4
  [Flash] 흰색
  [Blink] 꺼짐
  실행 중인 코루틴 1개
프레임 5
  실행 중인 코루틴 0개
프레임 6
  실행 중인 코루틴 0개
```

- 프레임 1에서 두 코루틴이 모두 첫 조각을 실행했습니다. 한 프레임 안에서는 `Start`로 넣은 순서대로 진행됩니다.
- 프레임 2, 3에서 `Flash`는 2프레임을 기다리고, 그동안 `Blink`는 매 프레임 진행됩니다. 두 코루틴이 서로를 기다리지 않고 나란히 움직입니다.
- 프레임 4에서 `Flash`가 끝나 목록에서 빠지고 1개가 남습니다. 프레임 5에서 `Blink`의 `for`가 끝나 `MoveNext()`가 `false`가 되므로 0개가 됩니다.

`Tick()`은 두 단계로 나뉩니다.

1. 첫 `for`는 앞에서부터 돌며 각 코루틴을 진행시킵니다. `MoveNext()`가 `false`를 돌려준 코루틴은 바로 지우지 않고 `waits[i]`에 -1을 적어 "끝났음"을 표시만 합니다. 기다리는 프레임 수는 0 이상이므로 -1과 헷갈리지 않습니다.
2. 둘째 `for`는 뒤에서부터 돌며 -1이 적힌 코루틴을 두 목록에서 함께 지웁니다. 리스트에서 요소를 지우면 뒤의 요소들이 한 칸씩 앞으로 당겨지므로, 앞에서부터 돌며 지우면 당겨진 요소를 건너뛰게 됩니다. 뒤에서부터 돌면 아직 보지 않은 앞쪽 요소의 인덱스가 바뀌지 않습니다.

이제 코루틴을 하나 더 돌리고 싶으면 `runner.Start(...)` 한 줄이면 됩니다. 코루틴은 실행기가 언제 자신을 부르는지 모르고, 실행기는 코루틴 안에 무엇이 쓰여 있는지 모릅니다. 둘은 `MoveNext()`와 `Current`로만 이야기합니다.

### 32-14 Unity 코루틴과 맞대어 보기

Unity의 코루틴이 바로 이 구조입니다. Unity 엔진 안에 32-13의 `CoroutineRunner` 같은 실행기가 들어 있어서, 매 프레임 실행 중인 코루틴의 `MoveNext()`를 불러 줍니다. 우리가 쓴 `for (int frame ...)` 반복문과 `Tick()`을 엔진이 대신 해 주는 것입니다.

아래는 Unity 스크립트에서 맞았을 때 빨갛게 깜빡이는 코루틴입니다. Unity 코드라서 콘솔에서는 실행할 수 없으므로 읽기만 합니다.

```csharp
IEnumerator Flash()
{
    spriteRenderer.color = Color.red;
    yield return new WaitForSeconds(0.12f);
    spriteRenderer.color = Color.white;
}

void TakeDamage()
{
    StartCoroutine(Flash());
}
```

- `IEnumerator Flash()`와 `yield return`은 32-12의 `Flash()`와 똑같은 문법입니다.
- `StartCoroutine(Flash())`는 `runner.Start(Flash())`처럼 코루틴을 엔진의 실행기에 넘깁니다.
- `WaitForSeconds(0.12f)`는 `WaitFrames(2)`처럼 기다림을 알리는 객체인데, 프레임 수 대신 0.12초라는 시간으로 기다립니다.

| 이 장의 콘솔 코드 | Unity |
|---|---|
| `IEnumerator Flash()` | `IEnumerator Flash()` 그대로 |
| `runner.Start(Flash());` | `StartCoroutine(Flash());` |
| 실행기의 프레임 반복문과 `Tick()` | 엔진이 매 프레임 대신 실행 |
| `yield return null;` | 다음 프레임까지 기다림 |
| `yield return new WaitFrames(2);` | `yield return new WaitForSeconds(0.12f);` |
| `yield break;` | 코루틴을 그 자리에서 끝냄 |
| 목록에서 빼서 더 부르지 않기 | `StopCoroutine(...)` |

Unity에서 가장 흔한 실수는 코루틴 메서드를 `Flash();`처럼 그냥 부르는 것입니다. 32-10에서 본 대로 이터레이터는 부르기만 해서는 한 줄도 실행되지 않습니다. 오류도 경고도 나지 않아서 "깜빡임이 왜 안 나오지?" 하고 한참 헤매게 됩니다. 32-11의 실행기로 같은 실수를 재현해 봅니다.

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Flash()
    {
        Console.WriteLine("  빨간색");
        yield return null;
        Console.WriteLine("  흰색");
    }

    static void Main()
    {
        Flash();
        for (int frame = 1; frame <= 2; frame++)
        {
            Console.WriteLine($"프레임 {frame}");
        }

        Console.WriteLine("-- 실행기에 넘김 --");
        IEnumerator routine = Flash();
        bool running = true;
        for (int frame = 3; frame <= 5; frame++)
        {
            Console.WriteLine($"프레임 {frame}");
            if (running)
            {
                running = routine.MoveNext();
            }
        }
    }
}
```

**실행 결과**

```text
프레임 1
프레임 2
-- 실행기에 넘김 --
프레임 3
  빨간색
프레임 4
  흰색
프레임 5
```

- `Flash();`만 부른 뒤의 프레임 1, 2에서는 아무것도 출력되지 않았습니다. 열거자가 만들어졌지만 아무도 `MoveNext()`를 부르지 않았으므로 그대로 버려졌습니다.
- 열거자를 실행기에 넘긴 뒤에야 프레임 3에서 빨간색이 되고, 프레임 4에서 흰색으로 돌아왔습니다.
- Unity에서도 똑같습니다. 코루틴은 반드시 `StartCoroutine(Flash());`처럼 실행기에 넘겨야 실행됩니다.

Unity 2D 과정 Chapter 20의 20-4 「피격 깜빡임」에 나오는 `DamageFlash`가 이 `Flash()`와 같은 구조의 코루틴입니다. Unity의 대기 객체와 `async`와의 비교는 Chapter 33에서 다룹니다.

## 연습문제

### 쉬움

#### 1. 열거자로 몬스터 목록 돌기

`"슬라임"`, `"고블린"`, `"오크"`가 든 `List<string>`을 만들고, `foreach`를 쓰지 않고 `GetEnumerator()`, `MoveNext()`, `Current`로 돌면서 번호와 함께 출력하세요.

**입력 예**

없음

**출력 예**

```text
1: 슬라임
2: 고블린
3: 오크
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> monsters = new List<string> { "슬라임", "고블린", "오크" };

        IEnumerator<string> e = monsters.GetEnumerator();
        int number = 1;
        while (e.MoveNext())
        {
            Console.WriteLine($"{number}: {e.Current}");
            number++;
        }
    }
}
```

`MoveNext()`가 `true`인 동안 `Current`를 읽습니다. 번호는 반복 밖에서 만든 변수 `number`를 회차마다 1씩 늘려 붙입니다.

</details>

#### 2. 배열과 리스트를 함께 받는 메서드

`IEnumerable<int>`와 기준값 `limit`를 받아, 기준값 이상인 요소의 개수를 돌려주는 `CountAtLeast` 메서드를 만드세요. 배열 `{ 40, 75, 90, 60 }`과 리스트 `{ 55, 80 }`을 각각 넘겨 60 이상인 점수의 개수를 출력합니다.

**입력 예**

없음

**출력 예**

```text
배열: 3개
리스트: 1개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int CountAtLeast(IEnumerable<int> values, int limit)
    {
        int count = 0;
        foreach (int v in values)
        {
            if (v >= limit)
            {
                count++;
            }
        }
        return count;
    }

    static void Main()
    {
        int[] scoreArray = { 40, 75, 90, 60 };
        List<int> scoreList = new List<int> { 55, 80 };

        Console.WriteLine($"배열: {CountAtLeast(scoreArray, 60)}개");
        Console.WriteLine($"리스트: {CountAtLeast(scoreList, 60)}개");
    }
}
```

배열과 `List<int>`는 모두 `IEnumerable<int>`를 구현하므로 같은 메서드에 넣을 수 있습니다. 메서드 안에서는 `foreach`로 하나씩 꺼내기만 합니다.

</details>

#### 3. 짝수 이터레이터

1부터 `max`까지의 짝수만 내어 주는 이터레이터 `Evens(int max)`를 만들고, `Evens(7)`의 결과를 `foreach`로 출력하세요. 리스트를 만들어 돌려주지 말고 `yield return`을 쓰세요.

**입력 예**

없음

**출력 예**

```text
2
4
6
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<int> Evens(int max)
    {
        for (int i = 1; i <= max; i++)
        {
            if (i % 2 == 0)
            {
                yield return i;
            }
        }
    }

    static void Main()
    {
        foreach (int n in Evens(7))
        {
            Console.WriteLine(n);
        }
    }
}
```

짝수일 때만 `yield return`을 지나므로 2, 4, 6만 내어 줍니다. `for`를 `int i = 2; i <= max; i += 2`로 바꿔도 결과는 같습니다.

</details>

#### 4. 출력 순서 예측하기

아래 프로그램의 출력을 실행하기 전에 예측해 적으세요. `C`가 출력되는지와 그 이유도 적으세요.

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Steps()
    {
        Console.WriteLine("A");
        yield return 1;
        Console.WriteLine("B");
        yield break;
        Console.WriteLine("C");
    }

    static void Main()
    {
        IEnumerator s = Steps();
        Console.WriteLine("시작");
        while (s.MoveNext())
        {
            Console.WriteLine($"값 {s.Current}");
        }
        Console.WriteLine("끝");
    }
}
```

**입력 예**

없음

**출력 예**

```text
시작
A
값 1
B
끝
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Steps()
    {
        Console.WriteLine("A");
        yield return 1;
        Console.WriteLine("B");
        yield break;
        Console.WriteLine("C");
    }

    static void Main()
    {
        IEnumerator s = Steps();
        Console.WriteLine("시작");
        while (s.MoveNext())
        {
            Console.WriteLine($"값 {s.Current}");
        }
        Console.WriteLine("끝");
    }
}
```

- `Steps()`를 호출해도 몸체는 실행되지 않으므로 `시작`이 먼저 나옵니다.
- 첫 `MoveNext()`가 `A`를 출력하고 `yield return 1;`에서 멈춥니다. `Current`가 1이므로 `값 1`이 나옵니다.
- 두 번째 `MoveNext()`가 `B`를 출력하고 `yield break;`에서 이터레이터를 끝내며 `false`를 돌려줍니다. 그래서 `while`이 끝나고 `끝`이 나옵니다.
- `C`는 출력되지 않습니다. `yield break;` 뒤의 줄에는 실행이 닿을 수 없으므로 빌드할 때 다음 경고가 나옵니다.

**빌드 경고**

```text
Program.cs(12,9): warning CS0162: 접근할 수 없는 코드가 있습니다.
```

</details>

#### 5. 1프레임씩 쉬며 깜빡이기

32-12의 실행기로 `Blink()` 코루틴을 돌리세요. `Blink()`는 `켜짐`과 `꺼짐`을 번갈아 두 번씩 출력하고, 출력할 때마다 `yield return new WaitFrames(1);`로 1프레임을 쉽니다. 프레임은 8까지 돌리고, 실행기의 `기다리는 중` 출력 줄은 빼세요.

**입력 예**

없음

**출력 예**

```text
프레임 1
  켜짐
프레임 2
프레임 3
  꺼짐
프레임 4
프레임 5
  켜짐
프레임 6
프레임 7
  꺼짐
프레임 8
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections;

class WaitFrames
{
    public int Count;

    public WaitFrames(int count)
    {
        Count = count;
    }
}

class Program
{
    static IEnumerator Blink()
    {
        for (int i = 0; i < 2; i++)
        {
            Console.WriteLine("  켜짐");
            yield return new WaitFrames(1);
            Console.WriteLine("  꺼짐");
            yield return new WaitFrames(1);
        }
    }

    static void Main()
    {
        IEnumerator routine = Blink();
        bool running = true;
        int wait = 0;

        for (int frame = 1; frame <= 8; frame++)
        {
            Console.WriteLine($"프레임 {frame}");

            if (!running)
            {
                continue;
            }
            if (wait > 0)
            {
                wait--;
                continue;
            }

            running = routine.MoveNext();
            if (running && routine.Current is WaitFrames w)
            {
                wait = w.Count;
            }
        }
    }
}
```

`WaitFrames(1)`을 내어 주면 실행기가 다음 한 프레임을 건너뛰므로 출력이 두 프레임마다 한 번씩 나옵니다. `yield`는 `for` 안에 있어도 되고, 멈췄다 이어 갈 때 반복 변수 `i`도 그대로 기억됩니다.

</details>

### 보통

#### 6. 끝없는 피보나치 수열

1, 1, 2, 3, 5, 8, …처럼 앞의 두 수를 더해 다음 수를 만드는 피보나치 수열을 끝없이 내어 주는 이터레이터 `Fibonacci()`를 만드세요. `Take(10)`으로 앞의 10개를 꺼내 한 줄에 공백으로 이어 출력합니다.

**입력 예**

없음

**출력 예**

```text
1 1 2 3 5 8 13 21 34 55
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static IEnumerable<int> Fibonacci()
    {
        int a = 1;
        int b = 1;
        while (true)
        {
            yield return a;
            int next = a + b;
            a = b;
            b = next;
        }
    }

    static void Main()
    {
        Console.WriteLine(string.Join(" ", Fibonacci().Take(10)));
    }
}
```

`a`와 `b`에 연속한 두 수를 들고 있다가, `a`를 내어 준 뒤 한 칸씩 앞으로 밀어 줍니다. `while (true)`여도 `Take(10)`이 10개를 받은 뒤 더 달라고 하지 않으므로 프로그램이 끝납니다. `string.Join`은 배열뿐 아니라 `IEnumerable<int>`도 받습니다.

</details>

#### 7. 나만의 `Select` 만들기

요소마다 변환 함수를 적용해 내어 주는 제네릭 이터레이터 `MySelect<T, R>(IEnumerable<T> source, Func<T, R> convert)`를 만드세요. 변환할 때마다 `  변환: 요소`를 출력해, 레벨 배열 `{ 1, 2, 3 }`을 필요 경험치(레벨 × 100)로 바꾸는 과정이 지연 실행됨을 보이세요.

**입력 예**

없음

**출력 예**

```text
MySelect 호출 끝
  변환: 1
100
  변환: 2
200
  변환: 3
300
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<R> MySelect<T, R>(IEnumerable<T> source, Func<T, R> convert)
    {
        foreach (T item in source)
        {
            Console.WriteLine($"  변환: {item}");
            yield return convert(item);
        }
    }

    static void Main()
    {
        int[] levels = { 1, 2, 3 };

        IEnumerable<int> needExp = MySelect(levels, x => x * 100);
        Console.WriteLine("MySelect 호출 끝");

        foreach (int exp in needExp)
        {
            Console.WriteLine(exp);
        }
    }
}
```

`MySelect`를 호출한 시점에는 변환이 하나도 일어나지 않아 `MySelect 호출 끝`이 먼저 나옵니다. 그 뒤 `foreach`가 값을 달라고 할 때마다 요소 하나를 변환해 넘기므로 `변환`과 결과가 번갈아 나옵니다. `R`은 `convert`가 돌려주는 타입으로 정해지며, 여기서는 `int`입니다.

</details>

#### 8. 한 글자씩 나오는 대사

문자열 한 줄을 입력받아, 한 프레임에 한 글자씩 늘려 가며 출력하는 코루틴 `Typewriter(string text)`를 만드세요. 모든 글자를 출력한 다음 프레임에 `출력 끝`을 출력하고 코루틴이 끝납니다. 실행기는 코루틴이 끝날 때까지 프레임을 돌립니다.

**입력 예**

```text
고블린!
```

**출력 예**

```text
프레임 1
  고
프레임 2
  고블
프레임 3
  고블린
프레임 4
  고블린!
프레임 5
  출력 끝
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections;

class Program
{
    static IEnumerator Typewriter(string text)
    {
        string shown = "";
        foreach (char c in text)
        {
            shown += c;
            Console.WriteLine($"  {shown}");
            yield return null;
        }
        Console.WriteLine("  출력 끝");
    }

    static void Main()
    {
        string text = Console.ReadLine() ?? "";

        IEnumerator routine = Typewriter(text);
        bool running = true;
        int frame = 0;

        while (running)
        {
            frame++;
            Console.WriteLine($"프레임 {frame}");
            running = routine.MoveNext();
        }
    }
}
```

`foreach` 안의 `yield return null;`이 글자 하나마다 프레임을 나눕니다. 지역 변수 `shown`은 멈춰 있는 동안에도 유지되므로 글자가 계속 쌓입니다. 실행기는 프레임 수를 미리 정하지 않고 `MoveNext()`가 `false`를 돌려줄 때까지 돕니다.

</details>

### 어려움

#### 9. 실행기에 `WaitUntil` 추가하기

조건이 참이 될 때까지 기다리는 `WaitUntil` 클래스를 만들고, 32-12의 실행기가 `WaitFrames`와 `WaitUntil`을 모두 처리하도록 고치세요. `WaitUntil`은 `Func<bool>` 타입의 `Condition`을 가지며, 실행기는 `Condition()`이 `true`를 돌려주는 프레임에 코루틴을 이어서 진행합니다.

보스 방 문 코루틴 `BossDoor()`는 `문: 열쇠 2개가 필요하다`를 출력하고, 정적 필드 `keys`가 2 이상이 될 때까지 기다렸다가 `문: 열렸다`를 출력합니다. 그 뒤 1프레임을 쉬고 `드래곤 등장`을 출력합니다. `Main`은 프레임 2와 4에서 `keys`를 1씩 늘리며 6프레임을 돌립니다.

**입력 예**

없음

**출력 예**

```text
프레임 1
  문: 열쇠 2개가 필요하다
프레임 2
  열쇠 획득, 1개
프레임 3
프레임 4
  열쇠 획득, 2개
  문: 열렸다
프레임 5
프레임 6
  드래곤 등장
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections;

class WaitFrames
{
    public int Count;

    public WaitFrames(int count)
    {
        Count = count;
    }
}

class WaitUntil
{
    public Func<bool> Condition;

    public WaitUntil(Func<bool> condition)
    {
        Condition = condition;
    }
}

class Program
{
    static int keys = 0;

    static IEnumerator BossDoor()
    {
        Console.WriteLine("  문: 열쇠 2개가 필요하다");
        yield return new WaitUntil(() => keys >= 2);
        Console.WriteLine("  문: 열렸다");
        yield return new WaitFrames(1);
        Console.WriteLine("  드래곤 등장");
    }

    static void Main()
    {
        IEnumerator routine = BossDoor();
        bool running = true;
        int wait = 0;
        WaitUntil? until = null;

        for (int frame = 1; frame <= 6; frame++)
        {
            Console.WriteLine($"프레임 {frame}");
            if (frame == 2 || frame == 4)
            {
                keys++;
                Console.WriteLine($"  열쇠 획득, {keys}개");
            }

            if (!running)
            {
                continue;
            }
            if (wait > 0)
            {
                wait--;
                continue;
            }
            if (until != null)
            {
                if (!until.Condition())
                {
                    continue;
                }
                until = null;
            }

            running = routine.MoveNext();
            if (running && routine.Current is WaitFrames w)
            {
                wait = w.Count;
            }
            else if (running && routine.Current is WaitUntil u)
            {
                until = u;
            }
        }
    }
}
```

- 실행기는 지금 기다리는 `WaitUntil`을 `until`에 들고 있습니다. 없을 때는 `null`이므로 타입을 `WaitUntil?`로 둡니다.
- 프레임마다 `until.Condition()`을 불러 거짓이면 그 프레임을 넘기고, 참이 되면 `until`을 비운 뒤 `MoveNext()`로 이어 갑니다.
- 람다 `() => keys >= 2`는 정적 필드 `keys`를 읽으므로, 부를 때마다 그 순간의 열쇠 개수로 검사합니다. 프레임 4에서 열쇠가 2개가 되자 같은 프레임에 문이 열렸습니다.

</details>

#### 10. 코루틴 안에서 코루틴 기다리기

코루틴이 다른 코루틴을 `yield return`으로 내어 주면, 실행기가 그 코루틴을 끝까지 먼저 실행한 뒤에 원래 코루틴을 이어 가도록 만드세요. `Stack<IEnumerator>`를 쓰고, 꼭대기의 코루틴만 진행시킵니다.

- 내어 준 값이 `IEnumerator`이면 스택에 넣고 같은 프레임에 바로 첫 조각을 실행합니다.
- 꼭대기의 코루틴이 끝나면 스택에서 빼고 같은 프레임에 아래 코루틴을 이어서 실행합니다.
- 그 밖의 값(`null`)을 내어 주면 그 프레임은 끝납니다.

`Battle()`은 `전투 시작`을 출력하고 `Attack()`을 기다린 뒤 `첫 공격 끝`을, 한 번 더 기다린 뒤 `전투 끝`을 출력합니다. `Attack()`은 `검을 든다`를 출력하고 한 프레임 쉰 뒤 `내리친다`를 출력합니다. 스택이 빌 때까지 프레임을 돌립니다.

**입력 예**

없음

**출력 예**

```text
프레임 1
  [Battle] 전투 시작
  [Attack] 검을 든다
프레임 2
  [Attack] 내리친다
  [Battle] 첫 공격 끝
  [Attack] 검을 든다
프레임 3
  [Attack] 내리친다
  [Battle] 전투 끝
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections;
using System.Collections.Generic;

class Program
{
    static IEnumerator Attack()
    {
        Console.WriteLine("  [Attack] 검을 든다");
        yield return null;
        Console.WriteLine("  [Attack] 내리친다");
    }

    static IEnumerator Battle()
    {
        Console.WriteLine("  [Battle] 전투 시작");
        yield return Attack();
        Console.WriteLine("  [Battle] 첫 공격 끝");
        yield return Attack();
        Console.WriteLine("  [Battle] 전투 끝");
    }

    static void Main()
    {
        Stack<IEnumerator> stack = new Stack<IEnumerator>();
        stack.Push(Battle());
        int frame = 0;

        while (stack.Count > 0)
        {
            frame++;
            Console.WriteLine($"프레임 {frame}");

            while (stack.Count > 0)
            {
                IEnumerator top = stack.Peek();
                if (!top.MoveNext())
                {
                    stack.Pop();
                    continue;
                }
                if (top.Current is IEnumerator child)
                {
                    stack.Push(child);
                    continue;
                }
                break;
            }
        }
    }
}
```

- 안쪽 `while`이 한 프레임의 일입니다. 꼭대기가 끝나면 `Pop`하고 `continue`로 아래 코루틴을 이어 가고, 자식을 내어 주면 `Push`하고 `continue`로 자식을 바로 시작합니다. `null`을 내어 주면 `break`로 그 프레임을 마칩니다.
- `Battle()`은 `yield return Attack();`에서 멈춘 채 스택 아래에 남아 있다가, `Attack()`이 끝나 빠지면 그다음 줄부터 이어집니다.
- 가장 나중에 시작한 코루틴이 먼저 끝나야 하므로 Chapter 25의 `Stack<T>`가 알맞습니다.

</details>

---

[<< 이전 문서](./31-attribute.md) / [다음 문서 >>](./33-unity-coroutine-async.md)

[상위 문서로 돌아가기](./README.md)

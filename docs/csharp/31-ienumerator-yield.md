# Chapter 31 IEnumerator와 yield

## 학습 목표
- `foreach`가 안에서 `IEnumerator`의 `MoveNext`와 `Current`로 돌아간다는 것을 설명할 수 있다.
- `yield return`, `yield break`로 값을 하나씩 내어 주는 메서드를 작성할 수 있다.
- `yield`로 "멈췄다가 다음에 이어서 실행되는 메서드"를 만들고, 반복문으로 한 단계씩 진행시켜 Unity 코루틴의 원리를 설명할 수 있다.

## 본문

### 31-1 foreach의 속

Chapter 07과 23에서 `foreach`로 배열과 `List`를 돌았습니다. `foreach`는 사실 **열거자**(Enumerator)라는 객체를 꺼내 쓰는 문법입니다. 열거자는 `IEnumerator` 인터페이스를 구현하고, 두 가지만 할 줄 압니다.

| 멤버 | 하는 일 |
|---|---|
| `MoveNext()` | 다음 칸으로 이동한다. 이동했으면 `true`, 더 없으면 `false` |
| `Current` | 지금 칸의 값 |

아래를 실행해 `foreach` 없이도 같은 결과가 나오는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> items = new List<string> { "Sword", "Shield", "Potion" };

        IEnumerator<string> e = items.GetEnumerator();
        while (e.MoveNext())
        {
            Console.WriteLine(e.Current);
        }
    }
}
```

**예상 출력**

```text
Sword
Shield
Potion
```

**코드 해석**
- `items.GetEnumerator()`가 열거자를 돌려줍니다. 처음에는 첫 칸 **앞**에 있습니다.
- `MoveNext()`를 부를 때마다 한 칸씩 가고, 세 번째 다음에는 `false`가 되어 `while`이 끝납니다.
- `foreach (string item in items)`는 컴파일러가 이 `while` 코드로 바꿔 줍니다.

### 31-2 yield return

열거자를 직접 클래스로 만들려면 코드가 깁니다. **`yield return`**을 쓰면 메서드 하나로 열거자를 만들 수 있습니다. 반환 타입을 `IEnumerable<T>` 또는 `IEnumerator<T>`로 두고, 값을 내어 줄 자리에 `yield return 값;`을 씁니다. 이런 메서드를 **이터레이터**(Iterator)라고 합니다.

이터레이터의 중요한 성질은 **값을 한꺼번에 만들지 않는다**는 것입니다. `yield return`에서 값을 하나 내어 주고 **그 자리에서 멈춰** 있다가, 다음 `MoveNext()` 때 **멈춘 바로 다음 줄부터** 이어서 실행합니다. 아래를 실행해 "만드는 중"과 "받음"이 번갈아 나오는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static IEnumerable<int> Countdown(int from)
    {
        for (int i = from; i > 0; i--)
        {
            Console.WriteLine($"[만드는 중] {i}");
            yield return i;
        }
        Console.WriteLine("[끝]");
    }

    static void Main()
    {
        foreach (int n in Countdown(3))
        {
            Console.WriteLine($"[받음] {n}");
        }
    }
}
```

**예상 출력**

```text
[만드는 중] 3
[받음] 3
[만드는 중] 2
[받음] 2
[만드는 중] 1
[받음] 1
[끝]
```

**코드 해석**
- `Countdown`은 리스트를 만들어 돌려주지 않습니다. `foreach`가 값을 달라고 할 때마다 다음 `yield return`까지만 실행합니다.
- `for` 문의 `i` 값은 멈춰 있는 동안에도 기억됩니다. 그래서 다음에 `3` 다음 `2`가 나옵니다.
- 마지막 `yield return` 뒤에 `MoveNext()`가 한 번 더 불리면 남은 줄(`[끝]`)을 실행하고 `false`를 돌려줍니다.

**`yield break;`**는 이터레이터를 그 자리에서 끝냅니다. 일반 메서드의 `return;`과 비슷합니다.

```csharp
static IEnumerable<int> UntilNegative(int[] values)
{
    foreach (int v in values)
    {
        if (v < 0)
        {
            yield break;   // 음수를 만나면 끝
        }
        yield return v;
    }
}
// UntilNegative(new[] { 3, 5, -1, 7 })는 3, 5만 내어 준다
```

### 31-3 멈췄다 이어 가는 메서드

31-2에서는 `yield return`으로 **값**을 내어 주는 데 집중했습니다. 관점을 바꾸면 이터레이터는 **"중간에 멈췄다가 다음에 이어서 실행되는 메서드"**입니다. 내어 주는 값이 중요하지 않을 때는 `yield return null;`로 "여기서 일단 멈춤"만 표시하기도 합니다. 이때 반환 타입은 제네릭이 아닌 `IEnumerator`를 많이 씁니다. `using System.Collections;`가 필요합니다.

아래를 실행해 두 가지를 확인해 보세요. 첫째, `Door()`를 **부르기만 해서는 본문이 한 줄도 실행되지 않습니다.** 둘째, `MoveNext()`를 부를 때마다 다음 `yield`까지만 진행합니다.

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
        Console.WriteLine("Door()를 불렀다");

        Console.WriteLine(door.MoveNext());
        Console.WriteLine(door.MoveNext());
        Console.WriteLine(door.MoveNext());
    }
}
```

**예상 출력**

```text
Door()를 불렀다
문 열기 시작
True
문 반쯤 열림
True
문 다 열림
False
```

**코드 해석**
- `Door()` 호출은 열거자 객체만 만들고 끝납니다. 그래서 `"Door()를 불렀다"`가 먼저 나옵니다.
- 첫 `MoveNext()`가 첫 `yield return null;`까지 실행하고 `true`를 돌려줍니다.
- 세 번째 `MoveNext()`는 마지막 줄을 실행하고 메서드가 끝났으므로 `false`입니다.

### 31-4 콘솔로 만드는 코루틴 실행기

게임은 **프레임**마다 화면을 다시 그리며 돌아갑니다. "빨갛게 칠하고, 2프레임 뒤에 원래 색으로"처럼 **시간에 걸친 일**을 쓰고 싶을 때, 31-3의 성질을 쓰면 됩니다. 매 프레임 `MoveNext()`를 한 번씩 불러 주는 반복문만 있으면, 메서드는 `yield`에서 멈춰 있다가 다음 프레임에 이어집니다.

아래는 그 반복문(실행기)을 직접 만든 예입니다. `yield return`으로 `WaitFrames` 객체를 내어 주면 실행기가 그 프레임 수만큼 `MoveNext()`를 건너뜁니다. 실행해 2프레임과 3프레임을 쉬고 4프레임에 이어지는지 확인해 보세요.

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

**예상 출력**

```text
프레임 1
  빨간색으로 칠함
프레임 2
프레임 3
프레임 4
  흰색으로 되돌림
프레임 5
```

**코드 해석**
- `for` 한 바퀴가 게임의 한 프레임입니다. 실행기는 매 프레임 "기다리는 중인가, 아니면 `MoveNext()`를 부를까"를 정합니다.
- `routine.Current`는 방금 `yield return`으로 내어 준 값입니다. `is WaitFrames w`는 "그 값이 `WaitFrames`면 `w`라는 이름으로 꺼낸다"는 뜻입니다.
- `yield return null;`이었다면 `Current`가 `null`이라 기다림 없이 **다음 프레임**에 바로 이어집니다.
- `Flash` 메서드 쪽에는 프레임을 세는 코드가 전혀 없습니다. 기다리는 일은 실행기가 맡았습니다.

**Unity의 코루틴이 바로 이 구조입니다.** 우리가 만든 `for` 반복문과 `wait` 계산을 Unity 엔진이 대신 해 줍니다.

| 이 장의 콘솔 코드 | Unity |
|---|---|
| `IEnumerator Flash()` | 똑같이 `IEnumerator Flash()` |
| 실행기의 `for` + `MoveNext()` | `StartCoroutine(Flash());` |
| `yield return null;` | 다음 프레임까지 기다림 |
| `yield return new WaitFrames(2);` | `yield return new WaitForSeconds(0.12f);` (시간으로 기다림) |
| `yield break;` | 코루틴을 그 자리에서 끝냄 |
| `running = false`로 더 부르지 않기 | `StopCoroutine(...)`, `StopAllCoroutines()` |

> **자주 하는 실수.** Unity에서 `Flash();`처럼 코루틴 메서드를 그냥 부르면 31-3처럼 **아무 일도 일어나지 않습니다.** 오류도 나지 않으니 찾기 어렵습니다. 반드시 `StartCoroutine(Flash());`로 실행기에 넘겨야 합니다. 2D 과정 Chapter 20의 피격 깜빡임이 이 장의 `Flash`와 같은 코드입니다.

이 장에서는 열거자·이터레이터·`yield`로 만드는 단계 실행까지입니다. Unity의 `WaitForSeconds`, `WaitUntil` 같은 대기 객체와 `async`와의 비교는 Chapter 32에서 다룹니다.

### 연습문제

**문제 1**
- 문제: `1`부터 `max`까지 짝수만 내어 주는 이터레이터 `Evens(int max)`를 만들고, `foreach`로 출력하세요.
- 입력: 없음. `Evens(7)` 호출
- 출력:
  ```text
  2
  4
  6
  ```
- 조건: 반환 타입 `IEnumerable<int>`, `yield return` 사용. 리스트를 만들어 돌려주지 말 것

**문제 2**
- 문제: 아래 코드의 출력을 실행 전에 예측해 적고, 실행해서 맞춰 보세요.
  ```csharp
  static IEnumerator Steps()
  {
      Console.WriteLine("A");
      yield return 1;
      Console.WriteLine("B");
      yield break;
      Console.WriteLine("C");
  }

  // Main
  IEnumerator s = Steps();
  Console.WriteLine("시작");
  while (s.MoveNext())
  {
      Console.WriteLine($"값 {s.Current}");
  }
  Console.WriteLine("끝");
  ```
- 입력: 없음
- 출력: 직접 예측해 적기
- 조건: `C`가 출력되는지와 그 이유도 적을 것

**문제 3**
- 문제: 31-4 실행기에 `Blink()` 코루틴을 넣으세요. `Blink`는 `"켜짐"`, `"꺼짐"`을 번갈아 세 번씩 출력하고, 출력마다 1프레임씩 쉽니다. 실행기의 프레임 수는 12로 늘리세요.
- 입력: 없음
- 출력: `켜짐`과 `꺼짐` 사이마다 `프레임 N` 줄이 두 개씩 끼어 있으면 성공
- 조건: `for` 문 안에서 `yield return new WaitFrames(1);` 사용

### 정답 포인트

- 문제 1: `for (int i = 1; i <= max; i++) { if (i % 2 == 0) yield return i; }`
- 문제 2: `시작`, `A`, `값 1`, `B`, `끝`. `yield break`에서 이터레이터가 끝나 `MoveNext()`가 `false`를 돌려주므로 `C`는 실행되지 않는다. 컴파일러가 `C` 줄에 "접근할 수 없는 코드" 경고를 띄운다
- 문제 3: `for (int i = 0; i < 3; i++) { Console.WriteLine("  켜짐"); yield return new WaitFrames(1); Console.WriteLine("  꺼짐"); yield return new WaitFrames(1); }` 후 `IEnumerator routine = Blink();`
- 공통: `yield`가 있는 메서드는 부르기만 해서는 실행되지 않는다. 누군가 `MoveNext()`를 불러 줘야 한 단계씩 진행하고, Unity에서는 `StartCoroutine`이 그 역할을 한다

---

[상위 문서로 돌아가기](./README.md)

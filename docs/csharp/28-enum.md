# Chapter 28 enum

## 학습 목표
- `enum`으로 이름 붙은 선택지 타입을 만들고, 숫자나 문자열 대신 쓰는 이유를 설명할 수 있다.
- `enum` 값을 `switch`로 나누고, 정수·문자열과 서로 바꿀 수 있다.
- `enum`을 상태 변수와 `Dictionary` 키로 써서 게임 상태와 아이템 종류를 다룰 수 있다.

## 본문

### 28-1 enum 만들기

게임에는 "정해진 몇 가지 중 하나"인 값이 많습니다. 캐릭터 상태는 대기·이동·공격 중 하나이고, 방향은 위·아래·왼쪽·오른쪽 중 하나입니다. 이것을 `int state = 2;`처럼 숫자로 두면 `2`가 무엇인지 코드만 봐서는 알 수 없고, `state = 7;`처럼 없는 값을 넣어도 컴파일러가 막지 않습니다. 문자열 `"Attack"`으로 두면 `"Atack"`처럼 오타가 나도 실행해 봐야 압니다.

**`enum`**(열거형)은 이런 선택지에 **이름을 붙인 타입**입니다. `enum 타입이름 { 이름1, 이름2, ... }`로 선언하고, 값은 `타입이름.이름`으로 씁니다. 오타를 내면 컴파일 오류가 나므로 실행 전에 잡힙니다.

아래를 실행해 상태 값이 이름 그대로 출력되는지 확인해 보세요.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

class Program
{
    static void Main()
    {
        PlayerState state = PlayerState.Idle;
        Console.WriteLine(state);

        state = PlayerState.Attack;
        Console.WriteLine(state);

        Console.WriteLine(state == PlayerState.Attack);
    }
}
```

**예상 출력**

```text
Idle
Attack
True
```

**코드 해석**
- `enum PlayerState { ... }`는 클래스 바깥에 선언했습니다. 클래스 안에 선언해도 됩니다.
- `PlayerState state`는 `PlayerState` 타입 변수입니다. 이 변수에는 `Idle`, `Move`, `Attack` 셋 중 하나만 들어갑니다.
- `Console.WriteLine(state)`는 숫자가 아니라 **이름**을 출력합니다.
- `==`로 같은 값인지 비교할 수 있습니다.

### 28-2 enum과 switch

`enum`은 Chapter 05의 `switch`와 잘 맞습니다. 선택지가 고정되어 있으니 `case`마다 하나씩 처리하면 됩니다. 아래를 실행해 상태마다 다른 문장이 나오는지 확인해 보세요.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

class Program
{
    static void PrintAction(PlayerState state)
    {
        switch (state)
        {
            case PlayerState.Idle:
                Console.WriteLine("가만히 서 있다");
                break;
            case PlayerState.Move:
                Console.WriteLine("걷는다");
                break;
            case PlayerState.Attack:
                Console.WriteLine("칼을 휘두른다");
                break;
            default:
                Console.WriteLine("알 수 없는 상태");
                break;
        }
    }

    static void Main()
    {
        PrintAction(PlayerState.Move);
        PrintAction(PlayerState.Attack);
    }
}
```

**예상 출력**

```text
걷는다
칼을 휘두른다
```

**코드 해석**
- `case PlayerState.Move:`처럼 `case` 뒤에 `enum` 값을 씁니다.
- 메서드 매개변수 타입을 `PlayerState`로 두면, 호출하는 쪽도 정해진 이름만 넘길 수 있습니다.
- 나중에 `enum`에 선택지를 추가하고 `case`를 빠뜨리면 `default`로 갑니다. `default`에 안내 문구를 두면 빠뜨린 것을 알아채기 쉽습니다.

### 28-3 정수·문자열과 바꾸기

`enum` 값 안쪽은 사실 **정수**입니다. 따로 정하지 않으면 첫 이름이 `0`, 다음이 `1`, `2` 순서로 붙습니다. `(int)state`처럼 캐스팅하면 숫자를 얻고, `(PlayerState)1`처럼 반대로 캐스팅하면 `enum` 값을 얻습니다. 숫자를 직접 정할 수도 있습니다. `Gold = 10`처럼 이름 뒤에 `= 값`을 붙입니다.

문자열에서 `enum`으로 바꿀 때는 **`Enum.TryParse`**를 씁니다. Chapter 24의 `TryGetValue`처럼 성공하면 `true`를 돌려주고, `out` 변수에 결과를 담습니다.

아래를 실행해 숫자와 이름이 서로 바뀌는지 확인해 보세요.

```csharp
using System;

enum Rank
{
    Bronze,
    Silver,
    Gold = 10
}

class Program
{
    static void Main()
    {
        Console.WriteLine((int)Rank.Bronze);
        Console.WriteLine((int)Rank.Silver);
        Console.WriteLine((int)Rank.Gold);

        Rank fromNumber = (Rank)1;
        Console.WriteLine(fromNumber);

        if (Enum.TryParse("Gold", out Rank fromText))
        {
            Console.WriteLine(fromText);
        }

        if (!Enum.TryParse("Diamond", out Rank wrong))
        {
            Console.WriteLine("없는 등급");
        }
    }
}
```

**예상 출력**

```text
0
1
10
Silver
Gold
없는 등급
```

**코드 해석**
- `Bronze`, `Silver`는 자동으로 `0`, `1`입니다. `Gold`는 `= 10`으로 직접 정했습니다.
- `(Rank)1`은 숫자 `1`에 해당하는 `Silver`입니다.
- `Enum.TryParse("Gold", out Rank fromText)`는 문자열을 `Rank`로 바꿉니다. `"Diamond"`처럼 없는 이름이면 `false`입니다.

> **주의: 중간에 끼워 넣기.** 저장 파일이나 Unity Inspector는 `enum`을 **숫자**로 저장합니다. `Bronze, Silver, Gold` 사이에 `Platinum`을 끼워 넣으면 뒤쪽 숫자가 밀려, 예전에 `Gold`로 저장한 값이 다른 등급으로 읽힐 수 있습니다. 새 선택지는 **맨 뒤에 추가**하거나, 처음부터 `= 숫자`로 고정해 두세요.

### 28-4 enum으로 게임 상태와 아이템 다루기

`enum`은 **상태 변수**로 가장 많이 씁니다. "지금 상태가 무엇이냐"에 따라 같은 입력에도 다르게 반응하게 만듭니다. 또 Chapter 24의 `Dictionary` 키로 쓰면, 문자열 키보다 오타 걱정이 없습니다.

아래는 함정 하나가 `Idle → Warning → Active → Idle` 순서로 상태를 바꾸고, 아이템 개수를 `enum` 키로 세는 예입니다. 실행해 상태가 차례로 바뀌는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

enum TrapPhase
{
    Idle,
    Warning,
    Active
}

enum ItemType
{
    Potion,
    Key,
    Coin
}

class Program
{
    static TrapPhase Next(TrapPhase phase)
    {
        switch (phase)
        {
            case TrapPhase.Idle: return TrapPhase.Warning;
            case TrapPhase.Warning: return TrapPhase.Active;
            default: return TrapPhase.Idle;
        }
    }

    static void Main()
    {
        TrapPhase phase = TrapPhase.Idle;
        for (int turn = 1; turn <= 4; turn++)
        {
            Console.WriteLine($"{turn}턴: {phase}");
            phase = Next(phase);
        }

        Dictionary<ItemType, int> bag = new Dictionary<ItemType, int>();
        bag[ItemType.Coin] = 30;
        bag[ItemType.Potion] = 2;

        foreach (KeyValuePair<ItemType, int> pair in bag)
        {
            Console.WriteLine($"{pair.Key} x{pair.Value}");
        }
    }
}
```

**예상 출력**

```text
1턴: Idle
2턴: Warning
3턴: Active
4턴: Idle
Coin x30
Potion x2
```

**코드 해석**
- `Next`는 현재 상태를 받아 다음 상태를 돌려줍니다. `case` 안에서 `return`하면 `break`가 필요 없습니다.
- `Dictionary<ItemType, int>`는 키가 `ItemType`입니다. `bag["Coin"]`처럼 문자열을 넣으면 컴파일 오류가 납니다.
- `foreach`로 돌면 `KeyValuePair`의 `Key`, `Value`로 꺼낼 수 있습니다. 이 예에서는 넣은 순서대로 나왔지만, `Dictionary`는 순서를 보장하지 않습니다.

| 방식 | 예 | 장점 | 문제 |
|---|---|---|---|
| 숫자 | `state = 2` | 짧다 | 뜻을 알 수 없고 없는 값도 들어감 |
| 문자열 | `state = "Attack"` | 읽힌다 | 오타를 실행해야 앎 |
| `enum` | `state = PlayerState.Attack` | 읽히고, 오타는 컴파일 오류 | 선택지 추가 시 `switch` 점검 필요 |

> **Unity에서는** 클래스 안에 `public enum Phase { Idle, Warning, Active, Recover }`처럼 선언하고, `[SerializeField] Phase phase;` 필드를 두면 Inspector에 드롭다운 메뉴로 나옵니다. 2D 과정 Chapter 26의 함정(`Trap`)이 이 장의 `enum` 상태 변수를 그대로 씁니다. 상태가 많고 상태마다 코드가 길어지면 Chapter 17처럼 상태를 클래스로 나누는 상태 패턴으로 넘어갑니다. 클래스 안에 선언한 `enum`은 바깥에서 `Trap.Phase.Active`처럼 클래스 이름을 앞에 붙여 씁니다.

이 장에서는 `enum` 선언·`switch`·변환·상태 변수까지입니다. 여러 값을 한 번에 켜고 끄는 `[Flags]` 비트 플래그는 다루지 않습니다.

### 연습문제

**문제 1**
- 문제: 네 방향을 나타내는 `Direction` enum(`Up`, `Down`, `Left`, `Right`)을 만들고, 방향마다 화살표 문자를 출력하세요.
- 입력: 없음. `Direction.Left`와 `Direction.Up`을 차례로 넘깁니다.
- 출력:
  ```text
  ←
  ↑
  ```
- 조건: `switch`와 `default` 사용

**문제 2**
- 문제: 문자열로 받은 난이도 이름을 `Difficulty` enum(`Easy`, `Normal`, `Hard`)으로 바꾸고, 정수값도 함께 출력하세요. 없는 이름이면 안내 문구를 출력하세요.
- 입력: `Console.ReadLine()`으로 한 줄. 예: `Hard`
- 출력: `Hard = 2` (없는 이름 입력 시 `잘못된 난이도`)
- 조건: `Enum.TryParse`와 `(int)` 캐스팅 사용

**문제 3**
- 문제: 문이 `Closed → Opening → Open → Closing → Closed` 순서로 바뀌는 상태 머신을 만들고, 5턴 동안 상태를 출력하세요.
- 입력: 없음
- 출력:
  ```text
  Closed
  Opening
  Open
  Closing
  Closed
  ```
- 조건: `DoorState` enum과, 현재 상태를 받아 다음 상태를 돌려주는 메서드 사용

### 정답 포인트

- 문제 1: `static void PrintArrow(Direction d) { switch (d) { case Direction.Up: Console.WriteLine("↑"); break; ... default: ... } }`
- 문제 2: `if (Enum.TryParse(input, out Difficulty d)) Console.WriteLine($"{d} = {(int)d}"); else Console.WriteLine("잘못된 난이도");`
- 문제 3: `Next(DoorState s)`의 `switch`에서 다음 상태를 `return`하고, `for` 5번 안에서 출력 후 `state = Next(state);`
- 공통: 정해진 선택지는 숫자·문자열 대신 `enum`으로 두고, 선택지를 추가하면 맨 뒤에 붙이고 `switch`를 다시 점검한다

---

[상위 문서로 돌아가기](./README.md)

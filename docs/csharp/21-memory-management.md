# Chapter 21 메모리 관리

## 학습 목표

- 스택 메모리와 힙이 각각 무엇을 담는지 그림으로 설명할 수 있다.
- 값 형식과 참조 형식을 구분하고, 대입, 메서드 전달, `==` 비교의 결과를 미리 예측할 수 있다.
- `string`이 바뀌지 않는 참조 형식이라는 점을 설명하고, 긴 문자열을 `StringBuilder`로 만들 수 있다.
- 가비지 컬렉터가 하는 일과 하지 못하는 일을 설명할 수 있다.
- `using` 문과 `using` 선언으로 파일 같은 자원을 확실히 정리할 수 있다.
- `StreamWriter`, `StreamReader`로 파일을 한 줄씩 쓰고 읽을 수 있다.
- 내 클래스에 `IDisposable`을 구현해 `using`과 함께 쓸 수 있다.

## 본문

### 21-1 스택과 힙, 값과 참조

프로그램이 실행되는 동안 변수와 객체는 모두 메모리 어딘가에 놓입니다. C# 프로그램이 쓰는 메모리는 크게 두 곳으로 나누어 생각합니다.

- **스택 메모리**: 메서드가 호출될 때 그 메서드의 지역 변수 칸이 차곡차곡 쌓이는 곳입니다. 메서드가 끝나면 그 메서드의 칸 묶음이 통째로 치워집니다. 줄여서 **스택**이라고도 부릅니다.
- **힙**: `new`로 만든 객체가 놓이는 곳입니다. 객체는 메서드가 끝나도 바로 사라지지 않고, 아무도 쓰지 않게 되었을 때 정리됩니다. 정리하는 방법은 21-8에서 봅니다.

`Main` 안에 다음 두 줄이 있다고 해 봅니다.

```csharp
int gold = 500;
Player hero = new Player();
```

메모리 그림은 이렇습니다.

```text
스택 (Main의 칸)                    힙
┌───────────────────┐
│ gold │    500     │
├───────────────────┤              ┌──────────────┐
│ hero │     ●──────┼────────────▶ │ Player 객체  │
└───────────────────┘              │ Hp = 0       │
                                   └──────────────┘
```

- `gold` 칸에는 값 `500`이 그대로 들어 있습니다.
- `hero` 칸에는 객체가 들어 있지 않습니다. 힙에 있는 `Player` 객체가 어디 있는지 알려 주는 **참조**만 들어 있습니다. 그림의 `●──▶` 화살표가 참조입니다. Chapter 09에서 "객체 변수는 객체를 가리킨다"고 한 것이 바로 이 모양입니다.

이처럼 변수 칸에 값 자체가 들어가는 타입을 **값 형식**, 변수 칸에 참조가 들어가고 실제 객체는 힙에 있는 타입을 **참조 형식**이라고 합니다. `int`는 값 형식이고, `class`로 만든 `Player`는 참조 형식입니다.

두 형식의 차이는 대입할 때 드러납니다. 대입은 언제나 "변수 칸에 든 것을 복사"합니다.

- 값 형식: 칸에 든 것이 값이므로 값이 복사됩니다. 복사본을 바꿔도 원본은 그대로입니다.
- 참조 형식: 칸에 든 것이 참조이므로 참조가 복사됩니다. 두 변수가 같은 객체 하나를 가리키게 됩니다.

Chapter 30에서 `struct`로 만든 `Vec2`도 값 형식입니다. `Vec2 b = a;` 뒤에 `b.X`를 바꿔도 `a`가 그대로였던 것은 변수 칸 안에 필드들이 통째로 들어 있고, 대입이 그 칸의 내용을 복사했기 때문입니다. 그때 그림에 적어 두었던 스택과 힙이 위에서 본 두 곳입니다. 여기서는 필드 하나만 있는 가장 작은 `struct`로 같은 실험을 다시 해 봅니다.

`struct Point`와 `class Player`를 나란히 놓고 똑같이 대입한 뒤 복사본 쪽만 바꿔 봅니다.

```csharp
using System;

struct Point
{
    public int X;
}

class Player
{
    public int Hp;
}

class Program
{
    static void Main()
    {
        Point a = new Point();
        a.X = 10;
        Point b = a;
        b.X = 99;
        Console.WriteLine(a.X);
        Console.WriteLine(b.X);

        Player p1 = new Player();
        p1.Hp = 100;
        Player p2 = p1;
        p2.Hp = 50;
        Console.WriteLine(p1.Hp);
        Console.WriteLine(p2.Hp);
    }
}
```

**실행 결과**

```text
10
99
50
50
```

- `Point`는 `struct`이므로 `Point b = a;`는 `a` 칸의 내용 `X = 10`을 `b` 칸에 통째로 복사합니다. 그 뒤 `b.X = 99;`는 `b` 칸만 바꾸므로 `a.X`는 `10`, `b.X`는 `99`입니다.
- `Player`는 `class`이므로 `Player p2 = p1;`은 참조만 복사합니다. `p1`과 `p2`가 같은 객체를 가리키므로 `p2.Hp = 50;`으로 바꾼 값이 `p1.Hp`로 읽어도 `50`입니다.

`Point` 쪽을 그림으로 보면 다음과 같습니다. 두 변수 모두 스택에 있고, 힙은 쓰지 않습니다.

```text
Point b = a; 직후                  b.X = 99; 직후
스택                               스택
┌──────────────────┐               ┌──────────────────┐
│ a │   X = 10     │               │ a │   X = 10     │
├──────────────────┤               ├──────────────────┤
│ b │   X = 10     │ ← 통째로 복사  │ b │   X = 99     │ ← b만 바뀜
└──────────────────┘               └──────────────────┘
```

`Player` 쪽은 객체가 힙에 하나뿐이고, 두 변수가 그 하나를 가리킵니다. `p2.Hp = 50;`은 그 하나뿐인 객체의 `Hp`를 `100`에서 `50`으로 바꿉니다.

```text
Player p2 = p1; 뒤 p2.Hp = 50; 직후
스택                       힙
┌────────────────┐
│ p1 │    ●──────┼───┐     ┌──────────────┐
├────────────────┤   ├───▶ │ Player 객체  │
│ p2 │    ●──────┼───┘     │ Hp = 100→50  │ ← 하나뿐인 객체가 바뀜
└────────────────┘         └──────────────┘
```

| | 값 형식 | 참조 형식 |
|---|---|---|
| 변수 칸에 든 것 | 값 자체 | 객체를 가리키는 참조 |
| 실제 데이터가 있는 곳 | 변수 칸 안 | 힙 |
| 대입하면 | 값이 복사되어 따로 존재 | 참조가 복사되어 같은 객체를 공유 |
| 예 | `int`, `struct Point` | `class Player` |

스택과 힙은 두 개의 보관함으로 생각하면 쉽습니다. 스택은 메서드마다 하나씩 받는 책상 서랍이고, 메서드가 끝나면 서랍을 비웁니다. 힙은 큰 창고이고, 서랍에는 창고 물건의 위치를 적은 쪽지만 넣어 둡니다. 쪽지를 복사하면 같은 물건의 위치가 적힌 쪽지가 하나 더 생길 뿐, 물건이 늘어나지는 않습니다.

### 21-2 값 형식과 참조 형식

지금까지 배운 타입을 두 가지로 나누면 다음과 같습니다.

| 값 형식 | 참조 형식 |
|---|---|
| `int`, `long` | `class`로 만든 타입: `Player`, `Monster` |
| `float`, `double` | 배열: `int[]`, `Player[]` |
| `bool` | `string` |
| `char` | `List<T>` |
| `struct`로 만든 타입 | 인터페이스 타입: `IComparable<T>` |

어느 쪽인지 헷갈릴 때는 Visual Studio에서 타입 이름 위에 마우스를 올려 봅니다. 뜨는 설명의 첫 단어가 `struct`이면 값 형식, `class`이면 참조 형식입니다.

| 마우스를 올린 곳 | 설명 창의 첫 줄 |
|---|---|
| `int` | `struct System.Int32` |
| `double` | `struct System.Double` |
| `string` | `class System.String` |
| `List<int>`의 `List` | `class System.Collections.Generic.List<T>` |

`int`는 사실 `System.Int32`라는 `struct`를 부르는 짧은 이름입니다. 그래서 `int`가 값 형식입니다. `double`, `bool`, `char`도 모두 `struct`입니다.

네 가지 타입을 똑같이 "복사한 뒤 복사본만 바꾸기"로 시험해 봅니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int gold = 100;
        int goldCopy = gold;
        goldCopy = 0;

        bool alive = true;
        bool aliveCopy = alive;
        aliveCopy = false;

        int[] scores = { 10, 20, 30 };
        int[] scoresCopy = scores;
        scoresCopy[0] = 0;

        List<string> bag = new List<string>();
        bag.Add("포션");
        List<string> bagCopy = bag;
        bagCopy.Add("검");

        Console.WriteLine($"gold: {gold}");
        Console.WriteLine($"alive: {alive}");
        Console.WriteLine($"scores[0]: {scores[0]}");
        Console.WriteLine($"bag.Count: {bag.Count}");
    }
}
```

**실행 결과**

```text
gold: 100
alive: True
scores[0]: 0
bag.Count: 2
```

- `int`와 `bool`은 값 형식이라 복사본 `goldCopy`, `aliveCopy`를 바꿔도 원본 `gold`, `alive`는 처음 값 그대로입니다.
- 배열과 `List<string>`은 참조 형식이라 `scoresCopy`, `bagCopy`가 원본과 같은 객체를 가리킵니다. 그래서 복사본으로 바꾼 내용이 원본으로 읽어도 보입니다. `bagCopy.Add("검")`을 했는데 `bag.Count`가 `2`가 되었습니다.
- 변수 이름에 `Copy`를 붙였다고 객체가 복사되는 것은 아닙니다. 참조 형식에서 `=`는 언제나 참조만 복사합니다.

`string`도 참조 형식인데, 위와 같은 실험을 하면 원본이 바뀌지 않습니다. 이 특별한 점은 21-6에서 봅니다.

### 21-3 메서드에 넘길 때

메서드를 호출하면 인자의 값이 매개변수 칸으로 복사됩니다. Chapter 08에서 본 **값 전달**입니다. 이 규칙은 값 형식이든 참조 형식이든 똑같습니다. 다른 점은 무엇이 복사되느냐입니다.

- 값 형식을 넘기면 값이 복사됩니다. 메서드가 매개변수를 바꿔도 호출한 쪽 변수는 그대로입니다.
- 참조 형식을 넘기면 참조가 복사됩니다. 매개변수와 호출한 쪽 변수가 같은 객체를 가리키므로, 메서드가 그 객체의 필드를 바꾸면 호출한 쪽에서도 바뀐 값이 보입니다.
- 그런데 메서드 안에서 매개변수에 새 객체를 대입하면, 바뀌는 것은 매개변수 칸뿐입니다. 호출한 쪽 변수는 여전히 원래 객체를 가리킵니다. 호출한 쪽 변수까지 바꾸려면 `ref`로 넘깁니다.

네 경우를 한 프로그램으로 확인합니다.

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void HealValue(int hp)
    {
        hp = 100;
    }

    static void HealPlayer(Player p)
    {
        p.Hp = 100;
    }

    static void ReplacePlayer(Player p)
    {
        p = new Player("Kim", 999);
    }

    static void ReplacePlayerRef(ref Player p)
    {
        p = new Player("Kim", 999);
    }

    static void Main()
    {
        int hp = 30;
        HealValue(hp);
        Console.WriteLine($"1) int를 넘긴 뒤: {hp}");

        Player hero = new Player("Jinwoo", 30);
        HealPlayer(hero);
        Console.WriteLine($"2) 객체를 넘겨 Hp를 바꾼 뒤: {hero.Name} {hero.Hp}");

        ReplacePlayer(hero);
        Console.WriteLine($"3) 매개변수에 새 객체를 넣은 뒤: {hero.Name} {hero.Hp}");

        ReplacePlayerRef(ref hero);
        Console.WriteLine($"4) ref로 넘겨 새 객체를 넣은 뒤: {hero.Name} {hero.Hp}");
    }
}
```

**실행 결과**

```text
1) int를 넘긴 뒤: 30
2) 객체를 넘겨 Hp를 바꾼 뒤: Jinwoo 100
3) 매개변수에 새 객체를 넣은 뒤: Jinwoo 100
4) ref로 넘겨 새 객체를 넣은 뒤: Kim 999
```

네 호출을 메모리 그림으로 따라가 봅니다.

**1) `HealValue(hp)`**: 값 `30`이 매개변수 `hp` 칸에 복사됩니다. 메서드는 자기 칸만 `100`으로 바꾸고 끝나며, 칸은 메서드와 함께 사라집니다.

```text
스택
┌──────────────────────────┐
│ HealValue │ hp │  100    │ ← 메서드 칸만 바뀜, 메서드가 끝나면 사라짐
├──────────────────────────┤
│ Main      │ hp │  30     │ ← 그대로
└──────────────────────────┘
```

**2) `HealPlayer(hero)`**: `hero` 칸의 참조가 매개변수 `p` 칸에 복사됩니다. `p.Hp = 100;`은 `p`가 가리키는 객체를 바꾸는데, 그 객체는 `hero`가 가리키는 객체와 같습니다.

```text
스택                              힙
┌───────────────────────┐
│ HealPlayer │ p │  ●───┼───┐     ┌──────────────┐
├───────────────────────┤   ├───▶ │ Name = Jinwoo│
│ Main     │ hero │ ●───┼───┘     │ Hp = 100     │ ← 같은 객체가 바뀜
└───────────────────────┘         └──────────────┘
```

**3) `ReplacePlayer(hero)`**: `p = new Player("Kim", 999);`는 힙에 새 객체를 만들고 `p` 칸의 화살표만 새 객체로 돌립니다. `hero` 칸의 화살표는 그대로입니다. 메서드가 끝나면 `p` 칸이 사라지고, `Kim` 객체는 아무도 가리키지 않게 됩니다.

```text
스택                                 힙
┌──────────────────────────┐         ┌──────────────┐
│ ReplacePlayer │ p │ ●────┼───────▶ │ Name = Kim   │ ← 새 객체
├──────────────────────────┤         │ Hp = 999     │
│ Main       │ hero │ ●────┼───┐     └──────────────┘
└──────────────────────────┘   │     ┌──────────────┐
                               └───▶ │ Name = Jinwoo│ ← hero는 여전히 여기
                                     │ Hp = 100     │
                                     └──────────────┘
```

**4) `ReplacePlayerRef(ref hero)`**: `ref`로 넘기면 매개변수 `p`가 `hero` 칸 자체를 가리킵니다. 그래서 `p = new Player(...)`가 `hero` 칸의 화살표를 새 객체로 돌립니다.

| 넘긴 것 | 매개변수 칸에 복사되는 것 | 메서드가 바꾼 것 | 호출한 쪽에서 보이는 결과 |
|---|---|---|---|
| `int` 값 | 값 | 매개변수 칸 | 그대로 |
| 객체 참조 | 참조 | 객체의 필드 | 바뀜 |
| 객체 참조 | 참조 | 매개변수 칸의 화살표 | 그대로 |
| `ref` 객체 참조 | 호출한 쪽 변수 칸 자체 | 호출한 쪽 변수 칸의 화살표 | 새 객체로 바뀜 |

"참조 형식은 메서드에 넘기면 다 바뀐다"고 외우면 3)에서 틀립니다. 메서드가 바꾼 것이 객체인지, 매개변수 칸인지를 그림으로 따져 보면 결과를 정확히 맞힐 수 있습니다.

### 21-4 배열과 리스트 안의 값

Chapter 07에서 `int[] b = a;` 뒤에 `b[0]`을 바꾸면 `a[0]`도 바뀌는 것을 보았습니다. 배열은 참조 형식이므로 `a`와 `b`가 힙에 있는 배열 하나를 같이 가리키기 때문입니다.

```text
스택                      힙
┌──────────────┐
│ a │   ●──────┼───┐     ┌────┬────┬────┐
├──────────────┤   ├───▶ │ 1  │ 2  │ 3  │  int 배열 하나
│ b │   ●──────┼───┘     └────┴────┴────┘
└──────────────┘
```

`int` 배열의 각 칸에는 값이 들어 있습니다. 그러면 `Player` 배열의 각 칸에는 무엇이 들어 있을까요? `Player`가 참조 형식이므로 배열 칸에는 `Player` 객체가 아니라 참조가 들어 있습니다.

```text
스택                       힙
┌───────────────┐          ┌─────┬─────┐
│ party │  ●────┼────────▶ │  ●  │  ●  │  Player[] 배열
└───────────────┘          └──┼──┴──┼──┘
                              ▼     ▼
                        ┌────────┐ ┌────────┐
                        │ Jinwoo │ │ Kim    │  Player 객체 두 개
                        │ Hp 100 │ │ Hp 80  │
                        └────────┘ └────────┘
```

그래서 새 배열을 만들고 `for`로 칸을 하나씩 옮겨 담아도, 옮겨지는 것은 참조뿐입니다. 배열은 두 개가 되지만 `Player` 객체는 여전히 두 개입니다.

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        Player[] party = new Player[2];
        party[0] = new Player("Jinwoo", 100);
        party[1] = new Player("Kim", 80);

        Player[] copy = new Player[party.Length];
        for (int i = 0; i < party.Length; i++)
        {
            copy[i] = party[i];
        }

        copy[0].Hp = 0;
        copy[1] = new Player("Lee", 70);

        Console.WriteLine($"party[0]: {party[0].Name} {party[0].Hp}");
        Console.WriteLine($"party[1]: {party[1].Name} {party[1].Hp}");
        Console.WriteLine($"copy[0]: {copy[0].Name} {copy[0].Hp}");
        Console.WriteLine($"copy[1]: {copy[1].Name} {copy[1].Hp}");
    }
}
```

**실행 결과**

```text
party[0]: Jinwoo 0
party[1]: Kim 80
copy[0]: Jinwoo 0
copy[1]: Lee 70
```

- `copy[0].Hp = 0;`은 `copy[0]`이 가리키는 객체를 바꿉니다. 그 객체는 `party[0]`이 가리키는 `Jinwoo` 객체와 같으므로 `party[0].Hp`도 `0`입니다.
- `copy[1] = new Player("Lee", 70);`은 `copy` 배열의 칸 하나에 다른 참조를 넣습니다. `party` 배열은 별개의 배열이므로 `party[1]`은 여전히 `Kim`을 가리킵니다.

마지막 상태를 그리면 이렇습니다.

```text
힙
party 배열 ┌─────┬─────┐        copy 배열 ┌─────┬─────┐
           │  ●  │  ●  │                  │  ●  │  ●  │
           └──┼──┴──┼──┘                  └──┼──┴──┼──┘
              │     ▼                        │     ▼
              │  ┌────────┐                  │  ┌────────┐
              │  │ Kim    │                  │  │ Lee    │
              │  │ Hp 80  │                  │  │ Hp 70  │
              │  └────────┘                  │  └────────┘
              ▼                              │
           ┌────────┐                        │
           │ Jinwoo │ ◀──────────────────────┘
           │ Hp 0   │  두 배열이 함께 가리키는 객체
           └────────┘
```

`List<Player>`도 같습니다. 리스트의 각 칸에는 참조가 들어 있으므로, 리스트를 다른 리스트로 옮겨 담아도 객체는 공유됩니다. 객체까지 따로 갖고 싶다면 `new Player(party[i].Name, party[i].Hp)`처럼 새 객체를 만들어 담아야 합니다. 반대로 `struct Point`의 배열이라면 각 칸에 값이 통째로 들어 있으므로, 칸을 옮겨 담으면 값이 복사됩니다.

### 21-5 `==` 비교

`==`도 변수 칸에 든 것을 비교합니다.

- 값 형식은 칸에 값이 있으므로 값을 비교합니다. `5 == 5`는 `True`입니다.
- 참조 형식은 칸에 참조가 있으므로 참조를 비교합니다. 같은 객체를 가리키면 `True`, 내용이 똑같아도 다른 객체면 `False`입니다.

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        Player a = new Player("Kim", 100);
        Player b = new Player("Kim", 100);
        Player c = a;

        Console.WriteLine($"a == b: {a == b}");
        Console.WriteLine($"a == c: {a == c}");
        Console.WriteLine($"필드끼리 비교: {a.Name == b.Name && a.Hp == b.Hp}");

        int x = 5;
        int y = 5;
        Console.WriteLine($"x == y: {x == y}");
    }
}
```

**실행 결과**

```text
a == b: False
a == c: True
필드끼리 비교: True
x == y: True
```

```text
스택                      힙
┌──────────────┐
│ a │   ●──────┼───┐     ┌──────────┐
├──────────────┤   ├───▶ │ Kim, 100 │ ← 객체 1
│ c │   ●──────┼───┘     └──────────┘
├──────────────┤         ┌──────────┐
│ b │   ●──────┼───────▶ │ Kim, 100 │ ← 객체 2
└──────────────┘         └──────────┘
```

- `a`와 `b`는 `new`를 두 번 해서 만든 서로 다른 객체입니다. 이름과 체력이 같아도 `a == b`는 `False`입니다.
- `c`는 `a`의 참조를 복사했으므로 같은 객체를 가리킵니다. `a == c`는 `True`입니다.
- 내용이 같은지 알고 싶으면 필드를 하나씩 비교합니다. `Name`은 `string`이라 `==`가 글자를 비교하는데, 그 이유는 21-6에서 봅니다.
- `int`는 값 형식이라 `x == y`가 값 `5`와 `5`를 비교해 `True`입니다.

필드만 있는 `struct`끼리는 `==`를 쓸 수 없습니다. `Point` 두 개를 `a == b`로 비교하면 `error CS0019: '==' 연산자는 'Point' 및 'Point' 형식의 피연산자에 적용할 수 없습니다.`라는 빌드 오류가 납니다. `struct` 값을 한 번에 비교할 때는 Chapter 30에서 본 `a.Equals(b)`를 쓰거나 `a.X == b.X`처럼 필드를 비교합니다.

### 21-6 `string`은 바뀌지 않는 참조 형식

`string`은 `class System.String`이므로 참조 형식입니다. 그런데 `string`에는 다른 참조 형식과 다른 성질이 두 가지 있습니다.

- 한번 만든 문자열 객체의 글자는 절대 바뀌지 않습니다. 글자를 바꾸는 것처럼 보이는 연산은 모두 새 문자열 객체를 만들어 돌려줍니다. 이런 성질을 **불변**이라고 합니다.
- `string`끼리 `==`를 쓰면 참조가 아니라 글자를 비교합니다. Chapter 04에서 `name == "Kim"`이 글자가 같으면 `True`였던 이유입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string a = "용사";
        string b = a;
        b += "!";
        Console.WriteLine($"a: {a}");
        Console.WriteLine($"b: {b}");

        string c = "용";
        c += "사";
        Console.WriteLine($"a == c: {a == c}");

        string name = "kim";
        name.ToUpper();
        Console.WriteLine($"ToUpper()만 부른 뒤: {name}");
        name = name.ToUpper();
        Console.WriteLine($"결과를 대입한 뒤: {name}");
    }
}
```

**실행 결과**

```text
a: 용사
b: 용사!
a == c: True
ToUpper()만 부른 뒤: kim
결과를 대입한 뒤: KIM
```

- `string b = a;` 직후에는 `a`와 `b`가 같은 `"용사"` 객체를 가리킵니다. `b += "!";`는 그 객체를 고치지 않고, `"용사!"`라는 새 문자열 객체를 만들어 `b`에 대입합니다. 그래서 `a`는 `용사` 그대로입니다.
- `c`는 `"용"`에 `"사"`를 이어 새로 만든 문자열이라 `a`와 다른 객체입니다. 그래도 `string`의 `==`는 글자를 비교하므로 `a == c`는 `True`입니다.
- `ToUpper()`는 `name`을 고치지 않고 대문자로 바꾼 새 문자열을 돌려줍니다. 돌려받은 값을 버리면 `name`은 그대로입니다. Chapter 03의 `Trim`, `Replace`, `ToLower`도 모두 같습니다.

```text
string b = a; 직후                  b += "!"; 직후
스택            힙                  스택            힙
┌─────────┐                         ┌─────────┐
│ a │ ●───┼─┐   ┌────────┐          │ a │ ●───┼───▶ ┌────────┐
├─────────┤ ├─▶ │ "용사" │          ├─────────┤     │ "용사" │ ← 그대로
│ b │ ●───┼─┘   └────────┘          │ b │ ●───┼─┐   └────────┘
└─────────┘                         └─────────┘ │   ┌─────────┐
                                                └─▶ │ "용사!" │ ← 새 객체
                                                    └─────────┘
```

문자열의 글자 하나를 직접 바꾸려고 하면 빌드 오류가 납니다. `string s = "abc";` 다음에 `s[0] = 'X';`라고 쓰면 `error CS0200: 속성 또는 인덱서 'string.this[int]'은(는) 읽기 전용이므로 할당할 수 없습니다.`가 나옵니다. `s[0]`으로 글자를 읽을 수는 있어도 쓸 수는 없습니다.

불변이라서 생기는 비용도 있습니다. `+`나 `+=`로 문자열을 이을 때마다 앞의 글자를 모두 복사한 새 문자열이 만들어집니다.

```csharp
string s = "";
s += "1";   // 새 문자열 "1"
s += "2";   // 새 문자열 "12"     ("1"은 이제 아무도 안 씀)
s += "3";   // 새 문자열 "123"    ("12"는 이제 아무도 안 씀)
```

세 번 이으면 문자열 객체가 세 개 만들어지고, 마지막 것 하나만 쓰입니다. 몇 번 잇는 정도는 괜찮지만, 반복문에서 수천 번 이으면 복사하는 글자 수와 버려지는 객체가 크게 늘어납니다. 이 문제를 푸는 도구가 `StringBuilder`입니다.

### 21-7 `StringBuilder`

**`StringBuilder`**는 글자를 계속 덧붙여 문자열을 만드는 객체입니다. 안에 넉넉한 글자 칸을 두고 그 칸에 글자를 이어 쓰므로, 덧붙일 때마다 새 문자열을 만들지 않습니다. 다 만든 뒤 `ToString()`을 한 번 불러 `string`으로 받습니다. 파일 맨 위에 `using System.Text;`를 적어야 쓸 수 있습니다.

| 멤버 | 하는 일 |
|---|---|
| `new StringBuilder()` | 빈 `StringBuilder`를 만든다 |
| `Append(값)` | 값을 글자로 바꿔 뒤에 붙인다. `string`, `int`, `char` 등 무엇이든 된다 |
| `AppendLine(값)` | 값을 붙이고 줄바꿈도 붙인다. 괄호를 비우면 줄바꿈만 붙인다 |
| `ToString()` | 지금까지 만든 내용을 `string`으로 돌려준다 |
| `Length` | 지금까지 붙인 글자 수 |

```csharp
using System;
using System.Text;

class Program
{
    static void Main()
    {
        StringBuilder sb = new StringBuilder();
        sb.Append("이름: ");
        sb.Append("용사");
        sb.AppendLine();
        sb.AppendLine("직업: 전사");
        sb.Append("Hp: ");
        sb.Append(100);
        sb.Append('/');
        sb.Append(120);

        string status = sb.ToString();
        Console.WriteLine(status);
        Console.WriteLine($"글자 수: {sb.Length}");
    }
}
```

**실행 결과**

```text
이름: 용사
직업: 전사
Hp: 100/120
글자 수: 27
```

- `Append("이름: ")`와 `Append("용사")`가 한 줄에 이어 붙고, `AppendLine()`이 줄을 바꿉니다.
- `AppendLine("직업: 전사")`는 글자와 줄바꿈을 한 번에 붙입니다.
- `Append(100)`처럼 숫자를 넘기면 글자 `100`으로 바뀌어 붙습니다. `'/'` 같은 `char`도 붙일 수 있습니다.
- 글자 수 `27`에는 Windows의 줄바꿈 글자 두 개(`\r\n`)가 두 번 들어 있습니다. `AppendLine`은 실행하는 운영체제의 줄바꿈을 붙입니다.

두 방법이 얼마나 다른지 1부터 10000까지의 숫자를 쉼표로 이어 보며 시간을 재 봅니다. 시간 재기에는 Chapter 20의 `Stopwatch`를 씁니다.

```csharp
using System;
using System.Diagnostics;
using System.Text;

class Program
{
    static void Main()
    {
        Stopwatch stringWatch = Stopwatch.StartNew();
        string s = "";
        for (int i = 1; i <= 10000; i++)
        {
            s += i + ",";
        }
        long stringMs = stringWatch.ElapsedMilliseconds;

        Stopwatch builderWatch = Stopwatch.StartNew();
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= 10000; i++)
        {
            sb.Append(i);
            sb.Append(',');
        }
        string built = sb.ToString();
        long builderMs = builderWatch.ElapsedMilliseconds;

        Console.WriteLine($"두 결과가 같나요? {s == built}");
        Console.WriteLine($"글자 수: {built.Length}");
        Console.WriteLine($"string +=     : {stringMs} ms");
        Console.WriteLine($"StringBuilder : {builderMs} ms");
    }
}
```

**실행 결과** 한 예

```text
두 결과가 같나요? True
글자 수: 48894
string +=     : 95 ms
StringBuilder : 0 ms
```

- 앞의 두 줄은 언제 실행해도 같습니다. 두 방법이 만든 문자열은 글자 하나까지 같습니다.
- 뒤의 두 줄의 밀리초는 컴퓨터와 실행할 때마다 달라집니다. 그래도 `string +=` 쪽이 훨씬 오래 걸린다는 점은 늘 같습니다. `StringBuilder`는 1밀리초도 걸리지 않아 `0`으로 나오는 경우가 많습니다.
- `string +=`는 반복할 때마다 그때까지의 글자를 모두 새 문자열로 복사합니다. 뒤로 갈수록 복사할 글자가 늘어나, 마지막에는 5만 글자 가까운 문자열을 통째로 복사합니다. 이런 복사가 1만 번 일어납니다. `StringBuilder`는 덧붙이는 글자만 씁니다.

반복문 안에서 문자열을 계속 이어 붙일 때는 `StringBuilder`를 씁니다. 두세 조각을 한 번 잇는 정도라면 `+`나 `$"..."`가 더 읽기 쉽습니다.

### 21-8 가비지 컬렉터

힙에 만든 객체는 언제 사라질까요? C#에는 객체를 직접 지우는 문장이 없습니다. 대신 **가비지 컬렉터**(GC)가 알아서 정리합니다. **가비지**는 "쓰레기"라는 뜻으로, 어떤 변수도, 어떤 객체의 필드나 배열 칸도 더 이상 가리키지 않는 객체를 말합니다. 아무도 가리키지 않으니 프로그램이 다시 쓸 방법이 없습니다. GC는 이런 객체를 찾아 그 메모리를 돌려받습니다. 이 일을 **수집**이라고 합니다.

객체가 가비지가 되는 흔한 경우는 다음과 같습니다.

```csharp
Player p = new Player("Kim", 100);
p = new Player("Lee", 80);   // Kim 객체를 가리키던 화살표가 Lee로 옮겨 감 → Kim은 가비지
p = null;                    // Lee 객체도 아무도 가리키지 않음 → Lee도 가비지
```

```text
p = null; 직후
스택                 힙
┌───────────────┐    ┌──────────┐
│ p │   null    │    │ Kim, 100 │ ← 가비지
└───────────────┘    └──────────┘
                     ┌──────────┐
                     │ Lee, 80  │ ← 가비지
                     └──────────┘
```

**`null`**은 Chapter 09에서 본 "아무 객체도 가리키지 않음"입니다. `Player p`에 `null`을 대입하면 Visual Studio가 `warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.`라는 빌드 경고를 냅니다. 이 변수가 `null`이 될 수 있다는 알림이고 실행에는 문제가 없습니다. 뜻은 Chapter 26에서 다룹니다.

메서드가 끝나 지역 변수 칸이 사라지는 것도 같은 결과를 냅니다. 21-3의 3)에서 `ReplacePlayer`가 만든 `Kim` 객체는 메서드가 끝나 `p` 칸이 사라지는 순간 가비지가 되었습니다.

GC가 실제로 일하는지 확인해 봅니다. 몬스터 칸이 10개인 필드에 몬스터를 100만 번 새로 만들어 넣습니다. 칸에서 밀려난 몬스터는 아무도 가리키지 않으므로 가비지가 됩니다. `GC.CollectionCount(0)`은 프로그램이 시작된 뒤 GC가 수집을 몇 번 했는지 알려 줍니다. 괄호 안의 `0`은 GC가 새로 만든 객체부터 살펴보는 기본 수집을 세라는 뜻입니다.

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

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
        Monster[] field = new Monster[10];

        int before = GC.CollectionCount(0);
        for (int i = 0; i < 1000000; i++)
        {
            field[i % 10] = new Monster("슬라임", 10);
        }
        int after = GC.CollectionCount(0);

        Console.WriteLine($"반복 전 수집 횟수: {before}");
        Console.WriteLine($"반복 후 수집 횟수: {after}");
        Console.WriteLine($"그사이 수집이 일어났나요? {after > before}");
    }
}
```

**실행 결과** 한 예

```text
반복 전 수집 횟수: 0
반복 후 수집 횟수: 2
그사이 수집이 일어났나요? True
```

- 반복문을 도는 사이에 수집 횟수가 늘었습니다. 코드에 정리하라는 문장이 한 줄도 없는데도 GC가 스스로 가비지를 치웠습니다.
- 숫자 `0`과 `2`는 컴퓨터의 메모리 크기, .NET 버전, 설정에 따라 다르게 나옵니다. 숫자가 늘어난다는 점, 그래서 마지막 줄이 `True`라는 점만 같습니다.
- 우리 코드는 수집이 언제, 몇 번 일어날지 정하지 않았습니다. GC는 힙이 어느 정도 찼을 때 스스로 판단해 수집합니다. 객체가 가비지가 된 순간 바로 치워지는 것도 아닙니다.

GC 덕분에 C#에서는 메모리를 돌려주는 코드를 직접 쓰지 않아도 됩니다. 대신 수집하는 동안에는 프로그램이 아주 잠깐 멈출 수 있습니다. 게임에서 매 프레임 `new`로 객체를 많이 만들면 가비지가 빨리 쌓여 수집이 자주 일어나고, 그때마다 화면이 순간 끊길 수 있습니다. 그래서 게임 코드는 매 프레임 실행되는 곳에서 `new`를 줄이고, 만든 객체를 다시 쓰는 방법을 찾습니다.

| GC가 하는 일 | GC가 하지 않는 일 |
|---|---|
| 아무도 가리키지 않는 객체를 찾는다 | 수집할 시점을 우리에게 맡기지 않는다 |
| 그 객체의 힙 메모리를 돌려받는다 | 가리키는 변수가 남아 있는 객체는 치우지 않는다 |
| 정해진 때 없이 스스로 판단해 수집한다 | 파일처럼 메모리가 아닌 자원을 바로 닫아 주지 않는다 |

### 21-9 GC가 치우지 못하는 것

프로그램이 쓰는 것에는 메모리 말고도 파일, 네트워크 연결 같은 것이 있습니다. 이런 것은 .NET이 아니라 운영체제가 관리합니다. 프로그램이 파일을 열면 운영체제가 "이 프로그램이 이 파일을 쓰는 중"이라고 표시해 두고, 프로그램이 닫는다고 알려 줄 때까지 그 표시를 유지합니다. 이처럼 GC가 관리하지 않는 운영체제의 자원을 **비관리 자원**이라고 합니다. 비관리 자원은 다 쓴 즉시 직접 닫아야 합니다.

파일을 열어 두고 한 줄씩 쓰는 객체가 **`StreamWriter`**입니다. Chapter 15의 `File.WriteAllText`는 파일을 열고, 쓰고, 닫는 일을 한 번에 하지만, `StreamWriter`는 만들 때 파일을 열고 닫으라고 할 때까지 열어 둡니다. `using System.IO;`가 필요합니다.

| 멤버 | 하는 일 |
|---|---|
| `new StreamWriter(경로)` | 파일을 쓰기용으로 연다. 파일이 없으면 만들고, 있으면 내용을 지우고 처음부터 쓴다 |
| `WriteLine(값)` | 값과 줄바꿈을 쓴다 |
| `Write(값)` | 값만 쓴다 |
| `Close()` | 남은 내용을 파일에 쓰고 파일을 닫는다 |

닫지 않으면 어떻게 되는지 봅니다. `WriteLog` 메서드가 파일을 열어 한 줄 쓰고 닫지 않은 채 끝납니다. 그다음 `Main`이 그 파일을 읽어 봅니다.

```csharp
using System;
using System.IO;

class Program
{
    static void WriteLog()
    {
        StreamWriter sw = new StreamWriter("log.txt");
        sw.WriteLine("hello");
    }

    static void Main()
    {
        WriteLog();
        Console.WriteLine("WriteLog 끝");

        try
        {
            string text = File.ReadAllText("log.txt");
            Console.WriteLine("읽은 내용: " + text);
        }
        catch (IOException ex)
        {
            Console.WriteLine("읽기 실패: " + ex.Message);
        }
    }
}
```

**실행 결과** 한 예

```text
WriteLog 끝
읽기 실패: The process cannot access the file 'C:\...\bin\Debug\net8.0\log.txt' because it is being used by another process.
```

- 메시지 속 경로는 프로그램을 실행한 폴더에 따라 다릅니다. Visual Studio에서 실행하면 Chapter 15에서 본 `bin\Debug\net…\` 폴더입니다.
- 메시지는 "다른 프로세스가 사용 중이라 이 파일에 접근할 수 없습니다"라는 뜻입니다. 사실 파일을 잡고 있는 것은 다른 프로그램이 아니라 이 프로그램 자신입니다.
- `WriteLog`가 끝나 변수 `sw` 칸은 사라졌습니다. 하지만 힙의 `StreamWriter` 객체는 아직 치워지지 않았고, 운영체제가 보기에 파일은 아직 열려 있습니다. 그래서 같은 파일을 다시 열려는 `File.ReadAllText`가 `IOException`을 던졌습니다. `new StreamWriter("log.txt")`로 다시 열려고 해도 같은 예외가 납니다.

문제는 하나 더 있습니다. 프로그램이 끝난 뒤 실행 폴더의 `log.txt`를 메모장으로 열어 보면 아무것도 없습니다. 파일 크기도 0바이트입니다. `StreamWriter`는 `WriteLine`할 때마다 디스크에 쓰지 않고, 글자를 메모리의 **버퍼**에 모아 두었다가 버퍼가 차거나 `Close()`를 부를 때 한꺼번에 씁니다. 디스크에 쓰는 일은 느리기 때문에 모아서 한 번에 쓰는 것입니다. `Close()`를 부르지 않았으니 `hello`는 버퍼에만 있다가 프로그램과 함께 사라졌습니다.

`sw`가 가리키던 객체는 이미 가비지입니다. 그렇다고 GC가 바로 와서 파일을 닫아 주지는 않습니다. 21-8에서 본 것처럼 수집은 언제 일어날지 모르고, 프로그램이 끝날 때까지 한 번도 일어나지 않을 수도 있습니다. 파일은 GC를 기다리지 말고 다 쓴 즉시 직접 닫아야 합니다.

### 21-10 `Close`와 `try-finally`

다 쓴 뒤 `sw.Close();`를 부르면 버퍼의 내용이 파일에 쓰이고 파일이 닫힙니다. 그런데 `WriteLine`과 `Close` 사이에서 예외가 나면 `Close`까지 가지 못합니다. Chapter 14의 `finally`는 예외가 나든 안 나든 반드시 실행되므로, `Close`를 `finally`에 넣으면 어떤 경우에도 파일이 닫힙니다.

```csharp
using System;
using System.IO;

class Program
{
    static void WriteLog()
    {
        StreamWriter sw = new StreamWriter("log.txt");
        try
        {
            sw.WriteLine("hello");
        }
        finally
        {
            sw.Close();
        }
    }

    static void Main()
    {
        WriteLog();
        Console.WriteLine("WriteLog 끝");

        string text = File.ReadAllText("log.txt");
        Console.Write("읽은 내용: " + text);
    }
}
```

**실행 결과**

```text
WriteLog 끝
읽은 내용: hello
```

- `finally`에서 `Close()`가 불려 버퍼의 `hello`가 파일에 쓰이고 파일이 닫혔습니다. 그래서 `File.ReadAllText`가 파일을 열어 `hello`를 읽었습니다.
- 파일에 쓴 `hello` 뒤에는 `WriteLine`이 붙인 줄바꿈이 있습니다. 그래서 출력할 때 `Console.WriteLine` 대신 `Console.Write`를 썼습니다.
- `StreamWriter sw = ...` 선언을 `try` 바깥에 둔 이유는 유효 범위 때문입니다. `try { }` 블록 안에서 선언하면 `finally { }` 블록에서 `sw`가 보이지 않습니다.

이 방법은 정확하지만 길어집니다. 파일 하나를 쓸 때마다 `try`, `finally`, `Close`를 빠짐없이 적어야 하고, 하나라도 빠뜨리면 21-9의 문제가 다시 생깁니다. 이 모양을 짧게 써 주는 문법이 `using` 문입니다.

### 21-11 `IDisposable`과 `using` 문

.NET에는 "다 쓴 뒤 정리가 필요한 객체"라는 표시로 쓰는 인터페이스가 있습니다. **`IDisposable`**입니다. Chapter 13에서 본 것처럼 인터페이스는 "이 메서드를 꼭 갖추겠다"는 약속인데, `IDisposable`의 약속은 `void Dispose();` 메서드 하나입니다.

**`Dispose()`**는 "이 객체가 쥐고 있는 자원을 지금 정리하라"는 메서드입니다. `StreamWriter`는 `IDisposable`을 구현하고 있고, `StreamWriter`의 `Dispose()`는 `Close()`와 같은 일을 합니다. 버퍼를 비워 파일에 쓰고 파일을 닫습니다.

**`using` 문**은 `IDisposable` 객체를 쓰는 블록을 만들고, 블록을 벗어날 때 `Dispose()`를 자동으로 불러 줍니다.

```csharp
using (StreamWriter sw = new StreamWriter("log.txt"))
{
    sw.WriteLine("hello");
}
```

컴파일러는 이 `using` 문을 21-10과 같은 `try-finally`로 바꾸어 빌드합니다.

```csharp
StreamWriter sw = new StreamWriter("log.txt");
try
{
    sw.WriteLine("hello");
}
finally
{
    sw.Dispose();
}
```

그러므로 블록 안에서 예외가 나도 `Dispose()`는 반드시 불립니다. 파일 맨 위의 `using System;`과 철자가 같지만 하는 일은 다릅니다. 맨 위의 `using`은 네임스페이스를 불러오는 줄이고, 메서드 안에서 `using (...)`로 시작하는 것이 `using` 문입니다.

블록 안에서 일부러 예외를 던져 파일이 제대로 닫히는지 확인합니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        try
        {
            using (StreamWriter sw = new StreamWriter("battle.txt"))
            {
                sw.WriteLine("전투 시작");
                sw.WriteLine("슬라임에게 10 피해");
                throw new InvalidOperationException("세이브 데이터가 깨졌습니다");
            }
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine("오류: " + ex.Message);
        }

        string[] lines = File.ReadAllLines("battle.txt");
        Console.WriteLine($"파일 줄 수: {lines.Length}");
        foreach (string line in lines)
        {
            Console.WriteLine(line);
        }
    }
}
```

**실행 결과**

```text
오류: 세이브 데이터가 깨졌습니다
파일 줄 수: 2
전투 시작
슬라임에게 10 피해
```

- 예외가 `using` 블록을 빠져나가는 순간 `Dispose()`가 불렸습니다. 그래서 버퍼에 있던 두 줄이 파일에 쓰였고 파일이 닫혔습니다.
- 그 뒤 예외는 바깥의 `catch`에서 잡혀 `오류:` 줄이 나왔습니다.
- 파일이 닫혀 있으므로 `File.ReadAllLines`가 파일을 열어 두 줄을 모두 읽었습니다. 21-9처럼 `IOException`이 나지 않습니다.

`using (...)`의 괄호 안에는 `IDisposable`을 구현한 타입만 올 수 있습니다. 그렇지 않은 타입을 넣으면 `error CS1674: 'BattleLog': using 문에 사용되는 형식은 'System.IDisposable'을 구현해야 합니다.`처럼 빌드 오류가 납니다. 내 클래스에 `IDisposable`을 구현하는 방법은 21-15에서 봅니다.

| 방법 | 파일이 닫히는 때 | 예외가 나면 |
|---|---|---|
| 닫지 않음 | 알 수 없음 | 열린 채로 남음 |
| `Close()`만 부름 | `Close()` 줄에 도착했을 때 | 열린 채로 남음 |
| `try-finally`에서 `Close()` | `finally`가 실행될 때 | 닫힘 |
| `using` 문 | 블록을 벗어날 때 | 닫힘 |

### 21-12 `using` 선언

블록이 하나 늘어나는 것이 번거로울 때는 괄호와 블록 없이 변수 선언 앞에 `using`만 붙일 수 있습니다. 이것을 **`using` 선언**이라고 합니다.

```csharp
using StreamWriter sw = new StreamWriter(path);
```

`using` 선언으로 만든 변수는 그 변수를 감싼 블록이 끝날 때 `Dispose()`가 불립니다. 메서드 안에서 선언했다면 메서드가 끝날 때입니다.

```csharp
using System;
using System.IO;

class Program
{
    static void SaveScore(string path, int score)
    {
        using StreamWriter sw = new StreamWriter(path);
        sw.WriteLine($"Score={score}");
        Console.WriteLine("SaveScore: 쓰기 끝");
    }

    static void Main()
    {
        SaveScore("score.txt", 1200);
        string text = File.ReadAllText("score.txt");
        Console.WriteLine("파일 내용: " + text.Trim());
    }
}
```

**실행 결과**

```text
SaveScore: 쓰기 끝
파일 내용: Score=1200
```

- `SaveScore`의 마지막 줄까지 실행된 뒤, 메서드가 끝나면서 `sw.Dispose()`가 불렸습니다. 그래서 `Main`에서 파일을 읽을 수 있었습니다.
- `text`에는 `Score=1200` 뒤에 줄바꿈이 붙어 있으므로 `Trim()`으로 떼고 출력했습니다.

| | `using` 문 | `using` 선언 |
|---|---|---|
| 모양 | `using (타입 변수 = ...) { ... }` | `using 타입 변수 = ...;` |
| `Dispose()`가 불리는 때 | `using` 블록을 벗어날 때 | 변수를 감싼 블록이 끝날 때 |
| 알맞은 곳 | 메서드 중간에 잠깐 쓰고 닫을 때 | 메서드 하나가 파일 하나를 쓰고 끝날 때 |

`using` 선언은 닫히는 때가 블록 끝까지 늦어진다는 점을 조심합니다. `Main` 안에서 `using StreamWriter sw = new StreamWriter("score.txt");`로 쓰고 같은 `Main`에서 바로 `File.ReadAllText("score.txt")`를 부르면, 파일이 아직 열려 있어 21-9와 같은 `IOException`이 납니다. 쓰고 나서 같은 메서드 안에서 다시 읽어야 한다면 `using` 문으로 블록을 짧게 끊어 줍니다.

### 21-13 `StreamWriter` 더 쓰기

`new StreamWriter(경로)`는 기존 내용을 지우고 처음부터 씁니다. 기존 내용 뒤에 이어 쓰려면 두 번째 인자로 `true`를 넘깁니다. 이것을 **추가 모드**라고 합니다.

| 생성 방법 | 파일이 없을 때 | 파일이 있을 때 |
|---|---|---|
| `new StreamWriter(path)` | 새로 만든다 | 내용을 지우고 처음부터 쓴다 |
| `new StreamWriter(path, false)` | 새로 만든다 | 내용을 지우고 처음부터 쓴다 |
| `new StreamWriter(path, true)` | 새로 만든다 | 기존 내용 뒤에 이어 쓴다 |

게임의 전투 기록처럼 일이 생길 때마다 한 줄씩 남기는 로그에 알맞습니다. 전투 사건마다 `Log`를 불러 파일 끝에 한 줄씩 덧붙입니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Log(string message)
    {
        using (StreamWriter sw = new StreamWriter("battle.txt", true))
        {
            sw.WriteLine(message);
        }
    }

    static void Main()
    {
        if (File.Exists("battle.txt"))
        {
            File.Delete("battle.txt");
        }

        Log("슬라임 등장");
        Log("용사가 슬라임에게 12 피해");
        Log("슬라임 처치, 경험치 +5");

        string[] lines = File.ReadAllLines("battle.txt");
        for (int i = 0; i < lines.Length; i++)
        {
            Console.WriteLine($"{i + 1}: {lines[i]}");
        }
    }
}
```

**실행 결과**

```text
1: 슬라임 등장
2: 용사가 슬라임에게 12 피해
3: 슬라임 처치, 경험치 +5
```

- `Log`를 세 번 불렀고, 부를 때마다 파일을 추가 모드로 열어 한 줄 쓰고 닫았습니다. 세 줄이 순서대로 쌓였습니다.
- `Main` 첫머리에서 기존 `battle.txt`를 지웠습니다. 지우지 않으면 프로그램을 다시 실행할 때마다 앞의 기록 뒤에 세 줄이 또 붙습니다.
- `true`를 빼고 `new StreamWriter("battle.txt")`로 열면, 부를 때마다 내용이 지워져 마지막 줄 `슬라임 처치, 경험치 +5`만 남습니다.

Chapter 15의 `File.AppendAllText`도 파일 끝에 덧붙입니다. 한두 줄을 가끔 남길 때는 그것으로 충분합니다. 많은 줄을 이어서 쓸 때는 `StreamWriter` 하나를 열어 두고 `WriteLine`을 여러 번 부르는 편이 빠릅니다. 파일을 한 번만 열고 닫기 때문입니다.

### 21-14 `StreamReader`

**`StreamReader`**는 파일을 열어 두고 앞에서부터 차례로 읽는 객체입니다. `StreamWriter`와 짝을 이루며, 역시 `IDisposable`이므로 `using`으로 씁니다. 파일이 없으면 Chapter 15에서 본 `FileNotFoundException`이 납니다.

| 멤버 | 하는 일 |
|---|---|
| `new StreamReader(경로)` | 파일을 읽기용으로 연다 |
| `ReadLine()` | 한 줄을 읽어 `string`으로 돌려준다. 줄바꿈 글자는 빼고 준다. 더 읽을 줄이 없으면 `null`을 돌려준다 |
| `ReadToEnd()` | 지금 위치부터 파일 끝까지 전부 읽어 `string` 하나로 돌려준다 |

`StreamReader`는 어디까지 읽었는지 기억합니다. `ReadLine()`을 부를 때마다 읽는 위치가 한 줄씩 뒤로 갑니다. 파일 끝에 닿은 뒤 `ReadLine()`을 부르면 `null`이 돌아오므로, 이것으로 반복을 멈춥니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string[] quests = { "슬라임 5마리 처치", "포션 3개 모으기", "드래곤 처치" };
        File.WriteAllLines("quest.txt", quests);

        using (StreamReader sr = new StreamReader("quest.txt"))
        {
            string line;
            int number = 1;
            while ((line = sr.ReadLine()) != null)
            {
                Console.WriteLine($"{number}. {line}");
                number++;
            }
        }

        using (StreamReader sr = new StreamReader("quest.txt"))
        {
            string first = sr.ReadLine();
            string rest = sr.ReadToEnd();
            Console.WriteLine($"첫 줄: {first}");
            Console.Write("나머지:\n" + rest);
        }
    }
}
```

**빌드 경고**

```text
Program.cs(15,28): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(24,28): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

**실행 결과**

```text
1. 슬라임 5마리 처치
2. 포션 3개 모으기
3. 드래곤 처치
첫 줄: 슬라임 5마리 처치
나머지:
포션 3개 모으기
드래곤 처치
```

`ReadLine()`은 파일 끝에서 `null`을 돌려줄 수 있으므로 `string` 변수에 담으면 CS8600 경고가 나옵니다. `Console.ReadLine()`의 경고와 같은 종류이고 실행에는 문제가 없습니다.

`while ((line = sr.ReadLine()) != null)`은 한 줄에 세 가지 일이 들어 있습니다. 안쪽 괄호부터 읽습니다.

```text
while ( ( line = sr.ReadLine() ) != null )
          └──────① ──────────┘
        └────────────②─────────────────┘
① sr.ReadLine()으로 다음 줄을 읽어 line에 대입한다
② 대입한 그 값이 null이 아닌지 비교한다. 대입식은 대입한 값을 결과로 내기 때문이다
   true면 본문을 실행하고, false(파일 끝)면 반복을 끝낸다
```

- 안쪽 괄호를 빼고 `line = sr.ReadLine() != null`이라고 쓰면 `!=`가 먼저 계산되어 뜻이 달라집니다. 괄호 두 쌍을 꼭 씁니다.
- 첫 번째 `using`에서 세 줄을 차례로 읽고, 네 번째 `ReadLine()`이 `null`을 돌려주어 반복이 끝났습니다.
- 두 번째 `using`은 파일을 처음부터 다시 엽니다. `ReadLine()`으로 첫 줄을 읽은 뒤 `ReadToEnd()`를 부르니, 읽는 위치 뒤에 남은 두 줄만 한꺼번에 돌아왔습니다.

Chapter 15의 `File.ReadAllLines`와 비교하면 다음과 같습니다.

| | `File.ReadAllLines` | `StreamReader`의 `ReadLine` |
|---|---|---|
| 읽는 방식 | 파일 전체를 한 번에 읽어 배열로 준다 | 부를 때마다 한 줄씩 준다 |
| 메모리 | 모든 줄을 한꺼번에 메모리에 둔다 | 지금 읽은 줄만 있으면 된다 |
| 중간에 멈추기 | 이미 다 읽은 뒤다 | 원하는 줄을 찾으면 바로 멈출 수 있다 |
| 닫기 | 메서드가 알아서 닫는다 | `using`으로 닫는다 |

작은 설정 파일은 `File.ReadAllLines`가 간단합니다. 줄이 아주 많은 로그 파일을 읽거나, 앞에서부터 읽다가 원하는 줄에서 멈추려면 `StreamReader`가 알맞습니다.

### 21-15 내 클래스에 `IDisposable` 구현하기

내가 만든 클래스가 `StreamWriter` 같은 자원을 필드로 갖고 있다면, 그 클래스도 다 쓴 뒤 정리가 필요한 객체가 됩니다. 이럴 때 클래스에 `IDisposable`을 구현하고, `Dispose()` 안에서 갖고 있는 자원을 닫습니다. 그러면 이 클래스도 `using`과 함께 쓸 수 있습니다.

전투 기록 파일을 맡는 `BattleLog` 클래스를 만들어 봅니다.

```csharp
using System;
using System.IO;

class BattleLog : IDisposable
{
    private StreamWriter writer;

    public BattleLog(string path)
    {
        writer = new StreamWriter(path);
        Console.WriteLine("로그 열림");
    }

    public void Write(string message)
    {
        writer.WriteLine(message);
    }

    public void Dispose()
    {
        writer.Dispose();
        Console.WriteLine("로그 닫힘");
    }
}

class Program
{
    static void Main()
    {
        using (BattleLog log = new BattleLog("battle.txt"))
        {
            log.Write("고블린 등장");
            log.Write("용사가 고블린 처치");
            Console.WriteLine("전투 끝");
        }

        Console.Write(File.ReadAllText("battle.txt"));
    }
}
```

**실행 결과**

```text
로그 열림
전투 끝
로그 닫힘
고블린 등장
용사가 고블린 처치
```

- 생성자에서 파일을 열어 `로그 열림`이 나왔고, 블록 안의 두 `Write`가 버퍼에 두 줄을 모았습니다.
- `전투 끝`을 출력하고 블록을 벗어나는 순간 `using`이 `log.Dispose()`를 불렀습니다. `Dispose()`가 안에 든 `writer`를 정리하고 `로그 닫힘`을 출력했습니다.
- 파일이 닫힌 뒤이므로 `File.ReadAllText`가 두 줄을 모두 읽었습니다.
- `Dispose()`는 인터페이스의 메서드를 구현한 것이므로 `public`이어야 합니다.

`IDisposable`을 구현할 때 지킬 점은 다음과 같습니다.

- `IDisposable`을 구현한 객체를 필드로 가진 클래스는 자기도 `IDisposable`을 구현하고, `Dispose()`에서 그 필드를 정리합니다.
- 클래스를 쓰는 쪽은 `using` 문이나 `using` 선언으로 씁니다. 그러면 `Dispose()`를 부르는 것을 잊을 수 없습니다.
- `Dispose()`는 메모리를 지우는 메서드가 아닙니다. 파일 같은 비관리 자원을 닫는 메서드입니다. `BattleLog` 객체의 메모리는 나중에 GC가 따로 회수합니다.

| 정리 대상 | 누가 정리하나 | 언제 |
|---|---|---|
| 힙에 있는 객체의 메모리 | GC | GC가 정한 때 |
| 파일 같은 비관리 자원 | `Dispose()`를 부르는 코드 | `using`이 끝나는 바로 그때 |

## 연습문제

파일을 쓰는 정답 프로그램은 실행한 폴더에 파일을 만듭니다. Visual Studio에서 실행하면 `bin\Debug\net…\` 폴더입니다.

### 쉬움

#### 1. 회복 메서드 세 가지

다음 세 메서드를 만들고 `Main`에서 차례로 불러 결과를 출력하세요.

- `HealValue(int hp)`: 매개변수 `hp`에 30을 더한다.
- `HealRef(ref int hp)`: 매개변수 `hp`에 30을 더한다.
- `HealPlayer(Player p)`: `p.Hp`에 30을 더한다.

`Main`에서는 체력 50으로 시작하는 `int` 변수와 체력 50인 `Player` 객체를 만들어 쓰세요. `Player`는 `Name`, `Hp` 필드와 생성자를 가진 클래스입니다.

**입력 예**

없음

**출력 예**

```text
int로 넘긴 뒤: 50
ref로 넘긴 뒤: 80
Player로 넘긴 뒤: 80
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void HealValue(int hp)
    {
        hp += 30;
    }

    static void HealRef(ref int hp)
    {
        hp += 30;
    }

    static void HealPlayer(Player p)
    {
        p.Hp += 30;
    }

    static void Main()
    {
        int hp = 50;
        HealValue(hp);
        Console.WriteLine($"int로 넘긴 뒤: {hp}");

        HealRef(ref hp);
        Console.WriteLine($"ref로 넘긴 뒤: {hp}");

        Player hero = new Player("Jinwoo", 50);
        HealPlayer(hero);
        Console.WriteLine($"Player로 넘긴 뒤: {hero.Hp}");
    }
}
```

`HealValue`는 값의 복사본만 바꾸므로 `hp`는 50 그대로입니다. `HealRef`는 `Main`의 `hp` 칸 자체를 바꿉니다. `HealPlayer`는 참조를 받아 같은 객체의 `Hp`를 바꾸므로 `hero.Hp`가 80이 됩니다.

</details>

#### 2. 같은 몬스터인가요

`Monster` 클래스는 `Name`, `Hp` 필드와 생성자를 가집니다. `a`와 `b`는 각각 `new Monster("슬라임", 30)`으로 만들고, `c`에는 `a`를 대입하세요. `a == b`, `a == c`, 두 몬스터의 필드가 모두 같은지를 출력한 뒤, `c.Hp`를 10 줄이고 `a.Hp`를 출력하세요.

**입력 예**

없음

**출력 예**

```text
a == b: False
a == c: True
a와 b의 필드가 같나요? True
c.Hp를 줄인 뒤 a.Hp: 20
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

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
        Monster a = new Monster("슬라임", 30);
        Monster b = new Monster("슬라임", 30);
        Monster c = a;

        Console.WriteLine($"a == b: {a == b}");
        Console.WriteLine($"a == c: {a == c}");
        Console.WriteLine($"a와 b의 필드가 같나요? {a.Name == b.Name && a.Hp == b.Hp}");

        c.Hp -= 10;
        Console.WriteLine($"c.Hp를 줄인 뒤 a.Hp: {a.Hp}");
    }
}
```

`a`와 `b`는 `new`를 따로 한 두 객체라 `==`가 `False`입니다. `c`는 `a`와 같은 객체를 가리키므로 `==`가 `True`이고, `c`로 바꾼 체력이 `a`로도 보입니다.

</details>

#### 3. 숫자를 쉼표로 잇기

정수 `n`을 입력받아 1부터 `n`까지를 `", "`로 이은 한 줄을 출력하세요. 문자열은 `StringBuilder`로 만들고, 맨 끝에는 쉼표가 붙지 않게 하세요.

**입력 예**

```text
10
```

**출력 예**

```text
1, 2, 3, 4, 5, 6, 7, 8, 9, 10
```

<details><summary>정답</summary>

```csharp
using System;
using System.Text;

class Program
{
    static void Main()
    {
        string input = Console.ReadLine();
        int n = int.Parse(input);

        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++)
        {
            if (i > 1)
            {
                sb.Append(", ");
            }
            sb.Append(i);
        }
        Console.WriteLine(sb.ToString());
    }
}
```

두 번째 숫자부터 숫자 앞에 `", "`를 먼저 붙이면 끝에 쉼표가 남지 않습니다. `string input = Console.ReadLine();` 줄의 CS8600 경고는 그대로 둡니다.

</details>

#### 4. 인벤토리 파일

`using` 문과 `StreamWriter`로 `inventory.txt`에 `포션`, `검`, `방패`를 한 줄씩 쓰세요. 그다음 `using` 문과 `StreamReader`로 같은 파일을 열어 `ReadLine()`으로 첫 줄을, `ReadToEnd()`로 나머지를 읽어 출력하세요.

**입력 예**

없음

**출력 예**

```text
첫 줄: 포션
나머지:
검
방패
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        using (StreamWriter sw = new StreamWriter("inventory.txt"))
        {
            sw.WriteLine("포션");
            sw.WriteLine("검");
            sw.WriteLine("방패");
        }

        using (StreamReader sr = new StreamReader("inventory.txt"))
        {
            string first = sr.ReadLine();
            string rest = sr.ReadToEnd();
            Console.WriteLine($"첫 줄: {first}");
            Console.WriteLine("나머지:");
            Console.Write(rest);
        }
    }
}
```

쓰기용 `using` 블록이 끝나야 파일이 닫히고 내용이 파일에 쓰입니다. 그 뒤에 읽기용으로 열어야 합니다. `ReadLine()`이 첫 줄을 읽은 뒤라서 `ReadToEnd()`는 나머지 두 줄만 돌려줍니다. `first` 줄의 CS8600 경고는 실행에 문제가 없습니다.

</details>

#### 5. 접속 기록 쌓기

접속 횟수 `n`을 입력받으세요. 먼저 `login.txt`가 있으면 지우고, `1번째 접속`부터 `n번째 접속`까지 한 줄씩 쓰되, 한 줄을 쓸 때마다 `StreamWriter`를 추가 모드로 새로 열고 닫으세요. 마지막에 파일의 모든 줄을 출력하세요.

**입력 예**

```text
3
```

**출력 예**

```text
접속 횟수: 3
1번째 접속
2번째 접속
3번째 접속
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        Console.Write("접속 횟수: ");
        string input = Console.ReadLine();
        int n = int.Parse(input);

        if (File.Exists("login.txt"))
        {
            File.Delete("login.txt");
        }

        for (int i = 1; i <= n; i++)
        {
            using (StreamWriter sw = new StreamWriter("login.txt", true))
            {
                sw.WriteLine($"{i}번째 접속");
            }
        }

        string[] lines = File.ReadAllLines("login.txt");
        foreach (string line in lines)
        {
            Console.WriteLine(line);
        }
    }
}
```

두 번째 인자 `true`가 없으면 열 때마다 내용이 지워져 `3번째 접속` 한 줄만 남습니다.

</details>

### 보통

#### 6. 파티를 따로 복사하기

`Player[] party`에 `Jinwoo`(Hp 100)와 `Kim`(Hp 80)이 있습니다. 같은 길이의 새 배열 `copy`를 만들되, 각 칸에 원본과 이름과 체력이 같은 새 `Player` 객체를 만들어 넣으세요. 그다음 `copy[0].Hp`를 0으로 바꾸고 두 파티를 출력하세요. 원본은 바뀌지 않아야 합니다.

**입력 예**

없음

**출력 예**

```text
원본: Jinwoo 100, Kim 80
복사본: Jinwoo 0, Kim 80
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        Player[] party = new Player[2];
        party[0] = new Player("Jinwoo", 100);
        party[1] = new Player("Kim", 80);

        Player[] copy = new Player[party.Length];
        for (int i = 0; i < party.Length; i++)
        {
            copy[i] = new Player(party[i].Name, party[i].Hp);
        }

        copy[0].Hp = 0;

        Console.WriteLine($"원본: {party[0].Name} {party[0].Hp}, {party[1].Name} {party[1].Hp}");
        Console.WriteLine($"복사본: {copy[0].Name} {copy[0].Hp}, {copy[1].Name} {copy[1].Hp}");
    }
}
```

`copy[i] = party[i];`로 옮기면 참조만 복사되어 원본의 `Jinwoo`도 0이 됩니다. `new Player(...)`로 새 객체를 만들어야 두 파티가 서로 다른 객체를 갖습니다. `Name`은 `string`이지만 불변이라 참조를 같이 써도 한쪽이 바뀔 일이 없습니다.

</details>

#### 7. 줄 번호를 붙여 복사하기

`File.WriteAllLines`로 `quest.txt`에 `슬라임 5마리 처치`, `포션 3개 모으기`, `드래곤 처치` 세 줄을 만드세요. 그다음 `StreamReader`로 `quest.txt`를 한 줄씩 읽어, 앞에 `번호: `를 붙여 `StreamWriter`로 `quest_numbered.txt`에 쓰세요. 두 파일 모두 `using`으로 닫고, 마지막에 `quest_numbered.txt`의 내용을 출력하세요.

**입력 예**

없음

**출력 예**

```text
1: 슬라임 5마리 처치
2: 포션 3개 모으기
3: 드래곤 처치
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string[] quests = { "슬라임 5마리 처치", "포션 3개 모으기", "드래곤 처치" };
        File.WriteAllLines("quest.txt", quests);

        using (StreamReader sr = new StreamReader("quest.txt"))
        {
            using (StreamWriter sw = new StreamWriter("quest_numbered.txt"))
            {
                string line;
                int number = 1;
                while ((line = sr.ReadLine()) != null)
                {
                    sw.WriteLine($"{number}: {line}");
                    number++;
                }
            }
        }

        Console.Write(File.ReadAllText("quest_numbered.txt"));
    }
}
```

`using`을 두 겹으로 두면 안쪽 `sw`가 먼저, 바깥쪽 `sr`이 나중에 닫힙니다. 두 블록이 모두 끝난 뒤라야 `quest_numbered.txt`에 내용이 다 쓰여 있으므로, 출력은 블록 밖에서 합니다.

</details>

#### 8. 저장이 안 되는 골드 고치기

다음 프로그램은 실행하면 `IOException`으로 멈춥니다. 원인을 한 줄로 쓰고, `SaveGold`에 `using`을 써서 출력 예처럼 나오게 고치세요.

```csharp
using System;
using System.IO;

class Program
{
    static void SaveGold(int gold)
    {
        StreamWriter sw = new StreamWriter("gold.txt");
        sw.WriteLine(gold);
    }

    static void Main()
    {
        SaveGold(500);
        string text = File.ReadAllText("gold.txt");
        Console.WriteLine("저장한 골드: " + text.Trim());
    }
}
```

**입력 예**

없음

**출력 예**

```text
저장한 골드: 500
```

<details><summary>정답</summary>

원인: `SaveGold`가 `StreamWriter`를 닫지 않아 파일이 열린 채로 남아 있고, `500`도 버퍼에만 있어 파일에 쓰이지 않았습니다.

```csharp
using System;
using System.IO;

class Program
{
    static void SaveGold(int gold)
    {
        using (StreamWriter sw = new StreamWriter("gold.txt"))
        {
            sw.WriteLine(gold);
        }
    }

    static void Main()
    {
        SaveGold(500);
        string text = File.ReadAllText("gold.txt");
        Console.WriteLine("저장한 골드: " + text.Trim());
    }
}
```

`using` 블록이 끝날 때 `Dispose()`가 불려 `500`이 파일에 쓰이고 파일이 닫힙니다. `using StreamWriter sw = new StreamWriter("gold.txt");`처럼 `using` 선언으로 고쳐도 됩니다. `SaveGold`가 끝날 때 닫히므로 `Main`에서 읽을 수 있습니다.

</details>

### 어려움

#### 9. 메모리 그림 그리기

다음 프로그램을 실행하면 출력 예처럼 나옵니다. 지점 A, B, C에서 스택과 힙의 그림을 그리고, 그림을 근거로 출력의 여섯 줄이 왜 그렇게 나오는지 설명하세요. 지점 C에서 가비지가 된 객체도 찾으세요.

```csharp
using System;

struct Point
{
    public int X;
}

class Player
{
    public string Name;
    public int Hp;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Hit(Player p, int damage)
    {
        p.Hp -= damage;
        damage = 0;
    }

    static void Move(Point pos)
    {
        pos.X = 100;
    }

    static void Main()
    {
        Point a = new Point();                        // 1
        a.X = 5;                                      // 2
        Point b = a;                                  // 3
        b.X = 7;                                      // 4
        Player p1 = new Player("Kim", 50);            // 5
        Player p2 = p1;                               // 6
        Player[] party = { p1, new Player("Lee", 80) }; // 7
        // 지점 A
        int damage = 20;                              // 8
        Hit(party[0], damage);                        // 9
        Move(a);                                      // 10
        // 지점 B
        party[1] = p2;                                // 11
        p2 = new Player("Park", 30);                  // 12
        // 지점 C

        Console.WriteLine($"a.X: {a.X}");
        Console.WriteLine($"b.X: {b.X}");
        Console.WriteLine($"p1.Hp: {p1.Hp}");
        Console.WriteLine($"damage: {damage}");
        Console.WriteLine($"party[1].Name: {party[1].Name}");
        Console.WriteLine($"p2.Name: {p2.Name}");
    }
}
```

**입력 예**

없음

**출력 예**

```text
a.X: 5
b.X: 7
p1.Hp: 30
damage: 20
party[1].Name: Kim
p2.Name: Park
```

<details><summary>정답</summary>

지점 A: `a`와 `b`는 스택에 값이 따로 들어 있습니다. `p1`, `p2`, `party[0]`은 힙의 `Kim` 객체 하나를 함께 가리킵니다.

```text
스택                 힙
a     : X = 5
b     : X = 7
p1    : ● ────────▶ [Kim, Hp 50]
p2    : ● ────────▶ (위와 같은 Kim)
party : ● ────────▶ [ ● , ● ]  Player[] 배열
                      │   └──▶ [Lee, Hp 80]
                      └──────▶ (위와 같은 Kim)
```

지점 B: `Hit`은 `party[0]`의 참조를 받아 `Kim` 객체의 `Hp`를 50에서 30으로 줄였습니다. `damage = 0;`은 `Hit`의 매개변수 칸만 바꾸고 사라졌으므로 `Main`의 `damage`는 20입니다. `Move`는 `a`의 복사본 `pos`만 100으로 바꾸고 사라졌으므로 `a.X`는 5입니다.

```text
스택                 힙
a      : X = 5
b      : X = 7
damage : 20
p1     : ● ───────▶ [Kim, Hp 30]  ← Hit이 바꿈
p2     : ● ───────▶ (위와 같은 Kim)
party  : ● ───────▶ [ ● , ● ]
                      │   └──▶ [Lee, Hp 80]
                      └──────▶ (위와 같은 Kim)
```

지점 C: 11번 줄은 `party[1]` 칸에 `p2`의 참조, 곧 `Kim`의 참조를 넣었습니다. 12번 줄은 `p2`의 화살표만 새 `Park` 객체로 돌렸습니다. `Lee` 객체는 이제 아무도 가리키지 않으므로 가비지입니다.

```text
스택                 힙
a      : X = 5
b      : X = 7
damage : 20
p1     : ● ───────▶ [Kim, Hp 30]
p2     : ● ───────▶ [Park, Hp 30]  ← 새 객체
party  : ● ───────▶ [ ● , ● ]
                      │   │
                      └───┴──▶ (위와 같은 Kim)
                             [Lee, Hp 80]  ← 가비지
```

출력 설명:

- `a.X: 5`: `struct`는 값 형식입니다. 4번 줄은 3번 줄에서 복사된 `b`만 바꿨고, 10번 줄의 `Move`도 복사본 `pos`만 바꿨습니다.
- `b.X: 7`: 4번 줄에서 `b`만 7로 바꿨습니다.
- `p1.Hp: 30`: `Hit`이 `party[0]`, 곧 `p1`과 같은 객체의 `Hp`를 20 줄였습니다.
- `damage: 20`: `int`는 값이 복사되어 전달되므로 `Hit` 안의 `damage = 0;`이 `Main`에 영향을 주지 않습니다.
- `party[1].Name: Kim`: 11번 줄이 실행될 때 `p2`는 아직 `Kim`을 가리키고 있었습니다. 12번 줄에서 `p2`가 바뀌어도 `party[1]` 칸에 이미 복사된 참조는 그대로입니다.
- `p2.Name: Park`: 12번 줄에서 `p2`가 새 객체를 가리키게 되었습니다.

</details>

#### 10. 로그 나누어 쓰기

기록할 줄 수 `n`을 입력받아 `1번째 전투 기록`부터 `n번째 전투 기록`까지 쓰되, 파일 하나에 3줄까지만 쓰고 넘치면 다음 파일로 넘어가세요. 파일 이름은 `log_1.txt`, `log_2.txt`, ... 순서입니다. 파일마다 `using`으로 열고 닫아, 모든 파일이 확실히 닫히게 하세요. 다 쓴 뒤 각 파일을 `StreamReader`로 읽어 파일 이름과 함께 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
기록할 줄 수: 7
[log_1.txt]
1번째 전투 기록
2번째 전투 기록
3번째 전투 기록
[log_2.txt]
4번째 전투 기록
5번째 전투 기록
6번째 전투 기록
[log_3.txt]
7번째 전투 기록
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        Console.Write("기록할 줄 수: ");
        string input = Console.ReadLine();
        int n = int.Parse(input);
        int linesPerFile = 3;
        int fileCount = (n + linesPerFile - 1) / linesPerFile;

        int lineNumber = 1;
        for (int f = 1; f <= fileCount; f++)
        {
            using (StreamWriter sw = new StreamWriter($"log_{f}.txt"))
            {
                for (int k = 0; k < linesPerFile && lineNumber <= n; k++)
                {
                    sw.WriteLine($"{lineNumber}번째 전투 기록");
                    lineNumber++;
                }
            }
        }

        for (int f = 1; f <= fileCount; f++)
        {
            string path = $"log_{f}.txt";
            Console.WriteLine($"[{path}]");
            using (StreamReader sr = new StreamReader(path))
            {
                Console.Write(sr.ReadToEnd());
            }
        }
    }
}
```

- 파일 수는 `n`을 3으로 나눈 값을 올림한 수입니다. `(n + linesPerFile - 1) / linesPerFile`, 곧 `(n + 2) / 3`은 정수 나눗셈으로 올림을 구하는 식이라 `n`이 7이면 3이 됩니다.
- 바깥 `for`가 한 바퀴 돌 때마다 `using` 블록이 파일 하나를 열고, 블록이 끝나면서 그 파일을 닫습니다. 다음 파일을 열기 전에 앞 파일이 반드시 닫힙니다.
- 안쪽 `for`는 3줄을 쓰거나 `n`줄을 다 쓰면 멈춥니다. 그래서 마지막 파일에는 남은 한 줄만 들어갑니다.

</details>

---

[<< 이전 문서](./20-async-await.md) / [다음 문서 >>](./22-delegate.md)

[상위 문서로 돌아가기](./README.md)

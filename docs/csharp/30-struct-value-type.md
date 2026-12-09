# Chapter 30 struct와 값 형식

## 학습 목표

- `struct`에 필드, 생성자, 메서드를 넣어 값 형식을 만들 수 있다.
- `struct`가 대입, 전달, 반환될 때 복사된다는 것을 실행 결과로 설명할 수 있다.
- `struct`는 상속하지 못하는 값 묶음이라는 점을 `class`와 견주어 설명할 수 있다.
- 프로퍼티가 `struct`의 복사본을 돌려준다는 것을 이해하고 "꺼내서 고치고 다시 넣기"로 값을 바꿀 수 있다.
- 연산자 오버로딩으로 `+`, `-`, `*`를 정의할 수 있다.
- `readonly` 필드로 값이 바뀌지 않게 할 수 있다.
- `struct`와 `class` 중 맞는 것을 고를 수 있다.

## 본문

### 30-1 `struct`로 값 묶음 만들기

게임 화면의 위치는 `X`, `Y` 두 숫자가 늘 함께 다닙니다. 체력과 공격력, 빨강과 초록과 파랑처럼 함께 다니는 값 몇 개를 하나의 타입으로 묶고 싶을 때가 많습니다. Chapter 09의 `class`로도 묶을 수 있지만, C#에는 값 묶음을 만드는 예약어가 하나 더 있습니다. `class` 자리에 **`struct`**라고 쓰는 것입니다. `struct`로 만든 타입을 **구조체**라고 부릅니다.

`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다. 만드는 모양도 거의 같고, 맨 앞의 예약어만 `struct`입니다. 다른 점은 두 가지입니다.

| | `class` | `struct` |
|---|---|---|
| 변수 칸에 든 것 | 객체를 가리키는 참조 | 필드의 값 전체 |
| 상속 | 부모 클래스 하나를 물려받을 수 있음 | 물려받을 수도, 물려줄 수도 없음 |

첫째, 변수에 담기는 것이 다릅니다. Chapter 09-5에서 `class`로 만든 객체의 변수에는 객체가 아니라 참조가 들어 있다고 했습니다. `struct` 변수는 칸 안에 필드의 값이 통째로 들어 있습니다. `int` 변수 칸에 숫자가 그대로 들어 있는 것과 같습니다. 이렇게 변수 칸에 값 자체가 들어가는 타입을 **값 형식**, 변수 칸에 참조가 들어가는 타입을 **참조 형식**이라고 합니다. `int`, `float`, `bool`과 `struct`로 만든 타입은 값 형식이고, `class`로 만든 타입과 배열, `string`은 참조 형식입니다. 이 차이 때문에 생기는 일은 30-3부터 봅니다.

둘째, `struct`는 상속하지 못합니다. Chapter 12에서는 `class Slime : Monster`처럼 부모 클래스를 물려받았고, Chapter 13에서는 부모의 `virtual` 메서드를 자식이 `override`했습니다. `struct`에는 이런 부모와 자식 관계가 없습니다. `struct`는 다른 `struct`나 `class`를 물려받을 수 없고, 다른 타입의 부모가 될 수도 없습니다. 3차원 좌표 `Vec3`를 `Vec2`에서 물려받아 만들려고 `struct Vec3 : Vec2`라고 쓰면 빌드 오류가 납니다.

**빌드 오류**

```text
Program.cs(9,15): error CS0527: 인터페이스 목록에 있는 'Vec2' 형식이 인터페이스가 아닙니다.
```

`struct` 이름 뒤의 `:` 다음에는 Chapter 13의 인터페이스만 적을 수 있어서 이런 메시지가 나옵니다. `Vec3`가 필요하면 `X`, `Y`, `Z` 필드를 모두 가진 `struct`를 따로 만듭니다. 종류마다 다르게 동작해야 하는 몬스터 같은 대상은 `class`로, 부모와 자식을 나눌 일이 없는 작은 값 묶음은 `struct`로 만듭니다.

2차원 좌표를 담는 `Vec2`를 만들어 봅니다. 게임 화면의 위치나 이동 방향은 `X`, `Y` 두 숫자로 나타낼 수 있습니다. 생성자로 두 값을 한 번에 넣고, `Length2` 메서드로 원점에서 이 점까지 거리의 제곱 `X² + Y²`를 계산합니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public float Length2()
    {
        return X * X + Y * Y;
    }
}

class Program
{
    static void Main()
    {
        Vec2 a = new Vec2(3, 4);
        Console.WriteLine($"X = {a.X}, Y = {a.Y}");
        Console.WriteLine($"Length2 = {a.Length2()}");

        a.X = 6;
        Console.WriteLine($"X = {a.X}, Y = {a.Y}");
        Console.WriteLine($"Length2 = {a.Length2()}");
    }
}
```

**실행 결과**

```text
X = 3, Y = 4
Length2 = 25
X = 6, Y = 4
Length2 = 52
```

- `new Vec2(3, 4)`는 생성자를 불러 `X`에 3, `Y`에 4를 넣습니다. `class`와 똑같이 `new`로 만듭니다.
- `Length2()`는 `3 * 3 + 4 * 4`로 25를 돌려줍니다. 메서드 안의 `X`, `Y`는 이 `Vec2` 값 자신의 필드입니다.
- `a.X = 6;`으로 필드를 바꾼 뒤 다시 부르면 `6 * 6 + 4 * 4`인 52가 나옵니다.

거리의 제곱을 쓰는 이유가 있습니다. 진짜 거리는 제곱근을 구해야 하지만, "어느 쪽이 더 가까운가"만 알고 싶을 때는 제곱끼리 비교해도 답이 같습니다. 거리가 3과 5라면 제곱도 9와 25로 순서가 그대로입니다. 그래서 게임 코드는 계산이 가벼운 제곱 거리를 자주 씁니다.

`Vec2`처럼 "작고, 그 자체가 하나의 값인" 데이터가 `struct`에 어울립니다. 좌표 `(3, 4)`는 숫자 `7`처럼 값 그 자체이고, 같은 값을 여러 변수가 따로 가지고 있어도 문제가 없습니다. Unity가 위치와 방향을 나타내는 `Vector2`, `Vector3`, 회전을 나타내는 `Quaternion`, 색을 나타내는 `Color`를 모두 `struct`로 만든 이유도 이것입니다. 크기가 작아서 값을 통째로 복사해도 부담이 적습니다.

| 종류 | 예 | 담는 값 |
|---|---|---|
| 이 장의 `struct` | `Vec2` | `X`, `Y` |
| Unity의 `struct` | `Vector2` | `x`, `y` |
| Unity의 `struct` | `Vector3` | `x`, `y`, `z` |
| Unity의 `struct` | `Color` | `r`, `g`, `b`, `a` |

### 30-2 `ToString` 재정의

`Vec2`를 `Console.WriteLine`에 그대로 넘기면 무엇이 나올까요? 30-1의 `Vec2`에 `ToString`이 없는 상태로 `Console.WriteLine(a);`를 실행하면 다음처럼 타입 이름만 나옵니다.

```text
Vec2
```

모든 타입은 `object`의 `ToString()`을 물려받고, 기본 `ToString()`은 타입 이름을 돌려줍니다. `struct`도 마찬가지입니다. Chapter 13에서 `class`에 하던 대로 `public override string ToString()`을 만들어 원하는 모양을 돌려주면 됩니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2 a = new Vec2(1, 2);
        Vec2 b = new Vec2(1.5f, -3);

        Console.WriteLine(a);
        Console.WriteLine($"플레이어 위치: {b}");
        Console.WriteLine("문자열로: " + a.ToString());
    }
}
```

**실행 결과**

```text
(1, 2)
플레이어 위치: (1.5, -3)
문자열로: (1, 2)
```

- `Console.WriteLine(a)`는 `a.ToString()`을 불러 그 결과를 출력합니다. 재정의한 `ToString`이 `(1, 2)`를 돌려줍니다.
- 문자열 보간 `{b}` 안에서도 `ToString()`이 불립니다. `float` 값 `1.5`와 `-3`이 그대로 들어갑니다.
- `a.ToString()`처럼 직접 불러 문자열 연결에 써도 같은 결과입니다.

`float`는 소수 부분이 0이면 `1`처럼, 아니면 `1.5`처럼 출력됩니다. 그래서 `({X}, {Y})`만으로 좌표가 깔끔하게 보입니다. 이후의 예제는 모두 이 `ToString`을 넣은 `Vec2`를 씁니다.

### 30-3 대입하면 복사된다

`struct` 변수를 다른 변수에 대입하면 필드 전체가 복사됩니다. 복사본을 고쳐도 원본은 그대로입니다. 똑같은 모양의 `class Vec2Class`를 만들어 나란히 비교해 봅니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Vec2Class
{
    public float X;
    public float Y;

    public Vec2Class(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2 a = new Vec2(1, 2);
        Vec2 b = a;
        b.X = 10;
        Console.WriteLine($"struct: a = {a}, b = {b}");

        Vec2Class c = new Vec2Class(1, 2);
        Vec2Class d = c;
        d.X = 10;
        Console.WriteLine($"class : c = {c}, d = {d}");
    }
}
```

**실행 결과**

```text
struct: a = (1, 2), b = (10, 2)
class : c = (10, 2), d = (10, 2)
```

- `struct` 쪽은 `b.X = 10;`이 `b`만 바꿉니다. `a`는 `(1, 2)` 그대로입니다.
- `class` 쪽은 `d.X = 10;`을 했는데 `c`도 `(10, 2)`가 되었습니다. 두 변수가 같은 객체를 가리키기 때문입니다.
- 두 타입의 코드는 첫 줄의 `struct`와 `class`만 다릅니다. 그런데 결과가 다릅니다.

변수 칸에 든 것을 그림으로 그리면 차이가 분명합니다. 메서드의 변수 칸이 놓이는 메모리 영역을 **스택**, `new`로 만든 `class` 객체가 놓이는 영역을 **힙**이라고 부릅니다. 두 영역이 하는 일은 Chapter 21에서 자세히 다룹니다.

```text
struct Vec2                          class Vec2Class
스택                                  스택                     힙
┌────────────────────┐               ┌──────────────┐
│ a │ X = 1,  Y = 2  │               │ c │   ●──────┼───┐     ┌──────────────┐
├────────────────────┤               ├──────────────┤   ├───▶ │ Vec2Class    │
│ b │ X = 10, Y = 2  │ ← b만 바뀜    │ d │   ●──────┼───┘     │ X = 10, Y = 2│
└────────────────────┘               └──────────────┘         └──────────────┘
 칸마다 값이 따로 있음                  두 칸이 같은 객체 하나를 가리킴
```

대입은 언제나 변수 칸에 든 것을 복사합니다. 달라지는 것은 칸에 무엇이 들어 있느냐입니다.

- `struct`: 칸에 든 것이 값이므로 값이 복사됩니다. `Vec2 b = a;`는 `a` 칸의 내용 `X = 1, Y = 2`를 `b` 칸에 통째로 옮겨 적습니다. 그 순간부터 두 값은 아무 관계가 없습니다. 이것을 **값 복사**라고 합니다.
- `class`: 칸에 든 것이 참조이므로 참조가 복사됩니다. `Vec2Class d = c;`는 객체를 가리키는 참조만 옮겨 적고, 힙의 객체는 하나 그대로입니다. 어느 변수로 고쳐도 하나뿐인 객체가 바뀝니다. 이것을 **참조 복사**라고 합니다.

`int gold2 = gold;` 뒤에 `gold2`를 바꿔도 `gold`가 그대로인 것도 값 복사입니다. `struct`는 `int`와 같은 방식으로 복사됩니다.

좌표에는 `struct` 쪽 동작이 자연스럽습니다. 슬라임의 위치를 복사해 "드래곤이 나타날 위치"로 쓰고 그 값을 조금 옮겼는데 슬라임까지 움직인다면 이상하기 때문입니다.

### 30-4 기본값과 `null`

`struct` 변수에는 언제나 어떤 값이 들어 있습니다. 인자 없이 `new Vec2()`라고 쓰면 모든 필드가 기본값인 값이 만들어집니다. `float`의 기본값은 `0`이므로 `(0, 0)`입니다.

클래스 안에 `struct` 타입 필드나 프로퍼티가 있을 때도 같습니다. 객체를 만들면 참조 형식 멤버는 `null`로 시작하지만, `struct` 타입 멤버는 모든 필드가 0인 값으로 시작합니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Monster
{
    public string Name { get; set; }
    public Vec2 Position { get; set; }
}

class Program
{
    static void Main()
    {
        Vec2 a = new Vec2();
        Console.WriteLine($"new Vec2(): {a}");

        Monster slime = new Monster();
        Console.WriteLine($"Position: {slime.Position}");
        Console.WriteLine($"Name이 null인가요? {slime.Name == null}");

        // Vec2 c = null;
    }
}
```

**실행 결과**

```text
new Vec2(): (0, 0)
Position: (0, 0)
Name이 null인가요? True
```

- `new Vec2()`는 `(0, 0)`입니다. 생성자를 만들어 두었어도 인자 없는 `new Vec2()`는 쓸 수 있고, 이때는 모든 필드가 0입니다.
- `Monster` 객체의 `Position`은 아무것도 넣지 않았는데 `(0, 0)`입니다. `Position`을 써도 `NullReferenceException`이 나지 않습니다.
- 같은 객체의 `Name`은 참조 형식인 `string`이라 `null`로 시작합니다. 값을 넣지 않았으므로 빌드할 때 Chapter 10에서 본 CS8618 경고가 나오지만 실행은 됩니다.

마지막 줄의 주석을 풀어 `Vec2 c = null;`을 넣으면 빌드가 되지 않습니다.

**빌드 오류**

```text
Program.cs(37,18): error CS0037: 'Vec2'은(는) null을 허용하지 않는 값 형식이므로 null을 이 형식으로 변환할 수 없습니다.
```

`null`은 "가리키는 객체가 없다"는 참조의 값입니다. `struct` 변수 칸에는 참조가 아니라 값이 들어가므로 `null`을 넣을 자리가 없습니다. 값 형식에 "값이 아직 없음"을 담는 방법은 Chapter 26에서 다룹니다.

### 30-5 메서드에 넘기기

`struct`를 메서드의 인자로 넘기면 매개변수에 복사본이 들어갑니다. Chapter 08에서 `int`를 넘길 때와 같습니다. 메서드 안에서 매개변수를 고쳐도 호출한 쪽의 변수는 그대로입니다.

메서드로 `struct` 값을 바꾸고 싶다면 두 가지 방법이 있습니다.

- `ref`로 넘겨 호출한 쪽의 변수 자체를 고칩니다.
- 고친 값을 반환값으로 돌려주고, 호출한 쪽이 그 값을 다시 대입합니다.

세 메서드를 차례로 불러 비교합니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void TryMove(Vec2 p)
    {
        p.X += 1;
    }

    static void MoveRef(ref Vec2 p)
    {
        p.X += 1;
    }

    static Vec2 Moved(Vec2 p)
    {
        p.X += 1;
        return p;
    }

    static void Main()
    {
        Vec2 pos = new Vec2(0, 0);

        TryMove(pos);
        Console.WriteLine($"TryMove 뒤: {pos}");

        MoveRef(ref pos);
        Console.WriteLine($"MoveRef 뒤: {pos}");

        pos = Moved(pos);
        Console.WriteLine($"Moved 뒤  : {pos}");
    }
}
```

**실행 결과**

```text
TryMove 뒤: (0, 0)
MoveRef 뒤: (1, 0)
Moved 뒤  : (2, 0)
```

- `TryMove(pos)`는 `pos`의 복사본을 `p`에 받아 `p.X`를 1로 만들고 끝납니다. 메서드가 끝나면 `p`는 사라지므로 `pos`는 `(0, 0)` 그대로입니다.
- `MoveRef(ref pos)`의 `p`는 `Main`의 `pos` 칸 자체입니다. 그래서 `pos`가 `(1, 0)`이 됩니다.
- `Moved(pos)`도 복사본을 고치지만, 고친 값을 돌려줍니다. `pos = Moved(pos);`로 그 값을 받아 대입했으므로 `(2, 0)`이 됩니다.

`TryMove`가 실행되는 순간의 메모리는 다음과 같습니다.

```text
스택
┌─────────────────────────┐
│ Main    │ pos │ X = 0   │  ← 원본은 그대로
├─────────────────────────┤
│ TryMove │ p   │ X = 1   │  ← 복사본만 바뀜, 메서드가 끝나면 사라짐
└─────────────────────────┘
```

| 방법 | 선언 | 호출 | 원본이 바뀌나 |
|---|---|---|---|
| 값으로 넘기기 | `void TryMove(Vec2 p)` | `TryMove(pos);` | 아니요 |
| `ref`로 넘기기 | `void MoveRef(ref Vec2 p)` | `MoveRef(ref pos);` | 예 |
| 새 값 돌려받기 | `Vec2 Moved(Vec2 p)` | `pos = Moved(pos);` | 대입하면 예 |

Unity의 `Vector3` 관련 메서드는 대부분 세 번째 방식입니다. 계산한 새 값을 돌려줄 뿐 넘겨받은 값을 고치지 않으므로, 결과를 쓰려면 반드시 변수에 받아야 합니다. 이 방식은 "어떤 값이 바뀌는지"가 대입문에 드러나서 읽기 쉽습니다.

### 30-6 프로퍼티는 복사본을 돌려준다

`struct`를 클래스의 프로퍼티로 두면 생각과 다르게 동작하는 곳이 생깁니다. 위치를 프로퍼티 `Position`으로 가진 `Mover` 클래스를 만들고, `Position`의 `X`만 5로 바꾸려고 합니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Mover
{
    public Vec2 Position { get; set; }
}

class Program
{
    static void Main()
    {
        Mover mover = new Mover();
        mover.Position = new Vec2(0, 0);

        mover.Position.X = 5;
        Console.WriteLine(mover.Position);
    }
}
```

**빌드 오류**

```text
Program.cs(32,9): error CS1612: 'Mover.Position'은(는) 변수가 아니므로 해당 반환 값을 수정할 수 없습니다.
```

Chapter 10의 프로퍼티는 필드처럼 보이지만 실제로는 `get`과 `set` 메서드입니다. 자동 구현 프로퍼티 뒤에는 컴파일러가 만든 백킹 필드가 있고, `mover.Position`을 읽으면 `get`이 그 백킹 필드의 값을 돌려줍니다. 메서드가 `struct`를 돌려주면 언제나 복사본이 나옵니다.

```text
mover.Position.X = 5;

힙: Mover 객체                         get이 돌려준 값
┌───────────────────────────┐          ┌──────────────┐
│ 백킹 필드 │ X = 0, Y = 0  │ ─복사─▶  │ X = 0, Y = 0 │  ← 이름 없는 복사본
└───────────────────────────┘          └──────────────┘
                                         X를 5로 바꿔도 이 줄이 끝나면 사라짐
```

`get`이 돌려준 복사본은 어느 변수에도 담기지 않은 값입니다. 이 값의 `X`를 5로 바꿔도 문장이 끝나면 복사본은 버려지고, 객체 안의 위치는 그대로입니다. 바꾸려고 쓴 코드가 아무 일도 하지 않으므로 컴파일러는 이 코드를 실수로 보고 빌드를 막습니다. 오류 메시지의 "변수가 아니므로"가 바로 "이름 없는 복사본이므로"라는 뜻입니다.

`Position`이 프로퍼티가 아니라 `public Vec2 Position;` 필드라면 `mover.Position`은 객체 안의 변수 그 자체입니다. 그때는 `mover.Position.X = 5;`가 객체 안의 값을 바로 바꿉니다. 오류가 나는 것은 "프로퍼티가 돌려준 `struct`의 필드를 고치려 할 때"입니다.

Visual Studio에서는 이 줄의 `mover.Position`에 빨간 물결선이 생기고, 오류 목록에 CS1612가 나타납니다.

### 30-7 꺼내서 고치고 다시 넣기

프로퍼티의 `struct` 값을 바꾸는 방법은 세 단계입니다.

1. 프로퍼티 값을 지역 변수에 꺼냅니다. `get`이 불립니다.
2. 지역 변수의 필드를 고칩니다. 지역 변수는 진짜 변수이므로 고칠 수 있습니다.
3. 고친 값을 프로퍼티에 다시 넣습니다. `set`이 불립니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Mover
{
    public Vec2 Position { get; set; }
}

class Program
{
    static void Main()
    {
        Mover mover = new Mover();
        mover.Position = new Vec2(0, 0);
        Console.WriteLine($"처음: {mover.Position}");

        Vec2 pos = mover.Position;
        pos.X = 5;
        Console.WriteLine($"pos를 고친 뒤: {mover.Position}");

        mover.Position = pos;
        Console.WriteLine($"다시 넣은 뒤: {mover.Position}");
    }
}
```

**실행 결과**

```text
처음: (0, 0)
pos를 고친 뒤: (0, 0)
다시 넣은 뒤: (5, 0)
```

- `Vec2 pos = mover.Position;`은 위치의 복사본을 `pos`에 담습니다.
- `pos.X = 5;`를 한 뒤에도 `mover.Position`은 `(0, 0)`입니다. `pos`는 복사본이기 때문입니다.
- `mover.Position = pos;`로 `set`을 불러야 객체 안의 위치가 `(5, 0)`이 됩니다. 세 번째 단계를 빼먹으면 아무것도 바뀌지 않습니다.

Unity 코드에서 이 세 줄을 아주 자주 보게 됩니다. 게임 오브젝트의 위치 `transform.position`이 `Vector3` 타입의 프로퍼티이기 때문입니다. 다음은 Unity 코드이며, 읽기만 합니다.

```csharp
// transform.position.x = 5f;   // CS1612 오류

Vector3 p = transform.position;
p.x = 5f;
transform.position = p;
```

Unity의 `Vector3`는 필드 이름이 소문자 `x`, `y`, `z`입니다. 물리 속도 `linearVelocity`, 스프라이트 색 `color`도 `struct` 타입 프로퍼티라서 같은 세 줄로 바꿉니다.

### 30-8 오류 없이 무시되는 경우

CS1612는 고마운 오류입니다. 실수를 빌드 단계에서 알려 주기 때문입니다. 더 위험한 것은 같은 실수를 해도 오류가 나지 않는 경우입니다. 필드에 직접 대입하는 대신 값을 바꾸는 **메서드**를 부르면 컴파일러가 막지 않습니다.

`Vec2`에 `X`를 `dx`만큼 옮기는 `Shift` 메서드를 넣고, 지역 변수와 프로퍼티에 각각 불러 봅니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public void Shift(float dx)
    {
        X += dx;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Mover
{
    public Vec2 Position { get; set; }
}

class Program
{
    static void Main()
    {
        Vec2 local = new Vec2(0, 0);
        local.Shift(3);
        Console.WriteLine($"지역 변수: {local}");

        Mover mover = new Mover();
        mover.Position = new Vec2(0, 0);
        mover.Position.Shift(3);
        Console.WriteLine($"프로퍼티: {mover.Position}");

        Vec2 pos = mover.Position;
        pos.Shift(3);
        mover.Position = pos;
        Console.WriteLine($"다시 넣은 뒤: {mover.Position}");
    }
}
```

**실행 결과**

```text
지역 변수: (3, 0)
프로퍼티: (0, 0)
다시 넣은 뒤: (3, 0)
```

- 지역 변수 `local`에 부른 `Shift(3)`은 `local` 자신을 바꿉니다. `(3, 0)`이 됩니다.
- `mover.Position.Shift(3);`은 빌드 오류도 경고도 없이 실행됩니다. 하지만 `get`이 돌려준 복사본의 `X`만 3이 되고 그 복사본은 버려집니다. 출력은 `(0, 0)`입니다.
- 꺼내서 고치고 다시 넣으면 `(3, 0)`이 됩니다.

컴파일러가 메서드 호출을 막지 않는 이유는, 메서드가 값을 바꾸는지 읽기만 하는지 호출하는 쪽에서는 알 수 없기 때문입니다. `Length2()`나 `ToString()`처럼 읽기만 하는 메서드는 복사본에 불러도 아무 문제가 없습니다.

이 실수는 프로그램이 멀쩡히 실행되고 결과만 틀리므로 찾기 어렵습니다. Unity에서도 같은 일이 생깁니다. 다음은 Unity 코드이며, 읽기만 합니다.

```csharp
transform.position.Normalize();   // 오류는 없지만 위치는 그대로
```

`Normalize`는 `Vector3` 자신을 바꾸는 메서드라서 `transform.position`이 돌려준 복사본만 바뀝니다. "값을 바꿨는데 화면에 변화가 없다"면 먼저 `struct` 프로퍼티에 값을 바꾸는 메서드를 부르지 않았는지 확인합니다. 이 실수를 아예 막는 방법은 30-13의 `readonly`입니다.

### 30-9 배열 안의 `struct`

`struct`를 배열에 담으면 배열의 칸마다 값이 통째로 들어갑니다. `new Vec2[2]`는 `Vec2` 두 개가 들어갈 칸을 만들고, 두 칸은 모든 필드가 0인 값으로 시작합니다.

배열의 요소 `arr[0]`은 배열 안의 칸, 곧 변수 그 자체입니다. 프로퍼티처럼 복사본을 돌려주지 않으므로 `arr[0].X = 7;`은 배열 안의 값을 바로 바꿉니다. 다만 요소를 다른 변수에 꺼내는 것은 대입이므로 그때는 값이 복사됩니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2[] arr = new Vec2[2];
        Console.WriteLine($"처음 arr[0]: {arr[0]}");

        arr[0].X = 7;
        Console.WriteLine($"바로 고친 뒤 arr[0]: {arr[0]}");

        Vec2 item = arr[1];
        item.X = 5;
        Console.WriteLine($"꺼내서 고친 뒤 arr[1]: {arr[1]}");

        arr[1] = item;
        Console.WriteLine($"다시 넣은 뒤 arr[1]: {arr[1]}");

        foreach (Vec2 v in arr)
        {
            // v.X = 0;
            Console.WriteLine(v);
        }
    }
}
```

**실행 결과**

```text
처음 arr[0]: (0, 0)
바로 고친 뒤 arr[0]: (7, 0)
꺼내서 고친 뒤 arr[1]: (0, 0)
다시 넣은 뒤 arr[1]: (5, 0)
(7, 0)
(5, 0)
```

- `new Vec2[2]`의 요소는 처음에 모두 `(0, 0)`입니다. `arr[0].X = 7;`로 배열 안의 첫 칸이 바로 `(7, 0)`이 되었습니다.
- `Vec2 item = arr[1];`은 배열 칸의 값을 `item`에 복사합니다. `item.X = 5;`로 고쳐도 배열 안의 값은 `(0, 0)`입니다.
- `arr[1] = item;`으로 다시 넣어야 배열 안의 값이 `(5, 0)`이 됩니다.
- `foreach`의 `v`는 요소를 하나씩 복사해 받은 변수입니다. 읽고 출력하는 데는 문제가 없습니다.

주석으로 막아 둔 `v.X = 0;`을 풀면 다음 빌드 오류가 납니다.

**빌드 오류**

```text
Program.cs(39,13): error CS1654: 'foreach 반복 변수'인 'v'의 멤버는 수정할 수 없습니다.
```

`v`는 복사본이라 고쳐도 배열 안의 값이 바뀌지 않으므로 컴파일러가 막습니다. 배열 안의 `struct`를 고칠 때는 `for`와 인덱스로 `arr[i].X = 0;`처럼 씁니다.

| 코드 | 결과 | 이유 |
|---|---|---|
| `arr[0].X = 7;` | 배열 안의 값이 바뀜 | 배열 요소는 변수 그 자체 |
| `Vec2 item = arr[1]; item.X = 5;` | `item`만 바뀜 | 대입이 값을 복사 |
| `foreach` 안의 `v.X = 0;` | CS1654 빌드 오류 | 반복 변수가 복사본 |
| `mover.Position.X = 7;` | CS1612 빌드 오류 | 프로퍼티가 복사본을 돌려줌 |
| `mover.Position.Shift(7);` | 오류 없이 복사본만 바뀜 | 복사본에 메서드를 부름 |

담긴 것이 `class` 객체라면 이런 일이 없습니다. `Monster[]` 배열의 칸에는 참조가 들어 있습니다. `Monster m = monsters[0];`으로 꺼내도, `foreach (Monster m in monsters)`로 받아도 복사되는 것은 참조이고 그 참조가 가리키는 객체는 하나뿐이므로 `m.Hp = 50;`이 객체를 바로 바꿉니다. 복사본 문제는 `struct`를 담았을 때만 생깁니다.

크기가 늘어나는 `List<T>`에 `struct`를 담으면 배열과 다르게 동작합니다. 이 차이는 Chapter 25에서 다룹니다.

### 30-10 연산자 오버로딩 `+`와 `-`

두 위치를 더하거나 빼는 일은 게임에서 아주 흔합니다. 필드를 하나씩 계산하면 다음과 같습니다.

```csharp
Vec2 sum = new Vec2(a.X + b.X, a.Y + b.Y);
```

숫자처럼 `a + b`라고 쓸 수 있으면 훨씬 읽기 쉽습니다. 내가 만든 타입에 `+`, `-` 같은 연산자의 뜻을 정해 주는 것을 **연산자 오버로딩**이라고 합니다. Chapter 08의 메서드 오버로딩이 같은 이름에 여러 뜻을 주듯, 연산자 오버로딩은 `+` 기호에 새 타입용 뜻을 하나 더 줍니다.

연산자는 다음 모양의 `static` 메서드로 정의합니다.

```text
public static 반환형 operator 기호(왼쪽 피연산자, 오른쪽 피연산자)
{
    return 결과;
}
```

- 반드시 `public static`입니다. 특정 값 하나에 속한 동작이 아니라 두 값을 받아 결과를 만드는 계산이기 때문입니다.
- 메서드 이름 자리에 `operator +`처럼 `operator`와 기호를 씁니다.
- 매개변수 중 적어도 하나는 이 `struct` 자신의 타입이어야 합니다.

`Vec2`에 `+`와 `-`를 정의하고, 플레이어와 적의 위치로 계산해 봅니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public static Vec2 operator +(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X + b.X, a.Y + b.Y);
    }

    public static Vec2 operator -(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X - b.X, a.Y - b.Y);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2 player = new Vec2(2, 1);
        Vec2 enemy = new Vec2(5, 3);

        Vec2 sum = player + enemy;
        Vec2 toEnemy = enemy - player;
        Vec2 toPlayer = player - enemy;

        Console.WriteLine($"player + enemy: {sum}");
        Console.WriteLine($"enemy - player: {toEnemy}");
        Console.WriteLine($"player - enemy: {toPlayer}");
        Console.WriteLine($"player: {player}, enemy: {enemy}");
    }
}
```

**실행 결과**

```text
player + enemy: (7, 4)
enemy - player: (3, 2)
player - enemy: (-3, -2)
player: (2, 1), enemy: (5, 3)
```

- `player + enemy`를 만나면 컴파일러가 `operator +(player, enemy)`를 부릅니다. 결과는 `(2 + 5, 1 + 3)`인 `(7, 4)`입니다.
- `enemy - player`는 `(3, 2)`입니다. 플레이어 위치에서 출발해 X로 3, Y로 2만큼 가면 적이 있다는 뜻입니다. 이렇게 "도착점 - 출발점"은 출발점에서 도착점으로 가는 **방향**과 거리를 나타냅니다.
- 빼는 순서를 바꾼 `player - enemy`는 `(-3, -2)`로, 적에서 플레이어로 가는 반대 방향입니다.
- 마지막 줄에서 `player`와 `enemy`는 처음 값 그대로입니다. 연산자는 새 `Vec2`를 만들어 돌려줄 뿐, 피연산자를 바꾸지 않습니다. `int`의 `a + b`가 `a`를 바꾸지 않는 것과 같습니다.

```text
Y
3 ┤                   ● enemy (5, 3)
2 ┤
1 ┤       ● player (2, 1)
0 ┼───┬───┬───┬───┬───┬───▶ X
  0   1   2   3   4   5

player에서 X로 3칸, Y로 2칸 가면 enemy
enemy - player = (3, 2)
```

Unity에서는 `Vector3 direction = enemy.position - player.position;`처럼 적을 향하는 방향을 구합니다. `Vector3`에 `-` 연산자가 미리 정의되어 있기 때문입니다.

### 30-11 `*`와 `+=`

움직이는 물체는 매 프레임 "위치 += 속도 × 시간"으로 위치를 바꿉니다. **프레임**은 게임 화면이 한 번 그려지는 단위이고, 한 프레임에 걸린 시간을 흔히 `deltaTime`이라고 부릅니다. 속도 `Vec2`에 시간 `float`을 곱하려면 `Vec2 * float` 연산자가 필요합니다.

연산자의 두 매개변수는 타입이 달라도 됩니다. 왼쪽이 `Vec2`, 오른쪽이 `float`인 `operator *`를 정의하고, `deltaTime = 0.5f`로 세 프레임을 움직여 봅니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public static Vec2 operator +(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X + b.X, a.Y + b.Y);
    }

    public static Vec2 operator *(Vec2 v, float k)
    {
        return new Vec2(v.X * k, v.Y * k);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2 position = new Vec2(0, 0);
        Vec2 velocity = new Vec2(2, 1);
        float deltaTime = 0.5f;

        for (int frame = 1; frame <= 3; frame++)
        {
            position += velocity * deltaTime;
            Console.WriteLine($"{frame}프레임: {position}");
        }

        // Vec2 twice = 2 * velocity;
    }
}
```

**실행 결과**

```text
1프레임: (1, 0.5)
2프레임: (2, 1)
3프레임: (3, 1.5)
```

- `velocity * deltaTime`은 `operator *(velocity, 0.5f)`를 불러 `(2 * 0.5, 1 * 0.5)`인 `(1, 0.5)`를 만듭니다.
- `position += ...`은 `position = position + ...`과 같습니다. `+`를 정의하면 `+=`는 따로 정의하지 않아도 쓸 수 있습니다. `-`를 정의하면 `-=`, `*`를 정의하면 `*=`도 마찬가지입니다.
- 프레임마다 `(1, 0.5)`씩 더해져 `(1, 0.5)`, `(2, 1)`, `(3, 1.5)`가 됩니다.

`+=`는 `struct` 프로퍼티에도 쓸 수 있습니다. `mover.Position += velocity;`는 컴파일러가 `mover.Position = mover.Position + velocity;`로 바꿉니다. `get`으로 꺼내고, `+`로 새 값을 만들고, `set`으로 다시 넣는 세 단계가 한 줄에 들어 있는 셈이라 CS1612가 나지 않고 값도 제대로 바뀝니다. Unity의 `transform.position += velocity * Time.deltaTime;`이 잘 동작하는 이유입니다.

주석으로 막아 둔 `Vec2 twice = 2 * velocity;`를 풀면 빌드 오류가 납니다.

**빌드 오류**

```text
Program.cs(44,22): error CS0019: '*' 연산자는 'int' 및 'Vec2' 형식의 피연산자에 적용할 수 없습니다.
```

정의한 것은 "왼쪽 `Vec2`, 오른쪽 `float`"인 `*` 하나뿐입니다. 수학에서는 `2 × v`와 `v × 2`가 같지만, 컴파일러는 피연산자의 순서까지 맞는 연산자를 찾습니다. 숫자를 앞에 쓰고 싶다면 순서를 바꾼 연산자를 하나 더 정의합니다.

```csharp
public static Vec2 operator *(float k, Vec2 v)
{
    return new Vec2(v.X * k, v.Y * k);
}
```

이것을 `Vec2` 안에 추가하면 `2 * velocity`도 `(4, 2)`가 됩니다. `2`는 `int`지만 `float` 매개변수에 넣을 때 암시적으로 변환됩니다. Unity의 `Vector3`는 두 순서를 모두 정의해 두었습니다.

### 30-12 `struct`의 비교

`int`끼리는 `==`로 비교합니다. 하지만 필드만 같은 두 `Vec2`를 `==`로 비교하면 빌드 오류가 납니다. 연산자 오버로딩으로 `==`를 정의하지 않았기 때문입니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2 a = new Vec2(1, 2);
        Vec2 b = new Vec2(1, 2);
        Vec2 c = new Vec2(3, 2);

        // Console.WriteLine(a == b);
        Console.WriteLine($"a.Equals(b): {a.Equals(b)}");
        Console.WriteLine($"a.Equals(c): {a.Equals(c)}");
        Console.WriteLine($"필드 비교: {a.X == b.X && a.Y == b.Y}");
    }
}
```

**실행 결과**

```text
a.Equals(b): True
a.Equals(c): False
필드 비교: True
```

- `a.Equals(b)`는 `True`입니다. `struct`가 기본으로 가진 `Equals`는 두 값의 필드를 하나씩 비교합니다. `a`와 `b`는 `X`, `Y`가 모두 같습니다.
- `a.Equals(c)`는 `X`가 1과 3으로 다르므로 `False`입니다.
- 필드를 `&&`로 직접 비교해도 같은 답을 얻습니다.

주석으로 막아 둔 `Console.WriteLine(a == b);`를 풀면 다음 빌드 오류가 납니다.

**빌드 오류**

```text
Program.cs(28,27): error CS0019: '==' 연산자는 'Vec2' 및 'Vec2' 형식의 피연산자에 적용할 수 없습니다.
```

`class`는 `==`를 정의하지 않아도 "같은 객체를 가리키는가"를 비교할 수 있습니다. 하지만 `struct`에는 참조가 없으므로 기본 `==`가 없습니다. `operator ==`를 정의하면 쓸 수 있게 되지만, 그때는 `operator !=`도 짝으로 정의해야 하고 `Equals`와 `GetHashCode`도 함께 재정의하라는 경고가 나옵니다. 이 과정은 `operator ==`를 직접 정의하지 않고, `struct` 값을 비교할 때 `Equals`를 씁니다.

| 비교 | `class` 객체 | `struct` 값 |
|---|---|---|
| `a == b` | 같은 객체를 가리키면 `True` | `operator ==`가 없으면 CS0019 |
| `a.Equals(b)` | 재정의하지 않았다면 같은 객체일 때만 `True` | 필드가 모두 같으면 `True` |

Unity의 `Vector3`는 `==`를 정의해 두어 `a == b`로 비교할 수 있습니다.

### 30-13 `readonly` 필드

30-8의 조용한 실수는 `struct`의 필드가 바뀔 수 있어서 생깁니다. 필드 앞에 `readonly`를 붙이면 그 필드는 생성자 안에서만 값을 넣을 수 있고, 그 뒤로는 바꿀 수 없습니다. 이런 필드를 **읽기 전용 필드**라고 합니다.

필드를 바꿀 수 없으니 "옮기기" 같은 동작은 자신을 고치지 않고 옮긴 새 값을 돌려주는 메서드로 만듭니다. 아래 `Vec2`는 `X`, `Y`가 `readonly`이고, `Shifted` 메서드가 새 `Vec2`를 돌려줍니다. 클래스의 필드에 붙인 `readonly`도 함께 봅니다.

```csharp
using System;

struct Vec2
{
    public readonly float X;
    public readonly float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public Vec2 Shifted(float dx)
    {
        return new Vec2(X + dx, Y);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Inventory
{
    private readonly string[] items = new string[10];
    private int count = 0;

    public void Add(string name)
    {
        items[count] = name;
        count++;
    }

    public int Count
    {
        get { return count; }
    }
}

class Program
{
    static void Main()
    {
        Vec2 p = new Vec2(1, 2);
        // p.X = 5;
        Vec2 q = p.Shifted(3);
        Console.WriteLine($"p = {p}, q = {q}");

        Inventory bag = new Inventory();
        bag.Add("포션");
        bag.Add("검");
        Console.WriteLine($"아이템 수: {bag.Count}");
    }
}
```

**실행 결과**

```text
p = (1, 2), q = (4, 2)
아이템 수: 2
```

- 생성자 안의 `X = x;`, `Y = y;`는 허용됩니다. 읽기 전용 필드에 값을 넣을 수 있는 곳은 생성자와 필드 선언의 초기값뿐입니다.
- `p.Shifted(3)`은 `p`를 바꾸지 않고 `(4, 2)`인 새 값을 돌려줍니다. `p`는 `(1, 2)` 그대로입니다.
- `Inventory`의 `items`도 `readonly`인데 `Add`가 `items[count] = name;`으로 배열 칸에 아이템을 넣는 데는 문제가 없습니다. 아이템 수가 2입니다.

주석으로 막아 둔 `p.X = 5;`를 풀면 빌드 오류가 납니다.

**빌드 오류**

```text
Program.cs(47,9): error CS0191: 읽기 전용 필드에는 할당할 수 없습니다. 단, 필드가 정의된 형식의 생성자 또는 초기값 전용 setter나 변수 이니셜라이저에서는 예외입니다.
```

메시지의 "초기값 전용 setter"는 이 과정에서 쓰지 않는 문법이고, "변수 이니셜라이저"는 필드 선언에 붙인 `= 값`입니다. 같은 이유로 `struct` 안에 `X += dx;`처럼 자기 필드를 바꾸는 `Shift` 메서드를 만들어도 CS0191이 납니다. 값을 바꾸는 메서드를 만들 수 없으니, `mover.Position.Shift(3);`처럼 복사본만 바뀌는 조용한 실수도 생길 수 없습니다. 필드를 바꾸는 방법이 "새 값을 만들어 통째로 대입"하는 것 하나뿐이기 때문입니다.

`p = p.Shifted(3);`처럼 변수 `p`에 새 값을 통째로 대입하는 것은 괜찮습니다. `readonly`가 막는 것은 필드 하나를 고치는 일이지, 변수에 다른 값을 넣는 일이 아닙니다.

클래스의 참조 형식 필드에 붙인 `readonly`는 뜻이 조금 다릅니다. `items` 칸에 든 것은 배열을 가리키는 참조이므로, `readonly`는 "이 필드가 다른 배열을 가리키게 바꿀 수 없다"는 뜻입니다. 배열의 내용은 여전히 바꿀 수 있습니다. `Add` 메서드 안의 `items[count] = name;`을 `items = new string[20];`으로 바꾸면 다음 오류가 납니다.

**빌드 오류**

```text
Program.cs(32,9): error CS0191: 읽기 전용 필드에는 할당할 수 없습니다. 단, 필드가 정의된 형식의 생성자 또는 초기값 전용 setter나 변수 이니셜라이저에서는 예외입니다.
```

| `readonly`를 붙인 필드 | 막는 것 | 막지 않는 것 |
|---|---|---|
| `struct`의 값 필드 `readonly float X` | `p.X = 5;`, 메서드 안의 `X += dx;` | 생성자 안의 대입, 변수 `p`에 새 값 대입 |
| 클래스의 참조 필드 `readonly string[] items` | `items = new string[20];` | `items[0] = "포션";` 같은 내용 변경 |

인벤토리, 몬스터 목록처럼 객체가 만들어질 때 한 번 정해지고 다른 것으로 바뀌면 안 되는 필드에는 `readonly`를 붙여 두면 실수로 새 배열을 대입하는 일을 막을 수 있습니다.

### 30-14 `struct`와 `class` 고르기

몬스터는 `class`, 몬스터의 위치는 `struct`로 두는 것이 자연스럽습니다. 두 가지가 함께 있을 때 어떻게 동작하는지 봅니다. `Monster`의 `Position`은 프로퍼티가 아니라 필드입니다.

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Monster
{
    public string Name;
    public int Hp;
    public Vec2 Position;

    public Monster(string name, int hp, Vec2 position)
    {
        Name = name;
        Hp = hp;
        Position = position;
    }
}

class Program
{
    static void Main()
    {
        Vec2 spawn = new Vec2(4, 0);
        Monster slime = new Monster("슬라임", 30, spawn);
        Monster target = slime;

        target.Hp -= 10;
        target.Position.X = 9;

        Console.WriteLine($"{slime.Name} Hp: {slime.Hp}, 위치: {slime.Position}");
        Console.WriteLine($"spawn: {spawn}");
    }
}
```

**실행 결과**

```text
슬라임 Hp: 20, 위치: (9, 0)
spawn: (4, 0)
```

- `target`과 `slime`은 같은 `Monster` 객체를 가리킵니다. `target`으로 깎은 `Hp`와 옮긴 위치가 `slime`으로 읽어도 보입니다. 몬스터는 "그 슬라임" 하나뿐이어야 하므로 `class`가 맞습니다.
- `spawn`은 생성자에 넘길 때 복사되어 객체의 `Position` 필드에 들어갔습니다. 몬스터를 `(9, 0)`으로 옮겨도 처음 나타난 자리 `spawn`은 `(4, 0)` 그대로입니다. 위치는 값이므로 `struct`가 맞습니다.
- `Position`이 필드이므로 `target.Position.X = 9;`가 객체 안의 값을 바로 바꿉니다.

| 기준 | `struct` | `class` |
|---|---|---|
| 대입, 인자 전달 | 값 전체가 복사됨 | 참조만 복사되어 같은 객체를 공유 |
| `null` | 담을 수 없음, 기본값은 모든 필드가 0 | 담을 수 있음, 기본값은 `null` |
| 어울리는 데이터 | 작고 그 자체가 값인 것: 좌표, 색, 크기, 금액 | 정체성이 있고 상태가 바뀌는 대상: 플레이어, 몬스터, 인벤토리 |
| 상속 | 할 수 없음 | 부모 클래스 하나를 물려받을 수 있음 |
| 주의할 점 | 프로퍼티가 복사본을 돌려줌 | 여러 변수가 같은 객체를 바꿀 수 있음 |
| Unity 예 | `Vector2`, `Vector3`, `Quaternion`, `Color`, `Rect` | `GameObject`, `Transform`, `MonoBehaviour` |

고를 때는 "이 데이터가 두 군데에 따로 있어도 되는가"를 물어봅니다. 같은 좌표 `(4, 0)`이 두 변수에 따로 있어도 아무 문제가 없으면 `struct`가 어울리고, 같은 몬스터가 두 마리로 갈라지면 안 되면 `class`가 어울립니다. 필드가 많아 크기가 큰 데이터는 복사할 때마다 그 크기만큼 옮겨 적어야 하므로 `class`로 만듭니다.

실제로는 `struct`를 직접 만들 일보다 Unity가 만든 `struct`를 쓸 일이 훨씬 많습니다. 그래서 "이 타입이 `struct`인가"를 알아보는 것이 중요합니다. Visual Studio에서 타입 이름 위에 마우스를 올리면 설명 창의 첫 단어로 알 수 있습니다. 이 장의 `Vec2` 위에 올리면 `struct Vec2`, Unity 프로젝트에서 `Vector3` 위에 올리면 `struct UnityEngine.Vector3`가 보입니다. `struct`라면 프로퍼티에서 꺼낸 값은 복사본이라는 것을 떠올리면 됩니다.

벡터의 길이와 방향을 구하는 계산은 알고리즘 과정 Chapter 04에서 이 `Vec2`와 같은 모양의 `struct`로 이어 갑니다.

## 연습문제

입력 예의 한 줄은 `Console.ReadLine()` 한 번으로 읽는 한 줄입니다. 정답 코드는 입력 안내 문구 없이 결과만 출력하므로, 출력 예는 프로그램이 출력하는 내용 그대로입니다.

### 쉬움

#### 1. 능력치 구조체

`Hp`, `Atk` 필드를 가진 `struct Stat`을 만드세요. 두 값을 받는 생성자, 전투력 `Hp + Atk * 10`을 돌려주는 `Power()` 메서드, `HP 100 / ATK 15` 모양을 돌려주는 `ToString`을 넣습니다. 체력과 공격력을 한 줄씩 입력받아 `Stat`을 만들고 출력하세요.

**입력 예**

```text
100
15
```

**출력 예**

```text
HP 100 / ATK 15
전투력: 250
```

<details><summary>정답</summary>

```csharp
using System;

struct Stat
{
    public int Hp;
    public int Atk;

    public Stat(int hp, int atk)
    {
        Hp = hp;
        Atk = atk;
    }

    public int Power()
    {
        return Hp + Atk * 10;
    }

    public override string ToString()
    {
        return $"HP {Hp} / ATK {Atk}";
    }
}

class Program
{
    static void Main()
    {
        int hp = int.Parse(Console.ReadLine());
        int atk = int.Parse(Console.ReadLine());

        Stat stat = new Stat(hp, atk);
        Console.WriteLine(stat);
        Console.WriteLine($"전투력: {stat.Power()}");
    }
}
```

`Console.WriteLine(stat)`은 재정의한 `ToString()`을 부릅니다. `Power()`는 `100 + 15 * 10`으로 250을 돌려줍니다.

</details>

#### 2. 복사본에 금화 더하기

`Gold` 필드 하나만 가진 `struct Coin`과 `class Wallet`을 만드세요. 각각 `Gold`가 50인 원본을 만들고, 다른 변수에 대입한 복사본의 `Gold`에 100을 더한 뒤 원본과 복사본을 출력하세요.

**입력 예**

없음

**출력 예**

```text
struct 원본: 50, 복사본: 150
class 원본: 150, 복사본: 150
```

<details><summary>정답</summary>

```csharp
using System;

struct Coin
{
    public int Gold;
}

class Wallet
{
    public int Gold;
}

class Program
{
    static void Main()
    {
        Coin coin = new Coin();
        coin.Gold = 50;
        Coin coinCopy = coin;
        coinCopy.Gold += 100;

        Wallet wallet = new Wallet();
        wallet.Gold = 50;
        Wallet walletCopy = wallet;
        walletCopy.Gold += 100;

        Console.WriteLine($"struct 원본: {coin.Gold}, 복사본: {coinCopy.Gold}");
        Console.WriteLine($"class 원본: {wallet.Gold}, 복사본: {walletCopy.Gold}");
    }
}
```

`Coin coinCopy = coin;`은 값을 복사하므로 `coin`은 50 그대로입니다. `Wallet walletCopy = wallet;`은 참조를 복사하므로 두 변수가 같은 객체를 가리키고, 둘 다 150이 됩니다.

</details>

#### 3. 회복 메서드 고치기

다음 `Heal` 메서드는 `Stat`의 `Hp`를 늘리지 못합니다.

```csharp
static void Heal(Stat s, int amount)
{
    s.Hp += amount;
}
```

이 메서드 대신 회복한 새 값을 돌려주는 `static Stat Healed(Stat s, int amount)`를 만드세요. 문제 1의 `Stat`을 `HP 40 / ATK 12`로 만들고, 회복량을 입력받아 회복 전과 후를 출력하세요.

**입력 예**

```text
30
```

**출력 예**

```text
회복 전: HP 40 / ATK 12
회복 후: HP 70 / ATK 12
```

<details><summary>정답</summary>

```csharp
using System;

struct Stat
{
    public int Hp;
    public int Atk;

    public Stat(int hp, int atk)
    {
        Hp = hp;
        Atk = atk;
    }

    public override string ToString()
    {
        return $"HP {Hp} / ATK {Atk}";
    }
}

class Program
{
    static Stat Healed(Stat s, int amount)
    {
        s.Hp += amount;
        return s;
    }

    static void Main()
    {
        int amount = int.Parse(Console.ReadLine());

        Stat stat = new Stat(40, 12);
        Console.WriteLine($"회복 전: {stat}");

        stat = Healed(stat, amount);
        Console.WriteLine($"회복 후: {stat}");
    }
}
```

`Heal`은 복사본 `s`만 고치고 끝나서 원본이 그대로였습니다. `Healed`는 고친 복사본을 돌려주고, `stat = Healed(stat, amount);`로 받아 대입하므로 원본이 바뀝니다. `ref`로 넘겨도 되지만, 새 값을 돌려받는 방식이 Unity에서 더 흔합니다.

</details>

#### 4. 배열 안의 좌표 고치기

`Vec2[]` 배열에 `(0, 0)`, `(1, 1)`, `(2, 4)`를 넣으세요. 바꿀 인덱스와 새 `X` 값을 입력받아, 먼저 그 칸의 좌표를 변수 `before`에 꺼내 두고 배열 안 좌표의 `X`만 바꾸세요. `before`를 `바꾸기 전:` 뒤에 출력한 다음 모든 좌표를 출력하세요.

**입력 예**

```text
1
5
```

**출력 예**

```text
바꾸기 전: (1, 1)
0: (0, 0)
1: (5, 1)
2: (2, 4)
```

<details><summary>정답</summary>

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2[] points = { new Vec2(0, 0), new Vec2(1, 1), new Vec2(2, 4) };

        int index = int.Parse(Console.ReadLine());
        float newX = float.Parse(Console.ReadLine());

        Vec2 before = points[index];
        points[index].X = newX;

        Console.WriteLine($"바꾸기 전: {before}");
        for (int i = 0; i < points.Length; i++)
        {
            Console.WriteLine($"{i}: {points[i]}");
        }
    }
}
```

배열 요소는 변수 그 자체이므로 `points[index].X = newX;`가 배열 안의 값을 바로 바꿉니다. `before`는 바꾸기 전에 복사해 둔 값이라 `(1, 1)` 그대로입니다. `before.X = newX;`라고 쓰면 복사본만 바뀌고 `1: (1, 1)`이 그대로 출력됩니다.

</details>

#### 5. 적을 향하는 방향

`Vec2`에 `-` 연산자를 정의하세요. 첫 줄에 플레이어 위치, 둘째 줄에 적 위치를 `2 1`처럼 공백으로 나누어 입력받고, 플레이어에서 적으로 가는 방향과 적에서 플레이어로 가는 방향을 출력하세요.

**입력 예**

```text
2 1
5 3
```

**출력 예**

```text
플레이어에서 적으로: (3, 2)
적에서 플레이어로: (-3, -2)
```

<details><summary>정답</summary>

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public static Vec2 operator -(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X - b.X, a.Y - b.Y);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static Vec2 ReadVec2()
    {
        string[] parts = Console.ReadLine().Split(' ');
        return new Vec2(float.Parse(parts[0]), float.Parse(parts[1]));
    }

    static void Main()
    {
        Vec2 player = ReadVec2();
        Vec2 enemy = ReadVec2();

        Console.WriteLine($"플레이어에서 적으로: {enemy - player}");
        Console.WriteLine($"적에서 플레이어로: {player - enemy}");
    }
}
```

"도착점 - 출발점"이 출발점에서 도착점으로 가는 방향입니다. 그래서 플레이어에서 적으로 가는 방향은 `enemy - player`입니다. 두 줄의 입력을 같은 방식으로 읽으므로 `ReadVec2` 메서드로 묶었습니다.

</details>

### 보통

#### 6. 몬스터의 능력치 프로퍼티

문제 1의 `Stat`에서 `Power()`를 뺀 것을 쓰세요. `Monster` 클래스는 `Name` 프로퍼티와 `Stat Stats { get; set; }` 프로퍼티, 두 값을 받는 생성자, 피해를 받는 `TakeDamage(int damage)` 메서드를 가집니다. `TakeDamage`는 `Hp`를 피해만큼 줄이되 0보다 작아지지 않게 합니다. `HP 100 / ATK 20`인 `오크`를 만들고, 피해를 세 번 입력받아 매번 능력치를 출력하세요. `Stats.Hp -= damage;`는 CS1612 오류가 나므로 쓸 수 없습니다.

**입력 예**

```text
30
45
40
```

**출력 예**

```text
오크: HP 100 / ATK 20
30 피해 -> HP 70 / ATK 20
45 피해 -> HP 25 / ATK 20
40 피해 -> HP 0 / ATK 20
```

<details><summary>정답</summary>

```csharp
using System;

struct Stat
{
    public int Hp;
    public int Atk;

    public Stat(int hp, int atk)
    {
        Hp = hp;
        Atk = atk;
    }

    public override string ToString()
    {
        return $"HP {Hp} / ATK {Atk}";
    }
}

class Monster
{
    public string Name { get; set; }
    public Stat Stats { get; set; }

    public Monster(string name, Stat stats)
    {
        Name = name;
        Stats = stats;
    }

    public void TakeDamage(int damage)
    {
        Stat s = Stats;
        s.Hp -= damage;
        if (s.Hp < 0)
        {
            s.Hp = 0;
        }
        Stats = s;
    }
}

class Program
{
    static void Main()
    {
        Monster orc = new Monster("오크", new Stat(100, 20));
        Console.WriteLine($"{orc.Name}: {orc.Stats}");

        for (int i = 0; i < 3; i++)
        {
            int damage = int.Parse(Console.ReadLine());
            orc.TakeDamage(damage);
            Console.WriteLine($"{damage} 피해 -> {orc.Stats}");
        }
    }
}
```

클래스 안에서도 `Stats`는 프로퍼티이므로 꺼내서 고치고 다시 넣습니다. 꺼낸 `s`에서 0 아래로 내려가지 않게 고친 뒤 `Stats = s;`로 한 번에 넣습니다. 이렇게 고치는 코드를 `TakeDamage` 안에 모아 두면 밖에서는 `orc.TakeDamage(30);` 한 줄만 쓰면 됩니다.

</details>

#### 7. 금화 구조체

`int Amount` 필드를 가진 `struct Money`를 만드세요. `Money + Money`, `Money - Money`, `Money * int` 연산자를 정의하고, `ToString`은 `1,200G`처럼 천 단위 쉼표와 `G`를 붙여 돌려줍니다. 물건 한 개의 값, 개수, 가진 돈을 차례로 입력받아 물건값, 합계, 남은 돈을 출력하고, 남은 돈에 보너스 `500G`를 더한 값도 출력하세요.

**입력 예**

```text
1200
3
5000
```

**출력 예**

```text
물건값: 1,200G
합계: 3,600G
남은 돈: 1,400G
보너스를 받은 뒤: 1,900G
```

<details><summary>정답</summary>

```csharp
using System;

struct Money
{
    public int Amount;

    public Money(int amount)
    {
        Amount = amount;
    }

    public static Money operator +(Money a, Money b)
    {
        return new Money(a.Amount + b.Amount);
    }

    public static Money operator -(Money a, Money b)
    {
        return new Money(a.Amount - b.Amount);
    }

    public static Money operator *(Money m, int count)
    {
        return new Money(m.Amount * count);
    }

    public override string ToString()
    {
        return $"{Amount:N0}G";
    }
}

class Program
{
    static void Main()
    {
        Money price = new Money(int.Parse(Console.ReadLine()));
        int count = int.Parse(Console.ReadLine());
        Money wallet = new Money(int.Parse(Console.ReadLine()));

        Money total = price * count;
        Money bonus = new Money(500);

        Console.WriteLine($"물건값: {price}");
        Console.WriteLine($"합계: {total}");
        Console.WriteLine($"남은 돈: {wallet - total}");
        Console.WriteLine($"보너스를 받은 뒤: {wallet - total + bonus}");
    }
}
```

`{Amount:N0}`는 Chapter 02의 형식으로 천 단위 쉼표를 넣습니다. `wallet - total + bonus`는 `int`처럼 왼쪽부터 계산되어 `(5000 - 3600) + 500`이 됩니다. 금액은 작고 그 자체가 값이므로 `struct`가 어울리는 데이터입니다.

</details>

#### 8. 바뀌지 않는 좌표

`X`, `Y`가 `readonly float`인 `Vec2`를 만드세요. `X`만 바꾼 새 값을 돌려주는 `WithX(float x)`와 `Y`만 바꾼 새 값을 돌려주는 `WithY(float y)`를 넣습니다. `(1, 2)`에서 시작해 두 메서드의 결과와 원래 값을 출력하고, 마지막으로 변수 `p`에 `p.WithX(3)`을 대입해 출력하세요.

**입력 예**

없음

**출력 예**

```text
p.WithX(10): (10, 2)
p.WithY(-5): (1, -5)
p: (1, 2)
p를 바꾼 뒤: (3, 2)
```

<details><summary>정답</summary>

```csharp
using System;

struct Vec2
{
    public readonly float X;
    public readonly float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public Vec2 WithX(float x)
    {
        return new Vec2(x, Y);
    }

    public Vec2 WithY(float y)
    {
        return new Vec2(X, y);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Vec2 p = new Vec2(1, 2);
        Vec2 a = p.WithX(10);
        Vec2 b = p.WithY(-5);

        Console.WriteLine($"p.WithX(10): {a}");
        Console.WriteLine($"p.WithY(-5): {b}");
        Console.WriteLine($"p: {p}");

        p = p.WithX(3);
        Console.WriteLine($"p를 바꾼 뒤: {p}");
    }
}
```

`readonly` 필드는 생성자에서만 값을 넣을 수 있으므로 `WithX`는 새 `Vec2`를 만들어 돌려줍니다. `p.X = 3;`은 CS0191 오류가 나지만, `p = p.WithX(3);`처럼 변수에 새 값을 통째로 대입하는 것은 됩니다.

</details>

### 어려움

#### 9. 격자 위를 걷기

정수 좌표 `X`, `Y`가 `readonly int`인 `struct GridPos`를 만드세요. `+` 연산자를 정의하고, 네 방향을 `static readonly` 필드 `Up (0, -1)`, `Down (0, 1)`, `Left (-1, 0)`, `Right (1, 0)`으로 둡니다. 첫 줄에 `U`, `D`, `L`, `R`로 이루어진 경로, 둘째 줄에 목표 좌표를 입력받습니다. `(0, 0)`에서 출발해 한 걸음마다 몇 번째 걸음인지, 방향 글자, 위치를 출력하세요. 목표에 닿으면 `Equals`로 알아내 도착 문장을 출력하고 끝냅니다. 경로를 다 걸어도 목표에 닿지 못하면 현재 위치를 출력합니다. 네 글자가 아닌 글자는 건너뜁니다.

**입력 예**

```text
RRDDR
3 2
```

**출력 예**

```text
1: R (1, 0)
2: R (2, 0)
3: D (2, 1)
4: D (2, 2)
5: R (3, 2)
목표 (3, 2)에 도착했습니다.
```

<details><summary>정답</summary>

```csharp
using System;

struct GridPos
{
    public readonly int X;
    public readonly int Y;

    public static readonly GridPos Up = new GridPos(0, -1);
    public static readonly GridPos Down = new GridPos(0, 1);
    public static readonly GridPos Left = new GridPos(-1, 0);
    public static readonly GridPos Right = new GridPos(1, 0);

    public GridPos(int x, int y)
    {
        X = x;
        Y = y;
    }

    public static GridPos operator +(GridPos a, GridPos b)
    {
        return new GridPos(a.X + b.X, a.Y + b.Y);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        string path = Console.ReadLine();
        string[] parts = Console.ReadLine().Split(' ');
        GridPos goal = new GridPos(int.Parse(parts[0]), int.Parse(parts[1]));

        GridPos pos = new GridPos(0, 0);
        int step = 0;

        foreach (char c in path)
        {
            GridPos move;
            switch (c)
            {
                case 'U':
                    move = GridPos.Up;
                    break;
                case 'D':
                    move = GridPos.Down;
                    break;
                case 'L':
                    move = GridPos.Left;
                    break;
                case 'R':
                    move = GridPos.Right;
                    break;
                default:
                    continue;
            }

            pos += move;
            step++;
            Console.WriteLine($"{step}: {c} {pos}");

            if (pos.Equals(goal))
            {
                Console.WriteLine($"목표 {goal}에 도착했습니다.");
                return;
            }
        }

        Console.WriteLine($"목표에 도착하지 못했습니다. 현재 위치: {pos}");
    }
}
```

- 네 방향은 프로그램 내내 바뀌면 안 되는 값이라 `static readonly` 필드로 둡니다. `GridPos.Up`처럼 타입 이름으로 씁니다.
- `pos += move;`는 `+`를 정의했기 때문에 쓸 수 있고, `pos`에 새 값을 통째로 대입하므로 `readonly` 필드와도 맞습니다.
- `default: continue;`는 모르는 글자를 만나면 `foreach`의 다음 글자로 넘어갑니다.
- `pos.Equals(goal)`은 `X`, `Y`가 모두 같을 때 `True`입니다. `pos == goal`은 `operator ==`가 없어 CS0019 오류가 납니다.

</details>

#### 10. 탄환 시뮬레이션

`Vec2`에 `+`와 `Vec2 * float`를 정의하고, `Id`, `Position`, `Velocity`, `Alive` 필드를 가진 `struct Bullet`을 만드세요. 탄환은 모두 `(0, 0)`에서 출발하며 속도는 1번 `(8, 0)`, 2번 `(6, 2)`, 3번 `(4, 0)`입니다. 프레임 수를 입력받아 프레임마다 `deltaTime = 0.5f`로 살아 있는 탄환의 위치를 `위치 += 속도 * deltaTime`으로 옮기고 출력하세요. 탄환은 `Bullet[]` 배열에 담습니다. `X`가 10을 넘은 탄환은 `사라짐`을 붙여 출력하고 `Alive`를 `false`로 바꿔 다음 프레임부터 건너뜁니다. 마지막에 남은 탄환 수를 출력하세요.

**입력 예**

```text
4
```

**출력 예**

```text
1프레임
  1번 탄환: (4, 0)
  2번 탄환: (3, 1)
  3번 탄환: (2, 0)
2프레임
  1번 탄환: (8, 0)
  2번 탄환: (6, 2)
  3번 탄환: (4, 0)
3프레임
  1번 탄환: (12, 0) 사라짐
  2번 탄환: (9, 3)
  3번 탄환: (6, 0)
4프레임
  2번 탄환: (12, 4) 사라짐
  3번 탄환: (8, 0)
남은 탄환: 1개
```

<details><summary>정답</summary>

```csharp
using System;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
    {
        X = x;
        Y = y;
    }

    public static Vec2 operator +(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X + b.X, a.Y + b.Y);
    }

    public static Vec2 operator *(Vec2 v, float k)
    {
        return new Vec2(v.X * k, v.Y * k);
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

struct Bullet
{
    public int Id;
    public Vec2 Position;
    public Vec2 Velocity;
    public bool Alive;

    public Bullet(int id, Vec2 velocity)
    {
        Id = id;
        Position = new Vec2(0, 0);
        Velocity = velocity;
        Alive = true;
    }
}

class Program
{
    static void Main()
    {
        int frames = int.Parse(Console.ReadLine());
        float deltaTime = 0.5f;
        float range = 10;

        Bullet[] bullets =
        {
            new Bullet(1, new Vec2(8, 0)),
            new Bullet(2, new Vec2(6, 2)),
            new Bullet(3, new Vec2(4, 0))
        };

        for (int frame = 1; frame <= frames; frame++)
        {
            Console.WriteLine($"{frame}프레임");

            for (int i = 0; i < bullets.Length; i++)
            {
                if (!bullets[i].Alive)
                {
                    continue;
                }

                bullets[i].Position += bullets[i].Velocity * deltaTime;

                if (bullets[i].Position.X > range)
                {
                    bullets[i].Alive = false;
                    Console.WriteLine($"  {bullets[i].Id}번 탄환: {bullets[i].Position} 사라짐");
                }
                else
                {
                    Console.WriteLine($"  {bullets[i].Id}번 탄환: {bullets[i].Position}");
                }
            }
        }

        int left = 0;
        for (int i = 0; i < bullets.Length; i++)
        {
            if (bullets[i].Alive)
            {
                left++;
            }
        }

        Console.WriteLine($"남은 탄환: {left}개");
    }
}
```

- `bullets[i]`는 배열 안의 칸 그 자체이므로 `bullets[i].Position += ...`과 `bullets[i].Alive = false;`가 배열 안의 탄환을 바로 고칩니다. `Position`이 프로퍼티가 아니라 필드이기 때문입니다.
- `Bullet b = bullets[i];`로 꺼내 `b.Position`을 고치면 복사본만 바뀝니다. 배열 안의 탄환은 영원히 `(0, 0)`에 머물고 사라지지도 않습니다.
- `foreach (Bullet b in bullets)`로 돌면 `b`가 복사본이라 필드를 고치는 줄에서 CS1654 오류가 납니다. 그래서 `for`와 인덱스를 씁니다.
- 배열은 칸을 지울 수 없으므로 사라진 탄환은 `Alive`를 `false`로 표시하고 `continue`로 건너뜁니다.

</details>

---

[<< 이전 문서](./13-polymorphism.md) / [다음 문서 >>](./14-exception-handling.md)

[상위 문서로 돌아가기](./README.md)

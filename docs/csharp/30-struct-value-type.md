# Chapter 30 struct와 값 형식

## 학습 목표
- `struct`에 필드·생성자·메서드를 두고, `class`와 대입·전달 방식이 어떻게 다른지 설명할 수 있다.
- 프로퍼티가 `struct`를 **복사본**으로 돌려준다는 점을 이해하고, "꺼내서 고치고 다시 넣기"로 값을 바꿀 수 있다.
- 연산자 오버로딩으로 `+`, `*`를 정의해 벡터 계산을 짧게 쓸 수 있다.

## 본문

### 30-1 struct 다시 보기

Chapter 21에서 `struct`는 **값 타입**이라 대입하면 복사된다고 배웠습니다. 이 장에서는 그 성질이 실제 코드에서 어떤 차이를 만드는지 봅니다. Unity의 위치·방향·색을 나타내는 `Vector2`, `Vector3`, `Quaternion`, `Color`가 모두 `struct`이기 때문입니다.

`struct`도 `class`처럼 필드·생성자·메서드를 가질 수 있습니다. 아래는 2차원 좌표를 담는 `Vec2`입니다. `ToString`을 `override`하면 `Console.WriteLine`으로 출력할 때 원하는 모양이 나옵니다. 실행해 `b`를 바꿔도 `a`는 그대로인지 확인해 보세요.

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
        Vec2 b = a;
        b.X = 10;

        Console.WriteLine(a);
        Console.WriteLine(b);

        Vec2 zero = new Vec2();
        Console.WriteLine(zero);
    }
}
```

**예상 출력**

```text
(1, 2)
(10, 2)
(0, 0)
```

**코드 해석**
- `Vec2 b = a;`에서 `a`의 `X`, `Y`가 통째로 복사됩니다. 그래서 `b.X = 10`은 `a`에 영향을 주지 않습니다.
- `new Vec2()`처럼 인자 없이 만들면 모든 필드가 기본값 `0`입니다.
- `struct` 변수는 `null`이 될 수 없습니다. 항상 어떤 값이 들어 있습니다.

### 30-2 프로퍼티는 복사본을 돌려준다

이 장의 핵심입니다. 프로퍼티(Chapter 10)의 `get`은 **메서드처럼 값을 돌려주는 것**입니다. 돌려주는 값이 `struct`면, 호출한 쪽은 원본이 아니라 **복사본**을 받습니다. 그래서 `mover.Position.X = 5;`처럼 복사본의 필드를 바로 고치려 하면 컴파일러가 막습니다. 고쳐 봤자 곧 사라질 복사본이기 때문입니다.

```csharp
mover.Position.X = 5;   // 컴파일 오류 CS1612
```

Visual Studio는 이 줄에 **CS1612** 오류를 보여 줍니다. "`Mover.Position`의 반환 값은 변수가 아니라서 수정할 수 없다"는 뜻입니다. 해결 방법은 **꺼내서 → 고치고 → 다시 넣기**입니다.

더 위험한 경우는 컴파일이 **되는데** 아무 일도 안 일어나는 경우입니다. 복사본에 대고 값을 바꾸는 **메서드**를 부르면 오류 없이 복사본만 바뀝니다. 아래를 실행해 두 경우를 비교해 보세요.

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
        Mover mover = new Mover();
        mover.Position = new Vec2(0, 0);

        // mover.Position.X = 5;   // CS1612: 주석을 풀면 컴파일 오류

        mover.Position.Shift(3);   // 컴파일은 되지만 복사본만 바뀜
        Console.WriteLine(mover.Position);

        Vec2 pos = mover.Position; // 1. 꺼낸다
        pos.X = 5;                 // 2. 고친다
        mover.Position = pos;      // 3. 다시 넣는다
        Console.WriteLine(mover.Position);
    }
}
```

**예상 출력**

```text
(0, 0)
(5, 0)
```

**코드 해석**
- `mover.Position`을 읽을 때마다 `get`이 `Vec2` 복사본을 새로 돌려줍니다.
- `mover.Position.Shift(3)`은 그 복사본의 `X`를 `3`으로 만들고 끝납니다. 원본은 `(0, 0)` 그대로입니다.
- `pos`에 꺼내 고친 뒤 `mover.Position = pos;`로 `set`을 불러야 원본이 바뀝니다.

`List<T>`의 인덱서 `list[0]`도 프로퍼티처럼 복사본을 돌려줍니다. 반면 **배열** 원소는 변수 그 자체라 바로 고칠 수 있습니다.

| 코드 | 결과 | 이유 |
|---|---|---|
| `points[0].X = 5;` (`Vec2[]` 배열) | 바뀜 | 배열 원소는 변수 |
| `list[0].X = 5;` (`List<Vec2>`) | CS1612 오류 | 인덱서가 복사본을 돌려줌 |
| `mover.Position.X = 5;` | CS1612 오류 | 프로퍼티가 복사본을 돌려줌 |
| `mover.Position.Shift(3);` | 오류 없이 무시됨 | 복사본의 메서드가 불림 |

> **Unity에서는** `transform.position`이 바로 이 `Position` 프로퍼티와 같습니다. `Vector3`가 `struct`이므로 `transform.position.x = 5f;`는 CS1612 오류가 나고, `transform.position.Normalize();`는 아무 일도 하지 않습니다. 그래서 Unity 코드에서는 `Vector3 p = transform.position; p.x = 5f; transform.position = p;` 모양을 자주 보게 됩니다. `rigidbody.linearVelocity`, `spriteRenderer.color`도 마찬가지입니다.

### 30-3 struct를 메서드에 넘기기

`struct`를 메서드 인자로 넘기면 역시 **복사본**이 넘어갑니다. 메서드 안에서 고쳐도 호출한 쪽은 그대로입니다. 바꾸고 싶다면 두 가지 방법이 있습니다. Chapter 08의 `ref`로 넘기거나, **바뀐 새 값을 돌려받아 다시 대입**하는 방법입니다. Unity의 `Vector3` 함수들은 대부분 두 번째 방법을 씁니다.

아래를 실행해 세 메서드의 차이를 확인해 보세요.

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
        Console.WriteLine(pos);

        MoveRef(ref pos);
        Console.WriteLine(pos);

        pos = Moved(pos);
        Console.WriteLine(pos);
    }
}
```

**예상 출력**

```text
(0, 0)
(1, 0)
(2, 0)
```

**코드 해석**
- `TryMove`는 복사본을 고치고 끝나므로 `pos`는 `(0, 0)`입니다.
- `MoveRef(ref pos)`는 `pos` 변수 자체를 넘겨 `(1, 0)`이 됩니다.
- `pos = Moved(pos);`는 고친 복사본을 돌려받아 대입합니다. 결과는 `(2, 0)`입니다.

### 30-4 연산자 오버로딩

`Vec2` 두 개를 더할 때마다 `new Vec2(a.X + b.X, a.Y + b.Y)`라고 쓰면 깁니다. **연산자 오버로딩**은 내가 만든 타입에 `+`, `-`, `*` 같은 연산자의 뜻을 정해 주는 문법입니다. `public static 반환타입 operator 기호(매개변수1, 매개변수2)` 모양의 `static` 메서드로 씁니다.

아래는 위치에 속도를 더하는 이동을 3프레임 동안 계산합니다. `0.5f`는 한 프레임의 시간이라고 생각하면 됩니다. 실행해 위치가 매번 `(1, 0.5)`씩 늘어나는지 확인해 보세요.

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
    }
}
```

**예상 출력**

```text
1프레임: (1, 0.5)
2프레임: (2, 1)
3프레임: (3, 1.5)
```

**코드 해석**
- `velocity * deltaTime`은 `operator *`가 불려 `(1, 0.5)`가 됩니다.
- `+`를 정의하면 `+=`도 자동으로 쓸 수 있습니다. `position = position + ...`과 같습니다.
- 연산자 메서드는 새 `Vec2`를 만들어 돌려줄 뿐, 원래 값은 바꾸지 않습니다.

> **Unity에서는** `transform.position += direction * speed * Time.deltaTime;`처럼 씁니다. `Vector3`에 `+`, `*`가 미리 오버로딩되어 있기 때문입니다. `transform.position`은 프로퍼티지만 `+=`는 "꺼내서 더하고 다시 넣기"가 되므로 정상 동작합니다.

### 30-5 struct와 class 고르기

| 기준 | `struct` | `class` |
|---|---|---|
| 대입·전달 | 값 복사 | 참조 복사(같은 객체) |
| `null` | 될 수 없음 | 될 수 있음 |
| 어울리는 데이터 | 작고 묶음으로 다루는 값: 좌표, 색, 범위 | 정체성이 있는 대상: 플레이어, 적, 인벤토리 |
| Unity 예 | `Vector3`, `Quaternion`, `Color`, `Rect` | `GameObject`, `Transform`, `MonoBehaviour` |

입문 단계에서는 직접 `struct`를 만들 일보다 Unity가 만든 `struct`를 **쓸** 일이 훨씬 많습니다. "이 타입이 `struct`인가?"를 알면 복사 때문에 값이 안 바뀌는 버그를 금방 찾을 수 있습니다. Visual Studio에서 타입 이름에 마우스를 올리면 `struct`인지 `class`인지 보입니다.

이 장에서는 `struct` 정의·복사·프로퍼티 복사본·연산자 오버로딩까지입니다. `readonly struct`, `in` 매개변수 같은 성능용 문법은 다루지 않습니다.

### 연습문제

**문제 1**
- 문제: 아래 코드의 마지막 줄이 무엇을 출력하는지 쓰고, 이유를 한 줄로 설명하세요.
  ```csharp
  Vec2[] arr = { new Vec2(0, 0) };
  List<Vec2> list = new List<Vec2> { new Vec2(0, 0) };
  arr[0].X = 7;
  Vec2 tmp = list[0];
  tmp.X = 7;
  Console.WriteLine($"{arr[0].X} {list[0].X}");
  ```
- 입력: 없음
- 출력: 직접 예측해 적기
- 조건: 배열과 `List<T>`의 차이를 근거로 설명

**문제 2**
- 문제: `Hp` 필드를 가진 `struct Stat`과, `Stat` 타입 프로퍼티 `Stat Stats { get; set; }`를 가진 `class Unit`을 만드세요. `Unit`의 `Hp`를 `100`에서 `70`으로 바꾼 뒤 출력하세요.
- 입력: 없음
- 출력: `70`
- 조건: `unit.Stats.Hp = 70;`은 쓰지 말고 "꺼내서 고치고 다시 넣기"로 바꿀 것

**문제 3**
- 문제: 30-4의 `Vec2`에 `-` 연산자를 추가하고, 적 위치 `(5, 3)`에서 플레이어 위치 `(2, 1)`을 빼서 방향을 출력하세요.
- 입력: 없음
- 출력: `(3, 2)`
- 조건: `public static Vec2 operator -(Vec2 a, Vec2 b)` 정의

### 정답 포인트

- 문제 1: `7 0`. 배열 원소는 변수라 바로 바뀌고, `list[0]`은 복사본을 `tmp`에 받은 뒤 다시 넣지 않았으므로 그대로다. `list[0] = tmp;`를 추가해야 바뀐다
- 문제 2: `Stat s = unit.Stats; s.Hp = 70; unit.Stats = s; Console.WriteLine(unit.Stats.Hp);`
- 문제 3: `return new Vec2(a.X - b.X, a.Y - b.Y);` 후 `Console.WriteLine(enemy - player);`
- 공통: `struct`는 꺼낼 때마다 복사본이다. 프로퍼티·인덱서에서 꺼낸 값을 고쳤다면 반드시 다시 대입한다

---

[상위 문서로 돌아가기](./README.md)

# Chapter 04 struct로 만드는 Vector2

## 학습 목표
- 위치와 방향을 숫자 두 개로 묶은 `struct Vec2`를 만들고, 덧셈·뺄셈·배수로 이동을 계산할 수 있다.
- 피타고라스 정리와 `Math.Sqrt`로 벡터의 크기와 두 점 사이 거리를 구할 수 있다.
- 벡터를 정규화해 크기 1인 방향으로 바꾸고, 0벡터를 정규화할 때 생기는 문제를 막을 수 있다.

## 본문

> **먼저 읽고 오세요.** 이 장은 C# 과정 Chapter 30 **struct와 값 형식**의 `struct`, 생성자, `ToString` 재정의, 연산자 오버로딩을 그대로 씁니다. Chapter 30은 Chapter 21의 값 형식 설명을 이어받으므로, 두 장을 아직 읽지 않았다면 먼저 읽고 오세요.

### 04-1 위치와 방향을 숫자 둘로

Chapter 03의 맵에서는 플레이어 위치를 `px`, `py` 두 변수로 따로 들고 다녔습니다. 적이 생기면 `ex`, `ey`, 목표 지점이 생기면 `tx`, `ty`처럼 변수가 짝으로 계속 늘어나고, 메서드에 넘길 때도 매번 두 개씩 넘겨야 합니다. 또 맵은 칸 단위라 정수로 충분했지만, 액션 게임의 캐릭터는 한 번에 `0.5`칸씩 미끄러지듯 움직이므로 소수가 필요합니다.

그래서 x와 y를 **한 묶음**으로 다룹니다. 이렇게 크기와 방향을 숫자 여러 개로 묶은 값을 **벡터**라 하고, 숫자가 두 개면 2차원 벡터입니다. C# 과정 Chapter 30에서 만든 `struct Vec2`가 바로 2차원 벡터입니다. 소수는 Chapter 30처럼 `float`로 담습니다. `float`는 `double`보다 자릿수가 적은 실수 자료형이고, 값 뒤에 `0.5f`처럼 `f`를 붙여 씁니다. 게임 엔진은 계산이 빠른 `float`를 주로 씁니다.

벡터 하나는 두 가지 뜻으로 쓰입니다. `(2, 1)`이 **위치**면 "원점에서 오른쪽 2, 위로 1인 자리"이고, **방향**이면 "오른쪽으로 2, 위로 1만큼 가는 화살표"입니다. 어느 뜻인지는 변수 이름으로 구분합니다. 이 장부터 Chapter 08까지의 벡터 그림은 수학 시간처럼 **오른쪽이 x+, 위쪽이 y+**입니다. Chapter 03의 맵은 줄 번호라 아래로 갈수록 y가 커졌다는 점과 다릅니다.

이 장은 04-1의 `Vec2` 하나에 연산자와 메서드를 차례로 덧붙여 갑니다. 새 프로젝트 하나를 만들어 끝까지 같은 `Program.cs`를 고쳐 가세요. 아래를 실행해 `Vec2`로 위치와 이동량을 출력해 보세요.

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
        Vec2 player = new Vec2(2, 1);
        Vec2 enemy = new Vec2(5, 5);
        Vec2 slide = new Vec2(0.5f, 0);

        Console.WriteLine($"플레이어 위치: {player}");
        Console.WriteLine($"적 위치: {enemy}");
        Console.WriteLine($"한 번에 미끄러지는 양: {slide}");
    }
}
```

**예상 출력**

```text
플레이어 위치: (2, 1)
적 위치: (5, 5)
한 번에 미끄러지는 양: (0.5, 0)
```

**코드 해석**
- `public float X; public float Y;`가 벡터의 두 숫자입니다. 생성자 `Vec2(float x, float y)`로 한 번에 채웁니다.
- `new Vec2(2, 1)`처럼 정수를 넘겨도 `float`로 자동으로 바뀝니다. 소수는 `0.5f`처럼 `f`를 붙입니다.
- `ToString`을 재정의해 두었으므로 `{player}`가 `(2, 1)` 모양으로 출력됩니다.
- `player`와 `enemy`는 위치, `slide`는 이동량입니다. 자료형은 같고 이름으로 뜻을 구분합니다.

### 04-2 더하기와 빼기

벡터 계산의 기본은 **같은 자리 숫자끼리** 더하고 빼는 것입니다. `(2, 1) + (1, 0)`은 x끼리 `2 + 1`, y끼리 `1 + 0`을 해서 `(3, 1)`입니다.

두 계산은 게임에서 뜻이 분명합니다. **위치 + 이동량 = 새 위치**입니다. 그리고 **도착점 - 출발점 = 출발점에서 도착점으로 가는 화살표**입니다. 적 위치에서 플레이어 위치를 빼면 "플레이어가 적에게 가려면 어느 쪽으로 얼마나 가야 하나"가 나옵니다. 빼는 순서를 바꾸면 화살표가 반대로 뒤집힙니다.

```text
  y
  5 |              E (5, 5)
  4 |            ^
  3 |          /
  2 |       /     enemy - player = (3, 4)
  1 |     P (2, 1)
  0 +------------------ x
    0  1  2  3  4  5
```

C# 과정 Chapter 30의 연산자 오버로딩으로 `+`와 `-`를 정의합니다. 04-1의 `Vec2`에서 `ToString` 위에 아래 연산자 두 개를 추가하세요.

```csharp
    public static Vec2 operator +(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X + b.X, a.Y + b.Y);
    }

    public static Vec2 operator -(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X - b.X, a.Y - b.Y);
    }
```

`class Program`은 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 player = new Vec2(2, 1);
        Vec2 enemy = new Vec2(5, 5);

        Vec2 move = new Vec2(1, 0);
        Vec2 next = player + move;
        Console.WriteLine($"오른쪽으로 1 이동: {player} + {move} = {next}");

        Vec2 toEnemy = enemy - player;
        Console.WriteLine($"플레이어에서 적으로: {enemy} - {player} = {toEnemy}");

        Vec2 toPlayer = player - enemy;
        Console.WriteLine($"적에서 플레이어로: {player} - {enemy} = {toPlayer}");

        Console.WriteLine($"플레이어 + 적 방향 = {player + toEnemy}");
    }
}
```

**예상 출력**

```text
오른쪽으로 1 이동: (2, 1) + (1, 0) = (3, 1)
플레이어에서 적으로: (5, 5) - (2, 1) = (3, 4)
적에서 플레이어로: (2, 1) - (5, 5) = (-3, -4)
플레이어 + 적 방향 = (5, 5)
```

**코드 해석**
- `operator +`와 `operator -`는 x끼리, y끼리 계산한 새 `Vec2`를 돌려줍니다.
- `enemy - player`는 `(3, 4)`, `player - enemy`는 `(-3, -4)`입니다. 숫자 크기는 같고 부호만 반대라 화살표가 반대쪽을 가리킵니다.
- 마지막 줄처럼 플레이어 위치에 그 화살표를 더하면 정확히 적 위치가 됩니다. 빼기로 얻은 방향이 맞다는 확인입니다.

### 04-3 배수: 방향은 그대로, 길이만 바꾸기

벡터에 숫자 하나를 곱하면 x와 y에 **똑같이** 곱해집니다. `(3, 4) * 2`는 `(6, 8)`입니다. 두 숫자의 비율이 그대로라 화살표가 가리키는 방향은 같고 길이만 두 배가 됩니다. `0.5`를 곱하면 절반, `-1`을 곱하면 길이는 같고 방향이 반대가 됩니다.

게임에서는 "이 방향으로 **속도만큼** 간다"를 `방향 * 속도`로 씁니다. 대시를 하면 속도를 2배로, 늪에 빠지면 0.5배로 바꾸면 됩니다. `Vec2`의 `ToString` 위에 `*` 연산자를 추가하고, 곱하는 수에 따라 결과가 어떻게 바뀌는지 실행해 보세요.

```csharp
    public static Vec2 operator *(Vec2 v, float k)
    {
        return new Vec2(v.X * k, v.Y * k);
    }
```

`class Program`은 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 dir = new Vec2(3, 4);

        Console.WriteLine($"2배: {dir * 2}");
        Console.WriteLine($"절반: {dir * 0.5f}");
        Console.WriteLine($"반대: {dir * -1}");
        Console.WriteLine($"0배: {dir * 0}");
    }
}
```

**예상 출력**

```text
2배: (6, 8)
절반: (1.5, 2)
반대: (-3, -4)
0배: (0, 0)
```

**코드 해석**
- `operator *(Vec2 v, float k)`는 벡터가 **왼쪽**, 숫자가 **오른쪽**인 곱셈만 정의합니다. 그래서 `2 * dir`처럼 순서를 바꿔 쓰면 컴파일 오류가 납니다. 이 과정에서는 늘 `벡터 * 숫자` 순서로 씁니다.
- `* -1`은 방향을 뒤집습니다. 넉백처럼 "맞은 쪽 반대로 밀려나기"에 씁니다.
- `* 0`은 x, y가 모두 `0`인 벡터가 됩니다. 이런 벡터를 **0벡터**라고 하며, 04-7에서 다시 봅니다.

### 04-4 크기: 피타고라스와 Math.Sqrt

"적이 얼마나 멀리 있나?"에 답하려면 화살표의 **길이**를 알아야 합니다. 벡터의 길이를 **크기**라고 합니다. `(3, 4)`의 크기는 x 3, y 4를 두 변으로 하는 직각삼각형의 빗변 길이입니다.

```text
  y
  4 |       * (3, 4)
    |      /|
    |  ?  / |
    |    /  | 4
    |   /   |
  0 +------------ x
    0       3
```

직각삼각형에서는 **빗변의 제곱 = 한 변의 제곱 + 다른 변의 제곱**이 성립합니다. 이것을 **피타고라스 정리**라고 합니다. `3 × 3 + 4 × 4 = 25`이므로 빗변은 제곱해서 25가 되는 수, 즉 `5`입니다. 제곱해서 어떤 수가 되는 값을 그 수의 **제곱근**이라 하고, C#에서는 **`Math.Sqrt(값)`**으로 구합니다. 괄호 안에 수를 넣으면 제곱근을 `double`로 돌려줍니다. `Vec2`는 `float`를 쓰므로 C# 과정 Chapter 04의 형 변환 `(float)`을 앞에 붙입니다.

크기가 `1.4142135…`처럼 길게 나오면 읽기 어렵습니다. Chapter 02에서 쓴 `:F3`처럼 `{값:F2}`라고 쓰면 소수 둘째 자리까지만 보여 줍니다. `Vec2`의 `ToString` 위에 `Length` 메서드를 추가하고, 세 벡터의 크기를 실행해 확인해 보세요.

```csharp
    public float Length()
    {
        return (float)Math.Sqrt(X * X + Y * Y);
    }
```

`class Program`은 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 a = new Vec2(3, 4);
        Vec2 b = new Vec2(1, 1);
        Vec2 c = new Vec2(-6, 8);

        Console.WriteLine($"{a}의 크기: {a.Length()}");
        Console.WriteLine($"{b}의 크기: {b.Length()}");
        Console.WriteLine($"{b}의 크기: {b.Length():F2}");
        Console.WriteLine($"{c}의 크기: {c.Length()}");
    }
}
```

**예상 출력**

```text
(3, 4)의 크기: 5
(1, 1)의 크기: 1.4142135
(1, 1)의 크기: 1.41
(-6, 8)의 크기: 10
```

**코드 해석**
- `Length()`는 `X * X + Y * Y`로 두 변의 제곱을 더하고, `Math.Sqrt`로 제곱근을 구합니다.
- `(float)Math.Sqrt(…)`에서 `(float)`이 `double` 결과를 `float`로 바꿉니다. 빠뜨리면 "`double`을 `float`로 바꿀 수 없다"는 컴파일 오류가 납니다.
- `(-6, 8)`처럼 음수가 있어도 제곱하면 양수가 되므로 크기는 늘 `0` 이상입니다.

### 04-5 두 점 사이 거리

04-2에서 **도착점 - 출발점**이 두 점을 잇는 화살표라고 했습니다. 그 화살표의 크기가 곧 **두 점 사이 거리**입니다. 자주 쓰므로 `Vec2` 안에 `static` 메서드 `Distance`로 만들어 둡니다. `static`이라 `Vec2.Distance(a, b)`처럼 타입 이름으로 부릅니다.

`Vec2`의 `Length` 아래에 `Distance` 메서드를 추가합니다. 이어서 플레이어 주변 적 세 마리가 공격 사거리 `4` 안에 있는지 판정하는 `Program`을 실행해 보세요.

```csharp
    public static float Distance(Vec2 a, Vec2 b)
    {
        return (b - a).Length();
    }
```

`class Program`은 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 player = new Vec2(2, 1);
        Vec2[] enemies = { new Vec2(5, 5), new Vec2(4, 2), new Vec2(2, -3) };
        float attackRange = 4;

        foreach (Vec2 enemy in enemies)
        {
            float d = Vec2.Distance(player, enemy);
            if (d <= attackRange)
            {
                Console.WriteLine($"적 {enemy}: 거리 {d:F2}, 공격 가능");
            }
            else
            {
                Console.WriteLine($"적 {enemy}: 거리 {d:F2}, 너무 멂");
            }
        }
    }
}
```

**예상 출력**

```text
적 (5, 5): 거리 5.00, 너무 멂
적 (4, 2): 거리 2.24, 공격 가능
적 (2, -3): 거리 4.00, 공격 가능
```

**코드 해석**
- `Distance`는 `(b - a).Length()` 한 줄입니다. 빼는 순서를 바꿔도 크기는 같으므로 거리는 같습니다.
- `(2, -3)`은 플레이어 바로 아래 4칸이라 거리가 정확히 `4`입니다. `<=`로 비교했으므로 사거리 끝에 걸쳐도 공격할 수 있습니다.
- `Vec2[]`처럼 `struct`도 배열에 담아 `foreach`로 돌 수 있습니다.

### 04-6 정규화: 크기 1로 맞추기

`(1, 1)`은 오른쪽 위 대각선 방향입니다. 그런데 이 벡터에 속도 `2`를 곱해 움직이면 한 번에 `2.83`만큼 갑니다. 오른쪽 `(1, 0)`으로 갈 때는 `2`만큼이니, **대각선으로 가면 더 빨라지는** 버그가 생깁니다. 04-2의 `enemy - player`도 마찬가지입니다. 적이 멀수록 화살표가 길어서, 그대로 속도를 곱하면 먼 적에게 더 빨리 달려갑니다.

해결 방법은 방향 벡터의 크기를 **늘 1로 맞춘 뒤** 속도를 곱하는 것입니다. 방향은 그대로 두고 크기만 1로 만드는 일을 **정규화**라 하고, 크기가 1인 벡터를 **단위 벡터**라고 합니다. x와 y를 각각 크기로 나누면 됩니다. `(3, 4)`는 크기가 `5`이므로 `(3 ÷ 5, 4 ÷ 5) = (0.6, 0.8)`입니다.

`Vec2`의 `Length` 아래에 `Normalized` 메서드를 추가하고, 정규화 전후의 이동 거리와 적 쪽으로 속도 `2`씩 걸어가는 모습을 실행해 확인해 보세요.

```csharp
    public Vec2 Normalized()
    {
        float len = Length();
        return new Vec2(X / len, Y / len);
    }
```

`class Program`은 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        float speed = 2;

        Vec2 diagonal = new Vec2(1, 1);
        Console.WriteLine($"대각선 그대로: 한 번에 {(diagonal * speed).Length():F2}만큼 이동");
        Console.WriteLine($"대각선 정규화: 한 번에 {(diagonal.Normalized() * speed).Length():F2}만큼 이동");

        Vec2 player = new Vec2(2, 1);
        Vec2 enemy = new Vec2(5, 5);
        Vec2 dir = (enemy - player).Normalized();
        Console.WriteLine($"적 쪽 방향: {dir}, 크기 {dir.Length()}");

        for (int step = 1; step <= 2; step++)
        {
            player = player + dir * speed;
            Console.WriteLine($"{step}걸음: {player}");
        }
    }
}
```

**예상 출력**

```text
대각선 그대로: 한 번에 2.83만큼 이동
대각선 정규화: 한 번에 2.00만큼 이동
적 쪽 방향: (0.6, 0.8), 크기 1
1걸음: (3.2, 2.6)
2걸음: (4.4, 4.2)
```

**코드 해석**
- `Normalized()`는 원래 벡터를 바꾸지 않고, 크기로 나눈 **새** `Vec2`를 돌려줍니다. 이름 끝의 `-ed`가 "바뀐 결과를 돌려준다"는 표시입니다.
- 정규화한 대각선에 속도 `2`를 곱하면 한 번에 정확히 `2.00`만큼 갑니다. 이제 어느 방향이든 같은 빠르기입니다.
- `(enemy - player).Normalized() * speed`가 "적 쪽으로 속도만큼"의 기본 모양입니다. 한 걸음마다 정확히 `2`씩 다가갑니다.

지금까지 만든 네 가지 계산을 모아 보면 다음과 같습니다.

| 계산 | 코드 | 결과의 뜻 |
|---|---|---|
| 위치 + 이동량 | `pos + move` | 움직인 뒤 위치 |
| 도착점 - 출발점 | `target - pos` | 출발점에서 도착점으로 가는 화살표 |
| 방향 × 숫자 | `dir * speed` | 같은 방향, 길이만 바뀐 화살표 |
| 정규화 | `v.Normalized()` | 같은 방향, 크기 1 |

### 04-7 0벡터 주의

적이 플레이어와 **정확히 같은 자리**에 있으면 `enemy - player`는 `(0, 0)`입니다. 길이가 없는 화살표는 방향도 없습니다. 04-6의 `Normalized()`로 이것을 정규화하면 `0 ÷ 0`을 계산하게 됩니다. 정수였다면 C# 과정 Chapter 14의 `DivideByZeroException`으로 프로그램이 멈추지만, `float`는 멈추지 않고 **`NaN`**이라는 값을 만듭니다. `NaN`은 "숫자가 아님"이라는 뜻이고, 한번 생기면 더하고 곱해도 계속 `NaN`이라 캐릭터가 화면에서 사라져 버립니다.

그래서 정규화 전에 크기가 `0`인지 검사하고, `0`이면 0벡터를 그대로 돌려줍니다. `Vec2`의 `Normalized`를 아래 두 메서드로 바꾸고 검사 전후를 실행해 비교해 보세요. 위쪽 `NormalizedUnsafe`는 04-6의 `Normalized`를 이름만 바꿔 남긴 비교용입니다.

```csharp
    public Vec2 NormalizedUnsafe()
    {
        float len = Length();
        return new Vec2(X / len, Y / len);
    }

    public Vec2 Normalized()
    {
        float len = Length();
        if (len == 0)
        {
            return new Vec2(0, 0);
        }
        return new Vec2(X / len, Y / len);
    }
```

`class Program`은 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 player = new Vec2(3, 3);
        Vec2 enemy = new Vec2(3, 3);
        Vec2 toEnemy = enemy - player;

        Console.WriteLine($"적까지: {toEnemy}");
        Console.WriteLine($"검사 없이 정규화: {toEnemy.NormalizedUnsafe()}");
        Console.WriteLine($"검사하고 정규화: {toEnemy.Normalized()}");
    }
}
```

**예상 출력**

```text
적까지: (0, 0)
검사 없이 정규화: (NaN, NaN)
검사하고 정규화: (0, 0)
```

**코드 해석**
- 고친 `Normalized`는 `len == 0`이면 계산 없이 `(0, 0)`을 돌려줍니다. 0벡터에 속도를 곱해도 `(0, 0)`이므로 "제자리에 서 있기"가 됩니다.
- 앞으로 이 과정의 `Normalized()`는 모두 이 검사가 들어간 모양을 씁니다.

> **Unity에서는** 이 장의 `Vec2`가 **`Vector2`**, 3D에서는 z가 하나 더 붙은 **`Vector3`**입니다. 둘 다 `struct`이고 `+`, `-`, `* float`가 이미 정의되어 있습니다. `Length()`는 `magnitude`, `Normalized()`는 `normalized`, `Distance`는 `Vector2.Distance(a, b)`, 0벡터는 `Vector2.zero`라는 이름입니다. Unity의 `normalized`도 크기가 0에 아주 가까우면 0벡터를 돌려주도록 이 장과 같은 검사가 들어 있습니다.

## 연습문제

### 1. 미끄러지며 이동하기

플레이어가 `(1, 2)`에서 시작해 이동량 `(0.5f, 1)`로 4번 움직입니다. 매번 위치를 출력하세요. `operator +`를 쓰고, `for` 안에서 `pos = pos + move;`로 위치를 바꿉니다.

```text
1번: (1.5, 3)
2번: (2, 4)
3번: (2.5, 5)
4번: (3, 6)
```

<details><summary>정답</summary>

04-7까지 만든 `Vec2`는 그대로 두고 `class Program`만 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 pos = new Vec2(1, 2);
        Vec2 move = new Vec2(0.5f, 1);

        for (int i = 1; i <= 4; i++)
        {
            pos = pos + move;
            Console.WriteLine($"{i}번: {pos}");
        }
    }
}
```

x에는 `0.5`, y에는 `1`이 매번 더해집니다.

</details>

### 2. 보물 감지

보물 `(7, 9)`와 플레이어 `(1, 1)` 사이 거리를 출력하고, 거리가 `5` 이하면 `보물 감지`, 아니면 `감지 실패`를 출력하세요. 그다음 플레이어를 `(4, 5)`로 옮겨 한 번 더 판정합니다. `Vec2.Distance`를 쓰고, 거리는 `:F2`로 출력합니다.

```text
거리 10.00, 감지 실패
거리 5.00, 보물 감지
```

<details><summary>정답</summary>

04-7까지 만든 `Vec2`는 그대로 두고 `class Program`만 아래로 바꿉니다.

```csharp
class Program
{
    static void Check(Vec2 player, Vec2 treasure)
    {
        float d = Vec2.Distance(player, treasure);
        if (d <= 5)
        {
            Console.WriteLine($"거리 {d:F2}, 보물 감지");
        }
        else
        {
            Console.WriteLine($"거리 {d:F2}, 감지 실패");
        }
    }

    static void Main()
    {
        Vec2 treasure = new Vec2(7, 9);

        Check(new Vec2(1, 1), treasure);
        Check(new Vec2(4, 5), treasure);
    }
}
```

첫 거리는 `(6, 8)`의 크기 `10`, 둘째 거리는 `(3, 4)`의 크기 `5`입니다. `<=`로 비교하므로 `5.00`은 감지됩니다.

</details>

### 3. 다가오는 적

적이 `(0, 0)`에서 플레이어 `(6, 8)`를 향해 속도 `2.5`로 한 걸음씩 다가갑니다. 적 위치가 플레이어와의 거리 `0.1` 이하가 될 때까지 반복하며 걸음마다 위치를 출력하세요. 마지막에 걸음 수를 출력합니다. 매 걸음 `(player - enemy).Normalized() * speed`를 새로 계산해 더하고, 0벡터 검사가 들어간 `Normalized`를 씁니다.

```text
1걸음: (1.5, 2)
2걸음: (3, 4)
3걸음: (4.5, 6)
4걸음: (6, 8)
4걸음 만에 도착
```

<details><summary>정답</summary>

04-7까지 만든 `Vec2`는 그대로 두고 `class Program`만 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 player = new Vec2(6, 8);
        Vec2 enemy = new Vec2(0, 0);
        float speed = 2.5f;
        int steps = 0;

        while (Vec2.Distance(enemy, player) > 0.1f)
        {
            enemy = enemy + (player - enemy).Normalized() * speed;
            steps++;
            Console.WriteLine($"{steps}걸음: {enemy}");
        }

        Console.WriteLine($"{steps}걸음 만에 도착");
    }
}
```

방향은 **도착점 - 출발점**인 `player - enemy`이고, 속도를 곱하기 전에 정규화합니다. 거리 `10`을 `2.5`씩 가므로 4걸음 만에 도착합니다.

</details>

---

[<< 이전 문서](./03-grid-map.md) / [다음 문서 >>](./05-dot-product.md)

[상위 문서로 돌아가기](./README.md)

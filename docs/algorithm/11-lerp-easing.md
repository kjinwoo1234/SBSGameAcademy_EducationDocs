# Chapter 11 Lerp와 이징

## 학습 목표
- 선형 보간 공식 `a + (b - a) * t`로 두 값 사이의 중간값을 구하고, `t`를 `0`~`1`로 잘라 쓸 수 있다.
- 숫자와 `Vec2`에 `Lerp`를 적용해 위치를 옮기고, 체력바가 실제 체력을 천천히 따라가게 만들 수 있다.
- EaseIn, EaseOut, SmoothStep 이징 함수가 움직임의 느낌을 어떻게 바꾸는지 콘솔 막대로 비교할 수 있다.

## 본문

### 11-1 중간값 구하기: 선형 보간

문이 높이 `0`에서 `10`까지 열린다고 합시다. 한순간에 `0`에서 `10`으로 바뀌면 문이 "뿅" 하고 사라진 것처럼 보입니다. 자연스럽게 보이려면 `0`과 `10` 사이의 **중간값**을 차례로 거쳐야 합니다. 4분의 1만큼 열렸으면 `2.5`, 절반이면 `5`입니다.

이 "얼마만큼 갔는가"를 `0`부터 `1` 사이의 숫자 **t**로 나타냅니다. `t = 0`이면 출발값, `t = 1`이면 도착값, `t = 0.5`면 딱 절반입니다. 출발값 `a`에서 도착값 `b`까지의 거리 `b - a`에 `t`를 곱해 `a`에 더하면 중간값이 나옵니다.

```text
결과 = a + (b - a) × t
```

두 값 사이를 곧은 선으로 잇고 그 위의 점을 고르는 계산이라 **선형 보간**이라 하고, 영어 줄임말로 **Lerp**라고 부릅니다. 아래를 실행해 `t`에 따라 문 높이가 어떻게 바뀌는지 확인해 보세요.

```csharp
using System;

class Program
{
    static float Lerp(float a, float b, float t)
    {
        return a + (b - a) * t;
    }

    static void Main()
    {
        float closed = 0;
        float open = 10;

        float[] ts = { 0, 0.25f, 0.5f, 0.75f, 1 };
        foreach (float t in ts)
        {
            Console.WriteLine($"t={t}: 문 높이 {Lerp(closed, open, t)}");
        }

        Console.WriteLine($"5에서 -5로 절반: {Lerp(5, -5, 0.5f)}");
    }
}
```

**예상 출력**

```text
t=0: 문 높이 0
t=0.25: 문 높이 2.5
t=0.5: 문 높이 5
t=0.75: 문 높이 7.5
t=1: 문 높이 10
5에서 -5로 절반: 0
```

**코드 해석**
- `Lerp(a, b, t)`는 공식 한 줄을 그대로 옮긴 메서드입니다. 매개변수 순서는 **출발, 도착, 진행률**입니다.
- `t`가 `0.25`씩 늘 때 높이도 `2.5`씩 고르게 늡니다. 일정한 빠르기로 움직인다는 뜻입니다.
- 마지막 줄처럼 도착값이 출발값보다 작아도 됩니다. `b - a`가 `-10`이 되어 줄어드는 쪽으로 보간합니다.

### 11-2 t는 0~1: 진행률과 자르기

실제 게임에서 `t`는 보통 **시간**으로 만듭니다. 문이 2초 동안 열린다면, 지난 시간을 전체 시간으로 나눈 `지난 시간 ÷ 2`가 진행률입니다. 0초면 `0`, 1초면 `0.5`, 2초면 `1`입니다.

문제는 2초가 **지난 뒤**입니다. 3초면 `t`가 `1.5`가 되고, 공식대로라면 문이 도착값을 넘어 계속 올라갑니다. 그래서 `t`를 `0`보다 작으면 `0`, `1`보다 크면 `1`로 **잘라 주는** 메서드를 둡니다. 범위 안으로 자르는 일을 **클램프**라 하고, `0`과 `1` 사이로 자르므로 이름을 `Clamp01`로 짓습니다.

아래를 실행해 자르기 전후를 비교해 보세요.

```csharp
using System;

class Program
{
    static float Lerp(float a, float b, float t)
    {
        return a + (b - a) * t;
    }

    static float Clamp01(float t)
    {
        if (t < 0)
        {
            return 0;
        }
        if (t > 1)
        {
            return 1;
        }
        return t;
    }

    static void Main()
    {
        float duration = 2;
        float start = 0;
        float end = 100;

        for (float elapsed = 0; elapsed <= 3; elapsed += 0.5f)
        {
            float t = elapsed / duration;
            float raw = Lerp(start, end, t);
            float safe = Lerp(start, end, Clamp01(t));
            Console.WriteLine($"{elapsed}초: t={t}, 그냥 {raw}, 잘라서 {safe}");
        }
    }
}
```

**예상 출력**

```text
0초: t=0, 그냥 0, 잘라서 0
0.5초: t=0.25, 그냥 25, 잘라서 25
1초: t=0.5, 그냥 50, 잘라서 50
1.5초: t=0.75, 그냥 75, 잘라서 75
2초: t=1, 그냥 100, 잘라서 100
2.5초: t=1.25, 그냥 125, 잘라서 100
3초: t=1.5, 그냥 150, 잘라서 100
```

**코드 해석**
- `t = elapsed / duration`이 "지난 시간 ÷ 전체 시간"입니다. 둘 다 `float`라 실수 나눗셈입니다.
- 2.5초부터 "그냥"은 `125`, `150`으로 도착값을 넘습니다. `Clamp01`로 자른 쪽은 `100`에 멈춥니다.
- `for`의 변수도 `float`로 두고 `0.5f`씩 늘릴 수 있습니다.

### 11-3 Vec2 Lerp: 위치 옮기기

숫자 하나 대신 위치를 보간하면 물체가 두 점 사이를 이동합니다. Chapter 08의 연산으로 공식이 그대로 쓰입니다. `b - a`는 출발점에서 도착점으로 가는 화살표이고, 여기에 `t`를 곱해 출발점에 더하면 화살표를 따라 `t`만큼 간 자리입니다. x와 y를 따로 `Lerp`한 것과 같은 결과입니다.

`Vec2` 안에 `static` 메서드 `Lerp`를 덧붙입니다. 아래를 실행해 화살이 `(0, 0)`에서 `(8, 4)`로 날아가는 위치를 확인해 보세요.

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

    public static Vec2 operator *(Vec2 v, float k)
    {
        return new Vec2(v.X * k, v.Y * k);
    }

    public static Vec2 Lerp(Vec2 a, Vec2 b, float t)
    {
        return a + (b - a) * t;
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
        Vec2 from = new Vec2(0, 0);
        Vec2 to = new Vec2(8, 4);

        for (int step = 0; step <= 4; step++)
        {
            float t = step / 4f;
            Console.WriteLine($"t={t}: 화살 위치 {Vec2.Lerp(from, to, t)}");
        }
    }
}
```

**예상 출력**

```text
t=0: 화살 위치 (0, 0)
t=0.25: 화살 위치 (2, 1)
t=0.5: 화살 위치 (4, 2)
t=0.75: 화살 위치 (6, 3)
t=1: 화살 위치 (8, 4)
```

**코드 해석**
- `Vec2.Lerp`의 몸통 `a + (b - a) * t`는 11-1의 숫자 `Lerp`와 글자까지 같습니다. 연산자 오버로딩 덕분에 벡터에도 같은 식을 쓸 수 있습니다.
- `step / 4f`에서 `4f`로 실수 나눗셈을 합니다. `step / 4`로 쓰면 정수 나눗셈이 되어 `0, 0, 0, 0, 1`만 나옵니다.
- 위치가 `(2, 1)`씩 고르게 늘어납니다. 출발점과 도착점을 잇는 곧은 선 위를 일정한 빠르기로 갑니다.

### 11-4 체력바가 따라 줄기

액션 게임에서 큰 피해를 받으면 체력바가 한 번에 줄고, 그 뒤에 **밝은 색 막대가 천천히 따라 줄어드는** 연출이 자주 나옵니다. 방금 얼마나 깎였는지 눈으로 보여 주는 장치입니다.

이것도 `Lerp`로 만듭니다. 다만 11-1처럼 출발값을 고정하지 않고, **매 프레임 지금 보이는 값에서 실제 값 쪽으로 30%씩** 다가갑니다. `shown = Lerp(shown, hp, 0.3f)`입니다. 남은 차이의 30%씩 움직이므로 처음에는 크게, 가까워질수록 조금씩 움직입니다. 11-1의 고정된 `a`, `b`와 달리 `shown`이 계속 바뀐다는 점이 다릅니다.

막대는 글자로 그립니다. **`new string(글자, 개수)`**는 같은 글자를 개수만큼 이어 붙인 문자열을 만듭니다. `new string('#', 3)`은 `"###"`입니다. 실제 체력은 `#`, 따라오는 막대는 `=`, 빈 곳은 공백으로 찍습니다.

아래를 실행해 체력 `100`에서 `40`으로 떨어진 뒤 `=` 막대가 따라 줄어드는 모습을 확인해 보세요.

```csharp
using System;

class Program
{
    static float Lerp(float a, float b, float t)
    {
        return a + (b - a) * t;
    }

    static string Bar(float hp, float shown, float maxHp, int width)
    {
        int hpCells = (int)(hp / maxHp * width);
        int shownCells = (int)(shown / maxHp * width);
        return new string('#', hpCells) + new string('=', shownCells - hpCells) + new string(' ', width - shownCells);
    }

    static void Main()
    {
        float maxHp = 100;
        float hp = 100;
        float shown = 100;

        hp = 40;
        Console.WriteLine("피해 60을 받았다!");

        for (int frame = 0; frame <= 8; frame++)
        {
            Console.WriteLine($"{frame}프레임 [{Bar(hp, shown, maxHp, 20)}] 표시 {shown:F1}");
            shown = Lerp(shown, hp, 0.3f);
        }
    }
}
```

**예상 출력**

```text
피해 60을 받았다!
0프레임 [########============] 표시 100.0
1프레임 [########========    ] 표시 82.0
2프레임 [########=====       ] 표시 69.4
3프레임 [########====        ] 표시 60.6
4프레임 [########==          ] 표시 54.4
5프레임 [########==          ] 표시 50.1
6프레임 [########=           ] 표시 47.1
7프레임 [########            ] 표시 44.9
8프레임 [########            ] 표시 43.5
```

**코드 해석**
- `Bar`는 체력을 20칸 막대로 바꿉니다. `hp / maxHp * width`로 칸 수를 구하고 `(int)`로 소수점 아래를 버립니다.
- `#`은 `hpCells`개, `=`는 `shownCells - hpCells`개, 나머지는 공백입니다. 세 문자열을 `+`로 이어 붙여 늘 20글자가 됩니다.
- 표시값이 `100 → 82 → 69.4 → …`로, 처음엔 18만큼 줄다가 점점 조금씩 줍니다. 차이 `60`의 30%, 남은 `42`의 30%처럼 계속 남은 차이의 일부만 움직이기 때문입니다.
- 이 방식은 정확히 `40`에 닿지 않고 계속 가까워지기만 합니다. 실제 게임에서는 차이가 아주 작아지면 `shown = hp;`로 맞춰 끝냅니다.

| 쓰는 법 | 식 | 움직임 | 쓰는 곳 |
|---|---|---|---|
| 고정 출발·도착 | `Lerp(start, end, 진행률)` | 정해진 시간에 고르게 도착 | 문 열기, 정해진 연출 |
| 매번 따라가기 | `shown = Lerp(shown, target, 0.3f)` | 처음 빠르고 점점 느려짐, 목표가 바뀌어도 따라감 | 체력바, 카메라 따라가기 |

### 11-5 EaseIn과 EaseOut

11-3의 화살은 처음부터 끝까지 같은 빠르기입니다. 정확하지만 기계처럼 딱딱해 보입니다. 실제 물체는 출발할 때 천천히 속도가 붙고, 멈출 때 천천히 느려집니다. 이 느낌을 내려면 `Lerp`에 넣기 **전에** `t`를 한 번 바꿔 줍니다. `0`은 `0`, `1`은 `1`로 두고 그 사이 값만 휘게 만드는 함수를 **이징 함수**라고 합니다.

**EaseIn**은 `t * t`입니다. `0.5`를 넣으면 `0.25`가 나와 앞부분이 느리고, 뒤로 갈수록 빨라집니다. 출발할 때 쓰는 느낌입니다. **EaseOut**은 반대로 앞이 빠르고 끝이 느립니다. 남은 진행률 `1 - t`를 제곱해 `1`에서 빼면 되므로 `1 - (1 - t) * (1 - t)`입니다. 멈출 때 쓰는 느낌입니다.

아래를 실행해 같은 `t`에서 세 값이 어떻게 다른지 비교해 보세요.

```csharp
using System;

class Program
{
    static float EaseIn(float t)
    {
        return t * t;
    }

    static float EaseOut(float t)
    {
        float u = 1 - t;
        return 1 - u * u;
    }

    static void Main()
    {
        Console.WriteLine("t     선형   EaseIn  EaseOut");
        for (int step = 0; step <= 4; step++)
        {
            float t = step / 4f;
            Console.WriteLine($"{t:F2}  {t:F2}   {EaseIn(t):F2}    {EaseOut(t):F2}");
        }
    }
}
```

**예상 출력**

```text
t     선형   EaseIn  EaseOut
0.00  0.00   0.00    0.00
0.25  0.25   0.06    0.44
0.50  0.50   0.25    0.75
0.75  0.75   0.56    0.94
1.00  1.00   1.00    1.00
```

**코드 해석**
- 세 줄 모두 `t = 0`에서 `0`, `t = 1`에서 `1`입니다. 출발과 도착은 같고 **가는 도중**만 다릅니다.
- EaseIn은 절반 시간이 지나도 `0.25`밖에 못 갔습니다. 남은 절반 시간에 `0.75`를 몰아서 갑니다.
- EaseOut은 절반 시간에 이미 `0.75`를 갔습니다. 끝부분 `0.75 → 1.00`에서는 `0.06`만 움직여 살며시 멈춥니다.
- 이징 함수는 `t`만 바꿉니다. 실제 위치는 `Vec2.Lerp(from, to, EaseOut(t))`처럼 바꾼 `t`를 `Lerp`에 넣어 구합니다.

### 11-6 SmoothStep과 콘솔 막대 비교

출발도 부드럽고 멈춤도 부드럽게 하고 싶으면 두 느낌을 합친 **SmoothStep**을 씁니다. 식은 `t * t * (3 - 2 * t)`입니다. 앞부분은 EaseIn처럼 천천히, 가운데는 빠르게, 끝은 EaseOut처럼 천천히 움직입니다. UI 창이 열리거나 카메라가 한 지점에서 다른 지점으로 넘어갈 때 많이 씁니다.

숫자 표보다 막대로 보면 차이가 한눈에 들어옵니다. 아래는 `t`를 `0.1`씩 늘리며 네 함수의 결과를 10칸 막대로 나란히 찍습니다. 실행해 막대가 늘어나는 빠르기를 비교해 보세요.

```csharp
using System;

class Program
{
    static float EaseIn(float t)
    {
        return t * t;
    }

    static float EaseOut(float t)
    {
        float u = 1 - t;
        return 1 - u * u;
    }

    static float SmoothStep(float t)
    {
        return t * t * (3 - 2 * t);
    }

    static string Bar(float value, int width)
    {
        int cells = (int)(value * width);
        return "|" + new string('#', cells) + new string(' ', width - cells) + "|";
    }

    static void Main()
    {
        int width = 10;
        Console.WriteLine("t     Linear       EaseIn       EaseOut      SmoothStep");
        for (int step = 0; step <= 10; step++)
        {
            float t = step / 10f;
            Console.WriteLine($"{t:F1}   {Bar(t, width)} {Bar(EaseIn(t), width)} {Bar(EaseOut(t), width)} {Bar(SmoothStep(t), width)}");
        }
    }
}
```

**예상 출력**

```text
t     Linear       EaseIn       EaseOut      SmoothStep
0.0   |          | |          | |          | |          |
0.1   |#         | |          | |#         | |          |
0.2   |##        | |          | |###       | |#         |
0.3   |###       | |          | |#####     | |##        |
0.4   |####      | |#         | |######    | |###       |
0.5   |#####     | |##        | |#######   | |#####     |
0.6   |######    | |###       | |########  | |######    |
0.7   |#######   | |####      | |######### | |#######   |
0.8   |########  | |######    | |######### | |########  |
0.9   |######### | |########  | |######### | |######### |
1.0   |##########| |##########| |##########| |##########|
```

**코드 해석**
- Linear 막대는 한 줄에 한 칸씩 고르게 늘어납니다.
- EaseIn은 0.3까지 한 칸도 못 채우다가 끝에서 몰아 채웁니다. EaseOut은 처음 다섯 줄에 막대 대부분이 차고, 끝에서는 거의 그대로입니다.
- SmoothStep은 처음과 끝이 느리고 가운데 `0.4 → 0.5`에서 두 칸이 한꺼번에 늡니다.
- `Bar`의 `"|"`는 막대의 양 끝 표시입니다. 칸 수를 늘 `width`로 맞춰 네 막대가 세로로 줄을 맞춥니다.

| 함수 | 식 | 처음 | 끝 | 어울리는 움직임 |
|---|---|---|---|---|
| Linear | `t` | 일정 | 일정 | 컨베이어, 시계 바늘, 로딩 막대 |
| EaseIn | `t * t` | 느림 | 빠름 | 출발하는 차, 떨어지기 시작하는 물체 |
| EaseOut | `1 - (1 - t)²` | 빠름 | 느림 | 멈추는 차, 튀어나왔다 멈추는 UI |
| SmoothStep | `t * t * (3 - 2t)` | 느림 | 느림 | 창 열기, 카메라 전환 |

> **Unity에서는** `Mathf.Lerp(a, b, t)`와 `Vector2.Lerp`, `Vector3.Lerp`가 이 장의 `Lerp`입니다. Unity의 `Lerp`는 안에서 `t`를 `0`~`1`로 **이미 잘라** 주고, 자르지 않는 버전은 `Mathf.LerpUnclamped`입니다. `Clamp01`도 `Mathf.Clamp01`로 있습니다. `Mathf.SmoothStep(a, b, t)`는 이 장의 SmoothStep을 거친 `Lerp`를 한 번에 해 줍니다. 11-4처럼 매 프레임 `Lerp(현재, 목표, 0.3f)`를 하면 1초에 그리는 횟수가 많은 PC일수록 더 빨리 따라가는 문제가 생깁니다. 이 문제는 프레임 사이 시간인 델타 타임을 `t`에 반영해 풉니다.

## 연습문제

### 1. 화면 밝아지기

화면이 1초 동안 검은색에서 밝아지는 연출을 숫자로 만드세요. 밝기는 `0`에서 `255`까지이고, `0.25`초마다 밝기를 정수로 출력합니다. 1.5초까지 출력합니다. `t = elapsed / duration`을 `Clamp01`로 자르고 `Lerp` 결과를 `(int)`로 바꿉니다.

```text
0초: 0
0.25초: 63
0.5초: 127
0.75초: 191
1초: 255
1.25초: 255
1.5초: 255
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static float Lerp(float a, float b, float t)
    {
        return a + (b - a) * t;
    }

    static float Clamp01(float t)
    {
        if (t < 0)
        {
            return 0;
        }
        if (t > 1)
        {
            return 1;
        }
        return t;
    }

    static void Main()
    {
        float duration = 1;

        for (float elapsed = 0; elapsed <= 1.5f; elapsed += 0.25f)
        {
            float t = Clamp01(elapsed / duration);
            int bright = (int)Lerp(0, 255, t);
            Console.WriteLine($"{elapsed}초: {bright}");
        }
    }
}
```

`0.25 × 255 = 63.75`라 `(int)`로 소수점 아래를 버려 `63`이 됩니다. 1초가 지나면 `Clamp01`이 `t`를 `1`로 잘라 `255`에 멈춥니다.

</details>

### 2. 따라오는 카메라

카메라가 `(0, 0)`에 있고 플레이어가 `(10, 0)`에 있습니다. 카메라가 매 프레임 플레이어 쪽으로 50%씩 다가가게 하고, 5프레임 동안 카메라 위치를 출력하세요. 카메라는 `camera = Vec2.Lerp(camera, player, 0.5f);`로 옮깁니다.

```text
1프레임: (5, 0)
2프레임: (7.5, 0)
3프레임: (8.75, 0)
4프레임: (9.375, 0)
5프레임: (9.6875, 0)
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

    public static Vec2 operator -(Vec2 a, Vec2 b)
    {
        return new Vec2(a.X - b.X, a.Y - b.Y);
    }

    public static Vec2 operator *(Vec2 v, float k)
    {
        return new Vec2(v.X * k, v.Y * k);
    }

    public static Vec2 Lerp(Vec2 a, Vec2 b, float t)
    {
        return a + (b - a) * t;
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
        Vec2 camera = new Vec2(0, 0);
        Vec2 player = new Vec2(10, 0);

        for (int frame = 1; frame <= 5; frame++)
        {
            camera = Vec2.Lerp(camera, player, 0.5f);
            Console.WriteLine($"{frame}프레임: {camera}");
        }
    }
}
```

남은 거리가 `10 → 5 → 2.5 → 1.25 …`로 매번 절반씩 줍니다. 11-4의 "매번 따라가기"와 같은 모양이라 플레이어에 닿지 않고 계속 가까워지기만 합니다.

</details>

### 3. 더 느린 출발

11-6의 표에 EaseIn을 한 번 더 곱한 `t * t * t`를 다섯 번째 막대로 추가하고, EaseIn과 비교해 무엇이 달라졌는지 한 문장으로 쓰세요. 새 메서드 이름은 `EaseInCubic`이고, 막대 폭은 10칸 그대로입니다. 새 막대는 `0.5`에서 한 칸, `0.8`에서 다섯 칸입니다.

```text
t     Linear       EaseIn       EaseOut      SmoothStep   EaseInCubic
0.0   |          | |          | |          | |          | |          |
0.1   |#         | |          | |#         | |          | |          |
0.2   |##        | |          | |###       | |#         | |          |
0.3   |###       | |          | |#####     | |##        | |          |
0.4   |####      | |#         | |######    | |###       | |          |
0.5   |#####     | |##        | |#######   | |#####     | |#         |
0.6   |######    | |###       | |########  | |######    | |##        |
0.7   |#######   | |####      | |######### | |#######   | |###       |
0.8   |########  | |######    | |######### | |########  | |#####     |
0.9   |######### | |########  | |######### | |######### | |#######   |
1.0   |##########| |##########| |##########| |##########| |##########|
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static float EaseIn(float t)
    {
        return t * t;
    }

    static float EaseInCubic(float t)
    {
        return t * t * t;
    }

    static float EaseOut(float t)
    {
        float u = 1 - t;
        return 1 - u * u;
    }

    static float SmoothStep(float t)
    {
        return t * t * (3 - 2 * t);
    }

    static string Bar(float value, int width)
    {
        int cells = (int)(value * width);
        return "|" + new string('#', cells) + new string(' ', width - cells) + "|";
    }

    static void Main()
    {
        int width = 10;
        Console.WriteLine("t     Linear       EaseIn       EaseOut      SmoothStep   EaseInCubic");
        for (int step = 0; step <= 10; step++)
        {
            float t = step / 10f;
            Console.WriteLine($"{t:F1}   {Bar(t, width)} {Bar(EaseIn(t), width)} {Bar(EaseOut(t), width)} {Bar(SmoothStep(t), width)} {Bar(EaseInCubic(t), width)}");
        }
    }
}
```

EaseInCubic은 EaseIn보다 앞부분이 더 오래 느리고, 끝에서 더 급하게 빨라집니다. 느낌을 바꾸고 싶을 때는 `Lerp`가 아니라 `t`를 바꿉니다.

</details>

---

[<< 이전 문서](./10-angle-sin-cos.md) / [다음 문서 >>](./12-collision-check.md)

[상위 문서로 돌아가기](./README.md)

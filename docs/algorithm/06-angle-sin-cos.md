# Chapter 06 각도와 라디안, sin·cos 원운동

## 학습 목표
- 도와 라디안을 서로 바꾸고, C#의 삼각 함수가 라디안을 받는다는 것을 설명할 수 있다.
- 단위원과 `Math.Cos`, `Math.Sin`으로 각도를 크기 1인 방향 벡터로 바꿀 수 있다.
- 시간에 따라 각도를 늘려 원운동을 만들고, `Math.Atan2`로 방향 벡터를 다시 각도로 바꿀 수 있다.
- 2차원 배열에 원을 찍어 콘솔에 그릴 수 있다.

## 본문

### 06-1 도와 라디안

Chapter 05에서 "시야각 120°"처럼 각도를 **도**로 말했습니다. 한 바퀴가 360°인 이 단위는 사람이 쓰기 편합니다. 그런데 C#에서 각도를 계산해 주는 메서드들은 도가 아니라 **라디안**이라는 다른 단위를 받습니다. `Math.Cos(90)`이라고 쓰면 90°가 아니라 90라디안의 값이 나와 엉뚱한 결과가 됩니다.

반지름이 1인 원의 둘레를 따라 걸은 **거리**로 각도를 재는 단위가 라디안입니다. 반지름 1인 원의 둘레는 `2 × π`이므로 한 바퀴 360°가 `2π`라디안, 반 바퀴 180°가 `π`라디안입니다. **π**는 원의 둘레를 지름으로 나눈 값으로 약 `3.14159`이고, C#에서는 **`Math.PI`**에 들어 있습니다.

180°가 π라디안이므로 바꾸는 식은 다음과 같습니다.

| 바꾸기 | 식 |
|---|---|
| 도 → 라디안 | `라디안 = 도 × π ÷ 180` |
| 라디안 → 도 | `도 = 라디안 × 180 ÷ π` |

아래를 실행해 자주 쓰는 각도가 라디안으로 얼마인지 확인해 보세요.

```csharp
using System;

class Program
{
    static float DegToRad(float degrees)
    {
        return degrees * (float)Math.PI / 180;
    }

    static float RadToDeg(float radians)
    {
        return radians * 180 / (float)Math.PI;
    }

    static void Main()
    {
        Console.WriteLine($"π = {Math.PI}");

        float[] degrees = { 0, 45, 90, 180, 360 };
        foreach (float d in degrees)
        {
            Console.WriteLine($"{d}도 = {DegToRad(d):F4} 라디안");
        }

        Console.WriteLine($"1 라디안 = {RadToDeg(1):F2}도");
    }
}
```

**예상 출력**

```text
π = 3.141592653589793
0도 = 0.0000 라디안
45도 = 0.7854 라디안
90도 = 1.5708 라디안
180도 = 3.1416 라디안
360도 = 6.2832 라디안
1 라디안 = 57.30도
```

**코드 해석**
- `Math.PI`는 `double`이라 `Vec2`와 같은 `float`로 계산하려고 `(float)`을 붙였습니다.
- 90°는 `π ÷ 2`라서 `1.5708`, 360°는 `2π`라서 `6.2832`입니다.
- 1라디안은 약 57°입니다. 라디안 숫자 하나가 생각보다 큰 각도라는 점을 기억해 두면 `Math.Cos(90)` 같은 실수를 알아채기 쉽습니다.

### 06-2 단위원과 cos·sin

반지름이 1인 원을 **단위원**이라고 합니다. 원의 중심에서 오른쪽 `(1, 0)`을 0°로 두고, 시계 반대 방향으로 각도 θ만큼 돌아간 곳에 점을 찍습니다. θ는 각도를 나타낼 때 흔히 쓰는 글자로 "세타"라고 읽습니다. 이 점의 x좌표를 **cos θ**, y좌표를 **sin θ**라고 부르고, sin은 "사인"이라고 읽습니다.

```text
                 90° (0, 1)
                     |
           135°  *   |   *  45° (0.71, 0.71)
                     |
  180° (-1, 0) ------+------ (1, 0) 0°
                     |
           225°  *   |   *  315°
                     |
                270° (0, -1)
```

Chapter 05의 cos 표와 같은 이름인 것은 우연이 아닙니다. 0° 방향 `(1, 0)`과 θ 방향 `(cos θ, sin θ)`의 내적은 `1 × cos θ + 0 × sin θ = cos θ`이기 때문입니다. 그리고 원 위의 점이므로 이 벡터의 크기는 언제나 1입니다. 즉 **`(cos θ, sin θ)`는 θ 쪽을 가리키는 단위 벡터**입니다.

C#에서는 **`Math.Cos(라디안)`**과 **`Math.Sin(라디안)`**이 이 값을 `double`로 돌려줍니다. 이것을 `Vec2`의 `static` 메서드 `FromAngle`로 묶어 "각도를 넣으면 방향이 나오게" 만듭니다.

이 장의 나머지 예제는 아래 `Vec2`를 그대로 쓰고 `class Program`만 바꿉니다. Chapter 04의 연산자와 `Length`에 각도 메서드 두 개를 더했고, 소수가 길게 나오지 않도록 `ToString`을 `:F2`로 바꿨습니다. `ToAngle`은 06-5에서 설명합니다. 아래를 실행해 각도별 방향을 확인해 보세요.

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

    public float Length()
    {
        return (float)Math.Sqrt(X * X + Y * Y);
    }

    public static Vec2 FromAngle(float degrees)
    {
        float radians = degrees * (float)Math.PI / 180;
        return new Vec2((float)Math.Cos(radians), (float)Math.Sin(radians));
    }

    public float ToAngle()
    {
        float degrees = (float)Math.Atan2(Y, X) * 180 / (float)Math.PI;
        if (degrees < 0)
        {
            degrees += 360;
        }
        return degrees;
    }

    public override string ToString()
    {
        return $"({X:F2}, {Y:F2})";
    }
}

class Program
{
    static void Main()
    {
        float[] angles = { 0, 30, 45, 60, 90, 180 };
        foreach (float a in angles)
        {
            Vec2 dir = Vec2.FromAngle(a);
            Console.WriteLine($"{a}도: 방향 {dir}, 크기 {dir.Length():F2}");
        }

        Console.WriteLine($"90도의 x를 그대로 찍으면: {Vec2.FromAngle(90).X}");
    }
}
```

**예상 출력**

```text
0도: 방향 (1.00, 0.00), 크기 1.00
30도: 방향 (0.87, 0.50), 크기 1.00
45도: 방향 (0.71, 0.71), 크기 1.00
60도: 방향 (0.50, 0.87), 크기 1.00
90도: 방향 (-0.00, 1.00), 크기 1.00
180도: 방향 (-1.00, -0.00), 크기 1.00
90도의 x를 그대로 찍으면: -4.371139E-08
```

**코드 해석**
- `FromAngle`은 도를 라디안으로 바꾼 뒤 `Math.Cos`를 x에, `Math.Sin`을 y에 넣습니다. 크기는 어느 각도든 `1.00`입니다.
- 60°의 x가 `0.50`입니다. Chapter 05에서 시야각 120°의 기준으로 쓴 cos 60° = `0.5`가 여기서 계산으로 나왔습니다.
- 90°의 x는 원래 `0`이어야 하는데 `-4.371139E-08`이 나왔습니다. `E-08`은 "소수점을 왼쪽으로 8칸 옮긴다"는 뜻이라 `-0.00000004371139`입니다. `Math.PI`도 끝없는 소수를 중간에서 자른 값이라, 계산 결과에 이런 아주 작은 오차가 붙습니다.
- 그 작은 음수를 `:F2`로 찍으면 `-0.00`이 됩니다. **`-0.00`은 0으로 읽으면 됩니다.**

### 06-3 각도로 방향 만들기: 여러 방향 총알

`FromAngle`이 있으면 "몇 도 방향으로 쏴라"가 한 줄이 됩니다. 보스가 자기 둘레로 총알 8발을 고르게 퍼뜨리는 공격을 만들어 봅시다. 360°를 8로 나누면 45°마다 한 발입니다. 방향은 크기 1이므로 Chapter 04처럼 속도를 곱하면 1초에 움직이는 양이 됩니다.

아래 `Program`으로 바꿔 실행해 총알마다 1초 뒤 위치를 확인해 보세요.

```csharp
class Program
{
    static void Main()
    {
        Vec2 boss = new Vec2(0, 0);
        float bulletSpeed = 3;
        int count = 8;

        for (int i = 0; i < count; i++)
        {
            float angle = i * 360f / count;
            Vec2 velocity = Vec2.FromAngle(angle) * bulletSpeed;
            Vec2 after1s = boss + velocity;
            Console.WriteLine($"{i}번 총알 {angle}도: 1초 뒤 {after1s}");
        }
    }
}
```

**예상 출력**

```text
0번 총알 0도: 1초 뒤 (3.00, 0.00)
1번 총알 45도: 1초 뒤 (2.12, 2.12)
2번 총알 90도: 1초 뒤 (-0.00, 3.00)
3번 총알 135도: 1초 뒤 (-2.12, 2.12)
4번 총알 180도: 1초 뒤 (-3.00, -0.00)
5번 총알 225도: 1초 뒤 (-2.12, -2.12)
6번 총알 270도: 1초 뒤 (0.00, -3.00)
7번 총알 315도: 1초 뒤 (2.12, -2.12)
```

**코드 해석**
- `i * 360f / count`에서 `360f`로 `float` 나눗셈을 합니다. `count`를 12로 바꾸면 30°마다 한 발이 됩니다.
- 모든 총알이 보스에서 정확히 `3`만큼 떨어진 원 위에 있습니다. 방향의 크기가 1이라 `* bulletSpeed`가 그대로 거리가 됩니다.
- 대각선 45° 총알의 `(2.12, 2.12)`도 크기는 `3`입니다. Chapter 04에서 막으려던 "대각선이 더 빠른" 문제가 처음부터 생기지 않습니다.

### 06-4 원운동: 시간에 따라 각도 늘리기

방패가 플레이어 주위를 빙글빙글 도는 장면을 생각해 봅시다. 06-2에서 "중심 + 방향 × 반지름"이 원 위의 한 점이었습니다. 여기서 **각도만 시간에 따라 조금씩 늘리면** 점이 원을 따라 돕니다. 1초에 몇 도씩 도는지를 **각속도**라고 합니다.

게임은 화면을 짧은 간격으로 여러 번 다시 그립니다. 한 번 그리는 것을 **프레임**이라 하고, 프레임 사이 시간을 C# 과정 Chapter 30처럼 `deltaTime`이라는 변수에 둡니다. 매 프레임 `각도 += 각속도 × deltaTime`으로 각도를 늘립니다. 프레임 사이 시간을 실제로 재는 방법은 Chapter 11에서 다루고, 여기서는 `0.25`초로 고정합니다.

아래 `Program`으로 바꿔 실행해 2초 동안 방패가 반 바퀴 도는지 확인해 보세요.

```csharp
class Program
{
    static void Main()
    {
        Vec2 center = new Vec2(5, 5);
        float radius = 2;
        float angularSpeed = 90;
        float deltaTime = 0.25f;

        float angle = 0;
        for (int frame = 0; frame <= 8; frame++)
        {
            float time = frame * deltaTime;
            Vec2 pos = center + Vec2.FromAngle(angle) * radius;
            Console.WriteLine($"{time}초: 각도 {angle}, 위치 {pos}");
            angle += angularSpeed * deltaTime;
        }
    }
}
```

**예상 출력**

```text
0초: 각도 0, 위치 (7.00, 5.00)
0.25초: 각도 22.5, 위치 (6.85, 5.77)
0.5초: 각도 45, 위치 (6.41, 6.41)
0.75초: 각도 67.5, 위치 (5.77, 6.85)
1초: 각도 90, 위치 (5.00, 7.00)
1.25초: 각도 112.5, 위치 (4.23, 6.85)
1.5초: 각도 135, 위치 (3.59, 6.41)
1.75초: 각도 157.5, 위치 (3.15, 5.77)
2초: 각도 180, 위치 (3.00, 5.00)
```

**코드 해석**
- 각속도 `90`은 1초에 90°입니다. 한 프레임 `0.25`초마다 `22.5°`씩 늘어 2초에 180°가 됩니다. 한 바퀴는 4초입니다.
- `center + Vec2.FromAngle(angle) * radius`가 원운동의 핵심 한 줄입니다. 중심에서 반지름 `2`만큼 떨어진 원 위를 돕니다.
- 각도가 360°를 넘어도 `Math.Cos`, `Math.Sin`은 다시 처음부터 같은 값을 돌려주므로 계속 돌게 됩니다.
- `angularSpeed`를 `-90`으로 바꾸면 시계 방향으로 돕니다. `radius`를 시간에 따라 늘리면 소용돌이 모양이 됩니다.

### 06-5 Atan2로 방향에서 각도 구하기

이번에는 반대입니다. 포탑이 적을 향해 **몇 도** 돌아야 하는지 알고 싶습니다. Chapter 04의 뺄셈으로 포탑에서 적으로 가는 방향 `toTarget`은 구할 수 있으니, 방향 벡터를 각도로 되돌리면 됩니다.

**`Math.Atan2(y, x)`**가 그 일을 합니다. 방향의 y와 x를 넣으면 그 방향의 각도를 라디안으로 돌려줍니다. 괄호 안 순서가 **y가 먼저**라는 점에 주의하세요. 결과는 `-π`부터 `π` 사이라서, 아래쪽 방향은 음수 각도로 나옵니다. 그래서 `Vec2`의 `ToAngle`은 도로 바꾼 뒤 `0`보다 작으면 `360`을 더해 `0`~`360` 사이로 맞춥니다. -90°와 270°는 같은 방향입니다.

아래 `Program`으로 바꿔 실행해 포탑이 돌아야 할 각도를 확인해 보세요.

```csharp
class Program
{
    static void Main()
    {
        Vec2 turret = new Vec2(0, 0);
        Vec2[] targets = { new Vec2(3, 3), new Vec2(0, 2), new Vec2(-4, 0), new Vec2(-1, -1), new Vec2(0, -5) };

        foreach (Vec2 target in targets)
        {
            Vec2 toTarget = target - turret;
            float raw = (float)Math.Atan2(toTarget.Y, toTarget.X);
            Console.WriteLine($"{target}: Atan2 {raw:F2} 라디안, 포탑 각도 {toTarget.ToAngle()}도");
        }
    }
}
```

**예상 출력**

```text
(3.00, 3.00): Atan2 0.79 라디안, 포탑 각도 45도
(0.00, 2.00): Atan2 1.57 라디안, 포탑 각도 90도
(-4.00, 0.00): Atan2 3.14 라디안, 포탑 각도 180도
(-1.00, -1.00): Atan2 -2.36 라디안, 포탑 각도 225도
(0.00, -5.00): Atan2 -1.57 라디안, 포탑 각도 270도
```

**코드 해석**
- `Math.Atan2(toTarget.Y, toTarget.X)`는 방향의 크기와 상관없이 각도만 돌려줍니다. `(0, 2)`와 `(0, 200)`은 같은 90°입니다. 그래서 정규화하지 않아도 됩니다.
- `(-1, -1)`은 Atan2가 `-2.36`라디안, 즉 -135°를 돌려주고, `ToAngle`이 360을 더해 `225`로 바꿨습니다.
- `FromAngle`과 `ToAngle`은 서로 반대 계산입니다. `Vec2.FromAngle(225).ToAngle()`은 다시 225 근처가 나옵니다.

| 하고 싶은 일 | 메서드 | 넣는 것 | 나오는 것 |
|---|---|---|---|
| 각도 → 방향 | `Vec2.FromAngle(도)` | 도 | 크기 1인 `Vec2` |
| 방향 → 각도 | `v.ToAngle()` | `Vec2` | `0`~`360` 도 |
| 각도 → x, y 값 | `Math.Cos(라디안)`, `Math.Sin(라디안)` | 라디안 | `-1`~`1`인 `double` |
| x, y → 각도 | `Math.Atan2(y, x)` | y, x 순서 | `-π`~`π` 라디안 |

### 06-6 콘솔에 원 찍기

마지막으로 원을 눈으로 확인합니다. Chapter 03처럼 `char[,]` 격자를 공백으로 채우고, 0°부터 355°까지 5°마다 원 위의 점을 계산해 그 칸에 `*`를 찍은 뒤 격자를 출력합니다.

칸 좌표는 정수여야 하므로 계산한 실수를 가장 가까운 정수로 만들어야 합니다. **`Math.Round(값)`**은 값에 가장 가까운 정수를 `double`로 돌려주고, 앞에 `(int)`를 붙여 정수로 바꿉니다. 두 가지를 더 고려합니다. 콘솔은 y가 **아래로** 커지므로, 위로 가는 sin 값은 중심 y에서 **빼야** 합니다. 그리고 콘솔 글자 한 칸은 가로보다 세로가 약 두 배 길어서, x 쪽 반지름을 두 배로 늘려야 둥글게 보입니다.

이번 예제는 `Vec2` 없이 혼자 실행됩니다. 새 프로젝트에 넣고 실행해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int width = 29;
        int height = 13;
        char[,] canvas = new char[height, width];
        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                canvas[y, x] = ' ';
            }
        }

        int cx = 14;
        int cy = 6;
        double radius = 6;

        for (int degrees = 0; degrees < 360; degrees += 5)
        {
            double radians = degrees * Math.PI / 180;
            int x = (int)Math.Round(cx + Math.Cos(radians) * radius * 2);
            int y = (int)Math.Round(cy - Math.Sin(radians) * radius);
            canvas[y, x] = '*';
        }
        canvas[cy, cx] = '+';

        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                Console.Write(canvas[y, x]);
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
          *********
      ****         ****
     **               **
   **                   **
  **                     **
  *                       *
  *           +           *
  *                       *
  **                     **
   **                   **
     **               **
      ****         ****
          *********
```

**코드 해석**
- 첫 두 겹 `for`는 격자를 공백 `' '`으로 채웁니다. `new char[…]`로 만든 칸에는 눈에 보이지 않는 번호 0 글자가 들어 있어, 그대로 출력하면 콘솔마다 다르게 보일 수 있습니다.
- `cy - Math.Sin(radians) * radius`의 `-`가 위아래를 뒤집습니다. 90°의 점이 화면 **위쪽** 0번 줄에 찍힙니다.
- `* 2`가 가로 반지름을 12칸으로 늘립니다. 지우고 실행하면 세로로 길쭉한 타원이 나옵니다.
- 이 예제는 계산을 `double`로만 해서 `(float)` 변환이 없습니다. 칸에 찍을 정수만 있으면 되므로 `Vec2`를 거치지 않았습니다.

> **Unity에서는** `Mathf.Cos`, `Mathf.Sin`, `Mathf.Atan2`가 이 장의 `Math` 메서드와 같은 일을 `float`로 합니다. 도와 라디안을 바꾸는 곱셈 값은 `Mathf.Deg2Rad`, `Mathf.Rad2Deg`에 들어 있어 `각도 * Mathf.Deg2Rad`처럼 씁니다. Inspector의 Rotation 칸은 도 단위라서, 화면에서 보는 각도와 삼각 함수에 넣는 각도의 단위가 다르다는 점을 늘 기억해야 합니다. Inspector에 `-4.371139e-08` 같은 값이 보이면 06-2의 아주 작은 오차이니 0으로 읽으면 됩니다.

## 연습문제

### 1. 도와 라디안 왕복

06-1의 `DegToRad`, `RadToDeg`를 써서 30°, 120°, 270°를 라디안으로 바꾸고, 바꾼 값을 다시 도로 되돌려 출력하세요. 라디안은 `:F4`, 되돌린 도는 `:F0`으로 출력합니다. `:F0`은 소수점 없이 반올림합니다.

```text
30도 -> 0.5236 라디안 -> 30도
120도 -> 2.0944 라디안 -> 120도
270도 -> 4.7124 라디안 -> 270도
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static float DegToRad(float degrees)
    {
        return degrees * (float)Math.PI / 180;
    }

    static float RadToDeg(float radians)
    {
        return radians * 180 / (float)Math.PI;
    }

    static void Main()
    {
        float[] degrees = { 30, 120, 270 };
        foreach (float d in degrees)
        {
            float r = DegToRad(d);
            Console.WriteLine($"{d}도 -> {r:F4} 라디안 -> {RadToDeg(r):F0}도");
        }
    }
}
```

라디안으로 바꾼 값을 `r`에 두고, `RadToDeg(r)`로 되돌립니다. 삼각 함수에는 라디안을 넣고, 사람에게 보여 줄 때는 도로 바꿉니다.

</details>

### 2. 부채꼴 총알

06-3을 바꿔 보스가 정면 90°를 기준으로 좌우 30°씩, 즉 60°, 90°, 120° 세 방향으로 부채꼴 총알을 쏘게 하세요. 속도는 `4`입니다. 가운데 각도와 벌어지는 각도를 변수로 두고, `for`로 `가운데 - 30`부터 `가운데 + 30`까지 30씩 늘립니다.

```text
60도: 1초 뒤 (2.00, 3.46)
90도: 1초 뒤 (-0.00, 4.00)
120도: 1초 뒤 (-2.00, 3.46)
```

<details><summary>정답</summary>

06-2의 `Vec2`는 그대로 두고 `class Program`만 아래로 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 boss = new Vec2(0, 0);
        float bulletSpeed = 4;
        float center = 90;
        float spread = 30;

        for (float angle = center - spread; angle <= center + spread; angle += spread)
        {
            Vec2 velocity = Vec2.FromAngle(angle) * bulletSpeed;
            Vec2 after1s = boss + velocity;
            Console.WriteLine($"{angle}도: 1초 뒤 {after1s}");
        }
    }
}
```

`spread`를 `15`로 바꾸면 75°, 90°, 105°처럼 더 좁은 부채꼴이 됩니다. 90°의 `-0.00`은 0입니다.

</details>

### 3. 각도 위치 표시

06-6의 원 그리기에서 0°, 90°, 180°, 270° 네 점에만 `*` 대신 `0`, `1`, `2`, `3`을 찍어, 각도가 화면 어디에 오는지 확인하세요. `char[] marks = { '0', '1', '2', '3' };`를 두고, 반복 안에서 `degrees % 90 == 0`이면 `marks[degrees / 90]`을 찍습니다.

```text
          ****1****
      ****         ****
     **               **
   **                   **
  **                     **
  *                       *
  2           +           0
  *                       *
  **                     **
   **                   **
     **               **
      ****         ****
          ****3****
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int width = 29;
        int height = 13;
        char[,] canvas = new char[height, width];
        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                canvas[y, x] = ' ';
            }
        }

        int cx = 14;
        int cy = 6;
        double radius = 6;
        char[] marks = { '0', '1', '2', '3' };

        for (int degrees = 0; degrees < 360; degrees += 5)
        {
            double radians = degrees * Math.PI / 180;
            int x = (int)Math.Round(cx + Math.Cos(radians) * radius * 2);
            int y = (int)Math.Round(cy - Math.Sin(radians) * radius);
            char mark = '*';
            if (degrees % 90 == 0)
            {
                mark = marks[degrees / 90];
            }
            canvas[y, x] = mark;
        }
        canvas[cy, cx] = '+';

        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                Console.Write(canvas[y, x]);
            }
            Console.WriteLine();
        }
    }
}
```

원의 오른쪽 끝에 `0`, 위쪽 끝에 `1`, 왼쪽 끝에 `2`, 아래쪽 끝에 `3`이 찍힙니다. 콘솔은 y를 뒤집어 계산했으므로 90°가 위쪽에 옵니다.

</details>

---

[<< 이전 문서](./05-dot-product.md) / [다음 문서 >>](./07-lerp-easing.md)

[상위 문서로 돌아가기](./README.md)

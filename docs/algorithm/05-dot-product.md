# Chapter 05 내적으로 앞뒤와 시야 판정

## 학습 목표
- 두 벡터의 내적을 계산하고, 내적의 부호로 대상이 앞인지 뒤인지 판정할 수 있다.
- 정규화한 두 벡터의 내적이 두 방향 사이 각도의 cos 값이 된다는 것을 설명할 수 있다.
- 내적과 거리를 함께 써서 시야각 판정과 뒤에서 기습 판정을 만들 수 있다.

## 본문

### 05-1 내적 계산

경비병이 오른쪽을 보고 서 있습니다. 플레이어가 경비병의 **앞**에 있는지 **뒤**에 있는지 알고 싶습니다. Chapter 04의 뺄셈으로 "경비병에서 플레이어로 가는 화살표"는 구할 수 있지만, 그 화살표가 경비병이 보는 쪽과 **같은 쪽인지**는 아직 판단할 방법이 없습니다.

두 화살표가 얼마나 같은 쪽을 향하는지를 숫자 하나로 알려 주는 계산이 있습니다. x끼리 곱하고, y끼리 곱한 뒤 둘을 더합니다. 이 값을 두 벡터의 **내적**이라고 합니다. `(1, 0)`과 `(3, 4)`의 내적은 `1 × 3 + 0 × 4 = 3`입니다. 결과가 벡터가 아니라 **숫자 하나**라는 점이 덧셈·뺄셈과 다릅니다.

내적은 Chapter 04의 `Distance`처럼 `Vec2` 안에 `static` 메서드 `Dot`으로 둡니다. 아래를 실행해 네 가지 내적을 계산해 보세요.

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

    public static float Dot(Vec2 a, Vec2 b)
    {
        return a.X * b.X + a.Y * b.Y;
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
        Vec2 a = new Vec2(1, 0);
        Vec2 b = new Vec2(3, 4);
        Vec2 c = new Vec2(2, 1);
        Vec2 d = new Vec2(-1, 2);

        Console.WriteLine($"Dot{a}{b} = {Vec2.Dot(a, b)}");
        Console.WriteLine($"Dot{b}{a} = {Vec2.Dot(b, a)}");
        Console.WriteLine($"Dot{c}{d} = {Vec2.Dot(c, d)}");
        Console.WriteLine($"Dot{a}{d} = {Vec2.Dot(a, d)}");
    }
}
```

**예상 출력**

```text
Dot(1, 0)(3, 4) = 3
Dot(3, 4)(1, 0) = 3
Dot(2, 1)(-1, 2) = 0
Dot(1, 0)(-1, 2) = -1
```

**코드 해석**
- `Dot`은 `a.X * b.X + a.Y * b.Y`를 돌려줍니다. 반환 자료형이 `Vec2`가 아니라 `float`입니다.
- 첫째와 둘째 줄처럼 두 벡터의 순서를 바꿔도 내적은 같습니다.
- `(2, 1)`과 `(-1, 2)`는 서로 직각으로 꺾인 화살표이고, 내적이 `0`입니다. 다음 소절에서 이 `0`의 뜻을 봅니다.

### 05-2 부호로 앞뒤 판정

내적의 크기보다 먼저 **부호**를 봅니다. 두 화살표가 대체로 같은 쪽이면 내적이 양수, 대체로 반대쪽이면 음수, 정확히 직각이면 `0`입니다. 경비병이 보는 방향을 `forward`, 경비병에서 대상으로 가는 화살표를 `toTarget`이라 하면 판정은 아래 표 한 장으로 끝납니다.

| `Dot(forward, toTarget)` | 대상 위치 |
|---|---|
| `0`보다 큼 | 앞쪽 |
| `0` | 정확히 옆 |
| `0`보다 작음 | 뒤쪽 |

```text
      뒤 (dot < 0)         |         앞 (dot > 0)
                           |
      (-3, 2) *            * (0, 4)  dot = 0
                           |
                           |              * (5, 1)
                         경비병 -----------> forward (1, 0)
                         (0, 0)
                           |
                           |
                           |    * (2, -6)
```

이 장의 나머지 예제는 아래 `Vec2`를 그대로 쓰고 `class Program`만 바꿉니다. Chapter 04에서 만든 뺄셈, 크기, 0벡터 검사가 들어간 정규화에 `Dot`을 더한 모양입니다. 아래를 실행해 네 대상의 앞뒤를 판정해 보세요.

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

    public float Length()
    {
        return (float)Math.Sqrt(X * X + Y * Y);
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

    public static float Dot(Vec2 a, Vec2 b)
    {
        return a.X * b.X + a.Y * b.Y;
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
        Vec2 guard = new Vec2(0, 0);
        Vec2 forward = new Vec2(1, 0);
        Vec2[] targets = { new Vec2(5, 1), new Vec2(-3, 2), new Vec2(0, 4), new Vec2(2, -6) };

        foreach (Vec2 target in targets)
        {
            Vec2 toTarget = target - guard;
            float dot = Vec2.Dot(forward, toTarget);

            if (dot > 0)
            {
                Console.WriteLine($"{target}: 내적 {dot}, 앞");
            }
            else if (dot < 0)
            {
                Console.WriteLine($"{target}: 내적 {dot}, 뒤");
            }
            else
            {
                Console.WriteLine($"{target}: 내적 {dot}, 바로 옆");
            }
        }
    }
}
```

**예상 출력**

```text
(5, 1): 내적 5, 앞
(-3, 2): 내적 -3, 뒤
(0, 4): 내적 0, 바로 옆
(2, -6): 내적 2, 앞
```

**코드 해석**
- `toTarget = target - guard`는 Chapter 04의 "도착점 - 출발점"입니다. 경비병에서 대상으로 가는 화살표입니다.
- `forward`가 `(1, 0)`이면 내적은 `toTarget.X`와 같습니다. x가 경비병보다 크면 앞, 작으면 뒤라는 뜻이니 그림과 맞습니다.
- `(2, -6)`은 경비병보다 한참 아래쪽이지만 오른쪽에 조금이라도 치우쳐 있어 "앞"입니다. 부호만으로는 앞쪽 반원 전체가 앞이 됩니다. 좁은 시야를 만들려면 05-3의 값이 필요합니다.

### 05-3 정규화한 내적과 cos

05-2의 내적은 대상이 **멀수록** 값이 커집니다. `(4, 0)`과 `(8, 0)`은 똑같이 정면인데 내적은 `4`와 `8`로 다릅니다. 그래서 내적 숫자만 보고 "얼마나 정면에 가까운지"를 비교할 수 없습니다. Chapter 04에서 속도 문제를 정규화로 풀었던 것처럼, 여기서도 **두 벡터를 모두 크기 1로 맞춘 뒤** 내적을 구합니다. `forward`는 이미 크기 1이므로 `toTarget`만 정규화합니다.

정규화한 두 벡터의 내적은 거리와 상관없이 **두 방향이 벌어진 각도**만으로 정해지고, 늘 `-1`부터 `1` 사이입니다. 같은 방향이면 `1`, 직각이면 `0`, 정반대면 `-1`입니다. 각도에 따라 정해지는 이 값을 수학에서는 그 각도의 **cos**이라 부르고 "코사인"이라고 읽습니다. 즉 **정규화한 내적 = 두 방향 사이 각도의 cos**입니다.

| 두 방향 사이 각도 | cos 값 |
|---|---|
| 0° | 1 |
| 30° | 0.87 |
| 45° | 0.71 |
| 60° | 0.5 |
| 90° | 0 |
| 120° | -0.5 |
| 135° | -0.71 |
| 180° | -1 |

각도를 넣으면 cos 값을 계산해 주는 C# 메서드는 Chapter 06에서 배웁니다. 그전까지는 위 표의 값을 그대로 씁니다. 아래를 실행해 정규화 전후의 내적을 비교해 보세요.

```csharp
class Program
{
    static void Main()
    {
        Vec2 guard = new Vec2(0, 0);
        Vec2 forward = new Vec2(1, 0);
        Vec2[] targets = { new Vec2(4, 0), new Vec2(3, 3), new Vec2(0, 5), new Vec2(-2, 2), new Vec2(-6, 0) };

        foreach (Vec2 target in targets)
        {
            Vec2 toTarget = target - guard;
            float raw = Vec2.Dot(forward, toTarget);
            float unit = Vec2.Dot(forward, toTarget.Normalized());
            Console.WriteLine($"{target}: 그냥 내적 {raw}, 정규화한 내적 {unit:F2}");
        }
    }
}
```

**예상 출력**

```text
(4, 0): 그냥 내적 4, 정규화한 내적 1.00
(3, 3): 그냥 내적 3, 정규화한 내적 0.71
(0, 5): 그냥 내적 0, 정규화한 내적 0.00
(-2, 2): 그냥 내적 -2, 정규화한 내적 -0.71
(-6, 0): 그냥 내적 -6, 정규화한 내적 -1.00
```

**코드 해석**
- `(3, 3)`은 정면에서 45° 벌어진 곳입니다. 정규화한 내적 `0.71`이 표의 cos 45°와 같습니다.
- `(-2, 2)`는 135°, `(-6, 0)`은 180°입니다. 표의 `-0.71`, `-1`과 같습니다.
- "그냥 내적"은 거리에 따라 커지고 작아지지만, 정규화한 내적은 거리와 상관없이 각도만 반영합니다.

### 05-4 시야각 판정

몰래 하는 게임의 경비병은 정면 기준 좌우로 일정 각도까지만 봅니다. 왼쪽 끝부터 오른쪽 끝까지 볼 수 있는 전체 각도를 **시야각**이라 합니다. 시야각이 120°면 정면에서 좌우로 **절반인 60°까지** 봅니다.

05-3에서 각도가 벌어질수록 cos 값이 작아지는 것을 봤습니다. 그러니 "60° 안쪽에 있다"는 "정규화한 내적이 cos 60°인 `0.5` 이상이다"와 같습니다. 각도를 직접 구하지 않고 내적 하나만 비교하면 됩니다. 여기에 Chapter 04의 거리 검사를 더해, **시야각 안에 있고 시야 거리 안에 있을 때만** 발견으로 칩니다.

```text
         (2, 4) *        / 60°
     63°라 시야 밖      /
                       /     * (4, 1) 발견
                      /
 * (-3, 0)    경비병 (0, 0) ---------> forward     * (8, 0) 너무 멂
   등 뒤              \
                       \
                        \ 60°
```

아래 `CanSee` 메서드를 `Program`에 두고 실행해 네 대상을 판정해 보세요.

```csharp
class Program
{
    static bool CanSee(Vec2 eye, Vec2 forward, Vec2 target, float viewCos, float viewRange)
    {
        Vec2 toTarget = target - eye;
        if (toTarget.Length() > viewRange)
        {
            return false;
        }
        float dot = Vec2.Dot(forward, toTarget.Normalized());
        return dot >= viewCos;
    }

    static void Main()
    {
        Vec2 guard = new Vec2(0, 0);
        Vec2 forward = new Vec2(1, 0);
        float viewCos = 0.5f;
        float viewRange = 6;

        Vec2[] targets = { new Vec2(4, 1), new Vec2(2, 4), new Vec2(8, 0), new Vec2(-3, 0) };
        foreach (Vec2 target in targets)
        {
            float dot = Vec2.Dot(forward, (target - guard).Normalized());
            float dist = (target - guard).Length();

            string result = "못 봄";
            if (CanSee(guard, forward, target, viewCos, viewRange))
            {
                result = "발견";
            }
            Console.WriteLine($"{target}: 내적 {dot:F2}, 거리 {dist:F2} -> {result}");
        }
    }
}
```

**예상 출력**

```text
(4, 1): 내적 0.97, 거리 4.12 -> 발견
(2, 4): 내적 0.45, 거리 4.47 -> 못 봄
(8, 0): 내적 1.00, 거리 8.00 -> 못 봄
(-3, 0): 내적 -1.00, 거리 3.00 -> 못 봄
```

**코드 해석**
- `CanSee`는 거리를 먼저 검사해 시야 거리 `6`보다 멀면 바로 `false`를 돌려줍니다. 그다음 정규화한 내적이 `viewCos` 이상인지 돌려줍니다.
- `viewCos = 0.5f`가 시야각 120°라는 뜻입니다. 시야각을 90°로 좁히려면 절반 45°의 cos인 `0.71`을 넣습니다.
- `(2, 4)`는 거리 안이지만 내적 `0.45`가 `0.5`보다 작아 시야 밖입니다. `(8, 0)`은 정면이지만 너무 멀고, `(-3, 0)`은 가깝지만 등 뒤입니다.
- `forward`는 반드시 크기 1이어야 합니다. 크기가 2인 방향을 넘기면 내적도 두 배가 되어 판정이 틀어집니다.

### 05-5 뒤에서 기습 판정

이번에는 반대로, 플레이어가 적의 **등 뒤**에서 때리면 피해를 두 배로 주는 기습을 만듭니다. 기준은 적이 보는 방향 `enemyForward`이고, 적에서 공격자로 가는 화살표를 정규화해 내적을 구합니다. 공격자가 정확히 등 뒤에 있으면 내적이 `-1`입니다. 등 뒤 좌우 60° 안쪽을 기습 범위로 잡으면, 05-3 표의 cos 120°인 **`-0.5` 이하**일 때가 기습입니다.

적은 `(5, 5)`에 서서 위쪽 `(0, 1)`을 보고 있습니다. 아래를 실행해 네 자리에서 공격했을 때 피해가 어떻게 다른지 보세요.

```csharp
class Program
{
    static bool IsBehind(Vec2 targetPos, Vec2 targetForward, Vec2 attackerPos)
    {
        Vec2 toAttacker = (attackerPos - targetPos).Normalized();
        return Vec2.Dot(targetForward, toAttacker) <= -0.5f;
    }

    static void Main()
    {
        Vec2 enemy = new Vec2(5, 5);
        Vec2 enemyForward = new Vec2(0, 1);
        int baseDamage = 10;

        Vec2[] attackers = { new Vec2(5, 3), new Vec2(4, 2), new Vec2(5, 8), new Vec2(8, 5) };
        foreach (Vec2 attacker in attackers)
        {
            int damage = baseDamage;
            if (IsBehind(enemy, enemyForward, attacker))
            {
                damage = baseDamage * 2;
                Console.WriteLine($"{attacker}에서 공격: 기습! 피해 {damage}");
            }
            else
            {
                Console.WriteLine($"{attacker}에서 공격: 피해 {damage}");
            }
        }
    }
}
```

**예상 출력**

```text
(5, 3)에서 공격: 기습! 피해 20
(4, 2)에서 공격: 기습! 피해 20
(5, 8)에서 공격: 피해 10
(8, 5)에서 공격: 피해 10
```

**코드 해석**
- `(5, 3)`은 적 바로 아래, 즉 정확히 등 뒤라 내적이 `-1`입니다. `(4, 2)`는 등 뒤에서 왼쪽으로 조금 비켜 있지만 60° 안이라 기습입니다.
- `(5, 8)`은 적의 정면이고, `(8, 5)`는 적의 오른쪽 옆이라 내적이 `0`입니다. 둘 다 `-0.5`보다 커서 평범한 공격입니다.
- 05-4의 `CanSee`와 비교하면 기준 벡터와 화살표의 주인이 바뀌었을 뿐 계산은 같습니다. "누구의 방향을 기준으로, 누구에게 가는 화살표인가"를 먼저 정하면 판정이 헷갈리지 않습니다.

| 판정 | 기준 방향 | 화살표 | 조건 |
|---|---|---|---|
| 앞뒤 | 나의 `forward` | 나 → 대상 | 내적 `> 0`이면 앞 |
| 시야 | 경비병 `forward` | 경비병 → 대상, 정규화 | 내적 `>=` cos(시야각 ÷ 2), 거리 이하 |
| 기습 | 맞는 쪽 `forward` | 맞는 쪽 → 공격자, 정규화 | 내적 `<= -0.5` |

> **Unity에서는** `Vector2.Dot(a, b)`, `Vector3.Dot(a, b)`가 이 장의 `Vec2.Dot`입니다. 3D 캐릭터가 보는 방향은 `transform.forward`로 얻고, 이미 크기가 1입니다. 그래서 `Vector3.Dot(transform.forward, (target.position - transform.position).normalized) >= 0.5f`가 이 장의 시야각 120° 판정과 똑같습니다. 두 방향 사이 각도를 도 단위로 바로 주는 `Vector3.Angle`도 있지만, 속은 이 장의 내적과 다음 장의 각도 변환으로 이루어져 있습니다.

## 연습문제

### 1. 상자의 앞뒤 판정

플레이어가 `(2, 2)`에서 왼쪽 `(-1, 0)`을 보고 있습니다. 상자 `(0, 3)`, `(5, 2)`, `(2, 7)`이 앞인지, 뒤인지, 바로 옆인지 출력하세요. 정규화하지 않은 내적의 부호로만 판정합니다.

```text
(0, 3): 앞
(5, 2): 뒤
(2, 7): 바로 옆
```

<details><summary>정답</summary>

05-2의 `Vec2`를 그대로 두고 `class Program`만 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 player = new Vec2(2, 2);
        Vec2 forward = new Vec2(-1, 0);
        Vec2[] boxes = { new Vec2(0, 3), new Vec2(5, 2), new Vec2(2, 7) };

        foreach (Vec2 box in boxes)
        {
            Vec2 toBox = box - player;
            float dot = Vec2.Dot(forward, toBox);

            if (dot > 0)
            {
                Console.WriteLine($"{box}: 앞");
            }
            else if (dot < 0)
            {
                Console.WriteLine($"{box}: 뒤");
            }
            else
            {
                Console.WriteLine($"{box}: 바로 옆");
            }
        }
    }
}
```

`(0, 3)`은 `toBox`가 `(-2, 1)`이라 내적이 `-1 × -2 + 0 × 1 = 2`로 앞입니다. `(5, 2)`는 `(3, 0)`이라 `-3`으로 뒤, `(2, 7)`은 `(0, 5)`라 `0`으로 바로 옆입니다.

</details>

### 2. 좁고 먼 시야

05-4의 경비병 시야각을 90°로 좁히고 시야 거리를 `10`으로 늘려, 같은 네 대상 `(4, 1)`, `(2, 4)`, `(8, 0)`, `(-3, 0)`을 다시 판정하세요. `CanSee`는 고치지 말고 `viewCos`와 `viewRange` 값만 바꿉니다. `viewCos`는 05-3 표에서 고릅니다.

```text
(4, 1): 발견
(2, 4): 못 봄
(8, 0): 발견
(-3, 0): 못 봄
```

<details><summary>정답</summary>

```csharp
class Program
{
    static bool CanSee(Vec2 eye, Vec2 forward, Vec2 target, float viewCos, float viewRange)
    {
        Vec2 toTarget = target - eye;
        if (toTarget.Length() > viewRange)
        {
            return false;
        }
        float dot = Vec2.Dot(forward, toTarget.Normalized());
        return dot >= viewCos;
    }

    static void Main()
    {
        Vec2 guard = new Vec2(0, 0);
        Vec2 forward = new Vec2(1, 0);
        float viewCos = 0.71f;
        float viewRange = 10;

        Vec2[] targets = { new Vec2(4, 1), new Vec2(2, 4), new Vec2(8, 0), new Vec2(-3, 0) };
        foreach (Vec2 target in targets)
        {
            string result = "못 봄";
            if (CanSee(guard, forward, target, viewCos, viewRange))
            {
                result = "발견";
            }
            Console.WriteLine($"{target}: {result}");
        }
    }
}
```

시야각 90°의 절반은 45°이므로 표에서 cos 45°인 `0.71`을 씁니다. `(8, 0)`은 거리 `8`이 이제 `10` 안이라 발견됩니다. `(4, 1)`은 내적 `0.97`이라 여전히 발견이고, `(2, 4)`는 `0.45`라 시야 밖입니다.

</details>

### 3. 가까울 때만 기습

05-5의 기습에 거리 조건을 더하세요. 등 뒤에 있어도 적과의 거리가 `2`보다 멀면 기습이 아닙니다. 적 `(5, 5)`가 위 `(0, 1)`을 볼 때 공격자 `(5, 4)`, `(5, 1)`, `(6, 4)`를 판정합니다. `IsBehind` 안에 거리 검사를 먼저 넣습니다.

```text
(5, 4)에서 공격: 기습! 피해 20
(5, 1)에서 공격: 피해 10
(6, 4)에서 공격: 기습! 피해 20
```

<details><summary>정답</summary>

```csharp
class Program
{
    static bool IsBehind(Vec2 targetPos, Vec2 targetForward, Vec2 attackerPos)
    {
        if ((attackerPos - targetPos).Length() > 2)
        {
            return false;
        }
        Vec2 toAttacker = (attackerPos - targetPos).Normalized();
        return Vec2.Dot(targetForward, toAttacker) <= -0.5f;
    }

    static void Main()
    {
        Vec2 enemy = new Vec2(5, 5);
        Vec2 enemyForward = new Vec2(0, 1);
        int baseDamage = 10;

        Vec2[] attackers = { new Vec2(5, 4), new Vec2(5, 1), new Vec2(6, 4) };
        foreach (Vec2 attacker in attackers)
        {
            int damage = baseDamage;
            if (IsBehind(enemy, enemyForward, attacker))
            {
                damage = baseDamage * 2;
                Console.WriteLine($"{attacker}에서 공격: 기습! 피해 {damage}");
            }
            else
            {
                Console.WriteLine($"{attacker}에서 공격: 피해 {damage}");
            }
        }
    }
}
```

`(5, 1)`은 정확히 등 뒤지만 거리가 `4`라 평범한 공격입니다. `(6, 4)`는 거리 `1.41`, 등 뒤에서 45° 비켜 있어 내적이 `-0.71`이므로 기습입니다.

</details>

---

[<< 이전 문서](./04-vector2-struct.md) / [다음 문서 >>](./06-angle-sin-cos.md)

[상위 문서로 돌아가기](./README.md)

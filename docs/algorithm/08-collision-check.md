# Chapter 08 점·원·사각형 충돌 판정

## 학습 목표
- 점이 사각형이나 원 안에 있는지 좌표 비교와 거리로 판정할 수 있다.
- 두 원이 겹치는지 제곱 거리로 비교하고, 제곱근을 피하는 이유를 설명할 수 있다.
- 축에 나란한 두 사각형이 겹치는지 가로·세로 구간으로 나눠 판정할 수 있다.
- 판정 메서드를 한 클래스에 모으고, 기대값과 결과를 비교하는 테스트 표로 검사할 수 있다.

## 본문

### 08-1 점과 사각형

게임은 매 순간 "맞았나?", "닿았나?", "눌렀나?"를 묻습니다. 총알이 적에게 맞았는지, 플레이어가 함정을 밟았는지, 마우스로 버튼을 눌렀는지가 모두 같은 질문입니다. 캐릭터의 실제 모양은 복잡하지만, 판정할 때는 **점·원·사각형** 같은 단순한 도형으로 바꿔 계산합니다. 모양이 단순할수록 계산이 빠르고 틀릴 일이 적습니다. 두 도형이 겹치는지 계산하는 일을 **충돌 판정**이라고 합니다.

이 장의 사각형은 기울어지지 않고 변이 x축, y축과 나란합니다. 이런 사각형은 왼쪽 아래 모서리 `(X, Y)`와 가로 길이 `Width`, 세로 길이 `Height` 네 숫자로 정해집니다. 오른쪽 끝은 `X + Width`, 위쪽 끝은 `Y + Height`입니다. Chapter 04의 `Vec2`처럼 `struct Rect`로 묶습니다.

점이 사각형 안에 있으려면 x가 왼쪽 끝과 오른쪽 끝 **사이**, 그리고 y가 아래쪽 끝과 위쪽 끝 **사이**여야 합니다. 네 비교가 모두 참이어야 하므로 `&&`로 잇습니다. 여기서는 경계선에 **딱 닿은 것도 충돌**로 칩니다. 그래서 `<`가 아니라 `<=`를 씁니다.

```text
  y
  3 |    +-----------+  <- Y + Height
    |    |  * (3, 2) |* (6, 3) 모서리, 안
  1 |    +-----------+  <- Y          * (7, 2) 밖
    |          * (4, 0) 밖
  0 +---------------------- x
         2           6
         X       X + Width
```

이 장의 예제는 아래 `Vec2`와 `Rect`를 그대로 쓰고 `class Program`만 바꿉니다. `LengthSquared`는 08-3에서 설명합니다. 아래를 실행해 버튼을 누른 네 자리를 판정해 보세요.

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

    public float LengthSquared()
    {
        return X * X + Y * Y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

struct Rect
{
    public float X;
    public float Y;
    public float Width;
    public float Height;

    public Rect(float x, float y, float width, float height)
    {
        X = x;
        Y = y;
        Width = width;
        Height = height;
    }

    public override string ToString()
    {
        return $"[{X}~{X + Width}, {Y}~{Y + Height}]";
    }
}

class Program
{
    static bool PointInRect(Vec2 p, Rect r)
    {
        return p.X >= r.X && p.X <= r.X + r.Width
            && p.Y >= r.Y && p.Y <= r.Y + r.Height;
    }

    static void Main()
    {
        Rect button = new Rect(2, 1, 4, 2);
        Console.WriteLine($"버튼 범위 {button}");

        Vec2[] clicks = { new Vec2(3, 2), new Vec2(6, 3), new Vec2(7, 2), new Vec2(4, 0) };
        foreach (Vec2 click in clicks)
        {
            Console.WriteLine($"클릭 {click}: {PointInRect(click, button)}");
        }
    }
}
```

**예상 출력**

```text
버튼 범위 [2~6, 1~3]
클릭 (3, 2): True
클릭 (6, 3): True
클릭 (7, 2): False
클릭 (4, 0): False
```

**코드 해석**
- `Rect`의 `ToString`은 가로 범위와 세로 범위를 `[2~6, 1~3]` 모양으로 보여 줍니다. 판정 결과를 눈으로 맞춰 보기 쉽게 하려는 것입니다.
- `PointInRect`의 `return` 문은 너무 길어 두 줄로 나눴습니다. C#은 `;`이 나올 때까지를 한 문장으로 보므로 줄을 바꿔도 됩니다. 첫 줄이 가로 검사, 둘째 줄이 세로 검사입니다.
- `(6, 3)`은 오른쪽 위 모서리에 딱 걸쳤지만 `<=` 덕분에 `True`입니다. `(7, 2)`는 x가, `(4, 0)`은 y가 범위를 벗어나 `False`입니다.

### 08-2 점과 원

폭탄이 터지면 폭발 중심에서 일정 거리 안에 있는 유닛이 피해를 받습니다. 중심에서 같은 거리에 있는 점을 모으면 원이 되므로, 폭발 범위는 원입니다. 점이 원 안에 있는지는 Chapter 04의 거리로 바로 판정합니다. **점과 중심 사이 거리가 반지름 이하**면 원 안입니다.

아래 `Program`으로 바꿔 실행해 반지름 `3`인 폭발에 휘말리는 유닛을 찾아보세요.

```csharp
class Program
{
    static bool PointInCircle(Vec2 p, Vec2 center, float radius)
    {
        return (p - center).Length() <= radius;
    }

    static void Main()
    {
        Vec2 bomb = new Vec2(0, 0);
        float blastRadius = 3;

        Vec2[] units = { new Vec2(1, 2), new Vec2(3, 0), new Vec2(2, 3) };
        foreach (Vec2 unit in units)
        {
            float d = (unit - bomb).Length();
            Console.WriteLine($"유닛 {unit}: 거리 {d:F2}, 폭발에 휘말림 {PointInCircle(unit, bomb, blastRadius)}");
        }
    }
}
```

**예상 출력**

```text
유닛 (1, 2): 거리 2.24, 폭발에 휘말림 True
유닛 (3, 0): 거리 3.00, 폭발에 휘말림 True
유닛 (2, 3): 거리 3.61, 폭발에 휘말림 False
```

**코드 해석**
- `(p - center).Length()`는 중심에서 점까지 거리입니다. Chapter 04의 `Distance`와 같은 계산입니다.
- `(3, 0)`은 거리가 정확히 반지름 `3`이라 경계선 위입니다. 08-1과 같은 약속으로 `<=`를 써서 `True`입니다.
- 사각형 판정은 x와 y를 **따로** 비교했지만, 원 판정은 두 값을 합친 **거리 하나**로 비교합니다. 원은 어느 방향으로든 중심에서 같은 거리까지이기 때문입니다.

### 08-3 원과 원: 제곱 거리로 비교하기

이번에는 둘 다 원입니다. 플레이어를 반지름 `1`인 원, 총알을 반지름 `0.5`인 원으로 봅니다. 두 원은 중심 사이 거리가 **두 반지름의 합 이하**일 때 겹칩니다. 딱 붙어 있을 때 중심 사이 거리가 정확히 `1 + 0.5`이기 때문입니다.

```text
     플레이어 r=1      총알 r=0.5
      .-----.          .-.
     /       \        (   )
    |    +----|---------+  |    중심 거리 <= 1 + 0.5 이면 겹침
     \       /        (   )
      '-----'          '-'
```

그런데 이 판정은 매우 자주 불립니다. Chapter 02에서 적과 총알이 많아지면 짝짓기 검사가 O(n²)로 늘어난다고 했습니다. 총알 100발과 적 50마리면 한 번 그릴 때마다 5000번입니다. `Length()` 안의 `Math.Sqrt`는 곱셈·덧셈보다 계산이 무거운 편이라, 이렇게 많이 부를 때는 피하는 것이 좋습니다.

방법은 양쪽을 **둘 다 제곱해서** 비교하는 것입니다. 거리와 반지름 합은 모두 `0` 이상이라, 제곱해도 크고 작은 관계가 그대로입니다. `2 <= 3`이면 `4 <= 9`입니다. 거리의 제곱은 `X * X + Y * Y`라서 제곱근을 구하기 **직전** 값입니다. 그래서 `Vec2`에 제곱근을 빼고 돌려주는 `LengthSquared()`를 두었습니다.

아래 `Program`으로 바꿔 실행해, 거리로 비교한 결과와 제곱으로 비교한 결과가 같은지 확인해 보세요.

```csharp
class Program
{
    static bool CircleCircle(Vec2 c1, float r1, Vec2 c2, float r2)
    {
        float radiusSum = r1 + r2;
        return (c2 - c1).LengthSquared() <= radiusSum * radiusSum;
    }

    static void Main()
    {
        Vec2 player = new Vec2(0, 0);
        float playerRadius = 1;
        float bulletRadius = 0.5f;

        Vec2[] bullets = { new Vec2(1.5f, 0), new Vec2(1, 1), new Vec2(2, 1) };
        foreach (Vec2 bullet in bullets)
        {
            float dist = (bullet - player).Length();
            float distSq = (bullet - player).LengthSquared();
            float sum = playerRadius + bulletRadius;
            Console.WriteLine($"총알 {bullet}: 거리 {dist:F2} vs {sum}, 제곱 {distSq} vs {sum * sum} -> {CircleCircle(player, playerRadius, bullet, bulletRadius)}");
        }
    }
}
```

**예상 출력**

```text
총알 (1.5, 0): 거리 1.50 vs 1.5, 제곱 2.25 vs 2.25 -> True
총알 (1, 1): 거리 1.41 vs 1.5, 제곱 2 vs 2.25 -> True
총알 (2, 1): 거리 2.24 vs 1.5, 제곱 5 vs 2.25 -> False
```

**코드 해석**
- `CircleCircle`은 `Math.Sqrt`를 한 번도 부르지 않습니다. 거리의 제곱과 반지름 합의 제곱을 비교합니다.
- 세 줄 모두 "거리 vs 합"과 "제곱 vs 합의 제곱"의 크고 작음이 같습니다. `(1, 1)`은 거리 `1.41 <= 1.5`, 제곱 `2 <= 2.25`로 둘 다 겹침입니다.
- `(1.5, 0)`은 두 원이 딱 붙은 경우입니다. 경계 포함 약속대로 `True`입니다.
- 실수 반지름 합을 제곱하는 것을 잊고 `<= radiusSum`으로 쓰면 틀립니다. **양쪽을 모두** 제곱해야 합니다.

08-2의 점-원 판정도 같은 방법으로 바꿀 수 있습니다. 점은 반지름이 `0`인 원이라고 생각하면 `(p - center).LengthSquared() <= radius * radius`입니다. 08-5의 모음에서는 이 모양을 씁니다.

### 08-4 사각형과 사각형

벽과 플레이어처럼 둘 다 사각형인 경우입니다. 축에 나란한 사각형을 영어 첫 글자를 따 **AABB**라고 부르고, 게임에서 가장 많이 쓰는 충돌 상자입니다. 두 사각형이 겹치는 조건은 한 번에 생각하면 복잡하니, **가로와 세로를 따로** 생각합니다.

먼저 가로만 봅니다. 사각형 A의 가로 범위가 `0~2`, B가 `1~3`이면 겹칩니다. `3~4`면 안 겹칩니다. 두 구간이 겹치려면 **A가 B의 끝보다 먼저 시작하고, B도 A의 끝보다 먼저 시작해야** 합니다. 식으로 쓰면 `A.왼쪽 <= B.오른쪽 && B.왼쪽 <= A.오른쪽`입니다.

```text
  겹침:     A  [0=======2]
            B       [1=======3]

  안 겹침:  A  [0=======2]
            B                [3===4]
                    A.오른쪽 2 < B.왼쪽 3
```

세로도 똑같이 검사합니다. 두 사각형은 **가로도 겹치고 세로도 겹칠 때만** 겹칩니다. 가로는 겹치지만 하나가 위에 멀리 떨어져 있으면 안 겹친 것입니다.

아래 `Program`으로 바꿔 실행해 플레이어 상자와 다섯 상자의 겹침을 판정해 보세요.

```csharp
class Program
{
    static bool RectRect(Rect a, Rect b)
    {
        return a.X <= b.X + b.Width && b.X <= a.X + a.Width
            && a.Y <= b.Y + b.Height && b.Y <= a.Y + a.Height;
    }

    static void Main()
    {
        Rect player = new Rect(0, 0, 2, 2);
        Rect[] boxes =
        {
            new Rect(1, 1, 2, 2),
            new Rect(2, 0, 1, 1),
            new Rect(3, 0, 1, 1),
            new Rect(0, 3, 2, 1),
            new Rect(-1, -1, 4, 4)
        };

        Console.WriteLine($"플레이어 {player}");
        foreach (Rect box in boxes)
        {
            Console.WriteLine($"상자 {box}: {RectRect(player, box)}");
        }
    }
}
```

**예상 출력**

```text
플레이어 [0~2, 0~2]
상자 [1~3, 1~3]: True
상자 [2~3, 0~1]: True
상자 [3~4, 0~1]: False
상자 [0~2, 3~4]: False
상자 [-1~3, -1~3]: True
```

**코드 해석**
- 첫 줄이 가로 구간 검사, 둘째 줄이 세로 구간 검사입니다. 네 비교가 모두 참이어야 `True`입니다.
- `[2~3, 0~1]`은 플레이어의 오른쪽 변 `2`에 딱 붙었습니다. 경계 포함이라 겹침입니다.
- `[0~2, 3~4]`는 가로는 똑같이 겹치지만 세로가 `0~2`와 `3~4`로 떨어져 있어 `False`입니다.
- `[-1~3, -1~3]`처럼 한 사각형이 다른 사각형을 통째로 감싸도 네 비교가 모두 참이라 겹침으로 나옵니다.

### 08-5 판정 메서드 모음과 테스트 표

지금까지 만든 네 판정은 게임 곳곳에서 쓰입니다. 매번 `Program`에 다시 적지 않도록 C# 과정 Chapter 11의 유틸 클래스처럼 정적 클래스 **`Collision`**에 `static` 메서드로 모읍니다. `Collision.CircleCircle(…)`처럼 클래스 이름으로 부릅니다.

판정 코드는 경계선 하나만 틀려도 "가끔 총알이 뚫고 지나가는" 찾기 힘든 버그가 됩니다. 그래서 **답을 미리 아는 경우**를 여러 개 만들어 두고 한꺼번에 돌려 봅니다. 경우마다 "이래야 한다"는 **기대값**과 실제 **결과**를 나란히 찍어 같으면 통과입니다. 이렇게 코드가 맞는지 확인하려고 돌리는 코드를 **테스트**라고 합니다. 안, 경계, 밖 세 가지를 도형마다 하나씩 넣는 것이 기본입니다.

아래 `Collision` 클래스를 `Rect` 아래에 추가하고 `Program`을 바꿔 실행해 보세요.

```csharp
static class Collision
{
    public static bool PointInRect(Vec2 p, Rect r)
    {
        return p.X >= r.X && p.X <= r.X + r.Width
            && p.Y >= r.Y && p.Y <= r.Y + r.Height;
    }

    public static bool PointInCircle(Vec2 p, Vec2 center, float radius)
    {
        return (p - center).LengthSquared() <= radius * radius;
    }

    public static bool CircleCircle(Vec2 c1, float r1, Vec2 c2, float r2)
    {
        float radiusSum = r1 + r2;
        return (c2 - c1).LengthSquared() <= radiusSum * radiusSum;
    }

    public static bool RectRect(Rect a, Rect b)
    {
        return a.X <= b.X + b.Width && b.X <= a.X + a.Width
            && a.Y <= b.Y + b.Height && b.Y <= a.Y + a.Height;
    }
}

class Program
{
    static int total = 0;
    static int passed = 0;

    static void Check(string name, bool expected, bool actual)
    {
        total++;
        string mark = "실패";
        if (expected == actual)
        {
            passed++;
            mark = "통과";
        }
        Console.WriteLine($"{name}: 기대 {expected}, 결과 {actual} -> {mark}");
    }

    static void Main()
    {
        Rect box = new Rect(0, 0, 4, 2);
        Vec2 center = new Vec2(0, 0);

        Check("점-사각형 안", true, Collision.PointInRect(new Vec2(1, 1), box));
        Check("점-사각형 모서리", true, Collision.PointInRect(new Vec2(4, 2), box));
        Check("점-사각형 밖", false, Collision.PointInRect(new Vec2(5, 1), box));
        Check("점-원 안", true, Collision.PointInCircle(new Vec2(1, 1), center, 2));
        Check("점-원 경계", true, Collision.PointInCircle(new Vec2(0, 2), center, 2));
        Check("점-원 밖", false, Collision.PointInCircle(new Vec2(2, 2), center, 2));
        Check("원-원 겹침", true, Collision.CircleCircle(center, 1, new Vec2(1, 1), 1));
        Check("원-원 닿음", true, Collision.CircleCircle(center, 1, new Vec2(2, 0), 1));
        Check("원-원 떨어짐", false, Collision.CircleCircle(center, 1, new Vec2(3, 0), 1));
        Check("사각형 겹침", true, Collision.RectRect(box, new Rect(3, 1, 2, 2)));
        Check("사각형 닿음", true, Collision.RectRect(box, new Rect(4, 0, 1, 1)));
        Check("사각형 떨어짐", false, Collision.RectRect(box, new Rect(0, 3, 1, 1)));

        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}
```

**예상 출력**

```text
점-사각형 안: 기대 True, 결과 True -> 통과
점-사각형 모서리: 기대 True, 결과 True -> 통과
점-사각형 밖: 기대 False, 결과 False -> 통과
점-원 안: 기대 True, 결과 True -> 통과
점-원 경계: 기대 True, 결과 True -> 통과
점-원 밖: 기대 False, 결과 False -> 통과
원-원 겹침: 기대 True, 결과 True -> 통과
원-원 닿음: 기대 True, 결과 True -> 통과
원-원 떨어짐: 기대 False, 결과 False -> 통과
사각형 겹침: 기대 True, 결과 True -> 통과
사각형 닿음: 기대 True, 결과 True -> 통과
사각형 떨어짐: 기대 False, 결과 False -> 통과
12개 중 12개 통과
```

**코드 해석**
- `Collision`은 `static class`로 선언해 필드 없이 `public static` 메서드만 가진 유틸 클래스입니다. 객체를 만들지 않고 `Collision.RectRect(…)`로 부릅니다.
- `PointInCircle`은 08-3에서 말한 대로 제곱 거리 비교로 바꿨습니다. 테스트가 모두 통과하므로 바꾼 뒤에도 결과가 같다는 것을 확인할 수 있습니다.
- `Check`는 테스트 한 줄을 찍고 `static` 필드 `total`, `passed`로 개수를 셉니다. 마지막 줄의 두 숫자가 다르면 어딘가 틀린 것입니다.
- 시험 삼아 `RectRect`의 `b.X <= a.X + a.Width`에서 `<=`를 `<`로 바꿔 실행해 보세요. "사각형 닿음"이 `실패`로 바뀝니다. 코드를 고칠 때마다 이 표를 다시 돌리면 실수를 바로 알아챌 수 있습니다.

| 판정 | 비교하는 것 | 식 | 쓰는 곳 |
|---|---|---|---|
| 점-사각형 | x 범위, y 범위 | `X <= p.X <= X + Width`, y도 같이 | 버튼 클릭, 구역 진입 |
| 점-원 | 거리의 제곱 | `(p - c)² <= r²` | 폭발 범위, 아이템 줍기 반경 |
| 원-원 | 거리의 제곱 | `(c2 - c1)² <= (r1 + r2)²` | 총알과 캐릭터, 구슬끼리 |
| 사각형-사각형 | 가로 구간, 세로 구간 | 각 축에서 `A시작 <= B끝 && B시작 <= A끝` | 벽, 발판, 상자 |

> **Unity에서는** 이 판정들을 물리 엔진이 대신 해 줍니다. 원은 `CircleCollider2D`나 `SphereCollider`, 사각형은 `BoxCollider2D`나 `BoxCollider`를 붙이면 겹칠 때 `OnTriggerEnter2D` 같은 메서드가 불립니다. 직접 계산할 때 쓰는 도구도 있습니다. `Rect.Contains(점)`은 08-1과 비슷하지만 오른쪽과 위쪽 경계는 `<`로 비교해 그 경계 위의 점은 안으로 치지 않습니다. `Bounds.Intersects`는 08-4처럼 경계에 닿아도 겹친다고 봅니다. 그리고 `Vector2`의 `sqrMagnitude`가 이 장의 `LengthSquared`입니다. 콜라이더를 쓰더라도 "경계에 닿으면 충돌인가", "제곱으로 비교하면 왜 빠른가"를 알고 있어야 판정이 이상할 때 원인을 찾을 수 있습니다.

네 판정은 모두 기울지 않은 도형과 한 순간의 위치만 봅니다. 회전한 사각형이나, 너무 빨라서 한 번 움직일 때 벽을 건너뛰는 총알은 이 판정으로 잡지 못합니다.

## 연습문제

### 1. 안전 구역 판정

화면 가운데 `(0, 0)`에 반지름 `5`인 안전 구역이 있습니다. 플레이어 `(3, 4)`, `(4, 4)`, `(-5, 0)`이 안전 구역 안인지 출력하세요. 입력은 없습니다. `Collision.PointInCircle`을 쓰고, `Math.Sqrt`를 부르지 않습니다.

```text
(3, 4): 안전
(4, 4): 위험
(-5, 0): 안전
```

<details><summary>정답</summary>

08-5의 `Vec2`, `Rect`, `Collision`을 그대로 두고 `Program`만 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        Vec2 center = new Vec2(0, 0);
        float radius = 5;

        Vec2[] players = { new Vec2(3, 4), new Vec2(4, 4), new Vec2(-5, 0) };
        foreach (Vec2 player in players)
        {
            string state = "위험";
            if (Collision.PointInCircle(player, center, radius))
            {
                state = "안전";
            }
            Console.WriteLine($"{player}: {state}");
        }
    }
}
```

`PointInCircle`은 제곱 거리로 비교하므로 `Math.Sqrt`를 부르지 않습니다. `(3, 4)`는 거리 제곱 `25 <= 25`라 경계 포함으로 안전, `(4, 4)`는 `32 > 25`라 위험입니다.

</details>

### 2. 벽에 막히는 상자

플레이어 상자 `Rect(0, 0, 1, 2)`가 오른쪽으로 `0.5`씩 6번 움직입니다. 벽 `Rect(2.5f, 0, 1, 3)`과 처음 겹치는 순간 `벽에 막힘`을 출력하고 반복을 끝내세요. 움직일 때마다 상자의 X를 출력합니다. 입력은 없습니다. 움직인 **뒤** `Collision.RectRect`로 검사하고, 겹치면 X를 출력하지 않고 `break`합니다.

```text
X=0.5
X=1
벽에 막힘
```

<details><summary>정답</summary>

```csharp
class Program
{
    static void Main()
    {
        Rect player = new Rect(0, 0, 1, 2);
        Rect wall = new Rect(2.5f, 0, 1, 3);

        for (int i = 0; i < 6; i++)
        {
            player.X += 0.5f;
            if (Collision.RectRect(player, wall))
            {
                Console.WriteLine("벽에 막힘");
                break;
            }
            Console.WriteLine($"X={player.X}");
        }
    }
}
```

X가 `1.5`가 되면 상자 오른쪽 끝 `2.5`가 벽 왼쪽 `2.5`에 딱 닿습니다. 경계 포함 약속이라 그 순간 겹침이 되어 `벽에 막힘`이 찍힙니다.

</details>

### 3. 테스트 표에 원-원 경우 추가

08-5의 테스트 표에 `원-원` 경우를 두 개 더 추가하세요. 하나는 반지름이 다른 두 원 `(0, 0) r=2`와 `(3, 0) r=1`이 딱 닿는 경우, 다른 하나는 작은 원 `(0.5f, 0) r=0.5f`가 큰 원 `(0, 0) r=3` 안에 통째로 들어 있는 경우입니다. 입력은 없습니다. 두 경우의 기대값을 먼저 손으로 정하고 `Check`로 추가합니다. 출력의 마지막 줄은 아래와 같습니다.

```text
14개 중 14개 통과
```

<details><summary>정답</summary>

08-5 `Main`의 `"사각형 떨어짐"` 줄 아래에 두 줄을 추가합니다.

```csharp
        Check("원-원 다른 반지름 닿음", true, Collision.CircleCircle(center, 2, new Vec2(3, 0), 1));
        Check("원-원 안에 들어감", true, Collision.CircleCircle(center, 3, new Vec2(0.5f, 0), 0.5f));
```

둘 다 기대값은 `true`입니다. 첫째는 중심 거리 `3`이 반지름 합 `2 + 1`과 같아 닿음입니다. 둘째는 거리 제곱 `0.25`가 `3.5²`인 `12.25` 이하라 겹침입니다. 원-원 판정은 한 원이 다른 원 안에 통째로 들어 있어도 겹침으로 봅니다.

</details>

---

[<< 이전 문서](./07-lerp-easing.md) / [다음 문서 >>](./09-weighted-random-shuffle.md)

[상위 문서로 돌아가기](./README.md)

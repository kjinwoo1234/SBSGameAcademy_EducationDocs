# Chapter 31 어트리뷰트

## 학습 목표
- 어트리뷰트가 코드에 붙이는 **설명표**이고, 컴파일러·도구·프로그램이 그것을 읽어 동작을 바꾼다는 것을 설명할 수 있다.
- `[Obsolete]`처럼 이미 있는 어트리뷰트를 인자와 함께 붙일 수 있다.
- 어트리뷰트 클래스를 직접 만들고 리플렉션으로 읽어, Unity Inspector가 `[Header]`, `[Range]`를 다루는 원리를 설명할 수 있다.

## 본문

### 31-1 어트리뷰트란

**어트리뷰트**(Attribute)는 클래스·필드·메서드 바로 위나 앞에 `[이름]` 모양으로 붙이는 **설명표**입니다. 어트리뷰트 자체는 코드의 실행 순서를 바꾸지 않습니다. 대신 **컴파일러**, **Unity 에디터 같은 도구**, 또는 **실행 중인 프로그램**이 그 설명표를 읽고 다르게 행동합니다.

가장 쉬운 예는 **`[Obsolete]`**입니다. "이 메서드는 이제 쓰지 마세요"라는 표시입니다. 이 표시가 붙은 메서드를 부르면 컴파일러가 **경고**를 띄웁니다. 아래를 Visual Studio에 붙여 넣고, `OldAttack()` 호출 줄에 초록 물결선과 경고(CS0618)가 뜨는지 확인한 뒤 실행해 보세요.

```csharp
using System;

class Program
{
    [Obsolete("Attack(int damage)를 쓰세요")]
    static void OldAttack()
    {
        Console.WriteLine("예전 공격");
    }

    static void Attack(int damage)
    {
        Console.WriteLine($"공격: {damage}");
    }

    static void Main()
    {
        OldAttack();
        Attack(10);
    }
}
```

**예상 출력**

```text
예전 공격
공격: 10
```

**코드 해석**
- `[Obsolete("...")]`는 바로 아래 메서드 `OldAttack`에 붙습니다.
- 실행 결과는 어트리뷰트가 없을 때와 같습니다. 달라진 것은 **오류 목록 창의 경고**뿐입니다.
- 괄호 안 문자열은 경고 메시지에 함께 나옵니다. 팀원에게 "대신 무엇을 쓰라"고 알려 주는 용도입니다.

### 31-2 인자와 여러 개 붙이기

어트리뷰트도 생성자처럼 **인자**를 받습니다. 순서대로 넘기는 인자와, `이름 = 값`으로 넘기는 **이름 있는 인자**가 있습니다. 여러 어트리뷰트를 한 대상에 붙일 때는 줄을 나눠 쓰거나, 한 괄호 안에 쉼표로 이어 씁니다. 두 방법은 뜻이 같습니다.

```csharp
[Obsolete("쓰지 마세요", true)]   // 두 번째 인자 true: 경고가 아니라 컴파일 오류로 막음
static void VeryOldAttack() { }

// Label, Limit은 31-3에서 직접 만들 어트리뷰트입니다
[Label("이동 속도")]
[Limit(0, 10)]
public float MoveSpeed;            // 줄을 나눠 두 개

[Label("점프 높이"), Limit(0, 5)]
public float JumpHeight;           // 쉼표로 이어 두 개
```

| 쓰는 모양 | 뜻 |
|---|---|
| `[Obsolete]` | 인자 없이 붙임 |
| `[Obsolete("메시지", true)]` | 순서대로 인자 두 개 |
| `[AttributeUsage(AttributeTargets.Field, AllowMultiple = false)]` | 순서 인자 + 이름 있는 인자 |
| `[A, B]` 또는 줄을 나눈 `[A]` `[B]` | 여러 개 붙이기 |

어트리뷰트 클래스의 실제 이름은 `ObsoleteAttribute`처럼 **`Attribute`로 끝납니다.** 붙일 때는 끝의 `Attribute`를 생략해 `[Obsolete]`로 씁니다. Unity의 `[Header]`도 실제 클래스 이름은 `HeaderAttribute`입니다.

### 31-3 직접 만들고 읽기

어트리뷰트는 **`Attribute`를 상속한 클래스**입니다. 직접 만들 수 있고, 붙인 어트리뷰트는 **리플렉션**으로 읽습니다. **리플렉션**(Reflection)은 실행 중에 "이 클래스에 어떤 필드가 있고, 각 필드에 무엇이 붙어 있나"를 조사하는 기능입니다. `typeof(클래스).GetFields()`로 `public` 필드 목록을 얻고, 필드마다 `GetCustomAttribute<어트리뷰트>()`로 붙은 어트리뷰트를 꺼냅니다. 없으면 `null`입니다.

아래는 이름표(`Label`)와 허용 범위(`Limit`) 어트리뷰트를 만들고, 설정 클래스의 필드를 읽어 "작은 Inspector"처럼 출력하는 예입니다. 실행해 범위를 벗어난 값에 안내가 붙는지, 어트리뷰트가 없는 `Secret`은 출력되지 않는지 확인해 보세요.

```csharp
using System;
using System.Reflection;

[AttributeUsage(AttributeTargets.Field)]
class LabelAttribute : Attribute
{
    public string Text { get; }

    public LabelAttribute(string text)
    {
        Text = text;
    }
}

[AttributeUsage(AttributeTargets.Field)]
class LimitAttribute : Attribute
{
    public float Min { get; }
    public float Max { get; }

    public LimitAttribute(float min, float max)
    {
        Min = min;
        Max = max;
    }
}

class PlayerSettings
{
    [Label("이동 속도")]
    [Limit(0, 10)]
    public float MoveSpeed = 12;

    [Label("점프 높이"), Limit(0, 5)]
    public float JumpHeight = 2.5f;

    public float Secret = 99;
}

class Program
{
    static void Main()
    {
        PlayerSettings settings = new PlayerSettings();

        foreach (FieldInfo field in typeof(PlayerSettings).GetFields())
        {
            LabelAttribute label = field.GetCustomAttribute<LabelAttribute>();
            if (label == null)
            {
                continue;
            }

            float value = (float)field.GetValue(settings);
            Console.Write($"{label.Text}: {value}");

            LimitAttribute limit = field.GetCustomAttribute<LimitAttribute>();
            if (limit != null && (value < limit.Min || value > limit.Max))
            {
                Console.Write($"  (범위 {limit.Min}~{limit.Max} 벗어남)");
            }

            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
이동 속도: 12  (범위 0~10 벗어남)
점프 높이: 2.5
```

**코드 해석**
- `class LabelAttribute : Attribute`가 어트리뷰트 정의입니다. 생성자 매개변수가 곧 `[Label("이동 속도")]`의 인자입니다.
- `[AttributeUsage(AttributeTargets.Field)]`는 "이 어트리뷰트는 필드에만 붙일 수 있다"는 규칙입니다. 메서드에 붙이면 컴파일 오류가 납니다. 어트리뷰트에 붙이는 어트리뷰트입니다.
- `typeof(PlayerSettings).GetFields()`는 `public` 필드 정보(`FieldInfo`)를 배열로 돌려줍니다. 보통 선언 순서대로 나옵니다.
- `field.GetValue(settings)`는 `settings` 객체에서 그 필드의 값을 `object`로 꺼냅니다. 그래서 `(float)`로 캐스팅합니다.
- `PlayerSettings` 자신은 `Label`이나 `Limit`이 무엇인지 모릅니다. **읽는 쪽**(`Main`)이 어트리뷰트를 보고 출력 방식을 정했습니다.

이 "읽는 쪽이 동작을 정한다"가 어트리뷰트의 핵심입니다. Unity 에디터는 바로 이 방식으로 스크립트의 필드를 읽고 Inspector 화면을 그립니다.

### 31-4 Unity에서 만날 어트리뷰트

Unity 과정에서는 어트리뷰트를 직접 만들기보다 **Unity가 만든 것을 붙이는** 일이 대부분입니다. 아래 표를 미리 읽어 두면 2D 과정 코드의 `[...]` 줄이 낯설지 않습니다.

| 어트리뷰트 | 붙이는 곳 | Unity가 하는 일 | 처음 나오는 곳(2D) |
|---|---|---|---|
| `[SerializeField]` | `private` 필드 | `private`이어도 Inspector에 보여 주고 값을 저장 | Chapter 03 |
| `[Header("제목")]` | 필드 | Inspector에 굵은 소제목 표시 | Chapter 08 |
| `[Tooltip("설명")]` | 필드 | 마우스를 올리면 설명 표시 | Chapter 10 |
| `[Range(0f, 1f)]` | 숫자 필드 | 범위가 정해진 슬라이더로 표시 | Chapter 18 |
| `[Min(0f)]` | 숫자 필드 | 그 값보다 작게 입력하지 못하게 막음 | Chapter 10 |
| `[RequireComponent(typeof(X))]` | 클래스 | 이 컴포넌트를 붙이면 `X`도 반드시 함께 붙임 | Chapter 06 |
| `[CreateAssetMenu(...)]` | `ScriptableObject` 클래스 | Project 창 Create 메뉴에 항목 추가 | Chapter 10 |
| `[System.Serializable]` | 일반 클래스·`struct` | 그 타입의 필드를 Inspector에 펼쳐서 표시 | 필요할 때 |

Unity 스크립트에서는 이렇게 생깁니다. 아직 실행할 수는 없으니 **읽기만** 해 보세요.

```csharp
using UnityEngine;

[RequireComponent(typeof(Rigidbody2D))]
public class PlayerMover : MonoBehaviour
{
    [Header("Run")]
    [Tooltip("초당 이동 거리")]
    [SerializeField, Min(0f)] float moveSpeed = 5f;

    [Header("Jump")]
    [SerializeField, Range(0f, 20f)] float jumpPower = 8f;
}
```

- 클래스 위 `[RequireComponent]` 덕분에 이 스크립트를 붙이면 `Rigidbody2D`가 자동으로 붙습니다.
- `moveSpeed`는 `private`(접근 제한자 생략)이지만 `[SerializeField]`가 있어 Inspector에 보입니다. `Min(0f)` 때문에 음수는 입력되지 않습니다.
- `jumpPower`는 0~20 슬라이더로 보입니다.
- 이 어트리뷰트들은 **에디터 화면**을 바꿀 뿐입니다. 코드에서 `moveSpeed = -3f;`라고 직접 넣으면 `[Min]`이 막지 않습니다.

이 장에서는 어트리뷰트 붙이기·직접 만들기·리플렉션으로 읽기까지입니다. 리플렉션으로 메서드를 호출하거나 타입을 동적으로 만드는 내용은 다루지 않습니다.

### 연습문제

**문제 1**
- 문제: `static int CalcDamage(int atk)` 메서드에 `[Obsolete]`를 붙이고, `Main`에서 호출해 경고 메시지에 내가 쓴 문구가 나오는지 확인하세요. 그다음 두 번째 인자를 `true`로 바꾸면 어떻게 되는지 적으세요.
- 입력: 없음
- 출력: `CalcDamage(5)`가 `10`을 돌려준다면 `10` (두 번째 인자 `true`일 때는 실행되지 않음)
- 조건: 경고 문구에 대신 쓸 메서드 이름을 넣을 것

**문제 2**
- 문제: 31-3 예제에 `DescAttribute`(설명 문자열 하나)를 추가로 만들어 `MoveSpeed`에 `[Desc("초당 이동 거리")]`를 붙이고, 출력 줄 끝에 설명을 함께 출력하세요.
- 입력: 없음
- 출력:
  ```text
  이동 속도: 12  (범위 0~10 벗어남)  - 초당 이동 거리
  점프 높이: 2.5
  ```
- 조건: `GetCustomAttribute<DescAttribute>()`가 `null`이 아닐 때만 설명 출력

**문제 3**
- 문제: 아래 Unity 코드를 읽고, Inspector에 무엇이 어떻게 보일지 세 줄로 설명하세요.
  ```csharp
  public class Enemy : MonoBehaviour
  {
      [Header("Stats")]
      [SerializeField, Min(1)] int maxHp = 30;
      [SerializeField, Range(0f, 1f)] float blockChance = 0.2f;
      int currentHp;
  }
  ```
- 입력: 없음
- 출력: 설명 세 줄
- 조건: `currentHp`가 보이는지도 이유와 함께 적을 것

### 정답 포인트

- 문제 1: `[Obsolete("NewCalcDamage를 쓰세요")]`면 경고(CS0618)만 나고 실행된다. `[Obsolete("...", true)]`면 컴파일 오류(CS0619)가 나서 실행 자체가 안 된다
- 문제 2: `class DescAttribute : Attribute { public string Text { get; } ... }`를 만들고, 범위 검사 뒤 `Console.WriteLine()` 전에 `Desc`를 꺼내 `Console.Write($"  - {desc.Text}")`
- 문제 3: `Stats` 소제목 아래 `Max Hp` 칸(1보다 작게 입력 불가), `Block Chance` 0~1 슬라이더가 보인다. `currentHp`는 `private`이고 `[SerializeField]`가 없어서 보이지 않는다
- 공통: 어트리뷰트는 설명표이고, 그것을 **읽는 쪽**(컴파일러, Unity 에디터, 내 코드)이 동작을 정한다

---

[상위 문서로 돌아가기](./README.md)

# Chapter 31 어트리뷰트

## 학습 목표

- 어트리뷰트가 코드에 붙이는 설명표이고, 그것을 읽는 쪽이 동작을 정한다는 것을 설명할 수 있다.
- `[Obsolete]`처럼 이미 있는 어트리뷰트를 인자와 함께 붙이고, 그 결과로 나오는 경고와 오류를 읽을 수 있다.
- 순서대로 넘기는 인자와 `이름 = 값`으로 넘기는 인자를 구분할 수 있다.
- `Attribute`를 상속해 어트리뷰트 클래스를 직접 만들고, `[AttributeUsage]`로 붙일 수 있는 대상을 제한할 수 있다.
- 리플렉션으로 클래스의 필드 목록, 필드 타입, 필드 값을 읽고 바꿀 수 있다.
- 리플렉션으로 필드에 붙은 어트리뷰트를 읽어 출력 방식과 값 검사를 정할 수 있다.
- Unity 스크립트에 나오는 어트리뷰트를 읽고 Unity 에디터가 무엇을 하는지 설명할 수 있다.

## 본문

### 31-1 어트리뷰트란

**어트리뷰트**(attribute)는 클래스, 필드, 메서드 같은 코드 요소 바로 위에 `[이름]` 모양으로 붙이는 **설명표**입니다. 우리말로는 **특성**이라고도 옮기며, Visual Studio의 오류 메시지도 이 말을 씁니다.

어트리뷰트는 스스로 실행되지 않습니다. 붙여 두기만 하면 아무 일도 일어나지 않고, 누군가 그 설명표를 **읽을 때** 비로소 의미가 생깁니다. 읽는 쪽은 셋 중 하나입니다.

```text
 코드                              읽는 쪽
┌──────────────────────┐
│ [Serializable]       │ ← 설명표 ──▶ 컴파일러      : 빌드할 때 읽고 경고나 오류를 낸다
│ class Player         │          ──▶ 도구         : Unity 에디터가 읽고 Inspector를 그린다
│ {                    │          ──▶ 내 프로그램   : 실행 중에 읽고 출력이나 검사를 바꾼다
│     ...              │
│ }                    │
└──────────────────────┘
```

옷에 붙은 세탁 표시와 비슷합니다. "찬물 세탁"이라는 표시가 붙어 있어도 옷이 스스로 무엇을 하지는 않습니다. 세탁하는 사람이 표시를 읽고 물 온도를 정합니다.

C#에 미리 들어 있는 어트리뷰트 `[Serializable]`을 `Player` 클래스에 붙여 봅니다. 이 표시는 "이 클래스의 객체는 파일 같은 곳에 저장할 수 있다"는 뜻으로, 저장 기능을 가진 도구가 읽습니다.

```csharp
using System;

[Serializable]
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
        Player player = new Player("Jinwoo", 100);
        Console.WriteLine($"{player.Name} HP {player.Hp}");
    }
}
```

**실행 결과**

```text
Jinwoo HP 100
```

- `[Serializable]`은 바로 아래의 `class Player`에 붙습니다. 대괄호 `[ ]` 안에 어트리뷰트 이름을 씁니다.
- 실행 결과는 `[Serializable]` 줄을 지우고 실행해도 똑같습니다. 이 프로그램 안에는 이 설명표를 읽는 코드가 없기 때문입니다.
- 같은 표시라도 그것을 읽는 도구 안에서는 의미가 생깁니다. Unity 에디터는 `[Serializable]`이 붙은 클래스를 보고 그 필드를 Inspector 창에 펼쳐서 보여 줍니다.

### 31-2 `[Obsolete]`

이번에는 **컴파일러**가 읽는 어트리뷰트입니다. `[Obsolete]`는 "이 메서드는 이제 쓰지 마세요"라는 표시입니다. 게임을 고치다 보면 예전 메서드를 새 메서드로 바꾸는 일이 생깁니다. 예전 메서드를 바로 지우면 그것을 부르던 코드가 모두 빌드 오류가 나므로, 먼저 `[Obsolete]`를 붙여 "곧 없어질 메서드"라고 알려 둡니다.

괄호 안에는 대신 쓸 방법을 적은 문자열을 넣습니다. 그러면 컴파일러가 그 메서드를 부르는 줄마다 경고를 내면서 이 문장을 함께 보여 줍니다.

```csharp
using System;

class Program
{
    [Obsolete("Attack(int damage)를 쓰세요")]
    static void OldAttack()
    {
        Console.WriteLine("예전 공격: 10");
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

**빌드 경고**

```text
Program.cs(18,9): warning CS0618: 'Program.OldAttack()'은(는) 사용되지 않습니다. 'Attack(int damage)를 쓰세요'
```

**실행 결과**

```text
예전 공격: 10
공격: 10
```

- `[Obsolete(...)]`는 바로 아래 메서드 `OldAttack`에 붙습니다.
- 경고는 `OldAttack`을 **정의한 줄**이 아니라 **부른 줄**인 18번째 줄에 나옵니다. 정의는 그대로 두어도 되고, 부르는 쪽을 고치라는 뜻입니다.
- 경고 끝의 `'Attack(int damage)를 쓰세요'`는 괄호 안에 적은 문자열 그대로입니다. 같은 프로젝트를 쓰는 팀원에게 "대신 무엇을 쓰라"고 알려 주는 용도입니다.
- 경고이므로 빌드는 성공하고 실행 결과도 어트리뷰트가 없을 때와 같습니다. 바뀐 것은 컴파일러가 보여 주는 경고뿐입니다.

Visual Studio에서는 `OldAttack();` 호출에 초록 물결선이 그어지고, 오류 목록 창의 경고 목록에 CS0618 줄이 생깁니다. 물결선에 마우스를 올려도 같은 문장이 보입니다.

### 31-3 인자 넘기기

어트리뷰트에는 메서드를 부를 때처럼 괄호 안에 **인자**를 넘길 수 있습니다. `[Obsolete]`는 두 번째 인자로 `bool` 값을 받습니다. `true`를 넘기면 경고가 아니라 **빌드 오류**가 되어, 그 메서드를 부르는 코드는 아예 빌드되지 않습니다. 메서드를 완전히 지우기 직전 단계에서 씁니다.

31-2의 프로그램에서 어트리뷰트 줄만 바꿉니다.

```csharp
using System;

class Program
{
    [Obsolete("Attack(int damage)를 쓰세요", true)]
    static void OldAttack()
    {
        Console.WriteLine("예전 공격: 10");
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

**빌드 오류**

```text
Program.cs(18,9): error CS0619: 'Program.OldAttack()'은(는) 사용되지 않습니다. 'Attack(int damage)를 쓰세요'
```

- 같은 18번째 줄이지만 이번에는 `warning CS0618`이 아니라 `error CS0619`입니다. 빌드가 실패하므로 프로그램이 실행되지 않습니다.
- `OldAttack();` 줄을 `Attack(10);`으로 바꾸면 다시 빌드됩니다.

괄호 안의 인자는 두 가지 방식으로 넘깁니다.

- **위치 인자**: `"메시지"`, `true`처럼 값만 순서대로 적습니다. 어트리뷰트 클래스의 생성자에 순서대로 들어갑니다. 생성자 매개변수와 같다고 보면 됩니다.
- **이름 있는 인자**: `이름 = 값`처럼 이름과 값을 함께 적습니다. 어트리뷰트 클래스의 프로퍼티에 값을 넣습니다. 위치 인자 뒤에 적고, 필요한 것만 골라 적습니다.

`[Obsolete]`에는 경고 번호를 바꾸는 `DiagnosticId`라는 프로퍼티가 있습니다. 31-2의 프로그램에서 어트리뷰트 줄을 아래처럼 바꾸고 빌드하면, 경고 번호가 CS0618 대신 내가 정한 번호로 바뀝니다. 실행 결과는 31-2와 같습니다.

```csharp
[Obsolete("Attack(int damage)를 쓰세요", DiagnosticId = "GAME001")]
```

```text
Program.cs(18,9): warning GAME001: 'Program.OldAttack()'은(는) 사용되지 않습니다. 'Attack(int damage)를 쓰세요'
```

Chapter 08의 명명된 인자는 `이름: 값`처럼 콜론을 쓰고 매개변수에 값을 넣었습니다. 어트리뷰트의 이름 있는 인자는 `=`를 쓰고 프로퍼티에 값을 넣는다는 점이 다릅니다.

| 쓰는 모양 | 뜻 |
|---|---|
| `[Obsolete]` | 인자 없이 붙임 |
| `[Obsolete("메시지")]` | 위치 인자 하나 |
| `[Obsolete("메시지", true)]` | 위치 인자 둘, 경고 대신 오류 |
| `[Obsolete("메시지", DiagnosticId = "GAME001")]` | 위치 인자 하나와 이름 있는 인자 하나 |

### 31-4 붙이는 자리와 여러 개 붙이기

어트리뷰트는 클래스, 메서드, 필드, 프로퍼티 앞에 붙일 수 있습니다. 붙이는 위치는 늘 그 선언 바로 위입니다. 한 대상에 어트리뷰트를 여러 개 붙일 때는 두 가지로 씁니다.

```text
[Serializable]                         [Serializable, Obsolete("...")]
[Obsolete("...")]                      class OlderPlayer
class OldPlayer
   줄을 나눠 따로 쓰기                     한 괄호 안에 쉼표로 이어 쓰기
```

두 방법은 뜻이 같습니다. 아래 프로그램은 클래스, 필드, 프로퍼티, 메서드에 `[Obsolete]`를 붙이고, 두 클래스에는 `[Serializable]`도 함께 붙였습니다.

```csharp
using System;

[Serializable]
[Obsolete("Player를 쓰세요")]
class OldPlayer
{
}

[Serializable, Obsolete("Player를 쓰세요")]
class OlderPlayer
{
}

class Player
{
    [Obsolete("Hp를 쓰세요")]
    public int Life = 100;

    public int Hp = 100;

    [Obsolete("Atk를 쓰세요")]
    public int Power { get; set; } = 10;

    public int Atk { get; set; } = 10;

    [Obsolete("Attack()을 쓰세요")]
    public void Hit()
    {
        Console.WriteLine("Hit");
    }

    public void Attack()
    {
        Console.WriteLine($"공격! 피해 {Atk}");
    }
}

class Program
{
    static void Main()
    {
        OldPlayer oldPlayer = new OldPlayer();
        OlderPlayer olderPlayer = new OlderPlayer();

        Player player = new Player();
        Console.WriteLine($"Life {player.Life}, Power {player.Power}");
        player.Hit();
        player.Attack();
    }
}
```

**빌드 경고**

```text
Program.cs(42,9): warning CS0618: 'OldPlayer'은(는) 사용되지 않습니다. 'Player를 쓰세요'
Program.cs(42,35): warning CS0618: 'OldPlayer'은(는) 사용되지 않습니다. 'Player를 쓰세요'
Program.cs(43,9): warning CS0618: 'OlderPlayer'은(는) 사용되지 않습니다. 'Player를 쓰세요'
Program.cs(43,39): warning CS0618: 'OlderPlayer'은(는) 사용되지 않습니다. 'Player를 쓰세요'
Program.cs(46,35): warning CS0618: 'Player.Life'은(는) 사용되지 않습니다. 'Hp를 쓰세요'
Program.cs(46,56): warning CS0618: 'Player.Power'은(는) 사용되지 않습니다. 'Atk를 쓰세요'
Program.cs(47,9): warning CS0618: 'Player.Hit()'은(는) 사용되지 않습니다. 'Attack()을 쓰세요'
```

**실행 결과**

```text
Life 100, Power 10
Hit
공격! 피해 10
```

- 42번째 줄 `OldPlayer oldPlayer = new OldPlayer();`에는 경고가 두 개입니다. 9번째 칸은 변수의 타입 자리, 35번째 칸은 `new` 뒤의 자리입니다. 클래스에 붙인 `[Obsolete]`는 그 클래스 이름을 쓰는 모든 곳에서 경고를 냅니다.
- `OldPlayer`처럼 줄을 나눠 붙인 경우와 `OlderPlayer`처럼 쉼표로 이어 붙인 경우가 똑같은 경고를 냅니다.
- 필드 `Life`, 프로퍼티 `Power`, 메서드 `Hit`도 각각 쓰인 자리에서 경고가 납니다. 새 이름인 `Hp`, `Atk`, `Attack`에는 경고가 없습니다.
- 경고가 일곱 개나 나와도 빌드는 성공하고 프로그램은 그대로 실행됩니다.

### 31-5 이름 규칙

`[Obsolete]`의 진짜 클래스 이름은 `ObsoleteAttribute`입니다. 어트리뷰트 클래스는 이름이 `Attribute`로 끝나도록 짓는 규칙이 있고, 붙일 때는 끝의 `Attribute`를 생략해도 컴파일러가 찾아 줍니다. 생략하지 않고 전부 써도 됩니다.

```csharp
using System;

class Program
{
    [Obsolete("Attack()을 쓰세요")]
    static void Hit()
    {
        Console.WriteLine("Hit");
    }

    [ObsoleteAttribute("Attack()을 쓰세요")]
    static void Strike()
    {
        Console.WriteLine("Strike");
    }

    static void Main()
    {
        Hit();
        Strike();
        Console.WriteLine(typeof(ObsoleteAttribute).Name);
    }
}
```

**빌드 경고**

```text
Program.cs(19,9): warning CS0618: 'Program.Hit()'은(는) 사용되지 않습니다. 'Attack()을 쓰세요'
Program.cs(20,9): warning CS0618: 'Program.Strike()'은(는) 사용되지 않습니다. 'Attack()을 쓰세요'
```

**실행 결과**

```text
Hit
Strike
ObsoleteAttribute
```

- `[Obsolete]`와 `[ObsoleteAttribute]`는 같은 클래스를 가리키므로 두 메서드 모두 같은 경고가 납니다.
- `typeof(ObsoleteAttribute)`는 그 클래스의 타입 정보를 꺼내는 식이고, `.Name`은 그 이름입니다. 출력된 이름은 `ObsoleteAttribute`입니다. `typeof`는 31-8에서 자세히 씁니다.

| 붙일 때 쓰는 이름 | 실제 클래스 이름 |
|---|---|
| `[Obsolete]` | `ObsoleteAttribute` |
| `[Serializable]` | `SerializableAttribute` |
| `[AttributeUsage]` | `AttributeUsageAttribute` |
| Unity `[Header]` | `HeaderAttribute` |
| Unity `[Range]` | `RangeAttribute` |

Unity의 `[SerializeField]`와 `[RequireComponent]`는 이 규칙을 따르지 않아서 클래스 이름이 `SerializeField`, `RequireComponent` 그대로입니다. 이름이 `Attribute`로 끝나지 않으면 붙일 때도 그 이름을 그대로 씁니다.

### 31-6 어트리뷰트 클래스 만들기

어트리뷰트는 `Attribute` 클래스를 상속한 클래스입니다. 그래서 Chapter 12의 상속으로 직접 만들 수 있습니다. 설정 값마다 화면에 보여 줄 한글 이름표를 붙이는 `Label` 어트리뷰트를 만들어 봅니다.

```text
class LabelAttribute : Attribute        ← 이름은 ~Attribute, Attribute를 상속
{
    public string Text { get; }         ← 꺼내 쓸 값은 읽기 전용 프로퍼티로
    public LabelAttribute(string text)  ← 생성자 매개변수 = [Label("...")]의 위치 인자
}
```

```csharp
using System;

class LabelAttribute : Attribute
{
    public string Text { get; }

    public LabelAttribute(string text)
    {
        Text = text;
    }
}

class PlayerSettings
{
    [Label("이동 속도")]
    public float MoveSpeed = 12;

    [Label("점프 높이")]
    public float JumpHeight = 2.5f;

    public float Secret = 99;
}

class Program
{
    static void Main()
    {
        PlayerSettings settings = new PlayerSettings();
        Console.WriteLine($"MoveSpeed: {settings.MoveSpeed}");
        Console.WriteLine($"JumpHeight: {settings.JumpHeight}");
        Console.WriteLine($"Secret: {settings.Secret}");
    }
}
```

**실행 결과**

```text
MoveSpeed: 12
JumpHeight: 2.5
Secret: 99
```

- `[Label("이동 속도")]`를 쓰면 `LabelAttribute` 객체가 `"이동 속도"`를 생성자 인자로 받아 만들어지고, 그 객체가 `MoveSpeed` 필드에 붙습니다.
- 그런데 출력에는 "이동 속도"도 "점프 높이"도 나오지 않습니다. 이름표를 붙이기만 했고 **읽는 코드가 아직 없기** 때문입니다. `Main`은 필드 이름을 직접 적어 값을 출력했을 뿐입니다.
- 이름표를 읽어 출력에 쓰는 방법은 31-9에서 만듭니다.

### 31-7 `[AttributeUsage]`

`Label`은 설정 값, 곧 필드에 붙이려고 만든 어트리뷰트입니다. 그런데 지금은 메서드나 클래스에도 붙일 수 있습니다. 엉뚱한 곳에 붙이는 실수를 막으려면 어트리뷰트 클래스에 `[AttributeUsage]`를 붙여 **붙일 수 있는 대상**을 정합니다. 어트리뷰트를 만들 때 쓰는, 어트리뷰트에 붙이는 어트리뷰트입니다.

```csharp
using System;

[AttributeUsage(AttributeTargets.Field)]
class LabelAttribute : Attribute
{
    public string Text { get; }

    public LabelAttribute(string text)
    {
        Text = text;
    }
}

class PlayerSettings
{
    [Label("이동 속도")]
    public float MoveSpeed = 12;

    [Label("초기화")]
    public void Reset()
    {
        MoveSpeed = 5;
    }
}

class Program
{
    static void Main()
    {
        PlayerSettings settings = new PlayerSettings();
        Console.WriteLine($"MoveSpeed: {settings.MoveSpeed}");
    }
}
```

**빌드 오류**

```text
Program.cs(19,6): error CS0592: 이 선언 형식에서는 'Label' 특성이 유효하지 않습니다. 이 특성은 '필드' 선언에서만 유효합니다.
```

- `AttributeTargets.Field`는 "필드에만 붙일 수 있다"는 뜻입니다. 19번째 줄은 메서드 `Reset` 위의 `[Label("초기화")]`이므로 빌드 오류가 납니다. 메시지의 **특성**은 어트리뷰트를 가리킵니다.
- `MoveSpeed` 필드에 붙인 `[Label]`은 문제가 없습니다. `Reset` 위의 줄을 지우면 빌드되고 `MoveSpeed: 12`가 출력됩니다.

`AttributeTargets`에는 붙일 대상의 종류가 들어 있습니다. `AttributeTargets`는 Chapter 29의 열거형입니다.

| 값 | 붙일 수 있는 곳 |
|---|---|
| `AttributeTargets.Class` | 클래스 |
| `AttributeTargets.Struct` | 구조체 |
| `AttributeTargets.Field` | 필드 |
| `AttributeTargets.Property` | 프로퍼티 |
| `AttributeTargets.Method` | 메서드 |
| `AttributeTargets.All` | 모든 곳, `[AttributeUsage]`를 붙이지 않았을 때와 같음 |

`[AttributeUsage]`는 이름 있는 인자 `AllowMultiple`도 받습니다. 기본값은 `false`이고, 이때는 같은 어트리뷰트를 한 대상에 두 번 붙이면 빌드 오류가 납니다. 위 프로그램에서 `Reset` 위의 `[Label("초기화")]`를 지우고 `MoveSpeed`에 이름표를 하나 더 붙여 봅니다.

```csharp
class PlayerSettings
{
    [Label("이동 속도")]
    [Label("Move Speed")]
    public float MoveSpeed = 12;
```

```text
Program.cs(17,6): error CS0579: 'Label' 특성이 중복되었습니다.
```

오류는 두 번째로 붙인 17번째 줄에 나옵니다.

두 번 붙이는 것을 허락하려면 `[AttributeUsage(AttributeTargets.Field, AllowMultiple = true)]`처럼 위치 인자 뒤에 이름 있는 인자로 적습니다. 31-3의 표에서 본 "위치 인자와 이름 있는 인자"를 함께 쓰는 모양입니다.

### 31-8 리플렉션 첫걸음

붙여 둔 어트리뷰트를 내 프로그램이 읽으려면 먼저 "이 클래스에 어떤 필드가 있는가"를 실행 중에 알아내야 합니다. 이렇게 **실행 중에 타입의 구성을 조사하는 기능**을 **리플렉션**(reflection)이라고 합니다. 거울에 비춰 자기 모습을 보듯, 프로그램이 자기 클래스의 모양을 들여다본다는 뜻입니다.

리플렉션에 쓰는 이름들은 `System.Reflection` 네임스페이스에 있으므로 맨 위에 `using System.Reflection;`을 적습니다.

| 코드 | 결과 | 뜻 |
|---|---|---|
| `typeof(PlayerSettings)` | `Type` | 클래스 이름으로 타입 정보를 꺼냄 |
| `settings.GetType()` | `Type` | 객체에서 그 객체의 타입 정보를 꺼냄 |
| `type.GetFields()` | `FieldInfo[]` | `public` 필드의 정보 배열 |
| `field.Name` | `string` | 필드 이름 |
| `field.FieldType` | `Type` | 필드의 타입 정보, `.Name`으로 이름을 얻음 |
| `field.GetValue(객체)` | `object?` | 그 객체에서 이 필드의 값을 꺼냄 |

```csharp
using System;
using System.Reflection;

class PlayerSettings
{
    public string Nickname = "Kim";
    public int MaxHp = 100;
    public float MoveSpeed = 5.5f;
}

class Program
{
    static void Main()
    {
        PlayerSettings settings = new PlayerSettings();
        FieldInfo[] fields = typeof(PlayerSettings).GetFields();
        Console.WriteLine($"필드 개수: {fields.Length}");

        foreach (FieldInfo field in fields)
        {
            object? value = field.GetValue(settings);
            Console.WriteLine($"{field.Name} ({field.FieldType.Name}) = {value}");

            if (value is float speed)
            {
                Console.WriteLine($"  두 배로 달리면 {speed * 2}");
            }
        }
    }
}
```

**실행 결과**

```text
필드 개수: 3
Nickname (String) = Kim
MaxHp (Int32) = 100
MoveSpeed (Single) = 5.5
  두 배로 달리면 11
```

- `Main` 어디에도 `settings.Nickname`이나 `settings.MaxHp`라고 적지 않았는데 세 필드의 이름과 값이 모두 나왔습니다. 필드가 하나 더 생겨도 이 코드는 고칠 필요가 없습니다.
- 필드 정보는 보통 선언한 순서대로 나옵니다.
- 타입 이름이 `String`, `Int32`, `Single`로 나옵니다. C#의 `string`, `int`, `float`는 .NET의 `String`, `Int32`, `Single`을 부르는 별명이고, 리플렉션은 원래 이름을 돌려줍니다. `double`은 `Double`, `bool`은 `Boolean`입니다.
- `GetValue`는 어떤 타입의 값이든 담을 수 있도록 `object?`를 돌려줍니다. `$"...{value}"`처럼 출력만 할 때는 그대로 써도 됩니다.
- 계산에 쓰려면 원래 타입으로 꺼내야 합니다. `value is float speed`는 Chapter 13의 `is`로, 값이 `float`이면 그 값을 `speed`에 담아 줍니다. `(float)field.GetValue(settings)`처럼 바로 캐스트하면 결과가 `null`일 수 있다는 경고 CS8605가 나고, `Nickname`처럼 `float`가 아닌 필드에서는 `InvalidCastException`으로 프로그램이 멈춥니다.

### 31-9 어트리뷰트 읽기

필드 정보 `FieldInfo`에는 붙어 있는 어트리뷰트를 꺼내는 `GetCustomAttribute<T>()`가 있습니다. Chapter 16의 제네릭 메서드처럼 `<>` 안에 꺼낼 어트리뷰트 클래스를 적습니다.

```text
LabelAttribute? label = field.GetCustomAttribute<LabelAttribute>();
                                                  └ 꺼낼 어트리뷰트 클래스
 붙어 있으면 → 그 LabelAttribute 객체
 없으면      → null
```

없을 수도 있으므로 결과는 Chapter 26의 nullable 타입 `LabelAttribute?`로 받고, 쓰기 전에 `null`인지 확인합니다. 31-6의 `PlayerSettings`를 그대로 쓰고, 이번에는 이름표를 읽어 봅니다.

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

class PlayerSettings
{
    [Label("이동 속도")]
    public float MoveSpeed = 12;

    [Label("점프 높이")]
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
            LabelAttribute? label = field.GetCustomAttribute<LabelAttribute>();
            if (label == null)
            {
                Console.WriteLine($"{field.Name}: 이름표 없음");
                continue;
            }

            Console.WriteLine($"{field.Name}: 이름표 '{label.Text}', 값 {field.GetValue(settings)}");
        }
    }
}
```

**실행 결과**

```text
MoveSpeed: 이름표 '이동 속도', 값 12
JumpHeight: 이름표 '점프 높이', 값 2.5
Secret: 이름표 없음
```

- 31-6에서는 아무 일도 하지 않던 `[Label("이동 속도")]`가 이제 출력에 나옵니다. `PlayerSettings`는 하나도 바뀌지 않았고, **읽는 코드**가 생겼을 뿐입니다.
- `label.Text`는 `[Label("이동 속도")]`의 인자로 넘긴 문자열입니다. 생성자가 `Text` 프로퍼티에 넣어 둔 값을 다시 꺼낸 것입니다.
- `Secret`에는 `[Label]`이 없으므로 `GetCustomAttribute`가 `null`을 돌려주었고, `if (label == null)` 쪽으로 갔습니다.

### 31-10 작은 Inspector 만들기

Unity의 Inspector 창은 스크립트의 필드를 읽어 이름과 값을 칸으로 보여 줍니다. 같은 일을 콘솔에서 해 봅니다. 이름표 `Label`과 허용 범위 `Limit` 두 어트리뷰트를 만들고, 다음 규칙으로 출력합니다.

- `[Label]`이 있는 필드만 보여 주고, 필드 이름 대신 이름표를 씁니다.
- `[Limit(최소, 최대)]`가 있고 값이 범위 밖이면 안내를 덧붙입니다.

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

    [Label("공격 속도"), Limit(0.5f, 3)]
    public float AttackSpeed = 0.2f;

    public float Secret = 99;
}

class Program
{
    static void Main()
    {
        PlayerSettings settings = new PlayerSettings();
        Console.WriteLine("[PlayerSettings]");

        foreach (FieldInfo field in typeof(PlayerSettings).GetFields())
        {
            LabelAttribute? label = field.GetCustomAttribute<LabelAttribute>();
            if (label == null)
            {
                continue;
            }

            object? value = field.GetValue(settings);
            Console.Write($"{label.Text}: {value}");

            LimitAttribute? limit = field.GetCustomAttribute<LimitAttribute>();
            if (limit != null && value is float number)
            {
                if (number < limit.Min || number > limit.Max)
                {
                    Console.Write($"  (범위 {limit.Min}~{limit.Max} 벗어남)");
                }
            }

            Console.WriteLine();
        }
    }
}
```

**실행 결과**

```text
[PlayerSettings]
이동 속도: 12  (범위 0~10 벗어남)
점프 높이: 2.5
공격 속도: 0.2  (범위 0.5~3 벗어남)
```

- `[Limit(0, 10)]`의 두 인자는 생성자의 `min`, `max`로 들어갑니다. 정수 `0`, `10`을 넘겼지만 매개변수가 `float`이므로 Chapter 04의 암시적 변환으로 `0f`, `10f`가 됩니다.
- `MoveSpeed`는 12라서 0\~10을 벗어났고, `AttackSpeed`는 0.2라서 0.5\~3을 벗어났습니다. `JumpHeight` 2.5는 범위 안이므로 안내가 없습니다.
- `Secret`은 `[Label]`이 없어 `continue`로 건너뛰었습니다. Unity로 말하면 Inspector에 보이지 않는 필드입니다.
- `MoveSpeed`처럼 줄을 나눠 붙이든 `JumpHeight`처럼 쉼표로 이어 붙이든, `GetCustomAttribute`로 하나씩 꺼내는 방법은 같습니다.
- 새 설정 값을 추가할 때는 `PlayerSettings`에 필드와 어트리뷰트만 적으면 됩니다. 출력하는 `Main`은 고치지 않아도 됩니다.

### 31-11 읽는 쪽이 동작을 정한다

31-10의 `[Limit]`은 "범위 밖"이라고 알려 주기만 했습니다. 같은 `[Limit]`을 다르게 읽는 두 번째 읽는 쪽을 만들어, 범위 밖의 값을 범위 끝으로 **고쳐 넣어** 봅니다. 필드에 값을 넣을 때는 `GetValue`의 짝인 `SetValue`를 씁니다.

```text
field.GetValue(settings)              settings 객체에서 이 필드의 값을 꺼냄
field.SetValue(settings, 새 값)        settings 객체의 이 필드에 새 값을 넣음
```

`PlayerSettings`와 두 어트리뷰트 클래스는 31-10과 한 글자도 다르지 않습니다.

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

    [Label("공격 속도"), Limit(0.5f, 3)]
    public float AttackSpeed = 0.2f;

    public float Secret = 99;
}

class Program
{
    static void Show(PlayerSettings settings)
    {
        foreach (FieldInfo field in typeof(PlayerSettings).GetFields())
        {
            LabelAttribute? label = field.GetCustomAttribute<LabelAttribute>();
            if (label != null)
            {
                Console.WriteLine($"  {label.Text}: {field.GetValue(settings)}");
            }
        }
    }

    static void Clamp(PlayerSettings settings)
    {
        foreach (FieldInfo field in typeof(PlayerSettings).GetFields())
        {
            LimitAttribute? limit = field.GetCustomAttribute<LimitAttribute>();
            if (limit == null)
            {
                continue;
            }

            object? value = field.GetValue(settings);
            if (value is float number)
            {
                float fixedValue = number;
                if (number < limit.Min)
                {
                    fixedValue = limit.Min;
                }
                else if (number > limit.Max)
                {
                    fixedValue = limit.Max;
                }

                if (fixedValue != number)
                {
                    field.SetValue(settings, fixedValue);
                    Console.WriteLine($"  {field.Name}: {number} -> {fixedValue}");
                }
            }
        }
    }

    static void Main()
    {
        PlayerSettings settings = new PlayerSettings();

        Console.WriteLine("고치기 전");
        Show(settings);

        Console.WriteLine("범위 맞추기");
        Clamp(settings);

        Console.WriteLine("고친 뒤");
        Show(settings);
        Console.WriteLine($"Secret: {settings.Secret}");
    }
}
```

**실행 결과**

```text
고치기 전
  이동 속도: 12
  점프 높이: 2.5
  공격 속도: 0.2
범위 맞추기
  MoveSpeed: 12 -> 10
  AttackSpeed: 0.2 -> 0.5
고친 뒤
  이동 속도: 10
  점프 높이: 2.5
  공격 속도: 0.5
Secret: 99
```

- `Clamp`는 `[Limit]`을 읽고 범위 밖의 값을 최솟값이나 최댓값으로 바꿔 넣었습니다. 12는 최댓값 10으로, 0.2는 최솟값 0.5로 바뀌었습니다.
- `field.SetValue(settings, fixedValue)` 뒤에 `Show`로 다시 읽으면 바뀐 값이 나옵니다. 리플렉션으로 넣은 값이 진짜 필드에 들어간 것입니다.
- `[Limit]`이 없는 `Secret`은 그대로 99입니다.

같은 설명표를 두 읽는 쪽이 다르게 썼습니다.

| 읽는 쪽 | `[Limit(0, 10)]`을 보고 하는 일 |
|---|---|
| 31-10의 `Main` | 범위 밖이면 "벗어남"이라고 출력 |
| 31-11의 `Clamp` | 범위 밖이면 범위 끝 값으로 고쳐 넣음 |
| Unity 에디터와 `[Range(0, 10)]` | 0부터 10까지 움직이는 슬라이더를 그림 |

설정 클래스는 "이 값은 0부터 10까지"라는 사실만 적어 두고, 그 사실로 무엇을 할지는 읽는 쪽이 정합니다. Unity 에디터도 이 방식으로 스크립트를 읽어 Inspector 화면을 그립니다. 스크립트의 필드와 어트리뷰트를 리플렉션과 같은 방법으로 읽고, 어트리뷰트마다 정해 둔 방식으로 칸을 만듭니다.

### 31-12 Unity에서 만날 어트리뷰트

Unity 스크립트에서는 어트리뷰트를 직접 만들기보다 Unity가 만들어 둔 것을 붙이는 일이 대부분입니다. 이 어트리뷰트들을 읽는 쪽은 주로 **Unity 에디터**이고, 바뀌는 것은 대부분 Inspector 화면입니다.

| 어트리뷰트 | 붙이는 곳 | Unity가 하는 일 |
|---|---|---|
| `[SerializeField]` | `private` 필드 | `private` 필드도 Inspector에 보여 주고, 에디터에서 넣은 값을 씬과 함께 저장 |
| `[Header("제목")]` | 필드 | 그 필드 위에 굵은 소제목을 표시 |
| `[Tooltip("설명")]` | 필드 | Inspector에서 필드 이름에 마우스를 올리면 설명을 표시 |
| `[Range(최소, 최대)]` | `int`, `float` 필드 | 최소부터 최대까지 움직이는 슬라이더로 표시 |
| `[Min(최소)]` | `int`, `float` 필드 | Inspector에서 최소보다 작은 값을 넣으면 최소로 바꿈 |
| `[RequireComponent(typeof(X))]` | 컴포넌트 클래스 | 이 스크립트를 붙일 때 컴포넌트 `X`가 없으면 함께 붙이고, `X`를 떼지 못하게 막음 |
| `[CreateAssetMenu(...)]` | `ScriptableObject` 클래스 | Project 창의 Create 메뉴에 이 에셋을 만드는 항목을 추가 |
| `[System.Serializable]` | 직접 만든 일반 클래스, 구조체 | 그 타입의 필드를 Inspector에 접었다 펴는 묶음으로 보여 주고 저장 |

- `[System.Serializable]`은 31-1의 `[Serializable]`과 같은 어트리뷰트입니다. Unity 스크립트는 맨 위에 `using System;`을 잘 적지 않으므로 네임스페이스까지 붙여 `System.Serializable`로 씁니다.
- `[RequireComponent(typeof(X))]`의 인자는 31-8의 `typeof`로 꺼낸 타입 정보입니다.
- `MonoBehaviour`, `ScriptableObject`, `Rigidbody2D`, 씬 같은 Unity의 낱말은 Unity 과정에서 배웁니다. 여기서는 어트리뷰트 줄이 무엇을 하는지만 읽을 수 있으면 됩니다.

### 31-13 Unity 스크립트 읽기

아래는 Unity에서 플레이어를 움직이는 스크립트의 앞부분입니다. Unity 안에서만 동작하는 코드라 콘솔에서는 실행할 수 없으므로 **읽기만** 합니다.

```csharp
using UnityEngine;

[System.Serializable]
public class DashSettings
{
    public float Distance = 3f;
    public float Cooldown = 1f;
}

[RequireComponent(typeof(Rigidbody2D))]
public class PlayerMover : MonoBehaviour
{
    [Header("이동")]
    [Tooltip("초당 이동 거리")]
    [SerializeField, Min(0f)] float moveSpeed = 5f;

    [Header("점프")]
    [SerializeField, Range(0f, 20f)] float jumpPower = 8f;
    [SerializeField] DashSettings dash = new DashSettings();

    int jumpCount;

    void Start()
    {
        moveSpeed = -3f;
        Debug.Log(moveSpeed);
    }
}
```

| 줄 | 읽는 법 |
|---|---|
| `[System.Serializable]` | `DashSettings`의 필드를 Inspector에 묶음으로 보여 줄 수 있게 함 |
| `[RequireComponent(typeof(Rigidbody2D))]` | `PlayerMover`를 붙이면 `Rigidbody2D`도 자동으로 붙음 |
| `[Header("이동")]` | `moveSpeed` 칸 위에 굵은 소제목 "이동" |
| `[Tooltip("초당 이동 거리")]` | `moveSpeed` 이름에 마우스를 올리면 "초당 이동 거리" |
| `[SerializeField, Min(0f)]` | `private` 필드지만 Inspector에 보이고, 0보다 작게 넣으면 0으로 바뀜 |
| `[Header("점프")]` | `jumpPower` 칸 위에 소제목 "점프" |
| `[SerializeField, Range(0f, 20f)]` | `jumpPower`가 0\~20 슬라이더로 보임 |
| `[SerializeField] DashSettings dash` | `Dash` 묶음을 펼치면 `Distance`, `Cooldown` 칸이 보임 |
| `int jumpCount;` | 어트리뷰트가 없는 `private` 필드라 Inspector에 보이지 않음 |

- 필드 앞에 접근 제한자를 적지 않으면 `private`입니다. Unity 스크립트는 `private`을 생략하고 `[SerializeField]`만 붙이는 경우가 많습니다.
- 한 필드에 붙은 `[SerializeField, Min(0f)]`는 31-4의 "쉼표로 이어 쓰기"입니다. `[Header]`와 `[Tooltip]`처럼 줄을 나눠 붙여도 뜻은 같습니다.
- Inspector에는 `moveSpeed`가 `Move Speed`처럼 단어를 띄우고 첫 글자를 대문자로 바꾼 이름으로 보입니다.
- `Start`의 `moveSpeed = -3f;`는 막히지 않습니다. `Debug.Log`는 Unity의 Console 창에 `-3`을 출력합니다. `[Min(0f)]`를 읽는 쪽은 Unity 에디터의 Inspector이므로, Inspector에 값을 넣을 때만 0으로 고쳐 줍니다. 코드의 대입은 Inspector를 거치지 않습니다. 31-10의 `[Limit]`이 `Main`이 읽을 때만 의미가 있었던 것과 같습니다.

## 연습문제

정답 프로그램 가운데 `[Obsolete]`를 쓰는 것은 일부러 빌드 경고 CS0618을 냅니다. 나머지는 경고 없이 빌드됩니다.

### 쉬움

#### 1. 쓰지 않을 메서드 표시하기

공격력의 두 배를 돌려주는 `static int CalcDamage(int atk)`에 `[Obsolete]`를 붙이고, 대신 쓸 `static int Damage(int atk, int def)`를 만드세요. `Damage`는 공격력의 두 배에서 방어력을 뺀 값을 돌려줍니다. 경고 문구에는 대신 쓸 메서드를 적고, `Main`에서 공격력 5, 방어력 3으로 두 메서드를 모두 불러 결과를 출력하세요. 그다음 `[Obsolete]`의 두 번째 인자로 `true`를 넣으면 어떻게 되는지 적으세요.

**입력 예**

없음

**출력 예**

```text
예전 방식: 10
새 방식: 7
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    [Obsolete("Damage(int atk, int def)를 쓰세요")]
    static int CalcDamage(int atk)
    {
        return atk * 2;
    }

    static int Damage(int atk, int def)
    {
        return atk * 2 - def;
    }

    static void Main()
    {
        Console.WriteLine($"예전 방식: {CalcDamage(5)}");
        Console.WriteLine($"새 방식: {Damage(5, 3)}");
    }
}
```

빌드하면 `CalcDamage`를 부른 줄에 경고가 나오고 실행은 됩니다.

```text
Program.cs(18,37): warning CS0618: 'Program.CalcDamage(int)'은(는) 사용되지 않습니다. 'Damage(int atk, int def)를 쓰세요'
```

`[Obsolete("Damage(int atk, int def)를 쓰세요", true)]`로 바꾸면 같은 자리가 빌드 오류가 되어 실행되지 않습니다.

```text
Program.cs(18,37): error CS0619: 'Program.CalcDamage(int)'은(는) 사용되지 않습니다. 'Damage(int atk, int def)를 쓰세요'
```

</details>

#### 2. 필드 이름과 타입 나열하기

아래 `Monster` 클래스의 `public` 필드 개수와, 필드마다 이름과 타입 이름을 리플렉션으로 출력하세요.

```text
class Monster
{
    public string Name = "슬라임";
    public int Hp = 30;
    public int Atk = 5;
    public float Speed = 1.5f;
}
```

**입력 예**

없음

**출력 예**

```text
필드 4개
Name: String
Hp: Int32
Atk: Int32
Speed: Single
```

<details><summary>정답</summary>

```csharp
using System;
using System.Reflection;

class Monster
{
    public string Name = "슬라임";
    public int Hp = 30;
    public int Atk = 5;
    public float Speed = 1.5f;
}

class Program
{
    static void Main()
    {
        FieldInfo[] fields = typeof(Monster).GetFields();
        Console.WriteLine($"필드 {fields.Length}개");

        foreach (FieldInfo field in fields)
        {
            Console.WriteLine($"{field.Name}: {field.FieldType.Name}");
        }
    }
}
```

`GetFields()`는 `FieldInfo` 배열을 돌려주므로 `Length`가 필드 개수입니다. `int`는 `Int32`, `float`는 `Single`로 나옵니다.

</details>

#### 3. 필드 값 읽기

2번의 `Monster` 객체 하나를 만들고, 리플렉션으로 필드마다 `이름 = 값`을 출력하세요. 마지막 줄에는 `int` 필드 값의 합계를 출력하세요.

**입력 예**

없음

**출력 예**

```text
Name = 슬라임
Hp = 30
Atk = 5
Speed = 1.5
정수 필드 합계: 35
```

<details><summary>정답</summary>

```csharp
using System;
using System.Reflection;

class Monster
{
    public string Name = "슬라임";
    public int Hp = 30;
    public int Atk = 5;
    public float Speed = 1.5f;
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster();
        int sum = 0;

        foreach (FieldInfo field in typeof(Monster).GetFields())
        {
            object? value = field.GetValue(slime);
            Console.WriteLine($"{field.Name} = {value}");

            if (value is int number)
            {
                sum += number;
            }
        }

        Console.WriteLine($"정수 필드 합계: {sum}");
    }
}
```

`GetValue`는 `object?`를 돌려주므로 출력은 그대로 하고, 더할 때만 `is int number`로 `int`인 값을 꺼냅니다. `Hp` 30과 `Atk` 5만 더해져 35입니다.

</details>

#### 4. 설명 어트리뷰트 만들고 읽기

설명 문자열 하나를 담는 `DescAttribute`를 만들어 필드에만 붙일 수 있게 하세요. 고블린을 나타내는 `Monster`의 `Hp`에는 `[Desc("최대 체력")]`, `Atk`에는 `[Desc("한 번 공격의 피해량")]`을 붙이고, `Name`과 `Gold`에는 붙이지 마세요. 설명이 붙은 필드만 `이름 = 값  (설명)`으로 출력하세요.

**입력 예**

없음

**출력 예**

```text
Hp = 50  (최대 체력)
Atk = 8  (한 번 공격의 피해량)
```

<details><summary>정답</summary>

```csharp
using System;
using System.Reflection;

[AttributeUsage(AttributeTargets.Field)]
class DescAttribute : Attribute
{
    public string Text { get; }

    public DescAttribute(string text)
    {
        Text = text;
    }
}

class Monster
{
    public string Name = "고블린";

    [Desc("최대 체력")]
    public int Hp = 50;

    [Desc("한 번 공격의 피해량")]
    public int Atk = 8;

    public int Gold = 15;
}

class Program
{
    static void Main()
    {
        Monster goblin = new Monster();

        foreach (FieldInfo field in typeof(Monster).GetFields())
        {
            DescAttribute? desc = field.GetCustomAttribute<DescAttribute>();
            if (desc != null)
            {
                Console.WriteLine($"{field.Name} = {field.GetValue(goblin)}  ({desc.Text})");
            }
        }
    }
}
```

`[AttributeUsage(AttributeTargets.Field)]`가 있으므로 `[Desc]`를 메서드에 붙이면 CS0592 오류가 납니다. `Name`과 `Gold`는 `GetCustomAttribute`가 `null`을 돌려주어 출력되지 않습니다.

</details>

#### 5. Unity 스크립트의 Inspector 그려 보기

아래 Unity 스크립트를 붙인 오브젝트를 선택하면 Inspector에 무엇이 어떤 순서로 보이는지 적으세요. 보이지 않는 필드는 그 이유도 적으세요.

```csharp
using UnityEngine;

public class Enemy : MonoBehaviour
{
    [Header("Stats")]
    [SerializeField, Min(1)] int maxHp = 30;
    [SerializeField, Range(0f, 1f)] float blockChance = 0.2f;
    int currentHp;
}
```

**입력 예**

없음

**출력 예**

```text
Stats 소제목
Max Hp 칸
Block Chance 슬라이더
currentHp는 보이지 않음
```

<details><summary>정답</summary>

1. 굵은 소제목 `Stats`가 맨 위에 보입니다. `[Header("Stats")]` 때문입니다.
2. 그 아래 `Max Hp` 칸에 30이 들어 있습니다. `[SerializeField]`가 있어 `private`인데도 보이고, `[Min(1)]` 때문에 0이나 음수를 넣으면 1로 바뀝니다.
3. 그 아래 `Block Chance`가 0부터 1까지 움직이는 슬라이더로 보이고 0.2에 놓여 있습니다. `[Range(0f, 1f)]` 때문입니다.
4. `currentHp`는 보이지 않습니다. 접근 제한자를 적지 않아 `private`이고 `[SerializeField]`가 없기 때문입니다.

</details>

### 보통

#### 6. 숨김 어트리뷰트

아무 멤버도 없는 `HiddenAttribute`를 만들고, `Player`의 `Password`와 `DebugCount` 필드에 붙이세요. `Player`의 필드를 `이름: 값`으로 모두 출력하되 `[Hidden]`이 붙은 필드는 건너뛰고, 마지막에 건너뛴 필드 개수를 출력하세요.

```text
class Player
{
    public string Name = "Jinwoo";
    public int Level = 3;
    public int Gold = 120;
    public string Password = "1234";
    public int DebugCount = 7;
}
```

**입력 예**

없음

**출력 예**

```text
Name: Jinwoo
Level: 3
Gold: 120
숨긴 필드 2개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Reflection;

[AttributeUsage(AttributeTargets.Field)]
class HiddenAttribute : Attribute
{
}

class Player
{
    public string Name = "Jinwoo";
    public int Level = 3;
    public int Gold = 120;

    [Hidden]
    public string Password = "1234";

    [Hidden]
    public int DebugCount = 7;
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        int hiddenCount = 0;

        foreach (FieldInfo field in typeof(Player).GetFields())
        {
            if (field.GetCustomAttribute<HiddenAttribute>() != null)
            {
                hiddenCount++;
                continue;
            }

            Console.WriteLine($"{field.Name}: {field.GetValue(player)}");
        }

        Console.WriteLine($"숨긴 필드 {hiddenCount}개");
    }
}
```

`HiddenAttribute`는 담을 값이 없어 생성자도 프로퍼티도 없습니다. 붙어 있는지 없는지만이 정보입니다. 이렇게 표시만 하는 어트리뷰트는 `GetCustomAttribute`의 결과가 `null`인지만 확인합니다. Unity의 `[SerializeField]`도 값이 없는 표시용 어트리뷰트입니다.

</details>

#### 7. 빈칸 검사기

`RequiredAttribute`를 만들어 반드시 채워야 하는 문자열 필드에 붙이세요. `Profile`의 `Nickname`과 `Greeting`에는 붙이고 `Guild`에는 붙이지 마세요. 세 값을 차례로 입력받아 넣은 뒤, `[Required]`가 붙었는데 비어 있거나 공백뿐인 필드마다 `필드이름 칸을 채워야 합니다.`를 출력하세요. 문제가 없으면 `저장할 수 있습니다.`를 출력하세요.

**입력 예**

```text
Kim


```

**출력 예**

```text
닉네임: Kim
길드: 
인사말: 
Greeting 칸을 채워야 합니다.
```

<details><summary>정답</summary>

```csharp
using System;
using System.Reflection;

[AttributeUsage(AttributeTargets.Field)]
class RequiredAttribute : Attribute
{
}

class Profile
{
    [Required]
    public string Nickname = "";

    public string Guild = "";

    [Required]
    public string Greeting = "";
}

class Program
{
    static void Main()
    {
        Profile profile = new Profile();

        Console.Write("닉네임: ");
        profile.Nickname = Console.ReadLine() ?? "";
        Console.Write("길드: ");
        profile.Guild = Console.ReadLine() ?? "";
        Console.Write("인사말: ");
        profile.Greeting = Console.ReadLine() ?? "";

        int problemCount = 0;
        foreach (FieldInfo field in typeof(Profile).GetFields())
        {
            if (field.GetCustomAttribute<RequiredAttribute>() == null)
            {
                continue;
            }

            object? value = field.GetValue(profile);
            if (value is string text && text.Trim().Length == 0)
            {
                Console.WriteLine($"{field.Name} 칸을 채워야 합니다.");
                problemCount++;
            }
        }

        if (problemCount == 0)
        {
            Console.WriteLine("저장할 수 있습니다.");
        }
    }
}
```

`Guild`도 비어 있지만 `[Required]`가 없어 검사하지 않습니다. `Trim()`으로 앞뒤 공백을 지운 길이가 0이면 공백만 입력한 경우도 빈칸으로 봅니다.

</details>

#### 8. 명령 목록 만들기

메서드에만 붙일 수 있는 `CommandAttribute`를 만들어 명령 이름 문자열을 담으세요. `Cheats` 클래스의 `HealAll`에 `[Command("heal")]`, `AddGold`에 `[Command("gold")]`를 붙이고 `Save`에는 붙이지 마세요. 명령 이름을 먼저 입력받고, `typeof(Cheats).GetMethods()`로 `public` 메서드 개수와 명령 목록을 출력한 뒤, 입력한 명령이 어느 메서드에 연결되어 있는지 출력하세요. 메서드를 실행하지는 않습니다.

`GetMethods()`는 `MethodInfo` 배열을 돌려주고, `MethodInfo`에도 `Name`과 `GetCustomAttribute<T>()`가 있습니다.

**입력 예**

```text
heal
```

**출력 예**

```text
명령 입력: heal
public 메서드 7개 중 명령
  heal -> HealAll
  gold -> AddGold
heal 명령은 HealAll 메서드에 연결되어 있습니다.
```

<details><summary>정답</summary>

```csharp
using System;
using System.Reflection;

[AttributeUsage(AttributeTargets.Method)]
class CommandAttribute : Attribute
{
    public string Name { get; }

    public CommandAttribute(string name)
    {
        Name = name;
    }
}

class Cheats
{
    [Command("heal")]
    public void HealAll()
    {
        Console.WriteLine("HP를 모두 채웁니다.");
    }

    [Command("gold")]
    public void AddGold()
    {
        Console.WriteLine("골드 1000을 더합니다.");
    }

    public void Save()
    {
        Console.WriteLine("저장합니다.");
    }
}

class Program
{
    static void Main()
    {
        Console.Write("명령 입력: ");
        string input = Console.ReadLine() ?? "";

        MethodInfo[] methods = typeof(Cheats).GetMethods();
        Console.WriteLine($"public 메서드 {methods.Length}개 중 명령");

        string found = "";
        foreach (MethodInfo method in methods)
        {
            CommandAttribute? command = method.GetCustomAttribute<CommandAttribute>();
            if (command != null)
            {
                Console.WriteLine($"  {command.Name} -> {method.Name}");
                if (command.Name == input)
                {
                    found = method.Name;
                }
            }
        }

        if (found == "")
        {
            Console.WriteLine($"{input} 명령은 없습니다.");
        }
        else
        {
            Console.WriteLine($"{input} 명령은 {found} 메서드에 연결되어 있습니다.");
        }
    }
}
```

`public` 메서드가 7개인 것은 `Cheats`의 세 메서드에 Chapter 13의 `object`에서 물려받은 `GetType`, `ToString`, `Equals`, `GetHashCode`가 더해지기 때문입니다. 그중 `[Command]`가 붙은 두 개만 명령으로 나옵니다. 없는 이름을 입력하면 `found`가 빈 문자열로 남아 `명령은 없습니다`가 나옵니다.

</details>

### 어려움

#### 9. 설정 검증기

`Label`, `Limit`, `Required` 세 어트리뷰트를 만들고, 어떤 객체든 받아 검사하는 `static int Validate(object target)`를 작성하세요. `Validate`는 `target.GetType()`으로 타입을 알아내 다음을 출력하고, 찾은 문제 개수를 돌려줍니다.

- 첫 줄에 `[타입이름 검사]`
- `[Limit]`이 붙은 `float` 필드가 범위 밖이면 `  이름: 값은(는) 최소~최대 범위가 아닙니다.`
- `[Required]`가 붙은 `string` 필드가 비어 있으면 `  이름: 비어 있습니다.`
- 이름은 `[Label]`이 있으면 이름표, 없으면 필드 이름
- 문제가 하나도 없으면 `  문제 없음`

`PlayerSettings`와 `MonsterSettings` 두 클래스를 만들어 같은 `Validate`로 검사하고, 값을 고친 `PlayerSettings`도 한 번 더 검사한 뒤 문제의 총개수를 출력하세요.

**입력 예**

없음

**출력 예**

```text
[PlayerSettings 검사]
  닉네임: 비어 있습니다.
  이동 속도: 12은(는) 0~10 범위가 아닙니다.
[MonsterSettings 검사]
  최대 체력: 0은(는) 1~999 범위가 아닙니다.
  DropRate: 1.5은(는) 0~1 범위가 아닙니다.
[PlayerSettings 검사]
  문제 없음
문제 4개
```

<details><summary>정답</summary>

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

[AttributeUsage(AttributeTargets.Field)]
class RequiredAttribute : Attribute
{
}

class PlayerSettings
{
    [Label("닉네임"), Required]
    public string Nickname = "";

    [Label("이동 속도"), Limit(0, 10)]
    public float MoveSpeed = 12;

    [Label("점프 높이"), Limit(0, 5)]
    public float JumpHeight = 2.5f;
}

class MonsterSettings
{
    [Label("이름"), Required]
    public string Name = "슬라임";

    [Label("최대 체력"), Limit(1, 999)]
    public float MaxHp = 0;

    [Limit(0, 1)]
    public float DropRate = 1.5f;
}

class Program
{
    static int Validate(object target)
    {
        Type type = target.GetType();
        Console.WriteLine($"[{type.Name} 검사]");
        int count = 0;

        foreach (FieldInfo field in type.GetFields())
        {
            LabelAttribute? label = field.GetCustomAttribute<LabelAttribute>();
            string name = field.Name;
            if (label != null)
            {
                name = label.Text;
            }

            object? value = field.GetValue(target);

            LimitAttribute? limit = field.GetCustomAttribute<LimitAttribute>();
            if (limit != null && value is float number)
            {
                if (number < limit.Min || number > limit.Max)
                {
                    Console.WriteLine($"  {name}: {number}은(는) {limit.Min}~{limit.Max} 범위가 아닙니다.");
                    count++;
                }
            }

            if (field.GetCustomAttribute<RequiredAttribute>() != null)
            {
                if (value is string text && text.Trim().Length == 0)
                {
                    Console.WriteLine($"  {name}: 비어 있습니다.");
                    count++;
                }
            }
        }

        if (count == 0)
        {
            Console.WriteLine("  문제 없음");
        }

        return count;
    }

    static void Main()
    {
        int total = 0;
        total += Validate(new PlayerSettings());
        total += Validate(new MonsterSettings());

        PlayerSettings fixedSettings = new PlayerSettings();
        fixedSettings.Nickname = "Kim";
        fixedSettings.MoveSpeed = 6;
        total += Validate(fixedSettings);

        Console.WriteLine($"문제 {total}개");
    }
}
```

- 매개변수가 `object`이므로 어떤 클래스의 객체든 받을 수 있습니다. `typeof(PlayerSettings)`처럼 클래스 이름을 적을 수 없으니 `target.GetType()`으로 실제 객체의 타입을 알아냅니다.
- `DropRate`에는 `[Label]`이 없어 필드 이름이 그대로 나왔습니다.
- 새 설정 클래스를 만들어도 어트리뷰트만 붙이면 `Validate`는 고치지 않고 검사할 수 있습니다.

</details>

#### 10. 자동 저장기

`[Save("키")]` 어트리뷰트를 만들어 `Player`의 저장할 필드에 붙이세요. `Name`은 `name`, `Level`은 `level`, `Gold`는 `gold` 키로 저장하고 `ComboCount`는 저장하지 않습니다.

- `static void SaveTo(string path, object target)`: `[Save]`가 붙은 필드를 `키=값` 줄로 파일에 씁니다.
- `static void LoadFrom(string path, object target)`: 파일의 줄을 읽어, 키가 같은 필드에 `SetValue`로 값을 넣습니다. `int` 필드는 `int.Parse`로 바꿔 넣고, `string` 필드는 그대로 넣습니다.

값을 채운 `Player`를 `save.txt`에 저장하고 파일 내용을 출력한 뒤, 새 `Player`에 불러와 네 필드를 출력하세요.

**입력 예**

없음

**출력 예**

```text
[save.txt]
name=Jinwoo
level=7
gold=350
[불러온 Player]
Name Jinwoo, Level 7, Gold 350, ComboCount 0
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Reflection;

[AttributeUsage(AttributeTargets.Field)]
class SaveAttribute : Attribute
{
    public string Key { get; }

    public SaveAttribute(string key)
    {
        Key = key;
    }
}

class Player
{
    [Save("name")]
    public string Name = "";

    [Save("level")]
    public int Level = 1;

    [Save("gold")]
    public int Gold = 0;

    public int ComboCount = 0;
}

class Program
{
    static void SaveTo(string path, object target)
    {
        List<string> lines = new List<string>();
        foreach (FieldInfo field in target.GetType().GetFields())
        {
            SaveAttribute? save = field.GetCustomAttribute<SaveAttribute>();
            if (save != null)
            {
                lines.Add($"{save.Key}={field.GetValue(target)}");
            }
        }

        File.WriteAllLines(path, lines);
    }

    static void LoadFrom(string path, object target)
    {
        string[] lines = File.ReadAllLines(path);
        foreach (FieldInfo field in target.GetType().GetFields())
        {
            SaveAttribute? save = field.GetCustomAttribute<SaveAttribute>();
            if (save == null)
            {
                continue;
            }

            foreach (string line in lines)
            {
                string[] parts = line.Split('=');
                if (parts[0] != save.Key)
                {
                    continue;
                }

                if (field.FieldType == typeof(int))
                {
                    field.SetValue(target, int.Parse(parts[1]));
                }
                else
                {
                    field.SetValue(target, parts[1]);
                }
            }
        }
    }

    static void Main()
    {
        Player player = new Player();
        player.Name = "Jinwoo";
        player.Level = 7;
        player.Gold = 350;
        player.ComboCount = 12;

        SaveTo("save.txt", player);
        Console.WriteLine("[save.txt]");
        foreach (string line in File.ReadAllLines("save.txt"))
        {
            Console.WriteLine(line);
        }

        Player loaded = new Player();
        LoadFrom("save.txt", loaded);
        Console.WriteLine("[불러온 Player]");
        Console.WriteLine($"Name {loaded.Name}, Level {loaded.Level}, Gold {loaded.Gold}, ComboCount {loaded.ComboCount}");
    }
}
```

- 파일에는 글자만 저장되므로, 불러올 때 `field.FieldType == typeof(int)`로 필드 타입을 확인하고 `int.Parse`로 바꿔 넣습니다. `int` 필드에 문자열을 그대로 `SetValue`하면 `ArgumentException`이 납니다.
- `ComboCount`에는 `[Save]`가 없어 파일에 쓰이지 않았고, 불러온 객체에서는 처음 값 0 그대로입니다.
- 저장할 필드를 늘릴 때는 `Player`에 `[Save("키")]`만 붙이면 됩니다. `SaveTo`와 `LoadFrom`은 고치지 않습니다.
- Visual Studio에서 실행하면 `save.txt`는 Chapter 15처럼 프로젝트의 `bin\Debug\net8.0` 폴더에 생깁니다.

</details>

---

[<< 이전 문서](./30-struct-value-type.md) / [다음 문서 >>](./32-ienumerator-yield.md)

[상위 문서로 돌아가기](./README.md)

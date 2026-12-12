# Chapter 26 event

## 학습 목표

- 한 클래스가 여러 클래스의 메서드를 직접 부를 때 생기는 문제를 설명할 수 있다.
- 공개 델리게이트 필드와 `event`의 차이를 설명할 수 있다.
- 클래스 안에서 이벤트를 선언하고, `null`을 검사한 뒤 발생시킬 수 있다.
- `+=`, `-=`로 이벤트를 구독하고 해지할 수 있다.
- 람다로 구독한 핸들러를 해지하려면 무엇이 필요한지 설명할 수 있다.
- 이벤트로 값 하나 또는 여러 개를 전달할 수 있다.
- `EventHandler<T>`와 `EventArgs`로 만든 이벤트를 읽고 구독할 수 있다.
- 발행자와 구독자를 나누어 서로 모르는 클래스를 연결할 수 있다.
- 해지하지 않은 구독이 만드는 문제를 설명하고 고칠 수 있다.

## 본문

### 26-1 알려야 할 곳이 늘어날 때

게임에서 플레이어가 맞으면 여러 곳이 함께 움직입니다. 화면 위의 체력 표시(HUD)가 새 숫자로 바뀌고, 맞는 소리가 나고, 체력이 절반 아래로 내려가면 업적이 열립니다. 지금까지 배운 방법으로 만들면 `Player`가 이 세 객체를 필드로 들고 있다가 `TakeDamage` 안에서 하나씩 직접 부릅니다.

```csharp
using System;

class Hud
{
    public void Refresh(int hp)
    {
        Console.WriteLine($"[HUD] HP {hp}");
    }
}

class SoundPlayer
{
    public void PlayHit()
    {
        Console.WriteLine("[소리] 퍽!");
    }
}

class Achievement
{
    public void Check(int hp)
    {
        if (hp <= 50)
        {
            Console.WriteLine("[업적] 아슬아슬한 생존");
        }
    }
}

class Player
{
    private Hud hud;
    private SoundPlayer sound;
    private Achievement achievement;

    public int Hp { get; private set; }

    public Player(Hud hud, SoundPlayer sound, Achievement achievement)
    {
        this.hud = hud;
        this.sound = sound;
        this.achievement = achievement;
        Hp = 100;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        hud.Refresh(Hp);
        sound.PlayHit();
        achievement.Check(Hp);
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player(new Hud(), new SoundPlayer(), new Achievement());
        player.TakeDamage(30);
        player.TakeDamage(30);
    }
}
```

**실행 결과**

```text
[HUD] HP 70
[소리] 퍽!
[HUD] HP 40
[소리] 퍽!
[업적] 아슬아슬한 생존
```

- 첫 번째 `TakeDamage(30)`에서 HP가 70이 되고, HUD와 소리가 차례로 반응합니다. 70은 50보다 크므로 업적은 열리지 않습니다.
- 두 번째 호출에서 HP가 40이 되자 업적까지 세 곳이 모두 반응합니다.

실행은 잘 되지만, 이 구조에서는 `Player`가 자기에게 반응하는 모든 클래스를 알고 있어야 합니다.

```text
                 TakeDamage 안에서 직접 호출
           ┌───────────────▶ Hud.Refresh(hp)
Player ────┼───────────────▶ SoundPlayer.PlayHit()
           └───────────────▶ Achievement.Check(hp)
```

맞은 횟수를 세는 퀘스트 기록을 하나 더 붙인다고 해 봅시다. 바꿔야 할 곳은 모두 `Player` 쪽입니다.

| 바꿀 곳 | 바꿀 내용 |
|---|---|
| `Player`의 필드 | `private QuestLog questLog;` 추가 |
| `Player`의 생성자 | 매개변수 하나 추가, 필드에 저장 |
| `TakeDamage` | `questLog.Count();` 한 줄 추가 |
| `Main` | `new Player(...)`에 인자 하나 추가 |

반응하는 곳이 늘 때마다 `Player`를 고쳐야 하고, HUD가 없는 상황에서는 `Player`를 만들 수조차 없습니다. `Player`가 할 일은 "HP가 바뀌었다"고 알리는 것까지이고, 누가 어떻게 반응할지는 반응하는 쪽이 정하는 편이 자연스럽습니다.

### 26-2 공개 델리게이트로 풀면

Chapter 25에서 델리게이트 하나에 메서드 여러 개를 `+=`로 이어 두면 한 번의 호출로 모두 실행된다는 것을 배웠습니다. 이것을 쓰면 `Player`는 델리게이트 필드 하나만 두고, 반응하고 싶은 쪽이 밖에서 메서드를 붙이면 됩니다. `Action<int>`는 `int` 하나를 받고 값을 돌려주지 않는 메서드를 담는 델리게이트입니다.

```csharp
using System;

class Player
{
    public Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        player.OnHpChanged += hp => Console.WriteLine($"[HUD] HP {hp}");
        player.OnHpChanged += hp => Console.WriteLine("[소리] 퍽!");

        Console.WriteLine("--- 피해 30 ---");
        player.TakeDamage(30);

        Console.WriteLine("--- 밖에서 직접 호출 ---");
        player.OnHpChanged(999);
        Console.WriteLine($"실제 HP: {player.Hp}");

        Console.WriteLine("--- = 로 대입한 뒤 피해 30 ---");
        player.OnHpChanged = hp => Console.WriteLine($"[퀘스트] HP {hp}");
        player.TakeDamage(30);
    }
}
```

**실행 결과**

```text
--- 피해 30 ---
[HUD] HP 70
[소리] 퍽!
--- 밖에서 직접 호출 ---
[HUD] HP 999
[소리] 퍽!
실제 HP: 70
--- = 로 대입한 뒤 피해 30 ---
[퀘스트] HP 40
```

- 첫 부분은 원하던 대로 동작합니다. `Player`는 HUD도 소리도 모르고 `OnHpChanged(Hp)`만 부릅니다.
- 두 번째 부분에서는 `Player` 밖의 `Main`이 `player.OnHpChanged(999)`를 직접 불렀습니다. 실제 HP는 70인데 HUD에는 999가 찍혔습니다. 체력이 바뀌지 않았는데도 바뀌었다는 가짜 알림이 나간 것입니다.
- 세 번째 부분에서는 `+=` 대신 `=`를 썼습니다. 대입은 기존 내용을 지우고 새 값으로 바꾸므로 HUD와 소리 람다가 사라지고 퀘스트 람다 하나만 남았습니다. 실수로 `+`를 빠뜨리기만 해도 다른 클래스가 붙여 둔 메서드가 모두 사라집니다.

이 코드를 빌드하면 경고가 하나 나옵니다.

**빌드 경고**

```text
Program.cs(5,24): warning CS8618: null을 허용하지 않는 필드 'OnHpChanged'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 필드을(를) nullable로 선언하는 것이 좋습니다.
```

델리게이트 필드는 아무것도 붙이지 않으면 `null`입니다. 이 경고는 "아무도 메서드를 붙이지 않으면 이 필드는 `null`"이라는 알림이고, `TakeDamage`가 `null`을 검사하고 부르므로 실행에는 문제가 없습니다. `?`를 붙여 고치는 방법은 Chapter 28에서 다룹니다.

정리하면 알림 받을 곳을 밖에서 붙이게 한 생각은 좋았지만, 공개 필드라서 밖에서 너무 많은 일을 할 수 있습니다. 밖에서는 "붙이기"와 "떼기"만 하고, "부르기"와 "통째로 바꾸기"는 `Player` 안에서만 하도록 막을 방법이 필요합니다.

### 26-3 `event` 선언

델리게이트 필드 선언 앞에 `event` 키워드를 붙이면 그 필드는 **이벤트**가 됩니다. 이벤트는 객체에 어떤 일이 생겼을 때 그 사실을 밖에 알리는 멤버입니다. 이벤트를 가지고 있고 일이 생겼을 때 알리는 객체를 **발행자**라고 합니다. 아래 예제에서는 `Player`가 발행자입니다.

```csharp
public event Action<int> OnHpChanged;
```

| 부분 | 뜻 |
|---|---|
| `public` | 밖에서 이 이벤트에 메서드를 붙일 수 있습니다. |
| `event` | 밖에서는 붙이기 `+=`와 떼기 `-=`만 허용합니다. |
| `Action<int>` | 이벤트에 붙일 메서드의 모양입니다. `int` 하나를 받고 `void`를 돌려주는 메서드만 붙습니다. |
| `OnHpChanged` | 이벤트 이름입니다. 이 과정은 이벤트 이름을 `On`으로 시작합니다. |

26-2의 `Player`에서 `event` 한 단어만 더하고, 정상적인 사용 부분만 남겨 실행해 봅니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        player.OnHpChanged += hp => Console.WriteLine($"[HUD] HP {hp}");
        player.OnHpChanged += hp => Console.WriteLine("[소리] 퍽!");

        player.TakeDamage(30);
        player.TakeDamage(30);
    }
}
```

**실행 결과**

```text
[HUD] HP 70
[소리] 퍽!
[HUD] HP 40
[소리] 퍽!
```

- `+=`로 붙이는 방법과 `TakeDamage`가 알리는 방법은 공개 델리게이트일 때와 똑같습니다. 정상적인 사용은 하나도 바뀌지 않습니다.
- 달라지는 것은 `Player` 밖에서 할 수 있는 일의 범위입니다.

**빌드 경고**

```text
Program.cs(5,30): warning CS8618: null을 허용하지 않는 이벤트 'OnHpChanged'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 이벤트을(를) nullable로 선언하는 것이 좋습니다.
```

26-2와 같은 경고이고, 필드가 이벤트로 바뀌었을 뿐입니다. 구독자가 하나도 없으면 이벤트는 `null`이라는 알림이고, 그대로 두어도 실행에는 문제가 없습니다. `?`를 붙여 고치는 방법은 Chapter 28에서 다룹니다. 클래스에 생성자가 있으면 같은 경고가 이벤트 줄 대신 생성자 줄에 표시됩니다.

### 26-4 이벤트 발생시키기

이벤트에 붙은 메서드들을 모두 호출해 "일이 생겼다"고 알리는 것을 **이벤트를 발생시킨다**고 합니다. 이벤트는 그 이벤트를 선언한 클래스 안에서만 발생시킬 수 있습니다. 발생시키는 코드는 다음 모양입니다.

```csharp
if (OnHpChanged != null)
{
    OnHpChanged(Hp);
}
```

- `OnHpChanged != null`: 붙은 메서드가 하나라도 있는지 검사합니다. 아무도 붙이지 않은 이벤트는 `null`이고, `null`인 델리게이트를 부르면 `NullReferenceException`이 납니다.
- `OnHpChanged(Hp)`: 붙은 메서드들을 붙인 순서대로 부르고, 모두에게 `Hp`를 넘깁니다. `OnHpChanged.Invoke(Hp)`라고 써도 같습니다.

이벤트 발생을 `OnHpChanged?.Invoke(Hp);` 한 줄로 줄이는 `?.`는 Chapter 28에서 다룹니다.

플레이어 두 명 가운데 한 명에게만 메서드를 붙이고 둘 다 피해를 입혀 봅니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Player(string name)
    {
        Name = name;
        Hp = 100;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        Console.WriteLine($"{Name}: 피해 {damage}");
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim");
        Player jinwoo = new Player("Jinwoo");

        kim.OnHpChanged += hp => Console.WriteLine($"  [HUD] HP {hp}");

        kim.TakeDamage(20);
        jinwoo.TakeDamage(20);
        Console.WriteLine($"Jinwoo HP: {jinwoo.Hp}");
    }
}
```

**실행 결과**

```text
Kim: 피해 20
  [HUD] HP 80
Jinwoo: 피해 20
Jinwoo HP: 80
```

`kim.TakeDamage(20)`은 다음 순서로 실행됩니다.

```text
kim.TakeDamage(20)
 ① Hp -= 20                 → Kim의 Hp가 80
 ② "Kim: 피해 20" 출력
 ③ OnHpChanged != null ?    → 람다 하나가 붙어 있으므로 참
 ④ OnHpChanged(80)          → 람다가 "  [HUD] HP 80" 출력
```

- 이벤트는 객체마다 따로 있습니다. `kim`의 이벤트에 붙인 람다는 `jinwoo`가 맞을 때 실행되지 않습니다.
- `jinwoo`의 이벤트에는 아무것도 붙지 않아 `null`입니다. `null` 검사 덕분에 `TakeDamage`는 알림만 건너뛰고 끝까지 실행되어 HP가 80으로 줄었습니다.
- ①에서 HP를 먼저 바꾸고 ④에서 알립니다. 순서가 반대면 받는 쪽은 바뀌기 전 값을 보게 되므로, 상태를 다 바꾼 뒤에 이벤트를 발생시킵니다.

### 26-5 구독하기 `+=`

이벤트에 메서드를 붙이는 것을 **구독**이라고 하고, 구독하는 쪽을 **구독자**라고 합니다. 이벤트에 붙어서 이벤트가 발생할 때 호출되는 메서드나 람다를 **이벤트 핸들러**라고 합니다. 구독은 `이벤트 += 핸들러;`로 합니다.

핸들러는 이벤트 타입과 모양이 같아야 합니다. `Action<int>` 이벤트에는 `int` 하나를 받고 `void`를 돌려주는 핸들러만 붙고, 모양이 다르면 빌드 오류가 납니다. 핸들러는 다음 세 가지 모양으로 붙일 수 있습니다.

| 핸들러 | 구독 코드 |
|---|---|
| 메서드 이름 | `player.OnHpChanged += ShowHp;` |
| 식 람다 | `player.OnHpChanged += hp => Console.WriteLine(hp);` |
| 문 람다 | `player.OnHpChanged += hp => { ... };` |

메서드 하나와 문 람다 하나로 구독해 봅니다. `Player`는 26-3과 같습니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Program
{
    static void ShowHp(int hp)
    {
        Console.WriteLine($"[HUD] HP {hp}");
    }

    static void Main()
    {
        Player player = new Player();

        player.OnHpChanged += ShowHp;
        player.OnHpChanged += hp =>
        {
            if (hp <= 50)
            {
                Console.WriteLine("[경고] 체력이 절반 이하입니다");
            }
        };

        player.TakeDamage(30);
        player.TakeDamage(30);
    }
}
```

**실행 결과**

```text
[HUD] HP 70
[HUD] HP 40
[경고] 체력이 절반 이하입니다
```

- `+= ShowHp`처럼 메서드는 괄호 없이 이름만 씁니다. 괄호를 붙이면 그 자리에서 메서드를 호출하게 됩니다.
- 이벤트가 발생할 때마다 `ShowHp`가 먼저, 람다가 나중에 호출됩니다. 핸들러는 구독한 순서대로 호출됩니다.
- 첫 번째 피해 뒤에는 HP가 70이라 람다가 아무것도 출력하지 않았습니다. 핸들러가 호출되는 것과 핸들러가 무엇을 출력하는지는 별개입니다.

같은 핸들러를 두 번 `+=` 하면 두 번 붙어서, 이벤트가 한 번 발생할 때 두 번 호출됩니다. 구독은 꼭 한 번만 합니다.

### 26-6 밖에서는 할 수 없는 일

26-2에서 문제가 됐던 두 가지, 밖에서 직접 부르기와 `=`로 대입하기를 `event`에 해 봅니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        player.OnHpChanged += hp => Console.WriteLine($"[HUD] HP {hp}");

        player.OnHpChanged(999);
        player.OnHpChanged = null;
    }
}
```

**빌드 오류**

```text
Program.cs(16,16): error CS0070: 'Player.OnHpChanged' 이벤트는 += 또는 -=의 왼쪽에만 사용할 수 있습니다. 단 이 이벤트가 'Player' 형식에서 사용될 때에는 예외입니다.
Program.cs(17,16): error CS0070: 'Player.OnHpChanged' 이벤트는 += 또는 -=의 왼쪽에만 사용할 수 있습니다. 단 이 이벤트가 'Player' 형식에서 사용될 때에는 예외입니다.
```

- 오류 메시지가 규칙을 그대로 말해 줍니다. `Player` 밖에서 이벤트는 `+=`나 `-=`의 왼쪽에만 올 수 있습니다.
- 16번째 줄의 호출도, 17번째 줄의 `=` 대입도 같은 CS0070입니다. 밖에서 `player.OnHpChanged != null`처럼 비교하는 것도 같은 오류입니다.
- `Player` 클래스 안에서는 이 규칙이 적용되지 않으므로 `TakeDamage` 안에서는 비교도 호출도 할 수 있습니다. `Player`를 상속한 파생 클래스도 "밖"이라서, 파생 클래스에서 이벤트를 직접 발생시키면 같은 CS0070이 납니다.

| 할 수 있는 일 | 공개 델리게이트 필드, 밖에서 | `event`, 밖에서 | `event`, 선언한 클래스 안에서 |
|---|---|---|---|
| `+=`로 구독 | 됨 | 됨 | 됨 |
| `-=`로 해지 | 됨 | 됨 | 됨 |
| 호출해서 알리기 | 됨 | CS0070 | 됨 |
| `=`로 대입 | 됨 | CS0070 | 됨 |
| `null`과 비교 | 됨 | CS0070 | 됨 |

밖에서 이벤트를 발생시켜야 할 일이 있다면 이벤트를 직접 부르지 말고, 발행자에 그 일을 하는 메서드를 만듭니다. 예를 들어 HP 알림이 필요하면 `player.TakeDamage(30)`을 부르고, 알림은 `TakeDamage`가 보냅니다.

### 26-7 해지하기 `-=`

구독을 끊는 것을 **해지**라고 하고, `이벤트 -= 핸들러;`로 합니다. `-=`는 붙어 있는 핸들러 가운데 같은 핸들러를 찾아 하나 떼어 냅니다. 그래서 해지할 때는 구독할 때와 같은 핸들러를 넘겨야 합니다.

- 메서드로 구독했다면 같은 메서드 이름을 다시 쓰면 됩니다.
- 람다로 구독했다면 그 람다를 변수에 담아 두고, `+=`와 `-=`에 같은 변수를 씁니다.

초인종 `Bell`에 집주인 메서드와 문지기 람다를 붙였다가 하나씩 해지해 봅니다. `Action`은 매개변수도 반환값도 없는 메서드를 담는 델리게이트입니다.

```csharp
using System;

class Bell
{
    public event Action OnRing;

    public void Ring()
    {
        Console.WriteLine("딩동");
        if (OnRing != null)
        {
            OnRing();
        }
    }
}

class Program
{
    static void Greet()
    {
        Console.WriteLine("  집주인: 누구세요?");
    }

    static void Main()
    {
        Bell bell = new Bell();
        Action openDoor = () => Console.WriteLine("  문지기: 문을 엽니다");

        bell.OnRing += Greet;
        bell.OnRing += openDoor;
        bell.Ring();

        Console.WriteLine("--- 문지기 해지 ---");
        bell.OnRing -= openDoor;
        bell.Ring();

        Console.WriteLine("--- 집주인도 해지 ---");
        bell.OnRing -= Greet;
        bell.Ring();
    }
}
```

**실행 결과**

```text
딩동
  집주인: 누구세요?
  문지기: 문을 엽니다
--- 문지기 해지 ---
딩동
  집주인: 누구세요?
--- 집주인도 해지 ---
딩동
```

- `openDoor` 변수에 담긴 람다를 `+=`로 붙이고 같은 변수로 `-=` 했으므로 문지기만 정확히 떨어졌습니다.
- `Greet`는 메서드 이름이라 `+= Greet`와 `-= Greet`가 같은 메서드를 가리킵니다.
- 둘 다 해지하자 `OnRing`은 다시 `null`이 되었습니다. `Ring`의 `null` 검사 덕분에 "딩동"만 출력되고 오류 없이 끝났습니다.

붙어 있지 않은 핸들러를 `-=` 하면 아무 일도 일어나지 않고 오류도 나지 않습니다. 해지가 됐는지 눈으로 확인하려면 이벤트를 다시 발생시켜 출력을 봐야 합니다.

### 26-8 람다 구독은 해지하기 어렵다

람다를 변수에 담지 않고 `+=` 자리에 바로 썼다면, 해지할 때도 똑같은 람다를 한 번 더 쓰면 될 것 같습니다. 실제로 해 봅니다. `Bell`은 26-7과 같습니다.

```csharp
using System;

class Bell
{
    public event Action OnRing;

    public void Ring()
    {
        Console.WriteLine("딩동");
        if (OnRing != null)
        {
            OnRing();
        }
    }
}

class Program
{
    static void Main()
    {
        Bell bell = new Bell();
        bell.OnRing += () => Console.WriteLine("  문지기: 문을 엽니다");
        bell.Ring();

        Console.WriteLine("--- 같은 람다로 해지 시도 ---");
        bell.OnRing -= () => Console.WriteLine("  문지기: 문을 엽니다");
        bell.Ring();
    }
}
```

**실행 결과**

```text
딩동
  문지기: 문을 엽니다
--- 같은 람다로 해지 시도 ---
딩동
  문지기: 문을 엽니다
```

- 해지한 뒤에도 문지기가 그대로 반응합니다. 빌드 오류도 실행 오류도 없어서 출력을 보기 전에는 알아채기 어렵습니다.
- 람다는 쓸 때마다 새 메서드가 하나씩 만들어집니다. 글자가 똑같아도 `+=`에 쓴 람다와 `-=`에 쓴 람다는 서로 다른 메서드입니다. `-=`는 같은 핸들러를 찾지 못해 아무것도 떼지 않았습니다.

| 해지가 필요한가 | 구독 방법 |
|---|---|
| 해지하지 않음, 발행자와 끝까지 함께 감 | `+=` 자리에 람다를 바로 써도 됩니다. |
| 나중에 해지함 | 람다를 변수에 담아 두거나, 메서드로 만들어 이름으로 구독합니다. |

### 26-9 여러 구독자

26-1의 HUD, 소리, 업적을 이벤트로 다시 만듭니다. 이번에는 각 클래스가 생성자에서 `Player`를 받아 스스로 구독합니다. 핸들러가 `private` 메서드여도 괜찮습니다. 클래스 자신이 자기 메서드를 이벤트에 넘겨준 것이므로, 이벤트는 그 메서드를 호출할 수 있습니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Hud
{
    public Hud(Player player)
    {
        player.OnHpChanged += Refresh;
    }

    private void Refresh(int hp)
    {
        Console.WriteLine($"[HUD] HP {hp}");
    }
}

class SoundPlayer
{
    public SoundPlayer(Player player)
    {
        player.OnHpChanged += PlayHit;
    }

    private void PlayHit(int hp)
    {
        Console.WriteLine("[소리] 퍽!");
    }
}

class Achievement
{
    public Achievement(Player player)
    {
        player.OnHpChanged += Check;
    }

    private void Check(int hp)
    {
        if (hp <= 50)
        {
            Console.WriteLine("[업적] 아슬아슬한 생존");
        }
    }
}

class QuestLog
{
    private int hitCount;

    public QuestLog(Player player)
    {
        hitCount = 0;
        player.OnHpChanged += Count;
    }

    private void Count(int hp)
    {
        hitCount++;
        Console.WriteLine($"[퀘스트] 맞은 횟수 {hitCount}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        Hud hud = new Hud(player);
        SoundPlayer sound = new SoundPlayer(player);
        Achievement achievement = new Achievement(player);
        QuestLog questLog = new QuestLog(player);

        player.TakeDamage(30);
        player.TakeDamage(30);
    }
}
```

**실행 결과**

```text
[HUD] HP 70
[소리] 퍽!
[퀘스트] 맞은 횟수 1
[HUD] HP 40
[소리] 퍽!
[업적] 아슬아슬한 생존
[퀘스트] 맞은 횟수 2
```

- 네 구독자가 만들어진 순서, 곧 구독한 순서대로 반응합니다.
- 26-1에 없던 네 번째 구독자 `QuestLog`를 붙였지만 `Player` 코드는 26-3과 한 글자도 다르지 않습니다. `Player`에는 `Hud`, `SoundPlayer`, `Achievement`, `QuestLog`라는 이름이 한 번도 나오지 않습니다.
- `SoundPlayer.PlayHit`은 `hp`를 쓰지 않지만 매개변수는 받아야 합니다. 이벤트 타입이 `Action<int>`이므로 핸들러 모양을 맞춰야 하기 때문입니다.

화살표의 방향이 26-1과 반대가 되었습니다.

```text
26-1 직접 호출                       26-9 이벤트

Player ──▶ Hud                       Hud ─────────┐
       ──▶ SoundPlayer               SoundPlayer ─┤  구독 +=
       ──▶ Achievement               Achievement ─┼──────▶ Player.OnHpChanged
                                     QuestLog ────┘
Player가 세 클래스를 모두 앎                            발생하면 구독 순서대로 호출
                                     Player는 누가 구독했는지 모름
```

| 구분 | 26-1 직접 호출 | 26-9 이벤트 |
|---|---|---|
| 누가 누구를 아는가 | `Player`가 반응하는 클래스를 모두 앎 | 구독자만 `Player`를 앎 |
| 반응하는 곳 추가 | `Player`를 고침 | 새 클래스를 만들어 구독, `Player`는 그대로 |
| 반응하는 곳이 없을 때 | `Player`를 만들 수 없음 | 이벤트가 `null`, 알림만 건너뜀 |

이렇게 알리는 쪽과 반응하는 쪽을 나누는 구조를 **발행자-구독자 구조**라고 합니다. 발행자는 "일이 생겼다"는 것만 알리고, 구독자는 각자 알아서 반응합니다.

### 26-10 여러 값 전달하기

이벤트 타입은 핸들러가 받을 값의 개수와 타입을 정합니다. 값이 없으면 `Action`, 하나면 `Action<int>`, 둘이면 `Action<int, int>`처럼 꺾쇠 안에 받을 타입을 차례로 적습니다.

| 이벤트 선언 | 발생시키는 코드 | 핸들러 모양 |
|---|---|---|
| `event Action OnDied;` | `OnDied();` | `() => ...` |
| `event Action<int> OnHpChanged;` | `OnHpChanged(Hp);` | `hp => ...` |
| `event Action<int, int> OnDamaged;` | `OnDamaged(damage, Hp);` | `(damage, hpLeft) => ...` |
| `event Action<string, int> OnItemAdded;` | `OnItemAdded(name, count);` | `(name, count) => ...` |

몬스터가 맞을 때 받은 피해와 남은 HP를 함께 알리고, HP가 0이 되면 쓰러졌다고 한 번만 알려 봅니다.

```csharp
using System;

class Monster
{
    public event Action<int, int> OnDamaged;
    public event Action OnDied;
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        if (Hp == 0)
        {
            return;
        }

        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }

        if (OnDamaged != null)
        {
            OnDamaged(damage, Hp);
        }
        if (Hp == 0 && OnDied != null)
        {
            OnDied();
        }
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 30);
        slime.OnDamaged += (damage, hpLeft) => Console.WriteLine($"  피해 {damage}, 남은 HP {hpLeft}");
        slime.OnDied += () => Console.WriteLine($"  {slime.Name} 처치!");

        for (int i = 1; i <= 4; i++)
        {
            Console.WriteLine($"공격 {i}");
            slime.TakeDamage(12);
        }
    }
}
```

**실행 결과**

```text
공격 1
  피해 12, 남은 HP 18
공격 2
  피해 12, 남은 HP 6
공격 3
  피해 12, 남은 HP 0
  슬라임 처치!
공격 4
```

- `OnDamaged(damage, Hp)`의 두 값이 람다의 `damage`, `hpLeft`에 순서대로 들어갑니다. 두 값 모두 `int`라서 순서를 바꿔 써도 빌드 오류가 나지 않으므로, 람다 매개변수 이름을 뜻이 드러나게 짓습니다.
- 세 번째 공격에서 HP가 0이 되자 `OnDamaged` 다음에 `OnDied`가 발생했습니다.
- 네 번째 공격은 `TakeDamage` 첫 줄의 `if (Hp == 0)`에서 바로 돌아가므로 아무 이벤트도 발생하지 않았습니다. 이 검사가 없으면 이미 쓰러진 몬스터가 맞을 때마다 `OnDied`가 다시 발생합니다.

### 26-11 `EventHandler`와 `EventArgs`

.NET이 제공하는 클래스의 이벤트는 대부분 `Action`이 아니라 **`EventHandler<T>`** 델리게이트로 선언되어 있습니다. `EventHandler<T>`는 다음 모양의 메서드를 담는 델리게이트입니다.

```text
void 메서드(object sender, T e)
```

- `sender`: 이벤트를 발생시킨 객체, 곧 발행자입니다. 타입이 `object`라서 어떤 객체든 들어옵니다.
- `e`: 함께 보낼 값들을 담은 객체입니다. 보낼 값은 **`EventArgs`**를 상속한 클래스를 만들어 프로퍼티로 담습니다.

26-10의 피해 이벤트를 이 모양으로 바꿔 봅니다. 핸들러 하나를 몬스터 두 마리에 구독시키고, `sender`로 누가 맞았는지 구분합니다.

```csharp
using System;

class DamageEventArgs : EventArgs
{
    public int Damage { get; private set; }
    public int HpLeft { get; private set; }

    public DamageEventArgs(int damage, int hpLeft)
    {
        Damage = damage;
        HpLeft = hpLeft;
    }
}

class Monster
{
    public event EventHandler<DamageEventArgs> Damaged;
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Damaged != null)
        {
            Damaged(this, new DamageEventArgs(damage, Hp));
        }
    }

    public override string ToString()
    {
        return Name;
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 30);
        Monster goblin = new Monster("고블린", 50);

        EventHandler<DamageEventArgs> log = (sender, e) =>
            Console.WriteLine($"{sender}: 피해 {e.Damage}, 남은 HP {e.HpLeft}");

        slime.Damaged += log;
        goblin.Damaged += log;

        slime.TakeDamage(10);
        goblin.TakeDamage(15);
        slime.TakeDamage(10);
    }
}
```

**실행 결과**

```text
슬라임: 피해 10, 남은 HP 20
고블린: 피해 15, 남은 HP 35
슬라임: 피해 10, 남은 HP 10
```

- `Damaged(this, ...)`의 `this`가 `sender`로 전달됩니다. 슬라임이 발생시키면 `sender`는 슬라임 객체, 고블린이 발생시키면 고블린 객체입니다.
- `{sender}`는 `sender.ToString()`을 부르고, `Monster`가 `ToString`을 재정의해 이름을 돌려주므로 몬스터 이름이 찍혔습니다.
- 피해량과 남은 HP는 `DamageEventArgs` 객체 하나에 담겨 `e.Damage`, `e.HpLeft`로 읽혔습니다. 보낼 값이 늘어도 이벤트 선언은 그대로 두고 `DamageEventArgs`에 프로퍼티만 더하면 됩니다.

| 구분 | `Action` 이벤트 | `EventHandler<T>` 이벤트 |
|---|---|---|
| 선언 예 | `event Action<int, int> OnDamaged;` | `event EventHandler<DamageEventArgs> Damaged;` |
| 핸들러 모양 | `(damage, hpLeft) => ...` | `(sender, e) => ...` |
| 발행자를 아는 법 | 따로 넘기지 않으면 모름 | `sender` |
| 값 전달 | 값을 하나씩 나열 | `EventArgs`를 상속한 클래스에 담음 |
| 이름 | 이 과정은 `On`으로 시작 | .NET은 `Damaged`처럼 일이 생긴 뒤를 나타내는 이름 |

보낼 값이 없는 이벤트는 `T` 없는 `EventHandler`로 선언하고 `Died(this, EventArgs.Empty);`처럼 빈 값을 넘깁니다. .NET 라이브러리의 이벤트를 구독할 때는 이 모양을 만나게 됩니다. 이 과정의 예제는 짧게 쓸 수 있는 `Action` 이벤트를 계속 씁니다.

### 26-12 프로퍼티가 바뀔 때 알리기

이벤트를 발생시키기 좋은 자리는 값이 바뀌는 곳입니다. 골드가 바뀌는 곳이 상점, 보상, 퀘스트처럼 여러 군데라면, 바꾸는 곳마다 HUD를 새로 고치라고 부르기 쉽지 않습니다. `Gold` 프로퍼티의 `set` 접근자에서 이벤트를 발생시키면, 누가 어디서 골드를 바꾸든 알림이 자동으로 나갑니다.

```csharp
using System;

class Player
{
    public event Action<int> OnGoldChanged;
    private int gold;

    public int Gold
    {
        get { return gold; }
        set
        {
            if (value == gold)
            {
                return;
            }

            gold = value;
            if (OnGoldChanged != null)
            {
                OnGoldChanged(gold);
            }
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        player.OnGoldChanged += newGold => Console.WriteLine($"  [HUD] 골드 {newGold}");

        Console.WriteLine("포션 판매 +100");
        player.Gold += 100;
        Console.WriteLine("상자 열기 +50");
        player.Gold += 50;
        Console.WriteLine("빈 상자 +0");
        player.Gold += 0;
        Console.WriteLine("검 구매 -120");
        player.Gold -= 120;
    }
}
```

**실행 결과**

```text
포션 판매 +100
  [HUD] 골드 100
상자 열기 +50
  [HUD] 골드 150
빈 상자 +0
검 구매 -120
  [HUD] 골드 30
```

- `player.Gold += 100`은 `get`으로 0을 읽고 100을 더해 `set`에 넘깁니다. `set` 안에서 값이 바뀌었으므로 이벤트가 발생했습니다.
- `+0`은 `value`가 지금 값 150과 같아서 `set`의 첫 `if`에서 돌아갔습니다. 바뀐 것이 없으면 알리지 않으므로 HUD가 같은 숫자를 다시 그리지 않습니다.
- `Main`에는 HUD를 새로 고치는 코드가 없습니다. 골드를 바꾸기만 하면 알림은 `Gold` 프로퍼티가 맡습니다.

### 26-13 해지를 잊으면

구독은 발행자가 구독자의 메서드를 붙잡고 있는 것입니다. 구독자가 더는 필요 없어졌는데 해지하지 않으면, 발행자는 계속 그 메서드를 호출합니다. 창을 닫은 HUD로 확인해 봅니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Hud
{
    public Hud(Player player)
    {
        player.OnHpChanged += Refresh;
    }

    public void Close()
    {
        Console.WriteLine("[HUD] 창을 닫았습니다");
    }

    private void Refresh(int hp)
    {
        Console.WriteLine($"[HUD] HP {hp}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        Hud hud = new Hud(player);

        player.TakeDamage(10);
        hud.Close();
        player.TakeDamage(10);
        player.TakeDamage(10);
    }
}
```

**실행 결과**

```text
[HUD] HP 90
[HUD] 창을 닫았습니다
[HUD] HP 80
[HUD] HP 70
```

- 창을 닫았다고 출력한 뒤에도 HUD가 HP 80, 70에 반응합니다. `Close`가 메시지만 출력하고 구독은 그대로 두었기 때문입니다.
- 실제 게임이라면 사라진 창을 그리려다 오류가 나거나, 같은 창을 다시 열 때마다 구독이 하나씩 쌓여 같은 줄이 여러 번 찍힙니다.

메모리에도 문제가 남습니다. 가비지 컬렉터는 어디서도 참조하지 않는 객체만 치웁니다. 이벤트에 붙은 `Refresh`는 "`hud` 객체의 `Refresh`"라는 정보를 들고 있으므로, `Main`이 `hud` 변수를 더 쓰지 않아도 `player`가 살아 있는 동안 `Hud` 객체는 치워지지 않습니다.

```text
player ──▶ OnHpChanged ──▶ [ hud의 Refresh ] ──▶ Hud 객체
                           발행자가 구독자를 붙잡고 있음
```

고치는 방법은 구독한 클래스가 해지할 자리를 함께 만드는 것입니다. `Hud`가 `Player`를 필드에 기억해 두었다가 `Close`에서 `-=` 합니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class Hud
{
    private Player player;

    public Hud(Player player)
    {
        this.player = player;
        player.OnHpChanged += Refresh;
    }

    public void Close()
    {
        player.OnHpChanged -= Refresh;
        Console.WriteLine("[HUD] 창을 닫았습니다");
    }

    private void Refresh(int hp)
    {
        Console.WriteLine($"[HUD] HP {hp}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        Hud hud = new Hud(player);

        player.TakeDamage(10);
        hud.Close();
        player.TakeDamage(10);
        player.TakeDamage(10);
        Console.WriteLine($"플레이어 HP: {player.Hp}");
    }
}
```

**실행 결과**

```text
[HUD] HP 90
[HUD] 창을 닫았습니다
플레이어 HP: 70
```

- `Close` 뒤의 두 번은 HUD가 반응하지 않았습니다. 피해는 그대로 들어가서 HP는 70입니다.
- 구독과 해지가 모두 `Hud` 안에 있고 같은 메서드 이름 `Refresh`를 씁니다. 구독을 만든 클래스가 해지까지 책임지면 빠뜨리기 어렵습니다.
- 해지한 뒤에는 `player`가 `Hud` 객체를 붙잡지 않으므로, 다른 곳에서도 쓰지 않으면 가비지 컬렉터가 치울 수 있습니다.

### 26-14 이벤트로 묶은 전투

지금까지 배운 것을 모아 작은 전투를 만듭니다. `Player`와 `Monster`는 기반 클래스 `Character`를 상속하고, `Character`가 `OnDamaged`, `OnDied` 이벤트를 발생시킵니다. 파생 클래스에서 기반 클래스의 이벤트를 직접 발생시키면 CS0070이 나므로, 이벤트 발생은 `Character`의 `TakeDamage`에 둡니다.

화면 출력은 세 구독자가 나누어 맡습니다.

| 구독자 | 구독하는 이벤트 | 하는 일 |
|---|---|---|
| `BattleLog` | 모든 캐릭터의 `OnDamaged`, `OnDied` | 전투 기록 출력 |
| `Hud` | 플레이어의 `OnDamaged` | 플레이어 HP 표시 |
| `RewardSystem` | 몬스터의 `OnDied` | 골드 보상 합산 |

```csharp
using System;

class Character
{
    public event Action<int, int> OnDamaged;
    public event Action OnDied;
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }

    public Character(string name, int maxHp, int atk)
    {
        Name = name;
        MaxHp = maxHp;
        Hp = maxHp;
        Atk = atk;
    }

    public bool IsDead
    {
        get { return Hp == 0; }
    }

    public void TakeDamage(int damage)
    {
        if (IsDead)
        {
            return;
        }

        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }

        if (OnDamaged != null)
        {
            OnDamaged(damage, Hp);
        }
        if (IsDead && OnDied != null)
        {
            OnDied();
        }
    }

    public void Attack(Character target)
    {
        target.TakeDamage(Atk);
    }
}

class Player : Character
{
    public Player(string name, int maxHp, int atk) : base(name, maxHp, atk)
    {
    }
}

class Monster : Character
{
    public int Gold { get; private set; }

    public Monster(string name, int maxHp, int atk, int gold) : base(name, maxHp, atk)
    {
        Gold = gold;
    }
}

class BattleLog
{
    public void Watch(Character character)
    {
        character.OnDamaged += (damage, hpLeft) =>
            Console.WriteLine($"{character.Name}: 피해 {damage}, 남은 HP {hpLeft}");
        character.OnDied += () => Console.WriteLine($"{character.Name} 쓰러짐");
    }
}

class Hud
{
    private Player player;

    public Hud(Player player)
    {
        this.player = player;
        player.OnDamaged += Refresh;
    }

    private void Refresh(int damage, int hpLeft)
    {
        Console.WriteLine($"  [HUD] {player.Name} HP {hpLeft}/{player.MaxHp}");
    }
}

class RewardSystem
{
    private int totalGold;

    public void Watch(Monster monster)
    {
        monster.OnDied += () =>
        {
            totalGold += monster.Gold;
            Console.WriteLine($"  [보상] {monster.Gold} 골드, 합계 {totalGold}");
        };
    }
}

class Program
{
    static void Fight(Player player, Monster monster)
    {
        Console.WriteLine($"=== {monster.Name} 등장 ===");
        while (!player.IsDead && !monster.IsDead)
        {
            player.Attack(monster);
            if (!monster.IsDead)
            {
                monster.Attack(player);
            }
        }
    }

    static void Main()
    {
        Player player = new Player("용사", 50, 12);
        Monster slime = new Monster("슬라임", 20, 5, 10);
        Monster goblin = new Monster("고블린", 30, 8, 25);

        BattleLog log = new BattleLog();
        log.Watch(player);
        log.Watch(slime);
        log.Watch(goblin);

        Hud hud = new Hud(player);

        RewardSystem reward = new RewardSystem();
        reward.Watch(slime);
        reward.Watch(goblin);

        Fight(player, slime);
        Fight(player, goblin);
    }
}
```

**실행 결과**

```text
=== 슬라임 등장 ===
슬라임: 피해 12, 남은 HP 8
용사: 피해 5, 남은 HP 45
  [HUD] 용사 HP 45/50
슬라임: 피해 12, 남은 HP 0
슬라임 쓰러짐
  [보상] 10 골드, 합계 10
=== 고블린 등장 ===
고블린: 피해 12, 남은 HP 18
용사: 피해 8, 남은 HP 37
  [HUD] 용사 HP 37/50
고블린: 피해 12, 남은 HP 6
용사: 피해 8, 남은 HP 29
  [HUD] 용사 HP 29/50
고블린: 피해 12, 남은 HP 0
고블린 쓰러짐
  [보상] 25 골드, 합계 35
```

- `Character`, `Player`, `Monster`에는 `Console.WriteLine`이 하나도 없습니다. 캐릭터는 이벤트만 발생시키고, 무엇을 출력할지는 구독자가 정합니다.
- 용사가 맞을 때는 `BattleLog`가 먼저, `Hud`가 나중에 반응합니다. `Main`에서 `log.Watch(player)`가 `new Hud(player)`보다 먼저 구독했기 때문입니다.
- 슬라임이 쓰러질 때도 `BattleLog`의 "쓰러짐"이 먼저, `RewardSystem`의 보상이 나중입니다. 같은 이벤트 `OnDied`에 구독한 순서 그대로입니다.
- `BattleLog.Watch`의 람다는 매개변수 `character`를 캡처합니다. `Watch`를 세 번 불렀으므로 람다도 캐릭터마다 따로 만들어져, 각자 자기 캐릭터의 이름을 출력합니다.
- `Main`은 객체를 만들고 구독을 연결한 뒤 `Fight`를 부르기만 합니다. 경험치 시스템을 더하고 싶다면 `ExpSystem` 클래스를 만들어 몬스터의 `OnDied`를 구독하면 되고, `Character`는 고칠 필요가 없습니다.

## 연습문제

정답 코드를 빌드하면 이벤트 선언 줄이나 생성자 줄에 26-3의 CS8618 경고가, `Console.ReadLine()`을 쓰는 코드에 CS8600, CS8602, CS8604 경고가 나올 수 있습니다. 모두 값이 `null`일 수 있다는 알림이고 실행에는 문제가 없습니다.

### 쉬움

#### 1. 레벨 업 알림

`Player` 클래스에 `int` 하나를 넘기는 이벤트 `OnLevelUp`과, 레벨을 1 올리고 이 이벤트를 발생시키는 `LevelUp` 메서드를 만드세요. 레벨은 1에서 시작합니다. `Main`에서 람다로 구독한 뒤 `LevelUp`을 두 번 부르세요.

**입력 예**

없음

**출력 예**

```text
레벨 업! 현재 레벨 2
레벨 업! 현재 레벨 3
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public event Action<int> OnLevelUp;
    public int Level { get; private set; } = 1;

    public void LevelUp()
    {
        Level++;
        if (OnLevelUp != null)
        {
            OnLevelUp(Level);
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        player.OnLevelUp += level => Console.WriteLine($"레벨 업! 현재 레벨 {level}");

        player.LevelUp();
        player.LevelUp();
    }
}
```

`Level`을 먼저 올린 뒤 이벤트를 발생시켜야 구독자가 올라간 레벨을 받습니다.

</details>

#### 2. 문이 열리면

값을 넘기지 않는 이벤트 `OnOpened`를 가진 `Door` 클래스를 만드세요. `Open` 메서드는 "문이 열렸습니다"를 출력한 뒤 이벤트를 발생시킵니다. `Main`에서 메서드 `PlaySound`로 먼저 구독하고, 람다로 두 번째 구독을 한 뒤 문을 한 번 여세요.

**입력 예**

없음

**출력 예**

```text
문이 열렸습니다
끼익
고블린: 누가 왔다!
```

<details><summary>정답</summary>

```csharp
using System;

class Door
{
    public event Action OnOpened;

    public void Open()
    {
        Console.WriteLine("문이 열렸습니다");
        if (OnOpened != null)
        {
            OnOpened();
        }
    }
}

class Program
{
    static void PlaySound()
    {
        Console.WriteLine("끼익");
    }

    static void Main()
    {
        Door door = new Door();
        door.OnOpened += PlaySound;
        door.OnOpened += () => Console.WriteLine("고블린: 누가 왔다!");

        door.Open();
    }
}
```

값이 없는 이벤트는 `Action`으로 선언하고 `OnOpened()`처럼 괄호만 써서 발생시킵니다. 핸들러는 구독한 순서대로 호출됩니다.

</details>

#### 3. 밖에서 부른 이벤트 고치기

아래 코드는 `Main`에서 이벤트를 직접 불러 CS0070 빌드 오류가 납니다. `Shop`에 `Sell(string item)` 메서드를 만들어 "`item` 판매"를 출력하고 이벤트를 발생시키게 고치세요. `Main`은 포션과 검을 한 번씩 팝니다.

```csharp
using System;

class Shop
{
    public event Action<string> OnSold;
}

class Program
{
    static void Main()
    {
        Shop shop = new Shop();
        shop.OnSold += item => Console.WriteLine($"  판매 기록에 추가: {item}");
        shop.OnSold("포션");
    }
}
```

**입력 예**

없음

**출력 예**

```text
포션 판매
  판매 기록에 추가: 포션
검 판매
  판매 기록에 추가: 검
```

<details><summary>정답</summary>

```csharp
using System;

class Shop
{
    public event Action<string> OnSold;

    public void Sell(string item)
    {
        Console.WriteLine($"{item} 판매");
        if (OnSold != null)
        {
            OnSold(item);
        }
    }
}

class Program
{
    static void Main()
    {
        Shop shop = new Shop();
        shop.OnSold += item => Console.WriteLine($"  판매 기록에 추가: {item}");

        shop.Sell("포션");
        shop.Sell("검");
    }
}
```

이벤트는 선언한 `Shop` 안에서만 발생시킬 수 있습니다. 밖에서는 `Sell`처럼 발행자의 메서드를 부르고, 알림은 그 메서드가 보냅니다.

</details>

#### 4. 방송 듣기 그만두기

`string` 하나를 넘기는 이벤트 `OnNews`를 가진 `Radio` 클래스를 만드세요. `Broadcast(string news)`는 "[방송] 뉴스"를 출력하고 이벤트를 발생시킵니다. `Main`에서 메서드 `Listen`으로 구독해 "슬라임 출몰"을 방송하고, 해지한 뒤 "고블린 출몰"을 방송하고, 마지막에 "방송 끝"을 출력하세요.

**입력 예**

없음

**출력 예**

```text
[방송] 슬라임 출몰
  청취: 슬라임 출몰
[방송] 고블린 출몰
방송 끝
```

<details><summary>정답</summary>

```csharp
using System;

class Radio
{
    public event Action<string> OnNews;

    public void Broadcast(string news)
    {
        Console.WriteLine($"[방송] {news}");
        if (OnNews != null)
        {
            OnNews(news);
        }
    }
}

class Program
{
    static void Listen(string news)
    {
        Console.WriteLine($"  청취: {news}");
    }

    static void Main()
    {
        Radio radio = new Radio();

        radio.OnNews += Listen;
        radio.Broadcast("슬라임 출몰");

        radio.OnNews -= Listen;
        radio.Broadcast("고블린 출몰");

        Console.WriteLine("방송 끝");
    }
}
```

메서드 이름으로 구독했으므로 같은 이름으로 `-=` 하면 해지됩니다. 해지 뒤 `OnNews`는 `null`이 되고, `null` 검사 덕분에 두 번째 방송은 알림 없이 끝납니다.

</details>

#### 5. 경험치 두 값 알리기

`Player`에 `Action<int, int>` 이벤트 `OnExpGained`를 만드세요. `AddExp(int amount)`는 경험치를 더한 뒤 얻은 양과 합계를 함께 알립니다. 경험치 세 개를 한 줄에 하나씩 입력받아 차례로 `AddExp`에 넘기세요.

**입력 예**

```text
30
45
25
```

**출력 예**

```text
경험치 +30, 합계 30
경험치 +45, 합계 75
경험치 +25, 합계 100
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public event Action<int, int> OnExpGained;
    public int Exp { get; private set; }

    public void AddExp(int amount)
    {
        Exp += amount;
        if (OnExpGained != null)
        {
            OnExpGained(amount, Exp);
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        player.OnExpGained += (gained, total) => Console.WriteLine($"경험치 +{gained}, 합계 {total}");

        for (int i = 0; i < 3; i++)
        {
            string line = Console.ReadLine();
            player.AddExp(int.Parse(line));
        }
    }
}
```

`OnExpGained(amount, Exp)`의 두 값이 람다의 `gained`, `total`에 순서대로 들어갑니다.

</details>

### 보통

#### 6. 버튼과 세 리스너

값을 넘기지 않는 이벤트 `OnClick`과 `Click` 메서드를 가진 `Button` 클래스를 만드세요. 구독자는 셋입니다. 첫째는 클릭 횟수를 세어 "클릭 n회"를 출력하는 람다, 둘째는 "딸깍"을 출력하는 메서드 `PlayClick`, 셋째는 횟수가 정확히 3이 될 때 "연타 업적 달성!"을 출력하는 람다입니다. 클릭 횟수를 입력받아 그만큼 `Click`을 부르세요.

**입력 예**

```text
4
```

**출력 예**

```text
클릭 1회
딸깍
클릭 2회
딸깍
클릭 3회
딸깍
연타 업적 달성!
클릭 4회
딸깍
```

<details><summary>정답</summary>

```csharp
using System;

class Button
{
    public event Action OnClick;

    public void Click()
    {
        if (OnClick != null)
        {
            OnClick();
        }
    }
}

class Program
{
    static void PlayClick()
    {
        Console.WriteLine("딸깍");
    }

    static void Main()
    {
        Button button = new Button();
        int count = 0;

        button.OnClick += () =>
        {
            count++;
            Console.WriteLine($"클릭 {count}회");
        };
        button.OnClick += PlayClick;
        button.OnClick += () =>
        {
            if (count == 3)
            {
                Console.WriteLine("연타 업적 달성!");
            }
        };

        string line = Console.ReadLine();
        int clicks = int.Parse(line);
        for (int i = 0; i < clicks; i++)
        {
            button.Click();
        }
    }
}
```

두 람다가 같은 지역 변수 `count`를 캡처합니다. 첫째 람다가 먼저 구독했으므로 셋째 람다가 호출될 때는 이미 이번 클릭이 세어져 있습니다. 구독 순서를 바꾸면 업적이 한 클릭 늦게 나옵니다.

</details>

#### 7. 세 번 처치하면 업적

`Player`에 `string` 하나를 넘기는 이벤트 `OnKill`과, "이름 처치"를 출력하고 이벤트를 발생시키는 `Kill(string name)`을 만드세요. `Achievement` 클래스는 생성자에서 `OnKill`을 구독하고, 처치가 세 번이 되면 "업적 달성: 초보 사냥꾼"을 출력한 뒤 스스로 해지합니다. 몬스터 이름들을 한 줄에 공백으로 구분해 입력받아 차례로 `Kill`에 넘기세요.

**입력 예**

```text
슬라임 고블린 슬라임 오크 박쥐
```

**출력 예**

```text
슬라임 처치
고블린 처치
슬라임 처치
업적 달성: 초보 사냥꾼
오크 처치
박쥐 처치
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public event Action<string> OnKill;

    public void Kill(string name)
    {
        Console.WriteLine($"{name} 처치");
        if (OnKill != null)
        {
            OnKill(name);
        }
    }
}

class Achievement
{
    private Player player;
    private int killCount;

    public Achievement(Player player)
    {
        this.player = player;
        killCount = 0;
        player.OnKill += CountKill;
    }

    private void CountKill(string name)
    {
        killCount++;
        if (killCount == 3)
        {
            Console.WriteLine("업적 달성: 초보 사냥꾼");
            player.OnKill -= CountKill;
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        Achievement achievement = new Achievement(player);

        string line = Console.ReadLine();
        string[] names = line.Split(' ');
        foreach (string name in names)
        {
            player.Kill(name);
        }
    }
}
```

업적은 한 번만 열리면 되므로 달성한 순간 `-=`로 해지합니다. 해지한 뒤에는 `CountKill`이 다시 호출되지 않아 네 번째, 다섯 번째 처치에는 반응하지 않습니다. 이벤트가 발생하는 도중에 핸들러가 자기 자신을 해지해도 괜찮고, 해지는 다음 발생부터 적용됩니다.

</details>

#### 8. 큰 가격 변동만 알리기

`Item` 클래스에 `Price` 프로퍼티와 `Action<int, int>` 이벤트 `OnBigChange`를 만드세요. `Price`의 `set`은 값을 항상 바꾸되, 바뀌기 전 가격과 새 가격의 차이가 100 이상일 때만 이벤트로 두 가격을 알립니다. 첫 줄에 처음 가격, 둘째 줄에 바뀌는 가격들을 공백으로 구분해 입력받고, 마지막에 최종 가격을 출력하세요.

**입력 예**

```text
1000
1050 1200 1180 900
```

**출력 예**

```text
큰 변동: 1050 → 1200
큰 변동: 1180 → 900
최종 가격: 900
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public event Action<int, int> OnBigChange;
    private int price;

    public Item(int price)
    {
        this.price = price;
    }

    public int Price
    {
        get { return price; }
        set
        {
            int oldPrice = price;
            price = value;
            if (Math.Abs(price - oldPrice) >= 100 && OnBigChange != null)
            {
                OnBigChange(oldPrice, price);
            }
        }
    }
}

class Program
{
    static void Main()
    {
        string first = Console.ReadLine();
        Item item = new Item(int.Parse(first));
        item.OnBigChange += (oldPrice, newPrice) => Console.WriteLine($"큰 변동: {oldPrice} → {newPrice}");

        string line = Console.ReadLine();
        string[] prices = line.Split(' ');
        foreach (string p in prices)
        {
            item.Price = int.Parse(p);
        }

        Console.WriteLine($"최종 가격: {item.Price}");
    }
}
```

`set`은 새 값을 저장하기 전에 `oldPrice`에 이전 가격을 남겨 둡니다. 1000에서 1050은 50, 1200에서 1180은 20만 바뀌어 알리지 않았고, 차이가 150, 280인 두 번만 이벤트가 발생했습니다.

</details>

### 어려움

#### 9. 퀘스트 시스템

`Player`에 `string`을 넘기는 이벤트 `OnKill`과 `OnCollect`를 두고, `Kill(string name)`은 "이름 처치", `Collect(string item)`은 "이름 획득"을 출력한 뒤 각 이벤트를 발생시키세요. 퀘스트는 두 종류입니다.

- `KillQuest`: 생성자에서 퀘스트 이름, 대상 몬스터, 목표 수를 받고 `OnKill`을 구독합니다. 대상이 처치될 때마다 "[퀘스트 이름] 현재/목표"를 출력하고, 목표에 닿으면 "[퀘스트 이름] 완료!"를 출력한 뒤 스스로 해지합니다.
- `CollectQuest`: 같은 방식으로 `OnCollect`를 구독해 대상 아이템을 셉니다.

`Main`은 `KillQuest("슬라임 사냥", "슬라임", 2)`와 `CollectQuest("열쇠 찾기", "열쇠", 1)`을 만듭니다. 첫 줄에 행동 수, 다음 줄부터 "처치 이름" 또는 "획득 이름"을 입력받아 처리하세요.

**입력 예**

```text
6
처치 슬라임
획득 포션
처치 슬라임
획득 열쇠
처치 슬라임
획득 열쇠
```

**출력 예**

```text
슬라임 처치
[슬라임 사냥] 1/2
포션 획득
슬라임 처치
[슬라임 사냥] 2/2
[슬라임 사냥] 완료!
열쇠 획득
[열쇠 찾기] 1/1
[열쇠 찾기] 완료!
슬라임 처치
열쇠 획득
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public event Action<string> OnKill;
    public event Action<string> OnCollect;

    public void Kill(string name)
    {
        Console.WriteLine($"{name} 처치");
        if (OnKill != null)
        {
            OnKill(name);
        }
    }

    public void Collect(string item)
    {
        Console.WriteLine($"{item} 획득");
        if (OnCollect != null)
        {
            OnCollect(item);
        }
    }
}

class KillQuest
{
    private Player player;
    private string title;
    private string target;
    private int goal;
    private int count;

    public KillQuest(Player player, string title, string target, int goal)
    {
        this.player = player;
        this.title = title;
        this.target = target;
        this.goal = goal;
        count = 0;
        player.OnKill += HandleKill;
    }

    private void HandleKill(string name)
    {
        if (name != target)
        {
            return;
        }

        count++;
        Console.WriteLine($"[{title}] {count}/{goal}");
        if (count == goal)
        {
            Console.WriteLine($"[{title}] 완료!");
            player.OnKill -= HandleKill;
        }
    }
}

class CollectQuest
{
    private Player player;
    private string title;
    private string target;
    private int goal;
    private int count;

    public CollectQuest(Player player, string title, string target, int goal)
    {
        this.player = player;
        this.title = title;
        this.target = target;
        this.goal = goal;
        count = 0;
        player.OnCollect += HandleCollect;
    }

    private void HandleCollect(string item)
    {
        if (item != target)
        {
            return;
        }

        count++;
        Console.WriteLine($"[{title}] {count}/{goal}");
        if (count == goal)
        {
            Console.WriteLine($"[{title}] 완료!");
            player.OnCollect -= HandleCollect;
        }
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        KillQuest slimeQuest = new KillQuest(player, "슬라임 사냥", "슬라임", 2);
        CollectQuest keyQuest = new CollectQuest(player, "열쇠 찾기", "열쇠", 1);

        string first = Console.ReadLine();
        int n = int.Parse(first);
        for (int i = 0; i < n; i++)
        {
            string line = Console.ReadLine();
            string[] parts = line.Split(' ');
            if (parts[0] == "처치")
            {
                player.Kill(parts[1]);
            }
            else
            {
                player.Collect(parts[1]);
            }
        }
    }
}
```

`Player`는 퀘스트를 전혀 모르고 처치와 획득만 알립니다. 각 퀘스트는 자기 대상이 아니면 바로 돌아가고, 목표에 닿으면 자기 핸들러를 해지합니다. 그래서 다섯 번째 줄의 슬라임 처치와 여섯 번째 줄의 열쇠 획득에는 어떤 퀘스트도 반응하지 않습니다.

</details>

#### 10. 구독 누수 찾기

아래 프로그램은 라운드마다 그 라운드의 HUD를 새로 만듭니다. 실행하면 라운드가 지날수록 HUD 줄이 늘어납니다.

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class RoundHud
{
    private int round;

    public RoundHud(Player player, int round)
    {
        this.round = round;
        player.OnHpChanged += Show;
    }

    private void Show(int hp)
    {
        Console.WriteLine($"  [{round}라운드 HUD] HP {hp}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        for (int round = 1; round <= 3; round++)
        {
            Console.WriteLine($"=== {round}라운드 ===");
            RoundHud hud = new RoundHud(player, round);
            player.TakeDamage(10);
        }
    }
}
```

```text
=== 1라운드 ===
  [1라운드 HUD] HP 90
=== 2라운드 ===
  [1라운드 HUD] HP 80
  [2라운드 HUD] HP 80
=== 3라운드 ===
  [1라운드 HUD] HP 70
  [2라운드 HUD] HP 70
  [3라운드 HUD] HP 70
```

줄이 늘어나는 까닭을 설명하고, 라운드마다 그 라운드의 HUD만 반응하도록 고치세요. `RoundHud`에 해지하는 `Close` 메서드를 만들고 라운드가 끝날 때 부릅니다.

**입력 예**

없음

**출력 예**

```text
=== 1라운드 ===
  [1라운드 HUD] HP 90
=== 2라운드 ===
  [2라운드 HUD] HP 80
=== 3라운드 ===
  [3라운드 HUD] HP 70
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public event Action<int> OnHpChanged;
    public int Hp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (OnHpChanged != null)
        {
            OnHpChanged(Hp);
        }
    }
}

class RoundHud
{
    private Player player;
    private int round;

    public RoundHud(Player player, int round)
    {
        this.player = player;
        this.round = round;
        player.OnHpChanged += Show;
    }

    public void Close()
    {
        player.OnHpChanged -= Show;
    }

    private void Show(int hp)
    {
        Console.WriteLine($"  [{round}라운드 HUD] HP {hp}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();
        for (int round = 1; round <= 3; round++)
        {
            Console.WriteLine($"=== {round}라운드 ===");
            RoundHud hud = new RoundHud(player, round);
            player.TakeDamage(10);
            hud.Close();
        }
    }
}
```

`hud` 변수는 반복할 때마다 새 객체를 가리키지만, 이전 라운드의 `RoundHud`는 여전히 `player.OnHpChanged`에 구독되어 있습니다. 해지한 적이 없으므로 발행자 `player`가 이전 HUD들을 붙잡고 있고, 이벤트가 발생할 때마다 지금까지 만든 HUD가 모두 반응합니다. 라운드가 끝날 때 `Close`로 해지하면 이벤트에는 언제나 지금 라운드의 HUD 하나만 붙어 있습니다.

</details>

---

[<< 이전 문서](./25-delegate.md) / [다음 문서 >>](./27-console-game-snake-tetris.md)

[상위 문서로 돌아가기](./README.md)

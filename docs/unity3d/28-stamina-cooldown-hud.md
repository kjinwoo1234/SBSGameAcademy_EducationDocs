# Chapter 28 스태미나와 쿨다운 HUD

## 학습 목표

- 구르기와 공격에 스태미나를 쓰게 하고, 쓴 뒤 잠깐 쉬었다가 다시 차오르는 `Stamina` 컴포넌트를 만들 수 있다.
- `Stamina`의 `Changed` 이벤트를 구독해 HUD에 스태미나 바를 그릴 수 있다.
- 남은 시간을 계산하는 `CooldownTimer`를 만들어 구르기와 화염구가 함께 쓰게 할 수 있다.
- Image의 Radial 360 채우기와 남은 초 숫자로 쿨다운 아이콘을 만들 수 있다.

## 본문

이 장은 Chapter 23까지 마친 뒤 언제 해도 됩니다. Chapter 12의 구르기, Chapter 17의 공격, Chapter 18의 화염구와 `HUD`를 고쳐 씁니다.

### 28-1 마구 굴러도 되는 모험가

지금 모험가는 구르기가 끝나고 0.3초만 지나면 또 구를 수 있어서, 끝없이 이어 구를 수 있습니다. 해골 전사 앞에서 구르기만 연타해도 무적 시간이 이어져 거의 맞지 않습니다. 칼도 쉬지 않고 휘두를 수 있어서, 언제 공격하고 언제 피할지 고민할 일이 없습니다.

많은 액션 게임은 이 문제를 **행동에 드는 비용**으로 풉니다. 구르거나 칼을 휘두를 때마다 숫자 하나를 깎고, 그 숫자가 모자라면 그 행동을 못 하게 합니다. 쓰지 않고 잠깐 쉬면 숫자가 다시 찹니다. 이 숫자를 **스태미나**(Stamina)라고 부릅니다. 체력이 "얼마나 더 맞을 수 있나"라면 스태미나는 "얼마나 더 움직일 수 있나"입니다.

```text
스태미나
100 ─┐ 구르기 -25
     75 ─┐ 1타 -15
         60 ─┐ 2타 -15
             45 ─┐ 3타 -15
                 30 ──── 0.8초 쉼 ────╱ 1초에 30씩 차오름 ──▶ 100
```

가득 찬 100에서 구르기 한 번과 3타 콤보를 연달아 쓰면 30이 남습니다. 마지막으로 쓴 뒤 0.8초를 쉬고 1초에 30씩 차므로, 0.8 + 70 ÷ 30 = 약 3.1초 뒤에 다시 가득 찹니다.

비용이 생기면 플레이어가 지금 얼마나 남았는지, 다음 구르기와 화염구를 언제 쓸 수 있는지 **보여 줘야** 합니다. `HUD`에 더할 것과 이미 있는 것은 아래와 같습니다.

| 정보 | 어디에 | 맡은 곳 |
|---|---|---|
| 플레이어 체력 | `HUD` 왼쪽 위 | 2D 과정 Chapter 28의 `HealthBar` (28-4) |
| 스태미나 | 체력바 바로 아래 | `StaminaBar` (이 장) |
| 구르기, 화염구를 다시 쓸 수 있을 때까지 | `HUD` 오른쪽 아래 | `CooldownIcon` (이 장) |
| 적에게 준 피해량 | 맞은 적 머리 위 | Chapter 22의 `DamageNumber`. 이미 만들었으므로 다시 만들지 않는다 |

### 28-2 Stamina 컴포넌트

스태미나는 체력과 모양이 비슷합니다. 최대값과 지금 값이 있고, 바뀌면 이벤트로 알립니다. 다른 점은 시간이 지나면 저절로 찬다는 것입니다. `Scripts/Player`에 만듭니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// 구르기와 공격에 쓰는 기력. 쓰고 나서 잠깐 쉬면 다시 차오른다.
    /// </summary>
    public sealed class Stamina : MonoBehaviour
    {
        [SerializeField, Min(1f)] float max = 100f;
        [Tooltip("1초에 다시 차는 양")]
        [SerializeField, Min(0f)] float regenPerSecond = 30f;
        [Tooltip("마지막으로 쓴 뒤 다시 차기 시작할 때까지 기다리는 시간")]
        [SerializeField, Min(0f)] float regenDelay = 0.8f;

        float regenStartTime;

        public float Max => max;
        public float Current { get; private set; }

        public event Action<float, float> Changed;

        void Awake() => Current = max;

        /// <returns>남은 양이 충분해서 실제로 썼으면 true</returns>
        public bool TrySpend(float amount)
        {
            if (Current < amount)
                return false;

            Current -= amount;
            regenStartTime = Time.time + regenDelay;
            Changed?.Invoke(Current, max);
            return true;
        }

        void Update()
        {
            if (Current >= max || Time.time < regenStartTime)
                return;

            Current = Mathf.Min(max, Current + regenPerSecond * Time.deltaTime);
            Changed?.Invoke(Current, max);
        }
    }
}
```

#### 코드 해석

- `float`: 체력은 정수였지만 스태미나는 1초에 30씩, 한 프레임에 0.5처럼 조금씩 차므로 소수가 필요합니다.
- `TrySpend`: 모자라면 아무것도 바꾸지 않고 `false`를 돌려줍니다. 2D 과정 Chapter 27의 `Heal`처럼 "요청했지만 일어나지 않았을 수 있는 일"이라서 결과를 돌려줍니다. 부르는 쪽은 `true`일 때만 구르기나 공격을 시작합니다.
- `regenStartTime = Time.time + regenDelay`: 쓸 때마다 "이 시각부터 다시 찬다"를 뒤로 미룹니다. 계속 싸우는 동안에는 차지 않고, 손을 멈춰야 찹니다. 그래서 공격을 멈추고 거리를 벌리는 판단이 생깁니다.
- `Update`: 가득 찼거나 아직 쉬는 중이면 아무것도 하지 않습니다. 차는 동안에는 매 프레임 `Changed`를 알립니다.
- `Mathf.Min(max, …)`: 마지막 프레임에 100을 넘지 않게 자릅니다.

`Player`에 `Stamina`를 붙입니다. Inspector의 세 칸이 28-1의 숫자입니다.

### 28-3 구르기와 공격에 스태미나 쓰기

비용은 수치 데이터에 둡니다. `PlayerMovementData`의 Roll 묶음 아래에 더합니다.

```csharp
[Tooltip("구르기 한 번에 쓰는 스태미나")]
[Min(0f)] public float RollStaminaCost = 25f;
```

`PlayerCombatData`에는 `Combo` 배열 바로 아래, `[Header("Fireball")]` 위에 더합니다. 화염구는 쿨다운만 두고 스태미나는 쓰지 않습니다.

```csharp
[Tooltip("칼을 한 번 휘두를 때마다 쓰는 스태미나")]
[Min(0f)] public float AttackStaminaCost = 15f;
```

`PlayerController`에서 상태가 스태미나를 찾을 수 있게, `Health`를 더했던 자리에 같은 모양으로 더합니다.

```csharp
public Stamina Stamina { get; private set; }
```

```csharp
Stamina = GetComponent<Stamina>();
```

두 번째 줄은 `Awake`의 `Health = GetComponent<Health>();` 아래에 둡니다. 이제 `PlayerGroundedState.Tick`의 공격과 구르기 갈래에 비용을 붙입니다. Chapter 18까지 더한 갈래를 모두 모은 전체 코드입니다.

```csharp
public override void Tick()
{
    if (!Player.IsGrounded)
    {
        Player.StateMachine.ChangeState(Player.AirborneState);
        return;
    }

    if (Player.Input.AimHeld)
    {
        Player.StateMachine.ChangeState(Player.AimState);
        return;
    }

    if (Player.Input.AttackPressed && Player.Stamina.TrySpend(Player.CombatData.AttackStaminaCost))
    {
        Player.StateMachine.ChangeState(Player.AttackState);
        return;
    }

    if (Player.Input.RollPressed && Player.RollState.IsReady && Player.Stamina.TrySpend(Player.Data.RollStaminaCost))
    {
        Player.StateMachine.ChangeState(Player.RollState);
        return;
    }

    if (Player.Input.JumpPressed && Player.CanJump())
    {
        Player.Jump();
        Player.StateMachine.ChangeState(Player.AirborneState);
        return;
    }

    Player.Locomote();
}
```

콤보의 2타와 3타도 한 번씩 휘두르는 것이므로 비용을 받습니다. `PlayerAttackState.Tick`의 다음 단계 조건 끝에 붙입니다.

```csharp
if (comboOpen && buffered && hasNext && Player.Stamina.TrySpend(Player.CombatData.AttackStaminaCost))
{
    StartStep(step + 1);
    return;
}
```

#### 코드 해석

- `A && B && TrySpend(…)`: C# 과정 Chapter 04의 **단락 평가**대로 `&&`는 앞쪽이 `false`면 뒤쪽을 **아예 실행하지 않습니다.** 그래서 버튼을 눌렀고 쿨다운도 끝났을 때만 `TrySpend`가 불리고, 그때만 스태미나가 깎입니다. `TrySpend`를 맨 앞에 두면 버튼을 누르지 않아도 매 프레임 스태미나가 깎입니다. 연습문제 1에서 확인합니다.
- 구르기 갈래는 `IsReady`를 `TrySpend`보다 앞에 둡니다. 쿨다운 중에 누른 구르기로 스태미나만 날아가면 안 되기 때문입니다.
- 콤보 도중 스태미나가 모자라면 다음 단계로 넘어가지 않고, 지금 단계가 끝나면 이동으로 돌아갑니다. 버튼을 눌러도 칼이 나가지 않는 것이 "지쳤다"는 신호가 됩니다.

### 28-4 바에 쓸 그림과 체력바

2D 과정 Chapter 28의 체력바는 하얀 4×4 그림 `WhiteSquare`에 색을 입혀 만들었습니다. Lantern에도 같은 그림을 가져옵니다.

1. 2D 과정의 Bastion 프로젝트 폴더에서 `Assets/_Bastion/Art/WhiteSquare.png`를 찾아, Lantern의 Project 창 `Assets/_Lantern/Textures` 위로 끌어다 놓는다.
   2D 과정 프로젝트가 없으면 그림판에서 4×4 픽셀을 흰색으로 채워 `WhiteSquare.png`로 저장해 같은 폴더에 넣는다.
2. 가져온 `WhiteSquare`를 선택하고 Inspector의 **Texture Type**을 `Sprite (2D and UI)`로 바꾼 뒤 **Apply**를 누른다.

3D 프로젝트는 그림을 가져오면 3D 물체에 입히는 `Default` 종류로 둡니다. UI의 Image는 **Sprite**만 받으므로 종류를 바꿔야 합니다. Image의 **Source Image**가 비어 있으면 Inspector에 **Image Type** 칸이 아예 나오지 않아서 `Filled`를 고를 수도 없습니다.

`HUD` 왼쪽 위에 플레이어 체력바가 아직 없다면 먼저 만듭니다. 2D 과정 Chapter 28의 `HealthBar.cs`를 `Scripts/UI`에 그대로 옮기고, `using Bastion.Combat;`을 `using Lantern.Combat;`으로, `namespace Bastion.UI`를 `namespace Lantern.UI`로만 바꿉니다. Chapter 17의 `Health`도 `Max`, `Current`, `Changed`를 가지고 있어서 나머지 코드는 고칠 곳이 없습니다. 오브젝트 구성은 2D 과정 28-4의 표와 같이 `PlayerHealth`를 (48, -40), 480×36에 두고, Target에 `Player`를 넣습니다.

### 28-5 스태미나 바

스태미나 바는 체력바보다 단순합니다. 잔상 없이 채움 비율만 맞춥니다. `Scripts/UI`에 만듭니다.

```csharp
using Lantern.Player;
using UnityEngine;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>HUD의 스태미나 바. Stamina가 바뀔 때마다 채움 비율을 맞춘다.</summary>
    public sealed class StaminaBar : MonoBehaviour
    {
        [SerializeField] Stamina target;
        [SerializeField] Image fill;

        void OnEnable() => target.Changed += OnChanged;
        void OnDisable() => target.Changed -= OnChanged;

        // Stamina의 Awake가 이 컴포넌트의 OnEnable보다 늦을 수 있어 Start에서 한 번 맞춘다.
        void Start() => OnChanged(target.Current, target.Max);

        void OnChanged(float current, float max) => fill.fillAmount = current / max;
    }
}
```

#### 코드 해석

- 구독과 해제, `Start`에서 한 번 더 맞추는 이유는 2D 과정의 `HealthBar`와 같습니다.
- `current / max`: 둘 다 `float`이라 체력바처럼 `(float)`으로 바꿀 필요가 없습니다. 75 / 100은 그대로 0.75입니다.

`HUD` 아래에 아래 표대로 만듭니다. 세 Image 모두 Source Image에 `WhiteSquare`를 넣습니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `PlayerStamina` | 앵커·피벗 왼쪽 위, (48, -88), 360×16 | StaminaBar. Target에 `Player`, Fill에 아래 `Fill` |
| └ `Back` | stretch | Image Simple, 거의 검정 `#1A1A1A` |
| └ `Fill` | stretch, 2 2 2 2 | Image **Filled**, Horizontal, Left, 연두 `#8CC63F` |

체력바보다 짧고 얇게 두어 둘이 헷갈리지 않게 합니다. 체력바의 아래쪽 끝이 -76이므로 -88에 두면 12만큼 띄어집니다.

![HUD 왼쪽 위의 두 바: 1 빨간 체력바 PlayerHealth, 2 그 아래 얇은 연두색 스태미나 바 PlayerStamina, 3 StaminaBar 컴포넌트의 Target과 Fill 칸](./img/28-stamina-bar.png)

### 28-6 CooldownTimer

구르기와 화염구는 이미 쿨다운이 있습니다. 구르기는 `readyTime`에, 화염구는 `nextFireTime`에 "다시 쓸 수 있는 시각"을 적어 두고 지금 시각과 비교했습니다. 그런데 아이콘을 그리려면 **얼마나 남았는지**와 **전체가 몇 초였는지**도 알아야 합니다. 두 상태에 같은 계산을 따로 넣는 대신, 쿨다운 하나를 맡는 작은 클래스를 만들어 함께 씁니다. `Scripts/Core`에 만듭니다.

```csharp
using UnityEngine;

namespace Lantern.Core
{
    /// <summary>한 번 쓰고 나면 정한 시간 동안 다시 쓸 수 없게 하는 타이머.</summary>
    public sealed class CooldownTimer
    {
        float readyTime = float.NegativeInfinity;

        public float Duration { get; private set; }
        public bool IsReady => Time.time >= readyTime;
        public float Remaining => Mathf.Max(0f, readyTime - Time.time);

        /// <summary>남은 비율. 막 시작했으면 1, 다 기다렸으면 0.</summary>
        public float RemainingRatio => Duration > 0f ? Remaining / Duration : 0f;

        public void Begin(float duration)
        {
            Duration = duration;
            readyTime = Time.time + duration;
        }
    }
}
```

#### 코드 해석

- MonoBehaviour가 아닌 보통 C# 클래스입니다. 오브젝트에 붙이지 않고 `new CooldownTimer()`로 만들어 상태 안에 둡니다. Chapter 12의 `StateMachine`과 같습니다.
- `readyTime = float.NegativeInfinity`: 처음에는 아주 먼 과거라서 바로 쓸 수 있습니다.
- `Remaining`: 다시 쓸 수 있는 시각에서 지금을 뺀 값입니다. 이미 지났으면 음수가 되므로 `Mathf.Max`로 0에서 멈춥니다.
- `RemainingRatio`: 화염구 쿨다운 0.6초 중 0.2초가 지났으면 남은 0.4초 ÷ 0.6초 ≈ 0.67입니다. `Duration`이 0이면 0으로 나누지 않도록 0을 돌려줍니다.

구르기 상태가 이 타이머를 쓰게 바꿉니다. `readyTime` 필드를 지우고, Chapter 17의 무적 줄까지 넣은 전체 코드입니다.

```csharp
using Lantern.Core;
using UnityEngine;

namespace Lantern.Player
{
    public sealed class PlayerRollState : PlayerState
    {
        float endTime;

        public PlayerRollState(PlayerController player) : base(player) { }

        public CooldownTimer Cooldown { get; } = new CooldownTimer();
        public bool IsReady => Cooldown.IsReady;

        public override void Enter()
        {
            Player.SnapFacing(Player.GetMoveDirection());
            Player.StopImmediately();
            Player.UseRootMotion = true;
            Player.RootMotionScale = Player.Data.RollDistanceScale;
            endTime = Time.time + Player.Data.RollDuration;

            float until = Time.time + Player.Data.RollInvincibleTime;
            Player.Health.InvincibleUntil = Mathf.Max(Player.Health.InvincibleUntil, until);
        }

        public override void Exit()
        {
            Player.UseRootMotion = false;
            Player.RootMotionScale = 1f;
            Cooldown.Begin(Player.Data.RollCooldown);
        }

        public override void Tick()
        {
            if (Time.time >= endTime)
                ReturnToMovement();
        }
    }
}
```

`IsReady`는 이름과 뜻이 그대로라서 지상 상태의 구르기 갈래는 고치지 않아도 됩니다. `PlayerAimState`도 같은 방법으로 바꿉니다. 맨 위에 `using Lantern.Core;`를 더하고, `float nextFireTime;`을 지우고 그 자리에 타이머를 둡니다.

```csharp
public CooldownTimer Cooldown { get; } = new CooldownTimer();
```

`Tick`의 발사 조건과 `Fire`의 첫 줄을 바꿉니다.

```csharp
if (Player.Input.AttackPressed && Cooldown.IsReady)
    Fire();
```

```csharp
Cooldown.Begin(Player.CombatData.FireCooldown);
```

실행해 구르기와 화염구가 전처럼 0.3초, 0.6초 간격으로만 나가는지 확인합니다. 겉보기 동작은 그대로이고, 이제 남은 시간을 밖에서 물어볼 수 있게 되었습니다.

### 28-7 Radial 360으로 줄어드는 그림자

쿨다운 아이콘은 보통 아이콘 위에 어두운 그림자를 덮고, 시간이 지날수록 그림자가 시계 바늘처럼 걷히게 만듭니다. 2D 과정 Chapter 28에서 Filled 타입의 **Fill Method**를 `Horizontal`로 두어 가로로 채웠습니다. 같은 칸을 `Radial 360`으로 바꾸면 **원을 그리듯** 채웁니다.

| 칸 | 값 | 뜻 |
|---|---|---|
| Fill Method | Radial 360 | 가운데를 중심으로 한 바퀴를 돌며 채운다 |
| Fill Origin | Top | 12시 방향에서 시작한다 |
| Fill Amount | 0~1 | 1이면 한 바퀴 전부, 0.25면 4분의 1 바퀴 |
| Clockwise | 끔 | 시계 반대 방향으로 채운다 |

그림자의 Fill Amount에 남은 비율을 넣으면, 쿨다운이 막 시작했을 때 1이라 아이콘 전체가 어둡고, 시간이 지나며 0으로 줄어 아이콘이 다시 밝아집니다. **Clockwise**를 끄면 그림자가 12시에서 시계 반대 방향으로 덮여 있으므로, 줄어들 때는 밝은 부분이 12시부터 **시계 방향으로** 넓어집니다. 많은 게임이 쓰는 모양입니다.

`HUD` 아래에 아이콘 둘을 만듭니다. 이미지는 모두 Source Image에 `WhiteSquare`를 넣고 색만 바꿉니다. 글자는 Chapter 22처럼 2D 과정 Chapter 29의 한글 폰트 에셋을 씁니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `FireballIcon` | 앵커·피벗 오른쪽 아래, (-48, 48), 96×96 | CooldownIcon (28-8) |
| └ `Icon` | stretch | Image Simple, 주황 `#F2994A` |
| └ `Shade` | stretch | Image **Filled**, Radial 360, Top, Clockwise 끔, 검정에 투명도 60% `#00000099` |
| └ `Seconds` | stretch | Text - TextMeshPro, 크기 36, 가운데 정렬, 흰색 |
| └ `Label` | 앵커 위 가운데, (0, 24), 160×32 | Text - TextMeshPro, "화염구", 크기 24, 가운데 정렬 |
| `RollIcon` | 앵커·피벗 오른쪽 아래, (-168, 48), 96×96 | 위와 같다. Icon은 하늘색 `#56CCF2`, Label은 "구르기" |

![Shade 이미지의 Inspector와 Scene 뷰: 1 Source Image WhiteSquare, 2 Image Type Filled, 3 Fill Method Radial 360과 Fill Origin Top, 4 Clockwise 끔, 5 Fill Amount 0.3일 때 12시에서 시계 반대 방향으로 3분의 1쯤 덮인 그림자](./img/28-radial-fill.png)

Inspector에서 Shade의 Fill Amount 슬라이더를 1에서 0으로 끌어 보면 그림자가 걷히는 모양을 미리 볼 수 있습니다. 확인한 뒤 0으로 둡니다.

### 28-8 CooldownIcon

아이콘 하나가 구르기와 화염구 중 무엇을 보여 줄지 Inspector에서 고르게 합니다. 2D 과정 Chapter 26의 함정처럼 `enum`을 `[SerializeField]` 칸으로 두면 드롭다운으로 고를 수 있습니다. `Scripts/UI`에 만듭니다.

```csharp
using Lantern.Core;
using Lantern.Player;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>쿨다운이 남은 동안 아이콘을 어둡게 덮고 남은 초를 보여 준다.</summary>
    public sealed class CooldownIcon : MonoBehaviour
    {
        public enum Skill { Roll, Fireball }

        [SerializeField] PlayerController player;
        [SerializeField] Skill skill;
        [SerializeField] Image shade;
        [SerializeField] TMP_Text secondsText;

        void Update()
        {
            CooldownTimer cooldown = skill == Skill.Roll ? player.RollState.Cooldown : player.AimState.Cooldown;

            shade.fillAmount = cooldown.RemainingRatio;

            if (cooldown.IsReady)
                secondsText.text = "";
            else
                secondsText.SetText("{0:0.0}", cooldown.Remaining);
        }
    }
}
```

#### 코드 해석

- `skill == Skill.Roll ? … : …`: 고른 기술에 맞는 타이머를 꺼냅니다. 상태 객체는 `PlayerController.Awake`에서 만들어지므로 `Update`에서 꺼내면 늘 준비되어 있습니다.
- 스태미나 바는 이벤트를 기다렸지만 이 아이콘은 매 프레임 `Update`에서 묻습니다. 쿨다운은 누가 값을 바꾸는 것이 아니라 시간이 흐르며 저절로 줄어드는 것이라, 알려 줄 "바뀐 순간"이 따로 없기 때문입니다. `CooldownTimer`도 시각 하나만 비교하므로 매 프레임 물어도 가볍습니다.
- `SetText("{0:0.0}", 값)`: TextMeshPro의 `SetText`는 `{0}` 자리에 뒤의 숫자를 넣고, `:0.0`은 소수 첫째 자리까지 보이라는 뜻입니다. `"" + 값`처럼 문자열을 이어 붙이지 않아 매 프레임 불러도 새 문자열이 생기지 않습니다. 이 차이는 Chapter 24에서 자세히 다룹니다. 0.4초가 남았으면 `0.4`가 보입니다.
- 다 기다렸으면 글자를 비워 아이콘만 보이게 합니다.

`FireballIcon`에 붙여 Player에 `Player`, Skill에 `Fireball`, Shade와 Seconds Text에 자식을 넣습니다. `RollIcon`도 같게 하고 Skill만 `Roll`로 고릅니다.

구르기 쿨다운 0.3초는 아주 짧아서 아이콘이 잠깐 깜빡이고 맙니다. 아이콘이 제대로 움직이는지 볼 때는 `PlayerMovementData`의 Roll Cooldown을 잠시 2로 올렸다가, 확인한 뒤 0.3으로 되돌립니다.

![게임 화면의 HUD: 1 왼쪽 위 체력바와 반쯤 줄어든 스태미나 바, 2 오른쪽 아래 화염구 아이콘에 남은 그림자와 숫자 0.4, 3 다 기다려 밝게 보이는 구르기 아이콘, 4 화면 가운데 조준점](./img/28-hud-cooldowns.png)

### 28-9 따라하기 — 지치는 모험가

1. `Stamina`를 만들어 `Player`에 붙인다.
2. `PlayerMovementData`에 `RollStaminaCost`, `PlayerCombatData`에 `AttackStaminaCost`를 더한다.
3. `PlayerController`에 `Stamina` 속성을 더하고, 지상 상태의 공격·구르기 갈래와 공격 상태의 다음 단계 조건에 `TrySpend`를 붙인다.
4. `WhiteSquare`를 Sprite로 가져오고, 체력바가 없으면 `HealthBar`를 옮겨 만든다.
5. `StaminaBar`와 `PlayerStamina` 오브젝트를 만든다.
6. `CooldownTimer`를 만들고 `PlayerRollState`와 `PlayerAimState`가 쓰게 바꾼다.
7. `FireballIcon`, `RollIcon`과 `CooldownIcon`을 만들고 칸을 채운다.
8. 실행해 연달아 구르며 스태미나 바가 줄고, 몇 번 뒤에는 구르기가 나가지 않는지 확인한다. 손을 멈추면 0.8초 뒤부터 바가 차오르는지 본다.
9. 칼을 휘두르는 중에 스태미나가 바닥나면 콤보가 끊기는지 확인한다.
10. 조준하고 화염구를 쏘아 아이콘 그림자가 걷히며 숫자가 줄어드는지 확인한다.

## 연습문제

### 1. TrySpend 순서 바꾸기

지상 상태의 구르기 갈래를 아래처럼 `TrySpend`를 맨 앞에 두도록 바꾸면 어떤 일이 생기는지 쓰세요.

```csharp
if (Player.Stamina.TrySpend(Player.Data.RollStaminaCost) && Player.Input.RollPressed && Player.RollState.IsReady)
```

- 입력: 스태미나 100, 아무 키도 누르지 않고 서 있는다
- 출력: 스태미나 바가 어떻게 되는지와 그 이유
- 조건: `&&`가 앞쪽부터 검사하는 순서로 설명할 것

<details><summary>정답</summary>

`&&`는 앞쪽부터 검사하므로 매 프레임 `TrySpend`가 먼저 불려 25씩 깎입니다. 버튼을 누르지 않아도 네 프레임 만에 스태미나가 0이 되고, 0.8초 쉬어 25까지 차오르면 그 프레임에 다시 깎여 바가 바닥 근처에서 벗어나지 못합니다. 정작 구르기를 누를 때는 이미 써 버려 구를 수 없습니다. 비용은 다른 조건이 모두 참일 때만 내도록 맨 뒤에 둡니다.

</details>

### 2. 구르기 횟수 계산

구르기 비용을 40으로 올렸을 때, 가득 찬 상태에서 연달아 몇 번 구를 수 있고 얼마가 남는지 계산하세요.

- 입력: Max 100, Roll Stamina Cost 40
- 출력: 구를 수 있는 횟수와 남는 스태미나
- 조건: 구르는 사이에 차오르는 양은 생각하지 않는다

<details><summary>정답</summary>

40, 40을 쓰면 20이 남고, 20은 40보다 적어 세 번째는 `TrySpend`가 `false`라 나가지 않습니다. 2번, 20 남음입니다.

</details>

### 3. 화염구 아이콘 값

화염구를 쏘고 0.2초가 지났을 때 `FireballIcon`의 Shade Fill Amount와 Seconds 글자를 쓰세요.

- 입력: Fire Cooldown 0.6
- 출력: Fill Amount 값(소수 둘째 자리까지)과 화면에 보이는 글자
- 조건: `CooldownTimer.RemainingRatio`와 `SetText("{0:0.0}", …)`로 계산할 것

<details><summary>정답</summary>

남은 시간 0.6 - 0.2 = 0.4초, 남은 비율 0.4 ÷ 0.6 ≈ 0.67이라 그림자가 3분의 2쯤 남아 있고, 글자는 `0.4`입니다.

</details>

---

[<< 이전 문서](./27-3d-particle-effects.md) / [다음 문서 >>](./29-inventory-drag-drop.md)

[상위 문서로 돌아가기](./README.md)

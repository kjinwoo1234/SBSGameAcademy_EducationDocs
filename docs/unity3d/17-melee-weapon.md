# Chapter 17 근접 공격과 무기

## 학습 목표

- 무기 모델을 손 뼈의 자식으로 달아 동작을 따라 움직이게 할 수 있다.
- 칼날을 따라 캡슐 모양으로 겹침을 검사해, 휘두르는 동안 맞은 대상에게 한 번씩만 피해를 줄 수 있다.
- 애니메이션 이벤트로 판정을 켜고 끄며, 입력 버퍼가 있는 3타 콤보를 공격 상태로 만들 수 있다.
- 2D 과정의 `IDamageable`, `DamageInfo`, `Health`를 3D로 옮기고 구르기에 무적 시간을 줄 수 있다.

## 본문

### 17-1 2D 공격과 무엇이 다른가

2D 과정 Chapter 18에서는 "공격 시작 몇 초 뒤, 캐릭터 앞 몇 칸에 상자"를 데이터로 적고 그 상자 안을 검사했습니다. 그림이 납작해서 판정 상자를 캐릭터 앞에 두면 충분했습니다.

3D 칼은 위에서 내려치기도 하고, 옆으로 베기도 하고, 몸을 돌며 휘두르기도 합니다. 캐릭터 앞의 상자 하나로는 칼이 지나간 길을 담을 수 없습니다. 그래서 두 가지를 바꿉니다.

| 바꾸는 것 | 2D 과정 | 3D 과정 |
|---|---|---|
| 판정 위치 | 캐릭터 앞의 정해진 상자 | **칼날 자체**를 따라 매 프레임 검사 |
| 판정 시간 | 데이터에 적은 초 | 동작 클립에 단 **애니메이션 이벤트** |

칼날을 따라 검사하면 동작을 바꿔도 판정이 저절로 따라갑니다. 판정 시간을 이벤트로 정하면 동작을 보면서 칼이 몸 앞을 지나는 바로 그 프레임에 켤 수 있습니다.

### 17-2 맞는 쪽 옮겨 오기

2D 과정 Chapter 18~19의 "맞을 수 있는 대상" 약속과 체력 컴포넌트를 `Scripts/Combat`에 옮깁니다. 방향이 `Vector3`가 된 것 말고는 같습니다. 방패 방어(`BlockFilter`)는 이 게임에서 쓰지 않으므로 뺐습니다.

```csharp
namespace Lantern.Combat
{
    public interface IDamageable
    {
        bool IsDead { get; }

        /// <returns>실제로 피해가 들어갔으면 true (무적, 사망 등으로 막히면 false)</returns>
        bool TakeDamage(in DamageInfo info);
    }
}
```

```csharp
using UnityEngine;

namespace Lantern.Combat
{
    public readonly struct DamageInfo
    {
        public readonly int Amount;
        /// <summary>밀려날 방향 (바닥과 나란하고 길이 1). 보통 공격자 → 피격자 방향.</summary>
        public readonly Vector3 Direction;
        public readonly float Knockback;
        public readonly GameObject Source;

        public DamageInfo(int amount, Vector3 direction, float knockback, GameObject source)
        {
            Amount = amount;
            Direction = direction;
            Knockback = knockback;
            Source = source;
        }
    }
}
```

```csharp
using System;
using UnityEngine;

namespace Lantern.Combat
{
    /// <summary>
    /// 체력과 무적 시간을 관리한다. 피격 반응은 Damaged 이벤트를 구독해서 처리한다.
    /// </summary>
    public sealed class Health : MonoBehaviour, IDamageable
    {
        [SerializeField, Min(1)] int maxHealth = 100;
        [Tooltip("피격 후 무적 시간")]
        [SerializeField, Min(0f)] float invincibleAfterHit;

        public int Max => maxHealth;
        public int Current { get; private set; }
        public bool IsDead => Current <= 0;
        public float InvincibleUntil { get; set; } = float.NegativeInfinity;
        public bool IsInvincible => Time.time < InvincibleUntil;

        public event Action<DamageInfo> Damaged;
        public event Action Died;
        public event Action<int, int> Changed;

        void Awake() => Current = maxHealth;

        public bool TakeDamage(in DamageInfo info)
        {
            if (IsDead || IsInvincible)
                return false;

            Current = Mathf.Max(0, Current - info.Amount);
            InvincibleUntil = Time.time + invincibleAfterHit;
            Changed?.Invoke(Current, maxHealth);
            Damaged?.Invoke(info);

            if (IsDead)
                Died?.Invoke();
            return true;
        }

        public void ResetHealth()
        {
            Current = maxHealth;
            InvincibleUntil = float.NegativeInfinity;
            Changed?.Invoke(Current, maxHealth);
        }
    }
}
```

코드의 뜻은 2D 과정 Chapter 18~19의 설명과 같습니다. 처음 보는 줄이 있으면 그 장을 다시 봅니다.

### 17-3 손에 칼 쥐기

Chapter 15에서 등불을 엉덩이 뼈의 자식으로 달았던 것처럼, 칼은 오른손 뼈에 답니다. 뼈의 자식으로 둔 물체를 **소켓**(Socket)에 끼운다고도 합니다.

1. `Player/Visual`을 펼쳐 오른손 뼈를 찾는다. 이름은 모델마다 다르지만 `RightHand`, `hand_r`처럼 손을 뜻하는 이름이다. KayKit 모험가에는 무기를 쥐는 자리로 만들어 둔 `handslot.r` 뼈가 `wrist.r > hand.r` 아래에 있다. 찾기 어려우면 Hierarchy 검색창에 `hand`를 적는다.
2. `handslot.r` 아래에 빈 오브젝트 `WeaponSocket`을 만든다.
3. `KayKit_Adventurers/KayKit_Adventurers_2.0_FREE/Assets/fbx(unity)/sword_1handed.fbx`를 `WeaponSocket`의 자식으로 넣고 이름을 `Sword`로 바꾼다. 자식으로 넣어도 레이어는 따라 바뀌지 않으므로 `Sword`의 Layer를 `Player`로 바꾸고, 자식에게도 바꿀지 물으면 **Yes, change children**을 누른다. 그래야 레이어로 플레이어를 고르거나 뺄 때 칼도 몸과 함께 다뤄진다.
4. `WeaponSocket`과 `Sword`의 Position과 Rotation을 모두 (0, 0, 0)으로 둔다. `handslot.r`은 무기를 쥐는 자리로 만든 뼈라서 KayKit 모험가는 이대로 손잡이가 손에 맞는다.
5. 다른 모델을 써서 손잡이가 어긋나면, 실행해 캐릭터가 가만히 서 있는 동안 Scene 뷰에서 `WeaponSocket`의 Position과 Rotation을 조금씩 바꿔 손잡이가 손바닥 안에 오게 맞춘다. 실행 중에 바꾼 값은 멈추면 사라지므로, 멈추기 전에 `WeaponSocket`의 Transform 오른쪽 위 점 세 개 메뉴에서 **Copy > Component**를 누르고, 멈춘 뒤 같은 메뉴의 **Paste > Component Values**로 되살린다.

![손에 쥔 칼: 1 Hierarchy의 오른손 뼈 아래 WeaponSocket과 Sword, 2 Scene 뷰에서 본 손에 쥔 칼, 3 칼날의 Base와 Tip을 감싼 노란 공](./img/17-weapon-socket.png)

소켓을 따로 둔 이유는 나중에 다른 무기로 바꿀 때 무기만 갈아 끼우면 되게 하려는 것입니다. 위치와 각도 맞추기는 소켓이 맡고, 무기 모델은 소켓 아래 (0, 0, 0)에 둡니다.

### 17-4 칼날을 따라 검사하기

칼날의 손잡이 쪽 끝과 칼끝에 빈 오브젝트 `Base`, `Tip`을 `Sword`의 자식으로 둡니다. 이 두 점을 잇는 캡슐 안에 들어온 적을 찾습니다. 2D 과정의 `OverlapBox`를 3D의 **`OverlapCapsuleNonAlloc`** 으로 바꾼 것입니다.

`Scripts/Combat`에 `WeaponHitbox`를 만들어 `Sword`에 붙입니다.

```csharp
using System.Collections.Generic;
using UnityEngine;

namespace Lantern.Combat
{
    /// <summary>
    /// 칼날(Base~Tip)을 따라 캡슐 모양으로 겹침을 검사한다. Begin~End 사이에 같은 대상은 한 번만 때린다.
    /// </summary>
    public sealed class WeaponHitbox : MonoBehaviour
    {
        static readonly Collider[] Buffer = new Collider[16];

        [SerializeField] Transform basePoint;
        [SerializeField] Transform tipPoint;
        [SerializeField, Min(0.01f)] float radius = 0.15f;
        [SerializeField] LayerMask targetLayers;

        readonly HashSet<IDamageable> hitThisSwing = new HashSet<IDamageable>();
        bool active;
        int damage;
        float knockback;
        GameObject owner;

        public void Begin(int damage, float knockback, GameObject owner)
        {
            this.damage = damage;
            this.knockback = knockback;
            this.owner = owner;
            hitThisSwing.Clear();
            active = true;
        }

        public void End() => active = false;

        void Update()
        {
            if (!active)
                return;

            int count = Physics.OverlapCapsuleNonAlloc(basePoint.position, tipPoint.position, radius,
                Buffer, targetLayers, QueryTriggerInteraction.Ignore);

            for (int i = 0; i < count; i++)
            {
                IDamageable target = Buffer[i].GetComponentInParent<IDamageable>();
                if (target == null || target.IsDead || !hitThisSwing.Add(target))
                    continue;

                Vector3 direction = Buffer[i].transform.position - owner.transform.position;
                direction.y = 0f;
                target.TakeDamage(new DamageInfo(damage, direction.normalized, knockback, owner));
            }
        }

        void OnDrawGizmos()
        {
            if (basePoint == null || tipPoint == null)
                return;

            Gizmos.color = active ? Color.red : Color.yellow;
            Gizmos.DrawWireSphere(basePoint.position, radius);
            Gizmos.DrawWireSphere(tipPoint.position, radius);
            Gizmos.DrawLine(basePoint.position, tipPoint.position);
        }
    }
}
```

#### 코드 해석

- `Physics.OverlapCapsuleNonAlloc(점1, 점2, 반지름, 결과 배열, 레이어, 트리거 처리)`: 두 점을 잇는 막대에 반지름만큼 살을 붙인 캡슐 안에 걸친 콜라이더를 찾습니다. Chapter 16의 `OverlapSphereNonAlloc`과 쓰는 법이 같습니다.
- `GetComponentInParent<IDamageable>()`: 맞은 콜라이더나 그 부모에서 `IDamageable`을 찾습니다. 콜라이더가 몸의 자식에 붙어 있어도 체력을 찾을 수 있습니다.
- `hitThisSwing.Add(target)`: 2D 과정과 같은 "한 번 휘두를 때 한 번만" 장치입니다. `Begin`에서 비웁니다.
- `direction.y = 0f`: 넉백은 바닥과 나란하게 밀어야 하므로 높이를 지웁니다. Chapter 04부터 계속 쓰는 방법입니다.
- `OnDrawGizmos`: 판정이 꺼져 있으면 노랑, 켜져 있으면 빨강으로 칼날 캡슐을 그립니다. `Selected`가 붙지 않아 선택하지 않아도 보입니다.

**Target Layers**에는 `Enemy`를 고릅니다. `Base`와 `Tip`을 칸에 넣고, Radius를 칼날 두께에 맞춥니다.

> 칼을 아주 빨리 휘두르면 한 프레임 사이에 칼날이 적을 건너뛸 수 있습니다. 대부분은 반지름을 조금 키우는 것으로 충분합니다. 더 정확하게 하려면 지난 프레임 칼날 위치에서 이번 프레임 위치까지 휩쓴 면을 검사해야 하는데, 이 과정에서는 다루지 않습니다.

### 17-5 공격 수치

2D 과정처럼 콤보 단계마다 수치를 데이터에 둡니다. 판정 시간은 애니메이션 이벤트가 맡으므로 데이터에는 피해, 넉백, 단계가 끝나는 시간만 남습니다. `Scripts/Player`에 만듭니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Player
{
    [Serializable]
    public struct AttackStep
    {
        [Min(0)] public int Damage;
        [Min(0f)] public float Knockback;
        [Tooltip("이 단계를 시작하고 이동으로 돌아갈 때까지의 시간")]
        [Min(0.05f)] public float Duration;
    }

    [CreateAssetMenu(fileName = "PlayerCombatData", menuName = "Lantern/Player Combat Data")]
    public sealed class PlayerCombatData : ScriptableObject
    {
        public AttackStep[] Combo =
        {
            new AttackStep { Damage = 10, Knockback = 2f, Duration = 0.7f },
            new AttackStep { Damage = 12, Knockback = 2f, Duration = 0.65f },
            new AttackStep { Damage = 20, Knockback = 5f, Duration = 0.9f },
        };
    }
}
```

`_Lantern/Data`에 `PlayerCombatData` 에셋을 만듭니다.

`Duration`은 17-6에서 다는 `ComboOpen` 이벤트보다 늦게 끝나야 합니다. 먼저 끝나면 이벤트가 오기 전에 이동 상태로 돌아가 다음 단계로 넘어가지 못하고 1타만 되풀이됩니다. 반대로 다음 단계가 있는 1타와 2타는 Animator의 공격 상태보다 먼저 끝나야 합니다. Animator가 먼저 `Locomotion`으로 돌아가면, 코드는 2타로 넘어가도 `Attack1 → Attack2` 전이를 탈 수 없어 칼을 휘두르지 않습니다. `Attack1`과 `Attack2` 클립은 약 1초이고 Speed가 1.5라서 0.7초쯤에 끝나므로, 17-8에서 Exit Time을 1로 둡니다. 3타는 이어질 단계가 없어 이 제한을 받지 않습니다.

### 17-6 판정 이벤트 달기

`Rig_Medium_CombatMelee.fbx` 안의 한 손 공격 클립 셋 `Melee_1H_Attack_Chop`(1타), `Melee_1H_Attack_Slice_Diagonal`(2타), `Melee_1H_Attack_Stab`(3타)을 Chapter 11의 구르기처럼 설정합니다. 아래에서는 셋을 차례로 `Attack1`, `Attack2`, `Attack3`이라고 부릅니다. Loop Time은 끄고, Root Transform Rotation과 Position (Y)는 Bake하고, Position (XZ)는 Bake하지 않아 동작에 든 이동만 몸에 전합니다. Based Upon은 세 칸 모두 `Original`로 바꿉니다.

그다음 각 클립에 Chapter 11-6의 방법으로 이벤트 셋을 답니다. Function은 모두 `AnimEvent`이고 String만 다릅니다.

| String | 다는 곳 | Attack1 | Attack2 | Attack3 |
|---|---|---|---|---|
| `HitStart` | 들어 올린 칼이 앞으로 내려오기 시작하는 프레임 | 0:50 | 0:37 | 0:24 |
| `HitEnd` | 칼이 다 지나간 프레임 | 0:70 | 0:55 | 0:50 |
| `ComboOpen` | `HitEnd` 바로 뒤. 이때부터 다음 공격으로 넘어갈 수 있다 | 0:72 | 0:58 | 없음 |

숫자는 Events 눈금에서 읽는 위치이고, 클립 전체 길이를 1:00으로 본 비율입니다. 0:50은 0.5초나 50프레임이 아니라 클립의 50% 지점입니다. 미리보기 창 아래에는 시간, 퍼센트, 프레임이 함께 나오므로 시간 막대를 맞출 때는 퍼센트를 봅니다. 칼을 들어 올리는 동안에 `HitStart`를 달면 판정이 켜져 있어도 칼날이 적의 머리 위에 있어서 맞지 않습니다. 미리보기 창에서 칼이 내려오는 순간을 직접 확인하고 답니다.

![Attack1(Melee_1H_Attack_Chop)의 Events: 1 칼이 내려오기 시작하는 HitStart, 2 칼이 다 지나간 HitEnd, 3 바로 뒤의 ComboOpen, 4 공격 동작을 재생해 볼 수 있는 미리보기 창](./img/17-attack-events.png)

`Attack3`는 마지막 단계라서 `ComboOpen`이 없어도 됩니다.

### 17-7 공격 상태

입력에 `Attack` 액션(Button, `Left Button [Mouse]`와 `Button West [Gamepad]`)을 만들고 `PlayerInputReader`에 `AttackPressed`를 `JumpPressed`와 같은 방법으로 더합니다. `OnEnable`에 `attackAction.action.Enable();`도 더하고, Inspector의 **Attack Action** 칸에 `Gameplay/Attack`을 넣습니다.

`PlayerController`에는 공격에 필요한 칸과 상태를 더합니다.

```csharp
using Lantern.Combat;
```

```csharp
[SerializeField] PlayerCombatData combatData;
[SerializeField] WeaponHitbox weapon;

public PlayerCombatData CombatData => combatData;
public WeaponHitbox Weapon => weapon;
public Health Health { get; private set; }
public PlayerAttackState AttackState { get; private set; }
```

`Awake`에 두 줄을 더합니다.

```csharp
Health = GetComponent<Health>();
AttackState = new PlayerAttackState(this);
```

`Scripts/Player`에 `PlayerAttackState`를 만듭니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Player
{
    public sealed class PlayerAttackState : PlayerState
    {
        int step;
        float endTime;
        bool comboOpen;
        bool buffered;

        public PlayerAttackState(PlayerController player) : base(player) { }

        public event Action<int> StepStarted;

        public override void Enter()
        {
            Player.AnimatorRelay.EventFired += OnAnimationEvent;
            Player.StopImmediately();
            Player.UseRootMotion = true;
            StartStep(0);
        }

        public override void Exit()
        {
            Player.AnimatorRelay.EventFired -= OnAnimationEvent;
            Player.Weapon.End();
            Player.UseRootMotion = false;
        }

        public override void Tick()
        {
            if (Player.Input.AttackPressed)
                buffered = true;

            bool hasNext = step + 1 < Player.CombatData.Combo.Length;
            if (comboOpen && buffered && hasNext)
            {
                StartStep(step + 1);
                return;
            }

            if (Time.time >= endTime)
                ReturnToMovement();
        }

        void StartStep(int index)
        {
            step = index;
            comboOpen = false;
            buffered = false;
            Player.Weapon.End();
            Player.SnapFacing(Player.GetMoveDirection());
            endTime = Time.time + Player.CombatData.Combo[index].Duration;
            StepStarted?.Invoke(index);
        }

        void OnAnimationEvent(string eventName)
        {
            AttackStep current = Player.CombatData.Combo[step];
            switch (eventName)
            {
                case "HitStart":
                    Player.Weapon.Begin(current.Damage, current.Knockback, Player.gameObject);
                    break;
                case "HitEnd":
                    Player.Weapon.End();
                    break;
                case "ComboOpen":
                    comboOpen = true;
                    break;
            }
        }
    }
}
```

#### 코드 해석

- `Enter`/`Exit`에서 이벤트를 구독하고 해제합니다. 공격 상태일 때만 `HitStart` 같은 이벤트에 반응합니다. 다른 상태에서 이벤트가 들어와도 판정이 켜지지 않습니다.
- `buffered`: 2D 과정의 **입력 버퍼**입니다. 콤보를 이을 수 있는 순간보다 조금 일찍 눌러도 기억해 두었다가, `ComboOpen`이 오면 다음 단계로 넘깁니다.
- `StartStep`: 단계마다 누르고 있는 방향으로 돌아서서 휘두릅니다. 적 쪽으로 방향을 고쳐 가며 콤보를 이을 수 있습니다. 앞 단계의 판정이 켜진 채 넘어오지 않도록 먼저 끕니다.
- `Exit`에서 `Weapon.End()`를 꼭 부릅니다. 공격 도중 맞아서 다른 상태로 바뀌면 `HitEnd` 이벤트가 오지 않으므로, 여기서 끄지 않으면 칼날 판정이 켜진 채로 남습니다.
- `UseRootMotion = true`: 휘두르는 동안에는 걷던 속도로 미끄러지지 않고 동작에 든 이동만 따릅니다. 이 세 클립은 제자리에서 휘두르는 동작이라 거의 나아가지 않습니다. 앞으로 내딛는 클립으로 바꾸면 코드를 고치지 않아도 그만큼 나아갑니다.

`PlayerGroundedState.Tick`의 구르기 갈래 위에 공격 갈래를 넣습니다.

```csharp
if (Player.Input.AttackPressed)
{
    Player.StateMachine.ChangeState(Player.AttackState);
    return;
}
```

컴파일이 끝나면 `Player`의 `PlayerController`에서 **Combat Data** 칸에 `PlayerCombatData` 에셋을, **Weapon** 칸에 `Sword`를 넣습니다. 비워 두면 공격하는 순간 빈 참조 오류가 납니다.

### 17-8 애니메이션 잇기

`PlayerAnimator`에 `Attack` 트리거와 `Combo` 정수(Int) 파라미터를 만들고, `Attack1`, `Attack2`, `Attack3` 상태를 만듭니다. 세 상태의 **Speed**는 1.5로 둡니다. 원래 빠르기로는 버튼을 누르고 0.5초가 지나야 칼이 내려와 답답합니다. 이벤트는 클립 안의 위치에 달려 있으므로 재생 속도를 바꿔도 칼과 함께 빨라집니다.

| 전이 | 조건 | Has Exit Time | Duration |
|---|---|---|---|
| Locomotion → Attack1 | `Attack`, `Combo` Equals 1 | 끔 | 0.05 |
| JumpLand → Attack1 | `Attack`, `Combo` Equals 1 | 끔 | 0.05 |
| Attack1 → Attack2 | `Attack`, `Combo` Equals 2 | 끔 | 0.1 |
| Attack2 → Attack3 | `Attack`, `Combo` Equals 3 | 끔 | 0.1 |
| Attack1, Attack2 → Locomotion | 없음 | 켬, Exit Time 1 | 0.2 |
| Attack3 → Locomotion | 없음 | 켬, Exit Time 0.8 | 0.2 |

`JumpLand → Attack1`은 Chapter 12의 `JumpLand → Roll`과 같은 이유로 둡니다. 이 전이가 없으면 착지하자마자 공격했을 때 착지 동작이 끝난 뒤에야 칼을 휘두르고, `HitStart`가 오기 전에 공격 상태의 시간이 끝나 버려 칼이 적을 지나가도 맞지 않습니다.

`PlayerAnimation`에 단계가 시작될 때 파라미터를 보내는 코드를 더합니다.

```csharp
static readonly int AttackId = Animator.StringToHash("Attack");
static readonly int ComboId = Animator.StringToHash("Combo");
```

```csharp
void Start()
{
    player.StateMachine.StateChanged += OnStateChanged;
    player.AttackState.StepStarted += OnAttackStep;
}

void OnAttackStep(int index)
{
    animator.SetInteger(ComboId, index + 1);
    animator.SetTrigger(AttackId);
}
```

`OnDestroy`에도 `player.AttackState.StepStarted -= OnAttackStep;`을 더합니다.

### 17-9 구르기 무적

구르기로 공격을 피할 수 있게, 구르기를 시작하면 잠깐 무적이 되게 합니다. `PlayerMovementData`의 Roll 아래에 수치를 더합니다.

```csharp
[Tooltip("구르기 시작부터 무적인 시간")]
[Min(0f)] public float RollInvincibleTime = 0.4f;
```

`PlayerRollState.Enter`의 마지막에 더합니다.

```csharp
float until = Time.time + Player.Data.RollInvincibleTime;
Player.Health.InvincibleUntil = Mathf.Max(Player.Health.InvincibleUntil, until);
```

2D 과정에서 설명한 대로 무적은 "끝나는 시각"으로 저장하므로, 피격 무적이 더 길게 남아 있으면 그쪽을 지킵니다. `Player`에 `Health`를 붙이고 Max Health를 100, Invincible After Hit을 0.5로 둡니다.

### 17-10 허수아비로 시험하기

1. Capsule로 허수아비를 만들어 이름을 `TrainingDummy`로 짓고, Layer를 `Enemy`로 둔다.
2. `Health`를 붙이고 Max Health를 50으로 둔다.
3. `Scripts/Combat`에 아래 `DamageLogger`를 만들어 붙인다.

```csharp
using Lantern.Combat;
using UnityEngine;

/// <summary>시험용. 맞을 때마다 남은 체력을 Console에 찍는다.</summary>
[RequireComponent(typeof(Health))]
public sealed class DamageLogger : MonoBehaviour
{
    Health health;

    void Awake()
    {
        health = GetComponent<Health>();
        health.Damaged += info => Debug.Log($"{name}: {info.Amount} 피해, 남은 체력 {health.Current}");
        health.Died += () => Debug.Log($"{name}: 쓰러짐");
    }
}
```

#### 코드 해석

- `info => Debug.Log(...)`: C# 과정에서 배운 **람다**입니다. 이 자리에서 바로 만든 짧은 함수를 이벤트에 등록합니다. 시험용이라 해제는 생략했습니다. 허수아비가 사라지면 이벤트도 함께 사라집니다.

실행해 허수아비 앞에서 왼쪽 버튼을 눌러 봅니다. 칼날 기즈모가 빨갛게 변하는 동안 허수아비에 닿으면 Console에 피해가 찍힙니다. 버튼을 박자에 맞춰 세 번 누르면 3타 콤보가 이어지고, 콤보 한 번(10 + 12 + 20)으로 42가 깎이고, 다음 콤보의 첫 공격에서 체력이 0이 되어 Console에 `쓰러짐`이 찍힙니다. 허수아비는 쓰러지는 동작이 없어 그대로 서 있고, 그 뒤로는 때려도 기록이 찍히지 않습니다. 다시 시험하려면 실행을 멈췄다가 다시 시작합니다.

![허수아비 시험: 1 빨갛게 변한 칼날 판정 캡슐이 허수아비를 지나는 모습, 2 Console의 피해와 남은 체력 기록](./img/17-dummy-test.png)

### 17-11 따라하기 — 3타 콤보

1. `IDamageable`, `DamageInfo`, `Health`를 `Scripts/Combat`에 만든다.
2. 오른손 뼈에 `WeaponSocket`과 `Sword`를 달고 `Sword`의 Layer를 `Player`로 바꾼다. 칼날에 `Base`, `Tip`을 둔 뒤 `WeaponHitbox`를 붙인다. Target Layers는 `Enemy`.
3. `PlayerCombatData` 스크립트와 에셋을 만든다.
4. `Attack1~3` 클립을 루트 모션용으로 설정하고 `HitStart`, `HitEnd`, `ComboOpen` 이벤트를 단다.
5. `Attack` 액션, `PlayerAttackState`, 지상 상태의 공격 갈래를 더하고, `PlayerInputReader`의 Attack Action과 `PlayerController`의 Combat Data, Weapon 칸을 채운다. Animator 상태와 전이, `PlayerAnimation`의 단계 처리도 더한다.
6. `Player`에 `Health`를 붙이고 구르기 무적을 넣는다.
7. 허수아비로 콤보와 피해를 확인한다. 박자를 놓치면 콤보가 끊기는지도 확인한다.

2D 과정 Chapter 20의 히트스톱과 화면 흔들림은 3D에서도 그대로 씁니다. 연습문제 3에서 직접 붙여 봅니다.

## 연습문제

### 1. 무기 판정 끄기 누락

`PlayerAttackState.Exit`에서 `Player.Weapon.End()`를 지우면 어떤 상황에서 어떤 문제가 생기는지 쓰세요.

<details><summary>정답</summary>

공격 도중 `HitEnd` 전에 다른 상태로 바뀌면 판정이 켜진 채 남습니다. 그러면 걷기만 해도 칼에 닿은 적이 맞습니다.

</details>

### 2. 3타 수치 바꾸기

3타째의 피해를 30으로, 끝나는 시간을 1초로 바꾸려면 무엇을 고치면 되는지 쓰세요.

- 조건: 코드는 고치지 않는다

<details><summary>정답</summary>

`PlayerCombatData` 에셋의 Combo[2]에서 Damage와 Duration만 바꿉니다.

</details>

### 3. 히트스톱 붙이기

2D 과정 Chapter 20의 히트스톱을 이 게임에 붙이려면 어느 이벤트를 구독해 무엇을 하면 되는지 쓰세요.

- 출력: 구독할 이벤트와 하는 일

<details><summary>정답</summary>

허수아비나 적의 `Health.Damaged`를 구독합니다. 맞을 때 `Time.timeScale`을 0으로 멈췄다가, 멈춰도 흐르는 실제 시간(`Time.unscaledTime`)으로 0.05초쯤 잰 뒤 원래 값으로 되돌립니다.

</details>

---

[<< 이전 문서](./16-physics-3d.md) / [다음 문서 >>](./18-aim-projectile.md)

[상위 문서로 돌아가기](./README.md)

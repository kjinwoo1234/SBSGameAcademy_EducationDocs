# Chapter 20 적 AI: 시야, 순찰, 추격

## 학습 목표

- 거리, 시야각, 가림 검사 세 단계로 적이 플레이어를 "보았는지" 판정할 수 있다.
- 순찰, 추격, 공격, 피격, 사망을 상태로 나누고 NavMesh Agent를 상태마다 다르게 다룰 수 있다.
- 근접 적과 원거리 적을 같은 코드에 데이터와 애니메이션 이벤트만 바꿔 만들 수 있다.
- 플레이어에게 피격 상태와 사망 상태를 더해 적의 공격에 반응하게 할 수 있다.

## 본문

### 20-1 적의 머리

2D 과정 Chapter 21~22에서 해골을 순찰, 추적, 공격 상태로 나눴습니다. 3D 해골도 같은 생각으로 만듭니다. 바뀌는 것은 세 가지입니다.

| 바뀌는 것 | 2D 과정 | 3D 과정 |
|---|---|---|
| 움직임 | Rigidbody 2D 속도 | Chapter 19의 NavMesh Agent |
| 시야 | 앞쪽 거리와 광선 | 거리, **시야각**, 광선 |
| 공격 판정 | 상자 판정 | Chapter 17의 칼날 판정과 Chapter 18의 투사체 |

```text
            플레이어를 봤다
 [순찰] ───────────────────▶ [추격] ── 공격 거리 안 ──▶ [공격]
   ▲                          │  ▲                       │
   └── 3초 동안 못 봤다 ───────┘  └──── 공격 끝 ──────────┘

 어느 상태에서든: 맞으면 [피격] → 끝나면 [추격],  체력 0이면 [사망]
```

### 20-2 적 수치

`Scripts/Enemies`에 `EnemyData`를 만듭니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Enemies
{
    [CreateAssetMenu(fileName = "EnemyData", menuName = "Lantern/Enemy Data")]
    public sealed class EnemyData : ScriptableObject
    {
        [Header("Sight")]
        [Min(0f)] public float SightRange = 12f;
        [Tooltip("정면 기준 좌우를 합친 시야 각도")]
        [Range(0f, 360f)] public float SightAngle = 120f;
        [Min(0f)] public float EyeHeight = 1.6f;
        [Tooltip("시야를 가리는 레이어")]
        public LayerMask ObstacleLayers;
        [Tooltip("이 시간 동안 못 보면 순찰로 돌아간다")]
        [Min(0f)] public float LoseSightTime = 3f;

        [Header("Move")]
        [Min(0f)] public float PatrolSpeed = 1.8f;
        [Min(0f)] public float ChaseSpeed = 4f;
        [Min(0f)] public float PatrolWaitTime = 1.5f;

        [Header("Attack")]
        [Min(0f)] public float AttackRange = 1.8f;
        [Tooltip("공격 상태가 이어지는 시간. 공격 동작 길이에 맞춘다")]
        [Min(0.1f)] public float AttackDuration = 1.2f;
        [Min(0f)] public float AttackCooldown = 1f;
        [Min(0)] public int AttackDamage = 10;
        [Min(0f)] public float AttackKnockback = 3f;

        [Header("Ranged (비워 두면 근접)")]
        public Projectile ProjectilePrefab;
        [Min(0f)] public float ProjectileSpeed = 18f;

        [Header("Hurt")]
        [Min(0.05f)] public float HurtDuration = 0.5f;
    }
}
```

`_Lantern/Data`에 `SkeletonWarriorData` 에셋을 만들고 **Obstacle Layers**에 `Default`, `Ground`를 고릅니다. 바위, 기둥, 지형 뒤에 숨으면 보이지 않게 됩니다.

### 20-3 시야 판정

사람의 눈은 앞쪽만 봅니다. 적이 등 뒤의 플레이어까지 알아채면 몰래 다가갈 수 없어 재미가 없습니다. "보았다"를 세 단계로 판정합니다.

```text
1. 거리: 시야 거리(12미터) 안인가
2. 각도: 정면에서 좌우 60도(시야각 120도의 절반) 안인가
3. 가림: 눈에서 플레이어 눈까지 광선을 쐈을 때 바위나 벽에 막히지 않는가
```

각도는 Chapter 08에서 쓴 `Vector3.Angle`로 구합니다. 적의 앞 방향과 플레이어 쪽 방향 사이 각도입니다. 가림은 `Physics.Linecast`로 봅니다. 두 점을 잇는 선분에 무언가 걸리면 `true`를 돌려주는 Raycast입니다. 아래 코드는 20-5의 `EnemyController` 안에 들어갑니다.

```csharp
public bool CanSeeTarget()
{
    if (Target == null)
        return false;

    Vector3 eye = transform.position + Vector3.up * data.EyeHeight;
    Vector3 targetEye = Target.position + Vector3.up * 1.5f;
    Vector3 toTarget = targetEye - eye;

    if (toTarget.magnitude > data.SightRange)
        return false;

    Vector3 flat = new Vector3(toTarget.x, 0f, toTarget.z);
    if (Vector3.Angle(transform.forward, flat) > data.SightAngle * 0.5f)
        return false;

    return !Physics.Linecast(eye, targetEye, data.ObstacleLayers, QueryTriggerInteraction.Ignore);
}
```

#### 코드 해석

- 계산이 싼 것부터 검사합니다. 거리와 각도는 숫자 계산뿐이고, 광선은 물리 세계를 뒤져야 해서 비쌉니다. 앞에서 걸러지면 광선을 쏘지 않습니다.
- `flat`: 각도는 바닥 평면에서 잽니다. 높이까지 넣으면 플레이어가 언덕 위에 있을 때 각도가 커져 정면인데도 못 보게 됩니다.
- `Physics.Linecast(시작, 끝, 레이어, 트리거 처리)`: 두 점 사이에 그 레이어의 콜라이더가 있으면 `true`입니다. 막힌 것이 없어야 보이므로 앞에 `!`를 붙입니다.

### 20-4 애니메이션 이벤트 받기

적도 Chapter 17의 공격 동작과 이벤트를 씁니다. 플레이어의 `PlayerAnimatorRelay`처럼 Animator와 같은 오브젝트에서 이벤트를 받아 넘길 스크립트가 필요합니다. 적은 루트 모션을 쓰지 않으므로 이벤트만 받는 짧은 스크립트를 만들어 해골의 `Visual`에 붙입니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Enemies
{
    /// <summary>Animator가 붙은 오브젝트에서 애니메이션 이벤트를 받아 넘긴다.</summary>
    public sealed class EnemyAnimationEvents : MonoBehaviour
    {
        public event Action<string> EventFired;

        public void AnimEvent(AnimationEvent animationEvent)
        {
            if (animationEvent.animatorClipInfo.weight < 0.5f)
                return;

            EventFired?.Invoke(animationEvent.stringParameter);
        }
    }
}
```

함수 이름이 Chapter 11과 같은 `AnimEvent`라서, 플레이어용으로 이벤트를 달아 둔 `Attack1` 클립(`Rig_Medium_CombatMelee.fbx`의 `Melee_1H_Attack_Chop`)을 해골에게 그대로 쓸 수 있습니다. 해골은 `ComboOpen` 이벤트를 받아도 무시합니다.

### 20-5 EnemyController

적의 몸입니다. 상태가 부를 함수와 피격, 사망, 이벤트 처리를 모아 둡니다.

```csharp
using Lantern.Combat;
using Lantern.Core;
using UnityEngine;
using UnityEngine.AI;

namespace Lantern.Enemies
{
    [RequireComponent(typeof(NavMeshAgent), typeof(Health))]
    public sealed class EnemyController : MonoBehaviour
    {
        static readonly int SpeedId = Animator.StringToHash("Speed");
        static readonly int AttackId = Animator.StringToHash("Attack");
        static readonly int HitId = Animator.StringToHash("Hit");
        static readonly int DieId = Animator.StringToHash("Die");

        [SerializeField] EnemyData data;
        [SerializeField] Animator animator;
        [SerializeField] EnemyAnimationEvents animationEvents;
        [Tooltip("근접 적의 무기. 원거리 적은 비워 둔다")]
        [SerializeField] WeaponHitbox weapon;
        [Tooltip("원거리 적의 투사체가 나가는 곳. 근접 적은 비워 둔다")]
        [SerializeField] Transform muzzle;
        [SerializeField] Transform[] waypoints;

        public EnemyData Data => data;
        public NavMeshAgent Agent { get; private set; }
        public Health Health { get; private set; }
        public Transform Target { get; private set; }
        public Transform[] Waypoints => waypoints;
        public float LastSeenTime { get; set; } = float.NegativeInfinity;
        public Vector3 LastSeenPosition { get; set; }

        public StateMachine StateMachine { get; } = new StateMachine();
        public EnemyPatrolState PatrolState { get; private set; }
        public EnemyChaseState ChaseState { get; private set; }
        public EnemyAttackState AttackState { get; private set; }
        public EnemyHurtState HurtState { get; private set; }
        public EnemyDeadState DeadState { get; private set; }

        void Awake()
        {
            Agent = GetComponent<NavMeshAgent>();
            Health = GetComponent<Health>();

            GameObject player = GameObject.FindWithTag("Player");
            Target = player != null ? player.transform : null;

            PatrolState = new EnemyPatrolState(this);
            ChaseState = new EnemyChaseState(this);
            AttackState = new EnemyAttackState(this);
            HurtState = new EnemyHurtState(this);
            DeadState = new EnemyDeadState(this);
        }

        void OnEnable()
        {
            Health.Damaged += OnDamaged;
            Health.Died += OnDied;
            animationEvents.EventFired += OnAnimationEvent;
        }

        void OnDisable()
        {
            Health.Damaged -= OnDamaged;
            Health.Died -= OnDied;
            animationEvents.EventFired -= OnAnimationEvent;
        }

        void Start() => StateMachine.Initialize(PatrolState);

        void Update()
        {
            StateMachine.Tick();
            animator.SetFloat(SpeedId, Agent.velocity.magnitude, 0.1f, Time.deltaTime);
        }

        // 20-3의 CanSeeTarget이 여기에 들어간다.

        public void RememberTarget()
        {
            LastSeenTime = Time.time;
            LastSeenPosition = Target.position;
        }

        public float DistanceToTarget() => Vector3.Distance(transform.position, Target.position);

        public void FaceTarget(float degreesPerSecond)
        {
            Vector3 toTarget = Target.position - transform.position;
            toTarget.y = 0f;
            if (toTarget.sqrMagnitude < 0.0001f)
                return;

            Quaternion look = Quaternion.LookRotation(toTarget);
            transform.rotation = Quaternion.RotateTowards(transform.rotation, look, degreesPerSecond * Time.deltaTime);
        }

        public void PlayAttack() => animator.SetTrigger(AttackId);
        public void PlayHit() => animator.SetTrigger(HitId);
        public void PlayDie() => animator.SetTrigger(DieId);

        public void StopWeapon()
        {
            if (weapon != null)
                weapon.End();
        }

        void OnDamaged(DamageInfo info)
        {
            if (Health.IsDead)
                return;

            HurtState.Begin(info);
            StateMachine.ChangeState(HurtState);
        }

        void OnDied() => StateMachine.ChangeState(DeadState);

        void OnAnimationEvent(string eventName)
        {
            if (StateMachine.CurrentState != AttackState)
                return;

            switch (eventName)
            {
                case "HitStart":
                    if (weapon != null)
                        weapon.Begin(data.AttackDamage, data.AttackKnockback, gameObject);
                    break;
                case "HitEnd":
                    StopWeapon();
                    break;
                case "Shoot":
                    Shoot();
                    break;
            }
        }

        void Shoot()
        {
            if (data.ProjectilePrefab == null || muzzle == null)
                return;

            Vector3 aim = Target.position + Vector3.up * 1.2f;
            Vector3 direction = (aim - muzzle.position).normalized;
            Projectile projectile = Instantiate(data.ProjectilePrefab, muzzle.position, Quaternion.identity);
            projectile.Launch(direction, data.ProjectileSpeed, data.AttackDamage, gameObject);
        }

        void OnDrawGizmosSelected()
        {
            if (data == null)
                return;

            Vector3 eye = transform.position + Vector3.up * data.EyeHeight;
            Vector3 left = Quaternion.Euler(0f, -data.SightAngle * 0.5f, 0f) * transform.forward;
            Vector3 right = Quaternion.Euler(0f, data.SightAngle * 0.5f, 0f) * transform.forward;

            Gizmos.color = Color.yellow;
            Gizmos.DrawLine(eye, eye + left * data.SightRange);
            Gizmos.DrawLine(eye, eye + right * data.SightRange);
            Gizmos.color = Color.red;
            Gizmos.DrawWireSphere(transform.position, data.AttackRange);
        }
    }
}
```

#### 코드 해석

- `GameObject.FindWithTag("Player")`: 씬에서 태그가 `Player`인 오브젝트를 찾습니다. 적을 프리팹으로 여러 마리 놓을 때 하나하나 칸에 플레이어를 넣지 않아도 됩니다. 찾는 일은 느리므로 `Awake`에서 한 번만 합니다.
- `OnDamaged`: 맞으면 `HurtState.Begin`으로 이번 피격 정보를 넘긴 뒤 피격 상태로 바꿉니다. 이미 피격 상태일 때 또 맞으면 `ChangeState`는 같은 상태라서 아무 일도 하지 않지만, `Begin`이 시간을 다시 채워 피격이 이어집니다.
- `OnAnimationEvent`: 공격 상태일 때만 이벤트에 반응합니다. 무기가 있으면 칼날 판정을 켜고 끄고, `Shoot` 이벤트가 오면 투사체를 쏩니다. **근접과 원거리의 차이는 무기 칸, 발사 지점 칸, 데이터의 투사체 칸, 그리고 동작에 단 이벤트뿐**입니다.
- `if (weapon != null)`: `weapon?.Begin(...)`처럼 `?.`를 쓰지 않았습니다. Inspector에서 비워 둔 Unity 오브젝트 칸은 `?.`로는 비어 있다고 알아채지 못하는 경우가 있어서, Unity 오브젝트는 `!= null`로 검사합니다.
- `Quaternion.Euler(0f, 각도, 0f) * transform.forward`: 앞 방향을 y축으로 그 각도만큼 돌린 방향입니다. Chapter 04-2의 "회전 합치기"처럼 `*`를 쓰지만, 오른쪽에 회전 대신 방향(`Vector3`)을 두면 결과도 회전이 아니라 그만큼 돌린 방향이 됩니다. 회전은 항상 `*`의 왼쪽에 둡니다. 이렇게 구한 시야의 왼쪽 끝과 오른쪽 끝을 선으로 그립니다.

### 20-6 적의 상태

`Scripts/Enemies`에 공통 부모와 상태 다섯 개를 만듭니다.

```csharp
using Lantern.Core;

namespace Lantern.Enemies
{
    public abstract class EnemyState : IState
    {
        protected readonly EnemyController Enemy;

        protected EnemyState(EnemyController enemy) => Enemy = enemy;

        protected EnemyData Data => Enemy.Data;

        public virtual void Enter() { }
        public virtual void Exit() { }
        public virtual void Tick() { }

        protected void ChangeTo(IState next) => Enemy.StateMachine.ChangeState(next);
    }
}
```

**순찰**은 웨이포인트를 차례로 돌며, 도착하면 잠깐 서서 둘러봅니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class EnemyPatrolState : EnemyState
    {
        int index;
        bool waiting;
        float waitUntil;

        public EnemyPatrolState(EnemyController enemy) : base(enemy) { }

        public override void Enter()
        {
            Enemy.Agent.isStopped = false;
            Enemy.Agent.speed = Data.PatrolSpeed;
            waiting = false;
            GoToCurrent();
        }

        public override void Tick()
        {
            if (Enemy.CanSeeTarget())
            {
                Enemy.RememberTarget();
                ChangeTo(Enemy.ChaseState);
                return;
            }

            if (Enemy.Waypoints.Length == 0 || !Arrived())
                return;

            if (!waiting)
            {
                waiting = true;
                waitUntil = Time.time + Data.PatrolWaitTime;
                return;
            }

            if (Time.time >= waitUntil)
            {
                waiting = false;
                index = (index + 1) % Enemy.Waypoints.Length;
                GoToCurrent();
            }
        }

        bool Arrived() =>
            !Enemy.Agent.pathPending && Enemy.Agent.remainingDistance <= Enemy.Agent.stoppingDistance + 0.1f;

        void GoToCurrent()
        {
            if (Enemy.Waypoints.Length > 0)
                Enemy.Agent.SetDestination(Enemy.Waypoints[index].position);
        }
    }
}
```

#### 코드 해석

- `agent.pathPending`: 길을 아직 계산하는 중이면 `true`입니다. 계산이 끝나기 전에는 `remainingDistance`가 0으로 나올 수 있어서, 도착으로 착각하지 않게 먼저 확인합니다.
- `agent.remainingDistance`: 찾은 길을 따라 목적지까지 남은 거리입니다.
- `(index + 1) % Enemy.Waypoints.Length`: 마지막 웨이포인트 다음은 다시 0번으로 돌아갑니다. `%`는 나눈 나머지입니다.

**추격**은 플레이어를 마지막으로 본 곳으로 갑니다. 계속 보이면 그곳이 곧 플레이어 위치이고, 숨으면 숨은 자리까지 와서 두리번거리다 돌아갑니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class EnemyChaseState : EnemyState
    {
        const float RepathInterval = 0.25f;
        float nextRepathTime;

        public EnemyChaseState(EnemyController enemy) : base(enemy) { }

        public override void Enter()
        {
            Enemy.Agent.isStopped = false;
            Enemy.Agent.speed = Data.ChaseSpeed;
            nextRepathTime = 0f;
        }

        public override void Tick()
        {
            bool sees = Enemy.CanSeeTarget();
            if (sees)
                Enemy.RememberTarget();
            else if (Time.time - Enemy.LastSeenTime > Data.LoseSightTime)
            {
                ChangeTo(Enemy.PatrolState);
                return;
            }

            if (sees && Enemy.DistanceToTarget() <= Data.AttackRange && Enemy.AttackState.IsReady)
            {
                ChangeTo(Enemy.AttackState);
                return;
            }

            if (Time.time >= nextRepathTime)
            {
                Enemy.Agent.SetDestination(Enemy.LastSeenPosition);
                nextRepathTime = Time.time + RepathInterval;
            }
        }
    }
}
```

**공격**은 멈춰 서서 플레이어 쪽으로 몸을 돌리며 공격 동작을 재생합니다. 판정은 동작의 이벤트가 켭니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class EnemyAttackState : EnemyState
    {
        float endTime;
        float readyTime;

        public EnemyAttackState(EnemyController enemy) : base(enemy) { }

        public bool IsReady => Time.time >= readyTime;

        public override void Enter()
        {
            Enemy.Agent.isStopped = true;
            Enemy.Agent.updateRotation = false;
            Enemy.PlayAttack();
            endTime = Time.time + Data.AttackDuration;
        }

        public override void Exit()
        {
            Enemy.Agent.isStopped = false;
            Enemy.Agent.updateRotation = true;
            Enemy.StopWeapon();
            readyTime = Time.time + Data.AttackCooldown;
        }

        public override void Tick()
        {
            Enemy.FaceTarget(240f);

            if (Time.time >= endTime)
                ChangeTo(Enemy.ChaseState);
        }
    }
}
```

#### 코드 해석

- `agent.isStopped = true`: 찾은 길은 남겨 둔 채 걸음만 멈춥니다. `false`로 돌리면 이어서 걷습니다.
- `agent.updateRotation = false`: 에이전트가 몸을 돌리지 않게 하고, 공격 중에는 `FaceTarget`으로 직접 돌립니다. 둘 다 돌리면 몸이 떨립니다.
- `FaceTarget(240f)`: 1초에 240도로 플레이어를 따라 돕니다. 플레이어보다 느리게 돌아야 옆으로 구르거나 뒤로 돌아가 피할 수 있습니다.

**피격**은 넉백으로 밀려나며 잠깐 멈춥니다. 맞으면 플레이어가 어디 있는지 알아채게 합니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class EnemyHurtState : EnemyState
    {
        float endTime;
        Vector3 knockback;

        public EnemyHurtState(EnemyController enemy) : base(enemy) { }

        public void Begin(in DamageInfo info)
        {
            endTime = Time.time + Data.HurtDuration;
            knockback = info.Direction * info.Knockback;
            Enemy.PlayHit();
            Enemy.StopWeapon();
            Enemy.RememberTarget();
        }

        public override void Enter()
        {
            Enemy.Agent.isStopped = true;
            Enemy.Agent.updateRotation = false;
        }

        public override void Exit()
        {
            Enemy.Agent.isStopped = false;
            Enemy.Agent.updateRotation = true;
        }

        public override void Tick()
        {
            Enemy.FaceTarget(360f);

            if (knockback.sqrMagnitude > 0.01f)
            {
                Enemy.Agent.Move(knockback * Time.deltaTime);
                knockback = Vector3.MoveTowards(knockback, Vector3.zero, 20f * Time.deltaTime);
            }

            if (Time.time >= endTime)
                ChangeTo(Enemy.ChaseState);
        }
    }
}
```

#### 코드 해석

- `FaceTarget(360f)`: 멈춘 에이전트는 등 뒤의 플레이어 쪽으로 돌지 않으므로, 공격 상태처럼 `updateRotation`을 끄고 직접 돌려야 피격이 끝난 뒤 플레이어를 보고 쫓아갑니다.
- `agent.Move(이동량)`: 찾은 길과 상관없이 그만큼 옮기되, NavMesh 밖으로는 나가지 않게 막아 줍니다. 넉백으로 낭떠러지 밖이나 벽 속으로 밀려나지 않습니다.
- `Vector3.MoveTowards(knockback, Vector3.zero, …)`: 밀리는 속도를 1초에 20씩 줄여 0으로 만듭니다. Chapter 10의 `Mathf.MoveTowards`의 `Vector3`판입니다.

**사망**은 움직임과 몸의 콜라이더를 끄고, 쓰러지는 동작을 보여 준 뒤 사라집니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class EnemyDeadState : EnemyState
    {
        public EnemyDeadState(EnemyController enemy) : base(enemy) { }

        public override void Enter()
        {
            Enemy.StopWeapon();
            Enemy.Agent.enabled = false;
            Enemy.GetComponent<Collider>().enabled = false;
            Enemy.PlayDie();
            Object.Destroy(Enemy.gameObject, 5f);
        }
    }
}
```

`EnemyAnimator`에 `Attack`, `Hit`, `Die` 트리거와 상태 셋을 만들고, 상태마다 클립을 넣습니다.

| 상태 | 클립 |
|---|---|
| `Attack` | `Rig_Medium_CombatMelee.fbx`의 `Melee_1H_Attack_Chop` |
| `Hit` | `Rig_Medium_General.fbx`의 `Hit_A` |
| `Die` | `Rig_Medium_General.fbx`의 `Death_A` |

`Hit_A`와 `Death_A`는 Animation 탭에서 Loop Time을 끄고 Root Transform 세 개의 Bake Into Pose를 모두 켜고, Based Upon을 `Original`로 바꾼 뒤 Apply를 누릅니다. 맞고 쓰러지는 움직임은 자세에만 남기고, 몸의 위치는 에이전트와 넉백이 맡습니다.

`Locomotion → Attack`은 `Attack` 트리거, **Any State → Hit**은 `Hit` 트리거, **Any State → Die**는 `Die` 트리거로 잇고, 세 전이 모두 Has Exit Time을 끕니다. `Locomotion → Attack`에 켜 두면 걷기나 서기 동작이 정해진 지점에 올 때까지 공격 동작이 늦어지고, 공격 상태가 끝난 뒤에 온 `HitStart`는 무시되어 칼이 지나가도 피해가 없습니다. `Attack`과 `Hit`에서 `Locomotion`으로 돌아가는 전이는 Has Exit Time을 켜고, `Die`에서 나가는 전이는 만들지 않습니다.

**Any State**는 "지금 어느 상태든"이라는 뜻의 특별한 상자입니다. Any State → Die 전이에서는 **Can Transition To Self**를 꺼서, 쓰러진 뒤 같은 전이가 또 일어나지 않게 합니다.

![EnemyAnimator: 1 Locomotion과 Attack, 2 Any State에서 Hit과 Die로 가는 전이, 3 Can Transition To Self를 끌 Any State → Die 전이](./img/20-enemy-animator.png)

### 20-7 해골 전사 완성

1. `SkeletonWarrior`에 `Health`(Max 40)와 `EnemyController`를 붙인다. Chapter 19의 `ChaseTester`가 남아 있으면 뗀다.
2. `Visual`에 `EnemyAnimationEvents`를 붙인다.
3. 오른손 뼈(`handslot.r`)에 Chapter 17처럼 `WeaponSocket`과 해골용 칼 `KayKit_Skeletons/KayKit_Skeletons_1.1_FREE/assets/fbx(unity)/Skeleton_Blade.fbx`, `Base`, `Tip`, `WeaponHitbox`를 단다. WeaponHitbox의 Target Layers는 `Player`.
4. `EnemyController`의 칸을 채운다. Data에 `SkeletonWarriorData`, Animator와 Animation Events에 `Visual`, Weapon에 칼의 `WeaponHitbox`. Muzzle은 비운다.
5. NavMesh Agent의 Stopping Distance를 1.5로 둔다. AttackRange(1.8)보다 작아야 공격 거리 안까지 다가온다.
6. Waypoints를 비운 채 `_Lantern/Prefabs`에 `SkeletonWarrior` 프리팹으로 저장한다. 프리팹 에셋은 씬에 있는 오브젝트를 기억하지 못하므로, 순찰 지점은 씬에 놓은 해골마다 넣는다.
7. 빈 오브젝트 셋을 순찰 지점으로 땅 위에 놓고, 씬에 있는 해골의 Waypoints에 넣는다. 해골의 자식으로 두면 해골과 함께 움직여 도착할 수 없으므로 해골 밖에 둔다.

Waypoints가 비어 있는 해골은 제자리에 서서 지키다가 플레이어를 보면 쫓아갑니다.

### 20-8 해골 궁수

같은 코드로 화살을 쏘는 궁수를 만듭니다.

1. `KayKit_Skeletons/KayKit_Skeletons_1.1_FREE/characters/fbx/Skeleton_Rogue.fbx`로 `SkeletonArcher`를 만든다. Chapter 19-2의 2~4번처럼 모델을 Humanoid로 바꿔 자식 `Visual`로 넣고, 루트의 Layer와 Capsule Collider를 맞춘다. Chapter 19-5와 같은 값으로 NavMesh Agent를 붙인다.
2. 루트에 `Health`(Max 40)와 `EnemyController`를, `Visual`에 `EnemyAnimationEvents`를 붙인다. `handslot.r`에는 칼 대신 `assets/fbx(unity)`의 `Skeleton_Crossbow.fbx`를 단다.
3. `EnemyAnimator`를 복제해 `ArcherAnimator`를 만들고, 궁수 `Visual`의 Animator Controller에 넣는다. Apply Root Motion은 끈다. `Attack` 상태의 클립을 `Rig_Medium_CombatRanged.fbx`의 `Ranged_1H_Shoot`로 바꾸고, 이 클립의 시위를 놓는 프레임에 Function `AnimEvent`, String `Shoot` 이벤트를 단다.
4. 화살 프리팹을 만든다. Chapter 18의 `Fireball`을 복제해 이름을 `Arrow`로 바꾸고, 루트의 Scale을 1로 되돌린다. Mesh Filter, Mesh Renderer, 자식 Point Light를 지우고 Sphere Collider의 Radius를 0.12로 둔다. `Skeleton_Arrow.fbx`를 자식으로 넣어 Rotation X를 90, Scale을 0.7로 둔다. 화살 모델은 y축으로 길고 `Projectile`은 루트의 앞(+z)을 날아가는 쪽으로 돌리므로, 모델을 눕혀야 화살이 앞을 보고 날아간다. 루트와 자식의 Layer는 `EnemyAttack`으로 둔다.
5. `SkeletonArcherData` 에셋을 만든다. **Obstacle Layers**는 전사처럼 `Default`, `Ground`를 고른다. 비워 두면 바위 너머의 플레이어도 보고 쏜다. **AttackRange** 10, **AttackDuration** 1.4, **AttackCooldown** 2로 두고, **Projectile Prefab**에 `Arrow` 프리팹을 넣는다.
6. 석궁을 쥔 손 앞에 `Muzzle`을 두고 `EnemyController`의 칸을 채운다. Data에 `SkeletonArcherData`, Animator와 Animation Events에 `Visual`, Muzzle에 `Muzzle`을 넣고 Weapon은 비운다.
7. NavMesh Agent의 Stopping Distance를 8로 둔다. 10미터 안에 들어오면 쏘고, 8미터보다 가까이 다가오지 않는다. 순찰의 도착 판정(`Arrived`)과 추격도 같은 값을 쓰므로, 궁수는 순찰 지점과 마지막으로 본 자리의 8미터 앞에서 멈춘다. 궁수의 순찰 지점은 서로 10미터 넘게 띄워 놓는다. 가까우면 제자리에서 지점 번호만 바뀐다.
8. Waypoints를 비운 채 `_Lantern/Prefabs`에 `SkeletonArcher` 프리팹으로 저장한다.

`Projectile`은 `IDamageable`을 찾아 피해를 주므로 화살도 그대로 모험가의 `Health`에 피해를 줍니다. Chapter 16의 레이어 충돌 표에서 `EnemyAttack`과 `Enemy`를 꺼 두었으므로 궁수가 쏜 화살이 앞에 선 해골 전사를 맞히지 않습니다.

### 20-9 플레이어가 맞을 때

이제 모험가가 맞습니다. 2D 과정 Chapter 19처럼 피격 상태와 사망 상태를 더합니다. `PlayerController`에 넉백 속도와 두 상태, 체력 이벤트 구독을 더합니다.

```csharp
public PlayerHurtState HurtState { get; private set; }
public PlayerDeadState DeadState { get; private set; }
public Vector3 ExternalVelocity { get; set; }
```

```csharp
void OnEnable()
{
    Health.Damaged += OnDamaged;
    Health.Died += OnDied;
}

void OnDisable()
{
    Health.Damaged -= OnDamaged;
    Health.Died -= OnDied;
}

void OnDamaged(DamageInfo info)
{
    if (Health.IsDead)
        return;

    HurtState.Begin(info);
    StateMachine.ChangeState(HurtState);
}

void OnDied() => StateMachine.ChangeState(DeadState);
```

`Awake`에서 두 상태를 만들고, `ApplyMovement`의 `if (UseRootMotion)` 갈래가 끝난 바로 아래에 `horizontal += ExternalVelocity;`를 더합니다. 상태 둘은 이렇습니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Player
{
    public sealed class PlayerHurtState : PlayerState
    {
        const float Duration = 0.4f;
        float endTime;

        public PlayerHurtState(PlayerController player) : base(player) { }

        public void Begin(in DamageInfo info)
        {
            endTime = Time.time + Duration;
            Player.ExternalVelocity = info.Direction * info.Knockback;
        }

        public override void Enter()
        {
            Player.UseRootMotion = false;
            Player.StopImmediately();
        }

        public override void Exit() => Player.ExternalVelocity = Vector3.zero;

        public override void Tick()
        {
            Player.ExternalVelocity = Vector3.MoveTowards(Player.ExternalVelocity, Vector3.zero, 15f * Time.deltaTime);

            if (Time.time >= endTime)
                ReturnToMovement();
        }
    }
}
```

```csharp
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Lantern.Player
{
    public sealed class PlayerDeadState : PlayerState
    {
        const float RestartDelay = 3f;
        float restartTime;

        public PlayerDeadState(PlayerController player) : base(player) { }

        public override void Enter()
        {
            Player.UseRootMotion = false;
            Player.StopImmediately();
            Player.ExternalVelocity = Vector3.zero;
            restartTime = Time.time + RestartDelay;
        }

        public override void Tick()
        {
            if (Time.time >= restartTime)
                SceneManager.LoadScene(Player.gameObject.scene.name);
        }
    }
}
```

#### 코드 해석

- `HurtState.Begin`: 적의 피격 상태와 같은 방식입니다. 맞은 방향으로 밀리는 속도를 넣고, `Tick`에서 줄입니다. 모험가는 Character Controller로 움직이므로 `ApplyMovement`가 이 속도를 함께 더해 벽에 막히며 밀립니다.
- `Enter`에서 `UseRootMotion = false`: 공격이나 구르기 도중 맞으면 루트 모션을 끕니다. 그 상태의 `Exit`에서도 끄지만, 순서를 따지지 않아도 되게 한 번 더 확실히 합니다.
- `SceneManager.LoadScene(Player.gameObject.scene.name)`: 3초 뒤 모험가가 있는 씬, 곧 지금 씬을 처음부터 다시 엽니다. 2D 과정 Chapter 29의 `GameFlow`와 같은 방법입니다. 그 장처럼 화면에 메시지를 띄운 뒤 다시 여는 흐름으로 바꿔도 됩니다. 빌드한 게임에서도 열리려면 2D 과정 Chapter 31처럼 **Build Profiles**의 씬 목록에 `Stage01`이 들어 있어야 합니다.

`PlayerAnimation`에서는 체력 이벤트를 바로 구독해 동작을 보냅니다. 맨 위에 `using Lantern.Combat;`을 더하고, Chapter 17의 `StepStarted`처럼 `Start`에서 `player.Health.Damaged`와 `player.Health.Died`에 아래 두 함수를 구독하고 `OnDestroy`에서 해제합니다.

```csharp
static readonly int HitId = Animator.StringToHash("Hit");
static readonly int DieId = Animator.StringToHash("Die");
```

```csharp
void OnDamaged(DamageInfo info)
{
    if (!player.Health.IsDead)
        animator.SetTrigger(HitId);
}

void OnDied() => animator.SetTrigger(DieId);
```

체력이 0이 되는 한 방에는 `Damaged`와 `Died`가 차례로 옵니다. 그때 `Hit`까지 보내면 쓰러진 뒤 남은 `Hit` 트리거가 Any State → Hit을 일으켜 다시 일어설 수 있으므로, 살아 있을 때만 보냅니다.

`PlayerAnimator`에는 `Hit`, `Die` 트리거와 `Hit_A`, `Death_A`를 넣은 `Hit`, `Die` 상태를 만들고, 20-6의 적과 같은 설정으로 Any State → Hit, Any State → Die, Hit → Locomotion 전이를 잇습니다.

### 20-10 따라하기 — 숲의 해골들

1. `EnemyData`, `EnemyAnimationEvents`, `EnemyController`, 상태 다섯 개를 만든다.
2. `EnemyAnimator`에 공격, 피격, 사망 상태와 전이를 만든다.
3. 해골 전사를 20-7대로 완성해 프리팹으로 저장한다.
4. 해골 궁수를 20-8대로 만들어 프리팹으로 저장한다.
5. 모험가에게 피격, 사망 상태와 동작을 더한다. `Stage01`을 Build Profiles 씬 목록에 넣는다.
6. 숲길에 해골 전사 둘, 언덕 위에 궁수 하나를 놓고, 순찰 지점을 각자 따로 두어 Waypoints에 넣는다.
7. 실행해 몰래 등 뒤로 다가갈 수 있는지, 바위 뒤에 숨으면 3초 뒤 순찰로 돌아가는지, 맞으면 밀리고 다시 쫓아오는지, 쓰러뜨리면 사라지는지 확인한다.
8. 일부러 맞아 모험가가 쓰러지면 3초 뒤 처음부터 다시 시작하는지 확인한다.

![숲길의 해골들: 1 Scene 뷰에 그려진 해골 전사의 노란 시야선과 빨간 공격 범위, 2 언덕 위의 해골 궁수, 3 전사 앞에 선 모험가](./img/20-skeletons.png)

## 연습문제

### 1. 검사 순서 바꾸기

`CanSeeTarget`에서 거리, 각도, 광선 검사 순서를 광선, 각도, 거리 순으로 바꾸면 결과와 성능이 어떻게 달라지는지 쓰세요.

<details><summary>정답</summary>

결과는 같습니다. 하지만 광선을 먼저 쏘면 멀리 있거나 등 뒤에 있어 어차피 못 보는 경우에도 매번 물리 검사를 해서 느려집니다.

</details>

### 2. Stopping Distance가 공격 거리보다 클 때

궁수의 NavMesh Agent Stopping Distance를 12로 두면 어떤 일이 생기는지 쓰세요.

- 입력: AttackRange 10

<details><summary>정답</summary>

Stopping Distance가 공격 거리보다 크면 12미터에서 멈춰 서서 공격 거리 10미터 안에 들어오지 않습니다. 그래서 계속 쫓기만 하고 쏘지 않습니다.

</details>

### 3. 등 뒤 두 배 피해

해골 전사를 "등 뒤에서 맞으면 두 배 피해"로 만들려면 어느 코드에서 무엇을 비교하면 될지 쓰세요.

- 조건: `DamageInfo.Direction`을 쓸 것

<details><summary>정답</summary>

피해를 정하는 곳(예: 해골 전용으로 `Health` 앞에 둔 스크립트)에서 `DamageInfo.Direction`과 해골의 `transform.forward`를 비교합니다. 두 방향이 같은 쪽을 향하면, 곧 `Vector3.Angle(info.Direction, transform.forward)`가 90도보다 작으면 등 뒤에서 맞은 것입니다. `Direction`은 공격자에서 피격자로 향하므로, 뒤에서 때리면 해골의 앞 방향과 거의 같아집니다.

</details>

---

[<< 이전 문서](./19-navmesh.md) / [다음 문서 >>](./21-boss-golem.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 21 보스: 돌 골렘

## 학습 목표

- 몸집이 큰 캐릭터를 위해 에이전트 종류를 하나 더 만들고 NavMesh를 따로 구울 수 있다.
- 거리와 페이즈에 따라 보스의 공격 패턴을 고르고, 같은 패턴이 연달아 나오지 않게 할 수 있다.
- URP Decal Projector로 바닥에 공격 예고 표시를 그릴 수 있다.
- 퍼져 나가는 충격파를 점프로 피하게 하고, 체력이 절반 아래로 내려가면 페이즈를 바꿀 수 있다.

## 본문

### 21-1 보스는 무엇이 다른가

2D 과정 Chapter 25의 보스는 일반 적과 세 가지가 달랐습니다. **패턴**이 여러 개이고, 공격 전에 **예비 동작**으로 알려 주고, 체력이 줄면 **페이즈**가 바뀌었습니다. 3D 골렘도 같습니다. 여기에 3D라서 생기는 것이 둘 있습니다.

| 3D에서 더해지는 것 | 이유 |
|---|---|
| 큰 에이전트 | 골렘은 반지름 1.2미터라 해골이 지나는 좁은 길을 못 지나간다. NavMesh를 따로 구워야 한다 |
| 바닥 예고 | 위에서 내려찍는 공격은 어디가 위험한지 바닥에 그려 줘야 피할 수 있다 |

골렘의 패턴은 셋입니다.

| 패턴 | 하는 일 | 거리 | 페이즈 | 피하는 법 |
|---|---|---|---|---|
| 내려찍기 | 앞쪽 바닥을 두 주먹으로 내려찍는다 | 0~4미터 | 1부터 | 예고 원 밖으로 구른다 |
| 바위 던지기 | 바위를 뽑아 플레이어에게 던진다 | 6~25미터 | 1부터 | 옆으로 달리거나 구른다 |
| 충격파 | 땅을 쳐서 둥글게 퍼지는 충격파를 낸다 | 0~12미터 | 2부터 | 고리가 지나갈 때 점프한다 |

### 21-2 큰 에이전트

1. Chapter 09에서 Humanoid로 바꿔 둔 `Mannequin_Large.fbx`로 `StoneGolem` 루트와 `Visual`을 만든다. `Visual`의 Scale을 키가 3.5미터쯤 되게 키우고, `_Lantern/Materials`에 `ambientCG/Rock064_1K`의 Color와 NormalGL 그림을 넣은 머티리얼 `M_GolemStone`을 만들어 몸의 모든 머티리얼 칸에 넣는다. 돌로 깎은 골렘처럼 보인다. Layer는 `Enemy`.
2. 루트에 Capsule Collider를 붙이고 Center (0, 1.75, 0), Radius 1.2, Height 3.5로 둔다.
3. **Window > AI > Navigation**의 **Agents** 탭에서 **+** 를 눌러 에이전트 종류 `Large`를 만들고 Radius 1.2, Height 3.5, Step Height 0.5, Max Slope 30으로 둔다.
4. `NavMesh` 오브젝트에 NavMesh Surface를 **하나 더** 붙이고 Agent Type을 `Large`로 둔다. 나머지 설정은 첫 번째와 같게 하고 **Bake**를 누른다.
5. 골렘에 NavMesh Agent를 붙이고 **Agent Type**을 `Large`로 둔다. Speed 2.5, Angular Speed 120, Stopping Distance 3, Radius 1.2, Height 3.5로 둔다. Radius와 Height는 `Large`와 같은 값이다.

에이전트 종류마다 NavMesh가 따로 구워집니다. Scene 뷰에서 `Large` NavMesh는 벽과 바위에서 1.2미터씩 떨어져 있어서 해골용보다 좁고, 좁은 틈은 아예 비어 있습니다. 골렘은 Chapter 13에서 벽을 두른 사원 안에서만 움직일 것이므로 사원 안이 넓게 덮였는지 확인합니다.

### 21-3 바닥 예고

2D 과정 Chapter 24에서는 입자가 모여들어 공격을 예고했습니다. 3D에서는 위험한 **바닥 영역**을 보여 주는 것이 가장 알아보기 쉽습니다. URP의 **Decal Projector**는 상자 모양 범위 안의 바닥에 그림을 비춰 그립니다. 바닥이 울퉁불퉁해도 그 모양을 따라 붙습니다. 슬라이드 프로젝터로 벽에 그림을 비추는 것과 같습니다.

데칼은 URP 설정에서 켜야 보입니다.

1. **Edit > Project Settings > Quality**에서 지금 쓰는 Render Pipeline Asset을 찾아 선택한다. Chapter 14에서 찾은 방법이다.
2. 그 에셋의 **Renderer List**에 있는 Renderer 에셋을 더블클릭해 선택한다.
3. Renderer 에셋의 Inspector 맨 아래 **Add Renderer Feature > Decal**을 누른다.

예고 그림을 만듭니다.

1. `_Lantern/Materials`에 머티리얼 `M_Telegraph`를 만들고 **Shader**를 `Shader Graphs/Decal`로 바꾼다.
2. **Base Map**에 가운데가 비고 가장자리가 빨간 원 그림을 넣는다. `LanternAssets`에는 이 그림이 없으므로, 그림판 같은 도구로 투명 배경 PNG를 만들어 `_Lantern/Textures/T_TelegraphCircle.png`로 넣고 Texture Import 설정의 **Alpha Is Transparency**를 켠다.
3. 골렘의 자식으로 **+ > Rendering > URP Decal Projector**를 만들고 이름을 `Telegraph`로 짓는다. **Material**에 `M_Telegraph`를 넣는다.
4. `Telegraph`의 Rotation을 (90, 0, 0)으로 두어 아래를 비추게 한다. **Projection Depth**를 4로 둔다. **Pivot**의 Z가 2로 함께 바뀌어, 상자가 `Telegraph`의 자리에서 아래로 4미터까지 뻗는다.
5. `Telegraph` 오브젝트를 끈다. 공격할 때만 켠다.

![바닥 예고: 1 Renderer 에셋의 Decal Renderer Feature, 2 Decal Projector의 Material과 Width, Height, Projection Depth, 3 골렘 앞 바닥에 그려진 빨간 원](./img/21-decal-telegraph.png)

Decal Projector의 **Width**와 **Height**가 바닥에 그려질 크기입니다. 코드에서 예고 원의 크기를 공격 범위에 맞춰 바꿉니다.

### 21-4 골렘 수치

`Scripts/Enemies`에 패턴과 골렘 수치를 만듭니다.

```csharp
using System;
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Enemies
{
    [Serializable]
    public struct GolemPattern
    {
        public string Name;
        [Tooltip("Animator 트리거 이름")]
        public string Trigger;
        [Tooltip("이 패턴 상태가 이어지는 시간. 동작 길이에 맞춘다")]
        [Min(0.1f)] public float Duration;
        [Min(0f)] public float MinRange;
        [Min(0f)] public float MaxRange;
        [Tooltip("이 페이즈부터 쓴다")]
        [Min(1)] public int Phase;
    }

    [CreateAssetMenu(fileName = "GolemData", menuName = "Lantern/Golem Data")]
    public sealed class GolemData : ScriptableObject
    {
        public GolemPattern[] Patterns =
        {
            new GolemPattern { Name = "Slam", Trigger = "Slam", Duration = 3f, MinRange = 0f, MaxRange = 4f, Phase = 1 },
            new GolemPattern { Name = "Throw", Trigger = "Throw", Duration = 2.5f, MinRange = 6f, MaxRange = 25f, Phase = 1 },
            new GolemPattern { Name = "Shockwave", Trigger = "Shockwave", Duration = 2.5f, MinRange = 0f, MaxRange = 12f, Phase = 2 },
        };
        [Tooltip("패턴 사이에 쉬는 시간")]
        [Min(0f)] public float RestTime = 1.2f;

        [Header("Slam")]
        [Min(0)] public int SlamDamage = 25;
        [Min(0f)] public float SlamRadius = 3f;
        [Min(0f)] public float SlamKnockback = 8f;

        [Header("Throw")]
        public Projectile RockPrefab;
        [Min(0)] public int RockDamage = 20;
        [Min(0f)] public float RockSpeed = 16f;

        [Header("Shockwave")]
        public Shockwave ShockwavePrefab;
        [Min(0)] public int ShockwaveDamage = 20;

        [Header("Phase")]
        [Range(0f, 1f)] public float Phase2HealthRatio = 0.5f;
        [Min(0f)] public float PhaseChangeDuration = 2.5f;
        [Min(1f)] public float Phase2SpeedMultiplier = 1.3f;

        public LayerMask PlayerLayer;
    }
}
```

`Shockwave`는 21-6에서, 골렘의 상태는 21-7에서 만듭니다. 그때까지는 Console에 컴파일 오류가 남아 있고, 오류가 있는 동안에는 새 스크립트를 오브젝트에 붙일 수 없으며 **Create > Lantern > Golem Data** 메뉴도 나타나지 않습니다. 스크립트를 먼저 모두 만들고, 21-7에서 오류가 사라진 것을 확인한 뒤 에셋과 프리팹을 만듭니다.

### 21-5 골렘의 몸

```csharp
using System.Collections.Generic;
using Lantern.Combat;
using Lantern.Core;
using UnityEngine;
using UnityEngine.AI;
using UnityEngine.Rendering.Universal;

namespace Lantern.Enemies
{
    [RequireComponent(typeof(NavMeshAgent), typeof(Health))]
    public sealed class GolemController : MonoBehaviour
    {
        static readonly Collider[] Buffer = new Collider[8];
        static readonly int SpeedId = Animator.StringToHash("Speed");

        [SerializeField] GolemData data;
        [SerializeField] Animator animator;
        [SerializeField] EnemyAnimationEvents animationEvents;
        [SerializeField] Transform slamPoint;
        [SerializeField] Transform throwPoint;
        [SerializeField] DecalProjector telegraph;
        [Tooltip("페이즈 2에 나타날 적. 처음에는 꺼 둔다")]
        [SerializeField] GameObject[] phase2Summons;

        int lastPatternIndex = -1;
        readonly List<int> candidates = new List<int>();

        public GolemData Data => data;
        public NavMeshAgent Agent { get; private set; }
        public Health Health { get; private set; }
        public Transform Target { get; private set; }
        public int Phase { get; private set; } = 1;

        public StateMachine StateMachine { get; } = new StateMachine();
        public GolemDormantState DormantState { get; private set; }
        public GolemChooseState ChooseState { get; private set; }
        public GolemAttackState AttackState { get; private set; }
        public GolemPhaseChangeState PhaseChangeState { get; private set; }
        public GolemDeadState DeadState { get; private set; }

        void Awake()
        {
            Agent = GetComponent<NavMeshAgent>();
            Health = GetComponent<Health>();
            Target = GameObject.FindWithTag("Player").transform;

            DormantState = new GolemDormantState(this);
            ChooseState = new GolemChooseState(this);
            AttackState = new GolemAttackState(this);
            PhaseChangeState = new GolemPhaseChangeState(this);
            DeadState = new GolemDeadState(this);
        }

        void OnEnable()
        {
            Health.Changed += OnHealthChanged;
            Health.Died += OnDied;
            animationEvents.EventFired += OnAnimationEvent;
        }

        void OnDisable()
        {
            Health.Changed -= OnHealthChanged;
            Health.Died -= OnDied;
            animationEvents.EventFired -= OnAnimationEvent;
        }

        void Start() => StateMachine.Initialize(DormantState);

        void Update()
        {
            StateMachine.Tick();
            animator.SetFloat(SpeedId, Agent.enabled ? Agent.velocity.magnitude : 0f, 0.1f, Time.deltaTime);
        }

        /// <summary>보스방에 들어오면 깨운다.</summary>
        public void Activate()
        {
            if (StateMachine.CurrentState == DormantState)
                StateMachine.ChangeState(ChooseState);
        }

        public float DistanceToTarget()
        {
            Vector3 to = Target.position - transform.position;
            to.y = 0f;
            return to.magnitude;
        }

        public void FaceTarget(float degreesPerSecond)
        {
            Vector3 to = Target.position - transform.position;
            to.y = 0f;
            if (to.sqrMagnitude < 0.0001f)
                return;

            transform.rotation = Quaternion.RotateTowards(transform.rotation,
                Quaternion.LookRotation(to), degreesPerSecond * Time.deltaTime);
        }

        /// <summary>지금 거리와 페이즈에 맞는 패턴 하나를 고른다. 없으면 -1.</summary>
        public int PickPattern()
        {
            float distance = DistanceToTarget();
            candidates.Clear();

            for (int i = 0; i < data.Patterns.Length; i++)
            {
                GolemPattern pattern = data.Patterns[i];
                if (pattern.Phase <= Phase && distance >= pattern.MinRange && distance <= pattern.MaxRange)
                    candidates.Add(i);
            }

            if (candidates.Count > 1)
                candidates.Remove(lastPatternIndex);

            if (candidates.Count == 0)
                return -1;

            lastPatternIndex = candidates[Random.Range(0, candidates.Count)];
            return lastPatternIndex;
        }

        public void PlayTrigger(string trigger) => animator.SetTrigger(trigger);

        public void ShowTelegraph(Vector3 position, float radius)
        {
            telegraph.transform.position = position + Vector3.up * 2f;
            telegraph.size = new Vector3(radius * 2f, radius * 2f, telegraph.size.z);
            telegraph.gameObject.SetActive(true);
        }

        public void HideTelegraph() => telegraph.gameObject.SetActive(false);

        public Vector3 SlamPosition => slamPoint.position;

        void OnHealthChanged(int current, int max)
        {
            if (Phase == 1 && !Health.IsDead && current <= max * data.Phase2HealthRatio)
            {
                Phase = 2;
                StateMachine.ChangeState(PhaseChangeState);
            }
        }

        public void SummonPhase2()
        {
            foreach (GameObject summon in phase2Summons)
                summon.SetActive(true);
        }

        void OnDied() => StateMachine.ChangeState(DeadState);

        void OnAnimationEvent(string eventName)
        {
            if (StateMachine.CurrentState != AttackState)
                return;

            switch (eventName)
            {
                case "Slam": DoSlam(); break;
                case "Throw": DoThrow(); break;
                case "Shockwave": DoShockwave(); break;
            }
        }

        void DoSlam()
        {
            HideTelegraph();
            int count = Physics.OverlapSphereNonAlloc(slamPoint.position, data.SlamRadius, Buffer,
                data.PlayerLayer, QueryTriggerInteraction.Ignore);

            for (int i = 0; i < count; i++)
            {
                IDamageable target = Buffer[i].GetComponentInParent<IDamageable>();
                if (target == null)
                    continue;

                Vector3 direction = Buffer[i].transform.position - transform.position;
                direction.y = 0f;
                target.TakeDamage(new DamageInfo(data.SlamDamage, direction.normalized, data.SlamKnockback, gameObject));
                break;
            }
        }

        void DoThrow()
        {
            Vector3 aim = Target.position + Vector3.up * 1f;
            Vector3 direction = (aim - throwPoint.position).normalized;
            Projectile rock = Instantiate(data.RockPrefab, throwPoint.position, Quaternion.identity);
            rock.Launch(direction, data.RockSpeed, data.RockDamage, gameObject);
        }

        void DoShockwave()
        {
            HideTelegraph();
            Shockwave wave = Instantiate(data.ShockwavePrefab, transform.position, Quaternion.identity);
            wave.Launch(data.ShockwaveDamage, gameObject, Target);
        }

        void OnDrawGizmosSelected()
        {
            if (data != null && slamPoint != null)
            {
                Gizmos.color = Color.red;
                Gizmos.DrawWireSphere(slamPoint.position, data.SlamRadius);
            }
        }
    }
}
```

#### 코드 해석

- `PickPattern`: 2D 과정 Chapter 25의 패턴 고르기와 같은 생각입니다. 지금 페이즈에서 쓸 수 있고 거리가 맞는 패턴을 후보에 모읍니다. 후보가 둘 이상이면 **바로 전에 쓴 패턴을 빼고** 고릅니다. 같은 공격이 연달아 나오면 단조롭고, 운에 따라 너무 어려워지기 때문입니다. 후보가 하나뿐이면 그 패턴이 다시 나와도 그대로 씁니다.
- `candidates.Remove(lastPatternIndex)`: `Remove`는 목록에서 그 **값**을 찾아 지웁니다. 자리 번호로 지우는 `RemoveAt`과 다릅니다. 후보 목록에는 패턴 번호가 들어 있으므로 바로 전 패턴 번호가 빠집니다. 처음에는 `lastPatternIndex`가 -1이라 목록에 없으므로 아무것도 지워지지 않습니다.
- `candidates`: 매번 새 목록을 만들지 않고 비워서 다시 씁니다. `List<int>`는 크기가 바뀌는 배열로, C# 과정에서 배웠습니다.
- `Random.Range(0, candidates.Count)`: 0부터 개수보다 하나 작은 수까지 중 하나를 고릅니다. 정수를 넣으면 끝 값은 나오지 않습니다.
- `ShowTelegraph`: Decal Projector를 위험한 자리 위 2미터에 두고, 너비와 높이를 지름에 맞춥니다. 코드에서는 Inspector의 Width, Height, Projection Depth가 `size`의 x, y, z입니다. z는 그대로 두려고 `telegraph.size.z`를 다시 넣었습니다. Projection Depth가 4라서 아래로 4미터까지 바닥을 찾아 그립니다.
- `OnHealthChanged`: 체력이 바뀔 때마다 절반 아래로 내려갔는지 봅니다. `Phase == 1` 검사로 페이즈 전환은 한 번만 일어납니다.
- `DoSlam`의 `break`: 플레이어는 하나뿐이라 한 명을 때리면 멈춥니다. 플레이어 몸에 콜라이더가 둘 있어도 두 번 맞지 않습니다.
- `using UnityEngine.Rendering.Universal;`: `DecalProjector`가 들어 있는 이름 공간입니다.

### 21-6 충격파

충격파는 골렘 발밑에서 시작해 고리 모양으로 퍼져 나갑니다. 고리가 플레이어 발밑을 지나갈 때 땅에 서 있으면 맞고, 점프해서 떠 있으면 지나갑니다. Chapter 08의 점프가 여기서 쓰입니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Enemies
{
    /// <summary>
    /// 고리 모양으로 퍼지는 충격파. 고리가 지날 때 대상이 땅 가까이에 있으면 한 번 피해를 준다.
    /// </summary>
    public sealed class Shockwave : MonoBehaviour
    {
        [SerializeField] Transform ringVisual;
        [SerializeField, Min(0.1f)] float maxRadius = 12f;
        [SerializeField, Min(0.1f)] float duration = 1.5f;
        [Tooltip("고리의 두께")]
        [SerializeField, Min(0.1f)] float bandWidth = 0.8f;
        [Tooltip("발이 이 높이보다 높이 떠 있으면 피한다")]
        [SerializeField, Min(0f)] float jumpClearHeight = 0.4f;
        [SerializeField, Min(0f)] float knockback = 6f;

        int damage;
        GameObject owner;
        Transform target;
        IDamageable targetDamageable;
        float startTime;
        float previousRadius;
        bool hasHit;

        public void Launch(int damage, GameObject owner, Transform target)
        {
            this.damage = damage;
            this.owner = owner;
            this.target = target;
            targetDamageable = target.GetComponent<IDamageable>();
            startTime = Time.time;
            Destroy(gameObject, duration);
        }

        void Update()
        {
            float radius = Mathf.Lerp(0f, maxRadius, (Time.time - startTime) / duration);
            float lastRadius = previousRadius;
            previousRadius = radius;
            ringVisual.localScale = new Vector3(radius * 2f, 1f, radius * 2f);

            if (hasHit || targetDamageable == null)
                return;

            Vector3 toTarget = target.position - transform.position;
            float feetHeight = toTarget.y;
            toTarget.y = 0f;

            float distance = toTarget.magnitude;
            bool onRing = distance >= lastRadius - bandWidth * 0.5f && distance <= radius + bandWidth * 0.5f;
            bool onGround = feetHeight < jumpClearHeight;
            if (onRing && onGround)
            {
                hasHit = true;
                targetDamageable.TakeDamage(new DamageInfo(damage, toTarget.normalized, knockback, owner));
            }
        }
    }
}
```

#### 코드 해석

- `radius`: 시간이 흐를수록 0에서 12미터까지 커집니다. Chapter 18의 `Mathf.Lerp`입니다. 그림(`ringVisual`)도 같은 반지름으로 키웁니다. 고리 모델은 지름 1미터로 만들어져 있어서 지름만큼 곱합니다.
- `onRing`: 플레이어까지의 바닥 거리가 지난 프레임의 고리 안쪽 끝과 지금 고리의 바깥쪽 끝 사이면 고리가 플레이어를 지나고 있는 것입니다. 지금 반지름만 보면 게임이 잠깐 끊겨 한 프레임이 0.1초를 넘을 때 고리가 플레이어를 건너뛰어 맞지 않습니다.
- `onGround`: 플레이어 발(`Player`의 위치)이 충격파가 시작된 높이보다 0.4미터 넘게 떠 있지 않으면 땅에 있는 것으로 봅니다. 점프해서 그보다 높이 떠 있으면 고리가 발밑으로 지나갑니다.
- `hasHit`: 고리는 두께가 있어서 여러 프레임 동안 플레이어 발밑에 걸쳐 있습니다. 한 번 맞히면 `true`로 바꿔 같은 충격파에 두 번 맞지 않게 합니다.
- `GetComponent<IDamageable>()`: 인터페이스로도 컴포넌트를 찾을 수 있습니다. 플레이어의 `Health`가 찾아집니다.

프리팹은 21-7의 스크립트까지 만든 뒤에 만듭니다. 빈 오브젝트 `Shockwave`를 만들어 이 스크립트를 붙이고, 자식에 고리 모양 모델을 넣어 **Ring Visual**에 연결합니다. `LanternAssets`에는 고리 모델이 없으므로 Blender 같은 도구로 지름 1미터(반지름 0.5미터)의 납작한 도넛(Torus)을 만들어 FBX로 가져오거나, [Lantern 완성본 저장소](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyLantern)의 `Assets/_Lantern/Models/Ring.asset`을 씁니다. 고리 머티리얼은 Emission을 켠 주황색으로 둡니다. 프리팹으로 저장해 `GolemData`의 Shockwave Prefab에 넣습니다. Rock Prefab에 넣을 `GolemRock`도 Chapter 20의 화살처럼 `Fireball`을 복제해 만듭니다. 루트의 Scale을 1로 되돌리고 Mesh Filter, Mesh Renderer, 자식 Point Light를 지운 뒤, `Quaternius_StylizedNatureMegaKit`의 `Rock_Medium_3`을 자식으로 넣습니다. 바위는 화살보다 크므로 Sphere Collider의 Radius는 0.45로 둡니다. 모델은 돌리지 않고 Scale을 0.32, Position을 (-0.04, -0.27, -0.27)로 두어 콜라이더 가운데에 맞춥니다. 루트와 자식의 Layer는 `EnemyAttack`으로 둡니다.

### 21-7 골렘의 상태

`GolemState` 부모는 Chapter 20의 `EnemyState`와 같은 모양에 `GolemController`를 담습니다. 상태는 다섯입니다.

```csharp
using Lantern.Core;

namespace Lantern.Enemies
{
    public abstract class GolemState : IState
    {
        protected readonly GolemController Golem;

        protected GolemState(GolemController golem) => Golem = golem;

        public virtual void Enter() { }
        public virtual void Exit() { }
        public virtual void Tick() { }

        protected void ChangeTo(IState next) => Golem.StateMachine.ChangeState(next);
    }

    /// <summary>보스방에 들어올 때까지 가만히 있는다.</summary>
    public sealed class GolemDormantState : GolemState
    {
        public GolemDormantState(GolemController golem) : base(golem) { }

        public override void Enter()
        {
            Golem.Agent.isStopped = true;
            Golem.Health.InvincibleUntil = float.PositiveInfinity;
        }

        public override void Exit() => Golem.Health.InvincibleUntil = 0f;
    }
}
```

잠든 동안에는 `InvincibleUntil`을 끝없이 먼 시각으로 두어 피해를 받지 않게 합니다. 이 줄이 없으면 보스방 밖에서 화염구로 체력을 절반 아래로 깎았을 때, 문도 닫히지 않고 체력바도 없는 채로 페이즈 전환이 일어나 보스전이 시작됩니다. 깨어나 상태를 나갈 때 0으로 되돌립니다.

**고르기** 상태는 쉬는 시간 동안 플레이어 쪽으로 걸어가다가, 시간이 되면 패턴을 고릅니다. 맞는 패턴이 없으면 계속 다가갑니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class GolemChooseState : GolemState
    {
        float readyTime;

        public GolemChooseState(GolemController golem) : base(golem) { }

        public override void Enter()
        {
            Golem.Agent.isStopped = false;
            readyTime = Time.time + Golem.Data.RestTime;
        }

        public override void Tick()
        {
            Golem.Agent.SetDestination(Golem.Target.position);
            if (Golem.DistanceToTarget() <= Golem.Agent.stoppingDistance)
                Golem.FaceTarget(Golem.Agent.angularSpeed);

            if (Time.time < readyTime)
                return;

            int index = Golem.PickPattern();
            if (index < 0)
                return;

            Golem.AttackState.Begin(index);
            ChangeTo(Golem.AttackState);
        }
    }
}
```

**공격** 상태는 고른 패턴의 동작을 틀고, 예고를 보여 준 뒤, 동작의 이벤트가 실제 공격을 합니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class GolemAttackState : GolemState
    {
        GolemPattern pattern;
        float endTime;

        public GolemAttackState(GolemController golem) : base(golem) { }

        public void Begin(int patternIndex) => pattern = Golem.Data.Patterns[patternIndex];

        public override void Enter()
        {
            Golem.Agent.isStopped = true;
            Golem.Agent.updateRotation = false;
            Golem.PlayTrigger(pattern.Trigger);
            endTime = Time.time + pattern.Duration;

            if (pattern.Name == "Slam")
                Golem.ShowTelegraph(Golem.SlamPosition, Golem.Data.SlamRadius);
            else if (pattern.Name == "Shockwave")
                Golem.ShowTelegraph(Golem.transform.position, 3f);
        }

        public override void Exit()
        {
            Golem.HideTelegraph();
            Golem.Agent.isStopped = false;
            Golem.Agent.updateRotation = true;
        }

        public override void Tick()
        {
            if (pattern.Name == "Throw")
                Golem.FaceTarget(90f);

            if (Time.time >= endTime)
                ChangeTo(Golem.ChooseState);
        }
    }
}
```

#### 코드 해석

- `Begin`: `Enter`는 매개변수를 받지 않으므로 어떤 패턴을 쓸지 미리 알려 줄 방법이 따로 필요합니다. 고르기 상태가 `Begin(index)`로 패턴을 넘긴 다음 `ChangeTo`로 상태를 바꾸면, `Enter`에서 그 패턴의 트리거를 틉니다.
- `GolemChooseState.Tick`의 `FaceTarget`: NavMesh Agent는 걸어갈 때만 가는 쪽으로 몸을 돌립니다. 플레이어가 Stopping Distance 안에 있으면 멈춰 서서 돌지도 않습니다. 이 줄이 없으면 골렘 등 뒤에 붙어 선 플레이어를 두고 빈 앞쪽만 내려찍습니다.
- 내려찍기는 예고 원이 뜬 뒤로 골렘이 **돌지 않습니다.** 예고가 보인 자리에 그대로 떨어져야 플레이어가 믿고 피할 수 있습니다. 예고와 다른 곳을 때리면 억울한 보스가 됩니다.
- 바위 던지기는 천천히 플레이어 쪽으로 몸을 돌립니다. 바위는 손을 떠나는 순간 플레이어가 있던 자리로 곧게 날아갑니다. 날아오는 동안 옆으로 달리거나 구르면 빗나갑니다.
- 충격파는 골렘 발밑에 작은 원을 보여 "땅을 친다"는 신호만 줍니다. 피하는 방법은 고리를 보고 점프하는 것입니다.

**페이즈 전환**은 포효하며 잠깐 무적이 되고, 빨라지고, 해골을 불러냅니다. **사망**은 Chapter 20의 적과 같습니다.

```csharp
using UnityEngine;

namespace Lantern.Enemies
{
    public sealed class GolemPhaseChangeState : GolemState
    {
        float endTime;

        public GolemPhaseChangeState(GolemController golem) : base(golem) { }

        public override void Enter()
        {
            Golem.HideTelegraph();
            Golem.Agent.isStopped = true;
            Golem.PlayTrigger("Roar");
            endTime = Time.time + Golem.Data.PhaseChangeDuration;
            Golem.Health.InvincibleUntil = endTime;
            Golem.Agent.speed *= Golem.Data.Phase2SpeedMultiplier;
            Golem.SummonPhase2();
        }

        public override void Tick()
        {
            if (Time.time >= endTime)
                ChangeTo(Golem.ChooseState);
        }
    }

    public sealed class GolemDeadState : GolemState
    {
        public GolemDeadState(GolemController golem) : base(golem) { }

        public override void Enter()
        {
            Golem.HideTelegraph();
            Golem.Agent.enabled = false;
            Golem.GetComponent<Collider>().enabled = false;
            Golem.PlayTrigger("Die");
        }
    }
}
```

여기까지 만들면 컴파일 오류가 사라집니다. `GolemData` 에셋을 만들어 Player Layer에 `Player`를 고르고, 21-6의 충격파와 바위 프리팹을 만들어 넣습니다.

골렘은 맞아도 피격 상태로 가지 않습니다. 2D 과정 Chapter 25의 **슈퍼아머**처럼, 플레이어가 때려도 하던 공격을 멈추지 않습니다. 그래서 패턴 사이 쉬는 시간이 플레이어가 때릴 차례입니다.

골렘도 Humanoid라서 Chapter 09의 리타기팅으로 모험가용 `Rig_Medium` 동작을 그대로 씁니다. `_Lantern/Animations`에 `GolemAnimator`를 만들어 `Visual`의 Animator Controller에 넣고 Apply Root Motion은 끕니다. 골렘을 옮기는 것은 NavMesh Agent입니다. `Death_A`는 Chapter 20에서 맞춘 설정을 그대로 쓰고, 새로 쓰는 공격과 포효 클립 네 개도 똑같이 Loop Time을 끄고 Root Transform 세 개의 Bake Into Pose를 켠 뒤 Based Upon을 `Original`로 바꿉니다.

| 상태 | 클립 | 들어가는 조건 |
|---|---|---|
| `Locomotion` (기본) | `Speed` 파라미터로 `Idle_A`와 `Walking_A`를 섞는 블렌드 트리 | 공격 상태에서 Has Exit Time으로 돌아옴 |
| `Slam` | `Rig_Medium_CombatMelee.fbx`의 `Melee_2H_Attack_Chop` | Any State, `Slam` 트리거 |
| `Throw` | `Rig_Medium_General.fbx`의 `Throw` | Any State, `Throw` 트리거 |
| `Shockwave` | `Rig_Medium_CombatMelee.fbx`의 `Melee_1H_Attack_Jump_Chop` | Any State, `Shockwave` 트리거 |
| `Roar` | `Rig_Medium_CombatRanged.fbx`의 `Ranged_Magic_Raise` | Any State, `Roar` 트리거 |
| `Die` | `Rig_Medium_General.fbx`의 `Death_A` | Any State, `Die` 트리거. 나가는 전이 없음 |

파라미터는 `Speed`(Float)와 트리거 다섯 개(`Slam`, `Throw`, `Shockwave`, `Roar`, `Die`)입니다. `Speed`는 `GolemController`의 `Update`가 매 프레임 보내므로 빠뜨리면 Console에 경고가 계속 찍힙니다. 공격 트리거 이름은 `GolemData` 패턴의 Trigger와 같아야 합니다. Any State에서 나가는 전이는 Has Exit Time을 끄고, `Slam`, `Throw`, `Shockwave`, `Roar`에서 `Locomotion`으로 돌아가는 전이는 Has Exit Time을 켭니다. 이 클립들은 모험가 몸집에 맞춘 빠른 동작이므로, 각 상태의 **Speed**를 0.5로 낮춰 덩치에 어울리게 느리게 합니다. `Roar`는 원래 길어서 0.8로 둡니다.

Speed를 낮추면 동작이 그만큼 길어집니다. 1.6초쯤인 내려찍기 클립은 0.5에서 3.3초쯤이 됩니다. `GolemData`의 Duration이 동작보다 많이 짧으면 동작이 끝나기 전에 골렘이 미끄러지듯 걷기 시작하고, 이벤트가 오는 때보다 짧으면 공격 상태가 먼저 끝나 피해가 들어가지 않습니다. 내려찍기 3초, 던지기 2.5초, 충격파 2.5초, 포효의 Phase Change Duration 2.5초는 이 Speed에 맞춘 값입니다.

각 동작의 주먹이 땅에 닿는 프레임에 `Slam`, `Shockwave` 이벤트를, 바위가 손을 떠나는 프레임에 `Throw` 이벤트를 답니다. 예비 동작이 충분히 길어야 예고를 보고 피할 수 있습니다. 내려찍기는 이벤트까지 1초 이상이 좋습니다.

### 21-8 보스방

1. Chapter 13에서 벽을 두른 사원 안을 보스방으로 쓴다. 골렘을 (0, 0, 21)쯤에 두고, 싸울 자리를 막는 물체가 있으면 벽 쪽으로 옮긴다. 물체를 옮겼으면 `NavMesh`의 NavMesh Surface 두 개를 모두 다시 **Bake** 한다.
2. 골렘 루트의 자식으로 빈 오브젝트 `SlamPoint`를 만들어 Position을 (0, 0, 2.5)로 둔다. 오른손 뼈 `handslot.r`의 자식으로 빈 오브젝트 `ThrowPoint`를 만든다. 골렘의 자식이어야 골렘이 걷고 도는 대로 따라간다.
3. 방 입구 바로 안쪽, 문에서 3미터쯤 들어온 자리에 Box Collider 트리거 `BossArena`를 두고, 입구를 막을 벽 `ArenaGate`를 만들어 꺼 둔다.
4. 방 구석에 `SkeletonWarrior` 프리팹 둘을 놓고 꺼 둔다. Waypoints는 Chapter 20에서 프리팹으로 저장할 때처럼 비워 둔다. 나타난 자리에 서 있다가 플레이어를 보면 쫓아온다.
5. 골렘 루트에 `Health`와 `GolemController`를, `Visual`에 `EnemyAnimationEvents`를 붙이고 칸을 채운다.

   | 칸 | 넣을 것 |
   |---|---|
   | `Health`의 Max Health | 300 |
   | Data | `GolemData` |
   | Animator, Animation Events | `Visual` |
   | Slam Point, Throw Point | `SlamPoint`, `ThrowPoint` |
   | Telegraph | `Telegraph` |
   | Phase 2 Summons | 꺼 둔 해골 전사 둘 |

6. `BossArena`에 아래 스크립트를 붙이고 Golem에 골렘, Gate에 `ArenaGate`를 넣는다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Enemies
{
    /// <summary>플레이어가 들어오면 문을 닫고 보스를 깨운다. 보스가 쓰러지면 문을 연다.</summary>
    [RequireComponent(typeof(Collider))]
    public sealed class BossArena : MonoBehaviour
    {
        [SerializeField] GolemController golem;
        [SerializeField] GameObject gate;
        [SerializeField] GameObject bossHud;

        bool started;

        void Start() => golem.Health.Died += OnBossDied;
        void OnDestroy() => golem.Health.Died -= OnBossDied;

        void OnTriggerEnter(Collider other)
        {
            if (started || !other.CompareTag("Player"))
                return;

            started = true;
            gate.SetActive(true);
            bossHud.SetActive(true);
            golem.Activate();
        }

        void OnBossDied()
        {
            gate.SetActive(false);
            bossHud.SetActive(false);
        }
    }
}
```

`golem.Health`는 골렘의 `Awake`에서 채워집니다. 구독을 `OnEnable`에 두면 `BossArena`의 `OnEnable`이 골렘의 `Awake`보다 먼저 불릴 때 `golem.Health`가 비어 있어 오류가 납니다. Hierarchy에서 `StoneGolem`을 `BossArena`보다 위에 두는 것만으로는 순서가 보장되지 않습니다. 그래서 모든 `Awake`가 끝난 뒤에 불리는 `Start`에서 구독합니다. Chapter 12-6에서 본 것과 같은 문제입니다.

**보스 체력바**는 2D 과정 Chapter 28의 Image Filled 체력바와 Chapter 29의 한글 글자로 만듭니다. 먼저 2D 프로젝트에서 세 가지를 가져옵니다.

1. `Scripts/UI/HealthBar.cs`를 이 프로젝트의 `Scripts/UI`로 복사하고, 코드 안의 `Bastion`을 모두 `Lantern`으로 바꾼다. `Health`의 이름과 이벤트가 같아서 나머지는 그대로 쓴다.
2. `Art/WhiteSquare.png`를 `_Lantern/Textures`로 복사하고, Inspector에서 **Texture Type**을 `Sprite (2D and UI)`, **Sprite Mode**를 `Single`로 바꾼 뒤 **Apply**를 누른다.
3. 한글 폰트 에셋 `Galmuri11 Pixel`은 2D 프로젝트의 Project 창에서 오른쪽 클릭하고 **Export Package**를 골라, **Include dependencies**를 켠 채 내보낸 뒤 이 프로젝트로 가져온다. 탐색기로 `.asset` 파일만 복사하면 글꼴 파일과 연결이 끊겨 한글이 네모(□)로 보인다.

가져온 것으로 체력바를 만듭니다.

1. `HUD` 아래 화면 위쪽 가운데에 빈 오브젝트 `BossHud`를 만든다.
2. `BossHud` 아래에 **UI (Canvas) > Text - TextMeshPro**로 "사원의 수호자"를 쓰고 Font Asset에 `Galmuri11 Pixel`을 넣는다. **Import TMP Essentials** 창이 뜨면 누른다.
3. 그 아래에 넓은 빈 오브젝트 `Bar`를 만들고, 자식으로 Image `Back`, `Trail`, `Fill`을 이 순서로 겹쳐 둔다. Source Image는 모두 `WhiteSquare`이고, `Trail`과 `Fill`의 Image Type은 `Filled`, Fill Method는 `Horizontal`, Fill Origin은 `Left`로 둔다. Source Image가 비어 있으면 Image Type 칸이 나오지 않는다.
4. `Bar`에 `HealthBar`를 붙이고 Target에 골렘의 `Health`, Fill과 Trail에 같은 이름의 Image를 넣는다. `HealthBar`가 `Health`의 `Changed` 이벤트를 구독해 채움 비율을 바꾼다.
5. `BossHud`를 꺼 두고 `BossArena`의 Boss Hud 칸에 넣는다.

![보스전: 1 바닥에 그려진 내려찍기 예고 원, 2 퍼져 나가는 충격파 고리를 점프로 넘는 모험가, 3 화면 위쪽의 보스 이름과 체력바, 4 닫힌 보스방 문](./img/21-boss-fight.png)

### 21-9 따라하기 — 보스전

1. `Large` 에이전트 종류를 만들고 NavMesh Surface를 하나 더 붙여 굽는다.
2. Decal Renderer Feature를 켜고 `M_Telegraph`와 `Telegraph` 데칼을 만든다.
3. `GolemData`, `GolemController`, `Shockwave`, `GolemState` 부모와 골렘 상태 다섯 개의 스크립트를 만들고, 컴파일 오류가 없는지 확인한다.
4. `GolemData` 에셋을 만들고, 바위와 충격파 프리팹을 만들어 넣는다.
5. `GolemAnimator`를 만들고 동작마다 이벤트를 단다.
6. 사원 안에 골렘, `SlamPoint`, `ThrowPoint`, 문, 페이즈 2 해골을 두고 21-8의 표대로 골렘의 칸을 채운다.
7. 2D 프로젝트에서 `HealthBar.cs`, `WhiteSquare`, 한글 폰트를 가져와 보스 체력바를 만들고, `BossArena`의 칸을 채운다.
8. 실행해 보스방에 들어가 문이 닫히는지, 가까이서는 내려찍기, 멀리서는 바위 던지기가 나오는지, 체력이 절반 아래가 되면 포효하고 해골이 나타나며 충격파가 섞이는지 확인한다.
9. 내려찍기 예고 원 밖으로 구르면 피해가 없는지, 충격파를 점프로 넘으면 피해가 없는지 확인한다.

## 연습문제

### 1. 연속 패턴 방지

`PickPattern`에서 `candidates.Remove(lastPatternIndex)` 줄을 지우면 플레이어 입장에서 무엇이 달라지는지 쓰세요.

<details><summary>정답</summary>

같은 패턴이 여러 번 연달아 나올 수 있어 전투가 단조로워지고, 운이 나쁘면 피하기 어려운 패턴만 계속 나옵니다.

</details>

### 2. 충격파 판정 조정

충격파를 점프해도 자꾸 맞습니다. `Shockwave`에서 바꿔 볼 칸 두 개와 이유를 쓰세요.

<details><summary>정답</summary>

Jump Clear Height를 낮추면 조금만 떠도 피합니다. Band Width를 줄이면 고리가 발밑을 지나는 시간이 짧아져 점프 정점에 맞추기 쉽습니다.

</details>

### 3. 페이즈 3 추가

페이즈 3(체력 20% 아래)을 더하려면 어느 데이터와 어느 코드를 고쳐야 하는지 쓰세요.

<details><summary>정답</summary>

데이터에는 `Phase3HealthRatio` 같은 수치와 `Phase = 3`인 패턴을 더합니다. `GolemController.OnHealthChanged`에 `Phase == 2`이고 체력이 그 비율 아래면 3으로 올리는 갈래를 더합니다. 이때도 `PhaseChangeState`로 바꿔 포효하게 하려면, 그 상태에서 속도를 올리고 해골을 부르는 두 줄은 `Golem.Phase == 2`일 때만 실행하게 합니다. 쓰러져 삭제된 해골을 다시 켜려 하면 오류가 나고, 속도도 한 번 더 곱해지기 때문입니다.

</details>

---

[<< 이전 문서](./20-enemy-ai.md) / [다음 문서 >>](./22-world-space-ui.md)

[상위 문서로 돌아가기](./README.md)

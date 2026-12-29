# Chapter 18 조준과 투사체

## 학습 목표

- 화면 가운데에서 쏜 광선으로 플레이어가 겨누는 지점을 구할 수 있다.
- 겨눈 지점을 향해 Rigidbody 투사체를 쏘고, 맞은 대상에게 피해를 줄 수 있다.
- 조준 상태에서 캐릭터를 카메라 방향으로 돌리고 카메라를 당겨 조준감을 만들 수 있다.
- 조준할 때만 화면 가운데에 조준점을 보여 줄 수 있다.

## 본문

### 18-1 3D 조준의 문제

2D 과정 Chapter 23의 마법사는 화염구를 기사 쪽으로 쏘았습니다. 방향은 "목표 위치 - 내 위치"로 쉽게 구했습니다. 그런데 플레이어가 쏠 때는 **목표가 정해져 있지 않습니다.** 플레이어는 마우스로 화면을 돌려 "저기"를 겨눕니다. 그 "저기"가 3D 공간의 어디인지 알아내야 합니다.

3인칭 게임은 보통 이렇게 합니다.

```text
1. 카메라에서 화면 가운데(조준점)를 지나는 광선을 쏜다
2. 광선이 처음 맞은 점이 "겨눈 지점"이다
3. 투사체는 캐릭터의 등불에서 그 지점을 향해 날아간다
```

카메라는 캐릭터 뒤에 있으므로 카메라에서 곧장 쏘면 캐릭터 몸에서 나가지 않아 어색합니다. 그래서 **겨누는 것은 카메라**, **쏘는 것은 등불**로 나눕니다.

![조준의 두 광선을 위에서 본 그림: 1 카메라에서 화면 가운데를 지나 벽에 맞은 겨눈 지점, 2 모험가의 등불에서 그 지점으로 날아가는 화염구 경로](./img/18-aim-rays.png)

### 18-2 조준 입력과 조준 상태

이 게임에서 모험가는 오른쪽 버튼을 누르고 있는 동안 조준합니다. 조준하는 동안에는 멈춰 서서 카메라가 보는 쪽으로 몸을 돌리고, 왼쪽 버튼으로 등불에서 화염구를 쏩니다.

`LanternControls`에 `Aim` 액션(Button, `Right Button [Mouse]`와 `Left Trigger [Gamepad]`)을 만들고 `PlayerInputReader`에 더합니다.

```csharp
[SerializeField] InputActionReference aimAction;

public bool AimHeld => aimAction.action.IsPressed();
```

`OnEnable`에도 `aimAction.action.Enable();`을 더하고, Inspector의 **Aim Action** 칸에 `Gameplay/Aim`을 넣습니다.

`PlayerCombatData`에 화염구 수치를 더합니다.

```csharp
[Header("Fireball")]
public Projectile FireballPrefab;
[Min(0)] public int FireballDamage = 15;
[Min(0f)] public float FireballSpeed = 25f;
[Min(0f)] public float FireCooldown = 0.6f;
[Tooltip("겨눈 지점을 찾는 광선이 맞을 레이어")]
public LayerMask AimLayers;
[Min(1f)] public float AimDistance = 100f;
```

`Projectile`은 18-4에서 `Lantern.Combat` 이름 공간에 만듭니다. `PlayerCombatData.cs` 맨 위에 `using Lantern.Combat;`을 더해 두세요. 18-4까지 진행하기 전에는 오류가 나지만 그때 사라집니다.

### 18-3 겨눈 지점 구하기

`PlayerController`에 화염구가 나갈 위치와 겨눈 지점을 구하는 함수를 더합니다.

```csharp
[SerializeField] Transform muzzle;

public Transform Muzzle => muzzle;

/// <summary>화면 가운데가 가리키는 월드 위치를 구한다. 아무것도 안 맞으면 최대 거리의 점.</summary>
public Vector3 GetAimPoint()
{
    Camera cam = cameraTransform.GetComponent<Camera>();
    Ray ray = cam.ViewportPointToRay(new Vector3(0.5f, 0.5f, 0f));

    if (Physics.Raycast(ray, out RaycastHit hit, combatData.AimDistance, combatData.AimLayers, QueryTriggerInteraction.Ignore))
        return hit.point;

    return ray.GetPoint(combatData.AimDistance);
}
```

#### 코드 해석

- `ViewportPointToRay(new Vector3(0.5f, 0.5f, 0f))`: 화면의 한 점을 지나는 광선을 카메라에서 만듭니다. **뷰포트 좌표**는 화면 왼쪽 아래가 (0, 0), 오른쪽 위가 (1, 1)인 좌표라서 (0.5, 0.5)는 화면 가운데입니다. 해상도가 바뀌어도 같은 값을 쓸 수 있습니다.
- `Ray`: 시작점(`origin`)과 방향(`direction`)을 묶은 값입니다. `Physics.Raycast`에 시작점과 방향 대신 `Ray` 하나를 넘길 수도 있습니다.
- `ray.GetPoint(거리)`: 광선을 따라 그 거리만큼 간 점입니다. 하늘을 겨눠 아무것도 안 맞으면 100미터 앞을 겨눈 것으로 칩니다.

**AimLayers**에는 `Default`, `Ground`, `Enemy`, `Prop`을 고릅니다. `Player`를 넣으면 조준을 막 시작해 모험가가 아직 화면 가운데에 있거나, 벽에 밀려 카메라가 바짝 붙었을 때 광선이 모험가 몸에 맞아 버립니다. **Muzzle** 칸에는 Chapter 15의 `Lantern_Hand` 아래 빈 오브젝트 `Muzzle`을 만들어 등불 앞쪽에 두고 넣습니다. 등불이 허리에 달려 있으므로 화염구도 허리 옆에서 나갑니다.

지금은 `Projectile`이 없어 컴파일 오류가 나 있으므로 이 두 칸이 Inspector에 나타나지 않습니다. 18-4에서 `Projectile` 스크립트를 만들어 오류가 사라지면 채웁니다.

### 18-4 투사체

화염구는 Rigidbody로 날아가고, 무언가에 닿으면 피해를 주고 사라집니다. `Scripts/Combat`에 만듭니다.

```csharp
using UnityEngine;

namespace Lantern.Combat
{
    /// <summary>
    /// 곧게 날아가 처음 닿은 것에 피해를 주고 사라지는 투사체.
    /// </summary>
    [RequireComponent(typeof(Rigidbody))]
    public sealed class Projectile : MonoBehaviour
    {
        [SerializeField, Min(0.1f)] float lifetime = 5f;
        [SerializeField] GameObject hitEffectPrefab;

        Rigidbody body;
        int damage;
        GameObject owner;

        void Awake() => body = GetComponent<Rigidbody>();

        public void Launch(Vector3 direction, float speed, int damage, GameObject owner)
        {
            this.damage = damage;
            this.owner = owner;
            transform.rotation = Quaternion.LookRotation(direction);
            body.linearVelocity = direction * speed;
            Destroy(gameObject, lifetime);
        }

        void OnTriggerEnter(Collider other)
        {
            if (other.isTrigger)
                return;

            IDamageable target = other.GetComponentInParent<IDamageable>();
            if (target != null && !target.IsDead)
            {
                Vector3 direction = body.linearVelocity;
                direction.y = 0f;
                target.TakeDamage(new DamageInfo(damage, direction.normalized, 1f, owner));
            }

            if (hitEffectPrefab != null)
                Instantiate(hitEffectPrefab, transform.position, Quaternion.identity);

            Destroy(gameObject);
        }
    }
}
```

#### 코드 해석

- `Launch`: 만든 쪽이 방향, 빠르기, 피해, 쏜 사람을 넘깁니다. 화염구의 앞(+z)이 날아가는 쪽을 보게 돌리고, 속도를 넣습니다. 2D 과정 Chapter 23의 투사체와 같은 생각입니다.
- `Destroy(gameObject, lifetime)`: 아무것에도 안 맞아도 5초 뒤에는 사라집니다.
- `if (other.isTrigger) return;`: 발판이나 Local Volume 같은 다른 트리거는 무시하고 지나갑니다.
- 맞은 것이 `IDamageable`이면 피해를 주고, 벽이든 적이든 닿으면 터지는 효과를 만들고 사라집니다.

화염구 프리팹을 만듭니다.

1. Sphere를 만들어 Scale을 0.3으로 두고, Emission을 켠 주황색 머티리얼을 입힌다. Chapter 15의 Bloom으로 번져 보인다.
2. Sphere Collider의 **Is Trigger**를 켠다.
3. `Rigidbody`를 붙이고 **Use Gravity**를 끈다. **Collision Detection**은 `Discrete` 그대로 둔다. Chapter 16의 `Continuous`는 트리거 콜라이더에는 적용되지 않는다. 속도 25인 화염구는 물리 계산 한 번(0.02초)에 0.5미터를 가므로, 겨눌 벽은 0.5미터보다 두껍게 만들어야 화염구가 뚫고 지나가지 않는다.
4. 자식으로 Point Light(Realtime, Range 3, 주황, No Shadows)를 둔다. 날아가며 주변을 비춘다.
5. 터지는 효과를 **+ > Effects > Particle System**으로 만들고 이름을 `FX_Hit`으로 짓는다. Main에서 Duration 0.3, **Looping** 끔, Start Lifetime 0.15 \~ 0.35, Start Speed 2 \~ 5, Start Size 0.05 \~ 0.14, Start Color 주황, **Stop Action** `Destroy`로 두고 Play On Awake는 켠 채로 둔다. Emission은 Rate over Time을 0으로 두고 **Bursts**의 **+**를 눌러 Count를 14로 둔다. Burst는 정한 순간에 입자를 한꺼번에 뿜는다. Shape는 `Sphere`, Radius 0.1로 둔다.
6. `FX_Hit`을 `_Lantern/Prefabs`에 프리팹으로 저장하고 씬에서 지운다. Stop Action이 `Destroy`라서 입자가 모두 사라지면 오브젝트가 스스로 지워진다. 이 설정이 없으면 화염구가 맞을 때마다 빈 효과가 씬에 쌓인다.
7. 화염구에 `Projectile`을 붙이고 **Hit Effect Prefab**에 `FX_Hit`을 넣는다.
8. Layer를 `PlayerAttack`으로 두고 `_Lantern/Prefabs`에 `Fireball` 프리팹으로 저장한 뒤 씬에서 지운다.
9. `PlayerCombatData`의 **Fireball Prefab**에 넣는다.

Chapter 16의 레이어 충돌 표에서 `PlayerAttack`과 `Player`를 꺼 두었으므로, 등불에서 나오자마자 모험가 몸에 닿아 터지지 않습니다.

### 18-5 조준 상태

`Scripts/Player`에 `PlayerAimState`를 만듭니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Player
{
    public sealed class PlayerAimState : PlayerState
    {
        float nextFireTime;

        public PlayerAimState(PlayerController player) : base(player) { }

        public event Action Fired;

        public override void Enter()
        {
            Player.StopImmediately();
        }

        public override void Tick()
        {
            if (!Player.Input.AimHeld || !Player.IsGrounded)
            {
                ReturnToMovement();
                return;
            }

            Player.Face(Player.GetCameraForward());

            if (Player.Input.AttackPressed && Time.time >= nextFireTime)
                Fire();
        }

        void Fire()
        {
            nextFireTime = Time.time + Player.CombatData.FireCooldown;

            Vector3 origin = Player.Muzzle.position;
            Vector3 direction = (Player.GetAimPoint() - origin).normalized;

            var fireball = UnityEngine.Object.Instantiate(Player.CombatData.FireballPrefab, origin, Quaternion.identity);
            fireball.Launch(direction, Player.CombatData.FireballSpeed, Player.CombatData.FireballDamage, Player.gameObject);
            Fired?.Invoke();
        }
    }
}
```

#### 코드 해석

- `Tick`: 오른쪽 버튼을 떼거나 발밑 바닥이 사라지면 이동으로 돌아갑니다. 조준하는 동안에는 걷지 않고 카메라가 보는 쪽으로 몸만 돌립니다.
- `Player.GetCameraForward()`: 카메라 앞 방향을 바닥에 눕힌 것입니다. 아래에서 `PlayerController`에 만듭니다.
- `(Player.GetAimPoint() - origin).normalized`: 18-1의 "등불에서 겨눈 지점으로"입니다.
- `UnityEngine.Object.Instantiate`: 상태 클래스는 MonoBehaviour가 아니라서 `Instantiate`를 바로 쓸 수 없으므로 앞에 `UnityEngine.Object.`를 붙입니다. 이 파일에는 `using System;`도 있어서 `Object`만 쓰면 `System.Object`인지 `UnityEngine.Object`인지 정할 수 없어 컴파일 오류가 납니다. 그래서 이름 공간까지 적었습니다.
- `Instantiate(프리팹 컴포넌트, …)`: 프리팹의 `Projectile` 컴포넌트를 넘기면 복제본의 `Projectile`을 바로 돌려줘서 `GetComponent` 없이 `Launch`를 부를 수 있습니다.

`PlayerController`에 카메라 앞 방향 함수와 조준 상태를 더합니다. `GetMoveDirection`의 앞부분과 같은 계산이므로 함수로 빼서 함께 씁니다.

```csharp
public PlayerAimState AimState { get; private set; }

public Vector3 GetCameraForward()
{
    Vector3 forward = cameraTransform.forward;
    forward.y = 0f;
    return forward.normalized;
}
```

`Awake`에 `AimState = new PlayerAimState(this);`를 더하고, `GetMoveDirection`의 첫 세 줄을 `Vector3 forward = GetCameraForward();`로 바꿉니다. 마지막으로 `PlayerGroundedState.Tick`의 공격 갈래 위에 조준 갈래를 넣습니다.

```csharp
if (Player.Input.AimHeld)
{
    Player.StateMachine.ChangeState(Player.AimState);
    return;
}
```

### 18-6 카메라 당기기

조준할 때 카메라가 캐릭터에 다가오고 시야가 조금 좁아지면 "겨누고 있다"는 느낌이 듭니다. 그런데 Chapter 06에서 Rotation Composer의 Screen Position을 기본값 (0, 0)으로 두었으므로 `CameraTarget`, 즉 모험가의 머리가 늘 화면 가운데에 옵니다. 조준점도 화면 가운데에 그리므로 그대로 두면 조준점이 모험가 머리에 겹쳐 겨누는 대상이 보이지 않습니다. 그래서 조준할 때는 Screen Position x를 옮겨 모험가를 화면 왼쪽으로 비키게 합니다. 어깨 너머로 겨누는 **어깨 시점**이 됩니다. `CM PlayerCamera`의 반지름, 시야각, Screen Position x를 조준 상태에 맞춰 부드럽게 바꿉니다. `Scripts/Player`에 만들어 `CM PlayerCamera`에 붙입니다.

```csharp
using Unity.Cinemachine;
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// 플레이어가 조준 상태일 때 Cinemachine 카메라를 당기고 시야를 좁힌다.
    /// </summary>
    [RequireComponent(typeof(CinemachineCamera), typeof(CinemachineOrbitalFollow), typeof(CinemachineRotationComposer))]
    public sealed class AimCameraZoom : MonoBehaviour
    {
        [SerializeField] PlayerController player;
        [SerializeField] float normalRadius = 4f;
        [SerializeField] float aimRadius = 2f;
        [SerializeField] float normalFov = 50f;
        [SerializeField] float aimFov = 40f;
        [Tooltip("조준할 때 캐릭터를 둘 화면 가로 자리. 0이 가운데, -0.5가 왼쪽 끝")]
        [SerializeField] float aimScreenX = -0.25f;
        [Tooltip("1초에 바뀌는 정도. 클수록 빨리 당겨진다")]
        [SerializeField] float blendSpeed = 8f;

        CinemachineCamera cinemachineCamera;
        CinemachineOrbitalFollow orbitalFollow;
        CinemachineRotationComposer rotationComposer;
        float blend;

        void Awake()
        {
            cinemachineCamera = GetComponent<CinemachineCamera>();
            orbitalFollow = GetComponent<CinemachineOrbitalFollow>();
            rotationComposer = GetComponent<CinemachineRotationComposer>();
        }

        void LateUpdate()
        {
            bool aiming = player.StateMachine.CurrentState == player.AimState;
            blend = Mathf.MoveTowards(blend, aiming ? 1f : 0f, blendSpeed * Time.deltaTime);

            orbitalFollow.Radius = Mathf.Lerp(normalRadius, aimRadius, blend);

            cinemachineCamera.Lens.FieldOfView = Mathf.Lerp(normalFov, aimFov, blend);

            rotationComposer.Composition.ScreenPosition.x = Mathf.Lerp(0f, aimScreenX, blend);
        }
    }
}
```

#### 코드 해석

- `using Unity.Cinemachine;`: Cinemachine 컴포넌트를 코드에서 쓰려면 이 이름 공간이 필요합니다.
- `blend`: 0이면 평소, 1이면 조준입니다. `MoveTowards`로 1초에 8씩, 즉 약 0.13초에 걸쳐 바뀝니다.
- `Mathf.Lerp(a, b, t)`: a와 b 사이에서 t 비율만큼 간 값입니다. t가 0이면 a, 1이면 b, 0.5면 가운데입니다. **선형 보간**이라고 부릅니다.
- `cinemachineCamera.Lens.FieldOfView = …`: `Lens`는 `LensSettings` 구조체이지만 `CinemachineCamera`의 프로퍼티가 아니라 **필드**라서 안쪽 값을 바로 고칠 수 있습니다. `transform.position`처럼 구조체를 돌려주는 프로퍼티였다면 복사본을 꺼내 고친 뒤 다시 넣어야 합니다.
- `rotationComposer.Composition.ScreenPosition.x = …`: `Composition`도 `Lens`처럼 필드이고 그 안의 `ScreenPosition`도 필드라서 x 값만 바로 고칠 수 있습니다. 평소에는 0이라 모험가가 가운데에 있고, 조준하면 -0.25로 옮겨 모험가가 화면 왼쪽 4분의 1 자리로 비킵니다. 반지름 2m, 시야각 40도에서 모험가의 오른쪽 어깨는 화면 가운데에서 왼쪽으로 35cm쯤 떨어지므로 조준점이 몸에 가리지 않습니다.
- `LateUpdate`: 모든 `Update`가 끝난 뒤에 불립니다. 이번 프레임에 상태가 바뀐 것까지 반영합니다.

**Player** 칸에 `Player`를 넣습니다. 실행해 조준하면 모험가가 화면 왼쪽으로 비키고 화면 가운데가 비어 겨누는 대상이 보이는지 확인합니다. 모험가가 아직 조준점에 걸치면 Aim Screen X를 -0.3쯤으로 더 옮깁니다.

### 18-7 조준점과 조준 동작

화면 가운데에 조준점을 그립니다. 2D 과정 Chapter 28에서 배운 Canvas를 씁니다.

1. Hierarchy의 **+ > UI (Canvas) > Canvas**를 만들고 이름을 `HUD`로 짓는다. Canvas Scaler를 2D 과정처럼 Scale With Screen Size, 1920 × 1080으로 둔다.
2. `HUD` 아래에 **UI (Canvas) > Image**로 `Crosshair`를 만든다. 앵커를 가운데로 두고 크기를 12 × 12로 둔다. `LanternAssets`에는 조준점 그림이 없으므로, Source Image 칸 오른쪽의 동그라미를 눌러 Unity에 들어 있는 기본 스프라이트 `Knob`(동그란 점)을 고른다.
3. `Crosshair`에 `CanvasGroup`을 붙인다.
4. 아래 `CrosshairView`를 `Crosshair`에 붙이고 Player 칸에 `Player`를 넣는다.

```csharp
using Lantern.Player;
using UnityEngine;

namespace Lantern.UI
{
    /// <summary>조준 상태일 때만 조준점을 보인다.</summary>
    [RequireComponent(typeof(CanvasGroup))]
    public sealed class CrosshairView : MonoBehaviour
    {
        [SerializeField] PlayerController player;

        CanvasGroup group;

        void Awake() => group = GetComponent<CanvasGroup>();

        void Update()
        {
            group.alpha = player.StateMachine.CurrentState == player.AimState ? 1f : 0f;
        }
    }
}
```

`PlayerAnimator`에는 `Aim` Bool과 `Cast` Trigger 파라미터를 만들고, `AimIdle` 상태와 `Cast` 상태를 둡니다. 동작은 `Rig_Medium_CombatRanged.fbx`에 있습니다. `AimIdle`에는 `Ranged_1H_Aiming`(Loop Time 켬), `Cast`에는 `Ranged_1H_Shoot`(Loop Time 끔) 클립을 넣습니다. 제자리에서 하는 동작이므로 두 클립 모두 Root Transform 세 개의 Bake Into Pose를 켜고, Based Upon을 `Original`로 바꾼 뒤 Apply를 누릅니다. `Locomotion → AimIdle`은 `Aim` true, `AimIdle → Locomotion`은 `Aim` false, `AimIdle → Cast`는 `Cast`, `Cast → AimIdle`은 Has Exit Time으로 잇습니다. `Cast → Locomotion`도 `Aim` false로 잇습니다. 조건으로 넘어가는 네 전이는 Has Exit Time을 끕니다.

`Cast → Locomotion`이 없으면 쏘자마자 조준을 풀었을 때 쏘는 동작이 끝날 때까지 그 자세로 미끄러집니다. 그사이 칼을 휘두르면 `Attack1` 동작이 늦게 시작해, `HitStart`가 오기 전에 공격 상태가 끝나 맞지 않습니다.

`PlayerAnimation`에 파라미터를 보내는 코드를 더합니다.

```csharp
static readonly int AimId = Animator.StringToHash("Aim");
static readonly int CastId = Animator.StringToHash("Cast");
```

```csharp
void Start()
{
    player.StateMachine.StateChanged += OnStateChanged;
    player.AttackState.StepStarted += OnAttackStep;
    player.AimState.Fired += OnFired;
}

void OnFired() => animator.SetTrigger(CastId);
```

`Update`에는 `animator.SetBool(AimId, player.StateMachine.CurrentState == player.AimState);`를 더하고, `OnDestroy`에도 `player.AimState.Fired -= OnFired;`를 더합니다.

`Cast` 동작은 1초 남짓이고 화염구는 0.6초마다 쏠 수 있으므로, 이어서 쏘면 동작이 끝나기 전에 트리거가 다시 켜집니다. 그대로 조준을 풀면 켜진 트리거가 남아 다음에 조준만 해도 쏘는 동작이 나옵니다. `OnStateChanged`에서 조준 상태를 떠날 때 트리거를 끕니다.

```csharp
void OnStateChanged(IState previous, IState next)
{
    if (next == player.RollState)
        animator.SetTrigger(RollId);
    if (previous == player.AimState)
        animator.ResetTrigger(CastId);
}
```

### 18-8 따라하기 — 등불 화염구

1. `Aim` 액션과 `AimHeld`를 만든다.
2. `Projectile` 스크립트를 만들고 `PlayerCombatData`에 화염구 수치를 더한다. AimLayers를 `Default`, `Ground`, `Enemy`, `Prop`으로 둔다.
3. `PlayerAimState`를 만들고 `PlayerController`에 `Muzzle`, `GetAimPoint`, `GetCameraForward`, `AimState`를 더한다. 지상 상태에 조준 갈래를 넣는다.
4. 등불 앞에 빈 오브젝트 `Muzzle`을 두고 `PlayerController`의 Muzzle 칸에 넣는다.
5. `FX_Hit`과 `Fireball` 프리팹을 만들고 `Fireball`을 `PlayerCombatData`에 넣는다. Layer는 `PlayerAttack`.
6. `AimCameraZoom`을 `CM PlayerCamera`에 붙인다.
7. `HUD`와 `Crosshair`, `CrosshairView`를 만들고 Animator에 조준 상태를 잇는다. `PlayerAnimation`에서 `Aim`과 `Cast`를 보낸다.
8. 실행해 오른쪽 버튼을 누른 채 허수아비를 겨누고 왼쪽 버튼으로 쏜다. 조준점과 화염구가 맞는 자리가 같은지, 벽을 겨누면 벽에서 터지는지 확인한다.

모험가는 이제 칼과 화염구로 싸울 수 있습니다.

## 연습문제

### 1. 조준 레이어에 Player 넣기

`GetAimPoint`에서 AimLayers에 `Player`를 넣으면 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

조준을 막 시작해 모험가가 아직 화면 가운데에 있거나, 벽에 밀려 카메라가 바짝 붙었을 때 광선이 모험가 몸에 먼저 맞습니다. 그러면 겨눈 지점이 모험가 몸이 되어 화염구가 엉뚱한 쪽으로 날아갑니다. 카메라가 비켜 자리를 잡은 뒤에는 광선이 몸 옆을 지나가므로 차이가 없습니다.

</details>

### 2. 등불에서 쏘는 이유

화염구를 카메라 위치에서 바로 쏘지 않고 등불에서 쏘는 이유를 쓰세요.

<details><summary>정답</summary>

카메라는 캐릭터 뒤에 있어서 거기서 쏘면 화염구가 캐릭터 뒤에서 나타나 몸을 지나가는 것처럼 보이기 때문입니다.

</details>

### 3. 포물선으로 떨어지는 화염구

화염구가 날아가며 점점 떨어지게 하려면 프리팹에서 무엇을 바꾸면 되는지, 그때 조준점과 맞는 자리가 어떻게 달라지는지 쓰세요.

<details><summary>정답</summary>

Rigidbody의 Use Gravity를 켜면 포물선으로 떨어집니다. 멀리 겨눌수록 조준점보다 아래에 맞습니다.

</details>

---

[<< 이전 문서](./17-melee-weapon.md) / [다음 문서 >>](./19-navmesh.md)

[상위 문서로 돌아가기](./README.md)

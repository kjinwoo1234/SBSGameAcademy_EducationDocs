# Chapter 12 상태 머신과 구르기

## 학습 목표

- 2D 과정의 `IState`와 `StateMachine`을 3D 프로젝트로 옮겨 플레이어 행동을 상태로 나눌 수 있다.
- 몸을 움직이는 일은 `PlayerController`에, 무엇을 할지 고르는 일은 상태 클래스에 두도록 나눌 수 있다.
- 루트 모션으로 움직이는 구르기 상태를 만들고 쿨다운과 입력 방향 반영을 넣을 수 있다.
- 상태가 바뀌는 이벤트로 애니메이션 트리거를 보낼 수 있다.

## 본문

### 12-1 다시 엉키기 시작한 코드

Chapter 11의 시험용 구르기는 `RootMotionTester`가 따로 돌며 `UseRootMotion`을 켜고 껐습니다. 그런데 구르는 동안 점프 키를 누르면 점프가 되어 버립니다. 막으려면 `PlayerController`의 점프 코드 앞에 "구르는 중이 아니면"을 붙여야 합니다. 구르기 코드 앞에도 이미 "바닥이면"과 "구르는 중이 아니면"이 붙어 있습니다. Chapter 17에서 공격이 들어오면 또 늘어납니다.

2D 과정 Chapter 17에서 같은 문제를 **상태 패턴**으로 풀었습니다. 3D에서도 그대로 씁니다. 이번에는 역할을 한 번 더 분명히 나눕니다.

| 맡은 곳 | 하는 일 |
|---|---|
| `PlayerController` | **몸**. 바닥 검사, 중력, 경사 처리, `controller.Move`. 상태가 무엇이든 매 프레임 같은 순서로 한다 |
| 상태 클래스 | **머리**. 지금 무엇을 할지 고른다. 입력을 보고 점프를 시키거나, 속도를 정하거나, 다른 상태로 넘긴다 |

```text
          점프 / 발판에서 떨어짐
 [지상] ─────────────────────────▶ [공중]
   ▲  ◀───────────── 착지 ───────────┘
   │
   │ 구르기 입력 (쿨다운이 끝났을 때)
   ▼
 [구르기] ── 0.55초 뒤 바닥이면 지상, 아니면 공중으로
```

### 12-2 상태 머신 옮겨 오기

`Scripts/Core`에 `IState`와 `StateMachine`을 만듭니다. 2D 과정 Chapter 17과 같은 코드이고, 이름 공간만 `Lantern.Core`로 바꿉니다.

```csharp
namespace Lantern.Core
{
    public interface IState
    {
        void Enter();
        void Exit();
        void Tick();
    }
}
```

```csharp
using System;

namespace Lantern.Core
{
    /// <summary>
    /// 플레이어, 적, 보스가 공통으로 사용하는 단순 상태 머신.
    /// </summary>
    public sealed class StateMachine
    {
        public IState CurrentState { get; private set; }

        public event Action<IState, IState> StateChanged;

        public void Initialize(IState startState)
        {
            CurrentState = startState ?? throw new ArgumentNullException(nameof(startState));
            CurrentState.Enter();
        }

        public void ChangeState(IState nextState)
        {
            if (nextState == null || nextState == CurrentState)
                return;

            IState previous = CurrentState;
            previous?.Exit();
            CurrentState = nextState;
            CurrentState.Enter();
            StateChanged?.Invoke(previous, CurrentState);
        }

        public void Tick() => CurrentState?.Tick();
    }
}
```

#### 코드 해석

- 2D 과정과 다른 점은 `FixedTick`이 없다는 것 하나입니다. 이 게임은 Character Controller로 `Update`에서만 움직이므로 `FixedUpdate`가 필요 없습니다.

### 12-3 구르기 수치

`PlayerMovementData`에 구르기 수치를 더합니다.

```csharp
[Header("Roll")]
[Tooltip("구르기 상태가 이어지는 시간. 동작 길이에 맞춘다")]
[Min(0.1f)] public float RollDuration = 0.55f;
[Tooltip("구르기 동작의 루트 이동에 곱하는 값. 클수록 멀리 구른다")]
[Min(0f)] public float RollDistanceScale = 10f;
[Tooltip("구르기가 끝난 뒤 다시 구를 수 있을 때까지의 시간")]
[Min(0f)] public float RollCooldown = 0.3f;
```

`RollDuration`은 `Roll` 상태에 넣은 `Dodge_Forward` 클립 길이에 맞춥니다. Project 창에서 `Rig_Medium_MovementAdvanced.fbx`를 선택하고 **Animation** 탭의 Clips 목록에서 `Dodge_Forward`를 고르면, 시간 눈금 위의 **Length**에 길이가 초로 나옵니다. 이 클립은 0.4초라서 게임에서는 눈에 띄지 않을 만큼 빨리 지나갑니다. Animator 창에서 `Roll` 상태를 골라 **Speed**를 0.7로 낮추면 0.4 ÷ 0.7 ≈ 0.57초가 되고, 여기에 맞춰 0.55로 둡니다.

`RollDistanceScale`은 구르는 거리를 정합니다. 휴머노이드 동작의 이동 거리는 캐릭터의 몸 크기에 맞춰 바뀌는데, 다리가 짧은 이 모험가는 `Dodge_Forward` 한 번에 0.3미터쯤만 나아갑니다. 이 거리를 그대로 쓰면 적의 칼을 피하지 못합니다. 루트 모션은 언제 빨라지고 언제 느려지는지를 동작에 맞춰 주고, 얼마나 멀리 갈지는 이 값이 맡습니다.

### 12-4 PlayerController를 몸으로 정리하기

`PlayerController`에서 "무엇을 할지" 고르던 부분을 빼고, 상태가 부를 함수를 공개합니다. 상태 클래스는 12-5에서 만들므로, 그때까지는 Console에 `PlayerGroundedState` 같은 이름을 찾을 수 없다는 오류가 납니다. 12-5의 클래스를 다 만들면 사라집니다. 전체 코드입니다.

```csharp
using System;
using Lantern.Core;
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// 플레이어의 몸. 바닥 검사, 중력, 이동을 맡고, 무엇을 할지는 상태 머신에 맡긴다.
    /// </summary>
    [RequireComponent(typeof(CharacterController), typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
        [SerializeField] Transform cameraTransform;
        [SerializeField] PlayerMovementData data;
        [SerializeField] PlayerAnimatorRelay animatorRelay;

        CharacterController controller;
        float verticalSpeed;
        float currentSpeed;
        float lastGroundedTime = float.NegativeInfinity;

        public PlayerInputReader Input { get; private set; }
        public PlayerMovementData Data => data;
        public PlayerAnimatorRelay AnimatorRelay => animatorRelay;

        public StateMachine StateMachine { get; } = new StateMachine();
        public PlayerGroundedState GroundedState { get; private set; }
        public PlayerAirborneState AirborneState { get; private set; }
        public PlayerRollState RollState { get; private set; }

        public bool IsGrounded { get; private set; }
        public bool IsSliding { get; private set; }
        public Vector3 GroundNormal { get; private set; } = Vector3.up;
        public bool UseRootMotion { get; set; }

        /// <summary>루트 이동에 곱하는 값. 평소에는 1이다.</summary>
        public float RootMotionScale { get; set; } = 1f;
        public float HorizontalSpeed => currentSpeed;
        public float VerticalSpeed => verticalSpeed;

        public event Action Jumped;

        void Awake()
        {
            controller = GetComponent<CharacterController>();
            Input = GetComponent<PlayerInputReader>();

            GroundedState = new PlayerGroundedState(this);
            AirborneState = new PlayerAirborneState(this);
            RollState = new PlayerRollState(this);
        }

        void Start() => StateMachine.Initialize(GroundedState);

        void Update()
        {
            UpdateGround();
            StateMachine.Tick();
            ApplyMovement();
        }

        // ---------- 상태가 부르는 함수 ----------

        public bool CanJump() => !IsSliding && Time.time - lastGroundedTime <= data.CoyoteTime;

        public void Jump()
        {
            verticalSpeed = data.JumpVelocity;
            lastGroundedTime = float.NegativeInfinity;
            Jumped?.Invoke();
        }

        /// <summary>입력대로 속도를 맞추고 이동 방향으로 몸을 돌린다.</summary>
        public void Locomote()
        {
            Vector3 moveDirection = GetMoveDirection();
            Face(moveDirection);

            float maxSpeed = Input.SprintHeld ? data.RunSpeed : data.WalkSpeed;
            float targetSpeed = moveDirection.magnitude * maxSpeed;
            currentSpeed = Mathf.MoveTowards(currentSpeed, targetSpeed, data.Acceleration * Time.deltaTime);
        }

        public void StopImmediately() => currentSpeed = 0f;

        /// <summary>입력을 카메라가 보는 쪽 기준의 바닥 방향으로 바꾼다. 길이는 0~1.</summary>
        public Vector3 GetMoveDirection()
        {
            Vector3 forward = cameraTransform.forward;
            forward.y = 0f;
            forward.Normalize();

            Vector3 right = cameraTransform.right;
            right.y = 0f;
            right.Normalize();

            Vector3 direction = forward * Input.Move.y + right * Input.Move.x;
            return Vector3.ClampMagnitude(direction, 1f);
        }

        public void Face(Vector3 direction)
        {
            if (direction.sqrMagnitude < 0.0001f)
                return;

            Quaternion target = Quaternion.LookRotation(direction);
            transform.rotation = Quaternion.RotateTowards(transform.rotation, target, data.TurnSpeed * Time.deltaTime);
        }

        public void SnapFacing(Vector3 direction)
        {
            if (direction.sqrMagnitude < 0.0001f)
                return;

            transform.rotation = Quaternion.LookRotation(direction);
        }

        // ---------- 매 프레임 몸이 하는 일 ----------

        void ApplyMovement()
        {
            Vector3 rootDelta = animatorRelay.ConsumeRootDelta();
            if (Time.deltaTime <= 0f)
                return;

            Vector3 horizontal;
            if (UseRootMotion)
            {
                rootDelta.y = 0f;
                horizontal = rootDelta * RootMotionScale / Time.deltaTime;
            }
            else
            {
                horizontal = transform.forward * currentSpeed;
            }

            if (IsGrounded && !IsSliding)
                horizontal = OnSlope(horizontal, GroundNormal);
            if (IsSliding)
                horizontal = Vector3.ProjectOnPlane(Vector3.down, GroundNormal).normalized * data.SlideSpeed;

            verticalSpeed -= data.Gravity * Time.deltaTime;
            Vector3 velocity = horizontal + Vector3.up * verticalSpeed;
            controller.Move(velocity * Time.deltaTime);
        }

        void UpdateGround()
        {
            bool touching = controller.isGrounded;
            bool found = TryGetGround(out RaycastHit hit);
            bool rising = verticalSpeed > 0f;

            IsGrounded = !rising && (touching || found);
            GroundNormal = found ? hit.normal : Vector3.up;
            IsSliding = IsGrounded && Vector3.Angle(GroundNormal, Vector3.up) > controller.slopeLimit;

            if (IsGrounded && !IsSliding)
                lastGroundedTime = Time.time;

            if (IsGrounded && verticalSpeed < 0f)
                verticalSpeed = data.GroundedPush;
        }

        bool TryGetGround(out RaycastHit hit)
        {
            float radius = controller.radius;
            Vector3 origin = transform.position + Vector3.up * (radius + 0.05f);
            if (!Physics.SphereCast(origin, radius, Vector3.down, out hit,
                0.05f + data.GroundCheckDistance, data.GroundLayer, QueryTriggerInteraction.Ignore))
                return false;

            // 계단 모서리에 닿으면 법선이 비스듬하다. 닿은 점 조금 안쪽에서 진짜 면의 법선을 다시 읽는다.
            Vector3 inward = new Vector3(-hit.normal.x, 0f, -hit.normal.z).normalized * 0.02f;
            Vector3 above = hit.point + inward + Vector3.up * 0.1f;
            if (Physics.Raycast(above, Vector3.down, out RaycastHit face, 0.2f, data.GroundLayer, QueryTriggerInteraction.Ignore))
                hit = face;
            return true;
        }

        static Vector3 OnSlope(Vector3 horizontal, Vector3 groundNormal)
        {
            float speed = horizontal.magnitude;
            return Vector3.ProjectOnPlane(horizontal, groundNormal).normalized * speed;
        }
    }
}
```

#### 코드 해석

- `Update`의 세 줄이 몸의 하루입니다. 바닥을 확인하고(`UpdateGround`), 머리에게 무엇을 할지 묻고(`StateMachine.Tick`), 정해진 대로 움직입니다(`ApplyMovement`). 상태가 무엇이든 순서가 같습니다.
- `Input`: 상태가 입력을 읽어야 하므로 공개합니다. 다른 곳에서 바꾸지 못하게 `private set`입니다. 이름이 Unity의 `UnityEngine.Input` 클래스와 같지만, 클래스 안에서는 자기 멤버를 먼저 찾으므로 `Input.Move`는 이 속성을 가리킵니다.
- `Locomote`: Chapter 10의 "입력대로 속도 맞추고 몸 돌리기"를 함수로 묶었습니다. 지상과 공중 상태가 함께 씁니다.
- `SnapFacing`: 천천히 돌지 않고 한 번에 그 방향을 봅니다. 구르기를 시작할 때 씁니다.
- `ApplyMovement`의 `if (Time.deltaTime <= 0f) return;`: 일시정지나 히트스톱으로 시간이 멈추면 아무것도 하지 않습니다. 루트 이동을 시간으로 나누는 곳에서 0으로 나누지 않으려는 것이기도 합니다. 그 위에서 `ConsumeRootDelta()`는 먼저 불러 비워 둡니다.
- `if (IsSliding)`: 입력이나 루트 이동에 더하지 않고 미끄러지는 속도로 **바꿉니다**. 더하면 비탈 위쪽으로 걷는 속도가 미끄러지는 속도를 지워, `W`를 누르고 있는 동안 비탈에 멈춰 서게 됩니다.
- `static Vector3 OnSlope`: 멤버 변수를 쓰지 않는 함수라 `static`으로 두었습니다. 동작은 Chapter 08과 같습니다.

### 12-5 상태 클래스

`Scripts/Player`에 상태 클래스 넷을 파일마다 하나씩 만듭니다. 먼저 공통 부모입니다.

```csharp
using Lantern.Core;

namespace Lantern.Player
{
    public abstract class PlayerState : IState
    {
        protected readonly PlayerController Player;

        protected PlayerState(PlayerController player) => Player = player;

        public virtual void Enter() { }
        public virtual void Exit() { }
        public virtual void Tick() { }

        /// <summary>지상 또는 공중 상태로 돌아간다.</summary>
        protected void ReturnToMovement() =>
            Player.StateMachine.ChangeState(Player.IsGrounded ? Player.GroundedState : Player.AirborneState);
    }
}
```

```csharp
namespace Lantern.Player
{
    public sealed class PlayerGroundedState : PlayerState
    {
        public PlayerGroundedState(PlayerController player) : base(player) { }

        public override void Tick()
        {
            if (!Player.IsGrounded)
            {
                Player.StateMachine.ChangeState(Player.AirborneState);
                return;
            }

            if (Player.Input.RollPressed && Player.RollState.IsReady)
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
    }
}
```

```csharp
namespace Lantern.Player
{
    public sealed class PlayerAirborneState : PlayerState
    {
        public PlayerAirborneState(PlayerController player) : base(player) { }

        public override void Tick()
        {
            if (Player.IsGrounded)
            {
                Player.StateMachine.ChangeState(Player.GroundedState);
                return;
            }

            if (Player.Input.JumpPressed && Player.CanJump())
                Player.Jump();

            Player.Locomote();
        }
    }
}
```

#### 코드 해석

- 지상 상태: 바닥을 잃으면 공중으로, 구르기가 눌리면 구르기로, 점프가 눌리면 점프하고 공중으로 넘깁니다. 아무것도 아니면 걷습니다. 각 갈래 끝의 `return`으로 한 프레임에 한 가지만 합니다.
- 공중 상태: 코요테 타임 안이면 점프를 받아 줍니다. 단에서 걸어 떨어진 직후가 그런 경우입니다. 착지하면 지상으로 돌아갑니다. 공중에서는 구르기를 받지 않습니다.

이제 구르기 상태입니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    public sealed class PlayerRollState : PlayerState
    {
        float endTime;
        float readyTime;

        public PlayerRollState(PlayerController player) : base(player) { }

        public bool IsReady => Time.time >= readyTime;

        public override void Enter()
        {
            Player.SnapFacing(Player.GetMoveDirection());
            Player.StopImmediately();
            Player.UseRootMotion = true;
            Player.RootMotionScale = Player.Data.RollDistanceScale;
            endTime = Time.time + Player.Data.RollDuration;
        }

        public override void Exit()
        {
            Player.UseRootMotion = false;
            Player.RootMotionScale = 1f;
            readyTime = Time.time + Player.Data.RollCooldown;
        }

        public override void Tick()
        {
            if (Time.time >= endTime)
                ReturnToMovement();
        }
    }
}
```

#### 코드 해석

- `SnapFacing(GetMoveDirection())`: 누르고 있는 방향으로 즉시 돌아서서 구릅니다. 아무 키도 안 누르면 방향이 (0, 0, 0)이라 `SnapFacing`이 아무것도 하지 않고, 바라보던 쪽으로 구릅니다. 위험을 피하려고 구르는 것이므로 방향을 바로 받아 주는 것이 중요합니다.
- `StopImmediately`: 달리던 속도를 지웁니다. 구르기가 끝나고 걷기로 돌아갔을 때 남은 속도로 튀어 나가지 않게 합니다.
- `UseRootMotion = true`: 구르는 동안은 Chapter 11의 루트 이동으로 움직입니다. `Exit`에서 반드시 끕니다. 구르기가 끝나는 방법이 시간이 되어서든 다른 이유든, `Exit`은 항상 불리므로 끄는 곳을 한곳에 둘 수 있습니다.
- `RootMotionScale`: 구르는 동안만 루트 이동을 키우고 `Exit`에서 1로 되돌립니다. Chapter 17의 공격도 루트 모션을 쓰므로, 되돌리지 않으면 칼을 휘두를 때 몸이 크게 밀립니다.
- `readyTime`: 구르기가 끝나고 0.3초 뒤부터 다시 구를 수 있습니다. 연달아 굴러 계속 도망만 다니는 것을 막습니다.

### 12-6 상태에 맞춰 애니메이션 보내기

Chapter 11의 `RootMotionTester`가 하던 `SetTrigger("Roll")`을 이제 `PlayerAnimation`이 맡습니다. 2D 과정 Chapter 19에서 피격 애니메이션을 틀 때처럼 `StateChanged` 이벤트를 구독해 구르기 상태로 들어가는 순간 트리거를 보냅니다. `PlayerAnimation`에 더합니다.

```csharp
using Lantern.Core;
```

```csharp
static readonly int RollId = Animator.StringToHash("Roll");
```

```csharp
void Start()
{
    player.StateMachine.StateChanged += OnStateChanged;
}

void OnStateChanged(IState previous, IState next)
{
    if (next == player.RollState)
        animator.SetTrigger(RollId);
}
```

`OnDestroy`에도 `player.StateMachine.StateChanged -= OnStateChanged;`를 더합니다. `StateMachine`은 `PlayerController`의 속성 초기값(`= new StateMachine()`)으로 객체가 만들어질 때 이미 생기므로, 이 한 줄만 보면 `Awake`에서 구독해도 됩니다. `RollState`와 비교하는 것도 상태가 바뀌는 순간이라 그때는 `RollState`가 이미 있습니다. 그래도 구독은 `Start`에 모읍니다. Chapter 17부터는 `PlayerController.Awake`에서 만들어지는 상태 객체의 이벤트도 구독하는데, 두 스크립트의 `Awake` 중 어느 쪽이 먼저 불릴지 정해져 있지 않으므로 모든 `Awake`가 끝난 뒤인 `Start`에서 해야 안전합니다.

Animator에도 전이 하나를 더합니다. 착지 동작 `JumpLand`가 재생되는 동안에도 상태는 이미 지상이라 구르기를 받습니다. 그런데 Chapter 11에서 만든 `Roll` 전이는 `Locomotion`에서만 나가므로, 착지하자마자 구르면 `Roll` 트리거가 바로 쓰이지 않습니다. 그동안 `UseRootMotion`은 켜져 있으니 캐릭터는 `JumpLand` 클립의 루트 이동, 곧 0으로 제자리에 서 있다가 `Locomotion`으로 돌아간 뒤에야 늦게 구릅니다. `PlayerAnimator`에서 `JumpLand → Roll`(조건 `Roll`, Has Exit Time 끔, Duration 0.05) 전이를 만듭니다.

`PlayerInputReader`에 Chapter 11에서 만든 `RollPressed`가 있는지 확인하고, Chapter 11의 `RootMotionTester`가 남아 있으면 떼어 지웁니다.

### 12-7 따라하기 — 상태로 움직이는 모험가

1. `Scripts/Core`에 `IState`와 `StateMachine`을 만든다.
2. `PlayerMovementData`에 `RollDuration`, `RollDistanceScale`, `RollCooldown`을 더하고, `Roll` 상태의 Speed를 0.7로 낮춘다.
3. `PlayerController`를 12-4의 코드로 바꾼다.
4. `PlayerState`, `PlayerGroundedState`, `PlayerAirborneState`, `PlayerRollState`를 만든다.
5. `PlayerAnimation`에 `StateChanged` 구독과 `Roll` 트리거를 더하고, `PlayerAnimator`에 `JumpLand → Roll` 전이를 만든다.
6. 실행해 걷기, 달리기, 점프, 구르기를 해 본다. 구르는 동안 점프 키가 무시되는지, 공중에서 구르기가 안 되는지, 구르기를 연타해도 0.3초 간격이 생기는지 확인한다. 점프하고 착지하자마자 구르면 멈칫하지 않고 바로 굴러 나가는지도 확인한다.
7. `A`를 누른 채 구르면 화면 왼쪽으로 즉시 돌아서 구르는지 확인한다.
8. `PlayerAnimation`의 `OnStateChanged` 첫 줄에 `Debug.Log($"{previous} → {next}");`를 잠시 넣는다. 바닥에서 구르면 Console에 `Lantern.Player.PlayerGroundedState → Lantern.Player.PlayerRollState`가 찍힌다. 상태가 12-1의 그림대로 바뀌는지 확인한 뒤 지운다.

## 연습문제

### 1. 순서 바꾸기

`PlayerController.Update`의 세 줄에서 `StateMachine.Tick()`과 `ApplyMovement()`의 순서를 바꾸면, 점프 키를 누른 프레임에 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

점프가 한 프레임 늦게 시작됩니다. 순서를 바꾸면 `ApplyMovement`가 이번 프레임 이동을 먼저 끝내고, 그 뒤에 지상 상태의 `Tick`이 `Jump()`로 점프 속도를 넣습니다. 그 속도는 다음 프레임 이동에서야 쓰입니다. 지금처럼 상태가 먼저 고르고 몸이 나중에 움직여야 누른 프레임에 바로 뜹니다.

</details>

### 2. 공중에서 한 번 구르기

공중에서도 한 번 구를 수 있게 하려면 어느 파일의 어디를 바꾸면 되는지 쓰고, 더할 코드와 `PlayerAnimator`에 더할 전이를 쓰세요. 착지하기 전까지는 한 번만 구를 수 있어야 합니다.

<details><summary>정답</summary>

`PlayerAirborneState.cs`의 `Tick`에 지상 상태와 같은 구르기 갈래를 더하고, 공중에서 이미 굴렀는지 기억할 필드를 둡니다. 구르기가 끝나고 공중 상태로 돌아와도 같은 상태 객체이므로 값이 남아 있습니다.

```csharp
bool airRollUsed;

public void ResetAirRoll() => airRollUsed = false;

public override void Tick()
{
    if (Player.IsGrounded)
    {
        Player.StateMachine.ChangeState(Player.GroundedState);
        return;
    }

    if (!airRollUsed && Player.Input.RollPressed && Player.RollState.IsReady)
    {
        airRollUsed = true;
        Player.StateMachine.ChangeState(Player.RollState);
        return;
    }

    if (Player.Input.JumpPressed && Player.CanJump())
        Player.Jump();

    Player.Locomote();
}
```

되돌리는 곳은 공중 상태가 아니라 `PlayerGroundedState.cs`의 `Enter`입니다.

```csharp
public override void Enter() => Player.AirborneState.ResetAirRoll();
```

구르기는 0.55초이고 점프 체공은 Chapter 08의 `TimeToJumpApex` 0.35초의 두 배인 약 0.7초라, 뛰어오르고 0.15초쯤 지난 뒤에 구르면 구르는 중에 착지합니다. 그러면 구르기가 끝날 때 `ReturnToMovement`가 바로 `GroundedState`로 보내고, 공중 상태 `Tick`의 착지 갈래는 거치지 않습니다. 착지 갈래에서 되돌리면 `airRollUsed`가 `true`로 남아 다음 체공에서 구를 수 없습니다. 지상 상태로 들어오는 길은 어느 쪽이든 `Enter`를 지나므로 여기서 되돌려야 빠지지 않습니다.

Animator에는 `JumpStart → Roll`과 `JumpAir → Roll`(조건 `Roll`, Has Exit Time 끔, Duration 0.05)을 더합니다. `Roll` 전이가 `Locomotion`과 `JumpLand`에서만 나가면 공중에서는 트리거가 쓰이지 않아 구르는 동작이 나오지 않습니다. 그동안 `UseRootMotion`이 켜져 있어 수평 이동이 점프 클립의 루트 이동, 곧 0이 됩니다. 중력은 그대로 받으므로 캐릭터는 앞으로 나아가던 것을 뚝 멈추고 그 자리에서 위아래로만 움직입니다. 구르기가 공중에서 끝나면 `Roll → Locomotion` 다음 `Locomotion → JumpAir`가 이어 받습니다.

</details>

### 3. 피격으로 끊긴 구르기

구르기 도중 Chapter 20에서 만들 피격이 들어와 피격 상태로 바뀌어도 `UseRootMotion`이 꺼지는 이유를 쓰세요.

<details><summary>정답</summary>

상태 머신의 `ChangeState`는 다른 상태로 바꿀 때 항상 이전 상태의 `Exit`을 부릅니다. 구르기의 `Exit`에서 `UseRootMotion`을 끄므로, 시간이 되어 끝나든 피격으로 끊기든 꺼집니다.

</details>

---

[<< 이전 문서](./11-root-motion-animation-event.md) / [다음 문서 >>](./13-terrain.md)

[상위 문서로 돌아가기](./README.md)

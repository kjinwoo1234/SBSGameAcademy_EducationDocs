# Chapter 10 이동 블렌드 트리

## 학습 목표

- 걷기와 달리기 속도를 나누고, 가속과 감속으로 속도가 부드럽게 바뀌게 만들 수 있다.
- 실제 이동 속도를 기준값으로 쓰는 1D 블렌드 트리로 서기, 걷기, 달리기를 섞을 수 있다.
- `SetFloat`의 감쇠 시간으로 애니메이션 값이 튀지 않게 넘길 수 있다.
- 점프 시작, 공중, 착지 동작을 Animator 상태와 전이로 연결할 수 있다.

## 본문

### 10-1 발이 미끄러지는 이유

Chapter 09의 모험가는 숨 쉬는 자세 그대로 바닥을 미끄러져 다닙니다. 걸을 때는 걷기 동작을 틀면 될 것 같지만, 3D에서는 한 가지가 더 맞아야 합니다. **동작 속 발이 바닥을 밀어내는 빠르기**와 **캐릭터가 실제로 움직이는 빠르기**입니다. 둘이 다르면 발은 천천히 걷는데 몸은 빨리 가서, 얼음 위를 걷는 것처럼 보입니다.

`LanternAssets`의 걷기와 달리기는 제자리 동작이라 파일에 이동 거리가 없습니다. 발이 바닥을 미는 빠르기는 모험가 크기에서 걷기가 1초에 약 0.6미터, 달리기가 약 2미터입니다. 다리가 짧은 캐릭터라 몸을 이 빠르기에 맞추면 너무 느려서 게임이 답답합니다. 그래서 이동 속도는 조작하기 좋게 걷기 2, 달리기 5.5로 정하고, 느릴 때는 걷기 동작을, 빠를 때는 달리기 동작을 틀고, 그 사이 속도에서는 두 동작을 섞습니다. 발이 미끄러지는 것이 다 없어지지는 않지만, 선 자세로 미끄러지거나 빨리 달리면서 걷는 동작을 하는 어색함은 사라집니다. 2D 과정 Chapter 16의 **블렌드 트리**가 이 섞기를 해 줍니다.

### 10-2 걷기와 달리기

`LanternControls`의 `Gameplay`에 `Sprint` 액션을 만들고 Action Type을 `Button`, 바인딩을 `Left Shift [Keyboard]`와 `Left Stick Press [Gamepad]`로 둡니다. 누르고 있는 동안 달리고, 떼면 걷습니다.

`PlayerInputReader`에 더합니다.

```csharp
[SerializeField] InputActionReference sprintAction;

public bool SprintHeld => sprintAction.action.IsPressed();
```

`OnEnable`에도 `sprintAction.action.Enable();`을 더하고, Inspector의 **Sprint Action** 칸에 `Gameplay/Sprint`를 넣습니다.

`PlayerMovementData`의 `MoveSpeed`를 세 값으로 나눕니다.

```csharp
[Header("Move")]
[Min(0f)] public float WalkSpeed = 2f;
[Min(0f)] public float RunSpeed = 5.5f;
[Tooltip("1초에 늘거나 주는 속도")]
[Min(0f)] public float Acceleration = 20f;
[Tooltip("1초에 몸을 돌리는 각도")]
[Min(0f)] public float TurnSpeed = 720f;
```

`MoveSpeed`를 지웠으므로 `PlayerController`에서 `data.MoveSpeed`를 쓰던 곳에 오류가 납니다. 아래처럼 고칩니다.

```csharp
float currentSpeed;

public float HorizontalSpeed => currentSpeed;
public float VerticalSpeed => verticalSpeed;
```

```csharp
Vector3 moveDirection = GetMoveDirection();
Face(moveDirection);

float maxSpeed = input.SprintHeld ? data.RunSpeed : data.WalkSpeed;
float targetSpeed = moveDirection.magnitude * maxSpeed;
currentSpeed = Mathf.MoveTowards(currentSpeed, targetSpeed, data.Acceleration * Time.deltaTime);

Vector3 horizontal = transform.forward * currentSpeed;
```

#### 코드 해석

- `targetSpeed`: 지금 가고 싶은 속도입니다. 키를 떼면 이동 방향의 길이가 0이라 목표도 0입니다. 게임패드 스틱을 반만 기울이면 목표도 절반입니다.
- `Mathf.MoveTowards(지금, 목표, 최대 변화)`: 지금 값을 목표 쪽으로 최대 변화만큼만 옮깁니다. Chapter 04의 `RotateTowards`의 숫자판입니다. 1초에 20씩 바뀌므로 달리기 속도까지 약 0.3초 걸립니다. 2D 과정 Chapter 09의 가속, 감속과 같은 생각입니다.
- `transform.forward * currentSpeed`: 이동 방향 대신 **캐릭터가 바라보는 쪽**으로 갑니다. 키를 떼도 바라보던 쪽으로 감속하며 멈추고, 방향을 바꾸면 몸이 돌아가는 만큼 진행 방향도 따라 돕니다.
- `HorizontalSpeed`, `VerticalSpeed`: 애니메이션 스크립트가 읽을 값입니다.

### 10-3 Animator 파라미터

`PlayerAnimator`를 열고 **Parameters** 탭에 아래 넷을 만듭니다.

| 이름 | 종류 | 뜻 |
|---|---|---|
| `Speed` | Float | 수평 이동 속도(초당 미터) |
| `Grounded` | Bool | 바닥에 서 있는가 |
| `VerticalSpeed` | Float | 위아래 속도. 양수면 오르는 중 |
| `Jump` | Trigger | 방금 점프했다 |

### 10-4 이동 블렌드 트리

1. Animator 창의 빈 곳을 우클릭하고 **Create State > From New Blend Tree**를 누른다. 이름을 `Locomotion`으로 바꾼다.
2. `Locomotion`을 우클릭하고 **Set as Layer Default State**를 누른다. Chapter 09의 `Idle_A` 상태는 지운다.
3. `Locomotion`을 더블클릭해 안으로 들어가고, `Blend Tree`를 선택한다.
4. Inspector에서 **Blend Type**을 `1D`, **Parameter**를 `Speed`로 둔다.
5. **Motion** 목록의 **+ > Add Motion Field**를 세 번 눌러 칸 세 개를 만들고, 차례로 `Idle_A`, `Walking_A`, `Running_A` 클립을 넣는다.
6. **Automate Thresholds**의 체크를 끄고 Threshold를 0, 2, 5.5로 적는다.
7. Animator 창 왼쪽 위의 **Base Layer**를 눌러 블렌드 트리 밖으로 나온다. `Locomotion` 상태가 다시 보인다.

![Locomotion 블렌드 트리의 Inspector: 1 Blend Type 1D와 Parameter Speed, 2 Idle_A, Walking_A, Running_A 세 모션, 3 Threshold 0, 2, 5.5와 그 오른쪽의 재생 속도 1, 4 꺼진 Automate Thresholds, 5 아래 미리보기 창의 서 있는 자세](./img/10-blend-tree.png)

Threshold를 **실제 속도(초당 미터)** 로 적은 것이 핵심입니다. `Speed`에 실제 속도를 넣으면 2일 때 걷기, 5.5일 때 달리기, 3.75일 때 둘의 중간이 나와, 이동 속도만 보고 어떤 동작이 나올지 알 수 있습니다. Threshold 오른쪽 칸은 클립의 재생 속도입니다. 1보다 키우면 발이 빨라져 미끄러짐이 줄지만, 너무 키우면 종종걸음처럼 보입니다. Automate Thresholds를 켜 두면 0, 0.5, 1처럼 자동으로 나눠 버려 이 약속이 깨집니다.

### 10-5 애니메이션 값 넘기기

`Scripts/Player`에 `PlayerAnimation`을 만듭니다. 2D 과정에서는 그림이 붙은 오브젝트와 스크립트가 같은 곳에 있었지만, 이번에는 Animator가 자식 `Visual`에 있으므로 칸을 두고 직접 넣습니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// PlayerController의 상태를 Animator 파라미터로 넘긴다.
    /// </summary>
    [RequireComponent(typeof(PlayerController))]
    public sealed class PlayerAnimation : MonoBehaviour
    {
        static readonly int SpeedId = Animator.StringToHash("Speed");
        static readonly int GroundedId = Animator.StringToHash("Grounded");
        static readonly int VerticalSpeedId = Animator.StringToHash("VerticalSpeed");
        static readonly int JumpId = Animator.StringToHash("Jump");

        [SerializeField] Animator animator;
        [Tooltip("Speed 값이 목표에 다가가는 데 걸리는 시간")]
        [SerializeField] float speedDampTime = 0.1f;

        PlayerController player;

        void Awake()
        {
            player = GetComponent<PlayerController>();
            player.Jumped += OnJumped;
        }

        void OnDestroy()
        {
            player.Jumped -= OnJumped;
        }

        void Update()
        {
            animator.SetFloat(SpeedId, player.HorizontalSpeed, speedDampTime, Time.deltaTime);
            animator.SetBool(GroundedId, player.IsGrounded);
            animator.SetFloat(VerticalSpeedId, player.VerticalSpeed);
        }

        void OnJumped() => animator.SetTrigger(JumpId);
    }
}
```

#### 코드 해석

- `Animator.StringToHash("Speed")`: 파라미터 이름을 숫자 이름표로 바꿔 둡니다. 2D 과정 Chapter 16에서 본 것처럼 문자열로 매번 찾는 것보다 빠르고, 이름을 한곳에만 적게 됩니다.
- `SetFloat(이름, 값, 감쇠 시간, 지난 시간)`: 값을 바로 넣지 않고 감쇠 시간에 걸쳐 다가가게 넣습니다. 방향을 휙 바꾸거나 게임패드 스틱이 떨려 속도가 잠깐 튀어도 동작이 덜컥거리지 않습니다. 인자 두 개짜리 `SetFloat`은 값을 바로 넣습니다.
- `player.Jumped`: 점프한 순간을 알려 주는 이벤트입니다. 2D 과정 Chapter 19처럼 일이 생긴 쪽(`PlayerController`)이 알리고, 연출 쪽이 구독합니다. 아래에서 `PlayerController`에 만듭니다.

`PlayerController`에 이벤트를 만들고 점프하는 곳에서 알립니다.

```csharp
using System;
```

```csharp
public event Action Jumped;
```

```csharp
if (input.JumpPressed && CanJump())
{
    verticalSpeed = data.JumpVelocity;
    lastGroundedTime = float.NegativeInfinity;
    Jumped?.Invoke();
}
```

`Jumped`가 생겨 오류가 사라지면 `PlayerAnimation`을 `Player`에 붙이고, **Animator** 칸에 `Visual`을 끌어다 놓습니다. 실행해서 걸어 보고, `Shift`를 눌러 달려 봅니다. 서기에서 걷기, 걷기에서 달리기로 동작이 자연스럽게 바뀝니다.

### 10-6 점프 동작 잇기

점프는 세 동작으로 나뉩니다. 땅을 차고 오르는 `Jump_Start`, 공중에서 반복되는 `Jump_Idle`, 땅에 내려서는 `Jump_Land`입니다(Chapter 09-5에서 고른 클립). 2D 과정 Chapter 16에서 배운 전이와 Has Exit Time으로 잇습니다.

1. `Jump_Start`, `Jump_Idle`, `Jump_Land` 클립을 Animator 창에 끌어다 놓아 상태 셋을 만들고, 상태 이름을 차례로 `JumpStart`, `JumpAir`, `JumpLand`로 바꾼다.
2. 아래 표대로 전이를 만든다.

| 전이 | 조건 | Has Exit Time | Transition Duration |
|---|---|---|---|
| Locomotion → JumpStart | `Jump` | 끔 | 0.05 |
| JumpStart → JumpAir | 없음 | 켬(Exit Time 0.8) | 0.1 |
| Locomotion → JumpAir | `Grounded` false | 끔 | 0.15 |
| JumpAir → JumpStart | `Jump` | 끔 | 0.05 |
| JumpAir → JumpLand | `Grounded` true | 끔 | 0.05 |
| JumpStart → JumpLand | `Grounded` true, `VerticalSpeed` Less 0 | 끔 | 0.05 |
| JumpLand → Locomotion | 없음 | 켬(Exit Time 0.6) | 0.15 |

![Animator 창의 상태와 전이: 1 기본 상태 Locomotion, 2 JumpStart, 3 JumpAir, 4 JumpLand, 5 각 상태를 잇는 화살표](./img/10-jump-states.png)

`Locomotion → JumpAir`는 점프 없이 단에서 걸어 떨어질 때를 위한 전이입니다. `JumpAir → JumpStart`는 발판 끝을 지나 떨어지기 시작한 뒤 Chapter 08의 코요테 타임 안에 점프했을 때를 위한 전이입니다. 이때 Animator는 이미 `JumpAir`로 넘어가는 중이므로 이 전이가 없으면 `Jump` 트리거를 받아 줄 전이가 없습니다. 트리거는 어떤 전이가 받아 쓸 때까지 켜진 채 남으므로, 착지해 `Locomotion`으로 돌아오는 순간 땅에서 `JumpStart`가 재생됩니다. `JumpStart → JumpLand`는 낮은 턱으로 뛰어올라 `JumpStart`가 끝나기도 전에 착지했을 때를 위한 전이입니다. `VerticalSpeed` 조건은 내려오는 중일 때만 착지로 보도록 한 번 더 확인하는 안전장치입니다. Chapter 08에서 오르는 중(`rising`)에는 `IsGrounded`를 `false`로 두었으므로 보통은 `Grounded`만으로도 맞게 동작하지만, 바닥 판정 코드를 나중에 고쳐도 점프 직후 착지 동작이 나오지 않게 막아 줍니다.

`JumpLand → Locomotion`은 착지 동작이 다 끝날 때까지 기다리지 않도록 Exit Time을 0.6으로 둡니다. 착지하자마자 바로 달려 나가고 싶은 플레이어를 붙잡아 두면 답답하기 때문입니다.

그림의 전이 일곱 개를 만들었으면 `JumpLand → JumpStart` 전이를 하나 더 만듭니다. 조건은 `Jump`, Has Exit Time은 끔, Transition Duration은 0.05입니다. 착지하자마자 다시 점프했을 때를 위한 전이입니다. 이 전이가 없으면 `Jump` 트리거는 `Locomotion`으로 돌아간 뒤에야 쓰이므로, 몸은 떠오르는데 착지 동작이 이어지고 `JumpStart`는 뒤늦게 재생됩니다.

### 10-7 따라하기 — 걷고, 달리고, 뛰는 모험가

1. `Sprint` 액션을 만들어 `PlayerInputReader`에 연결한다.
2. `PlayerMovementData`를 `WalkSpeed`, `RunSpeed`, `Acceleration`으로 나누고, `PlayerController`에 `currentSpeed`와 `Jumped` 이벤트를 더한다.
3. `PlayerAnimator`에 파라미터 넷을 만들고 `Locomotion` 블렌드 트리를 Threshold 0, 2, 5.5로 만든다.
4. `PlayerAnimation`을 `Player`에 붙이고 Animator 칸에 `Visual`을 넣는다.
5. 점프 상태 셋과 10-6의 전이 여덟 개를 만든다.
6. 실행해 걷기, 달리기, 멈추기, 점프, 착지하자마자 다시 점프, 단에서 걸어 떨어지기를 해 본다.
7. 실행 중 Animator 창을 열어 두고 파란 막대가 어느 상태에 있는지, Speed 값이 어떻게 바뀌는지 본다.

이제 모험가는 이동 속도에 어울리는 동작으로 걷고, 달리고, 점프합니다.

## 연습문제

### 1. 자동 Threshold

블렌드 트리의 Threshold를 Automate Thresholds로 0, 0.5, 1로 둔 채 `Speed`에 실제 속도를 넣으면 어떤 일이 생기는지 쓰세요. 걷기 속도 2일 때 어떤 동작이 나오는지 포함합니다.

<details><summary>정답</summary>

속도가 1만 넘어도 블렌드 트리의 마지막 Threshold를 넘은 것으로 보여, 걷기 속도 2에서 이미 달리기 동작(`Running_A`)이 나옵니다. `Shift`를 누르지 않아도 달리는 동작이 나와, 걷기와 달리기가 눈으로 구분되지 않습니다.

</details>

### 2. 가속 값 바꾸기

`Acceleration`을 200으로 올렸을 때와 5로 내렸을 때 조작감이 어떻게 달라지는지 쓰세요.

<details><summary>정답</summary>

200이면 달리기 속도 5.5까지 약 0.03초라 거의 바로 최고 속도가 되어 날렵하지만 딱딱합니다. 5면 약 1.1초가 걸려 묵직하지만 굼뜹니다.

</details>

### 3. 잘못된 전이 찾기

단에서 걸어 떨어졌는데 `JumpStart` 동작이 나온다면 어느 전이가 잘못됐을지 쓰세요.

<details><summary>정답</summary>

걸어 떨어질 때는 `Jump` 트리거가 없어야 하므로 `Locomotion → JumpStart`의 조건이 `Jump`가 아니라 `Grounded` false로 잘못 들어간 경우입니다. 걸어 떨어질 때는 `Locomotion → JumpAir`가 동작해야 합니다.

</details>

---

[<< 이전 문서](./09-humanoid-avatar.md) / [다음 문서 >>](./11-root-motion-animation-event.md)

[상위 문서로 돌아가기](./README.md)

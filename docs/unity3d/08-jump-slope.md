# Chapter 08 점프와 경사로

## 학습 목표

- 원하는 점프 높이와 정점까지 걸리는 시간으로 중력과 점프 속도를 계산해 Character Controller로 점프할 수 있다.
- `Physics.SphereCast`로 발밑 바닥의 법선을 구할 수 있다.
- 내리막에서 통통 튀는 문제를 이동 속도를 경사면에 눕혀 해결할 수 있다.
- 너무 가파른 경사에 서면 미끄러져 내려오게 하고, 이동 수치를 ScriptableObject로 나눌 수 있다.

## 본문

### 08-1 점프 공식 다시 보기

2D 과정 Chapter 09에서 점프를 "얼마나 높이"와 "정점까지 몇 초"로 정하고 중력과 점프 속도를 거꾸로 계산했습니다. 3D에서도 위아래 움직임은 y 하나뿐이므로 같은 공식을 그대로 씁니다.

```text
중력        = 2 × 점프 높이 ÷ (정점 시간 × 정점 시간)
점프 속도   = 중력 × 정점 시간
```

점프 높이 1.2미터, 정점 시간 0.35초면 중력은 약 19.6, 점프 속도는 약 6.9입니다. Chapter 05에서 `gravity`를 -20으로 둔 것과 거의 같습니다.

### 08-2 이동 수치를 데이터로

수치가 늘어나므로 2D 과정 Chapter 10처럼 ScriptableObject로 나눕니다. `Scripts/Player`에 `PlayerMovementData`를 만듭니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// 플레이어 이동 수치. 점프는 높이와 정점 도달 시간으로 정의하고 중력과 초기 속도를 역산한다.
    /// </summary>
    [CreateAssetMenu(fileName = "PlayerMovementData", menuName = "Lantern/Player Movement Data")]
    public sealed class PlayerMovementData : ScriptableObject
    {
        [Header("Move")]
        [Min(0f)] public float MoveSpeed = 4f;
        [Tooltip("1초에 몸을 돌리는 각도")]
        [Min(0f)] public float TurnSpeed = 720f;

        [Header("Jump")]
        [Min(0.1f)] public float JumpHeight = 1.2f;
        [Min(0.05f)] public float TimeToJumpApex = 0.35f;
        [Tooltip("발판을 벗어난 뒤에도 점프를 허용하는 시간")]
        [Min(0f)] public float CoyoteTime = 0.12f;
        [Tooltip("바닥에 서 있을 때 아래로 살짝 누르는 속도")]
        public float GroundedPush = -2f;

        [Header("Ground")]
        public LayerMask GroundLayer;
        [Min(0f)] public float GroundCheckDistance = 0.15f;
        [Tooltip("Slope Limit보다 가파른 곳에서 미끄러져 내려가는 속도")]
        [Min(0f)] public float SlideSpeed = 6f;

        public float Gravity => 2f * JumpHeight / (TimeToJumpApex * TimeToJumpApex);
        public float JumpVelocity => Gravity * TimeToJumpApex;
    }
}
```

#### 코드 해석

- 2D 과정의 `PlayerMovementData`와 모양이 같습니다. `Gravity`는 **양수**로 계산되므로, 쓰는 쪽에서 위아래 속도에서 **뺍니다**.
- `GroundLayer`, `GroundCheckDistance`: 08-4의 바닥 법선 검사에 씁니다.
- `SlideSpeed`: 08-6의 미끄러짐에 씁니다.

`Assets/_Lantern`에 `Data` 폴더를 만들고, 그 폴더를 우클릭해 **Create > Lantern > Player Movement Data**로 `PlayerMovementData` 에셋을 만듭니다. 레이어도 하나 만듭니다. Inspector 오른쪽 위 **Layer > Add Layer...** 에서 `Ground`를 만들고, 그레이박스의 바닥, 계단, 단을 모두 `Ground` 레이어로 바꿉니다. 에셋의 **Ground Layer**에서 `Ground`를 고릅니다. 바닥이 `Default` 레이어를 떠났으므로 `CM PlayerCamera`의 Deoccluder(Chapter 06)에서 **Collide Against**에 `Ground`도 체크합니다. 빠뜨리면 카메라가 바닥과 계단을 피하지 않고 파고듭니다.

### 08-3 점프 입력과 점프

`LanternControls`의 `Gameplay`에 `Jump` 액션을 만들고 Action Type을 `Button`으로, 바인딩을 `Space [Keyboard]`와 `Button South [Gamepad]`로 둡니다. `PlayerInputReader`에 점프를 더합니다.

```csharp
[SerializeField] InputActionReference jumpAction;

public bool JumpPressed => jumpAction.action.WasPressedThisFrame();

void OnEnable()
{
    moveAction.action.Enable();
    jumpAction.action.Enable();
}
```

#### 코드 해석

- `WasPressedThisFrame()`: **이번 프레임에** 버튼이 눌렸으면 `true`입니다. 2D 과정에서는 `performed` 이벤트로 "방금 눌렀다"를 받았는데, 이렇게 프레임마다 물어보는 방법도 있습니다. 이 함수는 `Update`에서 불러야 정확합니다. `PlayerController`도 `Update`에서 움직이므로 그대로 쓸 수 있습니다.

`Player`의 **Jump Action** 칸에 `Gameplay/Jump`를 넣습니다. 점프 코드 자체는 08-7의 전체 코드에서 바닥 검사, 경사 처리와 함께 봅니다.

### 08-4 발밑 바닥의 법선

경사로를 제대로 다루려면 "발밑 바닥이 어느 쪽으로 기울었는가"를 알아야 합니다. 2D 과정 Chapter 08에서 바닥과 벽을 **법선**으로 구분했던 것을 떠올리세요. 평평한 바닥의 법선은 (0, 1, 0)이고, 기울수록 옆으로 눕습니다. 법선이 위쪽(`Vector3.up`)과 이루는 각도가 곧 **경사 각도**입니다.

법선은 발밑으로 공 하나를 떨어뜨려 보고 얻습니다. 2D 과정에서 콜라이더를 아래로 밀어 본 `Cast`의 3D판입니다. 08-4부터 08-6까지의 코드는 원리를 보려고 떼어 낸 조각입니다. `PlayerController`에는 아직 넣지 않고 08-7에서 한꺼번에 바꿉니다.

```csharp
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
```

#### 코드 해석

- `Physics.SphereCast(시작점, 반지름, 방향, out 결과, 거리, 레이어, 트리거 처리)`: 반지름이 정해진 공을 시작점에서 방향으로 밀어 보고, 처음 부딪힌 것을 `hit`에 담습니다. 부딪히면 `true`입니다.
- `origin`: 캡슐 바닥의 둥근 부분과 같은 자리에 공을 둡니다. 발밑(`transform.position`)에서 반지름만큼 올리고, 시작부터 바닥에 파묻히지 않게 0.05미터 더 올립니다.
- `out RaycastHit hit`: 부딪힌 결과가 여기에 담깁니다. `hit.normal`이 바닥의 법선, `hit.point`가 닿은 점입니다. `out`은 함수가 값을 돌려줄 칸을 하나 더 쓰는 표시로, C# 과정 Chapter 08-12에서 배운 `out` 매개변수입니다. 이 함수도 `bool`과 `hit` 두 가지를 돌려줍니다.
- `QueryTriggerInteraction.Ignore`: 트리거(Chapter 16)는 바닥으로 치지 않습니다.
- `face`: 공이 계단 모서리처럼 뾰족한 곳에 닿으면 `hit.normal`은 면이 아니라 모서리에서 공 중심을 향해 비스듬히 나옵니다. 그대로 쓰면 평평한 계단을 가파른 비탈로 보고 미끄러져 내려오게 됩니다. 그래서 닿은 점에서 계단 안쪽으로 2센티미터 들어간 곳을 위에서 광선으로 한 번 더 내려다보고, 그 면의 법선으로 바꿉니다. `Physics.Raycast`는 공 대신 가는 선을 쏘는 것이고 Chapter 16에서 자세히 다룹니다.

바닥 각도는 `Vector3.Angle(hit.normal, Vector3.up)`으로 구합니다. 두 방향 사이의 각도를 도 단위로 돌려주는 함수입니다. 평평한 바닥이면 0, 20도 경사로면 20이 나옵니다.

### 08-5 내리막에서 튀는 문제

그레이박스에 경사로를 하나 만들어 봅니다. Cube를 Position (3, 1.85, -2), Scale (2, 0.2, 6), Rotation x 40으로 두고 `Ground` 레이어로 둡니다. Position y 1.85는 비탈의 아래쪽 끝이 바닥과 만나는 높이입니다. 계단과 겹치면 x와 z만 옮깁니다. Slope Limit 45도보다 완만하므로 걸어서 오르내릴 수 있는 경사입니다. Chapter 07의 코드로 이 경사를 **내려가 보면** 모험가가 통통 튀며 내려옵니다.

완만한 경사에서는 튀지 않습니다. Chapter 07의 코드는 바닥에 서 있을 때 아래로 약 2.33m/s씩 눌러 줍니다. 4m/s로 걸을 때 바닥이 내려가는 속도는 20도 경사에서 4 × tan 20° ≈ 1.46m/s라서 누르는 힘이 이깁니다. 40도 경사에서는 4 × tan 40° ≈ 3.36m/s라서 바닥이 더 빨리 내려가고, 발이 떨어집니다. 대략 30도를 넘으면 누르는 힘만으로는 바닥을 따라가지 못합니다.

옆에서 보면 이유가 보입니다. 캐릭터는 앞으로(수평으로) 움직이는데 바닥은 아래로 기울어 있으니, 한 걸음 나갈 때마다 발이 바닥에서 떨어지고, 중력이 다시 끌어내릴 때까지 공중에 뜹니다. 공중에 뜨면 `isGrounded`가 `false`가 되어 점프도 안 되고, Chapter 10에서 붙일 애니메이션도 낙하 동작으로 바뀝니다.

```text
   수평으로 한 걸음 ──▶ ·  (허공)
   ╲                   ↓ 중력
     ╲ ← 내리막          ·
       ╲
```

해결 방법은 바닥에 서 있을 때 **이동 속도를 경사면과 나란하게 눕히는** 것입니다. `Vector3.ProjectOnPlane(속도, 법선)`은 속도에서 법선 방향 성분을 지워, 그 법선을 가진 면 위를 미끄러지는 방향으로 바꿔 줍니다. 내리막에서는 아래로 향하는 성분이 생겨 발이 바닥을 따라갑니다.

```csharp
Vector3 OnSlope(Vector3 horizontal, Vector3 groundNormal)
{
    float speed = horizontal.magnitude;
    return Vector3.ProjectOnPlane(horizontal, groundNormal).normalized * speed;
}
```

#### 코드 해석

- `Vector3.ProjectOnPlane(horizontal, groundNormal)`: 수평 속도를 경사면 위로 눕힙니다. 눕히면 길이가 조금 짧아집니다.
- `magnitude`는 벡터의 길이이고, `normalized`는 방향은 그대로 두고 길이를 1로 맞춘 새 벡터입니다. Chapter 07의 `Normalize()`는 변수 자체를 바꾸고, `normalized`는 원래 변수를 두고 결과만 돌려준다는 점이 다릅니다.
- `.normalized * speed`: 방향만 남기고 원래 빠르기를 다시 곱해, 경사에서 느려지지 않게 합니다.

### 08-6 가파른 경사에서 미끄러지기

Character Controller는 Slope Limit(45도)보다 가파른 경사를 올라가지 못하게 막습니다. 그런데 점프해서 가파른 경사 위에 내려앉으면 그 자리에 붙어 서 버립니다. 다시 뛰어서 더 높이 올라가면 막아 둔 곳에 올라설 수 있습니다.

이를 막으려고 가파른 바닥 위에서는 비탈을 따라 **아래로 미끄러지게** 합니다. 미끄러질 방향은 아래쪽(`Vector3.down`)을 경사면에 눕힌 방향입니다.

```csharp
Vector3 slide = Vector3.ProjectOnPlane(Vector3.down, groundNormal).normalized * data.SlideSpeed;
```

미끄러지는 동안에는 입력으로 만든 속도를 더하지 않고 이 속도로 **바꿉니다**. 60도 비탈에서 미끄러지는 속도 6m/s의 수평 성분은 6 × cos 60° = 3m/s뿐이라, 비탈 쪽으로 걷는 4m/s를 더하면 몸이 비탈을 계속 밀어 그 자리에 멈춥니다.

미끄러지는 동안에는 점프도 막습니다. 가파른 곳을 점프로 계속 기어오르지 못하게 하려는 것입니다.

### 08-7 전체 코드

`PlayerController`를 아래처럼 정리합니다. Chapter 07의 내용에 점프, 바닥 검사, 경사 처리를 합치고 수치를 데이터 에셋으로 옮겼습니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    [RequireComponent(typeof(CharacterController), typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
        [SerializeField] Transform cameraTransform;
        [SerializeField] PlayerMovementData data;

        CharacterController controller;
        PlayerInputReader input;
        float verticalSpeed;
        float lastGroundedTime = float.NegativeInfinity;

        public bool IsGrounded { get; private set; }
        public bool IsSliding { get; private set; }
        public Vector3 GroundNormal { get; private set; } = Vector3.up;

        void Awake()
        {
            controller = GetComponent<CharacterController>();
            input = GetComponent<PlayerInputReader>();
        }

        void Update()
        {
            UpdateGround();

            if (input.JumpPressed && CanJump())
            {
                verticalSpeed = data.JumpVelocity;
                lastGroundedTime = float.NegativeInfinity;
            }

            verticalSpeed -= data.Gravity * Time.deltaTime;

            Vector3 moveDirection = GetMoveDirection();
            Face(moveDirection);

            Vector3 horizontal = moveDirection * data.MoveSpeed;
            if (IsGrounded && !IsSliding)
                horizontal = OnSlope(horizontal, GroundNormal);
            if (IsSliding)
                horizontal = Vector3.ProjectOnPlane(Vector3.down, GroundNormal).normalized * data.SlideSpeed;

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

        bool CanJump() => !IsSliding && Time.time - lastGroundedTime <= data.CoyoteTime;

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

        Vector3 OnSlope(Vector3 horizontal, Vector3 groundNormal)
        {
            float speed = horizontal.magnitude;
            return Vector3.ProjectOnPlane(horizontal, groundNormal).normalized * speed;
        }

        Vector3 GetMoveDirection()
        {
            Vector3 forward = cameraTransform.forward;
            forward.y = 0f;
            forward.Normalize();

            Vector3 right = cameraTransform.right;
            right.y = 0f;
            right.Normalize();

            Vector3 direction = forward * input.Move.y + right * input.Move.x;
            return Vector3.ClampMagnitude(direction, 1f);
        }

        void Face(Vector3 direction)
        {
            if (direction.sqrMagnitude < 0.0001f)
                return;

            Quaternion target = Quaternion.LookRotation(direction);
            transform.rotation = Quaternion.RotateTowards(transform.rotation, target, data.TurnSpeed * Time.deltaTime);
        }
    }
}
```

#### 코드 해석

- `UpdateGround`: 프레임 처음에 바닥 상태를 한 번 정리합니다. Character Controller의 `isGrounded`와 SphereCast 중 하나라도 바닥을 찾으면 서 있는 것으로 봅니다. `isGrounded`만 쓰면 내리막에서 한 프레임씩 놓치고, SphereCast만 쓰면 레이어를 깜빡 잊은 바닥에서 놓치기 때문에 둘을 함께 씁니다.
- `IsSliding`: 바닥 각도가 Character Controller의 Slope Limit보다 크면 미끄러지는 중입니다. 같은 기준을 써야 "못 올라가는 곳"과 "미끄러지는 곳"이 일치합니다. 이때 `horizontal`에는 `+=`가 아니라 `=`로 넣어, `W`를 누르고 있어도 미끄러져 내려옵니다.
- `lastGroundedTime`: 미끄러지지 않고 서 있던 마지막 시각입니다. 2D 과정 Chapter 09의 **코요테 타임**처럼, 발판 끝을 지나 0.12초 안에는 점프를 받아 줍니다. 점프하면 이 값을 아주 옛날로 돌려 공중에서 또 뛰지 못하게 합니다.
- `verticalSpeed -= data.Gravity * Time.deltaTime`: `Gravity`가 양수라서 뺍니다.
- `rising`: 위로 올라가는 중에는 발밑에 바닥이 잡혀도 서 있는 것으로 치지 않습니다. 점프 직후 몇 프레임은 발이 아직 바닥 가까이 있어 SphereCast에 바닥이 잡히는데, 이때 서 있다고 보면 코요테 타임이 다시 채워져 공중에서 한 번 더 뛸 수 있고, 수평 속도가 경사면에 눕혀져 점프 방향이 비틀립니다.

`Player`의 **Data** 칸에 `PlayerMovementData` 에셋을 넣습니다. 지금까지 `PlayerController`에 있던 `moveSpeed`, `gravity` 같은 칸은 사라지고 모두 에셋에서 고칩니다.

![PlayerMovementData 에셋의 Inspector: 1 Move의 MoveSpeed와 TurnSpeed, 2 Jump의 JumpHeight와 TimeToJumpApex와 CoyoteTime, 3 Ground의 Ground Layer(Ground)와 SlideSpeed](./img/08-movement-data.png)

### 08-8 따라하기 — 점프하고 비탈을 걷는 모험가

1. `PlayerMovementData` 스크립트와 에셋을 만든다. `Ground` 레이어를 만들어 그레이박스의 바닥, 계단, 단에 지정하고, 에셋의 Ground Layer와 Deoccluder의 Collide Against에서도 `Ground`를 고른다.
2. `Jump` 액션을 만들고 `PlayerInputReader`에 연결한다.
3. `PlayerController`를 08-7의 코드로 바꾸고 Data 칸에 에셋을 넣는다.
4. 08-5에서 만든 40도 비탈은 그대로 두고 60도 비탈을 하나 더 만든다. Cube를 Position (3, 1.25, 2.5), Scale (2, 0.2, 3), Rotation x 60으로 두고 `Ground` 레이어로 둔다.
5. 실행해 `Space`로 점프하고, 단 끝에서 막 떨어진 순간에도 점프가 되는지 확인한다.
6. 계단을 걸어 올라 단 위에 서는지, 40도 비탈을 내려가며 통통 튀지 않는지, 60도 비탈 위로 뛰어오르면 `W`를 누르고 있어도 미끄러져 내려오는지 확인한다.
7. 실행 중 에셋의 JumpHeight를 바꿔 보고, 멈춘 뒤에도 값이 남는지 확인한다. 2D 과정 Chapter 10에서 본 것처럼 에셋 값은 남는다.

이제 모험가는 걷고, 돌고, 뛰고, 비탈을 다닙니다. 하지만 미끄러지듯 움직이는 T자 자세 그대로입니다. 다음 장부터 사람 모양 캐릭터에 애니메이션을 입힙니다.

## 연습문제

### 1. 점프 공식 계산

점프 높이 2미터, 정점 시간 0.4초일 때 `Gravity`와 `JumpVelocity`를 계산하세요.

- 출력: 두 값, 소수 첫째 자리까지

<details><summary>정답</summary>

`Gravity` = 2 × 2 ÷ 0.16 = 25.0, `JumpVelocity` = 25 × 0.4 = 10.0입니다.

</details>

### 2. rising 조건 제거

08-7의 `UpdateGround`에서 `!rising &&`를 빼면 어떤 문제가 생기는지 쓰세요.

- 조건: 점프 버튼을 아주 빠르게 두 번 누를 때를 기준으로

<details><summary>정답</summary>

`!rising`을 빼면 점프 직후 발밑 바닥이 아직 SphereCast에 잡혀 서 있는 것으로 보고 `lastGroundedTime`이 다시 채워집니다. 그래서 공중에서 두 번째 점프가 됩니다.

</details>

### 3. 점프 버퍼 추가

2D 과정 Chapter 09의 **점프 버퍼**를 08-7에 넣으려면 무엇을 저장하고 어디서 확인해야 하는지 쓰세요.

- 출력: 추가할 변수 하나와 점프 조건이 어떻게 바뀌는지

<details><summary>정답</summary>

점프 버퍼는 `lastJumpPressedTime`에 누른 시각을 저장하고, `input.JumpPressed` 대신 `Time.time - lastJumpPressedTime <= 버퍼 시간`을 점프 조건으로 쓴 뒤 점프하면 그 값을 아주 옛날로 돌립니다.

</details>

---

[<< 이전 문서](./07-camera-relative-move.md) / [다음 문서 >>](./09-humanoid-avatar.md)

[상위 문서로 돌아가기](./README.md)

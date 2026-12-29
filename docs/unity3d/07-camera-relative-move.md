# Chapter 07 카메라 기준 이동과 회전

## 학습 목표

- 월드 기준 이동과 카메라 기준 이동의 차이를 설명할 수 있다.
- 카메라의 앞, 오른쪽 방향을 바닥 평면으로 눌러 입력을 이동 방향으로 바꿀 수 있다.
- 캐릭터가 이동하는 방향으로 일정한 속도로 몸을 돌리게 만들 수 있다.

## 본문

### 07-1 W는 어느 쪽인가

Chapter 05의 모험가는 `W`를 누르면 늘 월드의 +z로 걸어갑니다. 카메라가 +z를 바라볼 때는 자연스럽지만, 카메라를 반 바퀴 돌려 -z를 보게 하면 `W`를 눌렀는데 캐릭터가 화면 아래쪽, 즉 카메라 쪽으로 걸어옵니다.

3인칭 게임에서 플레이어가 기대하는 것은 **`W`를 누르면 화면 안쪽으로**, **`D`를 누르면 화면 오른쪽으로** 가는 것입니다. 화면 안쪽은 카메라가 바라보는 쪽이므로, 입력을 **카메라의 방향**을 기준으로 바꿔야 합니다.

| 방식 | `W`를 누르면 | 어울리는 게임 |
|---|---|---|
| 월드 기준 | 늘 +z로 간다 | 카메라가 돌지 않는 탑뷰 게임 |
| 카메라 기준 | 카메라가 보는 쪽으로 간다 | 3인칭 액션 게임 |

### 07-2 카메라 방향을 바닥에 눕히기

Chapter 04에서 배운 `transform.forward`와 `transform.right`를 카메라에 쓰면 카메라가 보는 앞과 오른쪽을 얻습니다. 그런데 3인칭 카메라는 캐릭터를 **위에서 비스듬히 내려다보기** 때문에 앞 방향이 땅 쪽으로 기울어 있습니다. 그대로 쓰면 앞 방향의 일부가 땅을 가리키는 데 쓰여, 바닥을 따라 나아가는 몫이 줄고 캐릭터가 느리게 걷습니다.

그래서 Chapter 04의 포탑처럼 **y를 0으로 눌러** 바닥과 나란한 방향으로 만듭니다. y를 지우면 길이가 1보다 짧아지므로 다시 길이 1로 늘려 줍니다.

```text
카메라 앞 (0, -0.5, 0.87)  →  y 지우기 (0, 0, 0.87)  →  길이 1로 (0, 0, 1)
```

그다음 입력의 앞뒤(y)는 카메라 앞에, 좌우(x)는 카메라 오른쪽에 곱해 더합니다.

```text
이동 방향 = 카메라 앞 × 입력 y + 카메라 오른쪽 × 입력 x
```

`W`만 누르면 입력이 (0, 1)이라 카메라 앞만 남고, `D`만 누르면 (1, 0)이라 카메라 오른쪽만 남습니다.

### 07-3 이동 방향 코드

`PlayerController`에 카메라를 넣을 칸과 방향을 계산하는 함수를 더합니다. 아래는 Chapter 05-6의 코드에 바뀐 부분을 합친 전체입니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    [RequireComponent(typeof(CharacterController), typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
        [SerializeField] Transform cameraTransform;
        [SerializeField] float moveSpeed = 4f;
        [SerializeField] float gravity = -20f;
        [Tooltip("바닥에 서 있을 때 아래로 살짝 누르는 속도")]
        [SerializeField] float groundedPush = -2f;

        CharacterController controller;
        PlayerInputReader input;
        float verticalSpeed;

        public bool IsGrounded => controller.isGrounded;

        void Awake()
        {
            controller = GetComponent<CharacterController>();
            input = GetComponent<PlayerInputReader>();
        }

        void Update()
        {
            if (IsGrounded && verticalSpeed < 0f)
                verticalSpeed = groundedPush;

            verticalSpeed += gravity * Time.deltaTime;

            Vector3 velocity = GetMoveDirection() * moveSpeed;
            velocity.y = verticalSpeed;
            controller.Move(velocity * Time.deltaTime);
        }

        /// <summary>입력을 카메라가 보는 쪽 기준의 바닥 방향으로 바꾼다. 길이는 0~1.</summary>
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
    }
}
```

#### 코드 해석

- `cameraTransform`: 실제 카메라인 `Main Camera`를 넣습니다. Cinemachine Camera가 아니라 Brain이 움직이는 `Main Camera`의 방향이 화면에 보이는 방향입니다.
- `forward.y = 0f; forward.Normalize();`: 07-2의 "y 지우기 → 길이 1로"입니다. `Normalize()`는 방향은 그대로 두고 길이만 1로 맞추는 함수입니다. 바뀐 값이 그 변수에 바로 들어갑니다.
- `forward * input.Move.y + right * input.Move.x`: 07-2의 식 그대로입니다.
- `Vector3.ClampMagnitude(direction, 1f)`: 길이가 1을 넘으면 1로 줄입니다. 입력 자체는 이미 길이 1 이하지만, 계산 중 소수점 오차로 1을 조금 넘을 수 있어 한 번 더 막아 둡니다. 게임패드 스틱을 살짝 기울이면 길이가 1보다 작아 천천히 걷는 것은 그대로 살아 있습니다.

`Player`의 **Camera Transform** 칸에 Hierarchy의 `Main Camera`를 끌어다 놓고 실행합니다. 카메라를 어느 쪽으로 돌려도 `W`는 화면 안쪽, `S`는 화면 바깥쪽으로 갑니다. 하지만 모험가는 여전히 한쪽만 바라본 채 미끄러집니다.

### 07-4 가는 쪽으로 몸 돌리기

캐릭터는 걸어가는 쪽을 바라봐야 합니다. Chapter 04-5의 `LookRotation`과 `RotateTowards`를 그대로 씁니다. 이번에는 목표 위치가 아니라 **이동 방향**을 바라봅니다.

`PlayerController`에 `turnSpeed` 필드와 `Face` 함수를 더하고, `Update`는 아래 코드로 바꿉니다.

```csharp
[SerializeField] float turnSpeed = 720f;
```

```csharp
void Update()
{
    if (IsGrounded && verticalSpeed < 0f)
        verticalSpeed = groundedPush;

    verticalSpeed += gravity * Time.deltaTime;

    Vector3 moveDirection = GetMoveDirection();
    Face(moveDirection);

    Vector3 velocity = moveDirection * moveSpeed;
    velocity.y = verticalSpeed;
    controller.Move(velocity * Time.deltaTime);
}

/// <summary>주어진 바닥 방향을 향해 turnSpeed만큼씩 몸을 돌린다.</summary>
void Face(Vector3 direction)
{
    if (direction.sqrMagnitude < 0.0001f)
        return;

    Quaternion target = Quaternion.LookRotation(direction);
    transform.rotation = Quaternion.RotateTowards(transform.rotation, target, turnSpeed * Time.deltaTime);
}
```

#### 코드 해석

- `turnSpeed = 720f`: 1초에 720도, 즉 반 바퀴(180도)를 0.25초에 돕니다. 너무 느리면 굼떠 보이고, 너무 빠르면 휙휙 돌아 어색합니다.
- `if (direction.sqrMagnitude < 0.0001f) return;`: 키를 떼면 이동 방향이 (0, 0, 0)입니다. 길이 0인 방향은 바라볼 수 없으므로 돌리지 않고 **마지막으로 보던 쪽을 그대로** 봅니다. 이 줄이 없으면 키를 뗄 때마다 캐릭터가 +z를 향해 휙 돌아섭니다.
- `transform.rotation`: `Player` 부모를 돌립니다. 자식인 `Visual`과 `CameraTarget`도 함께 돕니다.

실행해 보면 모험가가 걷는 쪽으로 몸을 돌립니다. 이때 카메라까지 같이 돌면 안 됩니다. `CameraTarget`이 `Player`의 자식이라 함께 돌기 때문에, Orbital Follow가 대상의 방향을 따라 궤도를 돌리도록 설정되어 있으면 몸이 돌 때 카메라도 같이 돌아 버립니다.

### 07-5 카메라가 따라 돌지 않게

3인칭 카메라는 캐릭터가 어디를 보든 **마우스로 정한 방향을 지켜야** 합니다. 캐릭터가 돌 때마다 카메라도 돌면, 오른쪽으로 걸으려고 `D`를 누르는 순간 카메라가 같이 돌아 "오른쪽"이 계속 바뀝니다.

1. `CM PlayerCamera`의 **Cinemachine Orbital Follow**에서 **Binding Mode** 칸을 찾는다.
2. **Binding Mode**가 `World Space`인지 확인한다. 새로 만든 FreeLook Camera는 기본값이 `World Space`다. 다른 값이면 `World Space`로 바꾼다.

| Binding Mode | 궤도의 기준 | 결과 |
|---|---|---|
| Lock To Target With World Up 등 | 대상의 방향 | 캐릭터가 돌면 카메라도 돈다 |
| World Space | 월드의 방향 | 캐릭터가 돌아도 카메라는 마우스로 정한 방향을 지킨다 |

![Orbital Follow의 설정: 1 World Space로 둔 Binding Mode, 2 Position Damping](./img/07-binding-mode.png)

다시 실행해 `D`를 누르고 있으면, 모험가는 화면 오른쪽으로 돌아서 걸어가고 카메라는 제자리를 지킵니다. 마우스를 움직이면 카메라가 돌고, 그 방향에 맞춰 `W`의 뜻도 바뀝니다.

### 07-6 따라하기 — 화면 기준으로 걷는 모험가

1. `PlayerController`에 `cameraTransform`과 `GetMoveDirection`을 더하고, Camera Transform 칸에 `Main Camera`를 넣는다.
2. `turnSpeed`와 `Face`를 더한다.
3. `CM PlayerCamera`의 Orbital Follow Binding Mode를 `World Space`로 바꾼다.
4. 실행해 카메라를 네 방향으로 돌려 가며 `W`, `A`, `S`, `D`가 늘 화면 기준인지 확인한다.
5. `S`를 눌러 카메라 쪽으로 걸어오게 한 뒤 키를 떼었을 때 모험가가 그 방향을 그대로 바라보는지 확인한다.
6. `turnSpeed`를 180과 2000으로 바꿔 보며 느낌을 비교하고, 마음에 드는 값으로 정한다.

이제 3인칭 게임의 기본 조작이 갖춰졌습니다.

## 연습문제

### 1. y를 지우면 생기는 일

07-3에서 `forward.y = 0f;` 줄을 지우면 카메라가 위에서 내려다볼 때 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

y를 안 지우면 앞 방향의 일부가 땅 쪽을 가리켜 바닥과 나란한 성분이 줄어듭니다. 위에서 내려다볼수록 앞으로 느리게 가고, 바로 위에서 내려다보면 거의 나아가지 않습니다.

</details>

### 2. 바닥에 눕힌 방향 구하기

카메라의 앞 방향이 (0.6, -0.5, 0.6)일 때, 바닥에 눕혀 길이 1로 만든 방향을 구하세요.

- 출력: 소수 둘째 자리까지의 (x, y, z)
- 조건: 길이 1인 (a, 0, a)에서 a는 약 0.71

<details><summary>정답</summary>

y를 0으로 만든 (0.6, 0, 0.6)을 길이 1로 늘린 (0.71, 0, 0.71)입니다.

</details>

### 3. 길이 검사를 지웠을 때

07-4의 `Face`에서 `sqrMagnitude` 검사를 지웠을 때 키를 떼면 어떻게 되는지 쓰세요.

<details><summary>정답</summary>

검사를 지우면 길이 0인 방향으로 `LookRotation`을 불러 기본 회전(+z)을 향해 돌아서고, Console에 `Look rotation viewing vector is zero` 메시지가 찍힙니다.

</details>

---

[<< 이전 문서](./06-third-person-camera.md) / [다음 문서 >>](./08-jump-slope.md)

[상위 문서로 돌아가기](./README.md)

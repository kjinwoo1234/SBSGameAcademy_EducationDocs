# Chapter 05 Character Controller로 걷기

## 학습 목표

- 3D 캐릭터를 Rigidbody 대신 Character Controller로 움직이는 이유를 설명할 수 있다.
- Input System의 `Vector2` 액션으로 앞뒤, 좌우 입력을 한 번에 읽을 수 있다.
- `CharacterController.Move`로 캐릭터를 움직이고 벽에 막히게 할 수 있다.
- Character Controller가 중력을 계산하지 않는다는 것을 알고, 떨어지는 속도를 직접 더할 수 있다.

## 본문

### 05-1 Rigidbody와 Character Controller

2D 과정의 기사는 **Rigidbody 2D**에 속도를 넣어 움직였습니다. 3D에도 Rigidbody가 있지만, 사람 캐릭터에 쓰면 손볼 것이 많습니다. 계단 턱에 걸려 멈추고, 경사로에서 미끄러지고, 다른 물체에 부딪히면 튕겨 나가고, 넘어지지 않게 회전을 막아야 합니다. 2D에서도 Constraints와 마찰 0 재질로 이런 문제를 잡았는데, 3D에서는 방향이 하나 더 늘어 더 까다롭습니다.

그래서 Unity는 사람처럼 걷는 캐릭터 전용으로 **Character Controller** 컴포넌트를 따로 줍니다. 캡슐 모양 콜라이더에 "이만큼 움직여 줘"라고 시키면, 벽에 막히면 멈추고, 낮은 턱은 올라서고, 너무 가파른 경사는 오르지 않게 알아서 처리합니다. 대신 물리 엔진의 힘과 중력은 받지 않으므로 **떨어지는 것은 코드로 직접** 만듭니다.

| 구분 | Rigidbody | Character Controller |
|---|---|---|
| 움직이는 법 | 속도나 힘을 주면 물리 엔진이 옮긴다 | `Move(이동량)`을 부르면 그만큼 옮긴다 |
| 중력 | 물리 엔진이 자동으로 준다 | 없다. 직접 더한다 |
| 계단과 경사 | 직접 처리해야 한다 | Step Offset과 Slope Limit으로 처리한다 |
| 다른 물체에 밀림 | 밀리고 튕긴다 | 밀리지 않는다 |
| 어울리는 것 | 굴러가는 공, 상자, 차 | 사람, 몬스터 |

이 과정의 플레이어와 적은 Character Controller로, 굴러가는 통이나 날아가는 투사체는 Rigidbody(Chapter 16)로 만듭니다.

### 05-2 플레이어 오브젝트 만들기

Chapter 03에서 만든 `Adventurer`를 플레이어로 바꿉니다. 지금부터는 플레이어를 실제 게임 씬에서 만듭니다.

1. Chapter 01의 `Sandbox`처럼 **File > New Scene**에서 **Outdoors (URP)** 를 골라 만들고, `Geometry`를 지운 뒤 `Assets/_Lantern/Scenes`에 `Stage01`로 저장한다. `Main Camera`에 붙은 `FreeCamera` 스크립트는 이름 왼쪽의 체크를 꺼 둔다. 켜 두면 실행 중에 WASD와 마우스가 카메라까지 함께 움직인다.
2. `Main Camera`를 Position (0, 8, -8), Rotation (40, 0, 0)에 두어 위에서 비스듬히 내려다보게 한다. 템플릿의 카메라는 반대쪽인 -z를 보고 있어서, 그대로 두면 다음 단계에서 붙여 넣을 벽에 가려 플레이어가 보이지 않는다. 카메라는 다음 장에서 제대로 만든다.
3. `Sandbox` 씬의 그레이박스 바닥, 벽, 계단, 단을 모두 골라 복사(`Ctrl` + `C`)하고 `Stage01`에 붙여 넣는다(`Ctrl` + `V`). 걸어 볼 연습 공간으로 쓴다.
4. `Knight.fbx`로 Chapter 03-3처럼 `Player` 부모와 `Visual` 자식을 만든다. 부모 이름은 이번에는 `Player`로 짓고 Position을 (0, 0, 0)에 둔다.
5. `Player`에 **Add Component**로 `Character Controller`를 붙인다.
6. **Center**를 (0, 0.9, 0), **Radius**를 0.3, **Height**를 1.8로 둔다.

![Player의 Inspector와 Scene 뷰: 1 Character Controller 컴포넌트, 2 Center (0, 0.9, 0), 3 Radius 0.3과 Height 1.8, 4 모험가 몸을 감싼 초록 캡슐 선](./img/05-character-controller.png)

Center를 키의 절반인 0.9만큼 올린 이유는 2D 과정의 Capsule Collider 2D Offset과 같습니다. `Player`의 위치는 발밑이므로 캡슐의 가운데를 키의 절반만큼 올려야 발과 캡슐 바닥이 맞습니다.

### 05-3 2차원 입력 액션

2D 과정의 Move 액션은 좌우 하나의 축이라 `float` 값 하나였습니다. 이번에는 앞뒤와 좌우를 함께 받아야 하므로 숫자 두 개를 묶은 `Vector2`로 받습니다.

1. `Assets/_Lantern`에 `Input` 폴더를 만들고 **Create > Input Actions**로 `LanternControls`를 만든다.
2. 더블클릭해 열고 Action Maps에 `Gameplay`를 만든다.
3. 첫 액션 이름을 `Move`로 바꾸고 **Action Type**을 `Value`, **Control Type**을 `Vector 2`로 둔다.
4. `Move`의 **+**에서 **Add Up\Down\Left\Right Composite**를 고른다. 묶음 이름을 `WASD`로 바꾸고 Up에 `W`, Down에 `S`, Left에 `A`, Right에 `D`를 지정한다.
5. 액션 맵을 만들 때 함께 생긴 빈 바인딩 `<No Binding>`을 골라 **Path**에 `Left Stick [Gamepad]`를 지정한다.
6. **Save Asset**을 누른다.

![LanternControls 편집 창: 1 Gameplay 액션 맵, 2 Move 액션과 WASD 묶음의 Up, Down, Left, Right, 3 Left Stick 바인딩, 4 Control Type Vector 2](./img/05-input-move-vector2.png)

| 설정 | 돌려주는 값 |
|---|---|
| Control Type `Vector 2` | (x, y) 두 숫자. x는 좌우(-1\~1), y는 앞뒤(-1\~1) |
| Up\Down\Left\Right Composite | 키 네 개를 한 `Vector2`로 묶는다. `W`는 (0, 1), `D`는 (1, 0), `W`와 `D`를 함께 누르면 약 (0.71, 0.71) |

`W`와 `D`를 함께 눌렀을 때 (1, 1)이 아니라 (0.71, 0.71)인 점에 주의하세요. 길이가 1이 되도록 줄여 준 값입니다. (1, 1)이면 대각선으로 갈 때 1.4배 빨라지기 때문입니다.

### 05-4 입력을 읽는 스크립트

2D 과정의 `PlayerInputReader`와 같은 역할입니다. `Assets/_Lantern/Scripts/Player`에 만듭니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Player
{
    /// <summary>
    /// Input System 액션을 읽어 다른 스크립트가 쓰기 쉬운 값으로 바꿔 둔다.
    /// </summary>
    public sealed class PlayerInputReader : MonoBehaviour
    {
        [SerializeField] InputActionReference moveAction;

        public Vector2 Move { get; private set; }

        void OnEnable()
        {
            moveAction.action.Enable();
        }

        void Update()
        {
            Move = moveAction.action.ReadValue<Vector2>();
        }
    }
}
```

#### 코드 해석

- `namespace Lantern.Player`: 이 게임의 코드는 `Lantern` 이름 아래에 모읍니다. 2D 과정의 `Bastion`과 같은 이유입니다.
- `ReadValue<Vector2>()`: Move의 Control Type이 Vector 2이므로 `Vector2`로 읽습니다. `Move.x`는 좌우, `Move.y`는 앞뒤입니다.

`Player`에 붙이고, Project 창에서 `LanternControls`를 펼쳐 `Gameplay/Move`를 **Move Action** 칸에 넣습니다.

### 05-5 Move로 걷기

이제 입력대로 캐릭터를 옮깁니다. 입력의 y(앞뒤)를 월드의 z(앞뒤)에 넣는다는 점이 2D와 다릅니다. 같은 폴더에 `PlayerController`를 만듭니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// 플레이어 이동. Character Controller에 이번 프레임의 이동량을 넘겨 움직인다.
    /// </summary>
    [RequireComponent(typeof(CharacterController), typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
        [SerializeField] float moveSpeed = 4f;

        CharacterController controller;
        PlayerInputReader input;

        void Awake()
        {
            controller = GetComponent<CharacterController>();
            input = GetComponent<PlayerInputReader>();
        }

        void Update()
        {
            Vector3 velocity = new Vector3(input.Move.x, 0f, input.Move.y) * moveSpeed;
            controller.Move(velocity * Time.deltaTime);
        }
    }
}
```

#### 코드 해석

- `new Vector3(input.Move.x, 0f, input.Move.y)`: 입력 (x, y)를 바닥 평면의 (x, 0, z)로 옮깁니다. 높이(y)는 0으로 둡니다.
- `* moveSpeed`: 1초에 움직일 거리(미터)를 곱해 **속도**를 만듭니다.
- `controller.Move(이동량)`: 캐릭터를 그만큼 옮깁니다. 가는 길에 벽이 있으면 벽 앞에서 멈추고, 벽을 따라 미끄러집니다. 넘기는 값은 속도가 아니라 **이번 프레임의 이동량**이므로 `Time.deltaTime`을 곱합니다. Rigidbody의 `linearVelocity`에 속도를 넣을 때는 곱하지 않았던 것과 다릅니다.
- 물리 엔진에 맡기지 않으므로 `FixedUpdate`가 아니라 `Update`에서 부릅니다.

`PlayerController`를 `Player`에 붙입니다. Inspector에 **Move Speed** 칸이 4로 보이면 준비가 끝났습니다.

실행하고 `WASD`를 눌러 봅니다. 모험가가 바닥을 미끄러지듯 움직이고 벽에 막힙니다. 아직 몸이 돌지 않고, 계단 끝에서 떨어지지도 않습니다. 회전은 Chapter 07에서 다루고, 떨어지는 것은 지금 고칩니다.

### 05-6 직접 만드는 중력

계단 위 단에서 걸어 나가 보면 모험가가 허공을 걷습니다. Character Controller는 중력을 계산하지 않기 때문입니다. 2D 과정 Chapter 09에서 중력을 직접 계산해 점프 손맛을 냈던 것처럼, 여기서도 **떨어지는 속도**를 변수로 들고 매 프레임 키웁니다.

`PlayerController`를 아래처럼 고칩니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    [RequireComponent(typeof(CharacterController), typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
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

            Vector3 velocity = new Vector3(input.Move.x, 0f, input.Move.y) * moveSpeed;
            velocity.y = verticalSpeed;
            controller.Move(velocity * Time.deltaTime);
        }
    }
}
```

#### 코드 해석

- `verticalSpeed`: 위아래 속도(초당 미터)입니다. 음수면 떨어지는 중입니다.
- `verticalSpeed += gravity * Time.deltaTime`: 1초마다 20씩 더 빨리 떨어집니다. 현실의 중력은 9.81이지만 게임에서는 그보다 세게 두어야 둥둥 뜨는 느낌이 줄어듭니다. 2D 과정 Chapter 09에서 중력을 키웠던 것과 같은 이유입니다.
- `controller.isGrounded`: **바로 앞 `Move` 호출에서** 캡슐 아래쪽이 무언가에 닿았으면 `true`입니다. 직접 레이캐스트를 쏘지 않아도 바닥 판정을 알려 줍니다.
- `if (IsGrounded && verticalSpeed < 0f) verticalSpeed = groundedPush`: 바닥에 서 있으면 떨어지는 속도를 작은 값으로 되돌립니다. 되돌리지 않으면 서 있는 동안에도 속도가 계속 쌓여, 단에서 걸어 나가는 순간 엄청난 속도로 바닥에 꽂힙니다.
- `groundedPush`가 0이 아니라 -2인 이유: `isGrounded`는 **아래로 움직이다 바닥에 닿아야** `true`가 됩니다. 0으로 두면 서 있을 때 한 프레임에 내려가는 양이 `gravity * Time.deltaTime * Time.deltaTime`, 60 FPS에서 약 0.006미터뿐입니다. 평평한 바닥에서는 이것으로도 닿지만, 내리막이나 계단을 내려갈 때는 앞으로 가는 사이 바닥이 그보다 더 내려가 발이 잠깐 뜹니다. 그 프레임마다 `isGrounded`가 `false`가 되어 `true`와 `false`가 번갈아 나옵니다. -2로 눌러 두면 한 프레임에 약 0.04미터씩 내려가 완만한 내리막에서는 바닥을 따라 붙습니다. 가파른 내리막이나 계단처럼 바닥이 그보다 빨리 낮아지는 곳에서는 여전히 발이 잠깐 뜹니다. 이 문제는 Chapter 08에서 바닥을 따로 검사해 고칩니다.

실행해서 단 위에서 걸어 나가면 이제 떨어집니다. 계단은 높이 0.25미터씩이라 그대로 걸어 올라갑니다. 그 이유는 05-7의 Step Offset입니다.

### 05-7 Character Controller의 설정

Inspector의 Character Controller에는 크기 말고도 걷기에 관한 설정이 있습니다.

| 칸 | 뜻 | 기본값 |
|---|---|---|
| Slope Limit | 이 각도(도)보다 가파른 경사는 올라가지 못한다 | 45 |
| Step Offset | 이 높이(미터)보다 낮은 턱은 걸어서 올라선다 | 0.3 |
| Skin Width | 다른 콜라이더와 이만큼 떨어져 멈춘다. 너무 작으면 벽에 끼인다 | 0.08 |
| Min Move Distance | 이보다 짧은 이동은 무시한다. 0으로 두는 것을 권한다 | 0.001 |

그레이박스 계단 한 칸이 0.25미터라 Step Offset 0.3보다 낮아서 올라섰습니다. Step Offset을 0.1로 바꾸고 다시 걸어 보면 첫 칸에 막힙니다. 확인했으면 0.3으로 되돌립니다.

**Skin Width**는 캡슐 겉에 한 겹 두른 여유 공간입니다. Unity는 Radius의 10%쯤을 권합니다. Radius가 0.3이므로 0.03으로 바꿔 둡니다. 너무 크면 캐릭터가 바닥에서 살짝 떠 보이고, 너무 작으면 벽 모서리에 끼어 멈춥니다. **Min Move Distance**도 0으로 바꿔 아주 짧은 이동까지 빠짐없이 처리하게 합니다.

### 05-8 따라하기 — 걷는 모험가

1. Outdoors (URP) 템플릿으로 `Stage01` 씬을 만들고 `Main Camera`의 `FreeCamera`를 끈다. 카메라를 Position (0, 8, -8), Rotation (40, 0, 0)에 두고 그레이박스를 옮겨 온다.
2. `Player`와 `Visual`을 구성하고 Character Controller를 Center (0, 0.9, 0), Radius 0.3, Height 1.8, Skin Width 0.03, Min Move Distance 0으로 둔다.
3. `LanternControls`에 Vector 2 형태의 `Move` 액션과 WASD, Left Stick 바인딩을 만든다.
4. `PlayerInputReader`와 05-6의 `PlayerController`를 `Player`에 붙이고 Move Action을 연결한다.
5. 실행해 벽에 막히는지, 계단을 오르는지, 단에서 떨어지는지 확인한다.
6. Step Offset과 Slope Limit을 바꿔 가며 계단에 막히는 높이를 찾아본다.

지금 모험가는 몸을 돌리지 않고 키 방향대로만 움직입니다. 마우스로 돌리는 3인칭 카메라는 Chapter 06에서, 그 카메라가 보는 쪽을 기준으로 걷기는 Chapter 07에서 만듭니다.

## 연습문제

### 1. Rigidbody와 Character Controller 고르기

굴러다니는 바위와 걸어 다니는 고블린에 각각 Rigidbody와 Character Controller 중 무엇을 붙일지 고르고 이유를 쓰세요.

<details><summary>정답</summary>

바위는 굴러가고 튕겨야 하므로 Rigidbody를 붙입니다. 고블린은 계단과 경사를 걸어야 하므로 Character Controller를 붙입니다.

</details>

### 2. deltaTime을 곱하지 않을 때

`controller.Move(velocity)`처럼 `Time.deltaTime`을 곱하지 않으면 어떤 일이 생기는지 쓰세요.

- 조건: `moveSpeed`가 4이고 60 FPS일 때 1초에 몇 미터를 가는지 계산할 것

<details><summary>정답</summary>

`Time.deltaTime`을 빼면 한 프레임에 속도만큼 가서 1초에 4 × 60 = 240미터를 갑니다.

</details>

### 3. groundedPush가 0일 때

05-6에서 `groundedPush`를 0으로 바꿨을 때 생기는 문제를 쓰세요.

- 출력: 어디를 걸을 때 무엇이 깜빡이는지와 이유

<details><summary>정답</summary>

`groundedPush`가 0이면 서 있을 때 한 프레임에 약 0.006미터만 아래로 움직입니다. 그래서 내리막이나 계단을 내려갈 때 바닥이 더 빨리 낮아지는 프레임에 발이 뜨고, `isGrounded`가 `true`와 `false`로 번갈아 바뀝니다.

</details>

---

[<< 이전 문서](./04-rotation-direction.md) / [다음 문서 >>](./06-third-person-camera.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 06 입력 시스템

## 학습 목표

- 키 이름을 코드에 직접 쓰지 않고 액션과 바인딩으로 입력을 나누는 이유를 설명할 수 있다.
- Input Actions 에셋에 Move, Jump 액션을 만들고 키보드와 게임패드를 연결할 수 있다.
- `InputActionReference`로 액션을 스크립트에 연결하고, `ReadValue`, `IsPressed`, `performed` 이벤트로 입력을 읽을 수 있다.
- 입력값만큼 기사를 좌우로 움직이고, 움직이는 방향을 바라보게 만들 수 있다.

## 본문

### 06-1 왜 액션으로 나누는가

입력을 가장 단순하게 읽는 방법은 "오른쪽 화살표 키가 눌렸는가"를 코드에서 직접 묻는 것입니다. 그런데 게임이 커지면 문제가 생깁니다. 게임패드도 지원하려면 같은 질문을 패드 버튼으로 한 번 더 써야 하고, 나중에 점프 키를 바꾸려면 코드 곳곳을 찾아 고쳐야 합니다.

그래서 Unity의 **Input System**은 입력을 두 단계로 나눕니다.

| 단계 | 뜻 | 예 |
|---|---|---|
| 액션(Action) | 게임 안에서 하는 행동 | 이동, 점프, 공격 |
| 바인딩(Binding) | 그 행동에 연결된 실제 키나 버튼 | 점프 = 위 화살표, 패드 A 버튼 |

코드는 "점프 액션이 눌렸는가"만 묻습니다. 어떤 키가 점프인지는 에셋 파일에서 정하므로, 키를 바꾸거나 게임패드를 추가해도 코드를 고칠 필요가 없습니다. Universal 2D 템플릿은 처음부터 Input System을 쓰도록 설정되어 있습니다.

이 게임의 조작은 아래와 같습니다. 지금은 이동과 점프만 만들고, 나머지는 괄호 안의 장에서 그 기능을 만들 때 추가합니다.

| 키보드 | 게임패드 | 행동 |
|---|---|---|
| ← / → | 왼쪽 스틱, 방향 패드 | 이동 |
| ↑ | A (아래 버튼) | 점프 |
| Z | X (왼쪽 버튼) | 공격 (Chapter 18) |
| X | RB | 구르기 (Chapter 17) |
| ↓ | Y (위 버튼) | 대화 (Chapter 30) |
| Esc | Start | 일시정지 (Chapter 33) |

### 06-2 Input Actions 에셋 만들기

액션과 바인딩은 **Input Actions** 에셋 파일 하나에 모아 둡니다.

1. `Assets/_Bastion`에 `Input` 폴더를 만든다.
2. `Input` 폴더를 우클릭하고 **Create > Input Actions**를 눌러 이름을 `BastionControls`로 짓는다.
3. 만들어진 파일을 더블클릭해 편집 창을 연다.

편집 창은 세 칸으로 나뉩니다. 왼쪽 **Action Maps**는 액션 묶음, 가운데 **Actions**는 액션과 바인딩, 오른쪽 **Action Properties**는 고른 항목의 설정입니다(바인딩을 고르면 제목이 Binding Properties로 바뀝니다). 액션 묶음은 "게임 플레이 중", "메뉴 화면"처럼 상황별로 나눌 때 씁니다. 이 게임은 하나면 충분합니다.

1. Action Maps의 **+**를 눌러 `Gameplay` 묶음을 만든다.
2. 묶음을 만들면 액션 하나와 빈 바인딩 `<No Binding>` 하나가 함께 생긴다. 이 액션의 이름을 `Move`로 바꾸고, Action Properties에서 **Action Type**을 `Value`, **Control Type**을 `Axis`로 둔다.
3. `Move` 오른쪽의 **+**를 누르고 **Add Positive\Negative Binding**을 고른다. 생긴 묶음의 이름을 `Arrows`로 바꾸고, **Negative**에 `Left Arrow`, **Positive**에 `Right Arrow`를 지정한다.
4. `Move` 아래의 빈 바인딩 `<No Binding>`을 골라 **Path**에 `Left Stick/X [Gamepad]`를 지정한다. 이어서 `Move`의 **+**에서 **Add Binding**을 눌러 바인딩을 하나 더 만들고 `D-Pad/X [Gamepad]`를 지정한다.
5. Actions의 **+**로 `Jump` 액션을 만들고 Action Type을 `Button`으로 둔다. 함께 생긴 빈 바인딩에 `Up Arrow [Keyboard]`를 지정하고, **Add Binding**으로 하나 더 만들어 `Button South [Gamepad]`를 지정한다.
6. 창 오른쪽 위의 **Save Asset**을 눌러 저장한다.

![Input Actions 편집 창: 1 Gameplay 액션 맵, 2 Move 액션과 Arrows 묶음, 3 Jump 액션의 바인딩, 4 Move의 Action Type과 Control Type, 5 Save Asset 버튼](./img/06-input-actions.png)

바인딩의 **Path** 칸을 누르면 장치별 목록에서 키를 고를 수 있고, **Listen** 버튼을 누른 뒤 실제 키를 누르면 그 키가 바로 들어갑니다. 위 그림은 이 과정을 끝까지 마친 완성본이라 Dash, Attack 같은 액션이 더 있습니다.

| 설정 | 뜻 |
|---|---|
| Action Type `Value` + Control Type `Axis` | -1에서 1 사이의 숫자 하나를 돌려준다. 왼쪽은 -1, 오른쪽은 1, 안 누르면 0 |
| Action Type `Button` | 눌렸는지, 떼었는지를 알려 준다 |
| Positive\Negative Binding | 키 두 개를 하나의 축으로 묶는다. Negative 키는 -1, Positive 키는 1 |

### 06-3 입력을 읽는 스크립트

이제 액션을 읽는 스크립트를 만듭니다. 입력을 읽는 일만 맡는 스크립트를 따로 두면, 나중에 이동, 공격, 대화 기능이 모두 같은 곳에서 입력을 가져갈 수 있습니다.

`Assets/_Bastion/Scripts`에 `Player` 폴더를 만들고, 그 안에 `PlayerInputReader` 스크립트를 만들어 아래처럼 적습니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace Bastion.Player
{
    /// <summary>
    /// Input System 액션을 읽어 다른 스크립트가 쓰기 쉬운 값으로 바꿔 둔다.
    /// </summary>
    public sealed class PlayerInputReader : MonoBehaviour
    {
        [SerializeField] InputActionReference moveAction;
        [SerializeField] InputActionReference jumpAction;

        public float MoveX { get; private set; }
        public bool JumpHeld { get; private set; }

        void OnEnable()
        {
            moveAction.action.Enable();
            jumpAction.action.Enable();
            jumpAction.action.performed += OnJumpPerformed;
        }

        void OnDisable()
        {
            jumpAction.action.performed -= OnJumpPerformed;
        }

        void Update()
        {
            MoveX = moveAction.action.ReadValue<float>();
            JumpHeld = jumpAction.action.IsPressed();
        }

        void OnJumpPerformed(InputAction.CallbackContext context)
        {
            Debug.Log("점프 키를 눌렀다");
        }
    }
}
```

#### 코드 해석

- `using UnityEngine.InputSystem;`: Input System의 기능을 씁니다.
- `/// <summary> ... </summary>`: 슬래시 세 개로 시작하는 **문서 주석**입니다. 실행에는 영향이 없고, 코드 편집기에서 클래스 이름에 마우스를 올리면 이 설명이 뜹니다.
- `sealed`: 이 클래스를 다른 클래스가 상속하지 못하게 막습니다. C# 과정의 상속 장에서 배운 키워드이며, 상속할 일이 없는 클래스라는 표시로 붙입니다.
- `namespace Bastion.Player`: 이 게임의 코드를 `Bastion` 이름 아래에 모읍니다. 다른 에셋의 클래스와 이름이 겹치지 않게 하려는 것입니다. 완성본도 같은 이름을 씁니다.
- `InputActionReference`: Input Actions 에셋 안의 액션 하나를 가리키는 칸입니다. Inspector에서 연결합니다. `.action`으로 실제 액션을 꺼냅니다.
- `OnEnable` / `OnDisable`: 컴포넌트가 켜질 때와 꺼질 때 Unity가 부르는 이벤트 함수입니다. 켜질 때 액션을 사용 상태(`Enable`)로 만들고 이벤트를 구독하며, 꺼질 때 구독을 해제합니다.
- `ReadValue<float>()`: 액션의 지금 값을 읽습니다. Move는 Axis라서 -1~1의 `float`입니다.
- `IsPressed()`: 버튼이 지금 눌려 있으면 `true`입니다.
- `OnJumpPerformed(InputAction.CallbackContext context)`: `performed` 이벤트에 등록할 함수는 이 모양의 매개변수 하나를 받아야 합니다. `context`에는 어떤 키로 눌렸는지 같은 정보가 들어 있지만, 여기서는 쓰지 않습니다.
- `performed += OnJumpPerformed`: 버튼을 누른 순간에 `OnJumpPerformed`를 불러 달라고 등록합니다. C# 과정에서 배운 이벤트 구독과 같습니다. "누르고 있는가"는 `IsPressed`, "방금 눌렀는가"는 `performed`로 구분해 씁니다.
- `MoveX { get; private set; }`: 다른 스크립트는 읽기만 하고, 값은 이 클래스만 바꿉니다.

### 06-4 액션 연결하기

1. `Player`에 `PlayerInputReader`를 붙인다.
2. Project 창에서 `BastionControls` 왼쪽의 화살표를 눌러 펼친다. `Gameplay/Move`, `Gameplay/Jump` 같은 항목이 보인다.
3. `Gameplay/Move`를 Inspector의 **Move Action** 칸에, `Gameplay/Jump`를 **Jump Action** 칸에 끌어다 놓는다.
4. 실행하고 위 화살표 키를 눌러 Console에 "점프 키를 눌렀다"가 찍히는지 확인한다.

키를 눌러도 반응이 없으면 Game 뷰를 한 번 클릭하세요. 에디터에서는 Game 뷰가 선택되어 있어야 게임이 키 입력을 받습니다.

### 06-5 좌우로 움직이기

입력을 읽었으니 이동을 만듭니다. Chapter 04의 `Mover`와 같은 방법이지만, 방향을 입력값으로 정합니다. `Scripts/Player`에 `PlayerController`를 만듭니다.

```csharp
using UnityEngine;

namespace Bastion.Player
{
    /// <summary>
    /// 플레이어 이동. 지금은 입력값만큼 좌우로 옮기고, 움직이는 방향을 바라보게 한다.
    /// </summary>
    [RequireComponent(typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
        [SerializeField] float moveSpeed = 7f;

        PlayerInputReader input;

        public int FacingDirection { get; private set; } = 1;

        void Awake()
        {
            input = GetComponent<PlayerInputReader>();
        }

        void Update()
        {
            transform.position += Vector3.right * (input.MoveX * moveSpeed * Time.deltaTime);
            UpdateFacing(input.MoveX);
        }

        void UpdateFacing(float moveX)
        {
            if (Mathf.Abs(moveX) < 0.01f)
                return;

            int direction = moveX > 0f ? 1 : -1;
            if (direction == FacingDirection)
                return;

            FacingDirection = direction;
            // Y축으로 180도 돌리면 그림과 자식 오브젝트, 오브젝트가 향하는 방향이 함께 뒤집힌다.
            transform.rotation = Quaternion.Euler(0f, direction > 0 ? 0f : 180f, 0f);
        }
    }
}
```

#### 코드 해석

- `[RequireComponent(typeof(PlayerInputReader))]`: 이 컴포넌트를 붙이면 `PlayerInputReader`도 반드시 함께 있게 합니다. 없으면 Unity가 자동으로 붙여 줍니다. `typeof(클래스 이름)`은 클래스 자체를 값으로 넘길 때 쓰는 문법입니다.
- `FacingDirection { get; private set; } = 1`: 바라보는 방향입니다. 1은 오른쪽, -1은 왼쪽이고, `= 1`로 처음 값을 오른쪽으로 정합니다.
- `Awake()`: `Start`보다 먼저, 오브젝트가 만들어질 때 한 번 실행되는 이벤트 함수입니다. 같은 오브젝트의 다른 컴포넌트를 찾아 두는 일은 보통 `Awake`에서 합니다.
- `GetComponent<PlayerInputReader>()`: 같은 오브젝트에 붙은 `PlayerInputReader`를 가져옵니다.
- `input.MoveX * moveSpeed * Time.deltaTime`: 왼쪽이면 음수, 오른쪽이면 양수라 방향이 저절로 정해집니다.
- `Mathf.Abs(moveX) < 0.01f`: `Mathf.Abs`는 숫자의 절댓값(부호를 뗀 값)을 돌려주는 Unity 수학 함수입니다. 입력이 거의 없으면 방향을 바꾸지 않습니다. 손을 떼도 마지막에 보던 쪽을 계속 봅니다.
- `moveX > 0f ? 1 : -1`: 조건 연산자입니다. 입력이 양수면 1, 아니면 -1을 `direction`에 넣습니다.
- `Quaternion.Euler(0f, 180f, 0f)`: Y축으로 180도 돌린 회전입니다. 2D에서 Y축으로 뒤집으면 좌우가 반전됩니다. `Quaternion`은 회전을 나타내는 자료형이고, `Euler`로 각도를 넣어 만듭니다.

Transform의 Scale X를 -1로 바꿔도 좌우가 뒤집히고 자식 오브젝트도 함께 뒤집힙니다. 그래도 회전으로 뒤집는 쪽을 고른 이유는 오브젝트가 향하는 방향까지 바뀌기 때문입니다. Y축으로 180도 돌리면 오브젝트의 X축도 왼쪽을 향하지만, Scale만 뒤집으면 회전값은 그대로라 코드에서 읽는 X축 방향도 계속 오른쪽입니다. 회전으로 뒤집어 두면 나중에 X축 방향만 보고도 어느 쪽을 바라보는지 알 수 있습니다.

`Player`에 `PlayerController`를 붙이고 실행해 좌우 화살표로 기사를 움직여 봅니다.

![Player의 Inspector: 1 PlayerInputReader의 Move Action과 Jump Action 칸에 연결된 액션, 2 PlayerController의 Move Speed](./img/06-player-input-inspector.png)

### 06-6 따라하기 — 키보드로 기사 움직이기

1. `BastionControls` 에셋에 `Gameplay` 묶음과 `Move`, `Jump` 액션을 만들고 저장한다.
2. `PlayerInputReader`와 `PlayerController`를 작성해 `Player`에 붙이고 액션을 연결한다.
3. 실행해 좌우 화살표로 이동하고, 방향을 바꾸면 기사가 그쪽을 바라보는지 확인한다.
4. 위 화살표를 누르면 Console에 메시지가 찍히는지 확인한다.
5. 게임패드가 있다면 연결해 왼쪽 스틱으로도 움직이는지 확인한다.

지금 기사는 바닥 끝을 지나도 떨어지지 않고 허공을 걷습니다. 위치를 직접 바꾸기만 할 뿐, 중력이나 충돌 같은 물리 계산이 없기 때문입니다. 물리 컴포넌트는 Chapter 07에서 붙입니다.

## 연습문제

### 1. 액션과 바인딩

액션과 바인딩이 각각 무엇인지 예를 들어 한 문장씩 쓰세요.

<details><summary>정답</summary>

- 액션은 게임 안에서 하는 행동입니다. 예를 들어 점프가 액션입니다.
- 바인딩은 그 행동에 연결된 실제 키나 버튼입니다. 예를 들어 점프에 연결된 위 화살표 키가 바인딩입니다.

</details>

### 2. 점프 키 바꾸기

점프 키를 위 화살표에서 스페이스바로 바꾸려면 어디를 고쳐야 하는지 쓰세요. 코드를 고쳐야 하는지도 함께 씁니다.

<details><summary>정답</summary>

`BastionControls` 에셋을 열어 `Jump` 액션의 `Up Arrow [Keyboard]` 바인딩 Path를 `Space [Keyboard]`로 바꾸고 **Save Asset**을 누릅니다. 코드는 Inspector에 연결한 `Jump` 액션만 읽고 어떤 키가 연결되었는지는 모르므로 고치지 않습니다.

</details>

### 3. 공격 액션 읽기

`BastionControls`에 `Attack` 액션이 있다고 할 때, `PlayerInputReader`에 공격 액션 `attackAction`을 추가하고 누른 순간에 "공격!"을 Console에 찍게 하세요. 변수 선언, `OnEnable`, `OnDisable`, 새 함수 네 곳에 추가할 코드를 씁니다.

<details><summary>정답</summary>

```csharp
// 변수 선언
[SerializeField] InputActionReference attackAction;

// OnEnable 안
attackAction.action.Enable();
attackAction.action.performed += OnAttackPerformed;

// OnDisable 안
attackAction.action.performed -= OnAttackPerformed;

// 새 함수
void OnAttackPerformed(InputAction.CallbackContext context)
{
    Debug.Log("공격!");
}
```

코드를 고친 뒤 Inspector의 **Attack Action** 칸에 `Gameplay/Attack`을 끌어다 놓아야 실행했을 때 Console에 "공격!"이 찍힙니다.

</details>

---

[<< 이전 문서](./05-import-assets-sprite.md) / [다음 문서 >>](./07-physics-collision.md)

[상위 문서로 돌아가기](./README.md)

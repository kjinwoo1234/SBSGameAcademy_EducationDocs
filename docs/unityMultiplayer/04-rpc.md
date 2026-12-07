# Chapter 04 RPC로 요청 보내기

## 학습 목표

- 원격 호출이 무엇인지 설명하고, `[Rpc(SendTo.Server)]`로 클라이언트가 서버에 요청을 보낼 수 있다.
- `[Rpc(SendTo.ClientsAndHost)]`로 서버가 모든 플레이어에게 연출을 알릴 수 있다.
- RPC 함수 이름 규칙과 보낼 수 있는 인자를 알고, `InvokePermission`으로 부를 수 있는 쪽을 제한할 수 있다.
- 위치로 드러나는 일과 드러나지 않는 일을 구분해 RPC가 필요한 곳을 고를 수 있다.

## 본문

### 04-1 위치로는 알 수 없는 일

Chapter 03에서 위치는 NetworkTransform이 맞춰 주었습니다. 그런데 게임에는 위치로 드러나지 않는 일도 많습니다. 캐릭터가 머리 위에 "Hi!"를 띄우는 인사, 공격 버튼을 누른 순간, 효과음 한 번. 이런 일은 "지금 일어났다"는 사실을 다른 컴퓨터에 알려야 합니다.

C# 소켓 과정 Chapter 05의 채팅 서버에서는 `WHISPER|영희|내일 보자` 같은 규칙표의 줄을 정하고, 받은 쪽이 `Split`으로 잘라 `switch`로 무슨 일을 할지 골랐습니다. 명령이 늘어날수록 문자열 규칙과 `switch`가 길어졌습니다.

NGO는 이것을 **함수 호출**처럼 쓰게 해 줍니다. 내 컴퓨터에서 함수를 부르면, 그 함수가 **다른 컴퓨터에서** 실행됩니다. 인자도 함께 갑니다. 이것을 **원격 호출**, 영어로 **RPC**(Remote Procedure Call)라고 합니다. 명령 문자열을 만들고 자르는 일은 NGO가 대신합니다.

| 채팅 서버의 명령 | NGO의 RPC |
|---|---|
| `"/emote\|2"` 문자열을 만들어 보낸다 | `EmoteRpc(2);`를 부른다 |
| 받은 쪽이 `Split`하고 `switch`로 고른다 | 받은 쪽에서 `EmoteRpc` 함수 몸통이 실행된다 |
| `int.Parse`로 숫자로 바꾼다 | 인자가 처음부터 `int`로 온다 |

### 04-2 첫 RPC: 서버에게 보내기

T 키를 누르면 서버에게 인사를 보내는 시험 스크립트를 만듭니다. `Player` 폴더에 `RpcTest`를 적고 `Player` 프리팹에 붙입니다.

```csharp
using Unity.Netcode;
using UnityEngine;
using UnityEngine.InputSystem;

namespace NetArena.Player
{
    /// <summary>시험용: T를 누르면 서버에게 인사를 보낸다.</summary>
    public sealed class RpcTest : NetworkBehaviour
    {
        void Update()
        {
            if (!IsOwner) return;

            if (Keyboard.current.tKey.wasPressedThisFrame)
                HelloRpc(Time.frameCount);
        }

        [Rpc(SendTo.Server)]
        void HelloRpc(int frame, RpcParams rpcParams = default)
        {
            Debug.Log($"서버가 받음: 보낸 사람 Client {rpcParams.Receive.SenderClientId}, frame {frame}, IsServer={IsServer}");
        }
    }
}
```

에디터를 호스트로, 다른 창을 클라이언트로 접속하고 **클라이언트 창**에서 T를 누릅니다. 에디터 Console에 아래처럼 찍힙니다. frame 숫자는 누를 때마다 다릅니다.

**예상 출력**

```text
서버가 받음: 보낸 사람 Client 1, frame 812, IsServer=True
```

클라이언트에서 부른 함수가 호스트에서 실행되었습니다. 클라이언트의 Console에는 아무것도 찍히지 않습니다. 이번에는 호스트 창에서 T를 누르면 `보낸 사람 Client 0`이 찍힙니다. 서버가 서버에게 보내는 RPC는 네트워크를 거치지 않고 그 자리에서 실행됩니다.

#### 코드 해석

- `Keyboard.current.tKey.wasPressedThisFrame`: 3D 과정 Chapter 16의 시험용 키 입력과 같습니다. 이 프레임에 T가 눌렸는지 묻습니다.
- `[Rpc(SendTo.Server)]`: C# 과정 Chapter 31의 **어트리뷰트**(Attribute)입니다. 이 과정에서는 우리말로 **특성**이라고 부릅니다. 함수 위에 붙여 "이 함수는 서버에서 실행된다"고 표시합니다. 괄호 안 `SendTo.Server`가 받는 쪽입니다.
- `HelloRpc(Time.frameCount)`: 평범한 함수 호출처럼 부릅니다. NGO가 함수 번호와 인자를 묶어 서버로 보내고, 서버에서 몸통을 실행합니다. 부른 쪽에서는 몸통이 실행되지 않고, 결과를 기다리지도 않고 바로 다음 줄로 갑니다.
- `RpcParams rpcParams = default`: 마지막 인자로 두면 NGO가 받는 쪽에서 정보를 채워 줍니다. 보낼 때는 적지 않아도 됩니다.
- `rpcParams.Receive.SenderClientId`: 이 RPC를 보낸 사람의 클라이언트 번호입니다. 서버는 이것으로 누가 요청했는지 압니다.

C# 소켓 과정 Chapter 06에서는 받은 메시지를 `ConcurrentQueue`에 넣었다가 `Update`에서 꺼내야 했습니다. 유니티 기능은 메인 스레드에서만 쓸 수 있기 때문이었습니다. NGO는 받은 RPC를 처음부터 메인 스레드에서 실행하므로, RPC 몸통에서 `transform`이나 UI를 바로 건드려도 됩니다.

### 04-3 RPC 함수의 규칙

RPC는 특성 하나만 붙이면 되지만, 지켜야 할 규칙이 있습니다. 어기면 저장할 때 Console에 컴파일 오류가 납니다.

| 규칙 | 어기면 나오는 오류 |
|---|---|
| NetworkBehaviour 안의 함수 | RPC로 처리되지 않는다 |
| 이름이 `Rpc`로 끝난다 | `Rpc method must end with 'Rpc' suffix!` |
| 돌려주는 값이 없다. `void` | ``RPC method must return `void`!`` |
| `static`이 아니다 | `RPC method must not be static!` |

이름 끝을 `Rpc`로 정해 둔 이유는 읽는 사람을 위해서입니다. `HelloRpc(3)`을 보면 "이 줄은 다른 컴퓨터에서 실행된다"는 것이 이름만으로 보입니다. 값을 돌려받을 수 없는 이유는, 다른 컴퓨터에서 실행이 끝날 때까지 기다리면 게임이 그동안 멈추기 때문입니다. 대답이 필요하면 받은 쪽이 다시 RPC를 보냅니다.

인자로 보낼 수 있는 것은 네트워크로 바이트로 바꿔 보낼 수 있는 값입니다.

| 보낼 수 있다 | 보낼 수 없다 |
|---|---|
| `int`, `float`, `bool`, `ulong` 같은 C# 기본 자료형과 `string` | `GameObject`, `Transform` |
| `Vector2`, `Vector3`, `Quaternion`, `Color` | 프리팹, 머티리얼 같은 에셋 |
| `enum` 값 | 직접 만든 `class` |
| 위 값들의 배열. 단, `string[]`은 안 된다 | `NetworkObject`를 그대로 |

`GameObject`를 보낼 수 없는 이유는 그것이 이 컴퓨터 메모리 속 물체라서 다른 컴퓨터에서는 아무 뜻이 없기 때문입니다. 다른 물체를 가리키고 싶으면 03-1의 번호처럼 모두가 같은 값을 갖는 것을 보냅니다. NGO는 이 용도로 `NetworkObjectReference`라는 포장을 주지만, 이 과정에서는 쓰지 않습니다.

보내는 값은 작을수록 좋습니다. 인사 문구를 `"Hi!"` 문자열로 보내는 대신, 모두가 같은 문구 목록을 가지고 그 **번호** `0`만 보내면 더 짧고, 서버가 목록에 없는 이상한 글을 거를 수도 있습니다.

### 04-4 입력 액션 더하기

인사와 점프에 쓸 액션 두 개를 `ArenaControls`에 더합니다.

1. `ArenaControls`를 열고 `Gameplay`에 `Jump` 액션을 만든다. Action Type은 **Button**, 바인딩은 `Space [Keyboard]`.
2. `Emote` 액션을 만든다. Action Type은 **Button**, 바인딩은 `1 [Keyboard]`.
3. **Save Asset**을 누른다.

`PlayerInputReader`를 아래처럼 바꿉니다. 03-4에서 Move만 읽던 것에, 버튼을 누른 순간을 알리는 이벤트 두 개가 더해졌습니다.

```csharp
using System;
using UnityEngine;
using UnityEngine.InputSystem;

namespace NetArena.Player
{
    /// <summary>Input System 액션을 읽어 다른 스크립트가 쓰기 쉬운 값으로 바꿔 둔다.</summary>
    public sealed class PlayerInputReader : MonoBehaviour
    {
        [SerializeField] InputActionReference moveAction;
        [SerializeField] InputActionReference jumpAction;
        [SerializeField] InputActionReference emoteAction;

        public Vector2 Move { get; private set; }

        public event Action JumpPressed;
        public event Action EmotePressed;

        void OnEnable()
        {
            moveAction.action.Enable();
            jumpAction.action.Enable();
            emoteAction.action.Enable();
            jumpAction.action.performed += OnJump;
            emoteAction.action.performed += OnEmote;
        }

        void OnDisable()
        {
            jumpAction.action.performed -= OnJump;
            emoteAction.action.performed -= OnEmote;
        }

        void Update()
        {
            Move = moveAction.action.ReadValue<Vector2>();
        }

        void OnJump(InputAction.CallbackContext context) => JumpPressed?.Invoke();
        void OnEmote(InputAction.CallbackContext context) => EmotePressed?.Invoke();
    }
}
```

#### 코드 해석

- `performed += OnJump`: 2D 과정 Chapter 06처럼 버튼을 누른 순간 `OnJump`가 불립니다.
- `public event Action JumpPressed`: C# 과정 Chapter 23의 이벤트입니다. 입력을 읽는 스크립트는 "점프가 눌렸다"고 알리기만 하고, 무엇을 할지는 구독한 스크립트가 정합니다.
- `JumpPressed?.Invoke()`: C# 과정 Chapter 26의 `?.`입니다. 구독한 함수가 하나도 없으면 아무것도 하지 않습니다.

`Player` 프리팹의 **Jump Action**에 `Gameplay/Jump`를, **Emote Action**에 `Gameplay/Emote`를 넣습니다.

이 이벤트는 캐릭터 사본마다 모두 울립니다. 호스트 창의 캡슐 둘이 모두 같은 키보드를 읽기 때문입니다. 그래서 구독하는 쪽에서 **주인일 때만** 구독합니다. 아래 04-5에서 그렇게 씁니다.

### 04-5 모두에게: SendTo.ClientsAndHost

1을 누르면 머리 위에 인사 말풍선이 떠서 모든 창에 보이게 합니다. 흐름은 이렇습니다.

1. 주인이 1을 누르면 서버에 "인사하고 싶다"고 요청한다. `SendTo.Server`
2. 서버는 너무 자주 누르지 않았는지 확인한다.
3. 서버가 모두에게 "이 캐릭터가 인사했다"고 알린다. `SendTo.ClientsAndHost`
4. 각 컴퓨터가 말풍선을 띄운다.

먼저 말풍선을 만듭니다. 3D 과정 Chapter 22의 빌보드를 그대로 씁니다.

1. `Player` 프리팹을 열고 자식으로 **3D Object > Text - TextMeshPro**를 만들어 이름을 `EmoteText`로 짓는다. Position (0, 1.6, 0), Font Size 4, 가운데 정렬, 글자는 비워 둔다.
2. `_NetArena/Scripts/UI`에 3D 과정 Chapter 22-3의 `Billboard`를 namespace만 `NetArena.UI`로 바꿔 만들고 `EmoteText`에 붙인다. 이 경기장은 카메라가 움직이지 않으므로 Script Execution Order는 정하지 않아도 된다.

`Player` 폴더에 `PlayerEmote`를 적어 `Player` 프리팹 루트에 붙이고, **Bubble** 칸에 `EmoteText`를 넣습니다.

```csharp
using TMPro;
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>1을 누르면 머리 위에 인사 말풍선을 모두에게 띄운다.</summary>
    [RequireComponent(typeof(PlayerInputReader))]
    public sealed class PlayerEmote : NetworkBehaviour
    {
        [SerializeField] TMP_Text bubble;
        [SerializeField] string[] emotes = { "Hi!", "GG", "Oops" };
        [SerializeField, Min(0f)] float showTime = 1.5f;
        [SerializeField, Min(0f)] float cooldown = 1f;

        PlayerInputReader input;
        int nextIndex;
        float nextAllowedTime;
        float hideTime;

        void Awake()
        {
            input = GetComponent<PlayerInputReader>();
            bubble.text = "";
        }

        public override void OnNetworkSpawn()
        {
            if (IsOwner)
                input.EmotePressed += OnEmotePressed;
        }

        public override void OnNetworkDespawn()
        {
            if (IsOwner)
                input.EmotePressed -= OnEmotePressed;
        }

        void OnEmotePressed()
        {
            RequestEmoteRpc(nextIndex);
            nextIndex = (nextIndex + 1) % emotes.Length;
        }

        [Rpc(SendTo.Server)]
        void RequestEmoteRpc(int index)
        {
            if (index < 0 || index >= emotes.Length) return;
            if (Time.time < nextAllowedTime) return;

            nextAllowedTime = Time.time + cooldown;
            ShowEmoteRpc(index);
        }

        [Rpc(SendTo.ClientsAndHost)]
        void ShowEmoteRpc(int index)
        {
            bubble.text = emotes[index];
            hideTime = Time.time + showTime;
        }

        void Update()
        {
            if (bubble.text != "" && Time.time >= hideTime)
                bubble.text = "";
        }
    }
}
```

접속해 클라이언트 창에서 1을 누르면, 두 창 모두 1번 캐릭터 머리 위에 `Hi!`가 1.5초 떴다 사라집니다. 누를 때마다 `GG`, `Oops`로 바뀝니다. 1을 빠르게 연타하면 1초에 한 번만 뜹니다.

![두 창의 인사 말풍선. 왼쪽은 클라이언트 창, 오른쪽은 호스트 창: 1 클라이언트 창의 1번 캐릭터 머리 위 Hi!, 2 호스트 창의 같은 캐릭터 머리 위에도 뜬 Hi!. 두 창 모두 글자가 카메라를 향해 똑바로 서 있다](./img/04-emote-bubble.png)

#### 코드 해석

- `input.EmotePressed += OnEmotePressed`를 `IsOwner`일 때만 합니다. 다른 사람 캐릭터의 사본은 내 키보드에 반응하지 않습니다.
- `RequestEmoteRpc(nextIndex)`: 문구가 아니라 번호를 보냅니다. 모든 컴퓨터의 `emotes` 배열이 같은 프리팹에서 왔으므로 번호만으로 같은 문구를 찾습니다.
- `index < 0 || index >= emotes.Length`: 서버는 받은 값을 그대로 믿지 않습니다. 고친 클라이언트가 100을 보내면 배열 범위를 벗어나므로 버립니다.
- `nextAllowedTime`: 이 값은 서버의 `RequestEmoteRpc` 안에서만 읽고 씁니다. 그래서 서버의 사본에만 의미 있는 값이 들어 있습니다. 클라이언트가 키를 연타해도 서버가 1초에 한 번만 통과시킵니다.
- `[Rpc(SendTo.ClientsAndHost)]`: 모든 클라이언트와 호스트에서 실행됩니다. 서버가 부르면 호스트 자신도 함께 실행합니다. `StartServer`로 서버만 연 경우라면 그 서버에서는 실행되지 않습니다. 서버에는 화면이 없으니 말풍선을 띄울 필요가 없기 때문입니다.
- `ShowEmoteRpc` 안의 `bubble`, `hideTime`: 이 함수는 각 컴퓨터의 **같은 캐릭터 사본**에서 실행됩니다. 1번 캐릭터의 `ShowEmoteRpc`는 모든 창의 1번 캐릭터에서 불리므로, 1번 캐릭터 머리 위에만 글자가 뜹니다.

| SendTo | 어디서 실행되나 | 쓰는 곳 |
|---|---|---|
| `Server` | 서버 | 클라이언트의 요청 |
| `ClientsAndHost` | 모든 클라이언트와 호스트 | 서버가 모두에게 알리는 연출 |
| `Owner` | 이 물체의 주인 | 서버가 주인에게만 하는 부탁 (Chapter 06) |
| `Everyone` | 서버와 모든 클라이언트 | 서버도 같은 일을 해야 할 때 |

이 밖에도 `NotServer`, `NotOwner`, `NotMe` 같은 받는 쪽이 있습니다. 이 과정은 위 표의 넷만 씁니다.

### 04-6 옛 이름: ServerRpc와 ClientRpc

다른 자료나 예전 프로젝트에서 `[ServerRpc]`, `[ClientRpc]`라는 특성을 볼 수 있습니다. NGO 1.x에서 쓰던 이름입니다. `[ServerRpc]`는 지금의 `[Rpc(SendTo.Server)]`, `[ClientRpc]`는 `[Rpc(SendTo.ClientsAndHost)]`와 하는 일이 거의 같고, 함수 이름도 각각 `ServerRpc`, `ClientRpc`로 끝나야 했습니다. 2.x에서도 동작하지만, 받는 쪽을 하나의 `SendTo`로 고를 수 있는 `[Rpc]`가 지금의 방식이라 이 과정은 `[Rpc]`만 씁니다. 옛 코드를 옮길 때는 특성을 바꾸고 함수 이름 끝을 `Rpc`로 맞추면 됩니다.

### 04-7 아무나 부르지 못하게: InvokePermission

`RequestEmoteRpc`는 아무 클라이언트나 부를 수 있습니다. 2번 클라이언트가 코드를 고쳐서 **1번 캐릭터의** `RequestEmoteRpc`를 부르면, 1번이 원하지 않은 인사를 하게 됩니다. `ShowEmoteRpc`는 더 위험합니다. 클라이언트가 이것을 바로 부르면 서버의 쿨다운 검사를 건너뜁니다.

`[Rpc]`의 **InvokePermission**으로 부를 수 있는 쪽을 정합니다. 두 특성을 아래처럼 고칩니다.

```csharp
        [Rpc(SendTo.Server, InvokePermission = RpcInvokePermission.Owner)]
        void RequestEmoteRpc(int index)
```

```csharp
        [Rpc(SendTo.ClientsAndHost, InvokePermission = RpcInvokePermission.Server)]
        void ShowEmoteRpc(int index)
```

| InvokePermission | 부를 수 있는 쪽 |
|---|---|
| `Everyone` | 누구나. 적지 않으면 이 값 |
| `Owner` | 이 물체의 주인만 |
| `Server` | 서버만 |

받는 쪽은 RPC가 도착하면 보낸 사람을 확인하고, 허락되지 않은 사람이 보낸 것이면 실행하지 않고 버립니다. 클라이언트가 자기 코드를 아무리 고쳐도 받는 쪽의 검사는 건너뛸 수 없습니다. 요청 RPC에는 `Owner`, 서버가 알리는 RPC에는 `Server`를 붙이는 것을 기본 습관으로 둡니다.

### 04-8 점프는 RPC가 필요할까

마지막으로 스페이스바로 점프를 만듭니다. 점프도 "지금 눌렀다"는 일이니 RPC가 필요할 것 같지만, 점프의 결과는 **위치**입니다. 캐릭터가 위로 올라갔다 내려오는 것은 NetworkTransform이 이미 모두에게 보내고 있습니다. 그래서 주인이 자기 캐릭터를 띄우기만 하면 됩니다.

`PlayerMovement`를 아래처럼 바꿉니다. 3D 과정 Chapter 05의 직접 만드는 중력과 같은 생각입니다. 바닥이 평평하므로 바닥 높이를 숫자로 정해 둡니다.

```csharp
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>내 캐릭터를 키보드로 움직이고 점프한다.</summary>
    [RequireComponent(typeof(PlayerInputReader))]
    public sealed class PlayerMovement : NetworkBehaviour
    {
        const float GroundY = 1f;

        [SerializeField] float moveSpeed = 5f;
        [SerializeField] float jumpSpeed = 7f;
        [SerializeField] float gravity = -20f;

        PlayerInputReader input;
        float verticalSpeed;

        void Awake() => input = GetComponent<PlayerInputReader>();

        public static Vector3 SpawnPosition(ulong clientId)
        {
            return new Vector3(-3f + 2f * (clientId % 4), GroundY, 0f);
        }

        public override void OnNetworkSpawn()
        {
            if (!IsOwner) return;

            transform.position = SpawnPosition(OwnerClientId);
            input.JumpPressed += OnJumpPressed;
        }

        public override void OnNetworkDespawn()
        {
            if (IsOwner)
                input.JumpPressed -= OnJumpPressed;
        }

        void OnJumpPressed()
        {
            if (transform.position.y <= GroundY)
                verticalSpeed = jumpSpeed;
        }

        void Update()
        {
            if (!IsOwner) return;

            Vector3 move = new Vector3(input.Move.x, 0f, input.Move.y);
            Vector3 position = transform.position + move * (moveSpeed * Time.deltaTime);

            verticalSpeed += gravity * Time.deltaTime;
            position.y += verticalSpeed * Time.deltaTime;
            if (position.y <= GroundY)
            {
                position.y = GroundY;
                verticalSpeed = 0f;
            }

            transform.position = position;

            if (move.sqrMagnitude > 0.01f)
                transform.rotation = Quaternion.LookRotation(move);
        }
    }
}
```

#### 코드 해석

- `GroundY`: 캡슐 가운데가 바닥에 섰을 때의 높이 1미터입니다. 이보다 내려가면 바닥에 닿은 것으로 보고 1에 맞춥니다.
- `OnJumpPressed`: 바닥에 서 있을 때만 위로 튀어 오르는 속도를 줍니다. 공중에서 또 누르면 아무 일도 없습니다.
- `verticalSpeed += gravity * Time.deltaTime`: 3D 과정 Chapter 05처럼 떨어지는 속도가 매 프레임 커집니다.
- RPC는 하나도 없습니다. 주인이 바꾼 위치를 Network Transform이 보내므로 다른 창에서도 점프가 보입니다.

호스트와 클라이언트 두 창으로 접속해 점프가 맞는지 확인합니다.

1. 클라이언트 창을 클릭해 선택하고 스페이스바를 누른다.
2. 호스트 창에서 1번 클라이언트 캐릭터가 같이 뛰어올랐다 내려오는지 본다.
3. 호스트 창을 클릭해 선택하고 스페이스바를 누른다.
4. 클라이언트 창에서 0번 호스트 캐릭터가 뛰어올랐다 내려오는지 본다.
5. 에디터가 호스트일 때 Hierarchy에서 Network Object 컴포넌트의 OwnerClientId가 1인 `Player(Clone)`을 고른다. 03-6에서 고른 1번 캐릭터다.
6. 클라이언트 창에서 스페이스바를 누르고, Inspector의 Transform에서 Position Y가 1보다 커졌다가 다시 1로 돌아오는지 본다.

![클라이언트가 점프한 순간의 두 창. 왼쪽은 호스트 창, 오른쪽은 클라이언트 창: 1 호스트 창에서 떠오른 1번 캐릭터, 2 클라이언트 창에서 떠오른 1번 캐릭터, 3 캐릭터에서 떨어져 바닥에 남은 그림자](./img/04-jump-sync.png)

호스트의 Position Y가 바뀌는 것은 클라이언트가 바꾼 위치가 NetworkTransform으로 도착했다는 뜻입니다. RPC 코드는 한 줄도 쓰지 않았습니다.

정리하면 RPC가 필요한 곳은 **위치나 값으로 남지 않는 일**입니다.

| 일 | 다른 컴퓨터에 알리는 방법 |
|---|---|
| 걷기, 점프, 방향 | NetworkTransform이 위치와 회전으로 |
| 인사 말풍선, 효과음, 이펙트 | RPC |
| 체력, 점수처럼 계속 남는 값 | Chapter 05의 NetworkVariable |

시험이 끝나면 `RpcTest`는 프리팹에서 떼어도 됩니다.

### 04-9 따라하기 — 인사하고 점프하기

1. `RpcTest`로 클라이언트에서 보낸 RPC가 호스트 Console에 찍히고, 보낸 사람 번호가 맞는지 확인한다.
2. `ArenaControls`에 `Jump`와 `Emote` 액션을 더하고 `PlayerInputReader`를 바꿔 칸을 채운다.
3. `EmoteText`와 `Billboard`를 만들고, `PlayerEmote`를 붙인다.
4. 1을 눌러 두 창 모두에 말풍선이 뜨는지, 연타해도 1초에 한 번만 뜨는지 본다.
5. 두 RPC에 `InvokePermission`을 붙인다.
6. `PlayerMovement`에 점프를 넣는다. 클라이언트 창에서 스페이스바를 눌러 호스트 창에도 점프가 보이는지 보고, 호스트 창에서 눌러 클라이언트 창에도 보이는지 본다. 호스트 에디터의 Inspector에서 클라이언트 캐릭터의 Position Y가 1보다 커졌다가 1로 돌아오는지도 확인한다.

## 연습문제

### 1. RPC 함수의 규칙

아래 함수가 컴파일되지 않는 이유 두 가지를 쓰고 고치세요.

- 입력: `[Rpc(SendTo.Server)] int Shoot(Vector3 direction) { return 1; }`
- 출력: 이유 두 가지와 고친 함수의 첫 줄
- 조건: NetworkBehaviour 안에 있는 함수

<details><summary>정답</summary>

RPC는 값을 돌려줄 수 없어 `void`여야 하고, 이름이 `Rpc`로 끝나야 한다. `[Rpc(SendTo.Server)] void ShootRpc(Vector3 direction)`으로 고친다.

</details>

### 2. 점프 먼지 이펙트

점프할 때 발밑에 흰 먼지 이펙트를 모든 창에 띄우려고 합니다. 필요한 RPC 두 개의 특성과 이름, 각 함수가 하는 일을 쓰세요.

- 입력: 먼지 이펙트 프리팹 `dustPrefab`. 네트워크 프리팹이 아닌 평범한 프리팹
- 출력: 두 함수의 특성 한 줄과 함수 이름, 몸통에서 할 일 한 문장씩
- 조건: 서버가 너무 자주 띄우지 않는지 검사할 수 있어야 함

<details><summary>정답</summary>

`[Rpc(SendTo.Server, InvokePermission = RpcInvokePermission.Owner)] void RequestDustRpc()`는 서버에서 쿨다운을 검사하고 아래 RPC를 부른다. `[Rpc(SendTo.ClientsAndHost, InvokePermission = RpcInvokePermission.Server)] void PlayDustRpc(Vector3 position)`은 각 컴퓨터에서 `Instantiate(dustPrefab, position, Quaternion.identity)`로 이펙트를 만든다. 연출용 프리팹은 각자 만들면 되므로 `Spawn`하지 않는다.

</details>

### 3. InvokePermission 전과 후

04-7을 하기 전의 `PlayerEmote`에서, 2번 클라이언트가 고친 코드로 1번 캐릭터의 `ShowEmoteRpc(0)`을 부르면 어떤 일이 생기는지, 04-7 이후에는 어떻게 되는지 쓰세요.

- 입력: 0번 호스트, 1번과 2번 클라이언트
- 출력: 고치기 전과 후의 결과

<details><summary>정답</summary>

고치기 전에는 서버의 쿨다운 검사를 건너뛰고 모든 창의 1번 캐릭터 머리 위에 `Hi!`가 뜬다. 고친 뒤에는 `ShowEmoteRpc`를 서버만 부를 수 있으므로 받는 쪽이 2번의 요청을 버리고 아무것도 뜨지 않는다.

</details>

---

[<< 이전 문서](./03-network-object-transform.md) / [다음 문서 >>](./05-network-variable.md)

[상위 문서로 돌아가기](./README.md)

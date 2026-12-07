# Chapter 03 NetworkObject와 NetworkTransform

## 학습 목표

- NetworkObject가 여러 컴퓨터에 있는 같은 물체를 하나로 묶는 방법을 설명하고, 서버에서 `Spawn`으로 모두에게 물체를 만들 수 있다.
- `OnNetworkSpawn`에서 `IsServer`, `IsClient`, `IsOwner`, `IsLocalPlayer`를 읽어 이 컴퓨터가 무엇인지 판단할 수 있다.
- `IsOwner`로 내 캐릭터만 키보드 입력을 받게 만들 수 있다.
- NetworkTransform의 서버 권한과 소유자 권한을 비교하고, 플레이어 이동에 맞는 방식을 고를 수 있다.

## 본문

### 03-1 같은 물체, 여러 개의 사본

Chapter 02에서 호스트와 클라이언트를 띄우면 두 창 모두에 캡슐이 둘 생겼습니다. 캡슐은 모두 네 개입니다. 호스트 컴퓨터에 둘, 클라이언트 컴퓨터에 둘. 그런데 이 넷은 사실 두 캐릭터입니다. 호스트 창의 "0번 플레이어 캡슐"과 클라이언트 창의 "0번 플레이어 캡슐"은 같은 캐릭터의 사본입니다.

컴퓨터끼리 "이 캐릭터가 오른쪽으로 갔다"고 말하려면 어느 캐릭터인지 가리킬 이름이 필요합니다. 오브젝트 이름 `Player(Clone)`은 둘 다 같아서 쓸 수 없습니다. 그래서 **NetworkObject**는 네트워크에 등장할 때 서버에게 번호 하나를 받습니다. 이 번호가 **NetworkObjectId**이고, 모든 컴퓨터에서 같은 캐릭터는 같은 번호를 가집니다. 채팅 서버에서 닉네임으로 사람을 가리켰듯, NGO는 이 번호로 물체를 가리킵니다.

실행 중에 Hierarchy에서 `Player(Clone)`을 고르면 Network Object 컴포넌트에 이 정보가 보입니다.

| 칸 | 뜻 |
|---|---|
| NetworkObjectId | 모든 컴퓨터에서 같은 물체 번호 |
| OwnerClientId | 이 물체의 **주인**인 클라이언트 번호. 플레이어 캐릭터는 그 사람의 번호 |
| IsSpawned | 네트워크에 등장했는지 |
| IsOwner | 이 컴퓨터가 주인인지 |
| IsLocalPlayer | 이 컴퓨터 사람의 플레이어 캐릭터인지 |

![실행 중 1번 클라이언트의 Player(Clone)을 고른 Network Object 컴포넌트. 왼쪽은 호스트 창, 오른쪽은 클라이언트 창: 1 양쪽이 같은 NetworkObjectId 2, 2 OwnerClientId 1, 3 IsSpawned 켜짐, 4 클라이언트 창에서만 켜진 IsLocalPlayer와 IsOwner](./img/03-network-object-info.png)

호스트 창과 클라이언트 창에서 같은 캐릭터를 골라 보면 NetworkObjectId와 OwnerClientId는 같고, IsOwner는 한쪽에서만 켜져 있습니다.

### 03-2 Spawn으로 모두에게 만들기

플레이어 캐릭터는 NGO가 알아서 만들어 주었습니다. 다른 물체는 직접 만들어야 합니다. 경기장에 나무 상자 세 개를 놓아 봅니다.

1. **3D Object > Cube**를 만들고 이름을 `Crate`로 짓는다. 갈색 머티리얼을 하나 만들어 입힌다.
2. **Network Object**를 붙이고 `_NetArena/Prefabs`로 끌어 프리팹을 만든 뒤, 씬의 `Crate`는 지운다.
3. `DefaultNetworkPrefabs`에 `Crate`가 들어갔는지 확인한다.

상자는 서버가 시작될 때 만듭니다. `_NetArena/Scripts`에 `Game` 폴더를 만들고 `CrateSpawner`를 적습니다. 먼저 평소처럼 `Instantiate`만 해 봅니다.

```csharp
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Game
{
    /// <summary>서버가 시작될 때 상자를 놓는다.</summary>
    public sealed class CrateSpawner : MonoBehaviour
    {
        [SerializeField] NetworkObject cratePrefab;
        [SerializeField, Min(1)] int count = 3;

        void Start()
        {
            NetworkManager.Singleton.OnServerStarted += SpawnCrates;
        }

        void OnDestroy()
        {
            if (NetworkManager.Singleton != null)
                NetworkManager.Singleton.OnServerStarted -= SpawnCrates;
        }

        void SpawnCrates()
        {
            for (int i = 0; i < count; i++)
            {
                Vector3 position = new Vector3(-4f + 4f * i, 0.5f, 4f);
                NetworkObject crate = Instantiate(cratePrefab, position, Quaternion.identity);
            }
        }
    }
}
```

빈 오브젝트 `CrateSpawner`를 만들어 붙이고 **Crate Prefab** 칸에 프리팹을 넣습니다. 호스트와 클라이언트로 접속해 보면 상자는 **호스트 창에만** 있습니다. `Instantiate`는 그 컴퓨터 안에서만 오브젝트를 만들기 때문입니다.

이제 `Instantiate` 아래에 한 줄을 더합니다.

```csharp
                NetworkObject crate = Instantiate(cratePrefab, position, Quaternion.identity);
                crate.Spawn();
```

다시 접속하면 두 창 모두에 상자가 셋 보입니다.

#### 코드 해석

- `OnServerStarted`: 서버가 시작된 직후 불리는 이벤트입니다. 호스트로 시작해도 불립니다. 클라이언트에서는 불리지 않으므로, 상자는 서버 한 곳에서만 만듭니다. 클라이언트도 상자를 만들면 상자가 두 벌이 됩니다.
- `Instantiate(cratePrefab, 위치, 회전)`: 2D 과정에서 배운 그대로 사본을 만듭니다. 칸의 종류를 `NetworkObject`로 두었으므로 만들어진 사본의 NetworkObject를 바로 돌려받습니다.
- `crate.Spawn()`: 이 물체를 네트워크에 **등장**시킵니다. 서버는 번호를 붙이고, 접속한 모든 클라이언트에게 "이 프리팹을 이 자리에 이 번호로 만들어라"라고 보냅니다. 클라이언트는 `DefaultNetworkPrefabs` 목록에서 같은 프리팹을 찾아 만듭니다.
- `Spawn`은 서버에서만 부를 수 있습니다. 클라이언트가 부르면 오류가 납니다. 무엇이 세상에 있는지는 서버가 정하기 때문입니다.

호스트가 먼저 시작한 뒤 클라이언트가 들어와도 상자가 보입니다. 서버는 새로 들어온 사람에게 지금 등장해 있는 물체를 모두 알려 줍니다. 채팅 서버였다면 지난 메시지를 직접 모아 두었다가 보내야 했을 일입니다.

물체를 네트워크에서 없앨 때는 서버에서 `Despawn()`을 부릅니다. 모든 컴퓨터에서 함께 사라집니다. 서버에서 `Destroy`를 불러도 NGO가 Despawn까지 해 주지만, 클라이언트는 등장한 네트워크 물체를 `Destroy`할 수 없습니다. 없애는 일도 `Spawn`처럼 서버가 정합니다.

### 03-3 NetworkBehaviour와 OnNetworkSpawn

캐릭터 스크립트는 "나는 서버인가, 이 캐릭터는 내 것인가"를 알아야 합니다. NGO의 정보를 읽을 수 있는 스크립트는 `MonoBehaviour` 대신 **NetworkBehaviour**를 물려받습니다. NetworkBehaviour는 MonoBehaviour를 물려받은 클래스라서 `Update` 같은 이벤트 함수도 그대로 씁니다.

캐릭터가 네트워크에 등장하면 NetworkBehaviour의 **OnNetworkSpawn**이 불립니다. `Start`는 오브젝트가 만들어질 때 불리지만, 그 순간에는 아직 번호도 주인도 정해지지 않았을 수 있습니다. 네트워크 정보는 `OnNetworkSpawn` 안에서부터 믿을 수 있습니다.

`_NetArena/Scripts`에 `Player` 폴더를 만들고 시험용 스크립트 `WhoAmI`를 적어 `Player` 프리팹에 붙입니다.

```csharp
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>시험용: 이 컴퓨터에서 본 캐릭터 정보를 찍는다.</summary>
    public sealed class WhoAmI : NetworkBehaviour
    {
        public override void OnNetworkSpawn()
        {
            Debug.Log($"Player {OwnerClientId}: IsServer={IsServer}, IsClient={IsClient}, IsOwner={IsOwner}, IsLocalPlayer={IsLocalPlayer}");
        }
    }
}
```

에디터를 호스트로, 다른 창을 클라이언트로 접속하면 에디터 Console에 아래처럼 찍힙니다.

**예상 출력**

```text
Player 0: IsServer=True, IsClient=True, IsOwner=True, IsLocalPlayer=True
Player 1: IsServer=True, IsClient=True, IsOwner=False, IsLocalPlayer=False
```

에디터를 클라이언트로 바꿔 접속하면 아래처럼 찍힙니다. 두 줄의 순서는 바뀔 수 있습니다.

```text
Player 0: IsServer=False, IsClient=True, IsOwner=False, IsLocalPlayer=False
Player 1: IsServer=False, IsClient=True, IsOwner=True, IsLocalPlayer=True
```

#### 코드 해석

- `: NetworkBehaviour`: NGO의 정보를 읽는 스크립트라는 뜻입니다. 같은 오브젝트에 Network Object가 있어야 합니다.
- `public override void OnNetworkSpawn()`: C# 과정 Chapter 13의 `override`입니다. NetworkBehaviour가 미리 만들어 둔 빈 함수를 이 클래스에서 다시 채웁니다. 짝으로 사라질 때 불리는 `OnNetworkDespawn`도 있습니다.
- `OwnerClientId`: 이 캐릭터 주인의 번호입니다. 모든 컴퓨터에서 같은 값입니다.
- `IsServer`, `IsClient`: 이 **컴퓨터**가 서버인지, 플레이어로 들어와 있는지입니다. 같은 컴퓨터의 모든 캐릭터에서 같은 값입니다.
- `IsOwner`, `IsLocalPlayer`: 이 **캐릭터**가 이 컴퓨터 것인지입니다. 캐릭터마다 다릅니다.

| 컴퓨터 | IsServer | IsClient | IsHost |
|---|---|---|---|
| 호스트 | True | True | True |
| 클라이언트 | False | True | False |
| 서버 | True | False | False |

`IsOwner`와 `IsLocalPlayer`는 플레이어 캐릭터에서는 같지만 다른 물체에서는 다릅니다. 03-2의 상자는 서버가 만들었으므로 주인이 서버입니다. 호스트에서 상자의 `IsOwner`는 True이지만, 상자는 플레이어 캐릭터가 아니므로 `IsLocalPlayer`는 False입니다. 이 과정에서는 "내가 조종하는가"를 물을 때 `IsOwner`를 씁니다.

확인이 끝나면 `WhoAmI`는 프리팹에서 떼어도 됩니다.

### 03-4 내 캐릭터만 움직이기

이제 캡슐을 움직입니다. 3D 과정 Chapter 05처럼 입력 액션 에셋부터 만듭니다.

1. `_NetArena/Input`에 **Create > Input Actions**로 `ArenaControls`를 만든다.
2. Action Maps에 `Gameplay`를 만들고, 액션 `Move`를 **Value**, **Vector 2**로 둔다.
3. **Add Up\Down\Left\Right Composite**로 `WASD` 묶음을 만들고 W, S, A, D를 넣은 뒤 **Save Asset**을 누른다.

입력을 읽는 스크립트는 3D 과정 Chapter 05의 `PlayerInputReader`와 같습니다. `Player` 폴더에 만듭니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace NetArena.Player
{
    /// <summary>Input System 액션을 읽어 다른 스크립트가 쓰기 쉬운 값으로 바꿔 둔다.</summary>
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

이동 스크립트는 NetworkBehaviour로 만듭니다. 위치를 직접 더해 움직이는 단순한 방식입니다. 먼저 주인 검사 **없이** 적어 봅니다.

```csharp
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>내 캐릭터를 키보드로 움직인다.</summary>
    [RequireComponent(typeof(PlayerInputReader))]
    public sealed class PlayerMovement : NetworkBehaviour
    {
        [SerializeField] float moveSpeed = 5f;

        PlayerInputReader input;

        void Awake() => input = GetComponent<PlayerInputReader>();

        void Update()
        {
            Vector3 move = new Vector3(input.Move.x, 0f, input.Move.y);
            transform.position += move * (moveSpeed * Time.deltaTime);

            if (move.sqrMagnitude > 0.01f)
                transform.rotation = Quaternion.LookRotation(move);
        }
    }
}
```

`Player` 프리팹에 두 스크립트를 붙이고 **Move Action**에 `Gameplay/Move`를 넣습니다. 캡슐의 앞이 어디인지 보이도록, 프리팹 안에 작은 Cube 자식 `Nose`를 만들어 Position (0, 0.5, 0.5), Scale (0.3, 0.3, 0.3)로 두고 Box Collider는 지웁니다.

호스트와 클라이언트로 접속해 호스트 창에서 W를 눌러 봅니다. 두 가지가 이상합니다.

- 호스트 창의 캡슐 **둘 다** 함께 움직인다.
- 클라이언트 창에서는 아무것도 움직이지 않는다.

첫째 문제부터 고칩니다. 호스트 창에는 캡슐이 둘 있고, 둘 다 `PlayerMovement`를 가지고, 둘 다 같은 키보드를 읽습니다. 그래서 둘 다 움직입니다. 키보드 입력은 **내가 주인인 캐릭터**만 받아야 합니다. `Update` 맨 앞에 한 줄을 넣습니다.

```csharp
        void Update()
        {
            if (!IsOwner) return;

            Vector3 move = new Vector3(input.Move.x, 0f, input.Move.y);
```

이제 호스트 창에서는 0번 캐릭터만, 클라이언트 창에서는 1번 캐릭터만 움직입니다. 그런데 여전히 내가 움직인 것이 상대 창에는 보이지 않습니다. 각 컴퓨터가 자기 사본의 `transform`만 바꾸고, 그 사실을 아무에게도 알리지 않았기 때문입니다. 이것은 다음 소절에서 고칩니다.

그 전에 시작 자리를 나눕니다. 지금은 모두 가운데에 겹쳐 생깁니다. `PlayerMovement`에 아래 두 함수를 더합니다.

```csharp
        public static Vector3 SpawnPosition(ulong clientId)
        {
            return new Vector3(-3f + 2f * (clientId % 4), 1f, 0f);
        }

        public override void OnNetworkSpawn()
        {
            if (IsOwner)
                transform.position = SpawnPosition(OwnerClientId);
        }
```

다시 접속하면 호스트 창에서 0번 캐릭터는 x가 -3인 자리에, 클라이언트 창에서 1번 캐릭터는 x가 -1인 자리에 생깁니다. 상대 창에서는 아직 가운데에 그대로 보입니다. 위치를 알리지 않았기 때문입니다.

#### 코드 해석

- `if (!IsOwner) return;`: 이 캐릭터의 주인이 아니면 이번 프레임에 아무것도 하지 않습니다. 다른 사람 캐릭터의 사본은 입력을 읽지 않습니다.
- `transform.position += move * (moveSpeed * Time.deltaTime)`: Character Controller 없이 위치에 바로 더합니다. 벽에 막히지 않는 대신 코드가 가장 짧습니다. 이 경기장은 넓은 바닥 하나라서 충분합니다.
- `Quaternion.LookRotation(move)`: 3D 과정 Chapter 04처럼 가는 쪽을 바라보게 돌립니다. 입력이 거의 없을 때는 돌리지 않습니다.
- `SpawnPosition(clientId)`: 번호를 4로 나눈 나머지 0~3에 따라 x를 -3, -1, 1, 3으로 나눕니다. `static`이라 나중에 다른 스크립트에서도 부를 수 있습니다. 부활 자리를 정하는 Chapter 06에서 다시 씁니다.
- `OnNetworkSpawn`에서 위치를 정하는 것도 주인만 합니다. 다음 소절에서 정하는 방식으로는 주인의 위치가 정답이 되기 때문입니다.

### 03-5 NetworkTransform: 서버 권한

위치를 모두에게 알리는 컴포넌트가 **NetworkTransform**입니다. 한 컴퓨터를 **권한**을 가진 쪽으로 정해, 그 컴퓨터의 위치, 회전, 크기가 바뀌면 다른 모두에게 보냅니다. 받은 쪽은 갑자기 순간이동하지 않도록 사이를 부드럽게 채워 그립니다.

`Player` 프리팹에 **Add Component > Netcode > Network Transform**을 붙입니다. **Authority Mode**의 처음 값은 `Server`입니다.

![Player 프리팹의 Network Transform: 1 Authority Mode Server, 2 Axis to Synchronize의 Position, Rotation, Scale 체크, 3 Interpolate 켜짐](./img/03-network-transform.png)

이 상태로 접속해 봅니다.

- 호스트 창에서 W를 누르면 0번 캐릭터가 움직이고, 클라이언트 창에서도 그 움직임이 보인다.
- 클라이언트 창에서 W를 누르면 1번 캐릭터가 제자리에서 떨기만 하고 나아가지 못한다. 호스트 창에서는 꼼짝하지 않는다.

Authority Mode가 `Server`이면 **서버의 위치만 정답**입니다. 호스트는 서버이므로 자기 캐릭터를 움직이면 그대로 퍼집니다. 클라이언트가 자기 사본을 옮겨도 서버는 그 사실을 모르고, 클라이언트의 NetworkTransform은 매 프레임 서버에서 온 위치로 되돌려 놓습니다. Chapter 01의 서버 권한 그대로입니다.

서버 권한에서 클라이언트가 움직이려면 "앞으로 가고 싶다"는 입력을 서버에 보내고, 서버가 캐릭터를 옮겨야 합니다. 서버에 요청을 보내는 방법은 다음 장의 RPC입니다. 그렇게 만들면 키를 누른 뒤 서버를 한 바퀴 돌아온 다음에야 내 캐릭터가 움직여 조작이 굼떠집니다. Chapter 01에서 본 지연입니다.

### 03-6 NetworkTransform: 소유자 권한

다른 방법은 캐릭터의 **주인**에게 권한을 주는 것입니다. 03-4에서는 한쪽이 움직여도 다른 창에 아무것도 보이지 않았고, 03-5의 `Server`에서는 클라이언트 캐릭터가 나아가지 못했습니다. 이번에는 둘 다 풀립니다.

1. `Player` 프리팹의 Network Transform에서 **Authority Mode**를 `Owner`로 바꾼다.
2. 다시 빌드한 뒤, 에디터를 호스트로, 빌드를 클라이언트로 접속한다. 프리팹을 고쳤으므로 예전 빌드로는 두 창의 설정이 달라진다.
3. 클라이언트 창에서 W를 눌러 1번 캐릭터를 움직인다. 클라이언트 창에서 바로 나아가고, 호스트 창에서도 같은 캐릭터가 같은 쪽으로 움직인다. `Nose`가 향한 쪽도 두 창이 같다.
4. 호스트 창에서 W를 눌러 0번 캐릭터를 움직인다. 클라이언트 창에서도 0번 캐릭터가 움직인다.
5. 에디터 Hierarchy에서 Network Object 컴포넌트의 OwnerClientId가 1인 `Player(Clone)`을 골라 Inspector의 **Transform** Position을 본다. 클라이언트 창에서 1번 캐릭터를 움직이는 동안 이 값이 따라 바뀐다.

![Owner로 바꾼 뒤 클라이언트가 움직인 1번 캐릭터. 왼쪽은 호스트 창, 오른쪽은 클라이언트 창: 1 호스트 창의 1번 캐릭터, 2 클라이언트 창에서 같은 자리에 있는 1번 캐릭터, 3 두 창에서 같은 쪽을 향한 Nose](./img/03-owner-sync.png)

두 창 모두에서 두 캐릭터가 제대로 보입니다. 각자 자기 캐릭터를 움직이면 바로 움직이고, 그 위치가 서버로 가서 다른 모두에게 퍼집니다.

| | Server | Owner |
|---|---|---|
| 위치의 정답 | 서버의 위치 | 주인 컴퓨터의 위치 |
| 클라이언트가 자기 캐릭터를 움직이려면 | 입력을 서버에 보내고 서버가 옮긴다 | 그냥 옮긴다 |
| 내 조작의 반응 | 서버를 다녀오는 만큼 늦다 | 바로 움직인다 |
| 위치 조작 치트 | 막기 쉽다. 서버가 옮기므로 | 주인이 보내는 위치를 그대로 믿는다 |
| 이럴 때 | 서버가 움직이는 적, 상자, 공 | 플레이어 캐릭터의 이동 |

NetArena는 플레이어 이동에 `Owner`를 씁니다. 움직임이 바로 반응해야 손맛이 나기 때문입니다. 대신 **체력과 공격 판정은 서버가 정합니다**. 위치는 주인이 보내더라도 "누가 맞았는지"는 서버가 자기가 아는 위치로 판단합니다. 위치를 순간이동시키는 치트는 서버가 이동 거리를 검사하는 방식으로 막을 수 있는데, 이 과정에서는 다루지 않습니다.

`Owner` 방식에서 다른 컴퓨터가 위치를 바꾸려 하면 어떻게 될까요? 예를 들어 서버가 죽은 캐릭터를 부활 자리로 옮기고 싶어도, 정답은 주인의 위치이므로 서버의 변경은 덮어써집니다. 이럴 때는 서버가 주인에게 "여기로 옮겨라"라고 부탁해야 합니다. Chapter 06에서 이 부탁을 RPC로 만듭니다.

### 03-7 따라하기 — 둘이 함께 걷기

1. `Crate` 네트워크 프리팹과 `CrateSpawner`를 만들고, `Spawn()`이 있을 때와 없을 때 클라이언트 창에 상자가 보이는지 비교한다.
2. `WhoAmI`를 붙여 호스트와 클라이언트에서 찍히는 값을 비교한 뒤 뗀다.
3. `ArenaControls`의 Move 액션, `PlayerInputReader`, `PlayerMovement`를 만들어 `Player` 프리팹에 붙이고 `Nose`를 단다.
4. `IsOwner` 검사를 넣어 내 캐릭터만 움직이는지 본다.
5. Network Transform을 붙여 `Server`일 때 클라이언트 캐릭터가 나아가지 못하는 것을 본다. `Owner`로 바꾼 뒤 클라이언트 창에서 1번 캐릭터를 움직여 호스트 창에서도 같은 움직임과 `Nose` 방향이 보이는지, 호스트 창에서 0번 캐릭터를 움직여 클라이언트 창에서도 보이는지 확인한다.
6. 빌드해 빌드 창과 에디터, 또는 Multiplayer Play Mode로 한 번 더 확인한다.

## 연습문제

### 1. 클라이언트에서 Spawn 부르기

`CrateSpawner`의 `SpawnCrates`를 클라이언트에서 부르게 바꾸면 어떻게 되는지 쓰세요.

- 입력: `OnServerStarted` 대신 클라이언트에서도 불리도록 고친 상황
- 출력: 일어나는 일과 그 이유
- 조건: `Spawn()` 줄은 그대로 있음

<details><summary>정답</summary>

클라이언트에서 `Spawn()`을 부르면 서버만 부를 수 있다는 오류가 나고 반복이 거기서 멈춥니다. 이미 `Instantiate`한 상자 하나는 네트워크에 등장하지 못한 채 클라이언트 자기 화면에만 남습니다. 서버가 만든 상자 셋은 그대로 보이므로 첫 자리에 상자가 겹칩니다. 무엇을 등장시킬지는 서버만 정할 수 있습니다.

</details>

### 2. 클라이언트 2번에서 본 플래그

세 명이 접속한 클라이언트 2번의 컴퓨터에서, 1번 플레이어 캐릭터의 `IsServer`, `IsClient`, `IsOwner`, `IsLocalPlayer` 값을 쓰세요.

- 입력: 0번이 호스트, 1번과 2번이 클라이언트
- 출력: 네 값의 True 또는 False
- 조건: 없음

<details><summary>정답</summary>

`IsServer=False`, `IsClient=True`입니다. 2번의 컴퓨터가 클라이언트이기 때문입니다. 1번 캐릭터는 2번 것이 아니므로 `IsOwner=False`, `IsLocalPlayer=False`입니다.

</details>

### 3. 서버가 움직이는 공

서버가 움직이는 "굴러다니는 공"을 만들려고 합니다. Network Transform의 Authority Mode를 무엇으로 두어야 하고, 공을 움직이는 코드에는 어떤 검사를 넣어야 하는지 쓰세요.

- 입력: 공은 `Spawn()`으로 서버가 만든 물체
- 출력: Authority Mode 값, `Update` 첫 줄에 넣을 검사
- 조건: 클라이언트는 공을 직접 움직이지 않음

<details><summary>정답</summary>

Authority Mode는 `Server`로 둡니다. 서버가 만든 물체의 주인은 서버라 `Owner`로 두어도 결과는 같지만, 서버가 정답이라는 뜻이 드러나게 `Server`로 둡니다. `Update` 첫 줄에 `if (!IsServer) return;`을 넣어 서버만 공을 움직입니다.

</details>

---

[<< 이전 문서](./02-ngo-network-manager.md) / [다음 문서 >>](./04-rpc.md)

[상위 문서로 돌아가기](./README.md)

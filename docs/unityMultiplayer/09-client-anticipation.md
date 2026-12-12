# Chapter 09 클라이언트 예측 이동

## 학습 목표

- Network Simulator로 지연을 걸어, 소유자 권한 이동과 서버 권한 이동의 반응을 비교할 수 있다.
- 이동 입력을 RPC로 서버에 보내고, 서버가 캐릭터를 옮기게 바꿀 수 있다.
- AnticipatedNetworkTransform의 `AnticipateMove`로 내 화면에서 서버의 답보다 먼저 움직일 수 있다.
- 서버의 답을 왕복 시간만큼 앞으로 당기는 계산이 입력을 바꾼 직후에 틀리는 이유를 설명할 수 있다.
- `StaleDataHandling`, `OnReanticipate`, `Smooth`로 예측과 서버의 답을 부드럽게 맞출 수 있다.

## 본문

### 09-1 주인이 보낸 위치를 믿으면

지금 NetArena의 이동은 Chapter 03-6에서 고른 **소유자 권한**입니다. 주인 컴퓨터가 옮긴 위치가 정답이고, 서버는 받은 위치를 그대로 다른 모두에게 퍼뜨립니다. 그래서 키를 누르면 바로 움직입니다. 대신 주인이 위치를 속여도 서버는 알 수 없습니다.

직접 확인해 봅니다. `PlayerMovement`의 `Update`에서 위치를 더하는 줄을 잠깐 아래처럼 바꿉니다. 서버가 아닌 컴퓨터, 곧 클라이언트에서만 속도를 두 배로 쓰는 줄입니다. 누군가 게임 파일을 고쳐 속도를 올린 상황을 흉내 낸 것입니다.

```csharp
            float speed = IsServer ? moveSpeed : moveSpeed * 2f;
            Vector3 position = transform.position + move * (speed * Time.deltaTime);
```

Multiplayer Play Mode로 두 창을 띄워 호스트와 클라이언트로 접속합니다.

1. 호스트 창에서 W를 눌러 0번 캐릭터를 움직인다. 평소 속도로 움직인다.
2. 클라이언트 창에서 W를 눌러 1번 캐릭터를 움직인다. 0번 캐릭터보다 두 배 빠르다.
3. 호스트 창에서 1번 캐릭터를 본다. 호스트 창에서도 두 배 빠르게 달린다.

서버인 호스트에서도 1번 캐릭터가 빠르게 달립니다. 위치의 정답이 주인에게 있으므로 서버는 받은 위치를 고칠 방법이 없습니다. Chapter 06에서 공격 판정을 서버로 옮긴 것과 같은 이유로, 이동도 서버가 정하게 바꿉니다. 확인이 끝나면 두 줄을 원래대로 되돌립니다.

### 09-2 Network Simulator로 지연 걸기

이동을 서버로 옮기면 Chapter 01-7에서 본 **지연**이 문제가 됩니다. 그런데 한 PC 안에서 두 창을 띄우면 지연이 거의 0이라 느낄 수 없습니다. 일부러 지연을 만들어 주는 도구가 **Network Simulator**입니다. Multiplayer Tools 패키지에 들어 있습니다.

1. **Window > Package Manager > Unity Registry**에서 `Multiplayer Tools`를 찾아 **Install**을 누른다.
2. Hierarchy에서 `NetworkManager`를 고르고 **Add Component > Netcode > Network Simulator**를 붙인다.
3. Project 창에서 `_NetArena` 폴더를 고르고 **+ > Multiplayer > NetworkSimulatorPresetAsset**으로 회선 설정 에셋을 만들어 이름을 `Delay100`으로 짓는다.
4. `Delay100`을 Network Simulator의 **Custom Preset** 칸에 끌어다 놓는다. **Connection Preset**이 저절로 `Custom`이 된다.
5. **Packet Delay (+ms)**에 `100`을 넣는다. **Packet Jitter (±ms)**와 **Packet Loss (%)**는 `0`으로 둔다.

**Connection Preset**에서 `Custom`만 고르고 Custom Preset 칸을 비워 두면, 아래 값 칸이 흐리게 잠겨 고칠 수 없습니다. 고친 값은 `Delay100` 에셋에 저장됩니다.

![Network Simulator 컴포넌트: 1 Connection Preset Custom, 2 Custom Preset의 Delay100, 3 Packet Delay (+ms) 100, 4 Packet Jitter와 Packet Loss 0](./img/09-network-simulator.png)

| 칸 | 하는 일 |
|---|---|
| Connection Preset | 미리 정해 둔 회선 종류. 집 광랜, 모바일 4G 같은 것을 고르면 그 회선의 값이 채워진다 |
| Packet Delay (+ms) | 데이터를 보낼 때마다 이만큼 늦게 보낸다 |
| Packet Jitter (±ms) | 늦추는 시간을 이 범위 안에서 들쭉날쭉하게 만든다 |
| Packet Loss (%) | 보낸 데이터 중 이 비율만큼을 버린다 |

`NetworkManager`는 씬에 있으므로 Multiplayer Play Mode의 모든 창이 같은 설정으로 늦게 보냅니다. Network Simulator는 에디터와 **Development Build**에서만 동작하고, 일반 빌드에서는 아무 일도 하지 않습니다. 친구에게 보낼 빌드에 남아 있어도 게임이 느려지지 않습니다.

지금은 이동이 아직 소유자 권한입니다. 두 창으로 접속해 봅니다.

1. 클라이언트 창에서 W를 누른다. 1번 캐릭터는 누르는 즉시 움직인다.
2. 호스트 창에서 1번 캐릭터를 본다. 클라이언트 창보다 조금 늦게 출발하고 조금 늦게 멈춘다.

내 화면은 바로 반응하고, 다른 사람 화면에만 지연이 보입니다. 소유자 권한은 내 조작의 반응이 빠른 대신 09-1의 빈틈이 있습니다.

### 09-3 입력은 서버로, 위치는 서버가

이제 서버가 캐릭터를 옮기게 바꿉니다. 컴포넌트부터 바꿉니다. 09-4에서 쓸 기능이 들어 있는 **Anticipated Network Transform**을 미리 붙입니다. Network Transform을 이어받아 만든 컴포넌트라 위치를 맞추는 일은 같습니다.

1. `Player` 프리팹을 열고 **Network Transform** 컴포넌트를 지운다.
2. **Add Component > Netcode > Anticipated Network Transform**을 붙인다.
3. **NetworkTransform Properties**를 펼쳐 **Authority Mode**가 `Server`인지 본다.

![Player 프리팹의 Anticipated Network Transform: 1 컴포넌트 이름, 2 NetworkTransform Properties의 Authority Mode Server, 3 Configurations 묶음의 끝. Network Transform이라면 이 아래에 Interpolate 칸이 있다](./img/09-anticipated-network-transform.png)

Network Transform에 있던 **Interpolate** 칸이 보이지 않습니다. 이 컴포넌트는 받은 위치 사이를 채우는 일을 스스로 하지 않고 꺼 둡니다. 채우는 방법은 09-7에서 직접 정합니다.

`PlayerMovement`를 아래처럼 바꿉니다. 주인은 키보드 입력이 바뀔 때만 서버에 알리고, 캐릭터를 옮기는 일은 서버만 합니다.

```csharp
using Unity.Netcode;
using Unity.Netcode.Components;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>입력은 서버에 보내고, 서버가 캐릭터를 옮긴다.</summary>
    [RequireComponent(typeof(PlayerInputReader))]
    public sealed class PlayerMovement : NetworkBehaviour
    {
        const float GroundY = 1f;

        [SerializeField] float moveSpeed = 5f;
        [SerializeField] float jumpSpeed = 7f;
        [SerializeField] float gravity = -20f;

        PlayerInputReader input;
        PlayerHealth health;
        AnticipatedNetworkTransform anticipated;
        Vector2 move;
        float verticalSpeed;

        void Awake()
        {
            input = GetComponent<PlayerInputReader>();
            health = GetComponent<PlayerHealth>();
            anticipated = GetComponent<AnticipatedNetworkTransform>();
        }

        public static Vector3 SpawnPosition(ulong clientId)
        {
            return new Vector3(-3f + 2f * (clientId % 4), GroundY, 0f);
        }

        public override void OnNetworkSpawn()
        {
            if (IsOwner)
                input.JumpPressed += OnJumpPressed;
        }

        protected override void OnNetworkPostSpawn()
        {
            if (IsServer)
                anticipated.AnticipateMove(SpawnPosition(OwnerClientId));
        }

        public override void OnNetworkDespawn()
        {
            if (IsOwner)
                input.JumpPressed -= OnJumpPressed;
        }

        void OnJumpPressed()
        {
            if (health.IsDead) return;

            JumpRpc();
        }

        [Rpc(SendTo.Server, InvokePermission = RpcInvokePermission.Owner)]
        void JumpRpc() => Jump();

        [Rpc(SendTo.Server, InvokePermission = RpcInvokePermission.Owner)]
        void SetMoveRpc(Vector2 value) => move = value;

        void Jump()
        {
            if (transform.position.y <= GroundY)
                verticalSpeed = jumpSpeed;
        }

        void Update()
        {
            if (IsOwner && input.Move != move)
            {
                move = input.Move;
                SetMoveRpc(move);
            }

            if (!IsServer) return;
            if (health.IsDead) return;

            Vector3 direction = new Vector3(move.x, 0f, move.y);
            Vector3 position = transform.position + direction * (moveSpeed * Time.deltaTime);

            verticalSpeed += gravity * Time.deltaTime;
            position.y += verticalSpeed * Time.deltaTime;
            if (position.y <= GroundY)
            {
                position.y = GroundY;
                verticalSpeed = 0f;
            }

            anticipated.AnticipateMove(position);
            if (direction.sqrMagnitude > 0.01f)
                anticipated.AnticipateRotate(Quaternion.LookRotation(direction));
        }
    }
}
```

#### 코드 해석

- `Vector2 move`: 주인 컴퓨터에서는 "서버에 마지막으로 보낸 입력"이고, 서버에서는 "주인에게서 마지막으로 받은 입력"입니다. 같은 변수를 두 컴퓨터가 각자의 뜻으로 씁니다.
- `if (IsOwner && input.Move != move)`: 입력이 바뀐 프레임에만 RPC를 보냅니다. W를 누르고 있는 동안 매 프레임 보내지 않고, 누를 때 한 번, 뗄 때 한 번 보냅니다.
- `SetMoveRpc`, `JumpRpc`: Chapter 04-7처럼 `InvokePermission = RpcInvokePermission.Owner`를 붙여, 남의 캐릭터를 움직이는 요청을 막습니다. 보내는 것은 "어느 쪽으로 가고 싶다"는 입력뿐이고, 속도와 위치는 서버가 자기 값으로 계산합니다.
- `if (!IsServer) return;`: 여기서부터는 서버만 실행합니다. 계산은 Chapter 04-8의 걷기와 점프 그대로입니다.
- `anticipated.AnticipateMove(position)`, `AnticipateRotate(...)`: 지금은 `transform.position`과 `transform.rotation`에 값을 넣는 것과 같습니다. 서버가 부르면 그 값이 곧 정답이 되기 때문입니다. 이름의 뜻은 09-4에서 봅니다.
- `OnNetworkPostSpawn`의 `anticipated.AnticipateMove(...)`: 시작 자리도 서버가 정합니다. 서버는 위치를 정할 권한이 있으므로 RPC 없이 바로 부릅니다. `OnNetworkPostSpawn`은 이 오브젝트의 모든 NetworkBehaviour가 `OnNetworkSpawn`을 마친 뒤에 불립니다. `OnNetworkSpawn`에서 부르면 Anticipated Network Transform이 아직 준비되지 않아 위치가 바뀌지 않습니다. `Teleport`를 쓰지 않는 이유도 있습니다. 클라이언트의 캐릭터는 서버가 접속을 처리하는 프레임 맨 앞에서 만들어지는데, 그 순간 `Teleport`로 옮긴 위치는 이 컴포넌트가 곧바로 처음 자리로 되돌립니다. `AnticipateMove`는 컴포넌트가 기억하는 상태까지 함께 바꾸므로 되돌려지지 않습니다.
- `AnticipatedNetworkTransform`: `using Unity.Netcode.Components;`에 들어 있습니다.

부활도 이제 서버가 직접 옮길 수 있습니다. `PlayerHealth`의 `Respawn`에서 `TeleportRpc`를 부르던 줄을 바꾸고, `TeleportRpc` 함수는 지웁니다. `networkTransform`은 `GetComponent<NetworkTransform>()`으로 가져온 그대로 둡니다. Anticipated Network Transform도 Network Transform의 한 종류라 그대로 찾아집니다.

```csharp
            isDead.Value = false;
            networkTransform.Teleport(PlayerMovement.SpawnPosition(OwnerClientId), Quaternion.identity, transform.localScale);
```

Network Simulator를 켠 채 두 창으로 접속합니다.

1. 호스트 창에서 W를 누른다. 0번 캐릭터는 바로 움직인다. 호스트는 서버라서 기다릴 것이 없다.
2. 클라이언트 창에서 W를 누른다. 1번 캐릭터가 0.4초쯤 뒤에야 출발하고, 키를 떼도 0.4초쯤 더 가다가 멈춘다.
3. 클라이언트 창에서 스페이스바를 누른다. 점프도 0.4초쯤 늦게 뛴다.
4. 09-1의 속도 두 배 줄을 다시 넣어 본다. 이번에는 1번 캐릭터가 평소 속도로 움직인다. 서버가 자기 `moveSpeed`로 옮기기 때문이다. 확인한 뒤 되돌린다.

입력이 서버까지 가고, 서버가 옮긴 위치가 돌아오는 시간만큼 늦습니다. 속이는 것은 막았지만, 조작이 끈적해졌습니다.

### 09-4 서버의 답보다 먼저 움직이기

Chapter 01-7의 **클라이언트 예측**을 붙일 차례입니다. 주인 컴퓨터도 서버와 같은 계산으로 자기 화면의 캐릭터를 먼저 옮겨 두고, 서버의 답이 오면 맞춰 보는 방법입니다. Anticipated Network Transform의 이름에 있는 **Anticipate**가 "미리 내다보다"라는 뜻입니다.

| 함수와 값 | 하는 일 |
|---|---|
| `AnticipateMove(위치)` | 서버의 답을 기다리지 않고 지금 화면의 위치를 바꾼다. "서버를 한 바퀴 돌고 나면 여기 있을 것"이라는 예측이다 |
| `AnticipateRotate(회전)` | 회전을 같은 방식으로 먼저 바꾼다 |
| `AnticipatedState` | 지금 화면에 보이는 상태 |
| `AuthoritativeState` | 서버에서 받은 마지막 상태 |

서버에서 부르면 예측이 곧 정답이라 그냥 위치를 바꾸는 것과 같았습니다. 클라이언트에서 부르면 화면만 먼저 바뀌고, 정답은 여전히 서버가 보내는 값입니다.

주인도 계산하게 만드는 데는 한 줄이면 됩니다. `Update`의 `if (!IsServer) return;`을 아래처럼 바꿉니다.

```csharp
            if (!IsServer && !IsOwner) return;
```

이제 서버와 주인이 둘 다 같은 `move`로 같은 계산을 합니다. 다른 사람 캐릭터의 사본만 계산하지 않고 서버가 보낸 위치를 따릅니다. 호스트는 서버이자 자기 캐릭터의 주인이지만, 서버로서 한 번만 계산하므로 달라지는 것이 없습니다.

점프도 먼저 뛰게 `OnJumpPressed`에 `Jump();`를 더합니다. 내 화면에서 먼저 뛰고, 서버에도 알립니다.

```csharp
        void OnJumpPressed()
        {
            if (health.IsDead) return;

            Jump();
            JumpRpc();
        }
```

클라이언트 창에서 W를 눌러 봅니다. 누르는 즉시 출발합니다. 그런데 0.4초쯤 지나면 캐릭터가 2미터쯤 뒤로 확 끌려갔다가, 그 뒤로는 09-3처럼 늦게 따라옵니다. 예측이 처음 한 번만 통하고 사라졌습니다.

시간 순서로 보면 이유가 보입니다. 이동 속도는 초당 5미터입니다.

| 시각 | 클라이언트 화면 | 서버 |
|---|---|---|
| 0초 | W를 누름. 예측으로 바로 출발 | 아직 입력을 모름 |
| 0.2초 | 1미터 감 | 입력이 도착. 이제 출발 |
| 0.4초 | 2미터 감. 서버의 첫 답이 도착. 내용은 "아직 출발점 근처" | 계속 가는 중 |
| 0.4초 직후 | 서버의 답으로 덮여 출발점 근처로 되돌아감 | |

서버의 답은 서버가 내 입력을 받기 전후의 위치라 내 화면보다 늘 0.4초 뒤처져 있습니다. 컴포넌트는 서버의 답이 올 때마다 화면을 그 답으로 덮습니다. 그리고 덮은 프레임에 NetworkBehaviour의 **`OnReanticipate`** 함수를 부릅니다. 덮인 자리에서 다시 예측하는 코드를 적는 곳입니다. 지금은 이 함수를 쓰지 않았으므로 덮인 채로 서버를 따라갑니다.

### 09-5 서버의 답을 앞으로 당기면

서버의 답이 0.4초 뒤처져 있다면, 답에 0.4초 동안 간 거리를 더하면 될 것 같습니다. 내가 지금 누르는 방향으로 0.4초를 더 갔다고 보는 계산입니다.

```
다시 예측한 위치 = 서버의 답 + 지금 누르는 방향 × 이동 속도 × 왕복 시간
```

`PlayerMovement`에 아래 함수를 더해 직접 확인해 봅니다.

```csharp
        public override void OnReanticipate(double lastRoundTripTime)
        {
            if (!IsOwner) return;

            Vector3 direction = new Vector3(move.x, 0f, move.y);
            Vector3 position = anticipated.AuthoritativeState.Position
                               + direction * (moveSpeed * (float)lastRoundTripTime);
            position.y = anticipated.PreviousAnticipatedState.Position.y;
            anticipated.AnticipateMove(position);
        }
```

#### 코드 해석

- `public override void OnReanticipate(double lastRoundTripTime)`: NetworkBehaviour의 `virtual` 함수라 `OnNetworkSpawn`처럼 `override`로 씁니다. 서버의 답이 이 물체의 화면을 덮은 프레임에 불립니다.
- `lastRoundTripTime`: 가장 최근에 잰 왕복 시간을 초로 알려 주는 값입니다. `double`이라 `(float)`로 바꿔 `float` 값과 곱합니다.
- `if (!IsOwner) return;`: 다시 예측하는 것은 내 캐릭터뿐입니다. 다른 사람 캐릭터는 덮인 위치, 곧 서버의 위치를 그대로 보여 줍니다.
- `anticipated.AuthoritativeState.Position`: 방금 도착한 서버의 답에 담긴 위치입니다.
- `anticipated.PreviousAnticipatedState.Position.y`: **PreviousAnticipatedState**는 서버의 답으로 덮이기 직전, 화면에 보이던 상태입니다. 높이는 중력 때문에 이 계산으로 앞당길 수 없어, 덮이기 직전 내 화면의 높이를 그대로 둡니다.
- `anticipated.AnticipateMove(position)`: 덮인 화면을 다시 예측한 위치로 옮깁니다.

클라이언트 창에서 세 가지를 해 봅니다.

1. W를 누르고 있는다. 09-4와 달리 끌려가지 않고 계속 간다.
2. W를 뗀다. 캐릭터가 2미터쯤 뒤로 툭 튀었다가, 0.4초 동안 앞으로 밀려가 원래 멈춘 자리로 돌아온다.
3. D를 1초 누르다가 바로 A로 바꾼다. 캐릭터가 왼쪽으로 4미터쯤 순간이동한 뒤, A를 누르고 있는데도 0.4초 동안 오른쪽으로 밀려간다.

곧게 달릴 때만 맞고, 멈추거나 방향을 바꾸면 틀립니다. W를 뗀 순간을 시간 순서로 보면 이유가 보입니다.

| 시각 | 서버의 답 | 지금 누르는 방향 | 다시 예측한 위치 |
|---|---|---|---|
| 떼기 직전 | 0.4초 전의 위치. 내 화면보다 2미터 뒤 | 앞 | 답 + 2미터 = 내 화면과 같다 |
| 뗀 직후 | 아직 걷고 있는 서버의 위치. 내 화면보다 2미터 뒤 | 없음 | 답 + 0미터 = 2미터 뒤 |
| 뗀 뒤 0.4초 동안 | 서버가 남은 2미터를 걸어오는 위치 | 없음 | 답을 따라 앞으로 밀려간다 |

계산에 넣은 것은 **지금** 누르는 방향입니다. 그런데 서버의 답에 빠져 있는 것은 **지난 0.4초 동안** 누른 방향입니다. 입력이 그대로면 둘이 같아 맞고, 입력을 바꾼 뒤 0.4초 동안은 둘이 달라 틀립니다. 방향을 바꿀 때는 오른쪽으로 가던 답에 왼쪽으로 2미터를 더하므로, 내 화면보다 4미터 왼쪽이 됩니다.

지난 0.4초의 입력을 모두 저장해 두면 바르게 계산할 수 있지만 코드가 길어집니다. Anticipated Network Transform은 더 단순한 방법을 줍니다. 아직 내 입력을 다 받지 못한 서버의 답은 쓰지 않는 것입니다. 확인이 끝나면 `OnReanticipate` 함수를 지웁니다.

### 09-6 오래된 답은 버리기

09-4와 09-5에서 문제가 된 답은 모두 서버가 내 입력을 다 받기 전의 답입니다. 이런 답을 **오래된 답**이라고 합니다. 컴포넌트는 오래된 답이 오면 어떻게 할지를 **StaleDataHandling** 값으로 정합니다. 처음 값은 `Reanticipate`입니다.

| 값 | 오래된 답이 오면 |
|---|---|
| `Reanticipate` | 화면을 서버의 답으로 덮고 `OnReanticipate`를 부른다. 09-4와 09-5가 이 값이었다 |
| `Ignore` | 버리고 내 예측을 그대로 둔다. 서버가 내 마지막 예측까지 처리한 뒤의 답이 오면 그때 받아들인다 |

서버가 내 예측을 어디까지 처리했는지는 컴포넌트가 셉니다. 클라이언트는 매 프레임 번호를 붙여 서버에 보내고, 서버는 받은 번호를 돌려보냅니다. 돌아온 번호보다 뒤에 예측한 것이 남아 있으면 그 사이에 받은 답은 오래된 답입니다.

`Awake`의 마지막에 한 줄을 더해 오래된 답을 버리게 합니다.

```csharp
            anticipated.StaleDataHandling = StaleDataHandling.Ignore;
```

`StaleDataHandling`은 `Unity.Netcode`에 들어 있어 `using`을 더하지 않아도 됩니다. 그리고 `Update` 끝의 `AnticipateMove` 줄에 조건을 붙입니다.

```csharp
            if (position != transform.position)
                anticipated.AnticipateMove(position);
```

가만히 서 있을 때는 위치가 바뀌지 않으므로 예측도 하지 않게 하는 줄입니다. 이 줄이 없으면 서 있는 동안에도 매 프레임 "새 예측"을 하게 됩니다. 그러면 서버는 늘 내 마지막 예측보다 뒤처진 상태라, 오는 답이 모두 오래된 답으로 버려집니다. 서버와 위치가 어긋나도 영영 고쳐지지 않습니다.

클라이언트 창에서 다시 W를 눌렀다 뗍니다.

| 시각 | 클라이언트 화면 | 서버의 답 |
|---|---|---|
| W를 누름 | 바로 출발 | |
| 누르고 있는 동안 | 끌려가지 않고 계속 간다 | 0.4초 뒤처진 답이 계속 오지만 모두 버린다 |
| W를 뗌 | 바로 멈춘다 | 서버는 뗀 입력을 0.2초 뒤에 받아 그만큼 더 가다가 멈춘다 |
| 뗀 뒤 0.4초쯤 | 서버의 답을 받아들인다. 내 예측과 거의 같아 그대로 보인다 | 마지막 예측까지 처리한 답 |

D를 누르다 A로 바꿔 봐도 순간이동하지 않고 바로 방향을 바꿉니다. 방향을 바꾼 뒤의 오래된 답도 모두 버리기 때문입니다.

내 캐릭터는 소유자 권한일 때처럼 바로 반응하고, 위치의 정답은 서버에 있습니다. 남은 문제가 둘 있습니다.

- 내 예측과 서버의 답이 조금 다르면, 멈춘 뒤 0.4초쯤에 그 차이만큼 툭 하고 순간이동한다. 프레임마다 걸린 시간이 두 컴퓨터에서 조금씩 달라 실제로 몇 센티미터씩 어긋난다.
- 호스트 창에서 W를 누르고 클라이언트 창에서 0번 캐릭터를 보면, 걷는 모습이 뚝뚝 끊긴다.

둘째는 Interpolate가 꺼져 있기 때문입니다. 서버는 1초에 30번 위치를 보내는데 화면은 1초에 60번 이상 그립니다. 사이를 채우지 않으면 캐릭터가 한 프레임 멈췄다가 다음 프레임에 두 칸을 건너뛰기를 반복합니다.

### 09-7 OnReanticipate와 Smooth

서버의 답을 받아들인 순간 할 일은 09-5에서 쓴 `OnReanticipate`에 적습니다. 이번에는 다시 예측하지 않고, 덮이기 직전 화면에서 서버의 답까지 천천히 옮겨 보여 줍니다. 이때 쓸 함수가 **`Smooth`**입니다.

| 함수와 값 | 하는 일 |
|---|---|
| `ShouldReanticipate` | 이번 프레임에 서버의 답이 화면을 덮었으면 `true` |
| `Smooth(출발 상태, 도착 상태, 초)` | 출발 상태에서 도착 상태까지 그 시간 동안 조금씩 옮겨 보여 준다 |

`PlayerMovement`에 칸 두 개와 함수 하나를 더합니다.

```csharp
        [SerializeField] float smoothTime = 0.1f;
        [SerializeField] float snapDistance = 2f;
```

```csharp
        public override void OnReanticipate(double lastRoundTripTime)
        {
            if (!anticipated.ShouldReanticipate) return;

            AnticipatedNetworkTransform.TransformState from = anticipated.PreviousAnticipatedState;
            AnticipatedNetworkTransform.TransformState to = anticipated.AuthoritativeState;
            float gap = Vector3.Distance(from.Position, to.Position);
            anticipated.Smooth(from, to, gap > snapDistance ? 0f : smoothTime);
        }
```

#### 코드 해석

- `OnReanticipate(double lastRoundTripTime)`: 09-5와 달리 `if (!IsOwner) return;`이 없어 모든 캐릭터에서 일합니다. 다시 예측하지 않으므로 `lastRoundTripTime`은 쓰지 않습니다.
- `if (!anticipated.ShouldReanticipate) return;`: 한 오브젝트에 이 함수를 가진 컴포넌트가 여럿이면 다른 컴포넌트 때문에 불릴 수도 있습니다. 이 Transform이 덮였을 때만 일합니다.
- `AnticipatedNetworkTransform.TransformState`: 위치 `Position`, 회전 `Rotation`, 크기 `Scale`을 한데 묶은 구조체입니다. 클래스 안에 들어 있어 이름 앞에 클래스 이름을 붙여 씁니다.
- `from`, `to`: 덮이기 직전 화면의 상태에서 서버가 정한 상태로 갑니다.
- `gap > snapDistance ? 0f : smoothTime`: C# 과정 Chapter 05-13의 조건 연산자입니다. 2미터가 넘게 차이 나면 0초, 곧 바로 옮기고, 그보다 가까우면 0.1초에 걸쳐 옮깁니다. 부활처럼 멀리 순간이동할 때 경기장을 가로질러 미끄러져 가지 않게 하는 것입니다.

이 함수는 주인의 화면에서만 불리는 것이 아닙니다. 다른 사람 캐릭터의 사본은 예측을 하지 않으므로 서버의 답이 올 때마다 바로 화면이 덮이고, 그때마다 이 함수가 불립니다. 그래서 한 함수가 두 문제를 함께 고칩니다.

| 누구의 캐릭터 | 언제 불리나 | 보이는 모습 |
|---|---|---|
| 내 캐릭터 | 멈추고 0.4초쯤 뒤, 서버의 답을 받아들일 때 | 몇 센티미터의 차이를 0.1초 동안 메워 툭 튀지 않는다 |
| 다른 사람 캐릭터 | 서버의 답이 올 때마다, 1초에 30번쯤 | 받은 위치 사이를 0.1초씩 이어 그려 끊기지 않는다 |
| 부활한 캐릭터 | 시작 자리로 순간이동한 답이 올 때 | 2미터 넘게 차이 나므로 바로 옮겨진다 |

두 창에서 확인합니다.

1. 클라이언트 창에서 W를 눌렀다 뗀다. 바로 출발하고 바로 멈추며, 멈춘 뒤에도 툭 튀지 않는다.
2. 호스트 창에서 W를 누르고 클라이언트 창에서 0번 캐릭터를 본다. 0.2초쯤 늦지만 끊기지 않고 부드럽게 걷는다.
3. 클라이언트 창에서 스페이스바를 누른다. 누르는 즉시 뛴다.
4. 1번 캐릭터를 호스트 창에서 네 번 때려 쓰러뜨린다. 3초 뒤 두 창 모두에서 시작 자리에 바로 나타난다.

### 09-8 속도를 속이면

09-1의 속도 두 배 줄을 한 번 더 넣어 봅니다. 이번에는 `Update` 안의 위치를 더하는 줄을 아래처럼 바꿉니다.

```csharp
            float speed = IsServer ? moveSpeed : moveSpeed * 2f;
            Vector3 position = transform.position + direction * (speed * Time.deltaTime);
```

1. 클라이언트 창에서 W를 2초 누르고 뗀다. 클라이언트 창에서는 20미터를 달린다.
2. 호스트 창에서는 같은 2초 동안 10미터만 간다.
3. 키를 떼고 0.4초쯤 뒤, 클라이언트 창의 캐릭터가 10미터 뒤 서버의 자리로 바로 옮겨진다.

속인 클라이언트는 자기 화면에서만 빨리 달렸고, 다른 사람에게는 처음부터 평소 속도로 보였습니다. 서버의 답을 받아들이는 순간 서버의 자리로 돌아옵니다. 2미터가 넘게 차이 나므로 미끄러지지 않고 바로 옮겨집니다. 예측은 **보여 주기만** 먼저 하는 것이라 정답은 끝까지 서버에 있습니다. 확인이 끝나면 두 줄을 되돌립니다.

### 09-9 세 가지 이동 방식

| | 소유자 권한 | 서버 권한 | 서버 권한과 예측 |
|---|---|---|---|
| 위치의 정답 | 주인 컴퓨터 | 서버 | 서버 |
| 컴포넌트 | Network Transform, Owner | Anticipated Network Transform | Anticipated Network Transform, Ignore |
| 내 조작의 반응 | 바로 | 왕복 시간만큼 늦다 | 바로 |
| 위치를 속이는 클라이언트 | 막지 못한다 | 막는다 | 막는다. 속인 화면은 서버의 자리로 돌아온다 |
| 서버와 어긋날 때 | 어긋나지 않는다. 주인이 정답이다 | 어긋나지 않는다. 서버가 정답이다 | 멈춘 뒤 서버의 자리로 맞춘다 |
| 코드 | 가장 짧다 | 입력 RPC가 더해진다 | 예측과 맞추기가 더해진다 |

NetArena는 이제 마지막 방식을 씁니다. Chapter 07-7 포트폴리오 표의 이동, 점프 줄은 아래처럼 바뀝니다.

| 정하는 것 | 누가 | 어떻게 맞추나 | 이유 |
|---|---|---|---|
| 이동, 점프 | 서버. 주인은 화면에서 먼저 예측한다 | 입력 RPC, Anticipated Network Transform | 속이는 것을 막으면서 내 조작은 바로 반응해야 한다 (Chapter 09) |

여기서 만든 예측은 단순한 방식입니다. 움직이는 동안에는 내 예측을 믿고, 멈춘 뒤에야 서버와 맞춥니다. 그래서 오래 달리는 동안 서버와 크게 어긋나면 멈출 때 한 번에 끌려옵니다. 09-5에서 본 것처럼 지금 입력만으로는 서버의 답을 바르게 앞당길 수 없습니다. 경쟁이 심한 게임은 보낸 입력을 모두 저장해 두었다가, 서버의 답이 오면 그 시점부터 입력을 다시 계산해 지금 위치를 고칩니다. NGO는 이 다시 계산하는 기능을 만들어 주지 않으므로, 그런 게임은 이 코드를 직접 짜야 합니다.

### 09-10 따라하기 — 예측 이동

1. 09-1의 속도 두 배 줄로 소유자 권한에서는 클라이언트가 속도를 속일 수 있는 것을 확인하고 되돌린다.
2. Multiplayer Tools를 설치하고 `NetworkManager`에 Network Simulator를 붙인다. `Delay100` 에셋을 Custom Preset에 넣고 Packet Delay를 100으로 둔다. 소유자 권한에서 호스트 창의 1번 캐릭터가 늦게 움직이는 것을 본다.
3. `Player` 프리팹의 Network Transform을 Anticipated Network Transform으로 바꾸고, `PlayerMovement`를 09-3의 코드로 바꾼다. `PlayerHealth`의 부활을 서버의 `Teleport`로 바꾸고 `TeleportRpc`를 지운다. 클라이언트 캐릭터가 0.4초쯤 늦게 출발하는 것을 본다.
4. `Update`의 서버 검사를 `if (!IsServer && !IsOwner) return;`으로 바꾸고 `OnJumpPressed`에 `Jump();`를 더한다. 바로 출발했다가 2미터쯤 끌려가는 것을 본다.
5. 09-5의 `OnReanticipate`를 더해 곧게 달릴 때는 맞고, 멈추거나 방향을 바꾸면 튀는 것을 본다. 확인한 뒤 함수를 지운다.
6. `StaleDataHandling`을 `Ignore`로 두고 `AnticipateMove`에 위치 검사를 붙인다. 끌려가지도 튀지도 않는 대신 다른 사람 캐릭터가 끊기는 것을 본다.
7. 09-7의 `OnReanticipate`를 더해 네 가지를 확인한다.
8. 09-8의 속도 두 배 줄로 속인 클라이언트가 서버의 자리로 돌아오는 것을 확인하고 되돌린다.
9. Development Build 칸을 켜서 빌드하고, 빌드와 에디터로 한 번 더 확인한다.

## 연습문제

### 1. 2미터의 계산

Stale Data Handling이 `Reanticipate`인 채로 클라이언트가 W를 누르면, 0.4초쯤 뒤 캐릭터가 2미터쯤 뒤로 끌려갑니다. 2미터가 어디서 나왔는지 계산 과정을 쓰세요.

- 입력: 이동 속도 초당 5미터, 서버의 첫 답이 도착하기까지 0.4초
- 출력: 끌려가는 거리와 계산식
- 조건: 서버의 첫 답에 담긴 위치가 어디인지 함께 쓸 것

<details><summary>정답</summary>

클라이언트는 누르는 즉시 예측으로 출발해 0.4초 동안 5 × 0.4 = 2미터를 갑니다. 0.4초에 도착한 서버의 첫 답은 서버가 아직 내 입력을 받기 전후의 위치라 출발점 근처입니다. 이 답이 화면을 덮으므로 2미터를 끌려갑니다.

</details>

### 2. 앞당겼는데 뒤로 튀는 이유

09-5처럼 서버의 답에 "지금 누르는 방향 × 이동 속도 × 왕복 시간"을 더해 다시 예측했습니다. W를 누르고 달리다 떼자 캐릭터가 2미터쯤 뒤로 튀었습니다. 이유를 쓰세요.

- 입력: 이동 속도 초당 5미터, 왕복 시간 0.4초
- 출력: 뗀 직후 다시 예측한 위치와, 뒤로 튄 이유
- 조건: "지금 누르는 방향"과 "지난 0.4초 동안 누른 방향"을 비교해 설명할 것

<details><summary>정답</summary>

뗀 직후 서버의 답은 아직 걷고 있는 서버의 위치라 내 화면보다 5 × 0.4 = 2미터 뒤입니다. 지금 누르는 방향이 없으므로 더하는 거리는 0이고, 다시 예측한 위치는 2미터 뒤 그대로입니다. 서버의 답에 빠져 있는 것은 지난 0.4초 동안 누른 앞 방향인데, 계산은 지금 누르는 방향만 쓰므로 입력이 바뀐 직후에는 틀립니다.

</details>

### 3. 서 있어도 예측하면

09-6에서 `AnticipateMove` 앞에 붙인 `if (position != transform.position)`을 지우고, 09-8처럼 속도를 두 배로 속인 클라이언트로 W를 2초 눌렀다 뗐습니다. 클라이언트 화면에서 어떻게 보이는지 쓰세요.

- 입력: Stale Data Handling은 `Ignore`
- 출력: 키를 뗀 뒤 클라이언트 캐릭터의 모습과 그 이유
- 조건: "오래된 답"이라는 말을 넣어 설명할 것

<details><summary>정답</summary>

키를 뗀 뒤에도 클라이언트 캐릭터는 20미터 간 자리에 그대로 서 있고 서버의 자리로 돌아오지 않습니다. 서 있는 동안에도 매 프레임 `AnticipateMove`를 불러 새 예측을 하므로, 서버의 답은 늘 내 마지막 예측보다 앞선 시점의 것, 곧 오래된 답이 됩니다. `Ignore`는 오래된 답을 모두 버리므로 서버의 위치를 받아들이는 순간이 오지 않습니다.

</details>

### 4. 끊겨 보이는 상대

`OnReanticipate`를 지우면 내 캐릭터는 잘 움직이는데, 다른 사람 캐릭터가 뚝뚝 끊겨 보입니다. 이유를 쓰세요.

- 입력: 서버는 1초에 30번 위치를 보내고, 화면은 1초에 60번 그린다
- 출력: 끊기는 이유와 `OnReanticipate`가 이를 고치는 방법
- 조건: Interpolate가 어떤 상태인지 함께 쓸 것

<details><summary>정답</summary>

Anticipated Network Transform은 Interpolate를 꺼 두므로 받은 위치 사이를 채우지 않습니다. 위치는 두 프레임에 한 번씩 바뀌어, 한 프레임 멈췄다가 다음 프레임에 두 칸을 건너뛰기를 반복합니다. `OnReanticipate`는 다른 사람 캐릭터에 서버의 답이 올 때마다 불리고, `Smooth`로 직전 화면의 위치에서 새 위치까지 0.1초에 걸쳐 이어 그리므로 끊기지 않습니다.

</details>

### 5. 예측해도 되는 것

다음 중 클라이언트가 서버의 답을 기다리지 않고 먼저 화면에 보여 줘도 되는 것에는 O, 서버의 답을 기다려야 하는 것에는 X를 쓰세요.

1. 내 캐릭터가 걷는 모습
2. 내 캐릭터가 점프하는 모습
3. 상대의 체력이 줄어드는 것
4. 내가 상대를 쓰러뜨려 점수가 오르는 것

<details><summary>정답</summary>

1. O. 서버와 같은 계산으로 먼저 보여 주고, 틀리면 서버의 자리로 맞춘다.
2. O. 걷기와 같다.
3. X. 맞았는지는 서버가 자기가 아는 위치로 판정한다. 먼저 줄였다가 서버가 빗나갔다고 하면 체력이 다시 차오르는 이상한 화면이 된다.
4. X. 점수는 라운드의 승자를 정하는 값이라 서버가 정한 값만 보여 준다.

</details>

---

[<< 이전 문서](./08-relay-session.md) / ...

[상위 문서로 돌아가기](./README.md)

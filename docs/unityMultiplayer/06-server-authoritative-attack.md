# Chapter 06 서버가 판정하는 공격

## 학습 목표

- 클라이언트가 "맞혔다"고 알리는 방식의 문제를 설명하고, 공격을 요청만 하게 바꿀 수 있다.
- 서버에서 쿨다운과 거리를 검사한 뒤 피해를 줄 수 있다.
- 쓰러짐과 부활을 서버가 정하고, 소유자 권한 캐릭터를 `SendTo.Owner` RPC로 부활 자리에 옮길 수 있다.
- 공격 연출을 `SendTo.ClientsAndHost` RPC로 모든 화면에 보여 줄 수 있다.

## 본문

### 06-1 "내가 맞혔다"를 믿으면

공격을 가장 쉽게 만드는 방법은 이렇습니다. 공격한 사람의 컴퓨터가 자기 화면에서 맞았는지 계산하고, 맞았으면 서버에 "2번을 25만큼 때렸다"고 보낸다. 서버는 받은 대로 2번의 체력을 깎는다.

이 방식은 Chapter 01에서 본 치트에 그대로 열려 있습니다. 클라이언트 프로그램을 고친 사람은 경기장 반대편에서 "2번을 1000만큼 때렸다"를 1초에 백 번 보낼 수 있습니다. 서버가 받은 말을 그대로 믿기 때문입니다.

해결 방향은 Chapter 01의 서버 권한입니다. 클라이언트는 **"공격 버튼을 눌렀다"는 요청만** 보내고, 누가 맞았는지, 얼마나 깎이는지, 너무 자주 누르지 않았는지는 **서버가 자기가 아는 정보로** 정합니다.

| | 클라이언트가 판정 | 서버가 판정 |
|---|---|---|
| 클라이언트가 보내는 것 | 맞은 사람, 피해량 | 공격 버튼을 눌렀다 |
| 피해량 | 클라이언트가 정한다 | 서버의 `damage` 값 |
| 거리 | 클라이언트가 계산 | 서버가 아는 위치로 계산 |
| 연타 | 막을 수 없다 | 서버가 쿨다운으로 막는다 |

NetArena는 지금까지 이 원칙을 지켜 왔습니다. 04장의 인사는 서버가 쿨다운을 검사했고, 05장의 체력은 서버만 쓸 수 있습니다. 공격도 같은 모양으로 만듭니다.

### 06-2 공격 입력과 요청

`ArenaControls`의 `Gameplay`에 `Attack` 액션을 더합니다. Action Type은 **Button**, 바인딩은 `Left Button [Mouse]`입니다. 저장한 뒤 `PlayerInputReader`에 04-4의 점프와 똑같은 모양으로 필드와 이벤트, 구독 두 줄과 해제 한 줄, 함수 하나를 더합니다.

```csharp
        [SerializeField] InputActionReference attackAction;

        public event Action AttackPressed;
```

```csharp
            // OnEnable 안
            attackAction.action.Enable();
            attackAction.action.performed += OnAttack;

            // OnDisable 안
            attackAction.action.performed -= OnAttack;
```

```csharp
        void OnAttack(InputAction.CallbackContext context) => AttackPressed?.Invoke();
```

`Player` 프리팹의 **Attack Action**에 `Gameplay/Attack`을 넣습니다. 05장의 시험 키 K는 이제 필요 없으므로 `PlayerHealth`의 `Update`를 통째로 지우고, `using UnityEngine.InputSystem;`도 지웁니다.

### 06-3 서버가 거리로 판정하기

`Player` 폴더에 `PlayerAttack`을 만들어 `Player` 프리팹 루트에 붙입니다. 3D 과정 Chapter 16의 `OverlapSphereNonAlloc`으로 캐릭터 앞의 공 안에 들어온 사람을 찾습니다.

```csharp
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>공격. 주인은 요청만 하고, 서버가 쿨다운과 거리를 검사해 피해를 준다.</summary>
    [RequireComponent(typeof(PlayerInputReader), typeof(PlayerHealth))]
    public sealed class PlayerAttack : NetworkBehaviour
    {
        [SerializeField, Min(1)] int damage = 25;
        [SerializeField, Min(0f)] float reach = 1.2f;
        [SerializeField, Min(0.1f)] float radius = 0.8f;
        [SerializeField, Min(0f)] float cooldown = 0.5f;
        [SerializeField] LayerMask targetLayers = ~0;

        static readonly Collider[] Buffer = new Collider[8];

        PlayerInputReader input;
        PlayerHealth health;
        float nextAttackTime;

        void Awake()
        {
            input = GetComponent<PlayerInputReader>();
            health = GetComponent<PlayerHealth>();
        }

        public override void OnNetworkSpawn()
        {
            if (IsOwner)
                input.AttackPressed += OnAttackPressed;
        }

        public override void OnNetworkDespawn()
        {
            if (IsOwner)
                input.AttackPressed -= OnAttackPressed;
        }

        void OnAttackPressed() => AttackRpc();

        [Rpc(SendTo.Server, InvokePermission = RpcInvokePermission.Owner)]
        void AttackRpc()
        {
            if (Time.time < nextAttackTime) return;
            nextAttackTime = Time.time + cooldown;

            Vector3 center = transform.position + transform.forward * reach;
            int count = Physics.OverlapSphereNonAlloc(center, radius, Buffer, targetLayers);

            for (int i = 0; i < count; i++)
            {
                PlayerHealth target = Buffer[i].GetComponentInParent<PlayerHealth>();
                if (target == null || target == health) continue;

                target.TakeDamage(damage);
            }
        }
    }
}
```

호스트 창과 클라이언트 창을 띄우고 아래 순서로 확인합니다. 0번은 호스트 캐릭터, 1번은 클라이언트 캐릭터입니다.

1. 두 캐릭터를 서로 마주 보게 가까이 세운다.
2. 클라이언트 창에서 1번 캐릭터가 0번 캐릭터를 바라보게 하고 클릭한다.
3. 0번 캐릭터의 체력바가 두 창 모두에서 25 줄어드는지 본다. 클라이언트가 보낸 요청을 서버가 판정했다는 뜻이다.
4. 호스트 창에서 0번 캐릭터가 1번 캐릭터를 바라보게 하고 클릭한다. 1번 캐릭터의 체력바가 두 창 모두에서 25 줄어드는지 본다.
5. 한쪽 창에서 빠르게 연타한다. 체력바가 0.5초에 한 번만 줄어드는지 본다.
6. 두 캐릭터를 멀리 떨어뜨리고 클릭한다. 아무 일도 없는지 본다.

![클라이언트가 한 번 공격한 뒤의 두 창. 왼쪽은 호스트 창, 오른쪽은 클라이언트 창: 1 호스트 창에서 75%로 줄어든 0번 캐릭터 체력바, 2 클라이언트 창에서도 같은 길이, 3 0번 캐릭터를 바라보고 공격한 1번 캐릭터](./img/06-client-attack.png)

#### 코드 해석

- `OnAttackPressed() => AttackRpc()`: 주인은 버튼을 눌렀다는 것만 보냅니다. 인자가 하나도 없습니다. 누구를 때렸는지, 얼마나 아픈지는 보내지 않습니다.
- `InvokePermission = RpcInvokePermission.Owner`: 04-7처럼 이 캐릭터의 주인만 이 캐릭터의 공격을 요청할 수 있습니다. 2번이 1번 캐릭터로 공격하게 만들 수 없습니다.
- `nextAttackTime`: 서버의 사본에서만 쓰는 시각입니다. 클라이언트가 RPC를 아무리 많이 보내도 서버가 0.5초에 한 번만 통과시킵니다.
- `transform.position + transform.forward * reach`: 이 함수는 **서버에서** 실행되므로 `transform`은 서버가 아는 이 캐릭터의 위치와 방향입니다. 소유자 권한이라 주인이 보낸 위치이지만, 판정에 쓰는 것은 서버가 받은 값입니다.
- `OverlapSphereNonAlloc(중심, 반지름, 결과 배열, 레이어)`: 3D 과정 Chapter 16처럼 공 안에 걸친 콜라이더를 찾습니다. 공의 중심이 캐릭터 앞 1.2미터에 있으므로 사거리는 대략 2미터입니다. 이것이 서버가 하는 **거리 검사**입니다.
- `target == health`: 공이 자기 몸에도 걸치므로 자기 자신은 건너뜁니다. 상자처럼 `PlayerHealth`가 없는 것도 건너뜁니다.
- `target.TakeDamage(damage)`: 05장에서 서버만 체력을 쓸 수 있게 했으므로, 이 줄도 서버에서만 효과가 있습니다. 바뀐 체력은 NetworkVariable이 모두에게 보냅니다.

### 06-4 쓰러짐

체력이 0이 되면 캐릭터가 쓰러져야 합니다. "쓰러져 있는가"도 계속 남아 있는 값이고, 늦게 들어온 사람도 알아야 하므로 NetworkVariable로 둡니다. `PlayerHealth`를 아래처럼 바꿉니다.

```csharp
using System;
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Player
{
    /// <summary>체력과 쓰러짐. 값은 서버가 정하고 모든 컴퓨터에 맞춰진다.</summary>
    public sealed class PlayerHealth : NetworkBehaviour
    {
        [SerializeField, Min(1)] int maxHealth = 100;

        NetworkVariable<int> health = new NetworkVariable<int>();
        NetworkVariable<bool> isDead = new NetworkVariable<bool>();

        Renderer[] renderers;
        Canvas[] canvases;
        Collider body;

        public int Current => health.Value;
        public int Max => maxHealth;
        public bool IsDead => isDead.Value;

        /// <summary>체력이 바뀌었다. 지금 체력, 최대 체력.</summary>
        public event Action<int, int> Changed;

        void Awake()
        {
            renderers = GetComponentsInChildren<Renderer>();
            canvases = GetComponentsInChildren<Canvas>();
            body = GetComponent<Collider>();
        }

        public override void OnNetworkSpawn()
        {
            if (IsServer)
                health.Value = maxHealth;

            health.OnValueChanged += OnHealthChanged;
            isDead.OnValueChanged += OnDeadChanged;
            Changed?.Invoke(health.Value, maxHealth);
            SetVisible(!isDead.Value);
        }

        public override void OnNetworkDespawn()
        {
            health.OnValueChanged -= OnHealthChanged;
            isDead.OnValueChanged -= OnDeadChanged;
        }

        void OnHealthChanged(int previous, int current) => Changed?.Invoke(current, maxHealth);

        void OnDeadChanged(bool previous, bool current) => SetVisible(!current);

        void SetVisible(bool visible)
        {
            foreach (Renderer part in renderers)
                part.enabled = visible;
            foreach (Canvas canvas in canvases)
                canvas.enabled = visible;
            body.enabled = visible;
        }

        public void TakeDamage(int amount)
        {
            if (!IsServer || isDead.Value) return;

            health.Value = Mathf.Max(health.Value - amount, 0);
            if (health.Value == 0)
                isDead.Value = true;
        }
    }
}
```

쓰러진 캐릭터는 걷거나 공격하면 안 됩니다. `PlayerMovement`의 `Awake`에서 `PlayerHealth`를 가져오고, `Update` 첫 줄을 바꿉니다.

```csharp
        PlayerHealth health;

        void Awake()
        {
            input = GetComponent<PlayerInputReader>();
            health = GetComponent<PlayerHealth>();
        }
```

```csharp
        void Update()
        {
            if (!IsOwner || health.IsDead) return;
```

`PlayerAttack`의 `AttackRpc` 첫 줄도 쓰러진 사람의 요청을 버리게 바꿉니다.

```csharp
            if (health.IsDead || Time.time < nextAttackTime) return;
```

아직 부활이 없으니 아래 순서로 확인합니다.

1. 호스트 창에서 0번 캐릭터가 1번 캐릭터를 바라보게 하고, 0.5초 간격을 두고 네 번 클릭한다. 체력이 100에서 0이 된다.
2. 1번 캐릭터가 두 창 모두에서 사라지고 체력바도 함께 사라지는지 본다.
3. 클라이언트 창에서 WASD와 클릭을 눌러 본다. 쓰러진 캐릭터가 움직이지 않고, 호스트의 체력도 줄지 않는다.
4. 호스트 창에서 1번 캐릭터가 서 있던 자리를 향해 다시 클릭한다. 콜라이더가 꺼져 있어 아무 일도 없다.

#### 코드 해석

- `NetworkVariable<bool> isDead`: 쓰러짐도 서버가 정하는 값입니다. 쓰기 권한은 처음 값 `Server` 그대로입니다.
- `GetComponentsInChildren<Renderer>()`: 캡슐, `Nose`, 말풍선 글자처럼 그림을 그리는 부품을 모두 모읍니다. 체력바 Canvas는 Renderer가 아니므로 따로 모읍니다.
- `body.enabled = visible`: 쓰러진 캐릭터의 콜라이더를 끕니다. 서버의 `OverlapSphereNonAlloc`에 걸리지 않아 쓰러진 뒤에 또 맞지 않습니다.
- `SetVisible(!isDead.Value)`를 `OnNetworkSpawn`에서도 부릅니다. 05-6처럼, 누군가 쓰러져 있는 동안 들어온 사람에게도 그 캐릭터가 보이지 않아야 하기 때문입니다.
- 걷기 검사는 주인 컴퓨터에서, 공격 검사는 서버에서 합니다. 걷기는 주인이 위치를 정하고, 공격은 서버가 정하기 때문입니다.

### 06-5 부활

쓰러지고 3초 뒤 체력을 채워 시작 자리에 다시 세웁니다. 기다리는 일은 2D 과정 Chapter 20의 코루틴으로 합니다. 체력을 채우는 일은 서버가 할 수 있지만, **위치**는 문제입니다. 03-6에서 플레이어 이동을 소유자 권한으로 두었으므로 서버가 `transform.position`을 바꿔도 주인의 위치가 덮어씁니다. 그래서 서버는 주인에게 "여기로 옮겨라"라고 부탁합니다. 주인에게만 보내는 RPC가 `SendTo.Owner`입니다.

`PlayerHealth`에 아래를 더합니다. `using`과 필드, `Awake`, `TakeDamage`는 바뀐 줄만 보입니다.

```csharp
using System.Collections;
using Unity.Netcode.Components;
```

```csharp
        [SerializeField, Min(0f)] float respawnDelay = 3f;

        NetworkTransform networkTransform;
```

```csharp
        void Awake()
        {
            networkTransform = GetComponent<NetworkTransform>();
            renderers = GetComponentsInChildren<Renderer>();
            canvases = GetComponentsInChildren<Canvas>();
            body = GetComponent<Collider>();
        }
```

```csharp
        public void TakeDamage(int amount)
        {
            if (!IsServer || isDead.Value) return;

            health.Value = Mathf.Max(health.Value - amount, 0);
            if (health.Value == 0)
            {
                isDead.Value = true;
                StartCoroutine(RespawnAfterDelay());
            }
        }

        IEnumerator RespawnAfterDelay()
        {
            yield return new WaitForSeconds(respawnDelay);
            Respawn();
        }

        public void Respawn()
        {
            if (!IsServer) return;

            StopAllCoroutines();
            health.Value = maxHealth;
            isDead.Value = false;
            TeleportRpc(PlayerMovement.SpawnPosition(OwnerClientId));
        }

        [Rpc(SendTo.Owner, InvokePermission = RpcInvokePermission.Server)]
        void TeleportRpc(Vector3 position)
        {
            networkTransform.Teleport(position, Quaternion.identity, transform.localScale);
        }
```

두 창으로 서로 네 번 때려 봅니다. 맞은 캐릭터가 사라지고, 3초 뒤 자기 시작 자리에 체력이 가득 찬 채 나타납니다.

![호스트 창에서 본 쓰러짐과 부활. 왼쪽은 쓰러진 직후, 오른쪽은 3초 뒤: 1 체력이 0이 되어 사라진 1번 클라이언트 캐릭터 자리, 2 시작 자리에 다시 나타난 캐릭터와 가득 찬 체력바, 3 공격한 호스트 캐릭터](./img/06-respawn.png)

클라이언트 창에서도 아래 순서로 확인합니다.

1. 시작 자리에서 조금 떨어진 곳으로 1번 캐릭터를 옮긴 뒤, 호스트 창에서 네 번 때려 쓰러뜨린다.
2. 3초 뒤 클라이언트 창에서 1번 캐릭터가 자기 시작 자리에 체력이 가득 찬 채 나타나는지 본다.
3. 호스트 창에서도 같은 순간 1번 캐릭터가 그 시작 자리에 바로 나타나는지 본다. 경기장을 가로질러 미끄러져 오지 않는다. `Teleport`를 썼기 때문이다.

#### 코드 해석

- `StartCoroutine(RespawnAfterDelay())`: 서버에서만 불리는 `TakeDamage` 안에서 시작하므로 기다리는 일도 서버만 합니다. 부활 시각은 서버가 정합니다.
- `Respawn`은 `public`입니다. Chapter 07에서 경기를 새로 시작할 때 모두를 한꺼번에 부활시키는 데 씁니다. 그때를 위해 `StopAllCoroutines()`로 아직 돌고 있던 부활 대기를 멈추고, 두 번 부활하지 않게 합니다.
- `TeleportRpc(...)`: 서버가 부르면 이 캐릭터의 주인 컴퓨터에서 실행됩니다. 주인이 호스트 자신이면 그 자리에서 실행됩니다. `InvokePermission = RpcInvokePermission.Server`로 서버만 부를 수 있게 해, 클라이언트가 마음대로 순간이동 부탁을 만들지 못하게 합니다.
- `networkTransform.Teleport(위치, 회전, 크기)`: 권한을 가진 쪽에서만 부를 수 있는 함수입니다. 주인 컴퓨터는 권한이 있으므로 부를 수 있습니다. 그냥 `transform.position`을 바꾸면 다른 화면에서 캐릭터가 경기장을 가로질러 미끄러져 가는데, `Teleport`는 "중간을 채우지 말고 바로 옮겨라"라고 함께 알려 줍니다. 세 칸 모두 넣어야 하므로 크기는 지금 크기를 그대로 넣습니다.
- `using Unity.Netcode.Components;`: `NetworkTransform`이 들어 있는 이름입니다.

### 06-6 휘두르기 연출

지금은 공격해도 맞은 사람 체력바만 줄어 무엇이 일어났는지 알기 어렵습니다. 공격할 때 판정 공 자리에 반투명한 공을 잠깐 보여 줍니다. 판정은 서버가 했으니, 서버가 모두에게 "여기서 휘둘렀다"고 알리면 됩니다.

1. **3D Object > Sphere**를 만들어 `SwingEffect`로 짓고, Scale을 (1.6, 1.6, 1.6)으로 둔다. 판정 공의 반지름 0.8에 맞춘 지름이다.
2. **Sphere Collider를 지운다.** 연출이 판정에 걸리면 안 된다.
3. 흰 머티리얼 `M_Swing`을 만들어 입힌다. 3D 과정 Chapter 25의 유리 머티리얼처럼 **Surface Type** 칸을 `Opaque`에서 `Transparent`로 바꾸고, 새로 생긴 **Blending Mode**는 `Alpha`로 둔다. Base Map 색의 A 값을 80쯤으로 낮추면 뒤가 비치는 반투명 공이 된다.
4. `_NetArena/Prefabs`로 끌어 프리팹을 만들고 씬에서 지운다. **Network Object는 붙이지 않는다.**

`PlayerAttack`에 칸 하나와 RPC 하나를 더하고, `AttackRpc` 끝에서 부릅니다.

```csharp
        [SerializeField] GameObject swingEffectPrefab;
```

```csharp
            for (int i = 0; i < count; i++)
            {
                PlayerHealth target = Buffer[i].GetComponentInParent<PlayerHealth>();
                if (target == null || target == health) continue;

                target.TakeDamage(damage);
            }

            PlaySwingRpc(center);
        }

        [Rpc(SendTo.ClientsAndHost, InvokePermission = RpcInvokePermission.Server)]
        void PlaySwingRpc(Vector3 center)
        {
            GameObject effect = Instantiate(swingEffectPrefab, center, Quaternion.identity);
            Destroy(effect, 0.15f);
        }
```

**Swing Effect Prefab** 칸에 프리팹을 넣고 아래 순서로 확인합니다.

1. 클라이언트 창에서 클릭한다.
2. 반투명한 공이 두 창 모두에서 같은 자리에 잠깐 번쩍이는지 본다.
3. 호스트 창에서 클릭해 같은 결과가 나오는지 본다.

#### 코드 해석

- `PlaySwingRpc(center)`: 판정에 쓴 바로 그 중심을 보냅니다. 각 화면이 위치를 다시 계산하지 않으므로, 서버가 판정한 자리와 연출 자리가 어긋나지 않습니다.
- `Instantiate`만 하고 `Spawn`하지 않습니다. 03-2와 달리 이 공은 각 컴퓨터가 자기 화면에 그리는 장식이라, 모두가 같은 번호로 가질 필요가 없습니다. 0.15초 뒤 각자 지웁니다.
- 쿨다운에 걸려 판정하지 않은 요청은 `AttackRpc` 앞에서 이미 돌아갔으므로 연출도 나오지 않습니다. 화면에 보이는 공격과 서버의 판정이 늘 짝을 이룹니다.

### 06-7 늦게 보이는 상대

서로 움직이며 싸워 보면 가끔 "분명 앞에 있었는데 안 맞았다"는 느낌이 듭니다. Chapter 01에서 본 **지연** 때문입니다. 클릭한 순간 요청이 서버로 가는 데 시간이 걸리고, 서버가 아는 상대의 위치도 상대 컴퓨터에서 조금 전에 보낸 값입니다. 내 화면, 서버, 상대 화면이 보는 순간이 조금씩 다릅니다.

같은 PC에서 시험할 때는 지연이 거의 없어 잘 느껴지지 않습니다. 같은 공유기의 다른 PC와 접속하면 조금 더 보이고, 인터넷 너머의 접속이라면 훨씬 잘 보입니다. 큰 게임은 서버가 "그 사람이 클릭한 순간에 상대가 어디 있었는지"를 거꾸로 계산해 판정하기도 합니다. 이 과정에서는 판정 공을 조금 넉넉하게 두는 것으로 대신합니다.

### 06-8 따라하기 — 서버가 판정하는 대전

1. `Attack` 액션과 `PlayerInputReader`의 공격 이벤트를 더하고, `PlayerHealth`의 시험 키를 지운다.
2. `PlayerAttack`을 붙인다. 클라이언트 창과 호스트 창에서 번갈아 가까운 상대를 클릭해, 체력바가 두 창 모두에서 25씩, 0.5초에 한 번만 줄고 멀리서는 줄지 않는지 확인한다.
3. `isDead`와 `SetVisible`을 넣는다. 네 번 맞은 캐릭터가 두 창 모두에서 사라지고, 그 주인이 움직이거나 공격하지 못하며, 서 있던 자리를 때려도 아무 일 없는지 확인한다.
4. 부활 코루틴과 `TeleportRpc`를 넣는다. 3초 뒤 클라이언트 캐릭터가 두 창 모두에서 시작 자리에 체력이 가득 찬 채 바로 나타나는지 확인한다.
5. `SwingEffect` 프리팹과 `PlaySwingRpc`를 넣는다. 클라이언트가 공격해도, 호스트가 공격해도 두 창 모두에 같은 자리에서 연출이 보이는지 확인한다.
6. 한 명이 쓰러져 있는 동안 세 번째 플레이어를 들여보내, 그 캐릭터가 보이지 않는지 확인한다.

## 연습문제

### 1. 위험한 공격 RPC

아래 공격 RPC가 위험한 이유 두 가지를 쓰세요.

- 입력: `[Rpc(SendTo.Server)] void HitRpc(ulong targetClientId, int amount)` — 서버는 받은 대로 그 사람의 체력을 `amount`만큼 깎는다
- 출력: 고친 클라이언트가 할 수 있는 나쁜 일 두 가지
- 조건: 없음

<details><summary>정답</summary>

거리를 검사하지 않으므로 경기장 어디서든 아무나 때릴 수 있습니다. 피해량을 클라이언트가 정하므로 1000을 보내 한 번에 쓰러뜨릴 수 있습니다. 쿨다운도 없어 연타를 막지 못합니다.

</details>

### 2. 서버에서 위치 직접 옮기기

부활할 때 `TeleportRpc` 대신 서버에서 `transform.position = 시작 자리;`를 적으면 어떻게 되는지 쓰세요.

- 입력: Network Transform의 Authority Mode는 `Owner`
- 출력: 주인 화면과 다른 화면에서 보이는 결과
- 조건: 없음

<details><summary>정답</summary>

서버의 사본만 잠깐 옮겨졌다가 주인이 보낸 위치로 곧 되돌아갑니다. 주인 화면에서 캐릭터는 쓰러진 자리에 그대로 있습니다. 소유자 권한에서는 위치를 주인에게 부탁해야 합니다.

</details>

### 3. 무기별 공격력 두기

공격력이 다른 무기를 들게 하려고 합니다. 무기 공격력 값을 어디에 두고 누가 정해야 하는지 쓰세요.

- 입력: 무기는 25, 40 두 가지
- 출력: 값을 담을 곳, 쓰기 권한, `AttackRpc`에서 쓰는 방법
- 조건: 클라이언트가 공격력을 바꾸는 치트를 막을 것

<details><summary>정답</summary>

`PlayerAttack`에 `NetworkVariable<int>` 무기 공격력을 두고 쓰기 권한은 `Server`로 둡니다. 무기를 바꾸는 것도 서버에 요청해 서버가 값을 바꾸고, `AttackRpc`는 인자 없이 그 값으로 `TakeDamage`를 부릅니다.

</details>

---

[<< 이전 문서](./05-network-variable.md) / [다음 문서 >>](./07-multiplayer-minigame.md)

[상위 문서로 돌아가기](./README.md)

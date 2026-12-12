# Chapter 05 NetworkVariable로 체력 동기화

## 학습 목표

- RPC로 값을 알릴 때 생기는 문제를 설명하고, `NetworkVariable<int>`로 체력을 모든 컴퓨터에 맞출 수 있다.
- NetworkVariable의 쓰기 권한을 설명하고, 체력을 서버만 바꾸게 둘 수 있다.
- `OnValueChanged`로 값이 바뀔 때 머리 위 체력바를 갱신할 수 있다.
- 늦게 들어온 플레이어도 지금 체력을 바로 보게 만들 수 있다.

## 본문

### 05-1 체력을 RPC로 보내면

캐릭터가 맞을 때마다 서버가 `[Rpc(SendTo.ClientsAndHost)] SetHealthRpc(80)`으로 모두에게 알린다고 해 봅시다. 접속해 있는 사람끼리는 잘 맞습니다. 그런데 몇 가지가 어긋납니다.

- 체력이 80이 된 **뒤에** 들어온 사람은 그 RPC를 받지 못했다. 그 사람 화면에서는 체력이 100이다.
- 같은 프레임에 두 번 맞아 RPC를 두 번 보냈는데, 받는 쪽에는 마지막 값만 의미가 있다. 앞의 하나는 헛되이 보낸 셈이다.
- 서버가 지금 체력을 따로 변수에 들고 있고, 그 변수와 보낸 RPC가 서로 다른 값이 되지 않게 늘 조심해야 한다.

RPC는 "지금 일어난 일"을 알리는 데 맞습니다. 체력처럼 **계속 남아 있는 값**은 다른 방식이 필요합니다. 생각은 이렇습니다. 값 하나를 서버가 들고 있고, 그 값이 바뀌면 자동으로 모두에게 보내고, 새로 들어온 사람에게는 지금 값을 먼저 보낸다. 이렇게 동작하는 변수가 **NetworkVariable**입니다.

| | RPC | NetworkVariable |
|---|---|---|
| 보내는 것 | 일어난 일 한 번 | 지금 값 |
| 늦게 들어온 사람 | 받지 못한다 | 지금 값을 받는다 |
| 쓰는 곳 | 인사, 공격 연출, 효과음 | 체력, 점수, 남은 시간 |

### 05-2 NetworkVariable 만들기

`Player` 폴더에 `PlayerHealth`를 만들어 `Player` 프리팹 루트에 붙입니다. 맞는 기능은 Chapter 06에서 만들고, 지금은 호스트에서 K를 누르면 모두가 10씩 깎이는 시험 키로 확인합니다.

```csharp
using Unity.Netcode;
using UnityEngine;
using UnityEngine.InputSystem;

namespace NetArena.Player
{
    /// <summary>체력. 값은 서버가 정하고 모든 컴퓨터에 맞춰진다.</summary>
    public sealed class PlayerHealth : NetworkBehaviour
    {
        [SerializeField, Min(1)] int maxHealth = 100;

        NetworkVariable<int> health = new NetworkVariable<int>();

        public override void OnNetworkSpawn()
        {
            if (IsServer)
                health.Value = maxHealth;
        }

        public void TakeDamage(int amount)
        {
            if (!IsServer) return;

            health.Value = Mathf.Max(health.Value - amount, 0);
        }

        void Update()
        {
            // 시험용: 호스트에서 K를 누르면 모두 10씩 깎인다.
            if (IsServer && Keyboard.current.kKey.wasPressedThisFrame)
                TakeDamage(10);

            // 시험용: L을 누르면 이 컴퓨터가 아는 체력을 찍는다.
            if (Keyboard.current.lKey.wasPressedThisFrame)
                Debug.Log($"Player {OwnerClientId} 체력 {health.Value}");
        }
    }
}
```

에디터를 클라이언트로, 다른 창을 호스트로 접속합니다. 호스트 창에서 K를 두 번 누른 뒤, 에디터에서 L을 누릅니다.

**예상 출력**

```text
Player 0 체력 80
Player 1 체력 80
```

클라이언트 에디터는 K를 누르지 않았는데도 두 캐릭터의 체력이 80입니다. 서버가 바꾼 값이 클라이언트에 와 있습니다. 두 줄의 순서는 바뀔 수 있습니다.

#### 코드 해석

- `NetworkVariable<int>`: C# 과정 Chapter 18의 제네릭입니다. `<>` 안에 담을 값의 자료형을 적습니다. `int`, `float`, `bool`, `Vector3`, `enum`처럼 04-3에서 RPC로 보낼 수 있던 값이 대부분 들어갑니다. `string`은 넣지 않습니다.
- `= new NetworkVariable<int>()`: 선언하는 줄에서 바로 만들어야 합니다. NGO는 NetworkBehaviour가 네트워크에 등장하기 전에 이 변수들을 찾아 번호를 붙여 두기 때문입니다. `OnNetworkSpawn` 안에서 만들면 너무 늦습니다.
- `health.Value`: 담긴 값을 읽고 쓰는 곳입니다. `health`는 상자이고, 값은 `Value`에 들어 있습니다. `health = 80`이 아니라 `health.Value = 80`으로 씁니다.
- `if (IsServer) health.Value = maxHealth`: 처음 값은 서버가 정합니다. 서버가 바꾼 값은 그 자리에서 바로 가지 않고, 정해진 짧은 간격마다 모아서 모두에게 보내집니다. 이 간격을 **틱**이라 하고, 기본은 1초에 30번입니다.
- `TakeDamage` 첫 줄의 `if (!IsServer) return;`: 체력을 깎는 일은 서버에서만 합니다. 이유는 05-3에서 봅니다.
- 값이 바뀌지 않았으면 보내지 않습니다. `health.Value = 80`을 이미 80일 때 다시 적어도 네트워크로는 아무것도 가지 않습니다.

### 05-3 쓰기 권한

클라이언트가 자기 체력을 직접 고치면 어떻게 될까요? `Update`에 시험 줄을 하나 더 넣습니다.

```csharp
            // 시험용: 주인이 H를 누르면 체력을 999로 바꿔 본다.
            if (IsOwner && Keyboard.current.hKey.wasPressedThisFrame)
                health.Value = 999;
```

클라이언트 창에서 H를 누르면 체력은 바뀌지 않고 Console에 오류가 찍힙니다.

**예상 출력**

```text
|Client-1|Player(Clone)|health| Write permissions (Server) for this client instance is not allowed!
```

NetworkVariable에는 **쓰기 권한**이 있고, 처음 값은 `Server`입니다. 서버만 `Value`를 바꿀 수 있고, 다른 컴퓨터가 바꾸려 하면 이 오류를 찍고 무시합니다. 호스트 창에서 H를 누르면 999가 됩니다. 호스트는 서버이기 때문입니다.

권한은 만들 때 정합니다. 쓰기 권한을 주인에게 주는 모양은 이렇습니다.

```csharp
        NetworkVariable<int> health = new NetworkVariable<int>(
            0,
            NetworkVariableReadPermission.Everyone,
            NetworkVariableWritePermission.Owner);
```

| 칸 | 값 | 뜻 |
|---|---|---|
| 첫째 | `0` | 처음 값 |
| 둘째, 읽기 권한 | `Everyone` | 모두가 값을 받는다. 처음 값 |
| | `Owner` | 주인과 서버만 받는다. 남에게 보이면 안 되는 값 |
| 셋째, 쓰기 권한 | `Server` | 서버만 바꾼다. 처음 값 |
| | `Owner` | 주인만 바꾼다 |

이렇게 바꾸고 클라이언트에서 H를 누르면 체력이 999가 되고 모두에게 퍼집니다. 이때 호스트 Console에는 클라이언트 캐릭터의 처음 값을 정하는 줄과 K 시험에서도 쓰기 오류가 찍힙니다. 쓰기 권한이 주인에게 가면 서버도 그 값을 바꿀 수 없기 때문입니다. 이것이 Chapter 01에서 본 치트입니다. 체력은 **서버가 판정하는 값**이므로 쓰기 권한을 `Server`로 둡니다. 확인했으면 선언을 `new NetworkVariable<int>()`로 되돌리고 H 시험 줄도 지웁니다.

주인 쓰기 권한은 "내 캐릭터 모자 색"처럼 치트가 되어도 게임에 문제가 없는 값에 씁니다.

### 05-4 OnValueChanged

L을 눌러 물어보는 방식은 불편합니다. 체력바를 매 프레임 `health.Value`로 다시 그릴 수도 있지만, 값이 바뀔 때만 알려 주면 더 좋습니다. NetworkVariable의 **OnValueChanged**는 값이 바뀔 때마다 불리는 자리입니다. 바뀌기 전 값과 바뀐 뒤 값을 함께 넘겨줍니다.

`PlayerHealth`를 아래처럼 바꿉니다. L 시험 줄은 지웁니다.

```csharp
using System;
using Unity.Netcode;
using UnityEngine;
using UnityEngine.InputSystem;

namespace NetArena.Player
{
    /// <summary>체력. 값은 서버가 정하고 모든 컴퓨터에 맞춰진다.</summary>
    public sealed class PlayerHealth : NetworkBehaviour
    {
        [SerializeField, Min(1)] int maxHealth = 100;

        NetworkVariable<int> health = new NetworkVariable<int>();

        public int Current => health.Value;
        public int Max => maxHealth;

        /// <summary>체력이 바뀌었다. 지금 체력, 최대 체력.</summary>
        public event Action<int, int> Changed;

        public override void OnNetworkSpawn()
        {
            if (IsServer)
                health.Value = maxHealth;

            health.OnValueChanged += OnHealthChanged;
        }

        public override void OnNetworkDespawn()
        {
            health.OnValueChanged -= OnHealthChanged;
        }

        void OnHealthChanged(int previous, int current)
        {
            Debug.Log($"Player {OwnerClientId} 체력 {previous} -> {current}");
            Changed?.Invoke(current, maxHealth);
        }

        public void TakeDamage(int amount)
        {
            if (!IsServer) return;

            health.Value = Mathf.Max(health.Value - amount, 0);
        }

        void Update()
        {
            // 시험용: 호스트에서 K를 누르면 모두 10씩 깎인다.
            if (IsServer && Keyboard.current.kKey.wasPressedThisFrame)
                TakeDamage(10);
        }
    }
}
```

호스트에서 K를 한 번 누르면 두 창의 Console에 똑같이 찍힙니다.

**예상 출력**

```text
Player 0 체력 100 -> 90
Player 1 체력 100 -> 90
```

#### 코드 해석

- `health.OnValueChanged += OnHealthChanged`: 값이 바뀔 때 부를 함수를 등록합니다. 함수는 `(이전 값, 새 값)` 두 인자를 받습니다. 클라이언트에서는 서버가 보낸 새 값이 도착했을 때, 서버에서는 `Value`를 바꾸는 그 줄에서 바로 불립니다.
- `OnNetworkSpawn`에서 등록하고 `OnNetworkDespawn`에서 풉니다. 네트워크에서 사라진 캐릭터는 더 이상 값을 받지 않습니다.
- 서버의 `health.Value = maxHealth`는 등록보다 **먼저** 있습니다. 처음 값을 정하는 일까지 "바뀌었다"고 알리지 않으려고 이 순서로 둡니다.
- `event Action<int, int> Changed`: `PlayerHealth`가 자기 바깥에 알리는 이벤트입니다. 체력바는 NetworkVariable을 직접 보지 않고 이것만 구독합니다. 2D 과정 Chapter 19의 `Health.Changed`와 같은 모양입니다.
- `Current`, `Max`: 바깥에서 지금 체력을 읽을 때 씁니다. `health` 상자 자체는 바깥에 내놓지 않아, 다른 스크립트가 실수로 `Value`를 쓰지 못하게 합니다.

### 05-5 머리 위 체력바

3D 과정 Chapter 22의 World Space Canvas로 캐릭터 머리 위에 체력바를 띄웁니다.

1. `Player` 프리팹을 열고 자식으로 **UI > Canvas**를 만들어 `HealthBarCanvas`로 짓는다. Render Mode `World Space`, Width 100, Height 12, Scale (0.01, 0.01, 0.01), Position (0, 1.3, 0).
2. 아래에 검은 `Background` Image와 빨간 `Fill` Image를 둔다. 둘 다 앵커를 늘림으로 둔다. Fill의 **Source Image**에 기본 그림 `UISprite`를 고른 뒤 Image Type을 `Filled`, Fill Method를 `Horizontal`로 둔다. Source Image가 비어 있으면 Image Type 칸이 보이지 않는다.
3. `HealthBarCanvas`에 04-5의 `Billboard`를 붙인다.

`UI` 폴더에 `HealthBar`를 만들어 `HealthBarCanvas`에 붙이고, **Health**에 프리팹 루트의 `PlayerHealth`, **Fill**에 `Fill` Image를 넣습니다.

```csharp
using NetArena.Player;
using UnityEngine;
using UnityEngine.UI;

namespace NetArena.UI
{
    /// <summary>머리 위 체력바. 체력이 바뀔 때마다 채운다.</summary>
    public sealed class HealthBar : MonoBehaviour
    {
        [SerializeField] PlayerHealth health;
        [SerializeField] Image fill;

        void OnEnable() => health.Changed += OnChanged;
        void OnDisable() => health.Changed -= OnChanged;

        void OnChanged(int current, int max)
        {
            fill.fillAmount = (float)current / max;
        }
    }
}
```

호스트에서 K를 누를 때마다 두 창의 체력바가 함께 줄어듭니다.

![두 창의 머리 위 체력바. 왼쪽은 호스트 창, 오른쪽은 클라이언트 창: 1 호스트 창의 두 캐릭터 체력바가 70%, 2 클라이언트 창도 같은 길이, 3 체력바 위에 뜬 인사 말풍선](./img/05-health-bars.png)

#### 코드 해석

- `HealthBar`는 `MonoBehaviour`입니다. 네트워크 정보를 직접 읽지 않고 `PlayerHealth`의 이벤트만 받기 때문입니다. 네트워크 일은 `PlayerHealth`에, 화면 일은 `HealthBar`에 나눠 둡니다.
- `OnEnable`에서 구독합니다. 캐릭터가 만들어지는 순간 켜지므로, `PlayerHealth`의 `OnNetworkSpawn`보다 먼저 구독이 끝나 있습니다. 이 순서는 05-6에서 중요해집니다.
- `(float)current / max`: 3D 과정 Chapter 22와 같이 정수 나눗셈을 피합니다.

### 05-6 늦게 들어온 플레이어

Multiplayer Play Mode에서 추가 에디터를 둘로 늘립니다. 02-7의 Play Mode Scenarios 창에서 **Additional Editor Instances**의 **+**를 한 번 더 누르면 됩니다.

1. 본래 에디터에서 Host, `Player 2`에서 Client를 누른다.
2. 호스트에서 K를 세 번 눌러 둘 다 70이 되게 한다.
3. 이제 `Player 3`에서 Client를 누른다.

새로 들어온 `Player 3` 창에서 0번과 1번 캐릭터의 체력바가 **가득 차** 보입니다. 값이 틀린 것은 아닙니다. 새 클라이언트에도 지금 값 70이 왔습니다. 문제는 그 값이 `OnValueChanged`로 오지 않았다는 것입니다.

NGO는 캐릭터를 새 클라이언트에 만들어 줄 때, NetworkVariable에 **지금 값을 먼저 채운 다음** `OnNetworkSpawn`을 부릅니다. 이것은 "바뀐" 것이 아니라 처음부터 그 값으로 생긴 것이므로 `OnValueChanged`가 불리지 않습니다. 그래서 체력바가 한 번도 갱신되지 않아 처음 모습 그대로 가득 차 있습니다.

`OnNetworkSpawn` 끝에 한 줄을 넣어, 등장한 순간의 값으로 한 번 알립니다.

```csharp
        public override void OnNetworkSpawn()
        {
            if (IsServer)
                health.Value = maxHealth;

            health.OnValueChanged += OnHealthChanged;
            Changed?.Invoke(health.Value, maxHealth);
        }
```

다시 같은 순서로 시험하면 `Player 3` 창에서도 70% 체력바가 보입니다. 05-5에서 `HealthBar`가 `OnEnable`에서 미리 구독해 두었기 때문에 이 한 번의 알림을 받을 수 있습니다.

NetworkVariable로 화면을 그릴 때는 이 두 가지를 늘 함께 둡니다.

| 언제 | 할 일 |
|---|---|
| `OnNetworkSpawn` | 지금 값으로 화면을 한 번 그린다 |
| `OnValueChanged` | 바뀔 때마다 다시 그린다 |

### 05-7 따라하기 — 모두에게 보이는 체력

1. `PlayerHealth`를 만들어 K로 깎고 L로 두 창의 값이 같은지 확인한다.
2. H 시험 줄로 클라이언트에서 쓰기 오류가 나는지 보고, 쓰기 권한을 `Owner`로 바꿔 치트가 되는 것을 본 뒤 되돌린다.
3. `OnValueChanged`와 `Changed` 이벤트를 넣고 두 창의 Console 로그를 비교한다.
4. `HealthBarCanvas`와 `HealthBar`를 만들어 체력바가 함께 줄어드는지 본다.
5. 세 번째 플레이어를 늦게 들여보내 체력바가 맞게 보이는지 확인한다.

실제로 공격해서 체력을 깎고, 쓰러지고 부활하는 일은 Chapter 06에서 만듭니다.

## 연습문제

### 1. 클라이언트에서 TakeDamage 호출

`PlayerHealth`의 `TakeDamage`에서 `if (!IsServer) return;`을 지우고 클라이언트에서 `TakeDamage(10)`을 부르면 어떻게 되는지 쓰세요.

- 입력: 체력의 쓰기 권한은 처음 값 그대로
- 출력: 체력이 바뀌는지와 Console에 찍히는 것
- 조건: 없음

<details><summary>정답</summary>

클라이언트는 쓰기 권한이 없어 `health.Value`를 바꾸지 못합니다. 체력은 그대로이고 `Write permissions (Server) ... is not allowed!` 오류가 찍힙니다. `if (!IsServer) return;`은 클라이언트가 이 오류를 내기 전에 조용히 빠져나오게 하는 줄입니다.

</details>

### 2. 내 체력바만 초록색으로

내 캐릭터의 체력바만 초록색, 다른 사람 것은 빨간색으로 보이게 하려면 `HealthBar`에 무엇을 더해야 하는지 쓰세요.

- 입력: `PlayerHealth`는 NetworkBehaviour라서 `IsOwner`를 바깥에서 읽을 수 있음
- 출력: 색을 정하는 줄과 그 줄을 둘 위치
- 조건: `IsOwner`는 네트워크에 등장한 뒤에 정해진다는 점을 고려할 것

<details><summary>정답</summary>

`OnChanged` 안에서 `if (health.IsOwner) fill.color = Color.green; else fill.color = Color.red;`를 둡니다. `OnChanged`는 `OnNetworkSpawn`에서 처음 불리므로 그때는 `IsOwner`가 이미 정해져 있습니다. `Awake`나 `OnEnable`에서 정하면 아직 주인이 정해지지 않아 모두 빨갛게 됩니다.

</details>

### 3. 남은 경기 시간 동기화

남은 경기 시간을 화면에 보여 주려고 합니다. RPC와 NetworkVariable 중 무엇을 쓸지, 쓰기 권한은 무엇으로 둘지 쓰세요.

- 입력: 경기 중에 새 플레이어가 들어올 수 있음
- 출력: 고른 방법, 쓰기 권한, 이유 한 문장
- 조건: 없음

<details><summary>정답</summary>

NetworkVariable을 쓰고 쓰기 권한은 `Server`로 둡니다. 늦게 들어온 사람도 지금 남은 시간을 받아야 하고, 시간은 서버가 정하는 값입니다. Chapter 07에서 실제로 만듭니다.

</details>

---

[<< 이전 문서](./04-rpc.md) / [다음 문서 >>](./06-server-authoritative-attack.md)

[상위 문서로 돌아가기](./README.md)

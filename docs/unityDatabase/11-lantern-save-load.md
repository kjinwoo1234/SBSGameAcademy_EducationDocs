# Chapter 11 Lantern에 세이브·로드 붙이기

## 학습 목표

- 게임 진행 가운데 저장할 것과 저장하지 않을 것을 고르고, 그에 맞는 저장용 클래스 `SaveData`를 설계할 수 있다.
- 씬 안의 적과 아이템에 겹치지 않는 아이디를 붙여, 사라진 오브젝트를 저장하고 되살릴 때 다시 지울 수 있다.
- 체크포인트에 닿으면 진행 상황을 저장하고, 씬을 다시 불러온 뒤 알맞은 때에 되돌릴 수 있다.
- 타이틀 화면에 새 게임과 이어하기 메뉴를 만들고, 저장 파일이 없으면 이어하기를 막을 수 있다.

## 본문

Lantern의 세이브와 로드는 Chapter 02의 `SaveFiles`와 Chapter 03의 `ItemCatalog` 위에 만듭니다. Chapter 08의 SQLite 저장과 Chapter 10의 랭킹은 쓰지 않습니다. Chapter 01, 02, 08의 시험용 오브젝트 `SaveTester`가 `Stage01`에 남아 있으면 먼저 지웁니다.

### 11-1 무엇을 저장할까

모든 것을 저장할 수는 없고, 그럴 필요도 없습니다. 저장할 것을 고르는 기준은 하나입니다. **"이것이 처음 상태로 돌아가면 플레이어가 억울한가."** 숲길을 다 지나 왔는데 다시 숲 입구에서 시작하면 억울합니다. 쓰러뜨린 해골이 다시 서 있어도, 주운 사원 열쇠가 사라져도 억울합니다. 반대로 해골이 순찰 중 어디쯤 걷고 있었는지, 화염구가 날아가던 중이었는지는 처음으로 돌아가도 아무도 신경 쓰지 않습니다.

| 저장한다 | 이유 | 저장하지 않는다 | 이유 |
|---|---|---|---|
| 지금 씬 이름 | 어느 스테이지에서 이어할지 | 적의 위치와 상태 | 다시 순찰부터 시작해도 된다 |
| 플레이어 위치와 바라보는 방향 | 이어할 자리 | 날아가는 투사체 | 잠깐 있다 사라진다 |
| 플레이어 체력 | 체력이 가득 차면 너무 쉬워진다 | 카메라 각도 | 플레이어를 따라 저절로 정해진다 |
| 인벤토리 | 모은 것을 잃으면 억울하다 | 음량 설정 | 이미 PlayerPrefs의 `GameSettings`가 맡는다 |
| 쓰러뜨린 적, 주운 아이템 | 다시 나타나면 두 번 얻거나 싸운다 | 플레이어의 지금 동작 | 서서 시작하면 된다 |

위치는 플레이어가 서 있던 자리 그대로가 아니라 **체크포인트의 부활 자리**를 저장합니다. 체크포인트에서만 저장하므로, 공중에서 떨어지는 중이거나 적에게 둘러싸인 순간이 저장되는 일이 없습니다.

### 11-2 SaveData 설계

11-1의 표를 Chapter 02의 저장용 클래스로 옮깁니다. 인벤토리는 `InventorySlot`을 그대로 넣지 않습니다. `InventorySlot.Item`은 `ItemData` 에셋을 가리키는데, `JsonUtility`는 에셋을 파일에 적을 때 그 에셋의 그때그때 다른 번호만 적어서, 게임을 다시 켜면 엉뚱한 것을 가리키거나 아무것도 가리키지 않게 됩니다. Chapter 08처럼 아이템의 `Id` 글자를 저장하고, 불러올 때 `ItemCatalog`로 찾습니다.

`Scripts/Save`에 `SaveData`를 만듭니다.

```csharp
using System.Collections.Generic;
using UnityEngine;

namespace Lantern.Save
{
    /// <summary>인벤토리 한 칸의 저장 모양. ItemData 대신 Id 글자를 적는다.</summary>
    [System.Serializable]
    public class SlotSave
    {
        public int Index;
        public string ItemId;
        public int Count;
    }

    /// <summary>Lantern의 진행 상황 한 벌. 체크포인트에서 저장한다.</summary>
    [System.Serializable]
    public class SaveData
    {
        public const int CurrentVersion = 1;

        public int Version;
        public string SavedAt;
        public string SceneName;
        public Vector3 PlayerPosition;
        public float PlayerYaw;
        public int PlayerHealth;
        public List<SlotSave> Inventory = new List<SlotSave>();
        public List<string> RemovedObjects = new List<string>();
    }
}
```

#### 코드 해석

- `Version`과 `CurrentVersion`: Chapter 02의 02-7과 같습니다. 저장 형식을 바꾸면 `CurrentVersion`을 올립니다.
- `SavedAt`: 저장한 날짜와 시각입니다. 타이틀 화면에 "마지막 저장"으로 보여 줍니다.
- `PlayerPosition`: `Vector3`는 `JsonUtility`가 `{"x":…,"y":…,"z":…}`로 저장해 줍니다.
- `PlayerYaw`: 플레이어가 바라보는 방향을 위에서 본 각도 하나로 적습니다. 3D 과정 Chapter 04에서 본 y축 회전입니다. 서 있는 캐릭터는 x, z축으로 기울지 않으므로 이것 하나면 됩니다.
- `RemovedObjects`: 쓰러뜨린 적과 주운 아이템의 아이디 목록입니다. 무엇을 아이디로 쓸지는 11-3에서 정합니다.

### 11-3 사라진 오브젝트에 이름표 붙이기

"숲의 해골 전사를 쓰러뜨렸다"를 저장하려면 그 해골을 가리킬 이름이 필요합니다. 오브젝트 이름은 같은 프리팹을 여러 개 놓으면 `SkeletonWarrior (1)`, `SkeletonWarrior (2)`처럼 Unity가 마음대로 붙이고, 씬을 고치다 보면 바뀝니다. 그래서 저장에 쓸 이름을 **직접** 정해 붙여 두는 작은 컴포넌트를 만듭니다.

`Scripts/Save`에 `SaveId`를 만듭니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Save
{
    /// <summary>
    /// 저장에 쓰는 고유 이름표. 쓰러지거나 주워져 사라진 오브젝트를 저장하고, 불러올 때 다시 지운다.
    /// </summary>
    public sealed class SaveId : MonoBehaviour
    {
        [Tooltip("씬 안에서 겹치지 않는 이름. 예: forest_warrior_01")]
        [SerializeField] string id;

        Health health;

        public string Id => id;

        /// <summary>체력이 있는 오브젝트가 쓰러졌는가. 체력이 없는 오브젝트는 늘 false.</summary>
        public bool IsDefeated => health != null && health.IsDead;

        void Awake() => health = GetComponent<Health>();
    }
}
```

#### 코드 해석

- `id`: Inspector에서 직접 적습니다. `forest_warrior_01`, `forest_potion_02`처럼 "어디의 무엇 몇 번"으로 지으면 겹치지 않게 짓기 쉽습니다.
- `GetComponent<Health>()`: 해골에는 3D 과정 Chapter 17의 `Health`가 있고, 바닥에 놓인 물약에는 없습니다. 없으면 `null`입니다.
- `IsDefeated`: 해골이 쓰러지면 3D 과정 Chapter 20의 `EnemyDeadState`가 5초 뒤에 지웁니다. 그 5초 사이에 저장해도 "쓰러졌다"로 셀 수 있게 체력을 봅니다.

이름표를 붙입니다.

1. `Stage01`의 해골 전사, 해골 궁수, 골렘마다 `SaveId`를 붙이고 **Id**를 겹치지 않게 적는다.
2. 숲길에 놓은 3D 과정 Chapter 29의 아이템 `Pickup_PotionSmall`, 금화, 열쇠에도 `SaveId`를 붙이고 Id를 적는다.
3. 프리팹에 `SaveId`를 붙였다면 Id 칸은 비워 두고, 씬에 놓은 오브젝트마다 Id를 적는다. 씬에서 바꾼 칸은 Inspector에서 왼쪽에 파란 줄이 붙는다.

![SaveId가 붙은 해골 전사: 1 Hierarchy의 SkeletonWarrior (1), 2 Inspector의 Save Id 컴포넌트와 Id 칸 forest_warrior_01, 3 프리팹 값과 달라 왼쪽에 파란 줄이 붙은 Id 칸](./img/11-save-id.png)

### 11-4 Health와 PlayerController에 함수 더하기

불러올 때 플레이어의 체력과 위치를 저장한 값으로 바꿔야 합니다. 그런데 지금의 `Health`에는 체력을 원하는 값으로 정하는 함수가 없습니다. 3D 과정 Chapter 17의 `Health`에 함수 하나를 더합니다.

```csharp
/// <summary>저장한 체력으로 되돌린다. 불러올 때만 쓴다.</summary>
public void SetCurrent(int value)
{
    Current = Mathf.Clamp(value, 1, maxHealth);
    InvincibleUntil = float.NegativeInfinity;
    Changed?.Invoke(Current, maxHealth);
}
```

#### 코드 해석

- `Mathf.Clamp(value, 1, maxHealth)`: 1과 최대 체력 사이로 자릅니다. 파일이 잘못되어 0이 적혀 있어도 쓰러진 채로 시작하지 않습니다.
- `Changed?.Invoke(…)`: 3D 과정 Chapter 28에서 `HUD`에 붙인 플레이어 체력바가 이 알림을 듣고 바로 다시 그립니다. `ResetHealth`와 같은 모양입니다.

위치는 `transform.position`에 넣으면 될 것 같지만, Character Controller는 자기가 기억하는 위치로 몸을 다시 옮겨 놓을 때가 있어 순간이동이 무시될 수 있습니다. 그래서 잠깐 꺼 두고 옮긴 뒤 다시 켭니다. Character Controller는 `PlayerController` 안의 `private` 필드라 밖에서 끌 수 없으므로, 3D 과정 Chapter 12의 `PlayerController`에 함수를 더합니다.

```csharp
/// <summary>저장한 자리로 순간이동한다. 불러올 때만 쓴다.</summary>
public void Teleport(Vector3 position, float yaw)
{
    controller.enabled = false;
    transform.position = position;
    transform.rotation = Quaternion.Euler(0f, yaw, 0f);
    controller.enabled = true;

    verticalSpeed = 0f;
    currentSpeed = 0f;
    ExternalVelocity = Vector3.zero;
}
```

#### 코드 해석

- `controller.enabled = false;` … `true;`: 끈 동안에는 Character Controller가 위치를 건드리지 않습니다. 옮긴 뒤 다시 켜면 새 자리에서 시작합니다.
- `Quaternion.Euler(0f, yaw, 0f)`: y축으로 `yaw`도만큼 돈 회전입니다. 3D 과정 Chapter 04에서 배웠습니다.
- 속도 셋을 0으로: 이동 전의 떨어지는 속도나 밀리던 속도가 남아 있으면 새 자리에서 갑자기 미끄러집니다.

### 11-5 SaveManager

씬 곳곳의 값을 `SaveData` 하나에 **모으는** 일과, `SaveData`의 값을 씬 곳곳에 **되돌리는** 일을 한 컴포넌트가 맡습니다. 체크포인트나 타이틀 메뉴는 이 컴포넌트만 알면 되고, 플레이어와 인벤토리의 속사정은 몰라도 됩니다.

`Scripts/Save`에 `SaveManager`를 만듭니다. 모으는 `Save`를 부르는 때는 11-6에서, 되돌리는 `Apply`를 부르는 때는 11-7에서 정합니다.

```csharp
using System.Collections.Generic;
using Lantern.Items;
using Lantern.Player;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Lantern.Save
{
    /// <summary>씬의 진행 상황을 SaveData로 모으고, 불러온 SaveData를 씬에 되돌린다.</summary>
    public sealed class SaveManager : MonoBehaviour
    {
        /// <summary>Lantern은 저장 슬롯 하나만 쓴다.</summary>
        public const int Slot = 0;

        [SerializeField] PlayerController player;
        [SerializeField] Inventory inventory;
        [SerializeField] ItemCatalog catalog;

        SaveId[] tracked;

        void Awake()
        {
            tracked = FindObjectsByType<SaveId>();

            HashSet<string> ids = new HashSet<string>();
            foreach (SaveId saveId in tracked)
            {
                if (!ids.Add(saveId.Id))
                    Debug.LogWarning($"SaveId가 비었거나 겹칩니다: '{saveId.Id}' ({saveId.name})", saveId);
            }
        }

        public void Save(Vector3 position, float yaw)
        {
            SaveData data = new SaveData();
            data.Version = SaveData.CurrentVersion;
            data.SavedAt = System.DateTime.Now.ToString("yyyy-MM-dd HH:mm");
            data.SceneName = SceneManager.GetActiveScene().name;
            data.PlayerPosition = position;
            data.PlayerYaw = yaw;
            data.PlayerHealth = player.Health.Current;

            for (int i = 0; i < Inventory.SlotCount; i++)
            {
                InventorySlot slot = inventory.GetSlot(i);
                if (!slot.IsEmpty)
                    data.Inventory.Add(new SlotSave { Index = i, ItemId = slot.Item.Id, Count = slot.Count });
            }

            foreach (SaveId saveId in tracked)
            {
                if (saveId == null || saveId.IsDefeated)
                    data.RemovedObjects.Add(saveId == null ? null : saveId.Id);
            }

            SaveFiles.Write(Slot, data);
            Debug.Log($"저장했습니다: {data.SceneName}, {data.SavedAt}");
        }

        void Apply(SaveData data)
        {
            player.Teleport(data.PlayerPosition, data.PlayerYaw);
            player.Health.SetCurrent(data.PlayerHealth);

            inventory.Clear();
            foreach (SlotSave slot in data.Inventory)
            {
                ItemData item = catalog.Find(slot.ItemId);
                if (item != null && slot.Index >= 0 && slot.Index < Inventory.SlotCount)
                    inventory.SetSlot(slot.Index, item, slot.Count);
            }

            HashSet<string> removed = new HashSet<string>(data.RemovedObjects);
            foreach (SaveId saveId in tracked)
            {
                if (removed.Contains(saveId.Id))
                    Destroy(saveId.gameObject);
            }
        }
    }
}
```

`Save`의 사라진 오브젝트 부분에는 문제가 하나 있습니다. 쓰러진 지 5초가 지나 **이미 지워진** 해골은 `saveId == null`이 되는데, 그러면 그 해골의 `Id`를 읽을 수 없어 `null`이 들어갑니다. 지워지기 전에 아이디를 따로 적어 두면 해결됩니다. `Awake`에서 아이디만 담은 배열을 함께 만들고, `Save`의 그 부분을 배열로 바꿉니다.

```csharp
SaveId[] tracked;
string[] trackedIds;

void Awake()
{
    tracked = FindObjectsByType<SaveId>();
    trackedIds = new string[tracked.Length];

    HashSet<string> ids = new HashSet<string>();
    for (int i = 0; i < tracked.Length; i++)
    {
        trackedIds[i] = tracked[i].Id;
        if (!ids.Add(trackedIds[i]))
            Debug.LogWarning($"SaveId가 비었거나 겹칩니다: '{trackedIds[i]}' ({tracked[i].name})", tracked[i]);
    }
}
```

```csharp
for (int i = 0; i < tracked.Length; i++)
{
    if (tracked[i] == null || tracked[i].IsDefeated)
        data.RemovedObjects.Add(trackedIds[i]);
}
```

#### 코드 해석

- `FindObjectsByType<SaveId>()`: 씬에 있는 `SaveId`를 모두 찾아 배열로 돌려줍니다. 찾는 일은 느리므로 `Awake`에서 한 번만 합니다. 이때는 아직 아무것도 지워지지 않았으므로 전부 찾습니다.
- `ids.Add(…)`가 `false`: C# 과정 Chapter 25의 `HashSet.Add`는 이미 있는 값이면 넣지 않고 `false`를 돌려줍니다. 이름표가 겹치면 하나를 불러올 때 다른 하나까지 지워지므로 경고합니다. `Debug.LogWarning`의 둘째 값으로 오브젝트를 넘기면, 경고를 클릭했을 때 Hierarchy에서 그 오브젝트가 표시됩니다.
- `tracked[i] == null`: Unity에서는 `Destroy`로 지운 오브젝트를 가리키는 변수가 `null`과 같다고 나옵니다. 지워졌다는 것을 이것으로 압니다. 주운 물약도 3D 과정 Chapter 29의 `ItemPickup`이 `Destroy`하므로 여기에 걸립니다.
- `System.DateTime.Now.ToString("yyyy-MM-dd HH:mm")`: 지금 날짜와 시각을 `2027-08-24 14:30` 모양 글자로 만듭니다. `yyyy`는 연, `MM`은 월, `dd`는 일, `HH`는 24시간제 시, `mm`은 분입니다.
- `Apply`의 순서: 위치, 체력, 인벤토리, 사라진 오브젝트 순입니다. 인벤토리는 Chapter 08처럼 `Clear()` 뒤 `SetSlot`으로 채웁니다. 3D 과정 Chapter 29에서 Inspector로 넣어 둔 시작 물약도 이때 지워지고 저장한 내용으로 바뀝니다.
- `Destroy(saveId.gameObject)`: 저장할 때 사라져 있던 적과 아이템을 다시 지웁니다.

`Stage01`에 빈 오브젝트 `SaveManager`를 만들고 붙입니다. **Player**에 `Player`, **Inventory**에 `Player`, **Catalog**에 `ItemCatalog` 에셋을 넣습니다.

### 11-6 체크포인트에서 저장

언제 저장할지 정합니다. 이 게임은 **체크포인트에 닿을 때** 저장합니다. 3D 과정 Chapter 03에서 만든 불 꺼진 등불 기둥 `Lantern_Post`를 체크포인트로 씁니다. 지나가며 등불에 불이 붙으면 저장된다는 것이 눈에 보입니다. 2D 과정 Chapter 26의 `Checkpoint`를 3D로 옮겨 `Scripts/Level`에 만듭니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Level
{
    /// <summary>플레이어가 닿으면 불을 켜고, 어느 체크포인트든 켜졌다고 알린다.</summary>
    [RequireComponent(typeof(Collider))]
    public sealed class Checkpoint : MonoBehaviour
    {
        [Tooltip("이어할 때 플레이어가 설 자리. 비우면 이 오브젝트의 자리")]
        [SerializeField] Transform spawnPoint;
        [Tooltip("켜지면 보이는 불빛")]
        [SerializeField] GameObject activeOnly;

        public Vector3 SpawnPosition => spawnPoint != null ? spawnPoint.position : transform.position;
        public float SpawnYaw => spawnPoint != null ? spawnPoint.eulerAngles.y : transform.eulerAngles.y;

        public static event Action<Checkpoint> Activated;

        void Awake()
        {
            GetComponent<Collider>().isTrigger = true;
            if (activeOnly != null)
                activeOnly.SetActive(false);
        }

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Player"))
                return;

            if (activeOnly != null)
                activeOnly.SetActive(true);
            Activated?.Invoke(this);
        }
    }
}
```

`SaveManager`에 체크포인트 알림을 듣는 세 함수를 더하고, 맨 위에 `using Lantern.Level;`을 더합니다.

```csharp
void OnEnable() => Checkpoint.Activated += OnCheckpoint;
void OnDisable() => Checkpoint.Activated -= OnCheckpoint;

void OnCheckpoint(Checkpoint checkpoint)
{
    if (player.Health.IsDead)
        return;
    Save(checkpoint.SpawnPosition, checkpoint.SpawnYaw);
}
```

#### 코드 해석

- `SpawnPosition`, `SpawnYaw`: 2D 과정과 같이 자식 `SpawnPoint`의 자리입니다. 기둥 바로 옆 땅 위에 두고, 파란 화살표가 길이 이어지는 쪽을 보게 돌려 두면 이어할 때 플레이어가 그쪽을 보고 섭니다.
- `static event Action<Checkpoint> Activated`: 2D 과정 Chapter 26에서 "완성본에는 아직 듣는 쪽이 없다"고 했던 그 알림입니다. 이제 `SaveManager`가 듣습니다. 체크포인트가 몇 개든 `SaveManager`는 한 번만 구독합니다.
- 2D 과정의 체크포인트와 달리, 이미 켜진 체크포인트에 다시 닿아도 **또 저장합니다**. 체크포인트 근처의 해골을 쓰러뜨리고 돌아와 닿으면, 쓰러뜨린 것까지 저장됩니다.
- `player.Health.IsDead`면 저장하지 않습니다. 쓰러지는 동작 중에 밀려 체크포인트에 닿는 경우에 쓰러진 상태가 저장되는 것을 막습니다.

체크포인트를 놓습니다.

1. `_Lantern/Prefabs`의 `Lantern_Post`를 골라 `Ctrl + D`로 복제하고 이름을 `CheckpointPost`로 바꾼다. 3D 과정 Chapter 14에서 길가에 늘어놓은 등불은 늘 켜져 있는 `LanternPost`이므로, 체크포인트는 이렇게 따로 만든다.
2. `CheckpointPost`를 열어 루트에 **Sphere Collider**를 붙이고 Radius를 1.5로 둔 뒤 `Checkpoint`를 붙인다.
3. 3D 과정 Chapter 14의 등불처럼 횃불 불씨 높이에 **Light > Point Light**를 자식으로 만들어 주황색, Intensity 3, Range 6으로 두고 **Active Only** 칸에 넣는다.
4. 땅 위에 빈 자식 `SpawnPoint`를 만들어 기둥에서 1.5미터쯤 떨어진 길 위에 두고 **Spawn Point** 칸에 넣는다.
5. 숲 입구, 해골들을 지난 곳, 보스 방 앞에 하나씩 놓는다.

![등불 기둥 체크포인트: 1 Scene 뷰의 CheckpointPost와 초록 Sphere Collider 범위, 2 Hierarchy의 자식 Point Light와 SpawnPoint, 3 Inspector의 Checkpoint 칸에 들어간 SpawnPoint와 Point Light](./img/11-checkpoint.png)

실행해 체크포인트에 닿아 봅니다.

**예상 출력** (Console 창, 시각은 실행할 때마다 다름)

```text
저장했습니다: Stage01, 2027-08-24 14:30
```

Chapter 01의 01-6처럼 저장 폴더를 열면 `save_0.json`이 있습니다. 메모장으로 열어 `PlayerPosition`, `Inventory`, `RemovedObjects`를 확인합니다.

### 11-7 저장 시점과 씬 로드 순서

저장은 됐고, 이제 **언제 되돌릴지**가 남았습니다. 타이틀에서 이어하기를 누르는 순간 `Apply`를 부르면 될 것 같지만, 그때는 아직 `Stage01`의 플레이어도 인벤토리도 만들어지지 않았습니다. `SceneManager.LoadScene`이 씬을 여는 순서를 따라가 봅니다.

```text
1. 타이틀 씬에서 이어하기를 누른다 → SceneManager.LoadScene("Stage01")
   이 프레임은 끝까지 돌고, 씬은 아직 바뀌지 않는다
2. 다음 프레임: 타이틀 씬의 오브젝트가 모두 사라진다
3. Stage01의 모든 오브젝트가 만들어지며 Awake, OnEnable이 불린다
     Health.Awake          Current = 최대 체력
     Inventory.Awake       칸 12개 준비, Inspector의 시작 물약
     PlayerController.Awake
     SaveManager.Awake     SaveId를 모두 찾는다
4. 모든 Awake가 끝난 뒤 각 오브젝트의 Start가 불린다. 오브젝트끼리의 순서는 정해져 있지 않다
     SaveManager.Start     ← 여기서 save_0.json을 읽어 Apply
5. 첫 Update
```

`Apply`는 **Awake가 아니라 Start**에서 부릅니다. Awake끼리는 순서가 정해져 있지 않아서, `SaveManager.Awake`에서 체력을 되돌려도 그 뒤에 `Health.Awake`가 불리면 최대 체력으로 덮어써집니다. Start는 씬의 **모든 Awake가 끝난 뒤**에 불리므로, 그때 되돌리면 덮어써지지 않습니다. 저장한 데이터를 씬 사이로 넘기는 일은 따로 하지 않습니다. 이미 파일에 있으므로, 새 씬의 `SaveManager`가 직접 읽으면 됩니다.

`SaveManager`에 `Start`를 더합니다.

```csharp
void Start()
{
    SaveData data = SaveFiles.Read<SaveData>(Slot);
    if (data == null || data.SceneName != SceneManager.GetActiveScene().name)
        return;

    if (data.Version != SaveData.CurrentVersion)
    {
        Debug.LogWarning($"저장 형식이 달라 불러오지 않습니다: 버전 {data.Version}");
        return;
    }

    Apply(data);
    Debug.Log($"불러왔습니다: {data.SavedAt}");
}
```

#### 코드 해석

- `SaveFiles.Read<SaveData>(Slot)`: Chapter 02의 함수입니다. 파일이 없거나 깨졌으면 `null`이라 그냥 처음부터 시작합니다.
- `data.SceneName != …`: 다른 스테이지에서 저장한 파일의 좌표로 옮겨지지 않게 씬 이름을 확인합니다. 2D 과정의 `CheckpointSystem`이 씬 이름을 함께 기억한 것과 같은 이유입니다.
- 다른 오브젝트의 Start가 `SaveManager.Start`보다 먼저 불려도 괜찮습니다. HUD 체력바나 인벤토리 화면이 처음 값을 먼저 그려도, `SetCurrent`와 `SetSlot`이 `Changed`를 알려 곧바로 다시 그립니다.

이렇게 하면 쓰러졌을 때도 저절로 체크포인트에서 이어집니다. 3D 과정 Chapter 20의 `PlayerDeadState`는 3초 뒤 지금 씬을 다시 불러오고, 다시 불러온 씬의 `SaveManager.Start`가 마지막 저장을 읽어 되돌리기 때문입니다.

체크포인트에 닿아 저장한 뒤 플레이를 멈추고 `Stage01`을 다시 실행해 봅니다.

**예상 출력** (Console 창, 시각은 마지막으로 저장한 때)

```text
불러왔습니다: 2027-08-24 14:30
```

플레이어는 마지막 체크포인트의 `SpawnPoint`에 서서 저장한 체력과 인벤토리로 시작합니다.

| 언제 저장하나 | 좋은 점 | 문제 |
|---|---|---|
| 체크포인트에 닿을 때 | 늘 안전한 자리에서 이어진다 | 체크포인트 사이에서 끄면 그 사이의 진행을 잃는다 |
| 아무 때나 플레이어가 저장 | 원하는 때 저장할 수 있다 | 보스 바로 앞에서 체력 1로 저장하면 이어해도 이길 수 없다 |
| 게임을 끌 때 저절로 | 잃는 진행이 없다 | 떨어지는 중이나 전투 중에 저장될 수 있고, 강제로 끄면 저장되지 않는다 |

Lantern은 첫째를 고릅니다. 다른 방법을 섞을 때도 "저장된 순간에서 이어해도 플레이어가 곤란하지 않은가"를 기준으로 생각합니다.

에디터에서 `Stage01`을 바로 실행해도 저장이 있으면 불러옵니다. 처음 상태로 시험하고 싶으면 저장 폴더의 `save_0.json`을 지우거나, 11-8의 타이틀에서 **새 게임**을 누릅니다.

### 11-8 이어하기 메뉴

마지막으로 타이틀 화면을 만듭니다. 2D 과정 Chapter 31의 `TitleMenu`와 같은 구성에 **이어하기** 버튼을 더합니다. 저장 파일이 없거나 쓸 수 없으면 이어하기 버튼을 누를 수 없게 하고, 있으면 마지막 저장 시각을 보여 줍니다.

1. `Assets/_Lantern/Scenes`에 새 씬 `Title`을 만든다.
2. **UI > Canvas**를 만들고 Canvas Scaler를 Scale With Screen Size, 1920 × 1080으로 둔다.
3. 가운데에 제목 글 `Lantern`, 그 아래에 **UI > Button - TextMeshPro**로 `NewGameButton` 새 게임, `ContinueButton` 이어하기, `QuitButton` 종료를 세로로 놓는다.
4. 이어하기 버튼 아래에 **UI > Text - TextMeshPro**로 `SaveInfoText`를 작은 회색 글로 둔다. 글자는 모두 2D 과정 Chapter 29의 한글 폰트 에셋을 쓴다.
5. **File > Build Profiles**의 **Scene List**에 `Title`을 넣고 맨 위 0번으로 끌어 올린다. `Stage01`은 그 아래 1번이다.

`Scripts/UI`에 `TitleMenu`를 만들어 `Canvas`에 붙입니다. 붙인 뒤 Inspector의 **New Game Button**, **Continue Button**, **Quit Button** 칸에 Hierarchy의 `NewGameButton`, `ContinueButton`, `QuitButton`을, **Save Info Text** 칸에 `SaveInfoText`를 끌어 넣습니다. 칸이 하나라도 비어 있으면 `Awake`의 첫 줄에서 `NullReferenceException`이 나고 버튼이 아무 일도 하지 않습니다.

```csharp
using Lantern.Save;
using TMPro;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>타이틀 화면: 새 게임, 이어하기, 종료.</summary>
    public sealed class TitleMenu : MonoBehaviour
    {
        [Tooltip("새 게임을 시작할 씬 이름 (Build Profiles의 씬 목록에 있어야 한다)")]
        [SerializeField] string firstScene = "Stage01";
        [SerializeField] Button newGameButton;
        [SerializeField] Button continueButton;
        [SerializeField] Button quitButton;
        [SerializeField] TMP_Text saveInfoText;

        SaveData save;

        void Awake()
        {
            newGameButton.onClick.AddListener(NewGame);
            continueButton.onClick.AddListener(Continue);
            quitButton.onClick.AddListener(Quit);
        }

        void Start()
        {
            Time.timeScale = 1f;

            save = SaveFiles.Read<SaveData>(SaveManager.Slot);
            bool canContinue = save != null && save.Version == SaveData.CurrentVersion;
            continueButton.interactable = canContinue;
            saveInfoText.text = canContinue ? $"마지막 저장: {save.SavedAt}" : "저장된 게임이 없습니다";
        }

        void NewGame()
        {
            SaveFiles.Delete(SaveManager.Slot);
            SceneManager.LoadScene(firstScene);
        }

        void Continue()
        {
            SceneManager.LoadScene(save.SceneName);
        }

        void Quit()
        {
#if UNITY_EDITOR
            UnityEditor.EditorApplication.isPlaying = false;
#else
            Application.Quit();
#endif
        }
    }
}
```

#### 코드 해석

- `continueButton.interactable = canContinue`: `false`면 버튼이 흐려지고 눌리지 않습니다. 파일이 없거나 깨졌거나 버전이 다르면 이어하기를 막습니다.
- `canContinue ? … : …`: 이어할 수 있으면 저장 시각을, 없으면 안내 문구를 보여 줍니다.
- `NewGame`의 `SaveFiles.Delete`: 새 게임은 저장을 지우고 시작합니다. 지우지 않으면 `Stage01`의 `SaveManager.Start`가 옛 저장을 읽어 중간부터 시작합니다. 실제 게임에서는 "저장이 지워집니다. 계속할까요?"를 한 번 묻는 것이 좋습니다.
- `Continue`: 저장에 적힌 씬을 엽니다. 되돌리기는 11-7대로 그 씬의 `SaveManager`가 합니다. 타이틀은 씬만 열면 됩니다.
- `Time.timeScale = 1f`, `#if UNITY_EDITOR`: 2D 과정 Chapter 31과 같은 안전장치와 종료 처리입니다.
- 마우스 커서: 3D 과정 Chapter 06의 `CursorLock`은 `Stage01`의 카메라에만 붙어 있으므로, 타이틀에서는 커서가 보입니다. `Stage01`로 넘어가면 다시 갇힙니다.

![Title 씬을 실행한 화면: 1 제목 Lantern, 2 새 게임, 이어하기, 종료 버튼, 3 이어하기 아래의 회색 글 마지막 저장: 2027-08-24 14:30, 4 저장이 없을 때 흐려진 이어하기 버튼](./img/11-title-menu.png)

### 11-9 따라하기 — 체크포인트 세이브

1. `SaveData`, `SaveId`를 만들고, `Stage01`의 적과 바닥에 놓인 아이템마다 `SaveId`를 붙여 겹치지 않는 Id를 적는다.
2. `Health`에 `SetCurrent`, `PlayerController`에 `Teleport`를 더한다.
3. `SaveManager`를 11-5, 11-6, 11-7대로 만들어 `Stage01`에 놓고 칸을 채운다. 실행해 Console에 `SaveId가 … 겹칩니다` 경고가 없는지 확인한다.
4. `Checkpoint`를 만들고 등불 기둥 체크포인트를 셋 놓는다.
5. 물약을 줍고, 해골 하나를 쓰러뜨리고, 맞아서 체력을 줄인 뒤 체크포인트에 닿는다. `save_0.json`을 열어 값을 확인한다.
6. 플레이를 멈췄다 `Stage01`을 다시 실행해, 체크포인트 옆에서 같은 체력과 인벤토리로 시작하는지, 쓰러뜨린 해골과 주운 물약이 없는지 확인한다.
7. 일부러 쓰러져서 3초 뒤 체크포인트에서 다시 시작하는지 확인한다.
8. `Title` 씬과 `TitleMenu`를 만들고, `TitleMenu`의 버튼 세 칸과 글 칸에 각 버튼과 `SaveInfoText`를 넣은 뒤 Build Profiles에서 0번으로 둔다. `Title`에서 실행해 이어하기가 저장 시각과 함께 켜져 있는지, 눌러서 이어지는지, 새 게임을 누르면 처음부터 시작하는지, 체크포인트에 닿기 전에 플레이를 멈추고 `Title`에서 다시 실행하면 이어하기가 꺼져 있는지 확인한다.

혼자 하는 게임의 저장은 Lantern처럼 파일로, 아이템 기록처럼 찾고 모을 일이 많은 데이터는 Chapter 08의 SQLite로, 여러 사람이 함께 보는 데이터는 Chapter 09~10의 서버로 나눠 맡깁니다. 서버와 클라이언트가 실시간으로 주고받는 방법은 [C# 소켓 프로그래밍](../csharpSocket/README.md)과 [유니티 멀티플레이](../unityMultiplayer/README.md) 과정에서 이어집니다.

## 연습문제

### 1. 체크포인트 저장 대상 고르기

아래 값 가운데 체크포인트 저장에 넣을 것과 넣지 않을 것을 고르고, 이유를 한 줄씩 쓰세요. (가) 보스 골렘의 남은 체력, (나) 사원 열쇠로 연 문이 열려 있는지, (다) 해골 궁수가 쏜 화살의 위치, (라) 플레이 시간 합계

- 입력: 없음
- 출력: 네 줄. 예 `(가) 넣지 않는다. …`
- 조건: 11-1의 "처음으로 돌아가면 억울한가" 기준

<details><summary>정답</summary>

(가) 넣지 않습니다. 체크포인트는 보스 방 앞에 있어, 보스는 다시 처음부터 싸우면 됩니다.

(나) 넣습니다. 다시 닫혀 있으면 열쇠를 이미 썼는데 지나갈 수 없게 됩니다.

(다) 넣지 않습니다. 잠깐 있다 사라지는 것입니다.

(라) 넣습니다. 기록과 랭킹에 쓰이고, 처음으로 돌아가면 억울합니다.

</details>

### 2. 겹치는 SaveId의 문제

두 해골의 `SaveId`가 모두 `forest_warrior_01`이면 어떤 일이 생기는지, 하나만 쓰러뜨리고 체크포인트에서 저장한 뒤 불러오는 경우로 설명하세요.

- 입력: 11-5의 `SaveManager`
- 출력: 두세 줄
- 조건: `Apply`가 `removed.Contains(saveId.Id)`로 지운다는 점과 `Awake`의 경고를 함께 쓸 것

<details><summary>정답</summary>

`Awake`에서 겹친다는 경고가 나옵니다. 저장하면 `RemovedObjects`에 `forest_warrior_01`이 들어가고, 불러올 때 같은 Id를 가진 두 해골이 모두 지워져 쓰러뜨리지 않은 해골까지 사라집니다.

</details>

### 3. 저장 파일에 플레이 시간 더하기

저장 파일에 플레이 시간을 더하세요. 체크포인트에서 저장할 때 이번 판의 플레이 시간을 더해 적고, 타이틀의 저장 정보에 `마지막 저장: 2027-08-24 14:30 · 플레이 12분`처럼 보여 줍니다.

- 입력: 없음
- 출력: 타이틀의 `SaveInfoText`에 위 모양의 글
- 조건: `SaveData`에 `public float PlaySeconds;`를 더하고 `CurrentVersion`을 2로 올릴 것. 이어할 때 쌓인 시간을 이어받도록 `SaveManager`가 불러온 값을 기억해 둘 것. 분은 `(int)(save.PlaySeconds / 60f)`로 구한다

<details><summary>정답</summary>

`SaveManager`에 `float playedBefore;`를 두고 `Apply`에서 `playedBefore = data.PlaySeconds;`, `Save`에서 `data.PlaySeconds = playedBefore + Time.timeSinceLevelLoad;`로 합니다. `Time.timeSinceLevelLoad`는 Chapter 10 문제 3에서 쓴, 씬이 시작된 뒤 흐른 초입니다. 쓰러져 씬을 다시 불러오면 `Time.timeSinceLevelLoad`가 0부터 다시 세어지므로, 이 방법은 마지막 저장 뒤 쓰러지기 전까지의 시간을 버린다는 점도 함께 생각해 봅니다.

타이틀은 `$"마지막 저장: {save.SavedAt} · 플레이 {(int)(save.PlaySeconds / 60f)}분"`로 보여 줍니다. 버전을 올렸으므로 버전 1 파일은 Chapter 02의 02-7처럼 고쳐 읽거나 이어하기를 막습니다.

</details>

공통으로, 저장은 "모으기"와 "되돌리기"를 한 곳에 두고, 되돌리기는 씬의 모든 Awake가 끝난 Start에서 합니다. 에셋 대신 Id를, 오브젝트 이름 대신 직접 붙인 이름표를 저장합니다.

---

[<< 이전 문서](./10-unitywebrequest-ranking.md) / ...

[상위 문서로 돌아가기](./README.md)

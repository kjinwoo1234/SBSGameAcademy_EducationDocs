# Chapter 29 인벤토리와 드래그 앤 드롭

## 학습 목표

- 아이템 정보를 `ItemData` 에셋으로, 가진 아이템을 `Inventory` 모델로 나누고, 화면은 모델의 `Changed` 이벤트를 듣게 만들 수 있다.
- 같은 아이템을 한 칸에 겹쳐 담는 `Add`와, 칸끼리 바꾸거나 합치는 `Swap`을 만들 수 있다.
- Grid Layout Group으로 슬롯을 늘어놓고, 드래그 이벤트 인터페이스로 아이템을 끌어 다른 칸에 놓을 수 있다.
- Tab으로 인벤토리를 열고 닫으며 입력 맵과 마우스 커서를 바꿀 수 있다.

## 본문

이 장은 Chapter 23까지 마친 뒤 진행합니다. Chapter 28과는 서로 기대지 않으므로 어느 쪽을 먼저 해도 됩니다.

### 29-1 줍고, 담고, 옮기기

숲길에 물약과 금화를 두고 주울 수 있게 하려면, 주운 것을 **어딘가에 담아** 두어야 합니다. 그리고 플레이어가 무엇을 몇 개 가졌는지 보고, 마우스로 끌어 자리를 바꿀 수 있어야 합니다. 이 묶음을 **인벤토리**(Inventory)라고 부릅니다.

인벤토리는 처음부터 세 덩어리로 나눠 만듭니다.

| 덩어리 | 하는 일 | 클래스 이름 |
|---|---|---|
| 아이템 정보 | "작은 물약은 이름이 무엇이고, 한 칸에 몇 개까지 담기나" | `ItemData` 에셋 |
| 가진 것 | "3번 칸에 작은 물약 2개" 같은 칸 12개 | `Inventory`, `InventorySlot` |
| 화면 | 칸 그림을 그리고, 끌어 놓기를 받는다 | `InventoryView`, `InventorySlotView` |

가운데 덩어리를 **모델**이라고 부릅니다. 모델은 화면이 있는지조차 모릅니다. 칸이 바뀌면 `Changed` 이벤트로 알리기만 하고, 화면은 그 알림을 듣고 다시 그립니다. Chapter 22의 체력바가 `Health.Changed`를 들었던 것과 같습니다. 이렇게 나눠 두면 유니티 데이터베이스 과정에서 인벤토리를 파일과 데이터베이스에 저장할 때 화면 코드를 건드리지 않고 모델만 다루면 됩니다.

### 29-2 ItemData

아이템 하나의 정보는 ScriptableObject 에셋에 둡니다. 2D 과정 Chapter 10에서 수치를 에셋으로 나눈 것과 같은 이유입니다. 새 폴더 `Scripts/Items`에 만듭니다.

```csharp
using UnityEngine;

namespace Lantern.Items
{
    /// <summary>아이템 한 종류의 정보. 이름, 아이콘, 한 칸에 겹쳐 담는 최대 개수.</summary>
    [CreateAssetMenu(menuName = "Lantern/Item Data")]
    public class ItemData : ScriptableObject
    {
        [Tooltip("저장과 데이터베이스에서 쓰는 고유 문자열. 예: potion_small")]
        public string Id;
        [Tooltip("화면에 보이는 이름")]
        public string DisplayName;
        public Sprite Icon;
        [Min(1)] public int MaxStack = 1;
        [TextArea] public string Description;
    }
}
```

#### 코드 해석

- `namespace Lantern.Items`: 아이템 코드를 모으는 새 이름 공간입니다.
- `Id`: 에셋 파일 이름은 나중에 바뀔 수 있고, 저장 파일에는 에셋 자체를 넣을 수 없습니다. 그래서 바뀌지 않는 짧은 글자를 따로 정해 둡니다. 유니티 데이터베이스 과정에서 이 글자로 저장하고, 불러올 때 같은 `Id`의 에셋을 찾습니다. 영어 소문자와 `_`로 짓습니다.
- `MaxStack`: 한 칸에 겹쳐 담는 최대 개수입니다. 1이면 겹치지 않습니다. `[Min(1)]`로 0을 막습니다.
- `[TextArea]`: Inspector에서 여러 줄로 쓸 수 있는 넓은 글 상자를 보여 줍니다.

`Assets/_Lantern/Data`에 `Items` 폴더를 만들고 **Create > Lantern > Item Data**로 세 에셋을 만듭니다.

| 에셋 | Id | Display Name | Max Stack | Description |
|---|---|---|---|---|
| `PotionSmall` | potion_small | 작은 물약 | 5 | 체력을 조금 채워 주는 붉은 물약. |
| `Coin` | coin | 금화 | 99 | 사원에 흩어져 있던 옛 금화. |
| `TempleKey` | temple_key | 사원 열쇠 | 1 | 사원 안쪽 문을 여는 낡은 열쇠. |

**Icon** 칸에는 화면에 보일 작은 그림이 필요합니다. `LanternAssets`의 KayKit 묶음에는 물약 병, 금화, 열쇠 3D 모델은 있지만 2D 아이콘 그림은 없습니다. Windows의 그림판으로 64×64 크기의 단색 사각형을 그려 대신합니다. 물약은 빨강, 금화는 노랑, 열쇠는 회색으로 칠해 `Icon_PotionSmall.png`처럼 PNG로 저장하고, `Assets/_Lantern/Textures/Items`에 넣은 뒤 **Texture Type**을 `Sprite (2D and UI)`로 바꿔 **Apply**합니다. 3D 프로젝트는 그림을 3D용 `Default`로 가져오므로 바꾸지 않으면 Icon 칸에 넣을 수 없습니다.

물약을 마셔 체력을 채우는 것처럼 아이템을 **쓰는** 기능은 만들지 않고, 담고, 보고, 옮기는 것까지 만듭니다.

### 29-3 InventorySlot과 Inventory

칸 하나는 "어떤 아이템이 몇 개"입니다. `Scripts/Items`에 두 파일을 만듭니다.

```csharp
namespace Lantern.Items
{
    /// <summary>인벤토리 한 칸. 어떤 아이템이 몇 개 들어 있는지.</summary>
    [System.Serializable]
    public class InventorySlot
    {
        public ItemData Item;
        public int Count;

        public bool IsEmpty => Item == null || Count <= 0;
    }
}
```

```csharp
using UnityEngine;

namespace Lantern.Items
{
    /// <summary>
    /// 플레이어가 가진 아이템 칸 12개. 화면과 상관없이 데이터만 맡고, 바뀌면 Changed로 알린다.
    /// </summary>
    public class Inventory : MonoBehaviour
    {
        public const int SlotCount = 12;

        [SerializeField] InventorySlot[] slots = new InventorySlot[SlotCount];

        public event System.Action Changed;

        void Awake()
        {
            if (slots.Length != SlotCount)
                slots = new InventorySlot[SlotCount];

            for (int i = 0; i < slots.Length; i++)
            {
                if (slots[i] == null)
                    slots[i] = new InventorySlot();
            }
        }

        public InventorySlot GetSlot(int index) => slots[index];

        public void Clear()
        {
            foreach (InventorySlot slot in slots)
            {
                slot.Item = null;
                slot.Count = 0;
            }
            Changed?.Invoke();
        }

        /// <summary>저장한 내용을 되살릴 때 쓴다. 정한 칸에 그대로 넣는다.</summary>
        public void SetSlot(int index, ItemData item, int count)
        {
            InventorySlot slot = slots[index];
            bool empty = item == null || count <= 0;
            slot.Item = empty ? null : item;
            slot.Count = empty ? 0 : count;
            Changed?.Invoke();
        }
    }
}
```

#### 코드 해석

- `[System.Serializable]`: MonoBehaviour가 아닌 클래스도 이 표시를 붙이면 Inspector에 칸으로 보이고 씬에 저장됩니다. Chapter 17의 `AttackStep`과 같습니다. 그래서 `Inventory`의 `slots` 배열이 Inspector에 12줄로 펼쳐집니다.
- `IsEmpty`: 아이템이 없거나 개수가 0 이하면 빈 칸입니다. 두 조건을 매번 쓰지 않도록 이름을 붙였습니다.
- `public const int SlotCount = 12`: C# 과정 Chapter 02의 `const`라서 실행 중에 바뀌지 않습니다. 칸 개수를 한 곳에만 적어 두고, 화면 쪽도 `Inventory.SlotCount`로 같은 숫자를 씁니다.
- `Awake`: 배열 길이가 12가 아니면 새로 만들고, 비어 있는 칸에 `InventorySlot`을 채웁니다. 이후 코드는 "칸이 `null`인 경우"를 걱정하지 않아도 됩니다.
- `SetSlot`: 아이템이 없거나 개수가 0이면 빈 칸으로 정리합니다. 유니티 데이터베이스 과정에서 저장한 칸을 되살릴 때 씁니다.
- `Clear`와 `SetSlot` 모두 끝에서 `Changed`를 알립니다. 칸을 바꾸는 함수는 **반드시** 알려야 화면이 따라옵니다.

`Player`에 `Inventory`를 붙입니다. Inspector의 **Slots**를 펼쳐 Element 0의 Item에 `PotionSmall`, Count에 2를 넣습니다. 처음부터 물약을 가진 채 시작하므로, 주운 물약이 이미 있는 칸에 겹치는지 바로 볼 수 있습니다.

### 29-4 같은 아이템부터 채우는 Add

물약을 주우면 이미 물약이 든 칸에 먼저 겹쳐 넣고, 그 칸이 가득 차면 빈 칸에 넣어야 합니다. 다 넣을 자리가 없으면 아예 넣지 않고 `false`를 돌려줍니다. 반만 들어가고 나머지가 사라지는 일을 막기 위해서입니다. `Inventory`에 더합니다.

```csharp
/// <summary>같은 아이템 칸부터 채우고 남으면 빈 칸에 넣는다. 다 넣을 자리가 없으면 넣지 않고 false.</summary>
public bool Add(ItemData item, int count = 1)
{
    if (item == null || count <= 0 || SpaceFor(item) < count)
        return false;

    int left = count;

    for (int i = 0; i < slots.Length && left > 0; i++)
    {
        InventorySlot slot = slots[i];
        if (slot.IsEmpty || slot.Item != item)
            continue;

        int put = Mathf.Min(left, item.MaxStack - slot.Count);
        slot.Count += put;
        left -= put;
    }

    for (int i = 0; i < slots.Length && left > 0; i++)
    {
        InventorySlot slot = slots[i];
        if (!slot.IsEmpty)
            continue;

        int put = Mathf.Min(left, item.MaxStack);
        slot.Item = item;
        slot.Count = put;
        left -= put;
    }

    Changed?.Invoke();
    return true;
}

/// <summary>이 아이템을 몇 개 더 담을 수 있는지 센다.</summary>
int SpaceFor(ItemData item)
{
    int space = 0;
    foreach (InventorySlot slot in slots)
    {
        if (slot.IsEmpty)
            space += item.MaxStack;
        else if (slot.Item == item)
            space += item.MaxStack - slot.Count;
    }
    return space;
}
```

#### 코드 해석

- `int count = 1`: C# 과정 Chapter 08의 **선택적 매개변수**입니다. 부르는 쪽이 그 자리를 비우면 1로 칩니다. `Add(PotionSmall)`은 한 개, `Add(Coin, 10)`은 열 개를 넣습니다.
- `SpaceFor(item) < count`: 넣기 전에 먼저 자리를 셉니다. 모자라면 칸을 하나도 바꾸지 않고 끝냅니다.
- 첫 번째 `for`: 같은 아이템이 든 칸에 남은 자리(`MaxStack - Count`)만큼 넣습니다. 조건에 `left > 0`을 함께 두어 다 넣으면 바로 멈춥니다.
- 두 번째 `for`: 그래도 남으면 앞에서부터 빈 칸에 한 칸 최대치씩 넣습니다.

같은 아이템 칸부터 채우는지 따라가 봅니다. 작은 물약은 Max Stack이 5입니다.

```text
처음          [물약 3][ 빈칸 ][ 빈칸 ] …
Add(물약, 4)  [물약 5][물약 2][ 빈칸 ] …   첫 칸에 2개를 채우고 남은 2개를 빈 칸에
Add(열쇠)     [물약 5][물약 2][열쇠 1] …
```

열쇠처럼 Max Stack이 1인 아이템 12개로 칸을 모두 채우면, 그다음 `Add`는 열쇠든 물약이든 `false`를 돌려줍니다.

### 29-5 바꾸거나 합치는 Swap

드래그로 A 칸을 B 칸에 놓으면 두 칸의 내용을 맞바꿉니다. 그런데 둘이 같은 물약이면 맞바꾸는 대신 **B 쪽으로 합치는** 편이 자연스럽습니다. `Inventory`에 더합니다.

```csharp
/// <summary>a 칸을 b 칸으로 옮긴다. 다른 아이템이면 맞바꾸고, 같은 아이템이면 b로 합친다.</summary>
public void Swap(int a, int b)
{
    if (a == b)
        return;

    InventorySlot from = slots[a];
    InventorySlot to = slots[b];

    if (!from.IsEmpty && !to.IsEmpty && from.Item == to.Item)
    {
        int move = Mathf.Min(from.Count, to.Item.MaxStack - to.Count);
        to.Count += move;
        from.Count -= move;
        if (from.Count <= 0)
        {
            from.Item = null;
            from.Count = 0;
        }
    }
    else
    {
        slots[a] = to;
        slots[b] = from;
    }

    Changed?.Invoke();
}
```

#### 코드 해석

- 같은 아이템이면 B에 들어갈 수 있는 만큼(`MaxStack - to.Count`)만 옮깁니다. A가 비면 빈 칸으로 정리합니다. 다 못 옮기면 남은 것은 A에 그대로 있습니다.
- 다른 아이템이거나 한쪽이 비었으면 배열 안의 두 칸을 통째로 맞바꿉니다. 빈 칸으로 옮기는 것도 이 갈래입니다.

```text
[열쇠 1][물약 2][물약 5]   Swap(2, 1) → 같은 물약, 2번 칸에서 3개만 옮겨 1번이 가득
[열쇠 1][물약 5][물약 2]
```

### 29-6 아이템 줍기

2D 과정 Chapter 27의 물약처럼 트리거에 플레이어가 닿으면 줍습니다. `Scripts/Items`에 만듭니다.

```csharp
using UnityEngine;

namespace Lantern.Items
{
    /// <summary>플레이어가 닿으면 인벤토리에 넣고 사라진다. 자리가 없으면 남는다.</summary>
    [RequireComponent(typeof(Collider))]
    public sealed class ItemPickup : MonoBehaviour
    {
        [SerializeField] ItemData item;
        [SerializeField, Min(1)] int count = 1;

        void Awake() => GetComponent<Collider>().isTrigger = true;

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Player"))
                return;

            Inventory inventory = other.GetComponentInParent<Inventory>();
            if (inventory != null && inventory.Add(item, count))
                Destroy(gameObject);
        }
    }
}
```

#### 코드 해석

- `OnTriggerEnter`: 2D 과정의 물약은 서 있는 동안 체력이 줄 수 있어 `Stay`를 썼습니다. 인벤토리는 서 있는 동안 자리가 저절로 생기지 않으므로 들어오는 순간 한 번만 물어도 됩니다. 가득 차서 못 주웠으면 칸을 비운 뒤 한 걸음 물러났다 다시 닿으면 됩니다.
- `inventory.Add(…)`가 `true`일 때만 사라집니다. 2D 과정의 `Heal`과 같은 모양입니다.

줍는 물건 프리팹을 만듭니다.

1. 빈 오브젝트 `Pickup_PotionSmall`을 만들고 **Sphere Collider**를 붙여 Center (0, 0.5, 0), Radius 0.6으로 둔다.
2. `KayKit_Dungeon_Pack_1.1_FREE/Assets/fbx(unity)/bottle_A_green.fbx`를 자식으로 넣어 바닥 위에 보이게 둔다. 묶음에 붉은 병이 없어 모양이 같은 초록 병으로 대신한다.
3. 루트에 `ItemPickup`을 붙이고 Item에 `PotionSmall`, Count에 1을 넣는다.
4. `Assets/_Lantern/Prefabs/Items`에 프리팹으로 저장한다. 금화는 `coin.fbx`와 `Coin`, Count 10으로, 열쇠는 `key.fbx`와 `TempleKey`로 같게 만든다.

숲길에 물약 넷, 금화 둘, 열쇠 하나를 놓고 실행합니다. 물약에 닿으면 사라지고, 플레이 중에 `Player`의 Inventory를 펼쳐 보면 Slots의 숫자가 29-4에서 따라간 것처럼 바뀝니다. 화면이 없어도 모델이 제대로 도는지 Inspector로 먼저 확인하는 것입니다.

### 29-7 Grid Layout Group으로 칸 늘어놓기

칸 12개를 하나씩 손으로 배치하면 칸 크기를 바꿀 때마다 12개를 모두 다시 옮겨야 합니다. **Grid Layout Group**은 자식 UI를 바둑판처럼 같은 크기, 같은 간격으로 저절로 늘어놓는 컴포넌트입니다. 자식이 늘거나 줄어도 알아서 다시 줄을 세웁니다.

먼저 칸 하나의 프리팹을 만듭니다. `HUD` 아래에 **UI (Canvas) > Image**로 만든 뒤 프리팹으로 저장하고 씬에서 지웁니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `InventorySlotView` | 120×120 | Image, Source Image `WhiteSquare`, Image Type Simple, 어두운 회색 `#3A3340`. InventorySlotView (29-8) |
| └ `Icon` | stretch, 12 12 12 12 | Image, Source Image `WhiteSquare`, Preserve Aspect 켬 |
| └ `Count` | 앵커·피벗 오른쪽 아래, (-8, 8), 80×36 | Text - TextMeshPro, 크기 28, 오른쪽 정렬, 한글 폰트 에셋 |

`WhiteSquare`와 한글 폰트 에셋은 Chapter 21에서 가져온 것입니다. Image Type과 Preserve Aspect는 Source Image에 그림이 있어야 Inspector에 나타납니다. `Icon`의 그림은 실행하면 칸에 든 아이템의 아이콘으로 바뀝니다.

저장할 곳은 `Assets/_Lantern/Prefabs/UI`입니다. 이제 인벤토리 화면을 `HUD` 아래에 만듭니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `InventoryPanel` | 가운데, 600×520 | Image, 어두운 반투명 `#14101ACC`. InventoryView (29-8) |
| └ `Title` | 앵커 위 가운데, (0, -36), 400×48 | Text - TextMeshPro, "가방", 크기 36, 가운데 정렬, 한글 폰트 에셋 |
| └ `Grid` | 가운데, (0, -24), 516×384 | Grid Layout Group |

`Grid`의 Grid Layout Group은 이렇게 둡니다.

| 칸 | 값 | 뜻 |
|---|---|---|
| Cell Size | 120 × 120 | 자식 하나의 크기. 자식의 Width, Height를 덮어쓴다 |
| Spacing | 12 × 12 | 칸 사이 간격 |
| Start Corner / Start Axis | Upper Left / Horizontal | 왼쪽 위에서 시작해 가로로 먼저 채운다 |
| Constraint | Fixed Column Count, 4 | 한 줄에 4칸. 12칸이면 3줄 |

4칸 × 120 + 간격 3개 × 12 = 516, 3줄 × 120 + 간격 2개 × 12 = 384라서 `Grid`의 크기와 딱 맞습니다. 시험 삼아 슬롯 프리팹을 `Grid` 아래에 몇 개 끌어다 놓아 바둑판으로 서는지 보고 지웁니다. 실제 12칸은 코드가 만듭니다.

마지막으로 Hierarchy에서 `InventoryPanel` 이름 왼쪽의 체크를 꺼 **처음에는 꺼진 채** 둡니다. 29-9에서 Tab으로 켭니다.

![InventoryPanel과 Grid Layout Group: 1 Hierarchy의 InventoryPanel, Title, Grid, 2 Grid Layout Group의 Cell Size 120, Spacing 12, Constraint Fixed Column Count 4, 3 Scene 뷰에서 4칸 3줄로 선 슬롯](./img/29-grid-layout.png)

### 29-8 모델을 그리는 화면

칸 그림 하나는 받은 `InventorySlot`을 보여 주기만 합니다. `Scripts/UI`에 `InventorySlotView`를 만듭니다. 바로 뒤에 만드는 `InventoryView`를 쓰는 코드라서, 두 스크립트를 모두 만들어야 컴파일됩니다.

```csharp
using Lantern.Items;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>인벤토리 칸 하나의 그림. 아이콘과 개수를 보여 준다.</summary>
    public sealed class InventorySlotView : MonoBehaviour
    {
        [SerializeField] Image icon;
        [SerializeField] TMP_Text countText;

        InventoryView owner;
        int index;

        public void Setup(InventoryView owner, int index)
        {
            this.owner = owner;
            this.index = index;
        }

        public void Show(InventorySlot slot)
        {
            icon.enabled = !slot.IsEmpty;
            if (!slot.IsEmpty)
                icon.sprite = slot.Item.Icon;

            countText.text = !slot.IsEmpty && slot.Count > 1 ? slot.Count.ToString() : "";
        }
    }
}
```

화면 전체는 칸 그림 12개를 만들고, 모델이 바뀔 때마다 모두 다시 그립니다. 같은 폴더에 `InventoryView`를 만듭니다.

```csharp
using Lantern.Items;
using UnityEngine;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>인벤토리 화면. 모델의 칸을 칸 그림으로 보여 주고, 끌어 놓기를 모델에 전한다.</summary>
    public sealed class InventoryView : MonoBehaviour
    {
        [SerializeField] Inventory inventory;
        [SerializeField] InventorySlotView slotPrefab;
        [SerializeField] Transform grid;

        readonly InventorySlotView[] views = new InventorySlotView[Inventory.SlotCount];

        void Awake()
        {
            for (int i = 0; i < views.Length; i++)
            {
                views[i] = Instantiate(slotPrefab, grid);
                views[i].Setup(this, i);
            }
        }

        void OnEnable()
        {
            inventory.Changed += Refresh;
            Refresh();
        }

        void OnDisable() => inventory.Changed -= Refresh;

        void Refresh()
        {
            for (int i = 0; i < views.Length; i++)
                views[i].Show(inventory.GetSlot(i));
        }
    }
}
```

#### 코드 해석

- `Setup(owner, index)`: 칸 그림은 자기가 몇 번 칸인지와 누구에게 알릴지를 기억합니다. 29-10부터 끌어 놓기를 받으면 이 둘로 `InventoryView`에 알립니다.
- `icon.enabled = !slot.IsEmpty`: 빈 칸은 아이콘 Image를 꺼서 아무것도 안 그립니다.
- `slot.Count > 1 ? … : ""`: 한 개뿐이면 숫자를 쓰지 않습니다. 열쇠 위에 "1"이 붙어 있으면 거슬리기 때문입니다.
- `Instantiate(slotPrefab, grid)`: 두 번째 값으로 부모를 정해 `Grid`의 자식으로 만듭니다. 자식이 되는 순간 Grid Layout Group이 자리를 잡아 줍니다.
- `OnEnable`에서 구독하고 바로 `Refresh`: 화면이 꺼져 있는 동안 물약을 주웠어도, 켜지는 순간 지금 모델대로 다시 그립니다. 꺼져 있을 때는 구독하지 않으므로 보이지 않는 화면을 그리느라 시간을 쓰지 않습니다.

컴파일이 끝나면 `InventorySlotView`를 슬롯 프리팹 루트에 붙이고 Icon과 Count Text 칸에 자식을 넣습니다. `InventoryView`는 `InventoryPanel`에 붙이고, Inventory에 `Player`, Slot Prefab에 슬롯 프리팹, Grid에 `Grid`를 넣습니다.

### 29-9 Tab으로 열고 닫기

인벤토리를 열면 두 가지를 바꿔야 합니다. 첫째, 마우스 커서가 보여야 칸을 끌 수 있습니다. Chapter 06의 `CursorLock`을 끄면 커서가 풀립니다. 둘째, 칸을 누르는 왼쪽 버튼에 모험가가 칼을 휘두르면 안 되고, 마우스를 움직일 때 카메라가 돌아도 안 됩니다.

2D 과정 Chapter 33의 일시정지는 `PlayerInputReader`를 꺼서 기사의 입력을 막았습니다. Lantern에서는 이 방법이 통하지 않습니다. 이 게임의 `PlayerInputReader`는 `AttackPressed`처럼 물을 때마다 액션을 직접 읽고, 카메라를 돌리는 `Look` 액션은 `PlayerInputReader`가 아니라 Cinemachine이 읽기 때문입니다.

대신 **액션 맵**을 통째로 바꿉니다. 2D 과정 Chapter 06에서 액션 맵은 "게임 플레이 중", "메뉴 화면"처럼 상황별 액션 묶음이라고 배웠습니다. 인벤토리를 열면 `Gameplay` 묶음 전체를 끄고 `Menu` 묶음을 켭니다. 꺼진 액션은 값을 읽어도 0이고 눌림도 `false`라서 이동, 공격, 카메라가 한꺼번에 멈춥니다.

1. `LanternControls`를 열고 `Gameplay`에 `Inventory` 액션(Button, `Tab [Keyboard]`)을 만든다.
2. Action Maps의 **+**로 `Menu` 묶음을 만들고 `Close` 액션(Button, `Tab [Keyboard]`, `Escape [Keyboard]`)을 만든다. Chapter 30을 먼저 해서 `Menu`가 이미 있다면 그 안에 `Close`만 더한다.
3. **Save Asset**을 누른다.

`Scripts/UI`에 만들어 `HUD`에 붙입니다. `InventoryPanel`은 처음에 꺼져 있으므로 거기가 아니라 늘 켜져 있는 `HUD`에 둡니다.

```csharp
using Lantern.Core;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.UI
{
    /// <summary>인벤토리 화면을 열고 닫는다. 여는 동안 Gameplay 입력을 끄고 커서를 푼다.</summary>
    public sealed class InventoryScreen : MonoBehaviour
    {
        [SerializeField] InputActionReference openAction;
        [SerializeField] InputActionReference closeAction;
        [SerializeField] GameObject panel;
        [SerializeField] CursorLock cursorLock;

        public bool IsOpen => panel.activeSelf;

        void OnEnable() => openAction.action.Enable();

        void Update()
        {
            if (!IsOpen && openAction.action.WasPressedThisFrame())
                Open();
            else if (IsOpen && closeAction.action.WasPressedThisFrame())
                Close();
        }

        void Open()
        {
            panel.SetActive(true);
            openAction.action.actionMap.Disable();
            closeAction.action.actionMap.Enable();
            cursorLock.enabled = false;
        }

        void Close()
        {
            panel.SetActive(false);
            closeAction.action.actionMap.Disable();
            openAction.action.actionMap.Enable();
            cursorLock.enabled = true;
        }
    }
}
```

#### 코드 해석

- `action.actionMap`: 그 액션이 들어 있는 액션 맵입니다. `Disable()`하면 묶음 안의 액션이 모두 꺼지고, `Enable()`하면 모두 켜집니다.
- 여는 키와 닫는 키가 둘 다 Tab인데 다른 묶음에 있습니다. 열 때 `Gameplay`가 꺼지므로 `Gameplay/Inventory`로는 닫을 수 없어서, 켜져 있는 `Menu` 쪽에 닫는 액션을 따로 둡니다.
- `if … else if`: 한 프레임에 하나만 합니다. 연 프레임에 같은 Tab으로 바로 닫히지 않습니다. 다음 프레임에는 Tab이 "이번 프레임에 눌림"이 아니므로 열린 채로 있습니다.
- `cursorLock.enabled = false`: Chapter 06의 `CursorLock.OnDisable`이 커서를 풀고 보이게 합니다. 닫을 때 다시 켜면 `OnEnable`이 커서를 가둡니다.

칸을 채웁니다. Open Action에 `LanternControls/Gameplay/Inventory`, Close Action에 `LanternControls/Menu/Close`, Panel에 `InventoryPanel`, Cursor Lock에 `CM PlayerCamera`를 넣습니다. 실행해 Tab을 누르면 가방이 열리고 커서가 나타나는지, 그 상태에서 W나 왼쪽 버튼을 눌러도 모험가가 가만히 있는지, 마우스를 움직여도 카메라가 돌지 않는지, Tab이나 Esc로 닫히는지 확인합니다.

Chapter 30을 먼저 했다면 `HUD`의 `StageClear`에서 Turn Off에 이 `InventoryScreen`을 넣습니다. 가방을 연 채 클리어 화면이 떴을 때 가방을 닫으면 커서가 다시 갇혀 버튼을 누를 수 없기 때문입니다.

인벤토리를 열어도 시간은 그대로 흐릅니다. 해골이 다가오는 중에 가방을 열면 맞을 수 있습니다. 이 게임은 그 긴장을 남겨 두고, 멈추는 방법은 연습문제 3에서 생각해 봅니다.

### 29-10 끌기 이벤트 받기

UI 위에서 마우스를 누른 채 움직이는 것을 **드래그**(Drag)라고 합니다. 2D 과정 Chapter 31의 EventSystem은 버튼 클릭뿐 아니라 드래그도 UI에 알려 줍니다. 알림을 받으려면 정해진 **인터페이스**를 구현합니다. C# 과정 Chapter 13에서 배운 인터페이스 그대로, "이 함수들을 가지고 있겠다"는 약속입니다.

| 인터페이스 | 함수 | 불리는 때 |
|---|---|---|
| `IBeginDragHandler` | `OnBeginDrag` | 누른 채 조금 움직여 끌기가 시작된 순간, 처음 누른 오브젝트에서 |
| `IDragHandler` | `OnDrag` | 끌고 있는 동안 마우스가 움직일 때마다, 처음 누른 오브젝트에서 |
| `IEndDragHandler` | `OnEndDrag` | 버튼을 놓은 순간, 처음 누른 오브젝트에서 |

끌고 있는 동안에는 마우스를 따라다니는 아이콘이 있어야 무엇을 옮기는지 보입니다. `InventoryPanel`의 **맨 아래 자식**으로 **UI (Canvas) > Image** `DragIcon`을 96×96으로 만듭니다. 맨 아래 자식이라 칸들보다 위에 그려집니다.

`InventorySlotView`의 클래스 선언 줄과 맨 위 `using`을 바꾸고, 함수 셋을 더합니다.

```csharp
using UnityEngine.EventSystems;
```

```csharp
public sealed class InventorySlotView : MonoBehaviour, IBeginDragHandler, IDragHandler, IEndDragHandler
```

```csharp
public void OnBeginDrag(PointerEventData eventData) => owner.BeginDrag(index, eventData.position);
public void OnDrag(PointerEventData eventData) => owner.MoveDrag(eventData.position);
public void OnEndDrag(PointerEventData eventData) => owner.EndDrag();
```

`InventoryView`에는 끌리는 아이콘 칸과, 지금 끌고 있는 칸 번호를 더합니다.

```csharp
[SerializeField] Image dragIcon;

int dragFrom = -1;
```

```csharp
public void BeginDrag(int index, Vector2 position)
{
    InventorySlot slot = inventory.GetSlot(index);
    if (slot.IsEmpty)
        return;

    dragFrom = index;
    dragIcon.sprite = slot.Item.Icon;
    dragIcon.transform.position = position;
    dragIcon.enabled = true;
}

public void MoveDrag(Vector2 position)
{
    if (dragFrom >= 0)
        dragIcon.transform.position = position;
}

public void EndDrag()
{
    dragFrom = -1;
    dragIcon.enabled = false;
}
```

`Awake`의 맨 앞에 `dragIcon.enabled = false;`를, `OnDisable`에 `EndDrag();`를 더합니다. `OnDisable`은 한 줄짜리 `=>`였으므로 중괄호로 풀어 두 줄을 넣습니다.

`InventoryPanel`을 선택해 `InventoryView`의 Drag Icon에 `DragIcon`을 넣습니다. 비워 두면 `Awake`의 첫 줄에서 오류가 나 칸이 하나도 만들어지지 않습니다.

#### 코드 해석

- `PointerEventData`: EventSystem이 넘겨주는 마우스 정보입니다. `eventData.position`은 지금 마우스의 화면 위치(픽셀)입니다.
- `dragIcon.transform.position = position`: `HUD`는 Screen Space - Overlay라서 UI의 위치가 곧 화면 픽셀 위치입니다. 마우스 자리를 그대로 넣으면 아이콘이 마우스를 따라옵니다.
- `dragIcon.enabled`: 29-8의 `icon.enabled`처럼 Image 컴포넌트만 끄고 켜서 그림을 숨기고 보입니다.
- `dragFrom = -1`: 칸 번호는 0부터이므로 -1을 "아무것도 끌고 있지 않음"으로 씁니다. 빈 칸을 끌면 `BeginDrag`가 일찍 끝나 -1로 남고, `MoveDrag`도 아무것도 하지 않습니다.
- `OnDisable`의 `EndDrag()`: 끌고 있는 도중 Tab으로 가방을 닫아도 아이콘이 다음에 열 때 떠 있지 않게 합니다.

### 29-11 놓기와 Blocks Raycasts

이제 끌어 온 것을 다른 칸 **위에서 놓았다**는 알림이 필요합니다. 그 알림은 `IDropHandler`의 `OnDrop`이고, 처음 누른 칸이 아니라 **놓은 자리 아래에 있는** 칸에서 불립니다. `OnEndDrag`보다 먼저 불립니다.

```text
A 칸을 누르고 끌기 시작  → A.OnBeginDrag → 끌리는 아이콘 켜기
끌고 있는 동안         → A.OnDrag      → 아이콘이 마우스를 따라감
B 칸 위에서 놓기         → B.OnDrop      → inventory.Swap(A, B)
                        → A.OnEndDrag   → 아이콘 끄기
```

`InventorySlotView`의 선언 줄 끝에 `, IDropHandler`를 더하고 함수 하나를 더합니다.

```csharp
public void OnDrop(PointerEventData eventData) => owner.DropOn(index);
```

`InventoryView`에도 더합니다.

```csharp
public void DropOn(int index)
{
    if (dragFrom >= 0)
        inventory.Swap(dragFrom, index);
}
```

실행해 물약을 빈 칸으로 끌어 보면, 그대로는 **아무 일도 일어나지 않습니다.** EventSystem은 "마우스 아래에 무엇이 있나"를 화면에서 광선을 쏘듯 찾는데, 마우스 바로 아래에는 늘 끌리는 아이콘 `DragIcon`이 있습니다. 놓기 알림이 칸이 아니라 `DragIcon`에 가 버립니다.

그래서 끌리는 아이콘은 **광선에 잡히지 않게** 합니다. `DragIcon`에 **Canvas Group**을 붙이고 **Blocks Raycasts**를 끕니다. Chapter 22와 2D 과정 Chapter 29에서 투명도를 정할 때 쓴 그 컴포넌트입니다. Blocks Raycasts를 끄면 그 오브젝트와 자식 전체가 마우스 검사에서 빠져서, 광선이 아이콘을 지나 아래의 칸에 닿습니다. 같은 곳의 **Alpha**를 0.8로 두면 살짝 비쳐 보여 "끌고 있다"는 느낌이 납니다.

| DragIcon의 Canvas Group | 값 |
|---|---|
| Alpha | 0.8 |
| Interactable | 끔 |
| Blocks Raycasts | 끔 |

이제 다시 끌어 봅니다. 빈 칸에 놓으면 옮겨지고, 다른 아이템 칸에 놓으면 맞바꾸고, 물약 2개를 물약 4개 칸에 놓으면 한쪽이 5개로 가득 차고 1개가 남습니다. 칸 바깥에 놓으면 `OnDrop`이 불리지 않아 아무것도 바뀌지 않고, `OnEndDrag`만 불려 아이콘이 사라집니다.

![칸 끌어 놓기: 1 마우스를 따라오는 반투명 물약 아이콘, 2 원래 물약이 있던 칸, 3 놓으려는 빈 칸, 4 DragIcon의 Canvas Group에서 Blocks Raycasts가 꺼진 모습](./img/29-drag-drop.png)

### 29-12 툴팁

칸 위에 마우스를 올리면 아이템 이름과 설명이 뜨는 작은 창을 **툴팁**(Tooltip)이라고 합니다. 마우스가 올라오고 나가는 알림도 인터페이스로 받습니다. `IPointerEnterHandler`의 `OnPointerEnter`는 마우스가 그 UI 위로 들어온 순간, `IPointerExitHandler`의 `OnPointerExit`는 나간 순간 불립니다.

`InventoryPanel` 아래, `DragIcon` **바로 위**에 툴팁을 만듭니다. 툴팁보다 끌리는 아이콘이 위에 그려지게 하려는 순서입니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `Tooltip` | 피벗 (0, 1), 360×150 | Image 검정, Alpha 90%, Canvas Group(Blocks Raycasts 끔), ItemTooltip |
| └ `Name` | 앵커 위로 늘림, Left 16, Right 16, Pos Y -34, Height 44 | Text - TextMeshPro, 금색, 크기 30, 한글 폰트 에셋 |
| └ `Description` | stretch, 위 60 왼쪽·오른쪽·아래 16 | Text - TextMeshPro, 흰색, 크기 24, 자동 줄바꿈, 한글 폰트 에셋 |

피벗을 왼쪽 위 (0, 1)로 두면 툴팁의 왼쪽 위 모서리가 마우스 자리에 와서, 창이 마우스 오른쪽 아래로 펼쳐집니다. 툴팁도 Blocks Raycasts를 끄는 이유는 29-11과 같습니다. 툴팁이 마우스 아래에 깔리면 칸에서 마우스가 "나갔다"고 판단해 툴팁이 꺼졌다 켜지기를 되풀이합니다.

```csharp
using Lantern.Items;
using TMPro;
using UnityEngine;

namespace Lantern.UI
{
    /// <summary>아이템 이름과 설명을 보여 주는 작은 창.</summary>
    [RequireComponent(typeof(CanvasGroup))]
    public sealed class ItemTooltip : MonoBehaviour
    {
        [SerializeField] TMP_Text nameText;
        [SerializeField] TMP_Text descriptionText;

        CanvasGroup group;

        void Awake()
        {
            group = GetComponent<CanvasGroup>();
            Hide();
        }

        public void Show(ItemData item, Vector2 position)
        {
            nameText.text = item.DisplayName;
            descriptionText.text = item.Description;
            transform.position = position;
            group.alpha = 1f;
        }

        public void Hide() => group.alpha = 0f;
    }
}
```

`InventorySlotView`의 선언 줄에 `, IPointerEnterHandler, IPointerExitHandler`를 더하고 함수 둘을 더합니다.

```csharp
public void OnPointerEnter(PointerEventData eventData) => owner.ShowTooltip(index, eventData.position);
public void OnPointerExit(PointerEventData eventData) => owner.HideTooltip();
```

`InventoryView`에는 칸과 함수 둘을 더합니다.

```csharp
[SerializeField] ItemTooltip tooltip;
```

```csharp
public void ShowTooltip(int index, Vector2 position)
{
    InventorySlot slot = inventory.GetSlot(index);
    if (dragFrom >= 0 || slot.IsEmpty)
        return;

    tooltip.Show(slot.Item, position);
}

public void HideTooltip() => tooltip.Hide();
```

`OnDisable` 안과, `BeginDrag`의 `dragFrom = index;` 바로 아래에 `tooltip.Hide();`를 더합니다. 끌고 있는 동안과 가방을 닫을 때는 툴팁이 남지 않게 합니다.

#### 코드 해석

- `ShowTooltip`: 끌고 있거나 빈 칸이면 띄우지 않습니다.
- `group.alpha`: 툴팁은 오브젝트를 껐다 켜지 않고 Canvas Group의 투명도로 보였다 숨습니다. Chapter 22의 머리 위 체력바와 같은 방법입니다. 이미 Blocks Raycasts를 끄려고 붙인 Canvas Group을 함께 씁니다.

`InventoryView`의 Tooltip에 `Tooltip`을 넣고, `ItemTooltip`의 두 칸에 `Name`, `Description`을 넣습니다.

![툴팁: 1 마우스를 올린 물약 칸, 2 마우스 오른쪽 아래로 펼쳐진 툴팁의 금색 이름 '작은 물약', 3 그 아래 설명 글](./img/29-tooltip.png)

### 29-13 따라하기 — 숲에서 줍는 가방

1. `ItemData`를 만들고 `PotionSmall`, `Coin`, `TempleKey` 에셋과 아이콘 그림을 준비한다.
2. `InventorySlot`, `Inventory`를 만들고 `Add`, `Swap`까지 더한 뒤 `Player`에 `Inventory`를 붙인다. Slots의 Element 0에 `PotionSmall` 2개를 넣는다.
3. `ItemPickup`과 줍는 물건 프리팹 셋을 만들어 숲길에 놓는다. 실행해 Inspector의 Slots가 바뀌는지 본다.
4. 슬롯 프리팹, `InventoryPanel`, `Grid`(Grid Layout Group)를 만들고 `InventoryPanel`을 꺼 둔다.
5. `InventorySlotView`, `InventoryView`를 만들어 칸을 채운다.
6. `Inventory`, `Close` 액션과 `Menu` 액션 맵을 만들고 `InventoryScreen`을 `HUD`에 붙인다.
7. `DragIcon`과 `Tooltip`을 만들고 둘 다 Canvas Group의 Blocks Raycasts를 끈다. 끌기, 놓기, 툴팁 코드를 더한다.
8. 실행해 물약 넷과 금화 둘을 주운 뒤 Tab으로 열어, 처음 가진 2개와 합친 물약 6개가 5개와 1개로 나뉘어 담겼는지, 금화 숫자가 20인지 확인한다.
9. 칸을 끌어 빈 칸으로 옮기기, 다른 아이템과 맞바꾸기, 같은 물약끼리 합치기를 해 본다.
10. 가방을 연 채 W와 왼쪽 버튼을 눌러 모험가가 움직이지 않는지, 닫으면 커서가 다시 숨고 카메라가 도는지 확인한다.

아이템은 줍고, 칸에 담고, 끌어 옮기는 것까지 만들었습니다. 가방에 든 것을 게임을 껐다 켜도 남게 저장하는 일은 유니티 데이터베이스 과정에서 이 `Inventory`의 `GetSlot`과 `SetSlot`으로 이어서 합니다.

## 연습문제

### 1. Add 따라가기

0번 칸에 작은 물약 3개가 있고 나머지는 빈 칸입니다. 작은 물약의 Max Stack은 5입니다. `Add(PotionSmall, 4)`를 부른 뒤 0번, 1번, 2번 칸의 내용과 `Add`가 돌려주는 값을 쓰세요. 29-4의 두 `for`문 순서대로 따라갑니다.

<details><summary>정답</summary>

첫 번째 `for`가 0번 칸에 2개를 더해 5로 채우고, 남은 2개를 두 번째 `for`가 1번 빈 칸에 넣습니다.

```text
0번 물약 5, 1번 물약 2, 2번 빈 칸, Add는 true
```

</details>

### 2. 같은 물약끼리 합치기

0번 칸의 작은 물약 2개를 끌어 1번 칸의 작은 물약 4개 위에 놓았습니다. 그래서 `Swap(0, 1)`이 불립니다. Max Stack이 5일 때 0번 칸과 1번 칸의 개수를 쓰세요. 29-5의 합치는 갈래로 계산합니다.

<details><summary>정답</summary>

같은 아이템이라 1번에 들어갈 수 있는 5 - 4 = 1개만 옮깁니다.

```text
0번 칸 1개, 1번 칸 5개
```

</details>

### 3. 가방을 여는 동안 시간 멈추기

인벤토리를 여는 동안 게임 시간을 멈추려면 `InventoryScreen`의 어느 함수 두 곳에 무엇을 더하면 되는지 쓰세요. 2D 과정 Chapter 33의 `Time.timeScale`을 씁니다. 멈췄을 때 `DragIcon`이 마우스를 따라오는지와 그 이유도 쓰세요.

<details><summary>정답</summary>

`Open`에 `Time.timeScale = 0f;`, `Close`에 `Time.timeScale = 1f;`를 더합니다.

```csharp
void Open()
{
    panel.SetActive(true);
    openAction.action.actionMap.Disable();
    closeAction.action.actionMap.Enable();
    cursorLock.enabled = false;
    Time.timeScale = 0f;
}

void Close()
{
    panel.SetActive(false);
    closeAction.action.actionMap.Disable();
    openAction.action.actionMap.Enable();
    cursorLock.enabled = true;
    Time.timeScale = 1f;
}
```

아이콘은 따라옵니다. EventSystem은 게임 시간과 상관없이 매 프레임 마우스를 살펴 움직일 때마다 `OnDrag`를 부르고, 아이콘 위치를 `Time.deltaTime` 같은 시간 값으로 계산하지 않기 때문입니다.

</details>

---

[<< 이전 문서](./28-stamina-cooldown-hud.md) / [다음 문서 >>](./30-title-pause-clear.md)

[상위 문서로 돌아가기](./README.md)

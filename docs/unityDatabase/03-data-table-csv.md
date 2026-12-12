# Chapter 03 CSV와 ScriptableObject로 데이터 테이블

## 학습 목표

- 기획자가 표로 관리하는 데이터를 CSV 파일로 저장하고, CSV의 줄과 칸 규칙을 설명할 수 있다.
- `Split`, `Trim`, `int.TryParse`로 CSV 한 줄을 칸으로 나누고 숫자로 바꿀 수 있다.
- `TextAsset`으로 CSV를 읽고, 에디터 메뉴 스크립트로 표의 행마다 `ItemData` 에셋을 만들거나 고칠 수 있다.
- 칸 수가 틀리거나 숫자가 아닌 행을 건너뛰고 몇 번째 줄이 잘못됐는지 경고로 알릴 수 있다.

## 본문

### 03-1 기획자가 표 프로그램으로 쓰는 표

3D 과정 Chapter 29에서 작은 물약, 금화, 사원 열쇠를 `ItemData` 에셋으로 하나씩 만들었습니다. 아이템이 세 개일 때는 괜찮지만 쉰 개, 오백 개가 되면 Inspector에서 하나씩 클릭해 고치는 일이 너무 오래 걸립니다. "물약의 최대 개수를 모두 두 배로" 같은 수정도 에셋을 하나씩 열어야 합니다.

게임 회사에서 아이템, 몬스터 능력치, 상점 가격 같은 값을 정하는 사람은 보통 **기획자**입니다. 기획자는 이런 값을 Unity가 아니라 **구글 시트**나 엑셀 같은 표 프로그램에 한 줄에 하나씩 적어 관리합니다. 표로 보면 전체를 한눈에 비교할 수 있고, 열 하나를 통째로 고치거나 정렬하기도 쉽습니다.

| id | display_name | max_stack | icon | description |
|---|---|---|---|---|
| potion_small | 작은 물약 | 5 | Icon_PotionSmall | 체력을 조금 채워 주는 붉은 물약. |
| coin | 금화 | 99 | Icon_Coin | 사원에 흩어져 있던 옛 금화. |
| temple_key | 사원 열쇠 | 1 | Icon_TempleKey | 사원 안쪽 문을 여는 낡은 열쇠. |
| potion_large | 큰 물약 | 3 | Icon_PotionLarge | 체력을 많이 채워 주는 진한 물약. |
| bone | 뼈 조각 | 20 | Icon_Bone | 해골이 떨어뜨린 뼈. |

이렇게 게임의 정해진 값을 모아 둔 표를 **데이터 테이블**이라고 합니다. 기획자가 고친 표를 Unity로 가져와 `ItemData` 에셋으로 바꾸는 흐름을 만듭니다. 기획자는 표만 고치고, 메뉴 하나를 누르면 에셋이 표와 똑같아집니다.

Chapter 02의 저장 파일과 데이터 테이블은 하는 일이 다릅니다.

| 구분 | 저장 파일 | 데이터 테이블 |
|---|---|---|
| 누가 정하나 | 플레이어가 플레이하며 바꾼다 | 개발자와 기획자가 만들 때 정한다 |
| 어디에 있나 | 플레이어 PC의 `persistentDataPath` | 프로젝트의 `Assets` 안, 게임과 함께 빌드 |
| 예 | 지금 체력, 가진 물약 3개 | 물약의 회복량, 최대 5개까지 겹침 |

### 03-2 CSV 형식

구글 시트나 엑셀의 표는 그 프로그램만 제대로 읽을 수 있는 복잡한 형식이라 Unity에서 바로 읽기 어렵습니다. 그래서 표를 **CSV**로 저장해 넘깁니다. CSV는 "쉼표로 나눈 값"이라는 뜻으로, 표를 아래처럼 **한 행을 한 줄에, 칸과 칸 사이를 쉼표로** 적은 텍스트 파일입니다.

```text
id,display_name,max_stack,icon,description
potion_small,작은 물약,5,Icon_PotionSmall,체력을 조금 채워 주는 붉은 물약.
coin,금화,99,Icon_Coin,사원에 흩어져 있던 옛 금화.
temple_key,사원 열쇠,1,Icon_TempleKey,사원 안쪽 문을 여는 낡은 열쇠.
potion_large,큰 물약,3,Icon_PotionLarge,체력을 많이 채워 주는 진한 물약.
bone,뼈 조각,20,Icon_Bone,해골이 떨어뜨린 뼈.
```

첫 줄은 열 이름을 적은 **머리글**이고, 둘째 줄부터가 데이터입니다. 메모장으로도 열고 고칠 수 있습니다.

이 과정은 무료인 **구글 시트**로 표를 만듭니다. 03-1의 표를 시트에 적고 **파일 > 다운로드 > 쉼표로 구분된 값(.csv)**을 누르면 CSV 파일을 받습니다. 받은 파일의 이름은 `items.csv`로 바꿉니다. 구글 시트는 한글을 **UTF-8**로 저장하므로 Unity에서 글자가 깨지지 않습니다.

엑셀을 쓴다면 **파일 > 다른 이름으로 저장**에서 파일 형식을 **CSV UTF-8(쉼표로 분리)**로 고릅니다. 이름이 비슷한 **CSV(쉼표로 분리)**는 한글을 다른 방식으로 저장해서 Unity에서 글자가 깨져 보입니다. 메모장으로 직접 만들 때는 저장 창 아래의 인코딩이 **UTF-8**인지 확인합니다.

![구글 시트의 파일 메뉴: 1 파일 메뉴, 2 다운로드, 3 쉼표로 구분된 값(.csv)](./img/03-sheets-download-csv.png)

> **주의**: 이 장의 CSV는 칸 안에 쉼표를 쓰지 않는다는 약속으로 만듭니다. 설명에 `체력을 많이, 아주 많이`처럼 쉼표가 들어가면 구글 시트나 엑셀은 그 칸을 큰따옴표로 감싸 저장하는데, 이 장의 간단한 읽기 방법은 그것을 알아보지 못하고 칸을 하나 더 있는 것으로 셉니다. 03-8의 검사가 이런 줄을 찾아 알려 줍니다.

### 03-3 문자열 나누기: Split

CSV 한 줄을 읽으면 `"potion_small,작은 물약,5,..."` 같은 긴 문자열 하나입니다. 이것을 쉼표마다 잘라 칸 다섯 개로 만들어야 합니다. C# 과정 Chapter 07에서 공백으로 자를 때 쓴 문자열의 **`Split(',')`**은 괄호 안의 글자가 나올 때마다 문자열을 잘라, 조각들을 `string[]` 배열로 돌려줍니다. 작은따옴표 `','`는 글자 하나를 뜻합니다.

C# 콘솔 프로젝트를 하나 만들어 아래를 실행해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = "potion_small,작은 물약,5,Icon_PotionSmall,체력을 조금 채워 주는 붉은 물약.";
        string[] cells = line.Split(',');

        Console.WriteLine($"칸 수: {cells.Length}");
        for (int i = 0; i < cells.Length; i++)
        {
            Console.WriteLine($"[{i}] {cells[i]}");
        }

        string broken = "potion_large,큰 물약,3,Icon_PotionLarge,체력을 많이, 아주 많이 채워 준다.";
        Console.WriteLine($"쉼표가 더 있는 줄의 칸 수: {broken.Split(',').Length}");
    }
}
```

**예상 출력**

```text
칸 수: 5
[0] potion_small
[1] 작은 물약
[2] 5
[3] Icon_PotionSmall
[4] 체력을 조금 채워 주는 붉은 물약.
쉼표가 더 있는 줄의 칸 수: 6
```

**코드 해석**
- `line.Split(',')`: 쉼표 네 개에서 잘라 조각 다섯 개를 만듭니다. 쉼표 자신은 조각에 들어가지 않습니다.
- `cells[0]`이 id, `cells[2]`가 최대 개수입니다. 머리글의 열 순서와 배열 번호가 같습니다.
- `cells[2]`는 숫자처럼 보여도 아직 글자 `"5"`입니다. 숫자로 바꾸는 일은 03-4에서 합니다.
- 설명 안에 쉼표가 하나 더 있으면 칸이 6개가 됩니다. 칸 수를 세어 보면 잘못된 줄을 찾을 수 있습니다.

### 03-4 다듬고 숫자로 바꾸기: Trim과 int.TryParse

엑셀이나 메모장에서 저장한 파일은 줄 끝에 눈에 보이지 않는 글자가 붙어 있는 경우가 많습니다. Windows는 줄을 바꿀 때 `\r`과 `\n` 두 글자를 쓰는데, `\n`에서 줄을 나누면 `\r`이 줄 끝에 남습니다. 칸 앞뒤에 실수로 띄어쓰기가 들어가기도 합니다. C# 과정 Chapter 03에서 입력을 다듬을 때 쓴 문자열의 **`Trim()`**은 앞뒤의 띄어쓰기와 줄바꿈 글자를 모두 떼어 낸 새 문자열을 돌려줍니다.

숫자 칸은 C# 과정 Chapter 03의 `int.Parse`로 바꿀 수 있지만, 기획자가 `열`처럼 숫자가 아닌 글자를 적어 두면 예외가 나서 멈춥니다. 그래서 C# 과정 Chapter 08에서 배운 **`int.TryParse(글자, out int 결과)`**를 씁니다. 바꾸기에 성공하면 `true`를 돌려주고 `결과`에 숫자를 넣습니다. 실패하면 멈추지 않고 `false`를 돌려줍니다. C# 과정 Chapter 14의 `Enum.TryParse`, Chapter 20의 `TryGetValue`와 같은 모양입니다.

콘솔 프로젝트의 `Main`을 아래로 바꿔 실행해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string cell = "  10 ";
        string trimmed = cell.Trim();
        Console.WriteLine($"<{cell}> 길이 {cell.Length}");
        Console.WriteLine($"<{trimmed}> 길이 {trimmed.Length}");

        if (int.TryParse(trimmed, out int maxStack))
        {
            Console.WriteLine($"숫자로 바뀜: {maxStack + 1}");
        }

        if (int.TryParse("열", out int wrong))
        {
            Console.WriteLine("숫자로 바뀜");
        }
        else
        {
            Console.WriteLine($"숫자가 아님, wrong = {wrong}");
        }
    }
}
```

**예상 출력**

```text
<  10 > 길이 5
<10> 길이 2
숫자로 바뀜: 11
숫자가 아님, wrong = 0
```

**코드 해석**
- `<`, `>`는 앞뒤 공백이 보이도록 일부러 붙인 글자입니다. `Trim()` 뒤에는 공백 세 칸이 빠져 길이가 2가 됩니다.
- `int.TryParse(trimmed, out int maxStack)`: 성공했으므로 `maxStack`에 숫자 10이 들어 있고, 더하기가 됩니다.
- `"열"`은 바꿀 수 없어 `false`입니다. 이때 `wrong`에는 0이 들어갑니다. 실패했을 때의 0을 진짜 값으로 쓰지 않도록, 늘 `if`로 결과를 먼저 확인합니다.

| 방법 | 숫자가 아닌 글자를 만나면 | 이럴 때 |
|---|---|---|
| `int.Parse(글자)` | 예외가 나서 멈춘다 | 틀릴 수 없는 값. 직접 저장한 파일 |
| `int.TryParse(글자, out int 결과)` | `false`를 돌려주고 계속 간다 | 사람이 손으로 적은 표, 플레이어 입력 |

### 03-5 TextAsset으로 CSV 읽기

이제 Unity로 갑니다. `Assets/_Lantern/Data` 안에 `Tables` 폴더를 만들고, 03-2의 `items.csv`를 끌어다 넣습니다. Unity는 `.csv`, `.txt`, `.json` 같은 텍스트 파일을 **TextAsset**이라는 에셋으로 가져옵니다. Project 창에서 `items.csv`를 클릭하면 Inspector에 글이 그대로 보입니다.

TextAsset은 `[SerializeField] TextAsset table;` 칸에 끌어다 넣고 `table.text`로 글 전체를 `string`으로 읽습니다. 파일 경로를 따질 필요가 없고, 빌드할 때 게임 안에 함께 들어갑니다.

먼저 읽히는지만 확인합니다. `Scripts/Items`에 `ItemTablePreview`를 만들어 빈 오브젝트에 붙이고, **Table** 칸에 `items.csv`를 넣고 실행합니다.

```csharp
using UnityEngine;

namespace Lantern.Items
{
    /// <summary>CSV가 줄과 칸으로 잘 나뉘는지 보는 시험용.</summary>
    public sealed class ItemTablePreview : MonoBehaviour
    {
        [SerializeField] TextAsset table;

        void Start()
        {
            string[] lines = table.text.Split('\n');
            for (int i = 1; i < lines.Length; i++)
            {
                string line = lines[i].Trim();
                if (line.Length == 0)
                    continue;

                string[] cells = line.Split(',');
                Debug.Log($"{i + 1}번째 줄: {cells[0]} / {cells[1]} / 칸 {cells.Length}개");
            }
        }
    }
}
```

**예상 출력** (Console 창)

```text
2번째 줄: potion_small / 작은 물약 / 칸 5개
3번째 줄: coin / 금화 / 칸 5개
4번째 줄: temple_key / 사원 열쇠 / 칸 5개
5번째 줄: potion_large / 큰 물약 / 칸 5개
6번째 줄: bone / 뼈 조각 / 칸 5개
```

#### 코드 해석

- `table.text.Split('\n')`: 글 전체를 줄마다 자릅니다. 03-3의 쉼표 자리에 줄바꿈 글자를 넣은 것입니다.
- `for (int i = 1; ...)`: 0번 줄은 머리글이므로 1번부터 읽습니다.
- `if (line.Length == 0) continue;`: 파일 끝의 빈 줄처럼 아무것도 없는 줄은 건너뜁니다.
- `i + 1`: 배열 번호는 0부터, 메모장이나 구글 시트의 줄 번호는 1부터 셉니다. 기획자에게 알려 줄 때는 시트와 같은 번호로 말해야 찾기 쉽습니다.

한글이 `???`나 이상한 글자로 보이면 파일이 UTF-8로 저장되지 않은 것입니다. 03-2대로 구글 시트에서 다시 다운로드하거나, 엑셀이라면 CSV UTF-8로 다시 저장합니다. 확인이 끝나면 `ItemTablePreview`를 붙인 오브젝트를 지웁니다.

### 03-6 ItemCatalog: 아이디로 아이템 찾기

표를 에셋으로 바꾸기 전에, 만든 `ItemData`를 한곳에 모아 둘 목록이 필요합니다. Chapter 08과 Chapter 11에서 저장 파일에 적힌 `"potion_small"` 같은 아이디로 `ItemData`를 찾아야 하기 때문입니다. 아이템 전부를 담은 이런 목록을 **카탈로그**라고 부르겠습니다. 2D 과정 Chapter 10의 데이터 에셋처럼 ScriptableObject로 만들면 Project 창에 파일 하나로 둘 수 있습니다.

`Scripts/Items`에 `ItemCatalog`를 만듭니다.

```csharp
using System.Collections.Generic;
using UnityEngine;

namespace Lantern.Items
{
    /// <summary>게임의 모든 ItemData 목록. 저장 파일의 아이디로 아이템을 찾을 때 쓴다.</summary>
    [CreateAssetMenu(fileName = "ItemCatalog", menuName = "Lantern/Item Catalog")]
    public sealed class ItemCatalog : ScriptableObject
    {
        public List<ItemData> Items = new List<ItemData>();

        public ItemData Find(string id)
        {
            foreach (ItemData item in Items)
            {
                if (item != null && item.Id == id)
                    return item;
            }
            return null;
        }
    }
}
```

#### 코드 해석

- `List<ItemData> Items`: Inspector에서 칸을 늘려 손으로 넣을 수도 있지만, 03-7의 메뉴가 표를 읽으며 자동으로 채웁니다.
- `Find(id)`: 3D 과정 Chapter 29의 `ItemData.Id`가 같은 것을 찾아 돌려주고, 없으면 `null`입니다.
- `item != null`: 목록 칸이 비어 있거나 에셋을 지웠을 때 오류가 나지 않게 먼저 확인합니다.

`Assets/_Lantern/Data`에서 우클릭해 **Create > Lantern > Item Catalog**로 `ItemCatalog` 에셋을 만듭니다. 표에서 만드는 `ItemData` 에셋은 3D 과정 Chapter 29에서 만든 `Data/Items` 폴더에 들어갑니다.

그 폴더의 세 에셋 `PotionSmall`, `Coin`, `TempleKey`는 파일 이름을 각자의 Id와 똑같이 `potion_small`, `coin`, `temple_key`로 바꿔 둡니다. Project 창에서 에셋을 고르고 `F2`를 누르면 이름을 바꿀 수 있습니다. 03-7의 메뉴는 Id와 같은 이름의 파일을 찾아 고치므로, 이름을 맞춰 두면 새로 만들지 않고 이 에셋들을 그대로 고칩니다. Unity는 에셋을 이름이 아니라 안쪽의 고유 번호로 가리키므로, 이름을 바꿔도 Chapter 29의 `ItemPickup` 프리팹과 `Player`의 Slots 칸이 가리키던 에셋은 끊어지지 않습니다.

### 03-7 에디터 메뉴로 표를 에셋으로

표를 읽어 에셋을 만드는 일은 게임을 플레이할 때가 아니라 **만들 때** 한 번 하면 됩니다. 이런 일은 Unity 에디터의 위쪽 메뉴에 항목을 만들어 두고 누를 때 실행하게 합니다.

에디터를 위한 코드는 두 가지가 다릅니다. 첫째, 이름이 `Editor`인 폴더 안에 넣습니다. Unity는 `Editor` 폴더의 스크립트를 에디터에서만 쓰고 빌드한 게임에는 넣지 않습니다. 둘째, 에셋을 만들고 고치는 기능이 `UnityEditor` 이름 공간에 들어 있습니다. 이 이름 공간은 빌드한 게임에는 없으므로 `Editor` 폴더 밖에서 쓰면 빌드가 실패합니다.

| 기능 | 뜻 |
|---|---|
| `[MenuItem("Lantern/Import Item Table")]` | 바로 아래 `static` 함수를 위쪽 메뉴 **Lantern > Import Item Table**에 단다 |
| `AssetDatabase.LoadAssetAtPath<타입>(경로)` | `Assets/...` 경로의 에셋을 읽는다. 없으면 `null` |
| `ScriptableObject.CreateInstance<타입>()` | ScriptableObject 객체를 새로 만든다. 아직 파일은 아니다 |
| `AssetDatabase.CreateAsset(객체, 경로)` | 만든 객체를 `.asset` 파일로 저장한다 |
| `EditorUtility.SetDirty(에셋)` | 코드로 값을 바꾼 에셋에 "바뀌었음" 표시를 단다 |
| `AssetDatabase.SaveAssets()` | 표시가 달린 에셋을 모두 파일에 기록한다 |

`Assets/_Lantern/Scripts`에 `Editor` 폴더를 만들고 그 안에 `ItemTableImporter`를 만듭니다. 03-5의 줄 나누기를 바탕으로, 줄마다 에셋을 찾거나 만들어 값을 넣습니다. 잘못된 줄을 거르는 부분은 03-8에서 따로 봅니다.

```csharp
using System.Collections.Generic;
using Lantern.Items;
using UnityEditor;
using UnityEngine;

namespace Lantern.EditorTools
{
    /// <summary>items.csv를 읽어 ItemData 에셋을 만들거나 고치고, ItemCatalog를 채운다.</summary>
    public static class ItemTableImporter
    {
        const string TablePath = "Assets/_Lantern/Data/Tables/items.csv";
        const string ItemFolder = "Assets/_Lantern/Data/Items";
        const string CatalogPath = "Assets/_Lantern/Data/ItemCatalog.asset";
        const string IconFolder = "Assets/_Lantern/Textures/Items";
        const int ColumnCount = 5;

        [MenuItem("Lantern/Import Item Table")]
        static void Import()
        {
            TextAsset table = AssetDatabase.LoadAssetAtPath<TextAsset>(TablePath);
            ItemCatalog catalog = AssetDatabase.LoadAssetAtPath<ItemCatalog>(CatalogPath);
            if (table == null || catalog == null)
            {
                Debug.LogError($"표나 카탈로그가 없습니다. {TablePath}, {CatalogPath}를 확인하세요.");
                return;
            }

            catalog.Items.Clear();
            HashSet<string> seenIds = new HashSet<string>();
            string[] lines = table.text.Split('\n');

            for (int i = 1; i < lines.Length; i++)
            {
                string line = lines[i].Trim();
                if (line.Length == 0)
                    continue;

                int lineNumber = i + 1;
                string[] cells = line.Split(',');
                if (!IsValidRow(cells, lineNumber, seenIds, out int maxStack))
                    continue;

                string id = cells[0].Trim();
                seenIds.Add(id);

                ItemData item = LoadOrCreate(id);
                item.Id = id;
                item.DisplayName = cells[1].Trim();
                item.MaxStack = maxStack;
                item.Description = cells[4].Trim();

                string iconName = cells[3].Trim();
                Sprite icon = AssetDatabase.LoadAssetAtPath<Sprite>($"{IconFolder}/{iconName}.png");
                if (icon != null)
                    item.Icon = icon;
                else
                    Warn(lineNumber, $"아이콘 그림을 찾지 못해 원래 아이콘을 둡니다: {iconName}.png");

                EditorUtility.SetDirty(item);
                catalog.Items.Add(item);
            }

            EditorUtility.SetDirty(catalog);
            AssetDatabase.SaveAssets();
            Debug.Log($"아이템 표 가져오기 끝: {catalog.Items.Count}개");
        }

        static ItemData LoadOrCreate(string id)
        {
            string path = $"{ItemFolder}/{id}.asset";
            ItemData item = AssetDatabase.LoadAssetAtPath<ItemData>(path);
            if (item == null)
            {
                item = ScriptableObject.CreateInstance<ItemData>();
                AssetDatabase.CreateAsset(item, path);
            }
            return item;
        }

        // 03-8에서 내용을 채운다.
        static bool IsValidRow(string[] cells, int lineNumber, HashSet<string> seenIds, out int maxStack)
        {
            maxStack = int.Parse(cells[2].Trim());
            return true;
        }

        static void Warn(int lineNumber, string message)
        {
            Debug.LogWarning($"items.csv {lineNumber}번째 줄: {message}");
        }
    }
}
```

#### 코드 해석

- `namespace Lantern.EditorTools`: 에디터용 코드는 게임 코드와 이름 공간을 나눠 둡니다. `Lantern.Editor`처럼 짓지 않는 이유는 Unity의 `UnityEditor.Editor` 클래스 이름과 헷갈리기 때문입니다.
- `public static class`와 `static void Import()`: 메뉴에 다는 함수는 오브젝트에 붙지 않으므로 `static`이어야 합니다.
- `LoadOrCreate(id)`: `Items/potion_small.asset`처럼 **파일 이름을 id로** 정해 둡니다. 이미 있으면 그 에셋을 고치고, 없을 때만 새로 만듭니다. 그래서 메뉴를 몇 번 눌러도 에셋이 겹쳐 생기지 않고, 다른 곳에서 이 에셋을 가리키던 칸도 끊어지지 않습니다.
- `catalog.Items.Clear()` 뒤 다시 채우기: 표에서 지운 아이템은 카탈로그에서도 빠집니다. 에셋 파일은 지우지 않으므로, 필요 없으면 직접 지웁니다.
- 아이콘: Chapter 29에서 아이콘 그림을 넣은 `Textures/Items` 폴더에서 `아이콘이름.png`를 찾습니다. 새로 더한 `Icon_PotionLarge.png`, `Icon_Bone.png`도 Chapter 29처럼 그림판으로 64×64 단색 사각형을 그려 이 폴더에 넣고 Texture Type을 `Sprite (2D and UI)`로 바꿔 둡니다. 찾지 못하면 경고만 남기고 원래 아이콘을 그대로 둡니다.
- `SetDirty`와 `SaveAssets`: 코드로 에셋의 필드를 바꾸면 Unity는 바뀐 줄 모를 수 있습니다. 표시를 달고 한꺼번에 저장해야 에디터를 껐다 켜도 값이 남습니다.
- `IsValidRow`는 지금은 숫자만 바꾸고 늘 `true`입니다. 칸 수, 빈 id, 겹친 id 검사를 03-8에서 넣습니다.

스크립트를 저장하고 컴파일이 끝나면 Unity 위쪽 메뉴에 **Lantern**이 생깁니다. **Lantern > Import Item Table**을 누릅니다.

**예상 출력** (Console 창, 아이콘 그림을 아직 넣지 않았다면 경고가 함께 나옴)

```text
아이템 표 가져오기 끝: 5개
```

![표를 가져온 뒤의 Unity: 1 Data/Items 폴더의 potion_small, coin, temple_key와 새로 생긴 potion_large, bone 에셋, 2 potion_small 에셋 Inspector의 Id, Display Name, Max Stack, Description 값](./img/03-import-menu.png)

이제 `items.csv`에서 `potion_small`의 최대 개수를 5에서 10으로 고쳐 저장하고, Unity로 돌아와 메뉴를 다시 누릅니다. `potion_small` 에셋의 Max Stack이 10으로 바뀌어 있으면 성공입니다. Chapter 29의 인벤토리에서 작은 물약이 이제 한 칸에 10개까지 겹쳐 담깁니다.

### 03-8 잘못된 행 처리

사람이 손으로 쓰는 표에는 실수가 섞입니다. 칸을 하나 빠뜨리거나, 숫자 칸에 글자를 적거나, 같은 id를 두 번 쓰기도 합니다. 지금의 `IsValidRow`는 숫자 칸에 글자가 있으면 `int.Parse`에서 예외가 나서 가져오기 전체가 멈춥니다. 잘못된 줄 하나 때문에 나머지 줄까지 못 들어오면 곤란합니다.

잘못된 줄은 **건너뛰고, 몇 번째 줄이 왜 잘못됐는지 경고를 남기는** 방식으로 바꿉니다. 기획자는 경고를 보고 시트에서 그 줄만 고치면 됩니다. `IsValidRow`를 아래처럼 채웁니다.

```csharp
static bool IsValidRow(string[] cells, int lineNumber, HashSet<string> seenIds, out int maxStack)
{
    maxStack = 0;

    if (cells.Length != ColumnCount)
    {
        Warn(lineNumber, $"칸이 {cells.Length}개입니다. {ColumnCount}개여야 합니다. 칸 안에 쉼표가 있는지 확인하세요.");
        return false;
    }

    string id = cells[0].Trim();
    if (id.Length == 0)
    {
        Warn(lineNumber, "id가 비어 있습니다.");
        return false;
    }
    if (seenIds.Contains(id))
    {
        Warn(lineNumber, $"id가 앞줄과 겹칩니다: {id}");
        return false;
    }

    if (!int.TryParse(cells[2].Trim(), out maxStack) || maxStack < 1)
    {
        Warn(lineNumber, $"max_stack은 1 이상의 정수여야 합니다: {cells[2]}");
        return false;
    }

    return true;
}
```

#### 코드 해석

- `out int maxStack`: 검사하며 바꾼 숫자를 돌려주려고 `out`을 씁니다. `out` 매개변수는 어느 길로 함수를 나가든 값을 넣어야 하므로 맨 앞에서 0을 넣어 둡니다.
- `cells.Length != ColumnCount`: 칸이 모자라거나 남는 줄입니다. 03-2의 주의처럼 칸 안의 쉼표가 가장 흔한 원인이라 경고에 적어 둡니다.
- `seenIds`: C# 과정 Chapter 20의 `HashSet`입니다. 앞에서 받은 id를 넣어 두고, 같은 id가 또 나오면 뒷줄을 버립니다. 같은 id가 둘이면 에셋 하나를 두 번 덮어써 앞줄 값이 사라지기 때문입니다.
- `!int.TryParse(...) || maxStack < 1`: 숫자가 아니거나, 숫자여도 0 이하면 잘못입니다. 최대 개수가 0인 아이템은 하나도 가질 수 없습니다.

시험해 봅니다. `items.csv` 끝에 아래 세 줄을 더해 저장하고 메뉴를 누릅니다.

```text
arrow,화살,아흔아홉,Icon_Arrow,석궁에 쓴다.
bone,뼈 조각,20,Icon_Bone,같은 id.
gem,보석,99,Icon_Gem
```

**예상 출력** (Console 창, 아이콘 경고는 빼고 적음)

```text
items.csv 7번째 줄: max_stack은 1 이상의 정수여야 합니다: 아흔아홉
items.csv 8번째 줄: id가 앞줄과 겹칩니다: bone
items.csv 9번째 줄: 칸이 4개입니다. 5개여야 합니다. 칸 안에 쉼표가 있는지 확인하세요.
아이템 표 가져오기 끝: 5개
```

세 줄이 모두 경고와 함께 빠지고, 원래 다섯 아이템은 그대로 들어옵니다. 확인했으면 세 줄을 지웁니다.

### 03-9 따라하기 — 아이템 표

1. 03-2의 표를 구글 시트에 적고 CSV로 다운로드해 `items.csv`로 이름을 바꾼다.
2. 03-3, 03-4의 콘솔 예제로 `Split`, `Trim`, `int.TryParse`를 확인한다.
3. `Assets/_Lantern/Data/Tables`에 `items.csv`를 넣고, 03-5의 `ItemTablePreview`로 한글이 깨지지 않고 칸이 5개씩 나오는지 확인한 뒤 지운다.
4. `ItemCatalog` 스크립트와 에셋을 만들고, Chapter 29의 세 `ItemData` 에셋 이름을 Id로 바꾼다.
5. `Scripts/Editor/ItemTableImporter.cs`를 03-7, 03-8대로 만들고 **Lantern > Import Item Table**을 누른다. `Data/Items`에 에셋이 다섯 개가 되고, 카탈로그 목록이 5칸인지 확인한다. 세 에셋의 이름을 Id로 바꾸지 않았다면 같은 아이템이 두 벌 생기므로, 새로 생긴 쪽을 지우고 이름을 바꾼 뒤 다시 누른다.
6. 표에서 값을 하나 고치고 다시 가져와 에셋이 따라 바뀌는지 확인한다.
7. 03-8의 잘못된 세 줄을 넣어 경고가 줄 번호와 함께 나오는지 확인하고 지운다.

표를 파일 하나로 다루는 방식은 행이 많아지거나 여러 사람이 함께 고치기 시작하면 한계가 옵니다. 표를 전문으로 저장하고 찾아 주는 데이터베이스는 Chapter 04에서 다룹니다.

## 연습문제

### 1. 마지막 쉼표 뒤의 칸

아래 CSV 줄을 `Split(',')`으로 나누면 칸이 몇 개가 되는지, `cells[2]`는 무엇인지 쓰세요.

```text
key_gate,성문 열쇠,1,key_gate,
```

- 입력: 위 한 줄
- 출력: 두 줄. 예 `칸 수: ...`
- 조건: 마지막 쉼표 뒤가 비어 있어도 칸으로 센다는 점을 확인하려면 03-3 콘솔 예제에 넣어 실행해 볼 것

<details><summary>정답</summary>

칸 수는 5입니다. 마지막 칸은 빈 문자열입니다. `cells[2]`는 `"1"`입니다.

</details>

### 2. 표의 줄 검사

아래 표의 각 줄이 03-8의 검사를 통과하는지 쓰고, 통과하지 못하면 어떤 경고가 나오는지 쓰세요. 표의 첫 줄은 머리글이고 줄 번호는 1부터 셉니다.

```text
id,display_name,max_stack,icon,description
potion_small,작은 물약,5,Icon_PotionSmall,체력을 조금 채워 주는 붉은 물약.
,이름 없는 물건,1,none,id가 없다
scroll_fire,불꽃 두루마리,0,scroll_fire,화염구를 한 번 쓴다
```

- 입력: 위 표
- 출력: 줄마다 한 줄
- 조건: 줄 번호를 경고 문장과 같은 방식으로 적을 것

<details><summary>정답</summary>

2번째 줄은 통과합니다. 3번째 줄은 `items.csv 3번째 줄: id가 비어 있습니다.`가 나옵니다. 4번째 줄은 숫자이지만 1보다 작으므로 `items.csv 4번째 줄: max_stack은 1 이상의 정수여야 합니다: 0`이 나옵니다.

</details>

### 3. 적 능력치 표 가져오기

적 능력치 표 `enemies.csv`를 읽어 3D 과정 Chapter 20의 `EnemyData` 에셋을 고치는 메뉴 **Lantern > Import Enemy Table**을 만드세요. 표는 `id,chase_speed,attack_range,attack_damage` 네 칸이고, `id`는 `Assets/_Lantern/Data`에 있는 에셋 파일 이름입니다. 예 `SkeletonWarriorData,4,1.8,10`

- 입력: `Assets/_Lantern/Data/Tables/enemies.csv`
- 출력: 고친 에셋의 `ChaseSpeed`, `AttackRange`, `AttackDamage`가 표와 같아짐. Console에 `적 표 가져오기 끝: N개`
- 조건: 에셋이 없으면 새로 만들지 말고 경고 후 건너뛸 것. 소수 칸은 `float.TryParse`, 정수 칸은 `int.TryParse`로 검사할 것. `float.TryParse(글자, out float 결과)`는 C# 과정 Chapter 08의 `double.TryParse`와 같은 모양이고 `float`로 돌려줍니다

<details><summary>정답</summary>

`ItemTableImporter`를 복사해 `ColumnCount = 4`로 바꾸고, `LoadOrCreate` 대신 `AssetDatabase.LoadAssetAtPath<EnemyData>`로 읽어 없으면 경고 후 건너뜁니다. 칸마다 `TryParse`로 검사한 뒤 값을 넣고 `SetDirty`, 끝에 `SaveAssets`를 부릅니다. `Scripts/Editor/EnemyTableImporter.cs`에 둡니다.

```csharp
using Lantern.Enemies;
using UnityEditor;
using UnityEngine;

namespace Lantern.EditorTools
{
    /// <summary>enemies.csv를 읽어 기존 EnemyData 에셋의 값을 고친다.</summary>
    public static class EnemyTableImporter
    {
        const string TablePath = "Assets/_Lantern/Data/Tables/enemies.csv";
        const string DataFolder = "Assets/_Lantern/Data";
        const int ColumnCount = 4;

        [MenuItem("Lantern/Import Enemy Table")]
        static void Import()
        {
            TextAsset table = AssetDatabase.LoadAssetAtPath<TextAsset>(TablePath);
            if (table == null)
            {
                Debug.LogError($"표가 없습니다. {TablePath}를 확인하세요.");
                return;
            }

            int count = 0;
            string[] lines = table.text.Split('\n');

            for (int i = 1; i < lines.Length; i++)
            {
                string line = lines[i].Trim();
                if (line.Length == 0)
                    continue;

                int lineNumber = i + 1;
                string[] cells = line.Split(',');
                if (cells.Length != ColumnCount)
                {
                    Warn(lineNumber, $"칸이 {cells.Length}개입니다. {ColumnCount}개여야 합니다.");
                    continue;
                }

                string id = cells[0].Trim();
                if (id.Length == 0)
                {
                    Warn(lineNumber, "id가 비어 있습니다.");
                    continue;
                }

                if (!float.TryParse(cells[1].Trim(), out float chaseSpeed))
                {
                    Warn(lineNumber, $"chase_speed는 숫자여야 합니다: {cells[1]}");
                    continue;
                }
                if (!float.TryParse(cells[2].Trim(), out float attackRange))
                {
                    Warn(lineNumber, $"attack_range는 숫자여야 합니다: {cells[2]}");
                    continue;
                }
                if (!int.TryParse(cells[3].Trim(), out int attackDamage))
                {
                    Warn(lineNumber, $"attack_damage는 정수여야 합니다: {cells[3]}");
                    continue;
                }

                EnemyData data = AssetDatabase.LoadAssetAtPath<EnemyData>($"{DataFolder}/{id}.asset");
                if (data == null)
                {
                    Warn(lineNumber, $"에셋을 찾지 못했습니다: {id}.asset");
                    continue;
                }

                data.ChaseSpeed = chaseSpeed;
                data.AttackRange = attackRange;
                data.AttackDamage = attackDamage;
                EditorUtility.SetDirty(data);
                count++;
            }

            AssetDatabase.SaveAssets();
            Debug.Log($"적 표 가져오기 끝: {count}개");
        }

        static void Warn(int lineNumber, string message)
        {
            Debug.LogWarning($"enemies.csv {lineNumber}번째 줄: {message}");
        }
    }
}
```

표는 사람이 고치므로 늘 틀릴 수 있다고 보고, `TryParse`와 칸 수 검사로 잘못된 줄만 건너뛴 뒤 줄 번호로 알립니다. 에셋 파일 이름을 id로 정해 두면 다시 가져와도 겹치지 않습니다.

</details>

---

[<< 이전 문서](./02-json-save-load.md) / [다음 문서 >>](./04-relational-db-select.md)

[상위 문서로 돌아가기](./README.md)

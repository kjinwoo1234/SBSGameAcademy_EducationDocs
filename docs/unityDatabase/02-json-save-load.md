# Chapter 02 JsonUtility로 세이브·로드

## 학습 목표

- JSON 글의 객체, 키와 값, 배열을 읽고 어떤 데이터인지 설명할 수 있다.
- `[System.Serializable]` 저장용 클래스를 만들고 `JsonUtility.ToJson`, `JsonUtility.FromJson`으로 글과 객체를 서로 바꿀 수 있다.
- 저장 슬롯 번호로 파일을 나누고, 저장 파일에 버전 번호를 넣어 옛 파일을 알아볼 수 있다.
- 깨진 저장 파일을 `try-catch`로 처리해 게임이 멈추지 않게 할 수 있다.

## 본문

### 02-1 JSON 읽기

Chapter 01의 문제 3에서 이름과 동전 두 값을 두 줄로 저장했습니다. 값이 열 개, 스무 개로 늘어나면 "일곱째 줄은 무엇이었지" 하고 줄 순서를 외워야 하고, 중간에 값 하나를 끼워 넣으면 그 뒤 줄이 모두 밀립니다. 값마다 **이름표**를 붙여 적으면 순서와 상관없이 읽을 수 있습니다.

이름표를 붙여 데이터를 글로 적는 약속 가운데 가장 널리 쓰는 것이 **JSON**입니다. 사람이 메모장으로 읽을 수 있고, 거의 모든 프로그래밍 언어가 읽고 쓸 수 있습니다. 아래는 플레이어 한 명을 JSON으로 적은 모습입니다. 코드가 아니라 데이터이므로 눈으로 읽어 봅니다.

```json
{
    "Name": "Arin",
    "Level": 5,
    "Gold": 120,
    "HasLantern": true,
    "ItemIds": ["potion_small", "coin"],
    "Position": { "x": 1.5, "y": 0.0, "z": -3.0 }
}
```

| 모양 | 이름 | 뜻 |
|---|---|---|
| `{ ... }` | 객체 | 이름표 붙은 값들의 묶음. 클래스 하나에 해당 |
| `"Name": "Arin"` | 키와 값 | 콜론 왼쪽이 이름표(키), 오른쪽이 값. 키는 늘 큰따옴표로 감싼다 |
| `"Arin"` | 문자열 | 큰따옴표로 감싼 글자 |
| `5`, `-3.0` | 숫자 | 따옴표 없이 적는다. 소수도 된다 |
| `true`, `false` | 참·거짓 | `bool` 값 |
| `[ ... ]` | 배열 | 값 여러 개를 순서대로 늘어놓은 것. 배열이나 `List`에 해당 |

값과 값 사이는 쉼표로 나누고, 마지막 값 뒤에는 쉼표를 두지 않습니다. `Position`처럼 객체 안에 객체를 넣을 수도 있습니다. 줄바꿈과 들여쓰기는 사람이 읽기 좋게 넣은 것이라, 한 줄로 이어 붙여 적어도 같은 JSON입니다.

### 02-2 저장용 클래스와 [System.Serializable]

C# 객체를 JSON 글로 바꾸는 일을 **직렬화**(Serialize), JSON 글을 다시 객체로 되돌리는 일을 **역직렬화**(Deserialize)라고 합니다. 객체의 값들을 한 줄로 늘어놓은 글로 바꾼다는 뜻입니다. Unity에는 이 일을 해 주는 **`JsonUtility`**가 들어 있습니다.

JsonUtility로 바꿀 클래스는 2D 과정 Chapter 18의 공격 데이터처럼 `[System.Serializable]`을 붙인 일반 클래스로 만듭니다. Inspector에 펼쳐 보여 줄 때 쓰던 그 표시가, "이 클래스의 필드를 글로 바꿔도 된다"는 허락으로도 쓰입니다. 저장할 값만 모은 이런 클래스를 **저장용 클래스**라고 부르겠습니다.

`Scripts/Save`에 `PlayerSave` 스크립트를 만들고 아래처럼 적습니다. 컴포넌트가 아니므로 `MonoBehaviour`를 상속하지 않습니다.

```csharp
namespace Lantern.Save
{
    /// <summary>JSON 연습용 저장 데이터.</summary>
    [System.Serializable]
    public class PlayerSave
    {
        public string Name;
        public int Level;
        public int Gold;
    }
}
```

#### 코드 해석

- `[System.Serializable]`: `using System;`을 쓰지 않고 이름 공간째 적었습니다. `using System;`이 있다면 `[Serializable]`로 줄여도 됩니다.
- `public string Name;`: JsonUtility는 **public 필드**를 저장합니다. 필드 이름이 그대로 JSON의 키가 됩니다.

JsonUtility가 저장하는 것과 저장하지 않는 것은 Inspector에 보이는 것과 거의 같습니다.

| 저장한다 | 저장하지 않는다 |
|---|---|
| `public` 필드, `[SerializeField]`를 붙인 `private` 필드 | 속성(`{ get; set; }`), `static` 필드, `const` |
| `int`, `float`, `bool`, `string`, `enum` | `Dictionary` |
| `[System.Serializable]`을 붙인 다른 클래스 필드 | 붙이지 않은 클래스 필드 |
| 배열, `List` | 배열이나 `List` 하나만 통째로 넘긴 것 |
| `Vector3`, `Quaternion`, `Color` 같은 Unity 기본 타입 | |

### 02-3 객체를 JSON으로: ToJson

**`JsonUtility.ToJson(객체)`**는 객체를 JSON 글로 바꿔 `string`으로 돌려줍니다. 두 번째 값에 `true`를 넘기면 사람이 읽기 좋게 줄을 바꾸고 들여쓴 글을 만듭니다.

`Scripts/Save`에 `JsonSaveTester`를 만들어 `SaveTester` 오브젝트에 붙입니다. Chapter 01의 `CoinSaveTester`는 오브젝트에서 떼어 둡니다.

```csharp
using UnityEngine;

namespace Lantern.Save
{
    /// <summary>JSON 시험용.</summary>
    public sealed class JsonSaveTester : MonoBehaviour
    {
        void Start()
        {
            PlayerSave save = new PlayerSave();
            save.Name = "Arin";
            save.Level = 5;
            save.Gold = 120;

            Debug.Log(JsonUtility.ToJson(save));
            Debug.Log(JsonUtility.ToJson(save, true));
        }
    }
}
```

**예상 출력** (Console 창)

```text
{"Name":"Arin","Level":5,"Gold":120}
{
    "Name": "Arin",
    "Level": 5,
    "Gold": 120
}
```

#### 코드 해석

- `JsonUtility.ToJson(save)`: 띄어쓰기 없이 한 줄로 만듭니다. 크기가 작아 다른 프로그램에 보낼 때 씁니다.
- `JsonUtility.ToJson(save, true)`: 들여쓰기한 글을 만듭니다. 저장 파일을 메모장으로 열어 볼 일이 많으므로 이 과정의 저장 파일은 이 모양으로 씁니다.
- 키의 순서는 클래스에 필드를 적은 순서입니다.

### 02-4 JSON을 객체로: FromJson

반대로 **`JsonUtility.FromJson<클래스>(글)`**은 JSON 글을 읽어 그 클래스의 새 객체를 만들어 돌려줍니다. `< >` 안에 무엇으로 되돌릴지 적는 모양은 C# 과정 Chapter 18의 제네릭 메서드와 같습니다.

`JsonSaveTester`의 `Start`를 아래로 바꿔 실행합니다. 코드 안에서 JSON 글을 적을 때는 큰따옴표 앞에 `\`를 붙여 `\"`로 적습니다.

```csharp
void Start()
{
    string json = "{\"Name\":\"Doyun\",\"Level\":8,\"Gold\":40}";
    PlayerSave loaded = JsonUtility.FromJson<PlayerSave>(json);
    Debug.Log($"{loaded.Name} 레벨 {loaded.Level}, 금화 {loaded.Gold}");

    string oldJson = "{\"Name\":\"Seoa\",\"Level\":3,\"Exp\":75}";
    PlayerSave old = JsonUtility.FromJson<PlayerSave>(oldJson);
    Debug.Log($"{old.Name} 레벨 {old.Level}, 금화 {old.Gold}");
}
```

**예상 출력** (Console 창)

```text
Doyun 레벨 8, 금화 40
Seoa 레벨 3, 금화 0
```

#### 코드 해석

- 첫 JSON은 세 키가 모두 있어 그대로 들어갑니다.
- 둘째 JSON에는 `Gold`가 없고, 클래스에 없는 `Exp`가 있습니다. **없는 키**는 그 필드의 처음 값으로 남고, **모르는 키**는 조용히 무시됩니다. 오류가 나지 않는다는 점이 편하기도 하지만, 키 이름을 틀리게 적어도 아무도 알려 주지 않는다는 뜻이기도 합니다.
- `int`의 처음 값은 0이라 `금화 0`입니다. 필드에 `public int Gold = 10;`처럼 처음 값을 적어 두었다면 10이 됩니다.

### 02-5 배열과 List 저장

인벤토리처럼 여러 개인 데이터는 `List`로 둡니다. 아이템 하나가 아이디와 개수 두 값을 가지므로, 그 둘을 묶은 작은 저장용 클래스를 하나 더 만들어 `List`에 담습니다.

`PlayerSave.cs`를 아래처럼 고칩니다. 같은 파일에 클래스 두 개를 적어도 됩니다.

```csharp
using System.Collections.Generic;

namespace Lantern.Save
{
    [System.Serializable]
    public class ItemCount
    {
        public string ItemId;
        public int Count;
    }

    /// <summary>JSON 연습용 저장 데이터.</summary>
    [System.Serializable]
    public class PlayerSave
    {
        public string Name;
        public int Level;
        public int Gold;
        public List<ItemCount> Bag = new List<ItemCount>();
    }
}
```

`JsonSaveTester`의 `Start`에서 가방에 두 가지를 넣고 출력해 봅니다.

```csharp
void Start()
{
    PlayerSave save = new PlayerSave();
    save.Name = "Arin";
    save.Level = 5;
    save.Gold = 120;
    save.Bag.Add(new ItemCount { ItemId = "potion_small", Count = 3 });
    save.Bag.Add(new ItemCount { ItemId = "coin", Count = 20 });

    Debug.Log(JsonUtility.ToJson(save, true));
}
```

**예상 출력** (Console 창)

```text
{
    "Name": "Arin",
    "Level": 5,
    "Gold": 120,
    "Bag": [
        {
            "ItemId": "potion_small",
            "Count": 3
        },
        {
            "ItemId": "coin",
            "Count": 20
        }
    ]
}
```

#### 코드 해석

- `ItemCount`에도 `[System.Serializable]`을 붙여야 합니다. 빼면 `Bag`이 통째로 저장되지 않습니다.
- `= new List<ItemCount>()`: 처음부터 빈 리스트를 만들어 둡니다. 그래야 `save.Bag.Add`가 오류 없이 되고, `Bag` 키가 없는 옛 JSON을 읽어도 빈 가방으로 시작합니다.
- `new ItemCount { ItemId = ..., Count = ... }`: 객체를 만들면서 필드 값을 한꺼번에 넣는 C# 과정 Chapter 10의 객체 이니셜라이저입니다. 프로퍼티뿐 아니라 `public` 필드에도 똑같이 쓸 수 있습니다.
- `List<string>`처럼 글자만 담는 리스트라면 `["potion_small", "coin"]`처럼 저장됩니다.

> **주의**: `JsonUtility.ToJson(save.Bag)`처럼 `List` 하나만 넘기면 원하는 글이 나오지 않습니다. JsonUtility는 맨 바깥이 늘 `{ }` 객체여야 합니다. 목록만 저장하고 싶어도 이 장의 `PlayerSave`처럼 `List` 필드 하나를 가진 클래스로 한 번 감쌉니다.

### 02-6 파일로 저장하고 슬롯 나누기

JSON 글은 `string`이므로 Chapter 01의 `File.WriteAllText`로 그대로 저장하면 됩니다. 이제 저장 파일이 여러 개일 때를 생각합니다. 게임마다 "슬롯 1, 슬롯 2, 슬롯 3"처럼 저장 칸을 여러 개 두고 고르게 하는데, 이것을 **저장 슬롯**이라고 합니다. 슬롯마다 파일을 하나씩 두고, 파일 이름에 슬롯 번호를 넣으면 간단히 나뉩니다.

경로를 만들고 파일을 쓰고 읽는 일은 앞으로 여러 스크립트가 함께 씁니다. 한곳에 모아 두려고 C# 과정 Chapter 11의 유틸 클래스처럼 `static class`로 만듭니다. `Scripts/Save`에 `SaveFiles`를 만듭니다.

```csharp
using System.IO;
using UnityEngine;

namespace Lantern.Save
{
    /// <summary>저장 슬롯 번호로 JSON 저장 파일을 쓰고, 읽고, 지운다.</summary>
    public static class SaveFiles
    {
        public static string GetPath(int slot)
        {
            return Path.Combine(Application.persistentDataPath, $"save_{slot}.json");
        }

        public static bool Exists(int slot) => File.Exists(GetPath(slot));

        public static void Write<T>(int slot, T data)
        {
            string json = JsonUtility.ToJson(data, true);
            File.WriteAllText(GetPath(slot), json);
        }

        public static T Read<T>(int slot) where T : class
        {
            string path = GetPath(slot);
            if (!File.Exists(path))
                return null;

            string json = File.ReadAllText(path);
            return JsonUtility.FromJson<T>(json);
        }

        public static void Delete(int slot)
        {
            string path = GetPath(slot);
            if (File.Exists(path))
                File.Delete(path);
        }
    }
}
```

#### 코드 해석

- `$"save_{slot}.json"`: 슬롯 0이면 `save_0.json`, 슬롯 2면 `save_2.json`입니다. 확장자 `.json`은 JSON이 들어 있다는 표시입니다.
- `public static bool Exists(int slot) => ...;`: 본문이 식 하나뿐인 메서드를 C# 과정 Chapter 19의 식 본문 멤버로 줄여 적었습니다. `{ return File.Exists(GetPath(slot)); }`와 같습니다.
- `Write<T>(int slot, T data)`: C# 과정 Chapter 18의 제네릭 메서드입니다. `PlayerSave`든 나중에 만들 다른 저장용 클래스든 같은 함수로 저장합니다.
- `where T : class`: `T`는 클래스여야 한다는 제약 조건입니다. 파일이 없을 때 "없음"을 뜻하는 `null`을 돌려주려면 `T`가 `null`을 담을 수 있는 클래스여야 하기 때문입니다. `int` 같은 값 타입은 `null`을 담지 못합니다.
- `Read<T>`는 파일이 없으면 `null`을 돌려줍니다. 부르는 쪽은 `null`인지 확인하고 "저장된 게임 없음"으로 처리합니다.

`JsonSaveTester`를 슬롯 저장 시험으로 바꿉니다. 숫자 1, 2, 3으로 슬롯을 고르고, F5로 저장, F9로 불러오고, C로 금화를 늘립니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Save
{
    /// <summary>JSON 시험용. 1~3 슬롯 선택, C 금화, F5 저장, F9 불러오기.</summary>
    public sealed class JsonSaveTester : MonoBehaviour
    {
        PlayerSave current = new PlayerSave { Name = "Arin", Level = 1 };
        int slot = 1;

        void Update()
        {
            Keyboard keyboard = Keyboard.current;

            if (keyboard.digit1Key.wasPressedThisFrame) SelectSlot(1);
            if (keyboard.digit2Key.wasPressedThisFrame) SelectSlot(2);
            if (keyboard.digit3Key.wasPressedThisFrame) SelectSlot(3);

            if (keyboard.cKey.wasPressedThisFrame)
            {
                current.Gold += 10;
                Debug.Log($"금화: {current.Gold}");
            }

            if (keyboard.f5Key.wasPressedThisFrame)
            {
                SaveFiles.Write(slot, current);
                Debug.Log($"슬롯 {slot}에 저장: {SaveFiles.GetPath(slot)}");
            }

            if (keyboard.f9Key.wasPressedThisFrame)
            {
                PlayerSave loaded = SaveFiles.Read<PlayerSave>(slot);
                if (loaded == null)
                {
                    Debug.Log($"슬롯 {slot}에 저장된 게임이 없습니다");
                    return;
                }
                current = loaded;
                Debug.Log($"슬롯 {slot}에서 불러옴: {current.Name}, 금화 {current.Gold}");
            }
        }

        void SelectSlot(int number)
        {
            slot = number;
            Debug.Log($"슬롯 {slot} 선택");
        }
    }
}
```

실행해서 C 세 번 → F5 → 2 → F9 → 1 → F9 순서로 눌러 봅니다.

**예상 출력** (Console 창, 경로 부분은 PC마다 다름)

```text
금화: 10
금화: 20
금화: 30
슬롯 1에 저장: C:/Users/사용자이름/AppData/LocalLow/DefaultCompany/Lantern\save_1.json
슬롯 2 선택
슬롯 2에 저장된 게임이 없습니다
슬롯 1 선택
슬롯 1에서 불러옴: Arin, 금화 30
```

#### 코드 해석

- `SaveFiles.Write(slot, current)`: `T`를 따로 적지 않아도 `current`가 `PlayerSave`이므로 컴파일러가 알아서 정합니다.
- `SaveFiles.Read<PlayerSave>(slot)`: 무엇으로 되돌릴지는 넘기는 값이 없어 컴파일러가 알 수 없으므로 `<PlayerSave>`를 직접 적습니다.
- `current = loaded`: 불러온 객체로 통째로 바꿉니다. 이후 C를 누르면 불러온 금화에서 이어서 늘어납니다.

Chapter 01의 01-6처럼 저장 폴더를 열어 `save_1.json`을 메모장으로 열어 보세요. `ToJson(data, true)`로 만든 들여쓰기 모양의 JSON이 들어 있습니다.

**예상 결과** (메모장으로 연 `save_1.json`)

```json
{
    "Name": "Arin",
    "Level": 1,
    "Gold": 30,
    "Bag": []
}
```

`Bag`은 아직 아무것도 넣지 않았으므로 빈 배열 `[]`로 저장됩니다.

### 02-7 저장 파일 버전

게임은 출시한 뒤에도 고쳐집니다. 2판에서 물가를 조정해 금화 1개의 가치를 10배로 바꿨다고 해 봅니다. 1판에서 금화 30개를 모아 저장한 플레이어가 2판에서 그 파일을 불러오면, 2판 기준으로는 금화 300개여야 맞습니다. 그런데 파일만 봐서는 1판에서 저장한 것인지 2판에서 저장한 것인지 알 수 없습니다.

그래서 저장 파일에 **버전 번호**를 함께 적어 둡니다. 저장 형식을 바꿀 때마다 번호를 하나 올리고, 불러올 때 번호를 보고 옛 형식이면 지금 형식으로 고쳐 씁니다.

`PlayerSave`에 두 줄을 더합니다.

```csharp
[System.Serializable]
public class PlayerSave
{
    /// <summary>지금 게임이 쓰는 저장 형식 번호. 형식을 바꿀 때마다 올린다.</summary>
    public const int CurrentVersion = 2;

    public int Version;
    public string Name;
    public int Level;
    public int Gold;
    public List<ItemCount> Bag = new List<ItemCount>();
}
```

`JsonSaveTester`의 F5와 F9 부분을 아래처럼 바꿉니다.

```csharp
if (keyboard.f5Key.wasPressedThisFrame)
{
    current.Version = PlayerSave.CurrentVersion;
    SaveFiles.Write(slot, current);
    Debug.Log($"슬롯 {slot}에 저장 (버전 {current.Version})");
}

if (keyboard.f9Key.wasPressedThisFrame)
{
    PlayerSave loaded = SaveFiles.Read<PlayerSave>(slot);
    if (loaded == null)
    {
        Debug.Log($"슬롯 {slot}에 저장된 게임이 없습니다");
        return;
    }
    if (loaded.Version > PlayerSave.CurrentVersion)
    {
        Debug.Log("더 새 버전의 게임에서 저장한 파일이라 불러올 수 없습니다");
        return;
    }
    if (loaded.Version < 2)
    {
        loaded.Gold *= 10;
        loaded.Version = 2;
        Debug.Log("1판 저장 파일을 2판 형식으로 고쳤습니다");
    }
    current = loaded;
    Debug.Log($"슬롯 {slot}에서 불러옴: {current.Name}, 금화 {current.Gold}");
}
```

02-6에서 만든 `save_1.json`에는 `Version` 키가 없습니다. 그대로 1을 누르고 F9를 눌러 봅니다.

**예상 출력** (Console 창)

```text
슬롯 1 선택
1판 저장 파일을 2판 형식으로 고쳤습니다
슬롯 1에서 불러옴: Arin, 금화 300
```

#### 코드 해석

- `public const int CurrentVersion = 2;`: `const`는 저장되지 않으므로 파일에는 들어가지 않습니다. 코드 안에서 "지금 형식"을 알려 주는 기준입니다.
- `public int Version;`: 처음 값을 적지 않았습니다. 그래서 `Version` 키가 없는 옛 파일을 읽으면 0이 되어, 버전 번호를 넣기 전 파일이라는 것을 알 수 있습니다. 여기에 `= 2`를 적어 두면 옛 파일도 2로 읽혀 구별할 수 없게 됩니다.
- 저장할 때마다 `current.Version = PlayerSave.CurrentVersion;`으로 지금 번호를 적습니다.
- `loaded.Version > PlayerSave.CurrentVersion`: 플레이어가 새 판에서 저장한 파일을 옛 판으로 열려고 하는 경우입니다. 모르는 형식을 억지로 읽으면 값이 엉뚱하게 바뀔 수 있으므로 거절합니다.

### 02-8 깨진 파일 처리

저장하는 도중에 전원이 나가거나, 플레이어가 메모장으로 고치다 괄호 하나를 지우면 저장 파일이 **깨집니다**. JSON 약속에 맞지 않는 글이 된다는 뜻입니다. 이런 글을 `JsonUtility.FromJson`에 넘기면 **예외**가 납니다. 잡지 않으면 불러오기 코드가 그 자리에서 멈추고, 이어하기 버튼을 눌러도 아무 일이 일어나지 않는 게임이 됩니다.

C# 과정 Chapter 16의 `try-catch`로 감싸, 실패하면 경고를 남기고 "불러올 저장 없음"처럼 `null`을 돌려줍니다. `SaveFiles.Read`를 아래처럼 고치고, 맨 위에 `using System;`을 더합니다.

```csharp
public static T Read<T>(int slot) where T : class
{
    string path = GetPath(slot);
    if (!File.Exists(path))
        return null;

    try
    {
        string json = File.ReadAllText(path);
        return JsonUtility.FromJson<T>(json);
    }
    catch (Exception e)
    {
        Debug.LogWarning($"저장 파일을 읽지 못했습니다: {path}\n{e.Message}");
        return null;
    }
}
```

#### 코드 해석

- `catch (Exception e)`: 파일을 읽다 나는 오류와 JSON을 해석하다 나는 오류를 함께 잡습니다. 어느 쪽이든 "이 파일은 쓸 수 없다"는 결론이 같기 때문입니다.
- `Debug.LogWarning`: Console 창에 노란 경고로 남깁니다. `Debug.Log`와 쓰는 법은 같고, 눈에 잘 띕니다.
- `e.Message`: 무엇이 잘못됐는지 알려 주는 문장입니다. C# 과정 Chapter 16에서 본 것과 같습니다.

시험해 봅니다. 저장 폴더의 `save_1.json`을 메모장으로 열고, 맨 앞의 `{`를 지워 저장합니다. Unity에서 1, F9를 누르면 빨간 오류 대신 노란 경고가 나오고, 게임은 계속 움직입니다.

**예상 출력** (Console 창, 경고 문장의 영어 부분은 Unity 버전에 따라 다를 수 있음)

```text
슬롯 1 선택
저장 파일을 읽지 못했습니다: C:/Users/사용자이름/AppData/LocalLow/DefaultCompany/Lantern\save_1.json
JSON parse error: ...
슬롯 1에 저장된 게임이 없습니다
```

| 상황 | `Read` 결과 | 게임이 할 일 |
|---|---|---|
| 파일이 없음 | `null` | 이어하기 버튼을 끈다 |
| 파일이 깨짐 | 경고 + `null` | 이어하기 버튼을 끄고, 필요하면 "저장 파일이 손상되었습니다"를 띄운다 |
| 버전이 지금보다 큼 | 객체 | 부르는 쪽이 버전을 보고 거절한다 |
| 버전이 지금보다 작음 | 객체 | 부르는 쪽이 지금 형식으로 고쳐 쓴다 |

### 02-9 따라하기 — 슬롯 세이브

1. `PlayerSave.cs`에 02-5의 `ItemCount`, `PlayerSave`를 만들고, 02-3, 02-4의 `Start`를 차례로 실행해 ToJson, FromJson 결과를 확인한다.
2. `SaveFiles.cs`를 02-6대로 만든다.
3. `JsonSaveTester`를 02-6의 슬롯 시험으로 바꾸고, 슬롯 1과 2에 서로 다른 금화를 저장한 뒤 번갈아 불러와 값이 섞이지 않는지 확인한다.
4. 저장 폴더에 `save_1.json`, `save_2.json`이 따로 생겼는지 탐색기로 확인한다.
5. 02-7대로 버전 번호를 넣고, 버전 키가 없는 옛 파일이 금화 10배로 고쳐져 들어오는지 확인한다. 다시 F5로 저장한 뒤 파일을 열어 `"Version": 2`가 들어갔는지 본다.
6. 02-8대로 `Read`에 `try-catch`를 넣고, 메모장으로 파일을 일부러 깨뜨려 경고만 나오고 게임이 멈추지 않는지 확인한다.
7. 시험이 끝나면 `SaveTester` 오브젝트를 지운다. `SaveFiles`와 저장용 클래스는 Chapter 11에서 다시 쓴다.

저장 파일에는 플레이하면서 바뀌는 값만 넣습니다. 아이템 이름과 최대 개수처럼 **게임을 만드는 사람이 정해 두는 값**은 데이터 표로 관리하며, 그 방법은 Chapter 03에서 다룹니다.

## 연습문제

### 1. JSON 구조 읽기

아래 JSON을 읽고 물음에 답하세요. (가) 객체는 몇 개인가, (나) 배열의 칸은 몇 개인가, (다) `Count`가 가장 큰 아이템의 아이디는 무엇인가

```json
{ "Name": "Hajun", "Bag": [ { "ItemId": "coin", "Count": 40 }, { "ItemId": "bone", "Count": 7 } ] }
```

- 입력: 위 JSON
- 출력: 세 줄. 예 `(가) ○개`
- 조건: 02-1의 표 기준. 바깥 `{ }`도 객체로 센다

<details><summary>정답</summary>

(가) 바깥 객체 하나와 `Bag` 안의 객체 둘을 합쳐 3개, (나) 2개, (다) `coin`

</details>

### 2. 옵션 저장 클래스

설정 화면에서 고른 난이도와 자막 켜기를 저장하는 `OptionSave` 클래스를 만들고, `Difficulty`가 `2`, `Subtitles`가 `true`인 객체를 들여쓰기한 JSON으로 출력하세요.

- 입력: 없음
- 출력:
  ```text
  {
      "Difficulty": 2,
      "Subtitles": true
  }
  ```
- 조건: `[System.Serializable]`, `JsonUtility.ToJson(객체, true)` 사용

<details><summary>정답</summary>

`[System.Serializable] public class OptionSave { public int Difficulty; public bool Subtitles; }`를 만들고 `Debug.Log(JsonUtility.ToJson(new OptionSave { Difficulty = 2, Subtitles = true }, true));`를 실행합니다.

</details>

### 3. 속성으로 바꾼 저장 값

`PlayerSave`의 `Gold`를 속성 `public int Gold { get; set; }`로 바꾸면 저장 파일이 어떻게 달라지는지 쓰고, 다시 필드로 돌려야 하는 이유를 쓰세요.

- 입력: 없음
- 출력: 두 줄
- 조건: 02-2의 표 기준

<details><summary>정답</summary>

JsonUtility는 속성을 저장하지 않으므로 파일에서 `Gold` 키가 사라지고, 불러오면 금화가 늘 0이 됩니다. 저장용 클래스의 값은 `public` 필드로 둡니다.

공통으로, 저장용 클래스는 `[System.Serializable]`과 `public` 필드로 만들고, 파일 읽기와 해석은 `try-catch`로 감싸며, 버전 번호로 옛 파일을 알아봅니다.

</details>

---

[<< 이전 문서](./01-save-file-basics.md) / [다음 문서 >>](./03-data-table-csv.md)

[상위 문서로 돌아가기](./README.md)

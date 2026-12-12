# Chapter 01 저장이 필요한 이유와 파일 저장

## 학습 목표

- 게임을 껐다 켜면 사라지는 값과 남는 값을 구분하고, PlayerPrefs가 맞는 곳과 맞지 않는 곳을 설명할 수 있다.
- `Application.persistentDataPath`와 `Path.Combine`으로 저장 파일의 경로를 만들 수 있다.
- `File.WriteAllText`, `File.ReadAllText`로 유니티에서 텍스트 파일을 저장하고 불러올 수 있다.
- 저장한 파일을 Windows 탐색기에서 직접 찾아 열어 볼 수 있다.

## 본문

이 과정은 3D 과정의 `MyLantern` 프로젝트에 이어서 만듭니다. 3D 과정 Chapter 29의 인벤토리까지 마친 상태에서 시작합니다. 시험용 스크립트는 `Assets/_Lantern/Scripts`에 `Save` 폴더를 새로 만들어 넣고, 이름 공간은 `Lantern.Save`로 둡니다.

### 01-1 껐다 켜면 사라지는 값

Lantern에서 해골 셋을 쓰러뜨리고 물약 두 개를 주운 뒤 게임을 끄면, 다시 켰을 때 모든 것이 처음으로 돌아갑니다. 변수에 담긴 값은 **메모리**에 있기 때문입니다. 메모리는 프로그램이 켜져 있는 동안만 값을 들고 있는 임시 공간이라, 프로그램이 꺼지면 그 안의 값도 함께 사라집니다.

직접 확인해 봅니다. `Scripts/Save`에 `CoinSaveTester` 스크립트를 만들고, `Stage01` 씬에 빈 오브젝트 `SaveTester`를 만들어 붙입니다. C 키를 누를 때마다 동전이 하나씩 늘어나는 시험용 코드입니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Save
{
    /// <summary>저장 시험용. C 키로 동전을 늘린다.</summary>
    public sealed class CoinSaveTester : MonoBehaviour
    {
        int coins;

        void Update()
        {
            if (Keyboard.current.cKey.wasPressedThisFrame)
            {
                coins++;
                Debug.Log($"동전: {coins}");
            }
        }
    }
}
```

실행해서 C를 세 번 누르고, 플레이를 멈췄다가 다시 실행해 한 번 더 누릅니다.

**예상 출력** (Console 창)

```text
동전: 1
동전: 2
동전: 3
동전: 1
```

#### 코드 해석

- `Keyboard.current.cKey.wasPressedThisFrame`: 3D 과정 Chapter 16의 시험 코드처럼 키보드의 C 키를 이번 프레임에 눌렀는지 바로 묻습니다. 시험용이라 입력 액션을 만들지 않았습니다.
- `int coins;`: 이 값은 컴포넌트 안에 있으므로 플레이를 멈추면 사라지고, 다시 실행하면 0부터 시작합니다. 네 번째 줄이 다시 `1`인 이유입니다.

2D 과정 Chapter 26에서 씬을 다시 불러와도 남는 값을 `static`에 두었습니다. 하지만 `static`도 메모리에 있으므로 **게임을 끄면** 사라집니다. 게임을 꺼도 남아야 하는 값은 컴퓨터의 **저장 장치**, 곧 하드디스크나 SSD에 기록해야 합니다. 이렇게 값을 저장 장치에 기록해 두는 일을 **저장**(Save), 다시 읽어 와 변수에 되돌리는 일을 **불러오기**(Load)라고 합니다.

### 01-2 PlayerPrefs 복습과 한계

저장 장치에 기록하는 가장 쉬운 방법은 2D 과정 Chapter 33에서 쓴 **PlayerPrefs**입니다. 키 이름과 값을 짝으로 저장하고, `PlayerPrefs.Save()`를 부르면 바로 기록됩니다. 3D 과정 Chapter 23에서 가져온 `GameSettings`의 음량도 이 방법으로 저장되어 있습니다.

`CoinSaveTester`를 PlayerPrefs로 바꿔 동전이 남는지 확인해 봅니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Save
{
    /// <summary>저장 시험용. C 키로 동전을 늘리고 PlayerPrefs에 저장한다.</summary>
    public sealed class CoinSaveTester : MonoBehaviour
    {
        const string CoinsKey = "Lantern.Coins";

        int coins;

        void Start()
        {
            coins = PlayerPrefs.GetInt(CoinsKey, 0);
            Debug.Log($"불러온 동전: {coins}");
        }

        void Update()
        {
            if (Keyboard.current.cKey.wasPressedThisFrame)
            {
                coins++;
                PlayerPrefs.SetInt(CoinsKey, coins);
                PlayerPrefs.Save();
                Debug.Log($"동전: {coins}");
            }
        }
    }
}
```

01-1과 똑같이 C를 세 번 누르고, 멈췄다 다시 실행해 한 번 더 누릅니다.

**예상 출력** (Console 창, 처음 실행하는 경우)

```text
불러온 동전: 0
동전: 1
동전: 2
동전: 3
불러온 동전: 3
동전: 4
```

#### 코드 해석

- `PlayerPrefs.GetInt(CoinsKey, 0)`: 저장된 값이 없으면 두 번째 값 `0`을 돌려줍니다. 처음 실행할 때는 0, 그 뒤로는 마지막에 저장한 값입니다.
- `const string CoinsKey`: 키 이름을 한 번만 적어 오타를 막는 방법도 2D 과정의 `GameSettings`와 같습니다.

동전 하나처럼 작은 값에는 PlayerPrefs로 충분합니다. 그런데 Lantern의 진행 상황을 통째로 저장하려고 하면 금방 불편해집니다.

| 저장할 것 | PlayerPrefs로 하면 |
|---|---|
| 플레이어 위치 | x, y, z를 `float` 키 세 개로 따로 저장 |
| 인벤토리 12칸 | 칸마다 아이템 이름과 개수, 키 24개 |
| 쓰러뜨린 적 목록 | 몇 마리인지부터 따로 저장해야 해서 키 개수가 계속 바뀜 |
| 저장 슬롯 3개 | 위의 모든 키 이름 앞에 슬롯 번호를 붙여 세 벌 |

PlayerPrefs는 값을 하나씩 따로 넣는 저장소라서, 여러 값이 묶인 데이터를 넣으면 키가 끝없이 늘어납니다. 담을 수 있는 값도 `int`, `float`, `string` 셋뿐이고, Windows에서는 **레지스트리**라는 시스템 설정 저장소에 들어가서 파일처럼 복사해 옮기거나 백업하기도 어렵습니다.

그래서 진행 상황은 **파일**에 저장합니다. 파일 하나에 필요한 값을 모두 적어 두면, 파일을 복사하는 것만으로 저장 슬롯을 옮기거나 백업할 수 있습니다. PlayerPrefs는 음량이나 화면 설정처럼 작은 설정값에만 씁니다.

### 01-3 저장 폴더 persistentDataPath

C# 과정 Chapter 17에서는 `"save.txt"`처럼 파일 이름만 적었습니다. 그러면 프로그램이 실행된 폴더에 파일이 생깁니다. 게임에서는 이렇게 하면 곤란합니다. 게임이 설치된 폴더는 Windows가 쓰기를 막아 두는 경우가 있고, 게임을 업데이트하거나 다시 설치할 때 함께 지워질 수 있습니다.

Unity는 운영체제마다 **"이 게임이 마음대로 써도 되고, 업데이트해도 지워지지 않는 폴더"**를 하나씩 정해 두고, 그 경로를 `Application.persistentDataPath`로 알려 줍니다. persistent는 "오래 남는"이라는 뜻입니다.

`CoinSaveTester`의 `Start` 맨 앞에 한 줄을 더해 경로를 찍어 봅니다.

```csharp
void Start()
{
    Debug.Log($"저장 폴더: {Application.persistentDataPath}");
    coins = PlayerPrefs.GetInt(CoinsKey, 0);
    Debug.Log($"불러온 동전: {coins}");
}
```

**예상 출력** (Console 창의 첫 줄, 사용자 이름과 회사 이름은 PC마다 다름)

```text
저장 폴더: C:/Users/사용자이름/AppData/LocalLow/DefaultCompany/Lantern
```

#### 코드 해석

- `Application.persistentDataPath`: 폴더 경로를 담은 `string`입니다. 함수가 아니라 값이라 괄호 없이 씁니다.
- 경로 끝의 두 이름은 **Edit > Project Settings > Player**의 **Company Name**과 **Product Name**입니다. 3D 과정 Chapter 24에서 Product Name을 `Lantern`으로 정했습니다. Company Name을 바꾸지 않았다면 `DefaultCompany`입니다.
- Unity는 경로를 `/`로 이어 적습니다. Windows는 `\`와 `/`를 둘 다 알아듣습니다.

> **주의**: Company Name이나 Product Name을 바꾸면 저장 폴더가 바뀌어, 전에 저장한 파일을 찾지 못합니다. 2D 과정 Chapter 35에서 PlayerPrefs가 사라진다고 한 것과 같은 이유입니다. 이름은 처음에 정해 두고 바꾸지 않습니다.

### 01-4 Path.Combine으로 경로 만들기

폴더 경로 뒤에 파일 이름을 붙여야 파일 경로가 됩니다. `persistentDataPath + "coins.txt"`처럼 그냥 더하면 가운데 구분 기호가 빠져 `.../Lanterncoins.txt`라는 엉뚱한 이름이 됩니다. 구분 기호를 직접 `"/"`로 넣을 수도 있지만, 폴더 경로가 이미 `/`로 끝나는지 매번 따져야 합니다.

C# 과정 Chapter 17에서 쓴 **`Path.Combine(앞 경로, 뒤 이름)`**은 두 조각 사이에 구분 기호를 알맞게 하나만 넣어 이어 줍니다. `Path`는 `File`과 같은 `System.IO` 이름 공간에 있으므로, 스크립트 맨 위에 `using System.IO;`를 적어야 씁니다. 아래처럼 써 봅니다.

```csharp
string path = Path.Combine(Application.persistentDataPath, "coins.txt");
Debug.Log(path);
```

**예상 출력**

```text
C:/Users/사용자이름/AppData/LocalLow/DefaultCompany/Lantern\coins.txt
```

#### 코드 해석

- `Path.Combine(...)`: 쉼표로 나눈 조각들을 경로 하나로 잇습니다. Windows에서는 사이에 `\`를 넣으므로 `/`와 `\`가 섞여 보이지만 올바른 경로입니다.
- 파일 이름은 직접 지었습니다. 확장자 `.txt`는 메모장으로 열기 쉽게 붙였습니다.

### 01-5 파일로 저장하고 불러오기

이제 PlayerPrefs 대신 파일에 동전 수를 적습니다. C# 과정 Chapter 17의 `File.WriteAllText(경로, 내용)`와 `File.ReadAllText(경로)`를 유니티에서도 그대로 씁니다. 읽기 전에는 같은 장에서 배운 `File.Exists`로 파일이 있는지 먼저 확인합니다.

`CoinSaveTester`를 아래처럼 바꿉니다. C로 동전을 늘리고, F5로 저장하고, F9로 불러옵니다.

```csharp
using System.IO;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Save
{
    /// <summary>저장 시험용. C로 동전을 늘리고 F5로 파일에 저장, F9로 불러온다.</summary>
    public sealed class CoinSaveTester : MonoBehaviour
    {
        int coins;
        string path;

        void Awake()
        {
            path = Path.Combine(Application.persistentDataPath, "coins.txt");
        }

        void Update()
        {
            Keyboard keyboard = Keyboard.current;

            if (keyboard.cKey.wasPressedThisFrame)
            {
                coins++;
                Debug.Log($"동전: {coins}");
            }

            if (keyboard.f5Key.wasPressedThisFrame)
            {
                File.WriteAllText(path, coins.ToString());
                Debug.Log($"저장했습니다: {path}");
            }

            if (keyboard.f9Key.wasPressedThisFrame)
            {
                if (File.Exists(path))
                {
                    string text = File.ReadAllText(path);
                    coins = int.Parse(text);
                    Debug.Log($"불러온 동전: {coins}");
                }
                else
                {
                    Debug.Log("저장 파일이 없습니다");
                }
            }
        }
    }
}
```

실행해서 아래 순서로 눌러 봅니다. F9 → C 두 번 → F5 → 플레이 멈춤 → 다시 실행 → F9.

**예상 출력** (Console 창, 경로 부분은 PC마다 다름)

```text
저장 파일이 없습니다
동전: 1
동전: 2
저장했습니다: C:/Users/사용자이름/AppData/LocalLow/DefaultCompany/Lantern\coins.txt
불러온 동전: 2
```

#### 코드 해석

- `Awake`에서 경로를 한 번 만들어 `path`에 둡니다. 저장과 불러오기가 **같은 경로**를 써야 하므로 한곳에서만 만듭니다.
- `coins.ToString()`: 파일에는 글자만 적을 수 있으므로 숫자를 글자 `"2"`로 바꿔 적습니다.
- `int.Parse(text)`: 읽어 온 글자 `"2"`를 다시 숫자로 바꿉니다. C# 과정 Chapter 03에서 배운 방법입니다.
- `File.Exists(path)`: 한 번도 저장하지 않았으면 파일이 없으므로, 읽기 전에 확인해 오류를 막습니다.
- 저장할 때 PlayerPrefs처럼 `Save()`를 따로 부르지 않아도 됩니다. `WriteAllText`가 끝나면 이미 파일에 기록되어 있습니다.

| 방법 | 저장되는 곳 | 담기 좋은 것 | 이럴 때 |
|---|---|---|---|
| 일반 변수, `static` | 메모리 | 지금 플레이 중에만 필요한 값 | 씬 안의 상태, 씬 재시작 사이의 값 |
| PlayerPrefs | 레지스트리 | 작은 설정값 하나하나 | 음량, 화면 모드, 마지막으로 고른 언어 |
| 파일 | `persistentDataPath` 안의 파일 | 여러 값이 묶인 진행 상황 | 세이브 슬롯, 기록, 인벤토리 |

### 01-6 저장 위치 열어 보기

저장한 파일이 정말 있는지 눈으로 확인해 봅니다. 저장 파일을 직접 열어 보는 습관은 나중에 저장이 이상하게 될 때 원인을 찾는 가장 빠른 방법입니다.

1. Console 창에서 `저장했습니다:` 줄을 클릭하면 창 아래쪽에 전체 문장이 나온다. 경로에서 `coins.txt` 앞까지, 곧 폴더 부분만 드래그해 `Ctrl + C`로 복사한다.
2. Windows 탐색기를 열고, 위쪽 **주소 표시줄**을 클릭해 복사한 경로를 `Ctrl + V`로 붙여 넣고 Enter를 누른다.
3. `coins.txt`가 보이면 더블클릭해 메모장으로 연다. 안에 `2`가 적혀 있다.
4. 메모장에서 `2`를 `50`으로 고쳐 저장하고 닫는다. Unity에서 실행해 F9를 누르면 `불러온 동전: 50`이 나온다.

![Windows 탐색기로 연 저장 폴더: 1 주소 표시줄에 붙여 넣은 AppData\LocalLow\DefaultCompany\Lantern 경로, 2 폴더 안의 coins.txt 파일, 3 메모장으로 연 coins.txt의 내용 2](./img/01-save-folder.png)

`AppData`는 Windows가 숨겨 둔 폴더라서, 탐색기에서 `C:\Users\사용자이름`을 열고 들어가려고 하면 보이지 않습니다. 그래서 주소 표시줄에 경로를 붙여 넣는 방법을 씁니다. 탐색기 **보기 > 표시 > 숨긴 항목**을 켜면 직접 들어갈 수도 있습니다.

4번처럼 저장 파일은 누구나 메모장으로 고칠 수 있습니다. 혼자 하는 게임이라면 큰 문제가 아니지만, 점수 순위처럼 다른 사람과 겨루는 값은 플레이어의 PC에만 두면 안 됩니다. 그런 값을 어디에 둘지는 Chapter 09에서 다룹니다.

빌드한 Windows 게임도 에디터와 같은 폴더를 씁니다. 에디터에서 저장한 파일을 빌드한 게임에서 그대로 불러올 수 있어서 시험하기 편합니다.

### 01-7 따라하기 — 첫 저장 파일

1. `Assets/_Lantern/Scripts`에 `Save` 폴더를 만들고 01-1의 `CoinSaveTester`를 만든다. `Stage01`의 빈 오브젝트 `SaveTester`에 붙인다.
2. 실행해 C를 몇 번 누르고, 다시 실행하면 0부터 시작하는지 확인한다.
3. 01-2처럼 PlayerPrefs로 바꿔 다시 실행해도 동전이 남는지 확인한다.
4. 01-3의 한 줄로 저장 폴더 경로를 Console에 찍고, Company Name과 Product Name이 경로에 들어 있는지 확인한다.
5. 01-5처럼 파일 저장으로 바꾸고 F5, F9를 시험한다.
6. 01-6대로 탐색기에서 `coins.txt`를 열어 보고, 메모장으로 숫자를 고친 뒤 F9로 바뀐 값이 들어오는지 확인한다.
7. 시험이 끝나면 01-2에서 남긴 PlayerPrefs 값을 지운다. `CoinSaveTester`에 `void Start() { PlayerPrefs.DeleteKey("Lantern.Coins"); }`를 잠시 넣어 한 번 실행한 뒤, 그 `Start`를 다시 지운다. `Edit > Clear All PlayerPrefs`는 `GameSettings`의 음량까지 모두 지우므로 쓰지 않는다.

값 하나는 텍스트 파일 한 줄로 충분하지만, 위치, 체력, 인벤토리처럼 여러 값을 한 파일에 담으려면 정리하는 형식이 필요합니다. 그 형식인 JSON은 Chapter 02에서 다룹니다.

## 연습문제

### 1. 값이 사라지는 시점

아래 세 값이 각각 언제 사라지는지 쓰세요. (가) 컴포넌트의 `int` 필드, (나) `static int` 필드, (다) `persistentDataPath`에 저장한 파일
- 입력: 없음
- 출력: 세 줄. 예 `(가) 플레이를 멈추거나 씬을 다시 불러오면`
- 조건: 01-1, 01-5의 표 기준

<details><summary>정답</summary>

- (가) 플레이를 멈추거나 씬을 다시 불러오면 사라집니다.
- (나) 씬을 다시 불러와도 남지만 게임을 끄면 사라집니다.
- (다) 파일을 지우기 전까지 게임을 껐다 켜도 남습니다.

</details>

### 2. 저장 파일 지우기

`CoinSaveTester`에 G 키를 더해, 누르면 저장 파일을 지우고 `저장 파일을 지웠습니다`를 출력하게 하세요. 파일이 없으면 `지울 파일이 없습니다`를 출력합니다.
- 입력: 키보드 G
- 출력: `저장 파일을 지웠습니다` 또는 `지울 파일이 없습니다`
- 조건: `File.Exists`와 `File.Delete(path)` 사용. `File.Delete`는 경로의 파일을 지우는 함수입니다

<details><summary>정답</summary>

```csharp
if (keyboard.gKey.wasPressedThisFrame)
{
    if (File.Exists(path))
    {
        File.Delete(path);
        Debug.Log("저장 파일을 지웠습니다");
    }
    else
    {
        Debug.Log("지울 파일이 없습니다");
    }
}
```

</details>

### 3. 이름과 동전을 한 파일에

동전 수와 플레이어 이름 두 값을 한 파일에 저장하세요. 파일 이름은 `profile.txt`, 첫 줄에 이름, 둘째 줄에 동전 수를 적고, 불러올 때 두 값을 모두 되돌립니다.
- 입력: 이름은 코드에 `"Arin"`으로 고정, 동전은 C 키로 늘림
- 출력: F9를 누르면 `Arin의 동전: 3`
- 조건: 저장은 `File.WriteAllText`에 `\n`으로 두 줄, 불러오기는 C# 과정 Chapter 17의 `File.ReadAllLines` 사용. 경로는 `Path.Combine`으로 만들 것

<details><summary>정답</summary>

저장은 다음과 같습니다.

```csharp
File.WriteAllText(path, playerName + "\n" + coins);
```

불러오기는 다음과 같습니다.

```csharp
string[] lines = File.ReadAllLines(path);
playerName = lines[0];
coins = int.Parse(lines[1]);
```

경로는 `Path.Combine(Application.persistentDataPath, 파일 이름)`으로 한곳에서 만들고, 읽기 전에 `File.Exists`로 확인합니다. 값이 늘어날수록 줄 순서를 외워야 하는 불편이 생기는데, 이것을 Chapter 02의 JSON이 해결합니다.

</details>

---

... / [다음 문서 >>](./02-json-save-load.md)

[상위 문서로 돌아가기](./README.md)

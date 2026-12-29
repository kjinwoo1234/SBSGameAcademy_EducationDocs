# Chapter 31 타이틀 화면과 씬 전환

## 학습 목표

- 게임을 여러 씬으로 나누고 Build Profiles의 씬 목록으로 순서를 정할 수 있다.
- `SceneManager.LoadScene`으로 씬을 바꿀 수 있다.
- Button 컴포넌트와 `onClick.AddListener`로 버튼에 기능을 연결할 수 있다.
- EventSystem과 Navigation으로 키보드와 패드만으로 메뉴를 고를 수 있게 할 수 있다.

## 본문

### 31-1 게임의 첫 화면

지금은 플레이 버튼을 누르면 곧바로 성채 안에서 시작합니다. 완성된 게임은 보통 **타이틀 화면**에서 시작합니다. 게임 이름을 보여 주고, 시작, 설정, 종료를 고르게 합니다. 스테이지를 클리어하거나 일시정지 메뉴에서 나가면 다시 타이틀로 돌아옵니다.

![완성본의 타이틀 화면: 큰 BASTION 제목, '저주받은 성채의 기사' 부제, 시작하기·설정·종료 버튼, 아래 조작 안내](./img/31-title-screen.png)

타이틀 화면은 스테이지와 전혀 다른 화면이므로 **씬을 따로** 만듭니다. Chapter 02에서 씬은 "게임의 한 장면"이라고 배웠습니다. 이 게임은 이제 씬이 두 개입니다.

| 씬 | 내용 | 다음으로 가는 때 |
|---|---|---|
| `Title` | 제목, 메뉴 버튼, 설정 창 | 시작하기 → `Stage1` |
| `Stage1` | 지금까지 만든 레벨 | 보스 처치 → `Title`, 일시정지의 "타이틀로" → `Title` |

### 31-2 씬 목록

**File > Build Profiles**를 엽니다. 왼쪽의 **Scene List**에 빌드에 들어갈 씬과 번호가 있습니다.

1. `Ctrl + S`로 `Stage1`을 저장하고, **File > New Scene**에서 Lit 2D (URP)로 새 씬을 만들어 `Assets/_Bastion/Scenes` 폴더에 `Title`로 저장한다. 이제 열려 있는 씬은 `Title`이다.
2. Build Profiles의 Scene List로 `Title`과 `Stage1`을 끌어 놓는다.
3. `Title`이 0번, `Stage1`이 1번이 되도록 순서를 끌어 바꾼다.

![Build Profiles의 Scene List: Title이 0번, Stage1이 1번으로 등록된 모습](./img/31-build-profiles-scenes.png)

이 목록에는 두 가지 뜻이 있습니다.

- **0번 씬이 게임을 켰을 때 처음 열리는 씬**입니다. 그래서 타이틀이 0번이어야 합니다.
- `SceneManager.LoadScene`은 **이 목록에 있는 씬만** 불러올 수 있습니다. 목록에 없는 씬 이름을 넣으면 에디터에서는 오류가 나고, 빌드한 게임에서는 그 씬이 아예 들어 있지 않습니다.

에디터의 플레이 버튼은 목록과 상관없이 **지금 열린 씬**에서 시작합니다. 타이틀부터 확인하려면 `Title` 씬을 열고 플레이합니다.

### 31-3 타이틀 씬 구성

`Title` 씬에는 기사도, 레벨도 없습니다. Canvas 하나에 그림과 버튼만 있습니다.

| 오브젝트 | 내용 |
|---|---|
| `Main Camera` | 화면을 지우는 카메라. Background를 어두운 색으로 둔다 |
| `Systems` | Chapter 32에서 소리 관리자를 넣는다 |
| `EventSystem` | 버튼 입력을 전달한다. Canvas를 만들면 함께 생긴다 |
| `Canvas` | Chapter 28과 같은 Canvas Scaler(1920×1080) |
| └ `Background` | 성채 배경 그림 세 장을 나란히 깐다 |
| └ `Shade` | 반투명 검정. 배경을 어둡게 눌러 글자가 잘 보이게 한다 |
| └ `Title`, `Subtitle` | 게임 이름과 부제 |
| └ `StartButton`, `SettingsButton`, `QuitButton` | 메뉴 버튼 세 개 |
| └ `Hint` | 조작 안내 |
| └ `SettingsPanel` | 설정 창. Chapter 33에서 만든다 |

Canvas 아래 UI의 위치와 값입니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `Background` | stretch, 0 0 0 0 | Image `WhiteSquare`, `#272736` |
| 　└ `Left`, `Center`, `Right` | 앵커 가운데, 720×1080, X는 -720, 0, 720 | Image. `Left`와 `Right`는 `backgrounds_1`, `Center`는 `backgrounds_2` |
| `Shade` | stretch, 0 0 0 0 | Image `WhiteSquare`, `#08050F`, 알파 115 |
| `Title` | 앵커와 피벗 위 가운데, (0, -110), 1400×260 | TextMeshPro (UI) "BASTION", 크기 240, `#F2D98C` |
| `Subtitle` | 앵커와 피벗 위 가운데, (0, -380), 1000×64 | TextMeshPro (UI) "저주받은 성채의 기사", 크기 48, `#EDE3CF` |
| `StartButton`, `SettingsButton`, `QuitButton` | 앵커 가운데, 392×82, Y는 -60, -162, -264 | 글자는 "시작하기", "설정", "종료", 크기 36, `#EDE3CF` |
| `Hint` | 앵커와 피벗 아래 가운데, (0, 24), 800×48 | TextMeshPro (UI) "↑↓ 선택    Enter 결정", 크기 24, `#B8AFC4` |

글자는 모두 가로세로 가운데로 정렬합니다. 배경 그림은 `Assets/ThirdParty/gothicvania church files/Assets/ENVIRONMENT/backgrounds.png`입니다. Import Settings는 Chapter 11의 `tileset.png`와 같이 맞추고, Sprite Editor의 Slice에서 Type을 `Automatic`으로 골라 자릅니다. 왼쪽부터 `backgrounds_0`에서 `backgrounds_4`까지 다섯 장이 나옵니다.

![Title 씬의 Hierarchy: 1 Canvas, 2 메뉴 버튼 세 개. SettingsPanel은 Chapter 33에서 만든다](./img/31-title-hierarchy.png)

Hierarchy에서 아래에 있는 오브젝트가 위에 그려진다는 점(Chapter 28)을 떠올리면, 배경 → 어둡게 → 글자와 버튼 → 설정 창 순서로 놓은 이유를 알 수 있습니다.

### 31-4 버튼

**+ > UI (Canvas) > Button - TextMeshPro**로 버튼을 만들면 Image와 **Button** 컴포넌트가 붙은 오브젝트와, 자식 글자가 생깁니다. 버튼 Image의 Source Image는 `WhiteSquare`, Color는 흰색으로 둡니다. 버튼의 자식으로 Image `Inner`를 만들어 stretch에 상하좌우 4, Source Image `WhiteSquare`, Color `#0F0D18`로 두고, Hierarchy에서 글자보다 위에 놓습니다. 그러면 바깥 이미지가 4픽셀 두께의 테두리처럼 보이고 글자는 `Inner` 위에 그려집니다.

Button 컴포넌트의 중요한 칸입니다.

| 칸 | 뜻 |
|---|---|
| Interactable | 끄면 누를 수 없는 회색 버튼이 된다 |
| Transition | 상태에 따라 모양을 바꾸는 방법. `Color Tint`는 Target Graphic의 색을 바꾼다 |
| Normal / Highlighted / Pressed / Selected / Disabled Color | 평소, 마우스를 올렸을 때, 누르는 순간, 선택되었을 때, 꺼졌을 때의 색 |
| Navigation | 키보드와 패드로 다음 버튼을 고르는 방법 (31-5) |
| On Click () | 눌렀을 때 실행할 함수 목록 |

![StartButton의 Button 컴포넌트: 1 Interactable, 2 Color Tint와 상태별 색](./img/31-button.png)

**Selected Color**가 특히 중요합니다. 키보드나 패드로 고를 때는 마우스가 없으므로, 지금 어느 버튼이 골라졌는지 색으로만 알 수 있습니다. Unity의 기본값은 Normal과 Selected가 거의 같은 흰색이라 방향키로 골라도 표시가 나지 않습니다. 세 버튼의 색을 아래처럼 바꿉니다.

| 칸 | 색 |
|---|---|
| Normal Color | `#4A3558` |
| Highlighted Color | `#B79A5E` |
| Pressed Color | `#FFF0C0` |
| Selected Color | `#F2D98C` |

위 그림의 색은 이 표와 조금 다릅니다. 표의 값을 넣습니다.

On Click () 목록의 **+** 를 눌러 Inspector에서 함수를 연결할 수도 있습니다. 완성본은 코드에서 연결합니다. Inspector 연결은 버튼만 보고는 무엇이 실행되는지 코드에서 찾기 어렵고, 함수 이름을 바꾸면 연결이 조용히 끊어지기 때문입니다.

### 31-5 EventSystem과 Navigation

버튼을 처음 만들 때 함께 생긴 **EventSystem**은 입력을 UI에 전달합니다. 붙어 있는 **Input System UI Input Module**은 Chapter 06의 Input System으로 마우스 클릭, 방향키, Enter, 패드 스틱과 A 버튼을 읽어 버튼에 전합니다. 씬마다 EventSystem이 하나 있어야 버튼이 반응합니다.

키보드나 패드로 버튼을 고를 수 있게 하는 것이 Button의 **Navigation**입니다.

- `Automatic`: Unity가 화면 위치를 보고 위아래 버튼을 알아서 정한다.
- `Explicit`: 위, 아래, 왼쪽, 오른쪽으로 갈 버튼을 직접 정한다.

완성본은 `Explicit`로 두고 시작하기의 Select On Down에 설정, 설정의 Select On Up에 시작하기와 Select On Down에 종료, 종료의 Select On Up에 설정을 넣었습니다. 버튼이 세 개뿐이라도 직접 정해 두면 설정 창처럼 다른 UI가 겹쳤을 때 엉뚱한 곳으로 가지 않습니다. Button의 Navigation 칸 아래 **Visualize** 버튼을 누르면 Scene 뷰에 버튼 사이의 이동이 노란 화살표로 보입니다.

마지막으로, **처음 선택된 버튼**이 없으면 방향키를 눌러도 아무것도 골라지지 않습니다. 화면이 열릴 때 코드에서 시작하기 버튼을 골라 둡니다.

### 31-6 TitleMenu 컴포넌트

`Scripts/UI/TitleMenu.cs`입니다. `// `로 시작하는 코드 줄은 아직 없는 클래스를 쓰는 줄입니다. 효과음은 Chapter 32에서, 설정 창은 Chapter 33에서 만들므로, 지금은 막아 둔 채로 옮겨 적고 그 장에서 주석을 풉니다. `// 새 게임은 처음부터 시작한다.`는 코드가 아니라 설명이므로 그대로 둡니다.

```csharp
// using Bastion.Audio;
using Bastion.Core;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Bastion.UI
{
    /// <summary>타이틀 화면: 게임 시작, 설정, 종료.</summary>
    public sealed class TitleMenu : MonoBehaviour
    {
        [Tooltip("시작 버튼을 누르면 불러올 씬 이름 (Build Profiles의 씬 목록에 있어야 한다)")]
        [SerializeField] string firstStageScene;
        [SerializeField] Button startButton;
        [SerializeField] Button settingsButton;
        [SerializeField] Button quitButton;
        // [SerializeField] SettingsPanel settingsPanel;
        // [SerializeField] AudioClip confirmSound;

        void Awake()
        {
            startButton.onClick.AddListener(StartGame);
            settingsButton.onClick.AddListener(OpenSettings);
            quitButton.onClick.AddListener(Quit);
            // settingsPanel.Closed += OnSettingsClosed;
            // settingsPanel.gameObject.SetActive(false);
        }

        void Start()
        {
            Time.timeScale = 1f;
            Select(startButton);
        }

        void StartGame()
        {
            // SoundManager.PlaySfx(confirmSound);
            // 새 게임은 처음부터 시작한다.
            CheckpointSystem.Clear();
            SceneManager.LoadScene(firstStageScene);
        }

        void OpenSettings()
        {
            // SoundManager.PlaySfx(confirmSound);
            // settingsPanel.Open();
        }

        void OnSettingsClosed() => Select(settingsButton);

        void Quit()
        {
#if UNITY_EDITOR
            UnityEditor.EditorApplication.isPlaying = false;
#else
            Application.Quit();
#endif
        }

        static void Select(Selectable selectable)
        {
            if (EventSystem.current != null)
                EventSystem.current.SetSelectedGameObject(selectable.gameObject);
        }
    }
}
```

#### 코드 해석

- `startButton.onClick.AddListener(StartGame)`: 버튼의 `onClick` 이벤트에 함수를 등록합니다. C#의 `event`와 같은 생각이며, Unity의 `UnityEvent`라서 `+=` 대신 `AddListener`를 씁니다.
- `string firstStageScene`: 불러올 씬 이름을 코드에 적지 않고 Inspector 칸으로 받습니다. 완성본은 `Stage1`을 적었습니다. 스테이지 이름이 바뀌거나 앞에 튜토리얼 씬을 넣어도 코드를 고치지 않아도 됩니다.
- `CheckpointSystem.Clear()`: 이전 판의 체크포인트가 남아 있으면 새 게임이 중간부터 시작합니다. 새 게임은 기억을 비우고 시작합니다.
- `SceneManager.LoadScene(이름)`: 지금 씬을 모두 내리고 그 씬을 불러옵니다. 지금 씬의 오브젝트는 모두 사라집니다.
- `settingsPanel.Closed += OnSettingsClosed`: Chapter 33에서 풀 줄입니다. 설정 창이 닫힐 때 알리는 `event`에 함수를 등록합니다. `Closed`와 `Open()`은 Chapter 33의 `SettingsPanel`에 있습니다.
- `Time.timeScale = 1f`: Chapter 33에서 만들 일시정지 메뉴에서 "타이틀로"를 고르면 `timeScale`이 0인 채로 이 씬에 올 수 있습니다. `timeScale`은 씬을 바꿔도 그대로 남는 값이라, 타이틀이 시작할 때 1로 되돌립니다.
- `Select(Selectable selectable)`: **Selectable**은 Button, Slider, Toggle처럼 키보드와 패드로 고를 수 있는 UI 컴포넌트가 모두 물려받는 부모 클래스입니다. 그래서 이 함수에는 버튼뿐 아니라 고를 수 있는 UI를 무엇이든 넘길 수 있습니다.
- `EventSystem.current.SetSelectedGameObject`: 처음 선택될 버튼을 정합니다. 설정 창을 닫고 돌아왔을 때도 설정 버튼을 다시 골라, 키보드 사용자가 길을 잃지 않게 합니다.
- `#if UNITY_EDITOR ... #else ... #endif`: **조건부 컴파일**입니다. 에디터에서 실행할 때와 빌드한 게임에서 다른 코드가 들어갑니다. `Application.Quit()`은 빌드한 게임을 끄지만 에디터에서는 아무 일도 하지 않으므로, 에디터에서는 플레이 모드를 끝냅니다.

설정 버튼은 `OpenSettings`의 내용이 막혀 있어 지금은 눌러도 아무 일이 없습니다. 그래도 Settings Button 칸에는 버튼을 연결합니다. 칸을 비우면 `Awake`에서 오류가 납니다.

`Canvas`에 `TitleMenu`를 붙이고 칸을 채웁니다.

![Canvas의 TitleMenu: 1 첫 스테이지 씬 이름 Stage1, 2 설정 버튼, 종료 버튼, 설정 창. 지금은 First Stage Scene과 버튼 세 칸만 나오고, Confirm Sound는 Chapter 32에서, Settings Panel은 Chapter 33에서 나타난다](./img/31-title-menu.png)

### 31-7 클리어 후 타이틀로

Chapter 29의 `GameFlow`는 보스를 쓰러뜨리면 OATH FULFILLED 문구만 띄웠습니다. 몇 초 뒤 타이틀로 돌아가게 합니다. 칸 두 개를 추가하고 `ClearAfterDelay`를 늘립니다.

```csharp
[Tooltip("클리어 문구가 뜬 뒤 이동할 씬 (비워 두면 이동하지 않음)")]
[SerializeField] string sceneAfterClear;
[SerializeField, Min(0f)] float sceneAfterClearDelay = 4f;
```

```csharp
IEnumerator ClearAfterDelay()
{
    yield return new WaitForSecondsRealtime(victoryDelay);
    StageCleared?.Invoke();

    if (string.IsNullOrEmpty(sceneAfterClear))
        yield break;
    yield return new WaitForSecondsRealtime(sceneAfterClearDelay);
    CheckpointSystem.Clear();
    SceneManager.LoadScene(sceneAfterClear);
}
```

- `yield break`: 코루틴을 여기서 끝냅니다. 칸을 비워 두면 문구만 띄우고 멈춥니다. 스테이지가 늘어나면 `Stage2`를 적어 다음 스테이지로 넘어가게 할 수도 있습니다.
- 다음 씬으로 가기 전에 체크포인트를 비웁니다. 그대로 두면 타이틀에서 다시 시작했을 때 보스방 앞에서 시작할 수 있습니다. `TitleMenu`도 비우지만, 다음 씬이 타이틀이 아닐 수도 있으므로 여기서도 비웁니다.

`Stage1`의 `Systems`에 있는 `GameFlow`에서 Scene After Clear에 `Title`을 적습니다.

### 31-8 따라하기 — 타이틀 화면

1. 31-2대로 `Title` 씬을 만들고 Build Profiles의 Scene List에 `Title`(0번), `Stage1`(1번)을 넣는다. Hierarchy 맨 위가 `Title`인지 확인한다.
2. 31-3대로 Canvas, 배경, 제목, 버튼 세 개, 안내 글자를 만든다. 글자는 `Galmuri11 Pixel`을 쓴다.
3. 세 버튼의 색을 31-4의 표대로 바꾼다. Navigation을 Explicit로 바꾸고 위아래 버튼을 연결한다. Visualize로 화살표를 확인한다.
4. `TitleMenu.cs`를 만들어 `Canvas`에 붙이고 First Stage Scene에 `Stage1`, 버튼 칸에 각 버튼을 넣는다.
5. `Title` 씬을 저장하고 플레이해 방향키로 버튼을 고르고 Enter로 시작하기를 눌러 `Stage1`로 넘어가는지 확인한다. 마우스 클릭으로도 확인한다.
6. 종료를 눌러 플레이 모드가 끝나는지 확인한다.
7. `Stage1` 씬을 연다. `GameFlow`에 31-7의 코드를 추가하고 Scene After Clear에 `Title`을 적는다. 보스를 쓰러뜨려 문구 4초 뒤 타이틀로 돌아오는지 확인한다.
8. `Title` 씬을 다시 열고 `TitleMenu`의 First Stage Scene에 일부러 `Stage2`처럼 없는 이름을 적어 Console에 나오는 오류를 읽어 보고 되돌린다.

## 연습문제

### 1. 씬 목록 순서

Build Profiles의 씬 목록에서 `Stage1`이 0번, `Title`이 1번이면 빌드한 게임을 켰을 때 무엇이 보이는지 쓰세요.

<details><summary>정답</summary>

0번 씬이 처음 열리므로 타이틀 없이 `Stage1`이 바로 시작합니다.

</details>

### 2. timeScale 되돌리기

일시정지 중(`timeScale` 0)에 타이틀로 돌아왔을 때 `TitleMenu.Start`에서 `timeScale`을 1로 되돌리지 않으면 어떤 문제가 생길 수 있는지 쓰세요.

<details><summary>정답</summary>

`timeScale`은 씬을 바꿔도 남습니다. 그래서 타이틀에서 시작하기를 눌러 들어간 스테이지도 시간이 멈춘 채로 시작해 아무것도 움직이지 않습니다.

</details>

### 3. 처음 선택된 버튼

타이틀 화면이 열렸을 때 아무 버튼도 선택하지 않으면 패드만 가진 사람에게 어떤 문제가 생기는지 쓰세요.

<details><summary>정답</summary>

방향키나 스틱은 "지금 선택된 버튼"을 기준으로 다음 버튼을 고릅니다. 선택된 버튼이 없으면 아무것도 고를 수 없어 게임을 시작할 수 없습니다.

</details>

### 4. 씬 이름을 Inspector 칸으로

불러올 씬 이름을 `SceneManager.LoadScene("Stage1")`처럼 코드에 적는 대신 Inspector 칸으로 받으면 좋은 점을 쓰세요.

<details><summary>정답</summary>

씬 이름이 바뀌거나 첫 스테이지 앞에 다른 씬을 넣을 때 코드를 고치고 다시 컴파일할 필요 없이 Inspector에서 바꾸면 됩니다. 같은 스크립트를 다른 메뉴에도 다시 쓸 수 있습니다.

</details>

---

[<< 이전 문서](./30-npc-dialogue.md) / [다음 문서 >>](./32-sound.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 30 타이틀, 일시정지, 클리어 화면

## 학습 목표

- 메뉴가 열릴 때 시간, 입력 맵, 마우스 커서를 한곳에서 함께 바꾸고, 씬이 바뀔 때 되돌릴 수 있다.
- 일시정지 메뉴와 음량 설정 창을 3인칭 게임에 붙일 수 있다.
- 보스의 `Health.Died`를 들어 클리어 화면을 띄우고 걸린 시간을 보여 줄 수 있다.
- 타이틀 씬에서 시작해 스테이지를 깨고 다시 타이틀로 돌아오는 흐름을 완성할 수 있다.

## 본문

이 장은 Chapter 23까지 마친 뒤 진행합니다. Chapter 28, 29와는 서로 기대지 않습니다.

### 30-1 게임의 처음과 끝

지금 Lantern은 실행하자마자 숲길 한가운데에서 시작하고, 골렘을 쓰러뜨려도 문이 열리고 체력바가 사라질 뿐 끝났다는 표시가 없습니다. 빌드한 게임을 처음 받은 사람은 무슨 키를 눌러야 하는지, 언제 끝난 것인지 알 수 없습니다. 이 장에서 세 화면을 더합니다.

| 화면 | 있는 곳 | 하는 일 |
|---|---|---|
| 타이틀 | 새 씬 `Title` | 시작하기, 설정, 종료, 조작 안내 |
| 일시정지 | `Stage01`의 `HUD` | 계속하기, 설정, 타이틀로 |
| 클리어 | `Stage01`의 `HUD` | 골렘을 쓰러뜨린 뒤 걸린 시간을 보여 주고 타이틀로 |

버튼, 슬라이더, 씬 전환은 2D 과정 Chapter 31과 33에서 배운 것을 그대로 씁니다. 새로 고민할 것은 3인칭 게임이라 생기는 문제, 곧 **숨겨 둔 마우스 커서**와 **마우스로 도는 카메라**입니다.

### 30-2 메뉴를 여는 동안 바뀌어야 하는 것

일시정지 메뉴와 클리어 화면은 여는 이유가 다르지만, 열려 있는 동안 필요한 상태는 같습니다.

| 바뀌는 것 | 플레이 중 | 메뉴가 열려 있을 때 |
|---|---|---|
| 시간 `Time.timeScale` | 1 | 0 |
| 켜진 입력 맵 | `Gameplay` | `Menu` |
| 마우스 커서 | 가운데에 갇혀 숨음 | 풀려서 보임 |

셋 가운데 하나라도 빠지면 이상해집니다. 커서만 풀면 버튼을 누르러 가는 동안 카메라가 함께 돌고, 입력만 끄면 멈춰 선 모험가를 해골이 때립니다. 두 화면에 같은 코드를 적으면 한쪽만 고치는 실수가 나오므로, 셋을 함께 바꾸는 컴포넌트 하나를 두고 두 화면이 그것을 부르게 합니다. `Scripts/UI`에 만듭니다.

```csharp
using Lantern.Core;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.UI
{
    /// <summary>플레이와 메뉴 사이를 오갈 때 시간, 입력 맵, 커서를 함께 바꾼다.</summary>
    public sealed class MenuMode : MonoBehaviour
    {
        [SerializeField] InputActionAsset controls;
        [SerializeField] CursorLock cursorLock;

        InputActionMap gameplay;
        InputActionMap menu;

        void Awake()
        {
            gameplay = controls.FindActionMap("Gameplay", throwIfNotFound: true);
            menu = controls.FindActionMap("Menu", throwIfNotFound: true);
        }

        public void Enter()
        {
            Time.timeScale = 0f;
            gameplay.Disable();
            menu.Enable();
            cursorLock.enabled = false;
        }

        public void Exit()
        {
            Time.timeScale = 1f;
            menu.Disable();
            gameplay.Enable();
            cursorLock.enabled = true;
        }

        // 메뉴를 연 채 다른 씬으로 가도 멈춘 시간과 켜진 메뉴 입력이 남지 않게 한다.
        void OnDestroy()
        {
            Time.timeScale = 1f;
            menu.Disable();
        }
    }
}
```

#### 코드 해석

- `FindActionMap("Gameplay", throwIfNotFound: true)`: 입력 에셋에서 이름으로 맵을 찾습니다. 이름이 틀리면 바로 오류가 나므로, 메뉴를 열 때까지 모르고 지나가지 않습니다.
- `cursorLock.enabled = false`: Chapter 06의 `CursorLock.OnDisable`이 커서를 풀고 보이게 합니다.
- `OnDestroy`: `Time.timeScale`과 입력 에셋은 씬에 속하지 않습니다. 씬이 바뀌어도 값이 그대로 남으므로, 이 컴포넌트가 사라질 때 되돌립니다. 이 줄이 없으면 일시정지에서 타이틀로 나간 뒤 다시 시작했을 때 게임이 멈춰 있습니다. `Enter`에서 끈 `Gameplay`는 여기서 켜지 않습니다. `Stage01`이 다시 열리면 `PlayerInputReader`와 `PauseMenu`의 `OnEnable`, 그리고 Cinemachine이 자기가 읽는 액션을 켜기 때문입니다.

`LanternControls`를 열어 액션을 준비합니다.

1. `Gameplay` 맵에 `Pause` 액션(Button)을 만들고 `Escape [Keyboard]`와 `Start [Gamepad]`를 연결한다.
2. `Menu` 맵에 `Back` 액션(Button)을 만들고 같은 두 키를 연결한다. `Menu` 맵은 Chapter 29에서도 쓴다. 이미 있으면 거기에 더하고, 없으면 Action Maps 옆의 `+`로 만든다.
3. **Save Asset**을 누른다.

`HUD`에 `MenuMode`를 붙이고 Controls에 `LanternControls`, Cursor Lock에 `CM PlayerCamera`를 넣습니다.

### 30-3 설정 창

2D 과정 Chapter 33의 설정 창을 3D에 맞게 다시 만듭니다. `GameSettings`는 Chapter 23에서 이미 옮겨 왔고, 값을 바꾸면 `MixerVolumeApplier`가 듣고 Mixer에 넣습니다. 그래서 설정 창은 `GameSettings`에 값을 적기만 하면 됩니다.

```csharp
using System;
using Lantern.Core;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>음량 설정 창. 슬라이더 값을 GameSettings에 바로 저장한다.</summary>
    public sealed class SettingsPanel : MonoBehaviour
    {
        [SerializeField] Slider musicSlider;
        [SerializeField] Slider sfxSlider;
        [SerializeField] Button closeButton;
        [Tooltip("효과음 슬라이더를 움직일 때 들려줄 소리")]
        [SerializeField] AudioSource preview;

        public event Action Closed;

        public bool IsOpen => gameObject.activeSelf;

        void Awake()
        {
            musicSlider.onValueChanged.AddListener(value => GameSettings.MusicVolume = value);
            sfxSlider.onValueChanged.AddListener(OnSfxChanged);
            closeButton.onClick.AddListener(Close);
        }

        void OnEnable()
        {
            musicSlider.SetValueWithoutNotify(GameSettings.MusicVolume);
            sfxSlider.SetValueWithoutNotify(GameSettings.SfxVolume);
            EventSystem.current.SetSelectedGameObject(musicSlider.gameObject);
        }

        void OnSfxChanged(float value)
        {
            GameSettings.SfxVolume = value;
            if (!preview.isPlaying)
                preview.Play();
        }

        public void Open() => gameObject.SetActive(true);

        public void Close()
        {
            gameObject.SetActive(false);
            Closed?.Invoke();
        }
    }
}
```

#### 코드 해석

- `if (!preview.isPlaying)`: 슬라이더를 끄는 동안 값은 매 프레임 바뀝니다. 앞 소리가 끝난 뒤에만 다시 틀어 소리가 겹쳐 쌓이지 않게 합니다.
- `Closed`: 창이 닫혔다는 것만 알립니다. 타이틀에서 열었는지 일시정지에서 열었는지는 이 창이 몰라도 됩니다.

`HUD`의 자식으로 **UI (Canvas) > Panel**을 만들어 이름을 `SettingsPanel`로 바꾸고 색을 검정, 알파 200으로 둡니다. 그 안에 아래를 놓습니다. 글자는 모두 Chapter 21에서 가져온 한글 폰트를 쓰고, 가로세로 모두 가운데로 정렬합니다. 새로 만든 글자의 상자는 200×50이라 큰 글자를 넣으면 여러 줄로 쪼개지므로, 상자 크기도 함께 바꿉니다.

| 오브젝트 | 종류 | 위치 | 크기 |
|---|---|---|---|
| `Title` | Text - TextMeshPro, "설정", 56 | (0, 220) | 600×80 |
| `MusicSlider` | Slider, 자식 글자 "배경음" | (100, 80) | 480×40 |
| `SfxSlider` | Slider, 자식 글자 "효과음" | (100, -20) | 480×40 |
| `CloseButton` | Button - TextMeshPro, "닫기" | (0, -180) | 360×72 |

두 Slider의 Min Value는 0, Max Value는 1입니다. 자식 글자는 크기 32, 상자 150×44, 왼쪽 정렬이고, 앵커와 피벗을 왼쪽 가운데로 두고 위치를 (-170, 0)으로 하면 막대 왼쪽에 놓입니다.

버튼은 일시정지, 클리어, 타이틀 화면에서도 모두 같은 모양으로 만듭니다. 글자는 32에 흰색, Image 색은 흰색으로 두고 Button의 Normal Color를 `#3A3340`, Highlighted Color와 Selected Color를 `#755C50`, Pressed Color를 `#292430`으로 둡니다. 처음 값은 Normal과 Selected가 거의 같은 흰색이라, 방향키나 게임패드로 지금 어느 버튼을 골랐는지 보이지 않습니다.

`SettingsPanel`에 스크립트와 **Audio Source**를 붙이고, Audio Source는 Play On Awake를 끄고 AudioClip에 `drawKnife1`, Output에 Mixer의 `Sfx`를 넣습니다. Spatial Blend는 0으로 둡니다. 마지막으로 스크립트의 네 칸을 채웁니다.

`SettingsPanel` 오브젝트를 `Prefabs/UI`로 끌어 프리팹으로 만듭니다. 타이틀 씬에서도 같은 창을 씁니다.

### 30-4 일시정지 메뉴

```csharp
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>일시정지 메뉴. Gameplay/Pause로 열고 Menu/Back으로 닫는다.</summary>
    public sealed class PauseMenu : MonoBehaviour
    {
        [SerializeField] MenuMode menuMode;
        [SerializeField] InputActionReference pauseAction;
        [SerializeField] InputActionReference backAction;
        [SerializeField] GameObject panel;
        [SerializeField] Button resumeButton;
        [SerializeField] Button settingsButton;
        [SerializeField] Button titleButton;
        [SerializeField] SettingsPanel settingsPanel;
        [SerializeField] string titleScene = "Title";

        bool isPaused;

        void Awake()
        {
            resumeButton.onClick.AddListener(Resume);
            settingsButton.onClick.AddListener(OpenSettings);
            titleButton.onClick.AddListener(() => SceneManager.LoadScene(titleScene));
            settingsPanel.Closed += OnSettingsClosed;
        }

        void OnEnable() => pauseAction.action.Enable();

        void Update()
        {
            if (!isPaused)
            {
                if (pauseAction.action.WasPressedThisFrame())
                    Pause();
            }
            else if (backAction.action.WasPressedThisFrame())
            {
                if (settingsPanel.IsOpen)
                    settingsPanel.Close();
                else
                    Resume();
            }
        }

        void Pause()
        {
            isPaused = true;
            menuMode.Enter();
            panel.SetActive(true);
            Select(resumeButton);
        }

        void Resume()
        {
            isPaused = false;
            panel.SetActive(false);
            menuMode.Exit();
        }

        // 설정 창 뒤로 메뉴 글자가 비쳐 겹치지 않게 메뉴를 잠시 끈다.
        void OpenSettings()
        {
            panel.SetActive(false);
            settingsPanel.Open();
        }

        void OnSettingsClosed()
        {
            panel.SetActive(true);
            Select(settingsButton);
        }

        static void Select(Button button) => EventSystem.current.SetSelectedGameObject(button.gameObject);
    }
}
```

#### 코드 해석

- 여는 키와 닫는 키가 둘 다 `Esc`인데 서로 다른 맵에 있습니다. 멈추면 `Gameplay`가 꺼지므로 `Pause`로는 닫을 수 없고, 그때 켜진 `Menu/Back`이 닫습니다.
- `if (settingsPanel.IsOpen)`: `Esc`는 가장 위에 열린 창부터 닫습니다. 설정 창을 닫으면 일시정지 메뉴가 남고, 한 번 더 누르면 게임으로 돌아갑니다.
- `OpenSettings`: 두 창의 배경은 반투명이라 함께 켜 두면 뒤쪽 버튼 글자가 비쳐 겹칩니다. 설정 창을 여는 동안 메뉴를 끄고, 닫혔다는 `Closed` 알림을 받으면 다시 켭니다.
- `Update`는 `Time.timeScale`이 0이어도 매 프레임 불립니다. 그래서 멈춘 동안에도 `Esc`를 받을 수 있습니다.
- `Select(resumeButton)`: 게임패드나 방향키로도 고를 수 있게 첫 버튼을 선택해 둡니다.
- 가방이 열려 있을 때는 `Gameplay`가 꺼져 있어 일시정지 메뉴가 함께 열리지 않습니다. `Esc`는 가방만 닫습니다.

`HUD`에 **UI (Canvas) > Panel** `PausePanel`을 만들고 색을 검정, 알파 180으로 둡니다. 안에 글자 "일시정지"(글자 크기 64, 상자 600×90, 가운데 정렬, 위치 (0, 220))와 버튼 셋을 놓습니다. 버튼은 모두 360×72입니다.

| 버튼 | 글자 | 위치 |
|---|---|---|
| `ResumeButton` | 계속하기 | (0, 60) |
| `SettingsButton` | 설정 | (0, -40) |
| `TitleButton` | 타이틀로 | (0, -140) |

`HUD`의 자식 순서는 `PausePanel`, `SettingsPanel` 순으로 맨 아래에 둡니다. 아래에 있는 것이 위에 그려집니다. 두 패널은 Inspector 왼쪽 위 체크를 꺼 둡니다.

`PauseMenu`는 꺼지지 않는 `HUD`에 붙입니다. `PausePanel`에 붙이면 패널이 꺼져 있는 동안 `Update`가 불리지 않아 열 수 없습니다. 칸을 채우고 실행해 `Esc`를 누릅니다. 에디터에서는 `Esc`가 커서도 풀어 주므로, `Esc`로 메뉴를 닫은 뒤에는 Game 뷰를 한 번 클릭해야 커서가 다시 갇힙니다. 빌드한 게임에서는 바로 갇힙니다.

![일시정지 메뉴가 열린 화면: 어두워진 사원 앞마당 위에 계속하기, 설정, 타이틀로 버튼이 세로로 놓여 있다](./img/30-pause-menu.png)

### 30-5 클리어 화면

골렘이 쓰러지면 Chapter 17에서 만든 `Health.Died`가 일어납니다. 바로 화면을 덮으면 쓰러지는 동작을 볼 수 없으므로 3초 기다렸다가 띄웁니다.

```csharp
using System.Collections;
using Lantern.Combat;
using TMPro;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>보스가 쓰러지면 잠시 뒤 걸린 시간과 함께 클리어 화면을 띄운다.</summary>
    public sealed class StageClear : MonoBehaviour
    {
        [SerializeField] Health boss;
        [SerializeField] Health player;
        [SerializeField] MenuMode menuMode;
        [SerializeField] CanvasGroup panel;
        [SerializeField] TMP_Text timeText;
        [SerializeField] Button titleButton;
        [SerializeField] string titleScene = "Title";
        [SerializeField] Behaviour[] turnOff;
        [SerializeField, Min(0f)] float delay = 3f;
        [SerializeField, Min(0.01f)] float fadeTime = 1f;

        void Awake() => titleButton.onClick.AddListener(() => SceneManager.LoadScene(titleScene));

        void OnEnable() => boss.Died += OnBossDied;

        void OnDisable() => boss.Died -= OnBossDied;

        void OnBossDied() => StartCoroutine(Show(Time.timeSinceLevelLoad));

        IEnumerator Show(float seconds)
        {
            yield return new WaitForSeconds(delay);
            if (player.IsDead)
                yield break;

            foreach (Behaviour behaviour in turnOff)
                behaviour.enabled = false;

            int total = Mathf.FloorToInt(seconds);
            timeText.text = $"걸린 시간 {total / 60:00}:{total % 60:00}";
            menuMode.Enter();
            panel.gameObject.SetActive(true);
            EventSystem.current.SetSelectedGameObject(titleButton.gameObject);

            for (float t = 0f; t < fadeTime; t += Time.unscaledDeltaTime)
            {
                panel.alpha = t / fadeTime;
                yield return null;
            }

            panel.alpha = 1f;
        }
    }
}
```

#### 코드 해석

- `Time.timeSinceLevelLoad`: 씬이 열린 뒤 흐른 게임 시간입니다. `timeScale`이 0인 동안에는 늘지 않으므로 일시정지한 시간은 빠집니다. 쓰러져서 씬을 다시 열면 0부터 다시 셉니다.
- `new WaitForSeconds(delay)`: 게임 시간으로 기다립니다. 기다리는 3초 사이에 일시정지하면 기다림도 멈추므로, 일시정지 메뉴 위로 클리어 화면이 튀어나오지 않습니다.
- `if (player.IsDead)`: 골렘과 함께 쓰러졌거나, 3초 사이에 남은 해골에게 쓰러진 경우입니다. 이때는 Chapter 20의 다시 시작이 맡습니다.
- `turnOff`: 클리어 화면이 뜬 동안 꺼 둘 컴포넌트입니다. 가방을 연 채 클리어 화면이 뜨면, `Tab`이나 `Esc`로 가방을 닫을 때 커서가 다시 갇혀 버튼을 누를 수 없게 됩니다. `InventoryScreen`을 꺼 두면 그 키에 반응하지 않습니다.
- `Time.unscaledDeltaTime`: `Enter()`가 시간을 멈춘 뒤이므로 `Time.deltaTime`은 0입니다. 그것으로 더하면 `t`가 늘지 않아 화면이 영영 나타나지 않습니다.
- `menuMode.Enter()`를 쓰면 시간도 멈추므로, 2페이즈에 나온 해골이 남아 있어도 클리어 화면 뒤에서 모험가를 때리지 않습니다.

`HUD`의 맨 아래에 **UI (Canvas) > Panel** `ClearPanel`을 만들어 색을 검정, 알파 230으로 두고 **Canvas Group**을 붙입니다. 안에 글자 "사원의 수호자를 쓰러뜨렸다"(글자 크기 72, 상자 1400×100, `#F2D38B`, 위치 (0, 120)), `TimeText`(글자 크기 40, 상자 800×60, 위치 (0, 10)), 버튼 `TitleButton` "타이틀로"(360×72, 위치 (0, -140))를 놓고 패널을 꺼 둡니다. 두 글자는 가운데 정렬입니다. `HUD`에 `StageClear`를 붙여 Boss에 `StoneGolem`, Player에 `Player`를 넣고 나머지 칸을 채웁니다. Chapter 29의 가방을 만들었다면 Turn Off에 `HUD`의 `InventoryScreen`을 넣습니다.

골렘을 끝까지 잡지 않고 확인하려면 실행하기 전에 `StoneGolem`의 `Health`에서 **Max Health**를 10으로 낮춥니다. 한 대만 때리면 쓰러집니다. 확인한 뒤에는 원래 값으로 되돌립니다.

![클리어 화면: 어두운 배경에 "사원의 수호자를 쓰러뜨렸다"와 걸린 시간, 타이틀로 버튼이 보인다](./img/30-stage-clear.png)

### 30-6 타이틀 씬

**File > New Scene**에서 `Basic (URP)`로 새 씬을 만들어 `Scenes/Title`로 저장합니다. 타이틀 배경은 그림 대신 게임에 쓰던 모델을 그대로 놓습니다. 밤의 사원 앞에서 등불 곁에 선 모험가입니다.

| 오브젝트 | 놓는 법 |
|---|---|
| `Ground` | Plane, Scale (4, 1, 4), 머티리얼 `M_StoneFloor` |
| 사원 벽과 기둥 | `wall`을 Z 4에 X -8부터 8까지 2미터 간격으로, 높이 0과 2에 두 줄, `pillar` 두 개를 (±2.6, 0, 3) |
| `LanternPost` | 프리팹, (1.7, 0, 1.2), Point Light의 Mode를 `Realtime`으로 |
| `knight` | 모델, (2.9, 0, 0.6), Rotation Y 215, Animator의 Controller에 아래에서 만드는 `TitleKnight` |
| `Main Camera` | (0, 1.5, -5), Rotation (2, 0, 0), Field of View 45 |
| `Directional Light` | 색 `#8FA6D9`, Intensity 0.25 |

**Window > Rendering > Lighting**의 Environment 탭에서 Fog를 켜고 색 `#1B2233`, Density 0.05로 둡니다. Environment Lighting의 Source는 Color, 색은 `#2A3145`로 두어 낮 하늘의 빛이 들어오지 않게 합니다. Main Camera의 Background Type은 Solid Color, 색은 안개와 같게 합니다.

`LanternPost`의 빛은 Chapter 14에서 `Baked`로 두었습니다. 이 씬에서는 빛을 굽지 않으므로, 씬에 놓은 것만 `Realtime`으로 바꿔야 모험가와 벽을 비춥니다.

`_Lantern/Animations`에 Animator Controller `TitleKnight`를 만들고 `Idle_A` 클립 하나만 끌어다 놓습니다. `PlayerAnimator`를 그대로 쓰면 안 됩니다. `Grounded`를 켜 주는 `PlayerAnimation`이 이 씬에는 없어서, 모험가가 공중에 떠 있다고 보고 `JumpAir` 자세로 멈춰 있게 됩니다.

```csharp
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>타이틀 화면: 시작하기, 설정, 종료.</summary>
    public sealed class TitleMenu : MonoBehaviour
    {
        [SerializeField] string stageScene = "Stage01";
        [SerializeField] Button startButton;
        [SerializeField] Button settingsButton;
        [SerializeField] Button quitButton;
        [SerializeField] SettingsPanel settingsPanel;
        [Tooltip("스테이지를 여는 동안 보여 줄 글자")]
        [SerializeField] GameObject loadingText;

        void Awake()
        {
            startButton.onClick.AddListener(StartGame);
            settingsButton.onClick.AddListener(settingsPanel.Open);
            quitButton.onClick.AddListener(Quit);
            settingsPanel.Closed += () => Select(settingsButton);
        }

        void Start() => Select(startButton);

        void StartGame()
        {
            startButton.interactable = false;
            loadingText.SetActive(true);
            SceneManager.LoadSceneAsync(stageScene);
        }

        static void Quit()
        {
#if UNITY_EDITOR
            UnityEditor.EditorApplication.isPlaying = false;
#else
            Application.Quit();
#endif
        }

        static void Select(Button button) => EventSystem.current.SetSelectedGameObject(button.gameObject);
    }
}
```

#### 코드 해석

- `SceneManager.LoadSceneAsync`: 화면을 멈추지 않고 씬을 불러옵니다. `Stage01`은 Terrain과 라이트맵이 있어 2D 스테이지보다 여는 데 오래 걸립니다. `LoadScene`을 쓰면 그동안 화면이 얼어붙어 "불러오는 중" 글자가 그려지지 않을 수 있습니다.
- `startButton.interactable = false`: 불러오는 동안 한 번 더 눌러 두 번 불러오는 일을 막습니다.

**UI (Canvas) > Canvas**를 만들고 Canvas Scaler를 `HUD`와 같은 Scale With Screen Size, 1920×1080으로 둡니다. 안에 아래를 놓습니다.

| 오브젝트 | 내용 | 앵커·피벗과 위치 |
|---|---|---|
| `Title` | 글자 "LANTERN", 150, `#F2D38B`, 상자 900×170 | 왼쪽 위 (120, -130) |
| `Subtitle` | 글자 "안개 숲의 등불", 40, 상자 700×56 | 왼쪽 위 (128, -300) |
| `StartButton` | 시작하기, 360×72 | 왼쪽 가운데 (120, -40) |
| `SettingsButton` | 설정, 360×72 | 왼쪽 가운데 (120, -130) |
| `QuitButton` | 종료, 360×72 | 왼쪽 가운데 (120, -220) |
| `Controls` | 조작 안내, 26, 상자 1200×90 | 왼쪽 아래 (120, 50) |
| `LoadingText` | "불러오는 중", 32, 상자 400×48, 꺼 둠 | 오른쪽 아래 (-80, 60) |
| `SettingsPanel` | 30-3의 프리팹, 꺼 둠 | 화면 전체, 맨 아래 자식 |

`LoadingText`는 오른쪽 정렬, 나머지 세 글자는 왼쪽 정렬로 둡니다.

`Controls`에는 처음 하는 사람이 알아야 할 키만 적습니다. 숲길은 이 정도만 알면 지나갈 수 있습니다. Chapter 29의 가방을 만들었다면 끝에 `Tab 가방`을 더합니다.

```text
WASD 이동   Shift 달리기   Space 점프   Ctrl 구르기
왼쪽 버튼 베기   오른쪽 버튼을 누른 채 왼쪽 버튼 화염구   Esc 일시정지
```

Canvas에 `TitleMenu`를 붙여 칸을 채웁니다. 이 씬에도 Chapter 23의 소리가 필요합니다. 빈 오브젝트 `Audio`에 `MixerVolumeApplier`를 붙이고 Mixer 칸에 `LanternMixer`를 넣습니다. 빈 오브젝트 `Music`에는 Audio Source를 붙여 AudioClip에 `LanternAssets/Music/bgm_title.wav`, Output에 Mixer의 `Music`을 넣고, Loop와 Play On Awake를 켜고 Spatial Blend는 0, Volume은 0.5로 둡니다. `MixerVolumeApplier`가 없으면 설정 창의 슬라이더를 움직여도 소리가 바뀌지 않습니다.

![타이틀 화면: 왼쪽에 LANTERN 제목과 버튼 세 개, 오른쪽에 등불 곁에 선 모험가](./img/30-title.png)

### 30-7 씬 목록

**File > Build Profiles**의 Scene List에 `Title`을 넣고 맨 위로 끌어 0번으로 둡니다. `Stage01`은 1번입니다. 빌드한 게임은 0번 씬부터 엽니다.

목록에 없는 씬은 `LoadScene`으로 열 수 없습니다. "Scene 'Title' couldn't be loaded" 오류가 나면 목록에서 빠졌는지, 이름이 칸에 적은 것과 같은지 봅니다.

### 30-8 따라하기 — 처음부터 끝까지

1. `LanternControls`에 `Gameplay/Pause`와 `Menu/Back`을 만들고 `HUD`에 `MenuMode`를 붙인다.
2. `SettingsPanel`을 만들어 프리팹으로 저장한다.
3. `PausePanel`과 `PauseMenu`, `ClearPanel`과 `StageClear`를 만든다.
4. `Title` 씬을 만들고 `TitleMenu`를 붙인다. `Stage01`에서는 시험에 쓰던 `TrainingDummy`를 지운다.
5. Scene List에서 `Title`을 0번, `Stage01`을 1번으로 둔다.
6. `Title` 씬에서 실행해 아래를 차례로 확인한다.

- 시작하기를 누르면 숲길에서 시작하고 커서가 사라진다.
- `Esc`를 누르면 해골까지 모두 멈추고 커서가 나타난다. 마우스를 움직여도 카메라가 돌지 않는다.
- 설정에서 효과음을 0으로 내리고 돌아오면 발소리가 들리지 않는다. 게임을 껐다 켜도 그대로다.
- 일시정지에서 타이틀로 나갔다가 다시 시작해도 게임이 멈춰 있지 않다.
- 골렘을 쓰러뜨리면 3초 뒤 클리어 화면이 나오고, 타이틀로 돌아갈 수 있다.

## 연습문제

### 1. 멈춘 게임

`MenuMode`에서 `OnDestroy`를 지우고, 일시정지 메뉴에서 "타이틀로"를 눌러 나간 뒤 다시 "시작하기"를 눌렀습니다. 어떤 일이 생기는지와 그 이유를 쓰세요.

<details><summary>정답</summary>

`Stage01`이 열리지만 모든 것이 멈춰 있습니다. `Time.timeScale`은 씬에 속하지 않는 값이라 씬이 바뀌어도 0으로 남기 때문입니다.

</details>

### 2. 나타나지 않는 클리어 화면

`StageClear`의 `Time.unscaledDeltaTime`을 `Time.deltaTime`으로 바꾸면 클리어 화면이 어떻게 되는지 쓰세요.

<details><summary>정답</summary>

보이지 않습니다. `menuMode.Enter()`가 `timeScale`을 0으로 만든 뒤라 `Time.deltaTime`은 0입니다. `t`가 0에서 늘지 않으므로 `panel.alpha`도 0에 머뭅니다. 게임은 멈추고 커서만 나타난 상태로 남습니다.

</details>

### 3. 다시 하기 버튼

클리어 화면에 스테이지를 처음부터 다시 하는 "다시 하기" 버튼을 더하려면 `StageClear`에 무엇을 더하면 되는지 코드로 쓰세요.

<details><summary>정답</summary>

버튼 칸을 하나 더 두고, 누르면 지금 씬을 다시 엽니다.

```csharp
[SerializeField] Button retryButton;

void Awake()
{
    titleButton.onClick.AddListener(() => SceneManager.LoadScene(titleScene));
    retryButton.onClick.AddListener(() => SceneManager.LoadScene(gameObject.scene.name));
}
```

시간과 입력은 따로 되돌리지 않아도 됩니다. 씬이 바뀔 때 `MenuMode.OnDestroy`가 시간을 되돌리고 `Menu`를 끄며, 새로 열린 씬의 `PlayerInputReader`, `PauseMenu`, Cinemachine이 `Gameplay`의 액션을 다시 켭니다.

</details>

---

[<< 이전 문서](./29-inventory-drag-drop.md) / ...

[상위 문서로 돌아가기](./README.md)

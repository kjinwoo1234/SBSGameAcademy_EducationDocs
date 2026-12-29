# Chapter 36 Android 빌드와 터치 조작

## 학습 목표

- Unity Hub에 Android 빌드 모듈을 더하고, Build Profiles에서 Android로 바꿔 휴대폰용 앱 파일을 만들 수 있다.
- Player Settings에서 화면 방향과 패키지 이름을 정하고, 휴대폰의 USB 디버깅을 켜서 Build And Run으로 바로 실행할 수 있다.
- On-Screen Stick과 On-Screen Button의 Control Path를 정해, 코드를 고치지 않고 화면 터치로 Bastion을 조작할 수 있다.
- Canvas Scaler의 Match와 Safe Area로 화면 비율과 노치가 다른 휴대폰에서도 UI가 잘리지 않게 할 수 있다.

## 본문

Chapter 35에서 정한 Player Settings와 Build Profiles를 그대로 이어서 씁니다. 준비물은 Android 휴대폰 한 대와, 충전만 되는 것이 아니라 **데이터도 주고받는** USB 케이블입니다.

### 36-1 휴대폰에서 돌리려면

Chapter 35에서 만든 `Bastion.exe`는 Windows에서만 실행됩니다. 휴대폰은 운영체제가 Android라서 Windows 실행 파일을 열 수 없습니다. Android 휴대폰이 설치할 수 있는 앱 파일은 확장자가 `.apk`인 **APK** 파일입니다. Unity는 같은 프로젝트를 다른 **플랫폼**(게임이 돌아갈 기기와 운영체제의 종류)용으로도 빌드할 수 있습니다.

그런데 휴대폰에서 바로 막히는 곳이 셋 있습니다.

| 막히는 곳 | 해결 | 절 |
|---|---|---|
| 휴대폰용으로 빌드하는 기능이 설치되어 있지 않다 | Android 모듈을 더하고 플랫폼을 바꾼다 | 36-2 ~ 36-5 |
| 키보드와 게임패드가 없다 | 화면에 조이스틱과 버튼을 그린다 | 36-6 ~ 36-8 |
| 화면이 1920×1080보다 가로로 길고, 모서리에 카메라 구멍(노치)이 있다 | UI 맞춤 기준을 바꾸고 안전 영역 안에 둔다 | 36-9 ~ 36-10 |

### 36-2 Android Build Support 모듈 더하기

Chapter 01에서 에디터를 설치할 때 **Windows Build Support (IL2CPP)** 모듈을 함께 넣었습니다. Android용으로 빌드하려면 같은 자리에서 Android 모듈을 더합니다.

1. Unity 에디터를 닫고 Unity Hub를 연다.
2. 왼쪽 **설치**(Installs)를 누르고, 쓰고 있는 Unity 6000.6 오른쪽의 **관리**(Manage)를 눌러 **모듈 관리**(Manage modules)를 고른다.
3. 목록에서 **Android Build Support**를 체크한다. 왼쪽 화살표로 펼쳐 **OpenJDK**와 **Android SDK & NDK Tools**도 체크되어 있는지 확인한다.
4. 다음으로 넘어가 약관 화면이 나오면 내용을 읽고, 동의하면 동의 칸을 체크한 뒤 **설치**(Install)를 누른다.

![Unity Hub의 모듈 관리 창: 1 Android Build Support 체크, 2 펼친 아래의 OpenJDK와 Android SDK & NDK Tools, 3 설치에 필요한 디스크 용량](./img/36-hub-android-module.png)

Android 앱을 만들려면 Google이 내놓은 개발 도구 묶음이 필요합니다. **Android SDK & NDK Tools**가 그 묶음이고, **OpenJDK**는 그 도구들이 돌아가는 데 필요한 프로그램입니다. 셋을 합치면 몇 GB가 되므로 내려받는 데 시간이 걸립니다. 다 끝나면 설치 목록의 6000.6 아래에 Android 아이콘이 붙습니다.

### 36-3 Build Profiles에서 Android로 바꾸기

1. `MyBastion` 프로젝트를 열고 **File > Build Profiles**를 연다.
2. 왼쪽 **Platforms**에서 **Android**를 고른다.
3. 오른쪽 아래 **Switch Platform**을 누른다.

Chapter 35의 Windows처럼 Android 옆에 **Active**가 붙으면 바뀐 것입니다. 모듈을 설치하지 않았으면 Switch Platform 대신 Unity Hub에서 설치하라는 버튼이 보이므로 36-2로 돌아갑니다.

플랫폼을 바꾸면 Unity가 프로젝트의 그림과 소리를 모두 휴대폰에 맞는 형식으로 다시 가져옵니다. 처음에는 몇 분 걸리고, 그동안 진행 막대가 뜹니다. **Scene List**는 Windows 때 정한 `Title`(0), `Stage1`(1)이 그대로 쓰입니다. 나중에 Windows로 다시 빌드하려면 같은 방법으로 Windows를 고르고 Switch Platform을 누르면 됩니다.

### 36-4 Player Settings: 가로 고정과 패키지 이름

Build Profiles 오른쪽 위 **Player Settings**를 누릅니다. Chapter 35에서 본 창인데, 위쪽에 플랫폼별 탭이 있어서 **Android 탭**(로봇 모양 아이콘)을 골라야 Android 설정이 보입니다. Company Name, Product Name, Version은 플랫폼과 상관없이 함께 쓰므로 Chapter 35의 값이 그대로 있습니다.

| 칸 | 값 | 뜻 |
|---|---|---|
| Resolution and Presentation > Default Orientation | Landscape Left | 휴대폰을 가로로 눕힌 방향으로 고정한다. 휴대폰을 세워도 화면이 돌지 않는다 |
| Other Settings > Override Default Package Name | 켬 | 패키지 이름을 직접 정한다 |
| Other Settings > Package Name | `com.myname.bastion` | 앱마다 하나뿐인 이름. `myname` 자리에 본인 영어 이름을 쓴다 |
| Other Settings > Scripting Backend | IL2CPP | C# 코드를 휴대폰이 바로 실행하는 형태로 바꾸는 방식 |
| Other Settings > Target Architectures | ARM64 체크 | 요즘 휴대폰 칩의 방식. 최신 휴대폰은 이것만 받는다 |

Bastion은 가로로 긴 횡스크롤 게임이라 세로 화면에서는 앞이 거의 보이지 않습니다. 그래서 가로로 고정합니다.

**패키지 이름**은 휴대폰이 앱을 구분하는 이름입니다. 같은 패키지 이름의 앱을 다시 설치하면 새 앱이 생기지 않고 기존 앱을 바꿔 덮습니다. 보통 `com.회사나본인이름.게임이름`처럼 점으로 나눠 짓고, 칸마다 영어 소문자로 시작해 영어, 숫자, `_`만 씁니다. 한글, 띄어쓰기, `-`는 쓸 수 없습니다. Override를 켜지 않으면 Company Name과 Product Name으로 자동으로 지어지는데, Chapter 35에서 Company Name을 한글로 적었다면 그 이름이 규칙에 맞지 않아 빌드가 실패할 수 있습니다.

![Player Settings의 Android 탭: 1 로봇 모양 Android 탭, 2 Default Orientation Landscape Left, 3 Override Default Package Name 체크와 Package Name, 4 Scripting Backend IL2CPP와 ARM64 체크](./img/36-player-settings-android.png)

### 36-5 휴대폰 준비: 개발자 옵션과 USB 디버깅

컴퓨터가 케이블로 휴대폰에 앱을 바로 설치하려면, 휴대폰이 그것을 허락해야 합니다. 이 허락은 보통 사람에게는 숨겨진 **개발자 옵션** 메뉴에 있습니다.

1. 휴대폰의 **설정 > 휴대전화 정보**로 들어간다. 기종에 따라 그 안의 **소프트웨어 정보**까지 들어가야 한다.
2. **빌드 번호**를 빠르게 7번 누른다. 잠금 화면 비밀번호를 물으면 넣는다. "개발자 모드를 켰습니다"라는 안내가 뜬다.
3. **설정**으로 돌아가 맨 아래에 새로 생긴 **개발자 옵션**을 연다.
4. **USB 디버깅**을 켠다.
5. USB 케이블로 휴대폰을 컴퓨터에 꽂는다. 휴대폰에 "USB 디버깅을 허용하시겠습니까?" 창이 뜨면 **이 컴퓨터에서 항상 허용**을 체크하고 **허용**을 누른다.

**USB 디버깅**은 케이블로 연결한 컴퓨터가 휴대폰에 앱을 설치하고, 실행하고, 오류 기록을 읽을 수 있게 하는 기능입니다. 허용 창을 놓쳤다면 케이블을 뽑았다 다시 꽂으면 다시 뜹니다. 게임 개발이 끝나면 개발자 옵션에서 USB 디버깅을 꺼 두는 것이 안전합니다.

### 36-6 화면 위의 조이스틱: On-Screen Stick

휴대폰에는 화살표 키가 없습니다. 화면에 조이스틱 그림을 그리고 손가락으로 끌게 해야 합니다. 그렇다고 `PlayerInputReader`에 "터치를 읽는 코드"를 따로 넣으면, Chapter 06에서 액션과 바인딩을 나눈 의미가 사라집니다.

Input System은 이것을 **가짜 게임패드**로 풉니다. 화면의 조이스틱을 끌면 Input System이 "게임패드의 왼쪽 스틱이 움직였다"고 꾸며 알립니다. Chapter 06에서 `Move` 액션에 이미 `Left Stick/X [Gamepad]` 바인딩을 넣었으므로, 기사는 진짜 게임패드를 움직인 것처럼 걷습니다. 코드는 한 줄도 고치지 않습니다. 이 일을 하는 컴포넌트가 **On-Screen Stick**이고, 어떤 게임패드 부품인 척할지 정하는 칸이 **Control Path**입니다.

먼저 터치 조작만 담을 Canvas를 `Stage1`에 따로 만듭니다. `HUD` 아래에 두지 않는 이유는 36-8에서 PC에서는 통째로 숨기기 위해서입니다.

1. Hierarchy의 **+ > UI (Canvas) > Canvas**로 `TouchControls`를 만든다. Render Mode는 Screen Space - Overlay, **Sort Order**를 10으로 둔다.
2. Canvas Scaler를 Chapter 28처럼 Scale With Screen Size, 1920 × 1080으로 두고 **Match**만 1로 둔다. 이유는 36-9에서 설명한다.
3. `TouchControls` 아래에 빈 오브젝트 `SafeArea`를 stretch로 만든다. 36-10에서 쓴다.

**Sort Order**는 Canvas가 여러 개일 때 그리는 순서입니다. 숫자가 클수록 위에 그려지고, 터치도 먼저 받습니다. `HUD`는 0이므로 10으로 두면 대화 상자나 보스 체력바가 버튼과 겹쳐도 버튼이 위에 보이고 눌립니다.

`SafeArea` 아래에 조이스틱을 만듭니다. 동그란 그림은 Chapter 33의 Slider 손잡이에 처음부터 들어 있던 Unity 기본 그림 `Knob`을 씁니다. Image의 Source Image 오른쪽 동그라미 버튼을 눌러 목록에서 `Knob`을 고릅니다.

| 오브젝트 | Rect Transform | 내용 |
|---|---|---|
| `StickBase` | 앵커 왼쪽 아래, (220, 220), 260×260 | Image `Knob`, 흰색 불투명도 25%. 조이스틱이 움직이는 바탕 |
| └ `Stick` | 가운데, (0, 0), 120×120 | Image `Knob`, 흰색 불투명도 60%, **On-Screen Stick** |

`Stick`을 선택하고 **Add Component > Input > On-Screen Stick**을 붙입니다.

| 칸 | 값 | 뜻 |
|---|---|---|
| Movement Range | 100 | 가운데에서 이만큼 끌면 스틱을 끝까지 민 것으로 친다. 바탕의 반지름 130보다 조금 작게 둔다 |
| Control Path | `Left Stick [Gamepad]` | 게임패드 왼쪽 스틱인 척한다. 경로 글자로는 `<Gamepad>/leftStick` |
| Behaviour | Relative Position With Static Origin | 바탕은 제자리에 있고, 처음 누른 곳에서 얼마나 끌었는지로 기울인다 |

Control Path 칸을 누르면 Chapter 06에서 바인딩의 Path를 고를 때와 같은 목록이 열립니다. **Gamepad > Left Stick**을 고릅니다.

![Stick의 On-Screen Stick: 1 Movement Range 100, 2 Control Path Left Stick [Gamepad], 3 Behaviour Relative Position With Static Origin, 4 Scene 뷰의 반투명 동그란 바탕과 스틱](./img/36-onscreen-stick.png)

에디터에서 실행하고 마우스로 `Stick`을 끌어 봅니다. EventSystem은 마우스 클릭도 터치처럼 UI에 전하므로 휴대폰 없이도 시험할 수 있습니다. 오른쪽으로 끌면 기사가 오른쪽으로 걷고, 놓으면 스틱이 가운데로 돌아오며 멈춥니다.

### 36-7 On-Screen Button으로 점프, 공격, 구르기

버튼도 같은 생각입니다. **On-Screen Button**을 누르고 있는 동안 Control Path의 게임패드 버튼이 눌린 것으로 꾸밉니다. 손을 떼면 뗀 것으로 꾸밉니다. 그래서 Chapter 09의 가변 점프처럼 "누르고 있는 시간"을 쓰는 동작도 그대로 됩니다.

Chapter 06의 조작표에서 각 액션에 연결한 게임패드 버튼을 그대로 고릅니다.

| 버튼 오브젝트 | Rect Transform | 글자 | Control Path | 움직이는 액션 |
|---|---|---|---|---|
| `JumpButton` | 앵커 오른쪽 아래, (-200, 180), 180×180 | 점프 | `Button South [Gamepad]` | Jump |
| `AttackButton` | 앵커 오른쪽 아래, (-420, 140), 150×150 | 공격 | `Button West [Gamepad]` | Attack |
| `DashButton` | 앵커 오른쪽 아래, (-200, 400), 150×150 | 구르기 | `Right Shoulder [Gamepad]` | Dash |
| `InteractButton` | 앵커 오른쪽 아래, (-420, 360), 120×120 | 대화 | `Button North [Gamepad]` | Interact |
| `PauseButton` | 앵커 오른쪽 위, (-90, -90), 100×100 | II | `Start [Gamepad]` | Pause |

1. `SafeArea` 아래에 **UI (Canvas) > Image**로 `JumpButton`을 만들고 Source Image에 `Knob`, 흰색 불투명도 40%를 둔다.
2. 자식으로 **UI (Canvas) > Text - TextMeshPro**를 stretch로 만들고, Chapter 29의 `Galmuri11 Pixel` 폰트로 "점프"를 가운데에 쓴다.
3. `JumpButton`에 **Add Component > Input > On-Screen Button**을 붙이고 Control Path에서 **Gamepad > Button South**를 고른다.
4. 나머지 네 버튼도 위 표대로 만든다.

**Button** 컴포넌트가 아니라 Image에 On-Screen Button을 붙인다는 점에 주의합니다. Chapter 31의 Button은 "눌렀다 뗀 순간"에 함수를 부르는 UI이고, On-Screen Button은 "누르고 있는 동안" 게임패드 버튼을 꾸미는 부품이라 하는 일이 다릅니다.

실행해 마우스로 각 버튼을 눌러 봅니다. 점프 버튼을 짧게 누르면 낮게, 길게 누르면 높게 뜨는지, 공격 버튼을 박자에 맞춰 누르면 콤보가 이어지는지, 수호령 앞에서 대화 버튼으로 대사가 넘어가는지, 일시정지 버튼으로 Chapter 33의 메뉴가 열리는지 확인합니다. 메뉴의 버튼은 Chapter 31의 Button이라 손가락으로 바로 누를 수 있습니다.

> 마우스는 손가락이 하나뿐이라 스틱을 끌면서 점프 버튼을 누를 수는 없습니다. 두 손가락으로 함께 누르는 것은 휴대폰에서 확인합니다.

![TouchControls를 켠 Game 뷰: 1 왼쪽 아래 조이스틱, 2 오른쪽 아래 점프·공격·구르기·대화 버튼, 3 오른쪽 위 일시정지 버튼, 4 왼쪽 위 체력바](./img/36-touch-layout.png)

### 36-8 PC에서는 터치 버튼 숨기기

이대로 Windows용으로 빌드하면 PC 화면에도 조이스틱이 보입니다. 휴대폰에서만 보이게 하는 작은 스크립트를 `Scripts/UI`에 만들어 `TouchControls`에 붙입니다.

```csharp
using UnityEngine;

namespace Bastion.UI
{
    /// <summary>휴대폰에서만 터치 조작 화면을 보인다. 에디터에서는 시험할 수 있게 켜 둘 수 있다.</summary>
    public sealed class TouchControlsVisibility : MonoBehaviour
    {
        [SerializeField] bool showInEditor = true;

        void Awake()
        {
            bool show = Application.isMobilePlatform || (Application.isEditor && showInEditor);
            gameObject.SetActive(show);
        }
    }
}
```

#### 코드 해석

- `Application.isMobilePlatform`: 휴대폰이나 태블릿에서 실행 중이면 `true`입니다. Windows 빌드에서는 `false`라서 터치 화면이 꺼집니다.
- `Application.isEditor`: 에디터에서 플레이 중이면 `true`입니다. **Show In Editor**를 켜 두면 에디터에서 마우스로 시험할 수 있고, 끄면 에디터에서도 숨습니다.
- `gameObject.SetActive(show)`: 자기 자신을 끄면 자식인 스틱과 버튼까지 모두 꺼집니다.

### 36-9 가로로 더 긴 화면과 Canvas Scaler Match

요즘 휴대폰 화면은 가로 2400, 세로 1080처럼 1920×1080보다 **가로로 더 깁니다.** Chapter 28에서 Canvas Scaler의 **Match**는 "기준과 비율이 다를 때 너비(0)와 높이(1) 중 무엇에 맞출지"라고 배웠습니다. 2400×1080 화면에서 Match에 따라 UI가 어떻게 되는지 계산해 봅니다. 배율은 UI를 몇 배로 키워 그리는지이고, "UI 화면"은 UI가 생각하는 화면 크기입니다.

| Match | 배율 | UI 화면 | 결과 |
|---|---|---|---|
| 0 (너비) | 1.25 | 1920 × 864 | 위아래가 1080에서 864로 줄어, 1080 기준으로 놓은 UI가 위아래로 넘친다 |
| 0.5 (반반) | 1.12 | 2147 × 966 | 덜하지만 여전히 위아래가 모자란다 |
| 1 (높이) | 1.00 | 2400 × 1080 | 높이는 그대로 1080, 남는 가로 480은 양옆 여백이 된다 |

그래서 가로로 쓰는 게임은 휴대폰에서 **Match를 1**로 둡니다. 앵커를 모서리에 둔 UI는 모서리에 붙은 채로 있고, 가운데 앵커의 대화 상자와 보스 체력바는 가운데에 그대로 있습니다. 1920×1080 PC 화면에서는 Match가 무엇이든 배율이 1이므로 PC에서 보던 모습은 바뀌지 않습니다.

`Stage1`의 `HUD`, `Title`의 `Canvas`도 Match를 1로 바꿉니다. 바꾼 뒤 Game 뷰 위쪽의 해상도 목록에서 **+** 를 눌러 2400 × 1080 크기를 더해 고르고, 체력바, 대화 상자, 일시정지 메뉴가 화면 안에 다 들어오는지 봅니다.

게임 화면 쪽은 Chapter 14의 Pixel Perfect Camera가 맡습니다. 1080은 기준 216의 정확히 5배라서 픽셀 크기는 PC와 같고, 가로가 넓은 만큼 성채의 좌우가 조금 더 보일 뿐입니다.

> 4:3 비율 태블릿처럼 1920×1080보다 **세로로 더 긴** 화면에서는 반대로 Match 1이 좌우를 넘치게 합니다. 이 과정은 휴대폰을 기준으로 하므로 1로 둡니다.

### 36-10 노치를 피하는 Safe Area

휴대폰 화면 모서리에는 앞 카메라 구멍(노치)이 있거나 모서리가 둥글게 깎여 있습니다. 가로로 눕히면 그 구멍이 화면 왼쪽이나 오른쪽에 옵니다. 왼쪽 위에 붙인 체력바가 그 자리에 오면 가려집니다. 휴대폰이 알려 주는 "가려지지 않는 사각형"을 **Safe Area**(안전 영역)라고 하고, Unity에서는 `Screen.safeArea`로 읽습니다.

안전 영역에 맞춰 크기를 줄이는 오브젝트를 하나 두고, 가려지면 안 되는 UI를 그 자식으로 넣습니다. `Scripts/UI`에 만듭니다.

```csharp
using UnityEngine;

namespace Bastion.UI
{
    /// <summary>휴대폰 화면의 노치와 둥근 모서리를 피해, 이 오브젝트를 안전 영역 크기에 맞춘다.</summary>
    [RequireComponent(typeof(RectTransform))]
    public sealed class SafeAreaFitter : MonoBehaviour
    {
        RectTransform rect;
        Rect applied;

        void Awake() => rect = GetComponent<RectTransform>();

        void Update()
        {
            if (Screen.safeArea != applied)
                Fit(Screen.safeArea);
        }

        void Fit(Rect area)
        {
            applied = area;

            Vector2 min = area.position;
            Vector2 max = area.position + area.size;
            min.x /= Screen.width;
            min.y /= Screen.height;
            max.x /= Screen.width;
            max.y /= Screen.height;

            rect.anchorMin = min;
            rect.anchorMax = max;
            rect.offsetMin = Vector2.zero;
            rect.offsetMax = Vector2.zero;
        }
    }
}
```

#### 코드 해석

- `Screen.safeArea`: 안전 영역을 픽셀 단위 `Rect`로 돌려줍니다. `position`은 왼쪽 아래 모서리, `size`는 너비와 높이입니다.
- `min.x /= Screen.width`: Chapter 28의 앵커는 0~1 비율입니다. 픽셀 위치를 화면 크기로 나눠 비율로 바꿉니다. 2400×1080 화면의 왼쪽에 노치가 100픽셀, 아래에 손짓 막대가 40픽셀 있으면 앵커는 왼쪽 아래 (0.042, 0.037), 오른쪽 위 (1, 1)이 됩니다.
- `offsetMin`, `offsetMax`를 0으로: stretch 앵커의 Left, Top, Right, Bottom을 모두 0으로 두는 것과 같습니다. 오브젝트가 앵커 사각형을 꽉 채웁니다.
- `Update`에서 `applied`와 비교: 매 프레임 앵커를 다시 쓰지 않고, 안전 영역이 바뀐 때만 맞춥니다. 처음 프레임에는 `applied`가 (0, 0, 0, 0)이라 반드시 한 번 맞춥니다.

`TouchControls`의 `SafeArea`에 붙입니다. `HUD`에도 stretch 빈 오브젝트 `SafeArea`를 만들어 붙이고, `PlayerHealth`와 `BossHUD`를 그 아래로 끌어 옮깁니다. 새로 만든 `SafeArea`는 Hierarchy에서 `HUD`의 맨 위 자식으로 끌어 올립니다. 아래에 있는 오브젝트가 위에 그려지므로(Chapter 28), 맨 아래에 두면 일시정지 화면이 체력바를 덮지 못합니다. 화면 전체를 어둡게 덮는 `ScreenMessage`, `PauseMenu`와 대화 상자 `DialogueBox`는 그대로 `HUD` 바로 아래에 둡니다. 덮는 판은 노치까지 덮어야 자연스럽기 때문입니다. 자식으로 옮겨도 Inspector 칸에 넣은 연결은 끊어지지 않습니다.

휴대폰 없이 확인하려면 Game 뷰 왼쪽 위의 **Game**을 눌러 **Simulator**로 바꿉니다. 위쪽 목록에서 노치가 있는 휴대폰 기종을 고르고 가로로 돌리면, 그 기종의 화면 모양과 안전 영역으로 실행됩니다. 마우스 클릭은 터치로 들어갑니다.

![Simulator 화면: 1 Game에서 Simulator로 바꾼 탭, 2 고른 휴대폰 기종과 가로 돌리기 버튼, 3 노치를 피해 안쪽으로 들어온 체력바, 4 노치 근처까지 덮는 어두운 일시정지 화면](./img/36-device-simulator.png)

### 36-11 Build And Run

준비가 끝났습니다. 휴대폰을 케이블로 꽂은 채 Build Profiles를 엽니다.

1. Android가 Active인지 확인한다.
2. Platform Settings의 **Run Device** 목록을 펼쳐 내 휴대폰 이름을 고른다. 없으면 **Refresh**를 누른다.
3. **Development Build**는 끈다.
4. 오른쪽 아래 **Build And Run**을 누르고, 프로젝트 폴더 안에 `Builds/Android` 폴더를 만들어 파일 이름 `Bastion.apk`로 저장한다.

**Build And Run**은 빌드가 끝나면 그 파일을 Run Device에 설치하고 바로 실행까지 해 줍니다. 처음 Android 빌드는 Android 도구들이 준비 작업을 하느라 10분 넘게 걸리기도 합니다. 두 번째부터는 빨라집니다. 휴대폰 화면이 꺼져 잠겨 있으면 실행되지 않을 수 있으니 켜 둡니다.

케이블 없이 다른 사람에게 줄 때는 **Build**만 눌러 만든 `Bastion.apk` 파일 하나를 휴대폰에 복사해 열어 설치합니다. Windows 빌드처럼 폴더째 줄 필요가 없습니다. 이때 휴대폰이 "출처를 알 수 없는 앱"이라며 설치 허용을 물으면, 믿을 수 있는 내 파일일 때만 허용합니다.

휴대폰에서 실행되면 Chapter 35-4의 점검 목록을 터치로 다시 해 봅니다. 휴대폰에서는 Esc가 없으므로 일시정지 버튼을 쓰고, 타이틀의 종료 버튼을 누르면 앱이 닫히는지 봅니다.

### 36-12 문제 해결 표

| 증상 | 원인 | 해결 |
|---|---|---|
| Build Profiles에서 Android를 골라도 Switch Platform이 없다 | Android 모듈이 설치되지 않았다 | 36-2대로 Unity Hub에서 모듈을 더한다 |
| Run Device 목록에 휴대폰이 없다 | USB 디버깅이 꺼졌거나, 허용 창을 누르지 않았거나, 충전 전용 케이블이다 | 36-5를 다시 하고, 케이블을 뽑았다 꽂아 허용 창을 누른다. 다른 케이블로 바꿔 본다. 그래도 안 되면 휴대폰 제조사의 USB 드라이버를 설치한다 |
| 패키지 이름이 올바르지 않다는 오류로 빌드가 멈춘다 | 패키지 이름에 한글, 띄어쓰기, `-`가 있거나 Company Name이 한글이다 | 36-4대로 Override를 켜고 `com.myname.bastion` 형식으로 짓는다 |
| 빌드가 Gradle이라는 말이 들어간 오류로 실패한다 | 프로젝트 폴더 경로에 한글이나 띄어쓰기가 있다 | Chapter 01의 권장처럼 `C:\UnityProjects\MyBastion` 같은 영어 경로로 옮겨 연다 |
| 앱이 세로로 켜진다 | Default Orientation이 Auto Rotation이나 Portrait다 | 36-4대로 Landscape Left로 바꾼다 |
| 화면 버튼을 눌러도 기사가 반응하지 않는다 | Control Path가 비었거나 다른 버튼을 골랐다. 씬에 EventSystem이 없다 | 36-7의 표와 대조한다. Hierarchy에 EventSystem이 있는지 본다 |
| 버튼 일부가 눌리지 않는다 | 다른 UI가 위에 덮여 터치를 가로챈다 | `TouchControls`의 Sort Order가 `HUD`보다 큰지 본다 |
| 체력바가 카메라 구멍에 가려진다 | 체력바가 Safe Area 밖에 있다 | 36-10대로 `HUD/SafeArea` 아래로 옮긴다 |
| "앱이 설치되지 않았습니다"가 뜬다 | 같은 패키지 이름으로 다른 컴퓨터에서 만든 앱이 이미 설치되어 있다 | 휴대폰에서 이전 Bastion을 지우고 다시 Build And Run한다 |

### 36-13 따라하기 — 휴대폰 속의 기사

1. Unity Hub에서 Android Build Support와 OpenJDK, Android SDK & NDK Tools를 더한다.
2. Build Profiles에서 Android로 Switch Platform한다.
3. Player Settings의 Android 탭에서 Landscape Left, 패키지 이름, IL2CPP와 ARM64를 확인한다.
4. 휴대폰의 개발자 옵션과 USB 디버깅을 켜고 케이블로 연결해 허용한다.
5. `Stage1`에 `TouchControls` Canvas(Sort Order 10, Match 1)와 `SafeArea`를 만든다.
6. `StickBase`와 On-Screen Stick을 단 `Stick`, On-Screen Button을 단 버튼 다섯 개를 36-7의 표대로 만든다. 에디터에서 마우스로 모두 시험한다.
7. `TouchControlsVisibility`를 `TouchControls`에, `SafeAreaFitter`를 두 `SafeArea`에 붙이고 `PlayerHealth`, `BossHUD`를 `HUD/SafeArea` 아래로 옮긴다. `HUD/SafeArea`는 `HUD`의 맨 위 자식으로 둔다.
8. `HUD`와 `Title`의 `Canvas`의 Match를 1로 바꾸고 Simulator에서 노치 있는 기종으로 확인한다.
9. Run Device에 휴대폰을 고르고 Build And Run으로 `Builds/Android/Bastion.apk`를 만든다.
10. 휴대폰에서 타이틀부터 보스까지 터치로 해 본다. 스틱을 끌면서 다른 손가락으로 점프가 되는지 확인한다.

여기까지 하면 Bastion을 Android 휴대폰에서 터치로 끝까지 할 수 있습니다. Google Play 같은 앱 마켓에 올리는 일은 이 과정에서 다루지 않습니다.

## 연습문제

### 1. 쓸 수 있는 패키지 이름

패키지 이름 후보 넷 가운데 쓸 수 있는 것을 고르고, 나머지가 안 되는 이유를 하나씩 쓰세요. 36-4의 규칙으로 판단합니다.

- `com.myname.bastion`
- `com.my-name.bastion`
- `com.김기사.bastion`
- `com.myname.2bastion`

<details><summary>정답</summary>

`com.myname.bastion`만 쓸 수 있습니다.

- `com.my-name.bastion`: `-`는 쓸 수 없습니다.
- `com.김기사.bastion`: 한글은 쓸 수 없습니다.
- `com.myname.2bastion`: 점으로 나눈 칸마다 영어 소문자로 시작해야 하는데 `2bastion`은 숫자로 시작합니다.

</details>

### 2. 공격 버튼 하나 더 만들기

On-Screen Button을 붙인 새 Image를 하나 더 만들어, 누르면 `Jump` 액션이 아니라 `Attack` 액션이 움직이게 하려고 합니다. 바꿀 칸 이름과 고를 값을 쓰고, 코드를 고쳐야 하는지도 가짜 게임패드라는 생각으로 설명하세요.

<details><summary>정답</summary>

On-Screen Button의 **Control Path**에서 **Gamepad > Button West**(`Button West [Gamepad]`)를 고릅니다. 버튼을 누르면 Input System은 게임패드의 West 버튼이 눌렸다고 알립니다. `Attack` 액션에는 Chapter 18에서 이미 `Button West [Gamepad]` 바인딩을 넣었으므로 그대로 `Attack`이 움직입니다. 코드는 고치지 않습니다.

</details>

### 3. Match에 따른 UI 화면 높이

가로 2340, 세로 1080인 휴대폰에서 Canvas Scaler의 Reference Resolution이 1920 × 1080일 때, Match를 0으로 둘 때와 1로 둘 때 UI 화면의 높이를 각각 구하세요. Match 0은 너비 비율, Match 1은 높이 비율로 배율을 정하고, 높이는 정수로 반올림합니다.

<details><summary>정답</summary>

- Match 0: 배율이 2340 ÷ 1920 = 1.21875입니다. 높이는 1080 ÷ 1.21875 ≈ 886으로 줄어듭니다.
- Match 1: 배율이 1080 ÷ 1080 = 1입니다. 높이는 1080 그대로입니다.

</details>

---

[<< 이전 문서](./35-build-portfolio.md) / ...

[상위 문서로 돌아가기](./README.md)

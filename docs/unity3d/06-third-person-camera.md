# Chapter 06 3인칭 카메라

## 학습 목표

- Cinemachine의 FreeLook Camera로 캐릭터 주위를 도는 3인칭 카메라를 만들 수 있다.
- Orbital Follow와 Rotation Composer가 각각 카메라의 위치와 방향을 정한다는 것을 구분할 수 있다.
- 마우스 움직임을 Input System의 Look 액션으로 받아 카메라를 돌리고, 마우스 커서를 화면에 가둘 수 있다.
- Deoccluder로 카메라가 벽 뒤로 들어가 캐릭터를 가리는 문제를 막을 수 있다.

## 본문

### 06-1 3인칭 카메라가 할 일

2D 과정의 카메라는 기사 옆에서 따라가기만 하면 됐습니다. 3D의 **3인칭 카메라**는 캐릭터 등 뒤 조금 위에서 캐릭터를 비추고, 플레이어가 마우스를 움직이면 캐릭터 둘레를 **빙 돌며** 다른 쪽을 보여 줍니다. 여기에 벽에 가로막히면 캐릭터 쪽으로 다가와야 하고, 땅속으로 파고들면 안 됩니다.

해야 할 일을 나눠 보면 두 가지입니다.

| 일 | 내용 |
|---|---|
| 어디에 있을까 | 캐릭터를 가운데 둔 공 모양 궤도 위의 한 점. 마우스로 궤도 위를 옮긴다 |
| 어디를 볼까 | 늘 캐릭터의 어깨쯤을 본다 |

2D 과정에서 쓴 **Cinemachine**이 이 두 가지를 설정만으로 해 줍니다. 2D 과정 Chapter 14에서 배운 대로 실제 카메라(`Main Camera`)는 **Cinemachine Brain**이 움직이고, 우리는 "어떻게 찍을지"를 담은 **Cinemachine Camera**만 만듭니다.

### 06-2 카메라가 볼 점 만들기

카메라가 `Player`의 위치를 그대로 보면 발밑을 보게 됩니다. 어깨 높이에 빈 오브젝트를 하나 두고 그곳을 보게 합니다.

1. **Window > Package Management > Package Manager**의 Unity Registry에서 **Cinemachine**을 설치한다. 2D 과정과 같은 방법이다.
2. `Player`를 우클릭하고 **Create Empty**로 자식을 만들어 이름을 `CameraTarget`으로 짓는다.
3. `CameraTarget`의 Position을 (0, 1.5, 0)으로 둔다.

### 06-3 FreeLook Camera 만들기

1. Hierarchy의 **+ > Cinemachine > Targeted Cameras > FreeLook Camera**를 누르고 이름을 `CM PlayerCamera`로 짓는다. `Main Camera`에는 Cinemachine Brain이 자동으로 붙는다.
2. `CM PlayerCamera`의 **Cinemachine Camera** 컴포넌트에서 **Tracking Target**에 `CameraTarget`을 끌어다 놓는다.
3. **Lens**의 **Vertical FOV**를 50으로 둔다.

만들어진 `CM PlayerCamera`의 Inspector에는 아래 컴포넌트 네 개가 붙어 있습니다. 꺼진 채로 함께 붙는 **Cinemachine FreeLook Modifier**는 이 과정에서 쓰지 않으니 그대로 둡니다.

| 컴포넌트 | 맡은 일 |
|---|---|
| Cinemachine Camera | 무엇을 따라갈지(Tracking Target), 렌즈(시야각) |
| Cinemachine Orbital Follow | **위치**. 대상 둘레의 궤도 위에 카메라를 둔다 |
| Cinemachine Rotation Composer | **방향**. 대상이 화면의 정해진 자리에 오도록 카메라를 돌린다 |
| Cinemachine Input Axis Controller | 입력을 받아 궤도 위의 자리를 옮긴다 |

![CM PlayerCamera의 Inspector: 1 Cinemachine Camera의 Tracking Target(CameraTarget), 2 Lens의 Vertical FOV, 3 Orbital Follow, 4 Rotation Composer, 5 Input Axis Controller](./img/06-freelook-components.png)

**Vertical FOV**(Field Of View, 시야각)는 카메라가 위아래로 몇 도를 한 화면에 담는지입니다. 값이 크면 넓게 보이지만 멀리 있는 것이 작아지고, 작으면 망원경처럼 좁게 보입니다. 3인칭 액션 게임은 40~60 사이를 많이 씁니다.

### 06-4 Orbital Follow로 궤도 정하기

**Orbital Follow**는 대상 둘레에 보이지 않는 궤도를 만들고, 카메라를 그 궤도 위에 둡니다. 궤도 위의 자리는 각도 두 개로 정합니다.

| 축 | 뜻 | 이 게임 설정 |
|---|---|---|
| Horizontal Axis | 대상 둘레를 수평으로 몇 도 돌았는가 | Range -180~180, Wrap 켬. 끝없이 돈다 |
| Vertical Axis | 위아래로 몇 도 올라갔는가 | Range -10~60. 땅 밑으로 많이 내려가지 않게 |
| Radius | 대상에서 얼마나 떨어졌는가 | 4 |

1. `CM PlayerCamera`의 **Cinemachine Orbital Follow**에서 **Orbit Style**을 `Sphere`로 둔다.
2. **Radius**를 4로 둔다.
3. **Vertical Axis**를 펼쳐 **Range**를 (-10, 60)으로, **Value**를 15로 둔다.
4. **Horizontal Axis**의 **Wrap**이 켜져 있는지 확인한다.
5. **Position Damping**을 (0.5, 0.5, 0.5)쯤으로 둔다.

Scene 뷰에서 `CM PlayerCamera`를 선택하면 `Player` 둘레에 궤도 선이 보입니다. Horizontal Axis와 Vertical Axis의 Value를 끌어 보면 카메라가 그 선을 따라 움직입니다.

**Damping**은 2D 과정의 Position Composer에서 본 것처럼 늦게 따라가는 정도입니다. 0이면 딱 붙어 따라가고, 클수록 느긋하게 따라옵니다.

**Orbit Style**의 `Three Ring`은 높이별로 반지름이 다른 고리 세 개를 이어 궤도를 만드는 방식입니다. 위에서 볼 때는 멀리, 아래에서 볼 때는 가까이 오게 하고 싶을 때 씁니다. 이 과정은 단순한 `Sphere`를 씁니다.

![Scene 뷰에 그려진 궤도: 1 CameraTarget을 가운데 둔 공 모양 궤도, 2 궤도 위의 카메라, 3 Orbital Follow의 Orbit Style Sphere와 Radius 4, 4 Vertical Axis Range](./img/06-orbital-follow.png)

### 06-5 Rotation Composer로 바라보기

**Rotation Composer**는 대상이 화면의 정해진 자리에 오도록 카메라 방향을 돌립니다. 2D 과정의 Position Composer가 카메라를 **옮겨서** 대상을 화면 자리에 맞췄다면, Rotation Composer는 카메라를 **돌려서** 맞춥니다.

| 칸 | 뜻 |
|---|---|
| Screen Position | 대상을 화면 어디에 둘지. (0, 0)이 화면 가운데 |
| Dead Zone | 대상이 이 안에서 움직이면 카메라가 돌지 않는다 |
| Damping | 방향을 늦게 따라가는 정도 |

기본값은 대상을 화면 가운데에 둡니다. 이 게임은 기본값을 그대로 씁니다. 캐릭터를 화면 조금 왼쪽에 두고 오른쪽 앞을 넓게 보여 주고 싶다면 Screen Position x를 -0.1쯤으로 옮기면 됩니다.

### 06-6 마우스로 돌리기

이제 마우스를 움직이면 궤도 위의 자리가 바뀌게 합니다.

1. `LanternControls`를 열고 `Gameplay`에 `Look` 액션을 만든다. **Action Type**은 `Value`, **Control Type**은 `Vector 2`로 둔다.
2. 바인딩에 `Delta [Mouse]`를 지정한다. **Delta**는 직전 프레임부터 마우스가 움직인 거리다. 저장한다.
3. `CM PlayerCamera`의 **Cinemachine Input Axis Controller**에서 **Look Orbit X** 항목을 펼친다.
4. Project 창에서 `LanternControls`를 펼쳐 `Gameplay/Look`을 **Input Action** 칸에 끌어다 놓는다. 처음에 들어 있던 Cinemachine 기본 액션 `CM Default/Look`은 이것으로 바뀐다. Look Orbit X는 그 값의 x(좌우)를 Horizontal Axis에 넣는다.
5. **Look Orbit Y**도 펼쳐 같은 `Gameplay/Look`을 끌어다 놓는다. y(위아래)는 Vertical Axis에 들어간다.
6. 두 항목 모두 **Cancel Delta Time**을 켠다. 마우스 Delta는 한 프레임 동안 움직인 거리라서 이미 프레임 시간이 들어 있다. 꺼 두면 여기에 프레임 시간이 한 번 더 곱해져, 프레임 수가 높은 컴퓨터일수록 카메라가 느리게 돈다.
7. 실행하고 마우스를 움직여 본다.

![Input Axis Controller: 1 Look Orbit X의 Input Action(Gameplay/Look)과 Gain, 2 Look Orbit Y의 Input Action과 Gain](./img/06-input-axis-controller.png)

도는 속도와 방향은 **Gain**으로 맞춥니다. Gain은 입력에 곱하는 수입니다. 이 과정에서는 X를 0.1, Y를 -0.1에서 시작합니다. Y가 음수면 마우스를 위로 올릴 때 Vertical Axis 값이 줄어 카메라가 궤도 아래쪽으로 내려가고, 화면은 위를 올려다보게 됩니다. 반대로 움직이게 하고 싶으면 부호를 바꾸고, 너무 빠르면 크기를 줄입니다. 마우스 감도는 사람마다 취향이 달라서 정답이 없으니 직접 움직여 보며 맞춥니다.

> 게임패드의 오른쪽 스틱은 마우스와 값의 크기가 크게 달라서 같은 Gain으로 맞출 수 없습니다. 이 과정은 카메라를 마우스로만 돌립니다.

### 06-7 마우스 커서 가두기

마우스로 카메라를 돌리다 보면 커서가 화면 밖으로 나가 다른 창을 누르게 됩니다. 게임 중에는 커서를 숨기고 화면 가운데에 가둡니다. `Assets/_Lantern/Scripts` 아래에 `Core` 폴더를 만들고, 그 안에 아래 스크립트를 만들어 `CM PlayerCamera`에 붙입니다.

```csharp
using UnityEngine;

namespace Lantern.Core
{
    /// <summary>
    /// 켜져 있는 동안 마우스 커서를 숨기고 화면 가운데에 가둔다.
    /// </summary>
    public sealed class CursorLock : MonoBehaviour
    {
        void OnEnable()
        {
            Cursor.lockState = CursorLockMode.Locked;
            Cursor.visible = false;
        }

        void OnDisable()
        {
            Cursor.lockState = CursorLockMode.None;
            Cursor.visible = true;
        }
    }
}
```

#### 코드 해석

- `Cursor.lockState = CursorLockMode.Locked`: 커서를 화면 가운데에 묶습니다. 커서는 움직이지 않지만 마우스 Delta 값은 계속 들어옵니다.
- `Cursor.visible = false`: 커서 그림을 숨깁니다.
- `OnDisable`: 이 컴포넌트가 꺼지면 커서를 풀어 줍니다. 2D 과정의 일시정지 메뉴처럼 버튼을 눌러야 할 때 이 컴포넌트를 끄면 됩니다.

에디터에서 실행 중에 커서를 되찾으려면 `Esc`를 누릅니다. 다시 Game 뷰를 클릭하면 커서가 다시 갇힙니다.

### 06-8 벽에 가려지지 않게

그레이박스 벽에서 2미터쯤 떨어져 서서 카메라를 벽 쪽으로 돌려 봅니다. 카메라가 벽 너머로 넘어가 캐릭터 대신 벽만 보입니다. Cinemachine의 **Deoccluder** 확장을 붙이면 카메라와 대상 사이를 무언가 가릴 때 카메라를 대상 쪽으로 당겨 옵니다.

먼저 플레이어의 콜라이더가 카메라를 가리는 물체로 잡히지 않도록 레이어를 나눕니다. 2D 과정 Chapter 08에서 레이어를 만든 방법과 같습니다.

1. Inspector 오른쪽 위 **Layer > Add Layer...** 에서 빈 칸에 `Player`를 만든다.
2. `Player` 오브젝트의 Layer를 `Player`로 바꾼다. 자식에게도 바꿀지 물으면 **Yes, change children**을 누른다.
3. `CM PlayerCamera`의 **Cinemachine Camera** 아래 **Add Extension** 목록에서 `CinemachineDeoccluder`를 고른다.
4. **Collide Against**에 `Default`만 체크되어 있고 `Player`는 빠져 있는지 확인한다. 카메라는 이 목록의 레이어에 있는 콜라이더만 피한다.
5. **Minimum Distance From Target**을 0.5로 둔다. 카메라가 대상에게 너무 가까이 붙지 않게 하는 거리다.
6. **Avoid Obstacles** 아래 **Camera Radius**를 0.2로 둔다. 카메라를 반지름 0.2미터 공으로 보고 벽에 파고들지 않게 한다. 카메라는 두 값을 더한 약 0.7미터보다 대상에 가까이 오지 않고, 가린 물체도 그 거리부터 카메라 쪽으로 찾는다.
7. **Cinemachine Camera**의 **Lens**에서 **Near Clip Plane**을 0.1로 둔다. 카메라에서 이 거리보다 가까운 것은 그리지 않는다. 값이 크면 카메라가 벽에 바짝 붙었을 때 벽이 잘려 너머가 비칠 수 있다.

![Deoccluder 설정과 결과: 1 Player 레이어가 빠져 있는 Collide Against, 2 Camera Radius 0.2, 3 벽을 등진 카메라가 캐릭터를 비추는 화면](./img/06-deoccluder.png)

다시 벽 쪽으로 돌려 보면 카메라가 벽 앞까지 다가와 캐릭터가 계속 보입니다. 다만 캐릭터가 벽에 몸을 바짝 붙이면 가려질 수 있습니다. 카메라가 약 0.7미터보다 가까이 오지 못하는데 벽은 그보다 가까이 있기 때문입니다.

### 06-9 따라하기 — 마우스로 도는 카메라

1. Cinemachine을 설치하고 `Player` 아래에 `CameraTarget`을 (0, 1.5, 0)에 만든다.
2. FreeLook Camera로 `CM PlayerCamera`를 만들고 Tracking Target에 `CameraTarget`, Vertical FOV 50을 넣는다.
3. Orbital Follow를 Sphere, Radius 4, Vertical Range (-10, 60), Vertical Value 15, Position Damping (0.5, 0.5, 0.5)로 둔다.
4. `Look` 액션을 만들어 Input Axis Controller의 Look Orbit X, Y에 연결하고, 둘 다 Cancel Delta Time을 켠 뒤 Gain을 취향대로 맞춘다.
5. `CursorLock`을 `CM PlayerCamera`에 붙인다.
6. `Player` 레이어를 만들어 플레이어에 지정하고, Deoccluder를 추가해 Collide Against에 `Player`가 빠져 있는지 확인한다. Minimum Distance From Target 0.5, Camera Radius 0.2, Near Clip Plane 0.1로 둔다.
7. 실행해 마우스로 카메라를 한 바퀴 돌리고, 벽 쪽으로 돌려 카메라가 앞으로 당겨지는지 확인한다.

지금은 카메라를 돌려도 `W`를 누르면 늘 월드의 +z로 걸어갑니다. 카메라가 뒤를 보고 있으면 `W`를 눌렀는데 화면 아래쪽으로 걸어오니 이상합니다. 이 문제는 Chapter 07에서 고칩니다.

## 연습문제

### 1. 카메라 구성 요소의 역할

Orbital Follow와 Rotation Composer가 각각 카메라의 무엇을 정하는지 한 줄씩 쓰세요.

<details><summary>정답</summary>

Orbital Follow는 대상 둘레의 궤도 위 위치를 정합니다. Rotation Composer는 대상을 화면 자리에 맞추는 방향을 정합니다.

</details>

### 2. 카메라 거리와 높이 조절

카메라를 캐릭터에서 더 멀리, 그리고 땅 쪽으로 더 낮게 내려가게 하려면 어느 칸을 어떻게 바꿔야 하는지 쓰세요.

- 입력: Radius 4, Vertical Range (-10, 60)
- 출력: 바꿀 칸과 값의 예

<details><summary>정답</summary>

더 멀리는 Radius를 6처럼 키웁니다. 더 낮게는 Vertical Range 최솟값을 -20처럼 내립니다. 너무 내리면 궤도가 땅 밑으로 들어갑니다. 그때는 Deoccluder가 바닥에 가렸다고 보고 카메라를 당겨 캐릭터에 갑자기 가까워지므로, 조금씩 내리며 확인합니다.

</details>

### 3. Collide Against에 Player 체크

Deoccluder의 Collide Against에 `Player` 레이어까지 체크하면 어떤 일이 생길지 쓰세요.

<details><summary>정답</summary>

지금 설정에서는 눈에 띄는 변화가 거의 없습니다. Deoccluder는 `CameraTarget`에서 Minimum Distance From Target 0.5와 Camera Radius 0.2를 더한 약 0.7미터 떨어진 곳부터 카메라 쪽으로 가린 물체를 찾습니다. 플레이어 캡슐은 반지름이 0.3미터라 이 검사에 잡히지 않습니다. 하지만 Minimum Distance From Target을 크게 줄이거나 플레이어의 콜라이더를 키우면, 검사를 시작하는 자리의 카메라 공이 캡슐과 겹칩니다. 그러면 플레이어 자신을 가린 물체로 보고 카메라를 당겨 버립니다. 그래서 `Player` 레이어는 빼 두는 편이 안전합니다.

</details>

---

[<< 이전 문서](./05-character-controller.md) / [다음 문서 >>](./07-camera-relative-move.md)

[상위 문서로 돌아가기](./README.md)

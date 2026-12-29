# Chapter 02 메시와 머티리얼

## 학습 목표

- 3D 오브젝트가 Mesh Filter, Mesh Renderer, 머티리얼로 그려진다는 것을 설명할 수 있다.
- URP Lit 머티리얼을 만들고 Base Map, Metallic, Smoothness를 바꿔 겉면 느낌을 바꿀 수 있다.
- 노멀 맵과 Tiling으로 평평한 면에 울퉁불퉁한 질감과 반복 무늬를 줄 수 있다.
- 기본 도형과 머티리얼로 그레이박스 연습장을 만들 수 있다.

## 본문

### 02-1 3D 그림은 무엇으로 이루어지나

2D 과정에서 화면에 무언가를 그릴 때는 **Sprite Renderer** 하나에 그림을 넣으면 됐습니다. 3D 오브젝트는 "어떤 모양인가"와 "겉면이 어떻게 생겼나"를 따로 정합니다.

Chapter 01에서 만든 Cube를 선택해 Inspector를 보면 컴포넌트가 네 개 있습니다.

| 컴포넌트 | 하는 일 |
|---|---|
| Transform | 위치, 회전, 크기 |
| Mesh Filter | 어떤 **메시**를 쓸지 정한다. 메시는 점(꼭짓점)과 그 점을 이은 삼각형으로 만든 입체 모양이다 |
| Mesh Renderer | 메시를 화면에 그린다. 겉면에 입힐 **머티리얼**과 그림자 설정을 갖는다 |
| Box Collider | 부딪히는 모양. Chapter 16에서 다룬다 |

**메시**를 종이 공예에 비유하면, 종이를 접어 만든 상자 모양 자체입니다. 아무리 복잡한 캐릭터도 작은 삼각형 수천 개를 이어 붙여 만듭니다. **머티리얼**(Material)은 그 상자 겉에 칠하는 페인트입니다. 같은 상자 모양에 나무 페인트를 칠하면 나무 상자, 쇠 페인트를 칠하면 쇠 상자가 됩니다.

![Cube의 Inspector: 1 Mesh Filter의 Mesh 칸(Cube), 2 Mesh Renderer의 Materials 목록, 3 그 안의 기본 머티리얼 Lit](./img/02-cube-inspector.png)

Scene 뷰 오른쪽 위 툴바에 공 모양 버튼이 나란히 있습니다. 그리는 방식(Shading Mode)을 고르는 버튼입니다. 그중 **Wireframe**을 누르면 메시를 이루는 삼각형 선만 보입니다. 확인했으면 다시 **Shaded**로 돌려 둡니다.

![Wireframe으로 본 큐브와 구: 큐브는 삼각형 12개, 구는 수백 개의 삼각형으로 이루어진 모습](./img/02-wireframe.png)

### 02-2 기본 도형

Unity에는 연습과 레벨 밑그림에 쓰는 기본 메시가 들어 있습니다. Hierarchy의 **+ > 3D Object**에서 만듭니다.

| 이름 | 모양 | 크기(Scale 1일 때) |
|---|---|---|
| Cube | 상자 | 1 × 1 × 1미터 |
| Sphere | 공 | 지름 1미터 |
| Capsule | 알약 | 지름 1미터, 높이 2미터 |
| Cylinder | 원기둥 | 지름 1미터, 높이 2미터 |
| Plane | 바닥판. 한쪽 면만 보인다 | 10 × 10미터 |
| Quad | 얇은 사각형. 한쪽 면만 보인다 | 1 × 1미터 |

Capsule의 높이가 2미터라는 점을 기억해 두세요. 이 과정에서 사람 크기를 가늠하는 기준으로 자주 씁니다. Plane은 Scale 1이 10미터라서 Cube와 비교하면 열 배 크다는 점도 주의합니다.

### 02-3 첫 머티리얼 만들기

기본 도형은 모두 흰색 기본 머티리얼을 쓰고 있습니다. 이 기본 머티리얼은 Unity가 가진 것이라 고칠 수 없으므로, 내 머티리얼을 만들어 바꿔 끼웁니다.

1. `Assets/_Lantern/Materials`에서 우클릭하고 **Create > Material**을 눌러 이름을 `M_Stone`으로 짓는다.
2. `M_Stone`을 선택하고 Inspector 맨 위의 **Shader**가 `Universal Render Pipeline/Lit`인지 확인한다.
3. **Surface Inputs**의 **Base Map** 오른쪽 색 칸을 눌러 회색을 고른다.
4. Project 창의 `M_Stone`을 Scene 뷰의 Cube 위로 끌어다 놓는다.

![M_Stone 머티리얼의 Inspector: 1 Shader 칸의 Universal Render Pipeline/Lit, 2 Surface Type Opaque, 3 Base Map 줄의 텍스처 칸과 오른쪽 색 칸, 4 Metallic Map과 Smoothness 슬라이더, 5 아래쪽 공 모양 미리보기](./img/02-material-lit.png)

**셰이더**(Shader)는 머티리얼이 빛을 받았을 때 어떤 색으로 보일지 계산하는 프로그램입니다. 머티리얼은 그 셰이더에 넣을 값(색, 그림, 숫자)을 저장한 파일입니다. **Lit**은 빛과 그림자를 받는 기본 셰이더이고, **Unlit**은 빛을 무시하고 늘 같은 색으로 보이는 셰이더입니다. 이 과정의 물체는 거의 모두 Lit을 씁니다.

머티리얼 이름 앞의 `M_`은 파일 종류를 알아보기 쉽게 붙이는 머리말입니다. 앞으로 텍스처는 `T_`, 프리팹은 이름만 씁니다.

### 02-4 Metallic과 Smoothness

같은 회색이라도 돌, 쇠, 플라스틱은 다르게 보입니다. 이 차이를 두 값으로 정합니다.

| 값 | 0에 가까우면 | 1에 가까우면 | 예 |
|---|---|---|---|
| Metallic | 돌, 나무, 천처럼 금속이 아닌 물체 | 금, 쇠처럼 주변을 비추는 금속 | 돌 0, 칼날 1 |
| Smoothness | 거칠어서 빛이 퍼진다 | 매끈해서 반짝이는 점이 또렷하다 | 흙 0.1, 젖은 바위 0.6, 거울 1 |

아래 순서로 차이를 직접 봅니다.

1. Sphere를 세 개 만들어 나란히 둔다.
2. `M_Stone`을 복제(`Ctrl` + `D`)해 `M_Metal`, `M_Plastic`을 만든다.
3. `M_Metal`은 Metallic 1, Smoothness 0.8로, `M_Plastic`은 Metallic 0, Smoothness 0.7로 둔다. `M_Stone`은 Metallic 0, Smoothness 0.1로 둔다.
4. 세 공에 하나씩 입히고 `Alt` + 끌기로 돌려 가며 반짝이는 점이 어떻게 다른지 본다.

![세 공 비교: 1 빛이 넓게 퍼진 돌 공, 2 주변 하늘을 비추는 쇠 공, 3 하얀 반짝임이 또렷한 플라스틱 공](./img/02-metallic-smoothness.png)

### 02-5 텍스처와 Tiling

색 하나로는 돌의 얼룩이나 나뭇결을 표현할 수 없습니다. 이럴 때 겉면에 그림을 붙입니다. 3D 물체 겉에 붙이는 그림을 **텍스처**(Texture)라고 합니다. 2D 과정의 스프라이트도 텍스처의 한 종류입니다.

Chapter 03에서 넣을 에셋 묶음 가운데 `ThirdParty/LanternAssets/ambientCG/Rock064_1K` 폴더에는 색 그림 `Rock064_1K-JPG_Color.jpg`와 노멀 맵 `Rock064_1K-JPG_NormalGL.jpg`가 들어 있습니다. 두 파일을 `Assets/_Lantern/Materials/Textures` 폴더를 만들어 복사하고, 이름을 `T_StoneFloor_Color`와 `T_StoneFloor_Normal`로 바꿉니다. 노멀 맵은 이름 끝이 `NormalGL`인 것을 고릅니다. `NormalDX`는 다른 엔진용이라 Unity에서는 굴곡이 반대로 보입니다. 묶음을 아직 넣지 않았다면 Chapter 03-1의 1번([Lantern 에셋 묶음](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyLantern/archive/refs/tags/assets.zip)을 받아 `Assets/ThirdParty`에 넣기)을 먼저 하고 돌아옵니다.

1. `M_StoneFloor` 머티리얼을 새로 만들고 Smoothness를 0.3으로 낮춘다. 마른 돌바닥이라 덜 반짝이게 한다.
2. `T_StoneFloor_Color`를 **Base Map** 왼쪽의 작은 사각형 칸에 끌어다 놓는다. 색 칸은 흰색으로 둔다. 색 칸의 색은 그림에 곱해지므로 흰색이면 그림 그대로 보인다.
3. Plane에 `M_StoneFloor`를 입힌다.

Plane은 10미터나 되는데 돌 그림 한 장이 그 위에 크게 늘어나 돌이 거대해 보입니다. 머티리얼 아래쪽 **Tiling**의 X와 Y를 5로 바꿉니다. 그림이 가로세로 다섯 번씩 반복되어 돌 크기가 자연스러워집니다.

| 칸 | 뜻 |
|---|---|
| Tiling | 그림을 몇 번 반복해 붙일지. 2면 두 번 반복되어 무늬가 절반 크기가 된다 |
| Offset | 그림을 얼마나 밀어서 붙일지. 무늬 위치를 맞출 때 쓴다 |

### 02-6 노멀 맵

가까이 가서 보면 돌 바닥이 사진처럼 납작합니다. 실제로 울퉁불퉁하게 메시를 만들면 삼각형이 너무 많아집니다. 대신 "이 점의 겉면은 이쪽으로 기울어 있다"는 정보만 그림으로 저장해 두고, 빛을 계산할 때 그 기울기를 씁니다. 이 그림을 **노멀 맵**(Normal Map)이라고 합니다. 2D 과정에서 바닥 판정에 썼던 **법선**(Normal, 면이 바라보는 방향)을 점마다 기록한 그림입니다. 보라색을 띠는 것이 특징입니다.

1. Project 창에서 `T_StoneFloor_Normal`을 선택하고 Inspector의 **Texture Type**을 `Normal map`으로 바꾼 뒤 **Apply**를 누른다.
2. `M_StoneFloor`의 **Normal Map** 칸에 `T_StoneFloor_Normal`을 끌어다 놓는다.
3. Directional Light를 선택하고 Rotate 도구로 빛 방향을 바꿔 본다. 돌의 밝은 쪽과 어두운 쪽이 빛을 따라 바뀐다. 메시는 여전히 평평하므로 돌 틈에 그림자가 진 것이 아니라 밝기 계산만 달라진 것이다.

> 노멀 맵을 넣었는데 Texture Type을 바꾸지 않았다면 머티리얼 칸 아래에 **Fix Now** 버튼이 나타납니다. 눌러도 같은 설정이 됩니다.

![노멀 맵 비교: 1 왼쪽은 Base Map만 넣어 납작한 바닥, 2 오른쪽은 노멀 맵까지 넣어 돌 틈이 들어가 보이는 바닥](./img/02-normal-map.png)

### 02-7 그레이박스

3D 레벨을 처음부터 예쁜 모델로 꾸미면 시간이 오래 걸리고, 고쳐야 할 때 버리는 것이 많습니다. 그래서 먼저 기본 도형과 단색 머티리얼로 **크기와 동선만** 잡아 보고, 걸어 다녀 본 뒤에 꾸밉니다. 이렇게 회색 상자로 만든 밑그림 레벨을 **그레이박스**(Greybox)라고 합니다.

그레이박스에서는 크기를 미터로 생각하며 만듭니다. 문은 실제로 높이 2미터쯤이지만, 게임에서는 캐릭터와 카메라가 걸리지 않도록 조금 크게 폭 1.5미터, 높이 2.5미터쯤으로 잡습니다. 계단 한 칸은 높이 0.2~0.3미터쯤이면 오르내리기 알맞습니다. 사람 크기를 가늠하려고 Capsule 하나(높이 2미터)를 세워 두고 비교하면 편합니다.

### 02-8 따라하기 — 그레이박스 연습장

1. `Sandbox` 씬의 Plane에 `M_StoneFloor`를 입히고 Tiling을 5로 둔다.
2. Cube를 만들어 이름을 `Wall`로 짓고 Scale (10, 3, 0.5), Position (0, 1.5, 5)로 둔다. Position y는 높이의 절반이다. `Ctrl` + `D`로 세 번 복제하면 이름이 `Wall (1)`, `Wall (2)`, `Wall (3)`이 된다. `Wall (2)`는 Position (0, 1.5, -5)로 옮긴다. `Wall (1)`과 `Wall (3)`은 Rotation y를 90으로 돌려 옆으로 세우고 Position을 (5, 1.5, 0), (-5, 1.5, 0)으로 둔다.
3. Cube 다섯 개로 높이 0.25미터씩 올라가는 계단을 만든다. 첫 칸은 이름을 `Step`으로 짓고 Scale (2, 0.25, 0.5), Position (-3, 0.125, -2.5)로 둔다. 복제한 `Step (1)`은 Scale (2, 0.5, 0.5), Position (-3, 0.25, -2)이다. `Step (4)`까지 Scale y는 0.25씩, Position z는 0.5씩 늘리고, Position y는 각 높이의 절반으로 둔다.
4. 계단 꼭대기 높이(1.25미터)에 맞춰 Cube로 2 × 2미터 단을 만들고 이름을 `Platform`으로 짓는다. Scale (2, 1.25, 2), Position (-3, 0.625, 0.75)로 두면 마지막 칸 뒤에 붙는다.
5. Capsule 하나를 만들어 이름을 `HeightRef`로 짓고 Position (-1.2, 1, -3)에 세운다. 계단 한 칸과 단의 높이가 사람에게 알맞은지 비교한다.
6. 벽은 `M_Stone`, 계단과 단은 `M_Plastic`을 입힌다. 두 머티리얼은 색이 같고 반짝임만 다르다.
7. 씬을 저장한다.

![완성한 그레이박스 연습장: 1 돌 바닥, 2 둘러싼 벽, 3 다섯 칸 계단과 단, 4 크기 비교용 HeightRef 캡슐](./img/02-greybox.png)

이 연습장은 Chapter 05에서 캐릭터를 걸어 보게 하는 데 다시 씁니다.

## 연습문제

### 1. 세 가지가 정하는 것

Mesh Filter, Mesh Renderer, 머티리얼이 각각 무엇을 정하는지 한 줄씩 쓰세요.

<details><summary>정답</summary>

Mesh Filter는 어떤 모양(메시)을 쓸지 정합니다. Mesh Renderer는 그 모양을 화면에 그리고, 겉면에 입힐 머티리얼 목록과 그림자 설정을 갖습니다. 머티리얼은 겉면의 색, 그림, 금속 느낌, 매끈함을 정합니다.

</details>

### 2. 바위와 쇠문

젖어서 번들거리는 검은 바위와, 녹슬어 거친 쇠문을 만들려고 합니다. 각 머티리얼의 Metallic과 Smoothness를 0~1 사이 소수 한 자리로 대략 정해 보세요.

<details><summary>정답</summary>

젖은 바위는 금속이 아니고 물기로 매끈하므로 Metallic 0, Smoothness 0.6 정도입니다. 녹슨 쇠문은 금속이지만 녹이 덮여 거칠므로 Metallic 0.7, Smoothness 0.2 정도입니다. 바위의 Smoothness는 0.5\~0.8, 쇠문의 Metallic은 0.6\~0.8, Smoothness는 0.1\~0.3 사이면 맞습니다.

</details>

### 3. 타일 바닥의 Tiling

20 × 20미터 바닥(Plane Scale 2)에 2미터 크기 타일 그림(그림 한 장에 타일 하나)을 깔려면 Tiling X, Y를 얼마로 해야 하는지 계산과 함께 쓰세요. Plane은 Scale 1일 때 10미터입니다.

<details><summary>정답</summary>

Plane Scale 2는 10 × 2 = 20미터입니다. 바닥 20미터 ÷ 타일 2미터 = 10이므로 Tiling은 X 10, Y 10입니다.

</details>

---

[<< 이전 문서](./01-3d-project-scene-view.md) / [다음 문서 >>](./03-import-3d-model.md)

[상위 문서로 돌아가기](./README.md)

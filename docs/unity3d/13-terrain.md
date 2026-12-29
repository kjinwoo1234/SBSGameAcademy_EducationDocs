# Chapter 13 Terrain으로 지형 만들기

## 학습 목표

- Terrain을 만들고 크기와 높이 범위를 정할 수 있다.
- 높이 붓으로 언덕, 골짜기, 평지를 만들고 매끄럽게 다듬을 수 있다.
- Terrain Layer로 풀, 흙, 바위를 칠하고 나무와 풀을 심을 수 있다.
- 지형이 멀리서 덜 자세히 그려지는 설정을 알고 조절할 수 있다.

## 본문

### 13-1 넓은 야외는 무엇으로 만들까

2D 과정에서는 타일을 칠해 레벨을 만들었습니다. 3D의 실내나 사원 마당은 Chapter 02~03처럼 상자와 모델을 놓아 만들 수 있지만, 수백 미터짜리 숲과 언덕을 모델로 하나하나 만들기는 어렵습니다.

Unity의 **Terrain**(지형)은 넓은 땅을 **붓으로 칠하듯** 만드는 도구입니다. 땅을 붓으로 문지르면 솟아오르거나 파이고, 다른 붓으로 풀과 흙을 칠하고, 또 다른 붓으로 나무를 심습니다. 2D 과정의 타일 팔레트와 비슷한 감각으로, 이번에는 높이까지 칠합니다.

Terrain은 땅의 높이를 **높이 지도**(Heightmap)라는 회색 그림 한 장에 저장합니다. 밝은 점일수록 높고 어두운 점일수록 낮습니다. 붓으로 높이를 칠하는 일은 결국 이 그림을 칠하는 일입니다.

### 13-2 Terrain 만들기

1. `Stage01` 씬을 연다. 그레이박스 바닥과 벽은 지운다. 계단과 단, 비탈은 사원 앞마당에 쓸 것이므로 남겨 둔다.
2. Hierarchy의 **+ > 3D Object > Terrain**을 누른다. 넓은 회색 평지가 생긴다.
3. Project 창의 `Assets`에 생긴 `New Terrain` 파일을 `Assets/_Lantern`에 `Terrain` 폴더를 만들어 옮기고, 이름을 `Stage01_TerrainData`로 바꾼다.

옮긴 파일은 **Terrain Data**입니다. 높이 지도, 칠한 땅, 심은 나무가 모두 이 파일에 저장됩니다. 씬의 Terrain 오브젝트는 이 파일을 가리켜 그리기만 합니다.

Terrain을 선택하면 Inspector에 붓 도구 다섯 개가 나란히 보입니다.

| 버튼 | 하는 일 |
|---|---|
| Create Neighbor Terrains | 옆에 Terrain을 이어 붙인다 |
| Paint Terrain | 높이 칠하기와 땅 칠하기. 목록에서 붓 종류를 고른다 |
| Paint Trees | 나무 심기 |
| Paint Details | 풀, 꽃, 작은 돌 심기 |
| Terrain Settings | 크기, 그리기 품질 같은 설정 |

![Terrain의 Inspector: 1 다섯 개의 도구 버튼, 2 Paint Terrain 아래의 붓 종류 목록, 3 Brushes 모양 목록, 4 Brush Size와 Opacity 슬라이더](./img/13-terrain-tools.png)

### 13-3 크기와 높이 범위

1. 맨 오른쪽 톱니바퀴 **Terrain Settings**를 누른다.
2. **Mesh Resolution**의 **Terrain Width**와 **Terrain Length**를 200, **Terrain Height**를 60으로 둔다.
3. Terrain 오브젝트의 Position을 (-100, 0, -100)으로 둔다. Terrain의 위치는 왼쪽 아래 모서리라서, 이렇게 두면 땅의 가운데가 월드 (0, 0, 0)에 온다.

| 칸 | 뜻 |
|---|---|
| Terrain Width, Length | 땅의 가로, 세로(미터) |
| Terrain Height | 가장 높게 솟을 수 있는 높이(미터). 높이 지도의 가장 밝은 점이 이 높이다 |
| Heightmap Resolution | 높이 지도의 점 개수. 클수록 자세하지만 무겁다. 기본값을 쓴다 |

### 13-4 땅을 조금 띄워 두기

Terrain은 처음에 높이 0으로 납작합니다. 높이는 0 아래로 내려갈 수 없어서, 이대로는 골짜기를 팔 수 없습니다. 먼저 땅 전체를 조금 올려 둡니다.

1. **Paint Terrain**을 누르고 붓 종류 목록에서 **Set Height**를 고른다.
2. **Height**에 5를 적고 **Flatten Tile**을 누른다. 땅 전체가 5미터 높이로 올라간다.
3. Terrain 오브젝트의 Position y를 -5로 둔다. 올린 만큼 내려서 땅 표면이 다시 월드 높이 0에 오게 한다.

이제 땅 표면 아래로 5미터까지 팔 수 있습니다. 사원 앞마당 모델과 플레이어가 월드 높이 0을 기준으로 놓여 있으므로 표면을 0에 맞춰 둔 것입니다.

### 13-5 높이 칠하기

붓 종류 목록에서 높이를 바꾸는 붓을 골라 Scene 뷰의 땅을 왼쪽 버튼으로 문지릅니다.

| 붓 | 왼쪽 버튼 | `Shift` + 왼쪽 버튼 |
|---|---|---|
| Raise or Lower Terrain | 솟아오른다 | 파인다 |
| Set Height | 정한 높이로 맞춘다. 평평한 마당이나 길을 만들 때 | 붓 아래 높이를 Height 칸에 담는다 |
| Smooth Height | 울퉁불퉁한 곳을 매끄럽게 한다 | |
| Stamp Terrain | 붓 모양 그대로 한 번에 찍는다. 산 하나를 찍을 때 | |

Set Height에는 Height를 어디서부터 잴지 정하는 **Space** 칸이 있습니다. 처음 값은 **World**이고, 이때 Height는 월드 높이입니다. **Local**로 바꾸면 Terrain의 맨 아래에서 잰 높이가 됩니다. Terrain의 Position y가 -5인 지금, 땅 표면은 World로 0이고 Local로 5입니다. 월드 높이 -3까지 파려면 World에서는 -3, Local에서는 2를 넣습니다.

붓 아래쪽 **Brushes** 목록에서 붓 모양을 고르고, **Brush Size**로 크기를, **Opacity**로 세기를 정합니다. 처음에는 Opacity를 낮게 두고 여러 번 문지르는 편이 다루기 쉽습니다.

![높이 칠하기: 1 Raise or Lower Terrain 붓, 2 Brush Size 30과 Opacity 20, 3 문질러 솟아오른 언덕](./img/13-raise-terrain.png)

이 게임의 지형은 아래처럼 만듭니다.

1. 맵 가장자리를 따라 높은 언덕을 둘러 세워 플레이어가 맵 밖으로 나가지 못하게 한다. 언덕은 경사가 45도보다 가팔라야 Chapter 08의 미끄러짐이 동작해 오르지 못한다.
2. 가운데에 시작 지점부터 사원까지 이어지는 완만한 골짜기 길을 낸다. 시작 지점은 X 0, Z -62 근처, 사원은 Z 8부터다. `Shift`를 누른 채 Raise or Lower로 파고, Smooth Height로 다듬는다.
3. 사원 자리는 Set Height로 평평하게 만든다. 13-11에서 X -11\~11, Z 8\~30에 벽을 두르므로, 앞마당까지 넉넉히 X -14\~14, Z -1\~33을 평평하게 한다. 아직 건드리지 않은 평지를 `Shift` + 왼쪽 버튼으로 찍어 그 높이를 Height 칸에 담은 뒤 칠하면, 사원 자리가 처음 표면과 같은 월드 높이 0에 맞춰진다.

### 13-6 땅 칠하기

땅에 풀, 흙, 바위 그림을 칠하려면 **Terrain Layer**를 만듭니다. Terrain Layer는 땅에 칠할 그림 한 가지와 그 크기를 담은 파일입니다. Chapter 02의 머티리얼과 비슷한 역할입니다.

1. 붓 종류 목록에서 **Paint Texture**를 고른다.
2. **Edit Terrain Layers... > Create Layer...** 를 누르고 `LanternAssets/ambientCG/Grass005_1K`의 `Grass005_1K-JPG_Color`를 고른다. 첫 번째 레이어는 땅 전체에 깔린다.
3. 같은 방법으로 `Ground111_1K`(흙), `Rock064_1K`(바위), `Moss002_1K`(이끼) 폴더의 `..._Color` 그림으로 레이어를 더 만든다.
4. 만들어진 Terrain Layer 파일 네 개를 `_Lantern/Terrain` 폴더로 옮기고, 이름을 차례로 `T_Grass`, `T_Dirt`, `T_Rock`, `T_Moss`로 바꾼다.
5. 각 레이어를 Project 창에서 선택해 **Tiling Settings**의 **Size**를 X, Y 모두 5~10쯤으로 둔다. 그림 한 장이 몇 미터마다 반복될지다. Chapter 02의 Tiling과 같은 일을 한다.
6. 레이어 목록에서 `T_Dirt`를 고르고 골짜기 길을 따라 칠한다. `T_Rock`은 가파른 언덕 면에, `T_Moss`는 사원 둘레에 칠한다.

![땅 칠하기: 1 Paint Texture 붓, 2 Layers 목록의 Grass, Dirt, Rock, Moss, 3 고른 Dirt 레이어, 4 Scene 뷰에서 흙으로 칠한 길](./img/13-paint-texture.png)

Terrain Layer에도 Normal Map 칸이 있습니다. Chapter 02처럼 이름 끝이 `NormalGL`인 것을 고릅니다. `Rock064_1K` 폴더의 `Rock064_1K-JPG_NormalGL`을 선택해 **Texture Type**을 `Normal map`으로 바꾸고 **Apply**를 누른 뒤, `T_Rock`의 Normal Map 칸에 넣으면 바위 면이 울퉁불퉁하게 보입니다.

### 13-7 나무 심기

1. **Paint Trees** 버튼을 누른다.
2. **Edit Trees... > Add Tree**를 누르고 **Tree Prefab** 칸에 `LanternAssets/Quaternius_StylizedNatureMegaKit/FBX (Unity)`의 `Pine_1`을 넣어 **Add**를 누른다. 활엽수 `CommonTree_1`도 같은 방법으로 더한다.
3. 나무를 고르고 **Brush Size**, **Tree Density**를 정한 뒤 땅을 문지른다. `Shift` + 문지르기는 나무를 지운다.
4. **Tree Height**의 **Random?** 를 켜고 범위를 0.8~1.2로 두면 나무마다 키가 조금씩 다르게 심긴다.

나무 프리팹에 콜라이더가 있으면 Terrain에 심은 나무도 부딪힙니다. `FBX (Unity)` 모델에는 콜라이더가 없어서 이대로는 플레이어가 나무를 통과합니다. 부딪히게 하려면 모델을 Scene에 꺼내 Capsule Collider를 붙이고 프리팹으로 만든 뒤, 그 프리팹을 Tree Prefab 칸에 넣습니다. Terrain의 Terrain Collider 컴포넌트에서 **Enable Tree Colliders**가 켜져 있는지 확인합니다. 길 위에는 나무를 심지 말고, 언덕 쪽에 빽빽하게 심어 숲처럼 보이게 합니다.

### 13-8 풀 심기

나무보다 작은 풀은 **Paint Details**로 심습니다. 풀은 수만 개를 심기 때문에 나무와 다르게, 멀어지면 아예 그리지 않는 방식으로 가볍게 처리합니다.

1. **Paint Details** 버튼을 누른다.
2. **Edit Details... > Add Detail Mesh**를 누르고 **Detail Prefab**에 `Quaternius_StylizedNatureMegaKit/FBX (Unity)`의 풀 모델 `Grass_Common_Short`를 넣는다. 이 묶음의 풀은 그림 한 장이 아니라 모델이라서 Add Grass Texture 대신 이 메뉴를 쓴다. **Min Width**, **Max Width**, **Min Height**, **Max Height**로 풀 크기 범위를 정하고 **Add**를 누른다.
3. 풀을 고르고 **Target Strength**를 낮게 두고 길 바깥쪽 풀밭을 문지른다.

### 13-9 걸어 보기

Terrain 오브젝트에는 **Terrain Collider**가 처음부터 붙어 있어서, 칠한 높이대로 부딪힙니다.

1. Terrain 오브젝트의 Layer를 `Ground`로 바꾼다. Chapter 08의 바닥 검사가 Terrain도 바닥으로 본다.
2. `Player`를 골짜기 길의 시작점인 X 0, Z -62 근처로 옮기고, 발이 땅 표면보다 조금 위에 오게 y를 맞춘다.
3. 실행해 길을 따라 사원까지 걸어 보고, 가장자리 언덕을 오르려 할 때 미끄러지는지 확인한다.

### 13-10 멀리 있는 것 덜 그리기

넓은 지형을 모두 자세히 그리면 게임이 느려집니다. Terrain은 카메라에서 먼 곳일수록 **덜 자세히** 그려 가볍게 만듭니다. **Terrain Settings**의 아래 칸으로 그 정도를 정합니다.

| 칸 | 뜻 | 작게 하면 | 크게 하면 |
|---|---|---|---|
| Pixel Error | 먼 땅의 모양을 얼마나 뭉개도 되는가 | 정확하지만 무겁다 | 가볍지만 언덕 모양이 출렁인다 |
| Base Map Dist. | 이보다 먼 땅은 칠한 그림을 흐린 한 장으로 바꿔 그린다 | 가까이서도 흐려진다 | 무겁다 |
| Detail Distance | 이보다 먼 풀은 그리지 않는다 | 풀이 눈앞에서 생겼다 사라진다 | 무겁다 |
| Tree Distance | 이보다 먼 나무는 그리지 않는다 | 숲이 비어 보인다 | 무겁다 |
| Billboard Start | 이보다 먼 나무는 납작한 그림으로 바꿔 그린다 | 나무가 가까이서도 납작하다 | 무겁다 |

처음에는 기본값을 쓰고, Chapter 24에서 성능을 재 보며 조절합니다. 걸어 다니며 풀이 너무 눈앞에서 나타난다면 Detail Distance를 조금 늘립니다.

### 13-11 따라하기 — 숲길 만들기

1. `Stage01`에 200 × 200미터, 높이 60미터 Terrain을 만들고 Terrain Data를 `_Lantern/Terrain`으로 옮긴다.
2. Set Height 5로 땅을 올리고 Terrain의 Position을 (-100, -5, -100)으로 둔다.
3. 가장자리 언덕, 가운데 골짜기 길, 평평한 사원 자리를 13-5의 위치에 만든다.
4. 풀, 흙, 바위, 이끼 Terrain Layer를 만들어 칠한다.
5. 소나무와 활엽수를 언덕에 심고, 길가에 풀을 심는다.
6. 남겨 둔 계단, 단, 비탈을 사원 앞마당으로 옮긴다. Project 창에서 Chapter 03에 쓴 `pillar` 두 개를 끌어와 (-3.2, 0, 5)와 (3.2, 0, 5)에 놓고, `Rock_Medium_1`과 `Rock_Medium_2`를 앞마당 가장자리에 몇 개 흩어 놓는다.
7. `KayKit_Dungeon`의 `wall`, `wall_half`, `wall_doorway`를 Project 창에서 함께 고르고, **Scale Factor**가 Chapter 03에서 맞춘 0.5인지 확인한다. 1로 남아 있으면 0.5로 바꾸고 **Apply**를 누른다. 0.5일 때 벽 한 장은 너비와 높이가 2미터다. `wall`로 사원을 두른다. 아래 표의 자리에 놓고, 같은 벽을 높이 2에 한 줄 더 올린다.

   | 벽 | Position X | Position Z | Rotation Y |
   |---|---|---|---|
   | 앞 | -10, -8, -6, -4, 4, 6, 8, 10 | 8 | 0 |
   | 뒤 | -10부터 10까지 2 간격 | 30 | 0 |
   | 왼쪽 | -11 | 9부터 29까지 2 간격 | 90 |
   | 오른쪽 | 11 | 9부터 29까지 2 간격 | 90 |

8. 비워 둔 앞쪽 가운데에 `wall_doorway`를 X 0, Z 8, Scale 2로 놓는다. 원래 크기로는 문이 모험가보다 낮아 지나갈 수 없다. 커진 문은 너비가 4미터라 양옆에 1미터씩 틈이 남는다. `wall_half`는 기준점이 한쪽 끝에 있으므로 X -2와 3에 놓고, 두 줄로 쌓아 메운다. 자식으로 든 문짝은 꺼 둔다. 벽에는 Mesh Collider를 붙인다.
9. Terrain을 `Ground` 레이어로 두고, 길 시작점에서 사원까지 걸어 본다.

![완성한 숲길: 1 둘러싼 바위 언덕, 2 흙으로 칠한 골짜기 길, 3 언덕의 소나무 숲, 4 바위를 칠한 길가 비탈, 5 길 끝의 사원 자리](./img/13-forest-path.png)

## 연습문제

### 1. 높이를 5로 평탄화한 이유

Terrain Height가 60일 때 Set Height에 5를 넣고 Flatten Tile을 누른 이유를 쓰세요.

<details><summary>정답</summary>

높이는 0 아래로 내려갈 수 없으므로 먼저 5미터 올려 두어야 합니다. 그래야 표면 아래로 파서 골짜기를 만들 수 있습니다.

</details>

### 2. 텍스처 반복 횟수

400 × 400미터 땅에 Terrain Layer의 Tiling Settings Size가 10이면 그림이 가로로 몇 번 반복되는지 쓰세요.

- 출력: 반복 횟수와 계산

<details><summary>정답</summary>

400 ÷ 10 = 40번 반복됩니다.

</details>

### 3. 맵 밖으로 나가는 문제 점검

플레이어가 언덕을 기어올라 맵 밖으로 나갑니다. 지형과 코드 중 무엇을 어떻게 확인할지 두 가지를 쓰세요.

<details><summary>정답</summary>

- 언덕 경사가 Character Controller의 Slope Limit보다 가파른지 확인합니다. 경사가 완만하면 Raise로 더 세웁니다.
- Terrain이 `Ground` 레이어인지, `PlayerMovementData`의 Ground Layer에 `Ground`가 들어 있는지 확인합니다. 그래야 가파른 면에서 미끄러집니다.

</details>

---

[<< 이전 문서](./12-state-machine-roll.md) / [다음 문서 >>](./14-lighting-shadow.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 14 라이팅과 그림자

## 학습 목표

- Directional, Point, Spot 빛의 차이를 알고 장면에 맞게 놓을 수 있다.
- 빛의 Mode(Realtime, Mixed, Baked)가 무엇을 바꾸는지 설명하고, 움직이지 않는 물체를 Static으로 표시해 빛을 구울 수 있다.
- Lighting 창에서 하늘과 주변광을 정하고 라이트맵을 만들 수 있다.
- Light Probe와 Reflection Probe로 움직이는 캐릭터와 반짝이는 물체가 주변 빛을 받게 할 수 있다.

## 본문

### 14-1 빛이 하는 일

2D 과정에서는 그림에 이미 밝고 어두운 곳이 칠해져 있어서 빛을 거의 신경 쓰지 않았습니다. 3D에서는 같은 모델이라도 빛이 어느 쪽에서 오느냐에 따라 전혀 다르게 보입니다. 빛은 세 가지를 정합니다.

| 정하는 것 | 예 |
|---|---|
| 시간 | 낮게 깔린 주황 햇빛이면 해 질 녘, 푸르스름하고 약하면 밤 |
| 분위기 | 어두운 숲 속 등불 하나는 긴장감을, 밝은 마당은 안도감을 준다 |
| 길 안내 | 사람의 눈은 밝은 곳으로 간다. 가야 할 사원 입구를 밝게 비추면 길을 알려 줄 수 있다 |

이 게임 Lantern은 **해가 진 직후 안개 낀 숲**입니다. 하늘빛은 약하고, 등불이 길을 안내합니다.

### 14-2 빛의 종류

Hierarchy의 **+ > Light**에서 만듭니다.

| 종류 | 빛이 나오는 모양 | 쓰는 곳 |
|---|---|---|
| Directional Light | 아주 먼 곳에서 한 방향으로 오는 빛. 위치는 상관없고 **회전만** 중요하다 | 해, 달 |
| Point Light | 한 점에서 사방으로 퍼지는 빛. **Range** 밖은 비추지 않는다 | 등불, 횃불, 마법 구슬 |
| Spot Light | 한 점에서 원뿔 모양으로 나가는 빛. **Spot Angle**로 원뿔 너비를 정한다 | 손전등, 창문으로 드는 빛 |
| Area Light | 사각형 면에서 나오는 빛. 구워진 빛(14-4)에서만 쓴다 | 천장 조명판 |

씬에 처음부터 있는 `Directional Light`를 선택하고 Rotate 도구로 x축을 돌려 보세요. x가 크면 해가 높이 떠 그림자가 짧고, x를 줄여 해가 지평선 가까이 내려가면 그림자가 길어집니다. 빛의 색은 회전으로 바뀌지 않으므로 따로 정합니다. Rotation x를 10쯤으로 낮추고 **Color**를 주황빛으로, **Intensity**를 0.6쯤으로 내려 해 질 녘을 만듭니다. 해가 이만큼 낮으면 그림자가 물체 높이의 다섯 배 넘게 뻗습니다. 그래서 Chapter 13에서 두른 언덕의 그림자가 골짜기를 덮고, 길은 대부분 그늘에 들어갑니다.

![해 질 녘 Directional Light: 1 Rotation x 10, 2 주황색 Color, 3 Intensity 0.6, 4 언덕 그늘에 들어간 숲길 둘레](./img/14-sunset-light.png)

### 14-3 등불 놓기

사원 가는 길가에 등불을 놓습니다.

1. Chapter 03에서 만든 `Lantern_Post` 프리팹을 길가에 하나 놓는다.
2. Hierarchy에서 이 등불을 오른쪽 클릭하고 **Light > Point Light**를 골라 자식으로 만든 뒤, 횃불 불씨 높이인 약 2미터에 둔다.
3. **Color**는 따뜻한 주황, **Intensity**는 3, **Range**는 6으로 둔다.
4. 빛이 든 이 등불을 Project 창의 `_Lantern/Prefabs`로 끌어다 놓는다. 원래 프리팹과 따로 만들지 묻는 창이 뜨면 **Original Prefab**을 고르고, 새 프리팹 이름을 `LanternPost`로 바꾼다.
5. `LanternPost` 프리팹을 길가에 여러 개 놓고, 사원 입구 양쪽에도 하나씩 놓는다.
6. 사원 입구 양쪽에 놓은 두 개는 씬에서 Point Light를 선택해 **Intensity** 5, **Range** 8로 더 밝게 둔다. 프리팹이 아니라 씬에 놓은 것만 바꾸므로 나머지 등불은 그대로다.
7. 사원 안은 벽에 둘러싸여 길가 등불의 빛이 닿지 않는다. 왼쪽과 오른쪽 벽 앞에 `LanternPost`를 세 개씩 놓고 **Intensity** 14, **Range** 13으로 둔다.

Range를 너무 크게 하면 빛이 멀리 있는 언덕까지 닿아 비현실적이고 느려집니다. 빛이 꼭 필요한 곳까지만 닿게 합니다.

### 14-4 실시간 빛과 구운 빛

빛을 매 프레임 계산하면 정확하지만 무겁습니다. 특히 빛이 벽에 맞고 튕겨 주변을 은은하게 밝히는 **간접광**은 계산이 아주 많습니다. 그래서 움직이지 않는 물체에 떨어지는 빛은 게임을 만들 때 미리 계산해 그림으로 저장해 둘 수 있습니다. 이 그림을 **라이트맵**(Lightmap)이라 하고, 미리 계산하는 일을 **굽는다**(Bake)고 합니다.

빛의 **Mode**로 어떻게 계산할지 정합니다.

| Mode | 계산 시점 | 움직이는 물체 | 간접광 | 이 게임 |
|---|---|---|---|---|
| Realtime | 매 프레임 | 빛과 그림자를 받는다 | 없다 | 플레이어가 들고 다니는 등불(Chapter 15) |
| Baked | 미리 한 번 | 받지 않는다 | 있다 | 길가 등불 |
| Mixed | 간접광은 미리, 직접광은 매 프레임 | 받는다 | 있다 | 해 |

1. `Directional Light`의 **Mode**를 `Mixed`로 둔다.
2. `LanternPost` 프리팹의 Point Light **Mode**를 `Baked`로 둔다.

### 14-5 Static 표시

빛을 구우려면 Unity가 "이 물체는 절대 움직이지 않는다"는 것을 알아야 합니다. 움직일 물체에 빛을 구워 두면 물체가 옮겨진 뒤에도 원래 자리에 밝기가 남아 이상해지기 때문입니다.

1. 사원 기둥, 바위, 계단, 등불 모델처럼 움직이지 않는 물체를 모두 선택한다.
2. Inspector 오른쪽 위 **Static** 체크 상자를 켠다. 자식에게도 적용할지 묻는 창이 뜨면 적용하는 쪽을 고른다. `LanternPost`처럼 빈 부모 아래에 모델이 든 물체는 자식까지 켜야 모델이 구워진다.
3. 체크 상자 옆 화살표를 눌러 항목이 모두 켜졌는지 본다. 빛 굽기에는 **Contribute GI**가, 14-8의 Reflection Probe에 찍히는 데는 **Reflection Probe Static**이 필요하다. **GI**(Global Illumination)는 14-4의 간접광까지 계산하는 빛 계산을 말하고, Contribute GI는 이 물체를 그 계산에 넣고 라이트맵을 받게 한다는 뜻이다.
4. 플레이어, 적, 굴러갈 통처럼 움직일 것은 켜지 않는다.

Terrain은 처음부터 Contribute GI가 켜져 있습니다.

![Inspector의 Static 목록: 1 Static 체크 상자, 2 펼친 목록의 Contribute GI, Reflection Probe Static 항목](./img/14-static-flags.png)

### 14-6 Lighting 창

**Window > Rendering > Lighting**을 엽니다. 탭이 여러 개 있는데 자주 쓰는 것은 두 개입니다.

**Environment 탭**은 하늘과 주변광을 정합니다.

| 칸 | 뜻 |
|---|---|
| Skybox Material | 하늘에 그릴 머티리얼. 기본은 낮 하늘 |
| Sun Source | 하늘의 해 위치를 따라갈 Directional Light |
| Environment Lighting > Source | 그림자 속에서도 완전히 까맣지 않게 깔리는 **주변광**의 색을 어디서 가져올지. Skybox, Gradient(하늘, 지평선, 땅 세 색), Color 중 고른다 |
| Intensity Multiplier | 주변광 세기 |

해 질 녘 숲에 맞게 바꿉니다.

1. `_Lantern/Materials`에 머티리얼을 만들어 이름을 `Sky_Dusk`로 짓고, **Shader**를 `Skybox/Procedural`로 바꾼다. **Sun Size** 0.06, **Atmosphere Thickness** 1.6, **Exposure** 0.75로 두고 **Sky Tint**는 옅은 보라, **Ground**는 어두운 회보라로 고른다. 이 머티리얼을 **Skybox Material**에 넣는다.
2. **Sun Source**에 `Directional Light`를 넣는다.
3. **Environment Lighting > Intensity Multiplier**를 0.5쯤으로 낮춘다.

**Scene 탭**은 빛 굽기 설정입니다.

1. **Lighting Settings Asset** 칸 옆의 **New**를 눌러 설정 파일을 만들고 `Stage01_Lighting`으로 이름을 지어 `_Lantern/Scenes`로 옮긴다.
2. **Mixed Lighting**의 **Baked Global Illumination**이 켜져 있는지, **Lighting Mode**가 `Shadowmask`인지 본다. Shadowmask는 Mixed 빛이 움직이지 않는 물체에 만드는 그림자를 따로 구워 두는 방식이라, 실시간 그림자가 그려지지 않는 먼 곳(14-9)에도 그림자가 남는다.
3. **Baked Lighting Settings**의 **Lightmapper**를 `Progressive GPU`로 둔다. 그래픽 카드로 계산해 빠르다. 오류가 나면 `Progressive CPU`로 바꾼다. **Lightmap Resolution**은 16으로 둔다. 1미터에 몇 칸으로 빛을 적을지 정하는 값으로, 너무 낮으면 등불 빛이 뭉개지고 높으면 굽는 시간과 용량이 늘어난다.
4. 씬에 놓은 벽, 기둥, 바위 모델을 Project 창에서 함께 고르고, Inspector의 **Model** 탭에서 **Generate Lightmap UVs**를 켠 뒤 **Apply**를 누른다. 라이트맵은 모델 겉면을 겹치지 않게 펼친 자리에 빛을 적는데, 가져온 모델에는 그 자리가 없다. 켜지 않으면 벽 한 장이 통째로 한 가지 밝기가 되어 벽 사이가 줄처럼 끊겨 보인다.
5. 창 아래 **Generate Lighting**을 누른다. 오른쪽 아래에 진행 막대가 나오고, 끝나면 씬 파일 옆 `_Lantern/Scenes/Stage01` 폴더에 라이트맵 그림이 생긴다.

![Lighting 창: 1 Environment 탭의 Skybox Material과 Sun Source, 2 Scene 탭의 Lighting Settings Asset, 3 Lighting Mode Shadowmask, 4 Lightmapper Progressive GPU, 5 Generate Lighting 버튼](./img/14-lighting-window.png)

그림의 Lightmap Resolution은 4지만 16으로 둡니다. Environment 탭 아래쪽의 Fog는 Chapter 15에서 켭니다.

굽기가 끝나면 등불 주변 바닥과 기둥이 따뜻하게 물들고, 기둥 사이 그늘이 은은하게 밝아집니다. 물체를 옮기거나 빛을 바꾸면 다시 굽기 전까지는 예전 결과가 남아 있다는 점에 주의합니다.

### 14-7 Light Probe

플레이어는 움직이므로 라이트맵을 받지 못합니다. 그래서 구운 등불 옆을 지나가도 모험가만 어둡게 보입니다. 이 문제를 **Light Probe**(빛 탐침)로 풉니다. 공중 여러 곳에 작은 공을 띄워 두고, 굽기 할 때 각 공 자리에 들어오는 빛을 함께 저장합니다. 실행 중에는 캐릭터가 가까운 공들의 빛을 섞어 받습니다.

1. Hierarchy에서 `Adaptive Probe Volume`을 지운다. 씬 템플릿이 넣어 둔 것으로, 공을 자동으로 까는 다른 방식에 쓴다. 이 프로젝트의 URP 설정은 공을 직접 놓는 Light Probe Group을 쓴다.
2. Hierarchy의 **+ > Light > Light Probe Group**을 만든다.
3. Inspector의 **Edit Light Probe Positions**를 누르면 Scene 뷰에서 노란 공을 고르고 옮길 수 있다. **Duplicate Selected**로 공을 늘린다.
4. 길을 따라, 특히 등불 근처와 그늘 경계에 바닥에서 1미터, 2.5미터 높이로 공을 두 줄씩 놓는다. 빛이 바뀌는 곳에 촘촘히, 고른 곳에는 듬성듬성 둔다. 사원 안에도 6미터쯤 간격으로 놓는다.
5. **Generate Lighting**을 다시 누른다.

![Scene 뷰의 Light Probe Group: 1 길을 따라 두 줄로 놓인 노란 공, 2 등불 근처에 촘촘히 놓인 공, 3 공들을 잇는 선](./img/14-light-probes.png)

이제 모험가가 등불 옆을 지나가면 몸이 주황빛으로 물듭니다.

### 14-8 Reflection Probe

Chapter 02의 금속 공은 주변을 비췄습니다. 그런데 기본으로는 **하늘만** 비춥니다. 사원 안에 있는 쇠 문이 바깥 하늘을 비추면 어색합니다. **Reflection Probe**는 놓인 자리에서 사방을 한 번 찍어 두고, 그 주변 물체의 반사에 그 사진을 씁니다.

1. 씬 템플릿이 넣어 둔 `Reflection Probe`를 선택해 사원 앞마당 가운데인 (0, 2, 0)으로 옮긴다. 없으면 **+ > Light > Reflection Probe**로 만든다.
2. **Box Size**를 마당을 덮을 만큼, (26, 10, 22)쯤으로 키운다. 이 상자 안의 물체가 이 사진을 쓴다.
3. **Type**은 `Baked`로 두고 **Generate Lighting**을 누른다. 사진에는 14-5에서 Static으로 표시한 물체만 찍힌다.

### 14-9 그림자

그림자는 무겁기 때문에 어디까지 그릴지 정해 둡니다.

| 위치 | 칸 | 뜻 |
|---|---|---|
| 빛의 Inspector | Shadow Type | No Shadows, Hard Shadows(가장자리가 또렷), Soft Shadows(부드러움) |
| URP 설정 에셋 | Shadows > Max Distance | 카메라에서 이보다 먼 곳은 실시간 그림자를 그리지 않는다 |
| URP 설정 에셋 | Shadows > Cascade Count | 가까운 그림자를 더 또렷하게 그리려고 거리를 몇 구간으로 나눌지 |

**URP 설정 에셋**은 **Edit > Project Settings > Quality**에서 지금 품질 단계의 **Render Pipeline Asset** 칸을 누르면 Project 창에서 찾아 줍니다. 3인칭 게임은 카메라 둘레 수십 미터만 또렷하면 되므로 Max Distance를 50쯤으로 둡니다. 멀리 있는 나무 그림자는 이미 구워 둔 그림자가 대신합니다.

### 14-10 따라하기 — 해 질 녘 숲

1. Directional Light를 Rotation x 10, 주황색, Intensity 0.6, Mode Mixed로 둔다.
2. Point Light가 든 `LanternPost` 프리팹을 만들어 길가에 놓고 Mode를 Baked로 둔다. 사원 입구 양쪽의 등불은 Intensity 5, Range 8로 더 밝게 두고, 사원 안 양쪽 벽 앞에도 세 개씩 놓아 Intensity 14, Range 13으로 둔다.
3. 움직이지 않는 물체를 모두 Static으로 표시한다.
4. Lighting 창에서 하늘 머티리얼, Sun Source, 주변광 세기를 정하고 Lighting Settings 에셋을 만든다.
5. `Adaptive Probe Volume`을 지우고, Light Probe Group을 길을 따라, 그리고 사원 안에 놓는다.
6. `Reflection Probe`를 사원 앞마당 가운데로 옮기고 Box Size를 마당만큼 키운다.
7. URP 설정 에셋의 Shadows Max Distance를 50으로 둔다.
8. Generate Lighting을 누르고 실행해 모험가가 등불 옆에서 물드는지 확인한다.

![굽기를 마친 해 질 녘 숲길: 1 언덕 그늘에 들어간 골짜기, 2 길가 등불이 비춘 따뜻한 바닥, 3 밝게 비춘 사원 입구, 4 등불 옆에서 주황빛을 받은 모험가](./img/14-dusk-forest.png)

빛으로 시간은 정했지만 아직 공기가 맑고 색이 밋밋합니다. 화면 전체에 안개와 색감을 입히는 방법은 Chapter 15에서 다룹니다.

## 연습문제

### 1. 빛의 종류와 Mode 고르기

아래 빛의 종류와 Mode를 고르세요.

- 입력: 달빛, 벽에 고정된 횃불, 플레이어가 들고 다니는 등불
- 출력: 빛마다 종류와 Mode

<details><summary>정답</summary>

달빛은 Directional, Mixed입니다. 벽에 고정된 횃불은 Point, Baked이고, 흔들리는 불빛을 내고 싶으면 Realtime입니다. 들고 다니는 등불은 Point, Realtime입니다.

</details>

### 2. 옮긴 기둥에 남은 그림자

빛을 구운 뒤 기둥을 옆으로 옮겼더니 원래 자리 바닥에 기둥 그림자가 남아 있습니다. 왜 그런지와 고치는 방법을 쓰세요.

<details><summary>정답</summary>

그림자는 굽기 할 때 라이트맵에 저장되었으므로 기둥을 옮겨도 예전 그림자가 남습니다. 물체를 옮긴 뒤 Generate Lighting을 다시 눌러 새로 굽습니다.

</details>

### 3. 밝기가 튀는 Light Probe

Light Probe를 길 가운데 한 줄로만 놓았더니, 등불 옆을 지날 때 모험가가 갑자기 밝아졌다 어두워집니다. 어떻게 고칠지 쓰세요.

<details><summary>정답</summary>

빛이 바뀌는 등불 둘레와 그늘 경계에 공을 더 촘촘히 두고, 높이도 두 줄로 놓아 캐릭터가 지나는 공간을 감쌉니다. 그런 다음 Generate Lighting을 다시 누릅니다.

</details>

---

[<< 이전 문서](./13-terrain.md) / [다음 문서 >>](./15-post-processing.md)

[상위 문서로 돌아가기](./README.md)

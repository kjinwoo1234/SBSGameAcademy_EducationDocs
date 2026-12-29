# Chapter 15 포스트 프로세싱과 분위기

## 학습 목표

- 포스트 프로세싱이 무엇인지 설명하고 Volume과 Volume Profile로 화면 효과를 켤 수 있다.
- Tonemapping, Bloom, Color Adjustments, Vignette로 장면의 색감과 밝기를 정할 수 있다.
- 안개를 켜서 거리감과 분위기를 만들 수 있다.
- Local Volume으로 특정 구역에 들어갈 때만 화면 느낌이 바뀌게 만들 수 있다.

## 본문

### 15-1 다 그린 화면에 덧칠하기

Chapter 14까지는 빛으로 물체를 어떻게 밝힐지 정했습니다. 그런데 영화나 사진처럼 "전체적으로 푸르스름하게", "밝은 불빛 주변이 번지게", "화면 가장자리를 어둡게" 하려면 물체 하나하나가 아니라 **완성된 화면 전체**를 손봐야 합니다.

카메라가 한 프레임을 다 그린 다음, 그 그림 위에 효과를 덧칠하는 것을 **포스트 프로세싱**(Post-processing, 후처리)이라고 합니다. 사진을 찍은 뒤 휴대폰 사진 앱에서 필터를 입히는 것과 같습니다.

### 15-2 Volume과 Volume Profile

URP에서는 포스트 프로세싱을 **Volume**(볼륨) 컴포넌트로 정합니다. Chapter 01에서 Outdoors (URP) 템플릿으로 만든 씬에는 이미 `Global Volume` 오브젝트가 들어 있습니다.

| 이름 | 뜻 |
|---|---|
| Volume | 효과를 적용할 범위와 세기를 정하는 컴포넌트 |
| Volume Profile | 어떤 효과를 어떤 값으로 켤지 담은 파일. 여러 Volume이 같은 파일을 쓸 수 있다 |
| Override | Profile 안에 넣은 효과 하나. Bloom, Vignette 같은 것 |
| Global / Local | Global은 씬 어디서나 적용된다. Local은 콜라이더 안에 카메라가 들어올 때만 적용된다 |

1. `Global Volume`을 선택한다.
2. **Profile** 칸 오른쪽의 점 세 개(⋮) 버튼을 누른다. 칸에 이미 파일이 있으면 **Clone**을 골라 복사본을 만들고, 없으면 **New**를 고른다.
3. 만든 Profile 파일을 `_Lantern/Scenes`로 옮기고 이름을 `Stage01_Volume`으로 바꾼다.
4. `Main Camera`의 Camera 컴포넌트에서 **Rendering > Post Processing**이 켜져 있는지 확인한다. 꺼져 있으면 효과가 하나도 보이지 않는다.

![Global Volume과 Main Camera의 Inspector: 1 Volume의 Mode Global, 2 Profile 칸의 Stage01_Volume, 3 Add Override 버튼, 4 Main Camera의 Rendering 아래 Post Processing 체크](./img/15-volume.png)

Profile 아래의 **Add Override**를 눌러 효과를 하나씩 넣습니다. 효과마다 값 왼쪽의 작은 체크 상자를 켜야 그 값이 적용됩니다. 효과를 펼치면 값 목록 맨 위에 나오는 **ALL**과 **NONE**으로 모든 칸을 한꺼번에 켜고 끌 수 있습니다.

템플릿의 Profile을 복사했다면 Tonemapping과 Bloom이 이미 들어 있습니다. 한 Profile에는 같은 효과를 하나만 넣을 수 있어서, 이미 든 효과는 Add Override 목록에 나오지 않습니다. 그럴 때는 Inspector에 있는 효과를 펼쳐 값만 고칩니다.

### 15-3 Tonemapping

빛을 세게 받은 곳은 화면이 표현할 수 있는 밝기를 넘어 새하얗게 날아가 버립니다. **Tonemapping**은 넘친 밝기를 화면에 담을 수 있는 범위로 부드럽게 눌러 줍니다.

1. Profile에 **Tonemapping**이 있으면 펼치고, 없으면 **Add Override > Post-processing > Tonemapping**을 넣는다.
2. **Mode**를 켜고 `ACES`로 둔다.

| Mode | 느낌 |
|---|---|
| None | 밝은 곳이 하얗게 잘린다 |
| Neutral | 색은 그대로 두고 밝기만 눌러 준다 |
| ACES | 영화처럼 대비가 강하고 어두운 곳이 깊다 |

ACES로 바꾸면 화면이 조금 어두워지고 대비가 커집니다. 이 게임처럼 어두운 장면에 잘 맞습니다. 이후 효과들은 Tonemapping을 정한 다음에 맞추는 것이 좋습니다. 순서를 바꾸면 앞에서 맞춘 색이 다시 달라집니다.

### 15-4 Bloom

등불처럼 밝은 것 주변으로 빛이 번지면 눈부신 느낌이 납니다. **Bloom**이 그 번짐을 만듭니다.

1. Profile에 **Bloom**이 있으면 펼치고, 없으면 **Add Override > Post-processing > Bloom**을 넣는다.
2. **Threshold**를 1, **Intensity**를 0.8로 둔다.

| 칸 | 뜻 |
|---|---|
| Threshold | 이보다 밝은 곳만 번진다. 낮추면 웬만한 곳이 다 번져 뿌옇다 |
| Intensity | 번지는 세기 |
| Scatter | 얼마나 넓게 번지는가 |

등불 불씨만 번지게 하려면 등불을 밝게 만들어야 합니다. 이때 쓰는 것이 **Emission**입니다. Emission은 빛을 받지 않아도 스스로 빛나는 색입니다.

길가의 `LanternPost`와 15-7에서 허리에 다는 `Lantern_Hand`는 모두 `KayKit_Dungeon`의 `torch_lit` 모델을 씁니다. 이 모델의 머티리얼 `texture`는 FBX 안에 들어 있어 Inspector에서 잠겨 있습니다. 게다가 불꽃과 손잡이가 그림 한 장 `dungeon_texture.png`를 나눠 쓰고, 기둥이나 술통 같은 다른 Dungeon 소품도 같은 그림을 씁니다. 그래서 등불 전용 머티리얼을 새로 만들어 `torch_lit`에만 끼웁니다.

1. Project 창의 `_Lantern/Materials`에서 **Create > Material**로 `Lantern_Glow`를 만든다. Shader는 `Universal Render Pipeline/Lit` 그대로 둔다.
2. **Base Map**에 `KayKit_Dungeon`의 `dungeon_texture.png`를 넣는다.
3. **Emission**에 체크하고, 나타난 **Emission Map**에도 `dungeon_texture.png`를 넣는다. 그 옆 색 칸을 눌러 흰색으로 두고 **Intensity**를 2로 올린다.
4. Project 창에서 `torch_lit.fbx`를 선택하고 Inspector의 **Materials** 탭을 연다. Chapter 03-4에서 본 **Remapped Materials** 목록의 `texture` 칸에 `Lantern_Glow`를 끌어 넣고 **Apply**를 누른다.

Remapped Materials는 이 FBX 파일 하나의 머티리얼 자리만 바꿉니다. 그래서 `torch_lit`을 쓰는 `LanternPost`와 `Lantern_Hand`만 바뀌고 다른 소품은 빛나지 않습니다. Emission Map에 같은 그림을 넣었으므로 밝은 불꽃 칸은 강하게, 어두운 손잡이 칸은 덜 빛납니다.

Emission 색 창의 Intensity는 1 올릴 때마다 밝기가 두 배가 되는 값입니다. 화면의 보통 흰색을 밝기 1이라 하면 Intensity 2는 그 네 배라서 Threshold 1을 넘어 번집니다.

![Lantern_Glow를 끼운 뒤의 Game 뷰: 1 가까운 LanternPost의 등불이 하얗게 빛나며 번지는 모습, 2 멀리 있는 LanternPost의 등불도 같은 머티리얼로 빛나는 모습](./img/15-emission-bloom.png)

### 15-5 Color Adjustments와 Vignette

**Color Adjustments**는 화면 전체의 색을 조절합니다.

| 칸 | 뜻 | 이 게임 |
|---|---|---|
| Post Exposure | 화면 전체 밝기 | 1.5 |
| Contrast | 밝은 곳과 어두운 곳의 차이 | 10 |
| Color Filter | 화면 전체에 곱할 색. 어두운 색을 고르면 화면도 어두워진다 | 흰색에 가까운 옅은 푸른색 |
| Saturation | 색의 진하기. 낮추면 흑백에 가까워진다 | -15 |

ACES는 어두운 곳을 더 눌러 어둡게 만듭니다. Post Exposure를 0으로 두면 등불에서 조금만 떨어져도 길과 적이 검게 묻힙니다. 밤처럼 보이면서도 길과 적의 윤곽이 읽힐 때까지 올립니다.

**Vignette**은 화면 가장자리를 어둡게 해 시선을 가운데로 모읍니다. **Intensity**를 0.3, **Smoothness**를 0.4쯤으로 둡니다. 너무 세면 화면이 좁고 답답해 보입니다.

효과를 다 넣었으면 Volume 컴포넌트의 체크를 껐다 켜며 전과 후를 비교해 봅니다.

![포스트 프로세싱 비교: 1 왼쪽은 효과를 끈 밋밋한 숲길, 2 오른쪽은 Tonemapping, Bloom, Color Adjustments, Vignette을 켜 등불이 번지고 가장자리가 어두운 숲길](./img/15-before-after.png)

### 15-6 안개

멀리 있는 것이 흐려 보이면 공간이 깊어 보이고, 숲이 끝없이 이어지는 것처럼 느껴집니다. 안개는 포스트 프로세싱이 아니라 **Lighting 창**에서 켭니다.

1. **Window > Rendering > Lighting**의 **Environment** 탭을 연다.
2. **Other Settings**의 **Fog**를 켠다.
3. **Color**를 하늘색과 비슷한 푸른 회색으로 둔다. 하늘과 안개 색이 다르면 지평선에 경계선이 생긴다.
4. **Mode**를 `Exponential Squared`로, **Density**를 0.02쯤으로 둔다.

| Mode | 짙어지는 방식 |
|---|---|
| Linear | Start에서 End 사이에 일정하게 짙어진다. 경계가 분명하다 |
| Exponential | 가까운 곳부터 점점 짙어진다 |
| Exponential Squared | 가까운 곳은 맑고, 어느 거리부터 빠르게 짙어진다 |

안개는 Chapter 13의 Tree Distance와 함께 쓰면 좋습니다. 나무가 그려지지 않는 거리보다 앞에서 안개가 짙어지면, 나무가 갑자기 사라지는 모습이 안개에 가려집니다.

### 15-7 들고 다니는 등불

이 게임의 이름처럼 모험가는 등불을 들고 다닙니다. 어두운 숲에서 늘 캐릭터 둘레를 밝혀 줍니다.

1. Hierarchy에서 `Player/Visual`을 펼쳐 엉덩이 뼈(`hips`)를 찾는다.
2. `KayKit_Dungeon`의 `torch_lit` 모델을 `hips`의 자식으로 끌어다 놓고 이름을 `Lantern_Hand`로 바꾼다. 그대로는 허리에 달기에 크므로 Scale을 (0.5, 0.5, 0.5)로 줄이고, 허리 옆에 매달린 위치로 옮긴다. 묶음에 등불 모델이 따로 없어 불붙은 횃불을 등불로 쓴다.
3. 그 자식으로 Point Light를 만들고 **Mode** `Realtime`, **Range** 5, **Intensity** 2, 따뜻한 색으로 둔다.
4. **Shadow Type**은 `No Shadows`로 둔다. 실시간 Point Light의 그림자는 여섯 방향을 모두 그려야 해서 특히 무겁다.
5. `Lantern_Hand`의 **Layer**를 `Player`로 바꾸고, 자식도 바꿀지 묻는 창에서 **Yes, change children**을 고른다. 끌어다 넣은 물체는 부모의 레이어를 물려받지 않으므로, 모험가의 몸과 같은 레이어로 직접 맞춘다.

뼈의 자식으로 넣은 물체는 그 뼈를 따라 움직입니다. 걷고 구를 때 등불도 허리를 따라 흔들립니다. 뼈에 물체를 다는 방법은 Chapter 17에서 칼을 손에 쥘 때 다시 씁니다.

### 15-8 Local Volume

사원 안으로 들어가면 공기가 차갑고 어두워지는 느낌을 주고 싶습니다. **Local Volume**은 정해진 구역에 카메라가 들어올 때만 효과를 더합니다.

1. Hierarchy의 **+ > Volume > Box Volume**을 만들고 이름을 `TempleVolume`으로 짓는다.
2. `TempleVolume`의 Position을 (0, 3, 19)로 옮기고, Box Collider의 **Size**를 (22, 6, 22)로 둔다. Chapter 13에서 세운 사원 벽 안쪽을 바닥부터 높이 6미터까지 덮는 크기다. 벽을 다른 자리에 세웠다면 그 자리에 맞춘다.
3. Volume 컴포넌트의 **Profile** 칸 오른쪽 ⋮ 버튼에서 **New**를 골라 `Temple_Volume` Profile을 만들고 `_Lantern/Scenes`에 둔다.
4. **Color Adjustments**를 넣고 **Post Exposure**를 스테이지의 1.5보다 조금 낮은 1.2, **Color Filter**를 더 푸른색으로 둔다.
5. Volume의 **Blend Distance**를 3으로 둔다. 구역 3미터 바깥부터 효과가 서서히 섞여 들어온다.
6. **Priority**를 1로 둔다. Global Volume(0)보다 높아야 겹치는 값이 이 Volume 쪽으로 정해진다.

Local Volume은 **카메라의 위치**로 들어왔는지 판단합니다. 플레이어가 아니라 카메라가 구역에 들어가야 바뀐다는 점에 주의하세요. 3인칭 카메라는 캐릭터보다 4미터 뒤에 있으므로 Blend Distance를 넉넉히 두는 편이 자연스럽습니다.

### 15-9 따라하기 — 안개 낀 숲

1. `Global Volume`의 Profile을 `Stage01_Volume`으로 만들고, `Main Camera`의 Post Processing을 켠다.
2. Tonemapping(ACES), Bloom, Color Adjustments, Vignette을 넣어 15-3~15-5의 값으로 맞춘다.
3. Emission을 켠 `Lantern_Glow` 머티리얼을 만들어 `torch_lit.fbx`의 Remapped Materials에 끼우고, 등불이 Bloom으로 번지는지 본다.
4. Lighting 창에서 Exponential Squared 안개를 켠다.
5. 모험가 허리에 `Lantern_Hand`와 Realtime Point Light를 달고 Layer를 `Player`로 맞춘다.
6. 사원 안에 `TempleVolume`을 만들어 들어가면 어둡고 푸르게 바뀌게 한다.
7. 실행해 숲길을 걸어 사원 안까지 들어가 보고, Volume을 껐다 켜며 차이를 본다.

Part 04가 끝났습니다. 이제 걸어 다니고 싶은 숲이 생겼습니다. 다음 장부터 이 숲에서 싸웁니다.

## 연습문제

### 1. Threshold 0의 화면

Bloom의 Threshold를 0으로 내리면 어떤 화면이 되는지, 왜 그런지 쓰세요.

<details><summary>정답</summary>

모든 밝은 곳이 번져 화면 전체가 뿌옇게 빛납니다. 번질 밝기의 기준을 없앴기 때문입니다.

</details>

### 2. Local Volume이 안 먹을 때

사원 안 Local Volume에 들어갔는데 화면이 바뀌지 않습니다. 확인할 곳 세 가지를 쓰세요.

<details><summary>정답</summary>

Box Collider가 사원을 덮는지, 카메라 위치가 그 안에 들어가는지, Priority가 Global Volume보다 높은지 확인합니다.

</details>

### 3. Baked 등불

들고 다니는 등불의 Mode를 Baked로 두면 어떻게 되는지 쓰세요.

<details><summary>정답</summary>

Baked 빛은 굽기 때 원래 자리에만 밝기를 저장하므로, 모험가가 움직여도 등불 빛이 따라오지 않고 처음 서 있던 자리 바닥만 밝습니다.

</details>

---

[<< 이전 문서](./14-lighting-shadow.md) / [다음 문서 >>](./16-physics-3d.md)

[상위 문서로 돌아가기](./README.md)

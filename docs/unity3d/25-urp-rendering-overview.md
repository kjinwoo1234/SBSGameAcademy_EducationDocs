# Chapter 25 URP 구조와 렌더링 순서

> 이 장은 Chapter 12를 마친 뒤 언제 해도 됩니다. Chapter 12까지 만든 `Stage01` 씬과 `Player`만 있으면 따라 할 수 있습니다. 마지막 소절 25-10은 Chapter 18까지 마친 뒤에 합니다.

## 학습 목표

- 렌더 파이프라인이 무엇인지 설명하고, URP Asset, Renderer, Quality 단계가 서로 어떻게 이어지는지 말할 수 있다.
- 한 프레임이 카메라, 컬링, 불투명 물체, 하늘, 반투명 물체, 후처리, UI 순서로 그려지는 이유를 깊이 버퍼로 설명할 수 있다.
- Frame Debugger로 한 프레임을 그리는 단계를 하나씩 넘기며 확인할 수 있다.
- Renderer Feature를 더해 다른 물체에 가려진 모험가의 실루엣을 그릴 수 있다.

## 본문

### 25-1 그리는 방법을 정하는 프로그램

Chapter 03에서 다른 곳에서 받은 머티리얼이 분홍색으로 보이는 경우를 보았습니다. 그때 원인은 "예전 그리기 방식용 셰이더"였습니다. 같은 Unity인데 그리기 방식이 여러 가지라는 뜻입니다.

게임 화면 한 장을 그리려면 정할 것이 많습니다. 그림자를 먼저 그릴지, 하늘은 언제 칠할지, 반투명한 유리는 어떤 순서로 겹칠지, 화면 효과는 언제 덧칠할지 같은 것입니다. 이 순서와 방법을 게임마다 처음부터 짜면 너무 힘들기 때문에, Unity는 미리 짜 둔 **그리기 순서표**를 몇 가지 준비해 두었습니다. 이 순서표를 실제로 실행하는 프로그램을 **렌더 파이프라인**(Render Pipeline)이라고 합니다. 렌더(Render)는 "화면에 그린다", 파이프라인은 "정해진 순서대로 일이 흘러가는 관"이라는 뜻입니다.

| 이름 | 특징 |
|---|---|
| Built-in | 예전부터 있던 방식. Chapter 03의 분홍색 머티리얼이 이 방식용이었다 |
| URP (Universal Render Pipeline) | PC, 휴대폰, 게임기에서 두루 가볍게 돌아가는 방식. 이 과정에서 쓴다 |
| HDRP (High Definition Render Pipeline) | 고사양 PC와 게임기용. 사진 같은 화면을 만들지만 무겁다 |

Chapter 01에서 Universal 3D 템플릿을 골랐을 때 이미 URP가 켜졌습니다.

### 25-2 URP 설정 파일 세 가지

URP의 설정은 한 파일에 다 들어 있지 않고, 역할에 따라 나뉘어 있습니다. Project 창의 `Assets/Settings` 폴더를 열어 봅니다. Chapter 01에서 "템플릿이 넣어 둔 것"이라고만 하고 넘어간 폴더입니다.

| 파일 | 하는 일 |
|---|---|
| `PC_RPAsset` | **URP Asset**. 그림자 거리, 화면 해상도 배율, HDR처럼 화면 전체 품질을 정한다 |
| `PC_Renderer` | **Renderer**(Universal Renderer Data). 실제로 어떤 순서로 그릴지, 무엇을 더 그릴지 정한다 |
| `Mobile_RPAsset`, `Mobile_Renderer` | 휴대폰용으로 더 가볍게 맞춘 같은 짝 |
| `UniversalRenderPipelineGlobalSettings` | 프로젝트 전체에 하나만 있는 URP 공통 설정. 이 과정에서는 건드리지 않는다 |
| `DefaultVolumeProfile`, `SampleSceneProfile` | 화면 효과 설정. Chapter 15에서 다룬다 |

세 가지가 사슬처럼 이어져 있습니다. 어느 URP Asset을 쓸지는 **Quality 단계**가 정하고, URP Asset 안에 어느 Renderer를 쓸지 적혀 있고, 카메라는 그 Renderer로 화면을 그립니다.

```text
Quality 단계 "PC"  ──쓴다──▶  PC_RPAsset  ──Renderer List──▶  PC_Renderer  ──▶  Main Camera가 그린다
Quality 단계 "Mobile" ─쓴다─▶  Mobile_RPAsset ───────────────▶  Mobile_Renderer
```

직접 따라가 봅니다.

1. **Edit > Project Settings > Quality**를 연다. 위쪽 표에 `PC`와 `Mobile` 두 품질 단계가 있다.
2. `PC`를 누르고 아래쪽 **Render Pipeline Asset** 칸을 본다. `PC_RPAsset`이 들어 있다. 칸을 한 번 누르면 Project 창에서 그 파일이 노랗게 표시된다.
3. Project 창의 `PC_RPAsset`을 선택하고 Inspector 맨 위 **Rendering** 묶음의 **Renderer List**를 본다. 0번 칸에 `PC_Renderer`가 있고 옆에 `Default`라고 적혀 있다.
4. `Stage01` 씬의 `Main Camera`를 선택하고 Camera 컴포넌트의 **Rendering > Renderer** 칸을 본다. `Default Renderer (PC_Renderer)`라고 적혀 있다.

![URP 설정의 사슬: 1 Quality 창의 PC 단계와 Render Pipeline Asset 칸의 PC_RPAsset, 2 PC_RPAsset Inspector의 Renderer List 0번 PC_Renderer와 Default 표시, 3 Main Camera의 Rendering 아래 Renderer 칸](./img/25-urp-asset-chain.png)

**Edit > Project Settings > Graphics**에도 **Default Render Pipeline** 칸이 있습니다. 이 칸은 Quality 단계에 URP Asset이 들어 있지 않을 때 대신 쓰는 값입니다. Universal 3D 템플릿처럼 Quality 단계마다 에셋을 넣어 두면 Quality 쪽이 먼저 쓰입니다. 그래서 이 과정에서 "URP 설정 에셋을 찾는다"고 하면 늘 Quality 창에서 출발합니다.

### 25-3 URP Asset 둘러보기

`PC_RPAsset`의 Inspector는 여러 묶음으로 나뉘어 있습니다. 지금 값을 바꾸지 않고, 어디에 무엇이 있는지만 봅니다.

| 묶음 | 들어 있는 것 | 다루는 장 |
|---|---|---|
| Rendering | Renderer List, 깊이 그림과 화면 복사본을 만들지(Depth Texture, Opaque Texture) | 이 장 |
| Quality | 아주 밝은 색까지 담는 HDR, 가장자리 계단 현상을 줄이는 Anti Aliasing, 화면 해상도 배율 Render Scale | Chapter 24 |
| Lighting | 해와 추가 빛을 몇 개까지, 어떤 방식으로 계산할지 | Chapter 14 |
| Shadows | 그림자를 그릴 거리(Max Distance)와 구간 수(Cascade Count) | Chapter 14, 24 |
| Post-processing | 화면 효과의 색 계산 방식(Grading Mode) | Chapter 15, 24 |

URP Asset은 "얼마나 곱게 그릴까"를 정하는 **품질 손잡이** 모음이라고 생각하면 됩니다. 같은 Renderer를 쓰더라도 `PC_RPAsset`은 그림자를 여러 구간으로 나눠 곱게, `Mobile_RPAsset`은 한 구간으로 거칠게 그리도록 값이 다릅니다. 두 파일을 번갈아 선택해 **Shadows > Cascade Count** 값(4와 1)이 서로 다른 것만 확인해 봅니다.

### 25-4 Renderer 둘러보기

Project 창에서 `PC_Renderer`를 선택합니다. URP Asset이 "얼마나 곱게"였다면 Renderer는 **"무엇을 어떤 순서로"** 를 정합니다.

| 칸 | 뜻 |
|---|---|
| Filtering > Opaque Layer Mask | 불투명 물체를 그릴 때 어느 레이어를 그릴지 |
| Filtering > Transparent Layer Mask | 반투명 물체를 그릴 때 어느 레이어를 그릴지 |
| Rendering > Rendering Path | 빛을 계산하는 큰 방식. 템플릿 값은 `Forward+`로, 화면을 작은 구역으로 나누고 구역마다 닿는 빛만 골라 계산해 빛이 많아도 버틴다 |
| Renderer Features | 기본 순서 사이사이에 끼워 넣을 그리기 단계 목록 |
| Add Renderer Feature | 목록에 새 단계를 더하는 버튼 |

**Renderer Features** 목록에는 처음부터 `Screen Space Ambient Occlusion`이 하나 들어 있습니다. 물체가 맞닿은 구석을 살짝 어둡게 칠해 입체감을 주는 단계입니다. 이처럼 기본 순서에 "이것도 그려 줘" 하고 끼워 넣는 단계를 **Renderer Feature**라고 합니다. 25-8에서 하나를 직접 더해 봅니다.

![PC_Renderer의 Inspector: 1 Filtering의 Opaque Layer Mask와 Transparent Layer Mask, 2 Rendering Path Forward+, 3 Renderer Features 목록의 Screen Space Ambient Occlusion, 4 맨 아래 Add Renderer Feature 버튼](./img/25-pc-renderer.png)

### 25-5 한 프레임을 그리는 순서

이제 URP가 한 프레임을 어떤 순서로 그리는지 봅니다. 2D 과정에서는 Order in Layer로 "무엇이 앞에 보일지"를 직접 정했습니다. 3D에서는 물체가 카메라에서 얼마나 먼지에 따라 앞뒤가 정해지므로, URP가 아래 순서를 지키며 그립니다.

```text
1. 카메라      어느 카메라로, 어느 Renderer로 그릴지 정한다
2. 컬링        카메라 시야 밖의 물체를 목록에서 뺀다
3. 그림자      빛에서 본 깊이를 그려 그림자 지도를 만든다
4. 불투명      바위, 벽, 캐릭터처럼 뒤가 비치지 않는 물체. 가까운 것부터
5. 하늘        아직 아무것도 그려지지 않은 빈 곳만 하늘로 칠한다
6. 반투명      유리, 연기, 불꽃처럼 뒤가 비치는 물체. 먼 것부터
7. 후처리      다 그린 화면 위에 효과를 덧칠한다 (Chapter 15)
8. UI          화면에 붙는 Canvas를 맨 위에 그린다 (Chapter 18)
```

**컬링**(Culling)은 "골라내기"라는 뜻입니다. 카메라 뒤나 화면 옆 바깥에 있는 물체는 그려 봐야 보이지 않으므로, 그리기 전에 목록에서 뺍니다. 컬링은 화면에 무언가를 칠하는 일이 아니라 목록을 줄이는 계산이라 그림으로는 보이지 않지만, 순서상 가장 먼저 하는 정리 작업입니다.

카메라는 `Main Camera` 하나뿐입니다. Chapter 06의 `CM PlayerCamera`는 직접 그리지 않고 `Main Camera`의 위치와 방향만 정해 주는 조종사입니다. 그래서 그리기 순서는 `Main Camera` 하나에 대해서만 일어납니다.

### 25-6 깊이 버퍼와 순서의 이유

25-5의 순서에서 불투명은 가까운 것부터, 반투명은 먼 것부터 그린다고 했습니다. 이유를 알려면 **깊이 버퍼**를 알아야 합니다.

화면의 점 하나하나에는 색과 함께 **"지금 이 점에 그려진 것이 카메라에서 얼마나 먼가"** 가 적혀 있습니다. 이 거리 표를 **깊이 버퍼**(Depth Buffer)라고 합니다. 새 물체를 그릴 때마다 그 점의 깊이와 비교해서, 더 가까울 때만 색을 덮어 쓰고 깊이도 새로 적습니다. 이 비교를 **깊이 테스트**(Depth Test)라고 합니다.

| 무엇을 | 순서 | 이유 |
|---|---|---|
| 불투명 | 가까운 것부터 | 가까운 벽을 먼저 그리면 깊이가 적혀서, 그 뒤의 물체는 깊이 테스트에서 떨어져 색 계산을 건너뛴다. 일이 줄어든다 |
| 하늘 | 불투명 다음 | 깊이가 아직 비어 있는 점, 즉 아무것도 없는 곳만 칠하면 된다. 먼저 칠하면 대부분 벽에 덮여 헛수고가 된다 |
| 반투명 | 불투명과 하늘 다음, 먼 것부터 | 유리는 뒤에 있는 색과 **섞어야** 한다. 뒤의 색이 먼저 다 그려져 있어야 섞을 수 있다 |

반투명 물체는 섞기만 하고 깊이는 적지 않습니다. 반투명 연기 두 장이 겹칠 때 먼 것을 먼저 그려야 가까운 연기가 그 위에 자연스럽게 섞입니다.

반투명 물체를 하나 만들어 두고 다음 소절에서 순서를 확인합니다.

1. `_Lantern/Materials`에 `M_Glass` 머티리얼을 만든다.
2. Inspector의 **Surface Options > Surface Type**을 `Transparent`로 바꾼다. Chapter 02에서 그림에 보였던 `Opaque` 칸이다. 바꾸면 아래에 **Blending Mode** 칸이 생기는데 `Alpha`로 둔다.
3. **Base Map** 색 칸을 눌러 하늘색으로 고르고, 맨 아래 **A** 값을 80쯤으로 낮춘다. A는 불투명한 정도로, 255면 완전히 불투명하고 0이면 보이지 않는다.
4. `Stage01`에 Cube를 하나 만들어 이름을 `GlassBox`로 짓고 `M_Glass`를 입힌 뒤, 모험가 앞에 둔다.

![M_Glass 머티리얼: 1 Surface Type Transparent, 2 Blending Mode Alpha, 3 Base Map 색 칸의 A 값 80, 4 Scene 뷰에서 뒤의 계단이 비쳐 보이는 GlassBox](./img/25-glass-material.png)

### 25-7 Frame Debugger로 순서 보기

25-5의 순서가 정말 그런지 눈으로 확인합니다. **Frame Debugger**는 한 프레임을 멈춰 세우고, 그 프레임을 그린 단계를 목록으로 보여 주는 창입니다. 목록에서 한 줄을 고르면 Game 뷰가 **그 단계까지만 그린 모습**으로 바뀝니다.

1. **Window > Analysis > Frame Debugger**를 연다. 창을 Game 뷰 옆에 붙여 두면 보기 편하다.
2. Play 버튼으로 게임을 실행하고, 모험가 앞에 `GlassBox`와 계단이 함께 보이게 카메라를 돌린다.
3. Frame Debugger 창 왼쪽 위의 **Enable**을 누른다. 게임이 그 프레임에서 멈추고 왼쪽에 단계 목록이 나온다.
4. 목록 맨 위 항목부터 한 줄씩 차례로 눌러 내려가며 Game 뷰가 어떻게 바뀌는지 본다. 목록 위쪽 단계 번호 옆의 화살표 단추로 한 단계씩 앞뒤로 움직여도 된다.
5. 다 보았으면 **Disable**을 누르고 Play를 멈춘다.

![Frame Debugger 창과 Game 뷰: 1 왼쪽 위 Enable 버튼이 있던 자리로 켜고 나면 Disable로 바뀐다, 2 왼쪽 단계 목록의 DrawOpaqueObjects, DrawSkybox, DrawTransparentObjects 항목, 3 목록 위쪽의 단계 번호 슬라이더, 4 DrawSkybox를 고른 순간 하늘까지만 그려지고 GlassBox는 아직 없는 Game 뷰](./img/25-frame-debugger-order.png)

목록의 이름은 Unity 버전에 따라 조금씩 다를 수 있지만, Unity 6000.6의 URP에서는 아래와 비슷한 이름이 차례로 보입니다. 항목 왼쪽의 화살표를 펼치면 그 단계에서 그린 물체가 하나씩 나옵니다. 이름 앞의 `(RP 8:0)` 같은 표시는 그리기 단계를 묶은 번호이고, 사이사이의 `Clear`는 그리기 전에 색이나 깊이를 비우는 일입니다. 그림의 `CopyDepth`와 `Draw DBuffer`는 Chapter 21의 Decal을 더한 뒤에 생기는 단계입니다.

| 목록에서 찾을 이름 | 25-5의 몇 번 | 하는 일 |
|---|---|---|
| `Draw Main Light Shadowmap` | 3 그림자 | 해에서 본 깊이를 그린다. Game 뷰에는 변화가 없다 |
| `DrawDepthNormalPrepass`, `SSAO` | 4 준비 | 25-4의 구석 그늘을 칠하려고 깊이와 면 방향을 미리 그린다 |
| `DrawOpaqueObjects` | 4 불투명 | 바닥, 계단, 모험가가 생긴다 |
| `DrawSkybox` | 5 하늘 | 빈 곳에 하늘이 생긴다 |
| `CopyColor` | 5와 6 사이 | 뒤 단계가 쓸 수 있게 지금까지의 화면을 복사해 둔다 |
| `DrawTransparentObjects` | 6 반투명 | `GlassBox`가 생긴다 |
| `UberPostProcess` | 7 후처리 | 카메라의 Post Processing이 켜져 있으면 보인다. Chapter 15에서 다룬다 |

`DrawOpaqueObjects`를 펼쳐 보면 물체가 한 줄씩 나오는데, 묶음 이름에 `SRP Batch`가 붙어 있기도 합니다. 여러 물체를 한 번에 그린 묶음입니다. 이것은 Chapter 24에서 그리기 비용을 줄일 때 다시 봅니다.

### 25-8 Renderer Feature 맛보기: 가려진 모험가의 실루엣

3인칭 게임에서 모험가가 기둥이나 벽 뒤로 들어가면 카메라에서 보이지 않습니다. Chapter 06의 Deoccluder가 카메라를 당겨 주지만, `CameraTarget`보다 낮은 단이나 담장 뒤에서는 카메라가 당겨지지 않고 몸의 일부가 가려집니다. 이럴 때 많은 게임이 **가려진 부분만 단색으로** 비쳐 보이게 합니다.

생각은 25-6의 깊이 테스트를 거꾸로 쓰는 것입니다. 평소에는 "이미 적힌 깊이보다 **가까우면**" 그리지만, 실루엣은 "이미 적힌 깊이보다 **멀면**", 즉 무언가에 가려졌을 때만 그립니다. 이렇게 그리는 규칙을 바꾼 단계를 기본 순서에 끼워 넣는 일을 **Render Objects**라는 Renderer Feature가 해 줍니다.

먼저 실루엣 색으로 쓸 머티리얼을 만듭니다.

1. `_Lantern/Materials`에 `M_Silhouette`를 만들고 **Shader**를 `Universal Render Pipeline/Unlit`으로 바꾼다. Chapter 02에서 본, 빛을 무시하고 늘 같은 색으로 보이는 셰이더다.
2. **Base Map** 색을 밝은 하늘색으로 둔다.

그다음 `PC_Renderer`를 고칩니다.

1. `PC_Renderer`의 **Filtering > Opaque Layer Mask**를 펼쳐 `Player`의 체크를 끈다. Scene 뷰와 Game 뷰에서 모험가가 사라진다. 이제 기본 불투명 단계는 모험가를 그리지 않는다.
2. **Add Renderer Feature > Render Objects**를 누른다. 새 항목의 **Name**을 `PlayerSilhouette`로 바꾼다.
3. **Event**는 `AfterRenderingOpaques`로 둔다. 불투명을 다 그린 바로 뒤에 끼워 넣는다는 뜻이다.
4. **Filters > Queue**는 `Opaque`, **Layer Mask**는 `Player`만 고른다.
5. **Overrides > Override Mode**를 `Material`로 두고 **Material**에 `M_Silhouette`를 넣는다.
6. **Overrides > Depth**를 켜고 **Write Depth**를 끄고 **Depth Test**를 `Greater`로 둔다.
7. 다시 **Add Renderer Feature > Render Objects**를 눌러 **Name**을 `PlayerNormal`로 바꾼다. Event는 `AfterRenderingOpaques`, Queue는 `Opaque`, Layer Mask는 `Player`로 두고 Overrides는 건드리지 않는다.

![PC_Renderer에 더한 두 Render Objects: 1 Opaque Layer Mask에서 Player 체크 해제, 2 PlayerSilhouette의 Event AfterRenderingOpaques와 Layer Mask Player, 3 Override Mode Material과 M_Silhouette, 4 Depth의 Write Depth 꺼짐과 Depth Test Greater, 5 그 아래 PlayerNormal 항목](./img/25-render-objects.png)

| 단계 | 깊이 테스트 | 하는 일 |
|---|---|---|
| `PlayerSilhouette` | `Greater`. 이미 적힌 것보다 멀 때만 | 다른 물체에 가려진 부분만 하늘색으로 칠한다. 깊이는 적지 않는다 |
| `PlayerNormal` | 기본값. 더 가까울 때만 | 보이는 부분을 원래 머티리얼로 그린다 |

두 항목은 Event가 같으므로 **목록에 적힌 순서대로** 실행됩니다. 실루엣이 먼저, 원래 모습이 나중입니다. 실행해 모험가를 계단이 끝나는 단의 뒤편 바닥에 세우고, 카메라가 단 너머에서 살짝 내려다보도록 마우스를 돌리면, 단에 가려진 다리가 하늘색으로 비쳐 보입니다. 높은 벽 뒤에서는 Deoccluder가 카메라를 벽 앞으로 당기므로 가려진 몸을 볼 일이 거의 없습니다. Frame Debugger를 켜면 `DrawOpaqueObjects` 바로 아래에 `PlayerSilhouette`와 `PlayerNormal`이 이름 그대로 끼어 있는 것도 볼 수 있습니다.

왜 단계를 두 개나 더하고 `Player`를 기본 불투명 단계에서 뺐을까요. `PlayerSilhouette` 하나만 더하면, 기본 단계에서 이미 그린 모험가 자신의 깊이가 적혀 있어서 몸통 뒤로 넘어간 팔도 "가려졌다"고 판단합니다. 그러면 몸통 위에 하늘색 팔이 칠해집니다. 그래서 실루엣 뒤에 `PlayerNormal`로 모험가를 한 번 더 그려, 보이는 몸통이 그 하늘색을 덮게 합니다. 이렇게 하면 모험가를 기본 단계와 `PlayerNormal`에서 두 번 그리게 되므로, 기본 단계에서는 빼 둔 것입니다.

Chapter 15의 등불이나 Chapter 17의 칼처럼 모험가 몸에 붙이는 물체도 `Player` 레이어여야 합니다. `Default`로 남아 있으면 기본 불투명 단계에서 먼저 그려져 깊이를 적고, 그 뒤에 있는 몸통이 "가려졌다"고 판단되어 칼 위에 하늘색이 칠해집니다.

> 이 설정은 `PC_Renderer`에만 넣었습니다. Quality 단계를 `Mobile`로 바꾸면 `Mobile_Renderer`를 쓰므로 실루엣이 나오지 않습니다. 휴대폰용으로도 쓰려면 `Mobile_Renderer`에 같은 일을 합니다.

### 25-9 따라하기 — 한 프레임 해부하기

1. Quality 창에서 `PC` 단계의 Render Pipeline Asset을 눌러 `PC_RPAsset`을 찾고, Renderer List에서 `PC_Renderer`를 찾는다. `Main Camera`의 Renderer 칸과 같은지 확인한다.
2. `PC_RPAsset`과 `Mobile_RPAsset`의 Shadows Cascade Count를 비교한다. 값은 바꾸지 않는다.
3. `M_Glass`로 `GlassBox`를 만들어 모험가 앞에 둔다.
4. Play 중에 Frame Debugger를 켜고 `DrawOpaqueObjects`, `DrawSkybox`, `DrawTransparentObjects`를 차례로 골라 Game 뷰에 무엇이 생기는지 적는다.
5. `M_Silhouette`를 만들고, `PC_Renderer`에서 `Player`를 Opaque Layer Mask에서 뺀 뒤 `PlayerSilhouette`와 `PlayerNormal` 두 Render Objects를 더한다.
6. 실행해 단 뒤에서 가려진 다리가 하늘색으로 보이는지, 단 앞에서는 원래 모습인지 확인한다.
7. `GlassBox`는 연습이 끝나면 지운다.

셰이더를 직접 만들어 물체 겉면의 색 계산을 바꾸는 일은 Chapter 26에서 다룹니다.

### 25-10 Chapter 18을 마친 뒤 — 다시 열어 보는 Frame Debugger

Chapter 14, 15, 18을 마치면 씬에 빛, 화면 효과, 화면 UI가 생깁니다. 같은 자리에서 Frame Debugger를 다시 켜면 25-5의 순서가 모두 채워진 것을 볼 수 있습니다.

| 다시 볼 것 | 생긴 장 | 목록에서 |
|---|---|---|
| 등불과 해의 그림자 | Chapter 14 | `Draw Main Light Shadowmap`. 실시간 그림자를 켠 Point Light나 Spot Light가 있으면 `Draw Additional Lights Shadowmap`도 생긴다 |
| Bloom과 색 보정 | Chapter 15 | `DrawTransparentObjects` 뒤의 `Bloom`과 `UberPostProcess`. 고르면 Game 뷰의 색이 그 순간 바뀐다 |
| 조준점이 있는 `HUD` | Chapter 18 | 목록 거의 맨 끝의 `Draw UIToolkit/uGUI Overlay`. 후처리보다 뒤라서 조준점에는 Bloom이 묻지 않는다 |

`UberPostProcess`를 고른 순간과 그 바로 앞을 번갈아 보며 Chapter 15의 효과가 화면 전체에 한꺼번에 입혀지는 것을 확인해 봅니다. Chapter 22에서는 화면 UI에도 화면 효과를 입히고 싶을 때 Canvas를 다른 방식으로 두는 법이 나오는데, 평소 `HUD`에 효과가 묻지 않는 이유가 바로 이 순서입니다. Chapter 21에서 바닥 예고를 그릴 때 더하는 Decal도 25-8과 같은 Renderer Feature입니다.

## 연습문제

### 1. 그리는 순서 맞추기

반투명 연기, 하늘, 사원 기둥, 화면 효과(Bloom), 조준점 UI 다섯 가지를 25-5의 순서에 따라 URP가 그리는 순서대로 늘어놓으세요.

<details><summary>정답</summary>

사원 기둥 → 하늘 → 반투명 연기 → 화면 효과(Bloom) → 조준점 UI. 불투명, 하늘, 반투명, 후처리, UI 순서입니다.

</details>

### 2. DrawSkybox에서 GlassBox가 없는 이유

`GlassBox`는 `M_Glass`(Surface Type `Transparent`)를 입었습니다. Frame Debugger에서 `DrawSkybox`를 골랐을 때 Game 뷰에 `GlassBox`가 보이지 않는 이유를 한두 문장으로 쓰세요.

<details><summary>정답</summary>

반투명 물체는 뒤의 색과 섞어야 하므로 불투명과 하늘을 다 그린 다음 `DrawTransparentObjects` 단계에서 그립니다. `DrawSkybox`까지는 아직 그 단계가 오지 않았습니다.

</details>

### 3. PlayerNormal을 끄면

25-8을 마친 뒤 `PC_Renderer`의 Opaque Layer Mask에 `Player`를 다시 켜고, Renderer Features 목록에서 `PlayerNormal` 항목 앞의 체크를 끕니다. `PlayerSilhouette`는 그대로 켜 둡니다. 모험가가 벽 앞에 서서 팔이 몸통 뒤로 넘어간 자세일 때 화면이 어떻게 달라지는지와 그 이유를 쓰세요.

<details><summary>정답</summary>

기본 불투명 단계가 모험가를 먼저 그려 모험가 자신의 깊이가 적힙니다. 그러면 `PlayerSilhouette` 단계가 몸통 뒤로 넘어간 팔을 "가려졌다"고 보고 하늘색으로 칠합니다. 그 위를 덮어 줄 `PlayerNormal`이 꺼져 있으므로, 벽 앞에 서 있어도 몸통 위에 하늘색 팔이 남습니다.

</details>

---

[<< 이전 문서](./24-optimization-build.md) / [다음 문서 >>](./26-shader-graph-hit-flash.md)

[상위 문서로 돌아가기](./README.md)

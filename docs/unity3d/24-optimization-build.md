# Chapter 24 최적화와 빌드

## 학습 목표

- Stats 창과 Profiler로 한 프레임에 걸리는 시간을 재고, CPU와 GPU 가운데 어느 쪽이 느린지 가려낼 수 있다.
- SRP Batcher, Static 배칭, LOD Group, Occlusion Culling이 각각 무엇을 줄이는지 설명하고 씬에 적용할 수 있다.
- 카메라 거리, 그림자 거리, Terrain 거리를 안개와 맞춰 줄일 수 있다.
- Windows용으로 빌드하고, 빌드에서 프레임 수를 확인한 뒤 포트폴리오로 정리할 수 있다.

## 본문

### 24-1 왜 3D에서 최적화가 중요할까

2D 과정의 Bastion은 그림 몇 장을 겹쳐 그리는 게임이라 보통 컴퓨터에서 느려질 일이 거의 없었습니다. Lantern은 다릅니다. 나무 수백 그루, 풀 수만 포기, 실시간 그림자, 포스트 프로세싱, 해골 여러 마리의 길 찾기가 한 프레임 안에 모두 끝나야 합니다.

1초에 60장을 그리려면 한 장을 **16.7밀리초**(ms) 안에 끝내야 합니다. 30장이면 33.3ms입니다. 최적화는 감으로 하지 않습니다. 아래 순서를 지킵니다.

1. **잰다.** 어디서 시간이 드는지 숫자로 확인한다.
2. **가장 큰 것 하나를 고친다.**
3. **다시 잰다.** 정말 빨라졌는지, 화면이 망가지지 않았는지 확인한다.

재 보지 않고 고치면, 전혀 느리지 않은 곳을 고치느라 시간을 쓰고 코드만 복잡해집니다.

### 24-2 Stats 창으로 대강 보기

Game 뷰 오른쪽 위의 **Stats** 버튼을 누르면 지금 프레임의 숫자가 나옵니다. Unity 6의 Stats 창은 **Hardware**와 **Scene** 두 묶음으로 나뉩니다. Hardware의 시간 값은 실행(Play) 중에만 숫자가 나오고, 멈춰 있을 때는 `Playmode Off`로 표시됩니다.

| 묶음 | 칸 | 뜻 |
|---|---|---|
| Hardware | FPS / Global Frametime | 1초에 그린 장수와, 한 장에 든 시간 |
| Hardware | CPU Main Thread vs Render Thread | CPU의 주 작업과 그리기 준비에 든 시간 |
| Scene | Triangles / Vertices | 그린 삼각형과 꼭짓점 수 |
| Scene | Set Pass Calls | 셰이더나 머티리얼 설정을 바꾼 횟수. Draw Calls보다 이쪽이 더 비싸다 |
| Scene | Draw Calls | GPU에게 "이것을 그려라"라고 보낸 명령 수. 괄호 안은 인스턴싱으로 한 번에 그린 수 |

![Game 뷰 Stats 창: 1 Stats 버튼, 2 Hardware의 FPS와 프레임 시간, 3 Draw Calls와 인스턴스 수, 4 Triangles와 Vertices, 5 Set Pass Calls](./img/24-stats.png)

에디터의 FPS는 Scene 뷰, Inspector 같은 에디터 창을 그리는 시간까지 섞여 실제보다 낮게 나옵니다. "대략 이 정도"로만 보고, 정확한 값은 24-10, 24-11처럼 빌드에서 확인합니다.

숲 한가운데와 사원 안에서 Stats를 각각 열어 숫자를 적어 둡니다. 이 장의 작업이 끝난 뒤 같은 자리에서 다시 재서 비교합니다.

### 24-3 Profiler로 자세히 보기

**Window > Analysis > Profiler**를 열고 Play 모드에서 게임을 돌리면, 위쪽에 프레임마다 시간 막대가 쌓여 지나갑니다.

1. 위쪽 그래프에서 **CPU Usage** 줄을 누른다.
2. 튀어 오른 막대(느렸던 프레임) 하나를 누르면 그 프레임에서 멈춘다.
3. 아래쪽 보기를 **Timeline**에서 **Hierarchy**로 바꾸고 **Time ms** 칸을 눌러 오래 걸린 순서로 정렬한다.

![Profiler 창: 1 CPU Usage 그래프, 2 고른 프레임, 3 Hierarchy 보기, 4 Time ms와 GC Alloc 칸, 5 맨 위 항목(에디터에서 Play 없이 재면 EditorLoop, Play 중에는 PlayerLoop)](./img/24-profiler.png)

툴바의 **Edit Mode**를 **Play Mode**로 두고 Play 중에 재야 게임 코드가 `PlayerLoop` 아래에 나옵니다. Play 없이 재면 위 그림처럼 에디터 자체의 `EditorLoop`만 보입니다.

| 자주 보이는 항목 | 무엇에 쓴 시간인가 |
|---|---|
| `PlayerLoop > Update.ScriptRunBehaviourUpdate` | 우리 스크립트의 `Update` |
| `PlayerLoop > FixedUpdate.PhysicsFixedUpdate` | 물리 계산 |
| `Inl_RenderCameraStack` 또는 `RenderPipelineManager.DoRenderLoop_Internal` | URP가 카메라 화면을 그릴 준비를 한 시간 |
| `Gfx.WaitForPresentOnGfxThread` | CPU가 일을 끝내고 GPU를 **기다린** 시간 |
| `GC.Collect` | 버린 메모리를 치운 시간. 갑자기 튀는 막대의 흔한 원인 |

`Gfx.WaitFor...`가 크면 CPU가 아니라 **GPU가 느린 것**입니다. 다만 VSync(24-9)를 켜 두면 모니터 주기를 기다리는 시간도 이 항목에 들어가므로, VSync를 끈 상태에서 판단합니다. 이때는 스크립트를 고쳐도 빨라지지 않고, 그림자, 포스트 프로세싱, 화면 크기 같은 그리는 일을 줄여야 합니다. 반대로 스크립트나 물리 항목이 크면 CPU 쪽을 고칩니다.

**GC Alloc** 칸은 그 항목이 프레임마다 새로 만든 메모리입니다. 매 프레임 0이 아닌 스크립트가 있으면, 쌓인 메모리를 치우는 `GC.Collect`가 가끔 터지며 화면이 툭 끊깁니다. Chapter 17의 `OverlapCapsuleNonAlloc`과 Chapter 21의 `OverlapSphereNonAlloc`이 미리 만든 배열을 쓴 것이 이 칸을 0으로 두기 위해서였습니다.

> 위쪽 툴바의 **Deep Profile**을 켜면 모든 함수의 시간이 보이지만, 재는 일 자체가 무거워 게임이 몇 배 느려집니다. 평소에는 끄고, 어느 스크립트인지까지 좁힌 뒤에만 잠깐 켭니다.

### 24-4 그리는 명령 줄이기: SRP Batcher

CPU가 GPU에게 물체 하나를 그리라고 할 때마다 "이 셰이더로, 이 머티리얼 값으로, 이 메시를" 하고 설정을 넘깁니다. 물체가 수백 개면 이 설정 넘기기가 CPU 시간을 크게 잡아먹습니다.

URP에는 **SRP Batcher**가 기본으로 켜져 있습니다. 같은 셰이더를 쓰는 물체끼리는 머티리얼 값을 GPU에 미리 올려 두고, 셰이더 설정을 한 번만 바꾼 채 이어서 그립니다. 그래서 머티리얼이 서로 달라도 **셰이더만 같으면** 싸게 그려집니다.

1. Chapter 14에서 찾은 URP 설정 에셋을 선택한다.
2. Inspector 오른쪽 위의 점 세 개 메뉴에서 **Show All Advanced Properties**를 켠다.
3. **Rendering** 아래 **SRP Batcher**가 켜져 있는지 확인한다.

이 게임의 물체는 대부분 Chapter 02부터 쓴 **URP/Lit** 셰이더라서 따로 할 일이 거의 없습니다. 다만 에셋 묶음 바깥에서 가져온 모델이 다른 셰이더를 쓰고 있으면 그 물체만 묶음에서 빠집니다. 가능하면 URP/Lit으로 바꿉니다.

**Window > Analysis > Frame Debugger**를 열고 **Enable**을 누르면 한 프레임을 그리는 순서가 목록으로 나옵니다. `SRP Batch`라고 적힌 묶음 안에 물체가 여러 개 들어 있으면 잘 묶인 것입니다.

![Frame Debugger: 1 Enable 버튼(켜면 Disable로 바뀜), 2 왼쪽 그리기 순서 목록의 SRP Batch 항목, 3 오른쪽에 보이는 묶음 안 물체 수, 4 묶이지 않은 이유 문구](./img/24-frame-debugger.png)

### 24-5 움직이지 않는 물체 묶기: Static 배칭

Chapter 14에서 움직이지 않는 물체에 **Static**을 켰습니다. 그 목록에 있는 **Batching Static**이 이 절의 기능입니다. **Contribute GI**만 켰다면 이 항목도 켭니다. 같은 머티리얼을 쓰는 Static 물체들을 빌드할 때 **큰 메시 하나로 합쳐** 두면, 물체마다 메시와 머티리얼을 다시 정하지 않고 이어서 그릴 수 있습니다. 화면에 보이는 물체만 골라 그리므로 Stats의 Draw Calls는 별로 줄지 않을 수 있습니다. 줄어드는 것은 명령과 명령 사이의 준비입니다.

| | SRP Batcher | Static 배칭 |
|---|---|---|
| 줄이는 것 | 셰이더 설정 바꾸기 | 물체마다 메시와 머티리얼을 다시 정하기 |
| 조건 | 같은 셰이더 | 같은 머티리얼, 움직이지 않음 |
| 대가 | 거의 없음 | 합친 메시만큼 메모리와 빌드 크기가 는다 |

**Edit > Project Settings > Player**의 **Other Settings**에서 **Static Batching**을 켭니다. Universal 3D 템플릿은 이 칸이 꺼진 채로 시작합니다. 바위, 기둥, 사원 벽, 계단처럼 같은 머티리얼을 쓰는 물체가 많은 사원 안에서 효과가 큽니다.

Static을 켠 물체는 실행 중에 옮겨도 움직이지 않습니다. Chapter 16의 굴러가는 통처럼 움직일 물체는 Static을 끕니다.

### 24-6 멀리 있는 것은 덜 자세하게: LOD Group

가까이 있는 바위는 삼각형 2,000개로 그려야 울퉁불퉁해 보이지만, 50미터 밖의 바위는 화면에서 손톱만 해서 200개로 그려도 차이를 모릅니다. **LOD**(Level of Detail)는 거리에 따라 덜 자세한 메시로 바꿔 그리는 기능입니다.

LOD를 쓰는 에셋에는 `Rock_LOD0`, `Rock_LOD1`처럼 자세함이 다른 메시가 함께 들어 있습니다. 숫자가 클수록 덜 자세합니다. `LanternAssets`의 모델은 처음부터 삼각형이 적은 로우폴리라서 덜 자세한 메시가 따로 없습니다. 그래서 이 게임에서는 **LOD 0**과 **Culled** 두 단계만 써서, 화면에서 아주 작아진 물체를 아예 그리지 않게 합니다.

1. 씬에 놓은 큰 바위(`Quaternius_StylizedNatureMegaKit`의 `Rock_Medium_1`)를 선택하고 **Add Component > LOD Group**을 붙인다.
2. Inspector의 띠에서 **LOD 0** 칸을 누르고 **Add**로 바위의 Mesh Renderer를 넣는다.
3. **LOD 1**, **LOD 2** 칸은 우클릭해 **Delete**로 지운다.
4. LOD 0과 **Culled** 사이의 경계를 끌어 5%에 둔다.

![LOD Group: 1 LOD 0, LOD 1, Culled로 나뉜 색 띠, 2 경계의 퍼센트, 3 각 칸에 들어간 메시의 삼각형 수, 4 Scene 뷰에 표시된 지금 단계](./img/24-lod-group.png)

위 그림은 칸이 나뉘는 모습을 보이려고 LOD 1 칸에 다른 바위를 넣은 것이라, LOD 1의 삼각형이 오히려 더 많습니다. 덜 자세한 메시가 있는 에셋이라면 LOD 1 칸에 삼각형이 더 적은 메시의 Renderer를 넣습니다.

퍼센트는 거리가 아니라 **물체가 화면 높이에서 차지하는 비율**입니다. 그림의 띠는 40%보다 작아질 때 LOD 1로 바뀌고, 8%보다 작아지면 아예 그리지 않는다(Culled)는 뜻입니다. 그래서 큰 사원 건물은 멀리서도 늦게 바뀌고, 작은 돌멩이는 금방 사라집니다.

띠 아래의 `Active LOD bias is 2.0`은 `PC` 품질 단계의 **LOD Bias**가 2라는 안내입니다. 물체의 크기를 두 배로 쳐서 비교하므로, 5%에 둔 경계는 실제로 화면 높이의 2.5%에서 바뀝니다. Vertical FOV가 50일 때 크기 2미터인 기둥은 약 86미터에서 사라져 Chapter 15의 안개에 가려집니다. 경계를 10%에 두면 안개가 절반쯤만 가리는 43미터에서 사라져 눈에 띕니다.

바뀌는 순간 모양이 툭 달라져 보이면 **Fade Mode**를 `Cross Fade`로 둡니다. 두 메시가 잠깐 겹치며 부드럽게 바뀝니다.

Terrain에 심은 나무는 LOD Group 대신 Chapter 13의 **Billboard Start**가 같은 일을 합니다.

### 24-7 가려진 것은 그리지 않기: Occlusion Culling

카메라는 처음부터 **화면 밖의 물체를 그리지 않습니다**(Frustum Culling). 하지만 화면 방향에 있어도 사원 벽 **뒤에 가려진** 물체는 그대로 그립니다. 사원 안에서 바깥 숲의 나무와 해골을 모두 그리는 셈입니다.

**Occlusion Culling**은 "어디서 보면 무엇이 가려지는지"를 미리 계산(굽기)해 두었다가 가려진 물체를 건너뜁니다.

1. 사원 벽, 큰 바위, 언덕 같은 **가리는 물체**에 Static 목록의 **Occluder Static**을 켠다.
2. 작은 바위, 등불, 움직이지 않는 장식 같은 **가려지는 물체**에 **Occludee Static**을 켠다. 큰 벽은 둘 다 켠다. Chapter 14에서 **Static** 체크 상자를 켠 물체는 이미 둘 다 켜져 있다. 굴러가는 통은 움직이므로 켜지 않고, Terrain에 심은 나무는 하나씩 고를 수 없으므로 그대로 둔다.
3. **Window > Rendering > Occlusion Culling**을 열고 **Bake** 탭에서 **Bake**를 누른다.
4. Game 뷰와 Scene 뷰를 나란히 두고 실행한 뒤, `Main Camera`를 선택하고 **Visualization** 탭을 연다. 사원 문 앞에서 사원을 보거나 사원 안에서 문 쪽을 보면 가려져 빠진 물체가 Scene 뷰에서 사라져 보인다. `Main Camera`의 위치는 Cinemachine이 정하므로 카메라를 직접 끌지 않고 플레이어를 움직인다.

![Occlusion Culling 창과 굽기 결과: 1 Object, Bake, Visualization 탭, 2 Bake 버튼과 굽기 결과(Occlusion data size), 3 Scene 뷰에 그려진 가림 계산 칸과 카메라 시야, 4 Scene 뷰 오버레이의 Occlusion culling 체크](./img/24-occlusion-culling.png)

| Bake 칸 | 뜻 | 이 게임 |
|---|---|---|
| Smallest Occluder | 이보다 작은 물체는 가리는 물체로 치지 않는다. 작을수록 정확하지만 굽기가 오래 걸리고 데이터가 커진다 | 2 |
| Smallest Hole | 이보다 작은 틈은 막힌 것으로 본다 | 0.25 |

Smallest Occluder의 기본값은 5입니다. 사원 벽은 너비 2미터짜리를 두 줄로 쌓은 것이라 5보다 작으므로 2로 낮춥니다. 완성본의 사원 문 앞에서 사원을 볼 때 그리는 물체는 85개인데, 5로 구우면 그대로 85개이고 2로 구우면 35개로 줄어듭니다.

카메라 Inspector의 **Occlusion Culling** 체크가 켜져 있어야 동작합니다(기본값). 굽기는 Static 물체만 다룹니다. 움직이는 해골은 Occludee Static을 켤 수 없지만, 대신 Skinned Mesh Renderer(Chapter 09)의 **Dynamic Occlusion**이 켜져 있으면 구워 둔 벽 뒤에서 함께 빠집니다.

효과는 큰 벽이 화면을 막고 그 뒤에 물체가 많을 때 큽니다. 사원 문 앞에서 사원을 볼 때와 사원 안에서 문 쪽을 볼 때 Stats의 Triangles를 굽기 전과 비교해 봅니다. 가릴 것이 적은 숲이나, 벽 너머에 아무것도 없는 쪽을 볼 때는 거의 줄지 않습니다.

### 24-8 거리 줄이기: 카메라, 그림자, Terrain

Chapter 15의 안개(Exponential Squared, Density 0.02)는 40미터쯤에서 절반이 가려지고, 80미터면 90% 넘게 가려져 100미터 밖은 거의 보이지 않습니다. **보이지 않는 곳은 그릴 필요가 없습니다.** 여러 곳의 "그리는 거리"를 안개에 맞춰 줄입니다.

| 어디 | 칸 | 처음 값 | 바꾼 값 |
|---|---|---|---|
| `CM PlayerCamera`의 Cinemachine Camera | Lens > Far Clip Plane | 1000 | 150 |
| Terrain Settings | Tree Distance | 5000 | 120 |
| Terrain Settings | Billboard Start | 50 | 40 |
| Terrain Settings | Detail Distance | 80 | 60 |
| Terrain Settings | Pixel Error | 5 | 8 |
| URP 설정 에셋 | Shadows > Max Distance | 50 | 50 (Chapter 14에서 이미 줄임) |

Cinemachine을 쓰므로 Far 값은 `Main Camera`가 아니라 Chapter 06에서 만든 `CM PlayerCamera`의 **Lens > Far Clip Plane**에서 바꿉니다. `Main Camera`에서 바꾸면 Cinemachine이 다시 덮어씁니다.

**Pixel Error**는 Terrain을 얼마나 거칠게 그려도 되는지입니다. 값이 클수록 멀리 있는 땅을 삼각형을 덜 써서 그립니다. 너무 크면 가까운 언덕의 모서리가 출렁거리므로 10을 넘기지 않습니다.

Terrain Settings에서 **Draw Instanced**도 켭니다. 기본값은 꺼짐입니다. Terrain의 땅은 여러 조각으로 나뉘어 그려지는데, 이 칸을 켜면 땅 조각 여러 개를 한 번의 명령으로 그려 Draw Calls가 줄어듭니다.

### 24-9 품질 단계

**Edit > Project Settings > Quality**에는 품질 단계(Quality Level)가 있습니다. Universal 3D 템플릿에는 `PC`와 `Mobile` 두 단계가 있고, 각 단계가 서로 다른 URP 설정 에셋(`PC_RPAsset`, `Mobile_RPAsset`)을 씁니다.

![Quality 설정: 1 PC와 Mobile 품질 단계 표, 2 Windows 열의 기본 단계 초록 체크, 3 Render Pipeline Asset 칸, 4 VSync Count](./img/24-quality.png)

Windows 빌드는 `PC` 단계를 씁니다. URP 설정 에셋에서 성능에 크게 듣는 칸은 아래와 같습니다.

| 칸 | 낮추면 | 이 게임 |
|---|---|---|
| Quality > Render Scale | 화면을 작게 그린 뒤 늘린다. GPU가 크게 가벼워지지만 흐려진다 | 1 |
| Quality > Anti Aliasing (MSAA) | 가장자리 계단이 보인다 | Disabled (템플릿 기본값) |
| Shadows > Cascade Count | 먼 그림자가 흐려진다 | 4 (템플릿 기본값) |
| Shadows > Soft Shadows | 그림자 가장자리가 딱딱하다 | 켬 |
| Post-processing > Grading Mode | High Dynamic Range보다 Low Dynamic Range가 가볍다 | Low Dynamic Range (템플릿 기본값) |

사양이 낮은 컴퓨터에서 실행할 일이 많다면, 2D 과정 Chapter 33의 설정 화면에 "그래픽 품질" 드롭다운을 더하고 `QualitySettings.SetQualityLevel(번호)`로 단계를 바꾸게 할 수 있습니다.

**VSync Count**를 `Every V Blank`로 두면 모니터 주사율(보통 60Hz)에 맞춰 그 이상 그리지 않습니다. 화면이 찢어지는 것을 막고, 필요 없이 수백 장씩 그리느라 노트북이 뜨거워지는 것도 막습니다.

### 24-10 빌드에서 프레임 수 보기

에디터의 Stats는 빌드에 없으므로, 빌드에서 프레임 수를 확인할 작은 표시를 만듭니다. `HUD` 오른쪽 위에 TextMeshPro 글자 `FpsText`를 두고 아래 스크립트를 붙입니다. Inspector의 **Label** 칸에는 `FpsText` 자신을 끌어다 놓습니다.

```csharp
using TMPro;
using UnityEngine;

namespace Lantern.UI
{
    /// <summary>화면 구석에 초당 프레임 수와 한 프레임 시간을 표시한다.</summary>
    public sealed class FrameRateDisplay : MonoBehaviour
    {
        [SerializeField] TMP_Text label;
        [SerializeField] float refreshInterval = 0.5f;

        int frames;
        float elapsed;

        void Update()
        {
            frames++;
            elapsed += Time.unscaledDeltaTime;
            if (elapsed < refreshInterval)
                return;

            float fps = frames / elapsed;
            label.SetText("{0:0} FPS ({1:0.0} ms)", fps, 1000f / fps);
            frames = 0;
            elapsed = 0f;
        }
    }
}
```

#### 코드 해석

- `Time.unscaledDeltaTime`: 일시정지나 히트스톱으로 `Time.timeScale`이 0이어도 실제로 흐른 시간입니다. 프레임 수는 실제 시간으로 재야 합니다.
- `elapsed < refreshInterval`: 매 프레임 숫자를 바꾸면 너무 빨리 흔들려 읽을 수 없습니다. 0.5초 동안 그린 장수를 모아 평균을 냅니다.
- `label.SetText("{0:0} FPS ...", fps, ...)`: `label.text = fps + " FPS"`처럼 문자열을 이어 붙이면 바꿀 때마다 새 문자열이 만들어져 24-3의 GC Alloc이 생깁니다. TextMeshPro의 `SetText`는 숫자를 받아 메모리를 새로 만들지 않고 글자를 채웁니다.
- `1000f / fps`: 1초는 1000ms이므로 한 장에 든 시간이 됩니다. 60 FPS면 16.7ms입니다.

이 표시는 개발 중에만 켜 두고, 포트폴리오용 빌드에서는 `FpsText`를 꺼 둡니다.

### 24-11 Windows 빌드

빌드 과정은 2D 과정 Chapter 35와 같습니다. 다른 곳만 정리합니다.

| 칸 | 값 |
|---|---|
| Player Settings > Product Name | Lantern |
| Player Settings > Version | 1.0 |
| Build Profiles > Scene List | `Stage01`만 체크. `Sandbox`는 넣지 않는다 |
| 빌드 폴더 | 프로젝트 폴더 안 `Builds/Windows` |

Chapter 30에서 타이틀 씬을 만들면 그 씬을 0번으로 둡니다.

3D 게임은 빌드에 시간이 훨씬 오래 걸립니다. 처음 빌드할 때 URP가 쓰는 셰이더를 모두 만들어 넣느라(**셰이더 컴파일**) 몇 분에서 수십 분이 걸릴 수 있습니다. 두 번째부터는 바뀐 것만 다시 만들어 빨라집니다. 완성본의 빌드 폴더는 약 600MB로, 2D 과정보다 다섯 배쯤 큽니다. 대부분 Terrain, 라이트맵, 텍스처입니다.

빌드한 뒤에는 2D 과정 Chapter 35-4처럼 처음부터 끝까지 해 보며 점검합니다. 3D에서 더 볼 것은 아래와 같습니다.

- 카메라를 돌리는 동안 마우스 커서가 숨어 있다 (Chapter 06). Chapter 30에서 일시정지 메뉴를 만들기 전까지는 빌드에서 `Esc`를 눌러도 커서가 나오지 않으므로, 끌 때는 `Alt + F4`를 쓴다.
- 사원 안에서 밖을 보아도 멀리 숲이 툭 끊겨 보이지 않는다 (24-8).
- 빛을 구운 그림자와 등불 빛이 에디터와 같게 보인다 (Chapter 14).
- 골렘의 공격 예고 원이 보이고, 해골이 길을 따라 쫓아온다 (Chapter 19~21).
- 숲 한가운데, 사원 안, 골렘 전투에서 `FpsText`가 60 근처를 유지한다.

빌드에서만 느리면 **Development Build**와 **Autoconnect Profiler**를 켜고 다시 빌드합니다. 빌드를 실행하면 에디터의 Profiler가 빌드에 붙어, 에디터 창 시간이 섞이지 않은 진짜 숫자를 보여 줍니다.

### 24-12 포트폴리오 정리

README에 들어갈 항목은 2D 과정 Chapter 35-7과 같습니다. 3D 게임에서는 **"내가 만든 것"** 칸에 이 과정에서 고민한 것을 적습니다.

| 주제 | 적을 내용의 예 |
|---|---|
| 몸과 머리 나누기 | Character Controller(몸)와 상태 머신(머리)을 나눠, 상태가 늘어도 이동 코드는 한 곳에 있게 한 이유 (Chapter 05, 12) |
| 카메라 기준 이동 | 입력을 카메라 방향으로 돌려 3인칭 조작을 만든 방법 (Chapter 07) |
| 루트 모션 | 구르기와 공격만 루트 모션을 쓰고 걷기는 코드로 움직인 이유 (Chapter 11) |
| 공격 판정 | 칼끝과 칼밑 사이를 캡슐로 검사하고 한 번 휘두를 때 한 번만 맞게 한 방법 (Chapter 17) |
| 적 AI와 보스 | 시야 검사 순서, NavMesh 에이전트 종류, 페이즈와 공격 예고 (Chapter 20, 21) |
| 성능 | 24-2에서 적은 처음 숫자와 이 장을 마친 뒤의 숫자를 표로 비교 |

마지막 "성능" 칸처럼 **고치기 전과 후의 숫자**가 있으면, 면접관은 내가 감으로 고치지 않았다는 것을 바로 알 수 있습니다.

`LanternAssets`는 CC0라서 저장소에 그대로 올려도 되지만, Terrain과 라이트맵까지 합치면 저장소가 매우 커집니다. 2D 과정 Chapter 35-3처럼 `.gitignore`에 `/[Bb]uilds/`가 있는지 확인하고, 빌드 압축 파일은 저장소의 Releases에 올립니다.

### 24-13 따라하기 — 가볍게 만들어 내보내기

1. 숲 한가운데, 사원 안, 보스방에서 Stats의 FPS, Draw Calls, Set Pass Calls, Triangles를 적는다.
2. Profiler로 가장 오래 걸린 항목을 찾고, CPU와 GPU 가운데 어느 쪽이 느린지 적는다. GC Alloc이 매 프레임 생기는 스크립트가 있으면 고친다.
3. URP 설정 에셋에서 SRP Batcher가 켜져 있는지 확인하고, Player Settings에서 Static Batching을 켠다.
4. 씬의 큰 바위(`Rock_Medium_1`, `Rock_Medium_2`)와 기둥(`pillar`)에 LOD Group을 붙이고 LOD 0과 Culled로 나눈 뒤 경계를 5%에 둔다.
5. 사원 벽과 큰 바위에 Occluder Static을 켜고, Smallest Occluder를 2로 낮춰 Occlusion Culling을 굽는다.
6. 24-8의 표대로 카메라, Terrain 거리를 줄이고 Draw Instanced를 켠 뒤, 안개 너머에서 물체가 툭 사라지지 않는지 확인한다.
7. `FpsText`에 `FrameRateDisplay`를 붙여 **Label** 칸을 연결하고, Windows로 빌드해 24-11의 점검 목록을 확인한다.
8. 1번과 같은 자리에서 다시 재서 README의 성능 표를 채운다.

## 연습문제

### 1. GPU 대기와 Update

Profiler에서 `Gfx.WaitForPresentOnGfxThread`가 한 프레임의 대부분을 차지할 때, 스크립트의 `Update`를 고치는 것이 왜 도움이 안 되는지 쓰고, 대신 줄여 볼 것을 두 가지 쓰세요.

<details><summary>정답</summary>

CPU는 이미 일을 끝내고 GPU를 기다리는 중이라 CPU 일을 줄여도 기다리는 시간만 늘어납니다. URP 설정 에셋의 Render Scale을 낮추거나, 그림자 Max Distance나 Cascade Count를 줄이거나, 무거운 포스트 프로세싱 효과(Bloom, Depth of Field 등)를 끕니다.

</details>

### 2. 카메라 Far와 안개 Density

카메라 Far를 150으로 줄였는데 안개의 Density를 0.005로 바꾸면 어떤 일이 생기는지 쓰세요.

- 조건: Exponential Squared 안개는 Density가 작을수록 먼 곳까지 맑게 보인다

<details><summary>정답</summary>

안개가 옅어져 150미터 너머까지 보이는데 카메라는 150미터 밖을 그리지 않으므로, 먼 숲과 언덕이 선을 그은 듯 잘려 하늘이 드러납니다. Far와 Tree Distance를 함께 늘리거나 Density를 되돌립니다.

</details>

### 3. 굴러가는 통과 Batching Static

Chapter 16의 굴러가는 통에 Batching Static을 켜 두면 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

빌드할 때 다른 물체와 한 메시로 합쳐져서, Rigidbody가 통을 굴려도 통의 모습은 제자리에 그대로 보입니다. 움직일 물체는 Static을 끕니다.

</details>

### 4. deltaTime과 일시정지

`FrameRateDisplay`에서 `Time.unscaledDeltaTime` 대신 `Time.deltaTime`을 쓰면 일시정지 중에 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

일시정지 중에는 `Time.deltaTime`이 0이라 `elapsed`가 늘지 않아 숫자가 더는 바뀌지 않고, 일시정지 동안 그린 장수만 `frames`에 쌓입니다. 다시 시작하면 쌓인 장수를 짧은 시간으로 나눠 실제보다 매우 큰 FPS가 한 번 찍힙니다.

</details>

---

[<< 이전 문서](./23-3d-sound-mixer.md) / [다음 문서 >>](./25-urp-rendering-overview.md)

[상위 문서로 돌아가기](./README.md)

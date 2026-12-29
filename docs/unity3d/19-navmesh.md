# Chapter 19 NavMesh로 길 찾기

## 학습 목표

- 3D 적이 길을 찾으려면 왜 NavMesh가 필요한지 설명할 수 있다.
- AI Navigation 패키지의 NavMesh Surface로 걸을 수 있는 땅을 굽고, 에이전트 크기를 캐릭터에 맞출 수 있다.
- NavMesh Agent와 `SetDestination`으로 적이 장애물을 돌아 목표까지 걸어가게 만들 수 있다.
- NavMesh Obstacle과 NavMesh Link로 움직이는 장애물과 뛰어내릴 수 있는 길을 만들 수 있다.

## 본문

### 19-1 3D에서 쫓아가기는 왜 어려운가

2D 과정 Chapter 22의 해골은 기사가 있는 쪽으로 좌우만 정하면 쫓아갈 수 있었습니다. 3D에서 "플레이어 쪽으로 곧장" 걸으면 사이에 바위가 있을 때 바위에 막혀 제자리걸음을 합니다. 사원 기둥 뒤에 숨으면 영영 못 찾아옵니다. 적은 **돌아가는 길**을 스스로 찾아야 합니다.

길을 찾으려면 먼저 "어디가 걸을 수 있는 땅인가"를 알아야 합니다. Unity는 씬의 땅과 장애물을 보고 걸을 수 있는 곳을 납작한 면으로 덮어 저장해 둡니다. 이 면을 **NavMesh**(내비게이션 메시)라고 합니다. 적은 이 면 위에서만 움직이고, 면 위의 두 점 사이 가장 짧은 길을 찾아 걷습니다. 자동차 내비게이션이 도로 지도 위에서 길을 찾는 것과 같습니다.

| 이름 | 하는 일 |
|---|---|
| NavMesh Surface | 씬을 보고 NavMesh를 **굽는다**. 굽기는 게임을 만들 때 미리 한다 |
| NavMesh Agent | NavMesh 위를 걸어 다니는 캐릭터. 목적지를 주면 길을 찾아 걷는다 |
| NavMesh Obstacle | 움직이는 장애물. 실행 중에 NavMesh에 구멍을 낸다 |
| NavMesh Link | 떨어진 두 NavMesh를 잇는다. 뛰어내리기, 건너뛰기 |

### 19-2 패키지 설치와 적 준비

1. **Window > Package Management > Package Manager**의 Unity Registry에서 **AI Navigation**을 설치한다.
2. `KayKit_Skeletons/KayKit_Skeletons_1.1_FREE/characters/fbx/Skeleton_Warrior.fbx`를 Chapter 09처럼 Humanoid로 바꾼다. 아바타는 `Create From This Model`로 만든다.
3. 빈 오브젝트 `SkeletonWarrior`를 만들고 모델을 자식 `Visual`로 넣는다. 루트 Layer를 `Enemy`로 둔다.
4. 루트에 `Capsule Collider`를 붙이고 Center (0, 0.9, 0), Radius 0.35, Height 1.8로 둔다. 플레이어의 칼에 맞을 몸이다.
5. `_Lantern/Animations`에 `EnemyAnimator`를 만들고, Chapter 10처럼 `Speed` 파라미터로 `Idle_A`, `Walking_A`, `Running_A`를 섞는 `Locomotion` 블렌드 트리를 기본 상태로 둔다. `Visual`의 Animator Controller에 넣고 Apply Root Motion은 끈다.

해골도 Humanoid라서 모험가용으로 가져온 걷기, 달리기 동작을 그대로 씁니다. Chapter 09의 리타기팅 덕분입니다. 다만 `Walking_A`, `Running_A`에는 Chapter 11에서 `Footstep` 이벤트를 달아 두었는데, 해골에는 아직 이벤트를 받을 스크립트가 없습니다. 해골이 걸을 때 Console에 `AnimationEvent 'AnimEvent' on animation 'Walking_A' has no receiver! Are you missing a component?` 같은 메시지가 나오면 무시합니다. `AnimEvent` 함수를 가진 스크립트가 `Visual`에 없다는 뜻입니다. 받는 스크립트는 Chapter 20에서 붙입니다.

### 19-3 NavMesh 굽기

1. Hierarchy에 빈 오브젝트 `NavMesh`를 만들고 **Add Component**로 `NavMesh Surface`를 붙인다.
2. **Agent Type**은 `Humanoid`로 둔다.
3. **Object Collection**의 **Collect Objects**를 `All Game Objects`로, **Use Geometry**를 `Physics Colliders`로 둔다.
4. **Include Layers**에서 `Ground`와 `Default`만 남기고 나머지는 끈다.
5. `TempleGate`에 `NavMesh Modifier`를 붙이고 **Mode**를 `Remove Object`로 둔다.
6. 씬의 바위와 기둥에 콜라이더가 없으면 `Mesh Collider`(Convex 끔)를 붙인 뒤 **Bake**를 누른다.

![NavMesh Surface와 굽기 결과: 1 Agent Type Humanoid, 2 Use Geometry Physics Colliders, 3 Include Layers의 Ground와 Default, 4 Bake 버튼, 5 Scene 뷰에서 땅을 덮은 파란 NavMesh](./img/19-navmesh-bake.png)

굽기가 끝나면 Scene 뷰의 땅이 파랗게 덮입니다. 바위, 기둥 둘레와 가파른 언덕은 비어 있습니다. Use Geometry를 `Physics Colliders`로 두었으므로 **콜라이더가 없는 모델은 구멍을 내지 못합니다.** `LanternAssets`의 바위와 기둥 모델에는 콜라이더가 없어서 6단계에서 `Mesh Collider`를 붙였습니다. 움직이지 않는 배경이므로 Chapter 16처럼 Convex는 끕니다. 지형에 심은 나무도 나무 모델에 콜라이더를 붙인 프리팹을 써야 구멍이 납니다. 파란 곳이 적이 걸을 수 있는 땅입니다. 보이지 않으면 Scene 뷰의 오버레이 메뉴에서 **AI Navigation**을 켜고, 그 창에서 **Show NavMesh**를 켭니다.

| 칸 | 뜻 |
|---|---|
| Collect Objects | 어떤 오브젝트를 보고 구울지. `All Game Objects`는 씬 전체, `Volume`은 정한 상자 안, `Current Object Hierarchy`는 이 오브젝트의 자식만 |
| Use Geometry | 그림(Render Meshes)을 볼지 콜라이더(Physics Colliders)를 볼지. 부딪히는 모양대로 굽는 편이 실제로 걸을 수 있는 곳과 맞는다 |
| Include Layers | 이 레이어의 물체만 본다 |

`Player`, `Enemy`, `Prop` 레이어를 뺀 이유는 굽는 순간 그 자리에 있던 캐릭터나 상자가 영구적인 구멍으로 남기 때문입니다. Chapter 16의 `TempleGate`는 `Default` 레이어라서 그대로 구우면 문 자리에 구멍이 남고, 발판을 밟아 문을 열어도 해골이 드나들지 못합니다. `NavMesh Modifier`의 `Remove Object`는 그 오브젝트 하나만 굽기에서 뺍니다. 움직이거나 사라지는 것은 19-6의 NavMesh Obstacle로 처리합니다.

### 19-4 에이전트 크기 맞추기

NavMesh는 **에이전트의 크기**를 생각해서 굽습니다. 벽에서 에이전트 반지름만큼 떨어진 곳까지만 덮어야 캐릭터 몸이 벽에 파묻히지 않기 때문입니다. 그래서 바위 둘레 빈 곳이 실제 바위보다 조금 큽니다.

**Window > AI > Navigation**을 열면 **Agents** 탭에 에이전트 종류별 크기가 있습니다. `Humanoid`를 해골에 맞춥니다.

| 칸 | 뜻 | 값 |
|---|---|---|
| Radius | 에이전트 반지름. 이만큼 벽에서 떨어져 굽는다 | 0.35 |
| Height | 키. 이보다 낮은 천장 밑은 지나가지 못한다 | 1.8 |
| Step Height | 이보다 낮은 턱은 올라선다 | 0.3 |
| Max Slope | 이보다 가파른 경사는 오르지 못한다 | 45 |

Radius는 해골 몸에 붙인 Capsule Collider(0.35)에 맞추고, 나머지는 Chapter 05의 Character Controller 값과 같게 맞췄습니다. 플레이어가 지나갈 수 있는 곳은 적도 지나가고, 플레이어가 못 오르는 언덕은 적도 못 오르게 하려는 것입니다. 값을 바꾼 뒤에는 NavMesh Surface의 **Bake**를 다시 누릅니다.

### 19-5 NavMesh Agent로 걷기

`SkeletonWarrior`를 사원 앞마당의 평평한 땅, 파란 NavMesh 위에 발이 닿게 놓습니다. NavMesh에서 멀리 떨어져 있으면 에이전트가 길을 찾지 못하고 Console에 오류가 나옵니다.

루트에 `NavMesh Agent`를 붙입니다. Agent Type은 `Humanoid`, **Speed**는 3.5, **Angular Speed**는 360, **Acceleration**은 12, **Stopping Distance**는 1.5로 둡니다. **Obstacle Avoidance**의 **Radius**는 0.35, **Height**는 1.8로 둡니다. Agents 탭의 크기는 NavMesh를 구울 때 쓰고, 여기 적는 크기는 실행 중에 다른 에이전트를 비켜 갈 때 쓰므로 따로 맞춥니다.

| 칸 | 뜻 |
|---|---|
| Speed | 최고 속도(초당 미터) |
| Angular Speed | 1초에 몸을 돌리는 최대 각도 |
| Acceleration | 1초에 속도가 늘 수 있는 양 |
| Stopping Distance | 목적지에서 이만큼 남으면 멈춘다. 플레이어에게 딱 붙지 않고 공격 거리에서 서게 할 때 쓴다 |
| Auto Braking | 목적지 가까이에서 속도를 줄인다 |
| Obstacle Avoidance | 다른 에이전트를 피하는 둘레 크기와 정확도 |

이제 플레이어를 쫓아오게 해 봅니다. `Scripts/Enemies`에 시험용 `ChaseTester`를 만들어 해골에 붙입니다.

```csharp
using UnityEngine;
using UnityEngine.AI;

namespace Lantern.Enemies
{
    /// <summary>Chapter 19 확인용. 목표를 계속 쫓아가고 속도를 Animator로 넘긴다.</summary>
    [RequireComponent(typeof(NavMeshAgent))]
    public sealed class ChaseTester : MonoBehaviour
    {
        [SerializeField] Transform target;
        [SerializeField] Animator animator;
        [SerializeField] float repathInterval = 0.25f;

        NavMeshAgent agent;
        float nextRepathTime;

        void Awake() => agent = GetComponent<NavMeshAgent>();

        void Update()
        {
            if (Time.time >= nextRepathTime)
            {
                agent.SetDestination(target.position);
                nextRepathTime = Time.time + repathInterval;
            }

            animator.SetFloat("Speed", agent.velocity.magnitude, 0.1f, Time.deltaTime);
        }
    }
}
```

#### 코드 해석

- `using UnityEngine.AI;`: `NavMeshAgent`가 들어 있는 이름 공간입니다.
- `agent.SetDestination(위치)`: 그 위치까지 가는 길을 찾아 걷기 시작합니다. 길 찾기에는 계산이 들어가므로 매 프레임 부르지 않고 0.25초마다 부릅니다. 플레이어가 0.25초 동안 움직이는 거리는 1미터 남짓이라 쫓아가는 데 문제가 없습니다.
- `agent.velocity`: 에이전트가 지금 움직이는 속도입니다. 길이를 블렌드 트리의 `Speed`로 넘기면 Chapter 10처럼 걷기와 달리기가 속도에 맞게 섞입니다.
- 에이전트는 루트의 위치와 회전을 **직접** 바꿉니다. 그래서 해골에는 Character Controller를 붙이지 않습니다. 둘 다 위치를 바꾸려 하면 서로 싸웁니다.

**Target**에 `Player`, **Animator**에 해골의 `Visual`을 넣고 실행합니다. 모험가가 바위 뒤로 돌아가면 해골이 바위를 돌아서 쫓아오고, 1.5미터 앞에서 멈춥니다.

실행 중에 해골을 선택하고 Scene 뷰의 **AI Navigation** 창에서 **Show Path Polygons**를 켜면, 지금 찾은 길이 지나는 NavMesh 조각이 더 진한 색으로 보입니다.

![해골이 바위를 돌아 쫓아오는 모습: 1 바위를 돌아가는 길을 따라 그려 넣은 노란 선, 2 모험가, 3 Stopping Distance만큼 떨어진 자리에 선 해골](./img/19-agent-path.png)

### 19-6 NavMesh Obstacle

Chapter 16의 밀 수 있는 상자는 NavMesh를 구울 때 빼 두었습니다. 그래서 해골은 상자가 없는 것처럼 길을 찾다가 상자에 부딪혀 밀고 지나가 버립니다. 상자에 **NavMesh Obstacle**을 붙이면 실행 중에 NavMesh에 구멍을 내 에이전트가 피해 갑니다.

1. 상자에 `NavMesh Obstacle`을 붙인다. **Shape**를 `Box`로 두고, Scene 뷰에서 **Center**와 **Size**가 상자를 감싸는지 확인한다.
2. **Carve**를 켠다.
3. **Carve Only Stationary**를 켠다.
4. `TempleGate`에도 `NavMesh Obstacle`을 붙이고 똑같이 설정한다.

| 칸 | 뜻 |
|---|---|
| Carve | 켜면 NavMesh에 실제로 구멍을 내서 길 찾기가 피해 간다. 끄면 가까이 온 에이전트가 비켜 가기만 한다 |
| Carve Only Stationary | 멈춰 있을 때만 구멍을 낸다. 밀려서 움직이는 동안 매 프레임 구멍을 다시 내는 계산을 아낀다 |

실행 중 Scene 뷰를 보면 상자 둘레에 구멍이 생기고, 상자를 밀어 옮기면 멈춘 자리로 구멍이 따라갑니다. 문은 닫혀 있는 동안 구멍을 내서 해골이 뚫고 지나가지 못하게 하고, 발판을 밟아 문이 꺼지면 구멍도 함께 사라져 사원 안으로 길이 이어집니다.

### 19-7 NavMesh Link로 뛰어내리기

사원 앞마당의 단 위까지 쫓아온 해골 앞에서 모험가가 단 아래로 뛰어내리면, 해골은 뒤돌아 계단으로 돌아서 내려옵니다. 단 끝과 바로 아래 땅은 NavMesh가 끊겨 있어서 곧장 "내려가는 길"이 없기 때문입니다. 이렇게 짧은 높이는 뛰어내리는 편이 자연스럽습니다.

1. 빈 오브젝트를 단 끝에 두고 `NavMesh Link`를 붙인다.
2. **Start Point**를 단 위 가장자리에, **End Point**를 단 아래 땅에 오도록 맞춘다. Scene 뷰의 두 원을 끌어도 된다.
3. **Width**를 단 끝의 폭만큼 넓힌다. 이 폭 어디서든 뛰어내릴 수 있다.
4. **Bidirectional**을 끈다. 아래에서 위로 뛰어오르지는 못하게 한다.

![NavMesh Link: 1 단 위의 Start Point, 2 땅 위의 End Point, 3 Width만큼 넓은 띠, 4 꺼진 Bidirectional](./img/19-navmesh-link.png)

다시 실행하면 해골이 단 끝에서 뛰어내려 쫓아옵니다. 에이전트는 링크를 지날 때 시작점에서 끝점까지 곧게 미끄러지듯 이동합니다. 뛰어내리는 애니메이션은 따로 틀지 않으므로, 걷던 동작 그대로 내려옵니다.

### 19-8 길에 비용 주기

사원으로 가는 길에 진흙 웅덩이를 하나 만들어 봅니다. 해골이 웅덩이를 첨벙첨벙 가로지르기보다 돌아가게 하고 싶다면 **영역**(Area)과 **비용**(Cost)을 씁니다. NavMesh의 각 부분에 영역 이름표를 붙이고, 영역마다 지나가기 힘든 정도를 숫자로 정합니다. 길 찾기는 거리에 비용을 곱해 가장 싼 길을 고릅니다.

1. **Window > AI > Navigation**의 **Areas** 탭에서 빈 칸에 `Mud`를 만들고 **Cost**를 5로 둔다.
2. 숲길에서 평평한 곳을 골라 빈 오브젝트 `MudArea`를 만들고, 자식으로 Cylinder `Puddle`을 Scale (2.8, 0.01, 3.8), Position (0, 0.02, 0)으로 둔다. 어두운 갈색 머티리얼 `M_Mud`를 만들어 입히고 콜라이더는 지운다. 콜라이더가 없어야 굽기에서 장애물로 보이지 않는다.
3. `MudArea`에 `NavMesh Modifier Volume`을 붙이고 **Size**를 (3, 2, 4), **Center**를 (0, 0.5, 0)으로 두어 웅덩이를 덮은 뒤 **Area Type**을 `Mud`로 둔다.
4. NavMesh Surface의 **Bake**를 다시 누른다.

웅덩이를 가로지르는 길이 10미터, 돌아가는 길이 20미터라면 웅덩이 길은 10 × 5 = 50이라 돌아가는 길을 고릅니다. 다른 길이 없으면 웅덩이로도 갑니다.

### 19-9 따라하기 — 쫓아오는 해골

1. AI Navigation 패키지를 설치한다.
2. `SkeletonWarrior` 루트와 `Visual`, Capsule Collider, `EnemyAnimator`를 만든다.
3. `NavMesh` 오브젝트에 NavMesh Surface를 붙이고 Include Layers를 `Ground`와 `Default`로 둔다. `TempleGate`에 NavMesh Modifier를 붙여 `Remove Object`로 두고 굽는다.
4. Humanoid 에이전트 크기를 0.35, 1.8, 0.3, 45로 맞추고 다시 굽는다.
5. 해골을 앞마당의 NavMesh 위에 놓고 NavMesh Agent와 `ChaseTester`를 붙여 쫓아오게 한다.
6. 상자와 `TempleGate`에 NavMesh Obstacle을 붙여 Carve를 켜고, 단 끝에 NavMesh Link를 둔다.
7. 숲길에 `MudArea`를 만들어 Area Type을 `Mud`로 두고 다시 굽는다.
8. 실행해 바위, 상자, 단, 문을 이용해 도망가며 해골이 길을 찾아오는지 본다.
9. 확인이 끝나면 `ChaseTester`를 떼고 스크립트도 지운다. 쫓아가기는 Chapter 20의 상태 머신이 맡는다.

## 연습문제

### 1. Enemy 레이어를 넣고 구우면

NavMesh Surface의 Include Layers에 `Enemy`를 넣고 구우면 어떤 문제가 생기는지 쓰세요.

<details><summary>정답</summary>

굽는 순간 해골이 서 있던 자리가 영구적인 구멍으로 남아, 해골이 떠난 뒤에도 그 자리를 아무도 지나가지 못합니다.

</details>

### 2. Agent와 Character Controller 동시 사용

해골에 NavMesh Agent와 Character Controller를 함께 붙이면 안 되는 이유를 쓰세요.

<details><summary>정답</summary>

둘 다 루트의 위치를 바꾸려 해서 서로 덮어쓰고, 떨리거나 벽을 뚫습니다.

</details>

### 3. 해골이 플레이어와 겹칠 때

해골이 플레이어에게 너무 바짝 붙어 서로 겹칩니다. 어느 칸을 어떻게 바꿀지 쓰세요.

<details><summary>정답</summary>

NavMesh Agent의 Stopping Distance를 공격 거리보다 조금 작게 늘립니다. Agents 탭의 Radius는 벽에서 띄워 굽는 여백일 뿐이고, 플레이어는 에이전트가 아니어서 피할 대상도 아니므로 겹침은 Stopping Distance로 막습니다.

</details>

---

[<< 이전 문서](./18-aim-projectile.md) / [다음 문서 >>](./20-enemy-ai.md)

[상위 문서로 돌아가기](./README.md)

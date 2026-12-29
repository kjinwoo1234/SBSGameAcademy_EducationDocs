# Chapter 16 3D 물리와 판정

## 학습 목표

- Rigidbody와 3D 콜라이더로 굴러가고 부딪히는 물체를 만들고, Mesh Collider의 Convex 제약을 설명할 수 있다.
- Character Controller가 Rigidbody를 밀 수 있도록 `OnControllerColliderHit`으로 힘을 줄 수 있다.
- 트리거와 `OnTriggerEnter`로 구역에 들어온 것을 알아챌 수 있다.
- `Physics.Raycast`, `Physics.OverlapSphereNonAlloc`과 레이어 충돌 표로 원하는 것만 골라 판정할 수 있다.

## 본문

### 16-1 2D 물리와 무엇이 같고 다른가

2D 과정 Chapter 07에서 Rigidbody 2D와 Collider 2D를 배웠습니다. 3D 물리도 생각은 같습니다. 무게와 속도는 **Rigidbody**가, 부딪히는 모양은 **Collider**가 맡습니다. 컴포넌트 이름에서 `2D`가 빠지고, 함수 이름에서 `2D`가 빠지며, 값이 `Vector2` 대신 `Vector3`가 됩니다.

| 2D 과정 | 3D 과정 |
|---|---|
| Rigidbody 2D | Rigidbody |
| Box Collider 2D, Circle Collider 2D, Capsule Collider 2D | Box Collider, Sphere Collider, Capsule Collider |
| Polygon Collider 2D | Mesh Collider |
| `Physics2D.Raycast`, `Physics2D.OverlapBox` | `Physics.Raycast`, `Physics.OverlapBox` |
| `OnCollisionEnter2D(Collision2D)` | `OnCollisionEnter(Collision)` |
| `OnTriggerEnter2D(Collider2D)` | `OnTriggerEnter(Collider)` |

3D에서 새로 생각할 것은 두 가지입니다. 물체가 **세 방향으로 굴러간다**는 것과, 모델 모양 그대로의 콜라이더(Mesh Collider)에 제약이 있다는 것입니다.

### 16-2 굴러가는 통

1. 빈 오브젝트 `Barrel`을 만들고, 자식으로 Chapter 03의 `barrel_large` 모델을 넣는다. 모델은 서 있고 기준점이 통 바닥에 있으므로, 자식의 Rotation을 (0, 0, 90)으로 눕히고 Position을 (0.5, 0, 0)으로 두어 통의 가운데를 `Barrel`의 위치에 맞춘다. 이제 통은 `Barrel`의 X축을 따라 누워 있다.
2. `Barrel`에 **Add Component**로 `Capsule Collider`를 붙인다. **Direction**을 `X-Axis`로 바꿔 통이 누운 방향에 맞추고, Radius를 0.45, Height를 1로 둔다.
3. `Barrel`에 `Rigidbody`를 붙인다. **Mass**를 20으로 둔다.
4. `Barrel`을 비탈 위쪽에 놓고, 빨간 화살표인 X축이 비탈을 가로지르도록 Rotation y를 맞춘다. X축이 비탈 아래를 향하면 구르지 않고 미끄러진다.
5. 실행하면 통이 비탈을 굴러 내려온다.

![굴러가는 통: 1 통에 맞춘 누운 캡슐 콜라이더, 2 Rigidbody의 Mass 20, 3 Interpolate, 4 Collision Detection](./img/16-rolling-barrel.png)

새로 붙인 Rigidbody의 Interpolate는 `None`, Collision Detection은 `Discrete`입니다. 그림은 두 칸을 바꿔 둔 모습이고, 통은 기본값으로도 굴러갑니다.

Rigidbody의 칸은 2D 과정과 거의 같고, 3D에서 자주 만지는 것은 아래입니다.

| 칸 | 뜻 |
|---|---|
| Mass | 무게(킬로그램). 무거울수록 부딪혔을 때 덜 밀린다 |
| Linear Damping | 움직임이 저절로 줄어드는 정도. 공기 저항 |
| Angular Damping | 회전이 저절로 줄어드는 정도. 굴러가는 것이 멈추는 빠르기 |
| Interpolate | 2D 과정처럼 화면이 떨리지 않게 사이 위치를 채운다 |
| Collision Detection | 빠른 물체가 얇은 벽을 뚫는 것을 막는다. 화살처럼 빠른 것은 `Continuous` |
| Constraints | 위치나 회전을 축마다 고정한다 |

### 16-3 Mesh Collider와 Convex

사원 기둥처럼 모양이 복잡한 물체에 상자나 캡슐을 씌우면 빈 곳이 생깁니다. **Mesh Collider**는 메시 모양 그대로 콜라이더를 만듭니다. 그런데 큰 제약이 하나 있습니다.

| 상태 | 쓸 수 있는 곳 |
|---|---|
| Convex 끔 | 모양 그대로. 움푹한 곳도 정확하다. **Rigidbody가 있는 움직이는 물체에는 쓸 수 없다** |
| Convex 켬 | 움푹한 곳을 메워 볼록한 모양으로 감싼다. 움직이는 물체에도 쓸 수 있다 |

**Convex**(볼록)는 고무 풍선을 씌운 것처럼 움푹 들어간 곳 없이 감싼 모양입니다. 움푹한 모양끼리의 부딪힘은 계산이 너무 많아서, 움직이는 물체는 볼록한 모양만 허락합니다.

그래서 보통 이렇게 정합니다. **움직이지 않는 배경**은 Mesh Collider(Convex 끔)로 정확하게, **움직이는 물체**는 상자, 공, 캡슐 몇 개를 조합하거나 Convex를 켭니다. 모델에 따라 FBX 안에 콜라이더 전용으로 단순하게 만든 메시가 따로 들어 있기도 합니다. 그런 메시가 있으면 Mesh Collider의 **Mesh** 칸에 그것을 넣으면 가볍습니다.

### 16-4 Physics Material

통이 너무 잘 미끄러지거나, 하나도 튀지 않는다면 **Physics Material**로 표면 성질을 정합니다. 2D 과정 Chapter 07에서 마찰 0 재질을 만든 것과 같습니다.

1. `_Lantern/Materials`에서 **Create > Physics Material**로 `PM_Wood`를 만든다.
2. **Dynamic Friction**을 0.5, **Static Friction**을 0.6, **Bounciness**를 0.2로 둔다.
3. 통의 Capsule Collider **Material** 칸에 넣는다.

| 칸 | 뜻 |
|---|---|
| Dynamic Friction | 미끄러지는 중의 마찰. 0이면 얼음 |
| Static Friction | 멈춰 있다 움직이기 시작할 때의 마찰 |
| Bounciness | 튀는 정도. 0이면 튀지 않고 1에 가까울수록 높이 튄다. 부딪힌 두 표면의 값을 평균해 쓰므로, 바닥이 0이면 1로 두어도 0.5로 계산된다. 이 값은 부딪힌 뒤 속도가 부딪히기 전 속도의 몇 배인지를 뜻하고, 튀는 높이는 속도의 제곱에 비례하므로 떨어진 높이의 약 1/4까지만 튄다 |

### 16-5 Character Controller로 밀기

모험가로 통에 다가가 보면, 통을 밀지 못하고 벽처럼 막힙니다. Chapter 05에서 Character Controller는 "다른 물체에 밀리지 않는다"고 했는데, 거꾸로 **다른 물체를 밀지도 않습니다.** 밀고 싶으면 부딪힌 순간 직접 힘을 줍니다.

Character Controller는 `Move` 중에 무언가에 부딪히면 같은 오브젝트의 스크립트에서 **`OnControllerColliderHit`** 을 부릅니다. `Scripts/Player`에 `PlayerPusher`를 만들어 `Player`에 붙입니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// Character Controller가 부딪힌 Rigidbody를 걸어가는 방향으로 민다.
    /// </summary>
    [RequireComponent(typeof(CharacterController))]
    public sealed class PlayerPusher : MonoBehaviour
    {
        [SerializeField] float pushPower = 2f;

        void OnControllerColliderHit(ControllerColliderHit hit)
        {
            Rigidbody body = hit.rigidbody;
            if (body == null || body.isKinematic)
                return;

            if (hit.moveDirection.y < -0.3f)
                return;

            Vector3 push = new Vector3(hit.moveDirection.x, 0f, hit.moveDirection.z);
            body.AddForceAtPosition(push * pushPower, hit.point, ForceMode.Impulse);
        }
    }
}
```

#### 코드 해석

- `ControllerColliderHit hit`: 부딪힌 정보입니다. `hit.rigidbody`는 부딪힌 물체의 Rigidbody(없으면 `null`), `hit.moveDirection`은 캐릭터가 움직이던 방향, `hit.point`는 닿은 점입니다.
- `body.isKinematic`: **Is Kinematic**이 켜진 Rigidbody는 물리 힘을 받지 않고 코드로만 움직이는 물체입니다. 문이나 움직이는 발판이 그렇습니다. 밀지 않습니다.
- `hit.moveDirection.y < -0.3f`: 아래로 움직이다 부딪힌 것, 즉 **밟고 선 것**은 밀지 않습니다. Character Controller는 한 번의 `Move`를 옆 이동과 아래 이동으로 나눠 검사하므로, 걷는 중에도 발밑의 평평한 상자에 닿을 때는 `moveDirection`이 (0, -1, 0)입니다. 옆에서 부딪힌 것만 민다는 뜻을 분명히 하고, 발밑에 닿을 때마다 하는 계산을 줄이는 검사입니다.
- `AddForceAtPosition(힘, 위치, ForceMode.Impulse)`: 그 점에 순간적인 힘을 줍니다. 가운데가 아니라 닿은 점을 밀어서, 통의 끝을 밀면 통이 돌아갑니다. `ForceMode.Impulse`는 무게를 생각해 한 번에 주는 힘입니다. 무거운 통일수록 덜 밀립니다.

### 16-6 트리거

2D 과정 Chapter 23에서 **트리거**는 부딪히지 않고 겹친 것만 알려 주는 콜라이더라고 배웠습니다. 3D도 같습니다. 콜라이더의 **Is Trigger**를 켜면 됩니다. 사원 문 앞에 발판을 두어, 밟으면 문이 열리게 해 봅니다.

1. Cube로 얇은 발판을 만들고 이름을 `PressurePlate`로 짓는다. 자식으로 빈 오브젝트를 하나 두고 Box Collider를 붙여 **Is Trigger**를 켠 뒤 발판 위 1미터 높이를 덮게 키운다.
2. 사원 입구를 막는 Cube를 `TempleGate`로 둔다.
3. `Scripts/Level` 폴더를 만들어 아래 `PressurePlate` 스크립트를 넣고, 트리거 오브젝트에 붙인 뒤 **Gate** 칸에 `TempleGate`를 넣는다.

```csharp
using UnityEngine;

namespace Lantern.Level
{
    /// <summary>
    /// 플레이어가 올라서면 문을 연다(끈다).
    /// </summary>
    [RequireComponent(typeof(Collider))]
    public sealed class PressurePlate : MonoBehaviour
    {
        [SerializeField] GameObject gate;

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Player"))
                return;

            gate.SetActive(false);
        }
    }
}
```

#### 코드 해석

- `OnTriggerEnter(Collider other)`: 무언가 트리거 안으로 들어온 순간 한 번 불립니다. `other`는 들어온 쪽의 콜라이더입니다. 2D의 `OnTriggerEnter2D`와 같고 받는 자료형만 다릅니다.
- `CompareTag("Player")`: 들어온 것의 **태그**가 `Player`인지 봅니다. `Player` 오브젝트의 Inspector 맨 위 **Tag**를 `Player`로 바꿔 둡니다. 2D 과정에서 쓴 방법과 같습니다.

Character Controller도 콜라이더로 취급되어 트리거에 들어가면 `OnTriggerEnter`가 불립니다. 트리거 쪽에 Rigidbody가 없어도 됩니다. 둘 중 하나가 Character Controller나 Rigidbody면 됩니다.

### 16-7 Raycast

**Raycast**는 한 점에서 한 방향으로 보이지 않는 광선을 쏴서 처음 맞은 것을 알려 줍니다. 2D 과정 Chapter 22의 시야 감지에서 썼습니다. 3D에서는 "카메라가 보는 곳에 무엇이 있나", "적과 플레이어 사이에 벽이 있나"에 자주 씁니다.

```csharp
if (Physics.Raycast(origin, direction, out RaycastHit hit, maxDistance, layerMask, QueryTriggerInteraction.Ignore))
{
    Debug.Log($"{hit.collider.name}에 맞음, 거리 {hit.distance}");
}
```

| 인자 | 뜻 |
|---|---|
| `origin` | 쏘는 점 |
| `direction` | 쏘는 방향. 길이 1로 넣는다 |
| `out RaycastHit hit` | 맞은 정보. `hit.point`, `hit.normal`, `hit.collider`, `hit.distance` |
| `maxDistance` | 이보다 멀리는 쏘지 않는다 |
| `layerMask` | 이 레이어만 맞는다 |
| `QueryTriggerInteraction.Ignore` | 트리거 콜라이더는 맞지 않은 것으로 친다. Chapter 08의 `SphereCast`에서 넘긴 값과 같다 |

Chapter 08의 `SphereCast`는 광선 대신 공을 굴리는 Raycast였습니다. 얇은 광선은 좁은 틈을 빠져나가지만 공은 걸리므로, 캐릭터처럼 부피가 있는 것을 검사할 때 씁니다.

### 16-8 OverlapSphere

**Overlap** 계열은 쏘지 않고 "지금 이 모양 안에 무엇이 들어 있나"를 묻습니다. 2D 과정 Chapter 18의 공격 판정에서 `Physics2D.OverlapBox`를 썼습니다. 3D 근접 공격, 폭발 범위에 씁니다. 이번에는 통이 폭발해 둘레의 Rigidbody를 날려 보내는 시험을 해 봅니다.

```csharp
using UnityEngine;

namespace Lantern.Level
{
    /// <summary>시험용. 키를 누르면 둘레 Rigidbody를 밖으로 날려 보낸다.</summary>
    public sealed class ExplosionTester : MonoBehaviour
    {
        static readonly Collider[] Buffer = new Collider[32];

        [SerializeField] float radius = 5f;
        [SerializeField] float force = 150f;
        [SerializeField] LayerMask layers = ~0;

        void Update()
        {
            if (!UnityEngine.InputSystem.Keyboard.current.bKey.wasPressedThisFrame)
                return;

            int count = Physics.OverlapSphereNonAlloc(transform.position, radius, Buffer, layers);
            for (int i = 0; i < count; i++)
            {
                Rigidbody body = Buffer[i].attachedRigidbody;
                if (body != null)
                    body.AddExplosionForce(force, transform.position, radius, 1f, ForceMode.Impulse);
            }
        }

        void OnDrawGizmosSelected()
        {
            Gizmos.color = Color.red;
            Gizmos.DrawWireSphere(transform.position, radius);
        }
    }
}
```

#### 코드 해석

- `Physics.OverlapSphereNonAlloc(중심, 반지름, 결과 배열, 레이어)`: 공 안에 걸친 콜라이더를 결과 배열에 채우고 개수를 돌려줍니다. 2D 과정에서처럼 배열을 미리 만들어 재사용합니다. 이름의 `NonAlloc`이 "새 배열을 만들지 않는다"는 뜻입니다.
- `attachedRigidbody`: 그 콜라이더가 속한 Rigidbody입니다. 콜라이더가 자식에 있어도 부모의 Rigidbody를 찾아 줍니다.
- `AddExplosionForce(힘, 중심, 반지름, 위로 띄움, 방식)`: 중심에서 멀어지는 방향으로 힘을 줍니다. 가까울수록 세고, 반지름 밖에 있는 것은 힘을 받지 않습니다. 네 번째 값은 폭발 중심을 그만큼 아래에 있는 것처럼 계산하게 해서, 힘이 위쪽으로 기울어 물체가 떠오르며 날아가게 합니다.
- `ForceMode.Impulse`: 16-5의 밀기처럼 한 번에 주는 충격입니다. 생략하면 물리 한 스텝(0.02초) 동안만 미는 힘이 되어 무거운 통은 거의 움직이지 않습니다. 충격 150을 Mass 20인 통이 중심에서 받으면 속도가 150 ÷ 20 = 7.5 m/s 바뀝니다. Mass 1인 상자는 같은 충격에 훨씬 빠르게 날아가므로 `force`를 낮춰 가며 비교합니다.
- `Keyboard.current.bKey.wasPressedThisFrame`: Input System으로 키보드의 B 키를 바로 묻습니다. 시험용이라 액션을 만들지 않았습니다.
- `OnDrawGizmosSelected`: 2D 과정 Chapter 18처럼 Scene 뷰에 범위를 그려 보여 줍니다.

`Scripts/Level`에 `ExplosionTester`를 만들어 빈 오브젝트에 붙입니다. `Barrel`을 `Ctrl` + `D`로 몇 개 복제해 둘레에 놓고, 실행해 B를 눌러 봅니다. 확인했으면 복제한 통과 빈 오브젝트, `ExplosionTester` 스크립트를 지웁니다.

### 16-9 레이어 충돌 표

2D 과정 Chapter 21에서 **레이어 충돌 표**로 서로 부딪힐 레이어를 정했습니다. 3D는 **Edit > Project Settings > Physics**의 **Settings** 아래 **Layer Collision Matrix**에 있습니다. 2D의 표와 따로 있다는 점에 주의합니다. 2D 표를 고쳐도 3D 물리는 바뀌지 않습니다.

이 게임에서 쓸 레이어를 미리 만들어 둡니다. Chapter 06과 08에서 `Player`, `Ground`를 만들었습니다. 여기에 `Enemy`, `PlayerAttack`, `EnemyAttack`, `Prop`을 더합니다.

| 레이어 | 무엇 | 부딪히지 않을 상대 |
|---|---|---|
| `PlayerAttack` | 플레이어의 투사체 | `Player`, `PlayerAttack` |
| `EnemyAttack` | 적의 투사체 | `Enemy`, `EnemyAttack` |
| `Prop` | 굴러가는 통, 상자 | 없음 |

![Physics 설정의 Layer Collision Matrix: 1 PlayerAttack과 Player 칸의 체크 해제, 2 EnemyAttack과 Enemy 칸의 체크 해제](./img/16-layer-matrix.png)

표에서 체크를 끈 두 레이어는 서로 지나치고, 트리거도 불리지 않습니다. Raycast와 Overlap은 이 표가 아니라 각자 넘긴 `layerMask`를 따릅니다.

### 16-10 따라하기 — 밀고, 굴리고, 밟기

1. 비탈 위에 Rigidbody 통을 놓아 굴러 내려오게 하고, `PM_Wood`를 입힌다.
2. **Layer > Add Layer...** 에서 `Prop` 레이어를 만들어 `Barrel`에 지정한다. 자식에게도 바꿀지 물으면 **Yes, change children**을 누른다. 사원 앞마당에 Box Collider와 Rigidbody를 붙인 상자 세 개를 놓고 같은 레이어로 둔다.
3. `PlayerPusher`를 `Player`에 붙여 상자를 밀어 본다. 상자 위에 올라서서 걸어도 딛고 선 상자가 밀려 나가지 않는지 확인한다.
4. `Player`의 Tag를 `Player`로 두고, 발판과 `PressurePlate`로 사원 문이 열리게 한다.
5. `ExplosionTester`로 상자를 날려 본 뒤, 빈 오브젝트와 스크립트를 지운다.
6. `Enemy`, `PlayerAttack`, `EnemyAttack` 레이어를 만들고 Layer Collision Matrix를 표대로 맞춘다.

## 연습문제

### 1. 바위의 Mesh Collider 오류

굴러다니는 바위에 바위 모양 그대로 Mesh Collider를 씌웠더니 Console에 오류가 납니다. 이유와 고치는 방법 두 가지를 쓰세요.

<details><summary>정답</summary>

Rigidbody가 있는 움직이는 물체에는 Convex를 끈 Mesh Collider를 쓸 수 없습니다. Mesh Collider의 Convex를 켜거나, 공이나 캡슐 콜라이더 몇 개로 바꿉니다.

</details>

### 2. 밀기 방향 검사 제거

`PlayerPusher`에서 `hit.moveDirection.y < -0.3f` 검사를 지우고 평평한 상자 위를 걸어도, 딛고 선 상자는 밀리지 않습니다. `hit.moveDirection`과 `push`의 값으로 이유를 쓰세요.

<details><summary>정답</summary>

발밑의 상자에 닿을 때 `hit.moveDirection`은 (0, -1, 0)입니다. `push`는 여기서 x와 z만 가져오고 y를 0으로 두므로 (0, 0, 0)이 됩니다. 힘을 주는 줄까지 가더라도 크기가 0인 힘이라 상자가 움직이지 않습니다.

</details>

### 3. 화살이 플레이어에게 맞는 문제

플레이어의 화살이 플레이어 자신의 몸에 맞아 바로 사라집니다. 코드를 고치지 않고 해결하는 방법을 쓰세요.

- 조건: 화살은 `PlayerAttack` 레이어, 플레이어는 `Player` 레이어

<details><summary>정답</summary>

Project Settings > Physics의 Layer Collision Matrix에서 `PlayerAttack`과 `Player`가 만나는 칸의 체크를 끕니다.

</details>

---

[<< 이전 문서](./15-post-processing.md) / [다음 문서 >>](./17-melee-weapon.md)

[상위 문서로 돌아가기](./README.md)

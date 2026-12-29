# Chapter 24 파티클로 공격 예고

## 학습 목표

- 액션 게임에서 공격 예고가 왜 필요한지 설명할 수 있다.
- Particle System의 Main, Emission, Shape, Velocity over Lifetime, Color over Lifetime 모듈을 설정할 수 있다.
- 입자가 일정 시간에 정확히 한 점으로 모여들도록 반지름과 수명으로 속도를 계산할 수 있다.
- 스크립트에서 입자를 재생하고 멈추는 예고 컴포넌트를 만들어 적의 공격에 연결할 수 있다.

## 본문

### 24-1 읽을 수 있는 공격

Chapter 22의 해골은 칼을 들어 올리는 동작이 짧아서, 처음 하는 사람은 언제 칼이 날아올지 알기 어렵습니다. 맞고 나서 "이건 피할 수 없었다"는 느낌이 들면 게임이 불공평하게 느껴집니다. 좋은 액션 게임의 적은 공격하기 전에 **"곧 공격한다"는 신호**를 보냅니다. 이것을 **예고**(Telegraph)라고 합니다.

이 게임은 적의 무기 주변으로 작은 빛 입자가 **모여들다가, 새 입자가 더 나오지 않는 순간 공격 판정이 나오게** 했습니다. 입자가 모이는 것을 보고 구르면 피할 수 있습니다.

![보스가 낫을 휘두르기 직전 몸 주변으로 분홍 입자가 모여드는 모습](./img/24-telegraph-particles.png)

그림은 Chapter 25의 보스가 쓰는 분홍 예고입니다. 이 장에서 만드는 해골용 `AttackTelegraph`는 같은 방식으로 모여들지만 색은 연한 노랑에서 주황 사이입니다.

### 24-2 Particle System

작은 그림을 많이 뿜어 연기, 불꽃, 빛 같은 효과를 만드는 컴포넌트가 **Particle System**입니다. 하나하나의 그림을 **입자**(Particle)라고 합니다. Hierarchy의 **+ > Effects > Particle System**으로 만들면 기본 설정의 하얀 입자가 위로 뿜어져 나옵니다.

Particle System의 설정은 **모듈**이라는 묶음으로 나뉩니다. 맨 위의 Main 모듈 아래에 체크 상자가 달린 모듈들이 있고, 체크한 모듈만 동작합니다.

| 모듈 | 정하는 것 |
|---|---|
| Main | 입자 하나의 수명, 처음 속도, 크기, 색, 반복 여부 |
| Emission | 1초에 몇 개를 뿜을지 |
| Shape | 어떤 모양의 영역에서 뿜을지 (원, 원뿔, 상자 등) |
| Velocity over Lifetime | 사는 동안 받는 추가 속도 (중심 쪽, 바깥쪽 등) |
| Color over Lifetime | 사는 동안 색과 투명도 변화 |
| Size over Lifetime | 사는 동안 크기 변화 |
| Renderer | 어떤 재질로, 어느 순서로 그릴지 |

### 24-3 모여드는 입자 만들기

Hierarchy에서 예고용 입자를 만듭니다. 24-5에서 스크립트를 붙인 뒤 프리팹으로 저장합니다. 값은 완성본의 `AttackTelegraph` 설정입니다.

1. **+ > Effects > Particle System**으로 만들고 이름을 `AttackTelegraph`로 바꾼다. Transform의 Rotation X를 `-90`에서 `0`으로 바꾼다. 새 Particle System은 입자를 위로 뿜도록 X축으로 눕혀서 만들어지는데, 그대로 두면 Shape의 원이 화면 안쪽으로 누워 2D 화면에서는 가로 선처럼 보인다.
2. **Main**: Duration 1, Looping 체크, Start Lifetime `0.45`, Start Speed `0`, Start Size `0.18 ~ 0.32`(오른쪽 화살표로 **Random Between Two Constants**), Start Color는 오른쪽 화살표로 **Random Between Two Colors**를 고르고 연한 노랑 `FFE699`와 주황 `FF8026`, Simulation Space `Local`, **Play On Awake 끄기**.
3. **Emission**: Rate over Time `110`.
4. **Shape**: Shape `Circle`, Radius `1.1`, Radius Thickness `0`. 원의 테두리에서만 입자가 생긴다.
5. **Velocity over Lifetime**: 체크하고 **Radial**을 `-2.44`로 둔다.
6. **Color over Lifetime**: 체크하고 Color 칸을 눌러 Gradient Editor를 연다. 색 막대 위쪽의 표시가 투명도, 아래쪽의 표시가 색이다. 막대 위쪽 빈 곳을 누르면 투명도 표시가 늘어난다. 투명도 표시 네 개를 Location 0%에 Alpha 0, 40%와 80%에 Alpha 255, 100%에 Alpha 77로 둔다. 색은 흰색 그대로 둔다. 입자가 투명하게 나타나 또렷해졌다가 끝에서 흐려진다.
7. **Size over Lifetime**: 체크하고 Size 칸의 곡선을 누른다. Inspector 맨 아래 Particle System Curves에 곡선이 크게 나오면 왼쪽 끝 점을 1, 오른쪽 끝 점을 0.3으로 옮겨 내려가는 선으로 만든다.
8. **Renderer**: Material 칸 오른쪽 동그라미를 눌러 선택 창을 연다. `Sprite-Unlit-Default`는 URP 패키지 안에 있어 처음에는 검색해도 나오지 않는다. 선택 창에서 숫자가 붙은 눈 아이콘을 눌러 숨은 패키지를 보이게 한 뒤 검색해 고른다. Order in Layer는 `30`으로 둔다.

![예고 입자의 Particle System: 1 Duration과 Looping, 2 Main 모듈의 수명, 속도, 크기, 색, 3 Play On Awake 꺼짐, 4 켜 둔 모듈 목록](./img/24-particle-system.png)

**Radial -2.44는 어디서 나왔을까요?** 입자는 반지름 1.1인 원 테두리에서 태어나 0.45초 동안 삽니다. 수명이 끝나는 순간 정확히 중심에 닿으려면 1초에 1.1 ÷ 0.45 ≈ 2.44만큼 중심 쪽으로 움직여야 합니다. Radial은 중심에서 바깥쪽이 양수라서 음수로 둡니다. 이렇게 맞춰 두면 입자가 "모이는" 모양이 분명해집니다.

**Simulation Space Local**은 입자가 부모를 따라 움직이게 합니다. 적이 움직이면 모여드는 입자도 함께 따라갑니다. `World`면 입자가 태어난 자리에 남아 뒤로 흩어집니다.

**Play On Awake**를 끄는 이유는 예고를 스크립트가 원할 때만 켜기 위해서입니다.

### 24-4 예고 컴포넌트

입자를 언제 켜고 끌지는 스크립트가 정합니다. `Scripts/Combat/AttackTelegraph.cs`입니다.

```csharp
using System.Collections;
using UnityEngine;

namespace Bastion.Combat
{
    /// <summary>
    /// 공격 예고 연출: 공격 판정 직전까지 무기/몸 주변으로 입자가 모여든다.
    /// 플레이어가 회피 타이밍을 읽을 수 있게 하는 신호.
    /// </summary>
    public sealed class AttackTelegraph : MonoBehaviour
    {
        [SerializeField] ParticleSystem particles;
        [Tooltip("예고가 끝날 때 남은 입자를 빠르게 정리할지")]
        [SerializeField] bool clearOnEnd;

        Coroutine routine;

        public int PlayCount { get; private set; }
        public bool IsPlaying => particles != null && particles.isEmitting;

        public void Play(float duration)
        {
            if (particles == null || duration <= 0f)
                return;

            PlayCount++;
            if (routine != null)
                StopCoroutine(routine);
            particles.Clear();
            particles.Play();
            routine = StartCoroutine(StopAfter(duration));
        }

        public void Stop()
        {
            if (routine != null)
            {
                StopCoroutine(routine);
                routine = null;
            }
            if (particles != null)
                particles.Stop(true, clearOnEnd ? ParticleSystemStopBehavior.StopEmittingAndClear : ParticleSystemStopBehavior.StopEmitting);
        }

        IEnumerator StopAfter(float duration)
        {
            yield return new WaitForSeconds(duration);
            routine = null;
            Stop();
        }

        void OnDisable() => Stop();
    }
}
```

#### 코드 해석

- `Play(duration)`: 남아 있던 입자를 지우고(`Clear`) 새로 뿜기 시작해(`Play`), `duration`초 뒤에 멈춥니다. Chapter 20의 코루틴을 씁니다.
- `Stop`: 기본은 **뿜기만 멈추고**(`StopEmitting`) 이미 나온 입자는 끝까지 살게 둡니다. 그래야 마지막 입자들이 중심으로 모여 사라지는 모습이 보입니다. `clearOnEnd`를 켜면 즉시 지웁니다(`StopEmittingAndClear`). `Stop`의 첫 번째 값 `true`는 자식 Particle System도 함께 멈추라는 뜻입니다.
- `IsPlaying`: `isEmitting`은 Particle System이 지금 새 입자를 뿜고 있으면 `true`입니다. 예고가 켜져 있는지 밖에서 확인할 때 씁니다. Chapter 34의 테스트가 "공격 전에 예고가 나왔는가"를 이 값으로 확인합니다.
- `PlayCount`: 몇 번 예고했는지 셉니다. 게임에는 필요 없고, 예고가 몇 번 켜졌는지 확인하고 싶을 때 봅니다.
- `OnDisable`: 오브젝트가 꺼지면 예고도 멈춰, 꺼진 사이에 코루틴이 남지 않게 합니다.

### 24-5 적에 연결하기

1. `AttackTelegraph` 오브젝트에 `AttackTelegraph` 컴포넌트를 붙이고 Particles 칸에 자기 자신의 Particle System을 넣는다. `Assets/_Bastion/Prefabs` 안에 `FX` 폴더를 만들고 끌어다 놓아 프리팹으로 만든 뒤, 씬에 남은 원본은 지운다.
2. 해골 프리팹을 열고 `AttackTelegraph` 프리팹을 자식 `Telegraph`로 넣는다. 위치는 칼이 있는 곳(앞쪽 위)으로 옮긴다.

이렇게 프리팹 안에 다른 프리팹을 넣는 것을 **중첩 프리팹**(Nested Prefab)이라고 합니다. 예고 입자의 설정을 고치면 해골, 마법사 모두에 반영됩니다.

`EnemyController`에 예고 칸과 함수를 추가합니다.

```csharp
[SerializeField] AttackTelegraph telegraph;

public void PlayTelegraph(float duration)
{
    if (telegraph != null)
        telegraph.Play(duration);
}

void StopTelegraph()
{
    if (telegraph != null)
        telegraph.Stop();
}
```

맞거나 죽으면 공격이 취소되므로 예고도 멈춥니다. `OnDamaged`와 `OnDied`의 첫 줄에 `StopTelegraph();`를 넣습니다. 방패로 막을 때도 공격이 끊기므로, Chapter 22의 `OnBlocked`도 방어 상태로 바꾸기 전에 `StopTelegraph();`를 부르도록 고칩니다. 한 줄짜리 `=>` 함수였으므로 중괄호 본문으로 바꿉니다.

```csharp
void OnBlocked(DamageInfo info)
{
    StopTelegraph();
    StateMachine.ChangeState(BlockState);
}
```

마지막으로 공격을 시작하는 순간 예고를 켭니다. `MeleeEnemy`의 `AttackState.Enter`와 `RangedEnemy`의 `CastState.Enter` 끝에 한 줄씩 추가합니다.

```csharp
// 판정 시작 직전까지 무기 주변으로 입자가 모인다.
Enemy.PlayTelegraph(Enemy.Data.Attack.ActiveStart);
```

예고 시간을 공격 시간표의 `ActiveStart`로 넘겼으므로, 새 입자가 나오다가 멎는 순간이 정확히 판정이 시작되는 순간입니다. 이미 나온 입자는 수명(0.45초)이 다할 때까지 마저 모입니다. 공격 수치를 바꾸면 예고 시간도 저절로 맞춰집니다.

### 24-6 따라하기 — 공격 예고

1. `AttackTelegraph` 입자를 24-3대로 만들고 `AttackTelegraph` 스크립트를 붙여 프리팹으로 만든다.
2. 해골과 마법사 프리팹에 `Telegraph` 자식으로 넣고 위치를 맞춘다.
3. `EnemyController`, `MeleeEnemy`, `RangedEnemy`에 예고 코드를 추가하고 프리팹의 Telegraph 칸을 연결한다.
4. 실행해 입자가 모이는 것을 보고 구르기로 해골의 공격을 피해 본다.
5. Radial을 -1로 바꿔 입자가 중심에 닿지 못하는 모습과 비교하고 되돌린다.

함정의 불기둥(Chapter 26)과 보스(다음 장)도 같은 예고 컴포넌트를 씁니다. `AttackTelegraph_Boss`는 더 크고 분홍색인 입자이고, `FireTelegraph`는 불티가 위로 뿜어지는 입자입니다. 두 프리팹은 `FX` 폴더의 `AttackTelegraph` 프리팹을 복제(`Ctrl + D`)해 이름을 바꾸고 아래 값으로 고쳐 만듭니다. 표에 없는 설정은 `AttackTelegraph`와 같습니다.

| 설정 | `AttackTelegraph_Boss` | `FireTelegraph` |
|---|---|---|
| Start Lifetime | 0.45 | 0.35 ~ 0.6 |
| Start Speed | 0 | 1.5 ~ 3.2 |
| Start Size | 0.28 ~ 0.5 | 0.08 ~ 0.18 |
| Start Color | `FF8C99` ~ `E64DFF` | `FFBF40` ~ `FF4D1A` |
| Rate over Time | 150 | 45 |
| Shape | Circle, Radius 2.4, Radius Thickness 0 | Cone, Angle 14, Radius 0.5, Radius Thickness 1, Rotation X -90 |
| Velocity over Lifetime | Radial -5.33 | 체크 끄기 |

`FireTelegraph`의 Rotation은 Transform이 아니라 Shape 모듈 안의 값입니다. 원뿔이 위를 향하게 돌리고 Start Speed로 불티를 위로 올립니다. 완성본의 프리팹 파일만 복사해 오면 직접 만든 `AttackTelegraph` 스크립트와 연결되지 않아 컴포넌트가 Missing Script로 보이므로, 복제해서 만듭니다.

## 연습문제

### 1. Radial 값 계산

반지름 2인 원에서 태어나 0.5초 뒤에 중심에 모이게 하려면 Radial 값을 얼마로 해야 하는지 쓰세요.

<details><summary>정답</summary>

`-4`입니다. 0.5초 동안 2만큼 움직여야 하므로 1초에 2 ÷ 0.5 = 4만큼 중심 쪽으로 가야 합니다. Radial은 바깥쪽이 양수이므로 음수로 둡니다.

</details>

### 2. Simulation Space World

달리면서 공격하는 적을 새로 만들었습니다. 이 적의 예고 입자에서 Simulation Space를 World로 바꾸면 어떻게 보이는지 쓰세요.

<details><summary>정답</summary>

입자가 태어난 자리에 남아 적 뒤쪽으로 흩어집니다. 적이 움직이는 동안 무기 주변에 모이지 않아 예고로 읽기 어려워집니다. 지금의 해골과 마법사는 멈춰 서서 공격하므로 World로 바꿔도 차이가 거의 보이지 않습니다.

</details>

### 3. ActiveStart로 넘기는 이유

예고 시간을 공격 데이터의 `ActiveStart`로 넘기면 좋은 점을 쓰세요.

<details><summary>정답</summary>

새 입자가 멎는 순간과 공격 판정이 시작되는 순간이 항상 일치합니다. 공격 수치를 바꿔도 예고 시간을 따로 고칠 필요가 없습니다.

</details>

---

[<< 이전 문서](./23-ranged-projectile.md) / [다음 문서 >>](./25-boss.md)

[상위 문서로 돌아가기](./README.md)

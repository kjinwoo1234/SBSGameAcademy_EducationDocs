# Chapter 11 루트 모션과 애니메이션 이벤트

## 학습 목표

- 코드가 움직이는 방식과 동작이 움직이는 방식(루트 모션)의 차이를 설명하고, 어느 동작에 무엇을 쓸지 고를 수 있다.
- `OnAnimatorMove`로 루트 모션의 이동량을 받아 Character Controller로 옮길 수 있다.
- 모델 임포트 설정에서 클립에 애니메이션 이벤트를 달고 코드에서 받을 수 있다.
- 블렌드 트리에서 이벤트가 두 번 불리는 문제를 클립 가중치로 걸러 낼 수 있다.

## 본문

### 11-1 동작이 캐릭터를 움직인다

Chapter 10까지는 **코드가 캐릭터를 옮기고, 동작은 거기에 맞춰 발만 놀렸습니다.** 걷기와 달리기처럼 속도가 일정한 동작은 이 방식이 편합니다. 그런데 구르기는 다릅니다. 처음엔 몸을 던지며 빠르게 나가고, 바닥에 구를 때 느려졌다가, 일어서며 멈춥니다. 이 빠르기 변화를 코드로 흉내 내기는 어렵습니다.

동작 파일에는 "몸이 앞으로 얼마나 갔는가"가 들어 있을 수 있습니다. Chapter 09의 걷기와 달리기는 제자리 동작이라 없었지만, 구르기 `Dodge_Forward`에는 들어 있습니다. 이 이동을 그대로 캐릭터의 이동으로 쓰는 것을 **루트 모션**(Root Motion)이라고 합니다. 동작을 만든 사람이 정한 빠르기 그대로 움직이므로 발이 바닥에서 미끄러지지 않습니다.

| 방식 | 누가 옮기나 | 장점 | 단점 | 이 게임 |
|---|---|---|---|---|
| 코드 이동 | 스크립트 | 조작에 바로 반응한다. 수치를 쉽게 바꾼다 | 동작과 빠르기를 맞춰야 한다 | 걷기, 달리기, 점프 |
| 루트 모션 | 동작 파일 | 동작과 이동이 딱 맞는다 | 거리가 동작에 정해져 있어, 바꾸려면 이동량에 값을 곱해야 한다 | 구르기 |

### 11-2 구르기 클립 준비

1. `Rig_Medium_MovementAdvanced.fbx`를 선택하고 **Animation** 탭의 Clips 목록에서 앞구르기 `Dodge_Forward`를 고른다.
2. **Loop Time**을 끈다.
3. **Root Transform Rotation**과 **Root Transform Position (Y)** 의 Bake Into Pose는 켠다. 구르는 동안 방향이 돌거나 몸이 떠오르면 안 되기 때문이다.
4. **Root Transform Position (XZ)** 의 Bake Into Pose는 **끈다**. 앞으로 나아가는 이동을 루트에 남겨 루트 모션으로 쓰기 위해서다.
5. Root Transform 세 개의 **Based Upon**은 Chapter 09처럼 `Original`로 바꾼다.
6. **Apply**를 누른다.

미리보기 창에서 재생해 보면 `Walking_A`와 달리 캐릭터가 앞으로 굴러 나갔다가 원래 자리로 순간 이동해 돌아옵니다. 루트에 이동이 남아 있다는 표시입니다.

`PlayerAnimator`에 `Roll` 트리거 파라미터를 만들고, `Dodge_Forward` 클립을 Animator 창에 끌어다 놓아 생긴 상태의 이름을 `Roll`로 바꿉니다. 그다음 `Locomotion → Roll`(조건 `Roll`, Has Exit Time 끔, Duration 0.05)과 `Roll → Locomotion`(조건 없음, Has Exit Time 켬, Exit Time 0.85, Duration 0.15) 전이를 만듭니다.

### 11-3 Apply Root Motion의 문제

가장 쉬운 방법은 `Visual`의 Animator에서 **Apply Root Motion**을 켜는 것입니다. 켜면 Animator가 루트의 이동을 자기가 붙은 오브젝트에 바로 적용합니다. 그런데 이 게임에서는 두 가지 문제가 생깁니다.

첫째, Animator는 `Visual`에 붙어 있습니다. 켜면 `Visual`만 앞으로 굴러가고 `Player`와 Character Controller는 제자리에 남습니다. 둘째, Animator가 위치를 직접 바꾸면 Character Controller의 벽 막기를 거치지 않아 벽을 뚫고 지나갑니다.

그래서 이동량만 받아 와서 우리가 직접 `controller.Move`에 넘깁니다. Animator가 붙은 오브젝트의 스크립트에 **`OnAnimatorMove`** 함수가 있으면, Unity는 루트 모션을 스스로 적용하지 않고 이 함수를 불러 "이번 프레임 이동량은 이만큼이니 알아서 하라"고 맡깁니다.

### 11-4 Animator 중계 스크립트

`OnAnimatorMove`와 애니메이션 이벤트는 **Animator와 같은 오브젝트**에 붙은 스크립트만 받습니다. `PlayerController`는 `Player`에 있으므로 `Visual`에 중계용 스크립트를 하나 둡니다. `Scripts/Player`에 `PlayerAnimatorRelay`를 만들어 `Visual`에 붙입니다.

```csharp
using System;
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>
    /// Animator가 붙은 오브젝트에서 루트 모션과 애니메이션 이벤트를 받아 부모 쪽 스크립트로 넘긴다.
    /// </summary>
    [RequireComponent(typeof(Animator))]
    public sealed class PlayerAnimatorRelay : MonoBehaviour
    {
        Animator animator;
        Vector3 rootDelta;

        public event Action<string> EventFired;

        void Awake() => animator = GetComponent<Animator>();

        void OnAnimatorMove()
        {
            rootDelta += animator.deltaPosition;
        }

        /// <summary>쌓인 루트 이동량을 꺼내고 비운다.</summary>
        public Vector3 ConsumeRootDelta()
        {
            Vector3 delta = rootDelta;
            rootDelta = Vector3.zero;
            return delta;
        }

        /// <summary>애니메이션 이벤트가 부르는 함수. 11-6에서 쓴다.</summary>
        public void AnimEvent(AnimationEvent animationEvent)
        {
            EventFired?.Invoke(animationEvent.stringParameter);
        }
    }
}
```

#### 코드 해석

- `OnAnimatorMove`: Animator가 동작을 계산한 직후 Unity가 부릅니다. 이 함수가 있으면 Animator 컴포넌트의 Apply Root Motion 칸이 `Handled by Script`로 바뀝니다.
- `animator.deltaPosition`: 이번 프레임에 루트가 움직인 거리입니다. 월드 기준 `Vector3`라서 캐릭터가 바라보는 쪽이 이미 반영되어 있습니다.
- `rootDelta +=`: 바로 쓰지 않고 모아 둡니다. Animator는 `Update`가 모두 끝난 뒤에 계산되므로, `PlayerController`는 다음 프레임 `Update`에서 모인 값을 꺼내 씁니다. 한 프레임 늦지만 눈으로는 알 수 없습니다.
- `ConsumeRootDelta`: 꺼내면서 비웁니다. 루트 모션을 쓰지 않는 동안에도 불러서 비워 둬야, 나중에 켰을 때 그동안 쌓인 값이 한꺼번에 튀어나오지 않습니다.
- `event Action<string> EventFired`, `AnimEvent`: 애니메이션 이벤트가 `AnimEvent`를 부르면, 이벤트에 적힌 글자(`stringParameter`)를 `EventFired`로 알립니다. `Action<string>`은 C# 과정 Chapter 25, 26에서 배운 대로 문자열 하나를 받는 함수 모양입니다. 구독하는 쪽은 `"Footstep"` 같은 이름을 받아 무슨 순간인지 가립니다.

### 11-5 루트 이동을 Character Controller로

`PlayerController`가 루트 모션을 쓸지 말지 고를 수 있게 합니다.

```csharp
[SerializeField] PlayerAnimatorRelay animatorRelay;

public bool UseRootMotion { get; set; }
```

`Update`에서 수평 이동을 정하는 부분을 아래처럼 바꿉니다.

```csharp
Vector3 rootDelta = animatorRelay.ConsumeRootDelta();
Vector3 horizontal;

if (UseRootMotion)
{
    rootDelta.y = 0f;
    horizontal = Time.deltaTime > 0f ? rootDelta / Time.deltaTime : Vector3.zero;
    currentSpeed = 0f;
}
else
{
    Vector3 moveDirection = GetMoveDirection();
    Face(moveDirection);

    float maxSpeed = input.SprintHeld ? data.RunSpeed : data.WalkSpeed;
    float targetSpeed = moveDirection.magnitude * maxSpeed;
    currentSpeed = Mathf.MoveTowards(currentSpeed, targetSpeed, data.Acceleration * Time.deltaTime);
    horizontal = transform.forward * currentSpeed;
}
```

#### 코드 해석

- `ConsumeRootDelta()`를 **항상** 부릅니다. 루트 모션을 안 쓸 때는 꺼낸 값을 버리는 셈입니다.
- `rootDelta.y = 0f`: 높이는 중력 코드가 맡으므로 지웁니다.
- `rootDelta / Time.deltaTime`: 이동량을 속도로 바꿉니다. 아래의 경사 처리와 `controller.Move(velocity * Time.deltaTime)`가 속도를 기준으로 짜여 있어서, 나눈 뒤 다시 곱하면 원래 이동량이 됩니다. 일시정지나 히트스톱으로 `Time.deltaTime`이 0이면 0으로 나누게 되므로 그때는 이동하지 않습니다.
- 루트 모션 중에는 `Face`를 부르지 않아 방향을 바꾸지 않습니다. 구르는 도중에 방향이 꺾이면 동작과 맞지 않습니다.

`Player`의 **Animator Relay** 칸에 `Visual`을 넣습니다.

이제 시험용 스크립트로 구르기를 눌러 봅니다. 구르기 입력은 Chapter 12에서 상태 머신으로 제대로 만들 것이므로, 여기서는 확인만 하고 지울 스크립트입니다. `LanternControls`에 `Roll` 액션(Button, `Left Ctrl`과 `Button East [Gamepad]`)을 만들고 `PlayerInputReader`에 `RollPressed`를 `JumpPressed`와 같은 방법으로 더합니다. 그다음 `Player`에 아래 `RootMotionTester`를 붙입니다.

```csharp
using UnityEngine;

namespace Lantern.Player
{
    /// <summary>Chapter 11 확인용. 구르기 동작이 루트 모션으로 움직이는지 본다.</summary>
    public sealed class RootMotionTester : MonoBehaviour
    {
        [SerializeField] Animator animator;

        PlayerController player;
        PlayerInputReader input;
        float endTime;

        void Awake()
        {
            player = GetComponent<PlayerController>();
            input = GetComponent<PlayerInputReader>();
        }

        void Update()
        {
            if (input.RollPressed && player.IsGrounded && !player.UseRootMotion)
            {
                animator.SetTrigger("Roll");
                player.UseRootMotion = true;
                endTime = Time.time + 0.5f;
            }

            if (player.UseRootMotion && Time.time >= endTime)
                player.UseRootMotion = false;
        }
    }
}
```

`Dodge_Forward`는 0.4초짜리 클립이고 `Locomotion`으로 돌아가는 전이까지 0.5초쯤 걸리므로, 0.5초 뒤에 `UseRootMotion`을 끕니다.

`player.IsGrounded`도 함께 봅니다. `Roll`로 가는 전이는 `Locomotion`에서만 나가므로, 공중에서 누르면 구르기는 시작되지 않고 수평 이동만 0이 되어 캐릭터가 나아가던 힘을 잃고 똑바로 떨어지기 때문입니다.

Animator 칸에 `Visual`을 넣고 실행해 `Left Ctrl`을 눌러 봅니다. 모험가가 바라보는 쪽으로 0.3미터쯤 굴러 나가고, 끝나면 다시 조작할 수 있습니다. 휴머노이드 동작의 이동 거리는 캐릭터의 몸 크기에 맞춰 바뀌는데, 이 모험가는 다리가 짧아 조금만 나아갑니다. 거리는 Chapter 12에서 이동량에 값을 곱해 늘립니다. 벽에 바짝 붙어 벽 쪽으로 굴러 보면 뚫고 지나가지 않고 막힙니다.

`Dodge_Forward`의 Bake Into Pose (XZ)를 잠시 켜고 다시 해 보면, 몸만 앞으로 나갔다가 구르기가 끝나면서 처음 자리로 돌아옵니다. 이동이 루트로 나오지 않아 `Player`가 그 자리에 남기 때문입니다. 확인했으면 되돌립니다.

### 11-6 애니메이션 이벤트

발이 땅에 닿는 순간 발소리를 내고, 칼이 앞으로 나간 순간 판정을 켜고 싶을 때가 있습니다. 2D 과정에서는 공격 시간표 데이터에 "몇 초에 판정"을 적어 두었습니다. 3D에서는 동작 클립의 특정 순간에 **애니메이션 이벤트**(Animation Event)를 달아, 재생이 그 순간을 지날 때 함수를 부르게 할 수 있습니다. 동작을 보며 바로 그 프레임에 달 수 있어서 3D에서 많이 씁니다.

FBX 안의 클립은 고칠 수 없으므로 이벤트도 **임포트 설정**에서 답니다.

1. `Rig_Medium_MovementBasic.fbx`를 선택하고 **Animation** 탭의 Clips 목록에서 `Walking_A`를 고른다.
2. 아래로 내려 **Events**를 펼친다.
3. 미리보기 창 위의 시간 막대를 끌어 왼발이 땅에 닿는 순간에 맞춘다.
4. Events 막대 왼쪽의 **Add Event** 버튼을 누른다. 막대 위에 작은 표시가 생긴다.
5. 표시를 선택하고 **Function**에 `AnimEvent`, **String**에 `Footstep`을 적는다.
6. 오른발이 닿는 순간에도 같은 이벤트를 하나 더 단다.
7. **Apply**를 누른다. `Running_A`에도 같은 방법으로 단다.

![Walking_A 클립의 Events: 1 클립의 시작 0:00부터 끝 1:00까지를 나타내는 Events 막대, 2 Add Event 버튼, 3 막대 위의 이벤트 표시 두 개 가운데 오른발 표시. 왼쪽의 파란 표시가 지금 선택한 왼발 이벤트, 4 Function AnimEvent와 String Footstep, 5 Apply 버튼](./img/11-animation-events.png)

**Function**에 적은 이름은 Animator와 같은 오브젝트의 스크립트에서 찾습니다. 11-4의 `PlayerAnimatorRelay.AnimEvent`가 받습니다. 함수가 `AnimationEvent`를 받으면 이벤트에 적은 String, Float, Int 값을 모두 꺼낼 수 있습니다.

이벤트가 오면 알 수 있도록 `PlayerAnimation`에 구독을 더합니다. 지금은 Console에 글자만 찍고, Chapter 23에서 이 자리에 실제 소리를 넣으므로 지우지 않고 둡니다.

```csharp
[SerializeField] PlayerAnimatorRelay animatorRelay;

void OnEnable() => animatorRelay.EventFired += OnAnimationEvent;
void OnDisable() => animatorRelay.EventFired -= OnAnimationEvent;

void OnAnimationEvent(string eventName)
{
    if (eventName == "Footstep")
        Debug.Log("발소리");
}
```

`Player`의 `PlayerAnimation`에 생긴 **Animator Relay** 칸에도 `Visual`을 넣습니다. 비워 두면 `OnEnable`에서 오류가 납니다. 실행해서 걸으면 발이 닿을 때마다 Console에 "발소리"가 찍힙니다.

### 11-7 블렌드 트리의 이벤트 두 번 문제

`PlayerMovementData` 에셋의 **Run Speed**를 잠시 3.75로 낮추고 `Shift`를 누른 채 움직여 보면, 걷기와 달리기가 절반씩 섞이며 "발소리"가 너무 자주 찍힙니다. 블렌드 트리가 `Walking_A`와 `Running_A`를 **함께** 재생하며 섞기 때문에, 두 클립의 이벤트가 모두 불립니다. 섞는 비율이 아주 작은 클립의 이벤트도 불립니다.

`AnimationEvent`에는 그 이벤트를 낸 클립이 지금 얼마나 섞여 있는지가 들어 있습니다. 비율이 절반보다 작은 클립의 이벤트는 버리도록 `PlayerAnimatorRelay.AnimEvent`를 고칩니다.

```csharp
public void AnimEvent(AnimationEvent animationEvent)
{
    if (animationEvent.animatorClipInfo.weight < 0.5f)
        return;

    EventFired?.Invoke(animationEvent.stringParameter);
}
```

#### 코드 해석

- `animatorClipInfo.weight`: 이벤트를 낸 클립이 지금 섞이는 비율(0~1)입니다. 걷기 0.3, 달리기 0.7로 섞이는 중이면 달리기 클립의 이벤트만 통과합니다.

**Run Speed**를 4.5로 바꿔 다시 달려 보면 달리기 쪽 비율이 더 커서, 발이 닿을 때마다 "발소리"가 한 번씩만 찍힙니다. 확인했으면 5.5로 되돌립니다.

### 11-8 따라하기 — 루트 모션 구르기와 발소리 이벤트

1. `Dodge_Forward`를 Loop Time 끔, Rotation과 Y는 Bake, XZ는 Bake 끔, Based Upon은 모두 `Original`로 설정한다.
2. `PlayerAnimator`에 `Roll` 트리거와 상태, 전이 두 개를 만든다.
3. `PlayerAnimatorRelay`를 `Visual`에 붙이고, `PlayerController`에 `UseRootMotion`과 루트 이동 처리를 더한다.
4. `Roll` 액션과 `RollPressed`를 만들고 `RootMotionTester`로 구르기를 시험한다. 벽에 바짝 붙어 벽 쪽으로 굴러 막히는지 확인한다.
5. `Walking_A`와 `Running_A`에 `Footstep` 이벤트를 발마다 단다.
6. `PlayerAnimation`에서 이벤트를 구독하고 Animator Relay 칸에 `Visual`을 넣어 Console에 찍히는지 보고, 11-7의 가중치 검사를 넣어 두 번 찍히는 것을 막는다. Run Speed는 5.5로 되돌린다.
7. 확인이 끝나면 `RootMotionTester`를 떼고 스크립트 파일도 지운다. 구르기는 Chapter 12에서 상태 머신으로 다시 만든다.

## 연습문제

### 1. 이동 방식 고르기

아래 동작을 코드 이동과 루트 모션 중 무엇으로 움직일지 고르고 이유를 쓰세요.

- 입력: 달리기, 앞으로 크게 내딛는 대검 내려찍기, 사다리 오르기

<details><summary>정답</summary>

달리기는 조작에 바로 반응해야 하므로 코드 이동입니다. 내려찍기는 동작의 내딛는 거리와 몸이 딱 맞아야 하므로 루트 모션입니다. 사다리는 손발이 가로대에 맞아야 하므로 루트 모션이 어울립니다.

</details>

### 2. ConsumeRootDelta 호출 생략

`PlayerController`에서 루트 모션을 쓰지 않을 때 `ConsumeRootDelta()`를 부르지 않으면 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

루트 모션을 쓰지 않는 동안 나온 루트 이동이 비워지지 않고 쌓여 있다가, `UseRootMotion`을 켜는 순간 한꺼번에 적용되어 캐릭터가 튀어 나갑니다. 이 게임의 걷기와 달리기는 루트 이동이 0이라 쌓이는 값이 없습니다. 하지만 구르기 동작이 끝나기 전에 `UseRootMotion`을 끄면 남은 이동이 쌓였다가 다음 구르기의 첫 프레임에 튀어나옵니다.

</details>

### 3. 이벤트 함수 이름 오타

이벤트의 Function 칸에 `AnimEvnet`처럼 이름을 잘못 적으면 어떻게 되는지, 어디서 알 수 있는지 쓰세요.

<details><summary>정답</summary>

이름이 틀리면 받을 함수를 찾지 못해 이벤트 순간마다 Console에 "has no receiver" 오류가 찍힙니다.

</details>

---

[<< 이전 문서](./10-locomotion-blend-tree.md) / [다음 문서 >>](./12-state-machine-roll.md)

[상위 문서로 돌아가기](./README.md)

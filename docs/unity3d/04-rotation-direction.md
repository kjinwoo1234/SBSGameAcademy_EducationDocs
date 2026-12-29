# Chapter 04 3D 회전과 방향

## 학습 목표

- Inspector의 Rotation 세 값이 각각 어느 축으로 도는지 말할 수 있다.
- `transform.Rotate`로 오브젝트를 돌리고, 자기 축과 월드 축으로 도는 차이를 구분할 수 있다.
- `transform.forward`로 오브젝트가 바라보는 방향을 얻어 그쪽으로 움직일 수 있다.
- `Quaternion.LookRotation`과 `Quaternion.RotateTowards`로 목표를 천천히 바라보게 만들 수 있다.

## 본문

### 04-1 Rotation 세 값

2D 과정에서 기사는 Rotation y를 0과 180으로 바꿔 좌우만 뒤집었습니다. 3D 캐릭터는 모든 방향을 볼 수 있어야 합니다. Inspector의 Rotation에는 x, y, z 세 값이 있고, 각각 **그 축을 꼬챙이 삼아 도는 각도(도)** 입니다.

| 값 | 꼬챙이 축 | 사람으로 치면 | 쓰는 곳 |
|---|---|---|---|
| Rotation x | 옆으로 꽂은 축 | 고개를 끄덕인다 | 카메라가 위아래를 본다 |
| Rotation y | 위로 꽂은 축 | 고개를 좌우로 돌린다 | 캐릭터가 걸어갈 방향을 본다 |
| Rotation z | 앞으로 꽂은 축 | 고개를 옆으로 갸웃한다 | 비행기가 기운다 |

땅 위를 걷는 캐릭터는 거의 **Rotation y만** 바꿉니다. x나 z가 바뀌면 캐릭터가 앞으로 고꾸라지거나 옆으로 눕습니다. Hierarchy에서 `Adventurer`를 고르고 Rotate 도구(`E`)를 켜면 축마다 색이 같은 원이 나타나고, 초록 원을 끌면 Rotation y만 바뀝니다.

![Rotate 도구가 켜진 모험가: 1 빨강 원(x축), 2 초록 원(y축), 3 파랑 원(z축), 4 초록 원을 끌어 Rotation y만 바뀐 Inspector](./img/04-rotate-gizmo.png)

### 04-2 Euler 각과 Quaternion

Inspector의 세 각도를 **Euler 각**(오일러 각)이라고 합니다. 사람이 읽기 쉽지만, 세 축을 차례로 돌리는 방식이라 특정 각도에서 두 축이 겹쳐 한 방향으로 돌릴 수 없게 되는 문제가 있습니다. 그래서 Unity는 속으로는 회전을 **Quaternion**(쿼터니언)이라는 다른 형태로 저장합니다. 숫자 네 개로 된 형태인데, 그 숫자를 직접 읽거나 고칠 일은 없습니다.

코드에서 회전을 다룰 때 알아 둘 것은 아래 세 가지뿐입니다.

| 할 일 | 코드 |
|---|---|
| 각도로 회전 만들기 | `Quaternion.Euler(0f, 90f, 0f)` |
| 회전을 오브젝트에 넣기 | `transform.rotation = 회전;` |
| 회전 두 개 합치기 | `회전A * 회전B` (A만큼 돈 다음, 그 상태의 자기 축으로 B만큼 더 돈다) |

2D 과정에서 기사를 뒤집을 때 쓴 `Quaternion.Euler(0f, 180f, 0f)`가 바로 첫 줄입니다. `transform.rotation`에 각도 숫자를 바로 넣을 수는 없고, 항상 `Quaternion`으로 만들어 넣는다고 기억하세요.

### 04-3 transform.Rotate로 돌리기

계속 빙글빙글 도는 보석을 만들어 봅니다. `Assets/_Lantern/Scripts`에 `Spinner` 스크립트를 만들고, `Sandbox` 씬에 Cube를 하나 두어 붙입니다.

```csharp
using UnityEngine;

public class Spinner : MonoBehaviour
{
    [SerializeField] float degreesPerSecond = 90f;

    void Update()
    {
        transform.Rotate(0f, degreesPerSecond * Time.deltaTime, 0f);
    }
}
```

#### 코드 해석

- `transform.Rotate(x, y, z)`: 지금 회전에서 x, y, z축으로 주어진 각도만큼 **더** 돕니다. `transform.position +=`이 위치를 더했던 것처럼, 회전을 조금씩 더합니다.
- `degreesPerSecond * Time.deltaTime`: 1초에 90도, 즉 4초에 한 바퀴 돕니다. 2D 과정에서 배운 대로 시간에 따라 바뀌는 값에는 `Time.deltaTime`을 곱합니다.

실행하면 상자가 제자리에서 돕니다. 이번에는 Inspector에서 상자의 Rotation z를 30으로 기울이고 다시 실행해 봅니다. 상자가 **기운 채로 자기 몸통을 꼬챙이 삼아** 돕니다. `Rotate`는 기본으로 **오브젝트 자신의 축**(Local)으로 돌리기 때문입니다.

월드의 위쪽 축을 꼬챙이로 쓰고 싶으면 마지막에 `Space.World`를 넘깁니다.

```csharp
transform.Rotate(0f, degreesPerSecond * Time.deltaTime, 0f, Space.World);
```

| 형태 | 꼬챙이 축 | 기운 상자는 |
|---|---|---|
| `Rotate(…)` 또는 `Rotate(…, Space.Self)` | 오브젝트 자신의 축 | 자기 몸통을 축으로 돈다 |
| `Rotate(…, Space.World)` | 월드의 x, y, z축 | 기운 채로 바닥과 수직인 축을 중심으로 돈다 |

Chapter 03의 툴바 **Global / Local** 버튼이 바로 이 차이를 보여 줍니다. Local로 두면 기즈모가 오브젝트를 따라 기울고, Global로 두면 늘 월드 축을 가리킵니다.

### 04-4 바라보는 방향으로 움직이기

오브젝트가 돌면 "앞"도 바뀝니다. 그 앞 방향은 `transform.forward`로 얻습니다. 오브젝트의 파랑 화살표(Local 모드)가 가리키는 방향이고 길이는 1입니다.

| 이름 | 뜻 |
|---|---|
| `transform.forward` | 이 오브젝트의 앞(+z) |
| `transform.right` | 이 오브젝트의 오른쪽(+x) |
| `transform.up` | 이 오브젝트의 위(+y) |
| `Vector3.forward` | 월드의 앞. 오브젝트가 돌아도 늘 (0, 0, 1) |

차이를 보려고 돌면서 앞으로 나아가는 스크립트를 만듭니다. Cube의 Rotation z를 0으로 되돌리고 `Spinner`를 떼고 `Wanderer` 스크립트를 붙입니다.

```csharp
using UnityEngine;

public class Wanderer : MonoBehaviour
{
    [SerializeField] float moveSpeed = 2f;
    [SerializeField] float turnSpeed = 45f;

    void Update()
    {
        transform.Rotate(0f, turnSpeed * Time.deltaTime, 0f);
        transform.position += transform.forward * (moveSpeed * Time.deltaTime);
    }
}
```

#### 코드 해석

- 매 프레임 조금 돌고, 돈 뒤의 앞 방향으로 조금 나아갑니다. 그래서 상자가 바닥에 큰 원을 그리며 돕니다.
- `transform.forward`를 `Vector3.forward`로 바꿔 실행해 보세요. 상자는 돌기는 하지만 늘 월드의 +z로만 곧게 갑니다.

### 04-5 목표 바라보기

적이 플레이어를 바라보거나, 포탑이 목표를 겨누는 일은 3D 게임에서 아주 흔합니다. "여기서 저기를 보는 회전"은 `Quaternion.LookRotation`이 만들어 줍니다. 여기에 넘길 **방향**은 두 위치를 빼서 얻습니다.

```text
방향 = 목표 위치 - 내 위치
```

2D 과정에서 마법사가 화염구를 기사 쪽으로 겨눌 때 쓴 것과 같은 뺄셈입니다. 이번에는 결과가 `Vector3`입니다.

앞에서 쓴 Cube는 `Wanderer`의 체크를 꺼서 멈춰 둡니다. 켜 두면 돌아다니다가 포탑과 겹칩니다. Cylinder 하나를 만들어 이름을 `Turret`으로 짓고, `Adventurer`와 겹치지 않게 Position을 (3.6, 1, -2)에 둡니다. 높이가 2미터라 Position y가 1이어야 바닥 위에 섭니다. Cylinder는 위아래 축을 중심으로 둥근 모양이라 혼자서는 돌아도 눈에 보이지 않습니다. 그래서 Cube 하나를 `Turret`의 자식으로 넣어 앞(+z)으로 튀어나온 포신을 만듭니다. 포신은 Position (0, 0.5, 0.6), Scale (0.2, 0.2, 1)입니다. 그다음 `Turret`에 아래 `LookAtTarget`을 붙입니다. **Target** 칸에는 Chapter 03의 `Adventurer`를 끌어다 놓습니다.

```csharp
using UnityEngine;

public class LookAtTarget : MonoBehaviour
{
    [SerializeField] Transform target;
    [SerializeField] float turnSpeed = 180f;

    void Update()
    {
        Vector3 toTarget = target.position - transform.position;
        toTarget.y = 0f;

        if (toTarget.sqrMagnitude < 0.0001f)
            return;

        Quaternion look = Quaternion.LookRotation(toTarget);
        transform.rotation = Quaternion.RotateTowards(transform.rotation, look, turnSpeed * Time.deltaTime);
    }
}
```

#### 코드 해석

- `toTarget.y = 0f`: 높이 차이를 지웁니다. 지우지 않으면 목표가 높은 곳에 있을 때 포탑이 뒤로 젖혀집니다. 바닥 위의 캐릭터를 돌릴 때는 거의 항상 이렇게 **바닥 평면으로 눌러** 씁니다.
- `sqrMagnitude`: 벡터 길이의 제곱입니다. 길이가 거의 0이면, 즉 목표가 바로 발밑이면 바라볼 방향이 없으므로 아무것도 하지 않습니다. 길이 대신 제곱을 쓰는 것은 제곱근 계산을 아끼려는 흔한 습관입니다.
- `Quaternion.LookRotation(방향)`: 그 방향을 앞(+z)으로 삼는 회전을 만듭니다.
- `Quaternion.RotateTowards(지금, 목표, 최대각)`: 지금 회전에서 목표 회전 쪽으로 최대 `최대각`도까지만 돌린 회전을 돌려줍니다. 매 프레임 부르면 1초에 180도씩 천천히 돌아갑니다. 한 번에 휙 돌리고 싶으면 `transform.rotation = look;`만 쓰면 됩니다.

실행한 뒤 Hierarchy에서 `Adventurer`를 고르고 Scene 뷰에서 Move 도구(`W`)로 이리저리 끌어 보면 포탑이 늦게 따라 돌아봅니다. 자식인 `Visual`을 골라 끌면 `Adventurer`의 위치는 그대로라 포탑이 돌지 않습니다.

| 함수 | 돌아가는 방식 | 이럴 때 |
|---|---|---|
| `RotateTowards` | 1초에 정해진 각도씩 일정하게 | 캐릭터 회전, 포탑. 속도가 예측 가능하다 |
| `Quaternion.Slerp(지금, 목표, 비율)` | 남은 각도의 일정 비율씩. 처음엔 빠르고 끝에서 느려진다 | 카메라처럼 부드럽게 멈춰야 하는 것 |

`Slerp`로 바꾸려면 `RotateTowards` 줄을 아래처럼 고칩니다. 비율 `5f * Time.deltaTime`은 한 프레임에 남은 각도의 몇 분의 일만큼 도는지를 뜻하므로, 멀리 있을 때는 크게 돌고 목표에 가까워질수록 조금씩 돕니다.

```csharp
transform.rotation = Quaternion.Slerp(transform.rotation, look, 5f * Time.deltaTime);
```

### 04-6 따라하기 — 돌고, 걷고, 바라보기

1. `Sandbox` 씬에 Cube를 두고 `Spinner`를 붙여 돌린다. Rotation z를 30으로 기울여 `Space.Self`와 `Space.World`를 번갈아 실행해 본다.
2. Cube의 Rotation z를 0으로 되돌리고 `Spinner`를 떼고 `Wanderer`를 붙여 원을 그리며 걷게 한다. `transform.forward`와 `Vector3.forward`를 바꿔 차이를 본다.
3. Cube의 `Wanderer`를 끄고, Cylinder로 `Turret`을 만들어 Position (3.6, 1, -2)에 두고 Cube 하나를 자식으로 넣어 앞(+z)으로 튀어나온 포신을 만든다. 포신 Position (0, 0.5, 0.6), Scale (0.2, 0.2, 1).
4. `Turret`에 `LookAtTarget`을 붙이고 Target에 `Adventurer`를 넣는다.
5. 실행 중 Hierarchy에서 `Adventurer`를 고르고 Scene 뷰에서 끌어 포탑이 포신을 돌려 따라오는지 확인한다.
6. `toTarget.y = 0f;` 줄을 잠시 지우고 `Adventurer`를 높이 들어 올려 포탑이 젖혀지는지 본 뒤 되돌린다.

"방향 = 목표 - 나", "바닥 평면으로 누르기", "`RotateTowards`로 천천히 돌기"는 플레이어 회전(Chapter 07), 적 AI(Chapter 20), 보스(Chapter 21)에서 다시 씁니다.

## 연습문제

### 1. 오른쪽으로 돌아서기

캐릭터가 지금 바라보는 방향에서 오른쪽으로 90도 한 번에 돌아서게 하는 코드를 `transform.rotation = …;` 한 줄로 쓰세요.

<details><summary>정답</summary>

```csharp
transform.rotation = transform.rotation * Quaternion.Euler(0f, 90f, 0f);
```

지금 회전에 y축 90도 회전을 곱해 더합니다. `transform.Rotate(0f, 90f, 0f);`도 같은 결과입니다. 지금 Rotation y가 0일 때만 `transform.rotation = Quaternion.Euler(0f, 90f, 0f);`로 써도 같습니다.

</details>

### 2. 게처럼 옆걸음질

04-4의 `Wanderer`를 고쳐, 돌지 않고 바라보는 방향의 **오른쪽**으로 게처럼 옆걸음질하게 만드세요. 바꾼 `Update`를 쓰세요.

<details><summary>정답</summary>

```csharp
void Update()
{
    transform.position += transform.right * (moveSpeed * Time.deltaTime);
}
```

`Rotate` 줄을 지워 돌지 않게 하고, `transform.forward`를 `transform.right`로 바꿉니다.

</details>

### 3. 높이 차이 지우기

04-5의 `LookAtTarget`에서 `toTarget.y = 0f;`를 지우면 어떤 일이 생기는지, 그리고 그렇게 하는 편이 오히려 맞는 경우를 하나 쓰세요.

<details><summary>정답</summary>

높이 차이만큼 위아래로도 기울어 목표를 바라봅니다. 목표가 높으면 포탑이 뒤로 젖혀지고, 낮으면 앞으로 숙여집니다. 하늘을 나는 적을 겨누는 대포처럼 위아래도 봐야 하는 것에는 이쪽이 맞습니다.

</details>

---

[<< 이전 문서](./03-import-3d-model.md) / [다음 문서 >>](./05-character-controller.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 13 타일맵 충돌

## 학습 목표

- Tilemap Collider 2D와 Composite Collider 2D로 타일맵에 충돌을 붙일 수 있다.
- 그림용 타일맵과 충돌용 타일맵을 나누는 이유를 설명하고, 충돌 전용 타일맵을 만들 수 있다.
- Polygon Collider 2D로 계단 위에 경사로 충돌을 직접 그릴 수 있다.
- 경사에서 미끄러지거나 튀어 오르는 문제를 바닥에 붙이기로 해결할 수 있다.

## 본문

### 13-1 Tilemap Collider 2D

Chapter 07에서 바닥 사각형에 Box Collider 2D를 붙였듯이, 타일맵에도 콜라이더를 붙입니다. 타일맵 전용 콜라이더인 **Tilemap Collider 2D**는 칠해진 칸마다 충돌 모양을 자동으로 만들어 줍니다.

1. `Grid/Level`을 선택하고 `Tilemap Collider 2D`를 붙인다.
2. 실행하면 기사가 타일 바닥 위에 선다. 아직 `Level`의 Layer가 `Ground`가 아니라서 바닥 판정이 되지 않아 점프는 되지 않는다. Layer는 13-2에서 바꾼다.

그런데 바닥을 달리다 보면 가끔 뭔가에 걸려 덜컥 멈춥니다. 칸마다 따로 만든 네모가 나란히 붙어 있어서, 그 이음매의 아주 작은 틈에 캡슐 모서리가 걸리기 때문입니다. 칸이 수천 개면 물리 계산도 그만큼 무거워집니다.

### 13-2 Composite Collider 2D로 합치기

**Composite Collider 2D**는 여러 콜라이더를 **하나의 큰 모양으로 합쳐** 줍니다. 이음매가 사라지고 계산도 가벼워집니다.

1. `Level`에 `Composite Collider 2D`를 붙인다. 함께 필요한 `Rigidbody 2D`가 자동으로 붙는다.
2. 붙은 Rigidbody 2D의 **Body Type**을 `Static`으로 바꾼다. 바닥은 움직이지 않으므로 물리 엔진이 계산하지 않게 한다.
3. Tilemap Collider 2D의 **Composite Operation**을 `Merge`로 둔다. "이 콜라이더를 합치기에 넣는다"는 뜻이다.
4. `Level`의 Layer를 `Ground`로 바꾼다. Chapter 08의 바닥 판정이 이 레이어만 보기 때문이다.

### 13-3 그림과 충돌 나누기

완성본은 한 걸음 더 나아가 **그림용 타일맵과 충돌용 타일맵을 따로** 둡니다. `Level`, `LevelFront`에는 콜라이더를 붙이지 않고, 그림이 없는 `Collision` 타일맵에만 콜라이더를 붙입니다.

이유는 이 타일셋의 시점에 있습니다. 바닥 그림은 위에서 비스듬히 내려다본 모습이라 바닥 **윗면이 그림에 보입니다**. 그림 모양대로 충돌을 만들면 기사가 윗면 그림의 맨 위 끝을 밟아 바닥 위에 둥 떠 보입니다. 사람 눈에는 윗면 안쪽을 밟아야 자연스럽습니다. 또 바닥 조각마다 윗면 높이가 1픽셀씩 달라, 그림 모양 그대로면 이음매에 걸립니다.

그래서 충돌용 타일맵에는 **각 기둥의 맨 윗칸을 빼고** 네모 타일을 깝니다. 그러면 충돌의 윗면이 그림의 윗면보다 한 칸(16픽셀) 아래, 즉 윗면 그림 안쪽에 옵니다.

![완성본의 Collision 타일맵: 1 Hierarchy의 Collision, 2 바닥 윗면 그림 안쪽에 있는 충돌 테두리(흰 선), 3 Rigidbody 2D Static, 4 Tilemap Collider 2D의 Composite Operation Merge, 5 Composite Collider 2D](./img/13-collision-tilemap.png)

1. `Grid` 아래에 `Collision` 타일맵을 만든다. Layer는 `Ground`로 둔다.
2. `Collision`에 Tilemap Collider 2D(Composite Operation `Merge`), Composite Collider 2D, Rigidbody 2D(`Static`)를 붙인다.
3. [Bastion 완성본 저장소](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyBastion)의 `ch13` 태그에서 `Assets/_Bastion/Art/Tiles`에 있는 `collision.png`와 `Collision` 폴더를 `.meta` 파일까지 함께 내 프로젝트의 같은 위치로 복사한다. 한 칸을 꽉 채우는 16×16 네모 그림과, 그 그림으로 만든 타일 `collision_0_0`이다.
4. 타일 `collision_0_0`을 팔레트의 빈칸에 끌어다 놓고, Active Tilemap을 `Collision`으로 바꿔 바닥 기둥의 맨 윗칸 아래부터 칠한다.
5. 다 칠했으면 `Collision`의 **Tilemap Renderer**는 체크를 꺼서 화면에 그리지 않는다. 완성본은 아예 컴포넌트를 지워서 위 그림에는 Tilemap Renderer가 보이지 않는다.
6. 13-1과 13-2에서 `Level`에 붙였던 Tilemap Collider 2D, Composite Collider 2D, Rigidbody 2D는 떼어 낸다.

> 완성본에는 `Level`이나 `LevelFront`를 칠할 때마다 위 규칙대로 `Collision`을 자동으로 다시 만드는 에디터 스크립트(`Scripts/Editor/LevelCollisionBuilder.cs`)가 있습니다. 손으로 칠해 원리를 익힌 뒤, 이 파일을 내 프로젝트의 같은 위치로 복사하면 충돌 칠하기를 생략할 수 있습니다. 이 스크립트는 `Assets/_Bastion/Art/Tiles/Collision/collision_0_0.asset` 타일로 충돌을 깔기 때문에 타일의 폴더와 이름이 같아야 합니다. 복사한 뒤 `Level`이나 `LevelFront`를 칠하면 그때마다 `Collision`을 모두 지우고 새로 채우므로, `Collision`에 손으로 칠한 내용은 남지 않습니다. 에디터 스크립트는 게임이 아니라 **에디터 작업을 자동화하는 코드**로, `Editor` 폴더에 두면 완성된 게임에는 들어가지 않습니다.

### 13-4 경사로

계단 그림 위를 걸어 오르려 하면, 칸 단위로 깐 충돌은 계단 모양이라 턱에 막힙니다. 이럴 때는 경사면을 직접 그립니다.

1. `Level`에 3×3 바닥 덩어리 세 개를 나란히 칠하되, 첫 덩어리는 앞 바닥과 같은 높이에 두고 그다음부터 한 칸씩 높여 계단을 만든다. 덩어리 아래는 어둠 타일로 채우고, `Collision`에도 기둥마다 맨 윗칸을 빼고 충돌 타일을 칠한다. Tilemap Renderer를 껐다면 칠하는 동안만 다시 켠다.
2. `Grid` 아래에 빈 오브젝트 `Ramp`를 만들고 Layer를 `Ground`로 둔다.
3. `Polygon Collider 2D`를 붙이고 **Edit Collider** 버튼을 누른다.
4. Scene 뷰에서 점을 끌어 삼각형을 만든다. 첫 덩어리의 왼쪽 끝, 셋째 덩어리의 왼쪽 끝, 그 바로 아래 모서리를 잇는다. 앞의 두 점은 그림의 윗면이 아니라 `Collision`의 윗면 높이에 맞춘다. 그러면 가로 6칸에 높이 2칸인 완만한 경사가 된다. 선 위를 누르면 점이 추가되고, `Ctrl`을 누른 채 점을 누르면 지워진다.

![계단 위에 그린 Ramp의 경사 삼각형 충돌(흰 선)](./img/13-ramp-polygon.png)

### 13-5 경사에서 붙어 다니기

경사로를 만들고 걸어 보면 세 가지 문제가 생깁니다. 경사에서 멈추거나 경사에 내려앉으면 바로 서지 못하고 조금 밀려나고, 내려갈 때는 경사면에서 살짝 떠서 통통 튑니다. 올라갈 때는 세로 속도가 위쪽이라 점프한 것으로 보고 `IsGrounded`가 `false`가 됩니다. 그대로 점프하면 코요테 시간이 지난 뒤라 지상 점프 대신 낮은 공중 점프가 나갑니다. 바닥에 서 있을 때는 중력을 주지 않는데(Chapter 09), 경사면 위에서는 물리 엔진이 남은 속도를 비스듬히 바꾸기 때문입니다.

해결 방법은 **지상에서는 속도를 경사에 맞춰 직접 정하는 것**입니다. 가로 속도가 없으면 세로 속도까지 0으로 지워 바로 서게 하고, 움직이는 중에는 경사를 따라 나아가면서 바닥 쪽으로 약하게 누릅니다. 바닥에서 떠났는지도 위로 움직이는지가 아니라 **바닥에서 멀어지는지**로 판단합니다. 두 가지 모두 바닥의 기울기를 알아야 하므로, Chapter 08에서 바닥인지 확인할 때 쓴 법선을 기억해 둡니다.

`PlayerMovementData`의 Ground Check 묶음에 수치를 하나 추가합니다.

```csharp
[Tooltip("지상에서 이동 중 바닥(경사 포함)에 붙어 있게 바닥 쪽으로 누르는 속도")]
[Min(0f)] public float GroundStickSpeed = 4f;
```

`PlayerController`의 `groundHits` 필드 아래에 밟고 있는 바닥의 법선을 담을 필드를 추가합니다.

```csharp
Vector2 groundNormal = Vector2.up;
```

`UpdateGrounded`에서 바닥을 찾으면 법선을 기억하고, 위로 움직이는지 보던 조건을 바꿉니다.

```csharp
if (groundHits[i].normal.y > 0.7f)
{
    IsGrounded = true;
    groundNormal = groundHits[i].normal;
    break;
}
```

```csharp
// 바닥에서 빠르게 멀어지는 중이면 점프한 것이므로 접지로 처리하지 않는다.
if (IsGrounded && Vector2.Dot(body.linearVelocity, groundNormal) > 3f)
    IsGrounded = false;
```

바닥에 붙이는 함수를 추가하고, 바닥에 있을 때 부릅니다.

```csharp
void FixedUpdate()
{
    UpdateGrounded();

    if (IsGrounded)
    {
        ApplyHorizontalMovement(data.GroundAcceleration, data.GroundDeceleration);
        StickToGround();
    }
    else
    {
        ApplyHorizontalMovement(data.AirAcceleration, data.AirDeceleration);
        ApplyGravity();
    }
}

/// <summary>
/// 지상에서는 중력을 누적하지 않는다. 가만히 있으면 속도 0 (경사에서 밀려나지 않음),
/// 움직이는 중에는 경사를 따라 나아가면서 바닥 쪽으로 약하게 눌러 떨어지지 않게 한다.
/// </summary>
void StickToGround()
{
    float speed = body.linearVelocity.x;
    if (Mathf.Abs(speed) <= 0.01f)
    {
        body.linearVelocity = Vector2.zero;
        return;
    }

    Vector2 alongGround = new Vector2(groundNormal.y, -groundNormal.x);
    body.linearVelocity = alongGround * speed - groundNormal * data.GroundStickSpeed;
}
```

#### 코드 해석

- **`Vector2.Dot(a, b)`**: 두 벡터의 **내적**입니다. 법선은 길이가 1이므로, 속도와 법선의 내적은 바닥에서 멀어지는 방향의 속도입니다. 바닥을 따라 움직이면 오르막이든 내리막이든 0이고, 위로 뛰면 양수입니다. 그래서 오르막을 달리는 동안에도 `IsGrounded`가 `true`로 남습니다.
- `> 3f`: 경사가 평지로 바뀌는 꼭대기에서는 바닥의 방향이 갑자기 달라져, 달리기만 해도 내적이 잠깐 2 남짓까지 커집니다. 점프하면 오르막에서도 13이 넘으므로 그 사이의 3을 기준으로 두면 꼭대기를 지나는 것과 점프가 구분됩니다.
- `Mathf.Abs(speed) <= 0.01f`: 가로 속도가 거의 없으면 남아 있던 세로 속도까지 0으로 지워 경사에서도 바로 섭니다.
- `alongGround`: 법선을 시계 방향으로 90도 돌린 벡터로, 바닥을 따라 오른쪽을 가리킵니다. 여기에 가로 속도를 곱하면 경사를 따라 나아갑니다. 평지에서는 법선이 (0, 1)이라 `alongGround`가 (1, 0)이 되어 지금까지와 같습니다.
- `- groundNormal * data.GroundStickSpeed`: 바닥 쪽으로 4만큼 누릅니다. 바닥이 막고 있어 실제로 파고들지 않고, 내리막에서 바닥을 떠나지 않습니다.
- 점프하는 순간에는 `Jump()`가 세로 속도를 위로 바꿉니다. 다음 물리 단계에서 `UpdateGrounded()`는 바닥에서 빠르게 멀어지는 중이면 `IsGrounded`를 `false`로 두므로 공중 처리로 넘어가고, 바닥에 붙이는 힘이 점프를 막지 않습니다.

완성본의 `PlayerController`는 법선을 쓰지 않는 이전 코드라, 비교하면 `UpdateGrounded`와 `StickToGround`가 이 본문과 다릅니다. 본문의 코드를 씁니다.

### 13-6 따라하기 — 걸을 수 있는 레벨

1. `Collision` 타일맵을 만들어 Tilemap Collider 2D, Composite Collider 2D, Rigidbody 2D를 붙이고, 그림 바닥의 윗칸을 뺀 자리에 충돌 타일을 칠한다.
2. 실행해 기사가 바닥 윗면 그림 안쪽을 밟는지, 이음매에서 걸리지 않는지 확인한다.
3. 바닥 덩어리를 한 칸씩 높여 계단을 만들고, 그 위에 `Ramp`를 만들어 경사로를 그린다.
4. 13-5대로 `GroundStickSpeed`, `groundNormal`, `StickToGround`를 추가하고 `UpdateGrounded`를 고친다. 경사에서 멈추면 밀리지 않고 바로 서는지, 내려갈 때 튀지 않는지, 달려 올라가다 뛰어도 평지에서처럼 높이 뛰는지 확인한다.
5. Chapter 11의 구덩이에 떨어지면 끝없이 떨어지는지 확인한다. 떨어졌을 때 다시 시작하는 처리는 Chapter 29에서 만든다.

레벨을 걸어 다닐 수 있게 되었습니다. 기사가 화면 밖으로 나가도 카메라가 따라가게 하는 방법은 Chapter 14에서 다룹니다.

## 연습문제

### 1. 콜라이더 합치기

Tilemap Collider 2D만 쓸 때와 Composite Collider 2D로 합칠 때의 차이를 두 가지 쓰세요.

<details><summary>정답</summary>

- 합치면 칸 사이 이음매가 없어져 캡슐 모서리가 걸리지 않습니다.
- 칸마다 있던 충돌 모양이 하나로 합쳐져 물리 계산이 가벼워집니다.

</details>

### 2. 충돌 타일의 위치

충돌 타일을 각 기둥의 맨 윗칸을 빼고 까는 이유를 "윗면"이라는 말을 넣어 쓰세요.

<details><summary>정답</summary>

비스듬히 내려다본 시점이라 바닥 윗면이 그림에 보입니다. 충돌을 한 칸 아래에 두면 기사가 윗면 그림의 맨 위 끝이 아니라 윗면 그림 안쪽을 밟아 자연스럽게 보입니다.

</details>

### 3. 경사에서 멈춰 서기

경사에서 멈췄을 때 남은 세로 속도 때문에 밀려나지 않고 바로 서는 것은 `StickToGround`의 어느 부분 덕분인지 쓰세요.

<details><summary>정답</summary>

`Mathf.Abs(speed) <= 0.01f`일 때, 즉 가로 속도가 거의 0일 때 `body.linearVelocity`를 `Vector2.zero`로 두는 부분입니다.

</details>

---

[<< 이전 문서](./12-sorting-decoration.md) / [다음 문서 >>](./14-camera.md)

[상위 문서로 돌아가기](./README.md)

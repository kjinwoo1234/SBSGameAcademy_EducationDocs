# Chapter 27 3D 파티클로 타격·폭발 이펙트

> 이 장은 Chapter 18과 Chapter 25를 마친 뒤 언제 해도 됩니다. Chapter 17의 `WeaponHitbox`와 Chapter 18의 `Projectile`, `Fireball` 프리팹에 이펙트를 붙입니다. 마지막 소절 27-12는 Chapter 21까지 마친 뒤에 합니다.

## 학습 목표

- 2D 과정의 Particle System 모듈을 바탕으로, 3D에서 달라지는 모양, 그리는 방식, 회전, 머티리얼을 설명할 수 있다.
- Burst와 Cone 모양으로 칼이 맞은 자리에서 맞은 방향으로 튀는 불꽃을 만들 수 있다.
- 여러 Particle System을 한 프리팹으로 묶어 화염구 폭발을 만들고, Stop Action으로 다 끝나면 스스로 지워지게 할 수 있다.
- 만든 이펙트를 칼 타격과 화염구 명중에 연결할 수 있다.

## 본문

### 27-1 2D 파티클과 무엇이 다른가

2D 과정 Chapter 24에서 Particle System으로 모여드는 예고 입자를 만들었습니다. Main, Emission, Shape, Velocity over Lifetime, Color over Lifetime, Size over Lifetime, Renderer 모듈은 3D에서도 이름과 뜻이 같습니다. 처음 보는 칸이 나오면 그 장의 모듈 표를 다시 봅니다.

달라지는 것은 **카메라가 돌아간다**는 한 가지에서 나옵니다. 2D 과정의 카메라는 늘 정면에서 평평하게 비췄으므로, 입자가 납작한 그림이어도 티가 나지 않았습니다. 3D 카메라는 Chapter 06에서 만든 대로 캐릭터 둘레를 빙 돕니다.

| 구분 | 2D 과정 Chapter 24 | 이 장 |
|---|---|---|
| 퍼지는 모양 | Circle. 평면 위 원 | Sphere, Hemisphere, Cone 같은 입체 모양 |
| 방향 | 화면 안에서만 | 이펙트의 **회전**이 입자가 나가는 쪽을 정한다 |
| 입자 그림 | 정면만 보면 됐다 | 판이 늘 카메라를 보게(Billboard) 하거나, 속도 방향으로 늘이거나, 입체 모델(Mesh)을 쓴다 |
| 회전 | Start Rotation 하나. 화면 안에서 돈다 | 입체 모델이면 **3D Start Rotation**으로 x, y, z를 따로 돌린다 |
| 머티리얼 | `Sprite-Unlit-Default` | URP의 `Particles/Unlit` 셰이더로 만든 머티리얼 |
| 앞뒤 순서 | Order in Layer | 카메라와의 거리. 같은 자리에 겹칠 때만 Order in Layer |

한 번에 터지고 사라지는 이펙트를 두 개 만듭니다. 칼이 맞은 자리에서 튀는 **불꽃**과 화염구가 터지는 **폭발**입니다.

### 27-2 이펙트용 머티리얼

입자에 입힐 머티리얼부터 만듭니다. 2D 과정처럼 스프라이트 머티리얼을 쓰면 3D 빛과 순서가 맞지 않으므로, URP의 파티클 셰이더를 씁니다. 입자는 거의 모두 뒤가 비치는 반투명 물체라서, Chapter 25에서 본 대로 불투명과 하늘을 다 그린 뒤 `DrawTransparentObjects` 단계에서 그려집니다.

반투명에도 섞는 방법이 두 가지 있습니다.

| Blending Mode | 섞는 방법 | 어울리는 것 |
|---|---|---|
| Alpha | 뒤의 색을 불투명한 만큼 **덮는다** | 연기, 먼지 |
| Additive | 뒤의 색에 밝기를 **더한다**. 겹칠수록 밝아지고, 검은 부분은 보이지 않는다 | 불꽃, 불, 마법 빛 |

1. `_Lantern/Materials`에 `FX` 폴더를 만들고 `M_FX_Spark` 머티리얼을 만든다.
2. **Shader**를 `Universal Render Pipeline/Particles/Unlit`으로 바꾼다.
3. **Surface Type**을 `Transparent`, **Blending Mode**를 `Additive`로 둔다.
4. **Base Map** 왼쪽의 작은 그림 칸 옆 동그라미를 눌러 그림 고르기 창을 열고, 검색 칸에 `Default-Particle`을 적어 고른다. 가운데가 밝고 가장자리로 갈수록 흐려지는 동그란 그림이다.
5. 같은 방법으로 `M_FX_Smoke`를 만들되 **Blending Mode**를 `Alpha`로 둔다.

![이펙트 머티리얼: 1 Shader 칸의 Universal Render Pipeline/Particles/Unlit, 2 Surface Type Transparent, 3 Blending Mode Additive, 4 Base Map 칸의 Default-Particle 그림](./img/27-fx-materials.png)

`Particles/Unlit`은 이름처럼 빛을 받지 않습니다. 불과 불꽃은 스스로 빛나는 것이니 잘 맞습니다. 연기는 어두운 숲에서 너무 밝아 보일 수 있으므로 입자 색을 어두운 회색으로 둡니다. 연기가 등불 빛을 받게 하고 싶으면 `Particles/Simple Lit` 셰이더를 씁니다.

### 27-3 Burst로 한 번에 터뜨리기

2D 과정의 예고 입자는 `Rate over Time 110`으로 1초에 110개씩 **계속** 뿜었습니다. 칼이 맞는 순간의 불꽃은 계속 나오면 안 되고 **한순간에 한 움큼** 나와야 합니다. 정해진 순간에 정해진 개수를 한꺼번에 뿜는 것을 **Burst**라고 합니다.

1. `_Lantern/Prefabs`에 `FX` 폴더를 만든다.
2. Hierarchy의 **+ > Effects > Particle System**으로 만들고 이름을 `FX_SwordSpark`로 짓는다.
3. **Main**: Duration `0.3`, **Looping 끄기**, Start Lifetime `0.15 ~ 0.35`, Start Speed `4 ~ 9`, Start Size `0.03 ~ 0.06`, Start Color 연한 노랑에서 주황 사이, Gravity Modifier `1`, Simulation Space `World`. 범위 값은 2D 과정처럼 칸 오른쪽 화살표의 **Random Between Two Constants**로 넣는다. 색은 **Random Between Two Colors**로 넣는다.
4. **Emission**: Rate over Time `0`. 아래 **Bursts** 목록의 **+** 를 눌러 한 줄을 만들고 **Time** `0`, **Count** `25`로 둔다.
5. **Renderer**: Material `M_FX_Spark`.

Burst 한 줄은 "Time 초에 Count개를 뿜는다"는 뜻입니다. Rate over Time을 0으로 두었으므로 시작하는 순간 25개만 나오고 끝납니다. **Gravity Modifier**는 Chapter 01의 중력을 몇 배로 받을지입니다. 1이면 실제 불똥처럼 포물선을 그리며 떨어집니다. **Simulation Space World**는 2D 과정에서 본 대로, 한번 튀어 나간 불똥이 맞은 해골을 따라 움직이지 않고 제자리에 남게 합니다.

### 27-4 Cone 모양과 이펙트의 방향

불꽃은 사방으로 튀지 않고 **맞은 방향으로** 튀어야 시원합니다. 모험가가 적의 앞에서 벴다면 불똥은 적의 뒤쪽으로, 곧 공격자에서 맞은 쪽으로 가는 방향으로 날아가야 합니다.

**Shape** 모듈에서 Shape를 `Cone`, **Angle**을 `35`, **Radius**를 `0.05`로 둡니다. 원뿔은 Particle System 오브젝트의 앞쪽, 즉 **파랑 화살표인 +z 쪽**으로 열립니다.

| Shape | 모양 | 어울리는 것 |
|---|---|---|
| Sphere | 공. 사방으로 | 폭발의 불, 연기 |
| Hemisphere | 반구. 앞쪽 반만 | 땅에서 위로 튀는 흙, 돌 |
| Cone | 원뿔. 한 방향으로 좁게 | 맞은 방향으로 튀는 불꽃, 총구 불빛 |
| Circle | 평면 원 | 바닥에 퍼지는 고리. 2D 과정에서 쓴 모양 |

**+ > Effects > Particle System**으로 만든 오브젝트는 Rotation이 (-90, 0, 0)이라서 원뿔이 위를 봅니다. 그래서 처음에 만든 입자가 분수처럼 위로 솟았던 것입니다. `FX_SwordSpark`의 Rotation을 (0, 0, 0)으로 바꾸면 원뿔이 파랑 화살표 쪽으로 눕습니다.

이것이 3D 이펙트의 큰 특징입니다. 이펙트를 만들 때 **어느 쪽을 보게 돌려 놓느냐**가 곧 입자가 나가는 방향입니다. 27-7에서 칼이 맞으면 `Quaternion.LookRotation(맞은 방향)`으로 돌려 만들어서, 원뿔이 맞은 방향으로 열리게 합니다. Chapter 04에서 상자를 목표 쪽으로 돌린 것과 같은 함수입니다.

![Cone 모양의 FX_SwordSpark: 1 Shape 모듈의 Cone, Angle 35, Radius 0.05, 2 Rotation (0, 0, 0), 3 Scene 뷰에서 파랑 화살표 쪽으로 열린 원뿔 테두리와 그 방향으로 튀는 불똥](./img/27-spark-cone.png)

### 27-5 늘인 빌보드

Scene 뷰에서 불꽃을 돌려 가며 보면, 불똥 하나하나는 동그란 점입니다. 카메라를 어느 쪽으로 돌려도 늘 동그랗게 보입니다. 입자가 납작한 판인데도 **늘 카메라를 정면으로 보도록** 돌아가기 때문입니다. Chapter 22에서 체력바를 카메라 쪽으로 돌리는 **빌보드**와 같은 생각이고, Particle System은 이것을 저절로 해 줍니다.

**Renderer** 모듈의 **Render Mode**가 입자를 어떻게 그릴지 정합니다.

| Render Mode | 그리는 모양 | 어울리는 것 |
|---|---|---|
| Billboard | 늘 카메라를 보는 판. 기본값 | 연기, 불, 빛 |
| Stretched Billboard | 카메라를 보면서 **날아가는 방향으로 길게** 늘인 판 | 불똥, 빗방울, 빠른 파편 |
| Horizontal Billboard | 바닥과 나란히 누운 판 | 바닥에 퍼지는 충격파 |
| Mesh | 판이 아닌 3D 모델 | 돌 부스러기, 나뭇잎 |

불똥은 빠르게 날아가므로 꼬리가 있어야 그럴듯합니다. `FX_SwordSpark`의 Render Mode를 `Stretched Billboard`로 바꾸고 **Speed Scale**을 `0.04`, **Length Scale**을 `1.5`로 둡니다. 빠른 불똥일수록 길게 늘어나 선처럼 보입니다.

마무리로 **Color over Lifetime**을 켜고 처음은 밝은 노랑, 중간은 주황, 끝은 투명으로 둡니다. **Size over Lifetime**도 켜서 끝으로 갈수록 작아지는 곡선을 고릅니다. 2D 과정 Chapter 24-3과 같은 방법입니다.

### 27-6 다 끝나면 스스로 지우기

칼을 휘두를 때마다 불꽃 오브젝트가 생기므로, 다 터지고 나면 지워야 합니다. Chapter 18의 `Projectile`은 `Destroy(gameObject, lifetime)`로 몇 초 뒤에 지웠습니다. 이펙트는 수명이 입자마다 다르므로 "몇 초 뒤"를 맞추기 어렵습니다. 대신 Particle System에게 **다 끝나면 스스로 지워라**고 맡깁니다.

**Main** 모듈 아래쪽의 **Stop Action**을 `Destroy`로 둡니다.

| Stop Action | 다 끝났을 때 |
|---|---|
| None | 아무것도 하지 않는다. 기본값 |
| Disable | 오브젝트를 끈다 |
| Destroy | 오브젝트를 지운다 |
| Callback | 같은 오브젝트의 스크립트에 알린다 |

"다 끝났다"는 것은 Looping이 꺼진 상태에서 Duration이 지나고, **이미 나온 입자까지 모두 사라진** 때입니다. 그래서 가장 오래 사는 불똥이 사라지는 순간에 정확히 지워집니다.

**Play On Awake**는 켜 둔 채로 둡니다. 2D 과정의 예고 입자는 스크립트가 켤 때까지 기다려야 해서 껐지만, 타격 이펙트는 **만들어지는 순간 바로** 터져야 합니다. 설정이 끝났으면 `FX_SwordSpark`를 `_Lantern/Prefabs/FX`로 끌어 프리팹으로 만들고 씬에서 지웁니다.

> 씬에서 설정하는 동안에는 Particle System을 선택하면 Scene 뷰에 재생 창이 뜹니다. **Restart**를 누르면 Looping이 꺼져 있어도 다시 터뜨려 볼 수 있습니다. Stop Action Destroy는 Play 중에만 동작하므로 설정하다가 오브젝트가 사라지지는 않습니다.

### 27-7 칼 타격에 붙이기

Chapter 17의 `WeaponHitbox`가 적에게 피해를 준 순간 불꽃을 만들게 합니다. `WeaponHitbox`에 칸을 하나 더합니다.

```csharp
[SerializeField] GameObject hitEffectPrefab;
```

`Update`의 반복문에서 `target.TakeDamage(...)` 한 줄을 아래로 바꿉니다.

```csharp
Vector3 hitPoint = Buffer[i].bounds.ClosestPoint(tipPoint.position);
if (target.TakeDamage(new DamageInfo(damage, direction.normalized, knockback, owner)))
    SpawnHitEffect(hitPoint, direction);
```

그리고 클래스 안에 함수를 더합니다.

```csharp
void SpawnHitEffect(Vector3 point, Vector3 direction)
{
    if (hitEffectPrefab == null || direction.sqrMagnitude < 0.0001f)
        return;

    Instantiate(hitEffectPrefab, point, Quaternion.LookRotation(direction));
}
```

#### 코드 해석

- `if (target.TakeDamage(...))`: Chapter 17의 `TakeDamage`는 피해가 실제로 들어갔을 때만 `true`를 돌려줍니다. 구르기 무적이나 이미 쓰러진 적에게는 불꽃이 튀지 않습니다.
- `direction`: 원래 코드에서 넉백용으로 구한 "공격자에서 맞은 쪽으로" 방향입니다. 높이가 0이라 바닥과 나란합니다. 그대로 불꽃 방향으로 씁니다.
- `direction.sqrMagnitude < 0.0001f`: 맞은 적이 공격자와 같은 자리에 있으면 방향이 없으므로 만들지 않습니다. `LookRotation`에 길이 0인 방향을 넣으면 경고가 나기 때문입니다. Chapter 04의 목표 바라보기와 같은 검사입니다.
- `Buffer[i].bounds`: 콜라이더를 꼭 맞게 감싸는 상자입니다. `ClosestPoint(칼끝)`은 칼끝이 상자 밖이면 상자 겉면에서 가장 가까운 점을, 안이면 칼끝 자리를 그대로 돌려줍니다. 그래서 몸 한가운데가 아니라 칼끝 근처에서 불꽃이 터집니다.
- `hitPoint`를 `TakeDamage`보다 먼저 구하는 이유: Chapter 20의 해골은 체력이 0이 되는 순간 콜라이더를 끕니다. 꺼진 콜라이더의 `bounds`는 빈 상자라서, 피해를 준 뒤에 자리를 구하면 마지막 한 방의 불꽃이 해골이 아니라 월드 원점에서 터집니다.
- `Quaternion.LookRotation(direction)`: 27-4대로 이펙트의 +z를 맞은 방향으로 돌립니다. 원뿔이 그쪽으로 열려 불똥이 적 뒤쪽으로 튑니다.

`Sword`의 `WeaponHitbox`에서 **Hit Effect Prefab** 칸에 `FX_SwordSpark`를 넣고 허수아비를 베어 봅니다. 허수아비 둘레를 돌며 여러 방향에서 베어 봅니다. 어느 쪽에서 베든 불똥이 모험가 반대편, 곧 허수아비 뒤쪽으로 튀어야 합니다.

![칼 타격 불꽃: 1 WeaponHitbox의 Hit Effect Prefab 칸에 FX_SwordSpark, 2 허수아비 겉면에서 모험가 반대편으로 길게 튀는 노란 불똥](./img/27-sword-spark.png)

### 27-8 화염구 폭발: 여러 Particle System 묶기

폭발은 한 가지 입자로 만들기 어렵습니다. 번쩍 퍼지는 불, 천천히 피어오르는 연기, 사방으로 튀는 불똥이 **모두 다른 수명과 속도와 머티리얼**을 가져야 합니다. 그래서 Particle System을 여러 개 만들어 **부모와 자식으로 묶습니다.** 부모 Particle System이 재생되면 자식 Particle System도 함께 재생됩니다.

먼저 부모로 쓸 연기를 만듭니다.

1. **+ > Effects > Particle System**으로 `FX_FireballExplosion`을 만들고 Rotation을 (0, 0, 0)으로 바꾼다. 게임에서는 27-10대로 회전 없이 만들어지므로, 씬에서도 같은 모습으로 보며 설정하려는 것이다.
2. **Main**: Duration `0.5`, Looping 끄기, Start Lifetime `0.8 ~ 1.4`, Start Speed `0.5 ~ 1.5`, Start Size `0.6 ~ 1.2`, Start Rotation `0 ~ 360`, Start Color는 A를 150쯤으로 낮춘 어두운 회색, Gravity Modifier `-0.05`, Simulation Space `World`, Stop Action `Destroy`.
3. **Emission**: Rate over Time `0`, Burst Time `0`, Count `12`.
4. **Shape**: Shape `Sphere`, Radius `0.3`.
5. **Color over Lifetime**: 처음과 끝은 투명, 처음 4분의 1 지점은 불투명. **Size over Lifetime**: 점점 커지는 곡선.
6. **Renderer**: Material `M_FX_Smoke`, **Order in Layer** `0`.

Gravity Modifier가 음수면 중력을 거꾸로 받아 천천히 떠오릅니다. Start Rotation을 무작위로 두면 같은 동그란 그림이 제각각 돌아가 있어 연기 덩어리가 덜 똑같아 보입니다.

이어서 자식으로 불을 만듭니다.

1. Hierarchy에서 `FX_FireballExplosion`을 우클릭하고 **Effects > Particle System**을 눌러 자식을 만든다. 이름을 `Fire`로 짓는다.
2. **Main**: Duration `0.3`, Looping 끄기, Start Lifetime `0.25 ~ 0.45`, Start Speed `1 ~ 3`, Start Size `0.5 ~ 1`, Start Color 주황, Simulation Space `World`.
3. **Emission**: Rate over Time `0`, Burst Count `20`. **Shape**: `Sphere`, Radius `0.2`.
4. **Color over Lifetime**: 밝은 노랑, 주황, 어두운 빨강, 투명 순. **Size over Lifetime**: 점점 커지는 곡선.
5. **Renderer**: Material `M_FX_Spark`, **Order in Layer** `1`.

마지막으로 불똥은 27-3~27-6에서 만든 것을 다시 씁니다. `FX_SwordSpark` 프리팹을 `FX_FireballExplosion` 위로 끌어다 자식으로 넣고 이름을 `Sparks`로 바꿉니다. 2D 과정 Chapter 24의 **중첩 프리팹**입니다. Shape를 `Sphere`로, Burst Count를 `40`으로 바꿔 사방으로 튀게 합니다. Stop Action은 `None`으로 바꿉니다. 지우는 일은 부모가 맡습니다.

![FX_FireballExplosion의 구성: 1 Hierarchy의 부모 FX_FireballExplosion과 자식 Fire, Sparks, 27-9에서 만들 Debris, 2 부모의 Stop Action Destroy, 3 Scene 뷰에서 터지는 불덩이와 사방으로 튀는 불똥](./img/27-explosion-hierarchy.png)

| 오브젝트 | 사는 시간 | Order in Layer | 역할 |
|---|---|---|---|
| `FX_FireballExplosion` (연기) | 최대 1.4초 | 0 | 부모. 묶음이 모두 끝나면 Stop Action Destroy로 지운다 |
| `Fire` | 최대 0.45초 | 1 | 처음 번쩍이는 불덩이. 연기 앞에 그려진다 |
| `Sparks` | 최대 0.35초 | 0 | 사방으로 튀는 불똥 |

부모의 Stop Action Destroy는 부모뿐 아니라 **자식 Particle System까지 모두 끝났을 때** 실행됩니다. 그래서 수명이 서로 달라도 아직 살아 있는 입자가 뚝 끊기지 않고, 지우는 일은 부모 하나에만 맡기면 됩니다.

반투명 입자는 Chapter 25에서 본 대로 카메라에서 먼 것부터 그려집니다. 불과 연기는 같은 자리에서 터지므로 거리만으로는 앞뒤가 매번 바뀌어 깜빡입니다. 이럴 때 2D 과정처럼 **Order in Layer**로 순서를 정합니다. 숫자가 큰 `Fire`가 늘 연기 앞에 그려집니다.

> 입자 하나하나가 사라질 때마다 작은 폭발을 또 터뜨리는 것처럼, 입자에 다른 Particle System을 매다는 **Sub Emitters** 모듈도 있습니다. 이 장의 폭발처럼 한 자리에서 한 번 터지는 것은 부모와 자식으로 묶는 편이 설정이 단순합니다.

### 27-9 돌 부스러기: Mesh 입자와 3D Start Rotation

화염구가 돌바닥에 맞으면 작은 돌조각이 튀어 오르면 좋겠습니다. 동그란 판으로는 돌조각처럼 보이지 않으므로, 27-5 표의 **Mesh**로 입자 하나하나를 작은 상자 모델로 그립니다.

1. `FX_FireballExplosion`을 우클릭해 자식 Particle System `Debris`를 만든다. 이번에는 Rotation을 (-90, 0, 0) 그대로 둔다.
2. **Main**: Duration `0.3`, Looping 끄기, Start Lifetime `0.8 ~ 1.2`, Start Speed `3 ~ 6`, Start Size `0.08 ~ 0.15`, Gravity Modifier `1`, Simulation Space `World`.
3. **3D Start Rotation**을 켠다. 칸이 X, Y, Z 셋으로 나뉜다. 각각 Random Between Two Constants로 `0 ~ 360`을 넣는다.
4. **Emission**: Rate over Time `0`, Burst Count `8`. **Shape**: `Hemisphere`, Radius `0.1`.
5. **Collision**을 켜고 **Type**을 `World`, **Bounce**를 `0.3`으로 둔다. 돌조각이 바닥에 맞고 통통 튄다.
6. **Size over Lifetime**: 끝에서 0이 되는 곡선.
7. **Renderer**: Render Mode `Mesh`, **Mesh** 칸에 `Cube`, Material에 Chapter 02의 `M_Stone`.

판으로 그리는 입자는 늘 카메라를 보므로 화면 안에서 한 축으로만 돌면 충분했습니다. 입체 모델은 어느 쪽에서든 보이므로, x, y, z를 따로 무작위로 돌려야 상자 여덟 개가 제각각 구른 돌처럼 보입니다. 이것이 **3D Start Rotation**입니다.

1번에서 Rotation을 (-90, 0, 0)으로 둔 이유는 반구가 +z 쪽으로 열리기 때문입니다. 이 회전이면 +z가 위를 보아 돌조각이 위로 튀어 오릅니다. `M_Stone`은 Lit 머티리얼이라 돌조각은 등불 빛과 그림자를 받습니다. Surface Type도 `Opaque`이므로 불투명 단계에서 그려집니다. 그리는 단계를 정하는 것은 Render Mode가 아니라 머티리얼입니다.

`FX_FireballExplosion`을 `_Lantern/Prefabs/FX`로 끌어 프리팹으로 만들고 씬에서 지웁니다.

### 27-10 화염구 명중에 연결하기

Chapter 18의 `Projectile`에는 이미 `hitEffectPrefab` 칸이 있고, 무언가에 닿으면 그 자리에 만듭니다. 그때는 짧게 터지는 효과를 임시로 넣었습니다.

1. `_Lantern/Prefabs`의 `Fireball` 프리팹을 연다.
2. `Projectile`의 **Hit Effect Prefab** 칸에 `FX_FireballExplosion`을 넣는다.
3. 실행해 조준 상태로 벽과 허수아비를 쏘아 본다.

`Projectile`은 이펙트를 `Quaternion.identity`, 즉 회전 없이 만듭니다. 그래서 프리팹 루트 `FX_FireballExplosion`의 회전은 쓰이지 않습니다. 연기와 불은 Sphere라서 방향이 없으니 괜찮고, 방향이 필요한 `Debris`는 자식의 회전으로 정해 두었으므로 늘 위로 튑니다. 루트 회전은 만드는 쪽 코드가 정하고, 그 안의 자식 회전은 프리팹이 정한다고 나눠 두면 헷갈리지 않습니다.

![화염구 폭발: 1 벽에 맞아 터지는 주황 불덩이, 2 불덩이 둘레로 번지는 불빛, 3 사방으로 튀는 불똥, 4 튀어 오른 돌조각](./img/27-fireball-explosion.png)

### 27-11 따라하기 — 타격과 폭발

1. `M_FX_Spark`(Additive)와 `M_FX_Smoke`(Alpha)를 `Particles/Unlit`으로 만들고 Base Map에 `Default-Particle`을 넣는다.
2. `FX_SwordSpark`를 Burst 25, Cone, Stretched Billboard, Stop Action Destroy로 만들고 Rotation (0, 0, 0)으로 프리팹을 만든다.
3. `WeaponHitbox`에 `hitEffectPrefab`과 `SpawnHitEffect`를 더하고 칸에 `FX_SwordSpark`를 넣는다.
4. 허수아비를 여러 방향에서 베어 불똥이 맞은 방향으로 튀는지, 체력이 0이 된 허수아비를 베면 더는 튀지 않는지 확인한다.
5. 연기 부모와 `Fire`, `Sparks`, `Debris` 자식으로 `FX_FireballExplosion` 프리팹을 만든다. Stop Action Destroy는 부모에만 둔다.
6. `Fireball` 프리팹의 Hit Effect Prefab에 `FX_FireballExplosion`을 넣는다.
7. 실행해 화염구를 쏘고, 폭발이 끝난 뒤 Hierarchy에서 `FX_FireballExplosion(Clone)`이 저절로 사라지는지 확인한다.
8. Chapter 25의 Frame Debugger로 돌조각은 `DrawOpaqueObjects`, 불과 연기는 `DrawTransparentObjects`에 들어 있는지 확인한다.

### 27-12 Chapter 21을 마친 뒤 — 화살, 바위, 해골 칼의 이펙트

Chapter 20의 화살과 Chapter 21의 골렘 바위는 모두 `Fireball` 프리팹을 복제해 만들었습니다. 그래서 27-10을 먼저 했다면 **화살이 맞아도 화염구처럼 불꽃이 터집니다.** 화살과 바위에는 먼지가 어울립니다.

1. Project 창에서 `FX_FireballExplosion` 프리팹을 `Ctrl` + `D`로 복제해 이름을 `FX_Dust`로 바꾸고 연다.
2. `Fire`와 `Sparks` 자식을 지운다.
3. 부모 연기의 Start Color를 밝은 흙색으로, Start Size를 `0.3 ~ 0.6`으로 줄인다. `Debris`의 Burst Count는 `4`로 줄인다.
4. 화살 프리팹의 Hit Effect Prefab에 `FX_Dust`를 넣는다.
5. `FX_Dust`를 한 번 더 복제해 `FX_RockImpact`를 만든다. 연기 Start Size를 `1.5 ~ 2.5`, Burst Count를 `20`으로, `Debris`의 Burst Count를 `16`, Start Size를 `0.2 ~ 0.4`로 키운다. 골렘 바위 프리팹의 Hit Effect Prefab에 넣는다.
6. `SkeletonWarrior` 프리팹을 열어 칼의 `WeaponHitbox`에 있는 **Hit Effect Prefab**에 `FX_SwordSpark`를 넣는다. 해골에게 맞을 때도 불똥이 튀고, 구르기 무적으로 피하면 튀지 않는다.

골렘 바위가 맞은 자리에 큰 흙먼지와 돌조각이 튀면, Chapter 21의 바닥 예고와 함께 "저기 맞으면 아프다"는 것이 더 분명해집니다.

## 연습문제

### 1. 회전 없이 넘긴 불똥 방향

27-7의 `SpawnHitEffect`에서 `Quaternion.LookRotation(direction)` 대신 `Quaternion.identity`를 넘기면 불똥이 어떻게 튀는지 쓰세요.

- 입력: `FX_SwordSpark`의 Shape는 Cone입니다
- 출력: 불똥이 튀는 방향과 이유
- 조건: 플레이어가 여러 방향에서 허수아비를 벤다고 가정합니다

<details><summary>정답</summary>

회전이 없으면 원뿔이 늘 월드의 +z쪽으로 열려, 어느 방향에서 베든 불똥이 같은 쪽으로만 튑니다. 원뿔은 이펙트의 +z로 열리는데, 그 +z를 맞은 방향으로 돌려 주는 것이 `LookRotation(direction)`이었기 때문입니다.

</details>

### 2. 부모와 자식을 바꾼 화염구

`FX_FireballExplosion`의 부모를 `Fire`로, 연기를 그 자식으로 바꾸고 Stop Action Destroy를 부모 `Fire`에만 두면 오브젝트가 언제 지워지는지 쓰세요. `Sparks`와 `Debris`는 그대로 자식입니다.

- 입력: 27-8의 수명 표와 27-9의 `Debris` 수명
- 출력: 지워지는 때와 이유
- 조건: 수명은 최대값으로 계산합니다

<details><summary>정답</summary>

터지고 1.4초 뒤에 지워집니다. 부모 `Fire`는 0.45초에 끝나지만, 부모의 Stop Action은 자식까지 모두 끝나야 실행됩니다. 자식 가운데 가장 오래 사는 것이 1.4초짜리 연기이므로, 연기는 끊기지 않고 끝까지 보인 뒤 묶음 전체가 지워집니다.

</details>

### 3. 연기에 Additive 쓰기

연기 머티리얼 `M_FX_Smoke`의 Blending Mode를 `Additive`로 바꾸면 어두운 숲에서 연기가 어떻게 보이는지 쓰세요.

- 입력: 연기의 Start Color는 어두운 회색입니다
- 출력: 보이는 모습과 이유
- 조건: 27-2의 표를 근거로

<details><summary>정답</summary>

연기가 뒤를 가리지 못하고 밝기를 더하기만 해서, 어둡게 덮어야 할 자리가 오히려 뿌옇게 밝아집니다. 어두운 회색은 더하는 밝기가 작아 거의 보이지 않습니다. 연기처럼 뒤를 가려야 하는 것은 덮는 방식인 Alpha가 맞습니다.

</details>

---

[<< 이전 문서](./26-shader-graph-hit-flash.md) / [다음 문서 >>](./28-stamina-cooldown-hud.md)

[상위 문서로 돌아가기](./README.md)

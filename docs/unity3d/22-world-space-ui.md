# Chapter 22 월드 공간 UI

## 학습 목표

- 화면에 붙는 UI와 3D 공간에 놓이는 UI의 차이를 설명하고 Canvas의 Render Mode를 고를 수 있다.
- World Space Canvas로 적 머리 위에 체력바를 띄우고, 늘 카메라를 바라보게 만들 수 있다.
- 맞을 때만 체력바를 잠깐 보이게 하고, 쓰러지면 숨길 수 있다.
- 맞은 자리에서 떠오르며 사라지는 피해 숫자를 만들 수 있다.

## 본문

### 22-1 UI는 어디에 그려지나

2D 과정 Chapter 28의 체력바는 **화면**에 붙어 있었습니다. 카메라가 어디를 비추든 늘 왼쪽 위에 있습니다. 그런데 적의 체력바나 "E 조사하기" 같은 안내는 **그 물체 옆**에 있어야 알아볼 수 있습니다. 적이 멀어지면 작아지고, 기둥 뒤로 가면 가려져야 자연스럽습니다.

Canvas의 **Render Mode**가 이 차이를 정합니다.

| Render Mode | 어디에 그려지나 | 쓰는 곳 |
|---|---|---|
| Screen Space - Overlay | 화면 맨 앞. 3D 장면과 상관없다 | 플레이어 체력바, 조준점, 메뉴 |
| Screen Space - Camera | 카메라 앞 일정 거리의 판. 화면 효과를 함께 받는다 | 화면 UI에 포스트 프로세싱을 입히고 싶을 때 |
| World Space | 3D 공간의 한 자리. 다른 물체처럼 위치, 회전, 크기를 갖는다 | 적 머리 위 체력바, 표지판, 피해 숫자 |

Chapter 18에서 만든 `HUD`는 Screen Space - Overlay입니다. 적 머리 위 체력바와 피해 숫자는 World Space Canvas로 만듭니다.

### 22-2 World Space Canvas 만들기

1. `SkeletonWarrior` 프리팹을 Prefab Mode로 연다. 2D 과정 Chapter 21에서 배운 대로 프리팹을 더블클릭한다.
2. 루트의 자식으로 **+ > UI (Canvas) > Canvas**를 만들고 이름을 `HealthBarCanvas`로 짓는다.
3. Canvas의 **Render Mode**를 `World Space`로 바꾼다.
4. Rect Transform의 **Width**를 100, **Height**를 12로, **Scale**을 (0.01, 0.01, 0.01)로 둔다.
5. Position을 (0, 2.2, 0)으로 두어 머리 위에 띄운다.

World Space Canvas는 1칸이 1미터입니다. 너비 100짜리 Canvas를 그대로 두면 100미터짜리 체력바가 됩니다. Scale을 0.01로 줄이면 너비 100 × 0.01 = 1미터가 됩니다. 너비와 높이를 픽셀처럼 큰 숫자로 두고 Scale로 줄이는 이유는, 글자와 그림을 그 숫자 기준으로 또렷하게 그리기 때문입니다.

![HealthBarCanvas의 Inspector와 Scene 뷰: 1 Render Mode World Space, 2 Width 100과 Height 12, 3 Scale 0.01, 4 해골 머리 위에 떠 있는 1미터 너비의 Canvas 테두리](./img/22-world-canvas.png)

`HealthBarCanvas` 아래에 2D 과정 Chapter 28과 같은 방법으로 체력바를 만듭니다. 검은 배경 `Background` Image를 먼저 만들고, Hierarchy에서 그 아래에 빨간 `Fill` Image를 둡니다. 아래에 있는 것이 위에 겹쳐 그려집니다. 둘 다 **Source Image**에 Chapter 21에서 가져온 `WhiteSquare`를 넣습니다. Source Image가 비어 있으면 **Image Type** 칸이 나오지 않습니다. Fill의 **Image Type**을 `Filled`, **Fill Method**를 `Horizontal`, **Fill Origin**을 `Left`로 둡니다. 둘 다 앵커를 늘림으로 두고 Left, Top, Right, Bottom을 0으로 맞춰 Canvas를 꽉 채웁니다.

### 22-3 카메라 바라보기

Fill의 **Fill Amount**를 0.5로 잠깐 바꾸고 Scene 뷰를 해골 둘레로 돌려 보면, 해골 뒤에서는 왼쪽부터 차 있지만 옆에서는 얇은 선이 되고 앞에서는 좌우가 뒤집혀 오른쪽부터 차 있습니다. 확인했으면 Fill Amount를 1로 되돌립니다. World Space Canvas는 해골에 붙은 3D 판이라서 보는 방향에 따라 모양이 달라지고, 해골이 돌면 함께 돕니다. 체력바는 늘 카메라를 정면으로 바라봐야 합니다. 이렇게 늘 카메라를 보는 판을 **빌보드**(Billboard)라고 합니다.

`Scripts/UI`에 만들어 `HealthBarCanvas`에 붙입니다.

```csharp
using UnityEngine;

namespace Lantern.UI
{
    /// <summary>늘 카메라와 같은 방향을 바라보게 돌린다.</summary>
    public sealed class Billboard : MonoBehaviour
    {
        Transform cameraTransform;

        void Start() => cameraTransform = Camera.main.transform;

        void LateUpdate()
        {
            transform.rotation = cameraTransform.rotation;
        }
    }
}
```

#### 코드 해석

- `Camera.main`: 태그가 `MainCamera`인 카메라를 찾습니다. `Main Camera` 오브젝트는 처음부터 이 태그가 붙어 있습니다. 찾는 일이 공짜가 아니므로 `Start`에서 한 번 찾아 둡니다.
- `transform.rotation = cameraTransform.rotation`: 카메라와 **같은 방향**을 보게 합니다. 카메라 **쪽을** 보게 하면(`LookRotation(카메라 - 나)`) 판의 뒷면이 카메라를 향해 글자와 체력바의 좌우가 뒤집혀 보이고, 화면 가장자리에서 체력바들이 제각각 기울어 보입니다. 같은 방향을 보게 하면 모든 체력바가 화면과 나란히 섭니다.
- `LateUpdate`: 카메라가 이번 프레임에 움직인 다음에 돌려야 떨리지 않습니다. Cinemachine Brain도 `LateUpdate`에서 카메라를 움직이므로, 이 스크립트가 그보다 늦게 불리게 합니다. **Edit > Project Settings > Script Execution Order**를 열고 목록 아래 **+**를 눌러 `Lantern.UI.Billboard`를 더합니다. 숫자가 작은 스크립트가 먼저 불립니다. `Unity.Cinemachine.CinemachineBrain`이 100이므로 `Billboard`는 200으로 두고 **Apply**를 누릅니다.

### 22-4 맞을 때만 보이기

적 수십 마리 머리 위에 체력바가 늘 떠 있으면 화면이 지저분합니다. 맞았을 때만 3초 동안 보이게 합니다. `Scripts/UI`에 만들어 `HealthBarCanvas`에 붙입니다.

```csharp
using Lantern.Combat;
using UnityEngine;
using UnityEngine.UI;

namespace Lantern.UI
{
    /// <summary>
    /// 머리 위 체력바. 맞으면 잠깐 보이고, 쓰러지면 숨는다.
    /// </summary>
    [RequireComponent(typeof(CanvasGroup))]
    public sealed class WorldHealthBar : MonoBehaviour
    {
        [SerializeField] Health health;
        [SerializeField] Image fill;
        [SerializeField, Min(0f)] float showTime = 3f;
        [SerializeField, Min(0.01f)] float fadeTime = 0.3f;

        CanvasGroup group;
        float hideTime = float.NegativeInfinity;

        void Awake()
        {
            group = GetComponent<CanvasGroup>();
            group.alpha = 0f;
        }

        void OnEnable()
        {
            health.Changed += OnChanged;
            health.Died += OnDied;
        }

        void OnDisable()
        {
            health.Changed -= OnChanged;
            health.Died -= OnDied;
        }

        void Update()
        {
            float target = Time.time < hideTime ? 1f : 0f;
            group.alpha = Mathf.MoveTowards(group.alpha, target, Time.deltaTime / fadeTime);
        }

        void OnChanged(int current, int max)
        {
            fill.fillAmount = (float)current / max;
            hideTime = Time.time + showTime;
        }

        void OnDied() => hideTime = float.NegativeInfinity;
    }
}
```

#### 코드 해석

- `CanvasGroup.alpha`: 2D 과정 Chapter 29의 페이드에서 쓴 것처럼 아래 UI 전체의 투명도를 한 번에 정합니다. 0이면 안 보입니다.
- `hideTime`: 이 시각까지 보입니다. 맞을 때마다 3초 뒤로 늦춥니다. 처음 값 `float.NegativeInfinity`는 끝없이 먼 과거라서 `Time.time < hideTime`이 늘 거짓이 되어, 맞기 전에는 보이지 않습니다. 쓰러질 때도 이 값으로 되돌려 바로 숨깁니다.
- `Time.deltaTime / fadeTime`: 한 프레임에 alpha를 바꾸는 양입니다. 0.3초 동안 모으면 1이 되므로, 0에서 1까지 0.3초에 걸쳐 바뀝니다. 갑자기 나타나지 않고 살짝 페이드됩니다.
- `(float)current / max`: 정수끼리 나누면 소수점이 버려져 0이 되므로 한쪽을 `float`으로 바꿉니다. C# 과정의 형 변환입니다.

`HealthBarCanvas`에 `CanvasGroup`을 붙이고, **Health**에 해골 루트의 `Health`를, **Fill**에 `Fill` Image를 넣습니다. 프리팹을 저장하면 씬의 모든 해골에 체력바가 생깁니다. 궁수 프리팹에도 같은 것을 만들고, 키가 큰 골렘은 보스 체력바(Chapter 21)가 있으므로 넣지 않습니다.

### 22-5 가려지는 체력바

World Space Canvas는 다른 3D 물체처럼 그려지므로 기둥 뒤에 있으면 기둥에 가려집니다. 대부분은 이것이 자연스럽습니다. 그런데 적이 바로 앞의 다른 해골 몸에 가려 체력바가 반쯤 파묻히는 일도 생깁니다.

체력바를 머리보다 조금 더 높이 띄우거나, Canvas를 몸에서 카메라 쪽으로 조금 당겨 두면 대부분 해결됩니다. 이 과정은 Position y를 2.2로 둡니다. 카메라가 높은 곳에서 내려다보면 투구 장식이 체력바를 조금 가릴 수 있습니다. 거슬리면 y를 조금씩 올려 맞춥니다.

### 22-6 피해 숫자

맞은 자리에서 "12" 같은 숫자가 떠올랐다 사라지면, 얼마나 세게 때렸는지 바로 보입니다. 숫자 하나하나가 작은 World Space Canvas입니다.

1. 빈 오브젝트 `DamageNumber`를 만들고 자식으로 **UI (Canvas) > Canvas**를 둔다. Render Mode를 `World Space`로 바꾸고 Position (0, 0, 0), Width 200, Height 80, Scale (0.01, 0.01, 0.01)로 둔다. Render Mode를 바꿔도 화면 가운데를 가리키던 큰 Position 값이 그대로 남으므로 꼭 0으로 고친다. 고치지 않으면 숫자가 해골에서 수백 미터 떨어진 곳에 나타난다.
2. Canvas 아래 **UI (Canvas) > Text - TextMeshPro**를 만들고 Position을 (0, 0, 0)으로 둔다. Chapter 21에서 가져온 폰트 에셋 `Galmuri11 Pixel`을 넣고, 글자 크기 60, 가운데 정렬, 노란색으로 한다.
3. Canvas에 `CanvasGroup`과 22-3의 `Billboard`를 붙인다.
4. `DamageNumber` 루트에 아래 스크립트를 붙이고 **Label** 칸에 2번의 Text를, **Group** 칸에 Canvas의 CanvasGroup을 넣는다. 프리팹으로 저장한 뒤 씬에서 지운다.

```csharp
using TMPro;
using UnityEngine;

namespace Lantern.UI
{
    /// <summary>위로 떠오르며 흐려지다 사라지는 피해 숫자.</summary>
    public sealed class DamageNumber : MonoBehaviour
    {
        [SerializeField] TMP_Text label;
        [SerializeField] CanvasGroup group;
        [SerializeField, Min(0.1f)] float lifetime = 0.8f;
        [SerializeField] float riseSpeed = 1.5f;

        float startTime;

        public void Show(int amount)
        {
            label.text = amount.ToString();
            startTime = Time.time;
            Destroy(gameObject, lifetime);
        }

        void Update()
        {
            float t = (Time.time - startTime) / lifetime;
            transform.position += Vector3.up * (riseSpeed * Time.deltaTime);
            group.alpha = 1f - t;
        }
    }
}
```

맞을 때 숫자를 만드는 일은 체력바처럼 `Health`의 `Damaged` 이벤트를 구독하는 스크립트가 맡습니다. 해골 프리팹 루트에 붙입니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.UI
{
    /// <summary>맞을 때마다 머리 위에 피해 숫자를 띄운다.</summary>
    [RequireComponent(typeof(Health))]
    public sealed class DamageNumberSpawner : MonoBehaviour
    {
        [SerializeField] DamageNumber prefab;
        [SerializeField] Vector3 offset = new Vector3(0f, 1.8f, 0f);
        [SerializeField, Min(0f)] float spread = 0.3f;

        Health health;

        void Awake() => health = GetComponent<Health>();
        void OnEnable() => health.Damaged += OnDamaged;
        void OnDisable() => health.Damaged -= OnDamaged;

        void OnDamaged(DamageInfo info)
        {
            Vector3 jitter = new Vector3(Random.Range(-spread, spread), 0f, Random.Range(-spread, spread));
            DamageNumber number = Instantiate(prefab, transform.position + offset + jitter, Quaternion.identity);
            number.Show(info.Amount);
        }
    }
}
```

#### 코드 해석

- `Show`: 숫자를 글자로 바꿔 적고, 시작 시각을 기억하고, `Destroy(gameObject, lifetime)`으로 0.8초 뒤 스스로 지워지게 예약합니다. 두 번째 값이 지연 시간인 `Destroy`는 2D 과정 Chapter 21에서 썼습니다.
- `t`: 나타난 뒤 흐른 시간을 수명으로 나눈 값으로, 0에서 1까지 늘어납니다. `alpha = 1 - t`라서 처음에는 또렷하고 사라질 때쯤 투명해집니다.
- `DamageNumber`는 따로 떨어진 오브젝트로 만듭니다. 해골의 자식으로 두면 해골이 쓰러져 사라질 때 숫자도 함께 사라지고, 해골이 밀려날 때 숫자도 따라 밀립니다.
- `jitter`: 위치를 조금씩 흩어서, 콤보로 연달아 때려도 숫자가 한자리에 겹쳐 읽을 수 없게 되는 것을 막습니다.

![피해 숫자와 머리 위 체력바: 1 해골 머리 위에서 떠오르는 노란 숫자 10, 2 줄어든 빨간 체력바, 3 아직 맞지 않아 체력바가 안 보이는 다른 해골](./img/22-damage-numbers.png)

### 22-7 따라하기 — 머리 위 UI

1. 해골 전사 프리팹에 `HealthBarCanvas`(World Space, Scale 0.01, 머리 위 2.2미터)와 체력바를 만든다.
2. `Billboard`를 붙이고 Script Execution Order에 200으로 더해 Cinemachine Brain보다 늦게 불리게 한다.
3. `WorldHealthBar`와 `CanvasGroup`을 붙이고 칸을 채운다.
4. `DamageNumber` 프리팹을 만든다. 자식 Canvas의 Position이 (0, 0, 0)인지 확인한다. 해골 루트에 `DamageNumberSpawner`를 붙여 **Prefab** 칸에 `DamageNumber` 프리팹을 넣는다.
5. 해골 궁수 프리팹에도 똑같이 한다.
6. 실행해 해골을 때려 체력바가 나타났다 3초 뒤 사라지는지, 카메라를 돌려도 체력바와 숫자가 늘 화면과 나란한지, 쓰러지면 체력바가 사라지는지 확인한다.

## 연습문제

### 1. Scale을 1로 둔 World Space Canvas

World Space Canvas의 Scale을 1로 두고 Width를 100으로 두면 어떻게 보이는지 쓰세요.

<details><summary>정답</summary>

1칸이 1미터라서 너비 100미터짜리 체력바가 하늘을 가립니다.

</details>

### 2. 카메라 쪽을 보는 빌보드

`Billboard`를 `transform.rotation = Quaternion.LookRotation(cameraTransform.position - transform.position);`으로 바꾸면 무엇이 달라지는지 쓰세요.

<details><summary>정답</summary>

판의 앞면이 카메라와 반대쪽을 향해 글자와 체력바의 좌우가 뒤집혀 보이고, 화면 가장자리의 체력바는 카메라 쪽으로 기울어 보입니다.

</details>

### 3. 플레이어 체력바의 자리

플레이어 머리 위에도 체력바를 띄우면 좋을지, 화면 체력바만 둘지 고르고 이유를 쓰세요.

<details><summary>정답</summary>

화면 체력바만 두는 편이 좋습니다. 3인칭 카메라는 플레이어를 늘 화면 가운데 근처에 보여 주므로 머리 위 체력바가 캐릭터와 적을 가리기 쉽습니다. 플레이어 체력은 화면 왼쪽 위 체력바 하나로 두는 편이 읽기 쉽습니다.

</details>

---

[<< 이전 문서](./21-boss-golem.md) / [다음 문서 >>](./23-3d-sound-mixer.md)

[상위 문서로 돌아가기](./README.md)

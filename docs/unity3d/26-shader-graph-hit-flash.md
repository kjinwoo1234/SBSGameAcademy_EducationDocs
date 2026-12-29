# Chapter 26 Shader Graph와 피격 플래시

> 이 장은 Chapter 15와 Chapter 25를 마친 뒤 언제 해도 됩니다. Chapter 15의 Bloom과 Emission, Chapter 25의 Frame Debugger를 씁니다. 마지막 소절 26-11은 Chapter 17까지 마친 뒤에 합니다.

## 학습 목표

- Shader Graph로 URP Lit 셰이더를 만들고, 프로퍼티와 노드를 이어 겉면 색을 계산할 수 있다.
- Lerp 노드와 플래시 세기 프로퍼티로 원래 색과 번쩍이는 색을 섞을 수 있다.
- 스크립트로 머티리얼 값을 바꾸고, `material`, `sharedMaterial`, `MaterialPropertyBlock`의 차이와 SRP Batcher에 주는 영향을 설명할 수 있다.
- 맞을 때 몸이 하얗게 번쩍였다 사라지는 `HitFlash` 컴포넌트를 만들 수 있다.

## 본문

### 26-1 Lit 셰이더에 없는 손잡이

2D 과정 Chapter 20에서는 맞은 쪽의 Sprite Renderer **color**를 잠깐 붉게 바꿔 깜빡임을 만들었습니다. 3D 모험가에는 그런 칸이 없습니다. Chapter 02에서 배운 대로 3D 물체의 색은 머티리얼과 **셰이더**가 계산하고, 우리가 쓰는 `Universal Render Pipeline/Lit` 셰이더에는 "지금 얼마나 하얗게 번쩍일지"를 정하는 칸이 없습니다.

Base Map 색을 흰색에서 빨강으로 바꿔 보면 원래 그림에 빨강이 곱해져 어두워질 뿐, 번쩍이지는 않습니다. Emission을 켜면 빛나기는 하지만, Lit 셰이더는 Emission 칸을 켜고 끌 때마다 셰이더의 다른 판을 골라 써야 해서 코드로 순간순간 바꾸기에 번거롭습니다.

원하는 것은 **숫자 하나**입니다. 0이면 원래 그림, 1이면 새하얀 몸, 0.5면 그 중간. 이런 칸이 있는 셰이더를 직접 만들면 됩니다. 셰이더는 원래 글자로 쓰는 프로그램이지만, Unity에는 계산 상자를 선으로 이어 셰이더를 만드는 편집기가 있습니다. 이 편집기를 **Shader Graph**라 하고, 계산 상자 하나하나를 **노드**(Node)라고 부릅니다. 2D 과정의 Animator 창에서 상태 상자를 화살표로 이었던 것처럼, 계산 상자를 선으로 이어 "이 그림에 이 색을 곱하고, 저 색과 섞어서, 겉면 색으로 내보낸다"를 그립니다.

Shader Graph는 URP를 설치할 때 함께 들어오는 패키지라서 따로 설치하지 않습니다. 다음 소절의 **Create > Shader Graph** 메뉴가 보이면 이미 들어 있는 것입니다.

### 26-2 Lit Shader Graph 만들기

1. `Assets/_Lantern`에 `Shaders` 폴더를 만든다.
2. 그 안에서 우클릭하고 **Create > Shader Graph > URP > Lit Shader Graph**를 누른다. 이름을 `SG_HitFlash`로 짓는다.
3. `SG_HitFlash`를 더블클릭해 Shader Graph 창을 연다.

창에는 다섯 부분이 있습니다.

| 부분 | 하는 일 |
|---|---|
| 가운데 작업판 | 노드를 놓고 선으로 잇는 곳. 휠로 확대, 휠 버튼 끌기로 이동 |
| Master Stack | 작업판의 세로 상자. **Vertex**(모양)와 **Fragment**(겉면 색) 두 묶음이 있고, 여기에 이은 값이 최종 결과가 된다 |
| Blackboard | 왼쪽 위 창. 머티리얼 Inspector에 칸으로 나타날 **프로퍼티**를 만든다 |
| Graph Inspector | 오른쪽 위 창. 고른 노드나 프로퍼티의 설정을 바꾼다 |
| Main Preview | 오른쪽 아래 창. 지금 셰이더로 그린 공 모양 미리보기 |

**Fragment** 묶음에는 `Base Color`, `Normal (Tangent Space)`, `Metallic`, `Smoothness`, `Emission`, `Ambient Occlusion` 칸이 있습니다. Chapter 02의 Lit 머티리얼에서 본 칸과 같은 이름입니다. 이 셰이더는 빛과 그림자 계산을 Lit과 똑같이 해 주고, 우리는 이 칸에 넣을 값만 만들면 됩니다.

![Shader Graph 창: 1 왼쪽 위 Blackboard, 2 가운데 Master Stack의 Vertex와 Fragment 묶음, 3 Fragment의 Base Color와 Emission 칸, 4 오른쪽 위 Graph Inspector, 5 오른쪽 아래 Main Preview, 6 왼쪽 위 Save Asset 버튼](./img/26-shader-graph-window.png)

창 맨 위 툴바 오른쪽의 아이콘 세 개가 차례로 **Blackboard**, **Graph Inspector**, **Main Preview** 창을 켜고 끄는 버튼입니다. 고친 내용은 왼쪽 위 디스크 모양의 **Save Asset** 버튼을 눌러야 파일에 저장됩니다.

### 26-3 프로퍼티: Base Map과 Base Color

머티리얼에 그림과 색을 넣을 칸부터 만듭니다. Shader Graph에서 머티리얼 Inspector에 칸으로 나타나는 값을 **프로퍼티**(Property)라고 합니다.

1. Blackboard의 **+** 를 누르고 `Texture2D`를 고른다. 이름을 `Base Map`으로 짓는다.
2. 만든 `Base Map`을 선택하고 Graph Inspector의 **Node Settings** 탭에서 **Reference**를 `_BaseMap`으로 바꾼다.
3. 다시 **+** 에서 `Color`를 고르고 이름을 `Base Color`, Reference를 `_BaseColor`로 둔다. **Default Value**는 흰색으로 둔다.

**Name**은 사람이 Inspector에서 읽는 이름이고, **Reference**는 셰이더와 스크립트가 그 칸을 찾을 때 쓰는 진짜 이름입니다. Reference를 `_BaseMap`, `_BaseColor`로 맞춘 이유는 URP Lit 셰이더가 같은 칸에 쓰는 이름이기 때문입니다. 나중에 Lit 머티리얼의 셰이더를 이 그래프로 바꿔도, 이름이 같은 칸은 원래 넣어 둔 그림과 색을 그대로 가져옵니다.

![Blackboard와 Graph Inspector: 1 Blackboard의 Base Map과 Base Color 프로퍼티, 2 Node Settings 탭의 Name 칸, 3 Reference 칸의 _BaseMap, 4 Scope와 Show In Inspector](./img/26-blackboard-properties.png)

**Scope**는 `Per Material`로, **Show In Inspector**는 켠 채로 둡니다. Show In Inspector가 켜져 있어야 머티리얼 Inspector에 칸이 생기고, Scope가 Per Material이어야 머티리얼마다 다른 값을 가질 수 있습니다.

### 26-4 노드 잇기: 그림에 색 곱하기

이제 "Base Map 그림에 Base Color를 곱해 겉면 색으로 내보낸다"를 그립니다. Chapter 02에서 Base Map 색 칸이 그림에 곱해진다고 한 바로 그 계산입니다.

1. Blackboard의 `Base Map`을 작업판으로 끌어다 놓는다. 프로퍼티 노드가 생긴다.
2. 작업판 빈 곳에서 우클릭하고 **Create Node**를 누른다. 검색 칸에 `Sample Texture 2D`를 적고 고른다. `Space` 키를 눌러도 같은 검색 창이 열린다.
3. `Base Map` 노드의 출력 동그라미를 끌어 `Sample Texture 2D`의 **Texture** 입력에 잇는다.
4. 같은 방법으로 `Multiply` 노드를 만든다. `Sample Texture 2D`의 **RGBA** 출력을 `Multiply`의 **A**에 잇는다.
5. `Base Color`를 끌어다 놓고 `Multiply`의 **B**에 잇는다.
6. `Multiply`의 **Out**을 Master Stack의 **Base Color** 칸에 잇는다.
7. **Save Asset**을 누른다.

```text
[Base Map] ──▶ [Sample Texture 2D] ──RGBA──▶ A ┐
                                               [Multiply] ──Out──▶ Fragment: Base Color
[Base Color] ─────────────────────────────────▶ B ┘
```

| 노드 | 하는 일 |
|---|---|
| Sample Texture 2D | 그림에서 지금 그리는 점의 색을 읽어 온다. 출력 RGBA는 빨강, 초록, 파랑, 불투명도 네 값 |
| Multiply | 두 입력을 곱한다. 흰색(1)을 곱하면 그대로, 검정(0)을 곱하면 검정 |

노드마다 작은 미리보기가 붙어 있어서, 선을 이을 때마다 그 단계까지의 결과가 바로 보입니다. Base Map에 아직 그림이 없으므로 기본값인 흰색 그림이 읽혀 Main Preview의 공이 하얗게 보이면 맞습니다.

![첫 그래프: 1 Base Map 노드와 Sample Texture 2D의 Texture 입력, 2 RGBA 출력과 Multiply의 A, 3 Base Color 노드와 Multiply의 B, 4 Multiply Out에서 Fragment Base Color로 이어진 선](./img/26-graph-base-color.png)

### 26-5 모험가 머티리얼에 끼우기

만든 셰이더를 모험가에게 입혀 봅니다. Chapter 03에서 꺼내 둔 모험가 머티리얼을 씁니다.

1. `_Lantern/Materials/Characters`의 `knight` 머티리얼을 선택한다.
2. Inspector 맨 위 **Shader** 칸을 눌러 `Shader Graphs/SG_HitFlash`를 고른다. Shader Graph로 만든 셰이더는 `Shader Graphs` 아래에 이름으로 나온다.
3. **Base Map** 칸에 `knight_texture`가 그대로 들어 있는지 본다.

모험가가 바꾸기 전과 똑같이 보이면 성공입니다. 26-3에서 Reference를 `_BaseMap`으로 맞췄기 때문에 원래 그림이 그대로 넘어왔습니다. 빛, 그림자, Chapter 14의 Light Probe도 Lit과 같이 받습니다. 아직 Lit과 다른 점이 없는 셰이더를 만든 것이고, 이제 여기에 번쩍임을 더합니다.

### 26-6 Lerp 노드로 색 섞기

두 색 사이의 "중간 색"을 만들려면 **Lerp** 노드를 씁니다. Lerp는 A와 B 두 값과 비율 T를 받아, T가 0이면 A, 1이면 B, 0.5면 정확히 가운데를 내보냅니다. 이렇게 두 값 사이를 비율로 잇는 계산을 **선형 보간**(Linear Interpolation)이라 하고, 줄여서 Lerp라고 부릅니다.

| T | 결과 |
|---|---|
| 0 | A. 원래 그림 색 |
| 0.3 | A에 B가 30% 섞인 색 |
| 1 | B. 번쩍이는 색 |

1. Blackboard에서 `Color` 프로퍼티 `Flash Color`를 만든다. Reference `_FlashColor`, Default Value 흰색.
2. `Float` 프로퍼티 `Flash Amount`를 만든다. Reference `_FlashAmount`, **Mode**를 `Slider`로 두고 **Min** 0, **Max** 1, Default Value 0.
3. `Lerp` 노드를 만든다. 26-4의 `Multiply` **Out**을 `Lerp`의 **A**에, `Flash Color`를 **B**에, `Flash Amount`를 **T**에 잇는다.
4. `Lerp`의 **Out**을 Fragment의 **Base Color**에 잇는다. 원래 `Multiply`에서 오던 선은 새 선으로 바뀐다.
5. **Save Asset**을 누른다.

```text
[Multiply] ──Out──▶ A ┐
[Flash Color] ────▶ B ├ [Lerp] ──Out──▶ Fragment: Base Color
[Flash Amount] ───▶ T ┘
```

`knight` 머티리얼을 선택하면 Inspector에 **Flash Color**와 **Flash Amount** 칸이 생겼습니다. Flash Amount 슬라이더를 0에서 1로 끌어 보세요. 모험가가 점점 하얘집니다.

![Lerp 그래프와 결과: 1 Multiply Out에서 Lerp A로, 2 Flash Color에서 B로, 3 Flash Amount에서 T로 이어진 선, 4 knight 머티리얼 Inspector의 Flash Amount 슬라이더, 5 Scene 뷰에서 하얗게 물든 모험가](./img/26-graph-lerp.png)

### 26-7 Emission으로 어둠 속에서도 번쩍이기

Chapter 14와 15에서 숲을 해 질 녘으로 어둡게 만들었습니다. 그래서 Base Color를 흰색으로 섞어도, 빛을 적게 받는 곳에서는 회색으로밖에 보이지 않습니다. 맞은 순간만큼은 빛과 상관없이 밝아야 눈에 띕니다. Chapter 15에서 배운 대로 빛을 받지 않아도 스스로 빛나는 색은 **Emission**입니다.

1. `Flash Color` 프로퍼티를 선택하고 Graph Inspector의 **Mode**를 `HDR`로 바꾼다. 1보다 밝은 색을 넣을 수 있게 된다.
2. 새 `Multiply` 노드를 만들어 **A**에 `Flash Color`, **B**에 `Flash Amount`를 잇는다.
3. 이 `Multiply`의 **Out**을 Fragment의 **Emission**에 잇는다.
4. **Save Asset**을 누른다.

Flash Amount가 0이면 Emission도 0이라 평소에는 빛나지 않고, 1이면 Flash Color만큼 빛납니다. `knight` 머티리얼의 **Flash Color** 칸을 눌러 **Intensity**를 1쯤으로 올려 두면 Chapter 15의 Bloom Threshold 1을 넘어서, 번쩍일 때 몸 둘레가 살짝 번집니다.

```text
[Flash Color] ──▶ A ┐
                    [Multiply] ──Out──▶ Fragment: Emission
[Flash Amount] ─▶ B ┘
```

### 26-8 스크립트로 값 바꾸기

이제 맞는 순간 Flash Amount를 1로 올렸다가 0.15초에 걸쳐 0으로 내리면 번쩍임이 됩니다. 코드에서 머티리얼 칸에 값을 넣을 때는 26-3에서 정한 **Reference** 이름을 씁니다.

`Scripts`에 `Combat` 폴더를 만들고 그 안에 `HitFlash`를 만듭니다. `Combat` 폴더가 이미 있으면 그대로 씁니다.

```csharp
using UnityEngine;

namespace Lantern.Combat
{
    /// <summary>
    /// SG_HitFlash 머티리얼의 Flash Amount를 1로 올렸다가 서서히 0으로 내려 번쩍임을 만든다.
    /// </summary>
    public sealed class HitFlash : MonoBehaviour
    {
        static readonly int FlashAmountId = Shader.PropertyToID("_FlashAmount");

        [Tooltip("번쩍일 Renderer. SG_HitFlash 셰이더를 쓰는 것만 넣는다")]
        [SerializeField] Renderer[] renderers;
        [SerializeField, Min(0.01f)] float duration = 0.15f;

        Material[] materials;
        float amount;

        void Awake()
        {
            materials = new Material[renderers.Length];
            for (int i = 0; i < renderers.Length; i++)
                materials[i] = renderers[i].material;
        }

        void OnDestroy()
        {
            for (int i = 0; i < materials.Length; i++)
                Destroy(materials[i]);
        }

        public void Flash()
        {
            amount = 1f;
            Apply();
        }

        void Update()
        {
            if (amount <= 0f)
                return;

            amount = Mathf.MoveTowards(amount, 0f, Time.unscaledDeltaTime / duration);
            Apply();
        }

        void Apply()
        {
            for (int i = 0; i < materials.Length; i++)
                materials[i].SetFloat(FlashAmountId, amount);
        }
    }
}
```

#### 코드 해석

- `Shader.PropertyToID("_FlashAmount")`: Chapter 10의 `Animator.StringToHash`처럼 칸 이름을 숫자로 바꿔 둡니다. 매번 글자로 찾는 것보다 빠릅니다. 괄호 안은 Name이 아니라 **Reference**입니다. `"Flash Amount"`를 적으면 아무 일도 일어나지 않습니다.
- `Renderer[]`: **Renderer**는 Mesh Renderer와 Chapter 09의 Skinned Mesh Renderer를 함께 부르는 이름입니다. 둘 다 이 칸에 넣을 수 있습니다.
- `renderers[i].material`: 이 Renderer만 쓰는 **머티리얼 복사본**을 만들어 돌려줍니다. 처음 읽는 순간 복사가 일어나고, 그 뒤로 이 Renderer는 복사본을 씁니다. 그래서 이 모험가의 값을 바꿔도 같은 `knight` 머티리얼을 쓰는 다른 캐릭터는 번쩍이지 않습니다.
- `OnDestroy`의 `Destroy(materials[i])`: 코드로 만든 복사본은 오브젝트가 사라져도 저절로 지워지지 않습니다. 직접 지워 메모리에 남지 않게 합니다.
- `Mathf.MoveTowards(amount, 0f, Time.unscaledDeltaTime / duration)`: 1초에 `1 / duration`씩, 즉 0.15초 만에 1에서 0까지 내려갑니다. Chapter 10에서 달리기 속도를 맞출 때 쓴 함수입니다.
- `Time.unscaledDeltaTime`: 2D 과정 Chapter 20의 `WaitForSecondsRealtime`과 같은 이유로, 히트스톱으로 게임 시간을 멈춰도 번쩍임은 실제 시간대로 사라지게 합니다.
- `if (amount <= 0f) return;`: 다 사라진 뒤에는 매 프레임 같은 값을 넣지 않습니다.

맞는 기능은 Chapter 17에서 만듭니다. 지금은 2D 과정 Chapter 19처럼 키 하나로 시험합니다. `Scripts/Combat`에 시험용 스크립트를 만듭니다.

```csharp
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Combat
{
    /// <summary>시험용. H 키를 누르면 번쩍인다.</summary>
    [RequireComponent(typeof(HitFlash))]
    public sealed class HitFlashTester : MonoBehaviour
    {
        HitFlash flash;

        void Awake() => flash = GetComponent<HitFlash>();

        void Update()
        {
            if (Keyboard.current.hKey.wasPressedThisFrame)
                flash.Flash();
        }
    }
}
```

#### 코드 해석

- `Keyboard.current.hKey.wasPressedThisFrame`: 2D 과정 Chapter 19의 시험 코드처럼 입력 액션을 만들지 않고 키보드의 H 키를 바로 묻습니다. 시험이 끝나면 지울 스크립트라서 이렇게 짧게 씁니다.
- `[RequireComponent(typeof(HitFlash))]`: 이 스크립트를 붙이면 `HitFlash`도 함께 붙습니다.

`Player`에 `HitFlash`와 `HitFlashTester`를 붙입니다. HitFlash의 **Renderers** 칸에는 `Player/Visual` 아래에서 `knight` 머티리얼을 쓰는 Skinned Mesh Renderer를 모두 넣습니다. KayKit 모험가는 머리, 몸통, 팔다리가 따로 된 Renderer 여러 개로 되어 있으므로, Hierarchy 검색 칸에 `t:SkinnedMeshRenderer`를 적으면 한꺼번에 찾을 수 있습니다. Chapter 15에서 단 등불은 다른 머티리얼이므로 넣지 않습니다.

찾은 Renderer를 선택하면 Inspector가 그쪽으로 바뀌어 Renderers 칸이 사라지므로, Inspector를 `Player`에 고정해 두고 넣습니다.

1. `Player`를 선택하고 Inspector 오른쪽 위의 자물쇠 아이콘을 누른다. 다른 오브젝트를 선택해도 Inspector가 바뀌지 않는다.
2. Hierarchy에서 찾은 모험가의 Renderer 9개를 모두 선택해 **Renderers** 글자 위로 끌어다 놓는다. 목록에 9개가 한 번에 들어간다.
3. 자물쇠를 다시 눌러 풀고, Hierarchy 검색 칸을 비운다.

실행해 `H`를 눌러 봅니다. 모험가가 하얗게 번쩍였다가 0.15초 만에 원래대로 돌아오면 성공입니다.

![HitFlash 시험: 1 Player의 Hit Flash 컴포넌트와 Renderers 목록, 2 Duration 0.15, 3 H 키를 누른 순간 하얗게 번쩍이며 둘레가 번진 모험가](./img/26-hitflash-test.png)

### 26-9 material, sharedMaterial, MaterialPropertyBlock

코드에서 머티리얼 값을 바꾸는 길은 세 가지입니다. 26-8에서 `material`을 고른 이유를 정리합니다.

| 방법 | 바뀌는 범위 | 대가 | 이럴 때 |
|---|---|---|---|
| `renderer.sharedMaterial` | 그 머티리얼 파일을 쓰는 **모든** 물체. 에디터에서는 파일 자체가 바뀐다 | 없음 | 모든 해골을 한꺼번에 바꿀 때 |
| `renderer.material` | 이 Renderer 하나. 복사본을 만든다 | 복사본 메모리. 직접 지워야 한다 | 몇 개 안 되는 캐릭터의 피격 플래시 |
| `MaterialPropertyBlock` | 이 Renderer 하나. 복사하지 않고 값만 덧붙인다 | 이 Renderer가 SRP Batcher 묶음에서 빠진다 | 묶음에서 빠지더라도 복사본 메모리를 아껴야 할 때 |

**SRP Batcher**는 같은 셰이더를 쓰는 물체끼리 머티리얼 값을 그래픽 카드에 미리 올려 두고 이어서 그려, 그리기 준비 시간을 줄이는 URP의 기능이고, 기본으로 켜져 있습니다. Chapter 25의 Frame Debugger에서 `SRP Batch`라고 적힌 묶음이 이 기능으로 이어 그린 물체들입니다. 설정 위치와 효과는 Chapter 24에서 다룹니다. `material` 복사본은 셰이더가 같으므로 이 묶음에 그대로 들어갑니다. Shader Graph로 만든 셰이더도 처음부터 SRP Batcher에 맞게 만들어집니다.

`MaterialPropertyBlock`은 머티리얼은 그대로 두고 "이 Renderer에서만 이 값으로 그려라"는 쪽지를 붙이는 방법입니다. 아래는 비교를 위해 읽기만 하는 코드입니다.

```csharp
var block = new MaterialPropertyBlock();
renderer.GetPropertyBlock(block);
block.SetFloat(FlashAmountId, amount);
renderer.SetPropertyBlock(block);
```

#### 코드 해석

- `GetPropertyBlock(block)`: 이 Renderer에 붙은 쪽지를 `block`에 읽어 옵니다. 다른 값이 이미 적혀 있으면 지우지 않고 이어서 쓰려는 것입니다.
- `SetPropertyBlock(block)`: 고친 쪽지를 다시 붙입니다. 머티리얼 복사가 일어나지 않습니다.

복사본이 없어 메모리는 아끼지만, 쪽지가 붙은 Renderer는 URP가 따로 그려야 해서 SRP Batcher 묶음에서 빠집니다. Lantern처럼 번쩍일 캐릭터가 몇 개뿐이면 `material` 복사본이 더 단순하고 묶음도 지킵니다. Frame Debugger에서 `DrawOpaqueObjects`를 펼쳐 모험가가 여전히 `SRP Batch` 묶음 안에 있는지 확인해 봅니다.

### 26-10 따라하기 — 번쩍이는 모험가

1. `_Lantern/Shaders`에 **Create > Shader Graph > URP > Lit Shader Graph**로 `SG_HitFlash`를 만든다.
2. `Base Map`(`_BaseMap`), `Base Color`(`_BaseColor`) 프로퍼티와 `Sample Texture 2D`, `Multiply` 노드로 원래 색을 만든다.
3. `Flash Color`(`_FlashColor`, HDR), `Flash Amount`(`_FlashAmount`, Slider 0~1)와 `Lerp` 노드로 Base Color를 섞는다.
4. `Flash Color × Flash Amount`를 Emission에 잇고 Save Asset을 누른다.
5. `knight` 머티리얼의 Shader를 `Shader Graphs/SG_HitFlash`로 바꾸고, 원래 그림이 그대로인지 확인한다. Flash Color의 Intensity를 1쯤으로 둔다.
6. `HitFlash`와 `HitFlashTester`를 만들어 `Player`에 붙이고 Renderers 칸을 채운다.
7. 실행해 `H`로 번쩍임을 확인하고, Duration을 0.05와 0.5로 바꿔 차이를 본 뒤 0.15로 되돌린다.
8. Frame Debugger로 모험가가 `SRP Batch` 묶음 안에 그려지는지 확인한다.

맞은 자리에서 불꽃이 튀는 이펙트는 Chapter 27에서 만듭니다.

### 26-11 Chapter 17을 마친 뒤 — 맞을 때 번쩍이기

Chapter 17에서 `Health`와 `Damaged` 이벤트가 생기면, 시험용 키 대신 실제로 맞을 때 번쩍이게 합니다. 2D 과정 Chapter 20처럼 **로직은 이벤트만 알리고, 연출 컴포넌트가 그 이벤트를 듣는** 구조입니다. `HitFlash`에 칸 하나와 구독 코드를 더합니다.

```csharp
[Tooltip("비워 두면 키 시험용으로만 쓴다")]
[SerializeField] Health health;
```

```csharp
void OnEnable()
{
    if (health != null)
        health.Damaged += OnDamaged;
}

void OnDisable()
{
    if (health != null)
        health.Damaged -= OnDamaged;
}

void OnDamaged(DamageInfo _) => Flash();
```

#### 코드 해석

- `health != null`: 칸을 비워 두면 구독하지 않습니다. Chapter 17 전에 만든 장면에서도 오류 없이 돌아갑니다.
- `OnDamaged(DamageInfo _)`: 받은 피해 정보는 쓰지 않으므로 이름을 `_`로 둡니다. 2D 과정 `DamageFlash`와 같습니다. `Health`는 무적이거나 이미 쓰러졌으면 `Damaged`를 보내지 않으므로, 구르기 무적 중에는 번쩍이지 않습니다.

`HitFlash`와 `Health`는 같은 `Lantern.Combat` 이름 공간에 있으므로 `using`을 더할 필요가 없습니다.

1. `Player`의 `HitFlash` **Health** 칸에 `Player`의 `Health`를 넣고, `HitFlashTester`를 떼어 지운다.
2. `_Lantern/Materials`에 머티리얼 `M_Dummy`를 만들어 Shader를 `Shader Graphs/SG_HitFlash`로 바꾼다. 하얀 번쩍임이 눈에 띄도록 Base Color는 어두운 회색으로, Flash Color의 Intensity는 1로 둔다.
3. Chapter 17의 `TrainingDummy`에 `M_Dummy`를 입힌다. `HitFlash`를 붙여 Renderers에 Capsule의 Mesh Renderer를, Health에 허수아비의 `Health`를 넣는다.
4. 허수아비를 칼로 베어 맞을 때마다 하얗게 번쩍이는지 확인한다.

Chapter 20에서 해골 프리팹을 만든 뒤에는 해골도 같은 방법으로 번쩍이게 할 수 있습니다. 해골 머티리얼은 FBX 안에 들어 있어 Shader를 바꿀 수 없으므로 Chapter 03처럼 먼저 밖으로 꺼냅니다.

1. `Skeleton_Warrior.fbx`의 **Materials** 탭에서 **Extract Materials...** 를 눌러 `_Lantern/Materials/Characters`에 꺼낸다. 몸의 `skeleton`과 눈의 `Glow` 두 개가 나온다.
2. `Skeleton_Rogue.fbx`에도 이름이 같은 머티리얼 두 개가 들어 있다. 새로 꺼내지 않고 **Remapped Materials**의 `skeleton`과 `Glow` 칸에 1번에서 꺼낸 것을 끼운 뒤 **Apply**를 누른다.
3. 꺼낸 두 머티리얼의 Shader를 `Shader Graphs/SG_HitFlash`로 바꾸고 Flash Color의 Intensity를 1로 둔다.
4. `SkeletonWarrior`와 `SkeletonArcher` 프리팹 루트에 `HitFlash`를 붙인다. Renderers에는 `Visual` 아래에서 무기를 뺀 몸의 Renderer 10개를 모두, Health에는 루트의 `Health`를 넣는다. 전사의 `Skeleton_Warrior_Helmet`과 궁수의 `Skeleton_Rogue_Cape`, `Skeleton_Rogue_Hood`는 Skinned Mesh Renderer가 아니라 Mesh Renderer이므로 빠뜨리지 않는다. 빠진 부위는 맞아도 번쩍이지 않는다.

## 연습문제

### 1. 프로퍼티 이름 잘못 쓰기

`HitFlash`의 `Shader.PropertyToID("_FlashAmount")`를 `Shader.PropertyToID("Flash Amount")`로 바꾸면 어떻게 되는지 쓰세요.

- 입력: Shader Graph의 Flash Amount 프로퍼티는 Name `Flash Amount`, Reference `_FlashAmount`
- 출력: 화면에 보이는 결과와 이유
- 조건: 오류 메시지가 나오는지도 함께 쓴다

<details><summary>정답</summary>

오류 없이 실행되지만 번쩍이지 않습니다. 스크립트는 Name이 아니라 Reference로 칸을 찾는데, `Flash Amount`라는 Reference를 가진 칸이 없어서 `SetFloat`이 아무 칸도 바꾸지 못합니다.

</details>

### 2. 빨갛게 번쩍이게 하기

맞을 때 하얗게가 아니라 빨갛게 번쩍이게 하려면 무엇을 바꾸면 되는지 쓰세요.

- 입력: 없음
- 출력: 바꿀 곳과 값
- 조건: 코드와 Shader Graph는 고치지 않는다

<details><summary>정답</summary>

머티리얼 Inspector의 **Flash Color**를 빨강으로 바꿉니다. Lerp의 B와 Emission이 모두 Flash Color를 쓰므로 둘 다 빨강이 됩니다.

</details>

### 3. sharedMaterial 사용 결과

해골 20마리가 같은 해골 머티리얼 하나를 쓸 때, `HitFlash`가 `renderers[i].material` 대신 `renderers[i].sharedMaterial`을 쓰면 어떤 일이 생기는지 쓰세요.

- 입력: 해골 한 마리만 맞았다
- 출력: 화면에 보이는 결과와 이유
- 조건: 26-9의 표를 근거로

<details><summary>정답</summary>

맞은 한 마리만이 아니라 20마리가 모두 함께 번쩍입니다. `sharedMaterial`은 그 머티리얼 파일 하나를 모두가 함께 쓰는 것이므로, 값을 바꾸면 같은 파일을 쓰는 모든 물체가 바뀝니다. 에디터에서는 파일 자체의 값이 바뀌므로, 번쩍이는 도중에 실행을 멈추면 그때의 Flash Amount가 파일에 남습니다. 또 `OnDestroy`의 `Destroy`가 복사본이 아닌 머티리얼 파일을 지우려 해서 Console에 오류가 납니다.

</details>

---

[<< 이전 문서](./25-urp-rendering-overview.md) / [다음 문서 >>](./27-3d-particle-effects.md)

[상위 문서로 돌아가기](./README.md)

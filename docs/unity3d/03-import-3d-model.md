# Chapter 03 3D 모델 가져오기

## 학습 목표

- 3D 모델 파일(FBX)을 가져와 Model 탭의 Scale Factor로 크기를 맞출 수 있다.
- 모델의 피벗과 앞 방향을 확인하고, 루트와 Visual 자식으로 나눠 바로잡을 수 있다.
- Materials 탭에서 모델의 머티리얼을 꺼내 고칠 수 있다.
- 분홍색으로 보이는 머티리얼의 원인을 알고 고칠 수 있다.

## 본문

### 03-1 에셋 묶음 받기

캐릭터나 나무 같은 복잡한 모양은 기본 도형으로 만들 수 없습니다. 이런 모양은 Blender 같은 3D 모델링 프로그램에서 만들어 파일로 내보내고, Unity가 그 파일을 가져옵니다. 이 과정에서는 [Lantern 에셋 묶음](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyLantern/archive/refs/tags/assets.zip)에 든 `LanternAssets` 폴더를 씁니다. 링크를 누르면 압축 파일(약 150MB)이 내려옵니다. 여러 제작자가 무료로 공개한 에셋 팩에 이 과정을 위해 만든 소리를 더한 것입니다. KayKit, Quaternius, ambientCG, Kenney의 팩은 모두 **CC0**라서 출처 표기 없이 고치고 나눠 줄 수 있습니다. 2D 과정 Chapter 05에서 본 라이선스 표의 첫 줄입니다.

| 폴더 | 만든 곳 | 들어 있는 것 |
|---|---|---|
| `KayKit_Adventurers` | KayKit | 모험가 캐릭터(Knight, Rogue 등)와 칼, 활 같은 무기 |
| `KayKit_Skeletons` | KayKit | 해골 캐릭터 4종(Warrior, Rogue, Mage, Minion)과 칼, 석궁 같은 무기. 해골 궁수는 `Skeleton_Rogue`에 석궁을 들려 만든다 |
| `KayKit_CharacterAnimations` | KayKit | 걷기, 달리기, 구르기, 공격, 피격, 사망 같은 동작 파일 |
| `KayKit_Dungeon` | KayKit | 사원 벽, 기둥, 계단, 술통, 횃불 같은 소품 |
| `Quaternius_StylizedNatureMegaKit` | Quaternius | 나무, 풀, 꽃, 바위 |
| `ambientCG` | ambientCG | 바닥과 지형용 그림(풀, 흙, 바위, 이끼) |
| `Kenney_ImpactSounds`, `Kenney_RPGAudio` | Kenney | 발소리, 타격음, 무기 소리 |
| `Ambience` | 이 과정 | 숲과 불꽃 환경음 |
| `Music` | 이 과정 | 타이틀, 스테이지, 보스전 배경 음악 |

1. [Lantern 에셋 묶음](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyLantern/archive/refs/tags/assets.zip)을 내려받아 압축을 풀고, 그 안의 `LanternAssets` 폴더를 Project 창의 `Assets/ThirdParty` 위로 끌어다 놓는다.
2. 임포트가 끝나면 `ThirdParty/LanternAssets/Quaternius_StylizedNatureMegaKit/FBX (Unity)` 폴더를 열어 본다.

팩마다 압축을 푼 모양이 달라서 모델 파일은 한두 단계 더 안쪽에 있습니다. 예를 들어 `KayKit_Dungeon`은 `KayKit_Dungeon_Pack_1.1_FREE/Assets/fbx(unity)`, `KayKit_Adventurers`는 `KayKit_Adventurers_2.0_FREE/Characters/fbx`에 있습니다. 이름으로 찾을 때는 Project 창 위쪽 검색 칸에 `barrel`처럼 이름 일부를 치면 빠릅니다.

3D 모델 파일은 대부분 확장자가 `.fbx`입니다. **FBX**는 여러 3D 프로그램과 게임 엔진이 함께 읽을 수 있는 모델 파일 형식입니다. 메시뿐 아니라 뼈대, 동작, 머티리얼 정보까지 한 파일에 담을 수 있습니다. 왼쪽 화살표를 눌러 펼치면 그 안에 든 메시와 머티리얼이 보입니다.

![Project 창에서 펼친 Rock_Medium_1.fbx: 1 모델 파일, 2 안에 든 메시, 3 안에 든 머티리얼, 4 Inspector 위쪽의 Model, Rig, Animation, Materials 탭](./img/03-fbx-contents.png)

### 03-2 크기 맞추기

`KayKit_Dungeon`의 `barrel_large.fbx`를 Scene 뷰로 끌어다 놓고, Chapter 02에서 세워 둔 `HeightRef` 캡슐 옆에 둡니다. 술통이 높이 약 2미터로, 사람 키만 한 캡슐과 높이가 같습니다. 술통은 허리 높이쯤이어야 하므로 두 배 큰 셈입니다. 3D 프로그램마다 기본 단위가 센티미터, 미터, 인치로 다르고, 만든 사람마다 정한 크기도 다르기 때문입니다.

크기는 씬에 놓인 오브젝트의 Scale로 고치지 않고 **모델 파일의 임포트 설정**에서 고칩니다. 씬에서 Scale로 고치면 그 모델을 놓을 때마다 다시 고쳐야 하기 때문입니다.

1. Project 창에서 `barrel_large.fbx`를 선택한다.
2. Inspector의 **Model** 탭에서 **Scale Factor**를 바꾼다. 이 술통은 두 배 크므로 0.5를 넣는다. 100배 크면 0.01, 100배 작으면 100을 넣는다.
3. Inspector 맨 아래의 **Apply**를 누른다.
4. 씬의 술통이 캡슐 허리쯤(높이 약 1미터) 오는지 확인한다.

| 칸 | 뜻 |
|---|---|
| Scale Factor | 모델 전체에 곱할 크기 |
| Convert Units | 파일에 적힌 단위를 미터로 바꿔 읽는다. 켜 두는 것이 기본 |

`LanternAssets`는 팩마다 크기 기준이 다릅니다. 이 과정에서는 아래 값으로 맞춥니다. 새 에셋을 받을 때마다 `HeightRef` 옆에 놓고 같은 확인을 합니다.

| 팩 | Scale Factor | 맞춘 크기 |
|---|---|---|
| `KayKit_Dungeon` | 0.5 | 술통 약 1미터, 기둥 약 2미터, 벽 한 장 너비 2미터 |
| `KayKit_Adventurers`, `KayKit_Skeletons`의 캐릭터 | 0.7 | 사람 키 약 1.8미터 |
| `KayKit_Adventurers`, `KayKit_Skeletons`의 칼, 활 같은 무기 | 1 | 그대로 |
| `Quaternius_StylizedNatureMegaKit` | 1 | 그대로 |

Scale Factor는 모델 파일마다 따로 저장됩니다. 술통을 0.5로 바꿔도 같은 팩의 기둥과 벽은 1 그대로입니다. 여러 모델을 함께 고르면 한 번에 바꿀 수 있으므로, 뒤에서 쓸 모델까지 지금 맞춰 둡니다.

1. `KayKit_Dungeon`의 `fbx(unity)` 폴더를 열고 파일 하나를 누른 뒤 `Ctrl` + `A`로 모두 고른다. 그림 파일 `dungeon_texture`는 `Ctrl`을 누른 채 눌러 뺀다. 모델이 아닌 파일이 섞이면 Model 탭이 나오지 않는다.
2. **Model** 탭의 **Scale Factor**에 0.5를 넣고 **Apply**를 누른다. 모델이 200개가 넘어 다시 읽는 데 시간이 걸린다.
3. `KayKit_Adventurers`의 `Characters/fbx` 폴더에서 `Ctrl`을 누른 채 캐릭터 모델 여섯 개를 골라 Scale Factor를 0.7로 바꾸고 **Apply**를 누른다.
4. `KayKit_Skeletons`의 `characters/fbx` 폴더에 있는 해골 모델 네 개도 0.7로 바꾼다.

![barrel_large.fbx의 Model 탭: 1 Scale Factor 칸, 2 Convert Units 체크와 옆의 단위 설명, 왼쪽 Scene 뷰에 HeightRef 캡슐과 나란히 선 술통](./img/03-scale-factor.png)

### 03-3 피벗과 앞 방향

모델을 다룰 때 크기 다음으로 확인할 것이 두 가지 있습니다.

**피벗**(Pivot)은 오브젝트의 Position이 가리키는 점입니다. 2D 과정에서 스프라이트의 피벗을 발밑(Bottom)으로 맞췄던 것과 같은 이야기입니다. 3D 모델의 피벗은 모델링 프로그램에서 정해져 들어오므로 Unity에서 직접 바꿀 수 없습니다. Scene 뷰 왼쪽 위 도구 막대(**Tool Settings** 오버레이)의 **Pivot / Center** 버튼이 `Pivot`일 때 Move 도구 화살표가 나오는 곳이 피벗입니다.

**앞 방향**은 모델의 얼굴이 바라보는 쪽입니다. Unity에서는 **+z(파랑 화살표)** 가 앞입니다. 같은 도구 막대의 **Global / Local** 버튼을 `Local`로 두면 화살표가 오브젝트 자신의 방향을 따라 돌아가므로, 파랑 화살표가 얼굴 쪽을 가리키는지 볼 수 있습니다.

`KayKit_Adventurers`의 `Knight.fbx`를 씬에 끌어다 놓고 두 가지를 확인해 봅니다. 이 과정에서는 이 기사를 주인공 모험가로 씁니다. 이 모델은 피벗이 발밑이고 앞이 +z라서 바로 쓸 수 있습니다. 하지만 다른 곳에서 받은 모델은 피벗이 배꼽에 있거나 얼굴이 -z를 보는 일이 흔합니다.

이럴 때 모델을 직접 고치지 않고 **부모 오브젝트를 하나 더 두는** 방법을 씁니다. 2D 과정에서 `Player` 아래 `Visual` 자식을 두고 그림 위치만 맞췄던 것과 같습니다.

1. 빈 오브젝트(**+ > Create Empty**)를 만들어 이름을 `Adventurer`로 짓고 Position을 (1.5, 0, -3.5)에 둔다. (0, 0, 0)에는 Chapter 01에서 만든 Cube가 있어 몸이 겹친다.
2. 씬에 놓은 모델을 그 자식으로 넣고 이름을 `Visual`로 바꾼 뒤, Position과 Rotation을 모두 (0, 0, 0)으로 둔다. 자식의 Position은 부모에서 떨어진 거리라서, 0이 아니면 모델이 부모와 다른 곳에 선다.
3. 피벗이 배꼽이면 `Visual`의 Position y를 올려 발이 부모의 위치에 오게 한다. 얼굴이 뒤를 보면 `Visual`의 Rotation y를 180으로 둔다.

이제 부모 `Adventurer`의 위치는 늘 발밑이고 파랑 화살표는 늘 얼굴 쪽입니다. 스크립트와 콜라이더는 부모에 붙이고, `Visual`은 그림 맞추기만 맡습니다.

![Local 모드로 본 Adventurer: 1 툴바의 Pivot과 Local 버튼, 2 발밑의 Move 도구 화살표, 3 얼굴 쪽을 가리키는 파랑 z 화살표, 4 Hierarchy의 Adventurer와 자식 Visual](./img/03-pivot-forward.png)

### 03-4 모델의 머티리얼 꺼내기

모델 안에 든 머티리얼은 FBX 파일의 일부라서 Inspector가 회색으로 잠겨 고칠 수 없습니다. 고치려면 파일 밖으로 꺼냅니다.

1. `Knight.fbx`를 선택하고 Inspector의 **Materials** 탭을 연다.
2. **Location**이 `Use Embedded Materials`인 상태에서 **Extract Materials...** 를 누른다.
3. 저장할 폴더로 `Assets/_Lantern/Materials/Characters`를 만들어 고른다.

꺼낸 머티리얼은 Chapter 02에서 만든 것과 같은 `.mat` 파일이 되어 고칠 수 있고, 모델은 자동으로 꺼낸 파일을 가리킵니다. 원본 FBX는 그대로라서 2D 과정의 "원본은 고치지 않는다" 규칙도 지킵니다.

| Materials 탭 칸 | 뜻 |
|---|---|
| Material Creation Mode | 모델에 머티리얼을 만들어 넣을지. `None`이면 회색 기본 머티리얼만 쓴다 |
| Location | 모델 안에 둘지(Embedded), 밖으로 꺼낼지 |
| Remapped Materials | 모델 안의 머티리얼 자리마다 내 머티리얼을 대신 끼울 수 있다 |

이미 만든 머티리얼이 있으면 꺼내지 않고 **Remapped Materials** 목록의 칸에 내 머티리얼을 끌어 넣어 바꿔 끼울 수도 있습니다. 소품 여러 개가 같은 돌 머티리얼을 쓰게 할 때 편합니다.

### 03-5 분홍색 머티리얼

다른 곳에서 받은 에셋을 넣었는데 물체가 **진한 분홍색**으로 보일 때가 있습니다. Unity가 "이 셰이더는 지금 그리기 방식에서 쓸 수 없다"고 알리는 색입니다. 주로 URP가 아닌 예전 그리기 방식(Built-in)용 셰이더로 만든 머티리얼이 원인입니다.

1. 분홍색 물체의 머티리얼을 선택해 **Shader** 칸을 본다. `Standard`처럼 URP가 아닌 이름이면 이 경우다.
2. 머티리얼이 몇 개 안 되면 Shader를 `Universal Render Pipeline/Lit`으로 바꾸고 Base Map에 원래 그림을 다시 넣는다.
3. 많으면 **Window > Rendering > Render Pipeline Converter**를 연다. **Source Pipeline**을 `Built-in`, **Target Pipeline**을 `Universal Render Pipeline (Universal Renderer)`로 고르고, 아래 목록의 **Material Shader Converter**에 체크한 뒤 **Scan**을 눌러 바꿀 머티리얼을 찾고 **Convert Assets**를 누른다.

`LanternAssets`의 모델에서는 분홍색이 나오지 않습니다. 묶음에 `.mat` 파일이 없고, FBX 안의 머티리얼은 Unity가 파일을 가져올 때 지금 그리기 방식인 URP에 맞춰 만들기 때문입니다. 분홍색은 예전 방식으로 만든 `.mat` 파일이 함께 든 에셋에서 주로 나옵니다. 앞으로 직접 에셋을 고를 때를 위해 알아 두세요.

![분홍색으로 보이는 상자와 그 머티리얼의 Inspector: 1 Shader 칸의 Standard, 2 Render Pipeline Converter 창의 Material Shader Converter 체크](./img/03-pink-material.png)

### 03-6 따라하기 — 사원 앞마당 꾸미기

1. `LanternAssets`를 `ThirdParty`에 넣는다.
2. `Sandbox` 씬에 `KayKit_Dungeon`의 기둥(`pillar`), 술통(`barrel_large`)과 `Quaternius_StylizedNatureMegaKit`의 바위(`Rock_Medium_1`, `Rock_Medium_2`)를 끌어다 놓는다.
3. 03-2의 표대로 팩마다 모델의 Scale Factor를 맞추고, 놓은 모델을 `HeightRef` 옆에 하나씩 두어 높이를 확인한다.
4. 등불 기둥을 만든다. 빈 오브젝트 `Lantern_Post`를 만들고, 자식으로 가는 기둥 `column`을 넣어 Scale을 (2, 2, 2)쯤으로 키워 높이를 약 1.4미터로 맞춘다. 그 위에 손 횃불 `torch_lit`을 올려 전체 높이가 약 2미터가 되게 한다. `Lantern_Post`를 `_Lantern/Prefabs`로 끌어다 프리팹으로 만든다. Chapter 14에서 이 프리팹을 길가에 여러 개 놓는다.
5. `Knight.fbx`로 03-3의 `Adventurer` 부모와 `Visual` 자식 구조를 만들고, `Visual`의 Position이 (0, 0, 0)인지 본다. Local 모드에서 파랑 화살표가 얼굴 쪽인지 확인한다.
6. `Knight.fbx`의 머티리얼을 `_Lantern/Materials/Characters`로 꺼내고, 꺼낸 `knight` 머티리얼의 Base Map 색을 조금 바꿔 본다. 기사는 온몸이 머티리얼 하나를 함께 쓰므로 전체 색이 바뀐다. 확인했으면 흰색으로 되돌린다.
7. 바위 여러 개를 `Ctrl` + `D`로 복제하고 Rotation y와 Scale을 조금씩 바꿔 같은 바위처럼 보이지 않게 흩어 놓는다.
8. 씬을 저장한다.

![꾸민 사원 앞마당: 1 기둥 두 개, 2 흩어 놓은 바위, 3 술통, 4 가운데 서 있는 모험가. 오른쪽 기둥 옆에 선 것이 등불 기둥](./img/03-courtyard.png)

## 연습문제

### 1. 100배 큰 나무 모델

받은 나무 모델이 씬에 놓으니 100배 크게 보입니다. 어디서 무엇을 얼마로 바꿔야 하는지 쓰세요.

- 조건: 씬 오브젝트의 Scale은 건드리지 않는다

<details><summary>정답</summary>

모델 파일을 선택해 Model 탭의 Scale Factor를 0.01로 바꾸고 Apply를 누릅니다.

</details>

### 2. 고블린 앞 방향과 피벗

받은 고블린 모델의 얼굴이 -z 방향을 보고, 피벗은 배꼽(바닥에서 0.6미터)에 있습니다. 03-3의 방법으로 바로잡으려면 `Visual`의 Position과 Rotation을 어떻게 두어야 하는지 쓰세요.

- 출력: `Visual`의 Position y, Rotation y 값

<details><summary>정답</summary>

`Visual`의 Position y를 0.6, Rotation y를 180으로 둡니다.

</details>

### 3. 분홍색 머티리얼 고치기

머티리얼이 분홍색으로 보일 때 확인할 곳과 고치는 방법 두 가지를 쓰세요.

<details><summary>정답</summary>

머티리얼의 Shader 칸이 URP가 아닌지 봅니다. 몇 개면 Shader를 `Universal Render Pipeline/Lit`으로 직접 바꾸고, 많으면 Render Pipeline Converter에서 Built-in을 URP로 바꾸는 Material Shader Converter로 한꺼번에 바꿉니다.

</details>

---

[<< 이전 문서](./02-mesh-material.md) / [다음 문서 >>](./04-rotation-direction.md)

[상위 문서로 돌아가기](./README.md)

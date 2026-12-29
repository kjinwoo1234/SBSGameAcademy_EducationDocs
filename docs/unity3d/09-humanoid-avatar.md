# Chapter 09 휴머노이드 리그와 아바타

## 학습 목표

- 3D 캐릭터 애니메이션이 뼈대를 움직여 만들어진다는 것을 설명할 수 있다.
- 모델의 Rig 탭에서 Animation Type을 Humanoid로 바꾸고 아바타의 뼈 연결을 확인할 수 있다.
- 동작 파일을 임포트하고 Loop Time과 Root Transform 설정을 정할 수 있다.
- 하나의 동작을 몸집이 다른 휴머노이드 캐릭터에 함께 쓰는 리타기팅을 해 볼 수 있다.

## 본문

### 09-1 뼈대로 움직이는 3D 캐릭터

2D 과정 Chapter 15의 애니메이션은 그림 여러 장을 차례로 바꿔 끼웠습니다. 3D에서 그렇게 하려면 모든 프레임마다 메시를 새로 만들어야 해서 너무 무겁습니다. 대신 메시 안에 **뼈대**를 심어 두고, 뼈를 움직이면 그 주변 살(메시)이 따라 움직이게 합니다.

| 용어 | 뜻 |
|---|---|
| **뼈**(Bone) | 캐릭터 안에 숨은 막대. 엉덩이, 허리, 팔, 손가락처럼 관절마다 하나 |
| **리그**(Rig) | 뼈들을 부모와 자식으로 이은 뼈대 전체 |
| **스키닝**(Skinning) | 메시의 각 점이 어느 뼈를 얼마나 따라갈지 정해 둔 것. 모델링 프로그램에서 미리 정해 온다 |
| **애니메이션 클립** | 시간에 따라 각 뼈를 얼마나 돌릴지 기록한 파일 |

`Player/Visual`을 펼쳐 보면 `Rig_Medium > root` 아래로 `hips`, `spine`, `upperleg.l` 같은 이름의 자식이 줄줄이 나옵니다. 이것이 뼈입니다. 하나를 선택해 Rotate 도구로 돌려 보면 그 부위의 살이 따라 움직입니다. 확인했으면 `Ctrl` + `Z`로 되돌립니다.

캐릭터에 붙은 그리기 컴포넌트도 Chapter 02의 Mesh Renderer가 아니라 **Skinned Mesh Renderer**입니다. 뼈를 따라 메시 모양을 매 프레임 바꿔 그리는 Renderer입니다.

![Hierarchy에서 펼친 Visual의 뼈 목록과, 왼팔 뼈를 돌려 팔이 들린 모험가: 1 hips부터 이어지는 뼈 이름, 2 선택한 왼팔 뼈 upperarm.l, 3 따라 움직인 팔, 4 Skinned Mesh Renderer 컴포넌트](./img/09-bones.png)

### 09-2 Generic과 Humanoid

뼈대는 모델마다 이름도 개수도 다릅니다. 어떤 모델은 허리 뼈가 `Spine`, 어떤 모델은 `mixamorig:Spine1`이고, 손가락 뼈가 있는 모델도 없는 모델도 있습니다. 이대로면 모험가용 달리기 동작을 해골 전사에게 쓸 수 없습니다. 뼈 이름이 다르기 때문입니다.

Unity는 사람 모양 뼈대를 **약속된 이름표**에 연결해 두는 방법을 줍니다. 모델마다 "우리 모델의 `Spine1`이 약속의 '척추'다", "우리 모델의 `L_Thigh`가 약속의 '왼쪽 허벅지'다"처럼 연결표를 만들어 두면, 동작은 약속의 이름표만 보고 움직입니다. 이 연결표를 **아바타**(Avatar)라고 하고, 이 방식을 **Humanoid**라고 합니다.

| Animation Type | 뜻 | 쓰는 곳 |
|---|---|---|
| None | 뼈대 없음 | 바위, 상자 |
| Generic | 모델 자기 뼈 이름 그대로 움직인다. 그 모델 전용 동작만 쓸 수 있다 | 늑대, 거미, 문, 깃발 |
| Humanoid | 아바타를 거쳐 약속된 사람 뼈대로 움직인다. 다른 사람 모델의 동작도 쓸 수 있다 | 사람, 해골, 골렘처럼 팔다리 둘씩인 것 |

한 모델의 동작을 다른 모델에 옮겨 쓰는 것을 **리타기팅**(Retargeting)이라고 합니다. Humanoid로 두면 리타기팅이 자동으로 됩니다. 이 게임의 모험가, 해골 전사, 해골 궁수, 돌 골렘은 모두 Humanoid로 두고 같은 동작 묶음을 나눠 씁니다.

### 09-3 모델을 Humanoid로

1. Project 창에서 Chapter 03의 모험가 모델 `KayKit_Adventurers/KayKit_Adventurers_2.0_FREE/Characters/fbx/Knight.fbx`를 선택한다.
2. Inspector의 **Rig** 탭을 열고 **Animation Type**을 `Humanoid`로 바꾼다.
3. **Avatar Definition**이 `Create From This Model`인지 확인하고 **Apply**를 누른다.
4. 성공하면 Avatar Definition 아래의 **Configure...** 버튼을 누를 수 있게 된다. Project 창에서 `Knight.fbx` 왼쪽 화살표를 눌러 펼치면 그 안에 `KnightAvatar`가 생겨 있다.

![Knight.fbx의 Rig 탭: 1 Animation Type Humanoid, 2 Avatar Definition Create From This Model, 3 누를 수 있게 된 Configure 버튼, 4 Apply 버튼, 5 Project 창에 생긴 KnightAvatar](./img/09-rig-humanoid.png)

Unity는 뼈 이름과 위치를 보고 약속의 이름표를 스스로 연결합니다. 잘 연결됐는지 **Configure...** 를 눌러 확인합니다.

1. **Configure...** 를 누른다. 저장하라는 창이 뜨면 씬을 저장한다. 아바타를 보는 전용 화면으로 바뀐다.
2. Inspector에 사람 모양 그림이 보이고, 동그라미가 모두 **초록색**이면 잘 연결된 것이다. 빨간색은 못 찾은 뼈다.
3. **Body**, **Head**, **Left Hand**, **Right Hand** 탭을 눌러 부위별로 본다. 점선 동그라미는 없어도 되는 뼈다.
4. 오른쪽 아래 **Done**을 눌러 돌아온다.

![아바타 Configure 화면: 1 Body 탭의 사람 모양 그림과 초록 동그라미들, 2 Hips, Spine 칸에 연결된 모델의 뼈 이름(점선인 Chest 칸은 비어 있음), 3 Scene 뷰에 초록으로 표시된 뼈대, 4 Done 버튼](./img/09-avatar-configure.png)

빨간 동그라미가 있으면 그 칸 오른쪽 작은 동그라미를 눌러 맞는 뼈를 직접 고르거나, 아래 **Mapping > Automap**을 다시 눌러 봅니다. Configure 화면에서 캐릭터가 팔을 벌린 **T자 자세**가 아니면 **Pose > Enforce T-Pose**를 누릅니다. 아바타는 T자 자세를 기준으로 뼈 방향을 기록하기 때문입니다.

### 09-4 동작 파일 가져오기

동작 파일은 `KayKit_CharacterAnimations/KayKit_Character_Animations_1.1/Animations/fbx/Rig_Medium` 폴더에 있습니다. 파일 하나에 비슷한 동작 여러 개가 클립으로 묶여 있습니다. `Rig_Medium_General.fbx`에는 서기(`Idle_A`)와 피격, 사망이, `Rig_Medium_MovementBasic.fbx`에는 걷기(`Walking_A`), 달리기(`Running_A`), 점프(`Jump_Start`, `Jump_Idle`, `Jump_Land`)가, `Rig_Medium_MovementAdvanced.fbx`에는 구르기(`Dodge_Forward`)가, `Rig_Medium_CombatMelee.fbx`와 `Rig_Medium_CombatRanged.fbx`에는 공격 동작이 들어 있습니다. 모험가와 해골이 모두 같은 `Rig_Medium` 뼈대라서 이 동작을 함께 씁니다. 이 파일들에도 뼈대가 들어 있으므로 역시 Humanoid로 바꿔야 합니다. 다만 아바타를 새로 만들지 않고 **모험가의 아바타를 빌려 씁니다.**

1. `Rig_Medium` 폴더의 FBX 파일을 모두 선택한다. `Shift`를 누른 채 첫 파일과 마지막 파일을 누르면 된다.
2. **Rig** 탭에서 **Animation Type**을 `Humanoid`로, **Avatar Definition**을 `Copy From Other Avatar`로 바꾼다.
3. **Source** 칸에 `KnightAvatar`를 넣고 **Apply**를 누른다.

동작 파일 안의 클립은 FBX를 펼치면 삼각형 재생 아이콘으로 보입니다. Animation 탭의 **Clips** 목록에도 클립 이름이 나옵니다. 클립을 선택하고 Inspector 아래쪽 미리보기 창의 재생 버튼을 누르면 동작을 볼 수 있습니다.

### 09-5 Animation 탭 설정

동작 파일을 선택하고 **Animation** 탭을 열면 **Clips** 목록에서 클립을 하나씩 골라 설정합니다. 2D 과정 Chapter 15의 **Loop Time**과 같은 설정이 여기에 있고, 3D에만 있는 **Root Transform** 설정이 더 있습니다.

| 칸 | 뜻 | 서기, 걷기, 달리기, `Jump_Idle` | `Jump_Start`, `Jump_Land` | 공격, 구르기 |
|---|---|---|---|---|
| Loop Time | 끝나면 처음부터 반복 | 켬 | 끔 | 끔 |
| Loop Pose | 끝과 처음 자세를 맞춰 이음매를 없앤다 | 켬 | 끔 | 끔 |
| Root Transform Rotation > Bake Into Pose | 동작 중 몸이 도는 것을 자세에만 남기고, 캐릭터가 보는 방향은 돌리지 않는다 | 켬 | 켬 | 켬 |
| Root Transform Position (Y) > Bake Into Pose | 동작 중 몸이 오르내리는 것을 자세에만 남기고, 캐릭터 높이는 바꾸지 않는다 | 켬 | 켬 | 켬 |
| Root Transform Position (XZ) > Bake Into Pose | 동작 중 몸이 앞으로 가는 것을 자세에만 남기고, 캐릭터 위치는 옮기지 않는다 | 켬 | 켬 | Chapter 11에서 정한다 |

**루트**(Root)는 캐릭터 전체의 위치를 대표하는 점입니다. 동작을 기록한 사람은 실제로 걸으며 앞으로 나아갔기 때문에, 동작 파일에도 "몸이 앞으로 몇 미터 갔다"가 들어 있을 수 있습니다. **Bake Into Pose**를 끄면 이 이동을 루트의 이동으로 뽑아내고, Animator의 **Apply Root Motion**을 켜면 루트의 이동이 캐릭터를 실제로 옮깁니다(Chapter 11). Bake Into Pose를 켜면 이동을 루트로 뽑지 않고 몸의 자세에 그대로 남깁니다. 루트가 움직이지 않으므로 Apply Root Motion을 켜도 그 클립은 캐릭터를 옮기지 않습니다. 이 게임의 걷기와 달리기는 Character Controller가 옮기므로 Bake Into Pose를 켜 둡니다. 그렇지 않고 Apply Root Motion까지 켜면 코드로 한 번, 동작으로 또 한 번 움직여 두 배로 미끄러집니다. 자세에 남은 이동은 화면에 그대로 보이므로, 실제로 앞으로 나아가는 클립에 켜면 몸이 앞으로 가다가 반복할 때 처음 자리로 튀어 돌아옵니다. 이 장의 KayKit 클립은 처음부터 그 자리에서 움직이는 **제자리 동작**이라 이런 일이 없습니다.

Bake Into Pose 아래의 **Based Upon**은 루트의 방향과 위치를 무엇에 맞출지 정합니다. 처음에는 Rotation이 `Body Orientation`, Position (XZ)가 `Center of Mass`라서 몸통이 향한 쪽과 무게 중심에 맞춥니다. `Original`로 바꾸면 동작을 만든 사람이 파일에 정해 둔 앞 방향과 위치를 그대로 씁니다. 이 게임에서 설정하는 클립은 세 칸 모두 `Original`로 두어 기준을 하나로 맞춥니다.

설정 아래의 초록 불은 "이 클립의 끝과 처음이 잘 맞는다"는 뜻입니다. **loop match**가 빨간 불이면 이음매에서 몸이 튑니다. Loop Pose를 켜면 대부분 해결됩니다.

![Rig_Medium_MovementBasic.fbx의 Animation 탭: 1 Clips 목록에서 고른 Walking_A, 2 Loop Time과 Loop Pose 체크, 3 Root Transform Rotation, Position (Y), Position (XZ)의 Bake Into Pose 체크와 Original로 둔 Based Upon, 4 loop match 초록 불, 5 아래 미리보기 창의 제자리에서 걷는 모습](./img/09-animation-tab.png)

1. `Rig_Medium_General.fbx`의 `Idle_A`, `Rig_Medium_MovementBasic.fbx`의 `Walking_A`, `Running_A`를 하나씩 골라 Loop Time, Loop Pose, Root Transform 세 개의 Bake Into Pose를 모두 켠다. Based Upon 세 개를 `Original`로 바꾸고 Apply를 누른다.
2. 같은 파일의 `Jump_Start`, `Jump_Idle`, `Jump_Land`를 고른다. 공중에서 반복할 `Jump_Idle`만 Loop Time과 Loop Pose를 켠다. 셋 모두 Root Transform 세 개의 Bake Into Pose를 켜고 Based Upon을 `Original`로 바꾼 뒤 Apply를 누른다.

### 09-6 첫 애니메이션 재생

동작이 캐릭터에 입혀지는지 확인해 봅니다. 2D 과정 Chapter 16처럼 Animator Controller를 만들어 연결합니다.

1. `Assets/_Lantern`에 `Animations` 폴더를 만들고 **Create > Animation > Animator Controller**로 `PlayerAnimator`를 만든다.
2. 더블클릭해 Animator 창을 열고, `Rig_Medium_General.fbx` 안의 `Idle_A` 클립을 창 안으로 끌어다 놓는다. 주황색 기본 상태가 된다.
3. `Player/Visual`을 선택한다. 모델을 씬에 넣을 때 **Animator** 컴포넌트가 이미 붙어 있다.
4. Animator의 **Controller** 칸에 `PlayerAnimator`를, **Avatar** 칸에 `KnightAvatar`가 들어 있는지 확인한다.
5. **Apply Root Motion**의 체크를 끈다. Chapter 11에서 다시 다룬다.
6. 실행한다. 모험가가 T자 자세를 풀고 숨 쉬며 서 있다.

![Visual의 Animator 컴포넌트: 1 Controller 칸의 PlayerAnimator, 2 Avatar 칸의 KnightAvatar, 3 꺼진 Apply Root Motion](./img/09-animator-component.png)

Animator는 `Player`가 아니라 `Visual`에 붙어 있다는 점을 기억하세요. 뼈대가 `Visual` 아래에 있기 때문입니다. 스크립트에서 Animator를 찾을 때 이 점이 중요합니다.

### 09-7 리타기팅 해 보기

같은 `Idle_A` 동작을 몸집이 전혀 다른 큰 캐릭터에게도 입혀 봅니다. `KayKit_CharacterAnimations`에 든 `Mannequin_Large`는 모험가보다 덩치가 큰 `Rig_Large` 뼈대의 마네킹입니다. 이 과정은 이 마네킹에 돌 머티리얼을 입혀 보스 **돌 골렘**으로 씁니다(Chapter 21).

1. `KayKit_CharacterAnimations/KayKit_Character_Animations_1.1/Mannequin Character/characters/Mannequin_Large.fbx`를 선택하고 Rig 탭에서 Humanoid, `Create From This Model`로 Apply한다. Configure로 동그라미가 모두 초록인지 확인한다.
2. `Mannequin_Large.fbx`를 씬의 모험가 옆에 끌어다 놓는다.
3. 마네킹의 Animator **Controller** 칸에 `PlayerAnimator`를 넣는다. Avatar 칸에는 `Mannequin_LargeAvatar`가 들어 있다.
4. 실행한다. 덩치 큰 마네킹이 모험가와 똑같이 숨 쉬며 서 있다.

`Idle_A` 동작은 모험가의 아바타로 가져왔는데, 마네킹은 뼈대 크기가 다른데도 자기 아바타를 거쳐 같은 동작을 합니다. 약속된 이름표 덕분입니다. 확인했으면 마네킹을 씬에서 지웁니다. Chapter 21에서 보스로 다시 씁니다.

> 팔이 아주 길거나 다리가 짧은 캐릭터는 리타기팅된 동작에서 손이 몸을 파고들거나 발이 바닥에 뜰 수 있습니다. 이럴 때는 그 캐릭터 전용 동작을 따로 쓰는 것이 낫습니다.

### 09-8 따라하기 — 서서 숨 쉬는 모험가

1. `Knight.fbx`를 Humanoid로 바꾸고 Configure에서 모든 동그라미가 초록인지 확인한다.
2. `Rig_Medium` 폴더의 동작 파일을 모두 Humanoid, `Copy From Other Avatar`, Source `KnightAvatar`로 바꾼다.
3. 09-5의 표대로 서기, 걷기, 달리기, 점프 클립의 Loop Time, Loop Pose, Bake Into Pose를 정하고 Based Upon은 모두 `Original`로 바꾼다.
4. 미리보기 창에서 `Walking_A`가 제자리 걸음인지 확인한다.
5. `PlayerAnimator`를 만들어 `Idle_A`를 기본 상태로 두고 `Visual`의 Animator에 넣는다. Apply Root Motion은 끈다.
6. 실행해 숨 쉬는 모험가를 확인한다. 걸어 보면 서 있는 자세로 미끄러진다.
7. `Mannequin_Large`로 리타기팅을 해 본 뒤 마네킹을 지운다.

## 연습문제

### 1. Animation Type 고르기

두 발로 걷는 오크, 네 발로 걷는 늑대, 열리고 닫히는 보물 상자의 Animation Type을 Generic과 Humanoid 중에서 고르고 이유를 쓰세요.

<details><summary>정답</summary>

- 오크: Humanoid. 사람과 같은 뼈대라 아바타를 거쳐 다른 사람 모델의 동작을 함께 쓸 수 있다.
- 늑대: Generic. 네 발 뼈대는 Humanoid의 약속된 사람 뼈대에 맞지 않는다.
- 보물 상자: Generic. 뚜껑 뼈 한두 개를 자기 이름 그대로 움직이면 된다. 뼈가 아예 없으면 None으로 둔다.

</details>

### 2. 두 번 움직이는 달리기

몸이 앞으로 나아가는 이동이 들어 있는 달리기 동작을 새로 받았습니다. 이 동작의 Root Transform Position (XZ)에서 Bake Into Pose를 끄고, Animator의 Apply Root Motion을 켠 채 Character Controller로도 움직이면 어떤 일이 생기는지 쓰세요.

<details><summary>정답</summary>

동작이 루트를 앞으로 옮기는 만큼과 코드가 Character Controller로 옮기는 만큼이 더해집니다. 캐릭터가 의도보다 빨리 나아가고, 발과 바닥이 맞지 않아 미끄러져 보입니다.

</details>

### 3. 빨간 동그라미 고치기

새로 받은 캐릭터를 Humanoid로 바꿨더니 Configure 화면에 빨간 동그라미가 두 개 있습니다. 해 볼 수 있는 방법 두 가지를 쓰세요.

<details><summary>정답</summary>

- 빨간 칸 오른쪽의 작은 동그라미를 눌러 맞는 뼈를 직접 고른다.
- 아래 **Mapping > Automap**을 다시 누른다.

캐릭터가 T자 자세가 아니면 **Pose > Enforce T-Pose**도 함께 누릅니다.

</details>

---

[<< 이전 문서](./08-jump-slope.md) / [다음 문서 >>](./10-locomotion-blend-tree.md)

[상위 문서로 돌아가기](./README.md)

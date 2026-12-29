# Unity 3D 자습 자료

[Unity 2D 과정](../unity2d/README.md)을 마친 사람이 **3인칭 3D 액션 게임 한 편**을 만들며 3D 기능을 배우는 자료입니다.
완성할 게임은 등불을 든 모험가가 안개 낀 숲의 옛 사원에 들어가 해골 전사와 해골 궁수를 물리치고, 사원을 지키는 돌 골렘(보스)을 쓰러뜨리는 **Lantern**입니다.
장 번호는 만드는 순서입니다. 앞 장에서 만든 씬과 스크립트를 뒤 장에서 이어서 고치므로 순서대로 진행합니다.

![완성한 게임 Lantern의 플레이 화면: 등불을 든 모험가가 안개 낀 숲에서 해골 전사와 싸우는 장면, 왼쪽 위 체력바와 적 머리 위 체력바](./img/00-lantern-gameplay.png)

## 권장 대상

- Unity 2D 과정을 끝까지 마친 학습자
- 2D 게임은 만들어 봤지만 3D 게임은 처음인 학습자

## 선수지식

- [Unity 2D 과정](../unity2d/README.md) Chapter 01~35. 에디터 사용법, 컴포넌트와 스크립트, Input System, ScriptableObject, Animator Controller, 상태 머신, 프리팹, 파티클, UI, 사운드, 빌드는 이 과정에서 다시 설명하지 않습니다. 처음 보는 말이 나오면 2D 과정의 같은 이름을 찾아 복습하세요.
- [C#](../csharp/README.md) 과정 Chapter 01~26

## 완주 후 역량

- 3D 모델과 머티리얼을 가져와 씬을 꾸미고, 3D 공간의 위치와 회전을 코드로 다룰 수 있다.
- Character Controller와 Cinemachine으로 3인칭 캐릭터와 카메라를 만들 수 있다.
- 휴머노이드 아바타, 블렌드 트리, 루트 모션, 애니메이션 이벤트로 캐릭터를 움직일 수 있다.
- Terrain, 라이팅, 포스트 프로세싱으로 분위기 있는 야외 레벨을 만들 수 있다.
- 3D 물리 질의와 NavMesh로 전투와 적 AI를 만들 수 있다.
- 3D 게임의 성능을 확인하고 줄여서 Windows용으로 빌드할 수 있다.

## 읽기 전에

- **에디터 버전**: 2D 과정과 같은 Unity 6(6000.6)의 영어 에디터 기준입니다. 메뉴와 창 이름은 화면에 보이는 영어 그대로 적었습니다. 다른 Unity 6 버전이면 메뉴 위치가 조금 다를 수 있으니 같은 이름을 찾아 진행하세요.
- **새 프로젝트**: 2D 과정의 Bastion 프로젝트를 고치지 않고 새 3D 프로젝트를 만듭니다. 2D 과정에서 만든 공용 코드(상태 머신, 체력, 피해)는 필요한 장에서 3D에 맞게 다시 적습니다.
- **완성본**: 장마다 만든 결과를 [Lantern 완성본 저장소](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyLantern)에서 받을 수 있습니다. `ch12` 태그를 체크아웃하면 Chapter 12를 마친 상태가 됩니다. 막히면 같은 이름의 파일을 열어 비교하고, 앞 장을 놓쳤으면 앞 장의 태그에서 이어서 시작하세요.
- **그림과 소리**: [Lantern 에셋 묶음](https://github.com/kjinwoo1234/SBSGameAcademy_Sample_MyLantern/archive/refs/tags/assets.zip)을 내려받아 씁니다. 넣는 방법과 폴더 구성은 Chapter 03에서 다룹니다.
- 본 과정 문서에는 설치용 공식 주소와 완성본 저장소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

### Part 01. 3D로 넘어가기

- [Chapter 01 3D 프로젝트와 Scene 뷰](./01-3d-project-scene-view.md)
- [Chapter 02 메시와 머티리얼](./02-mesh-material.md)
- [Chapter 03 3D 모델 가져오기](./03-import-3d-model.md)
- [Chapter 04 3D 회전과 방향](./04-rotation-direction.md)

### Part 02. 3인칭 플레이어

- [Chapter 05 Character Controller로 걷기](./05-character-controller.md)
- [Chapter 06 3인칭 카메라](./06-third-person-camera.md)
- [Chapter 07 카메라 기준 이동과 회전](./07-camera-relative-move.md)
- [Chapter 08 점프와 경사로](./08-jump-slope.md)

### Part 03. 휴머노이드 애니메이션

- [Chapter 09 휴머노이드 리그와 아바타](./09-humanoid-avatar.md)
- [Chapter 10 이동 블렌드 트리](./10-locomotion-blend-tree.md)
- [Chapter 11 루트 모션과 애니메이션 이벤트](./11-root-motion-animation-event.md)
- [Chapter 12 상태 머신과 구르기](./12-state-machine-roll.md)

### Part 04. 월드 만들기

- [Chapter 13 Terrain으로 지형 만들기](./13-terrain.md)
- [Chapter 14 라이팅과 그림자](./14-lighting-shadow.md)
- [Chapter 15 포스트 프로세싱과 분위기](./15-post-processing.md)

### Part 05. 전투

- [Chapter 16 3D 물리와 판정](./16-physics-3d.md)
- [Chapter 17 근접 공격과 무기](./17-melee-weapon.md)
- [Chapter 18 조준과 투사체](./18-aim-projectile.md)

### Part 06. 적과 보스

- [Chapter 19 NavMesh로 길 찾기](./19-navmesh.md)
- [Chapter 20 적 AI: 시야, 순찰, 추격](./20-enemy-ai.md)
- [Chapter 21 보스: 돌 골렘](./21-boss-golem.md)

### Part 07. 마무리

- [Chapter 22 월드 공간 UI](./22-world-space-ui.md)
- [Chapter 23 3D 사운드와 오디오 믹서](./23-3d-sound-mixer.md)
- [Chapter 24 최적화와 빌드](./24-optimization-build.md)

### Part 08. 보충

본편을 마친 뒤 하거나, 장 첫머리에 적힌 장까지 마친 뒤 언제든 끼워 넣어도 되는 장입니다.

- [Chapter 25 URP 구조와 렌더링 순서](./25-urp-rendering-overview.md) — Chapter 12 뒤
- [Chapter 26 Shader Graph와 피격 플래시](./26-shader-graph-hit-flash.md) — Chapter 15, 25 뒤
- [Chapter 27 3D 파티클로 타격·폭발 이펙트](./27-3d-particle-effects.md) — Chapter 18, 25 뒤
- [Chapter 28 스태미나와 쿨다운 HUD](./28-stamina-cooldown-hud.md) — Chapter 23 뒤
- [Chapter 29 인벤토리와 드래그 앤 드롭](./29-inventory-drag-drop.md) — Chapter 23 뒤
- [Chapter 30 타이틀, 일시정지, 클리어 화면](./30-title-pause-clear.md) — Chapter 23 뒤

---

[상위 문서로 돌아가기](../../README.md)

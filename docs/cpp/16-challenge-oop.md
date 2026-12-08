# Chapter 16 도전! OOP 미니 프로젝트

## 학습 목표

- 요구사항을 클래스와 책임의 표로 정리한 뒤 구현 순서를 정할 수 있다.
- 추상 기반 클래스, 파생 클래스, 인터페이스를 한 프로그램에서 역할에 맞게 쓸 수 있다.
- `vector<unique_ptr<T>>`로 여러 종류의 객체를 소유하고 다형적으로 처리할 수 있다.
- 전투 규칙을 캐릭터 클래스와 분리된 클래스에 둘 수 있다.
- 새 몬스터나 새 스킬을 기존 코드를 고치지 않고 추가할 수 있다.
- 단계마다 실행해 확인하면서 프로그램을 키울 수 있다.

## 본문

### 16-1 만들 프로그램

만들 프로그램의 이름은 **턴제 아레나**입니다. 플레이어가 직업을 고르고, 몬스터 무리를 세 번 연속으로 상대합니다. 새 문법은 나오지 않습니다. Chapter 11부터 15까지 배운 클래스, 상속, 가상 함수, 추상 클래스, 인터페이스를 프로그램 하나에 모읍니다.

**OOP**는 Object-Oriented Programming의 줄임말이고, 우리말로 **객체지향 프로그래밍**이라고 합니다. 데이터와 그 데이터를 다루는 함수를 객체로 묶고, 객체마다 맡을 일을 나눈 뒤 서로 협력하게 만드는 방식입니다. Chapter 11부터 써 온 방식에 붙은 이름입니다.

**규칙**

| 항목 | 내용 |
|---|---|
| 직업 | 전사와 마법사 2종. 능력치와 가진 스킬이 다르다 |
| 몬스터 | `Slime`, `Goblin`, `Orc`, `Dragon` 4종. 종류마다 공격 방식이 다르다 |
| 웨이브 | 3웨이브. 1웨이브 `Slime` 둘, 2웨이브 `Goblin`과 `Orc`, 3웨이브 `Dragon` |
| 턴 | 플레이어가 먼저 행동하고, 살아 있는 몬스터가 차례로 공격한다 |
| 행동 | 공격, 스킬, 포션 가운데 하나를 번호로 고른다 |
| 스킬 | MP를 써서 사용한다. 강타, 화염구, 치유 3종 |
| 포션 | HP를 50 회복한다. 웨이브 사이 상점에서 골드로 산다 |
| 성장 | 몬스터를 쓰러뜨리면 경험치와 골드를 얻고, 경험치가 차면 레벨이 오른다 |
| 승패 | 3웨이브를 모두 넘기면 승리, 플레이어의 HP가 0이 되면 패배 |
| 기록 | 결과 한 줄을 `record.txt`에 이어 쓰고, 다음 실행의 첫 화면에 최근 기록 다섯 줄을 보인다 |

**완성한 프로그램의 실행 예**

이름에 `Arin`, 직업에 `1`을 입력하고 끝까지 진행한 화면입니다. `>` 뒤의 글자가 키보드로 입력한 값입니다. 피해량과 치명타는 난수로 정해지므로 실행할 때마다 달라집니다.

**실행 결과(한 예)**

```text
===== 턴제 아레나 =====
최근 기록
  아직 기록이 없습니다.
이름 > Arin
직업 1.전사 2.마법사 > 1

===== 웨이브 1 =====

[1턴] Arin HP 180/180 MP 30/30 Lv.1 포션 2 골드 0
  1) Slime HP 30/30
  2) Slime HP 30/30
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Slime에게 16 피해
Slime의 몸통 박치기! Arin에게 5 피해
Slime의 몸통 박치기! Arin에게 5 피해

[2턴] Arin HP 170/180 MP 30/30 Lv.1 포션 2 골드 0
  1) Slime HP 14/30
  2) Slime HP 30/30
1.공격 2.스킬 3.포션 > 1
Arin의 공격! 치명타! Slime에게 38 피해
Slime 처치! 경험치 +20, 골드 +10
Slime의 몸통 박치기! Arin에게 6 피해

[3턴] Arin HP 164/180 MP 30/30 Lv.1 포션 2 골드 10
  1) Slime HP 30/30
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Slime에게 18 피해
Slime의 몸통 박치기! Arin에게 6 피해

[4턴] Arin HP 158/180 MP 30/30 Lv.1 포션 2 골드 10
  1) Slime HP 12/30
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Slime에게 21 피해
Slime 처치! 경험치 +20, 골드 +10
Arin 레벨 업! Lv.2
웨이브 1 클리어!
[상점] 골드가 부족해 그냥 지나갑니다.

===== 웨이브 2 =====

[1턴] Arin HP 210/210 MP 40/40 Lv.2 포션 2 골드 20
  1) Goblin HP 45/45
  2) Bat HP 25/25
  3) Orc HP 80/80
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Goblin에게 50 피해
Goblin 처치! 경험치 +35, 골드 +20
Bat의 물기! Arin에게 5 피해
Orc의 공격! Arin에게 14 피해

[2턴] Arin HP 191/210 MP 30/40 Lv.2 포션 2 골드 40
  1) Bat HP 25/25
  2) Orc HP 80/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! 치명타! Bat에게 56 피해
Bat 처치! 경험치 +25, 골드 +15
Orc의 강타! Arin에게 26 피해

[3턴] Arin HP 165/210 MP 30/40 Lv.2 포션 2 골드 55
  1) Orc HP 80/80
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Orc에게 50 피해
Orc의 공격! Arin에게 12 피해

[4턴] Arin HP 153/210 MP 20/40 Lv.2 포션 2 골드 55
  1) Orc HP 30/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Orc에게 21 피해
Orc의 강타! Arin에게 24 피해

[5턴] Arin HP 129/210 MP 20/40 Lv.2 포션 2 골드 55
  1) Orc HP 9/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Orc에게 23 피해
Orc 처치! 경험치 +60, 골드 +35
Arin 레벨 업! Lv.3
웨이브 2 클리어!
[상점] 포션 1개 30골드. 몇 개 살까요? 0~3 > 3
포션 3개 구매. 남은 골드 0

===== 웨이브 3 =====

[1턴] Arin HP 240/240 MP 50/50 Lv.3 포션 5 골드 0
  1) Dragon HP 300/300
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Dragon에게 60 피해
Dragon의 공격! Arin에게 35 피해

[2턴] Arin HP 205/240 MP 40/50 Lv.3 포션 5 골드 0
  1) Dragon HP 240/300
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Dragon에게 60 피해
Dragon의 공격! Arin에게 36 피해

[3턴] Arin HP 169/240 MP 30/50 Lv.3 포션 5 골드 0
  1) Dragon HP 180/300
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Dragon에게 60 피해
Dragon의 화염 숨결! Arin에게 45 피해

[4턴] Arin HP 124/240 MP 20/50 Lv.3 포션 5 골드 0
  1) Dragon HP 120/300
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Dragon에게 60 피해
Dragon의 공격! Arin에게 29 피해

[5턴] Arin HP 95/240 MP 10/50 Lv.3 포션 5 골드 0
  1) Dragon HP 60/300
1.공격 2.스킬 3.포션 > 3
Arin 포션 사용! HP 145/240
Dragon의 공격! Arin에게 31 피해

[6턴] Arin HP 114/240 MP 10/50 Lv.3 포션 4 골드 0
  1) Dragon HP 60/300
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Dragon에게 60 피해
Dragon 처치! 경험치 +300, 골드 +200
Arin 레벨 업! Lv.4
Arin 레벨 업! Lv.5
웨이브 3 클리어!

모든 웨이브를 돌파했습니다. 승리!
기록: Arin 전사 웨이브 3/3 Lv.5 골드 200
```

화면에서 읽어 낼 수 있는 것을 정리합니다.

- 한 턴은 "상태 출력 → 플레이어 행동 → 쓰러진 몬스터 정리 → 몬스터들의 공격" 순서로 진행됩니다.
- 상태 줄은 `Arin HP 180/180 MP 30/30 Lv.1 포션 2 골드 0`처럼 이름, HP, MP, 레벨, 포션 수, 골드를 한 줄에 보입니다.
- 공격 기록은 `Arin의 공격! Slime에게 16 피해`처럼 "누가 무엇을 했는지"와 "누가 얼마나 맞았는지"가 한 줄에 이어집니다.
- 몬스터마다 공격 기록의 문구가 다릅니다. `Orc`는 두 턴에 한 번 강타를 쓰고, `Dragon`은 세 턴에 한 번 화염 숨결을 씁니다.
- 2웨이브의 `Bat`은 마지막 단계에서 추가하는 몬스터입니다. 기존 코드를 거의 건드리지 않고 새 몬스터를 넣을 수 있는지 확인하는 데 씁니다.

**만드는 순서**

한 번에 다 만들지 않습니다. 열 단계로 나누고, 단계가 끝날 때마다 실행해서 그 단계에서 만든 것이 동작하는지 확인합니다. 한 단계에서 오류가 나면 그 단계에서 새로 쓴 코드만 보면 되므로 원인을 찾기 쉽습니다.

| 단계 | 만드는 것 | 쓰이는 내용 |
|---|---|---|
| 1 | `Character` 추상 기반 클래스 | 클래스와 파일 나누기 Chapter 11, 순수 가상 함수 Chapter 15, 가상 소멸자 Chapter 14 |
| 2 | `Player` | 기반 생성자 호출 Chapter 13, `override` Chapter 14 |
| 3 | `Monster`와 파생 클래스 4종 | 다형성과 `final` Chapter 14, 인터페이스 Chapter 15 |
| 4 | 난수와 치명타 | `rand`와 `srand` C 과정 Chapter 28, `static_cast` Chapter 03 |
| 5 | `Battle` | `enum class`와 `switch` Chapter 04, 입력 검증 Chapter 05, `vector<unique_ptr<T>>` Chapter 10과 14 |
| 6 | 스킬 | 추상 클래스와 교체 가능한 멤버 Chapter 15 |
| 7 | 직업 선택 | `unique_ptr`를 돌려주는 함수 Chapter 10, 상속과 포함의 선택 Chapter 13 |
| 8 | 웨이브 진행 | `vector`를 값으로 돌려주기 Chapter 08 |
| 9 | 기록 저장 | 이어 쓰기 모드, `getline`, `ostringstream` Chapter 12 |
| 10 | 새 몬스터 추가 | 반복문을 고치지 않는 확장 Chapter 14 |

**프로젝트 준비**

Chapter 01의 방법으로 새 콘솔 앱 프로젝트를 만들고 이름을 `Arena`로 정합니다. C++ 언어 표준을 C++17로 바꾸고, 만들어진 소스 파일의 이름을 `main.cpp`로 바꾼 뒤 내용을 비웁니다. 헤더 파일과 소스 파일은 Chapter 11에서 한 것처럼 프로젝트 → 새 항목 추가로 하나씩 추가합니다. 완성했을 때의 파일은 다음과 같습니다.

```text
Arena
├─ Character.h    Character.cpp     캐릭터 공통 부분
├─ Player.h       Player.cpp        플레이어, 직업 생성 함수
├─ IGoldHolder.h                    골드를 빼앗길 수 있는 대상의 인터페이스
├─ Monster.h      Monster.cpp       몬스터 5종, 웨이브 생성 함수
├─ Skill.h        Skill.cpp         스킬 3종
├─ Battle.h       Battle.cpp        한 번의 전투
├─ Util.h         Util.cpp          난수와 번호 입력
└─ main.cpp                         시작 화면, 웨이브 진행, 상점, 기록
```

### 16-2 클래스와 책임 정하기

코드를 쓰기 전에 어떤 클래스가 필요한지, 각 클래스가 무슨 일을 맡는지 표로 적습니다. 표가 먼저 있으면 구현하는 동안 "이 코드를 어디에 둘까"를 다시 고민하지 않아도 됩니다.

**명사에서 클래스 후보 찾기**

16-1의 규칙에서 명사를 뽑습니다. 플레이어, 몬스터, 슬라임, 고블린, 오크, 드래곤, 스킬, 강타, 화염구, 치유, 포션, 골드, 웨이브, 전투, 기록이 나옵니다. 이 가운데 스스로 데이터와 동작을 가지는 것이 클래스 후보입니다.

- 포션과 골드는 개수만 있으면 되므로 `Player`의 `int` 멤버로 충분합니다.
- 웨이브는 "몬스터 목록을 만드는 일"이므로 함수 하나로 충분합니다.
- 기록은 문자열 한 줄을 파일에 쓰는 일이므로 함수로 충분합니다.

모든 명사를 클래스로 만들 필요는 없습니다. 데이터 하나, 함수 하나로 끝나는 것은 그대로 둡니다.

**클래스와 책임**

**책임**은 그 클래스가 맡아서 하는 일입니다. 한 클래스가 한 가지 책임에 집중하면, 규칙이 바뀔 때 고칠 곳이 한 곳으로 모입니다.

| 클래스 | 책임 | 아는 클래스 |
|---|---|---|
| `Character` | 이름, HP, 공격력을 가진다. 피해를 받고 회복한다. HP가 0과 최대 HP 사이에 있도록 지킨다 | 없음 |
| `Player` | 레벨, 경험치, 골드, 포션, MP, 스킬 목록을 가진다. 포션과 스킬을 쓴다 | `Character`, `Skill`, `IGoldHolder` |
| `Monster` | 쓰러졌을 때 주는 경험치와 골드를 가진다 | `Character` |
| `Slime`, `Goblin`, `Orc`, `Dragon` | 자기만의 공격 방식을 가진다 | `Monster` |
| `Skill` | 이름과 MP 비용을 가진다. 사용했을 때의 효과를 정한다 | `Character`, `Monster` |
| `PowerStrike`, `Fireball`, `HealingLight` | 스킬 하나의 효과를 구현한다 | `Skill` |
| `IGoldHolder` | "골드를 빼앗길 수 있다"는 약속 | 없음 |
| `Battle` | 한 번의 전투를 진행한다. 턴 순서, 행동 메뉴, 쓰러진 몬스터 정리, 보상 | `Player`, `Monster` |
| `main.cpp`의 함수들 | 시작 화면, 직업 선택, 웨이브 진행, 상점, 기록 저장 | `Player`, `Battle` |

"아는 클래스" 칸은 그 클래스의 코드에 이름이 등장하는 다른 클래스입니다. 이 칸이 짧을수록 다른 클래스가 바뀌어도 영향을 덜 받습니다. `Character`는 아무것도 모르고, `Battle`은 `Slime`이나 `Dragon` 같은 구체적인 몬스터 이름을 모릅니다.

전투 규칙을 `Player` 안에 넣지 않는 것이 핵심입니다. `Player`에 턴 순서와 메뉴까지 넣으면 `Player`가 "캐릭터의 상태"와 "전투 진행" 두 가지 책임을 지게 되고, 전투 규칙이 바뀔 때마다 `Player`를 고쳐야 합니다.

**상속과 포함 고르기**

Chapter 13의 질문 "A는 B의 한 종류인가?"를 관계마다 적용합니다.

| 관계 | 질문 | 결정 |
|---|---|---|
| `Player`와 `Character` | 플레이어는 캐릭터의 한 종류인가? 그렇다 | 상속 |
| `Slime`과 `Monster` | 슬라임은 몬스터의 한 종류인가? 그렇다 | 상속 |
| `Player`와 `Skill` | 플레이어는 스킬의 한 종류인가? 아니다. 플레이어가 스킬을 가진다 | 포함 |
| `Battle`과 `Player` | 전투는 플레이어의 한 종류인가? 아니다. 전투가 플레이어를 사용한다 | 참조 멤버 |
| 전사와 `Player` | 전사는 플레이어의 한 종류인가? 그렇게 볼 수도 있다 | 16-9에서 다시 판단 |

**추상 클래스와 인터페이스 고르기**

Chapter 15의 기준을 적용합니다. 데이터와 공통 구현을 물려주어야 하면 추상 기반 클래스, 할 수 있는 일만 약속하면 인터페이스입니다.

| 타입 | 종류 | 이유 |
|---|---|---|
| `Character` | 추상 기반 클래스 | 이름, HP, `TakeDamage` 같은 공통 데이터와 구현을 물려준다. 공격 방식만 파생 클래스가 정한다 |
| `Monster` | 추상 기반 클래스 | 보상 데이터를 물려준다. 공격 방식은 여전히 정해지지 않았다 |
| `Skill` | 추상 기반 클래스 | 이름과 비용을 물려준다. 효과만 파생 클래스가 정한다 |
| `IGoldHolder` | 인터페이스 | 데이터 없이 "골드를 잃을 수 있다"는 약속만 있다 |

**클래스 그림**

화살표는 파생 클래스에서 기반 클래스를 향합니다.

```text
                    Character                          IGoldHolder
              이름, HP, 최대 HP, 공격력                 LoseGold() = 0
              TakeDamage(), Heal()                          ▲
              Attack() = 0                                  │
                ▲                ▲                          │
                │                │                          │
             Player ─────────────┼──────────────────────────┘
        레벨, 골드, 포션, MP     │
        스킬 목록              Monster
                              경험치, 골드 보상
                    ▲        ▲        ▲        ▲
                    │        │        │        │
                  Slime   Goblin     Orc     Dragon


                     Skill                    Battle
                 이름, MP 비용            Player& 와
                 Use() = 0               vector<unique_ptr<Monster>>& 를
              ▲        ▲        ▲        받아 한 번의 전투를 진행
              │        │        │
       PowerStrike  Fireball  HealingLight
```

`Player`는 `vector<unique_ptr<Skill>>`로 스킬 객체를 소유합니다. 몬스터 무리는 `vector<unique_ptr<Monster>>`에 담기고, `Battle`은 그 벡터를 참조로 받아 사용합니다.

**헤더가 포함하는 방향**

파일을 나누면 헤더끼리 포함하는 방향도 정해야 합니다. 이 프로젝트의 헤더는 다음 방향으로만 포함합니다.

```text
Character.h ◀── Monster.h ◀── Skill.h ◀── Player.h ◀── Battle.h
                                             │
IGoldHolder.h ◀──────────────────────────────┘
```

`Player.h`가 `Skill.h`를 포함하므로, `Skill.h`는 `Player.h`를 포함하지 않습니다. 두 헤더가 서로를 포함하면 컴파일러가 한쪽 클래스를 아직 모르는 상태에서 다른 쪽을 읽게 되어 오류가 납니다. 그래서 스킬의 `Use` 함수는 사용자를 `Player&`가 아니라 `Character&`로 받습니다. 스킬이 사용자에게 필요한 것은 이름, 공격력, 회복뿐이고 모두 `Character`에 있으므로 `Player`를 알 필요가 없습니다. 두 헤더가 서로를 포함해야 할 때의 해결 방법은 Chapter 24에서 다룹니다.

**설계 미리 점검하기**

Chapter 15의 점검 질문을 표에 대고 확인합니다.

| 질문 | 이 설계에서 |
|---|---|
| 기반 클래스에 가짜 구현이 있는가? | `Character::Attack`과 `Skill::Use`를 순수 가상 함수로 두어 가짜 구현을 만들지 않는다 |
| `switch`나 `dynamic_cast` 사슬로 종류를 나누는가? | `Battle`은 몬스터 종류를 묻지 않고 `Attack`만 부른다 |
| 한 클래스가 두 가지 이상 책임을 지는가? | 캐릭터 상태는 `Character`와 파생 클래스, 전투 진행은 `Battle`, 프로그램 흐름은 `main.cpp` |
| 구체 클래스 이름이 호출부에 꼭 필요한가? | 구체 클래스 이름은 객체를 만드는 함수 두 곳에만 나온다 |

### 16-3 1단계: `Character` 추상 기반

가장 먼저 만드는 것은 아무 클래스에도 기대지 않는 `Character`입니다. 다른 클래스가 모두 이 클래스 위에 올라가므로, 이 클래스가 맞게 동작하는지 따로 확인해 두면 뒤 단계가 편해집니다.

`Character`가 맡는 일은 세 가지입니다.

- 이름, HP, 최대 HP, 공격력을 `private` 멤버로 가집니다.
- `TakeDamage`와 `Heal`에서 HP가 0보다 작아지거나 최대 HP를 넘지 않게 막습니다. HP를 바꾸는 길이 이 두 함수뿐이므로 "0 ≤ HP ≤ 최대 HP"라는 규칙이 한 곳에서 지켜집니다.
- 공격 방식은 정하지 않고 순수 가상 함수 `Attack`으로 남깁니다.

```cpp
// Character.h
#pragma once
#include <string>

class Character
{
public:
    Character(const std::string& name, int hp, int attack);
    virtual ~Character() = default;

    const std::string& GetName() const;
    int GetHp() const;
    int GetMaxHp() const;
    int GetAttack() const;
    bool IsAlive() const;

    virtual void TakeDamage(int amount);
    void Heal(int amount);
    virtual void PrintStatus() const;
    virtual void Attack(Character& target) = 0;

private:
    std::string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};
```

```cpp
// Character.cpp
#include <iostream>
#include "Character.h"
using namespace std;

Character::Character(const string& name, int hp, int attack)
    : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
{
}

const string& Character::GetName() const
{
    return m_name;
}

int Character::GetHp() const
{
    return m_hp;
}

int Character::GetMaxHp() const
{
    return m_maxHp;
}

int Character::GetAttack() const
{
    return m_attack;
}

bool Character::IsAlive() const
{
    return m_hp > 0;
}

void Character::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
    cout << m_name << "에게 " << amount << " 피해" << endl;
}

void Character::Heal(int amount)
{
    m_hp += amount;
    if (m_hp > m_maxHp)
    {
        m_hp = m_maxHp;
    }
}

void Character::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp;
}
```

선언에서 눈여겨볼 줄을 하나씩 봅니다.

- `virtual ~Character() = default;`는 가상 소멸자입니다. 뒤 단계에서 `unique_ptr<Monster>`가 `Slime` 객체를 지우게 되는데, 기반 클래스의 소멸자가 가상이어야 파생 클래스의 소멸자까지 실행됩니다. 가상 함수가 하나라도 있는 클래스에는 가상 소멸자를 둡니다.
- `virtual void Attack(Character& target) = 0;`은 순수 가상 함수입니다. "캐릭터가 공격한다"는 사실은 공통이지만 어떻게 공격하는지는 종류마다 달라서 기반 클래스에 쓸 수 있는 본문이 없습니다. 매개변수가 `Character&`이므로 플레이어가 몬스터를 때릴 때도, 몬스터가 플레이어를 때릴 때도 같은 함수를 씁니다.
- `TakeDamage`가 `virtual`인 이유는 맞는 쪽이 피해를 다르게 받을 수 있기 때문입니다. 10단계의 `Bat`은 이 함수를 재정의해서 공격을 피합니다.
- `PrintStatus`는 `Arin HP 120/120`까지만 출력하고 줄을 바꾸지 않습니다. 파생 클래스가 같은 줄 뒤에 MP나 레벨을 덧붙일 수 있게 하기 위해서입니다. 줄바꿈은 부르는 쪽이 `cout << endl;`로 합니다.
- 헤더에는 `using namespace std;`를 쓰지 않고 `std::string`이라고 적습니다. Chapter 11에서 정한 규칙입니다.

피해 기록은 두 함수가 나눠서 출력합니다. 공격하는 쪽의 `Attack`이 `Arin의 공격! `까지 출력하고, 맞는 쪽의 `TakeDamage`가 `Slime에게 15 피해`를 출력하고 줄을 바꿉니다. 실제로 피해를 얼마나 받았는지는 맞는 쪽만 알기 때문입니다.

**테스트용 `main.cpp`**

`Character`는 추상 클래스라서 객체를 만들 수 없습니다. 확인하려면 `Attack`을 구현한 파생 클래스가 하나 필요합니다. 테스트에만 쓸 작은 클래스 `Dummy`를 `main.cpp` 안에 만듭니다.

```cpp
// main.cpp
#include <iostream>
#include <string>
#include "Character.h"
using namespace std;

class Dummy : public Character
{
public:
    Dummy(const string& name)
        : Character(name, 50, 7)
    {
    }

    void Attack(Character& target) override
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(GetAttack());
    }
};

int main()
{
    Dummy a("DummyA");
    Dummy b("DummyB");

    a.Attack(b);
    b.Attack(a);
    a.PrintStatus();
    cout << endl;
    b.PrintStatus();
    cout << endl;

    cout << "--- 범위 확인 ---" << endl;
    b.TakeDamage(100);
    b.PrintStatus();
    cout << endl;
    cout << "b 생존: " << boolalpha << b.IsAlive() << endl;
    a.Heal(999);
    a.PrintStatus();
    cout << endl;

    cout << "--- 기반 참조로 부르기 ---" << endl;
    Character& ref = a;
    ref.Attack(b);
    return 0;
}
```

**실행 결과**

```text
DummyA의 공격! DummyB에게 7 피해
DummyB의 공격! DummyA에게 7 피해
DummyA HP 43/50
DummyB HP 43/50
--- 범위 확인 ---
DummyB에게 100 피해
DummyB HP 0/50
b 생존: false
DummyA HP 50/50
--- 기반 참조로 부르기 ---
DummyA의 공격! DummyB에게 7 피해
```

- 첫 두 줄에서 `Attack`과 `TakeDamage`가 한 줄의 기록을 이어서 만듭니다.
- `b.TakeDamage(100);`으로 HP 43에서 100을 빼도 HP는 음수가 아니라 0입니다. `IsAlive()`는 `false`가 됩니다.
- `a.Heal(999);` 뒤에도 HP는 최대 HP인 50을 넘지 않습니다.
- 마지막 줄은 `Character&`로 `Attack`을 불렀는데 `Dummy::Attack`이 실행된 결과입니다. 기반 클래스 참조로 불러도 실제 객체의 함수가 실행됩니다.

**추상 클래스의 객체를 만들면**

`main`의 첫 줄에 `Character c("Nobody", 10, 1);`을 넣고 빌드하면 다음 오류가 납니다.

```text
main.cpp(24): error C2259: 'Character': 추상 클래스를 인스턴스화할 수 없습니다.
```

`Attack`의 본문이 없으므로 `Character` 객체는 만들 수 없습니다. 확인한 뒤 이 줄은 지웁니다.

### 16-4 2단계: `Player`

`Player`는 `Character`를 상속하고 플레이어에게만 있는 것을 더합니다. 이번 단계에서 더하는 것은 레벨, 경험치, 골드, 포션입니다. MP와 스킬은 6단계에서, 직업은 7단계에서 더합니다.

**`Character`에 성장 함수 추가**

레벨이 오르면 최대 HP와 공격력이 늘어야 합니다. 그런데 `m_maxHp`와 `m_attack`은 `Character`의 `private` 멤버라서 `Player`가 직접 바꿀 수 없습니다. 멤버를 `protected`로 바꾸면 모든 파생 클래스가 HP를 마음대로 바꿀 수 있게 되므로, 데이터는 `private`으로 두고 성장에 필요한 함수 하나만 `protected`로 엽니다. Chapter 13에서 정한 방법입니다.

```cpp
// Character.h: Attack 선언 아래에 protected 구역 추가
    virtual void Attack(Character& target) = 0;

protected:
    void Grow(int hp, int attack);

private:
```

```cpp
// Character.cpp: 파일 끝에 추가
void Character::Grow(int hp, int attack)
{
    m_maxHp += hp;
    m_hp = m_maxHp;
    m_attack += attack;
}
```

`Grow`는 최대 HP를 늘리고 HP를 가득 채운 뒤 공격력을 늘립니다. `protected`이므로 `main`에서는 부를 수 없고 `Player` 같은 파생 클래스의 멤버 함수 안에서만 부를 수 있습니다.

**`Player.h`와 `Player.cpp`**

```cpp
// Player.h
#pragma once
#include <string>
#include "Character.h"

class Player : public Character
{
public:
    Player(const std::string& name, int hp, int attack);

    void Attack(Character& target) override;
    void PrintStatus() const override;

    int GetLevel() const;
    int GetGold() const;
    int GetPotions() const;
    void AddGold(int amount);
    void AddPotion(int count);
    bool UsePotion();
    void GainExp(int exp);

private:
    int m_level;
    int m_exp;
    int m_gold;
    int m_potions;
};
```

```cpp
// Player.cpp
#include <iostream>
#include "Player.h"
using namespace std;

const int PotionHeal = 50;
const int ExpPerLevel = 40;

Player::Player(const string& name, int hp, int attack)
    : Character(name, hp, attack), m_level(1), m_exp(0), m_gold(0), m_potions(0)
{
}

void Player::Attack(Character& target)
{
    cout << GetName() << "의 공격! ";
    target.TakeDamage(GetAttack());
}

void Player::PrintStatus() const
{
    Character::PrintStatus();
    cout << " Lv." << m_level << " 포션 " << m_potions << " 골드 " << m_gold;
}

int Player::GetLevel() const
{
    return m_level;
}

int Player::GetGold() const
{
    return m_gold;
}

int Player::GetPotions() const
{
    return m_potions;
}

void Player::AddGold(int amount)
{
    m_gold += amount;
}

void Player::AddPotion(int count)
{
    m_potions += count;
}

bool Player::UsePotion()
{
    if (m_potions <= 0)
    {
        return false;
    }
    --m_potions;
    Heal(PotionHeal);
    cout << GetName() << " 포션 사용! HP " << GetHp() << "/" << GetMaxHp() << endl;
    return true;
}

void Player::GainExp(int exp)
{
    m_exp += exp;
    while (m_exp >= m_level * ExpPerLevel)
    {
        m_exp -= m_level * ExpPerLevel;
        ++m_level;
        Grow(30, 5);
        cout << GetName() << " 레벨 업! Lv." << m_level << endl;
    }
}
```

- 생성자의 `: Character(name, hp, attack)`은 기반 클래스 생성자를 골라 부르는 부분입니다. `Character`에는 기본 생성자가 없으므로 이 호출을 빼면 컴파일되지 않습니다.
- `Attack`과 `PrintStatus`에는 `override`를 붙였습니다. 시그니처를 잘못 적으면 컴파일러가 알려 줍니다.
- `PrintStatus`는 `Character::PrintStatus();`로 기반 클래스의 출력을 먼저 부르고 같은 줄에 레벨, 포션, 골드를 덧붙입니다.
- `UsePotion`은 포션이 없으면 아무것도 하지 않고 `false`를 돌려줍니다. "포션이 없습니다"라는 안내를 출력할지는 부른 쪽이 정합니다. `Player`는 화면 메뉴가 어떻게 생겼는지 모릅니다.
- `GainExp`의 `while`은 경험치를 한 번에 많이 받아 레벨이 두 단계 오르는 경우를 처리합니다. 레벨 1에서 2로 가려면 40, 2에서 3으로 가려면 80이 필요합니다.
- `PotionHeal`과 `ExpPerLevel`은 `Player.cpp` 안에서만 쓰는 상수입니다. 숫자를 코드 곳곳에 직접 쓰지 않고 이름을 붙여 한 곳에 모읍니다.

**테스트용 `main.cpp`**

몬스터 클래스가 아직 없으므로 1단계의 `Dummy`를 그대로 상대로 씁니다.

```cpp
// main.cpp
#include <iostream>
#include <string>
#include "Character.h"
#include "Player.h"
using namespace std;

class Dummy : public Character
{
public:
    Dummy(const string& name)
        : Character(name, 50, 7)
    {
    }

    void Attack(Character& target) override
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(GetAttack());
    }
};

int main()
{
    Player hero("Arin", 180, 20);
    Dummy dummy("Dummy");

    hero.AddPotion(1);
    hero.PrintStatus();
    cout << endl;

    cout << "--- 공격 주고받기 ---" << endl;
    hero.Attack(dummy);
    dummy.Attack(hero);
    dummy.Attack(hero);
    hero.PrintStatus();
    cout << endl;

    cout << "--- 포션 ---" << endl;
    if (!hero.UsePotion())
    {
        cout << "포션이 없습니다." << endl;
    }
    if (!hero.UsePotion())
    {
        cout << "포션이 없습니다." << endl;
    }

    cout << "--- 보상과 레벨 업 ---" << endl;
    hero.AddGold(30);
    hero.GainExp(25);
    hero.PrintStatus();
    cout << endl;
    hero.GainExp(25);
    hero.PrintStatus();
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 180/180 Lv.1 포션 1 골드 0
--- 공격 주고받기 ---
Arin의 공격! Dummy에게 20 피해
Dummy의 공격! Arin에게 7 피해
Dummy의 공격! Arin에게 7 피해
Arin HP 166/180 Lv.1 포션 1 골드 0
--- 포션 ---
Arin 포션 사용! HP 180/180
포션이 없습니다.
--- 보상과 레벨 업 ---
Arin HP 180/180 Lv.1 포션 0 골드 30
Arin 레벨 업! Lv.2
Arin HP 210/210 Lv.2 포션 0 골드 30
```

- 상태 줄이 `Character`가 출력한 `Arin HP 180/180` 뒤에 `Player`가 덧붙인 내용으로 이어집니다.
- 포션은 한 개뿐이었으므로 두 번째 `UsePotion`은 `false`를 돌려주고 `main`이 안내를 출력합니다.
- 경험치 25를 두 번 받으면 합이 50이 되어 40을 넘는 순간 레벨이 오릅니다. `Grow(30, 5)`로 최대 HP가 210이 되고 HP도 가득 찹니다. 남은 경험치 10은 다음 레벨로 넘어갑니다.

### 16-5 3단계: `Monster`와 파생 클래스

몬스터 네 종류는 공격 방식이 서로 다릅니다.

| 몬스터 | HP | 공격력 | 공격 방식 | 경험치 | 골드 |
|---|---|---|---|---|---|
| `Slime` | 30 | 5 | 몸통 박치기. 공격력만큼 피해 | 20 | 10 |
| `Goblin` | 45 | 8 | 공격한 뒤 골드를 5 훔친다 | 35 | 20 |
| `Orc` | 80 | 12 | 두 턴에 한 번 강타. 피해 2배 | 60 | 35 |
| `Dragon` | 300 | 30 | 세 턴에 한 번 화염 숨결. 피해 1.5배 | 300 | 200 |

**골드를 훔치려면**

`Goblin::Attack`은 `Character& target`을 받습니다. 그런데 골드는 `Player`에만 있고 `Character`에는 없습니다. 선택지는 세 가지입니다.

| 방법 | 문제 |
|---|---|
| `Character`에 골드를 넣는다 | 몬스터에게는 필요 없는 멤버가 모든 캐릭터에 생긴다 |
| `Goblin`이 `Player`로 다운캐스팅한다 | `Goblin`이 `Player`라는 구체 클래스에 묶인다. 골드를 가진 다른 대상이 생기면 `Goblin`을 고쳐야 한다 |
| "골드를 잃을 수 있다"는 인터페이스를 만든다 | `Goblin`은 그 약속만 안다 |

세 번째 방법을 씁니다. Chapter 15의 "기능이 있는지 물어보기"입니다.

```cpp
// IGoldHolder.h
#pragma once

class IGoldHolder
{
public:
    virtual ~IGoldHolder() = default;
    virtual int LoseGold(int amount) = 0;
};
```

`LoseGold`는 잃을 양을 받아 실제로 잃은 양을 돌려줍니다. 가진 골드가 3인데 5를 잃으라고 하면 3만 잃고 3을 돌려줍니다.

`Player`가 이 인터페이스를 구현합니다. 기반 클래스 `Character` 하나와 인터페이스 하나를 함께 상속합니다.

```cpp
// Player.h: 포함과 클래스 첫 줄
#include "Character.h"
#include "IGoldHolder.h"

class Player : public Character, public IGoldHolder
{
```

```cpp
// Player.h: AddGold 아래에 선언 추가
    void AddGold(int amount);
    int LoseGold(int amount) override;
```

```cpp
// Player.cpp: AddGold 정의 아래에 추가
int Player::LoseGold(int amount)
{
    if (amount > m_gold)
    {
        amount = m_gold;
    }
    m_gold -= amount;
    return amount;
}
```

**`Monster.h`와 `Monster.cpp`**

```cpp
// Monster.h
#pragma once
#include <string>
#include "Character.h"

class Monster : public Character
{
public:
    Monster(const std::string& name, int hp, int attack, int exp, int gold);

    int GetExp() const;
    int GetGold() const;

private:
    int m_exp;
    int m_gold;
};

class Slime : public Monster
{
public:
    Slime();
    void Attack(Character& target) override;
};

class Goblin : public Monster
{
public:
    Goblin();
    void Attack(Character& target) override;
};

class Orc : public Monster
{
public:
    Orc();
    void Attack(Character& target) override;

private:
    int m_turn;
};

class Dragon final : public Monster
{
public:
    Dragon();
    void Attack(Character& target) override;

private:
    int m_turn;
};
```

```cpp
// Monster.cpp
#include <iostream>
#include "IGoldHolder.h"
#include "Monster.h"
using namespace std;

Monster::Monster(const string& name, int hp, int attack, int exp, int gold)
    : Character(name, hp, attack), m_exp(exp), m_gold(gold)
{
}

int Monster::GetExp() const
{
    return m_exp;
}

int Monster::GetGold() const
{
    return m_gold;
}

Slime::Slime()
    : Monster("Slime", 30, 5, 20, 10)
{
}

void Slime::Attack(Character& target)
{
    cout << GetName() << "의 몸통 박치기! ";
    target.TakeDamage(GetAttack());
}

Goblin::Goblin()
    : Monster("Goblin", 45, 8, 35, 20)
{
}

void Goblin::Attack(Character& target)
{
    cout << GetName() << "의 공격! ";
    target.TakeDamage(GetAttack());

    if (IGoldHolder* holder = dynamic_cast<IGoldHolder*>(&target))
    {
        int stolen = holder->LoseGold(5);
        if (stolen > 0)
        {
            cout << GetName() << "의 소매치기! 골드 -" << stolen << endl;
        }
    }
}

Orc::Orc()
    : Monster("Orc", 80, 12, 60, 35), m_turn(0)
{
}

void Orc::Attack(Character& target)
{
    ++m_turn;
    if (m_turn % 2 == 0)
    {
        cout << GetName() << "의 강타! ";
        target.TakeDamage(GetAttack() * 2);
    }
    else
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(GetAttack());
    }
}

Dragon::Dragon()
    : Monster("Dragon", 300, 30, 300, 200), m_turn(0)
{
}

void Dragon::Attack(Character& target)
{
    ++m_turn;
    if (m_turn % 3 == 0)
    {
        cout << GetName() << "의 화염 숨결! ";
        target.TakeDamage(GetAttack() * 3 / 2);
    }
    else
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(GetAttack());
    }
}
```

- `Monster`는 `Attack`을 구현하지 않았으므로 여전히 추상 클래스입니다. `Monster` 객체는 만들 수 없고 `Slime` 같은 구체 클래스의 객체만 만들 수 있습니다.
- 파생 클래스의 생성자는 `Monster("Slime", 30, 5, 20, 10)`처럼 자기 능력치를 기반 생성자에 넘깁니다. 능력치 숫자가 종류마다 한 줄에 모여 있습니다.
- `Goblin::Attack`의 `dynamic_cast<IGoldHolder*>(&target)`은 대상이 골드를 잃을 수 있는 객체인지 묻습니다. 아니면 `nullptr`이 나와 `if` 블록을 건너뜁니다. `Goblin`은 `Player`라는 이름을 모릅니다.
- `Orc`와 `Dragon`은 자기가 몇 번째 공격인지 세는 `m_turn`을 가집니다. 이 멤버는 두 클래스에만 필요하므로 `Monster`에 올리지 않았습니다.
- `Dragon`에는 `final`을 붙였습니다. `Dragon`을 상속한 클래스는 만들 수 없습니다.

**테스트용 `main.cpp`**

네 종류를 `vector<unique_ptr<Monster>>` 하나에 담고 같은 반복문으로 공격시킵니다. 세 턴을 돌려야 `Orc`의 강타와 `Dragon`의 화염 숨결이 모두 나옵니다. 테스트에서는 플레이어가 쓰러지지 않도록 HP를 300으로 넉넉히 줍니다.

```cpp
// main.cpp
#include <iostream>
#include <memory>
#include <vector>
#include "Monster.h"
#include "Player.h"
using namespace std;

int main()
{
    Player hero("Arin", 300, 20);
    hero.AddGold(8);

    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Slime>());
    field.push_back(make_unique<Goblin>());
    field.push_back(make_unique<Orc>());
    field.push_back(make_unique<Dragon>());

    for (int turn = 1; turn <= 3; ++turn)
    {
        cout << "--- " << turn << "턴 ---" << endl;
        for (const auto& monster : field)
        {
            monster->Attack(hero);
        }
        hero.PrintStatus();
        cout << endl;
    }

    cout << "--- 반격 ---" << endl;
    hero.Attack(*field[0]);
    hero.Attack(*field[0]);
    for (const auto& monster : field)
    {
        monster->PrintStatus();
        cout << " 보상: 경험치 " << monster->GetExp() << ", 골드 " << monster->GetGold() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
--- 1턴 ---
Slime의 몸통 박치기! Arin에게 5 피해
Goblin의 공격! Arin에게 8 피해
Goblin의 소매치기! 골드 -5
Orc의 공격! Arin에게 12 피해
Dragon의 공격! Arin에게 30 피해
Arin HP 245/300 Lv.1 포션 0 골드 3
--- 2턴 ---
Slime의 몸통 박치기! Arin에게 5 피해
Goblin의 공격! Arin에게 8 피해
Goblin의 소매치기! 골드 -3
Orc의 강타! Arin에게 24 피해
Dragon의 공격! Arin에게 30 피해
Arin HP 178/300 Lv.1 포션 0 골드 0
--- 3턴 ---
Slime의 몸통 박치기! Arin에게 5 피해
Goblin의 공격! Arin에게 8 피해
Orc의 공격! Arin에게 12 피해
Dragon의 화염 숨결! Arin에게 45 피해
Arin HP 108/300 Lv.1 포션 0 골드 0
--- 반격 ---
Arin의 공격! Slime에게 20 피해
Arin의 공격! Slime에게 20 피해
Slime HP 0/30 보상: 경험치 20, 골드 10
Goblin HP 45/45 보상: 경험치 35, 골드 20
Orc HP 80/80 보상: 경험치 60, 골드 35
Dragon HP 300/300 보상: 경험치 300, 골드 200
```

- 반복문의 `monster->Attack(hero);` 한 줄이 종류마다 다른 함수를 실행합니다.
- 골드 8에서 시작해 1턴에 5, 2턴에 남은 3을 빼앗기고, 3턴에는 빼앗길 골드가 없어 소매치기 줄이 나오지 않습니다.
- `Orc`는 2턴에 강타로 24, `Dragon`은 3턴에 화염 숨결로 45의 피해를 줍니다.
- `Slime`은 HP 30에서 20씩 두 번 맞아 0이 됩니다. 40을 빼도 음수가 되지 않습니다.

### 16-6 4단계: 난수와 치명타

지금까지는 공격할 때마다 피해가 똑같았습니다. 피해에 변동을 주고, 플레이어의 공격에는 20% 확률의 치명타를 넣습니다. 난수는 C 과정 Chapter 28에서 쓴 `rand`와 `srand`를 그대로 씁니다.

**`Util.h`와 `Util.cpp`**

난수 함수는 어느 클래스에도 속하지 않는 도구이므로 따로 파일을 만들어 둡니다.

```cpp
// Util.h
#pragma once

int RandomRange(int min, int max);
bool RandomChance(int percent);
```

```cpp
// Util.cpp
#include <cstdlib>
#include "Util.h"
using namespace std;

int RandomRange(int min, int max)
{
    return min + rand() % (max - min + 1);
}

bool RandomChance(int percent)
{
    return rand() % 100 < percent;
}
```

- `RandomRange(min, max)`는 `min` 이상 `max` 이하의 정수를 돌려줍니다. `rand() % (max - min + 1)`은 0부터 `max - min`까지의 값이고, 여기에 `min`을 더합니다. `RandomRange(1, 6)`이면 `rand() % 6`이 0\~5이므로 결과는 1\~6입니다.
- `RandomChance(percent)`는 `percent`% 확률로 `true`를 돌려줍니다. `rand() % 100`은 0\~99이고, 이 값이 20보다 작은 경우는 100가지 가운데 20가지입니다.

**피해 계산 바꾸기**

피해를 정하는 함수를 `Character`에 하나 두고, 모든 `Attack`이 `GetAttack()` 대신 이 함수를 쓰게 합니다.

```cpp
// Character.h: protected 구역
protected:
    void Grow(int hp, int attack);
    int RollDamage() const;
```

```cpp
// Character.cpp: 포함 추가
#include "Character.h"
#include "Util.h"
```

```cpp
// Character.cpp: 파일 끝에 추가
int Character::RollDamage() const
{
    return RandomRange(m_attack * 8 / 10, m_attack * 12 / 10);
}
```

`RollDamage`는 공격력의 80%에서 120% 사이의 값을 돌려줍니다. `m_attack * 8 / 10`은 정수 계산입니다. 공격력이 20이면 16\~24, 공격력이 5이면 `5 * 8 / 10`이 4, `5 * 12 / 10`이 6이므로 4\~6입니다. 곱셈을 먼저 하고 나눗셈을 나중에 해야 소수점 아래가 덜 버려집니다.

`Player`의 공격에는 치명타를 더합니다.

```cpp
// Player.cpp: 포함과 상수
#include <iostream>
#include "Player.h"
#include "Util.h"
using namespace std;

const int PotionHeal = 50;
const int CritChance = 20;
const int ExpPerLevel = 40;
```

```cpp
// Player.cpp: Attack 교체
void Player::Attack(Character& target)
{
    int damage = RollDamage();
    cout << GetName() << "의 공격! ";
    if (RandomChance(CritChance))
    {
        damage *= 2;
        cout << "치명타! ";
    }
    target.TakeDamage(damage);
}
```

`Monster.cpp`에서는 네 몬스터의 `Attack`에 있는 `GetAttack()`을 모두 `RollDamage()`로 바꿉니다. `Orc`를 예로 들면 다음과 같습니다.

```cpp
// Monster.cpp
void Orc::Attack(Character& target)
{
    ++m_turn;
    if (m_turn % 2 == 0)
    {
        cout << GetName() << "의 강타! ";
        target.TakeDamage(RollDamage() * 2);
    }
    else
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(RollDamage());
    }
}
```

**테스트용 `main.cpp`**

`srand`는 프로그램을 시작할 때 `main`에서 한 번만 부릅니다. `time(nullptr)`은 `time_t` 타입의 값을 돌려주고 `srand`는 `unsigned int`를 받으므로 `static_cast`로 바꿔 넘깁니다.

```cpp
// main.cpp
#include <cstdlib>
#include <ctime>
#include <iostream>
#include "Monster.h"
#include "Player.h"
#include "Util.h"
using namespace std;

int main()
{
    srand(static_cast<unsigned int>(time(nullptr)));

    cout << "RandomRange(1, 6): ";
    for (int i = 0; i < 10; ++i)
    {
        cout << RandomRange(1, 6) << " ";
    }
    cout << endl;

    int hit = 0;
    for (int i = 0; i < 1000; ++i)
    {
        if (RandomChance(20))
        {
            ++hit;
        }
    }
    cout << "RandomChance(20): 1000번 중 " << hit << "번 성공" << endl;

    Player hero("Arin", 180, 20);
    Orc orc;
    for (int turn = 1; turn <= 4; ++turn)
    {
        cout << "--- " << turn << "턴 ---" << endl;
        hero.Attack(orc);
        orc.Attack(hero);
    }
    hero.PrintStatus();
    cout << endl;
    orc.PrintStatus();
    cout << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
RandomRange(1, 6): 5 5 4 6 4 6 2 5 6 5 
RandomChance(20): 1000번 중 234번 성공
--- 1턴 ---
Arin의 공격! Orc에게 23 피해
Orc의 공격! Arin에게 14 피해
--- 2턴 ---
Arin의 공격! Orc에게 21 피해
Orc의 강타! Arin에게 26 피해
--- 3턴 ---
Arin의 공격! Orc에게 24 피해
Orc의 공격! Arin에게 12 피해
--- 4턴 ---
Arin의 공격! Orc에게 16 피해
Orc의 강타! Arin에게 20 피해
Arin HP 108/180 Lv.1 포션 0 골드 0
Orc HP 0/80
```

- `RandomRange(1, 6)`은 1부터 6 사이의 값만 냅니다.
- `RandomChance(20)`은 1000번 가운데 200번 안팎으로 성공합니다.
- `Arin`의 피해는 16\~24 사이에서 바뀌고, 치명타가 나오면 그 두 배가 됩니다.
- `Orc`의 보통 공격은 9\~14, 짝수 번째 공격인 강타는 그 두 배입니다.

`srand`를 `RandomRange` 안에서 부르면 안 됩니다. `time(nullptr)`은 1초 단위로 바뀌므로, 같은 1초 안에 부른 `RandomRange`가 매번 같은 값에서 다시 시작해 똑같은 수만 냅니다.

### 16-7 5단계: `Battle`

이제 전투를 진행하는 클래스를 만듭니다. `Battle`은 플레이어 한 명과 몬스터 무리 하나를 받아 어느 한쪽이 쓰러질 때까지 턴을 돌리고, 결과를 `BattleResult`로 돌려줍니다.

한 턴의 흐름은 다음과 같습니다.

```text
Run()
 └─ 플레이어가 살아 있고 몬스터가 남아 있는 동안 반복
     ├─ PrintField()    플레이어와 몬스터의 상태 출력
     ├─ PlayerTurn()    메뉴에서 행동을 골라 실행. 행동을 마칠 때까지 메뉴 반복
     ├─ RemoveDead()    쓰러진 몬스터의 보상을 주고 벡터에서 제거
     └─ MonsterTurn()   남은 몬스터가 차례로 공격
```

**번호 입력 함수**

메뉴 번호를 받는 일은 전투에서도, 직업 선택에서도, 상점에서도 필요합니다. Chapter 05의 입력 검증 반복문을 함수로 만들어 `Util`에 둡니다.

```cpp
// Util.h: 끝에 추가
int ReadChoice(int min, int max);
```

```cpp
// Util.cpp: 포함 추가
#include <cstdlib>
#include <iostream>
#include <limits>
#include "Util.h"
```

```cpp
// Util.cpp: 파일 끝에 추가
int ReadChoice(int min, int max)
{
    int choice = 0;
    while (true)
    {
        cout << "> ";
        if (cin >> choice && choice >= min && choice <= max)
        {
            return choice;
        }
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
        cout << min << "부터 " << max << "까지의 숫자를 입력하세요." << endl;
    }
}
```

`ReadChoice(min, max)`는 `min` 이상 `max` 이하의 정수가 들어올 때까지 다시 묻습니다. 숫자가 아닌 글자가 들어오면 `cin`이 입력 실패 상태가 되므로 `cin.clear()`로 상태를 되돌리고 `cin.ignore`로 그 줄의 남은 글자를 버립니다. 범위를 벗어난 숫자일 때도 같은 두 줄을 지나가는데, 실패 상태가 아닐 때의 `clear`는 아무 일도 하지 않습니다.

**`Battle.h`와 `Battle.cpp`**

```cpp
// Battle.h
#pragma once
#include <memory>
#include <vector>
#include "Monster.h"
#include "Player.h"

enum class BattleResult { Win, Lose };

class Battle
{
public:
    Battle(Player& player, std::vector<std::unique_ptr<Monster>>& monsters);

    BattleResult Run();

private:
    void PrintField() const;
    void PlayerTurn();
    void MonsterTurn();
    void RemoveDead();

    Player& m_player;
    std::vector<std::unique_ptr<Monster>>& m_monsters;
    int m_turn;
};
```

```cpp
// Battle.cpp
#include <iostream>
#include "Battle.h"
#include "Util.h"
using namespace std;

enum class Action { Attack = 1, Potion };

Battle::Battle(Player& player, vector<unique_ptr<Monster>>& monsters)
    : m_player(player), m_monsters(monsters), m_turn(0)
{
}

BattleResult Battle::Run()
{
    while (m_player.IsAlive() && !m_monsters.empty())
    {
        ++m_turn;
        PrintField();
        PlayerTurn();
        RemoveDead();
        MonsterTurn();
    }

    if (m_player.IsAlive())
    {
        return BattleResult::Win;
    }
    return BattleResult::Lose;
}

void Battle::PrintField() const
{
    cout << endl;
    cout << "[" << m_turn << "턴] ";
    m_player.PrintStatus();
    cout << endl;
    for (size_t i = 0; i < m_monsters.size(); ++i)
    {
        cout << "  " << i + 1 << ") ";
        m_monsters[i]->PrintStatus();
        cout << endl;
    }
}

void Battle::PlayerTurn()
{
    bool done = false;
    while (!done)
    {
        cout << "1.공격 2.포션 ";
        Action action = static_cast<Action>(ReadChoice(1, 2));
        switch (action)
        {
        case Action::Attack:
            m_player.Attack(*m_monsters[0]);
            done = true;
            break;
        case Action::Potion:
            done = m_player.UsePotion();
            if (!done)
            {
                cout << "포션이 없습니다." << endl;
            }
            break;
        }
    }
}

void Battle::MonsterTurn()
{
    for (size_t i = 0; i < m_monsters.size() && m_player.IsAlive(); ++i)
    {
        m_monsters[i]->Attack(m_player);
    }
}

void Battle::RemoveDead()
{
    size_t i = 0;
    while (i < m_monsters.size())
    {
        if (m_monsters[i]->IsAlive())
        {
            ++i;
            continue;
        }

        Monster& dead = *m_monsters[i];
        cout << dead.GetName() << " 처치! 경험치 +" << dead.GetExp()
             << ", 골드 +" << dead.GetGold() << endl;
        m_player.AddGold(dead.GetGold());
        m_player.GainExp(dead.GetExp());
        m_monsters.erase(m_monsters.begin() + i);
    }
}
```

- `Battle`의 멤버 `m_player`와 `m_monsters`는 참조입니다. 플레이어와 몬스터 벡터는 `Battle` 밖에서 만들어지고, `Battle`은 전투하는 동안 빌려 쓰기만 합니다. 참조 멤버는 생성자의 멤버 초기화 목록에서만 초기화할 수 있습니다.
- `BattleResult`는 `enum class`입니다. `bool`로 돌려주면 `true`가 승리인지 패배인지 호출하는 쪽에서 기억해야 하지만, `BattleResult::Win`은 읽는 그대로입니다.
- `Action`은 `Battle.cpp` 안에서만 쓰는 열거형입니다. `Attack = 1`로 시작하게 해서 메뉴 번호와 값을 맞췄고, `ReadChoice`가 돌려준 `int`를 `static_cast<Action>`으로 바꿔 `switch`에 씁니다.
- `PlayerTurn`의 `done`은 "이번 턴의 행동을 마쳤는가"입니다. 포션이 없는데 포션을 고르면 `UsePotion`이 `false`를 돌려주고, 턴을 쓰지 않은 채 메뉴가 다시 나옵니다.
- 공격 대상은 `*m_monsters[0]`, 곧 목록의 첫 몬스터입니다. `RemoveDead`가 쓰러진 몬스터를 바로 지우므로 벡터에는 살아 있는 몬스터만 있습니다.
- `MonsterTurn`의 반복 조건에 `m_player.IsAlive()`가 있어서, 플레이어가 쓰러지면 남은 몬스터는 공격하지 않습니다.

**쓰러진 몬스터 지우기**

`RemoveDead`는 벡터를 돌면서 원소를 지웁니다. 지우면 뒤의 원소가 한 칸씩 당겨지므로, 지운 경우에는 `i`를 늘리지 않고 같은 자리를 다시 검사합니다. 살아 있는 경우에만 `++i`를 합니다.

```text
i = 0   [Slime(쓰러짐)] [Goblin] [Orc]     0번 제거, i는 그대로
i = 0   [Goblin] [Orc]                     살아 있음, ++i
i = 1   [Goblin] [Orc]                     살아 있음, ++i
i = 2   끝
```

`m_monsters.erase(...)`가 실행되면 그 자리의 `unique_ptr`가 사라지면서 몬스터 객체도 함께 사라집니다. 따로 `delete`를 쓰지 않습니다. 이름과 보상을 읽는 일은 반드시 `erase`보다 먼저 해야 합니다. 순서가 바뀌면 `dead`는 이미 사라진 객체를 가리키는 댕글링 참조가 됩니다.

**테스트용 `main.cpp`**

```cpp
// main.cpp
#include <cstdlib>
#include <ctime>
#include <iostream>
#include <memory>
#include <vector>
#include "Battle.h"
#include "Monster.h"
#include "Player.h"
using namespace std;

int main()
{
    srand(static_cast<unsigned int>(time(nullptr)));

    Player hero("Arin", 180, 20);
    hero.AddPotion(1);

    vector<unique_ptr<Monster>> monsters;
    monsters.push_back(make_unique<Slime>());
    monsters.push_back(make_unique<Goblin>());

    Battle battle(hero, monsters);
    BattleResult result = battle.Run();

    cout << endl;
    if (result == BattleResult::Win)
    {
        cout << "승리!" << endl;
    }
    else
    {
        cout << "패배..." << endl;
    }
    hero.PrintStatus();
    cout << endl;
    return 0;
}
```

입력은 차례로 `1`, `5`, `abc`, `2`, `2`, `1`이고 그 뒤로는 전투가 끝날 때까지 `1`입니다.

**실행 결과(한 예)**

```text

[1턴] Arin HP 180/180 Lv.1 포션 1 골드 0
  1) Slime HP 30/30
  2) Goblin HP 45/45
1.공격 2.포션 > 1
Arin의 공격! Slime에게 21 피해
Slime의 몸통 박치기! Arin에게 6 피해
Goblin의 공격! Arin에게 6 피해

[2턴] Arin HP 168/180 Lv.1 포션 1 골드 0
  1) Slime HP 9/30
  2) Goblin HP 45/45
1.공격 2.포션 > 5
1부터 2까지의 숫자를 입력하세요.
> abc
1부터 2까지의 숫자를 입력하세요.
> 2
Arin 포션 사용! HP 180/180
Slime의 몸통 박치기! Arin에게 4 피해
Goblin의 공격! Arin에게 9 피해

[3턴] Arin HP 167/180 Lv.1 포션 0 골드 0
  1) Slime HP 9/30
  2) Goblin HP 45/45
1.공격 2.포션 > 2
포션이 없습니다.
1.공격 2.포션 > 1
Arin의 공격! Slime에게 21 피해
Slime 처치! 경험치 +20, 골드 +10
Goblin의 공격! Arin에게 8 피해
Goblin의 소매치기! 골드 -5

[4턴] Arin HP 159/180 Lv.1 포션 0 골드 5
  1) Goblin HP 45/45
1.공격 2.포션 > 1
Arin의 공격! Goblin에게 23 피해
Goblin의 공격! Arin에게 6 피해
Goblin의 소매치기! 골드 -5

[5턴] Arin HP 153/180 Lv.1 포션 0 골드 0
  1) Goblin HP 22/45
1.공격 2.포션 > 1
Arin의 공격! Goblin에게 18 피해
Goblin의 공격! Arin에게 6 피해

[6턴] Arin HP 147/180 Lv.1 포션 0 골드 0
  1) Goblin HP 4/45
1.공격 2.포션 > 1
Arin의 공격! Goblin에게 23 피해
Goblin 처치! 경험치 +35, 골드 +20
Arin 레벨 업! Lv.2

승리!
Arin HP 210/210 Lv.2 포션 0 골드 20
```

- 2턴에서 `5`와 `abc`는 `ReadChoice`가 걸러 내고 다시 묻습니다.
- 3턴에서 포션이 없는데 `2`를 고르면 안내가 나오고 턴을 쓰지 않은 채 메뉴가 다시 나옵니다.
- 몬스터가 쓰러지면 보상 줄이 나오고 다음 턴의 목록에서 사라집니다. 번호도 다시 1부터 매겨집니다.
- `Battle.cpp`에는 `Slime`이나 `Goblin`이라는 이름이 한 번도 나오지 않습니다. 어떤 몬스터가 오든 같은 코드로 전투를 진행합니다.

### 16-8 6단계: 스킬

스킬은 종류마다 효과가 다릅니다. 강타는 한 마리를 세게 때리고, 화염구는 모든 몬스터를 때리고, 치유는 자신을 회복합니다. 공통인 것은 이름과 MP 비용, 그리고 "사용한다"는 동작입니다. Chapter 15의 추상 기반 클래스가 딱 맞는 모양입니다.

| 스킬 | 클래스 | MP | 효과 |
|---|---|---|---|
| 강타 | `PowerStrike` | 10 | 첫 몬스터에게 공격력의 2배 피해 |
| 화염구 | `Fireball` | 15 | 모든 몬스터에게 공격력의 2배 피해 |
| 치유 | `HealingLight` | 15 | 자신의 HP를 60 회복 |

**`Skill.h`와 `Skill.cpp`**

```cpp
// Skill.h
#pragma once
#include <memory>
#include <string>
#include <vector>
#include "Character.h"
#include "Monster.h"

class Skill
{
public:
    Skill(const std::string& name, int cost);
    virtual ~Skill() = default;

    const std::string& GetName() const;
    int GetCost() const;

    virtual void Use(Character& user, std::vector<std::unique_ptr<Monster>>& enemies) = 0;

private:
    std::string m_name;
    int m_cost;
};

class PowerStrike : public Skill
{
public:
    PowerStrike();
    void Use(Character& user, std::vector<std::unique_ptr<Monster>>& enemies) override;
};

class Fireball : public Skill
{
public:
    Fireball();
    void Use(Character& user, std::vector<std::unique_ptr<Monster>>& enemies) override;
};

class HealingLight : public Skill
{
public:
    HealingLight();
    void Use(Character& user, std::vector<std::unique_ptr<Monster>>& enemies) override;
};
```

```cpp
// Skill.cpp
#include <iostream>
#include "Skill.h"
using namespace std;

Skill::Skill(const string& name, int cost)
    : m_name(name), m_cost(cost)
{
}

const string& Skill::GetName() const
{
    return m_name;
}

int Skill::GetCost() const
{
    return m_cost;
}

PowerStrike::PowerStrike()
    : Skill("강타", 10)
{
}

void PowerStrike::Use(Character& user, vector<unique_ptr<Monster>>& enemies)
{
    cout << user.GetName() << "의 " << GetName() << "! ";
    enemies[0]->TakeDamage(user.GetAttack() * 2);
}

Fireball::Fireball()
    : Skill("화염구", 15)
{
}

void Fireball::Use(Character& user, vector<unique_ptr<Monster>>& enemies)
{
    cout << user.GetName() << "의 " << GetName() << "!" << endl;
    for (const auto& enemy : enemies)
    {
        cout << "  ";
        enemy->TakeDamage(user.GetAttack() * 2);
    }
}

HealingLight::HealingLight()
    : Skill("치유", 15)
{
}

void HealingLight::Use(Character& user, vector<unique_ptr<Monster>>& enemies)
{
    user.Heal(60);
    cout << user.GetName() << "의 " << GetName() << "! HP "
         << user.GetHp() << "/" << user.GetMaxHp() << endl;
}
```

- `Skill`의 `Use`는 순수 가상 함수이므로 `Skill` 객체는 만들 수 없습니다. 이름과 비용을 저장하는 코드는 `Skill`에 한 번만 있고, 파생 클래스는 생성자에서 `Skill("강타", 10)`처럼 값만 넘깁니다.
- `Use`의 두 번째 매개변수는 몬스터 벡터의 참조입니다. 한 마리만 때리는 스킬은 `enemies[0]`만 쓰고, 화염구는 범위 기반 `for`로 모두 때립니다. 스킬마다 대상의 수가 달라도 함수 모양은 하나입니다.
- `for (const auto& enemy : enemies)`의 `enemy`는 `unique_ptr<Monster>`를 가리키는 `const` 참조입니다. `unique_ptr`는 복사할 수 없으므로 `auto enemy`처럼 값으로 받으면 컴파일되지 않습니다. `const`는 포인터 자체를 바꾸지 않는다는 뜻이고, 가리키는 몬스터의 `TakeDamage`는 부를 수 있습니다.
- 사용자를 `Character&`로 받는 이유는 16-2의 헤더 포함 방향 때문입니다. `Skill.h`는 `Player.h`를 포함하지 않습니다.

**`Player`가 스킬을 소유하기**

`Player`는 스킬 객체를 `vector<unique_ptr<Skill>>`로 가집니다. 스킬은 플레이어가 만들어질 때 함께 받고 플레이어가 사라질 때 함께 사라지므로 소유자는 `Player`입니다. MP도 이 단계에서 더합니다.

```cpp
// Player.h: 포함 추가
#include <memory>
#include <string>
#include <vector>
#include "Character.h"
#include "IGoldHolder.h"
#include "Skill.h"
```

```cpp
// Player.h: 생성자에 mp 추가
    Player(const std::string& name, int hp, int mp, int attack);
```

```cpp
// Player.h: GainExp 아래에 선언과 멤버 추가
    void GainExp(int exp);

    int GetMp() const;
    void AddSkill(std::unique_ptr<Skill> skill);
    int GetSkillCount() const;
    const Skill& GetSkill(int index) const;
    bool UseSkill(int index, std::vector<std::unique_ptr<Monster>>& enemies);

private:
    int m_mp;
    int m_maxMp;
```

```cpp
// Player.h: m_potions 아래에 추가
    int m_potions;
    std::vector<std::unique_ptr<Skill>> m_skills;
```

`Player.cpp`에서는 생성자가 MP를 초기화하고, 상태 줄에 MP를 보이고, 레벨이 오르면 최대 MP를 10 늘린 뒤 가득 채웁니다.

```cpp
// Player.cpp: 생성자, PrintStatus, GainExp 교체
Player::Player(const string& name, int hp, int mp, int attack)
    : Character(name, hp, attack), m_mp(mp), m_maxMp(mp),
      m_level(1), m_exp(0), m_gold(0), m_potions(0)
{
}

void Player::PrintStatus() const
{
    Character::PrintStatus();
    cout << " MP " << m_mp << "/" << m_maxMp;
    cout << " Lv." << m_level << " 포션 " << m_potions << " 골드 " << m_gold;
}

void Player::GainExp(int exp)
{
    m_exp += exp;
    while (m_exp >= m_level * ExpPerLevel)
    {
        m_exp -= m_level * ExpPerLevel;
        ++m_level;
        Grow(30, 5);
        m_maxMp += 10;
        m_mp = m_maxMp;
        cout << GetName() << " 레벨 업! Lv." << m_level << endl;
    }
}
```

```cpp
// Player.cpp: 파일 끝에 추가
int Player::GetMp() const
{
    return m_mp;
}

void Player::AddSkill(unique_ptr<Skill> skill)
{
    m_skills.push_back(move(skill));
}

int Player::GetSkillCount() const
{
    return static_cast<int>(m_skills.size());
}

const Skill& Player::GetSkill(int index) const
{
    return *m_skills[index];
}

bool Player::UseSkill(int index, vector<unique_ptr<Monster>>& enemies)
{
    Skill& skill = *m_skills[index];
    if (m_mp < skill.GetCost())
    {
        return false;
    }
    m_mp -= skill.GetCost();
    skill.Use(*this, enemies);
    return true;
}
```

- `AddSkill`은 `unique_ptr<Skill>`을 값으로 받습니다. 부르는 쪽은 `make_unique<PowerStrike>()`로 만든 임시 객체를 넘기므로 따로 `move`를 쓰지 않아도 되고, 함수 안에서 벡터에 넣을 때는 `move(skill)`로 소유권을 벡터에 넘깁니다. Chapter 10에서 쓴 방법입니다.
- `GetSkill`은 `const Skill&`을 돌려줍니다. `Battle`은 메뉴에 이름과 비용을 보여 주기만 하면 되므로 스킬을 바꿀 수 없는 참조로 충분합니다.
- `UseSkill`은 MP가 모자라면 아무것도 하지 않고 `false`를 돌려줍니다. MP를 빼는 일과 효과를 내는 일이 한 함수에 있어서, MP를 쓰지 않고 효과만 내는 실수가 생기지 않습니다.
- `GetSkillCount`가 `size()`를 `static_cast<int>`로 바꿔 돌려주므로, 부르는 쪽은 `int` 변수로 반복문을 써도 경고 C4018이 나지 않습니다.

**메뉴에 스킬 넣기**

`Battle`의 메뉴는 `1.공격 2.스킬 3.포션`이 됩니다. 스킬을 고르면 가진 스킬 목록을 보여 주고 번호를 다시 받습니다.

```cpp
// Battle.h: PlayerTurn 아래에 추가
    void PlayerTurn();
    bool ChooseSkill();
```

```cpp
// Battle.cpp: Action에 Skill 추가
enum class Action { Attack = 1, Skill, Potion };
```

```cpp
// Battle.cpp: PlayerTurn 교체와 ChooseSkill 추가
void Battle::PlayerTurn()
{
    bool done = false;
    while (!done)
    {
        cout << "1.공격 2.스킬 3.포션 ";
        Action action = static_cast<Action>(ReadChoice(1, 3));
        switch (action)
        {
        case Action::Attack:
            m_player.Attack(*m_monsters[0]);
            done = true;
            break;
        case Action::Skill:
            done = ChooseSkill();
            break;
        case Action::Potion:
            done = m_player.UsePotion();
            if (!done)
            {
                cout << "포션이 없습니다." << endl;
            }
            break;
        }
    }
}

bool Battle::ChooseSkill()
{
    for (int i = 0; i < m_player.GetSkillCount(); ++i)
    {
        const Skill& skill = m_player.GetSkill(i);
        cout << i + 1 << "." << skill.GetName() << "(MP " << skill.GetCost() << ") ";
    }
    cout << "0.취소 ";

    int choice = ReadChoice(0, m_player.GetSkillCount());
    if (choice == 0)
    {
        return false;
    }
    if (!m_player.UseSkill(choice - 1, m_monsters))
    {
        cout << "MP가 부족합니다." << endl;
        return false;
    }
    return true;
}
```

`ChooseSkill`은 스킬을 실제로 썼을 때만 `true`를 돌려줍니다. `0`으로 취소하거나 MP가 모자라면 `false`이므로, `PlayerTurn`의 `done`이 `false`로 남아 메뉴가 다시 나옵니다. 포션이 없을 때와 같은 방식입니다.

**테스트용 `main.cpp`**

세 스킬을 모두 가진 플레이어로 `Goblin`, `Orc`와 싸웁니다.

```cpp
// main.cpp
#include <cstdlib>
#include <ctime>
#include <iostream>
#include <memory>
#include <vector>
#include "Battle.h"
#include "Monster.h"
#include "Player.h"
#include "Skill.h"
using namespace std;

int main()
{
    srand(static_cast<unsigned int>(time(nullptr)));

    Player hero("Arin", 180, 40, 20);
    hero.AddSkill(make_unique<PowerStrike>());
    hero.AddSkill(make_unique<Fireball>());
    hero.AddSkill(make_unique<HealingLight>());

    vector<unique_ptr<Monster>> monsters;
    monsters.push_back(make_unique<Goblin>());
    monsters.push_back(make_unique<Orc>());

    Battle battle(hero, monsters);
    BattleResult result = battle.Run();

    cout << endl;
    if (result == BattleResult::Win)
    {
        cout << "승리!" << endl;
    }
    else
    {
        cout << "패배..." << endl;
    }
    hero.PrintStatus();
    cout << endl;
    return 0;
}
```

입력은 차례로 `2`, `2`, `2`, `3`, `2`, `2`, `2`, `0`, `2`, `1`이고 그 뒤로는 `1`입니다.

**실행 결과(한 예)**

```text

[1턴] Arin HP 180/180 MP 40/40 Lv.1 포션 0 골드 0
  1) Goblin HP 45/45
  2) Orc HP 80/80
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.화염구(MP 15) 3.치유(MP 15) 0.취소 > 2
Arin의 화염구!
  Goblin에게 40 피해
  Orc에게 40 피해
Goblin의 공격! Arin에게 7 피해
Orc의 공격! Arin에게 12 피해

[2턴] Arin HP 161/180 MP 25/40 Lv.1 포션 0 골드 0
  1) Goblin HP 5/45
  2) Orc HP 40/80
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.화염구(MP 15) 3.치유(MP 15) 0.취소 > 3
Arin의 치유! HP 180/180
Goblin의 공격! Arin에게 8 피해
Orc의 강타! Arin에게 18 피해

[3턴] Arin HP 154/180 MP 10/40 Lv.1 포션 0 골드 0
  1) Goblin HP 5/45
  2) Orc HP 40/80
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.화염구(MP 15) 3.치유(MP 15) 0.취소 > 2
MP가 부족합니다.
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.화염구(MP 15) 3.치유(MP 15) 0.취소 > 0
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.화염구(MP 15) 3.치유(MP 15) 0.취소 > 1
Arin의 강타! Goblin에게 40 피해
Goblin 처치! 경험치 +35, 골드 +20
Orc의 공격! Arin에게 12 피해

[4턴] Arin HP 142/180 MP 0/40 Lv.1 포션 0 골드 20
  1) Orc HP 40/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Orc에게 16 피해
Orc의 강타! Arin에게 28 피해

[5턴] Arin HP 114/180 MP 0/40 Lv.1 포션 0 골드 20
  1) Orc HP 24/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Orc에게 24 피해
Orc 처치! 경험치 +60, 골드 +35
Arin 레벨 업! Lv.2

승리!
Arin HP 210/210 MP 50/50 Lv.2 포션 0 골드 55
```

- 1턴의 화염구는 `Use` 안의 반복문이 두 몬스터에게 차례로 `TakeDamage`를 불러 두 줄의 피해 기록을 냅니다.
- 3턴에서 MP가 10인데 15짜리 화염구를 고르면 `MP가 부족합니다.`가 나오고 턴을 쓰지 않은 채 메뉴가 다시 나옵니다. `0`으로 취소해도 같습니다.
- 강타는 MP 10이 있어서 쓸 수 있고, 쓴 뒤 MP는 0이 됩니다.
- 마지막 줄에서 레벨 2가 되어 최대 HP가 210, 최대 MP가 50으로 늘었습니다.

`Battle.cpp`의 메뉴 코드에는 `PowerStrike`나 `Fireball`이라는 이름이 나오지 않습니다. `Battle`은 `Skill`의 `GetName`, `GetCost`와 `Player`의 `UseSkill`만 압니다. 새 스킬을 만들어 `AddSkill`로 넣으면 메뉴에 저절로 나타납니다.

### 16-9 7단계: 직업 선택

직업은 전사와 마법사 두 가지입니다.

| 직업 | HP | MP | 공격력 | 스킬 |
|---|---|---|---|---|
| 전사 | 180 | 30 | 20 | 강타, 치유 |
| 마법사 | 130 | 60 | 18 | 화염구, 치유 |

**직업마다 클래스를 만들어야 할까**

`Player`를 상속한 `WarriorPlayer`와 `MagePlayer`를 만들 수도 있습니다. 그런데 두 직업의 차이를 적어 보면 능력치 숫자와 가진 스킬 목록뿐입니다. 공격하는 방법, 포션을 쓰는 방법, 레벨이 오르는 방법은 똑같습니다.

| 다른 것 | 담는 곳 |
|---|---|
| HP, MP, 공격력 | 생성자 인자 |
| 가진 스킬 | `AddSkill`로 넣는 스킬 객체 |
| 직업 이름 | `string` 멤버 |

차이가 모두 데이터이므로 파생 클래스를 만들 이유가 없습니다. 파생 클래스는 동작이 다를 때 만듭니다. 몬스터는 `Attack`의 동작이 종류마다 달라서 파생 클래스를 만들었고, 직업은 같은 클래스에 다른 데이터를 넣어 만듭니다. 동작의 차이는 이미 스킬 객체가 맡고 있습니다.

**직업 이름과 생성 함수**

```cpp
// Player.h: Player 클래스 앞에 Job 추가, 생성자에 jobName 추가
enum class Job { Warrior, Mage };

class Player : public Character, public IGoldHolder
{
public:
    Player(const std::string& name, const std::string& jobName, int hp, int mp, int attack);

    const std::string& GetJobName() const;
```

```cpp
// Player.h: private 첫 줄에 추가
private:
    std::string m_jobName;
    int m_mp;
```

```cpp
// Player.h: 파일 끝에 추가
std::unique_ptr<Player> CreatePlayer(Job job, const std::string& name);
```

```cpp
// Player.cpp: 생성자 교체와 GetJobName 추가
Player::Player(const string& name, const string& jobName, int hp, int mp, int attack)
    : Character(name, hp, attack), m_jobName(jobName), m_mp(mp), m_maxMp(mp),
      m_level(1), m_exp(0), m_gold(0), m_potions(0)
{
}

const string& Player::GetJobName() const
{
    return m_jobName;
}
```

```cpp
// Player.cpp: 파일 끝에 추가
unique_ptr<Player> CreatePlayer(Job job, const string& name)
{
    unique_ptr<Player> player;
    switch (job)
    {
    case Job::Warrior:
        player = make_unique<Player>(name, "전사", 180, 30, 20);
        player->AddSkill(make_unique<PowerStrike>());
        player->AddSkill(make_unique<HealingLight>());
        break;
    case Job::Mage:
        player = make_unique<Player>(name, "마법사", 130, 60, 18);
        player->AddSkill(make_unique<Fireball>());
        player->AddSkill(make_unique<HealingLight>());
        break;
    }
    player->AddPotion(2);
    return player;
}
```

- `CreatePlayer`는 직업에 맞는 능력치로 `Player`를 만들고 스킬과 포션 두 개를 넣은 뒤 `unique_ptr<Player>`로 돌려줍니다. 직업별 숫자는 모두 이 함수 한 곳에 있습니다.
- `CreatePlayer`는 클래스 밖의 일반 함수입니다. 객체를 만들기 전에 부르는 함수이므로 멤버 함수일 필요가 없습니다.
- `Job`의 값은 `Warrior`가 0, `Mage`가 1입니다. 메뉴 번호는 1부터이므로 `main`에서 `ReadChoice(1, 2) - 1`을 `Job`으로 바꿉니다.

**테스트용 `main.cpp`**

```cpp
// main.cpp
#include <cstdlib>
#include <ctime>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
#include "Battle.h"
#include "Monster.h"
#include "Player.h"
#include "Util.h"
using namespace std;

int main()
{
    srand(static_cast<unsigned int>(time(nullptr)));

    string name;
    cout << "이름 > ";
    cin >> name;

    cout << "직업 1.전사 2.마법사 ";
    Job job = static_cast<Job>(ReadChoice(1, 2) - 1);
    unique_ptr<Player> player = CreatePlayer(job, name);

    cout << player->GetJobName() << " ";
    player->PrintStatus();
    cout << endl;
    cout << "스킬:";
    for (int i = 0; i < player->GetSkillCount(); ++i)
    {
        cout << " " << player->GetSkill(i).GetName();
    }
    cout << endl;

    vector<unique_ptr<Monster>> monsters;
    monsters.push_back(make_unique<Slime>());
    monsters.push_back(make_unique<Slime>());

    Battle battle(*player, monsters);
    if (battle.Run() == BattleResult::Win)
    {
        cout << "승리!" << endl;
    }
    else
    {
        cout << "패배..." << endl;
    }
    return 0;
}
```

입력은 차례로 `Bora`, `2`, `2`, `1`입니다.

**실행 결과(한 예)**

```text
이름 > Bora
직업 1.전사 2.마법사 > 2
마법사 Bora HP 130/130 MP 60/60 Lv.1 포션 2 골드 0
스킬: 화염구 치유

[1턴] Bora HP 130/130 MP 60/60 Lv.1 포션 2 골드 0
  1) Slime HP 30/30
  2) Slime HP 30/30
1.공격 2.스킬 3.포션 > 2
1.화염구(MP 15) 2.치유(MP 15) 0.취소 > 1
Bora의 화염구!
  Slime에게 36 피해
  Slime에게 36 피해
Slime 처치! 경험치 +20, 골드 +10
Slime 처치! 경험치 +20, 골드 +10
Bora 레벨 업! Lv.2
승리!
```

- `2`를 고르면 `Job::Mage`가 되어 HP 130, MP 60인 마법사가 만들어집니다. 스킬 목록도 화염구와 치유입니다.
- 스킬 메뉴의 번호는 플레이어가 가진 스킬 순서대로 매겨집니다. 마법사에게는 화염구가 1번입니다.
- 두 `Slime`이 한 번에 쓰러지면서 경험치 40을 받아 레벨이 오릅니다.
- `main`도 `Battle`도 `Player` 객체가 전사인지 마법사인지 묻지 않습니다. 직업의 차이는 객체를 만들 때 넣은 데이터에만 있습니다.

### 16-10 8단계: 웨이브 진행

지금까지는 `main`에서 몬스터를 직접 만들어 한 번만 싸웠습니다. 이제 웨이브 세 개를 차례로 진행합니다.

| 웨이브 | 몬스터 |
|---|---|
| 1 | `Slime`, `Slime` |
| 2 | `Goblin`, `Orc` |
| 3 | `Dragon` |

**웨이브를 만드는 함수**

웨이브 번호를 받아 몬스터 목록을 만들어 돌려주는 함수를 `Monster.cpp`에 둡니다. 몬스터 클래스 이름이 나오는 곳을 이 함수 하나로 모으기 위해서입니다.

```cpp
// Monster.h: 포함 추가
#include <memory>
#include <string>
#include <vector>
#include "Character.h"
```

```cpp
// Monster.h: 파일 끝에 추가
std::vector<std::unique_ptr<Monster>> MakeWave(int wave);
```

```cpp
// Monster.cpp: 파일 끝에 추가
vector<unique_ptr<Monster>> MakeWave(int wave)
{
    vector<unique_ptr<Monster>> monsters;
    switch (wave)
    {
    case 1:
        monsters.push_back(make_unique<Slime>());
        monsters.push_back(make_unique<Slime>());
        break;
    case 2:
        monsters.push_back(make_unique<Goblin>());
        monsters.push_back(make_unique<Orc>());
        break;
    default:
        monsters.push_back(make_unique<Dragon>());
        break;
    }
    return monsters;
}
```

`MakeWave`는 `vector<unique_ptr<Monster>>`를 값으로 돌려줍니다. `unique_ptr`가 든 벡터는 복사할 수 없지만, 함수 안에서 만든 지역 변수를 `return`하면 복사하지 않고 그대로 넘겨주므로 문제없이 컴파일됩니다. 이렇게 넘겨주는 원리는 Chapter 22에서 다룹니다. 받는 쪽은 `vector<unique_ptr<Monster>> monsters = MakeWave(1);`처럼 새 변수로 받습니다.

**`main.cpp`**

웨이브 진행과 상점을 `main.cpp`의 함수로 만듭니다. `main`은 이름과 직업을 받고, 웨이브를 진행하고, 결과를 출력하는 일만 합니다.

```cpp
// main.cpp
#include <cstdlib>
#include <ctime>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
#include "Battle.h"
#include "Monster.h"
#include "Player.h"
#include "Util.h"
using namespace std;

const int WaveCount = 3;
const int PotionPrice = 30;

void VisitShop(Player& player)
{
    int maxCount = player.GetGold() / PotionPrice;
    if (maxCount == 0)
    {
        cout << "[상점] 골드가 부족해 그냥 지나갑니다." << endl;
        return;
    }

    cout << "[상점] 포션 1개 " << PotionPrice << "골드. 몇 개 살까요? 0~" << maxCount << " ";
    int count = ReadChoice(0, maxCount);
    player.LoseGold(count * PotionPrice);
    player.AddPotion(count);
    cout << "포션 " << count << "개 구매. 남은 골드 " << player.GetGold() << endl;
}

int PlayWaves(Player& player)
{
    int cleared = 0;
    for (int wave = 1; wave <= WaveCount; ++wave)
    {
        cout << endl;
        cout << "===== 웨이브 " << wave << " =====" << endl;

        vector<unique_ptr<Monster>> monsters = MakeWave(wave);
        Battle battle(player, monsters);
        if (battle.Run() == BattleResult::Lose)
        {
            break;
        }

        ++cleared;
        cout << "웨이브 " << wave << " 클리어!" << endl;
        if (wave < WaveCount)
        {
            VisitShop(player);
        }
    }
    return cleared;
}

int main()
{
    srand(static_cast<unsigned int>(time(nullptr)));

    cout << "===== 턴제 아레나 =====" << endl;

    string name;
    cout << "이름 > ";
    cin >> name;

    cout << "직업 1.전사 2.마법사 ";
    Job job = static_cast<Job>(ReadChoice(1, 2) - 1);
    unique_ptr<Player> player = CreatePlayer(job, name);

    int cleared = PlayWaves(*player);

    cout << endl;
    if (cleared == WaveCount)
    {
        cout << "모든 웨이브를 돌파했습니다. 승리!" << endl;
    }
    else
    {
        cout << player->GetName() << " 쓰러짐. 패배..." << endl;
    }
    return 0;
}
```

- `PlayWaves`의 `for` 문은 웨이브마다 새 몬스터 벡터와 새 `Battle` 객체를 만듭니다. 두 변수는 반복 한 번이 끝날 때 사라지고, 벡터가 사라지면서 그 안의 몬스터도 모두 사라집니다.
- `player`는 `PlayWaves` 밖에서 만들어져 참조로 들어오므로 웨이브가 바뀌어도 그대로입니다. HP, 레벨, 골드, 포션이 다음 웨이브로 이어집니다.
- 전투에서 지면 `break`로 반복을 끝냅니다. `PlayWaves`는 넘긴 웨이브 수를 돌려주고, `main`은 그 값이 `WaveCount`와 같은지로 승패를 판단합니다.
- `VisitShop`은 살 수 있는 최대 개수 `gold / PotionPrice`를 먼저 계산하고 `ReadChoice(0, maxCount)`로 개수를 받습니다. 그래서 골드보다 많이 사는 입력은 처음부터 들어오지 않습니다.
- 골드를 빼는 데 쓴 `LoseGold`는 3단계에서 `IGoldHolder`를 구현하며 만든 함수입니다. `Goblin`이 쓰던 함수를 상점도 그대로 씁니다.

상점에서 파는 물건이 포션 하나뿐이라 `if` 하나로 충분합니다. 아이템 종류가 늘어날 때 쓰기 좋은 `map`은 Chapter 18에서 다룹니다.

**실행 결과(한 예)**

입력은 `Arin`, `1`이고 그 뒤로는 모두 `1`입니다. 출력이 길어서 전투 턴의 줄은 빼고 웨이브 사이의 줄만 모았습니다.

```text
===== 턴제 아레나 =====
이름 > Arin
직업 1.전사 2.마법사 > 1
===== 웨이브 1 =====
Slime 처치! 경험치 +20, 골드 +10
Slime 처치! 경험치 +20, 골드 +10
Arin 레벨 업! Lv.2
웨이브 1 클리어!
[상점] 골드가 부족해 그냥 지나갑니다.
===== 웨이브 2 =====
Goblin 처치! 경험치 +35, 골드 +20
Orc 처치! 경험치 +60, 골드 +35
Arin 레벨 업! Lv.3
웨이브 2 클리어!
[상점] 포션 1개 30골드. 몇 개 살까요? 0~2 > 1
포션 1개 구매. 남은 골드 40
===== 웨이브 3 =====
Arin 쓰러짐. 패배...
```

- 1웨이브가 끝났을 때 골드는 20입니다. 포션 하나가 30골드이므로 상점은 그냥 지나갑니다.
- 2웨이브에서 55골드를 벌어 모두 75골드가 되었지만 `Goblin`에게 5골드를 빼앗겨 70골드가 남았습니다. 최대 2개까지 살 수 있고, `1`을 입력해 하나를 샀습니다.
- 공격만 고르면 3웨이브의 `Dragon`을 이기기 어렵습니다. 스킬과 포션을 써야 이길 수 있게 숫자를 정했기 때문입니다. 16-1의 실행 예는 강타와 포션을 써서 이긴 경우입니다.

### 16-11 9단계: 기록 저장

게임이 끝나면 결과를 `record.txt`에 한 줄로 저장하고, 프로그램을 시작할 때 최근 기록 다섯 줄을 보여 줍니다. 한 줄의 형식은 다음과 같습니다.

```text
Arin 전사 웨이브 2/3 Lv.3 골드 40
```

**기록 함수 세 개**

기록에 관한 일은 "읽어서 보여 주기", "한 줄 만들기", "파일에 이어 쓰기" 셋으로 나눕니다.

```cpp
// main.cpp: 포함 추가
#include <ctime>
#include <fstream>
#include <iostream>
#include <memory>
#include <sstream>
#include <string>
```

```cpp
// main.cpp: PotionPrice 아래에 추가
const int PotionPrice = 30;
const int RecentCount = 5;
const string RecordFile = "record.txt";

void PrintRecentRecords()
{
    cout << "최근 기록" << endl;

    ifstream fin(RecordFile);
    vector<string> lines;
    string line;
    while (getline(fin, line))
    {
        lines.push_back(line);
    }

    if (lines.empty())
    {
        cout << "  아직 기록이 없습니다." << endl;
        return;
    }

    size_t start = 0;
    if (lines.size() > RecentCount)
    {
        start = lines.size() - RecentCount;
    }
    for (size_t i = start; i < lines.size(); ++i)
    {
        cout << "  " << lines[i] << endl;
    }
}

string MakeRecordLine(const Player& player, int cleared)
{
    ostringstream oss;
    oss << player.GetName() << " " << player.GetJobName()
        << " 웨이브 " << cleared << "/" << WaveCount
        << " Lv." << player.GetLevel() << " 골드 " << player.GetGold();
    return oss.str();
}

void SaveRecord(const string& record)
{
    ofstream fout(RecordFile, ios::app);
    if (!fout)
    {
        cout << "기록을 저장하지 못했습니다." << endl;
        return;
    }
    fout << record << endl;
}
```

- `PrintRecentRecords`는 파일의 모든 줄을 `vector<string>`에 읽은 뒤 끝의 다섯 줄만 출력합니다. 줄이 다섯 개보다 적으면 `start`가 0으로 남아 모든 줄을 출력합니다.
- 처음 실행할 때는 `record.txt`가 없습니다. 열기에 실패한 `ifstream`에서 `getline`을 부르면 바로 실패하므로 `lines`가 빈 채로 남고, "아직 기록이 없습니다."가 나옵니다. 파일이 없는 것은 오류가 아니므로 따로 `is_open`을 검사하지 않았습니다.
- `MakeRecordLine`은 `ostringstream`에 `cout`과 같은 방법으로 값을 이어 붙인 뒤 `str()`로 문자열을 꺼냅니다. 화면에 보여 줄 문자열과 파일에 쓸 문자열이 같으므로 한 번만 만듭니다.
- `SaveRecord`는 `ios::app` 모드로 엽니다. 이 모드는 기존 내용을 지우지 않고 파일 끝에 덧붙이며, 파일이 없으면 새로 만듭니다.
- `lines.size()`는 `size_t`이므로 `start`와 `i`도 `size_t`로 선언했습니다. `int`와 섞어 비교하면 경고 C4018이 납니다.

**`main`에서 부르기**

```cpp
// main.cpp: 제목 출력 아래에 추가
    cout << "===== 턴제 아레나 =====" << endl;
    PrintRecentRecords();
```

```cpp
// main.cpp: 승패 출력 아래에 추가
        cout << player->GetName() << " 쓰러짐. 패배..." << endl;
    }

    string record = MakeRecordLine(*player, cleared);
    cout << "기록: " << record << endl;
    SaveRecord(record);
```

**실행 결과(한 예)**

처음 실행할 때 `Arin`, `1`을 입력한 화면의 처음과 끝입니다.

```text
===== 턴제 아레나 =====
최근 기록
  아직 기록이 없습니다.
이름 > Arin
직업 1.전사 2.마법사 > 1
```

```text
Arin 쓰러짐. 패배...
기록: Arin 전사 웨이브 2/3 Lv.3 골드 40
```

두 번째로 실행해 `Bora`, `2`를 입력한 화면의 처음과 끝입니다.

```text
===== 턴제 아레나 =====
최근 기록
  Arin 전사 웨이브 2/3 Lv.3 골드 40
이름 > Bora
직업 1.전사 2.마법사 > 2
```

```text
Bora 쓰러짐. 패배...
기록: Bora 마법사 웨이브 2/3 Lv.3 골드 35
```

두 번 실행한 뒤의 `record.txt`입니다.

```text
Arin 전사 웨이브 2/3 Lv.3 골드 40
Bora 마법사 웨이브 2/3 Lv.3 골드 35
```

기록이 다섯 줄보다 많으면 끝의 다섯 줄만 나옵니다. `record.txt`에 일곱 줄이 있을 때 시작 화면은 다음과 같습니다.

```text
===== 턴제 아레나 =====
최근 기록
  Arin 마법사 웨이브 0/3 Lv.1 골드 10
  Bora 전사 웨이브 3/3 Lv.5 골드 230
  Arin 전사 웨이브 2/3 Lv.3 골드 40
  Bora 마법사 웨이브 3/3 Lv.5 골드 215
  Arin 전사 웨이브 2/3 Lv.3 골드 45
```

파일의 첫 두 줄은 화면에 나오지 않습니다.

### 16-12 10단계: 새 몬스터 추가해 보기

설계가 잘 되었는지 확인하는 방법은 기능을 하나 더 넣어 보는 것입니다. 새 몬스터 `Bat`을 넣습니다.

| 몬스터 | HP | 공격력 | 특징 | 경험치 | 골드 |
|---|---|---|---|---|---|
| `Bat` | 25 | 7 | 공격을 받으면 30% 확률로 피한다 | 25 | 15 |

**`Bat` 클래스**

`Bat`은 공격하는 방법과 공격받는 방법이 둘 다 다릅니다. `Attack`과 함께 `TakeDamage`도 재정의합니다. 1단계에서 `TakeDamage`를 `virtual`로 만들어 둔 것이 여기서 쓰입니다.

```cpp
// Monster.h: Dragon 앞에 추가
class Bat : public Monster
{
public:
    Bat();
    void Attack(Character& target) override;
    void TakeDamage(int amount) override;
};
```

```cpp
// Monster.cpp: 포함 추가
#include "Monster.h"
#include "Util.h"
```

```cpp
// Monster.cpp: Dragon 생성자 앞에 추가
Bat::Bat()
    : Monster("Bat", 25, 7, 25, 15)
{
}

void Bat::Attack(Character& target)
{
    cout << GetName() << "의 물기! ";
    target.TakeDamage(RollDamage());
}

void Bat::TakeDamage(int amount)
{
    if (RandomChance(30))
    {
        cout << GetName() << " 회피!" << endl;
        return;
    }
    Monster::TakeDamage(amount);
}
```

```cpp
// Monster.cpp: MakeWave의 case 2
        monsters.push_back(make_unique<Goblin>());
        monsters.push_back(make_unique<Bat>());
        monsters.push_back(make_unique<Orc>());
```

`Bat::TakeDamage`는 피하지 못한 경우에 `Monster::TakeDamage(amount)`로 기반 클래스의 함수를 부릅니다. `Monster`는 `TakeDamage`를 재정의하지 않았으므로 `Character::TakeDamage`가 실행됩니다. HP를 0 아래로 내리지 않는 규칙은 기반 클래스에 그대로 맡깁니다.

**실행 결과(한 예)**

입력은 `Arin`, `1`이고 그 뒤로는 모두 `1`입니다. 2웨이브 부분입니다.

```text
===== 웨이브 2 =====

[1턴] Arin HP 210/210 MP 40/40 Lv.2 포션 2 골드 20
  1) Goblin HP 45/45
  2) Bat HP 25/25
  3) Orc HP 80/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! 치명타! Goblin에게 54 피해
Goblin 처치! 경험치 +35, 골드 +20
Bat의 물기! Arin에게 5 피해
Orc의 공격! Arin에게 10 피해

[2턴] Arin HP 195/210 MP 40/40 Lv.2 포션 2 골드 40
  1) Bat HP 25/25
  2) Orc HP 80/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! 치명타! Bat 회피!
Bat의 물기! Arin에게 6 피해
Orc의 강타! Arin에게 26 피해

[3턴] Arin HP 163/210 MP 40/40 Lv.2 포션 2 골드 40
  1) Bat HP 25/25
  2) Orc HP 80/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Bat에게 20 피해
Bat의 물기! Arin에게 5 피해
Orc의 공격! Arin에게 11 피해

[4턴] Arin HP 147/210 MP 40/40 Lv.2 포션 2 골드 40
  1) Bat HP 5/25
  2) Orc HP 80/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Bat에게 30 피해
Bat 처치! 경험치 +25, 골드 +15
Orc의 강타! Arin에게 28 피해

[5턴] Arin HP 119/210 MP 40/40 Lv.2 포션 2 골드 55
  1) Orc HP 80/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! 치명타! Orc에게 44 피해
Orc의 공격! Arin에게 9 피해

[6턴] Arin HP 110/210 MP 40/40 Lv.2 포션 2 골드 55
  1) Orc HP 36/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Orc에게 24 피해
Orc의 강타! Arin에게 26 피해

[7턴] Arin HP 84/210 MP 40/40 Lv.2 포션 2 골드 55
  1) Orc HP 12/80
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Orc에게 22 피해
Orc 처치! 경험치 +60, 골드 +35
Arin 레벨 업! Lv.3
웨이브 2 클리어!
```

- 2턴에서 치명타가 나왔지만 `Bat`이 피해서 피해 기록 대신 `Bat 회피!`가 나왔습니다. `Player::Attack`이 `Bat::TakeDamage`를 부른 결과입니다.
- 몬스터 셋이 차례로 공격하고, 쓰러진 몬스터는 다음 턴의 목록에서 빠집니다. 이 부분의 코드는 하나도 고치지 않았습니다.

**바뀐 파일과 바뀌지 않은 파일**

| 파일 | 바뀐 것 |
|---|---|
| `Monster.h` | `Bat` 클래스 선언 |
| `Monster.cpp` | `Bat`의 함수 세 개, `MakeWave`의 한 줄, `Util.h` 포함 |
| `Character.h`, `Character.cpp` | 없음 |
| `Player.h`, `Player.cpp` | 없음 |
| `Skill.h`, `Skill.cpp` | 없음 |
| `Battle.h`, `Battle.cpp` | 없음 |
| `IGoldHolder.h`, `Util.h`, `Util.cpp`, `main.cpp` | 없음 |

`Battle`은 `Bat`이라는 이름을 모르는데도 `Bat`과 싸웁니다. 화염구도 `Bat`에게 쓰면 `Bat::TakeDamage`가 불려 30% 확률로 피합니다. `Skill.cpp`를 고치지 않았는데도 그렇게 됩니다. 새 종류를 더할 때 기존 코드를 고치지 않아도 되는 것이 기반 클래스와 가상 함수로 설계한 결과입니다.

새 스킬도 같은 방법으로 넣습니다. `Skill`을 상속한 클래스를 `Skill.h`와 `Skill.cpp`에 만들고, `CreatePlayer`에서 `AddSkill`로 넣는 한 줄을 더하면 메뉴에 나타납니다.

### 16-13 전체 코드와 점검

10단계까지 마친 프로젝트의 전체 코드입니다. 파일마다 첫 줄의 주석이 파일 이름입니다. 단계를 따라오다 막혔다면 이 코드와 한 파일씩 비교합니다. `IGoldHolder.h`는 16-5, `Skill.h`와 `Skill.cpp`는 16-8에서 만든 뒤 바뀌지 않았으므로 그 절의 코드를 그대로 씁니다.

**`Character.h`, `Character.cpp`**

```cpp
// Character.h
#pragma once
#include <string>

class Character
{
public:
    Character(const std::string& name, int hp, int attack);
    virtual ~Character() = default;

    const std::string& GetName() const;
    int GetHp() const;
    int GetMaxHp() const;
    int GetAttack() const;
    bool IsAlive() const;

    virtual void TakeDamage(int amount);
    void Heal(int amount);
    virtual void PrintStatus() const;
    virtual void Attack(Character& target) = 0;

protected:
    void Grow(int hp, int attack);
    int RollDamage() const;

private:
    std::string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};
```

```cpp
// Character.cpp
#include <iostream>
#include "Character.h"
#include "Util.h"
using namespace std;

Character::Character(const string& name, int hp, int attack)
    : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
{
}

const string& Character::GetName() const
{
    return m_name;
}

int Character::GetHp() const
{
    return m_hp;
}

int Character::GetMaxHp() const
{
    return m_maxHp;
}

int Character::GetAttack() const
{
    return m_attack;
}

bool Character::IsAlive() const
{
    return m_hp > 0;
}

void Character::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
    cout << m_name << "에게 " << amount << " 피해" << endl;
}

void Character::Heal(int amount)
{
    m_hp += amount;
    if (m_hp > m_maxHp)
    {
        m_hp = m_maxHp;
    }
}

void Character::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp;
}

void Character::Grow(int hp, int attack)
{
    m_maxHp += hp;
    m_hp = m_maxHp;
    m_attack += attack;
}

int Character::RollDamage() const
{
    return RandomRange(m_attack * 8 / 10, m_attack * 12 / 10);
}
```

**`Monster.h`, `Monster.cpp`**

```cpp
// Monster.h
#pragma once
#include <memory>
#include <string>
#include <vector>
#include "Character.h"

class Monster : public Character
{
public:
    Monster(const std::string& name, int hp, int attack, int exp, int gold);

    int GetExp() const;
    int GetGold() const;

private:
    int m_exp;
    int m_gold;
};

class Slime : public Monster
{
public:
    Slime();
    void Attack(Character& target) override;
};

class Goblin : public Monster
{
public:
    Goblin();
    void Attack(Character& target) override;
};

class Orc : public Monster
{
public:
    Orc();
    void Attack(Character& target) override;

private:
    int m_turn;
};

class Bat : public Monster
{
public:
    Bat();
    void Attack(Character& target) override;
    void TakeDamage(int amount) override;
};

class Dragon final : public Monster
{
public:
    Dragon();
    void Attack(Character& target) override;

private:
    int m_turn;
};

std::vector<std::unique_ptr<Monster>> MakeWave(int wave);
```

```cpp
// Monster.cpp
#include <iostream>
#include "IGoldHolder.h"
#include "Monster.h"
#include "Util.h"
using namespace std;

Monster::Monster(const string& name, int hp, int attack, int exp, int gold)
    : Character(name, hp, attack), m_exp(exp), m_gold(gold)
{
}

int Monster::GetExp() const
{
    return m_exp;
}

int Monster::GetGold() const
{
    return m_gold;
}

Slime::Slime()
    : Monster("Slime", 30, 5, 20, 10)
{
}

void Slime::Attack(Character& target)
{
    cout << GetName() << "의 몸통 박치기! ";
    target.TakeDamage(RollDamage());
}

Goblin::Goblin()
    : Monster("Goblin", 45, 8, 35, 20)
{
}

void Goblin::Attack(Character& target)
{
    cout << GetName() << "의 공격! ";
    target.TakeDamage(RollDamage());

    if (IGoldHolder* holder = dynamic_cast<IGoldHolder*>(&target))
    {
        int stolen = holder->LoseGold(5);
        if (stolen > 0)
        {
            cout << GetName() << "의 소매치기! 골드 -" << stolen << endl;
        }
    }
}

Orc::Orc()
    : Monster("Orc", 80, 12, 60, 35), m_turn(0)
{
}

void Orc::Attack(Character& target)
{
    ++m_turn;
    if (m_turn % 2 == 0)
    {
        cout << GetName() << "의 강타! ";
        target.TakeDamage(RollDamage() * 2);
    }
    else
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(RollDamage());
    }
}

Bat::Bat()
    : Monster("Bat", 25, 7, 25, 15)
{
}

void Bat::Attack(Character& target)
{
    cout << GetName() << "의 물기! ";
    target.TakeDamage(RollDamage());
}

void Bat::TakeDamage(int amount)
{
    if (RandomChance(30))
    {
        cout << GetName() << " 회피!" << endl;
        return;
    }
    Monster::TakeDamage(amount);
}

Dragon::Dragon()
    : Monster("Dragon", 300, 30, 300, 200), m_turn(0)
{
}

void Dragon::Attack(Character& target)
{
    ++m_turn;
    if (m_turn % 3 == 0)
    {
        cout << GetName() << "의 화염 숨결! ";
        target.TakeDamage(RollDamage() * 3 / 2);
    }
    else
    {
        cout << GetName() << "의 공격! ";
        target.TakeDamage(RollDamage());
    }
}

vector<unique_ptr<Monster>> MakeWave(int wave)
{
    vector<unique_ptr<Monster>> monsters;
    switch (wave)
    {
    case 1:
        monsters.push_back(make_unique<Slime>());
        monsters.push_back(make_unique<Slime>());
        break;
    case 2:
        monsters.push_back(make_unique<Goblin>());
        monsters.push_back(make_unique<Bat>());
        monsters.push_back(make_unique<Orc>());
        break;
    default:
        monsters.push_back(make_unique<Dragon>());
        break;
    }
    return monsters;
}
```

**`Player.h`, `Player.cpp`**

```cpp
// Player.h
#pragma once
#include <memory>
#include <string>
#include <vector>
#include "Character.h"
#include "IGoldHolder.h"
#include "Skill.h"

enum class Job { Warrior, Mage };

class Player : public Character, public IGoldHolder
{
public:
    Player(const std::string& name, const std::string& jobName, int hp, int mp, int attack);

    const std::string& GetJobName() const;

    void Attack(Character& target) override;
    void PrintStatus() const override;

    int GetLevel() const;
    int GetGold() const;
    int GetPotions() const;
    void AddGold(int amount);
    int LoseGold(int amount) override;
    void AddPotion(int count);
    bool UsePotion();
    void GainExp(int exp);

    int GetMp() const;
    void AddSkill(std::unique_ptr<Skill> skill);
    int GetSkillCount() const;
    const Skill& GetSkill(int index) const;
    bool UseSkill(int index, std::vector<std::unique_ptr<Monster>>& enemies);

private:
    std::string m_jobName;
    int m_mp;
    int m_maxMp;
    int m_level;
    int m_exp;
    int m_gold;
    int m_potions;
    std::vector<std::unique_ptr<Skill>> m_skills;
};

std::unique_ptr<Player> CreatePlayer(Job job, const std::string& name);
```

```cpp
// Player.cpp
#include <iostream>
#include "Player.h"
#include "Util.h"
using namespace std;

const int PotionHeal = 50;
const int CritChance = 20;
const int ExpPerLevel = 40;

Player::Player(const string& name, const string& jobName, int hp, int mp, int attack)
    : Character(name, hp, attack), m_jobName(jobName), m_mp(mp), m_maxMp(mp),
      m_level(1), m_exp(0), m_gold(0), m_potions(0)
{
}

const string& Player::GetJobName() const
{
    return m_jobName;
}

void Player::Attack(Character& target)
{
    int damage = RollDamage();
    cout << GetName() << "의 공격! ";
    if (RandomChance(CritChance))
    {
        damage *= 2;
        cout << "치명타! ";
    }
    target.TakeDamage(damage);
}

void Player::PrintStatus() const
{
    Character::PrintStatus();
    cout << " MP " << m_mp << "/" << m_maxMp;
    cout << " Lv." << m_level << " 포션 " << m_potions << " 골드 " << m_gold;
}

int Player::GetLevel() const
{
    return m_level;
}

int Player::GetGold() const
{
    return m_gold;
}

int Player::GetPotions() const
{
    return m_potions;
}

void Player::AddGold(int amount)
{
    m_gold += amount;
}

int Player::LoseGold(int amount)
{
    if (amount > m_gold)
    {
        amount = m_gold;
    }
    m_gold -= amount;
    return amount;
}

void Player::AddPotion(int count)
{
    m_potions += count;
}

bool Player::UsePotion()
{
    if (m_potions <= 0)
    {
        return false;
    }
    --m_potions;
    Heal(PotionHeal);
    cout << GetName() << " 포션 사용! HP " << GetHp() << "/" << GetMaxHp() << endl;
    return true;
}

void Player::GainExp(int exp)
{
    m_exp += exp;
    while (m_exp >= m_level * ExpPerLevel)
    {
        m_exp -= m_level * ExpPerLevel;
        ++m_level;
        Grow(30, 5);
        m_maxMp += 10;
        m_mp = m_maxMp;
        cout << GetName() << " 레벨 업! Lv." << m_level << endl;
    }
}

int Player::GetMp() const
{
    return m_mp;
}

void Player::AddSkill(unique_ptr<Skill> skill)
{
    m_skills.push_back(move(skill));
}

int Player::GetSkillCount() const
{
    return static_cast<int>(m_skills.size());
}

const Skill& Player::GetSkill(int index) const
{
    return *m_skills[index];
}

bool Player::UseSkill(int index, vector<unique_ptr<Monster>>& enemies)
{
    Skill& skill = *m_skills[index];
    if (m_mp < skill.GetCost())
    {
        return false;
    }
    m_mp -= skill.GetCost();
    skill.Use(*this, enemies);
    return true;
}

unique_ptr<Player> CreatePlayer(Job job, const string& name)
{
    unique_ptr<Player> player;
    switch (job)
    {
    case Job::Warrior:
        player = make_unique<Player>(name, "전사", 180, 30, 20);
        player->AddSkill(make_unique<PowerStrike>());
        player->AddSkill(make_unique<HealingLight>());
        break;
    case Job::Mage:
        player = make_unique<Player>(name, "마법사", 130, 60, 18);
        player->AddSkill(make_unique<Fireball>());
        player->AddSkill(make_unique<HealingLight>());
        break;
    }
    player->AddPotion(2);
    return player;
}
```

**`Battle.h`, `Battle.cpp`**

```cpp
// Battle.h
#pragma once
#include <memory>
#include <vector>
#include "Monster.h"
#include "Player.h"

enum class BattleResult { Win, Lose };

class Battle
{
public:
    Battle(Player& player, std::vector<std::unique_ptr<Monster>>& monsters);

    BattleResult Run();

private:
    void PrintField() const;
    void PlayerTurn();
    bool ChooseSkill();
    void MonsterTurn();
    void RemoveDead();

    Player& m_player;
    std::vector<std::unique_ptr<Monster>>& m_monsters;
    int m_turn;
};
```

```cpp
// Battle.cpp
#include <iostream>
#include "Battle.h"
#include "Util.h"
using namespace std;

enum class Action { Attack = 1, Skill, Potion };

Battle::Battle(Player& player, vector<unique_ptr<Monster>>& monsters)
    : m_player(player), m_monsters(monsters), m_turn(0)
{
}

BattleResult Battle::Run()
{
    while (m_player.IsAlive() && !m_monsters.empty())
    {
        ++m_turn;
        PrintField();
        PlayerTurn();
        RemoveDead();
        MonsterTurn();
    }

    if (m_player.IsAlive())
    {
        return BattleResult::Win;
    }
    return BattleResult::Lose;
}

void Battle::PrintField() const
{
    cout << endl;
    cout << "[" << m_turn << "턴] ";
    m_player.PrintStatus();
    cout << endl;
    for (size_t i = 0; i < m_monsters.size(); ++i)
    {
        cout << "  " << i + 1 << ") ";
        m_monsters[i]->PrintStatus();
        cout << endl;
    }
}

void Battle::PlayerTurn()
{
    bool done = false;
    while (!done)
    {
        cout << "1.공격 2.스킬 3.포션 ";
        Action action = static_cast<Action>(ReadChoice(1, 3));
        switch (action)
        {
        case Action::Attack:
            m_player.Attack(*m_monsters[0]);
            done = true;
            break;
        case Action::Skill:
            done = ChooseSkill();
            break;
        case Action::Potion:
            done = m_player.UsePotion();
            if (!done)
            {
                cout << "포션이 없습니다." << endl;
            }
            break;
        }
    }
}

bool Battle::ChooseSkill()
{
    for (int i = 0; i < m_player.GetSkillCount(); ++i)
    {
        const Skill& skill = m_player.GetSkill(i);
        cout << i + 1 << "." << skill.GetName() << "(MP " << skill.GetCost() << ") ";
    }
    cout << "0.취소 ";

    int choice = ReadChoice(0, m_player.GetSkillCount());
    if (choice == 0)
    {
        return false;
    }
    if (!m_player.UseSkill(choice - 1, m_monsters))
    {
        cout << "MP가 부족합니다." << endl;
        return false;
    }
    return true;
}

void Battle::MonsterTurn()
{
    for (size_t i = 0; i < m_monsters.size() && m_player.IsAlive(); ++i)
    {
        m_monsters[i]->Attack(m_player);
    }
}

void Battle::RemoveDead()
{
    size_t i = 0;
    while (i < m_monsters.size())
    {
        if (m_monsters[i]->IsAlive())
        {
            ++i;
            continue;
        }

        Monster& dead = *m_monsters[i];
        cout << dead.GetName() << " 처치! 경험치 +" << dead.GetExp()
             << ", 골드 +" << dead.GetGold() << endl;
        m_player.AddGold(dead.GetGold());
        m_player.GainExp(dead.GetExp());
        m_monsters.erase(m_monsters.begin() + i);
    }
}
```

**`Util.h`, `Util.cpp`**

```cpp
// Util.h
#pragma once

int RandomRange(int min, int max);
bool RandomChance(int percent);

int ReadChoice(int min, int max);
```

```cpp
// Util.cpp
#include <cstdlib>
#include <iostream>
#include <limits>
#include "Util.h"
using namespace std;

int RandomRange(int min, int max)
{
    return min + rand() % (max - min + 1);
}

bool RandomChance(int percent)
{
    return rand() % 100 < percent;
}

int ReadChoice(int min, int max)
{
    int choice = 0;
    while (true)
    {
        cout << "> ";
        if (cin >> choice && choice >= min && choice <= max)
        {
            return choice;
        }
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
        cout << min << "부터 " << max << "까지의 숫자를 입력하세요." << endl;
    }
}
```

**`main.cpp`**

```cpp
// main.cpp
#include <cstdlib>
#include <ctime>
#include <fstream>
#include <iostream>
#include <memory>
#include <sstream>
#include <string>
#include <vector>
#include "Battle.h"
#include "Monster.h"
#include "Player.h"
#include "Util.h"
using namespace std;

const int WaveCount = 3;
const int PotionPrice = 30;
const int RecentCount = 5;
const string RecordFile = "record.txt";

void PrintRecentRecords()
{
    cout << "최근 기록" << endl;

    ifstream fin(RecordFile);
    vector<string> lines;
    string line;
    while (getline(fin, line))
    {
        lines.push_back(line);
    }

    if (lines.empty())
    {
        cout << "  아직 기록이 없습니다." << endl;
        return;
    }

    size_t start = 0;
    if (lines.size() > RecentCount)
    {
        start = lines.size() - RecentCount;
    }
    for (size_t i = start; i < lines.size(); ++i)
    {
        cout << "  " << lines[i] << endl;
    }
}

string MakeRecordLine(const Player& player, int cleared)
{
    ostringstream oss;
    oss << player.GetName() << " " << player.GetJobName()
        << " 웨이브 " << cleared << "/" << WaveCount
        << " Lv." << player.GetLevel() << " 골드 " << player.GetGold();
    return oss.str();
}

void SaveRecord(const string& record)
{
    ofstream fout(RecordFile, ios::app);
    if (!fout)
    {
        cout << "기록을 저장하지 못했습니다." << endl;
        return;
    }
    fout << record << endl;
}

void VisitShop(Player& player)
{
    int maxCount = player.GetGold() / PotionPrice;
    if (maxCount == 0)
    {
        cout << "[상점] 골드가 부족해 그냥 지나갑니다." << endl;
        return;
    }

    cout << "[상점] 포션 1개 " << PotionPrice << "골드. 몇 개 살까요? 0~" << maxCount << " ";
    int count = ReadChoice(0, maxCount);
    player.LoseGold(count * PotionPrice);
    player.AddPotion(count);
    cout << "포션 " << count << "개 구매. 남은 골드 " << player.GetGold() << endl;
}

int PlayWaves(Player& player)
{
    int cleared = 0;
    for (int wave = 1; wave <= WaveCount; ++wave)
    {
        cout << endl;
        cout << "===== 웨이브 " << wave << " =====" << endl;

        vector<unique_ptr<Monster>> monsters = MakeWave(wave);
        Battle battle(player, monsters);
        if (battle.Run() == BattleResult::Lose)
        {
            break;
        }

        ++cleared;
        cout << "웨이브 " << wave << " 클리어!" << endl;
        if (wave < WaveCount)
        {
            VisitShop(player);
        }
    }
    return cleared;
}

int main()
{
    srand(static_cast<unsigned int>(time(nullptr)));

    cout << "===== 턴제 아레나 =====" << endl;
    PrintRecentRecords();

    string name;
    cout << "이름 > ";
    cin >> name;

    cout << "직업 1.전사 2.마법사 ";
    Job job = static_cast<Job>(ReadChoice(1, 2) - 1);
    unique_ptr<Player> player = CreatePlayer(job, name);

    int cleared = PlayWaves(*player);

    cout << endl;
    if (cleared == WaveCount)
    {
        cout << "모든 웨이브를 돌파했습니다. 승리!" << endl;
    }
    else
    {
        cout << player->GetName() << " 쓰러짐. 패배..." << endl;
    }

    string record = MakeRecordLine(*player, cleared);
    cout << "기록: " << record << endl;
    SaveRecord(record);
    return 0;
}
```

**완성한 코드 점검하기**

16-2에서 설계를 점검한 질문을 완성한 코드에 다시 적용합니다.

| 질문 | 완성한 코드 |
|---|---|
| 기반 클래스에 가짜 구현이 있는가? | 없다. `Character::Attack`과 `Skill::Use`는 순수 가상 함수이고, `Monster`도 `Attack`을 구현하지 않아 추상 클래스로 남았다 |
| `switch`나 `dynamic_cast` 사슬로 종류를 나누는가? | `Battle`과 `Skill`에는 몬스터 종류를 나누는 코드가 없다. `Battle`의 `switch`는 메뉴 번호를 고르는 것이다. `Goblin`의 `dynamic_cast`는 종류를 나누는 사슬이 아니라 "골드를 잃을 수 있는가"를 묻는 한 번의 질문이다 |
| 한 클래스가 두 가지 이상 책임을 지는가? | `Player`는 화면 메뉴를 모르고, `Battle`은 웨이브와 상점을 모른다. 기록 저장은 `main.cpp`의 함수가 맡는다 |
| 구체 클래스 이름이 호출부에 꼭 필요한가? | 구체 클래스 이름은 `MakeWave`와 `CreatePlayer`에만 나온다. 객체를 만드는 곳에서는 어떤 클래스인지 정해야 하므로 이 두 곳은 남는다 |

`MakeWave`와 `CreatePlayer`의 `switch`는 종류를 나누는 코드이지만, 객체를 만드는 한 곳에만 있습니다. 새 몬스터를 넣을 때 고친 곳이 `MakeWave`의 한 줄뿐이었던 것도 이 때문입니다.

**만들면서 자주 만나는 실수**

**1. 기반 클래스의 소멸자에 `virtual`을 빠뜨림**

이 프로젝트의 기반 클래스 `Character`, `Skill`, `IGoldHolder`에는 모두 `virtual` 소멸자가 있습니다. 빠뜨리면 어떻게 되는지 작은 프로그램으로 확인합니다. 지속 효과 `Effect`와 화상 효과 `BurnEffect`가 있고, `BurnEffect`는 생성자에서 `new`로 메모리를 받아 소멸자에서 돌려줍니다.

```cpp
#include <iostream>
#include <memory>
using namespace std;

class Effect
{
public:
    ~Effect()
    {
        cout << "~Effect" << endl;
    }

    virtual void Apply()
    {
    }
};

class BurnEffect : public Effect
{
public:
    BurnEffect()
        : m_ticks(new int[3])
    {
    }

    ~BurnEffect()
    {
        delete[] m_ticks;
        cout << "~BurnEffect" << endl;
    }

private:
    int* m_ticks;
};

int main()
{
    unique_ptr<Effect> effect = make_unique<BurnEffect>();
    effect->Apply();
    return 0;
}
```

**실행 결과**

```text
~Effect
```

`unique_ptr<Effect>`가 객체를 지울 때 `Effect`의 소멸자만 실행되고 `~BurnEffect`는 출력되지 않았습니다. `delete[] m_ticks;`도 실행되지 않았으므로 메모리가 새어 나갑니다. 소멸자가 가상이 아니면 기반 클래스 포인터로 지울 때 정적 바인딩이 일어나 포인터 타입의 소멸자만 불립니다.

`Effect`의 소멸자 앞에 `virtual`을 붙이면 다음처럼 바뀝니다.

```cpp
    virtual ~Effect()
```

**실행 결과**

```text
~BurnEffect
~Effect
```

파생 클래스의 소멸자가 먼저, 기반 클래스의 소멸자가 나중에 실행됩니다. 이 프로젝트의 `vector<unique_ptr<Monster>>`가 `Slime`이나 `Dragon`을 지울 때도 같은 일이 일어납니다.

**2. 몬스터를 값으로 담음**

몬스터 목록을 `vector<Monster>`로 만들면 `Slime`을 넣는 순간 `Monster` 부분만 복사되는 객체 잘림이 일어납니다. 이 프로젝트에서는 `Monster`가 추상 클래스라서 잘림이 일어나기 전에 컴파일 오류가 납니다. `main` 함수를 다음처럼 바꾸고 빌드해 봅니다.

```cpp
int main()
{
    vector<Monster> monsters;
    monsters.push_back(Slime());
    return 0;
}
```

```text
xmemory(732): error C2259: 'Monster': 추상 클래스를 인스턴스화할 수 없습니다.
xmemory(732): note: 'void Character::Attack(Character &)': abstract입니다.
main.cpp(113): note: 컴파일되는 클래스 템플릿 인스턴스화 'std::vector<Monster,std::allocator<Monster>>'에 대한 참조를 확인하세요.
main.cpp(114): note: 'main'에서 'std::vector<Monster,std::allocator<Monster>>::push_back'에 대한 첫 번째 참조를 확인하세요.
```

`vector<Monster>`는 `Monster` 객체를 직접 담는 그릇이므로 `Monster` 객체를 만들 수 있어야 합니다. 여러 종류의 몬스터를 담으려면 `vector<unique_ptr<Monster>>`처럼 포인터를 담습니다. 기반 클래스를 추상 클래스로 만들어 두면 이런 실수를 컴파일러가 잡아 줍니다.

**3. `override`를 빠뜨림**

`Bat`의 `Attack`을 만들면서 매개변수를 `Character&`가 아니라 `Monster&`로 잘못 적었다고 해 봅니다. `override`를 붙였다면 선언에서 바로 오류가 납니다.

```cpp
    void Attack(Monster& target) override;
```

```text
Monster.h(49): error C3668: 'Bat::Attack': 재정의 지정자 'override'가 있는 메서드가 기본 클래스 메서드를 재정의하지 않았습니다.
```

`override`를 붙이지 않았다면 `Bat::Attack(Monster&)`은 이름만 같은 새 함수가 됩니다. `Character::Attack(Character&)`을 구현한 함수가 없으므로 `Bat`은 추상 클래스가 되고, 오류는 `Bat` 객체를 만드는 `MakeWave`에서 납니다.

```cpp
    void Attack(Monster& target);
```

```text
memory(3666): error C2259: 'Bat': 추상 클래스를 인스턴스화할 수 없습니다.
memory(3666): note: 'void Character::Attack(Character &)': abstract입니다.
Monster.cpp(126): note: 컴파일되는 함수 템플릿 인스턴스화 'std::unique_ptr<Bat,std::default_delete<Bat>> std::make_unique<Bat,,0>(void)'에 대한 참조를 확인하세요.
```

두 번째 오류는 `Monster.cpp`의 `make_unique<Bat>()` 줄을 가리키므로 원인이 `Monster.h`의 선언에 있다는 것을 알아내기 어렵습니다. 재정의하는 함수에는 언제나 `override`를 붙입니다.

**4. `erase` 뒤에 지운 몬스터를 읽음**

`RemoveDead`에서 `erase`를 먼저 하고 보상을 나중에 읽도록 순서를 바꾼 코드입니다.

```cpp
void Battle::RemoveDead()
{
    size_t i = 0;
    while (i < m_monsters.size())
    {
        if (m_monsters[i]->IsAlive())
        {
            ++i;
            continue;
        }

        Monster& dead = *m_monsters[i];
        m_monsters.erase(m_monsters.begin() + i);
        cout << dead.GetName() << " 처치! 경험치 +" << dead.GetExp()
             << ", 골드 +" << dead.GetGold() << endl;
        m_player.AddGold(dead.GetGold());
        m_player.GainExp(dead.GetExp());
    }
}
```

이 코드는 오류도 경고도 없이 빌드됩니다. 그러나 `erase`가 `unique_ptr`를 지우면서 몬스터 객체도 지우므로, 그 뒤의 `dead`는 이미 사라진 객체를 가리키는 댕글링 참조입니다. 이름이 깨져 나오거나 보상 값이 엉뚱하게 나오거나 프로그램이 멈출 수 있고, 실행할 때마다 증상이 달라질 수도 있습니다. 지울 객체에서 필요한 값은 `erase`보다 먼저 모두 읽습니다.

## 연습문제

모든 문제는 16-13의 완성한 프로젝트를 고치는 문제입니다. 정답에는 바꾸거나 더하는 부분만 싣고, 코드 위의 주석에 파일 이름과 위치를 적었습니다. 피해량, 치명타, 회피는 난수로 정해지므로 출력 예의 숫자는 실행할 때마다 달라집니다.

### 쉬움

#### 1. 시작 능력치 바꾸기

전사의 시작 HP를 200, 공격력을 22로 올리고, 모든 직업의 시작 포션을 3개로 늘리세요.

**입력 예**

```text
Arin
1
```

**출력 예**

1웨이브 첫 턴의 상태 줄입니다.

```text
[1턴] Arin HP 200/200 MP 30/30 Lv.1 포션 3 골드 0
```

<details><summary>정답</summary>

```cpp
// Player.cpp: CreatePlayer의 case Job::Warrior
player = make_unique<Player>(name, "전사", 200, 30, 22);
```

```cpp
// Player.cpp: CreatePlayer의 끝
    player->AddPotion(3);
```

직업별 능력치는 모두 `CreatePlayer` 한 곳에 있으므로 이 함수의 숫자만 바꾸면 됩니다. `Player` 클래스와 `Battle`은 고칠 필요가 없습니다.

</details>

#### 2. HP 막대

상태 줄의 이름 뒤에 10칸짜리 HP 막대를 넣으세요. 남은 HP의 비율만큼 `#`, 나머지는 `-`로 채웁니다. HP가 0보다 크면 비율이 작아도 `#`를 적어도 한 칸 보입니다. 플레이어와 몬스터 모두에 나와야 합니다.

**입력 예**

```text
Arin
1
```

**출력 예**

1웨이브 2턴의 상태 줄입니다.

```text
[2턴] Arin [#########-] HP 168/180 MP 30/30 Lv.1 포션 2 골드 0
  1) Slime [##--------] HP 7/30
  2) Slime [##########] HP 30/30
```

<details><summary>정답</summary>

```cpp
// Character.cpp: PrintStatus 교체
void Character::PrintStatus() const
{
    const int BarWidth = 10;
    int filled = m_hp * BarWidth / m_maxHp;
    if (m_hp > 0 && filled == 0)
    {
        filled = 1;
    }

    cout << m_name << " [";
    for (int i = 0; i < BarWidth; ++i)
    {
        if (i < filled)
        {
            cout << '#';
        }
        else
        {
            cout << '-';
        }
    }
    cout << "] HP " << m_hp << "/" << m_maxHp;
}
```

`m_hp * BarWidth / m_maxHp`는 정수 계산이므로 소수점 아래를 버린 칸 수입니다. 곱셈을 먼저 해야 0이 되지 않습니다. 상태 줄은 `Character::PrintStatus`에서 만들고 `Player`와 몬스터가 이 함수를 함께 쓰므로, 한 곳만 고치면 모두에 막대가 나옵니다.

</details>

#### 3. 웨이브 시작 안내

웨이브가 시작될 때 `===== 웨이브 1 =====` 대신 웨이브 번호, 전체 웨이브 수, 몬스터 수, 몬스터 이름을 보여 주는 안내를 출력하세요.

**입력 예**

```text
Arin
1
```

**출력 예**

```text
==============================
 웨이브 1 / 3  적 2마리
 Slime Slime 
==============================
```

<details><summary>정답</summary>

```cpp
// main.cpp: PlayWaves를 다음 두 함수로 교체
void PrintWaveBanner(int wave, const vector<unique_ptr<Monster>>& monsters)
{
    cout << endl;
    cout << "==============================" << endl;
    cout << " 웨이브 " << wave << " / " << WaveCount << "  적 " << monsters.size() << "마리" << endl;
    cout << " ";
    for (const auto& monster : monsters)
    {
        cout << monster->GetName() << " ";
    }
    cout << endl;
    cout << "==============================" << endl;
}

int PlayWaves(Player& player)
{
    int cleared = 0;
    for (int wave = 1; wave <= WaveCount; ++wave)
    {
        vector<unique_ptr<Monster>> monsters = MakeWave(wave);
        PrintWaveBanner(wave, monsters);

        Battle battle(player, monsters);
        if (battle.Run() == BattleResult::Lose)
        {
            break;
        }

        ++cleared;
        cout << "웨이브 " << wave << " 클리어!" << endl;
        if (wave < WaveCount)
        {
            VisitShop(player);
        }
    }
    return cleared;
}
```

안내에 몬스터 이름이 들어가야 하므로 `MakeWave`로 몬스터를 먼저 만든 뒤 `PrintWaveBanner`에 넘깁니다. 벡터는 읽기만 하므로 `const` 참조로 받습니다. `monsters.size()`는 `size_t`이지만 `cout`으로 그대로 출력할 수 있습니다.

</details>

#### 4. 새 몬스터 `Wolf`

다음 몬스터를 추가하고, 1웨이브의 두 번째 `Slime`을 `Wolf`로 바꾸세요.

| 몬스터 | HP | 공격력 | 공격 방식 | 경험치 | 골드 |
|---|---|---|---|---|---|
| `Wolf` | 40 | 9 | 한 턴에 두 번 물어뜯는다. 한 번의 피해는 `RollDamage() / 2 + 1` | 30 | 15 |

**입력 예**

```text
Arin
1
```

**출력 예**

```text
[1턴] Arin HP 180/180 MP 30/30 Lv.1 포션 2 골드 0
  1) Slime HP 30/30
  2) Wolf HP 40/40
1.공격 2.스킬 3.포션 > 1
Arin의 공격! Slime에게 18 피해
Slime의 몸통 박치기! Arin에게 5 피해
Wolf의 물어뜯기! Arin에게 5 피해
Wolf의 물어뜯기! Arin에게 4 피해

```

<details><summary>정답</summary>

```cpp
// Monster.h: Dragon 앞에 추가
class Wolf : public Monster
{
public:
    Wolf();
    void Attack(Character& target) override;
};
```

```cpp
// Monster.cpp: Dragon 생성자 앞에 추가
Wolf::Wolf()
    : Monster("Wolf", 40, 9, 30, 15)
{
}

void Wolf::Attack(Character& target)
{
    for (int i = 0; i < 2 && target.IsAlive(); ++i)
    {
        cout << GetName() << "의 물어뜯기! ";
        target.TakeDamage(RollDamage() / 2 + 1);
    }
}
```

```cpp
// Monster.cpp: MakeWave의 case 1
        monsters.push_back(make_unique<Slime>());
        monsters.push_back(make_unique<Wolf>());
```

반복 조건의 `target.IsAlive()`는 첫 번째 공격에서 대상이 쓰러지면 두 번째 공격을 하지 않게 합니다. 바꾼 파일은 `Monster.h`와 `Monster.cpp`뿐이고 `Battle`은 그대로입니다.

</details>

#### 5. 새 스킬 흡혈

MP 12를 쓰는 스킬 `DrainStrike`를 만들어 전사에게 주세요. 첫 몬스터에게 공격력의 1.5배 피해를 주고, 준 피해의 절반만큼 자신의 HP를 회복한 뒤 HP를 출력합니다. 스킬 이름은 `흡혈`입니다.

**입력 예**

```text
Arin
1
1
2
3
```

**출력 예**

1웨이브 2턴에서 흡혈을 쓴 부분입니다.

```text
[2턴] Arin HP 176/180 MP 30/30 Lv.1 포션 2 골드 10
  1) Slime HP 30/30
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 3.흡혈(MP 12) 0.취소 > 3
Arin의 흡혈! Slime에게 30 피해
Arin HP 180/180
Slime 처치! 경험치 +20, 골드 +10
```

<details><summary>정답</summary>

```cpp
// Skill.h: 파일 끝에 추가
class DrainStrike : public Skill
{
public:
    DrainStrike();
    void Use(Character& user, std::vector<std::unique_ptr<Monster>>& enemies) override;
};
```

```cpp
// Skill.cpp: 파일 끝에 추가
DrainStrike::DrainStrike()
    : Skill("흡혈", 12)
{
}

void DrainStrike::Use(Character& user, vector<unique_ptr<Monster>>& enemies)
{
    int damage = user.GetAttack() * 3 / 2;
    cout << user.GetName() << "의 " << GetName() << "! ";
    enemies[0]->TakeDamage(damage);

    user.Heal(damage / 2);
    cout << user.GetName() << " HP " << user.GetHp() << "/" << user.GetMaxHp() << endl;
}
```

```cpp
// Player.cpp: CreatePlayer의 case Job::Warrior
        player->AddSkill(make_unique<PowerStrike>());
        player->AddSkill(make_unique<HealingLight>());
        player->AddSkill(make_unique<DrainStrike>());
```

`Skill`을 상속하고 `Use`만 재정의하면 새 스킬이 됩니다. 메뉴의 `3.흡혈(MP 12)`는 `Battle::ChooseSkill`이 `GetName`과 `GetCost`로 만들어 주므로 `Battle.cpp`는 고치지 않습니다. 출력 예에서는 HP가 176이라 4만 회복되었고, `Heal`이 최대 HP를 넘지 않게 막았습니다.

</details>

### 보통

#### 6. 독

상태 이상 "독"을 만드세요.

- `Character`에 `Poison(int turns)`와 `TickPoison()`을 더합니다. 중독된 캐릭터는 몬스터 차례가 끝날 때마다 6의 피해를 받고, 남은 턴이 하나 줄어듭니다.
- 중독된 동안 상태 줄에 `[독 2턴]`처럼 남은 턴을 보입니다.
- 독니로 물어 3턴 동안 중독시키는 몬스터 `Spider`를 만들어 1웨이브의 첫 번째 `Slime`을 `Spider`로 바꿉니다. HP 35, 공격력 6, 경험치 30, 골드 15입니다.
- 공격력의 절반 피해를 주고 3턴 동안 중독시키는 스킬 `PoisonDart`를 만들어 전사에게 줍니다. 이름은 `독침`, MP는 8입니다.

**입력 예**

```text
Arin
1
2
2
1
1
```

**출력 예**

```text
[1턴] Arin HP 180/180 MP 30/30 Lv.1 포션 2 골드 0
  1) Spider HP 35/35
  2) Slime HP 30/30
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.독침(MP 8) 3.치유(MP 15) 0.취소 > 2
Arin의 독침! Spider에게 10 피해
Spider 중독! 3턴 동안 턴이 끝날 때 피해
Spider의 독니! Arin에게 4 피해
Arin 중독! 3턴 동안 턴이 끝날 때 피해
Slime의 몸통 박치기! Arin에게 6 피해
독! Arin에게 6 피해
독! Spider에게 6 피해

[2턴] Arin HP 164/180 [독 2턴] MP 22/30 Lv.1 포션 2 골드 0
  1) Spider HP 19/35 [독 2턴]
  2) Slime HP 30/30
```

<details><summary>정답</summary>

```cpp
// Character.h: Attack 선언 아래에 추가
    virtual void Attack(Character& target) = 0;

    void Poison(int turns);
    void TickPoison();
```

```cpp
// Character.h: private 구역의 m_attack 아래에 추가
    int m_attack;
    int m_poisonTurns;
```

```cpp
// Character.cpp: using 아래에 상수 추가
using namespace std;

const int PoisonDamage = 6;
```

```cpp
// Character.cpp: 생성자 교체
Character::Character(const string& name, int hp, int attack)
    : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack), m_poisonTurns(0)
{
}
```

```cpp
// Character.cpp: PrintStatus 교체, Poison과 TickPoison 추가
void Character::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp;
    if (m_poisonTurns > 0)
    {
        cout << " [독 " << m_poisonTurns << "턴]";
    }
}

void Character::Poison(int turns)
{
    m_poisonTurns = turns;
    cout << m_name << " 중독! " << turns << "턴 동안 턴이 끝날 때 피해" << endl;
}

void Character::TickPoison()
{
    if (m_poisonTurns <= 0 || !IsAlive())
    {
        return;
    }
    --m_poisonTurns;
    cout << "독! ";
    TakeDamage(PoisonDamage);
}
```

```cpp
// Monster.h: Dragon 앞에 추가
class Spider : public Monster
{
public:
    Spider();
    void Attack(Character& target) override;
};
```

```cpp
// Monster.cpp: Dragon 생성자 앞에 추가
Spider::Spider()
    : Monster("Spider", 35, 6, 30, 15)
{
}

void Spider::Attack(Character& target)
{
    cout << GetName() << "의 독니! ";
    target.TakeDamage(RollDamage());
    if (target.IsAlive())
    {
        target.Poison(3);
    }
}
```

```cpp
// Monster.cpp: MakeWave의 case 1 첫 줄
        monsters.push_back(make_unique<Spider>());
        monsters.push_back(make_unique<Slime>());
```

```cpp
// Skill.h: HealingLight 앞에 추가
class PoisonDart : public Skill
{
public:
    PoisonDart();
    void Use(Character& user, std::vector<std::unique_ptr<Monster>>& enemies) override;
};

class HealingLight : public Skill
```

```cpp
// Skill.cpp: 파일 끝에 추가
PoisonDart::PoisonDart()
    : Skill("독침", 8)
{
}

void PoisonDart::Use(Character& user, vector<unique_ptr<Monster>>& enemies)
{
    cout << user.GetName() << "의 " << GetName() << "! ";
    enemies[0]->TakeDamage(user.GetAttack() / 2);
    if (enemies[0]->IsAlive())
    {
        enemies[0]->Poison(3);
    }
}
```

```cpp
// Player.cpp: CreatePlayer의 case Job::Warrior
        player->AddSkill(make_unique<PowerStrike>());
        player->AddSkill(make_unique<PoisonDart>());
```

```cpp
// Battle.h: RemoveDead 아래에 추가
    void RemoveDead();
    void TickPoison();
```

```cpp
// Battle.cpp: Run 교체와 TickPoison 추가
BattleResult Battle::Run()
{
    while (m_player.IsAlive() && !m_monsters.empty())
    {
        ++m_turn;
        PrintField();
        PlayerTurn();
        RemoveDead();
        if (m_monsters.empty())
        {
            break;
        }
        MonsterTurn();
        TickPoison();
        RemoveDead();
    }

    if (m_player.IsAlive())
    {
        return BattleResult::Win;
    }
    return BattleResult::Lose;
}

void Battle::TickPoison()
{
    m_player.TickPoison();
    for (const auto& monster : m_monsters)
    {
        monster->TickPoison();
    }
}
```

독은 플레이어와 몬스터 모두에게 걸리므로 `Character`에 둡니다. 독 피해도 `TakeDamage`로 주기 때문에 HP가 0 아래로 내려가지 않고, 독으로 쓰러진 몬스터는 뒤이은 `RemoveDead`가 정리합니다. 플레이어의 공격으로 몬스터가 모두 쓰러지면 `break`로 바로 끝내서, 전투가 끝난 뒤 플레이어에게 독 피해가 들어가지 않게 했습니다.

</details>

#### 7. 부하를 부르는 몬스터

HP 90, 공격력 9, 경험치 70, 골드 40이고 두 턴에 한 번 `Slime`을 불러내는 `SlimeKing`을 만들어 2웨이브를 `Goblin`, `SlimeKing`으로 바꾸세요. 불러낸 `Slime`은 다음 턴부터 공격합니다. `Battle`은 `SlimeKing`이라는 이름을 몰라야 합니다.

**입력 예**

```text
Arin
1
```

전투 메뉴는 상황에 맞게 고릅니다.

**출력 예**

```text
===== 웨이브 2 =====

[1턴] Arin HP 210/210 MP 40/40 Lv.2 포션 2 골드 20
  1) Goblin HP 45/45
  2) SlimeKing HP 90/90
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! Goblin에게 50 피해
Goblin 처치! 경험치 +35, 골드 +20
SlimeKing의 내리찍기! Arin에게 7 피해

[2턴] Arin HP 203/210 MP 30/40 Lv.2 포션 2 골드 40
  1) SlimeKing HP 90/90
1.공격 2.스킬 3.포션 > 2
1.강타(MP 10) 2.치유(MP 15) 0.취소 > 1
Arin의 강타! SlimeKing에게 50 피해
SlimeKing의 내리찍기! Arin에게 10 피해
SlimeKing이 Slime을 불러냈다!

[3턴] Arin HP 193/210 MP 20/40 Lv.2 포션 2 골드 40
  1) SlimeKing HP 40/90
  2) Slime HP 30/30
```

<details><summary>정답</summary>

```cpp
// Monster.h: Monster 클래스의 GetGold 아래
    int GetExp() const;
    int GetGold() const;
    virtual std::unique_ptr<Monster> Summon();
```

```cpp
// Monster.h: Dragon 앞에 추가
class SlimeKing : public Monster
{
public:
    SlimeKing();
    void Attack(Character& target) override;
    std::unique_ptr<Monster> Summon() override;

private:
    int m_turn;
};
```

```cpp
// Monster.cpp: Monster::GetGold 아래에 추가
unique_ptr<Monster> Monster::Summon()
{
    return nullptr;
}
```

```cpp
// Monster.cpp: Dragon 생성자 앞에 추가
SlimeKing::SlimeKing()
    : Monster("SlimeKing", 90, 9, 70, 40), m_turn(0)
{
}

void SlimeKing::Attack(Character& target)
{
    ++m_turn;
    cout << GetName() << "의 내리찍기! ";
    target.TakeDamage(RollDamage());
}

unique_ptr<Monster> SlimeKing::Summon()
{
    if (m_turn % 2 != 0)
    {
        return nullptr;
    }
    cout << GetName() << "이 Slime을 불러냈다!" << endl;
    return make_unique<Slime>();
}
```

```cpp
// Monster.cpp: MakeWave의 case 2에서 Bat과 Orc 두 줄 대신
        monsters.push_back(make_unique<SlimeKing>());
```

```cpp
// Battle.cpp: MonsterTurn 교체
void Battle::MonsterTurn()
{
    vector<unique_ptr<Monster>> summoned;
    for (size_t i = 0; i < m_monsters.size() && m_player.IsAlive(); ++i)
    {
        m_monsters[i]->Attack(m_player);

        unique_ptr<Monster> extra = m_monsters[i]->Summon();
        if (extra)
        {
            summoned.push_back(move(extra));
        }
    }

    for (auto& monster : summoned)
    {
        m_monsters.push_back(move(monster));
    }
}
```

`Summon`은 `Monster`의 가상 함수이고 기본 구현은 아무도 부르지 않는다는 뜻으로 `nullptr`을 돌려줍니다. `SlimeKing`만 재정의하므로 `Battle`은 모든 몬스터에게 같은 질문을 하고, 몬스터 종류를 묻지 않습니다. 불러낸 몬스터는 `summoned`에 모았다가 반복이 끝난 뒤 `m_monsters`에 넣습니다. 반복 중에 바로 넣으면 불러낸 `Slime`이 같은 턴에 공격하게 됩니다.

</details>

#### 8. 무기 장착

Chapter 15의 `IWeapon`처럼 무기를 인터페이스로 만드세요.

- `IWeapon`은 `GetName()`과 `GetBonus()`를 가집니다. 무기는 `WoodenSword`, `Staff`, `SteelSword` 세 가지이고 보너스는 차례로 3, 2, 10입니다.
- `Player::Equip`으로 무기를 바꿔 끼우면 공격력에 보너스가 더해집니다. 상태 줄 끝에 `공격력 23`처럼 현재 공격력을 보입니다.
- 전사는 `WoodenSword`, 마법사는 `Staff`를 들고 시작하고, 2웨이브를 넘기면 `SteelSword`로 바꿔 끼웁니다.
- 평타와 스킬 피해 모두에 무기 보너스가 들어가야 합니다.

**입력 예**

```text
Arin
1
```

**출력 예**

무기를 장착하는 줄과 웨이브마다 첫 턴의 상태 줄을 모은 것입니다.

```text
Arin 장착: WoodenSword (공격력 +3)
[1턴] Arin HP 180/180 MP 30/30 Lv.1 포션 2 골드 0 공격력 23
[1턴] Arin HP 210/210 MP 40/40 Lv.2 포션 2 골드 20 공격력 28
전리품 상자에서 무기를 발견했습니다.
Arin 장착: SteelSword (공격력 +10)
[1턴] Arin HP 240/240 MP 50/50 Lv.3 포션 5 골드 0 공격력 40
```

<details><summary>정답</summary>

```cpp
// Weapon.h
#pragma once
#include <string>

class IWeapon
{
public:
    virtual ~IWeapon() = default;
    virtual std::string GetName() const = 0;
    virtual int GetBonus() const = 0;
};

class WoodenSword : public IWeapon
{
public:
    std::string GetName() const override;
    int GetBonus() const override;
};

class Staff : public IWeapon
{
public:
    std::string GetName() const override;
    int GetBonus() const override;
};

class SteelSword : public IWeapon
{
public:
    std::string GetName() const override;
    int GetBonus() const override;
};
```

```cpp
// Weapon.cpp
#include "Weapon.h"
using namespace std;

string WoodenSword::GetName() const
{
    return "WoodenSword";
}

int WoodenSword::GetBonus() const
{
    return 3;
}

string Staff::GetName() const
{
    return "Staff";
}

int Staff::GetBonus() const
{
    return 2;
}

string SteelSword::GetName() const
{
    return "SteelSword";
}

int SteelSword::GetBonus() const
{
    return 10;
}
```

```cpp
// Character.h: GetAttack을 가상 함수로
    virtual int GetAttack() const;
```

```cpp
// Character.cpp: RollDamage 교체
int Character::RollDamage() const
{
    int attack = GetAttack();
    return RandomRange(attack * 8 / 10, attack * 12 / 10);
}
```

```cpp
// Player.h: 포함 추가
#include "Skill.h"
#include "Weapon.h"
```

```cpp
// Player.h: Attack 선언 아래에 추가
    void Attack(Character& target) override;
    int GetAttack() const override;
    void Equip(std::unique_ptr<IWeapon> weapon);
```

```cpp
// Player.h: m_skills 아래에 추가
    std::vector<std::unique_ptr<Skill>> m_skills;
    std::unique_ptr<IWeapon> m_weapon;
```

```cpp
// Player.cpp: Attack 정의 아래에 추가
int Player::GetAttack() const
{
    int attack = Character::GetAttack();
    if (m_weapon)
    {
        attack += m_weapon->GetBonus();
    }
    return attack;
}

void Player::Equip(unique_ptr<IWeapon> weapon)
{
    m_weapon = move(weapon);
    cout << GetName() << " 장착: " << m_weapon->GetName()
         << " (공격력 +" << m_weapon->GetBonus() << ")" << endl;
}
```

```cpp
// Player.cpp: PrintStatus 교체
void Player::PrintStatus() const
{
    Character::PrintStatus();
    cout << " MP " << m_mp << "/" << m_maxMp;
    cout << " Lv." << m_level << " 포션 " << m_potions << " 골드 " << m_gold;
    cout << " 공격력 " << GetAttack();
}
```

```cpp
// Player.cpp: CreatePlayer의 case Job::Warrior 첫 줄
        player->Equip(make_unique<WoodenSword>());
        player->AddSkill(make_unique<PowerStrike>());
```

```cpp
// Player.cpp: CreatePlayer의 case Job::Mage 첫 줄
        player->Equip(make_unique<Staff>());
        player->AddSkill(make_unique<Fireball>());
```

```cpp
// main.cpp: PlayWaves의 클리어 출력 아래
        cout << "웨이브 " << wave << " 클리어!" << endl;
        if (wave == 2)
        {
            cout << "전리품 상자에서 무기를 발견했습니다." << endl;
            player.Equip(make_unique<SteelSword>());
        }
```

`GetAttack`을 가상 함수로 바꾸고 `Player`에서 재정의한 것이 핵심입니다. `RollDamage`가 `m_attack` 대신 `GetAttack()`을 부르면, `Player` 객체에서는 `Player::GetAttack`이 실행되어 무기 보너스가 들어갑니다. 스킬은 `user.GetAttack()`을 `Character&`로 부르므로 `Skill.cpp`를 고치지 않아도 보너스가 들어갑니다. 무기는 `unique_ptr<IWeapon>`이므로 새 무기를 대입하면 이전 무기는 저절로 지워집니다.

</details>

### 어려움

#### 9. HP에 따라 전략을 바꾸는 몬스터

공격 방식을 `IAttackStrategy` 인터페이스로 분리하고, HP에 따라 전략을 바꾸는 `Troll`을 만들어 2웨이브에 혼자 나오게 하세요. `Troll`은 HP 120, 공격력 14, 경험치 90, 골드 50입니다.

| 남은 HP | 전략 | 행동 |
|---|---|---|
| 60% 이상 | 균형 | 굴린 피해를 그대로 준다 |
| 25% 이상 60% 미만 | 방어 | 피해의 절반만 주고 자신의 HP를 12 회복한다 |
| 25% 미만 | 광폭 | 피해의 2배를 준다 |

전략이 바뀔 때만 `Troll의 전략 변경: 방어`처럼 한 줄을 출력합니다.

**입력 예**

```text
Arin
1
```

**출력 예**

`Troll`이 나오는 줄만 모은 것입니다.

```text
  1) Troll HP 120/120
Arin의 공격! Troll에게 30 피해
Troll의 공격! Arin에게 11 피해
  1) Troll HP 90/120
Arin의 공격! Troll에게 21 피해
Troll의 전략 변경: 방어
Troll의 견제! Arin에게 5 피해
Troll 상처 회복. HP 81/120
  1) Troll HP 81/120
Arin의 공격! Troll에게 21 피해
Troll의 견제! Arin에게 6 피해
Troll 상처 회복. HP 72/120
  1) Troll HP 72/120
Arin의 공격! 치명타! Troll에게 54 피해
Troll의 전략 변경: 광폭
Troll의 광폭한 일격! Arin에게 32 피해
  1) Troll HP 18/120
Arin의 공격! 치명타! Troll에게 56 피해
Troll 처치! 경험치 +90, 골드 +50
```

<details><summary>정답</summary>

```cpp
// AttackStrategy.h
#pragma once
#include <string>
#include "Character.h"

class IAttackStrategy
{
public:
    virtual ~IAttackStrategy() = default;
    virtual std::string GetName() const = 0;
    virtual void Execute(Character& self, Character& target, int damage) = 0;
};

class BalancedStrategy : public IAttackStrategy
{
public:
    std::string GetName() const override;
    void Execute(Character& self, Character& target, int damage) override;
};

class DefensiveStrategy : public IAttackStrategy
{
public:
    std::string GetName() const override;
    void Execute(Character& self, Character& target, int damage) override;
};

class BerserkStrategy : public IAttackStrategy
{
public:
    std::string GetName() const override;
    void Execute(Character& self, Character& target, int damage) override;
};
```

```cpp
// AttackStrategy.cpp
#include <iostream>
#include "AttackStrategy.h"
using namespace std;

string BalancedStrategy::GetName() const
{
    return "균형";
}

void BalancedStrategy::Execute(Character& self, Character& target, int damage)
{
    cout << self.GetName() << "의 공격! ";
    target.TakeDamage(damage);
}

string DefensiveStrategy::GetName() const
{
    return "방어";
}

void DefensiveStrategy::Execute(Character& self, Character& target, int damage)
{
    cout << self.GetName() << "의 견제! ";
    target.TakeDamage(damage / 2);
    self.Heal(12);
    cout << self.GetName() << " 상처 회복. HP " << self.GetHp() << "/" << self.GetMaxHp() << endl;
}

string BerserkStrategy::GetName() const
{
    return "광폭";
}

void BerserkStrategy::Execute(Character& self, Character& target, int damage)
{
    cout << self.GetName() << "의 광폭한 일격! ";
    target.TakeDamage(damage * 2);
}
```

```cpp
// Monster.h: 포함 추가
#include "AttackStrategy.h"
#include "Character.h"
```

```cpp
// Monster.h: Dragon 앞에 추가
class Troll : public Monster
{
public:
    Troll();
    void Attack(Character& target) override;

private:
    enum class Mode { Balanced, Defensive, Berserk };

    Mode PickMode() const;
    void ChangeMode(Mode mode);

    Mode m_mode;
    std::unique_ptr<IAttackStrategy> m_strategy;
};
```

```cpp
// Monster.cpp: Dragon 생성자 앞에 추가
Troll::Troll()
    : Monster("Troll", 120, 14, 90, 50), m_mode(Mode::Balanced),
      m_strategy(make_unique<BalancedStrategy>())
{
}

Troll::Mode Troll::PickMode() const
{
    int percent = GetHp() * 100 / GetMaxHp();
    if (percent < 25)
    {
        return Mode::Berserk;
    }
    if (percent < 60)
    {
        return Mode::Defensive;
    }
    return Mode::Balanced;
}

void Troll::ChangeMode(Mode mode)
{
    m_mode = mode;
    switch (mode)
    {
    case Mode::Balanced:
        m_strategy = make_unique<BalancedStrategy>();
        break;
    case Mode::Defensive:
        m_strategy = make_unique<DefensiveStrategy>();
        break;
    case Mode::Berserk:
        m_strategy = make_unique<BerserkStrategy>();
        break;
    }
    cout << GetName() << "의 전략 변경: " << m_strategy->GetName() << endl;
}

void Troll::Attack(Character& target)
{
    Mode mode = PickMode();
    if (mode != m_mode)
    {
        ChangeMode(mode);
    }
    m_strategy->Execute(*this, target, RollDamage());
}
```

```cpp
// Monster.cpp: MakeWave의 case 2를 이 한 줄로
        monsters.push_back(make_unique<Troll>());
```

`Troll`은 전략 객체를 `unique_ptr<IAttackStrategy>`로 가지고, 공격할 때마다 HP 비율로 전략을 고른 뒤 실제 공격은 전략 객체에 맡깁니다. Chapter 15의 "상속 대신 교체하기"입니다. 다른 몬스터도 같은 전략 클래스를 가져다 쓸 수 있습니다.

`Mode`는 `Troll` 안에서 선언한 `enum class`이므로 클래스 밖에서는 `Troll::Mode`라고 써야 합니다. 그래서 `PickMode`의 정의는 반환 타입까지 `Troll::Mode Troll::PickMode() const`로 적습니다. `GetHp() * 100 / GetMaxHp()`는 곱셈을 먼저 해서 정수 나눗셈으로 백분율을 구합니다.

</details>

#### 10. 웨이브 구성을 파일에서 읽기

웨이브 구성을 `waves.txt`에서 읽어 만드세요. 한 줄은 웨이브 번호와 몬스터 이름들이고, `#`으로 시작하는 줄과 빈 줄은 건너뜁니다. 이름으로 몬스터 객체를 만드는 함수 `CreateMonster`를 두고, 모르는 이름은 몇 번째 줄인지와 함께 알린 뒤 건너뜁니다. 파일이 없거나 그 웨이브의 줄이 없으면 지금의 구성을 그대로 씁니다.

`waves.txt`는 프로젝트 폴더에 둡니다.

```text
# 웨이브번호 몬스터이름...
1 Slime Bat Slime
2 Goblin Golem Orc
3 Dragon
```

**입력 예**

```text
Arin
1
```

**출력 예**

1웨이브와 2웨이브의 시작 부분입니다.

```text
===== 웨이브 1 =====

[1턴] Arin HP 180/180 MP 30/30 Lv.1 포션 2 골드 0
  1) Slime HP 30/30
  2) Bat HP 25/25
  3) Slime HP 30/30
```

```text
===== 웨이브 2 =====
waves.txt 3번째 줄: 알 수 없는 몬스터 Golem

[1턴] Arin HP 199/210 MP 40/40 Lv.2 포션 3 골드 5
  1) Goblin HP 45/45
  2) Orc HP 80/80
```

<details><summary>정답</summary>

```cpp
// Monster.h: MakeWave 선언 자리
std::unique_ptr<Monster> CreateMonster(const std::string& name);
std::vector<std::unique_ptr<Monster>> MakeDefaultWave(int wave);
std::vector<std::unique_ptr<Monster>> MakeWave(int wave);
```

```cpp
// Monster.cpp: 포함
#include <fstream>
#include <iostream>
#include <sstream>
```

```cpp
// Monster.cpp: 기존 MakeWave의 이름을 바꿈
vector<unique_ptr<Monster>> MakeDefaultWave(int wave)
```

```cpp
// Monster.cpp: 파일 끝에 추가
unique_ptr<Monster> CreateMonster(const string& name)
{
    if (name == "Slime")
    {
        return make_unique<Slime>();
    }
    if (name == "Goblin")
    {
        return make_unique<Goblin>();
    }
    if (name == "Orc")
    {
        return make_unique<Orc>();
    }
    if (name == "Bat")
    {
        return make_unique<Bat>();
    }
    if (name == "Dragon")
    {
        return make_unique<Dragon>();
    }
    return nullptr;
}

vector<unique_ptr<Monster>> MakeWave(int wave)
{
    const string WaveFile = "waves.txt";

    vector<unique_ptr<Monster>> monsters;
    ifstream fin(WaveFile);
    string line;
    int lineNumber = 0;
    while (getline(fin, line))
    {
        ++lineNumber;
        if (line.empty() || line[0] == '#')
        {
            continue;
        }

        istringstream iss(line);
        int number = 0;
        if (!(iss >> number))
        {
            cout << WaveFile << " " << lineNumber << "번째 줄: 웨이브 번호가 없습니다." << endl;
            continue;
        }
        if (number != wave)
        {
            continue;
        }

        string name;
        while (iss >> name)
        {
            unique_ptr<Monster> monster = CreateMonster(name);
            if (monster)
            {
                monsters.push_back(move(monster));
            }
            else
            {
                cout << WaveFile << " " << lineNumber << "번째 줄: 알 수 없는 몬스터 "
                     << name << endl;
            }
        }
    }

    if (monsters.empty())
    {
        cout << WaveFile << "에 웨이브 " << wave << " 구성이 없어 기본 구성을 씁니다." << endl;
        return MakeDefaultWave(wave);
    }
    return monsters;
}
```

기존 `MakeWave`는 이름만 `MakeDefaultWave`로 바꿔 파일이 없을 때 쓰고, 새 `MakeWave`가 파일을 읽습니다. 함수 이름과 선언이 그대로이므로 `main.cpp`는 고치지 않습니다. 한 줄은 `istringstream`으로 나눠 처음 값을 웨이브 번호로, 나머지를 몬스터 이름으로 읽습니다. 파일이 없으면 `getline`이 처음부터 실패해 `monsters`가 빈 채로 남고 기본 구성을 씁니다.

`CreateMonster`는 구체 클래스 이름이 나오는 곳을 한 함수에 모은 것입니다. 새 몬스터를 만들면 이 함수에 `if` 하나를 더하고, 웨이브 구성은 프로그램을 다시 빌드하지 않고 `waves.txt`만 고쳐 바꿉니다.

</details>

---

[<< 이전 문서](./15-abstract-interface.md) / [다음 문서 >>](./17-template-generic.md)

[상위 문서로 돌아가기](./README.md)

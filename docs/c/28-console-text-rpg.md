# Chapter 28 콘솔 텍스트 RPG 만들기

## 학습 목표

- 만들 게임의 규칙과 화면을 먼저 정하고, 필요한 자료는 구조체로, 필요한 행동은 함수로 나누어 설계할 수 있다.
- 플레이어와 몬스터가 함께 쓰는 `Character` 구조체를 중첩 구조체로 넣어, 같은 함수 하나로 둘 다 다룰 수 있다.
- 구조체 포인터를 받는 함수로 체력 같은 상태를 바꾸고, 바꾸지 않는 함수에는 `const`를 붙일 수 있다.
- 출력 → 입력 → 처리 → 판정을 되풀이하는 턴제 전투 루프를 만들고, 결과를 `enum`으로 돌려줄 수 있다.
- `rand`, `srand`, `time`으로 원하는 범위의 난수와 확률을 만들고, 시드를 고정해 같은 결과를 다시 볼 수 있다.
- 플레이어 상태를 텍스트 파일에 저장하고 다시 불러올 수 있다.
- 완성한 한 파일짜리 게임을 역할별 `.h`/`.c` 파일로 나누고, 새 기능을 어느 파일 어느 함수에 더해야 하는지 판단할 수 있다.

## 본문

### 28-1 만들 게임 정하기

**RPG**(Role-Playing Game)는 플레이어가 캐릭터 하나를 맡아 몬스터와 싸우고, 경험치를 모아 점점 강해지는 게임입니다. **텍스트 RPG**는 그림 없이 글자만으로 상태를 보여 주고, 숫자를 입력해 행동을 고릅니다. 화면 좌표나 실시간 키 입력이 필요 없으므로 `printf`와 `scanf`만으로 끝까지 만들 수 있습니다.

큰 프로그램은 코드부터 쓰지 않습니다. 무엇을 만들지 먼저 정하고, 그 내용을 작은 단계로 나누어 한 단계씩 완성합니다. 완성된 게임은 다음처럼 동작합니다.

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크의 공격! 용사에게 8 피해

[용사 HP 32/40] vs [오크 HP 36/45]
1.공격 2.포션(2개) 3.도망 >
```

`>` 뒤의 `용사`, `1`은 플레이어가 키보드로 입력한 글자입니다. 화면은 마을 메뉴와 전투 화면 두 가지이고, 프로그램 전체 흐름은 다음과 같습니다.

```text
          프로그램 시작
                |
                v
     save.txt 불러오기 ---- 실패 ----> 이름 입력, 새 캐릭터 만들기
                | 성공                           |
                v                                |
   +------> 마을 메뉴 <--------------------------+
   |            |
   |   1.사냥 --+--> 몬스터 등장 → 전투 → 이기면 보상과 레벨 업
   |   2.상태 --+--> 플레이어 상태 출력
   |   3.여관 --+--> 골드를 내고 HP 회복
   |   4.저장 --+--> save.txt에 상태 쓰기
   |   5.종료 --+--> 프로그램 끝
   |            |
   +------------+   (5.종료를 고르거나 전투에서 지기 전까지 반복)
```

게임 규칙은 숫자까지 미리 정해 둡니다. 규칙이 정해져 있어야 코드로 옮길 수 있습니다.

| 규칙 | 내용 |
|---|---|
| 피해량 | 공격하는 쪽의 공격력 - 맞는 쪽의 방어력. 1보다 작으면 1. 여기에 0, 1, 2 중 하나를 무작위로 더함 |
| 치명타 | 공격할 때 10% 확률로 피해량 2배 |
| HP | 0 아래로 내려가지 않음. 0이 되면 쓰러짐 |
| 포션 | HP 15 회복, 최대 HP를 넘지 않음. 처음에 2개 |
| 도망 | 50% 확률로 성공. 실패하면 몬스터가 공격 |
| 보상 | 몬스터마다 정해진 경험치와 골드 |
| 레벨 업 | 경험치가 (레벨 × 10) 이상이 되면 레벨 +1, 최대 HP +5, 공격 +2, 방어 +1, HP 모두 회복 |
| 여관 | 10골드를 내면 HP 모두 회복 |
| 시작 능력치 | HP 40, 공격 10, 방어 3 |

몬스터는 세 종류입니다.

| 몬스터 | HP | 공격 | 방어 | 경험치 | 골드 |
|---|---|---|---|---|---|
| 슬라임 | 20 | 5 | 1 | 5 | 10 |
| 고블린 | 30 | 7 | 2 | 8 | 15 |
| 오크 | 45 | 10 | 3 | 15 | 25 |

다음은 규칙을 코드로 옮기는 설계입니다. **값**은 구조체 멤버가 되고, **행동**은 함수가 됩니다.

| 게임 속 대상 | 코드 | 담는 값 |
|---|---|---|
| 싸우는 존재 공통 | 구조체 `Character` | 이름, HP, 최대 HP, 공격, 방어 |
| 플레이어 | 구조체 `Player` | `Character` 하나 + 레벨, 경험치, 골드, 포션 수 |
| 몬스터 | 구조체 `Monster` | `Character` 하나 + 주는 경험치, 주는 골드 |
| 전투 결과 | 열거형 `BattleResult` | 승리, 패배, 도망 |

| 행동 | 함수 |
|---|---|
| 상태 출력 | `print_character`, `print_player` |
| 공격 | `attack` |
| 포션 마시기 | `use_potion` |
| 전투 한 번 | `battle` |
| 몬스터 등장 | `spawn_monster` |
| 보상과 레벨 업 | `gain_reward` |
| 여관 | `rest_at_inn` |
| 저장, 불러오기 | `save_game`, `load_game` |

만드는 순서는 일곱 단계입니다. 단계마다 빌드하고 실행할 수 있는 완전한 프로그램이 되므로, 한 단계를 끝낼 때마다 결과를 확인하고 다음 단계로 넘어갑니다.

| 단계 | 만드는 것 | 주로 쓰는 문법 |
|---|---|---|
| 1단계 | 구조체 설계와 상태 출력 | 구조체, 중첩 구조체, `typedef` (Chapter 21, 22) |
| 2단계 | 공격 함수 | 구조체 포인터, `->`, `const` 매개변수 (Chapter 14, 21) |
| 3단계 | 턴제 전투 루프 | `while`, `continue`, `enum` (Chapter 07, 08, 22) |
| 4단계 | 전투에 난수 넣기 | `rand`, `srand`, `time` (28-6 \~ 28-9) |
| 5단계 | 마을 메뉴와 성장 | 함수, 반복문 |
| 6단계 | 저장과 불러오기 | `fopen`, `fprintf`, `fscanf` (Chapter 24) |
| 7단계 | 파일 나누기 | 헤더 파일, include guard, `static` (Chapter 27) |

### 28-2 프로젝트 준비

게임을 담을 새 프로젝트를 만듭니다. 만드는 방법은 Chapter 02와 같습니다.

1. Visual Studio 메뉴 「파일(F) → 새로 만들기(N) → 프로젝트(P)」를 누릅니다.
2. 「빈 프로젝트」를 고르고 「다음(N)」을 누릅니다.
3. 프로젝트 이름 칸에 `TextRPG`를 적고, 위치를 정한 뒤 「만들기(C)」를 누릅니다.
4. 솔루션 탐색기에서 「소스 파일」을 마우스 오른쪽 버튼으로 클릭하고 「추가(D) → 새 항목(W)...」을 누릅니다.
5. 「C++ 파일(.cpp)」을 고르고, 이름 칸을 `main.c`로 바꾼 뒤 「추가(A)」를 누릅니다.

1단계부터 6단계까지는 `main.c` 파일 하나에서 진행합니다. 각 단계의 코드는 앞 단계의 코드에 새 부분을 더한 **전체 코드**입니다. 단계마다 `main.c`의 내용을 모두 지우고 그 단계의 코드를 붙여 넣은 뒤 `Ctrl + F5`로 실행합니다. 직접 타이핑할 때는 앞 단계 코드에서 바뀐 부분만 고쳐도 되며, 바뀐 부분은 단계마다 코드 바로 위에 적혀 있습니다.

### 28-3 1단계: 캐릭터 자료 설계

플레이어와 몬스터는 모두 이름, HP, 최대 HP, 공격, 방어를 가집니다. 이 다섯 가지를 `Character` 구조체 하나로 묶습니다.

플레이어에게만 있는 값(레벨, 경험치, 골드, 포션 수)과 몬스터에게만 있는 값(쓰러뜨리면 주는 경험치와 골드)도 있습니다. 그래서 `Player`와 `Monster`를 따로 만들되, 두 구조체 모두 첫 멤버로 `Character`를 넣습니다. 구조체 안에 구조체를 넣는 **중첩 구조체**(Chapter 22)입니다. 이렇게 하면 `Character`를 다루는 함수 하나를 플레이어에게도, 몬스터에게도 쓸 수 있습니다.

```c
#include <stdio.h>

#define NAME_LEN 20

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

int main(void)
{
    Player hero = { { "용사", 40, 40, 10, 3 }, 1, 0, 0, 2 };
    Monster slime = { { "슬라임", 20, 20, 5, 1 }, 5, 10 };

    print_player(&hero);
    print_character(&slime.ch);
    printf("이기면 경험치 %d, 골드 %d\n", slime.exp, slime.gold);
    return 0;
}
```

**실행 결과**

```text
Lv.1 용사  HP 40/40  공격 10  방어 3
경험치 0/10  골드 0  포션 2개
슬라임  HP 20/20  공격 5  방어 1
이기면 경험치 5, 골드 10
```

첫 두 줄은 `print_player`가, 셋째 줄은 `print_character`가 출력했습니다. `print_player` 안에서도 `print_character`를 불렀기 때문에 첫 줄과 셋째 줄의 모양이 같습니다. 경험치 옆의 `10`은 다음 레벨에 필요한 경험치로, 규칙대로 `레벨 × 10`을 계산한 값입니다.

**코드 해석**

- `#define NAME_LEN 20`은 이름 배열의 크기를 이름 붙은 상수로 둔 것입니다(Chapter 26). 크기를 바꿀 때 이 줄만 고치면 됩니다.
- `hero`를 초기화하는 `{ { "용사", 40, 40, 10, 3 }, 1, 0, 0, 2 }`에서 안쪽 중괄호가 `ch` 멤버(`Character`)이고, 그 뒤의 네 값이 `level`, `exp`, `gold`, `potion`입니다. 멤버를 선언한 순서대로 값이 들어갑니다.
- 두 출력 함수는 구조체 전체를 복사하지 않도록 **주소**를 받고, 값을 바꾸지 않으므로 `const`를 붙였습니다.
- `print_player` 안의 `&p->ch`는 `&(p->ch)`와 같습니다. `->`가 `&`보다 먼저 계산되므로, "p가 가리키는 플레이어의 `ch` 멤버"의 주소가 됩니다. 이 주소는 `const Character *` 자리에 그대로 넘길 수 있습니다.

`hero` 한 변수가 메모리에서 어떤 모양인지 그리면 다음과 같습니다.

```text
hero (Player)
+-----------------------------------------------------+
| ch (Character)                                      |
| +--------+------+--------+------+------+            |
| | name   | hp   | max_hp | atk  | def  |            |
| | "용사" | 40   | 40     | 10   | 3    |            |
| +--------+------+--------+------+------+            |
+-----------------------------------------------------+
| level 1 | exp 0 | gold 0 | potion 2 |
+-----------------------------------------------------+
```

멤버에 접근하는 방법은 변수로 쓸 때와 포인터로 쓸 때가 다릅니다.

| 쓰는 곳 | HP 읽기 | 레벨 읽기 | `Character` 부분의 주소 |
|---|---|---|---|
| 변수 `hero` | `hero.ch.hp` | `hero.level` | `&hero.ch` |
| 포인터 `p` (`p = &hero`) | `p->ch.hp` | `p->level` | `&p->ch` |

`p->ch.hp`는 "p가 가리키는 구조체의 `ch` 멤버, 그 안의 `hp` 멤버"입니다. 포인터에서 한 번 들어갈 때만 `->`를 쓰고, 그 안의 구조체로 더 들어갈 때는 `.`을 씁니다.

### 28-4 2단계: 공격 함수

공격 규칙은 "공격하는 쪽의 공격력 - 맞는 쪽의 방어력"만큼 맞는 쪽의 HP를 깎는 것입니다. 두 가지 예외를 함께 처리합니다.

- 방어력이 공격력보다 크거나 같으면 계산 결과가 0 이하가 됩니다. 이때도 최소 1은 들어가게 합니다.
- HP가 피해량보다 적으면 음수가 됩니다. HP는 0 아래로 내려가지 않게 0으로 맞춥니다.

공격 함수는 맞는 쪽의 HP를 **바꿔야** 합니다. 구조체를 그냥 넘기면 어떻게 되는지 먼저 확인합니다.

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

void attack_copy(Character attacker, Character target)
{
    target.hp = target.hp - (attacker.atk - target.def);
    printf("함수 안: %s HP %d\n", target.name, target.hp);
}

int main(void)
{
    Character hero = { "용사", 40, 40, 10, 3 };
    Character slime = { "슬라임", 20, 20, 5, 1 };

    attack_copy(hero, slime);
    printf("main: %s HP %d\n", slime.name, slime.hp);
    return 0;
}
```

**실행 결과**

```text
함수 안: 슬라임 HP 11
main: 슬라임 HP 20
```

함수 안에서는 HP가 `20 - (10 - 1)` = 11이 되었지만, `main`의 `slime`은 20 그대로입니다. 구조체도 `int`처럼 **값에 의한 전달**(Chapter 10)이 일어나서, `target`은 `slime`의 복사본이기 때문입니다. 함수가 원래 변수를 바꾸려면 주소를 넘겨야 합니다(Chapter 14).

```text
attack_copy(hero, slime)              attack(&hero.ch, &slime.ch)

main의 slime    target(복사본)         main의 slime.ch     target(포인터)
+---------+    +---------+            +---------+         +----------+
| hp 20   | -> | hp 11   |            | hp 11   | <------ | 주소     |
+---------+    +---------+            +---------+         +----------+
원본은 그대로   함수가 끝나면 사라짐     포인터로 원본을 직접 바꿈
```

주소를 받는 `attack`을 1단계 코드에 더합니다. 새로 들어온 것은 `attack` 함수와 `main`의 내용입니다.

```c
#include <stdio.h>

#define NAME_LEN 20

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

int attack(const Character *attacker, Character *target)
{
    int damage = attacker->atk - target->def;

    if (damage < 1)
    {
        damage = 1;
    }
    target->hp = target->hp - damage;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s의 공격! %s에게 %d 피해\n", attacker->name, target->name, damage);
    return damage;
}

int main(void)
{
    Player hero = { { "용사", 40, 40, 10, 3 }, 1, 0, 0, 2 };
    Monster slime = { { "슬라임", 20, 20, 5, 1 }, 5, 10 };
    Monster rat = { { "쥐", 8, 8, 2, 0 }, 1, 1 };

    attack(&hero.ch, &slime.ch);
    print_character(&slime.ch);

    attack(&slime.ch, &hero.ch);
    attack(&rat.ch, &hero.ch);
    print_character(&hero.ch);

    attack(&hero.ch, &slime.ch);
    attack(&hero.ch, &slime.ch);
    print_character(&slime.ch);
    return 0;
}
```

**실행 결과**

```text
용사의 공격! 슬라임에게 9 피해
슬라임  HP 11/20  공격 5  방어 1
슬라임의 공격! 용사에게 2 피해
쥐의 공격! 용사에게 1 피해
용사  HP 37/40  공격 10  방어 3
용사의 공격! 슬라임에게 9 피해
용사의 공격! 슬라임에게 9 피해
슬라임  HP 0/20  공격 5  방어 1
```

공격마다 계산이 어떻게 되었는지 표로 정리하면 다음과 같습니다.

| 공격 | 공격력 - 방어력 | 피해량 | 맞은 쪽 HP |
|---|---|---|---|
| 용사 → 슬라임 | 10 - 1 = 9 | 9 | 20 → 11 |
| 슬라임 → 용사 | 5 - 3 = 2 | 2 | 40 → 38 |
| 쥐 → 용사 | 2 - 3 = -1 | 1보다 작아서 1 | 38 → 37 |
| 용사 → 슬라임 | 10 - 1 = 9 | 9 | 11 → 2 |
| 용사 → 슬라임 | 10 - 1 = 9 | 9 | 2 → -7, 0보다 작아서 0 |

**코드 해석**

- 맞는 쪽 `target`은 HP가 바뀌므로 `Character *`로 받고, 공격하는 쪽 `attacker`는 바뀌지 않으므로 `const Character *`로 받습니다. 함수 머리만 보고도 어느 쪽이 바뀌는지 알 수 있습니다.
- `main`에서는 `&hero.ch`, `&slime.ch`처럼 `Character` 부분의 주소를 넘깁니다. 플레이어든 몬스터든 `Character`를 품고 있으므로 같은 `attack` 하나로 서로 공격할 수 있습니다.
- `attack`은 피해량을 출력한 뒤 그 값을 돌려줍니다. 지금은 돌려받은 값을 쓰지 않지만, 나중에 "준 피해만큼 HP 회복" 같은 기능을 만들 때 씁니다.
- 마지막 공격의 피해량은 9로 출력됩니다. HP를 0으로 맞추는 것은 HP 쪽의 처리이고, 피해량 계산은 바꾸지 않았기 때문입니다.

### 28-5 3단계: 턴제 전투 루프

**턴**은 플레이어와 몬스터가 한 번씩 행동하는 단위입니다. 전투는 다음 순서를 한쪽이 쓰러질 때까지 되풀이합니다.

```text
       +-----------------------------------------+
       |                                         |
       v                                         |
  ① 두 캐릭터의 HP와 메뉴 출력                     |
       |                                         |
       v                                         |
  ② 메뉴 번호 입력                                |
       |                                         |
       +-- 1.공격 --> 몬스터 HP 0? -- 예 --> 승리로 끝
       |                  | 아니오                |
       +-- 2.포션 --> 포션 없음? ---- 예 ---------+ (턴을 쓰지 않음)
       |                  | 아니오                |
       +-- 3.도망 -----------------------------> 도망으로 끝
       |                                         |
       +-- 그 밖의 번호 --> 안내 출력 -------------+ (턴을 쓰지 않음)
       |                                         |
       v                                         |
  ③ 몬스터의 공격 --> 플레이어 HP 0? -- 예 --> 패배로 끝
       | 아니오                                  |
       +-----------------------------------------+
```

전투가 끝나는 방법은 승리, 패배, 도망 세 가지입니다. 전투 함수가 결과를 돌려줄 때 0, 1, 2 같은 숫자 대신 이름을 쓰도록 열거형(Chapter 22)을 만듭니다.

```c
typedef enum
{
    RESULT_WIN,
    RESULT_LOSE,
    RESULT_RUN
} BattleResult;
```

`RESULT_WIN`은 0, `RESULT_LOSE`는 1, `RESULT_RUN`은 2입니다. 구조체처럼 `typedef`로 이름을 붙였으므로 `BattleResult result;`처럼 자료형 이름으로 씁니다. `if (result == 0)`보다 `if (result == RESULT_WIN)`이 무슨 뜻인지 바로 읽힙니다.

포션 함수 `use_potion`은 포션을 마셨으면 1, 포션이 없어서 못 마셨으면 0을 돌려줍니다. 포션이 없는데 몬스터만 공격하면 억울하므로, 0을 돌려받으면 몬스터의 공격을 건너뛰고 다시 메뉴를 보여 줍니다.

2단계 코드에 `POTION_HEAL`, `BattleResult`, `use_potion`, `battle`을 더하고 `main`을 바꿉니다. `scanf`를 쓰므로 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 들어갑니다(Chapter 06).

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define NAME_LEN 20
#define POTION_HEAL 15

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

typedef enum
{
    RESULT_WIN,
    RESULT_LOSE,
    RESULT_RUN
} BattleResult;

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

int attack(const Character *attacker, Character *target)
{
    int damage = attacker->atk - target->def;

    if (damage < 1)
    {
        damage = 1;
    }
    target->hp = target->hp - damage;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s의 공격! %s에게 %d 피해\n", attacker->name, target->name, damage);
    return damage;
}

int use_potion(Player *p)
{
    if (p->potion == 0)
    {
        printf("포션이 없습니다.\n");
        return 0;
    }
    p->potion--;
    p->ch.hp = p->ch.hp + POTION_HEAL;
    if (p->ch.hp > p->ch.max_hp)
    {
        p->ch.hp = p->ch.max_hp;
    }
    printf("포션을 마셨다. HP %d/%d\n", p->ch.hp, p->ch.max_hp);
    return 1;
}

BattleResult battle(Player *p, Monster *m)
{
    int menu;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 > ", p->potion);
        scanf("%d", &menu);

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else if (menu == 2)
        {
            if (!use_potion(p))
            {
                continue;
            }
        }
        else if (menu == 3)
        {
            printf("무사히 도망쳤다!\n");
            return RESULT_RUN;
        }
        else
        {
            printf("1~3 중에서 고르세요.\n");
            continue;
        }

        attack(&m->ch, &p->ch);
        if (p->ch.hp == 0)
        {
            printf("%s은(는) 쓰러졌다...\n", p->ch.name);
            return RESULT_LOSE;
        }
    }
}

int main(void)
{
    Player hero = { { "용사", 40, 40, 10, 3 }, 1, 0, 0, 2 };
    Monster goblin = { { "고블린", 30, 30, 7, 2 }, 8, 15 };
    BattleResult result;

    result = battle(&hero, &goblin);

    switch (result)
    {
    case RESULT_WIN:
        printf("\n승리!\n");
        break;
    case RESULT_LOSE:
        printf("\n패배...\n");
        break;
    case RESULT_RUN:
        printf("\n도망\n");
        break;
    }
    return 0;
}
```

**실행 결과** (`1`, `1`, `2`, `1`, `5`, `1`을 차례로 입력한 경우)

```text
고블린이(가) 나타났다!

[용사 HP 40/40] vs [고블린 HP 30/30]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 고블린에게 8 피해
고블린의 공격! 용사에게 4 피해

[용사 HP 36/40] vs [고블린 HP 22/30]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 고블린에게 8 피해
고블린의 공격! 용사에게 4 피해

[용사 HP 32/40] vs [고블린 HP 14/30]
1.공격 2.포션(2개) 3.도망 > 2
포션을 마셨다. HP 40/40
고블린의 공격! 용사에게 4 피해

[용사 HP 36/40] vs [고블린 HP 14/30]
1.공격 2.포션(1개) 3.도망 > 1
용사의 공격! 고블린에게 8 피해
고블린의 공격! 용사에게 4 피해

[용사 HP 32/40] vs [고블린 HP 6/30]
1.공격 2.포션(1개) 3.도망 > 5
1~3 중에서 고르세요.

[용사 HP 32/40] vs [고블린 HP 6/30]
1.공격 2.포션(1개) 3.도망 > 1
용사의 공격! 고블린에게 8 피해
고블린을(를) 쓰러뜨렸다!

승리!
```

용사는 고블린에게 `10 - 2` = 8, 고블린은 용사에게 `7 - 3` = 4의 피해를 줍니다. 턴마다 무슨 일이 있었는지 정리하면 다음과 같습니다.

| 입력 | 플레이어 행동 | 몬스터 공격 | 턴이 끝난 뒤 용사 HP | 고블린 HP |
|---|---|---|---|---|
| 1 | 공격 8 | 4 | 36 | 22 |
| 1 | 공격 8 | 4 | 32 | 14 |
| 2 | 포션: 32 + 15 = 47, 최대 40으로 맞춤 | 4 | 36 | 14 |
| 1 | 공격 8 | 4 | 32 | 6 |
| 5 | 잘못된 번호, `continue` | 없음 | 32 | 6 |
| 1 | 공격 8, 고블린 HP 0 | 없음 | 32 | 0 |

**코드 해석**

- `while (1)`은 끝나지 않는 반복입니다(Chapter 08). 전투가 끝나는 곳마다 `return`으로 결과를 돌려주면서 함수를 빠져나옵니다. `return`은 반복문 안에서도 함수를 바로 끝냅니다.
- 몬스터의 공격은 `if`-`else if` 묶음 **아래**에 한 번만 적었습니다. 공격, 포션, 도망 실패(4단계에서 추가) 모두 그 뒤에 몬스터가 공격하므로 같은 코드를 여러 번 적지 않아도 됩니다.
- 턴을 쓰지 않아야 하는 경우(잘못된 번호, 포션 없음)는 `continue`로 몬스터 공격을 건너뛰고 반복의 처음으로 돌아갑니다.
- 마지막 턴에 고블린의 HP가 0이 되자 `return RESULT_WIN;`으로 함수가 끝났으므로 고블린은 반격하지 못했습니다.
- `!use_potion(p)`는 "포션을 마시지 못했으면"이라는 뜻입니다. `use_potion`이 0을 돌려주면 `!0`은 1(참)입니다.
- `main`은 돌려받은 결과를 `switch`(Chapter 07)로 나누어 출력합니다. 열거형 값은 정수이므로 `case`에 그대로 쓸 수 있습니다.

### 28-6 난수와 rand 함수

지금 전투는 몇 번을 해도 똑같이 흘러갑니다. 용사는 언제나 8, 고블린은 언제나 4의 피해를 줍니다. 게임에는 예측할 수 없는 부분이 있어야 재미있습니다. 주사위처럼 무엇이 나올지 미리 알 수 없는 수를 **난수**라고 합니다.

C 표준 라이브러리의 **`rand`** 함수는 호출할 때마다 0 이상 `RAND_MAX` 이하의 정수 하나를 돌려줍니다. `rand`와 `RAND_MAX`를 쓰려면 `#include <stdlib.h>`를 적습니다. `stdlib.h`는 Chapter 25의 `malloc`, `free`가 들어 있던 그 헤더입니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    printf("%d\n", rand());
    printf("%d\n", rand());
    printf("%d\n", rand());
    printf("RAND_MAX = %d\n", RAND_MAX);
    return 0;
}
```

**실행 결과**

```text
41
18467
6334
RAND_MAX = 32767
```

세 번 호출해서 서로 다른 세 수가 나왔습니다. Visual Studio의 `RAND_MAX`는 32767이므로 `rand()`는 0부터 32767 사이의 값을 돌려줍니다.

그런데 이 프로그램을 다시 실행하면 또 41, 18467, 6334가 나옵니다. 몇 번을 실행해도 같습니다. `rand`가 돌려주는 수는 진짜 무작위가 아니라, **정해진 계산식으로 만든 수**이기 때문입니다. `rand`는 안에 숨겨진 값 하나를 가지고 있고, 호출될 때마다 그 값을 계산식으로 바꾼 뒤 거기서 결과를 꺼냅니다.

```text
시작할 때 숨겨진 값  →  계산식  →  새 숨겨진 값  →  41 꺼냄      (1번째 rand)
                                    →  계산식  →  새 숨겨진 값  →  18467 꺼냄   (2번째 rand)
                                    →  계산식  →  새 숨겨진 값  →  6334 꺼냄    (3번째 rand)
```

시작하는 값이 같으면 계산 결과도 매번 같으므로, 실행할 때마다 똑같은 순서의 수가 나옵니다. 이렇게 계산으로 만들어 무작위처럼 보이게 한 수를 **의사 난수**(가짜 난수)라고 합니다. 이 시작 값을 **시드**(seed, 씨앗)라고 부릅니다. 시드를 바꾸는 방법은 28-8에서 다룹니다.

Visual Studio에서 시드가 1일 때 `rand()`가 차례로 돌려주는 값은 다음과 같습니다. 4단계의 전투 결과를 따라갈 때 이 표를 씁니다.

| 순서 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `rand()` | 41 | 18467 | 6334 | 26500 | 19169 | 15724 | 11478 | 29358 | 26962 | 24464 | 5705 | 28145 |

계산식과 `RAND_MAX`는 컴파일러마다 다를 수 있습니다. 다른 컴파일러에서는 다른 수가 나옵니다.

### 28-7 난수의 범위 정하기

주사위는 1부터 6까지만 나와야 하는데 `rand()`는 0부터 32767까지 나옵니다. 범위를 줄일 때는 나머지 연산자 `%`(Chapter 03)를 씁니다. 어떤 수를 6으로 나눈 나머지는 언제나 0, 1, 2, 3, 4, 5 중 하나입니다. 여기에 1을 더하면 1부터 6까지가 됩니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;

    for (i = 0; i < 10; i++)
    {
        printf("%d ", rand() % 6 + 1);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
6 6 5 5 6 5 1 1 5 3 
```

열 개 모두 1부터 6 사이입니다. 앞의 네 개가 어떻게 나왔는지 계산해 보면 다음과 같습니다.

| `rand()` | `% 6` (나머지) | `+ 1` |
|---|---|---|
| 41 | 41 = 6 × 6 + 5 → 5 | 6 |
| 18467 | 18467 = 6 × 3077 + 5 → 5 | 6 |
| 6334 | 6334 = 6 × 1055 + 4 → 4 | 5 |
| 26500 | 26500 = 6 × 4416 + 4 → 4 | 5 |

같은 방법으로 원하는 범위를 만들 수 있습니다. `min` 이상 `max` 이하의 정수가 필요하면, 그 범위에 들어가는 정수의 개수는 `max - min + 1`개입니다. `rand()`를 그 개수로 나눈 나머지(0부터 개수 - 1까지)에 `min`을 더하면 됩니다.

```text
rand() % (max - min + 1) + min

예) 10 이상 20 이하: 정수 11개
    rand() % 11        → 0, 1, 2, ..., 10
    rand() % 11 + 10   → 10, 11, 12, ..., 20
```

자주 쓰는 계산이므로 함수로 만들어 둡니다.

```c
#include <stdio.h>
#include <stdlib.h>

int random_range(int min, int max)
{
    return rand() % (max - min + 1) + min;
}

int main(void)
{
    int i;

    for (i = 0; i < 5; i++)
    {
        printf("%d\n", random_range(10, 20));
    }
    return 0;
}
```

**실행 결과**

```text
18
19
19
11
17
```

| `rand()` | `% 11` | `+ 10` |
|---|---|---|
| 41 | 8 | 18 |
| 18467 | 9 | 19 |
| 6334 | 9 | 19 |
| 26500 | 1 | 11 |
| 19169 | 7 | 17 |

`random_range(1, 6)`은 주사위, `random_range(0, 2)`는 0, 1, 2 중 하나가 됩니다. 4단계의 피해량 흔들림은 `random_range(0, 2)`를 씁니다.

### 28-8 srand와 time: 실행할 때마다 다른 난수

**`srand`** 함수는 `rand`의 시드를 정합니다. `srand(시드);`를 호출하면 그다음 `rand()`부터는 그 시드에서 시작한 순서로 수가 나옵니다. `srand`도 `stdlib.h`에 들어 있습니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    srand(2);
    printf("%d\n", rand());
    printf("%d\n", rand());
    printf("%d\n", rand());

    srand(1);
    printf("%d\n", rand());
    printf("%d\n", rand());
    printf("%d\n", rand());
    return 0;
}
```

**실행 결과**

```text
45
29216
24198
41
18467
6334
```

시드를 2로 정하자 처음 보는 수가 나왔습니다. 그다음 `srand(1)`로 시드를 1로 되돌리자 28-6과 똑같은 41, 18467, 6334가 다시 나왔습니다. 여기서 두 가지를 알 수 있습니다.

- 시드가 같으면 나오는 순서도 같습니다.
- `srand`를 한 번도 부르지 않으면 시드 1로 시작한 것과 같습니다. 그래서 28-6의 프로그램은 실행할 때마다 41부터 나왔습니다.

실행할 때마다 다른 난수가 나오게 하려면 실행할 때마다 다른 시드를 넣으면 됩니다. 실행할 때마다 달라지는 값으로 가장 흔히 쓰는 것이 **현재 시각**입니다.

**`time`** 함수는 1970년 1월 1일 0시(세계 표준시)부터 지금까지 흐른 **초**를 돌려줍니다. 1초가 지날 때마다 1씩 커지므로, 프로그램을 언제 실행했는지에 따라 값이 달라집니다. `time`을 쓰려면 `#include <time.h>`를 적습니다.

```c
#include <stdio.h>
#include <time.h>

int main(void)
{
    time_t now = time(NULL);

    printf("%lld\n", (long long)now);
    printf("%zu\n", sizeof(time_t));
    return 0;
}
```

**실행 결과** (한 예)

```text
1796108815
8
```

첫 줄은 실행한 순간의 초입니다. 몇 초 뒤에 다시 실행하면 그만큼 커진 값이 나옵니다.

- **`time_t`**는 `time.h`가 정해 둔 시간용 정수 자료형입니다. 둘째 줄처럼 Visual Studio에서는 8바이트이고, `long long`과 같은 크기입니다. 그래서 `(long long)`으로 바꾼 뒤 `%lld`(Chapter 04)로 출력했습니다.
- `time`의 인자에는 결과를 담을 `time_t` 변수의 주소를 넘길 수도 있습니다. 그럴 필요가 없을 때는 "주소 없음"을 뜻하는 `NULL`(Chapter 12)을 넘기고 돌려주는 값만 씁니다.

이제 현재 시각을 시드로 넣습니다.

```c
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(void)
{
    int i;

    srand((unsigned int)time(NULL));
    for (i = 0; i < 5; i++)
    {
        printf("%d ", rand() % 6 + 1);
    }
    printf("\n");
    return 0;
}
```

**실행 결과** (한 예: 첫 번째 실행과 두 번째 실행)

```text
2 5 1 6 3 
```

```text
4 4 2 1 6 
```

실행할 때마다 시각이 다르므로 시드가 달라지고, 주사위 값도 매번 달라집니다.

`srand`의 매개변수는 `unsigned int`(4바이트)이고 `time`이 돌려주는 `time_t`는 8바이트입니다. `srand(time(NULL));`로 적어도 실행은 되지만, Visual Studio가 경고 C4244("`time_t`에서 `unsigned int`로 변환하면서 데이터가 손실될 수 있습니다")를 보여 줍니다. 시드로는 아래쪽 4바이트만 써도 충분하므로 `(unsigned int)`로 형 변환해 "일부러 바꾼다"고 적어 주면 경고가 사라집니다.

`srand`는 프로그램을 시작할 때 **한 번만** 호출합니다. 난수가 필요할 때마다 `srand`를 부르면 오히려 같은 수가 반복됩니다.

```c
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(void)
{
    int i;

    for (i = 0; i < 5; i++)
    {
        srand((unsigned int)time(NULL));
        printf("%d ", rand() % 6 + 1);
    }
    printf("\n");
    return 0;
}
```

**실행 결과** (한 예)

```text
3 3 3 3 3 
```

반복문은 1초도 걸리지 않고 끝나므로 다섯 번 모두 `time(NULL)`이 같은 값을 돌려줍니다. 같은 시드로 다시 시작한 뒤 첫 번째 `rand()`를 꺼내니 다섯 번 모두 같은 수가 나왔습니다.

```text
잘못된 방법                          올바른 방법
반복 1: srand(같은 시각) → 3         srand(시각)  (한 번)
반복 2: srand(같은 시각) → 3         반복 1: rand → 2
반복 3: srand(같은 시각) → 3         반복 2: rand → 5
...                                  반복 3: rand → 1 ...
```

시드를 고정하는 것도 쓸모가 있습니다. 게임에서 버그가 났는데 난수 때문에 매번 다른 일이 일어나면 같은 상황을 다시 만들기 어렵습니다. 그럴 때는 `srand((unsigned int)time(NULL));`을 잠시 `srand(1);`로 바꿉니다. 그러면 같은 입력을 넣는 한 몇 번을 실행해도 같은 일이 일어납니다. 28-10부터 나오는 게임 실행 결과는 모두 이렇게 `srand(1);`로 바꿔 실행한 것입니다. 같은 입력을 넣으면 Visual Studio에서 똑같은 화면을 볼 수 있습니다.

### 28-9 확률로 일이 일어나게 하기

"10% 확률로 치명타", "50% 확률로 도망 성공"처럼 어떤 일이 정해진 확률로 일어나게 할 때도 `rand`를 씁니다. `rand() % 100`은 0부터 99까지 100가지 값 중 하나입니다. 이 값이 30보다 작은 경우는 0부터 29까지 30가지이므로, `rand() % 100 < 30`은 100번 중 약 30번 참이 됩니다.

```text
rand() % 100 의 값:  0 1 2 ... 29 | 30 31 ... 99
                     <--- 30개 ---> <--- 70개 --->
                     < 30 이 참     < 30 이 거짓
```

확률(퍼센트)을 받아 그 확률로 1, 아니면 0을 돌려주는 함수로 만듭니다.

```c
#include <stdio.h>
#include <stdlib.h>

int chance(int percent)
{
    return rand() % 100 < percent;
}

int main(void)
{
    int i;
    int hit = 0;

    srand(1);
    for (i = 0; i < 10; i++)
    {
        if (chance(30))
        {
            printf("당첨 ");
        }
        else
        {
            printf("꽝 ");
        }
    }
    printf("\n");

    for (i = 0; i < 10000; i++)
    {
        if (chance(30))
        {
            hit++;
        }
    }
    printf("10000번 중 %d번 당첨\n", hit);
    return 0;
}
```

**실행 결과**

```text
꽝 꽝 꽝 당첨 꽝 당첨 꽝 꽝 꽝 꽝 
10000번 중 2969번 당첨
```

처음 열 번의 `rand() % 100` 값은 41, 67, 34, 0, 69, 24, 78, 58, 62, 64입니다. 이 중 30보다 작은 0과 24, 두 번만 당첨입니다. 열 번 정도로는 30%에서 꽤 벗어날 수 있지만, 만 번을 하면 2969번으로 30%에 아주 가까워집니다.

`chance`의 `return rand() % 100 < percent;`는 비교의 결과(참이면 1, 거짓이면 0)를 그대로 돌려줍니다. 그래서 `if (chance(10))`처럼 조건 자리에 바로 쓸 수 있습니다. `chance(100)`은 언제나 1, `chance(0)`은 언제나 0입니다.

### 28-10 4단계: 전투에 난수 넣기

28-1에서 정한 규칙 가운데 난수가 필요한 곳은 네 군데입니다.

| 규칙 | 코드 |
|---|---|
| 어떤 몬스터가 나올지 | `random_range(0, MONSTER_KIND - 1)`로 몬스터 표의 번호 고르기 |
| 피해량에 0, 1, 2 중 하나 더하기 | `damage = damage + random_range(0, 2);` |
| 10% 확률로 치명타 | `if (chance(10))` |
| 50% 확률로 도망 성공 | `if (chance(50))` |

몬스터 세 종류는 `Monster` 배열 하나에 표로 담아 둡니다. 게임 내내 바뀌지 않는 값이므로 `const`를 붙인 전역 배열로 만듭니다. 이름은 바뀌지 않는 표라는 것이 드러나도록 대문자로 짓습니다.

```c
#define MONSTER_KIND 3

const Monster MONSTER_TABLE[MONSTER_KIND] = {
    { { "슬라임", 20, 20, 5, 1 }, 5, 10 },
    { { "고블린", 30, 30, 7, 2 }, 8, 15 },
    { { "오크", 45, 45, 10, 3 }, 15, 25 }
};
```

몬스터를 내보내는 `spawn_monster`는 이 표에서 하나를 골라 **구조체 값으로** 돌려줍니다(Chapter 22). 구조체를 돌려주면 통째로 복사되므로, 전투에서 몬스터의 HP가 깎여도 표의 원본은 그대로입니다. 다음 사냥에서는 다시 HP가 가득한 몬스터가 나옵니다.

```text
MONSTER_TABLE (원본, const)            enemy (복사본)
+---+--------------------+             +--------------------+
| 0 | 슬라임 HP 20 ...   |             |                    |
| 1 | 고블린 HP 30 ...   |             |                    |
| 2 | 오크   HP 45 ...   | --- 복사 -> | 오크   HP 45 ...   |  전투에서 깎이는 것은 이쪽
+---+--------------------+             +--------------------+
```

3단계 코드에서 바뀐 곳은 다음과 같습니다.

- `#include <stdlib.h>`, `#include <time.h>`, `MONSTER_KIND`, `MONSTER_TABLE`, `random_range`, `chance`, `spawn_monster`가 새로 들어왔습니다.
- `attack`은 피해량에 난수를 더하고 치명타를 판정합니다. 치명타일 때 `치명타!`를 끼워 넣어야 하므로 출력을 두 번에 나누었습니다.
- `battle`의 도망은 `chance(50)`일 때만 성공합니다. 실패하면 `if`-`else if` 묶음 아래의 몬스터 공격으로 넘어갑니다.
- `main`은 맨 처음에 `srand`를 한 번 부르고, 정해진 고블린 대신 `spawn_monster()`가 고른 몬스터와 싸웁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NAME_LEN 20
#define POTION_HEAL 15
#define MONSTER_KIND 3

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

typedef enum
{
    RESULT_WIN,
    RESULT_LOSE,
    RESULT_RUN
} BattleResult;

const Monster MONSTER_TABLE[MONSTER_KIND] = {
    { { "슬라임", 20, 20, 5, 1 }, 5, 10 },
    { { "고블린", 30, 30, 7, 2 }, 8, 15 },
    { { "오크", 45, 45, 10, 3 }, 15, 25 }
};

int random_range(int min, int max)
{
    return rand() % (max - min + 1) + min;
}

int chance(int percent)
{
    return rand() % 100 < percent;
}

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

int attack(const Character *attacker, Character *target)
{
    int damage = attacker->atk - target->def;

    if (damage < 1)
    {
        damage = 1;
    }
    damage = damage + random_range(0, 2);

    printf("%s의 공격! ", attacker->name);
    if (chance(10))
    {
        damage = damage * 2;
        printf("치명타! ");
    }

    target->hp = target->hp - damage;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s에게 %d 피해\n", target->name, damage);
    return damage;
}

int use_potion(Player *p)
{
    if (p->potion == 0)
    {
        printf("포션이 없습니다.\n");
        return 0;
    }
    p->potion--;
    p->ch.hp = p->ch.hp + POTION_HEAL;
    if (p->ch.hp > p->ch.max_hp)
    {
        p->ch.hp = p->ch.max_hp;
    }
    printf("포션을 마셨다. HP %d/%d\n", p->ch.hp, p->ch.max_hp);
    return 1;
}

Monster spawn_monster(void)
{
    return MONSTER_TABLE[random_range(0, MONSTER_KIND - 1)];
}

BattleResult battle(Player *p, Monster *m)
{
    int menu;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 > ", p->potion);
        scanf("%d", &menu);

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else if (menu == 2)
        {
            if (!use_potion(p))
            {
                continue;
            }
        }
        else if (menu == 3)
        {
            if (chance(50))
            {
                printf("무사히 도망쳤다!\n");
                return RESULT_RUN;
            }
            printf("도망치지 못했다!\n");
        }
        else
        {
            printf("1~3 중에서 고르세요.\n");
            continue;
        }

        attack(&m->ch, &p->ch);
        if (p->ch.hp == 0)
        {
            printf("%s은(는) 쓰러졌다...\n", p->ch.name);
            return RESULT_LOSE;
        }
    }
}

int main(void)
{
    Player hero = { { "용사", 40, 40, 10, 3 }, 1, 0, 0, 2 };
    Monster enemy;
    BattleResult result;

    srand((unsigned int)time(NULL));
    enemy = spawn_monster();
    result = battle(&hero, &enemy);

    switch (result)
    {
    case RESULT_WIN:
        printf("\n승리!\n");
        break;
    case RESULT_LOSE:
        printf("\n패배...\n");
        break;
    case RESULT_RUN:
        printf("\n도망\n");
        break;
    }
    return 0;
}
```

이제 실행할 때마다 다른 몬스터가 나오고 피해량도 달라집니다. 아래 두 결과는 28-8에서 설명한 대로 `srand(1);`로 바꿔 실행한 것입니다.

**실행 결과 1** (`1`, `1`, `1`, `2`, `1`, `1`을 차례로 입력한 경우)

```text
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크의 공격! 용사에게 8 피해

[용사 HP 32/40] vs [오크 HP 36/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 8 피해
오크의 공격! 용사에게 7 피해

[용사 HP 25/40] vs [오크 HP 28/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 치명타! 오크에게 18 피해
오크의 공격! 용사에게 9 피해

[용사 HP 16/40] vs [오크 HP 10/45]
1.공격 2.포션(2개) 3.도망 > 2
포션을 마셨다. HP 31/40
오크의 공격! 용사에게 7 피해

[용사 HP 24/40] vs [오크 HP 10/45]
1.공격 2.포션(1개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크의 공격! 용사에게 9 피해

[용사 HP 15/40] vs [오크 HP 1/45]
1.공격 2.포션(1개) 3.도망 > 1
용사의 공격! 오크에게 7 피해
오크을(를) 쓰러뜨렸다!

승리!
```

셋째 턴 용사의 치명타까지 `rand()`가 어디에 쓰였는지 28-6의 표와 맞춰 보면 다음과 같습니다. 용사와 오크 모두 기본 피해량은 `10 - 3` = 7입니다.

| 순서 | `rand()` | 쓰인 곳 | 계산 | 결과 |
|---|---|---|---|---|
| 1 | 41 | `spawn_monster` | 41 % 3 = 2 | 2번 몬스터, 오크 |
| 2 | 18467 | 용사 공격의 흔들림 | 18467 % 3 = 2 | 7 + 2 = 9 |
| 3 | 6334 | 용사 공격의 치명타 | 6334 % 100 = 34 | 10보다 크므로 치명타 아님 |
| 4 | 26500 | 오크 공격의 흔들림 | 26500 % 3 = 1 | 7 + 1 = 8 |
| 5 | 19169 | 오크 공격의 치명타 | 19169 % 100 = 69 | 치명타 아님 |
| 6 | 15724 | 용사 공격의 흔들림 | 15724 % 3 = 1 | 7 + 1 = 8 |
| 7 | 11478 | 용사 공격의 치명타 | 11478 % 100 = 78 | 치명타 아님 |
| 8 | 29358 | 오크 공격의 흔들림 | 29358 % 3 = 0 | 7 + 0 = 7 |
| 9 | 26962 | 오크 공격의 치명타 | 26962 % 100 = 62 | 치명타 아님 |
| 10 | 24464 | 용사 공격의 흔들림 | 24464 % 3 = 2 | 7 + 2 = 9 |
| 11 | 5705 | 용사 공격의 치명타 | 5705 % 100 = 5 | 10보다 작으므로 치명타, 9 × 2 = 18 |

공격 한 번에 `rand()`를 두 번(흔들림, 치명타) 쓰고, 포션을 마실 때는 한 번도 쓰지 않습니다. 입력이 같으면 `rand()`가 쓰이는 순서도 같으므로, 시드를 고정하면 언제나 같은 전투가 됩니다.

**실행 결과 2** (`3`을 네 번 입력한 경우)

```text
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 3
도망치지 못했다!
오크의 공격! 치명타! 용사에게 16 피해

[용사 HP 24/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 3
도망치지 못했다!
오크의 공격! 용사에게 8 피해

[용사 HP 16/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 3
도망치지 못했다!
오크의 공격! 용사에게 8 피해

[용사 HP 8/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 3
무사히 도망쳤다!

도망
```

도망은 `chance(50)`이므로 `rand() % 100`이 50보다 작아야 성공합니다. 첫 시도의 값은 18467 % 100 = 67이라서 실패했고, 네 번째 시도의 값은 5705 % 100 = 5라서 성공했습니다. 도망에 실패한 턴에는 `if`-`else if` 묶음 아래로 내려가 오크가 공격합니다.

**코드 해석**

- `random_range(0, MONSTER_KIND - 1)`은 0부터 2까지이므로 배열 `MONSTER_TABLE`의 칸 번호로 바로 쓸 수 있습니다. 몬스터를 하나 더 넣을 때는 표에 한 줄을 더하고 `MONSTER_KIND`를 4로 바꾸면, `spawn_monster`는 고치지 않아도 됩니다.
- `enemy = spawn_monster();`는 구조체를 대입하므로 이름 배열까지 모든 멤버가 복사됩니다.
- `srand`는 `main`의 맨 처음에서 한 번만 부릅니다. `attack`이나 `battle` 안에서 부르면 28-8에서 본 것처럼 같은 수가 되풀이됩니다.

### 28-11 5단계: 마을과 성장

전투 하나만으로는 게임이 금방 끝납니다. 이제 전투를 여러 번 하면서 강해지는 구조를 만듭니다. 새로 필요한 것은 세 가지입니다.

| 기능 | 함수 | 하는 일 |
|---|---|---|
| 새 캐릭터 | `init_player` | 이름을 입력받고 시작 능력치를 넣음 |
| 보상과 레벨 업 | `gain_reward` | 경험치와 골드를 더하고, 경험치가 차면 레벨 업 |
| 여관 | `rest_at_inn` | 10골드를 내고 HP를 최대로 |

`gain_reward`의 레벨 업 부분은 `if`가 아니라 `while`입니다. 경험치를 한꺼번에 많이 얻으면 레벨이 두 번 이상 오를 수도 있기 때문입니다. Lv.1에서 경험치 35를 한 번에 얻었다고 하면 다음과 같이 진행됩니다.

| 반복 | 조건 (`exp >= level * 10`) | 처리 | 결과 |
|---|---|---|---|
| 1번째 | 35 >= 10 참 | 35 - 10 = 25, 레벨 2 | Lv.2, 경험치 25 |
| 2번째 | 25 >= 20 참 | 25 - 20 = 5, 레벨 3 | Lv.3, 경험치 5 |
| 3번째 | 5 >= 30 거짓 | 반복 끝 | Lv.3, 경험치 5 |

`if`로 적으면 1번째 처리만 하고 Lv.2, 경험치 25에서 멈춥니다. 다음 레벨에 필요한 20을 넘겼는데도 레벨이 오르지 않는 버그가 됩니다.

`main`은 마을 메뉴를 보여 주는 반복문이 됩니다. 메뉴가 숫자이므로 `switch`가 어울려 보이지만, 여기서는 `if`-`else if`를 씁니다. 종료 메뉴에서 `while`을 빠져나가려고 `break`를 쓰는데, `switch` 안의 `break`는 `switch`만 빠져나가고 `while`은 계속 돌기 때문입니다.

```text
while (1)
{
    switch (menu)
    {
    case 4:
        break;    <- switch만 빠져나감. while은 계속 반복
    }
}

while (1)
{
    if (menu == 4)
    {
        break;    <- while을 빠져나감
    }
}
```

4단계 코드에 `INN_PRICE`, `init_player`, `gain_reward`, `rest_at_inn`을 더하고 `main`을 마을 반복문으로 바꿉니다. 이제 `hero`는 초기화 목록 대신 `init_player`가 채웁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NAME_LEN 20
#define POTION_HEAL 15
#define INN_PRICE 10
#define MONSTER_KIND 3

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

typedef enum
{
    RESULT_WIN,
    RESULT_LOSE,
    RESULT_RUN
} BattleResult;

const Monster MONSTER_TABLE[MONSTER_KIND] = {
    { { "슬라임", 20, 20, 5, 1 }, 5, 10 },
    { { "고블린", 30, 30, 7, 2 }, 8, 15 },
    { { "오크", 45, 45, 10, 3 }, 15, 25 }
};

int random_range(int min, int max)
{
    return rand() % (max - min + 1) + min;
}

int chance(int percent)
{
    return rand() % 100 < percent;
}

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

void init_player(Player *p)
{
    printf("용사의 이름을 입력하세요 > ");
    scanf("%19s", p->ch.name);
    p->ch.hp = 40;
    p->ch.max_hp = 40;
    p->ch.atk = 10;
    p->ch.def = 3;
    p->level = 1;
    p->exp = 0;
    p->gold = 0;
    p->potion = 2;
}

int attack(const Character *attacker, Character *target)
{
    int damage = attacker->atk - target->def;

    if (damage < 1)
    {
        damage = 1;
    }
    damage = damage + random_range(0, 2);

    printf("%s의 공격! ", attacker->name);
    if (chance(10))
    {
        damage = damage * 2;
        printf("치명타! ");
    }

    target->hp = target->hp - damage;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s에게 %d 피해\n", target->name, damage);
    return damage;
}

int use_potion(Player *p)
{
    if (p->potion == 0)
    {
        printf("포션이 없습니다.\n");
        return 0;
    }
    p->potion--;
    p->ch.hp = p->ch.hp + POTION_HEAL;
    if (p->ch.hp > p->ch.max_hp)
    {
        p->ch.hp = p->ch.max_hp;
    }
    printf("포션을 마셨다. HP %d/%d\n", p->ch.hp, p->ch.max_hp);
    return 1;
}

Monster spawn_monster(void)
{
    return MONSTER_TABLE[random_range(0, MONSTER_KIND - 1)];
}

BattleResult battle(Player *p, Monster *m)
{
    int menu;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 > ", p->potion);
        scanf("%d", &menu);

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else if (menu == 2)
        {
            if (!use_potion(p))
            {
                continue;
            }
        }
        else if (menu == 3)
        {
            if (chance(50))
            {
                printf("무사히 도망쳤다!\n");
                return RESULT_RUN;
            }
            printf("도망치지 못했다!\n");
        }
        else
        {
            printf("1~3 중에서 고르세요.\n");
            continue;
        }

        attack(&m->ch, &p->ch);
        if (p->ch.hp == 0)
        {
            printf("%s은(는) 쓰러졌다...\n", p->ch.name);
            return RESULT_LOSE;
        }
    }
}

void gain_reward(Player *p, const Monster *m)
{
    p->exp = p->exp + m->exp;
    p->gold = p->gold + m->gold;
    printf("경험치 %d, 골드 %d을(를) 얻었다.\n", m->exp, m->gold);

    while (p->exp >= p->level * 10)
    {
        p->exp = p->exp - p->level * 10;
        p->level++;
        p->ch.max_hp = p->ch.max_hp + 5;
        p->ch.atk = p->ch.atk + 2;
        p->ch.def = p->ch.def + 1;
        p->ch.hp = p->ch.max_hp;
        printf("레벨 업! Lv.%d\n", p->level);
    }
}

void rest_at_inn(Player *p)
{
    if (p->gold < INN_PRICE)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    p->gold = p->gold - INN_PRICE;
    p->ch.hp = p->ch.max_hp;
    printf("푹 쉬었다. HP %d/%d, 남은 골드 %d\n", p->ch.hp, p->ch.max_hp, p->gold);
}

int main(void)
{
    Player hero;
    Monster enemy;
    BattleResult result;
    int menu;

    srand((unsigned int)time(NULL));
    init_player(&hero);

    while (1)
    {
        printf("\n===== 마을 =====\n");
        printf("1.사냥 2.상태 3.여관(%d골드) 4.종료 > ", INN_PRICE);
        scanf("%d", &menu);

        if (menu == 1)
        {
            enemy = spawn_monster();
            result = battle(&hero, &enemy);
            if (result == RESULT_WIN)
            {
                gain_reward(&hero, &enemy);
            }
            else if (result == RESULT_LOSE)
            {
                printf("게임 오버\n");
                break;
            }
        }
        else if (menu == 2)
        {
            print_player(&hero);
        }
        else if (menu == 3)
        {
            rest_at_inn(&hero);
        }
        else if (menu == 4)
        {
            printf("게임을 종료합니다.\n");
            break;
        }
        else
        {
            printf("1~4 중에서 고르세요.\n");
        }
    }
    return 0;
}
```

**실행 결과** (`srand(1);`로 바꾸고 `용사`, `3`, `1`, `1`, `1`, `1`, `1`, `1`, `2`, `4`를 차례로 입력한 경우)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.종료 > 3
골드가 부족합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.종료 > 1
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크의 공격! 용사에게 8 피해

[용사 HP 32/40] vs [오크 HP 36/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 8 피해
오크의 공격! 용사에게 7 피해

[용사 HP 25/40] vs [오크 HP 28/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 치명타! 오크에게 18 피해
오크의 공격! 용사에게 9 피해

[용사 HP 16/40] vs [오크 HP 10/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 7 피해
오크의 공격! 용사에게 9 피해

[용사 HP 7/40] vs [오크 HP 3/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크을(를) 쓰러뜨렸다!
경험치 15, 골드 25을(를) 얻었다.
레벨 업! Lv.2

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.종료 > 2
Lv.2 용사  HP 45/45  공격 12  방어 4
경험치 5/20  골드 25  포션 2개

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.종료 > 4
게임을 종료합니다.
```

전투 부분의 처음 세 턴은 4단계의 실행 결과 1과 같습니다. 이번에는 넷째 턴에 포션 대신 공격을 골랐으므로 그 뒤가 달라졌습니다. 처음에는 골드가 0이라 여관을 쓸 수 없었고, 오크를 쓰러뜨려 경험치 15를 얻자 `15 >= 1 × 10`이 참이 되어 Lv.2가 되었습니다. 레벨 업으로 최대 HP 45, 공격 12, 방어 4가 되었고 HP는 7에서 45로 모두 회복되었습니다. 남은 경험치는 `15 - 10` = 5이고, 다음 레벨까지는 `2 × 10` = 20이 필요합니다.

**코드 해석**

- `Player hero;`는 초기화하지 않고 선언만 했습니다. 바로 다음에 `init_player(&hero);`가 모든 멤버에 값을 넣으므로 쓰레기값을 읽는 일은 없습니다.
- `init_player`의 `scanf("%19s", p->ch.name);`에서 `p->ch.name`은 `char` 배열이므로 앞에 `&`를 붙이지 않습니다(Chapter 06). `%19s`는 `'\0'` 자리를 남기고 최대 19바이트까지만 읽어 배열이 넘치지 않게 합니다.
- 전투에서 지면 `게임 오버`를 출력하고 `break`로 마을 반복문을 빠져나가 프로그램이 끝납니다. 도망쳤을 때는 아무 일 없이 마을로 돌아옵니다.
- `print_player`는 1단계부터 있던 함수인데 이제야 마을의 `2.상태`에서 쓰입니다. 처음에 자료와 출력 함수를 설계해 두었기 때문에 새 기능을 붙일 때 고칠 곳이 적습니다.

### 28-12 6단계: 저장과 불러오기

지금은 프로그램을 끄면 키운 캐릭터가 사라집니다. 플레이어 상태를 파일에 써 두고 다음 실행 때 다시 읽으면 이어서 할 수 있습니다(Chapter 24).

저장 파일은 메모장으로 열어 볼 수 있는 **텍스트 파일** `save.txt`로 정합니다. 무엇을 어떤 순서로 쓸지 먼저 정합니다. `Player`의 멤버 9개를 세 줄에 나누어 씁니다.

```text
save.txt
+-------------+---------------------------------+
| 용사        |  1줄: 이름                       |
| 2 5 25 2    |  2줄: 레벨 경험치 골드 포션        |
| 45 45 12 4  |  3줄: HP 최대HP 공격 방어          |
+-------------+---------------------------------+
```

불러올 때는 **쓸 때와 똑같은 순서**로 읽어야 합니다. 순서가 하나라도 어긋나면 골드 자리에 레벨이 들어가는 식으로 값이 뒤섞입니다.

| 함수 | 하는 일 |
|---|---|
| `save_game` | `"w"` 모드로 열고 `fprintf`로 세 줄을 씀. 열기에 실패하면 0, 성공하면 1 |
| `load_game` | `"r"` 모드로 열고 `fscanf`로 9개 값을 읽음. 파일이 없거나 9개를 다 읽지 못하면 0, 성공하면 1 |

`fscanf`는 읽어서 변수에 넣은 값의 **개수**를 돌려줍니다. 9개를 모두 읽었으면 9입니다. 파일 내용이 망가져 중간에 숫자가 아닌 글자가 나오면 그 앞까지의 개수를 돌려주므로, 9인지 확인하면 제대로 읽었는지 알 수 있습니다. 서식 문자열의 빈칸은 줄바꿈까지 포함한 모든 공백과 맞으므로, 세 줄에 나뉜 값도 `fscanf` 한 번으로 읽을 수 있습니다.

5단계 코드에 `SAVE_FILE`, `save_game`, `load_game`을 더하고, `main`의 시작 부분과 메뉴를 바꿉니다. 이 코드가 한 파일로 된 완성 게임입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NAME_LEN 20
#define POTION_HEAL 15
#define INN_PRICE 10
#define MONSTER_KIND 3
#define SAVE_FILE "save.txt"

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

typedef enum
{
    RESULT_WIN,
    RESULT_LOSE,
    RESULT_RUN
} BattleResult;

const Monster MONSTER_TABLE[MONSTER_KIND] = {
    { { "슬라임", 20, 20, 5, 1 }, 5, 10 },
    { { "고블린", 30, 30, 7, 2 }, 8, 15 },
    { { "오크", 45, 45, 10, 3 }, 15, 25 }
};

int random_range(int min, int max)
{
    return rand() % (max - min + 1) + min;
}

int chance(int percent)
{
    return rand() % 100 < percent;
}

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

void init_player(Player *p)
{
    printf("용사의 이름을 입력하세요 > ");
    scanf("%19s", p->ch.name);
    p->ch.hp = 40;
    p->ch.max_hp = 40;
    p->ch.atk = 10;
    p->ch.def = 3;
    p->level = 1;
    p->exp = 0;
    p->gold = 0;
    p->potion = 2;
}

int attack(const Character *attacker, Character *target)
{
    int damage = attacker->atk - target->def;

    if (damage < 1)
    {
        damage = 1;
    }
    damage = damage + random_range(0, 2);

    printf("%s의 공격! ", attacker->name);
    if (chance(10))
    {
        damage = damage * 2;
        printf("치명타! ");
    }

    target->hp = target->hp - damage;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s에게 %d 피해\n", target->name, damage);
    return damage;
}

int use_potion(Player *p)
{
    if (p->potion == 0)
    {
        printf("포션이 없습니다.\n");
        return 0;
    }
    p->potion--;
    p->ch.hp = p->ch.hp + POTION_HEAL;
    if (p->ch.hp > p->ch.max_hp)
    {
        p->ch.hp = p->ch.max_hp;
    }
    printf("포션을 마셨다. HP %d/%d\n", p->ch.hp, p->ch.max_hp);
    return 1;
}

Monster spawn_monster(void)
{
    return MONSTER_TABLE[random_range(0, MONSTER_KIND - 1)];
}

BattleResult battle(Player *p, Monster *m)
{
    int menu;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 > ", p->potion);
        scanf("%d", &menu);

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else if (menu == 2)
        {
            if (!use_potion(p))
            {
                continue;
            }
        }
        else if (menu == 3)
        {
            if (chance(50))
            {
                printf("무사히 도망쳤다!\n");
                return RESULT_RUN;
            }
            printf("도망치지 못했다!\n");
        }
        else
        {
            printf("1~3 중에서 고르세요.\n");
            continue;
        }

        attack(&m->ch, &p->ch);
        if (p->ch.hp == 0)
        {
            printf("%s은(는) 쓰러졌다...\n", p->ch.name);
            return RESULT_LOSE;
        }
    }
}

void gain_reward(Player *p, const Monster *m)
{
    p->exp = p->exp + m->exp;
    p->gold = p->gold + m->gold;
    printf("경험치 %d, 골드 %d을(를) 얻었다.\n", m->exp, m->gold);

    while (p->exp >= p->level * 10)
    {
        p->exp = p->exp - p->level * 10;
        p->level++;
        p->ch.max_hp = p->ch.max_hp + 5;
        p->ch.atk = p->ch.atk + 2;
        p->ch.def = p->ch.def + 1;
        p->ch.hp = p->ch.max_hp;
        printf("레벨 업! Lv.%d\n", p->level);
    }
}

void rest_at_inn(Player *p)
{
    if (p->gold < INN_PRICE)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    p->gold = p->gold - INN_PRICE;
    p->ch.hp = p->ch.max_hp;
    printf("푹 쉬었다. HP %d/%d, 남은 골드 %d\n", p->ch.hp, p->ch.max_hp, p->gold);
}

int save_game(const Player *p)
{
    FILE *fp = fopen(SAVE_FILE, "w");

    if (fp == NULL)
    {
        return 0;
    }
    fprintf(fp, "%s\n", p->ch.name);
    fprintf(fp, "%d %d %d %d\n", p->level, p->exp, p->gold, p->potion);
    fprintf(fp, "%d %d %d %d\n", p->ch.hp, p->ch.max_hp, p->ch.atk, p->ch.def);
    fclose(fp);
    return 1;
}

int load_game(Player *p)
{
    FILE *fp = fopen(SAVE_FILE, "r");
    int count;

    if (fp == NULL)
    {
        return 0;
    }
    count = fscanf(fp, "%19s %d %d %d %d %d %d %d %d",
                   p->ch.name, &p->level, &p->exp, &p->gold, &p->potion,
                   &p->ch.hp, &p->ch.max_hp, &p->ch.atk, &p->ch.def);
    fclose(fp);
    return count == 9;
}

int main(void)
{
    Player hero;
    Monster enemy;
    BattleResult result;
    int menu;

    srand((unsigned int)time(NULL));

    if (load_game(&hero))
    {
        printf("%s의 모험을 이어서 합니다.\n", hero.ch.name);
    }
    else
    {
        init_player(&hero);
    }

    while (1)
    {
        printf("\n===== 마을 =====\n");
        printf("1.사냥 2.상태 3.여관(%d골드) 4.저장 5.종료 > ", INN_PRICE);
        scanf("%d", &menu);

        if (menu == 1)
        {
            enemy = spawn_monster();
            result = battle(&hero, &enemy);
            if (result == RESULT_WIN)
            {
                gain_reward(&hero, &enemy);
            }
            else if (result == RESULT_LOSE)
            {
                printf("게임 오버\n");
                break;
            }
        }
        else if (menu == 2)
        {
            print_player(&hero);
        }
        else if (menu == 3)
        {
            rest_at_inn(&hero);
        }
        else if (menu == 4)
        {
            if (save_game(&hero))
            {
                printf("저장했습니다.\n");
            }
            else
            {
                printf("저장하지 못했습니다.\n");
            }
        }
        else if (menu == 5)
        {
            printf("게임을 종료합니다.\n");
            break;
        }
        else
        {
            printf("1~5 중에서 고르세요.\n");
        }
    }
    return 0;
}
```

**첫 번째 실행 결과** (`save.txt`가 없는 상태에서 `srand(1);`로 바꾸고 `용사`, `1`, `1`, `1`, `1`, `1`, `1`, `4`, `5`를 차례로 입력한 경우)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크의 공격! 용사에게 8 피해

[용사 HP 32/40] vs [오크 HP 36/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 8 피해
오크의 공격! 용사에게 7 피해

[용사 HP 25/40] vs [오크 HP 28/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 치명타! 오크에게 18 피해
오크의 공격! 용사에게 9 피해

[용사 HP 16/40] vs [오크 HP 10/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 7 피해
오크의 공격! 용사에게 9 피해

[용사 HP 7/40] vs [오크 HP 3/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크을(를) 쓰러뜨렸다!
경험치 15, 골드 25을(를) 얻었다.
레벨 업! Lv.2

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 4
저장했습니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

처음에는 `save.txt`가 없으므로 `fopen`이 `NULL`을 돌려주고 `load_game`이 0을 돌려줍니다. 그래서 `init_player`로 새 캐릭터를 만들었습니다. `4.저장`을 고른 순간 `save.txt`가 만들어지고, 내용은 다음과 같습니다.

**save.txt**

```text
용사
2 5 25 2
45 45 12 4
```

Visual Studio에서 `Ctrl + F5`로 실행하면 `save.txt`는 **프로젝트 폴더**, 곧 `main.c`가 있는 폴더에 만들어집니다(Chapter 24). 솔루션 탐색기에서 프로젝트 이름 `TextRPG`를 마우스 오른쪽 버튼으로 클릭하고 「파일 탐색기에서 폴더 열기」를 누르면 그 폴더가 열립니다.

**두 번째 실행 결과** (`2`, `5`를 차례로 입력한 경우)

```text
용사의 모험을 이어서 합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 2
Lv.2 용사  HP 45/45  공격 12  방어 4
경험치 5/20  골드 25  포션 2개

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

이번에는 `save.txt`가 있으므로 이름을 묻지 않고, 저장해 둔 Lv.2 상태 그대로 시작했습니다.

저장 파일이 망가졌을 때도 확인해 봅니다. 메모장으로 `save.txt`를 열어 둘째 줄을 `2 5 abc`로 고치고 저장한 뒤 실행하면 다음과 같이 나옵니다.

```text
용사의 이름을 입력하세요 > 
```

`fscanf`는 `용사`, `2`, `5`까지 3개를 읽고, `abc`는 `%d`로 읽을 수 없어서 멈춥니다. 돌려준 값 3은 9가 아니므로 `load_game`이 0을 돌려주고, 새 게임이 시작됩니다. 읽다 만 값이 `hero`에 일부 들어갔지만 `init_player`가 모든 멤버를 다시 채우므로 문제가 없습니다.

**코드 해석**

- `#define SAVE_FILE "save.txt"`처럼 문자열도 `#define`으로 이름을 붙일 수 있습니다. 파일 이름을 바꿀 때 이 줄만 고치면 `save_game`과 `load_game`이 함께 바뀝니다.
- `save_game`은 플레이어를 바꾸지 않으므로 `const Player *`, `load_game`은 플레이어를 채우므로 `Player *`로 받습니다.
- `&p->level`은 `&(p->level)`, 곧 "p가 가리키는 플레이어의 `level` 멤버의 주소"입니다. `fscanf`도 `scanf`처럼 값을 넣을 곳의 주소를 받습니다. `p->ch.name`은 배열이라 `&`가 없습니다.
- 두 함수 모두 `fopen`의 결과가 `NULL`인지 먼저 확인합니다. 확인하지 않고 `NULL`로 `fprintf`나 `fscanf`를 부르면 프로그램이 비정상 종료됩니다.
- 저장은 플레이어가 `4.저장`을 골랐을 때만 합니다. 저장하지 않고 종료하면 그동안의 진행은 파일에 남지 않습니다.

### 28-13 7단계: 파일 나누기

완성된 `main.c`는 300줄이 넘습니다. 함수가 늘어날수록 원하는 함수를 찾기 어렵고, 전투 규칙 하나를 고치려 해도 긴 파일 전체를 오르내려야 합니다. 역할별로 파일을 나눕니다(Chapter 27).

| 파일 | 담는 것 |
|---|---|
| `character.h` | 상수 `NAME_LEN`, `POTION_HEAL`, `INN_PRICE`, 구조체 `Character`, `Player`, `Monster`, 캐릭터 함수의 원형 |
| `character.c` | `print_character`, `print_player`, `init_player`, `use_potion`, `gain_reward`, `rest_at_inn` |
| `battle.h` | 열거형 `BattleResult`, 전투 함수의 원형 |
| `battle.c` | 몬스터 표, `random_range`, `chance`, `attack`, `spawn_monster`, `battle` |
| `save.h` | 저장 함수의 원형 |
| `save.c` | `save_game`, `load_game` |
| `main.c` | `main` (난수 준비, 불러오기, 마을 반복문) |

각 파일이 `#include`로 포함하는 헤더는 다음과 같습니다. 괄호 안은 그 헤더를 통해 함께 들어오는 헤더입니다.

| 파일 | 포함하는 헤더 |
|---|---|
| `character.c` | `character.h` |
| `battle.h` | `character.h` |
| `battle.c` | `battle.h` (→ `character.h`) |
| `save.h` | `character.h` |
| `save.c` | `save.h` (→ `character.h`) |
| `main.c` | `character.h`, `battle.h` (→ `character.h`), `save.h` (→ `character.h`) |

`battle.h`와 `save.h`는 함수 원형에 `Player`, `Monster`가 나오므로 `character.h`를 포함합니다. `main.c`는 세 헤더를 모두 포함하므로 `character.h`가 `main.c` 안에 세 번 들어오게 됩니다. 그대로 두면 같은 구조체가 세 번 정의되어 빌드 오류가 나므로, 모든 헤더에 **include guard**를 넣습니다. 두 번째부터는 `#ifndef`가 거짓이 되어 안쪽 내용을 건너뜁니다.

파일은 다음 순서로 추가합니다.

1. 솔루션 탐색기에서 「헤더 파일」을 마우스 오른쪽 버튼으로 클릭하고 「추가(D) → 새 항목(W)...」을 누릅니다.
2. 「새 항목 추가」 창에서 「헤더 파일(.h)」을 고르고, 이름 칸에 `character.h`를 적은 뒤 「추가(A)」를 누릅니다.
3. 같은 방법으로 `battle.h`, `save.h`를 추가합니다.
4. 「소스 파일」을 마우스 오른쪽 버튼으로 클릭하고 「추가(D) → 새 항목(W)...」을 누릅니다.
5. 「C++ 파일(.cpp)」을 고르고, 이름 칸에 `character.c`를 적은 뒤 「추가(A)」를 누릅니다. 이름 끝을 `.c`로 직접 적어야 C 언어로 컴파일됩니다.
6. 같은 방법으로 `battle.c`, `save.c`를 추가합니다.
7. 솔루션 탐색기의 「헤더 파일」 아래에 `.h` 3개, 「소스 파일」 아래에 `main.c`를 포함한 `.c` 4개가 보이는지 확인합니다.
8. 아래 내용을 각 파일에 적고 `Ctrl + F5`로 빌드하고 실행합니다.

**character.h**

```c
#ifndef CHARACTER_H
#define CHARACTER_H

#define NAME_LEN 20
#define POTION_HEAL 15
#define INN_PRICE 10

typedef struct
{
    char name[NAME_LEN];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
} Player;

typedef struct
{
    Character ch;
    int exp;
    int gold;
} Monster;

void print_character(const Character *c);
void print_player(const Player *p);
void init_player(Player *p);
int use_potion(Player *p);
void gain_reward(Player *p, const Monster *m);
void rest_at_inn(Player *p);

#endif
```

**character.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "character.h"
#include <stdio.h>

void print_character(const Character *c)
{
    printf("%s  HP %d/%d  공격 %d  방어 %d\n",
           c->name, c->hp, c->max_hp, c->atk, c->def);
}

void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
}

void init_player(Player *p)
{
    printf("용사의 이름을 입력하세요 > ");
    scanf("%19s", p->ch.name);
    p->ch.hp = 40;
    p->ch.max_hp = 40;
    p->ch.atk = 10;
    p->ch.def = 3;
    p->level = 1;
    p->exp = 0;
    p->gold = 0;
    p->potion = 2;
}

int use_potion(Player *p)
{
    if (p->potion == 0)
    {
        printf("포션이 없습니다.\n");
        return 0;
    }
    p->potion--;
    p->ch.hp = p->ch.hp + POTION_HEAL;
    if (p->ch.hp > p->ch.max_hp)
    {
        p->ch.hp = p->ch.max_hp;
    }
    printf("포션을 마셨다. HP %d/%d\n", p->ch.hp, p->ch.max_hp);
    return 1;
}

void gain_reward(Player *p, const Monster *m)
{
    p->exp = p->exp + m->exp;
    p->gold = p->gold + m->gold;
    printf("경험치 %d, 골드 %d을(를) 얻었다.\n", m->exp, m->gold);

    while (p->exp >= p->level * 10)
    {
        p->exp = p->exp - p->level * 10;
        p->level++;
        p->ch.max_hp = p->ch.max_hp + 5;
        p->ch.atk = p->ch.atk + 2;
        p->ch.def = p->ch.def + 1;
        p->ch.hp = p->ch.max_hp;
        printf("레벨 업! Lv.%d\n", p->level);
    }
}

void rest_at_inn(Player *p)
{
    if (p->gold < INN_PRICE)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    p->gold = p->gold - INN_PRICE;
    p->ch.hp = p->ch.max_hp;
    printf("푹 쉬었다. HP %d/%d, 남은 골드 %d\n", p->ch.hp, p->ch.max_hp, p->gold);
}
```

**battle.h**

```c
#ifndef BATTLE_H
#define BATTLE_H

#include "character.h"

typedef enum
{
    RESULT_WIN,
    RESULT_LOSE,
    RESULT_RUN
} BattleResult;

int random_range(int min, int max);
int chance(int percent);
int attack(const Character *attacker, Character *target);
Monster spawn_monster(void);
BattleResult battle(Player *p, Monster *m);

#endif
```

**battle.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "battle.h"
#include <stdio.h>
#include <stdlib.h>

#define MONSTER_KIND 3

static const Monster MONSTER_TABLE[MONSTER_KIND] = {
    { { "슬라임", 20, 20, 5, 1 }, 5, 10 },
    { { "고블린", 30, 30, 7, 2 }, 8, 15 },
    { { "오크", 45, 45, 10, 3 }, 15, 25 }
};

int random_range(int min, int max)
{
    return rand() % (max - min + 1) + min;
}

int chance(int percent)
{
    return rand() % 100 < percent;
}

int attack(const Character *attacker, Character *target)
{
    int damage = attacker->atk - target->def;

    if (damage < 1)
    {
        damage = 1;
    }
    damage = damage + random_range(0, 2);

    printf("%s의 공격! ", attacker->name);
    if (chance(10))
    {
        damage = damage * 2;
        printf("치명타! ");
    }

    target->hp = target->hp - damage;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s에게 %d 피해\n", target->name, damage);
    return damage;
}

Monster spawn_monster(void)
{
    return MONSTER_TABLE[random_range(0, MONSTER_KIND - 1)];
}

BattleResult battle(Player *p, Monster *m)
{
    int menu;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 > ", p->potion);
        scanf("%d", &menu);

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else if (menu == 2)
        {
            if (!use_potion(p))
            {
                continue;
            }
        }
        else if (menu == 3)
        {
            if (chance(50))
            {
                printf("무사히 도망쳤다!\n");
                return RESULT_RUN;
            }
            printf("도망치지 못했다!\n");
        }
        else
        {
            printf("1~3 중에서 고르세요.\n");
            continue;
        }

        attack(&m->ch, &p->ch);
        if (p->ch.hp == 0)
        {
            printf("%s은(는) 쓰러졌다...\n", p->ch.name);
            return RESULT_LOSE;
        }
    }
}
```

**save.h**

```c
#ifndef SAVE_H
#define SAVE_H

#include "character.h"

int save_game(const Player *p);
int load_game(Player *p);

#endif
```

**save.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "save.h"
#include <stdio.h>

#define SAVE_FILE "save.txt"

int save_game(const Player *p)
{
    FILE *fp = fopen(SAVE_FILE, "w");

    if (fp == NULL)
    {
        return 0;
    }
    fprintf(fp, "%s\n", p->ch.name);
    fprintf(fp, "%d %d %d %d\n", p->level, p->exp, p->gold, p->potion);
    fprintf(fp, "%d %d %d %d\n", p->ch.hp, p->ch.max_hp, p->ch.atk, p->ch.def);
    fclose(fp);
    return 1;
}

int load_game(Player *p)
{
    FILE *fp = fopen(SAVE_FILE, "r");
    int count;

    if (fp == NULL)
    {
        return 0;
    }
    count = fscanf(fp, "%19s %d %d %d %d %d %d %d %d",
                   p->ch.name, &p->level, &p->exp, &p->gold, &p->potion,
                   &p->ch.hp, &p->ch.max_hp, &p->ch.atk, &p->ch.def);
    fclose(fp);
    return count == 9;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include "character.h"
#include "battle.h"
#include "save.h"

int main(void)
{
    Player hero;
    Monster enemy;
    BattleResult result;
    int menu;

    srand((unsigned int)time(NULL));

    if (load_game(&hero))
    {
        printf("%s의 모험을 이어서 합니다.\n", hero.ch.name);
    }
    else
    {
        init_player(&hero);
    }

    while (1)
    {
        printf("\n===== 마을 =====\n");
        printf("1.사냥 2.상태 3.여관(%d골드) 4.저장 5.종료 > ", INN_PRICE);
        scanf("%d", &menu);

        if (menu == 1)
        {
            enemy = spawn_monster();
            result = battle(&hero, &enemy);
            if (result == RESULT_WIN)
            {
                gain_reward(&hero, &enemy);
            }
            else if (result == RESULT_LOSE)
            {
                printf("게임 오버\n");
                break;
            }
        }
        else if (menu == 2)
        {
            print_player(&hero);
        }
        else if (menu == 3)
        {
            rest_at_inn(&hero);
        }
        else if (menu == 4)
        {
            if (save_game(&hero))
            {
                printf("저장했습니다.\n");
            }
            else
            {
                printf("저장하지 못했습니다.\n");
            }
        }
        else if (menu == 5)
        {
            printf("게임을 종료합니다.\n");
            break;
        }
        else
        {
            printf("1~5 중에서 고르세요.\n");
        }
    }
    return 0;
}
```

함수의 내용은 6단계와 한 글자도 다르지 않고 자리만 옮겼으므로, 실행 결과도 6단계와 똑같습니다. 6단계에서 만든 `save.txt`가 프로젝트 폴더에 남아 있다면 첫 화면이 `용사의 모험을 이어서 합니다.`로 시작합니다.

**코드 해석**

- `.c` 파일은 하나씩 따로 컴파일됩니다. 그래서 `scanf`나 `fopen`을 쓰는 `.c` 파일마다 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있어야 합니다. 여기서는 네 파일 모두 해당합니다. 프로젝트 속성의 전처리기 정의에 넣으면(Chapter 06) 모든 파일에 한 번에 적용됩니다.
- `use_potion`은 `character.c`에 있지만 `battle.c`의 `battle`에서 부릅니다. `battle.c`가 포함한 `battle.h`가 다시 `character.h`를 포함하므로 `use_potion`의 원형을 알 수 있습니다. 실제 함수 내용은 링크 단계에서 `character.c`의 것과 이어집니다(Chapter 27).
- 몬스터 표는 `battle.c` 안에서만 쓰므로 `static`을 붙였습니다. 파일 범위의 `static` 변수는 다른 `.c` 파일에서 보이지 않으므로, 다른 파일이 실수로 표를 건드릴 수 없습니다. `MONSTER_KIND`도 `battle.c`에만 두었습니다.
- `SAVE_FILE`은 `save.c`에만 있습니다. 저장 파일 이름이 다른 파일에는 필요 없기 때문입니다. 반대로 `INN_PRICE`는 `character.c`의 `rest_at_inn`과 `main.c`의 메뉴 출력 양쪽에서 쓰므로 `character.h`에 두었습니다.

### 28-14 새 기능을 더하는 방법

게임에 기능을 더할 때는 먼저 그 기능이 **값**을 새로 필요로 하는지, **행동**을 새로 필요로 하는지 나눕니다. 값은 구조체 멤버와 상수에, 행동은 함수에 들어갑니다. 자주 하는 작업마다 고쳐야 할 곳을 정리하면 다음과 같습니다.

| 하려는 일 | 고칠 곳 (한 파일 완성 코드 기준) |
|---|---|
| 몬스터 종류 더하기 | `MONSTER_TABLE`에 한 줄, `MONSTER_KIND` 숫자 |
| 숫자 규칙 바꾸기 (포션 회복량, 여관 가격) | 해당 `#define` 한 줄 |
| 플레이어에게 새 값 더하기 (예: 처치 수) | `Player` 구조체, `init_player`, `print_player`, `save_game`, `load_game`(읽는 개수 비교까지) |
| 마을에 새 메뉴 더하기 | `main`의 메뉴 문구와 `if`-`else if` 가지, 새 함수 하나 |
| 전투에 새 행동 더하기 | `battle`의 메뉴 문구와 가지. 턴을 쓰지 않는 행동이면 `continue` |
| 피해 계산 바꾸기 | `attack` 하나 |

`Player`에 멤버를 더할 때 `save_game`과 `load_game`을 빠뜨리기 쉽습니다. 그러면 저장은 되는 것 같은데 불러온 뒤 그 멤버에 쓰레기값이 들어 있게 됩니다. 멤버를 더하면 표의 다섯 곳을 차례로 확인합니다.

기능을 더한 뒤에는 `srand(1);`로 시드를 고정하고, 바꾸기 전과 같은 입력을 넣어 봅니다. 바꾸려 한 부분만 달라지고 나머지가 그대로인지 확인할 수 있습니다.

## 연습문제

모든 문제는 28-12의 한 파일 완성 코드(아래에서 **기본 코드**라고 부릅니다)에 기능을 더하거나 규칙을 바꾸는 문제입니다. 정답 코드는 바뀌거나 새로 들어간 부분과 그 자리를 보여 주며, 정답 코드에 나오지 않은 함수는 기본 코드 그대로 둡니다.

출력 예는 입력한 글자까지 보이는 콘솔 화면 그대로입니다. 특별한 말이 없으면 `save.txt`가 없는 상태에서 `srand((unsigned int)time(NULL));`을 `srand(1);`로 바꿔 실행한 결과이므로, 같은 입력을 넣으면 같은 화면이 나옵니다.

### 쉬움

#### 1. 시작 골드와 포션 바꾸기

새 캐릭터가 골드 30, 포션 3개를 가지고 시작하도록 바꾸세요.

**입력 예**

```text
용사
2
5
```

**출력 예**

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 2
Lv.1 용사  HP 40/40  공격 10  방어 3
경험치 0/10  골드 30  포션 3개

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

<details><summary>정답</summary>

시작 능력치는 `init_player` 한 곳에서만 정하므로 그 함수의 두 줄만 바꿉니다.

```c
void init_player(Player *p)
{
    printf("용사의 이름을 입력하세요 > ");
    scanf("%19s", p->ch.name);
    p->ch.hp = 40;
    p->ch.max_hp = 40;
    p->ch.atk = 10;
    p->ch.def = 3;
    p->level = 1;
    p->exp = 0;
    p->gold = 30;
    p->potion = 3;
}
```

</details>

#### 2. 새 몬스터 박쥐

몬스터 표에 박쥐(HP 15, 공격 6, 방어 0, 경험치 4, 골드 5)를 더하세요. 사냥을 여러 번 하면 박쥐도 나와야 합니다.

**입력 예**

```text
용사
1
1
1
3
1
1
1
```

**출력 예** (두 번째 `1.사냥`부터)

```text
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
박쥐이(가) 나타났다!

[용사 HP 20/40] vs [박쥐 HP 15/15]
1.공격 2.포션(2개) 3.도망 >
```

<details><summary>정답</summary>

`MONSTER_KIND`를 4로 바꾸고 표에 한 줄을 더합니다. `spawn_monster`는 `random_range(0, MONSTER_KIND - 1)`로 번호를 고르므로 고치지 않아도 0부터 3까지에서 고릅니다.

```c
#define MONSTER_KIND 4
```

```c
const Monster MONSTER_TABLE[MONSTER_KIND] = {
    { { "슬라임", 20, 20, 5, 1 }, 5, 10 },
    { { "고블린", 30, 30, 7, 2 }, 8, 15 },
    { { "오크", 45, 45, 10, 3 }, 15, 25 },
    { { "박쥐", 15, 15, 6, 0 }, 4, 5 }
};
```

입력 예에서는 첫 사냥에 고블린이 나오고, 고블린을 쓰러뜨린 뒤 두 번째 사냥에서 박쥐가 나옵니다. 박쥐는 방어가 0이라 용사의 피해가 10 이상 들어가고, 공격 6에서 용사의 방어 3을 빼면 박쥐의 기본 피해는 3입니다.

</details>

#### 3. 다음 레벨까지 남은 경험치

`2.상태`에서 다음 레벨까지 남은 경험치를 한 줄 더 출력하세요. 남은 경험치는 `레벨 × 10 - 지금 경험치`입니다.

**입력 예**

```text
용사
2
5
```

**출력 예**

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 2
Lv.1 용사  HP 40/40  공격 10  방어 3
경험치 0/10  골드 0  포션 2개
다음 레벨까지 경험치 10

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

<details><summary>정답</summary>

```c
void print_player(const Player *p)
{
    printf("Lv.%d ", p->level);
    print_character(&p->ch);
    printf("경험치 %d/%d  골드 %d  포션 %d개\n",
           p->exp, p->level * 10, p->gold, p->potion);
    printf("다음 레벨까지 경험치 %d\n", p->level * 10 - p->exp);
}
```

</details>

#### 4. HP 막대

전투 화면의 HP를 10칸짜리 막대로 보여 주세요. 채울 칸 수는 `HP × 10 / 최대 HP`(정수 나눗셈)이고, 채운 칸은 `#`, 빈칸은 `-`입니다. 플레이어와 몬스터를 한 줄씩 출력합니다.

**입력 예**

```text
용사
1
1
```

**출력 예** (전투 둘째 턴의 메뉴까지)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

용사 [##########] 40/40
오크 [##########] 45/45
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크의 공격! 용사에게 8 피해

용사 [########--] 32/40
오크 [########--] 36/45
1.공격 2.포션(2개) 3.도망 >
```

<details><summary>정답</summary>

`print_player` 아래에 새 함수를 넣습니다.

```c
void print_hp_bar(const Character *c)
{
    int filled = c->hp * 10 / c->max_hp;
    int i;

    printf("%s [", c->name);
    for (i = 0; i < 10; i++)
    {
        if (i < filled)
        {
            printf("#");
        }
        else
        {
            printf("-");
        }
    }
    printf("] %d/%d\n", c->hp, c->max_hp);
}
```

`battle`에서 `[%s HP %d/%d] vs [%s HP %d/%d]`를 출력하던 `printf`를 다음 세 줄로 바꿉니다.

```c
        printf("\n");
        print_hp_bar(&p->ch);
        print_hp_bar(&m->ch);
```

32/40이면 `32 * 10 / 40` = 8칸, 36/45이면 `360 / 45` = 8칸입니다. 곱하기를 먼저 해야 합니다. `32 / 40 * 10`으로 적으면 `32 / 40`이 정수 나눗셈으로 0이 되어 HP가 가득할 때 말고는 언제나 0칸이 됩니다.

</details>

#### 5. 몬스터 정보 보여 주기

몬스터가 나타나면 바로 아래에 그 몬스터의 능력치를 한 줄 출력하세요.

**입력 예**

```text
용사
1
```

**출력 예** (전투 첫 메뉴까지)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!
오크  HP 45/45  공격 10  방어 3

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 >
```

<details><summary>정답</summary>

`battle`의 첫 `printf` 바로 아래에 한 줄을 더합니다. 출력 함수 `print_character`를 그대로 다시 씁니다.

```c
    printf("%s이(가) 나타났다!\n", m->ch.name);
    print_character(&m->ch);
```

</details>

#### 6. 레벨에 따라 오르는 여관 가격

여관 가격을 `레벨 × 10`골드로 바꾸세요. 마을 메뉴에도 바뀐 가격이 보여야 합니다.

**입력 예** (28-12 첫 번째 실행에서 만든 `save.txt`가 있는 상태)

```text
3
5
```

**출력 예**

```text
용사의 모험을 이어서 합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(20골드) 4.저장 5.종료 > 3
푹 쉬었다. HP 45/45, 남은 골드 5

===== 마을 =====
1.사냥 2.상태 3.여관(20골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

<details><summary>정답</summary>

가격 계산을 함수 하나로 만들어 `rest_at_inn`과 `main`이 함께 씁니다. 계산하는 곳이 한 군데여야 메뉴에 보이는 가격과 실제로 내는 가격이 어긋나지 않습니다. `rest_at_inn` 위에 넣습니다.

```c
int inn_price(const Player *p)
{
    return p->level * INN_PRICE;
}

void rest_at_inn(Player *p)
{
    int price = inn_price(p);

    if (p->gold < price)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    p->gold = p->gold - price;
    p->ch.hp = p->ch.max_hp;
    printf("푹 쉬었다. HP %d/%d, 남은 골드 %d\n", p->ch.hp, p->ch.max_hp, p->gold);
}
```

`main`의 메뉴 출력을 바꿉니다.

```c
        printf("1.사냥 2.상태 3.여관(%d골드) 4.저장 5.종료 > ", inn_price(&hero));
```

`save.txt`의 용사는 Lv.2, 골드 25이므로 가격은 20골드이고 5골드가 남습니다.

</details>

#### 7. 체력이 가득하면 여관 막기

HP가 이미 최대일 때 여관을 고르면 골드를 받지 않고 `이미 HP가 가득합니다.`를 출력하세요.

**입력 예**

```text
용사
3
5
```

**출력 예**

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 3
이미 HP가 가득합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

<details><summary>정답</summary>

골드 검사보다 **먼저** HP를 검사합니다. 순서가 반대면 골드가 0인 새 캐릭터는 `골드가 부족합니다.`가 먼저 나옵니다.

```c
void rest_at_inn(Player *p)
{
    if (p->ch.hp == p->ch.max_hp)
    {
        printf("이미 HP가 가득합니다.\n");
        return;
    }
    if (p->gold < INN_PRICE)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    p->gold = p->gold - INN_PRICE;
    p->ch.hp = p->ch.max_hp;
    printf("푹 쉬었다. HP %d/%d, 남은 골드 %d\n", p->ch.hp, p->ch.max_hp, p->gold);
}
```

</details>

#### 8. 최대 HP의 절반을 회복하는 포션

포션의 회복량을 15에서 `최대 HP / 2`로 바꾸세요. 레벨이 올라 최대 HP가 커지면 포션도 더 많이 회복합니다.

**입력 예**

```text
용사
1
1
1
1
2
```

**출력 예** (전투 넷째 턴부터)

```text
[용사 HP 16/40] vs [오크 HP 10/45]
1.공격 2.포션(2개) 3.도망 > 2
포션을 마셨다. HP 36/40
오크의 공격! 용사에게 7 피해

[용사 HP 29/40] vs [오크 HP 10/45]
1.공격 2.포션(1개) 3.도망 >
```

<details><summary>정답</summary>

`use_potion`의 회복 줄 하나만 바꿉니다. `POTION_HEAL`은 더 쓰지 않으므로 지워도 됩니다.

```c
    p->ch.hp = p->ch.hp + p->ch.max_hp / 2;
```

최대 HP 40의 절반 20을 회복하므로 16에서 36이 됩니다. 처음 세 턴과 오크의 반격 7은 4단계의 실행 결과 1과 같습니다. 포션은 `rand()`를 쓰지 않으므로 난수의 순서가 바뀌지 않기 때문입니다.

</details>

#### 9. 몇 번 공격해서 이겼는지

몬스터를 쓰러뜨리면 `쓰러뜨렸다!` 대신 몇 번 공격해서 쓰러뜨렸는지 출력하세요.

**입력 예**

```text
용사
1
1
1
1
1
1
```

**출력 예** (전투 마지막 부분)

```text
[용사 HP 7/40] vs [오크 HP 3/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 오크에게 9 피해
오크을(를) 5번 공격해서 쓰러뜨렸다!
경험치 15, 골드 25을(를) 얻었다.
레벨 업! Lv.2
```

<details><summary>정답</summary>

`battle` 안에 지역 변수를 하나 두고, 공격할 때마다 1씩 늘립니다. 지역 변수이므로 전투를 새로 시작할 때마다 0부터 다시 셉니다.

```c
BattleResult battle(Player *p, Monster *m)
{
    int menu;
    int attack_count = 0;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 > ", p->potion);
        scanf("%d", &menu);

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            attack_count++;
            if (m->ch.hp == 0)
            {
                printf("%s을(를) %d번 공격해서 쓰러뜨렸다!\n", m->ch.name, attack_count);
                return RESULT_WIN;
            }
        }
```

나머지 `else if`부터 함수 끝까지는 기본 코드와 같습니다.

</details>

#### 10. 처치한 몬스터 수

`Player`에 처치한 몬스터 수 `kills`를 더하고, 전투에서 이길 때마다 1씩 늘린 뒤 `2.상태`에 보여 주세요. 저장 파일에는 넣지 않아도 됩니다.

**입력 예**

```text
용사
1
1
1
1
1
1
2
5
```

**출력 예** (`2.상태`를 고른 부분)

```text
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 2
Lv.2 용사  HP 45/45  공격 12  방어 4
경험치 5/20  골드 25  포션 2개
처치한 몬스터 1마리
```

<details><summary>정답</summary>

28-14의 표대로 고칩니다. `Player`에 멤버를 더합니다.

```c
typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
    int kills;
} Player;
```

`init_player`의 마지막에 `p->kills = 0;`을 더하고, `print_player`의 마지막에 한 줄을 더합니다.

```c
    printf("처치한 몬스터 %d마리\n", p->kills);
```

`main`에서 이겼을 때 늘립니다.

```c
            if (result == RESULT_WIN)
            {
                hero.kills++;
                gain_reward(&hero, &enemy);
            }
```

저장 파일에 넣지 않으므로 불러온 캐릭터의 `kills`에는 아무 값도 들어가지 않습니다. `hero`는 초기화하지 않은 지역 변수라서 쓰레기값이 남으므로, `load_game`에서 `fclose(fp);` 위에 `p->kills = 0;`을 넣어 0부터 세게 합니다.

</details>

#### 11. 치명타 규칙 바꾸기

치명타 확률을 20%로 올리고, 대신 치명타 피해를 2배에서 1.5배로 줄이세요. 1.5배는 `피해량 × 3 / 2`로 계산하고 소수점 아래는 버립니다.

**입력 예**

```text
용사
1
1
1
1
```

**출력 예** (전투 셋째 턴부터)

```text
[용사 HP 25/40] vs [오크 HP 28/45]
1.공격 2.포션(2개) 3.도망 > 1
용사의 공격! 치명타! 오크에게 13 피해
오크의 공격! 용사에게 9 피해

[용사 HP 16/40] vs [오크 HP 15/45]
1.공격 2.포션(2개) 3.도망 >
```

<details><summary>정답</summary>

`attack`의 치명타 부분만 바꿉니다.

```c
    if (chance(20))
    {
        damage = damage * 3 / 2;
        printf("치명타! ");
    }
```

셋째 턴 용사 공격의 피해량은 9이고, `9 * 3 / 2` = `27 / 2` = 13입니다. `damage * (3 / 2)`로 적으면 `3 / 2`가 먼저 계산되어 1이 되므로 피해량이 그대로입니다. 곱하기를 먼저 하도록 괄호 없이 적습니다. 처음 두 턴의 치명타 판정 값(34, 69, 78, 62)은 모두 20 이상이라 기본 코드와 같은 결과가 나오고, 셋째 턴의 값 5는 20보다 작아 치명타가 됩니다.

</details>

#### 12. 레벨 업 때 오른 능력치 보여 주기

레벨이 오르면 `레벨 업!` 아래에 새 능력치와 오른 양을 출력하세요.

**입력 예**

```text
용사
1
1
1
1
1
1
```

**출력 예** (오크를 쓰러뜨린 부분)

```text
오크을(를) 쓰러뜨렸다!
경험치 15, 골드 25을(를) 얻었다.
레벨 업! Lv.2
최대 HP 45(+5)  공격 12(+2)  방어 4(+1)
```

<details><summary>정답</summary>

`gain_reward`의 `while` 안, `레벨 업!` 출력 아래에 한 줄을 더합니다.

```c
        printf("레벨 업! Lv.%d\n", p->level);
        printf("최대 HP %d(+5)  공격 %d(+2)  방어 %d(+1)\n",
               p->ch.max_hp, p->ch.atk, p->ch.def);
```

`+5`, `+2`, `+1`은 바로 위에서 더한 양과 같아야 합니다. 오르는 양을 바꿀 일이 있으면 `#define`으로 이름을 붙여 두 곳이 함께 바뀌게 하는 것이 좋습니다.

</details>

#### 13. 종료 확인

`5.종료`를 고르면 `정말 종료할까요? (1.예 2.아니오) >`를 묻고, 1을 입력했을 때만 끝내세요. 그 밖의 값이면 마을로 돌아갑니다.

**입력 예**

```text
용사
5
2
5
1
```

**출력 예**

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
정말 종료할까요? (1.예 2.아니오) > 2

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
정말 종료할까요? (1.예 2.아니오) > 1
게임을 종료합니다.
```

<details><summary>정답</summary>

`main`에 `int answer;`를 선언하고 종료 가지를 바꿉니다. `break`는 `if` 안에 있어도 가장 가까운 반복문인 `while`을 빠져나갑니다.

```c
        else if (menu == 5)
        {
            printf("정말 종료할까요? (1.예 2.아니오) > ");
            scanf("%d", &answer);
            if (answer == 1)
            {
                printf("게임을 종료합니다.\n");
                break;
            }
        }
```

</details>

#### 14. 보너스 골드

몬스터를 쓰러뜨리면 정해진 골드에 1부터 10 사이의 보너스 골드를 무작위로 더 주세요.

**입력 예**

```text
용사
1
1
1
1
1
1
```

**출력 예** (오크를 쓰러뜨린 부분)

```text
오크을(를) 쓰러뜨렸다!
경험치 15, 골드 25 + 보너스 7을(를) 얻었다.
레벨 업! Lv.2
```

<details><summary>정답</summary>

```c
void gain_reward(Player *p, const Monster *m)
{
    int bonus = random_range(1, 10);

    p->exp = p->exp + m->exp;
    p->gold = p->gold + m->gold + bonus;
    printf("경험치 %d, 골드 %d + 보너스 %d을(를) 얻었다.\n", m->exp, m->gold, bonus);

    while (p->exp >= p->level * 10)
    {
        p->exp = p->exp - p->level * 10;
        p->level++;
        p->ch.max_hp = p->ch.max_hp + 5;
        p->ch.atk = p->ch.atk + 2;
        p->ch.def = p->ch.def + 1;
        p->ch.hp = p->ch.max_hp;
        printf("레벨 업! Lv.%d\n", p->level);
    }
}
```

이 전투까지 `rand()`는 19번 쓰였습니다(몬스터 고르기 1번, 용사 공격 5번 × 2, 오크 공격 4번 × 2). 20번째 값 5436을 10으로 나눈 나머지 6에 1을 더해 보너스는 7입니다. 골드는 모두 32가 됩니다.

</details>

#### 15. 전투 중 상태 보기

전투 메뉴에 `4.상태`를 더하세요. 고르면 플레이어와 몬스터의 상태를 출력하고, 턴을 쓰지 않고(몬스터가 공격하지 않고) 다시 메뉴를 보여 줍니다.

**입력 예**

```text
용사
1
4
```

**출력 예** (전투 둘째 메뉴까지)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 4.상태 > 4
Lv.1 용사  HP 40/40  공격 10  방어 3
경험치 0/10  골드 0  포션 2개
오크  HP 45/45  공격 10  방어 3

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 4.상태 >
```

<details><summary>정답</summary>

`battle`의 메뉴 문구를 바꾸고, `else` 앞에 가지 하나를 더합니다. 턴을 쓰지 않으므로 잘못된 번호와 같이 `continue`로 몬스터의 공격을 건너뜁니다.

```c
        printf("1.공격 2.포션(%d개) 3.도망 4.상태 > ", p->potion);
        scanf("%d", &menu);
```

```c
        else if (menu == 4)
        {
            print_player(p);
            print_character(&m->ch);
            continue;
        }
        else
        {
            printf("1~4 중에서 고르세요.\n");
            continue;
        }
```

`battle`의 `p`는 이미 `Player *`이므로 `print_player(p)`처럼 `&` 없이 넘깁니다.

</details>

### 보통

#### 16. 포션 상점

마을에 `4.상점`을 더하세요. 메뉴는 `1.사냥 2.상태 3.여관(10골드) 4.상점 5.저장 6.종료`가 됩니다. 상점에서는 포션을 1개 20골드에 팝니다. 살 개수를 입력받아, 골드가 모자라면 필요한 골드를 알려 주고, 0 이하를 입력하면 아무것도 사지 않고 나갑니다.

**입력 예** (28-12 첫 번째 실행에서 만든 `save.txt`가 있는 상태)

```text
4
2
4
1
6
```

**출력 예**

```text
용사의 모험을 이어서 합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.저장 6.종료 > 4
포션 1개 20골드, 가진 골드 25
몇 개 살까요? (0: 취소) > 2
골드가 부족합니다. 40골드가 필요합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.저장 6.종료 > 4
포션 1개 20골드, 가진 골드 25
몇 개 살까요? (0: 취소) > 1
포션 1개를 샀다. 포션 3개, 남은 골드 5

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.저장 6.종료 > 6
게임을 종료합니다.
```

<details><summary>정답</summary>

상수를 하나 더하고, `rest_at_inn` 아래에 `shop` 함수를 넣습니다.

```c
#define POTION_PRICE 20
```

```c
void shop(Player *p)
{
    int count;
    int cost;

    printf("포션 1개 %d골드, 가진 골드 %d\n", POTION_PRICE, p->gold);
    printf("몇 개 살까요? (0: 취소) > ");
    scanf("%d", &count);

    if (count <= 0)
    {
        printf("상점을 나갑니다.\n");
        return;
    }
    cost = count * POTION_PRICE;
    if (cost > p->gold)
    {
        printf("골드가 부족합니다. %d골드가 필요합니다.\n", cost);
        return;
    }
    p->gold = p->gold - cost;
    p->potion = p->potion + count;
    printf("포션 %d개를 샀다. 포션 %d개, 남은 골드 %d\n", count, p->potion, p->gold);
}
```

`main`의 메뉴 문구와 가지를 바꿉니다. 저장과 종료의 번호가 하나씩 밀립니다.

```c
        printf("1.사냥 2.상태 3.여관(%d골드) 4.상점 5.저장 6.종료 > ", INN_PRICE);
        scanf("%d", &menu);
```

```c
        else if (menu == 3)
        {
            rest_at_inn(&hero);
        }
        else if (menu == 4)
        {
            shop(&hero);
        }
        else if (menu == 5)
        {
            if (save_game(&hero))
            {
                printf("저장했습니다.\n");
            }
            else
            {
                printf("저장하지 못했습니다.\n");
            }
        }
        else if (menu == 6)
        {
            printf("게임을 종료합니다.\n");
            break;
        }
        else
        {
            printf("1~6 중에서 고르세요.\n");
        }
```

음수 개수를 막지 않으면 `-1`개를 샀을 때 `cost`가 -20이 되어 골드가 오히려 늘어납니다. 그래서 `count <= 0`을 먼저 걸러 냅니다.

</details>

#### 17. 방어 행동

전투 메뉴에 `4.방어`를 더하세요. 방어를 고르면 이번 턴 몬스터의 공격을 받을 때만 방어력이 두 배가 됩니다. 턴이 끝나면 방어력은 원래대로 돌아옵니다.

**입력 예**

```text
용사
1
4
```

**출력 예** (전투 둘째 메뉴까지)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 4.방어 > 4
용사은(는) 방패를 들었다!
오크의 공격! 용사에게 6 피해

[용사 HP 34/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 4.방어 >
```

<details><summary>정답</summary>

`attack`은 맞는 쪽의 `def`를 읽어 피해를 계산합니다. 그래서 `attack`은 고치지 않고, 몬스터가 공격하기 직전에 방어력을 두 배로 했다가 공격이 끝나면 되돌립니다. 원래 방어력은 턴마다 `base_def`에 기억해 둡니다.

```c
BattleResult battle(Player *p, Monster *m)
{
    int menu;
    int base_def;

    printf("%s이(가) 나타났다!\n", m->ch.name);
    while (1)
    {
        printf("\n[%s HP %d/%d] vs [%s HP %d/%d]\n",
               p->ch.name, p->ch.hp, p->ch.max_hp,
               m->ch.name, m->ch.hp, m->ch.max_hp);
        printf("1.공격 2.포션(%d개) 3.도망 4.방어 > ", p->potion);
        scanf("%d", &menu);
        base_def = p->ch.def;

        if (menu == 1)
        {
            attack(&p->ch, &m->ch);
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else if (menu == 2)
        {
            if (!use_potion(p))
            {
                continue;
            }
        }
        else if (menu == 3)
        {
            if (chance(50))
            {
                printf("무사히 도망쳤다!\n");
                return RESULT_RUN;
            }
            printf("도망치지 못했다!\n");
        }
        else if (menu == 4)
        {
            printf("%s은(는) 방패를 들었다!\n", p->ch.name);
            p->ch.def = base_def * 2;
        }
        else
        {
            printf("1~4 중에서 고르세요.\n");
            continue;
        }

        attack(&m->ch, &p->ch);
        p->ch.def = base_def;
        if (p->ch.hp == 0)
        {
            printf("%s은(는) 쓰러졌다...\n", p->ch.name);
            return RESULT_LOSE;
        }
    }
}
```

방어력 3이 6이 되어 오크의 기본 피해가 `10 - 6` = 4로 줄고, 흔들림 2(18467 % 3)를 더해 6입니다. 방어하지 않았다면 `7 + 2` = 9였습니다. `p->ch.def = base_def;`를 쓰러졌는지 검사하는 `return`보다 위에 두어야, 어느 길로 함수가 끝나도 방어력이 두 배로 남지 않습니다.

</details>

#### 18. 플레이어 레벨에 맞춰 강해지는 몬스터

`spawn_monster`가 플레이어 레벨을 받아, 레벨이 1 오를 때마다 몬스터의 최대 HP +5, 공격 +1, 경험치 +2, 골드 +3이 되게 하세요. 방어는 레벨 2마다 +1입니다. Lv.1이면 표의 값 그대로입니다.

**입력 예** (28-12 첫 번째 실행에서 만든 `save.txt`가 있는 상태)

```text
1
```

**출력 예** (전투 첫 메뉴까지)

```text
용사의 모험을 이어서 합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

[용사 HP 45/45] vs [오크 HP 50/50]
1.공격 2.포션(2개) 3.도망 >
```

<details><summary>정답</summary>

표에서 복사해 온 몬스터를 지역 변수 `m`에 담아 능력치를 올린 뒤 돌려줍니다. 표의 원본은 `const`라 바뀌지 않습니다.

```c
Monster spawn_monster(int level)
{
    Monster m = MONSTER_TABLE[random_range(0, MONSTER_KIND - 1)];
    int up = level - 1;

    m.ch.max_hp = m.ch.max_hp + up * 5;
    m.ch.hp = m.ch.max_hp;
    m.ch.atk = m.ch.atk + up;
    m.ch.def = m.ch.def + up / 2;
    m.exp = m.exp + up * 2;
    m.gold = m.gold + up * 3;
    return m;
}
```

`main`의 호출을 바꿉니다.

```c
            enemy = spawn_monster(hero.level);
```

Lv.2이면 `up`은 1이므로 오크의 최대 HP는 `45 + 5` = 50, 공격은 11, 방어는 `3 + 1 / 2` = 3(정수 나눗셈으로 0을 더함)이 됩니다. 지역 변수 `m`을 돌려주어도 괜찮은 것은 주소가 아니라 구조체 **값**을 복사해 돌려주기 때문입니다.

</details>

#### 19. 저장 슬롯 세 개

저장 파일을 `save1.txt`, `save2.txt`, `save3.txt` 세 개로 나누세요. 시작할 때 불러올 슬롯 번호(새 게임은 0)를 묻고, `4.저장`에서도 저장할 슬롯 번호를 묻습니다.

**입력 예** (첫 번째 실행, 슬롯 파일이 하나도 없는 상태)

```text
2
용사
4
2
5
```

**출력 예**

```text
불러올 슬롯 번호 (1~3, 새 게임은 0) > 2
슬롯 2에 저장된 게임이 없습니다.
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 4
저장할 슬롯 번호 (1~3) > 2
슬롯 2에 저장했습니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

두 번째 실행에서 `2`, `5`를 입력하면 다음과 같이 나옵니다.

```text
불러올 슬롯 번호 (1~3, 새 게임은 0) > 2
용사의 모험을 이어서 합니다.

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

<details><summary>정답</summary>

파일 이름 `"save0.txt"`의 4번 칸(`'0'`)을 슬롯 번호 글자로 바꿉니다. 숫자 1에 `'0'`을 더하면 문자 `'1'`이 됩니다(Chapter 05). `SAVE_FILE`은 더 쓰지 않으므로 지웁니다.

```text
인덱스   0   1   2   3   4   5   6   7   8   9
글자    's' 'a' 'v' 'e' '0' '.' 't' 'x' 't' '\0'
                         ^
                    path[4] = '0' + slot
```

```c
int save_game(const Player *p, int slot)
{
    char path[] = "save0.txt";
    FILE *fp;

    path[4] = (char)('0' + slot);
    fp = fopen(path, "w");
    if (fp == NULL)
    {
        return 0;
    }
    fprintf(fp, "%s\n", p->ch.name);
    fprintf(fp, "%d %d %d %d\n", p->level, p->exp, p->gold, p->potion);
    fprintf(fp, "%d %d %d %d\n", p->ch.hp, p->ch.max_hp, p->ch.atk, p->ch.def);
    fclose(fp);
    return 1;
}

int load_game(Player *p, int slot)
{
    char path[] = "save0.txt";
    FILE *fp;
    int count;

    path[4] = (char)('0' + slot);
    fp = fopen(path, "r");
    if (fp == NULL)
    {
        return 0;
    }
    count = fscanf(fp, "%19s %d %d %d %d %d %d %d %d",
                   p->ch.name, &p->level, &p->exp, &p->gold, &p->potion,
                   &p->ch.hp, &p->ch.max_hp, &p->ch.atk, &p->ch.def);
    fclose(fp);
    return count == 9;
}
```

`main`에 `int slot;`을 선언하고, 불러오는 부분과 저장 가지를 바꿉니다. `&&`는 왼쪽이 거짓이면 오른쪽을 계산하지 않으므로(Chapter 07), 범위 밖 번호로 `load_game`을 부르는 일이 없습니다.

```c
    printf("불러올 슬롯 번호 (1~3, 새 게임은 0) > ");
    scanf("%d", &slot);
    if (slot >= 1 && slot <= 3 && load_game(&hero, slot))
    {
        printf("%s의 모험을 이어서 합니다.\n", hero.ch.name);
    }
    else
    {
        if (slot != 0)
        {
            printf("슬롯 %d에 저장된 게임이 없습니다.\n", slot);
        }
        init_player(&hero);
    }
```

```c
        else if (menu == 4)
        {
            printf("저장할 슬롯 번호 (1~3) > ");
            scanf("%d", &slot);
            if (slot < 1 || slot > 3)
            {
                printf("1~3 중에서 고르세요.\n");
            }
            else if (save_game(&hero, slot))
            {
                printf("슬롯 %d에 저장했습니다.\n", slot);
            }
            else
            {
                printf("저장하지 못했습니다.\n");
            }
        }
```

</details>

#### 20. 쓰러져도 마을에서 다시 시작

전투에서 지면 게임을 끝내지 말고, 가진 골드의 절반(정수 나눗셈)을 잃고 HP가 최대 HP의 절반인 채로 마을에서 다시 시작하게 하세요.

**입력 예** (28-12 첫 번째 실행에서 만든 `save.txt`가 있는 상태)

```text
1
3
3
3
3
1
3
3
3
1
3
3
```

**출력 예** (쓰러진 뒤 부분)

```text
용사은(는) 쓰러졌다...
마을에서 눈을 떴다. 골드 12을(를) 잃었다. HP 22/45

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 >
```

<details><summary>정답</summary>

`main`의 패배 가지만 바꿉니다. `break`가 없어졌으므로 반복이 이어져 마을 메뉴가 다시 나옵니다.

```c
            else if (result == RESULT_LOSE)
            {
                int lost = hero.gold / 2;

                hero.gold = hero.gold - lost;
                hero.ch.hp = hero.ch.max_hp / 2;
                printf("마을에서 눈을 떴다. 골드 %d을(를) 잃었다. HP %d/%d\n",
                       lost, hero.ch.hp, hero.ch.max_hp);
            }
```

입력 예는 Lv.2, 골드 25, 최대 HP 45인 용사가 도망만 고르다가 세 번째 전투에서 쓰러지는 경우입니다. 골드 25의 절반은 `25 / 2` = 12이므로 12를 잃고 13이 남습니다. HP는 `45 / 2` = 22입니다. `lost`는 이 중괄호 안에서만 쓰는 지역 변수입니다.

</details>

#### 21. 전투 기록 파일

전투가 끝날 때마다 `battle_log.txt`에 한 줄씩 기록을 덧붙이세요. 형식은 `Lv.레벨 이름 vs 몬스터 : 결과`이고, 결과는 `승리`, `패배`, `도망` 중 하나입니다. 레벨은 전투할 때의 레벨입니다. 프로그램을 다시 실행해도 앞의 기록이 지워지지 않아야 합니다.

**입력 예** (`battle_log.txt`가 없는 상태)

```text
용사
1
1
1
1
1
1
1
1
1
1
1
1
1
1
5
```

**출력 예** (`battle_log.txt`의 내용)

```text
Lv.1 용사 vs 오크 : 승리
Lv.2 용사 vs 슬라임 : 승리
Lv.2 용사 vs 오크 : 승리
```

<details><summary>정답</summary>

파일 끝에 덧붙이는 모드 `"a"`(Chapter 24)로 엽니다. `"w"`로 열면 열 때마다 내용이 지워져 마지막 전투 하나만 남습니다. `battle` 아래에 함수를 넣습니다.

```c
void write_log(const Player *p, const Monster *m, BattleResult result)
{
    FILE *fp = fopen("battle_log.txt", "a");

    if (fp == NULL)
    {
        return;
    }
    fprintf(fp, "Lv.%d %s vs %s : ", p->level, p->ch.name, m->ch.name);
    if (result == RESULT_WIN)
    {
        fprintf(fp, "승리\n");
    }
    else if (result == RESULT_LOSE)
    {
        fprintf(fp, "패배\n");
    }
    else
    {
        fprintf(fp, "도망\n");
    }
    fclose(fp);
}
```

`main`에서 전투 직후, 보상을 받기 **전**에 부릅니다. 보상 뒤에 부르면 레벨 업한 뒤의 레벨이 기록됩니다.

```c
            result = battle(&hero, &enemy);
            write_log(&hero, &enemy, result);
            if (result == RESULT_WIN)
```

입력 예는 오크(공격 5번), 슬라임(공격 1번), 오크(공격 5번)와 차례로 싸운 뒤 종료합니다. 첫 오크를 이기고 Lv.2가 되었으므로 두 번째, 세 번째 줄은 Lv.2입니다.

</details>

#### 22. 강타 스킬과 MP

플레이어에게 MP(처음 20, 최대 20)를 주고, 전투 메뉴에 `4.강타`를 더하세요. 강타는 MP 5를 쓰고 이번 공격만 공격력이 두 배가 됩니다. MP가 모자라면 턴을 쓰지 않습니다. 여관에서 쉬거나 레벨이 오르면 MP도 가득 찹니다. MP는 저장 파일에도 넣으세요.

**입력 예**

```text
용사
1
4
```

**출력 예** (전투 둘째 메뉴까지)

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
오크이(가) 나타났다!

[용사 HP 40/40] vs [오크 HP 45/45]
1.공격 2.포션(2개) 3.도망 4.강타(MP 20/20) > 4
강타! 용사의 공격! 오크에게 19 피해
오크의 공격! 용사에게 8 피해

[용사 HP 32/40] vs [오크 HP 26/45]
1.공격 2.포션(2개) 3.도망 4.강타(MP 15/20) >
```

<details><summary>정답</summary>

28-14의 표대로 `Player`, `init_player`, `print_player`, `save_game`, `load_game`을 모두 고칩니다. 먼저 상수와 멤버를 더합니다.

```c
#define SKILL_MP 5
```

```c
typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
    int mp;
    int max_mp;
} Player;
```

`init_player`의 마지막에 두 줄, `print_player`의 마지막에 한 줄을 더합니다.

```c
    p->mp = 20;
    p->max_mp = 20;
```

```c
    printf("MP %d/%d\n", p->mp, p->max_mp);
```

`battle`에 `int base_atk;`를 선언하고, 메뉴 문구와 가지를 바꿉니다. 17번의 방어처럼 공격력을 잠시 두 배로 했다가 되돌립니다.

```c
        printf("1.공격 2.포션(%d개) 3.도망 4.강타(MP %d/%d) > ",
               p->potion, p->mp, p->max_mp);
        scanf("%d", &menu);
```

```c
        else if (menu == 4)
        {
            if (p->mp < SKILL_MP)
            {
                printf("MP가 부족합니다.\n");
                continue;
            }
            p->mp = p->mp - SKILL_MP;
            base_atk = p->ch.atk;
            p->ch.atk = base_atk * 2;
            printf("강타! ");
            attack(&p->ch, &m->ch);
            p->ch.atk = base_atk;
            if (m->ch.hp == 0)
            {
                printf("%s을(를) 쓰러뜨렸다!\n", m->ch.name);
                return RESULT_WIN;
            }
        }
        else
        {
            printf("1~4 중에서 고르세요.\n");
            continue;
        }
```

`rest_at_inn`의 `p->ch.hp = p->ch.max_hp;` 아래와 `gain_reward`의 `p->ch.hp = p->ch.max_hp;` 아래에 같은 줄을 더합니다.

```c
    p->mp = p->max_mp;
```

저장 파일의 둘째 줄에 MP 두 개를 더하고, 읽는 개수도 11개로 바꿉니다.

```c
    fprintf(fp, "%d %d %d %d %d %d\n",
            p->level, p->exp, p->gold, p->potion, p->mp, p->max_mp);
```

```c
    count = fscanf(fp, "%19s %d %d %d %d %d %d %d %d %d %d",
                   p->ch.name, &p->level, &p->exp, &p->gold, &p->potion,
                   &p->mp, &p->max_mp,
                   &p->ch.hp, &p->ch.max_hp, &p->ch.atk, &p->ch.def);
    fclose(fp);
    return count == 11;
```

강타의 피해는 `20 - 3` = 17에 흔들림 2를 더한 19입니다. 형식이 바뀌었으므로 예전 `save.txt`는 숫자가 모자라 불러오기에 실패하고 새 게임으로 시작합니다.

</details>

### 어려움

#### 23. 장비 상점과 가방

무기와 방어구를 사서 가방에 넣고, 가방에서 골라 장착하는 기능을 만드세요.

- 물건은 네 가지입니다: 나무검(공격 +2, 20골드), 철검(공격 +5, 60골드), 가죽갑옷(방어 +1, 15골드), 철갑옷(방어 +3, 50골드).
- 가방에는 5개까지 넣을 수 있습니다.
- 무기 하나, 방어구 하나를 장착할 수 있습니다. 장착하면 그만큼 공격이나 방어가 오르고, 같은 종류를 새로 장착하면 앞의 것의 효과는 빠집니다.
- 마을 메뉴는 `1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료`이고, `2.상태`에 장착한 무기와 방어구를 보여 줍니다.
- 가방과 장착 상태도 저장 파일에 넣습니다.
- 시험하기 쉽도록 시작 골드를 100으로 합니다.

**입력 예**

```text
용사
4
1
4
3
5
1
5
2
2
7
```

**출력 예**

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료 > 4
1. 나무검 (공격 +2) 20골드
2. 철검 (공격 +5) 60골드
3. 가죽갑옷 (방어 +1) 15골드
4. 철갑옷 (방어 +3) 50골드
살 물건 번호 (0: 나가기), 가진 골드 100 > 1
나무검을(를) 샀다. 남은 골드 80

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료 > 4
1. 나무검 (공격 +2) 20골드
2. 철검 (공격 +5) 60골드
3. 가죽갑옷 (방어 +1) 15골드
4. 철갑옷 (방어 +3) 50골드
살 물건 번호 (0: 나가기), 가진 골드 80 > 3
가죽갑옷을(를) 샀다. 남은 골드 65

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료 > 5
1. 나무검
2. 가죽갑옷
장착할 번호 (0: 닫기) > 1
나무검을(를) 장착했다. 공격 12  방어 3

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료 > 5
1. 나무검 (장착 중)
2. 가죽갑옷
장착할 번호 (0: 닫기) > 2
가죽갑옷을(를) 장착했다. 공격 12  방어 4

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료 > 2
Lv.1 용사  HP 40/40  공격 12  방어 4
경험치 0/10  골드 65  포션 2개
무기: 나무검  방어구: 가죽갑옷

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.상점 5.가방 6.저장 7.종료 > 7
게임을 종료합니다.
```

<details><summary>정답</summary>

설계부터 정합니다. 물건의 정보(이름, 종류, 효과, 가격)는 바뀌지 않으므로 몬스터처럼 `const` 표에 둡니다. 가방에는 물건 자체가 아니라 **표의 번호**를 넣습니다. 장착은 "가방의 몇 번째 칸을 장착했는지"를 기억하고, 장착하지 않았으면 -1입니다.

```text
ITEM_TABLE                         Player
+---+----------+                   inven       [0][2][ ][ ][ ]  inven_count 2
| 0 | 나무검   |  <-- inven[0]                  |  |
| 1 | 철검     |                   weapon 0 ----+  |   (가방 0번 칸을 무기로)
| 2 | 가죽갑옷 |  <-- inven[1]     armor  1 -------+   (가방 1번 칸을 방어구로)
| 3 | 철갑옷   |
+---+----------+
```

상수와 자료형을 더합니다. `Item` 정의와 `ITEM_TABLE`은 `MONSTER_TABLE` 아래에 둡니다.

```c
#define INVEN_MAX 5
#define ITEM_KIND 4
```

```c
typedef struct
{
    Character ch;
    int level;
    int exp;
    int gold;
    int potion;
    int inven[INVEN_MAX];
    int inven_count;
    int weapon;
    int armor;
} Player;
```

```c
typedef enum
{
    ITEM_WEAPON,
    ITEM_ARMOR
} ItemType;

typedef struct
{
    char name[NAME_LEN];
    ItemType type;
    int power;
    int price;
} Item;

const Item ITEM_TABLE[ITEM_KIND] = {
    { "나무검", ITEM_WEAPON, 2, 20 },
    { "철검", ITEM_WEAPON, 5, 60 },
    { "가죽갑옷", ITEM_ARMOR, 1, 15 },
    { "철갑옷", ITEM_ARMOR, 3, 50 }
};
```

장착한 물건의 이름을 돌려주는 함수를 `print_player` 위에 두고, `print_player`의 마지막에 한 줄을 더합니다. 돌려주는 주소는 전역 표나 문자열 리터럴의 주소이므로 함수가 끝나도 사라지지 않습니다(Chapter 14).

```c
const char *equip_name(const Player *p, int slot)
{
    if (slot == -1)
    {
        return "없음";
    }
    return ITEM_TABLE[p->inven[slot]].name;
}
```

```c
    printf("무기: %s  방어구: %s\n", equip_name(p, p->weapon), equip_name(p, p->armor));
```

`init_player`에서 시작 골드를 100으로 바꾸고 가방을 비웁니다.

```c
    p->gold = 100;
    p->potion = 2;
    p->inven_count = 0;
    p->weapon = -1;
    p->armor = -1;
```

상점, 장착, 가방 함수를 `rest_at_inn` 아래에 넣습니다.

```c
void equipment_shop(Player *p)
{
    int i;
    int choice;
    const Item *item;

    for (i = 0; i < ITEM_KIND; i++)
    {
        printf("%d. %s (%s +%d) %d골드\n", i + 1, ITEM_TABLE[i].name,
               ITEM_TABLE[i].type == ITEM_WEAPON ? "공격" : "방어",
               ITEM_TABLE[i].power, ITEM_TABLE[i].price);
    }
    printf("살 물건 번호 (0: 나가기), 가진 골드 %d > ", p->gold);
    scanf("%d", &choice);
    if (choice < 1 || choice > ITEM_KIND)
    {
        return;
    }

    item = &ITEM_TABLE[choice - 1];
    if (p->gold < item->price)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    if (p->inven_count == INVEN_MAX)
    {
        printf("가방이 가득 찼습니다.\n");
        return;
    }
    p->gold = p->gold - item->price;
    p->inven[p->inven_count] = choice - 1;
    p->inven_count++;
    printf("%s을(를) 샀다. 남은 골드 %d\n", item->name, p->gold);
}

void equip(Player *p, int slot)
{
    const Item *item = &ITEM_TABLE[p->inven[slot]];

    if (item->type == ITEM_WEAPON)
    {
        if (p->weapon != -1)
        {
            p->ch.atk = p->ch.atk - ITEM_TABLE[p->inven[p->weapon]].power;
        }
        p->ch.atk = p->ch.atk + item->power;
        p->weapon = slot;
    }
    else
    {
        if (p->armor != -1)
        {
            p->ch.def = p->ch.def - ITEM_TABLE[p->inven[p->armor]].power;
        }
        p->ch.def = p->ch.def + item->power;
        p->armor = slot;
    }
    printf("%s을(를) 장착했다. 공격 %d  방어 %d\n", item->name, p->ch.atk, p->ch.def);
}

void open_bag(Player *p)
{
    int i;
    int choice;

    if (p->inven_count == 0)
    {
        printf("가방이 비어 있습니다.\n");
        return;
    }
    for (i = 0; i < p->inven_count; i++)
    {
        printf("%d. %s", i + 1, ITEM_TABLE[p->inven[i]].name);
        if (i == p->weapon || i == p->armor)
        {
            printf(" (장착 중)");
        }
        printf("\n");
    }
    printf("장착할 번호 (0: 닫기) > ");
    scanf("%d", &choice);
    if (choice < 1 || choice > p->inven_count)
    {
        return;
    }
    equip(p, choice - 1);
}
```

`main`의 메뉴를 바꿉니다.

```c
        printf("1.사냥 2.상태 3.여관(%d골드) 4.상점 5.가방 6.저장 7.종료 > ", INN_PRICE);
        scanf("%d", &menu);
```

```c
        else if (menu == 4)
        {
            equipment_shop(&hero);
        }
        else if (menu == 5)
        {
            open_bag(&hero);
        }
        else if (menu == 6)
        {
            if (save_game(&hero))
            {
                printf("저장했습니다.\n");
            }
            else
            {
                printf("저장하지 못했습니다.\n");
            }
        }
        else if (menu == 7)
        {
            printf("게임을 종료합니다.\n");
            break;
        }
        else
        {
            printf("1~7 중에서 고르세요.\n");
        }
```

저장하는 공격과 방어에는 장비 효과가 이미 더해져 있습니다. 가방과 장착 정보를 함께 저장하지 않으면, 불러온 뒤 장비는 없는데 능력치만 높은 상태가 됩니다. 그래서 넷째 줄에 가방 칸 수와 장착 칸 번호를, 다섯째 줄에 가방의 물건 번호를 씁니다.

```c
int save_game(const Player *p)
{
    FILE *fp = fopen(SAVE_FILE, "w");
    int i;

    if (fp == NULL)
    {
        return 0;
    }
    fprintf(fp, "%s\n", p->ch.name);
    fprintf(fp, "%d %d %d %d\n", p->level, p->exp, p->gold, p->potion);
    fprintf(fp, "%d %d %d %d\n", p->ch.hp, p->ch.max_hp, p->ch.atk, p->ch.def);
    fprintf(fp, "%d %d %d\n", p->inven_count, p->weapon, p->armor);
    for (i = 0; i < p->inven_count; i++)
    {
        fprintf(fp, "%d ", p->inven[i]);
    }
    fprintf(fp, "\n");
    fclose(fp);
    return 1;
}

int load_game(Player *p)
{
    FILE *fp = fopen(SAVE_FILE, "r");
    int count;
    int i;

    if (fp == NULL)
    {
        return 0;
    }
    count = fscanf(fp, "%19s %d %d %d %d %d %d %d %d %d %d %d",
                   p->ch.name, &p->level, &p->exp, &p->gold, &p->potion,
                   &p->ch.hp, &p->ch.max_hp, &p->ch.atk, &p->ch.def,
                   &p->inven_count, &p->weapon, &p->armor);
    if (count != 12 || p->inven_count < 0 || p->inven_count > INVEN_MAX)
    {
        fclose(fp);
        return 0;
    }
    for (i = 0; i < p->inven_count; i++)
    {
        if (fscanf(fp, "%d", &p->inven[i]) != 1)
        {
            fclose(fp);
            return 0;
        }
    }
    fclose(fp);
    return 1;
}
```

`inven_count`를 읽은 뒤 0부터 `INVEN_MAX` 사이인지 검사합니다. 파일이 망가져 100 같은 값이 들어 있으면, 검사 없이 반복하다가 5칸짜리 배열 `inven` 밖에 값을 쓰게 됩니다.

</details>

#### 24. 던전 맵 탐험

`1.사냥`을 `1.던전`으로 바꾸고, 2차원 배열(Chapter 16)로 만든 던전을 돌아다니게 하세요.

- 지도는 아래와 같고, `@`는 플레이어, `#`은 벽, `.`은 길, `M`은 몬스터, `E`는 출구입니다.
- `w`(위), `s`(아래), `a`(왼쪽), `d`(오른쪽)로 한 칸씩 움직이고, `q`를 누르면 마을로 돌아갑니다.
- 벽으로는 갈 수 없습니다.
- `M` 칸으로 가면 무작위 몬스터와 전투합니다. 이기면 보상을 받고 그 칸으로 들어갑니다. 도망치면 제자리에 남습니다. 지면 게임 오버입니다.
- `E` 칸에 들어가면 보너스 골드 50을 받고 마을로 돌아갑니다.
- 던전에 들어갈 때마다 지도는 처음 모양으로 돌아옵니다.

```text
#######
#@..M.#
#.##..#
#M...E#
#######
```

**입력 예**

```text
용사
1
w
d
q
5
```

**출력 예**

```text
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.던전 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
#######
#@..M.#
#.##..#
#M...E#
#######
이동(w:위 s:아래 a:왼쪽 d:오른쪽 q:마을로) > w
벽입니다.
#######
#@..M.#
#.##..#
#M...E#
#######
이동(w:위 s:아래 a:왼쪽 d:오른쪽 q:마을로) > d
#######
#.@.M.#
#.##..#
#M...E#
#######
이동(w:위 s:아래 a:왼쪽 d:오른쪽 q:마을로) > q
마을로 돌아갑니다.

===== 마을 =====
1.던전 2.상태 3.여관(10골드) 4.저장 5.종료 > 5
게임을 종료합니다.
```

<details><summary>정답</summary>

지도는 문자열 5개를 담는 2차원 `char` 배열입니다. 한 줄이 7글자이고 끝에 `'\0'`이 붙으므로 열 크기는 8입니다. `map[y][x]`에서 `y`는 위에서부터 줄 번호, `x`는 왼쪽부터 칸 번호이고, 시작 위치 `@`는 `map[1][1]`입니다.

```text
        x: 0 1 2 3 4 5 6
y: 0       # # # # # # #
y: 1       # @ . . M . #
y: 2       # . # # . . #
y: 3       # M . . . E #
y: 4       # # # # # # #
```

이동은 "갈 칸"을 먼저 `ny`, `nx`에 계산한 뒤, 그 칸의 글자를 보고 갈 수 있는지 정합니다. 바깥이 모두 벽이므로 배열 범위를 벗어나는 일은 없습니다. 상수를 더하고 `rest_at_inn` 아래에 함수를 넣습니다.

```c
#define MAP_H 5
#define MAP_W 7
#define EXIT_GOLD 50
```

```c
void explore_dungeon(Player *p)
{
    char map[MAP_H][MAP_W + 1] = {
        "#######",
        "#@..M.#",
        "#.##..#",
        "#M...E#",
        "#######"
    };
    int y = 1;
    int x = 1;
    int ny;
    int nx;
    int i;
    char move;
    Monster enemy;
    BattleResult result;

    while (1)
    {
        for (i = 0; i < MAP_H; i++)
        {
            printf("%s\n", map[i]);
        }
        printf("이동(w:위 s:아래 a:왼쪽 d:오른쪽 q:마을로) > ");
        scanf(" %c", &move);

        ny = y;
        nx = x;
        if (move == 'w')
        {
            ny--;
        }
        else if (move == 's')
        {
            ny++;
        }
        else if (move == 'a')
        {
            nx--;
        }
        else if (move == 'd')
        {
            nx++;
        }
        else if (move == 'q')
        {
            printf("마을로 돌아갑니다.\n");
            return;
        }
        else
        {
            printf("w, a, s, d, q 중에서 고르세요.\n");
            continue;
        }

        if (map[ny][nx] == '#')
        {
            printf("벽입니다.\n");
            continue;
        }
        if (map[ny][nx] == 'M')
        {
            enemy = spawn_monster();
            result = battle(p, &enemy);
            if (result == RESULT_LOSE)
            {
                return;
            }
            if (result == RESULT_RUN)
            {
                continue;
            }
            gain_reward(p, &enemy);
        }
        if (map[ny][nx] == 'E')
        {
            p->gold = p->gold + EXIT_GOLD;
            printf("출구를 찾았다! 보너스 골드 %d, 가진 골드 %d\n", EXIT_GOLD, p->gold);
            return;
        }

        map[y][x] = '.';
        map[ny][nx] = '@';
        y = ny;
        x = nx;
    }
}
```

`main`의 메뉴 문구와 1번 가지를 바꿉니다. 전투에서 졌는지는 `explore_dungeon`이 끝난 뒤 HP로 확인합니다.

```c
        printf("1.던전 2.상태 3.여관(%d골드) 4.저장 5.종료 > ", INN_PRICE);
        scanf("%d", &menu);

        if (menu == 1)
        {
            explore_dungeon(&hero);
            if (hero.ch.hp == 0)
            {
                printf("게임 오버\n");
                break;
            }
        }
```

`enemy`와 `result`는 이제 `explore_dungeon` 안에서 쓰므로 `main`에서는 지웁니다. 남겨 두면 쓰지 않는 지역 변수가 있다는 경고 C4101이 나옵니다. `map`은 지역 배열이라 함수를 부를 때마다 초기화 목록의 모양으로 새로 만들어집니다. 그래서 던전에 다시 들어가면 쓰러뜨린 몬스터도 다시 나타납니다. `scanf(" %c", &move)`의 `%c` 앞 빈칸은 앞에서 입력한 엔터를 건너뛰게 합니다(Chapter 06).

</details>

#### 25. 몬스터 데이터 파일과 동적 할당

몬스터 표를 코드에 적지 않고 `monsters.txt` 파일에서 읽어 오세요. 첫 줄은 몬스터 수, 그다음 줄부터 한 줄에 한 마리씩 `이름 HP 공격 방어 경험치 골드`입니다. 몬스터 수만큼 `malloc`으로 배열을 만들고(Chapter 25), 프로그램이 끝날 때 `free`로 돌려줍니다. 파일이 없거나 형식이 틀리면 기본 코드의 `MONSTER_TABLE`을 씁니다.

`monsters.txt` (프로젝트 폴더에 만듭니다)

```text
4
슬라임 20 5 1 5 10
고블린 30 7 2 8 15
오크 45 10 3 15 25
박쥐 15 6 0 4 5
```

**입력 예**

```text
용사
1
```

**출력 예** (전투 첫 메뉴까지)

```text
몬스터 4종을 불러왔습니다.
용사의 이름을 입력하세요 > 용사

===== 마을 =====
1.사냥 2.상태 3.여관(10골드) 4.저장 5.종료 > 1
고블린이(가) 나타났다!

[용사 HP 40/40] vs [고블린 HP 30/30]
1.공격 2.포션(2개) 3.도망 >
```

<details><summary>정답</summary>

몬스터 수를 파일을 읽기 전에는 모르므로 배열 크기를 미리 정할 수 없습니다. 그래서 개수를 읽은 뒤 `malloc`으로 그만큼의 `Monster` 배열을 만듭니다. 배열과 개수는 `spawn_monster`와 `main`이 함께 쓰므로 전역 변수로 둡니다. `MONSTER_TABLE` 아래에 넣습니다.

```c
Monster *monsters = NULL;
int monster_count = 0;
```

```text
monsters (전역 포인터)          힙 영역 (malloc으로 받은 칸)
+----------+                   +--------+--------+--------+--------+
| 주소   --+-----------------> | 슬라임 | 고블린 | 오크   | 박쥐   |
+----------+                   +--------+--------+--------+--------+
monster_count = 4                monsters[0] ...           monsters[3]
```

파일을 읽는 함수를 `spawn_monster` 위에 넣습니다. 파일에는 HP가 하나만 있으므로 읽은 값을 최대 HP에 넣고, HP는 최대 HP와 같게 맞춥니다.

```c
int load_monsters(const char *path)
{
    FILE *fp = fopen(path, "r");
    Monster *m;
    int i;

    if (fp == NULL)
    {
        return 0;
    }
    if (fscanf(fp, "%d", &monster_count) != 1 || monster_count <= 0)
    {
        fclose(fp);
        return 0;
    }

    monsters = (Monster *)malloc(sizeof(Monster) * monster_count);
    if (monsters == NULL)
    {
        fclose(fp);
        return 0;
    }

    for (i = 0; i < monster_count; i++)
    {
        m = &monsters[i];
        if (fscanf(fp, "%19s %d %d %d %d %d", m->ch.name, &m->ch.max_hp,
                   &m->ch.atk, &m->ch.def, &m->exp, &m->gold) != 6)
        {
            free(monsters);
            monsters = NULL;
            fclose(fp);
            return 0;
        }
        m->ch.hp = m->ch.max_hp;
    }
    fclose(fp);
    return 1;
}
```

`spawn_monster`는 파일에서 읽은 배열이 있으면 그것을, 없으면 기본 표를 씁니다.

```c
Monster spawn_monster(void)
{
    if (monsters != NULL)
    {
        return monsters[random_range(0, monster_count - 1)];
    }
    return MONSTER_TABLE[random_range(0, MONSTER_KIND - 1)];
}
```

`main`에서는 `srand` 바로 아래에서 파일을 읽고, `return 0;` 바로 위에서 메모리를 돌려줍니다. 게임 오버와 종료 모두 `break`로 반복문을 빠져나와 이 줄을 지나므로 `free`는 한 곳에만 적으면 됩니다. 파일을 읽지 못해 `monsters`가 `NULL`이어도 `free(NULL)`은 아무 일도 하지 않으므로 안전합니다.

```c
    srand((unsigned int)time(NULL));
    if (load_monsters("monsters.txt"))
    {
        printf("몬스터 %d종을 불러왔습니다.\n", monster_count);
    }
    else
    {
        printf("monsters.txt를 읽지 못해 기본 몬스터를 씁니다.\n");
    }
```

```c
    free(monsters);
    return 0;
}
```

출력 예에서 첫 `rand()` 값 41을 몬스터 수 4로 나눈 나머지는 1이므로, `monsters[1]`인 고블린이 나왔습니다. 몬스터를 더하거나 능력치를 바꿀 때 이제 코드를 다시 빌드하지 않고 `monsters.txt`만 고치면 됩니다.

`monsters.txt`를 메모장으로 만들 때 이름에 한글을 쓴다면, 「다른 이름으로 저장」 창 아래의 인코딩을 「ANSI」로 고르고 저장합니다. 한국어 Windows의 콘솔은 한글을 ANSI(코드 페이지 949) 방식으로 표시하므로, 다른 인코딩으로 저장하면 이름이 깨져 보입니다.

</details>

---

[<< 이전 문서](./27-file-split-header-design.md) / ...

[상위 문서로 돌아가기](./README.md)

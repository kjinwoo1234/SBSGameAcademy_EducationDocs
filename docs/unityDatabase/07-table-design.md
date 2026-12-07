# Chapter 07 게임 DB 설계와 정규화

## 학습 목표

- 게임에 필요한 데이터를 계정, 캐릭터, 아이템, 인벤토리로 나눠 테이블로 적을 수 있다.
- 한 칸에 값 여러 개, 반복되는 열, 같은 내용의 반복이 왜 문제인지 설명하고 테이블을 나눠 고칠 수 있다.
- 1:N 관계와 N:M 관계를 구별하고, N:M 관계를 중간 테이블로 만들 수 있다.
- 설계한 테이블을 글자 그림 설계도로 그리고, `JOIN` 쿼리로 설계가 질문에 답하는지 확인할 수 있다.

## 본문

온라인 Lantern이 있다면 서버에는 계정, 캐릭터, 인벤토리를 담은 데이터베이스가 필요합니다. 그 데이터베이스를 처음부터 설계합니다. 새 데이터베이스 파일 `game.db`를 DB Browser의 **New Database**로 만들고 진행합니다.

### 07-1 게임에 필요한 데이터 적어 보기

테이블을 만들기 전에, 게임이 기억해야 할 것을 말로 적어 봅니다.

- 플레이어는 아이디로 로그인한다. 이것을 **계정**이라고 한다.
- 계정 하나로 캐릭터를 여러 개 만들 수 있다. 캐릭터마다 이름, 직업, 레벨이 있다.
- 아이템마다 이름과 한 칸에 겹쳐 담는 최대 개수가 있다. Chapter 03의 아이템 표와 같다.
- 캐릭터마다 인벤토리 12칸이 있고, 칸마다 어떤 아이템이 몇 개 들어 있다.

이것을 엑셀 표 하나에 모두 적으면 아래처럼 됩니다. 처음 설계해 보면 흔히 이런 모양이 나옵니다.

| login_name | character_name | job | level | items |
|---|---|---|---|---|
| arin01 | 아린 | 전사 | 12 | 작은 물약:3, 사원 열쇠:1 |
| arin01 | 아린부캐 | 마법사 | 3 | |
| doyun | 도윤 | 궁수 | 8 | 금화:40, 작은 물약:1 |

언뜻 보면 한눈에 들어와 편해 보입니다. 이 표에는 문제가 셋 숨어 있습니다. 하나씩 찾아 고쳐 가는 과정을 **정규화**라고 합니다. 정규화는 "데이터를 겹치지 않게, 한 가지 사실은 한 곳에만 두도록 테이블을 나누는 일"입니다.

### 07-2 한 칸에 값 하나

`items` 칸에는 `작은 물약:3, 사원 열쇠:1`처럼 값이 여러 개 들어 있습니다. 이러면 "작은 물약을 가진 캐릭터는 누구인가"를 SQL로 묻기 어렵습니다. `WHERE items = '작은 물약'`은 칸 전체가 정확히 그 글자일 때만 맞으므로 아린도 도윤도 찾지 못합니다. 물약 하나를 쓸 때도 칸의 글자를 잘라 숫자를 고치고 다시 이어 붙여야 합니다.

첫 번째 규칙은 **한 칸에는 값 하나만** 넣는 것입니다. 칸 하나에 묶여 있던 "아이템과 개수"를 행으로 풀어 냅니다.

| character_name | item_name | count |
|---|---|---|
| 아린 | 작은 물약 | 3 |
| 아린 | 사원 열쇠 | 1 |
| 도윤 | 금화 | 40 |
| 도윤 | 작은 물약 | 1 |

이제 "작은 물약을 가진 캐릭터"는 `WHERE item_name = '작은 물약'` 한 줄입니다. 물약 하나를 쓰면 그 행의 `count`만 1 줄이면 됩니다.

### 07-3 반복 열 없애기

07-2 대신 아래처럼 열을 늘리는 방법을 떠올릴 수도 있습니다.

| character_name | item1 | count1 | item2 | count2 | item3 | count3 |
|---|---|---|---|---|---|---|
| 아린 | 작은 물약 | 3 | 사원 열쇠 | 1 | NULL | NULL |
| 도윤 | 금화 | 40 | 작은 물약 | 1 | NULL | NULL |

한 칸에 값은 하나지만, 같은 뜻의 열이 번호만 바꿔 되풀이됩니다. 이런 **반복 열**도 문제입니다. 인벤토리가 12칸이면 열이 24개가 되고, 15칸으로 늘리려면 테이블 모양을 바꿔야 합니다. 대부분의 캐릭터는 몇 칸만 쓰므로 나머지 칸은 NULL로 비어 있습니다. "작은 물약을 가진 캐릭터"를 찾으려면 `item1 = … OR item2 = … OR item3 = …`처럼 열마다 조건을 적어야 합니다.

두 번째 규칙은 **같은 뜻의 열을 번호 붙여 늘리지 않는** 것입니다. 늘어나는 것은 열이 아니라 **행**이어야 합니다. 07-2의 표처럼 칸 하나를 행 하나로 두면, 칸이 몇 개든 테이블 모양은 그대로입니다. 몇 번째 칸인지는 `slot_index` 열로 적습니다.

### 07-4 같은 내용을 여러 번 적지 않기

07-2의 표에는 아직 세 번째 문제가 있습니다. `작은 물약`이라는 이름이 행마다 적혀 있습니다. 기획자가 이름을 `작은 회복 물약`으로 바꾸면, 작은 물약을 가진 모든 캐릭터의 행을 찾아 고쳐야 합니다. 하나라도 빠뜨리면 같은 아이템이 두 이름으로 남습니다. 최대 개수 같은 정보까지 행마다 적으면 사정은 더 나빠집니다.

07-1의 표에서 `login_name`도 같습니다. `arin01`이 캐릭터마다 되풀이되고, 계정을 만든 날짜 같은 계정 정보를 넣으면 그것도 되풀이됩니다.

세 번째 규칙은 **한 가지 사실은 한 테이블에 한 번만** 적는 것입니다. 아이템의 이름과 최대 개수는 `items` 테이블에 한 번만 적고, 인벤토리 행은 아이템의 **아이디**만 가리킵니다. Chapter 06에서 길드 이름을 `guilds`에 두고 캐릭터는 번호만 적은 것과 같은 방법입니다. 계정 정보도 `accounts`로 떼어 냅니다.

| 문제 | 증상 | 고치는 방법 |
|---|---|---|
| 한 칸에 값 여러 개 | `WHERE`로 찾을 수 없고, 고칠 때 글자를 잘라야 한다 | 값 하나를 행 하나로 푼다 |
| 반복 열 | 칸 수가 바뀌면 테이블 모양이 바뀌고, 빈칸이 많다 | 열 대신 행을 늘린다 |
| 같은 내용의 반복 | 한 곳만 고치면 다른 곳과 어긋난다 | 따로 테이블을 만들고 키로 가리킨다 |

### 07-5 1:N 관계

테이블을 나누면 테이블 사이에 **관계**가 생깁니다. 계정과 캐릭터를 보면, 계정 하나에 캐릭터가 여럿 있고, 캐릭터 하나는 계정 하나에만 속합니다. 이런 관계를 **1:N 관계**라고 하고 "일 대 다"라고 읽습니다. Chapter 06의 길드와 캐릭터도 1:N이었습니다.

1:N 관계는 **N 쪽 테이블에 외래 키**를 둡니다. 캐릭터 행마다 "나는 몇 번 계정의 것"이라고 `account_id`로 적습니다. 반대로 계정 테이블에 `character_id` 열을 두면 캐릭터가 여럿일 때 07-3의 반복 열 문제가 다시 생깁니다.

`game.db`의 **Execute SQL** 탭에서 두 테이블을 만듭니다.

```sql
CREATE TABLE accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    login_name TEXT,
    created_at TEXT
);
CREATE TABLE characters (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id INTEGER,
    name TEXT,
    job TEXT,
    level INTEGER,
    FOREIGN KEY (account_id) REFERENCES accounts (id)
);
INSERT INTO accounts (login_name, created_at) VALUES ('arin01', '2027-08-13'), ('doyun', '2027-08-13');
INSERT INTO characters (account_id, name, job, level) VALUES (1, '아린', '전사', 12), (1, '아린부캐', '마법사', 3), (2, '도윤', '궁수', 8);
SELECT a.login_name, c.name, c.level
FROM accounts AS a
INNER JOIN characters AS c ON c.account_id = a.id
ORDER BY c.id;
```

**예상 결과**

| login_name | name | level |
|---|---|---|
| arin01 | 아린 | 12 |
| arin01 | 아린부캐 | 3 |
| doyun | 도윤 | 8 |

#### 명령어 해석

- `created_at TEXT`: SQLite에는 날짜 자료형이 따로 없어서 `'2027-08-13'`처럼 글자로 적는 것이 보통입니다. 연, 월, 일 순서로 적으면 글자 순서와 날짜 순서가 같아 `ORDER BY`로 줄 세울 수 있습니다.
- `account_id`: 캐릭터가 속한 계정의 번호입니다. 아린과 아린부캐는 1번 계정입니다.
- 결과에 `arin01`이 두 번 보이는 것은 JOIN 결과일 뿐이고, 테이블에는 계정 정보가 한 번만 있습니다.

### 07-6 N:M 관계와 중간 테이블

이번에는 캐릭터와 아이템입니다. 캐릭터 하나는 여러 아이템을 가지고, 아이템 하나도 여러 캐릭터가 가집니다. 작은 물약은 아린도 도윤도 가집니다. 양쪽 모두 "여럿"인 이 관계를 **N:M 관계**라고 하고 "다 대 다"라고 읽습니다.

N:M 관계는 어느 한쪽에 외래 키를 둘 수가 없습니다. 캐릭터 테이블에 `item_id`를 두면 아이템을 하나밖에 못 가지고, 아이템 테이블에 `character_id`를 두면 주인이 하나뿐입니다. 그래서 둘 사이에 **중간 테이블**을 하나 더 만들어, "어떤 캐릭터가 어떤 아이템을 가진다"는 사실 하나하나를 행으로 적습니다. 중간 테이블은 양쪽을 가리키는 외래 키 두 개를 가지고, 그 관계에만 있는 정보인 칸 번호와 개수도 함께 적습니다. 인벤토리 칸 테이블 `inventory_slots`가 바로 그 중간 테이블입니다.

한 캐릭터의 같은 칸 번호에 아이템이 둘 들어가면 안 됩니다. "캐릭터 번호와 칸 번호의 **짝**은 겹치면 안 된다"를 기본 키로 걸면 됩니다. 열 두 개를 묶어 기본 키로 만들 때는 열 뒤가 아니라 맨 아래에 **`PRIMARY KEY (열1, 열2)`**로 적습니다.

```sql
CREATE TABLE items (
    id TEXT PRIMARY KEY,
    display_name TEXT,
    max_stack INTEGER
);
CREATE TABLE inventory_slots (
    character_id INTEGER,
    slot_index INTEGER,
    item_id TEXT,
    count INTEGER,
    PRIMARY KEY (character_id, slot_index),
    FOREIGN KEY (character_id) REFERENCES characters (id),
    FOREIGN KEY (item_id) REFERENCES items (id)
);
INSERT INTO items (id, display_name, max_stack) VALUES ('potion_small', '작은 물약', 10), ('coin', '금화', 99), ('temple_key', '사원 열쇠', 1);
INSERT INTO inventory_slots (character_id, slot_index, item_id, count) VALUES (1, 0, 'potion_small', 3), (1, 1, 'temple_key', 1), (3, 0, 'coin', 40), (3, 1, 'potion_small', 1);
```

이어서 아린의 0번 칸에 금화를 하나 더 넣어 봅니다. 앞의 SQL과 따로, 이 한 줄만 실행합니다.

```sql
INSERT INTO inventory_slots (character_id, slot_index, item_id, count) VALUES (1, 0, 'coin', 5);
```

**예상 결과**: `UNIQUE constraint failed: inventory_slots.character_id, inventory_slots.slot_index` 오류가 나고 행은 들어가지 않습니다. 아린의 0번 칸에는 이미 작은 물약이 있기 때문입니다.

#### 명령어 해석

- `items`의 `id TEXT PRIMARY KEY`: 아이템은 번호 대신 Chapter 03과 3D 과정 Chapter 29의 `ItemData.Id`와 같은 `'potion_small'` 같은 글자를 기본 키로 씁니다. 글자도 기본 키가 될 수 있습니다. 게임 코드와 데이터베이스가 같은 아이디를 쓰면 서로 옮기기 쉽습니다.
- `PRIMARY KEY (character_id, slot_index)`: 두 열을 묶은 기본 키입니다. 아린의 0번 칸과 도윤의 0번 칸은 짝이 달라 함께 있을 수 있지만, 아린의 0번 칸은 하나뿐입니다.
- 외래 키 두 개: 없는 캐릭터나 없는 아이템을 가리키는 칸은 들어가지 않습니다.
- 빈 칸은 행을 두지 않습니다. 12칸 가운데 2칸만 쓰면 행도 2개입니다.

| 관계 | 예 | 만드는 법 |
|---|---|---|
| 1:N | 계정과 캐릭터, 길드와 캐릭터 | N 쪽 테이블에 1 쪽을 가리키는 외래 키 |
| N:M | 캐릭터와 아이템 | 양쪽을 가리키는 외래 키 둘을 가진 중간 테이블 |

### 07-7 설계도 그리기

테이블이 넷이 되면 머릿속으로만 기억하기 어렵습니다. 테이블과 열, 어느 열이 어디를 가리키는지를 그림으로 그려 두면 팀원과 함께 보기 좋습니다. 이런 그림을 **설계도**라고 부르겠습니다. 전용 프로그램도 있지만 글자로 그려도 충분합니다. `PK`는 기본 키, `FK`는 외래 키입니다.

```text
accounts                characters                 inventory_slots             items
+----------------+      +-------------------+      +--------------------+      +-----------------+
| PK id          |<--+  | PK id             |<--+  | PK,FK character_id |      | PK id (TEXT)    |
|    login_name  |   +--| FK account_id     |   +--|                    |  +-->|    display_name |
|    created_at  |      |    name           |      | PK    slot_index   |  |   |    max_stack    |
+----------------+      |    job            |      | FK    item_id      |--+   +-----------------+
                        |    level          |      |       count        |
                        +-------------------+      +--------------------+

accounts 1 ──< N characters 1 ──< N inventory_slots N >── 1 items
```

설계도의 아래 줄은 관계만 줄인 것입니다. `1 ──< N`의 갈라진 쪽이 "여럿" 쪽입니다. `characters`와 `items` 사이의 N:M이, 중간 테이블 `inventory_slots`를 사이에 둔 1:N 두 개로 풀린 것이 보입니다.

설계를 마치면 07-5, 07-6의 `CREATE TABLE`을 모은 것이 그대로 이 데이터베이스를 만드는 스크립트가 됩니다. 서버를 새로 만들 때마다 이 스크립트를 실행하면 같은 모양의 데이터베이스가 생깁니다.

### 07-8 설계가 질문에 답하는지 확인하기

설계가 좋은지는 게임이 묻고 싶은 질문에 SQL로 쉽게 답할 수 있는지로 확인합니다. 첫 질문은 "캐릭터마다 인벤토리에 무엇이 있나"입니다. 세 테이블을 `JOIN` 두 번으로 잇습니다.

```sql
SELECT c.name, s.slot_index, i.display_name, s.count
FROM inventory_slots AS s
INNER JOIN characters AS c ON s.character_id = c.id
INNER JOIN items AS i ON s.item_id = i.id
ORDER BY c.id, s.slot_index;
```

**예상 결과**

| name | slot_index | display_name | count |
|---|---|---|---|
| 아린 | 0 | 작은 물약 | 3 |
| 아린 | 1 | 사원 열쇠 | 1 |
| 도윤 | 0 | 금화 | 40 |
| 도윤 | 1 | 작은 물약 | 1 |

#### 명령어 해석

- `FROM inventory_slots AS s`: 중간 테이블에서 출발합니다. 칸 행 하나가 결과 행 하나입니다.
- 첫 `INNER JOIN`은 칸의 `character_id`로 캐릭터 이름을, 둘째 `INNER JOIN`은 칸의 `item_id`로 아이템 이름을 붙입니다. `JOIN`은 이렇게 이어서 여러 번 쓸 수 있습니다.
- `ORDER BY c.id, s.slot_index`: 캐릭터 순서로, 같은 캐릭터 안에서는 칸 순서로 줄 세웁니다.

07-4에서 걱정한 이름 바꾸기도 해 봅니다. `items`의 한 행만 고치면 됩니다.

```sql
UPDATE items SET display_name = '작은 회복 물약' WHERE id = 'potion_small';
SELECT c.name, i.display_name, s.count
FROM inventory_slots AS s
INNER JOIN characters AS c ON s.character_id = c.id
INNER JOIN items AS i ON s.item_id = i.id
WHERE s.item_id = 'potion_small'
ORDER BY c.id;
```

**예상 결과**

| name | display_name | count |
|---|---|---|
| 아린 | 작은 회복 물약 | 3 |
| 도윤 | 작은 회복 물약 | 1 |

`UPDATE`가 바꾼 행은 하나뿐인데, 작은 물약을 가진 모든 캐릭터의 인벤토리에 새 이름이 보입니다. 한 가지 사실을 한 곳에만 둔 덕분입니다.

실습을 마치면 **Write Changes**를 눌러 바뀐 내용을 `game.db` 파일에 저장합니다. Unity 게임 코드가 SQLite 데이터베이스를 열고 SQL을 실행해 인벤토리를 저장하는 방법은 Chapter 08에서 다룹니다.

## 연습문제

### 1. 퀘스트 기록 표 나누기

아래 퀘스트 기록 표에서 07-2~07-4의 세 문제 가운데 무엇이 있는지 찾고, 어떻게 나눌지 테이블 이름과 열을 쓰세요.

| character_name | quest1 | quest2 | quest3 | quest_reward |
|---|---|---|---|---|
| 아린 | 숲의 해골 | 사원 열쇠 찾기 | NULL | 금화 50, 작은 물약 2 |

- 입력: 위 표
- 출력: 찾은 문제 두 가지와, 나눈 테이블 두세 개의 이름과 열
- 조건: 퀘스트 이름과 보상은 `quests` 테이블에 한 번만 적을 것

<details><summary>정답</summary>

`quest1`~`quest3`은 반복 열이고, `quest_reward`는 한 칸에 값이 여러 개입니다. `quests(id PK, name, reward_gold)`, 보상 아이템은 `quest_rewards(quest_id FK, item_id FK, count)`, 깬 기록은 `character_quests(character_id FK, quest_id FK, cleared_at)`로 나눕니다. 캐릭터와 퀘스트는 N:M이라 `character_quests`가 중간 테이블입니다.

</details>

### 2. 계정별 캐릭터 수 세기

계정마다 캐릭터가 몇 개인지 세세요. 캐릭터가 없는 계정도 0개로 나와야 합니다.

- 입력: 07-5까지 만든 테이블. 시험하려면 `INSERT INTO accounts (login_name, created_at) VALUES ('seoa', '2027-08-14');`로 캐릭터 없는 계정을 하나 더 넣습니다
- 출력:

  | login_name | character_count |
  |---|---|
  | arin01 | 2 |
  | doyun | 1 |
  | seoa | 0 |

- 조건: Chapter 06의 `LEFT JOIN`과 `COUNT(열)` 사용

<details><summary>정답</summary>

```sql
SELECT a.login_name, COUNT(c.id) AS character_count FROM accounts AS a LEFT JOIN characters AS c ON c.account_id = a.id GROUP BY a.id ORDER BY a.id;
```

</details>

### 3. 아이템별 전체 수량 합계

게임 전체에 아이템마다 몇 개가 풀려 있는지 많은 순으로 꺼내세요.

- 입력: 07-6까지 넣은 행
- 출력:

  | display_name | total |
  |---|---|
  | 금화 | 40 |
  | 작은 회복 물약 | 4 |
  | 사원 열쇠 | 1 |

- 조건: `inventory_slots`와 `items`를 `INNER JOIN`하고 `SUM`, `GROUP BY` 사용. 07-8의 이름 바꾸기를 한 뒤라 이름이 `작은 회복 물약`입니다

<details><summary>정답</summary>

```sql
SELECT i.display_name, SUM(s.count) AS total FROM inventory_slots AS s INNER JOIN items AS i ON s.item_id = i.id GROUP BY i.id ORDER BY total DESC;
```

세 문제의 공통 원칙은 한 칸에 값 하나, 반복 열 대신 행, 한 가지 사실은 한 곳에 두는 것입니다. 1:N은 N 쪽에 외래 키를 두고, N:M은 중간 테이블로 만듭니다.

</details>

---

[<< 이전 문서](./06-key-join.md) / [다음 문서 >>](./08-unity-sqlite.md)

[상위 문서로 돌아가기](./README.md)

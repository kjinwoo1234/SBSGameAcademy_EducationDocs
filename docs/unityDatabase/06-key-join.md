# Chapter 06 기본 키·외래 키와 JOIN

## 학습 목표

- 같은 값을 가진 행이 둘일 때 생기는 문제를 설명하고, `PRIMARY KEY`로 행마다 겹치지 않는 번호를 붙일 수 있다.
- `AUTOINCREMENT`로 데이터베이스가 번호를 알아서 매기게 할 수 있다.
- `FOREIGN KEY`로 두 테이블을 잇고, 없는 번호를 가리키는 행을 막을 수 있다.
- `INNER JOIN`과 `LEFT JOIN`으로 이어진 두 테이블을 한 결과로 합쳐 보고, 둘의 차이를 설명할 수 있다.

## 본문

이 장도 `lantern.db`를 DB Browser로 열고 **Execute SQL** 탭에서 진행합니다.

### 06-1 같은 번호 두 줄

Chapter 05까지의 `characters` 테이블에는 약점이 있습니다. 아래처럼 이미 있는 `id` 7로 새 행을 넣어 봅니다.

```sql
INSERT INTO characters (id, name, job, level, gold) VALUES (7, '예린2', '전사', 3, 10);
SELECT * FROM characters WHERE id = 7;
```

**예상 결과** (예린의 금화는 Chapter 05 문제 2를 했다면 100)

| id | name | job | level | gold |
|---|---|---|---|---|
| 7 | 예린 | 궁수 | 1 | 100 |
| 7 | 예린2 | 전사 | 3 | 10 |

오류 없이 들어갔습니다. 이제 "7번 캐릭터의 금화에 100을 더하라"는 `UPDATE`를 실행하면 두 행이 함께 바뀝니다.

```sql
UPDATE characters SET gold = gold + 100 WHERE id = 7;
SELECT * FROM characters WHERE id = 7;
```

**예상 결과**: `UPDATE` 한 번에 두 행의 금화가 모두 100씩 늘어 있다.

| id | name | job | level | gold |
|---|---|---|---|---|
| 7 | 예린 | 궁수 | 1 | 200 |
| 7 | 예린2 | 전사 | 3 | 110 |

게임에서 이것은 큰 사고입니다. 아이템을 산 사람과 다른 사람의 금화가 함께 깎이고, 7번 캐릭터의 인벤토리를 불러오면 누구의 것인지 알 수 없습니다. `id`는 "이 행을 다른 행과 구별하는 번호"로 쓰려고 만든 열인데, 테이블은 그 뜻을 모르고 같은 값을 받아 주었습니다. 테이블에 **"이 열은 행마다 달라야 한다"**고 알려 줄 방법이 필요합니다. 이 결과는 기록하지 않습니다. **Revert Changes**로 되돌립니다.

### 06-2 PRIMARY KEY

열 뒤에 **`PRIMARY KEY`**를 붙이면 그 열은 **기본 키**가 됩니다. 기본 키는 행을 하나로 정해 주는 열이라, 같은 값을 두 번 넣을 수 없습니다. 사람으로 치면 주민등록번호처럼, 이름이 같은 두 사람도 번호로는 구별됩니다.

이미 만든 테이블의 열에 기본 키를 나중에 붙이기는 번거로우므로, 테이블을 지우고 새로 만듭니다. 테이블을 통째로 지우는 문은 **`DROP TABLE 테이블`**입니다. 안의 행도 모두 사라지므로 연습용 테이블에만 씁니다.

```sql
DROP TABLE characters;
CREATE TABLE characters (
    id INTEGER PRIMARY KEY,
    name TEXT,
    job TEXT,
    level INTEGER
);
INSERT INTO characters (id, name, job, level) VALUES (1, '아린', '전사', 12);
INSERT INTO characters (id, name, job, level) VALUES (1, '복제', '전사', 1);
```

**예상 결과**: 마지막 `INSERT`에서 `UNIQUE constraint failed: characters.id` 오류가 나고, 아린 한 행만 남는다.

#### 명령어 해석

- `DROP TABLE characters`: 테이블과 안의 행을 모두 지웁니다. Write Changes 전이라면 Revert Changes로 되돌릴 수 있지만, 기록한 뒤에는 되돌릴 수 없습니다.
- `id INTEGER PRIMARY KEY`: `id`가 기본 키입니다. 같은 `id`를 넣으려 하면 데이터베이스가 거절합니다.
- `UNIQUE constraint failed`: "겹치면 안 된다는 규칙을 어겼다"는 뜻입니다. 이렇게 테이블에 걸어 둔 규칙을 **제약 조건**이라고 합니다. 06-1의 사고는 이제 일어날 수 없습니다.
- 이번 테이블은 금화 열을 뺐습니다. 테이블을 잇는 데 금화는 필요 없기 때문입니다.

### 06-3 AUTOINCREMENT

새 캐릭터를 만들 때마다 "지금 가장 큰 번호가 몇이었지" 하고 찾아 1을 더하는 일은 귀찮고, 두 사람이 동시에 만들면 같은 번호를 고를 수도 있습니다. 번호 매기기는 데이터베이스에 맡기는 것이 안전합니다.

SQLite에서 `INTEGER PRIMARY KEY` 열은 `INSERT`에서 빼고 넣으면 데이터베이스가 번호를 알아서 붙입니다. 다만 그대로 두면 지금 남은 가장 큰 번호에 1을 더하므로, 가장 큰 번호의 행을 지운 뒤에는 그 번호를 새 행에 다시 줍니다. 뒤에 **`AUTOINCREMENT`**를 붙이면 지금까지 한 번이라도 쓴 가장 큰 번호보다 1 큰 번호를 붙이므로, 쓴 번호를 다시 쓰지 않습니다. 다음 소절에서 길드 테이블과 함께 쓰므로, 테이블을 한 번 더 새로 만듭니다.

```sql
DROP TABLE characters;
CREATE TABLE characters (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    job TEXT,
    level INTEGER
);
INSERT INTO characters (name, job, level) VALUES ('아린', '전사', 12), ('도윤', '궁수', 8), ('서아', '마법사', 15), ('하준', '전사', 5);
DELETE FROM characters WHERE id = 4;
INSERT INTO characters (name, job, level) VALUES ('민재', '궁수', 15);
SELECT id, name FROM characters;
```

**예상 결과**

| id | name |
|---|---|
| 1 | 아린 |
| 2 | 도윤 |
| 3 | 서아 |
| 5 | 민재 |

#### 명령어 해석

- `INSERT INTO characters (name, job, level)`: 열 목록에서 `id`를 뺐습니다. 1, 2, 3, 4가 차례로 붙습니다.
- 4번 하준을 지운 뒤 넣은 민재는 4번이 아니라 **5번**입니다. `AUTOINCREMENT`가 없었다면 남은 가장 큰 번호 3에 1을 더한 4번이 붙습니다. 지운 캐릭터의 번호를 새 캐릭터가 물려받으면, 옛 번호로 남아 있던 기록이 엉뚱한 캐릭터에 붙을 수 있기 때문입니다.
- 번호가 중간에 비는 것은 정상입니다. 번호는 구별하는 데만 쓰고, 순서나 개수를 뜻한다고 생각하지 않습니다.

### 06-4 테이블 나누기와 FOREIGN KEY

캐릭터마다 소속 길드를 적고 싶습니다. `characters`에 `guild_name TEXT` 열을 두고 `'새벽등불'`처럼 이름을 적을 수도 있습니다. 하지만 그러면 길드 이름을 바꿀 때 소속 캐릭터의 행을 모두 고쳐야 하고, 한 명이라도 `'새벽 등불'`처럼 다르게 적으면 다른 길드가 되어 버립니다.

그래서 길드는 **자기 테이블**을 따로 갖고, 캐릭터는 길드의 **번호만** 적습니다. 길드 이름은 `guilds` 테이블에 딱 한 번만 있으므로, 바꿀 때도 한 행만 고치면 됩니다. 다른 테이블의 기본 키를 가리키는 이런 열을 **외래 키**라고 하고, **`FOREIGN KEY (열) REFERENCES 테이블 (열)`**로 적습니다. 외래 키를 걸어 두면 데이터베이스가 "없는 길드 번호"를 넣지 못하게 막아 줍니다.

캐릭터 테이블을 한 번 더 만들어 길드 번호 열과 외래 키를 붙이고, 길드 테이블도 만듭니다. 가리킬 테이블인 `guilds`를 먼저 만듭니다.

```sql
DROP TABLE characters;
CREATE TABLE guilds (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT
);
CREATE TABLE characters (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    job TEXT,
    level INTEGER,
    guild_id INTEGER,
    FOREIGN KEY (guild_id) REFERENCES guilds (id)
);
INSERT INTO guilds (name) VALUES ('새벽등불'), ('잿빛늑대'), ('은빛서약');
INSERT INTO characters (name, job, level, guild_id) VALUES ('아린', '전사', 12, 1), ('도윤', '궁수', 8, 2), ('서아', '마법사', 15, 1), ('민재', '궁수', 15, NULL);
SELECT * FROM characters;
```

**예상 결과**

| id | name | job | level | guild_id |
|---|---|---|---|---|
| 1 | 아린 | 전사 | 12 | 1 |
| 2 | 도윤 | 궁수 | 8 | 2 |
| 3 | 서아 | 마법사 | 15 | 1 |
| 4 | 민재 | 궁수 | 15 | NULL |

이제 없는 길드 9번을 가리키는 캐릭터를 넣어 보고, 소속 캐릭터가 있는 길드를 지워 봅니다. DB Browser는 오류가 난 문에서 실행을 멈추므로 두 문을 하나씩 실행합니다.

```sql
INSERT INTO characters (name, job, level, guild_id) VALUES ('지유', '마법사', 9, 9);
DELETE FROM guilds WHERE id = 2;
```

**예상 결과**: 두 문 모두 `FOREIGN KEY constraint failed` 오류가 나고 아무것도 바뀌지 않는다.

#### 명령어 해석

- `guild_id INTEGER`: 길드 이름 대신 길드의 `id`를 적는 열입니다. 아린과 서아는 1번 새벽등불, 도윤은 2번 잿빛늑대입니다.
- `NULL`: 민재는 길드가 없습니다. 외래 키 열에 NULL은 "가리키는 것 없음"으로 받아 줍니다.
- `FOREIGN KEY (guild_id) REFERENCES guilds (id)`: `characters.guild_id`의 값은 `guilds.id`에 실제로 있는 값이어야 한다는 제약 조건입니다.
- 길드 2번을 지우면 도윤이 없는 길드를 가리키게 되므로 지우기도 막힙니다. 길드를 지우려면 먼저 소속 캐릭터의 `guild_id`를 바꾸거나 NULL로 만듭니다.

오류가 나지 않고 지유가 들어갔다면 외래 키 검사가 꺼져 있는 것입니다. SQLite는 연결할 때마다 외래 키 검사를 켜야 하는데, DB Browser는 보통 켜 둔 채 엽니다. **Edit Pragmas** 탭의 **Foreign Keys**에 체크가 되어 있는지 확인하고, 꺼져 있으면 켠 뒤 **Save**를 누릅니다. SQL로 `PRAGMA foreign_keys;`를 실행해 `1`이 나오면 켜진 것입니다.

![Database Structure 탭: 1 Tables 아래의 guilds와 characters, 2 characters를 펼쳐 보이는 id와 guild_id 열, 3 Edit Pragmas 탭의 Foreign Keys 체크](./img/06-foreign-key.png)

### 06-5 INNER JOIN

테이블을 나누고 나니, `SELECT * FROM characters`에는 길드 이름 대신 번호만 보입니다. 사람이 읽으려면 두 테이블을 **나란히 붙여** 봐야 합니다. 이 일을 하는 것이 **`JOIN`**입니다. `FROM 테이블A JOIN 테이블B ON 붙일 조건`으로 적고, 조건에 맞는 A의 행과 B의 행을 옆으로 이어 한 행으로 만듭니다.

캐릭터의 `guild_id`와 길드의 `id`가 같은 것끼리 붙여 봅니다. 두 테이블에 같은 이름의 열 `name`이 있으므로 `테이블.열`로 어느 테이블의 열인지 밝힙니다.

```sql
SELECT characters.name, guilds.name
FROM characters
INNER JOIN guilds ON characters.guild_id = guilds.id
ORDER BY characters.id;
```

**예상 결과**

| name | name |
|---|---|
| 아린 | 새벽등불 |
| 도윤 | 잿빛늑대 |
| 서아 | 새벽등불 |

결과 열 이름이 둘 다 `name`이라 헷갈립니다. `AS`로 결과 열에 이름을 붙이고, 긴 테이블 이름에도 `AS c`, `AS g`처럼 짧은 별명을 붙여 줄입니다.

```sql
SELECT c.name AS character_name, g.name AS guild_name
FROM characters AS c
INNER JOIN guilds AS g ON c.guild_id = g.id
ORDER BY c.id;
```

**예상 결과**

| character_name | guild_name |
|---|---|
| 아린 | 새벽등불 |
| 도윤 | 잿빛늑대 |
| 서아 | 새벽등불 |

#### 명령어 해석

- `INNER JOIN guilds ON c.guild_id = g.id`: 캐릭터 행마다, `guild_id`와 `id`가 같은 길드 행을 찾아 옆에 붙입니다.
- `ORDER BY c.id`: 결과 순서는 정해져 있지 않으므로, 캐릭터 번호 순으로 정렬해 예상 결과와 같은 순서로 보이게 합니다.
- `characters AS c`: 이 문 안에서만 쓰는 짧은 별명입니다. 별명을 붙였으면 이 문 안에서는 `characters.name` 대신 `c.name`으로 적습니다.
- 민재는 빠졌습니다. `INNER JOIN`은 **양쪽 모두에 짝이 있는 행만** 남깁니다. 민재는 `guild_id`가 NULL이라 짝이 되는 길드가 없습니다. 은빛서약도 소속 캐릭터가 없어 나오지 않습니다.

`JOIN`한 결과에도 `WHERE`와 `ORDER BY`를 그대로 붙입니다. 새벽등불 길드원을 레벨 높은 순으로 꺼내 봅니다.

```sql
SELECT c.name, c.level
FROM characters AS c
INNER JOIN guilds AS g ON c.guild_id = g.id
WHERE g.name = '새벽등불'
ORDER BY c.level DESC;
```

**예상 결과**

| name | level |
|---|---|
| 서아 | 15 |
| 아린 | 12 |

### 06-6 LEFT JOIN

"모든 캐릭터와 소속 길드, 길드가 없으면 빈칸"처럼 **짝이 없는 행도 보고 싶을 때**는 **`LEFT JOIN`**을 씁니다. `LEFT JOIN`은 왼쪽, 곧 `FROM`에 적은 테이블의 행을 짝이 없어도 모두 남기고, 짝이 없는 오른쪽 칸은 NULL로 채웁니다.

06-5의 둘째 예제에서 `INNER`만 `LEFT`로 바꿔 실행해 봅니다.

```sql
SELECT c.name AS character_name, g.name AS guild_name
FROM characters AS c
LEFT JOIN guilds AS g ON c.guild_id = g.id;
```

**예상 결과**

| character_name | guild_name |
|---|---|
| 아린 | 새벽등불 |
| 도윤 | 잿빛늑대 |
| 서아 | 새벽등불 |
| 민재 | NULL |

어느 테이블을 왼쪽에 두느냐에 따라 남는 쪽이 달라집니다. 길드를 왼쪽에 두고, Chapter 05의 `GROUP BY`로 길드마다 길드원 수를 셉니다. 길드원이 없는 은빛서약도 0명으로 나와야 합니다.

```sql
SELECT g.name AS guild_name, COUNT(c.id) AS members
FROM guilds AS g
LEFT JOIN characters AS c ON c.guild_id = g.id
GROUP BY g.id
ORDER BY g.id;
```

**예상 결과**

| guild_name | members |
|---|---|
| 새벽등불 | 2 |
| 잿빛늑대 | 1 |
| 은빛서약 | 0 |

#### 명령어 해석

- `FROM guilds AS g LEFT JOIN characters AS c`: 길드가 왼쪽이라 길드 세 행은 모두 남습니다. 은빛서약에는 짝이 없어 `c`의 칸이 모두 NULL인 행이 하나 생깁니다.
- `COUNT(c.id)`: `COUNT(*)`와 달리 **NULL이 아닌 값만** 셉니다. 은빛서약의 행은 `c.id`가 NULL이라 0이 됩니다. `COUNT(*)`로 세면 행이 하나 있으므로 1이 나와 틀립니다.
- `GROUP BY g.id`: 길드 번호로 묶습니다. 이름이 같은 길드가 둘 생겨도 번호로는 구별됩니다.

| 방법 | 남는 행 | 짝이 없을 때 | 이럴 때 |
|---|---|---|---|
| `INNER JOIN` | 양쪽 모두 짝이 있는 행 | 그 행이 빠진다 | 길드원 목록처럼 짝이 있는 것만 볼 때 |
| `LEFT JOIN` | 왼쪽 테이블의 모든 행 | 오른쪽 칸이 NULL | 길드 없는 캐릭터, 길드원 0명인 길드까지 볼 때 |

여기까지 실행했으면 **Write Changes**를 눌러 기록해 둡니다. 연습문제는 이 두 테이블로 풉니다.

## 연습문제

### 1. 기본 키 중복 실패

아래 두 `INSERT` 가운데 어느 것이 실패하는지, 그 이유가 무엇인지 쓰세요.

```sql
INSERT INTO guilds (id, name) VALUES (3, '붉은방패');
INSERT INTO guilds (name) VALUES ('붉은방패');
```

- 입력: 06-4까지 마친 `guilds`
- 출력: 실패하는 문과 오류 이름, 성공한 문으로 들어간 길드의 `id`
- 조건: 06-2, 06-3 기준

<details><summary>정답</summary>

첫 문이 `UNIQUE constraint failed: guilds.id`로 실패합니다. 3번은 은빛서약이 이미 쓰고 있습니다. 둘째 문은 `id`를 데이터베이스가 정하므로 4번으로 들어갑니다.

</details>

### 2. 길드원 이름과 길드 이름

길드가 있는 캐릭터만, 캐릭터 이름, 직업, 길드 이름을 캐릭터 이름 가나다순으로 꺼내세요.

- 입력: 06-4까지 마친 두 테이블
- 출력:
  | name | job | guild_name |
  |---|---|---|
  | 도윤 | 궁수 | 잿빛늑대 |
  | 서아 | 마법사 | 새벽등불 |
  | 아린 | 전사 | 새벽등불 |
- 조건: `INNER JOIN`과 테이블 별명 사용

<details><summary>정답</summary>

```sql
SELECT c.name, c.job, g.name AS guild_name FROM characters AS c INNER JOIN guilds AS g ON c.guild_id = g.id ORDER BY c.name;
```

</details>

### 3. 길드원 수 다시 세기

민재를 은빛서약에 가입시킨 뒤, 길드마다 길드원 수를 다시 세세요.

- 입력: 06-6까지 마친 두 테이블
- 출력:
  | guild_name | members |
  |---|---|
  | 새벽등불 | 2 |
  | 잿빛늑대 | 1 |
  | 은빛서약 | 1 |
- 조건: `UPDATE`로 민재의 `guild_id`를 바꿀 것. 은빛서약의 번호는 `guilds`를 `SELECT`해서 확인할 것

<details><summary>정답</summary>

`SELECT * FROM guilds;`로 은빛서약이 3번인 것을 확인하고 `UPDATE characters SET guild_id = 3 WHERE name = '민재';` 다음 06-6의 `LEFT JOIN ... GROUP BY` 문을 다시 실행합니다. 문제 1의 둘째 문을 실행했다면 붉은방패 0명 행이 하나 더 나옵니다.

행을 구별하는 열에는 `PRIMARY KEY`, 다른 테이블을 가리키는 열에는 `FOREIGN KEY`를 겁니다. 짝이 있는 것만 보려면 `INNER JOIN`, 한쪽을 모두 남기려면 `LEFT JOIN`입니다.

</details>

---

[<< 이전 문서](./05-insert-update-delete.md) / [다음 문서 >>](./07-table-design.md)

[상위 문서로 돌아가기](./README.md)

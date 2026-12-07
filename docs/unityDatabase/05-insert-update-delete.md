# Chapter 05 INSERT·UPDATE·DELETE

## 학습 목표

- `INSERT`, `UPDATE`, `DELETE`로 테이블에 행을 넣고, 고치고, 지울 수 있다.
- `WHERE` 없는 `UPDATE`, `DELETE`가 왜 위험한지 설명하고, 실행 전에 같은 조건의 `SELECT`로 확인하는 습관을 들일 수 있다.
- DB Browser에서 바꾼 내용이 Write Changes 전까지 파일에 들어가지 않는다는 것을 알고, 저장하거나 되돌릴 수 있다.
- `COUNT`, `SUM`, `AVG`와 `GROUP BY`로 행 여러 개를 숫자 하나로 모을 수 있다.

## 본문

이 장은 Chapter 04에서 만든 `lantern.db`의 `characters` 테이블을 이어서 씁니다. DB Browser에서 **Open Database**로 `lantern.db`를 열고 **Execute SQL** 탭에서 진행합니다.

### 05-1 INSERT

Chapter 04에서는 Browse Data 탭에서 손으로 칸을 채웠습니다. 게임 서버라면 새 캐릭터가 생길 때마다 프로그램이 행을 넣어야 하므로 SQL로 넣는 방법이 필요합니다. 행을 넣는 문은 **`INSERT INTO 테이블 (열들) VALUES (값들)`**입니다. 열 목록과 값 목록은 같은 순서로 하나씩 짝을 짓습니다.

새 궁수 예린을 넣고, 들어갔는지 바로 꺼내 봅니다. 두 문을 하나씩 실행합니다. 한 문만 실행하려면 그 줄에 커서를 두고 **Execute current line** 버튼을 누르거나 `Shift + F5`를 누릅니다. **Execute all**로 여러 문을 한꺼번에 실행하면 결과 칸에는 마지막 문의 결과만 보입니다.

```sql
INSERT INTO characters (id, name, job, level, gold) VALUES (7, '예린', '궁수', 1, 0);
SELECT * FROM characters WHERE id = 7;
```

**예상 결과**

| id | name | job | level | gold |
|---|---|---|---|---|
| 7 | 예린 | 궁수 | 1 | 0 |

열 목록에서 빠진 열에는 **NULL**이 들어갑니다. NULL은 "값이 없음"을 뜻하는 특별한 표시로, 0이나 빈 글자와는 다릅니다. C#의 `null`과 같은 생각입니다.

```sql
INSERT INTO characters (id, name, job) VALUES (8, '태오', '전사');
SELECT * FROM characters WHERE id = 8;
```

**예상 결과**

| id | name | job | level | gold |
|---|---|---|---|---|
| 8 | 태오 | 전사 | NULL | NULL |

`VALUES` 뒤에 괄호 묶음을 쉼표로 이으면 한 번에 여러 행을 넣습니다.

```sql
INSERT INTO characters (id, name, job, level, gold) VALUES (9, '나래', '마법사', 3, 30), (10, '건우', '전사', 4, 70);
SELECT id, name FROM characters WHERE id >= 7;
```

**예상 결과**

| id | name |
|---|---|
| 7 | 예린 |
| 8 | 태오 |
| 9 | 나래 |
| 10 | 건우 |

#### 명령어 해석

- `INSERT INTO characters`: 어느 테이블에 넣을지입니다.
- `(id, name, job, level, gold)`: 값을 넣을 열입니다. 적지 않은 열은 NULL이 됩니다.
- `VALUES (7, '예린', '궁수', 1, 0)`: 위 열 순서대로 짝지어 들어갑니다. 글자는 작은따옴표, 숫자는 그대로입니다.
- 값 개수가 열 개수와 다르면 `5 values for 3 columns` 같은 오류가 나고 아무 행도 들어가지 않습니다.

### 05-2 UPDATE

이미 있는 행의 값을 고치는 문은 **`UPDATE 테이블 SET 열 = 값 WHERE 조건`**입니다. `WHERE`로 고를 행을 정하고, `SET`으로 바꿀 값을 적습니다. 도윤이 퀘스트를 깨서 금화가 500이 되었다고 합시다.

```sql
UPDATE characters SET gold = 500 WHERE id = 2;
SELECT name, gold FROM characters WHERE id = 2;
```

**예상 결과**

| name | gold |
|---|---|
| 도윤 | 500 |

`SET`에는 지금 값을 써서 계산한 값을 넣을 수도 있고, 쉼표로 나눠 여러 열을 한 번에 바꿀 수도 있습니다. 아린이 레벨이 하나 오르고 금화 50을 썼습니다.

```sql
UPDATE characters SET level = level + 1, gold = gold - 50 WHERE id = 1;
SELECT name, level, gold FROM characters WHERE id = 1;
```

**예상 결과**

| name | level | gold |
|---|---|---|
| 아린 | 13 | 300 |

#### 명령어 해석

- `SET gold = 500`: `gold` 열에 500을 넣습니다. 여기의 `=`는 C#의 대입과 같습니다. `WHERE`의 `=`가 "같다"인 것과 자리로 구별합니다.
- `level = level + 1`: 그 행의 지금 `level`에 1을 더한 값을 다시 넣습니다. C#의 `level += 1`과 같은 뜻이지만 SQL에는 `+=`가 없습니다.
- `WHERE id = 1`: 고칠 행을 고릅니다. 조건에 맞는 행이 여럿이면 **모두** 바뀝니다.

05-1에서 넣은 태오는 레벨과 금화가 NULL이었습니다. 시작값으로 채워 둡니다.

```sql
UPDATE characters SET level = 1, gold = 0 WHERE id = 8;
```

### 05-3 DELETE

행을 지우는 문은 **`DELETE FROM 테이블 WHERE 조건`**입니다. 건우의 계정이 탈퇴했다고 합시다.

```sql
DELETE FROM characters WHERE id = 10;
SELECT id, name FROM characters WHERE id >= 7;
```

**예상 결과**

| id | name |
|---|---|
| 7 | 예린 |
| 8 | 태오 |
| 9 | 나래 |

#### 명령어 해석

- `DELETE FROM characters`: 어느 테이블에서 지울지입니다. `DELETE` 뒤에 열 이름은 적지 않습니다. 행을 통째로 지우기 때문입니다.
- `WHERE id = 10`: 지울 행을 고릅니다. 행 안의 값 하나만 비우고 싶다면 `DELETE`가 아니라 `UPDATE … SET 열 = NULL`을 씁니다.

| 하고 싶은 일 | 문 | 모양 |
|---|---|---|
| 행 넣기 | `INSERT` | `INSERT INTO 테이블 (열들) VALUES (값들)` |
| 값 고치기 | `UPDATE` | `UPDATE 테이블 SET 열 = 값 WHERE 조건` |
| 행 지우기 | `DELETE` | `DELETE FROM 테이블 WHERE 조건` |
| 행 꺼내 보기 | `SELECT` | `SELECT 열들 FROM 테이블 WHERE 조건` |

### 05-4 WHERE 없는 UPDATE와 DELETE

`UPDATE`와 `DELETE`의 `WHERE`는 빼도 문법 오류가 아닙니다. 빼면 "조건 없음", 곧 **모든 행**이 대상이 됩니다. 실제로 어떤 일이 생기는지 일부러 해 봅니다. 그 전에 위쪽 도구 모음의 **Write Changes** 버튼을 누르거나 `Ctrl + S`를 눌러 05-1부터 05-3까지의 변경을 파일에 기록해 둡니다. 기록하지 않으면 아래에서 되돌릴 때 이 변경까지 함께 사라집니다. 이 버튼이 하는 일은 05-5에서 자세히 봅니다.

아래 문은 도윤의 금화만 0으로 만들려다 `WHERE`를 깜빡한 경우입니다.

```sql
UPDATE characters SET gold = 0;
SELECT name, gold FROM characters;
```

**예상 결과**: `UPDATE` 줄을 실행하면 메시지 칸에 `9 rows affected`처럼 바뀐 행이 9개라고 나오고, `SELECT` 줄을 실행하면 아홉 명의 금화가 모두 0으로 보인다.

게임 서버에서 이런 일이 일어나면 모든 플레이어의 금화가 한순간에 사라집니다. 실제 게임 회사에서도 종종 사고가 나는 실수입니다. 지금은 아직 파일에 쓰지 않았으므로 되돌릴 수 있습니다. 위쪽의 **Revert Changes** 버튼을 누르고 확인 창에서 **Yes**를 누른 뒤, 다시 `SELECT name, gold FROM characters;`를 실행하면 금화가 원래대로 돌아와 있습니다. 왜 되돌릴 수 있는지는 05-5에서 봅니다.

![Write Changes와 Revert Changes 버튼: 1 위쪽 도구 모음의 Write Changes, 2 그 옆의 Revert Changes, 3 Revert Changes를 누르면 뜨는 확인 창](./img/05-revert-changes.png)

사고를 막는 습관은 간단합니다. `UPDATE`나 `DELETE`를 실행하기 **전에, 같은 `WHERE`로 `SELECT`를 먼저 실행**해 어떤 행이 바뀔지 눈으로 확인합니다.

```sql
SELECT * FROM characters WHERE job = '전사' AND level < 5;
```

결과가 원하는 행만 나왔다면, 그때 `SELECT *`를 `UPDATE characters SET …`나 `DELETE`로 바꿔 실행합니다. 메시지 칸에 나오는 "바뀐 행 수"가 방금 본 행 수와 같은지도 확인합니다.

### 05-5 변경 저장 Write Changes

DB Browser에서 SQL로 바꾼 내용은 곧바로 `lantern.db` 파일에 들어가지 않습니다. DB Browser가 바뀐 내용을 따로 쥐고 있다가, **Write Changes**를 누르면 그때 한꺼번에 파일에 기록합니다. **Revert Changes**를 누르면 쥐고 있던 변경을 버리고 마지막으로 기록한 상태로 돌아갑니다. 05-4에서 금화를 되돌릴 수 있었던 이유입니다.

이렇게 여러 변경을 하나로 묶어, **모두 기록하거나 모두 버리는** 단위를 **트랜잭션**이라고 합니다. 트랜잭션을 끝내고 기록하는 일을 **커밋**(Commit), 버리는 일을 **롤백**(Rollback)이라고 합니다. Write Changes가 커밋, Revert Changes가 롤백입니다.

| 버튼 | 하는 일 |
|---|---|
| Write Changes | 지금까지의 변경을 파일에 기록한다. 단축키 `Ctrl + S` |
| Revert Changes | 마지막 기록 뒤의 변경을 모두 버린다 |

트랜잭션이 왜 중요한지는 아이템 거래를 생각하면 알 수 있습니다. 아린이 도윤에게 금화 100을 건넨다면 "아린 −100"과 "도윤 +100" 두 `UPDATE`가 필요합니다. 첫 문만 실행되고 서버가 꺼지면 금화 100이 허공으로 사라집니다. 두 문을 한 트랜잭션으로 묶으면 둘 다 기록되거나 둘 다 버려지므로 이런 일이 생기지 않습니다. 게임 코드에서 트랜잭션을 직접 여닫는 방법은 Chapter 08에서 다룹니다.

05-4에서 실험 전에 Write Changes를 누른 것도 05-1부터 05-3까지의 변경을 지키기 위해서였습니다. Write Changes를 누르지 않고 DB Browser를 닫으면 저장할지 묻는 창이 뜹니다. 여기서 저장하지 않으면 이번에 바꾼 내용은 모두 사라집니다.

> **주의**: Write Changes를 누르지 않은 상태에서는 Unity 같은 다른 프로그램이 이 파일을 열어도 바뀐 내용이 보이지 않고, 파일이 잠겨 다른 프로그램이 쓰지 못하기도 합니다. 다른 프로그램과 함께 쓸 때는 Write Changes를 먼저 누르거나 DB Browser를 닫습니다.

### 05-6 집계 함수 COUNT·SUM·AVG

운영자는 "캐릭터가 모두 몇 명인가", "금화가 게임 전체에 얼마나 풀려 있나"처럼 행 하나가 아니라 **행 여러 개를 모은 숫자**를 자주 묻습니다. 이렇게 여러 행을 값 하나로 모으는 함수를 **집계 함수**라고 합니다.

| 함수 | 결과 |
|---|---|
| `COUNT(*)` | 행 개수 |
| `SUM(열)` | 그 열의 합 |
| `AVG(열)` | 그 열의 평균 |
| `MAX(열)`, `MIN(열)` | 가장 큰 값, 가장 작은 값 |

아래를 하나씩 실행해 봅니다. 지금 테이블에는 05-3까지 마친 아홉 명이 있습니다.

```sql
SELECT COUNT(*) FROM characters;
SELECT SUM(gold) FROM characters;
SELECT MAX(level), MIN(level) FROM characters;
```

**예상 결과** (세 문을 하나씩 실행한 결과)

| COUNT(*) |
|---|
| 9 |

| SUM(gold) |
|---|
| 2540 |

| MAX(level) | MIN(level) |
|---|---|
| 15 | 1 |

평균은 소수가 길게 나오므로 **`ROUND(값, 자릿수)`**로 반올림하고, 결과 열에 **`AS 이름`**으로 읽기 쉬운 이름을 붙입니다. `WHERE`를 붙이면 조건에 맞는 행만 모읍니다.

```sql
SELECT ROUND(AVG(level), 1) AS avg_level FROM characters;
SELECT COUNT(*) AS cnt, SUM(gold) AS total_gold FROM characters WHERE job = '전사';
```

**예상 결과**

| avg_level |
|---|
| 7.8 |

| cnt | total_gold |
|---|---|
| 3 | 340 |

#### 명령어 해석

- `COUNT(*)`: `*`는 "행 전체"입니다. 값이 NULL인지와 상관없이 행을 셉니다.
- `ROUND(AVG(level), 1)`: 평균 7.777…을 소수 첫째 자리까지 반올림합니다. 함수 안에 함수를 넣을 수 있습니다.
- `AS avg_level`: 결과 열의 이름입니다. 테이블은 바뀌지 않습니다. C# 코드에서 결과를 열 이름으로 읽을 때도 이 이름을 씁니다.
- `WHERE job = '전사'`: 전사 셋, 아린 300, 하준 40, 태오 0만 모아 합이 340입니다.

### 05-7 GROUP BY 맛보기

"직업별로 몇 명인가"처럼 **무리마다** 모은 값을 보고 싶을 때는 **`GROUP BY 열`**을 붙입니다. 그 열의 값이 같은 행끼리 한 무리로 묶고, 집계 함수는 무리마다 따로 계산됩니다.

```sql
SELECT job, COUNT(*) AS cnt FROM characters GROUP BY job;
```

**예상 결과**

| job | cnt |
|---|---|
| 궁수 | 3 |
| 마법사 | 3 |
| 전사 | 3 |

평균 레벨과 금화 합계를 함께 내고, 금화가 많은 직업부터 줄 세워 봅니다.

```sql
SELECT job, COUNT(*) AS cnt, ROUND(AVG(level), 1) AS avg_level, SUM(gold) AS total_gold
FROM characters
GROUP BY job
ORDER BY total_gold DESC;
```

**예상 결과**

| job | cnt | avg_level | total_gold |
|---|---|---|---|
| 마법사 | 3 | 9.0 | 1190 |
| 궁수 | 3 | 8.0 | 1010 |
| 전사 | 3 | 6.3 | 340 |

#### 명령어 해석

- `GROUP BY job`: `job` 값이 같은 행을 한 무리로 묶습니다. 결과는 무리 하나에 한 행입니다.
- `SELECT job, …`: 묶은 열인 `job`과 집계 함수만 적습니다. `name`처럼 무리 안에서 행마다 다른 열을 적으면 어느 행의 이름을 보여 줘야 할지 정해지지 않습니다.
- `ORDER BY total_gold DESC`: `AS`로 붙인 이름으로 줄 세울 수 있습니다.
- SQL은 한 문을 여러 줄에 나눠 적어도 됩니다. `;`까지가 한 문입니다.

지금 테이블은 같은 `id`를 가진 행을 두 번 넣어도 막지 못합니다. `id` 열에 아무 규칙도 정하지 않았기 때문입니다. 행을 확실히 구별하는 방법은 Chapter 06에서 다룹니다. 마지막으로 **Write Changes**를 눌러 둡니다.

## 연습문제

### 1. 마법사 추가와 확인

새 마법사 `유나`를 `id` 11, 레벨 2, 금화 15로 넣고, 마법사만 레벨 높은 순으로 꺼내 확인하세요.

- 입력: 05-3까지 마친 `characters`
- 출력:
  | name | level |
  |---|---|
  | 서아 | 15 |
  | 지유 | 9 |
  | 나래 | 3 |
  | 유나 | 2 |
- 조건: `INSERT` 한 문, `SELECT … WHERE … ORDER BY` 한 문

<details><summary>정답</summary>

```sql
INSERT INTO characters (id, name, job, level, gold) VALUES (11, '유나', '마법사', 2, 15);
SELECT name, level FROM characters WHERE job = '마법사' ORDER BY level DESC;
```

</details>

### 2. 저레벨 금화 지급

레벨 5 이하인 캐릭터 모두에게 금화 100을 더하세요. 실행 전에 대상이 누구인지 먼저 확인하세요.

- 입력: 문제 1까지 마친 `characters`
- 출력: 먼저 실행한 확인 결과에 하준, 예린, 태오, 나래, 유나 다섯 명. 바꾼 뒤 이들의 금화가 각각 100씩 늘어남
- 조건: 같은 `WHERE`로 `SELECT`를 먼저 실행한 뒤 `UPDATE`. `gold = gold + 100` 모양 사용

<details><summary>정답</summary>

```sql
SELECT * FROM characters WHERE level <= 5;
UPDATE characters SET gold = gold + 100 WHERE level <= 5;
```

`SELECT`로 다섯 명을 확인한 뒤 `UPDATE`를 실행하고, 메시지 칸의 바뀐 행 수가 5인지 봅니다.

`UPDATE`, `DELETE`는 같은 조건의 `SELECT`로 먼저 확인하고, 다 됐으면 Write Changes로 기록합니다. 잘못했으면 기록 전에 Revert Changes로 되돌립니다.

</details>

### 3. 직업별 고레벨 인원

직업별로 레벨 10 이상인 캐릭터가 몇 명인지 세세요.

- 입력: 문제 2까지 마친 `characters`
- 출력:
  | job | cnt |
  |---|---|
  | 궁수 | 1 |
  | 마법사 | 1 |
  | 전사 | 1 |
- 조건: `WHERE`와 `GROUP BY`를 함께 쓸 것. `WHERE`는 `GROUP BY`보다 앞에 온다

<details><summary>정답</summary>

```sql
SELECT job, COUNT(*) AS cnt FROM characters WHERE level >= 10 GROUP BY job;
```

먼저 `WHERE`로 레벨 10 이상만 남기고, 남은 행을 직업으로 묶어 셉니다.

</details>

---

[<< 이전 문서](./04-relational-db-select.md) / [다음 문서 >>](./06-key-join.md)

[상위 문서로 돌아가기](./README.md)

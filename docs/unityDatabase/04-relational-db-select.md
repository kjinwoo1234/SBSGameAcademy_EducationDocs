# Chapter 04 관계형 데이터베이스와 SELECT

## 학습 목표

- 파일 저장만으로는 어려운 일을 예로 들고, 데이터베이스가 그 일을 어떻게 맡는지 설명할 수 있다.
- 테이블, 행, 열, 자료형을 구분하고 `CREATE TABLE`로 테이블을 만들 수 있다.
- DB Browser for SQLite로 데이터베이스 파일을 만들고 SQL을 실행할 수 있다.
- `SELECT`에 `WHERE`, `ORDER BY`, `LIMIT`을 붙여 원하는 행만 원하는 순서로 꺼낼 수 있다.

## 본문

### 04-1 파일 저장의 한계

Chapter 02에서 플레이어 한 명의 진행 상황을 JSON 파일 하나에 저장했습니다. 혼자 하는 게임은 이것으로 충분합니다. 그런데 온라인 게임의 서버라고 생각해 보면 사정이 달라집니다. 플레이어가 만 명이면 저장 파일도 만 개입니다.

이때 운영자가 "레벨 10 이상인 전사를 레벨 높은 순으로 열 명"을 알고 싶다면, 프로그램은 파일 만 개를 하나씩 열어 JSON을 해석하고, 조건에 맞는 것을 골라 다시 정렬해야 합니다. 질문이 바뀔 때마다 이런 코드를 새로 짜야 합니다. 또 두 사람이 같은 순간에 같은 파일을 고치면, 나중에 저장한 쪽이 앞사람의 변경을 덮어써 버립니다. 아이템을 주고받는 도중에 서버가 꺼지면 한쪽 파일만 바뀐 채 남을 수도 있습니다.

이런 일을 잘하도록 만든 프로그램이 **데이터베이스**입니다. 데이터베이스는 데이터를 정해진 모양의 **표**로 보관하고, "이런 조건의 행을 이런 순서로 달라"는 **질문**을 받으면 알아서 찾아 줍니다. 여러 프로그램이 동시에 고쳐도 엉키지 않게 차례를 정리하는 일도 맡습니다. 데이터베이스에 보내는 질문은 **SQL**이라는 약속된 말로 적습니다. SQL은 "구조화된 질의 언어"의 줄임말이고, "에스큐엘" 또는 "시퀄"이라고 읽습니다.

데이터베이스 프로그램은 여러 가지가 있습니다. 큰 서버용으로는 MySQL, PostgreSQL 같은 것이 있고, 이 과정은 **SQLite**를 씁니다. SQLite는 데이터베이스 하나를 **파일 하나**에 담는 작은 데이터베이스라, 설치할 서버 없이 바로 쓸 수 있고 Chapter 08에서 Unity 게임 안에도 넣을 수 있습니다. SQL은 어느 데이터베이스나 거의 같아서, 여기서 배운 SQL은 다른 데이터베이스에서도 대부분 그대로 통합니다.

### 04-2 테이블·행·열·자료형

데이터베이스 안의 표를 **테이블**이라고 합니다. 엑셀의 시트 한 장과 비슷합니다. 이 장에서 쓸 캐릭터 테이블은 이렇게 생겼습니다.

| id | name | job | level | gold |
|---|---|---|---|---|
| 1 | 아린 | 전사 | 12 | 350 |
| 2 | 도윤 | 궁수 | 8 | 120 |
| 3 | 서아 | 마법사 | 15 | 900 |
| 4 | 하준 | 전사 | 5 | 40 |
| 5 | 지유 | 마법사 | 9 | 260 |
| 6 | 민재 | 궁수 | 15 | 510 |

가로 한 줄이 **행**입니다. 캐릭터 한 명이 행 하나입니다. 세로 한 칸 줄이 **열**입니다. `name`, `level`처럼 열마다 이름이 있고, 모든 행이 같은 열을 가집니다. 엑셀과 달리 테이블은 열마다 들어갈 값의 종류, 곧 **자료형**을 미리 정해 둡니다. SQLite에서 열에 붙이는 자료형은 주로 아래 넷입니다. 이 밖에 "값이 비어 있음"을 뜻하는 `NULL`이 있는데, Chapter 05에서 다룹니다.

| 자료형 | 담는 값 | C#으로 치면 |
|---|---|---|
| `INTEGER` | 정수 | `int`, `long` |
| `REAL` | 소수 | `float`, `double` |
| `TEXT` | 글자 | `string` |
| `BLOB` | 그림이나 소리 같은 바이트 덩어리 | `byte[]` |

이렇게 데이터를 행과 열로 된 테이블에 담아 다루는 데이터베이스를 **관계형 데이터베이스**라고 부릅니다. 이름의 **관계**는 수학에서 이런 표 하나를 가리키는 말입니다. 테이블끼리 잇는 것을 뜻하지 않습니다. 여러 테이블을 서로 잇는 방법은 Chapter 06에서 배웁니다.

### 04-3 DB Browser for SQLite 설치와 새 데이터베이스

SQLite 데이터베이스 파일을 열어 보고 SQL을 실행해 보려면 **DB Browser for SQLite**를 씁니다. 데이터베이스 안의 테이블을 엑셀처럼 보여 주고 SQL을 입력하는 창을 가진 무료 프로그램입니다.

1. 공식 사이트 `https://sqlitebrowser.org/dl/`에서 Windows용 **Standard installer for 64-bit Windows**를 받아 설치한다.
2. 시작 메뉴에서 **DB Browser (SQLite)**를 실행한다.
3. 왼쪽 위 **New Database**를 누르고, 저장할 곳으로 바탕화면 같은 찾기 쉬운 폴더를 골라 파일 이름을 `lantern.db`로 정해 저장한다.
4. 테이블 만들기 창이 저절로 뜨면 **Cancel**로 닫는다. 테이블은 SQL로 만든다.

![DB Browser for SQLite 첫 화면: 1 New Database 버튼, 2 Write Changes 버튼, 3 Database Structure, Browse Data, Execute SQL 탭, 4 제목 표시줄의 lantern.db](./img/04-db-browser.png)

화면이 한국어로 나오면 버튼 이름이 다를 뿐 자리와 그림은 같습니다. 이 과정은 영어 이름으로 적습니다. 위쪽 탭 셋을 자주 씁니다. **Database Structure**는 테이블 목록과 열을, **Browse Data**는 테이블의 행을 엑셀처럼, **Execute SQL**은 SQL을 입력하고 실행하는 창을 보여 줍니다.

### 04-4 CREATE TABLE

테이블은 **`CREATE TABLE`** 문으로 만듭니다. 테이블 이름 뒤 괄호 안에 `열 이름 자료형`을 쉼표로 나눠 적습니다.

**Execute SQL** 탭을 열고 아래를 입력한 뒤, 위쪽의 ▶ 모양 **Execute all** 버튼을 누르거나 `Ctrl + Enter`를 누릅니다.

```sql
CREATE TABLE characters (
    id INTEGER,
    name TEXT,
    job TEXT,
    level INTEGER,
    gold INTEGER
);
```

**예상 결과**: 아래 메시지 칸에 오류 없이 끝났다는 문장이 나오고, **Database Structure** 탭의 Tables 아래에 `characters`가 생긴다. 펼치면 다섯 열과 자료형이 보인다.

#### 명령어 해석

- `CREATE TABLE characters`: `characters`라는 테이블을 만든다는 뜻입니다. 이름은 영어 소문자와 밑줄로 짓는 것이 관례입니다.
- `id INTEGER,`: `id` 열을 정수로 만듭니다. 열과 열 사이는 쉼표로 나누고, 마지막 열 뒤에는 쉼표를 두지 않습니다.
- `;`: SQL 문 하나가 끝났다는 표시입니다. 문을 여러 개 이어 적을 때 사이를 나눕니다.
- `CREATE`, `TABLE`, `INTEGER` 같은 SQL 낱말은 대소문자를 가리지 않지만, 테이블과 열 이름과 구별하기 쉽게 대문자로 적는 것이 관례입니다.

같은 SQL을 한 번 더 실행하면 `table characters already exists` 오류가 납니다. 이미 있는 테이블을 또 만들 수는 없기 때문입니다.

### 04-5 행 넣어 두기

테이블은 생겼지만 아직 비어 있습니다. SQL로 행을 넣는 방법은 Chapter 05에서 배우고, 지금은 엑셀처럼 손으로 칸을 채웁니다.

1. **Browse Data** 탭을 열고, 왼쪽 위 **Table** 목록에서 `characters`를 고른다.
2. 위쪽의 **Insert a new record in the current table** 버튼을 누르면 빈 행이 하나 생긴다.
3. 칸을 더블클릭해 04-2의 첫 행 `1`, `아린`, `전사`, `12`, `350`을 하나씩 넣는다.
4. 2, 3을 되풀이해 여섯 행을 모두 넣는다.
5. 위쪽 **Write Changes** 버튼을 누르거나 `Ctrl + S`를 눌러 파일에 기록한다.

![Browse Data 탭: 1 Table 목록에서 고른 characters, 2 새 행 넣기 버튼, 3 여섯 행이 채워진 표, 4 Write Changes 버튼](./img/04-browse-data.png)

**Write Changes**를 누르기 전까지는 바꾼 내용이 화면에만 있고 `lantern.db` 파일에는 아직 들어가지 않았습니다. 자세한 동작은 Chapter 05에서 다룹니다. 지금은 "넣고 나면 Write Changes"만 기억합니다.

### 04-6 SELECT

테이블에서 데이터를 꺼내 보는 문이 **`SELECT`**입니다. `SELECT 열 FROM 테이블`로 적고, 열 자리에 `*`를 쓰면 모든 열을 뜻합니다. **Execute SQL** 탭의 입력 칸을 비우고 아래를 실행합니다.

```sql
SELECT * FROM characters;
```

**예상 결과**

| id | name | job | level | gold |
|---|---|---|---|---|
| 1 | 아린 | 전사 | 12 | 350 |
| 2 | 도윤 | 궁수 | 8 | 120 |
| 3 | 서아 | 마법사 | 15 | 900 |
| 4 | 하준 | 전사 | 5 | 40 |
| 5 | 지유 | 마법사 | 9 | 260 |
| 6 | 민재 | 궁수 | 15 | 510 |

이번에는 필요한 열만 골라 봅니다. 열 이름을 쉼표로 나눠 적으면 그 열만, 적은 순서대로 나옵니다.

```sql
SELECT name, level FROM characters;
```

**예상 결과**

| name | level |
|---|---|
| 아린 | 12 |
| 도윤 | 8 |
| 서아 | 15 |
| 하준 | 5 |
| 지유 | 9 |
| 민재 | 15 |

#### 명령어 해석

- `SELECT name, level`: 결과에 보일 열입니다. 테이블의 열 순서와 달라도 적은 순서로 나옵니다.
- `FROM characters`: 어느 테이블에서 꺼낼지입니다.
- `SELECT`는 테이블을 바꾸지 않습니다. 몇 번을 실행해도 데이터는 그대로이고, 결과는 아래 칸에 보여 줄 뿐입니다.

입력 칸에 SQL이 여러 개 있으면 ▶는 모두를 차례로 실행하고 마지막 결과만 보여 줍니다. 한 문만 실행하려면 그 문을 드래그해 고른 뒤 실행합니다. 이 장의 예제는 입력 칸을 비우고 하나씩 실행하는 것이 편합니다.

### 04-7 WHERE

모든 행이 아니라 조건에 맞는 행만 꺼내려면 `FROM` 뒤에 **`WHERE 조건`**을 붙입니다. 레벨 10 이상인 캐릭터만 꺼내 봅니다.

```sql
SELECT name, level FROM characters WHERE level >= 10;
```

**예상 결과**

| name | level |
|---|---|
| 아린 | 12 |
| 서아 | 15 |
| 민재 | 15 |

조건에는 C#과 거의 같은 비교 기호를 씁니다. 다른 점은 "같다"가 `=` 하나라는 것입니다.

| SQL | 뜻 | C#으로 치면 |
|---|---|---|
| `=` | 같다 | `==` |
| `!=` 또는 `<>` | 다르다 | `!=` |
| `<`, `<=`, `>`, `>=` | 작다, 작거나 같다, 크다, 크거나 같다 | 같음 |
| `AND` | 그리고 | `&&` |
| `OR` | 또는 | `\|\|` |

글자와 비교할 때는 값을 **작은따옴표**로 감쌉니다. 전사만 꺼내 봅니다.

```sql
SELECT * FROM characters WHERE job = '전사';
```

**예상 결과**

| id | name | job | level | gold |
|---|---|---|---|---|
| 1 | 아린 | 전사 | 12 | 350 |
| 4 | 하준 | 전사 | 5 | 40 |

조건 두 개를 `AND`로 이으면 둘 다 맞는 행만, `OR`로 이으면 하나라도 맞는 행이 나옵니다.

```sql
SELECT name, job, level FROM characters WHERE job = '마법사' AND level >= 10;
```

**예상 결과**

| name | job | level |
|---|---|---|
| 서아 | 마법사 | 15 |

#### 명령어 해석

- `WHERE level >= 10`: 행마다 `level`을 보고 조건이 참인 행만 남깁니다.
- `'전사'`: SQL에서 글자 값은 작은따옴표로 감쌉니다. C#처럼 큰따옴표를 쓰면 SQLite는 그것을 열 이름으로 먼저 찾으려고 해서 엉뚱한 결과가 나올 수 있습니다.
- `job = '마법사' AND level >= 10`: 마법사이면서 레벨 10 이상입니다. 지유는 마법사지만 레벨 9라 빠집니다.

### 04-8 ORDER BY와 LIMIT

결과의 순서를 정하려면 맨 뒤에 **`ORDER BY 열`**을 붙입니다. 기본은 작은 값부터인 **오름차순**이고, 열 이름 뒤에 `DESC`를 붙이면 큰 값부터인 **내림차순**입니다. 레벨 높은 순으로 줄 세워 봅니다.

```sql
SELECT name, level FROM characters ORDER BY level DESC;
```

**예상 결과**

| name | level |
|---|---|
| 서아 | 15 |
| 민재 | 15 |
| 아린 | 12 |
| 지유 | 9 |
| 도윤 | 8 |
| 하준 | 5 |

서아와 민재는 레벨이 같습니다. 같은 값끼리의 순서는 정해져 있지 않아서, 데이터베이스에 따라 민재가 먼저 나올 수도 있습니다. 순서를 확실히 정하려면 쉼표 뒤에 **두 번째 기준**을 적습니다. 레벨이 같으면 금화가 많은 쪽을 앞에 둡니다.

```sql
SELECT name, level, gold FROM characters ORDER BY level DESC, gold DESC;
```

**예상 결과**

| name | level | gold |
|---|---|---|
| 서아 | 15 | 900 |
| 민재 | 15 | 510 |
| 아린 | 12 | 350 |
| 지유 | 9 | 260 |
| 도윤 | 8 | 120 |
| 하준 | 5 | 40 |

순위표처럼 앞의 몇 개만 필요하면 맨 끝에 **`LIMIT 개수`**를 붙입니다. 금화 부자 세 명을 꺼냅니다.

```sql
SELECT name, gold FROM characters ORDER BY gold DESC LIMIT 3;
```

**예상 결과**

| name | gold |
|---|---|
| 서아 | 900 |
| 민재 | 510 |
| 아린 | 350 |

#### 명령어 해석

- `ORDER BY level DESC, gold DESC`: 먼저 레벨로 줄 세우고, 레벨이 같은 행끼리만 금화로 다시 줄 세웁니다.
- `LIMIT 3`: 줄 세운 결과에서 앞의 세 행만 남깁니다. `ORDER BY` 없이 `LIMIT`만 쓰면 어떤 세 행이 나올지 정해져 있지 않습니다.
- 문의 순서는 늘 `SELECT … FROM … WHERE … ORDER BY … LIMIT …`입니다. 순서를 바꾸면 오류가 납니다.

`WHERE`와 함께 쓰면 "마법사가 아닌 캐릭터 가운데 레벨 낮은 두 명"처럼 질문을 조립할 수 있습니다.

```sql
SELECT name, level FROM characters WHERE job != '마법사' ORDER BY level LIMIT 2;
```

**예상 결과**

| name | level |
|---|---|
| 하준 | 5 |
| 도윤 | 8 |

04-1의 "레벨 10 이상인 전사를 레벨 높은 순으로 열 명"도 SQL 한 줄입니다.

```sql
SELECT name, job, level FROM characters WHERE job = '전사' AND level >= 10 ORDER BY level DESC LIMIT 10;
```

**예상 결과**

| name | job | level |
|---|---|---|
| 아린 | 전사 | 12 |

조건에 맞는 행이 열 개보다 적으면 있는 만큼만 나옵니다. 지금은 하준이 레벨 5라 아린 한 명뿐입니다. 플레이어가 만 명이어도 같은 한 줄이면 되고, 파일 만 개를 여는 코드를 짤 필요가 없습니다.

DB Browser를 닫을 때 저장할지 물으면 **Save**를 고릅니다.

## 연습문제

### 1. 궁수 이름 꺼내기

`characters` 테이블에서 궁수의 이름만 꺼내세요.

- 입력: 04-5에서 넣은 여섯 행
- 출력:
  | name |
  |---|
  | 도윤 |
  | 민재 |
- 조건: `SELECT`에 `name` 열 하나, `WHERE` 사용

<details><summary>정답</summary>

```sql
SELECT name FROM characters WHERE job = '궁수';
```

글자 값은 작은따옴표로 감싸고, 같다는 `=` 하나로 씁니다.

</details>

### 2. 두 조건으로 거르고 정렬

레벨이 8 이상이고 금화가 300보다 적은 캐릭터의 이름을 이름 가나다순으로 꺼내세요.

- 입력: 04-5에서 넣은 여섯 행
- 출력:
  | name |
  |---|
  | 도윤 |
  | 지유 |
- 조건: `AND`와 `ORDER BY name` 사용. 글자 열의 오름차순은 가나다순입니다

<details><summary>정답</summary>

```sql
SELECT name FROM characters WHERE level >= 8 AND gold < 300 ORDER BY name;
```

아린은 금화 350, 하준은 레벨 5라 빠집니다.

</details>

### 3. 금화 적은 세 명

금화가 100 이상인 캐릭터 가운데 금화가 가장 적은 세 명의 이름과 금화를 꺼내세요.

- 입력: 04-5에서 넣은 여섯 행
- 출력:
  | name | gold |
  |---|---|
  | 도윤 | 120 |
  | 지유 | 260 |
  | 아린 | 350 |
- 조건: `WHERE`, `ORDER BY`, `LIMIT`을 모두 쓸 것

<details><summary>정답</summary>

```sql
SELECT name, gold FROM characters WHERE gold >= 100 ORDER BY gold LIMIT 3;
```

오름차순이므로 `DESC`를 붙이지 않습니다. 순서는 `WHERE`로 거르고 `ORDER BY`로 줄 세운 뒤 `LIMIT`으로 자릅니다.

</details>

---

[<< 이전 문서](./03-data-table-csv.md) / [다음 문서 >>](./05-insert-update-delete.md)

[상위 문서로 돌아가기](./README.md)

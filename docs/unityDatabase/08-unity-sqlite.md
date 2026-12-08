# Chapter 08 유니티에서 SQLite 쓰기

## 학습 목표

- Unity 프로젝트에 SQLite 플러그인 `Mono.Data.Sqlite.dll`과 `sqlite3.dll`을 넣고 플랫폼 설정을 맞출 수 있다.
- 연결 문자열로 데이터베이스를 열고, `using`으로 연결·명령·읽기 객체를 닫을 수 있다.
- `ExecuteNonQuery`, `ExecuteReader`로 SQL을 실행하고 결과를 읽을 수 있다.
- SQL 인젝션이 생기는 이유를 설명하고, 매개변수와 트랜잭션으로 인벤토리를 안전하게 저장할 수 있다.

## 본문

### 08-1 게임 안에 데이터베이스 넣기

Chapter 04~07에서는 DB Browser로 SQL을 직접 쳤습니다. 이번에는 **게임 코드가** SQLite 데이터베이스 파일을 열고 SQL을 실행합니다. 혼자 하는 게임도 기록이 많아지면 데이터베이스가 편합니다. 아이템 수백 종의 획득 기록, 몬스터 도감, 퀘스트 진행처럼 "조건으로 찾고 줄 세울" 일이 많은 데이터는 JSON 파일 하나보다 테이블이 다루기 쉽습니다.

Unity에는 SQLite를 쓰는 기능이 들어 있지 않습니다. 그래서 다른 사람이 만들어 둔 **플러그인**을 프로젝트에 넣습니다. 플러그인은 Unity 바깥에서 만든 기능 묶음을 프로젝트에 끼워 쓰는 파일이고, 보통 확장자가 `.dll`입니다. SQLite를 쓰려면 두 파일이 필요합니다.

| 파일 | 무엇인가 | 어디서 구하나 |
|---|---|---|
| `Mono.Data.Sqlite.dll` | C# 코드에서 `SqliteConnection` 같은 클래스를 쓰게 해 주는 다리 | 내 PC의 Unity 설치 폴더 |
| `sqlite3.dll` | SQLite 데이터베이스를 실제로 읽고 쓰는 본체 | SQLite 공식 다운로드 페이지 |

앞의 것은 C#으로 만든 **관리 플러그인**이고, 뒤의 것은 Windows용 기계어로 만든 **네이티브 플러그인**입니다. C# 코드가 `Mono.Data.Sqlite`의 클래스를 부르면, 그 클래스가 안에서 `sqlite3.dll`에게 일을 시킵니다. 네이티브 플러그인은 운영체제와 CPU 종류마다 파일이 따로 있어서, 여기서는 64비트 Windows용만 다룹니다.

### 08-2 플러그인 넣기

먼저 `Mono.Data.Sqlite.dll`을 내 PC의 Unity 설치 폴더에서 찾습니다.

1. Unity Hub를 열고 왼쪽 **설치**(Installs)를 누른다. 이 과정에서 쓰는 Unity 6 버전 오른쪽의 **관리**(Manage)를 누르고 **탐색기에 표시**(Show in Explorer)를 누르면 설치 폴더가 열린다.
2. 열린 폴더에서 `Editor\Data\MonoBleedingEdge\lib\mono\4.5`로 들어간다. 전체 경로는 `C:\Program Files\Unity\Hub\Editor\6000.6.x\Editor\Data\MonoBleedingEdge\lib\mono\4.5`처럼 생겼다. 설치할 때 다른 드라이브를 골랐다면 앞부분이 다르다.
3. 그 안의 `Mono.Data.Sqlite.dll`을 **복사**한다. 이 폴더의 파일은 Unity가 쓰는 것이므로 옮기거나 지우지 않는다.
4. 이름이 비슷한 `4.5-api` 같은 폴더에도 같은 이름의 파일이 있지만, 그것은 내용이 빈 목록용 파일이라 쓸 수 없다. 꼭 `4.5` 폴더의 것을 쓴다.

![Unity 설치 폴더: 1 Unity Hub 설치 화면의 관리 메뉴와 탐색기에 표시, 2 탐색기 주소 표시줄의 Editor\Data\MonoBleedingEdge\lib\mono\4.5 경로, 3 폴더 안의 Mono.Data.Sqlite.dll](./img/08-unity-install-folder.png)

다음은 `sqlite3.dll`입니다.

1. SQLite 공식 다운로드 페이지 `https://sqlite.org/download.html`을 연다.
2. **Precompiled Binaries for Windows** 아래에서 이름이 `sqlite-dll-win-x64-`로 시작하는 zip 파일을 받는다. `x64`가 64비트 Windows용이라는 뜻이다.
3. 압축을 풀면 `sqlite3.dll`과 `sqlite3.def`가 나온다. `sqlite3.dll`만 쓴다.

이제 MyLantern 프로젝트에 넣습니다.

1. Project 창에서 `Assets` 바로 아래에 `Plugins` 폴더를 만들고, 그 안에 `x86_64` 폴더를 만든다.
2. `Mono.Data.Sqlite.dll`을 `Assets/Plugins`에 끌어다 놓는다.
3. `sqlite3.dll`을 `Assets/Plugins/x86_64`에 끌어다 놓는다.
4. Project 창에서 `sqlite3.dll`을 클릭하고 Inspector를 본다. **Select platforms for plugin**에서 **Editor**와 **Standalone**에 체크가 있는지, 아래 **Platform settings**에서 Editor 탭의 Windows 아래 CPU가 `x64`인지, Standalone의 **Windows x86_64**에 체크가 있는지 확인한다. 다르면 고치고 **Apply**를 누른다.
5. Unity 에디터를 껐다 다시 켠다. 네이티브 플러그인은 에디터가 한 번 읽어 들이면 바꿔도 바로 반영되지 않기 때문이다.

![sqlite3.dll의 Inspector: 1 Assets/Plugins/x86_64 폴더의 sqlite3.dll, 2 Select platforms for plugin의 Editor와 Standalone 체크, 3 Platform settings의 Editor 탭에서 Windows 아래 CPU x64, 4 Apply 버튼](./img/08-plugin-settings.png)

`Mono.Data.Sqlite.dll`은 원래 .NET Framework라는 C# 환경을 위해 만든 파일이라 안에서 `System.Data`라는 묶음을 씁니다. Unity 6의 기본 설정에서 그대로 컴파일되면 다음 소절로 넘어갑니다. 아래 표의 오류가 나면 하나씩 확인합니다.

| 증상 | 확인할 것 |
|---|---|
| `The type 'DbConnection' is defined in an assembly that is not referenced` 같은 `System.Data` 관련 컴파일 오류 | **Edit > Project Settings > Player > Other Settings**의 **Api Compatibility Level**을 `.NET Framework`로 바꾸고 컴파일이 끝날 때까지 기다린다 |
| 실행할 때 `DllNotFoundException: sqlite3` | `sqlite3.dll`이 `Plugins/x86_64`에 있는지, 4번의 플랫폼 설정, 32비트용 `win-x86` 파일을 받지 않았는지, 에디터를 다시 켰는지 |
| `EntryPointNotFoundException` | 받은 `sqlite3.dll`이 너무 오래된 것이다. 공식 페이지에서 가장 위에 있는 최신 파일을 다시 받는다 |
| `The type or namespace name 'Mono' could not be found` | `Mono.Data.Sqlite.dll`이 `Assets` 안 어딘가에 있는지, `4.5-api` 폴더의 파일을 가져오지 않았는지 |
| 빌드한 게임에서만 `DllNotFoundException` | 빌드 폴더의 `Lantern_Data\Plugins\x86_64`에 `sqlite3.dll`이 들어갔는지. 없으면 4번의 Standalone 설정 |

### 08-3 연결하고 테이블 만들기

데이터베이스에 SQL을 보내려면 먼저 파일을 **연결**합니다. 연결은 전화를 거는 것과 비슷해서, 걸고, 말하고, 끊는 순서가 있습니다. `Mono.Data.Sqlite`에서는 이 일을 세 클래스가 나눠 맡습니다.

| 클래스 | 하는 일 |
|---|---|
| `SqliteConnection` | 데이터베이스 파일과의 연결. `Open()`으로 열고 다 쓰면 닫는다 |
| `SqliteCommand` | 연결로 보낼 SQL 한 문. `CommandText`에 SQL을 넣고 실행한다 |
| `SqliteDataReader` | `SELECT` 결과를 한 행씩 읽는 도구 |

어느 파일에 연결할지는 **연결 문자열**로 알려 줍니다. `"Data Source=파일 경로"` 모양의 글자이고, 파일이 없으면 SQLite가 새로 만듭니다. 파일 경로는 Chapter 01처럼 `persistentDataPath` 안에 둡니다.

세 객체는 모두 파일 같은 바깥 자원을 붙잡으므로 다 쓰면 반드시 닫아야 합니다. 닫지 않으면 파일이 잠겨 DB Browser로 열 수 없거나, 다음에 연결할 때 오류가 납니다. C# 과정 Chapter 21의 **`using (자원) { … }`**으로 감싸면 블록이 끝날 때 저절로 닫힙니다.

`Scripts/Save`에 `SqliteTester`를 만들어 `Stage01`의 빈 오브젝트 `SaveTester`에 붙이고 실행해 봅니다.

```csharp
using System.IO;
using Mono.Data.Sqlite;
using UnityEngine;

namespace Lantern.Save
{
    /// <summary>SQLite 연결 시험용.</summary>
    public sealed class SqliteTester : MonoBehaviour
    {
        string connectionString;

        void Start()
        {
            string path = Path.Combine(Application.persistentDataPath, "lantern.db");
            connectionString = "Data Source=" + path;

            using (SqliteConnection connection = new SqliteConnection(connectionString))
            {
                connection.Open();
                using (SqliteCommand command = connection.CreateCommand())
                {
                    command.CommandText =
                        "CREATE TABLE IF NOT EXISTS inventory_slots (" +
                        "slot_index INTEGER PRIMARY KEY, " +
                        "item_id TEXT, " +
                        "count INTEGER)";
                    command.ExecuteNonQuery();
                }
            }
            Debug.Log($"테이블 준비 완료: {path}");
        }
    }
}
```

**예상 출력** (Console 창, 경로는 PC마다 다름)

```text
테이블 준비 완료: C:/Users/사용자이름/AppData/LocalLow/DefaultCompany/Lantern\lantern.db
```

#### 코드 해석

- `using Mono.Data.Sqlite;`: 08-2에서 넣은 플러그인의 이름 공간입니다. 빨간 줄이 생기면 08-2의 표를 봅니다.
- `new SqliteConnection(connectionString)`과 `connection.Open()`: 연결 객체를 만들고 실제로 파일을 엽니다. 처음 실행하면 `lantern.db` 파일이 생깁니다.
- `connection.CreateCommand()`: 이 연결로 보낼 명령 객체를 만듭니다.
- `CREATE TABLE IF NOT EXISTS`: Chapter 04의 `CREATE TABLE`에 "없을 때만"을 붙인 것입니다. 두 번째 실행부터는 테이블이 이미 있으므로 아무 일도 하지 않고 오류도 나지 않습니다. 게임은 켤 때마다 이 문을 실행하므로 꼭 붙입니다.
- SQL을 C# 문자열 여러 개를 `+`로 이어 적었습니다. 이을 때 열과 열 사이의 띄어쓰기와 쉼표를 빠뜨리지 않게 조심합니다.
- `ExecuteNonQuery()`: 결과 행이 없는 SQL을 실행합니다. 다음 소절에서 자세히 봅니다.
- 바깥 `using`이 끝나면 연결이, 안쪽 `using`이 끝나면 명령이 닫힙니다. 안쪽이 먼저 닫힙니다.

이 인벤토리 테이블에는 Chapter 07과 달리 `character_id`가 없습니다. 이 PC의 이 게임에는 캐릭터가 한 명뿐이라 칸 번호만으로 칸이 정해지기 때문입니다.

### 08-4 행 넣기: ExecuteNonQuery

`INSERT`, `UPDATE`, `DELETE`, `CREATE TABLE`처럼 결과 표가 없는 SQL은 **`ExecuteNonQuery()`**로 실행합니다. 질문을 뜻하는 Query가 아닌 것을 실행한다는 이름이고, 돌려주는 값은 **바뀐 행 수**입니다. Chapter 05에서 DB Browser의 메시지 칸에 보이던 그 숫자입니다.

`SqliteTester`의 `Start` 끝, `Debug.Log` 아래에 이어 적고 실행합니다.

```csharp
using (SqliteConnection connection = new SqliteConnection(connectionString))
{
    connection.Open();
    using (SqliteCommand command = connection.CreateCommand())
    {
        command.CommandText = "INSERT INTO inventory_slots (slot_index, item_id, count) VALUES (0, 'potion_small', 3)";
        int changed = command.ExecuteNonQuery();
        Debug.Log($"바뀐 행: {changed}");
    }
}
```

**예상 출력** (Console 창의 두 번째 줄)

```text
바뀐 행: 1
```

#### 코드 해석

- `int changed = command.ExecuteNonQuery();`: 한 행을 넣었으므로 1입니다. `UPDATE`가 0을 돌려주면 `WHERE`에 맞는 행이 없었다는 뜻이라 확인에 씁니다.
- 연결을 한 번 열고 닫는 것은 매우 빠르므로, 이 장처럼 일을 할 때마다 열고 닫아도 됩니다.

플레이를 멈추고 다시 실행하면 이번에는 `UNIQUE constraint failed: inventory_slots.slot_index` 예외가 납니다. 0번 칸이 이미 있기 때문입니다. Chapter 06의 기본 키가 게임 코드에서도 똑같이 지켜집니다. 저장 폴더의 `lantern.db`를 DB Browser로 열어 보면 행이 하나 들어 있습니다. 확인한 뒤에는 DB Browser를 닫습니다. 열어 둔 채로 Unity가 같은 파일에 쓰면 `database is locked` 오류가 날 수 있습니다.

### 08-5 읽기: ExecuteReader

`SELECT`처럼 결과 표가 있는 SQL은 **`ExecuteReader()`**로 실행합니다. 이 함수는 `SqliteDataReader`를 돌려주고, 이것으로 결과를 한 행씩 읽습니다. `reader.Read()`를 부를 때마다 다음 행으로 넘어가고, 더 읽을 행이 없으면 `false`를 돌려줍니다. 행 안의 칸은 `GetInt32(열 번호)`, `GetString(열 번호)`처럼 자료형에 맞는 함수로 꺼냅니다. 열 번호는 `SELECT`에 적은 열의 순서이고 0부터 셉니다.

08-4의 `INSERT` 부분을 지우고 그 자리에 아래를 적어 실행합니다.

```csharp
using (SqliteConnection connection = new SqliteConnection(connectionString))
{
    connection.Open();
    using (SqliteCommand command = connection.CreateCommand())
    {
        command.CommandText = "SELECT slot_index, item_id, count FROM inventory_slots";
        using (SqliteDataReader reader = command.ExecuteReader())
        {
            while (reader.Read())
            {
                int slot = reader.GetInt32(0);
                string itemId = reader.GetString(1);
                int count = reader.GetInt32(2);
                Debug.Log($"{slot}번 칸: {itemId} x{count}");
            }
        }
    }
}
```

**예상 출력** (Console 창의 두 번째 줄)

```text
0번 칸: potion_small x3
```

#### 코드 해석

- `while (reader.Read())`: 행이 있는 동안 돕니다. 처음 `Read()`가 첫 행으로 갑니다. C# 과정 Chapter 32에서 본 `MoveNext()`와 같은 모양입니다.
- `reader.GetInt32(0)`: 0번 열 `slot_index`를 `int`로 꺼냅니다. `GetString(1)`은 1번 열 `item_id`입니다. 열의 자료형과 다른 함수를 쓰면 예외가 납니다.
- `SqliteDataReader`도 `using`으로 닫습니다. 리더가 열려 있는 동안에는 그 리더를 만든 명령 객체로 다른 SQL을 실행할 수 없습니다. 다른 SQL은 `CreateCommand()`로 새 명령을 만들어 실행합니다.

| 함수 | 쓰는 SQL | 돌려주는 것 |
|---|---|---|
| `ExecuteNonQuery()` | `INSERT`, `UPDATE`, `DELETE`, `CREATE TABLE` | 바뀐 행 수 `int` |
| `ExecuteReader()` | `SELECT` | 한 행씩 읽는 `SqliteDataReader` |
| `ExecuteScalar()` | `SELECT COUNT(*)`처럼 값 하나만 나오는 `SELECT` | 첫 행 첫 칸의 값 `object` |

### 08-6 매개변수와 SQL 인젝션

SQL에 넣을 값이 코드에서 정해질 때, C# 문자열을 이어 붙여 SQL을 만들고 싶어집니다.

```csharp
command.CommandText = "SELECT COUNT(*) FROM inventory_slots WHERE item_id = '" + itemId + "'";
```

`itemId`가 `potion_small`이면 문제가 없습니다. 그런데 이 값이 플레이어가 입력한 글자라면 어떨까요. 누군가 아이템 이름 칸에 `nothing' OR '1'='1`을 적었다고 합시다. 이어 붙인 SQL은 이렇게 됩니다.

```sql
SELECT COUNT(*) FROM inventory_slots WHERE item_id = 'nothing' OR '1'='1'
```

작은따옴표가 값을 일찍 닫아 버려서, 입력한 글자의 뒷부분이 **SQL의 일부**가 되었습니다. `'1'='1'`은 늘 참이므로 조건이 무너지고 모든 행이 대상이 됩니다. 이것이 `SELECT`가 아니라 `DELETE`였다면 테이블 전체가 지워집니다. 입력한 글자로 SQL을 바꿔 치는 이 공격을 **SQL 인젝션**이라고 하며, 실제 서비스에서 개인정보가 새어 나가는 가장 흔한 원인 가운데 하나입니다.

막는 방법은 값을 SQL 글자에 이어 붙이지 않고 **매개변수**로 따로 넘기는 것입니다. SQL에는 `@itemId`처럼 `@`로 시작하는 자리 이름만 적고, 값은 `command.Parameters.AddWithValue("@itemId", 값)`으로 넘깁니다. 그러면 SQLite는 SQL의 모양을 먼저 정하고, 넘겨받은 값을 **언제나 값 하나**로만 다룹니다. 값 안에 작은따옴표가 있어도 SQL이 되지 않습니다.

`SqliteTester`의 읽기 부분을 아래로 바꿔 두 방법을 비교해 봅니다. 먼저 1번 칸을 하나 더 넣어 행을 둘로 만듭니다.

```csharp
string input = "nothing' OR '1'='1";

using (SqliteConnection connection = new SqliteConnection(connectionString))
{
    connection.Open();

    using (SqliteCommand command = connection.CreateCommand())
    {
        command.CommandText = "INSERT OR IGNORE INTO inventory_slots (slot_index, item_id, count) VALUES (1, 'temple_key', 1)";
        command.ExecuteNonQuery();
    }

    using (SqliteCommand command = connection.CreateCommand())
    {
        command.CommandText = "SELECT COUNT(*) FROM inventory_slots WHERE item_id = '" + input + "'";
        Debug.Log($"이어 붙이기: {command.ExecuteScalar()}");
    }

    using (SqliteCommand command = connection.CreateCommand())
    {
        command.CommandText = "SELECT COUNT(*) FROM inventory_slots WHERE item_id = @itemId";
        command.Parameters.AddWithValue("@itemId", input);
        Debug.Log($"매개변수: {command.ExecuteScalar()}");
    }
}
```

**예상 출력** (Console 창의 두 번째, 세 번째 줄)

```text
이어 붙이기: 2
매개변수: 0
```

#### 코드 해석

- `INSERT OR IGNORE`: 기본 키가 겹쳐 넣을 수 없으면 오류 대신 조용히 건너뛰라는 뜻입니다. 시험을 여러 번 실행해도 멈추지 않게 붙였습니다.
- 이어 붙인 쪽은 조건이 무너져 두 행을 모두 세었습니다. 아이템 아이디가 `nothing' OR '1'='1`인 행은 없으므로 0이 맞습니다.
- `@itemId`: 값이 들어갈 자리입니다. 따옴표로 감싸지 않습니다. 값이 글자인지 숫자인지는 `AddWithValue`로 넘긴 C# 값의 자료형으로 정해집니다.
- `ExecuteScalar()`: 값 하나를 `object`로 돌려줍니다. `Debug.Log`는 그대로 찍을 수 있고, 숫자로 쓰려면 `System.Convert.ToInt32(…)`로 바꿉니다.

규칙은 하나입니다. **SQL에 들어갈 값은, 지금은 안전해 보여도 늘 매개변수로 넘깁니다.** 아이템 아이디처럼 코드가 정한 값이라도 같은 습관으로 씁니다.

### 08-7 한 번에 저장하기: 트랜잭션

이제 인벤토리 12칸을 저장할 차례입니다. 가장 간단한 방법은 "있던 칸 행을 모두 지우고, 지금 칸을 하나씩 새로 넣기"입니다. 그런데 지우기를 마치고 넣는 도중에 게임이 꺼지면, 데이터베이스에는 인벤토리가 반쯤만 남습니다.

Chapter 05에서 DB Browser의 Write Changes와 Revert Changes가 **트랜잭션**이라고 배웠습니다. 코드에서도 똑같이 할 수 있습니다. `connection.BeginTransaction()`으로 트랜잭션을 시작하고, 그 안에서 실행한 문은 **`Commit()`**을 불러야 한꺼번에 기록됩니다. `Commit()` 전에 예외가 나거나 게임이 꺼지면, 트랜잭션 안에서 한 일은 모두 없던 일이 됩니다.

`SqliteTester`에서 08-6에 적은 부분을 지우고 그 자리에 아래를 적습니다. 롤백을 먼저 보기 위해 처음에는 `transaction.Commit();` 줄을 지운 채로 실행합니다.

```csharp
using (SqliteConnection connection = new SqliteConnection(connectionString))
{
    connection.Open();
    using (SqliteTransaction transaction = connection.BeginTransaction())
    {
        using (SqliteCommand command = connection.CreateCommand())
        {
            command.Transaction = transaction;
            command.CommandText = "DELETE FROM inventory_slots";
            command.ExecuteNonQuery();
        }

        using (SqliteCommand command = connection.CreateCommand())
        {
            command.Transaction = transaction;
            command.CommandText = "INSERT INTO inventory_slots (slot_index, item_id, count) VALUES (@slot, @itemId, @count)";
            command.Parameters.AddWithValue("@slot", 2);
            command.Parameters.AddWithValue("@itemId", "coin");
            command.Parameters.AddWithValue("@count", 40);
            command.ExecuteNonQuery();
        }

        transaction.Commit();
    }
}
```

#### 코드 해석

- `connection.BeginTransaction()`: 트랜잭션을 시작합니다. `using`으로 감싸 두면, `Commit()`을 부르지 못하고 블록을 빠져나갈 때 저절로 롤백됩니다.
- `command.Transaction = transaction;`: 이 명령이 그 트랜잭션 안의 일이라고 알려 줍니다. 트랜잭션 안의 모든 명령에 적습니다.
- `DELETE FROM inventory_slots`: `WHERE` 없이 모든 행을 지웁니다. Chapter 05에서 위험하다고 했지만, 여기서는 "통째로 다시 쓰기"가 목적이고 바로 뒤에 새 행을 넣으므로 일부러 씁니다.
- `transaction.Commit()`: 여기까지 한 일을 파일에 기록합니다.

**예상 결과** (플레이를 멈춘 뒤 `lantern.db`를 DB Browser의 Browse Data 탭에서 `inventory_slots`로 본 모습)

| 실행 | 남은 행 |
|---|---|
| `Commit()` 줄을 지우고 실행 | `0, potion_small, 3`과 `1, temple_key, 1`. 지우기와 넣기가 모두 롤백되었다 |
| `Commit()` 줄을 되돌리고 실행 | `2, coin, 40` 한 행. 지우기와 넣기가 한꺼번에 기록되었다 |

확인한 뒤에는 DB Browser를 닫습니다.

트랜잭션은 안전할 뿐 아니라 빠르기도 합니다. 트랜잭션 없이 `INSERT`를 12번 하면 파일에 12번 따로 기록하지만, 트랜잭션으로 묶으면 마지막에 한 번만 기록합니다.

### 08-8 인벤토리를 데이터베이스에 저장하기

3D 과정 Chapter 29의 `Inventory`는 화면과 상관없이 칸 데이터만 맡는 모델이라, 저장 코드도 모델만 다루면 됩니다. 저장할 때는 칸마다 `GetSlot(i)`로 꺼내 비어 있지 않은 칸만 넣고, 불러올 때는 `Clear()`로 비운 뒤 `SetSlot(칸, 아이템, 개수)`로 채웁니다. 데이터베이스에는 `ItemData` 에셋 자체가 아니라 그 `Id` 글자를 적고, 불러올 때 Chapter 03의 `ItemCatalog.Find(id)`로 다시 `ItemData`를 찾습니다.

`Scripts/Save`에 `InventoryDatabase`를 만듭니다. 컴포넌트가 아닌 일반 클래스입니다.

```csharp
using Lantern.Items;
using Mono.Data.Sqlite;
using UnityEngine;

namespace Lantern.Save
{
    /// <summary>Inventory의 칸들을 SQLite 데이터베이스 파일에 저장하고 불러온다.</summary>
    public sealed class InventoryDatabase
    {
        readonly string connectionString;

        public InventoryDatabase(string filePath)
        {
            connectionString = "Data Source=" + filePath;
            CreateTable();
        }

        void CreateTable()
        {
            using (SqliteConnection connection = new SqliteConnection(connectionString))
            {
                connection.Open();
                using (SqliteCommand command = connection.CreateCommand())
                {
                    command.CommandText =
                        "CREATE TABLE IF NOT EXISTS inventory_slots (" +
                        "slot_index INTEGER PRIMARY KEY, " +
                        "item_id TEXT, " +
                        "count INTEGER)";
                    command.ExecuteNonQuery();
                }
            }
        }

        public void Save(Inventory inventory)
        {
            using (SqliteConnection connection = new SqliteConnection(connectionString))
            {
                connection.Open();
                using (SqliteTransaction transaction = connection.BeginTransaction())
                {
                    using (SqliteCommand command = connection.CreateCommand())
                    {
                        command.Transaction = transaction;
                        command.CommandText = "DELETE FROM inventory_slots";
                        command.ExecuteNonQuery();
                    }

                    for (int i = 0; i < Inventory.SlotCount; i++)
                    {
                        InventorySlot slot = inventory.GetSlot(i);
                        if (slot.IsEmpty)
                            continue;

                        using (SqliteCommand command = connection.CreateCommand())
                        {
                            command.Transaction = transaction;
                            command.CommandText = "INSERT INTO inventory_slots (slot_index, item_id, count) VALUES (@slot, @itemId, @count)";
                            command.Parameters.AddWithValue("@slot", i);
                            command.Parameters.AddWithValue("@itemId", slot.Item.Id);
                            command.Parameters.AddWithValue("@count", slot.Count);
                            command.ExecuteNonQuery();
                        }
                    }

                    transaction.Commit();
                }
            }
        }

        public void Load(Inventory inventory, ItemCatalog catalog)
        {
            inventory.Clear();

            using (SqliteConnection connection = new SqliteConnection(connectionString))
            {
                connection.Open();
                using (SqliteCommand command = connection.CreateCommand())
                {
                    command.CommandText = "SELECT slot_index, item_id, count FROM inventory_slots";
                    using (SqliteDataReader reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            int slot = reader.GetInt32(0);
                            string itemId = reader.GetString(1);
                            int count = reader.GetInt32(2);

                            ItemData item = catalog.Find(itemId);
                            if (item == null || slot < 0 || slot >= Inventory.SlotCount)
                            {
                                Debug.LogWarning($"불러올 수 없는 칸을 건너뜁니다: {slot}번, {itemId}");
                                continue;
                            }
                            inventory.SetSlot(slot, item, count);
                        }
                    }
                }
            }
        }
    }
}
```

#### 코드 해석

- 생성자에서 `CreateTable()`: 이 객체를 만들면 테이블이 준비됩니다. 08-3과 같은 문입니다.
- `Save`: 08-7의 트랜잭션 안에서 모두 지우고, 비어 있지 않은 칸만 넣습니다. 빈 칸은 행이 없는 것으로 나타냅니다. Chapter 07의 설계와 같습니다.
- `slot.Item.Id`: `ItemData`의 `Id`를 저장합니다. 에셋 이름이나 화면 이름 `DisplayName`을 저장하면 기획자가 이름을 바꿀 때 저장이 깨집니다.
- `Load`의 `inventory.Clear()`: 먼저 모두 비웁니다. 저장된 행이 없는 칸은 빈 칸이 됩니다.
- `catalog.Find(itemId)`가 `null`: 저장한 뒤 그 아이템이 게임에서 빠졌다면 찾지 못합니다. 칸 번호가 0~11 밖인 경우와 함께 경고만 남기고 건너뜁니다.
- `SetSlot`은 칸마다 `Changed`를 알리므로 인벤토리 화면이 저절로 다시 그려집니다.

이 클래스를 쓰는 시험용 컴포넌트를 만듭니다. `Scripts/Save`에 `InventoryDbTester`를 만들어 `SaveTester`에 붙이고, `SqliteTester`는 떼어 냅니다.

```csharp
using System.IO;
using Lantern.Items;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Lantern.Save
{
    /// <summary>F5로 인벤토리를 데이터베이스에 저장하고 F9로 불러온다.</summary>
    public sealed class InventoryDbTester : MonoBehaviour
    {
        [SerializeField] Inventory inventory;
        [SerializeField] ItemCatalog catalog;

        InventoryDatabase database;

        void Awake()
        {
            database = new InventoryDatabase(Path.Combine(Application.persistentDataPath, "lantern.db"));
        }

        void Update()
        {
            if (Keyboard.current.f5Key.wasPressedThisFrame)
            {
                database.Save(inventory);
                Debug.Log("인벤토리를 데이터베이스에 저장했습니다");
            }

            if (Keyboard.current.f9Key.wasPressedThisFrame)
            {
                database.Load(inventory, catalog);
                Debug.Log("인벤토리를 데이터베이스에서 불러왔습니다");
            }
        }
    }
}
```

**Inventory** 칸에 `Player`를, **Catalog** 칸에 Chapter 03의 `ItemCatalog` 에셋을 넣습니다.

#### 코드 해석

- `Awake`에서 `new InventoryDatabase(…)`: 테이블 준비를 게임 시작 때 한 번만 합니다.
- `[SerializeField] Inventory inventory`: `Player` 오브젝트를 끌어다 넣으면 거기 붙은 `Inventory` 컴포넌트가 들어갑니다.

### 08-9 따라하기 — 인벤토리 데이터베이스

1. 08-2대로 `Mono.Data.Sqlite.dll`을 Unity 설치 폴더에서, `sqlite3.dll`을 SQLite 공식 페이지에서 구해 `Assets/Plugins`, `Assets/Plugins/x86_64`에 넣고 플랫폼 설정을 확인한 뒤 에디터를 다시 켠다.
2. 08-3의 `SqliteTester`로 테이블이 만들어지는지 확인한다. 오류가 나면 08-2의 표를 본다.
3. 08-4, 08-5로 행을 넣고 읽고, 저장 폴더의 `lantern.db`를 DB Browser로 열어 같은 행이 보이는지 확인한 뒤 DB Browser를 닫는다.
4. 08-6으로 이어 붙이기와 매개변수의 결과가 다른지 확인한다.
5. 08-7에서 `transaction.Commit();` 줄을 잠시 지우고 실행해 아무것도 바뀌지 않는지 확인한 뒤, 되돌리고 다시 실행해 `2, coin, 40` 한 행만 남는지 확인한다.
6. `InventoryDatabase`, `InventoryDbTester`를 만들고 칸을 채운다. `SqliteTester`는 떼어 낸다.
7. 숲길에서 아이템을 몇 개 주운 뒤 F5로 저장하고, 가방에서 칸을 끌어 옮긴 뒤 F9를 눌러 저장한 때로 돌아오는지 확인한다.
8. 플레이를 멈췄다 다시 시작해 F9로 불러와도 같은지, DB Browser의 `inventory_slots`에 비어 있지 않은 칸만 행으로 있는지 확인한다.

여기까지 Unity에서 SQLite 파일을 열고 SQL을 실행해 인벤토리를 저장하고 불러왔습니다. 이 데이터베이스는 플레이어의 PC 안에 있어서 다른 플레이어와 나눌 수 없습니다. 여러 사람의 점수를 한곳에 모으는 서버는 다음 장에서 만듭니다.
## 연습문제

### 1. SQL 인젝션 위험과 수정

아래 코드가 왜 위험한지 쓰고, 매개변수로 고친 코드를 쓰세요.

```csharp
command.CommandText = "DELETE FROM inventory_slots WHERE item_id = '" + itemId + "'";
```

- 입력: `itemId`는 플레이어가 입력한 글자
- 출력: 이유 한 줄과 고친 코드
- 조건: `@itemId`와 `AddWithValue` 사용. 위험한 입력의 예를 하나 들 것

<details><summary>정답</summary>

입력이 SQL의 일부가 되어 `x' OR '1'='1`을 넣으면 조건이 늘 참이 되어 모든 칸이 지워집니다. 고친 코드는 다음과 같습니다.

```csharp
command.CommandText = "DELETE FROM inventory_slots WHERE item_id = @itemId";
command.Parameters.AddWithValue("@itemId", itemId);
```

</details>

### 2. 저장된 칸 수 세기

데이터베이스에 저장된 칸이 몇 개인지 세어 돌려주는 함수 `public int CountSavedSlots()`를 `InventoryDatabase`에 더하고, `InventoryDbTester`에서 불러 `저장된 칸: N개`를 출력하세요.

- 입력: 08-9의 7번까지 마친 데이터베이스
- 출력: 예 `저장된 칸: 3개`
- 조건: `SELECT COUNT(*)`, `ExecuteScalar()`, `System.Convert.ToInt32` 사용. `using`으로 연결과 명령을 닫을 것

<details><summary>정답</summary>

```csharp
using (SqliteConnection connection = new SqliteConnection(connectionString))
{
    connection.Open();
    using (SqliteCommand command = connection.CreateCommand())
    {
        command.CommandText = "SELECT COUNT(*) FROM inventory_slots";
        return System.Convert.ToInt32(command.ExecuteScalar());
    }
}
```

부르는 쪽에서는 다음과 같이 씁니다.

```csharp
Debug.Log($"저장된 칸: {database.CountSavedSlots()}개");
```

</details>

### 3. 커밋을 빼면 생기는 일

`Save`에서 `transaction.Commit();`을 빼고 F5를 누르면 어떻게 되는지, 그 뒤 F9를 누르면 가방이 어떻게 되는지 쓰세요.

- 입력: 없음
- 출력: 두 줄
- 조건: 08-7의 롤백 설명 기준

<details><summary>정답</summary>

`using`이 끝나며 트랜잭션이 롤백되어 지우기와 넣기가 모두 없던 일이 됩니다. F9를 누르면 F5 전에 마지막으로 제대로 저장한 인벤토리가 돌아옵니다.

연결, 명령, 리더는 `using`으로 닫고, SQL에 들어갈 값은 늘 매개변수로 넘기며, 여러 문이 함께 성공해야 하는 저장은 트랜잭션으로 묶습니다.

</details>

---

[<< 이전 문서](./07-table-design.md) / [다음 문서 >>](./09-web-api-server.md)

[상위 문서로 돌아가기](./README.md)

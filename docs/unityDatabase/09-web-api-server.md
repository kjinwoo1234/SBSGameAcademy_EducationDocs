# Chapter 09 웹 API와 작은 랭킹 서버

## 학습 목표

- 클라이언트와 서버, HTTP 요청과 응답, GET과 POST, 상태 코드를 설명할 수 있다.
- C# 콘솔 앱에서 `HttpListener`로 요청을 받아 응답을 돌려주는 서버를 만들 수 있다.
- `System.Text.Json`으로 랭킹을 JSON으로 돌려주고, POST로 받은 JSON 점수를 검사해 받을 수 있다.
- 서버가 받은 점수를 Microsoft.Data.Sqlite로 데이터베이스에 저장하고, 브라우저와 `curl`로 확인할 수 있다.

## 본문

랭킹 서버는 Unity가 아니라 C# 과정에서 쓴 **Visual Studio 콘솔 앱**으로 만듭니다. Unity의 Lantern이 이 서버에 점수를 올리는 일은 Chapter 10에서 합니다.

### 09-1 클라이언트와 서버

Lantern에 "보스를 가장 빨리 쓰러뜨린 사람" 순위표를 붙이고 싶다고 합시다. Chapter 08까지 배운 저장은 모두 **내 PC 안**에 있습니다. 내 PC의 데이터베이스에는 내 기록만 있고, 친구의 기록은 친구 PC에 있습니다. 모두의 기록을 한 줄로 세우려면 **모두가 기록을 보내고 받아 가는 한 곳**이 필요합니다.

그 한 곳에서 늘 켜져 있으며 부탁을 기다리는 프로그램을 **서버**라고 합니다. 서버에 부탁을 보내는 쪽, 여기서는 각자의 PC에서 돌아가는 Lantern을 **클라이언트**라고 합니다. 식당으로 치면 서버는 주방, 클라이언트는 손님입니다. 손님은 주문을 넣고 음식을 받아 갈 뿐 주방 안을 직접 건드리지 않습니다.

```text
 Lantern (클라이언트 A) ──점수 올리기──▶ ┌────────────┐
 Lantern (클라이언트 B) ──순위 달라───▶ │ 랭킹 서버  │ ── ranking.db
 Lantern (클라이언트 B) ◀──순위표──────  └────────────┘
```

서버와 클라이언트는 **한 PC에서** 돌립니다. 한 PC 안에서 나 자신을 가리키는 주소가 `localhost`입니다. 친구 PC에서 접속하는 일은 C# 소켓 과정과 유니티 멀티플레이 과정에서 다룹니다.

### 09-2 HTTP 요청과 응답

클라이언트와 서버가 서로 알아듣으려면 말하는 형식을 정해 두어야 합니다. 웹 브라우저와 웹 사이트가 쓰는 약속이 **HTTP**이고, 게임 서버도 이 약속을 많이 씁니다. HTTP에서 클라이언트가 보내는 부탁을 **요청**, 서버가 돌려주는 대답을 **응답**이라고 합니다. 요청 하나에 응답 하나가 짝입니다.

| 요청에 들어 있는 것 | 예 | 뜻 |
|---|---|---|
| 메서드 | `GET`, `POST` | 무엇을 하려는가 |
| 주소 | `http://localhost:5000/scores?limit=3` | 어느 서버의 어느 자원에 |
| 헤더 | `Content-Type: application/json` | 덧붙이는 정보. 본문이 어떤 형식인지 등 |
| 본문 | `{"Name":"Arin","Score":1200}` | 함께 보내는 데이터. 없을 수도 있다 |

주소는 부분마다 뜻이 있습니다. `http://`는 HTTP로 말하겠다는 뜻, `localhost`는 서버 컴퓨터, `5000`은 그 컴퓨터 안에서 이 서버 프로그램을 찾는 번호인 **포트**, `/scores`는 서버 안의 자원 이름인 **경로**, `?limit=3`은 덧붙이는 조건인 **쿼리 문자열**입니다.

응답에는 본문 말고도 일이 어떻게 됐는지 알려 주는 세 자리 숫자 **상태 코드**가 들어 있습니다.

| 상태 코드 | 이름 | 뜻 |
|---|---|---|
| 200 | OK | 잘 됐다. 본문에 결과가 있다 |
| 201 | Created | 잘 됐고, 새로 하나 만들었다 |
| 400 | Bad Request | 요청이 잘못됐다. 보낸 쪽이 고쳐야 한다 |
| 404 | Not Found | 그런 주소는 없다 |
| 500 | Internal Server Error | 서버 안에서 문제가 났다. 서버가 고쳐야 한다 |

2로 시작하면 성공, 4로 시작하면 클라이언트 잘못, 5로 시작하면 서버 잘못입니다.

### 09-3 GET과 POST, 주소 정하기

메서드는 여러 가지가 있지만 랭킹 서버는 둘만 씁니다. **GET**은 "가져다 달라"입니다. 본문 없이 주소만 보내고, 서버의 데이터를 바꾸지 않습니다. 브라우저 주소창에 주소를 치는 것이 GET입니다. **POST**는 "이것을 받아 달라"입니다. 본문에 데이터를 담아 보내고, 서버는 그것으로 무언가를 새로 만듭니다.

랭킹 서버가 받을 요청을 먼저 정해 둡니다. 클라이언트가 서버에 부탁할 수 있는 일의 목록을 **API**라고 하고, HTTP 주소로 부탁하는 API를 **웹 API**라고 합니다.

| 메서드와 경로 | 요청 본문 | 응답 |
|---|---|---|
| `GET /scores?limit=10` | 없음 | 200, 점수 높은 순 랭킹 `{"Entries":[{"Name":"Arin","Score":1200}, …]}` |
| `POST /scores` | `{"Name":"Arin","Score":1200}` | 201, 등수 `{"Rank":2}`. 잘못된 점수면 400 |
| 그 밖의 주소 | | 404 |

같은 경로 `/scores`라도 메서드에 따라 하는 일이 다릅니다. JSON 키 이름을 `Name`, `Score`처럼 대문자로 시작하게 정한 것은 Chapter 02처럼 Unity 쪽 저장용 클래스의 `public` 필드 이름을 그대로 키로 쓰기 위해서입니다.

### 09-4 HttpListener로 첫 서버

C# 과정 Chapter 01처럼 Visual Studio에서 **새 프로젝트 만들기 > 콘솔 앱**으로 `RankingServer` 프로젝트를 만들고, **최상위 문 사용 안 함**에 체크합니다. 주문을 받는 일은 .NET에 들어 있는 **`HttpListener`**가 맡습니다. 정한 주소로 오는 HTTP 요청을 기다리다가, 요청이 오면 그 요청과 응답할 통로를 한 묶음으로 건네줍니다.

`Program.cs`를 아래로 바꾸고 실행합니다. 콘솔 창에 `서버 시작`이 뜨고 멈춰 있으면 요청을 기다리는 중입니다.

```csharp
using System;
using System.Net;
using System.Text;

class Program
{
    static void Main()
    {
        HttpListener listener = new HttpListener();
        listener.Prefixes.Add("http://localhost:5000/");
        listener.Start();
        Console.WriteLine("서버 시작: http://localhost:5000/");

        while (true)
        {
            HttpListenerContext context = listener.GetContext();
            HttpListenerRequest request = context.Request;
            HttpListenerResponse response = context.Response;

            Console.WriteLine($"{request.HttpMethod} {request.Url}");

            byte[] body = Encoding.UTF8.GetBytes("Lantern 랭킹 서버가 켜져 있습니다");
            response.StatusCode = 200;
            response.ContentType = "text/plain; charset=utf-8";
            response.OutputStream.Write(body, 0, body.Length);
            response.Close();
        }
    }
}
```

서버를 켠 채로 웹 브라우저 주소창에 `http://localhost:5000/`을 치고, 이어서 `http://localhost:5000/scores?limit=3`도 쳐 봅니다.

**예상 출력** (서버 콘솔 창)

```text
서버 시작: http://localhost:5000/
GET http://localhost:5000/
GET http://localhost:5000/scores?limit=3
```

브라우저에는 두 번 모두 `Lantern 랭킹 서버가 켜져 있습니다`가 보입니다. 브라우저에 따라 `/favicon.ico`를 달라는 GET이 한 줄 더 찍히기도 합니다. 브라우저가 탭에 보일 작은 그림을 저절로 달라고 하는 것입니다.

#### 코드 해석

- `listener.Prefixes.Add("http://localhost:5000/")`: 이 주소로 오는 요청을 받겠다고 등록합니다. 끝의 `/`를 빠뜨리면 예외가 납니다.
- `listener.Start()`: 받기를 시작합니다. 같은 포트를 다른 프로그램이 쓰고 있으면 여기서 예외가 납니다. 그때는 `5000`을 `5050`처럼 바꿉니다.
- `listener.GetContext()`: 요청이 올 때까지 **이 줄에서 기다립니다**. 요청이 오면 요청 `context.Request`와 응답 `context.Response`를 담은 묶음을 돌려줍니다.
- `while (true)`: 응답하고 나면 다시 다음 요청을 기다립니다. 서버는 끄기 전까지 계속 돕니다. 끌 때는 콘솔 창을 닫거나 `Ctrl + C`를 누릅니다.
- `Encoding.UTF8.GetBytes("…")`: 응답은 글자가 아니라 **바이트**, 곧 0~255 숫자의 줄로 보냅니다. 한글이 들어간 글자를 UTF-8 방식으로 바이트 배열 `byte[]`로 바꿉니다.
- `ContentType`: 응답 헤더입니다. `charset=utf-8`을 적어야 브라우저가 한글을 같은 방식으로 되돌려 읽습니다.
- `OutputStream.Write(body, 0, body.Length)`와 `Close()`: 바이트를 처음부터 끝까지 보내고 응답을 끝냅니다. `Close()`를 빠뜨리면 브라우저가 계속 기다립니다.

이 서버는 요청을 **한 번에 하나씩** 처리합니다. 한 요청에 응답하는 동안 들어온 다음 요청은 잠깐 줄을 섭니다. 작은 랭킹 서버는 이것으로 충분하고, 여러 요청을 동시에 처리하는 방법은 [C# 소켓 프로그래밍](../csharpSocket/README.md) 과정에서 다룹니다.

### 09-5 JSON으로 랭킹 돌려주기

이제 `GET /scores`에 랭킹을 JSON으로 돌려줍니다. Unity의 `JsonUtility`는 콘솔 앱에 없으므로, .NET에 들어 있는 **`System.Text.Json`**의 `JsonSerializer`를 씁니다. `JsonSerializer.Serialize(객체)`가 `JsonUtility.ToJson`과 같은 일을 합니다. 다른 점은 `JsonSerializer`가 필드가 아니라 **프로퍼티**를 JSON으로 바꾼다는 것입니다. 그래서 C# 과정 Chapter 10의 `{ get; set; }` 프로퍼티로 클래스를 만듭니다.

`Program.cs`를 아래로 바꿉니다. 아직 데이터베이스 없이, 코드에 적은 세 명으로 시험합니다.

```csharp
using System;
using System.Collections.Generic;
using System.Net;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Unicode;

class ScoreEntry
{
    public string Name { get; set; } = "";
    public int Score { get; set; }
}

class ScoreList
{
    public List<ScoreEntry> Entries { get; set; } = new List<ScoreEntry>();
}

class Program
{
    static readonly JsonSerializerOptions JsonOptions = new JsonSerializerOptions
    {
        Encoder = JavaScriptEncoder.Create(UnicodeRanges.All)
    };

    static void Main()
    {
        ScoreList ranking = new ScoreList();
        ranking.Entries.Add(new ScoreEntry { Name = "서아", Score = 1500 });
        ranking.Entries.Add(new ScoreEntry { Name = "아린", Score = 1200 });
        ranking.Entries.Add(new ScoreEntry { Name = "도윤", Score = 800 });

        HttpListener listener = new HttpListener();
        listener.Prefixes.Add("http://localhost:5000/");
        listener.Start();
        Console.WriteLine("서버 시작: http://localhost:5000/");

        while (true)
        {
            HttpListenerContext context = listener.GetContext();
            HttpListenerRequest request = context.Request;
            string path = request.Url?.AbsolutePath ?? "";
            Console.WriteLine($"{request.HttpMethod} {path}");

            if (request.HttpMethod == "GET" && path == "/scores")
            {
                string json = JsonSerializer.Serialize(ranking, JsonOptions);
                Send(context.Response, 200, json);
            }
            else
            {
                Send(context.Response, 404, "{\"Error\":\"없는 주소입니다\"}");
            }
        }
    }

    static void Send(HttpListenerResponse response, int statusCode, string json)
    {
        byte[] body = Encoding.UTF8.GetBytes(json);
        response.StatusCode = statusCode;
        response.ContentType = "application/json; charset=utf-8";
        response.OutputStream.Write(body, 0, body.Length);
        response.Close();
    }
}
```

실행하고 브라우저에서 `http://localhost:5000/scores`와 `http://localhost:5000/nothing`을 차례로 엽니다.

**예상 결과** (브라우저 화면)

```text
{"Entries":[{"Name":"서아","Score":1500},{"Name":"아린","Score":1200},{"Name":"도윤","Score":800}]}
{"Error":"없는 주소입니다"}
```

브라우저에 따라 JSON을 줄을 바꾸고 들여써서 보기 좋게 펼쳐 보여 주기도 합니다. 모양만 다르고 내용은 같습니다.

#### 코드 해석

- `class ScoreEntry`, `class ScoreList`: 09-3에서 정한 JSON 모양과 같습니다. `Entries`가 배열이 됩니다. Chapter 02의 주의처럼, 맨 바깥을 `{ }` 객체로 감싸 두어야 Unity의 `JsonUtility`가 읽을 수 있습니다.
- `= "";`와 `= new List<ScoreEntry>()`: 처음 값을 넣어 둡니다. 넣지 않으면 Visual Studio가 C# 과정 Chapter 26의 null 경고를 띄웁니다.
- `JsonOptions`: `JsonSerializer`는 따로 정하지 않으면 한글을 `\uC11C\uC544`처럼 번호로 바꿔 적습니다. 틀린 것은 아니지만 사람이 읽기 어려우므로 모든 글자를 그대로 쓰게 설정합니다. 이 설정은 바뀌지 않으므로 `static readonly`로 한 번만 만듭니다. `readonly`는 처음 넣은 뒤 다시 대입하지 못하게 막는 표시입니다.
- `request.Url?.AbsolutePath ?? ""`: 주소에서 경로 `/scores`만 꺼냅니다. `?limit=3` 같은 쿼리 문자열은 빠집니다. `Url`이 `null`일 수 있다고 알려져 있어 C# 과정 Chapter 26의 `?.`와 `??`로 받습니다.
- `Send`: 상태 코드와 JSON 본문을 보내는 일을 함수로 묶었습니다. 이제 `Content-Type`은 JSON이라는 뜻의 `application/json`입니다.
- 404 본문의 `\"`: C# 문자열 안에서 JSON의 큰따옴표를 적는 방법입니다. Chapter 02와 같습니다.

### 09-6 POST로 점수 받기

이제 클라이언트가 보낸 점수를 받습니다. POST 요청의 본문은 `request.InputStream`으로 들어옵니다. 바이트의 흐름이라, C# 과정 Chapter 21의 `StreamReader`로 감싸 `ReadToEnd()`로 글자 전체를 읽습니다. 읽은 JSON은 **`JsonSerializer.Deserialize<클래스>(글)`**로 객체로 바꿉니다. `JsonUtility.FromJson`과 같은 일입니다.

받은 데이터는 **믿지 않고 검사합니다**. 클라이언트는 실수로, 또는 일부러 엉뚱한 값을 보낼 수 있습니다. JSON이 아닌 글이 오거나, 이름이 비었거나, 점수가 음수면 400으로 거절합니다.

`Program.cs`를 아래로 바꿉니다. 09-5의 세 명은 지우고, 받은 점수만 메모리의 목록에 모읍니다.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Unicode;

class ScoreEntry
{
    public string Name { get; set; } = "";
    public int Score { get; set; }
}

class ScoreList
{
    public List<ScoreEntry> Entries { get; set; } = new List<ScoreEntry>();
}

class Program
{
    static readonly JsonSerializerOptions JsonOptions = new JsonSerializerOptions
    {
        Encoder = JavaScriptEncoder.Create(UnicodeRanges.All)
    };

    static readonly ScoreList ranking = new ScoreList();

    static void Main()
    {
        HttpListener listener = new HttpListener();
        listener.Prefixes.Add("http://localhost:5000/");
        listener.Start();
        Console.WriteLine("서버 시작: http://localhost:5000/");

        while (true)
        {
            HttpListenerContext context = listener.GetContext();
            HttpListenerRequest request = context.Request;
            string path = request.Url?.AbsolutePath ?? "";
            Console.WriteLine($"{request.HttpMethod} {path}");

            if (request.HttpMethod == "GET" && path == "/scores")
            {
                Send(context.Response, 200, JsonSerializer.Serialize(ranking, JsonOptions));
            }
            else if (request.HttpMethod == "POST" && path == "/scores")
            {
                HandlePost(context);
            }
            else
            {
                Send(context.Response, 404, "{\"Error\":\"없는 주소입니다\"}");
            }
        }
    }

    static void HandlePost(HttpListenerContext context)
    {
        string text;
        using (StreamReader reader = new StreamReader(context.Request.InputStream, Encoding.UTF8))
        {
            text = reader.ReadToEnd();
        }

        ScoreEntry? entry;
        try
        {
            entry = JsonSerializer.Deserialize<ScoreEntry>(text);
        }
        catch (JsonException)
        {
            Send(context.Response, 400, "{\"Error\":\"JSON 형식이 아닙니다\"}");
            return;
        }

        if (entry == null || entry.Name == null || entry.Name.Length == 0 || entry.Name.Length > 12 || entry.Score < 0)
        {
            Send(context.Response, 400, "{\"Error\":\"이름이나 점수가 올바르지 않습니다\"}");
            return;
        }

        ranking.Entries.Add(entry);
        ranking.Entries.Sort((a, b) => b.Score.CompareTo(a.Score));
        Console.WriteLine($"  저장: {entry.Name} {entry.Score}");
        Send(context.Response, 201, JsonSerializer.Serialize(entry, JsonOptions));
    }

    static void Send(HttpListenerResponse response, int statusCode, string json)
    {
        byte[] body = Encoding.UTF8.GetBytes(json);
        response.StatusCode = statusCode;
        response.ContentType = "application/json; charset=utf-8";
        response.OutputStream.Write(body, 0, body.Length);
        response.Close();
    }
}
```

브라우저 주소창으로는 POST를 보낼 수 없습니다. Windows에 들어 있는 명령 프로그램 **`curl`**로 보냅니다. 시작 메뉴에서 **명령 프롬프트**를 열고, 서버를 켠 채로 아래 명령을 한 줄씩 칩니다. PowerShell에서는 `curl`이 다른 명령으로 바뀌어 동작하므로 꼭 명령 프롬프트를 씁니다. 명령 프롬프트로 한글을 보내면 글자가 깨질 수 있어 이름은 영어로 적습니다.

```text
curl -X POST -H "Content-Type: application/json" -d "{\"Name\":\"Arin\",\"Score\":1200}" http://localhost:5000/scores
curl -X POST -H "Content-Type: application/json" -d "{\"Name\":\"Doyun\",\"Score\":1500}" http://localhost:5000/scores
curl -X POST -d "hello" http://localhost:5000/scores
curl -X POST -d "{\"Name\":\"\",\"Score\":5}" http://localhost:5000/scores
curl http://localhost:5000/scores
```

**예상 출력** (명령 프롬프트, 명령마다 한 줄)

```text
{"Name":"Arin","Score":1200}
{"Name":"Doyun","Score":1500}
{"Error":"JSON 형식이 아닙니다"}
{"Error":"이름이나 점수가 올바르지 않습니다"}
{"Entries":[{"Name":"Doyun","Score":1500},{"Name":"Arin","Score":1200}]}
```

#### 명령어 해석

- `curl 주소`: 그 주소로 GET을 보내고 응답 본문을 보여 줍니다.
- `-X POST`: 메서드를 POST로 바꿉니다.
- `-H "Content-Type: application/json"`: 헤더를 붙입니다. 본문이 JSON이라고 알립니다.
- `-d "…"`: 본문입니다. 명령 프롬프트에서 큰따옴표 안에 큰따옴표를 넣으려면 `\"`로 적습니다.
- 응답 상태 코드까지 보려면 `curl` 바로 뒤에 `-i`를 붙입니다. 첫 줄에 `HTTP/1.1 201 Created`나 `HTTP/1.1 400 Bad Request`가 보입니다.

#### 코드 해석

- `new StreamReader(context.Request.InputStream, Encoding.UTF8)`와 `ReadToEnd()`: 요청 본문의 바이트를 UTF-8 글자로 되돌려 끝까지 읽습니다. `using`으로 닫습니다.
- `ScoreEntry? entry`: `Deserialize`는 본문이 `null`이라는 JSON이면 `null`을 돌려줄 수 있어 `?`를 붙인 타입으로 받습니다.
- `catch (JsonException)`: JSON이 아닌 글이면 이 예외가 납니다. 잡지 않으면 서버 프로그램 전체가 멈춥니다.
- 이름 검사: `null`, 빈 이름, 12글자보다 긴 이름을 막습니다. JSON 키 이름은 **대소문자까지 같아야** 들어갑니다. `{"name":"Arin"}`처럼 소문자로 보내면 `Name`이 빈 채로 남아 400이 됩니다.
- `ranking.Entries.Sort((a, b) => b.Score.CompareTo(a.Score))`: C# 과정 Chapter 17의 람다로, 점수가 큰 것이 앞에 오게 줄 세웁니다. `a`와 `b`의 자리를 바꿔 내림차순이 됩니다.

서버를 껐다 켜고 `curl http://localhost:5000/scores`를 쳐 보면 `{"Entries":[]}`입니다. 점수가 메모리에만 있어서 서버를 끄면 사라졌습니다. Chapter 01에서 본 문제가 서버에서도 똑같이 생깁니다.

### 09-7 SQLite에 저장하기

서버를 꺼도 점수가 남도록 SQLite 데이터베이스에 저장합니다. 콘솔 앱에서는 Microsoft가 만든 **Microsoft.Data.Sqlite**를 씁니다. 이것은 **NuGet**이라는 .NET 기능 묶음 저장소에서 받습니다. NuGet 패키지는 Visual Studio가 받아 프로젝트에 넣어 주므로, Chapter 08처럼 파일을 직접 찾아 넣을 필요가 없습니다. `sqlite3.dll`에 해당하는 본체도 함께 들어옵니다.

1. 솔루션 탐색기에서 `RankingServer` 프로젝트를 우클릭하고 **NuGet 패키지 관리**를 누른다.
2. **찾아보기** 탭의 검색 칸에 `Microsoft.Data.Sqlite`를 친다.
3. 목록에서 만든 곳이 Microsoft인 `Microsoft.Data.Sqlite`를 고르고 **설치**를 누른다. 확인 창이 뜨면 **적용**을 누른다.

![Visual Studio의 NuGet 패키지 관리자: 1 찾아보기 탭, 2 검색 칸의 Microsoft.Data.Sqlite, 3 목록에서 고른 Microsoft.Data.Sqlite, 4 설치 버튼](./img/09-nuget-sqlite.png)

Microsoft.Data.Sqlite의 클래스 이름은 Chapter 08의 Mono.Data.Sqlite와 거의 같습니다. `SqliteConnection`, `SqliteCommand`, `SqliteDataReader`, `Parameters.AddWithValue`를 그대로 씁니다. 다른 것은 맨 위의 `using Microsoft.Data.Sqlite;` 한 줄입니다.

`Program.cs`를 아래로 바꿉니다. 09-6의 메모리 목록 대신 데이터베이스에 넣고, GET은 Chapter 04의 `ORDER BY … LIMIT`으로 꺼냅니다. POST의 응답은 09-3에서 정한 대로 등수입니다.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Unicode;
using Microsoft.Data.Sqlite;

class ScoreEntry
{
    public string Name { get; set; } = "";
    public int Score { get; set; }
}

class ScoreList
{
    public List<ScoreEntry> Entries { get; set; } = new List<ScoreEntry>();
}

class SubmitResult
{
    public int Rank { get; set; }
}

class Program
{
    const string ConnectionString = "Data Source=ranking.db";

    static readonly JsonSerializerOptions JsonOptions = new JsonSerializerOptions
    {
        Encoder = JavaScriptEncoder.Create(UnicodeRanges.All)
    };

    static void Main()
    {
        CreateTable();

        HttpListener listener = new HttpListener();
        listener.Prefixes.Add("http://localhost:5000/");
        listener.Start();
        Console.WriteLine("서버 시작: http://localhost:5000/");

        while (true)
        {
            HttpListenerContext context = listener.GetContext();
            HttpListenerRequest request = context.Request;
            string path = request.Url?.AbsolutePath ?? "";
            Console.WriteLine($"{request.HttpMethod} {path}");

            try
            {
                if (request.HttpMethod == "GET" && path == "/scores")
                {
                    HandleGet(context);
                }
                else if (request.HttpMethod == "POST" && path == "/scores")
                {
                    HandlePost(context);
                }
                else
                {
                    Send(context.Response, 404, "{\"Error\":\"없는 주소입니다\"}");
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"  서버 오류: {ex.Message}");
                Send(context.Response, 500, "{\"Error\":\"서버 오류\"}");
            }
        }
    }

    static void CreateTable()
    {
        using (SqliteConnection connection = new SqliteConnection(ConnectionString))
        {
            connection.Open();
            using (SqliteCommand command = connection.CreateCommand())
            {
                command.CommandText =
                    "CREATE TABLE IF NOT EXISTS scores (" +
                    "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                    "name TEXT, " +
                    "score INTEGER)";
                command.ExecuteNonQuery();
            }
        }
    }

    static void HandleGet(HttpListenerContext context)
    {
        int limit = 10;
        string? limitText = context.Request.QueryString["limit"];
        if (limitText != null && int.TryParse(limitText, out int parsed) && parsed >= 1 && parsed <= 100)
        {
            limit = parsed;
        }

        ScoreList ranking = new ScoreList();
        using (SqliteConnection connection = new SqliteConnection(ConnectionString))
        {
            connection.Open();
            using (SqliteCommand command = connection.CreateCommand())
            {
                command.CommandText = "SELECT name, score FROM scores ORDER BY score DESC, id LIMIT @limit";
                command.Parameters.AddWithValue("@limit", limit);
                using (SqliteDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        ranking.Entries.Add(new ScoreEntry { Name = reader.GetString(0), Score = reader.GetInt32(1) });
                    }
                }
            }
        }
        Send(context.Response, 200, JsonSerializer.Serialize(ranking, JsonOptions));
    }

    static void HandlePost(HttpListenerContext context)
    {
        string text;
        using (StreamReader reader = new StreamReader(context.Request.InputStream, Encoding.UTF8))
        {
            text = reader.ReadToEnd();
        }

        ScoreEntry? entry;
        try
        {
            entry = JsonSerializer.Deserialize<ScoreEntry>(text);
        }
        catch (JsonException)
        {
            Send(context.Response, 400, "{\"Error\":\"JSON 형식이 아닙니다\"}");
            return;
        }

        if (entry == null || entry.Name == null || entry.Name.Length == 0 || entry.Name.Length > 12 || entry.Score < 0)
        {
            Send(context.Response, 400, "{\"Error\":\"이름이나 점수가 올바르지 않습니다\"}");
            return;
        }

        SubmitResult result = new SubmitResult();
        using (SqliteConnection connection = new SqliteConnection(ConnectionString))
        {
            connection.Open();
            using (SqliteCommand command = connection.CreateCommand())
            {
                command.CommandText = "INSERT INTO scores (name, score) VALUES (@name, @score)";
                command.Parameters.AddWithValue("@name", entry.Name);
                command.Parameters.AddWithValue("@score", entry.Score);
                command.ExecuteNonQuery();
            }
            using (SqliteCommand command = connection.CreateCommand())
            {
                command.CommandText = "SELECT COUNT(*) FROM scores WHERE score > @score";
                command.Parameters.AddWithValue("@score", entry.Score);
                int higher = Convert.ToInt32(command.ExecuteScalar());
                result.Rank = higher + 1;
            }
        }

        Console.WriteLine($"  저장: {entry.Name} {entry.Score} → {result.Rank}등");
        Send(context.Response, 201, JsonSerializer.Serialize(result, JsonOptions));
    }

    static void Send(HttpListenerResponse response, int statusCode, string json)
    {
        byte[] body = Encoding.UTF8.GetBytes(json);
        response.StatusCode = statusCode;
        response.ContentType = "application/json; charset=utf-8";
        response.OutputStream.Write(body, 0, body.Length);
        response.Close();
    }
}
```

서버를 켜고 명령 프롬프트에서 점수 넷을 올린 뒤 랭킹을 받아 봅니다.

```text
curl -X POST -d "{\"Name\":\"Arin\",\"Score\":1200}" http://localhost:5000/scores
curl -X POST -d "{\"Name\":\"Doyun\",\"Score\":800}" http://localhost:5000/scores
curl -X POST -d "{\"Name\":\"Seoa\",\"Score\":1500}" http://localhost:5000/scores
curl -X POST -d "{\"Name\":\"Hajun\",\"Score\":1200}" http://localhost:5000/scores
curl http://localhost:5000/scores?limit=3
```

**예상 출력** (명령 프롬프트, 처음 실행해 데이터베이스가 빈 경우)

```text
{"Rank":1}
{"Rank":2}
{"Rank":1}
{"Rank":2}
{"Entries":[{"Name":"Seoa","Score":1500},{"Name":"Arin","Score":1200},{"Name":"Hajun","Score":1200}]}
```

**예상 출력** (서버 콘솔 창)

```text
서버 시작: http://localhost:5000/
POST /scores
  저장: Arin 1200 → 1등
POST /scores
  저장: Doyun 800 → 2등
POST /scores
  저장: Seoa 1500 → 1등
POST /scores
  저장: Hajun 1200 → 2등
GET /scores
```

이번에는 서버를 껐다 켠 뒤 `curl http://localhost:5000/scores`를 쳐도 네 명이 그대로 나옵니다.

#### 코드 해석

- `"Data Source=ranking.db"`: 파일 이름만 적었으므로 프로그램이 실행된 폴더에 생깁니다. Visual Studio로 실행하면 프로젝트 폴더 안의 `bin\Debug\net버전` 폴더입니다. DB Browser로 열어 `scores` 테이블을 볼 수 있습니다.
- `try`와 `catch (Exception ex)`: 요청 하나를 처리하다 예상하지 못한 오류가 나도 서버 전체가 멈추지 않고 500으로 대답한 뒤 다음 요청을 받습니다.
- `context.Request.QueryString["limit"]`: 쿼리 문자열 `?limit=3`에서 `limit`의 값 `"3"`을 꺼냅니다. 없으면 `null`이라 `string?`로 받습니다.
- `int.TryParse(…) && parsed >= 1 && parsed <= 100`: Chapter 03처럼 숫자가 아니거나 너무 큰 값은 무시하고 10을 씁니다. 누군가 `limit=1000000`을 보내 서버를 느리게 만드는 것을 막습니다.
- `ORDER BY score DESC, id`: 점수가 같으면 `id`가 작은 쪽, 곧 **먼저 올린 사람**이 앞입니다. Chapter 04의 두 번째 기준입니다.
- 모든 값을 Chapter 08처럼 **매개변수**로 넘깁니다. 이름 칸에 SQL을 적어 보내는 SQL 인젝션은 서버에서 특히 위험합니다. 서버의 데이터베이스는 모든 플레이어의 것이기 때문입니다.
- 등수 `SELECT COUNT(*) … WHERE score > @score`: 내 점수보다 높은 점수의 개수에 1을 더하면 내 등수입니다. 점수가 같은 Arin과 Hajun은 둘 다 2등입니다.
- `Convert.ToInt32(…)`: `ExecuteScalar()`가 돌려주는 `object`를 `int`로 바꿉니다. C# 과정 Chapter 04에서 본 변환 함수입니다.

| 문제 | 확인할 것 |
|---|---|
| `listener.Start()`에서 `HttpListenerException`, 액세스 거부 | 주소를 `http://localhost:포트/`로 적었는지. `http://+:5000/`이나 `http://*:5000/`은 관리자 권한이 필요하다 |
| 같은 줄에서 다른 프로그램이 쓰고 있다는 예외 | 서버를 두 번 켰는지. 아니면 포트를 `5050`처럼 바꾼다 |
| 브라우저에서 연결할 수 없음 | 서버 콘솔 창이 켜져 있는지, 주소의 포트가 같은지 |
| 브라우저에서 한글이 깨짐 | `ContentType`에 `charset=utf-8`이 있는지 |
| `curl`이 이상한 오류를 냄 | PowerShell이 아니라 명령 프롬프트에서 쳤는지 |

### 09-8 따라하기 — 랭킹 서버

1. Visual Studio에서 콘솔 앱 `RankingServer`를 만든다.
2. 09-4의 첫 서버를 실행하고, 브라우저로 `http://localhost:5000/`을 열어 글이 보이고 서버 창에 요청이 찍히는지 확인한다.
3. 09-5로 바꿔 `/scores`에서 JSON이, `/nothing`에서 404 JSON이 오는지 확인한다.
4. 09-6으로 바꿔 명령 프롬프트의 `curl`로 점수를 올리고, 잘못된 본문이 400으로 거절되는지 `-i`를 붙여 상태 코드까지 확인한다.
5. NuGet으로 Microsoft.Data.Sqlite를 설치하고 09-7로 바꾼다. 점수 넷을 올리고 등수와 랭킹을 확인한다.
6. 서버를 껐다 켜도 랭킹이 남는지 확인하고, `bin\Debug` 아래의 `ranking.db`를 DB Browser로 열어 `scores` 테이블을 본다. 본 뒤에는 DB Browser를 닫는다.
7. Chapter 10에서 Unity가 이 서버를 쓰므로 서버 프로젝트를 지우지 않는다.

## 연습문제

### 1. 요청별 상태 코드

아래 요청마다 서버가 돌려주는 상태 코드를 쓰세요. (가) `GET /scores`, (나) `GET /score`, (다) 본문 `{"Name":"Arin","Score":-5}`인 `POST /scores`, (라) 본문 `{"Name":"Arin","Score":300}`인 `POST /scores`

- 입력: 09-7의 서버
- 출력: 네 줄. 예 `(가) 200`
- 조건: 09-2의 상태 코드 표 기준

<details><summary>정답</summary>

(가) 200, (나) 경로가 달라 404, (다) 점수가 음수라 400, (라) 201

</details>

### 2. 점수 개수 알려 주기

`GET /scores/count`를 보내면 저장된 점수의 개수를 `{"Count":4}`처럼 돌려주는 기능을 더하세요.

- 입력: 브라우저 주소창에 `http://localhost:5000/scores/count`
- 출력: 09-7의 네 명을 올렸다면 `{"Count":4}`
- 조건: `class CountResult { public int Count { get; set; } }`를 만들고, `SELECT COUNT(*)`와 `ExecuteScalar()` 사용. `if`의 경로 비교를 하나 더할 것

<details><summary>정답</summary>

09-7의 `Program.cs`에서 세 곳을 고칩니다. 먼저 결과를 담을 클래스를 `SubmitResult` 아래에 더합니다.

```csharp
class CountResult
{
    public int Count { get; set; }
}
```

다음으로 `Main`의 `if` 사슬에 경로 비교를 하나 더합니다.

```csharp
if (request.HttpMethod == "GET" && path == "/scores")
{
    HandleGet(context);
}
else if (request.HttpMethod == "POST" && path == "/scores")
{
    HandlePost(context);
}
else if (request.HttpMethod == "GET" && path == "/scores/count")
{
    HandleCount(context);
}
else
{
    Send(context.Response, 404, "{\"Error\":\"없는 주소입니다\"}");
}
```

마지막으로 `HandlePost` 아래에 `HandleCount` 메서드를 더합니다.

```csharp
static void HandleCount(HttpListenerContext context)
{
    int count;
    using (SqliteConnection connection = new SqliteConnection(ConnectionString))
    {
        connection.Open();
        using (SqliteCommand command = connection.CreateCommand())
        {
            command.CommandText = "SELECT COUNT(*) FROM scores";
            count = Convert.ToInt32(command.ExecuteScalar());
        }
    }
    Send(context.Response, 200, JsonSerializer.Serialize(new CountResult { Count = count }, JsonOptions));
}
```

네 명을 올린 상태에서 주소를 열면 `{"Count":4}`가 나옵니다.

</details>

### 3. 쓸 수 없는 이름 거절

이름이 `admin`인 점수는 받지 않도록 POST 검사에 조건을 더하세요. 거절할 때는 400과 `{"Error":"쓸 수 없는 이름입니다"}`를 돌려줍니다.

- 입력: `curl -X POST -d "{\"Name\":\"admin\",\"Score\":10}" http://localhost:5000/scores`
- 출력: `{"Error":"쓸 수 없는 이름입니다"}`
- 조건: 기존 검사 `if`와 따로 두어, 오류 문장이 구별되게 할 것

<details><summary>정답</summary>

기존 검사 `if` 다음에 아래를 넣습니다.

```csharp
if (entry.Name == "admin")
{
    Send(context.Response, 400, "{\"Error\":\"쓸 수 없는 이름입니다\"}");
    return;
}
```

공통으로, 서버는 요청마다 메서드와 경로로 갈래를 나누고, 받은 데이터는 늘 검사하며, 결과를 상태 코드와 JSON 본문으로 돌려줍니다.

</details>

---

[<< 이전 문서](./08-unity-sqlite.md) / [다음 문서 >>](./10-unitywebrequest-ranking.md)

[상위 문서로 돌아가기](./README.md)

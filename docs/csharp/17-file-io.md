# Chapter 17 파일 입출력

## 학습 목표

- 프로그램이 끝나면 변수의 값이 사라지는 이유를 설명하고, 파일이 왜 필요한지 말할 수 있다.
- `File.WriteAllText`, `File.ReadAllText`로 텍스트 파일을 쓰고 읽을 수 있다.
- Visual Studio에서 실행한 프로그램이 만든 파일을 `bin\Debug\net…` 폴더에서 찾아 메모장으로 열 수 있다.
- 상대 경로와 절대 경로, 프로그램의 작업 폴더를 설명할 수 있다.
- `File.WriteAllLines`, `File.ReadAllLines`, `File.AppendAllText`로 줄 단위로 쓰고 읽고 이어 쓸 수 있다.
- 숫자를 파일에 저장했다가 다시 숫자로 바꿔 쓸 수 있다.
- 경로 문자열의 `\`를 `\\`나 축자 문자열 `@"..."`로 바르게 적고, `Path.Combine`으로 경로를 만들 수 있다.
- `Directory.CreateDirectory`로 폴더를 만들고 `File.Delete`로 파일을 지울 수 있다.
- 파일이 없거나 읽기에 실패하는 경우를 `File.Exists`와 `try-catch`로 처리할 수 있다.
- 객체의 상태를 `키=값` 형식이나 쉼표로 구분한 줄로 저장하고, 다시 객체로 불러올 수 있다.

## 본문

### 17-1 프로그램이 끝나면 사라지는 값

다음 프로그램은 용사가 슬라임을 처치해 골드 100을 얻는 장면입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 0;
        Console.WriteLine($"시작 골드: {gold}");

        gold += 100;
        Console.WriteLine($"슬라임을 처치했습니다. 골드: {gold}");
    }
}
```

**실행 결과**

```text
시작 골드: 0
슬라임을 처치했습니다. 골드: 100
```

한 번 더 실행해도 결과는 똑같습니다.

```text
시작 골드: 0
슬라임을 처치했습니다. 골드: 100
```

- 첫 실행에서 얻은 골드 100이 두 번째 실행의 시작 골드에 남아 있지 않습니다.
- 변수는 프로그램이 실행되는 동안에만 있는 저장소입니다. `Main`이 끝나 프로그램이 종료되면 변수와 그 안의 값도 함께 사라집니다. 다음 실행은 `int gold = 0;`부터 다시 시작합니다.

게임을 껐다 켜도 골드와 레벨이 남아 있으려면, 프로그램이 끝나도 사라지지 않는 곳에 값을 적어 두어야 합니다. 그곳이 **파일**입니다. 파일은 하드 디스크나 SSD 같은 저장 장치에 이름을 붙여 저장한 데이터 묶음입니다. 메모장으로 만든 `.txt` 파일, Visual Studio가 만든 `Program.cs`도 모두 파일입니다.

| 저장소 | 언제까지 남나 | 예 |
|---|---|---|
| 변수 | 프로그램이 끝날 때까지 | `int gold = 100;` |
| 파일 | 지우기 전까지 | `save.txt` |

프로그램이 파일에 데이터를 적는 것을 **파일 쓰기**, 파일에 적힌 데이터를 가져오는 것을 **파일 읽기**라고 하고, 둘을 합쳐 **파일 입출력**이라고 합니다. 게임의 세이브 파일, 설정 파일, 기록 파일이 모두 파일 입출력으로 만들어집니다.

C#에서 파일을 다루는 기능은 `System.IO`라는 네임스페이스에 들어 있습니다. IO는 Input/Output, 곧 입출력의 줄임말입니다. 그래서 파일을 다루는 프로그램은 맨 위에 `using System;` 아래로 한 줄을 더 적습니다.

```csharp
using System;
using System.IO;
```

Chapter 09에서 본 암시적 using 덕분에 새 프로젝트에서는 이 줄이 없어도 빌드는 됩니다. 그래도 이 과정은 프로그램이 파일을 다룬다는 것이 눈에 보이도록 `using System.IO;`를 항상 직접 적습니다.

### 17-2 `File.WriteAllText`로 파일 쓰기

**`File.WriteAllText(경로, 내용)`**는 문자열 하나를 통째로 파일에 씁니다. `File`은 파일을 다루는 정적 클래스이고, `WriteAllText`는 "모든 텍스트를 쓴다"는 뜻의 정적 메서드입니다. `Console.WriteLine`처럼 클래스 이름 뒤에 점을 찍고 부릅니다.

| 인자 | 타입 | 뜻 |
|---|---|---|
| 첫째 | `string` | 파일의 **경로**. 파일이 어디에 있는지, 이름이 무엇인지 적은 문자열 |
| 둘째 | `string` | 파일에 적을 내용 |

경로에 파일 이름만 적으면 프로그램이 실행되는 폴더에 그 이름으로 파일이 생깁니다. 그 폴더가 어디인지는 17-3에서 찾아갑니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "save.txt";
        File.WriteAllText(path, "용사 Kim 레벨 5 골드 120");
        Console.WriteLine("저장 완료");
    }
}
```

**실행 결과**

```text
저장 완료
```

- 콘솔에는 `저장 완료`만 나옵니다. `WriteAllText`는 파일에 쓰기만 하고 콘솔에는 아무것도 출력하지 않습니다.
- 눈에 보이지 않지만 실행 폴더에 `save.txt` 파일이 새로 생겼고, 그 안에 `용사 Kim 레벨 5 골드 120`이 적혀 있습니다.
- 파일 이름을 변수 `path`에 담아 두었습니다. 같은 파일을 쓰고 읽을 때 이름을 한 곳에서만 적으면 오타로 다른 파일을 가리키는 실수를 줄일 수 있습니다.

`WriteAllText`는 상황에 따라 다음처럼 동작합니다.

| 상황 | 동작 |
|---|---|
| 파일이 없을 때 | 새 파일을 만들고 내용을 씁니다. |
| 파일이 이미 있을 때 | 원래 내용을 모두 지우고 새 내용으로 **덮어씁니다**. 묻지도 알리지도 않습니다. |

덮어쓰기는 세이브 파일에 딱 맞는 동작입니다. 저장할 때마다 최신 상태 하나만 남으면 되기 때문입니다. 반대로 기록을 쌓아야 하는 파일에 `WriteAllText`를 쓰면 이전 기록이 사라집니다. 기록을 쌓는 방법은 17-7에서 다룹니다.

파일은 UTF-8이라는 방식으로 저장됩니다. UTF-8은 한글과 영어를 모두 담을 수 있는 글자 저장 방식이라, 메모장으로 열어도 한글이 깨지지 않습니다.

### 17-3 파일은 어디에 생기나

17-2의 프로그램을 Visual Studio에서 `Ctrl + F5`로 실행했다면 `save.txt`는 소스 코드 `Program.cs`가 있는 폴더가 아니라 실행 파일이 있는 폴더에 생깁니다. 이 과정의 예제 프로젝트가 `C:\CSharpStudy\FileStudy`에 있다면 위치는 다음과 같습니다.

```text
C:\CSharpStudy\
└── FileStudy\                     솔루션 폴더
    └── FileStudy\                 프로젝트 폴더
        ├── FileStudy.csproj
        ├── Program.cs             소스 코드
        └── bin\
            └── Debug\
                └── net8.0\        실행 파일이 있는 폴더
                    ├── FileStudy.exe
                    ├── FileStudy.dll
                    └── save.txt   프로그램이 만든 파일
```

`net8.0`의 숫자는 프로젝트를 만들 때 고른 .NET 버전에 따라 `net9.0`, `net10.0`처럼 다릅니다.

Visual Studio에서 이 파일을 찾아 여는 순서는 다음과 같습니다.

1. 17-2의 프로그램을 `Ctrl + F5`로 실행해 콘솔에 `저장 완료`가 나온 것을 확인하고 콘솔 창을 닫습니다.
2. **솔루션 탐색기**에서 프로젝트 이름 `FileStudy`를 마우스 오른쪽 버튼으로 누르고 **파일 탐색기에서 폴더 열기**를 누릅니다. 파일 탐색기에 프로젝트 폴더가 열립니다.
3. `bin` 폴더, `Debug` 폴더, `net8.0` 폴더를 차례로 더블클릭합니다. `FileStudy.exe`, `FileStudy.dll`과 함께 `save.txt`가 보입니다.
4. `save.txt`를 더블클릭합니다. 메모장이 열리고 `용사 Kim 레벨 5 골드 120`이 보입니다.

파일 탐색기에서 확장자 `.txt`가 보이지 않으면 `save`라고만 보입니다. 같은 파일입니다.

**작업 폴더**

`"save.txt"`처럼 폴더 없이 이름만 적은 경로는 "지금 기준이 되는 폴더 안의 `save.txt`"라는 뜻입니다. 이 기준 폴더를 프로그램의 **작업 폴더**라고 합니다. Visual Studio는 프로그램을 실행할 때 실행 파일이 있는 `bin\Debug\net8.0` 폴더를 작업 폴더로 정해 줍니다. 그래서 `save.txt`가 그 폴더에 생긴 것입니다.

작업 폴더는 `Directory.GetCurrentDirectory()`로 직접 출력해 볼 수 있습니다. `Directory`는 폴더를 다루는 정적 클래스이고, Directory는 폴더를 뜻하는 영어 낱말입니다. `GetCurrentDirectory`는 "현재 폴더를 가져온다"는 뜻으로, 작업 폴더의 전체 경로를 문자열로 돌려줍니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        File.WriteAllText("save.txt", "용사 Kim 레벨 5 골드 120");
        Console.WriteLine("저장 완료");
        Console.WriteLine($"작업 폴더: {Directory.GetCurrentDirectory()}");
    }
}
```

**실행 결과** (Visual Studio에서 `Ctrl + F5`로 실행한 예)

```text
저장 완료
작업 폴더: C:\CSharpStudy\FileStudy\FileStudy\bin\Debug\net8.0
```

- 작업 폴더가 프로젝트 폴더 안의 `bin\Debug\net8.0`으로 나옵니다. `save.txt`는 이 폴더에 생겼습니다.
- 출력되는 경로는 프로젝트를 만든 위치와 .NET 버전에 따라 컴퓨터마다 다릅니다.
- 같은 프로그램이라도 실행 방법이 바뀌면 작업 폴더도 바뀔 수 있습니다. 파일이 보이지 않을 때는 이 한 줄을 넣어 작업 폴더부터 확인합니다.

### 17-4 `File.ReadAllText`로 파일 읽기

**`File.ReadAllText(경로)`**는 파일에 적힌 내용 전체를 읽어 `string` 하나로 돌려줍니다. 돌려받은 문자열은 변수에 담아 출력하거나 가공합니다.

다음 프로그램은 파일에 쓰고 바로 읽은 뒤, 같은 파일에 다른 내용을 한 번 더 쓰고 다시 읽습니다. 17-2에서 말로 설명한 덮어쓰기를 눈으로 확인할 수 있습니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "save.txt";

        File.WriteAllText(path, "용사 Kim 골드 100");
        string text = File.ReadAllText(path);
        Console.WriteLine($"첫 번째로 읽은 내용: {text}");

        File.WriteAllText(path, "용사 Kim 골드 250");
        text = File.ReadAllText(path);
        Console.WriteLine($"두 번째로 읽은 내용: {text}");
    }
}
```

**실행 결과**

```text
첫 번째로 읽은 내용: 용사 Kim 골드 100
두 번째로 읽은 내용: 용사 Kim 골드 250
```

- `ReadAllText`가 돌려준 문자열이 파일에 쓴 문자열과 똑같습니다. 쓰기와 읽기가 짝을 이룹니다.
- 두 번째로 읽은 내용에는 `골드 100`이 남아 있지 않습니다. 두 번째 `WriteAllText`가 파일 전체를 덮어썼기 때문입니다.
- 프로그램을 다시 실행해도 결과는 같습니다. 실행할 때마다 처음에 `골드 100`으로 덮어쓰고 시작하기 때문입니다.

이제 읽기만 하는 프로그램을 따로 만들어 봅니다. 위 프로그램을 실행한 뒤 `Main`의 내용을 다음 두 줄로 바꾸고 다시 실행합니다.

```text
string text = File.ReadAllText("save.txt");
Console.WriteLine(text);
```

콘솔에 `용사 Kim 골드 250`이 나옵니다. 앞선 실행이 끝나 그 프로그램의 변수는 모두 사라졌지만 파일에 적은 내용은 남아 있어서, 다른 실행에서도 읽을 수 있습니다. 17-1의 골드가 사라지는 문제를 푸는 방법이 바로 이것입니다.

### 17-5 없는 파일을 읽으면

`ReadAllText`에 없는 파일의 경로를 주면 어떻게 될까요? 작업 폴더에 `missing.txt`가 없는 상태에서 다음 프로그램을 실행합니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string text = File.ReadAllText("missing.txt");
        Console.WriteLine(text);
    }
}
```

**실행 결과**

```text
Unhandled exception. System.IO.FileNotFoundException: Could not find file 'C:\CSharpStudy\FileStudy\FileStudy\bin\Debug\net8.0\missing.txt'.
File name: 'C:\CSharpStudy\FileStudy\FileStudy\bin\Debug\net8.0\missing.txt'
   at Microsoft.Win32.SafeHandles.SafeFileHandle.CreateFile(String fullPath, FileMode mode, FileAccess access, FileShare share, FileOptions options)
   at Microsoft.Win32.SafeHandles.SafeFileHandle.Open(String fullPath, FileMode mode, FileAccess access, FileShare share, FileOptions options, Int64 preallocationSize, Nullable`1 unixCreateMode)
   at System.IO.Strategies.OSFileStreamStrategy..ctor(String path, FileMode mode, FileAccess access, FileShare share, FileOptions options, Int64 preallocationSize, Nullable`1 unixCreateMode)
   at System.IO.Strategies.FileStreamHelpers.ChooseStrategyCore(String path, FileMode mode, FileAccess access, FileShare share, FileOptions options, Int64 preallocationSize, Nullable`1 unixCreateMode)
   at System.IO.StreamReader.ValidateArgsAndOpenPath(String path, Int32 bufferSize)
   at System.IO.File.ReadAllText(String path, Encoding encoding)
   at Program.Main() in ...\Program.cs:line 8
```

| 부분 | 뜻 |
|---|---|
| `System.IO.FileNotFoundException` | 예외의 종류입니다. 파일을 찾지 못했다는 예외입니다. |
| `Could not find file '...missing.txt'.` | 찾지 못한 파일의 전체 경로입니다. 프로그램이 작업 폴더에서 `missing.txt`를 찾았다는 것을 알 수 있습니다. |
| `File name: '...'` | 문제가 된 파일 이름을 한 번 더 알려 줍니다. |
| `at System.IO.File.ReadAllText(...)` 위의 줄들 | .NET 안쪽에서 파일을 여는 과정입니다. 우리가 고칠 곳이 아닙니다. |
| `at Program.Main() in ...\Program.cs:line 8` | 우리 코드에서 예외가 난 줄입니다. 8번째 줄 `File.ReadAllText`입니다. |

처리하지 않은 예외라서 프로그램이 그 자리에서 멈췄고, 9번째 줄의 `Console.WriteLine`은 실행되지 않았습니다. 게임이라면 세이브 파일이 없는 첫 실행에서 바로 꺼지는 셈입니다. 이 문제를 막는 방법은 두 가지입니다.

**방법 1: `File.Exists`로 먼저 확인하기**

**`File.Exists(경로)`**는 그 경로에 파일이 있으면 `true`, 없으면 `false`를 돌려줍니다. 읽기 전에 `if`로 확인하면 없는 파일은 아예 읽지 않습니다.

**방법 2: `try-catch`로 예외 받기**

Chapter 16의 `try-catch`로 `ReadAllText`를 감싸고 `FileNotFoundException`을 받습니다. 예외가 나도 프로그램이 멈추지 않고 `catch` 블록으로 넘어갑니다.

두 방법을 한 프로그램에 차례로 넣었습니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "missing.txt";

        if (File.Exists(path))
        {
            Console.WriteLine(File.ReadAllText(path));
        }
        else
        {
            Console.WriteLine($"{path} 파일이 없습니다. 새로 시작합니다.");
        }

        try
        {
            string text = File.ReadAllText(path);
            Console.WriteLine(text);
        }
        catch (FileNotFoundException ex)
        {
            Console.WriteLine("파일을 찾지 못했습니다.");
            Console.WriteLine($"메시지: {ex.Message}");
        }
    }
}
```

**실행 결과**

```text
missing.txt 파일이 없습니다. 새로 시작합니다.
파일을 찾지 못했습니다.
메시지: Could not find file 'C:\CSharpStudy\FileStudy\FileStudy\bin\Debug\net8.0\missing.txt'.
```

- 첫 줄은 방법 1의 결과입니다. `File.Exists`가 `false`를 돌려주어 `else` 블록이 실행되었고, `ReadAllText`는 불리지 않았습니다.
- 둘째, 셋째 줄은 방법 2의 결과입니다. `ReadAllText`가 `FileNotFoundException`을 던졌고, `catch` 블록이 그 예외를 받아 안내를 출력했습니다. `ex.Message`에는 예외 출력 첫 줄의 설명이 그대로 들어 있습니다.
- 두 경우 모두 프로그램이 멈추지 않고 끝까지 실행되었습니다.

둘 중 무엇을 쓸지는 Chapter 16에서 `int.TryParse`와 `try-catch`를 고를 때와 같은 기준으로 정합니다.

| 상황 | 알맞은 방법 | 이유 |
|---|---|---|
| 파일이 없는 것이 정상인 경우. 첫 실행이라 세이브 파일이 아직 없을 때 | `File.Exists` | 예상한 상황이므로 `if`로 미리 나누는 편이 읽기 쉽습니다. |
| 있어야 할 파일인데 실패할 수도 있는 경우 | `try-catch` | `Exists`로 확인한 뒤에도 다른 프로그램이 파일을 지우거나 잡고 있으면 읽기가 실패할 수 있습니다. 확인만으로는 모든 실패를 막을 수 없습니다. |

실제 게임의 불러오기 기능은 두 가지를 함께 씁니다. 세이브 파일이 없으면 `Exists`로 새 게임을 시작하고, 읽다가 실패하면 `try-catch`로 안내합니다. 17-13에서 이 모양을 메서드로 정리합니다.

### 17-6 여러 줄 쓰기와 읽기

여러 줄을 파일에 쓰는 가장 간단한 방법은 `WriteAllText`의 내용에 줄바꿈 `\n`을 넣는 것입니다.

```text
File.WriteAllText("inventory.txt", "포션\n검\n방패");
```

이렇게 써도 되지만 줄이 많아지면 `\n`을 빠뜨리기 쉽고, 배열에 든 값을 한 문자열로 이어 붙이는 일도 번거롭습니다. 그래서 줄 단위로 쓰고 읽는 메서드가 따로 있습니다.

| 메서드 | 하는 일 |
|---|---|
| `File.WriteAllLines(경로, string[])` | 배열의 요소 하나를 한 줄로 해서 모든 요소를 파일에 씁니다. 각 줄 끝에 줄바꿈을 붙입니다. 파일이 있으면 덮어씁니다. |
| `File.ReadAllLines(경로)` | 파일을 줄 단위로 읽어 `string[]`로 돌려줍니다. 요소 하나가 한 줄이고, 줄바꿈 문자는 빠집니다. |

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string[] items = { "포션", "검", "방패" };
        File.WriteAllLines("inventory.txt", items);

        string[] lines = File.ReadAllLines("inventory.txt");
        Console.WriteLine($"줄 수: {lines.Length}");
        for (int i = 0; i < lines.Length; i++)
        {
            Console.WriteLine($"{i + 1}번째 줄: {lines[i]}");
        }
    }
}
```

**실행 결과**

```text
줄 수: 3
1번째 줄: 포션
2번째 줄: 검
3번째 줄: 방패
```

- `WriteAllLines`가 배열 `items`의 요소 3개를 세 줄로 썼습니다. 메모장으로 `inventory.txt`를 열면 `포션`, `검`, `방패`가 한 줄에 하나씩 보입니다.
- `ReadAllLines`가 돌려준 배열의 `Length`가 3입니다. 파일의 줄 수가 곧 배열의 길이입니다.
- `lines[0]`이 첫 줄입니다. 사람에게 보여 줄 때는 `i + 1`로 1번부터 번호를 붙였습니다.
- 줄마다 따로 처리할 때는 `ReadAllLines`, 파일 전체를 한 덩어리로 보여 줄 때는 `ReadAllText`가 편합니다. 같은 파일을 `ReadAllText`로 읽으면 줄바꿈이 들어 있는 문자열 하나가 돌아옵니다.

### 17-7 이어 쓰기 `File.AppendAllText`

전투 기록처럼 내용이 계속 쌓여야 하는 파일은 덮어쓰면 안 됩니다. **`File.AppendAllText(경로, 내용)`**는 파일의 원래 내용 뒤에 새 내용을 덧붙입니다. Append는 "덧붙이다"라는 뜻입니다.

| 상황 | `WriteAllText` | `AppendAllText` |
|---|---|---|
| 파일이 없을 때 | 새로 만들어 씀 | 새로 만들어 씀 |
| 파일이 있을 때 | 원래 내용을 지우고 씀 | 원래 내용 뒤에 붙여 씀 |

`AppendAllText`는 줄바꿈을 저절로 넣어 주지 않습니다. 한 줄씩 쌓으려면 내용 끝에 `\n`을 직접 붙입니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "battle_log.txt";

        File.AppendAllText(path, "용사가 슬라임에게 12의 피해를 주었습니다.\n");
        File.AppendAllText(path, "슬라임이 용사에게 3의 피해를 주었습니다.\n");

        string[] lines = File.ReadAllLines(path);
        Console.WriteLine($"기록된 줄 수: {lines.Length}");
        foreach (string line in lines)
        {
            Console.WriteLine(line);
        }
    }
}
```

**실행 결과** (첫 번째 실행)

```text
기록된 줄 수: 2
용사가 슬라임에게 12의 피해를 주었습니다.
슬라임이 용사에게 3의 피해를 주었습니다.
```

**실행 결과** (두 번째 실행)

```text
기록된 줄 수: 4
용사가 슬라임에게 12의 피해를 주었습니다.
슬라임이 용사에게 3의 피해를 주었습니다.
용사가 슬라임에게 12의 피해를 주었습니다.
슬라임이 용사에게 3의 피해를 주었습니다.
```

- 첫 실행에서는 파일이 없어 `AppendAllText`가 새 파일을 만들고 두 줄을 썼습니다.
- 두 번째 실행에서는 이미 있는 두 줄 뒤에 두 줄을 더 붙여 네 줄이 되었습니다. 실행할 때마다 두 줄씩 늘어납니다.
- `AppendAllText`를 `WriteAllText`로 바꾸면 몇 번을 실행해도 마지막에 쓴 한 줄만 남습니다. 두 번째 `WriteAllText`가 첫 번째 줄을 덮어쓰기 때문입니다.
- 기록을 처음부터 다시 쌓고 싶으면 작업 폴더의 `battle_log.txt`를 지우고 실행합니다. 코드로 지우는 방법은 17-10에서 다룹니다.

### 17-8 숫자 저장하고 불러오기

파일에는 글자만 적힙니다. 숫자 `120`을 저장하면 파일에는 글자 `1`, `2`, `0`이 적힙니다. 그래서 숫자는 다음 순서로 저장하고 불러옵니다.

```text
저장: int 120  ──문자열로──▶  "120"  ──WriteAllText──▶  파일
불러오기: 파일  ──ReadAllText──▶  "120"  ──int.Parse──▶  int 120
```

숫자를 문자열로 바꿀 때는 `$"{gold}"`처럼 문자열 보간을 쓰거나 `gold.ToString()`을 씁니다. 읽은 문자열은 Chapter 03의 `int.Parse`나 Chapter 08의 `int.TryParse`로 다시 숫자로 바꿉니다.

다음 프로그램은 자신이 몇 번째 실행되는지 셉니다. 실행 횟수를 `count.txt`에 저장해 두고, 실행할 때마다 읽어서 1을 더한 뒤 다시 저장합니다. 누군가 메모장으로 파일을 열어 숫자가 아닌 글자로 고쳐 놓을 수도 있으므로 `int.Parse` 대신 `int.TryParse`를 씁니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "count.txt";
        int count = 0;

        if (File.Exists(path))
        {
            string text = File.ReadAllText(path);
            if (!int.TryParse(text, out count))
            {
                Console.WriteLine($"count.txt의 내용이 숫자가 아닙니다: {text}");
                Console.WriteLine("0부터 다시 셉니다.");
                count = 0;
            }
        }

        count++;
        File.WriteAllText(path, $"{count}");
        Console.WriteLine($"{count}번째 실행입니다.");
    }
}
```

**실행 결과** (첫 번째 실행)

```text
1번째 실행입니다.
```

**실행 결과** (두 번째, 세 번째 실행)

```text
2번째 실행입니다.
```

```text
3번째 실행입니다.
```

이번에는 메모장으로 `count.txt`를 열어 내용을 `abc`로 바꾸고 저장한 뒤 실행합니다.

**실행 결과** (`count.txt`를 `abc`로 고친 뒤)

```text
count.txt의 내용이 숫자가 아닙니다: abc
0부터 다시 셉니다.
1번째 실행입니다.
```

- 첫 실행에서는 `count.txt`가 없어서 `count`가 0인 채로 1을 더해 1이 되고, 파일에 `1`이 저장됩니다.
- 두 번째 실행은 파일에서 `"1"`을 읽어 숫자 1로 바꾼 뒤 1을 더합니다. 프로그램이 끝나도 값이 파일에 남아 있어서 실행 횟수가 이어집니다.
- 파일 내용이 `abc`이면 `int.TryParse`가 `false`를 돌려주어 안내를 출력하고 0부터 다시 셉니다. `int.Parse`를 썼다면 여기서 `FormatException`으로 프로그램이 멈췄을 것입니다.
- 메모장에서 숫자 뒤에 `Enter`를 치고 저장하면 숫자 뒤에 줄바꿈이 붙습니다. `int.TryParse`와 `int.Parse`는 앞뒤의 공백과 줄바꿈을 무시하므로 `"3\r\n"`도 3으로 읽습니다.

### 17-9 경로

**경로**는 파일이 어디에 있는지 나타내는 문자열입니다. 경로는 기준에 따라 두 가지로 나뉩니다.

| 종류 | 뜻 | 예 |
|---|---|---|
| **상대 경로** | 작업 폴더를 기준으로 한 경로 | `save.txt`, `saves\slot1.txt` |
| **절대 경로** | 드라이브 이름부터 시작하는 전체 경로 | `C:\Game\save.txt` |

- 상대 경로 `saves\slot1.txt`는 "작업 폴더 안의 `saves` 폴더 안의 `slot1.txt`"입니다. 작업 폴더가 바뀌면 가리키는 파일도 바뀝니다.
- 절대 경로 `C:\Game\save.txt`는 어느 폴더에서 실행하든 언제나 같은 파일을 가리킵니다. 대신 다른 컴퓨터에 `C:\Game` 폴더가 없으면 쓸 수 없습니다.
- 게임은 보통 실행 파일 가까이에 상대 경로로 파일을 둡니다. 이 장의 예제도 모두 상대 경로를 씁니다.

**경로의 `\`를 문자열에 적을 때**

Windows의 경로는 폴더를 `\`로 구분합니다. 그런데 C# 문자열 안에서 `\`는 Chapter 01의 이스케이프 시퀀스를 시작하는 글자입니다. 절대 경로를 그대로 문자열에 적으면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string path = "C:\Game\save.txt";
        Console.WriteLine(path);
    }
}
```

**빌드 오류**

```text
Program.cs(7,26): error CS1009: 인식할 수 없는 이스케이프 시퀀스입니다.
Program.cs(7,31): error CS1009: 인식할 수 없는 이스케이프 시퀀스입니다.
```

- 7번째 줄 26번째 칸은 `\G`, 31번째 칸은 `\s`가 시작하는 곳입니다. 컴파일러는 `\G`와 `\s`를 이스케이프 시퀀스로 읽으려 했지만 그런 이스케이프 시퀀스는 없어서 오류를 냅니다.
- 더 위험한 경우는 `"C:\new\test.txt"`처럼 `\n`, `\t`가 들어 있는 경로입니다. `\n`은 줄바꿈, `\t`는 탭이라는 올바른 이스케이프 시퀀스라서 오류 없이 빌드되고, 경로가 엉뚱한 문자열이 됩니다.

고치는 방법은 두 가지입니다.

| 방법 | 쓰는 법 | 설명 |
|---|---|---|
| `\\`로 적기 | `"C:\\Game\\save.txt"` | Chapter 01의 이스케이프 시퀀스 `\\`는 `\` 한 글자입니다. |
| 축자 문자열 | `@"C:\Game\save.txt"` | 문자열 앞에 `@`를 붙이면 `\`를 이스케이프 시퀀스로 읽지 않고 적힌 그대로 씁니다. |

`@`를 붙인 문자열을 **축자 문자열**이라고 합니다. 축자(逐字)는 "글자 그대로"라는 뜻입니다. 경로에 `\`가 많을수록 축자 문자열이 읽기 쉽습니다. 축자 문자열 안에서는 `\n`도 줄바꿈이 아니라 `\`와 `n` 두 글자입니다.

**`Path.Combine`으로 경로 만들기**

폴더 이름과 파일 이름을 이어 경로를 만들 때는 **`Path.Combine`**을 씁니다. `Path`는 경로 문자열을 다루는 정적 클래스이고, `Combine`은 인자로 받은 이름들 사이에 `\`를 넣어 하나의 경로로 이어 줍니다. 직접 `"saves" + "\\" + "slot1.txt"`처럼 이어 붙이면 `\`를 빠뜨리거나 두 번 넣는 실수가 생기기 쉬운데, `Path.Combine`은 구분자를 알아서 한 번만 넣습니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path1 = "C:\\Game\\save.txt";
        string path2 = @"C:\Game\save.txt";
        string path3 = Path.Combine("saves", "slot1.txt");
        string path4 = Path.Combine(@"C:\Game", "saves", "slot1.txt");

        Console.WriteLine(path1);
        Console.WriteLine(path2);
        Console.WriteLine(path3);
        Console.WriteLine(path4);
    }
}
```

**실행 결과**

```text
C:\Game\save.txt
C:\Game\save.txt
saves\slot1.txt
C:\Game\saves\slot1.txt
```

- `path1`과 `path2`는 적는 법만 다르고 같은 문자열입니다.
- `Path.Combine("saves", "slot1.txt")`는 상대 경로 `saves\slot1.txt`를 만들었습니다.
- `Path.Combine`에는 이름을 세 개 이상 넘길 수도 있습니다. `path4`처럼 절대 경로로 시작하면 결과도 절대 경로입니다.
- `Path.Combine`은 문자열만 만들 뿐 폴더나 파일을 만들지 않습니다. 이 프로그램을 실행해도 `C:\Game` 폴더는 생기지 않습니다.

### 17-10 폴더 만들기와 파일 지우기

세이브 파일이 여러 개이면 `saves` 같은 폴더에 모아 두는 것이 깔끔합니다. 그런데 없는 폴더 안에 파일을 쓰려고 하면 예외가 납니다. 작업 폴더에 `saves` 폴더가 없는 상태에서 실행합니다.

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        File.WriteAllText(Path.Combine("saves", "slot1.txt"), "골드 120");
        Console.WriteLine("저장 완료");
    }
}
```

**실행 결과**

```text
Unhandled exception. System.IO.DirectoryNotFoundException: Could not find a part of the path 'C:\CSharpStudy\FileStudy\FileStudy\bin\Debug\net8.0\saves\slot1.txt'.
   at Microsoft.Win32.SafeHandles.SafeFileHandle.CreateFile(String fullPath, FileMode mode, FileAccess access, FileShare share, FileOptions options)
   at Microsoft.Win32.SafeHandles.SafeFileHandle.Open(String fullPath, FileMode mode, FileAccess access, FileShare share, FileOptions options, Int64 preallocationSize, Nullable`1 unixCreateMode)
   at System.IO.File.OpenHandle(String path, FileMode mode, FileAccess access, FileShare share, FileOptions options, Int64 preallocationSize)
   at System.IO.File.WriteToFile(String path, FileMode mode, ReadOnlySpan`1 contents, Encoding encoding)
   at System.IO.File.WriteAllText(String path, String contents, Encoding encoding)
   at Program.Main() in ...\Program.cs:line 8
```

- `DirectoryNotFoundException`은 경로 중간의 폴더를 찾지 못했다는 예외입니다. 메시지의 `Could not find a part of the path`는 "경로의 일부를 찾을 수 없다"는 뜻입니다.
- `WriteAllText`는 파일이 없으면 새로 만들지만 폴더까지 만들어 주지는 않습니다.

폴더와 파일을 다루는 메서드는 다음과 같습니다.

| 메서드 | 하는 일 |
|---|---|
| `Directory.Exists(경로)` | 그 경로에 폴더가 있으면 `true`를 돌려줍니다. |
| `Directory.CreateDirectory(경로)` | 폴더를 만듭니다. 이미 있으면 아무 일도 하지 않고, 예외도 나지 않습니다. |
| `File.Delete(경로)` | 파일을 지웁니다. 휴지통을 거치지 않고 바로 지워집니다. 파일이 없으면 아무 일도 하지 않습니다. 경로 중간의 폴더가 없으면 `DirectoryNotFoundException`이 납니다. |

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string folder = "saves";
        string path = Path.Combine(folder, "slot1.txt");

        Console.WriteLine($"saves 폴더가 있나요? {Directory.Exists(folder)}");
        Directory.CreateDirectory(folder);
        Console.WriteLine($"만든 뒤에는? {Directory.Exists(folder)}");

        File.WriteAllText(path, "골드 120");
        Console.WriteLine($"{path} 파일이 있나요? {File.Exists(path)}");

        File.Delete(path);
        Console.WriteLine($"지운 뒤에는? {File.Exists(path)}");
    }
}
```

**실행 결과** (첫 번째 실행)

```text
saves 폴더가 있나요? False
만든 뒤에는? True
saves\slot1.txt 파일이 있나요? True
지운 뒤에는? False
```

**실행 결과** (두 번째 실행)

```text
saves 폴더가 있나요? True
만든 뒤에는? True
saves\slot1.txt 파일이 있나요? True
지운 뒤에는? False
```

- `bool` 값을 문자열 보간으로 출력하면 `True`, `False`로 나옵니다.
- 첫 실행에서 `CreateDirectory`가 `saves` 폴더를 만들었습니다. 폴더가 생겼으니 그 안에 파일을 쓸 수 있었습니다.
- 두 번째 실행에서는 폴더가 이미 있습니다. `CreateDirectory`는 예외 없이 그냥 지나갑니다. 그래서 파일을 쓰기 전에 `Exists`로 확인하지 않고 `CreateDirectory`를 바로 불러도 됩니다.
- `File.Delete` 뒤에는 `File.Exists`가 `false`입니다. `saves` 폴더는 지우지 않았으므로 남아 있습니다.

### 17-11 `키=값` 형식으로 저장하기

용사의 이름, 레벨, 골드처럼 값이 여러 개이면 어떤 형식으로 파일에 적을지 정해야 합니다. 17-2처럼 `용사 Kim 레벨 5 골드 120`이라고 한 줄에 적으면 사람은 읽기 쉽지만, 프로그램이 다시 읽을 때 어디까지가 이름이고 어디부터가 레벨인지 나누기 어렵습니다.

널리 쓰는 간단한 형식은 한 줄에 값 하나를 `키=값`으로 적는 것입니다. **키**는 값의 이름이고, `=` 오른쪽이 값입니다.

```text
Name=Kim
Level=5
Gold=120
```

- 줄마다 키가 붙어 있어서 메모장으로 열어도 무엇이 무엇인지 알 수 있습니다.
- 줄의 순서가 바뀌어도 키를 보고 알맞은 값에 넣을 수 있습니다.
- 줄을 `Split('=')`로 나누면 `parts[0]`이 키, `parts[1]`이 값입니다.

다음 프로그램은 `Player` 객체의 상태를 `player.txt`에 `키=값` 형식으로 저장하고, 그 파일을 읽어 새 `Player` 객체로 되살립니다. 읽을 때는 키에 따라 `switch`로 나눕니다.

```csharp
using System;
using System.IO;

class Player
{
    public string Name { get; set; }
    public int Level { get; set; }
    public int Gold { get; set; }

    public Player(string name, int level, int gold)
    {
        Name = name;
        Level = level;
        Gold = gold;
    }
}

class Program
{
    static void Main()
    {
        string path = "player.txt";

        Player saved = new Player("Kim", 5, 120);
        string[] lines =
        {
            $"Name={saved.Name}",
            $"Level={saved.Level}",
            $"Gold={saved.Gold}"
        };
        File.WriteAllLines(path, lines);
        Console.WriteLine("저장 완료");

        Player loaded = new Player("", 1, 0);
        foreach (string line in File.ReadAllLines(path))
        {
            string[] parts = line.Split('=');
            string key = parts[0];
            string value = parts[1];

            switch (key)
            {
                case "Name":
                    loaded.Name = value;
                    break;
                case "Level":
                    loaded.Level = int.Parse(value);
                    break;
                case "Gold":
                    loaded.Gold = int.Parse(value);
                    break;
            }
        }

        Console.WriteLine($"불러온 용사: {loaded.Name}, 레벨 {loaded.Level}, 골드 {loaded.Gold}");
    }
}
```

**실행 결과**

```text
저장 완료
불러온 용사: Kim, 레벨 5, 골드 120
```

- 저장할 때는 프로퍼티 값으로 `키=값` 문자열 세 개를 만들어 `WriteAllLines`로 썼습니다. `player.txt`를 메모장으로 열면 위의 세 줄이 보입니다.
- 불러올 때는 먼저 기본값으로 `loaded` 객체를 만들고, 줄을 하나씩 읽어 키에 맞는 프로퍼티에 값을 넣었습니다. `Level`과 `Gold`는 파일에서 문자열로 읽었으므로 `int.Parse`로 숫자로 바꿉니다.
- 파일에 없는 키가 있으면 그 프로퍼티는 기본값으로 남습니다. 모르는 키가 있으면 어느 `case`에도 맞지 않아 그냥 건너뜁니다. 그래서 나중에 저장할 항목을 늘려도 옛 세이브 파일을 그대로 읽을 수 있습니다.
- 출력된 용사는 저장한 `saved`와 내용이 같지만 `new`로 따로 만든 다른 객체입니다. 파일을 거쳐 객체의 상태를 옮긴 것입니다.

### 17-12 객체 여러 개 저장하기

몬스터 도감처럼 같은 모양의 객체가 여러 개이면 객체 하나를 한 줄에 적고, 값들은 쉼표로 구분합니다.

```text
슬라임,20,5
고블린,35,8
오크,60,12
```

이렇게 값을 쉼표로 구분해 줄마다 적은 형식을 **CSV**라고 합니다. Comma-Separated Values, 곧 "쉼표로 구분한 값"의 줄임말이고, 파일 확장자로 `.csv`를 많이 씁니다. 첫째 칸은 이름, 둘째 칸은 HP, 셋째 칸은 공격력처럼 칸의 순서로 뜻을 정합니다. `키=값`보다 짧아서 같은 모양의 데이터가 많을 때 알맞습니다.

파일은 사람이 메모장으로 고칠 수도 있으므로 모든 줄이 올바르다고 믿으면 안 됩니다. 다음 프로그램은 `Monster` 배열을 CSV로 저장한 뒤, 일부러 잘못된 줄 두 개를 덧붙입니다. 읽을 때는 칸 수와 숫자를 검사해서 잘못된 줄은 안내하고 건너뜁니다.

```csharp
using System;
using System.IO;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Atk { get; set; }

    public Monster(string name, int hp, int atk)
    {
        Name = name;
        Hp = hp;
        Atk = atk;
    }
}

class Program
{
    static void Main()
    {
        string path = "monsters.csv";

        Monster[] monsters =
        {
            new Monster("슬라임", 20, 5),
            new Monster("고블린", 35, 8),
            new Monster("오크", 60, 12)
        };

        string[] lines = new string[monsters.Length];
        for (int i = 0; i < monsters.Length; i++)
        {
            Monster m = monsters[i];
            lines[i] = $"{m.Name},{m.Hp},{m.Atk}";
        }
        File.WriteAllLines(path, lines);
        File.AppendAllText(path, "박쥐,15\n");
        File.AppendAllText(path, "드래곤,많음,30\n");

        string[] read = File.ReadAllLines(path);
        Monster[] loaded = new Monster[read.Length];
        int count = 0;

        for (int i = 0; i < read.Length; i++)
        {
            string[] parts = read[i].Split(',');
            if (parts.Length != 3)
            {
                Console.WriteLine($"{i + 1}번째 줄 건너뜀: 칸이 {parts.Length}개입니다. ({read[i]})");
                continue;
            }

            int hp;
            int atk;
            if (!int.TryParse(parts[1], out hp) || !int.TryParse(parts[2], out atk))
            {
                Console.WriteLine($"{i + 1}번째 줄 건너뜀: 숫자가 아닌 값이 있습니다. ({read[i]})");
                continue;
            }

            loaded[count] = new Monster(parts[0], hp, atk);
            count++;
        }

        Console.WriteLine($"불러온 몬스터 {count}마리");
        for (int i = 0; i < count; i++)
        {
            Console.WriteLine($"{loaded[i].Name}: HP {loaded[i].Hp}, 공격력 {loaded[i].Atk}");
        }
    }
}
```

**실행 결과**

```text
4번째 줄 건너뜀: 칸이 2개입니다. (박쥐,15)
5번째 줄 건너뜀: 숫자가 아닌 값이 있습니다. (드래곤,많음,30)
불러온 몬스터 3마리
슬라임: HP 20, 공격력 5
고블린: HP 35, 공격력 8
오크: HP 60, 공격력 12
```

- 저장할 때는 몬스터마다 `$"{m.Name},{m.Hp},{m.Atk}"`로 한 줄을 만들어 문자열 배열에 담고 `WriteAllLines`로 썼습니다.
- 4번째 줄 `박쥐,15`는 쉼표가 하나뿐이라 `Split(',')`의 결과가 2칸입니다. `parts[2]`를 읽었다면 `IndexOutOfRangeException`이 났을 것이므로, 먼저 `parts.Length`를 검사해 건너뛰었습니다.
- 5번째 줄은 칸 수는 3이지만 HP 자리에 `많음`이 있어 `int.TryParse`가 실패했습니다.
- 파일의 줄 수만큼 `loaded` 배열을 만들고, 올바른 줄만 앞에서부터 채우면서 `count`로 개수를 셌습니다. 그래서 출력은 `count`까지만 합니다.
- 읽은 몬스터 하나하나가 `new Monster(...)`로 새로 만든 객체입니다. 파일의 한 줄이 객체 하나가 되었습니다.

### 17-13 파일 작업에서 나는 예외

파일 작업은 프로그램 밖의 저장 장치를 건드리므로 코드가 옳아도 실패할 수 있습니다. 자주 만나는 예외는 다음과 같습니다.

| 예외 | 언제 나나 | 예 |
|---|---|---|
| `FileNotFoundException` | 읽으려는 파일이 없을 때 | 첫 실행에 세이브 파일을 읽음 |
| `DirectoryNotFoundException` | 경로 중간의 폴더가 없을 때 | `saves` 폴더 없이 `saves\slot1.txt`에 씀 |
| `IOException` | 입출력 작업이 실패했을 때. 위의 두 예외를 포함하는 더 넓은 종류 | 다른 프로그램이 파일을 쓰는 중이라 열 수 없음 |
| `UnauthorizedAccessException` | 그 경로에 접근할 수 없을 때 | 폴더 이름에 파일을 쓰려 함, 쓰기가 막힌 시스템 폴더에 씀 |

`FileNotFoundException`과 `DirectoryNotFoundException`은 `IOException`의 파생 클래스입니다. Chapter 12의 상속 관계와 같아서, `catch (IOException)`은 이 두 예외도 함께 받습니다. 그래서 `catch`를 여러 개 쓸 때는 좁은 종류를 먼저, 넓은 `IOException`을 나중에 적습니다. 순서를 거꾸로 쓰면 뒤의 `catch`에 갈 일이 없으므로 컴파일러가 빌드 오류 CS0160 `이전의 catch 절에서 이 형식이나 상위 형식('IOException')의 예외를 모두 catch합니다.`를 냅니다. `UnauthorizedAccessException`은 `IOException`의 파생 클래스가 아니라서 따로 받아야 합니다.

`Main`에 `try-catch`를 잔뜩 적는 대신, 저장과 불러오기를 메서드로 만들고 성공하면 `true`, 실패하면 `false`를 돌려주게 하면 부르는 쪽이 간단해집니다. 불러온 골드는 Chapter 08의 `out` 매개변수로 돌려줍니다.

```csharp
using System;
using System.IO;

class Program
{
    static bool SaveGame(string path, int gold)
    {
        try
        {
            File.WriteAllText(path, $"{gold}");
            return true;
        }
        catch (DirectoryNotFoundException)
        {
            Console.WriteLine($"[저장 실패] 폴더가 없습니다: {path}");
            return false;
        }
        catch (UnauthorizedAccessException)
        {
            Console.WriteLine($"[저장 실패] 쓸 수 없는 경로입니다: {path}");
            return false;
        }
        catch (IOException ex)
        {
            Console.WriteLine($"[저장 실패] {ex.Message}");
            return false;
        }
    }

    static bool LoadGame(string path, out int gold)
    {
        gold = 0;
        try
        {
            string text = File.ReadAllText(path);
            if (!int.TryParse(text, out gold))
            {
                Console.WriteLine($"[불러오기 실패] 내용이 숫자가 아닙니다: {path}");
                return false;
            }
            return true;
        }
        catch (FileNotFoundException)
        {
            Console.WriteLine($"[불러오기 실패] 파일이 없습니다: {path}");
            return false;
        }
        catch (DirectoryNotFoundException)
        {
            Console.WriteLine($"[불러오기 실패] 폴더가 없습니다: {path}");
            return false;
        }
        catch (IOException ex)
        {
            Console.WriteLine($"[불러오기 실패] {ex.Message}");
            return false;
        }
    }

    static void Main()
    {
        string path = Path.Combine("saves", "slot1.txt");
        int gold;

        Console.WriteLine($"1. 폴더 없이 저장: {SaveGame(path, 120)}");

        Directory.CreateDirectory("saves");
        Console.WriteLine($"2. 저장하기 전에 불러오기: {LoadGame(path, out gold)}");
        Console.WriteLine($"3. 저장: {SaveGame(path, 120)}");
        Console.WriteLine($"4. 불러오기: {LoadGame(path, out gold)}, 골드 {gold}");
        Console.WriteLine($"5. 폴더 이름에 저장: {SaveGame("saves", 300)}");
    }
}
```

**실행 결과** (작업 폴더에 `saves` 폴더가 없을 때)

```text
[저장 실패] 폴더가 없습니다: saves\slot1.txt
1. 폴더 없이 저장: False
[불러오기 실패] 파일이 없습니다: saves\slot1.txt
2. 저장하기 전에 불러오기: False
3. 저장: True
4. 불러오기: True, 골드 120
[저장 실패] 쓸 수 없는 경로입니다: saves
5. 폴더 이름에 저장: False
```

- 1번: `saves` 폴더가 없어 `DirectoryNotFoundException`이 났고, `SaveGame`이 안내를 출력한 뒤 `false`를 돌려주었습니다. 안내 줄이 `1. ...` 줄보다 먼저 나온 것은 문자열 보간 안의 `SaveGame`이 먼저 실행된 뒤에 그 결과로 줄을 완성해 출력하기 때문입니다.
- 2번: 폴더는 만들었지만 파일은 아직 없어 `FileNotFoundException`이 났습니다.
- 3번, 4번: 저장과 불러오기가 성공해 `true`를 돌려주었고, `out` 매개변수로 골드 120을 받았습니다.
- 5번: `saves`는 폴더 이름입니다. 폴더를 파일처럼 덮어쓸 수는 없어서 `UnauthorizedAccessException`이 났습니다.
- `Main`에는 `try-catch`가 하나도 없습니다. 실패를 메서드 안에서 처리하고 결과만 `bool`로 알려 주었기 때문입니다. `int.TryParse`가 `bool`과 `out`으로 결과를 알려 주는 방식과 같은 모양입니다.

이 장의 메서드는 파일을 한 번에 통째로 쓰고 읽습니다. 파일을 열어 둔 채 한 줄씩 쓰는 `StreamWriter`와 `using`은 Chapter 24에서 다룹니다.

## 연습문제

정답 코드는 모두 작업 폴더에 파일을 만듭니다. 처음 실행한 결과를 보려면 이전 실행이 만든 파일을 지우고 실행합니다.

### 쉬움

#### 1. 닉네임 저장하고 읽기

닉네임을 입력받아 `name.txt`에 저장하고, 파일을 다시 읽어 출력하세요.

**입력 예**

```text
Jinwoo
```

**출력 예**

```text
닉네임: Jinwoo
저장 완료
파일에서 읽은 닉네임: Jinwoo
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "name.txt";

        Console.Write("닉네임: ");
        string name = Console.ReadLine();

        File.WriteAllText(path, name);
        Console.WriteLine("저장 완료");

        string text = File.ReadAllText(path);
        Console.WriteLine($"파일에서 읽은 닉네임: {text}");
    }
}
```

- `WriteAllText`로 쓴 문자열을 `ReadAllText`가 그대로 돌려줍니다.
- 파일 이름을 변수 `path` 하나에 두어 쓰기와 읽기가 같은 파일을 가리키게 했습니다.

</details>

#### 2. 인벤토리를 줄 번호와 함께 읽기

배열 `{ "포션", "검", "방패", "열쇠" }`를 `items.txt`에 한 줄에 하나씩 저장하세요. 그다음 파일을 줄 단위로 읽어 1번부터 번호를 붙여 출력하고, 마지막에 줄 수를 출력하세요.

**입력 예**

없음

**출력 예**

```text
1. 포션
2. 검
3. 방패
4. 열쇠
모두 4줄
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string[] items = { "포션", "검", "방패", "열쇠" };
        File.WriteAllLines("items.txt", items);

        string[] lines = File.ReadAllLines("items.txt");
        for (int i = 0; i < lines.Length; i++)
        {
            Console.WriteLine($"{i + 1}. {lines[i]}");
        }
        Console.WriteLine($"모두 {lines.Length}줄");
    }
}
```

- `WriteAllLines`는 배열 요소 하나를 한 줄로 씁니다.
- `ReadAllLines`가 돌려준 배열의 `Length`가 파일의 줄 수입니다.

</details>

#### 3. 골드 불러와서 더하기

`gold.txt`에 저장된 골드를 읽어 출력하고, 이번에 얻은 골드를 입력받아 더한 뒤 다시 저장하세요. 파일이 없으면 저장된 골드는 0입니다.

**입력 예**

```text
50
```

**출력 예**

```text
저장된 골드: 0
얻은 골드: 50
새로 저장한 골드: 50
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "gold.txt";
        int gold = 0;

        if (File.Exists(path))
        {
            gold = int.Parse(File.ReadAllText(path));
        }
        Console.WriteLine($"저장된 골드: {gold}");

        Console.Write("얻은 골드: ");
        string input = Console.ReadLine();
        gold += int.Parse(input);

        File.WriteAllText(path, $"{gold}");
        Console.WriteLine($"새로 저장한 골드: {gold}");
    }
}
```

- 출력 예는 `gold.txt`가 없을 때의 첫 실행입니다. 이어서 한 번 더 실행하고 `30`을 입력하면 `저장된 골드: 50`, `새로 저장한 골드: 80`이 나옵니다.
- 숫자는 `$"{gold}"`로 문자열로 바꿔 저장하고, 읽은 문자열은 `int.Parse`로 숫자로 되돌립니다.

</details>

#### 4. 없는 파일 안내하기

`notice.txt`에 `오늘은 골드 2배 이벤트!`를 저장해 두세요. 그다음 읽을 파일 이름을 두 번 입력받아, 파일이 있으면 내용을 출력하고 없으면 `save.txt 파일이 없습니다.`처럼 입력한 이름을 넣어 안내를 출력하세요.

**입력 예**

```text
notice.txt
save.txt
```

**출력 예**

```text
읽을 파일 이름: notice.txt
오늘은 골드 2배 이벤트!
읽을 파일 이름: save.txt
save.txt 파일이 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        File.WriteAllText("notice.txt", "오늘은 골드 2배 이벤트!");

        for (int i = 0; i < 2; i++)
        {
            Console.Write("읽을 파일 이름: ");
            string path = Console.ReadLine();

            if (File.Exists(path))
            {
                Console.WriteLine(File.ReadAllText(path));
            }
            else
            {
                Console.WriteLine($"{path} 파일이 없습니다.");
            }
        }
    }
}
```

- 없는 파일이 들어올 수 있다는 것을 미리 알고 있으므로 `File.Exists`로 나누었습니다.
- `File.Exists`가 `false`이면 `ReadAllText`를 부르지 않으므로 `FileNotFoundException`이 나지 않습니다.

</details>

#### 5. 경로 고치기

다음 코드는 빌드 오류 CS1009가 납니다. 축자 문자열로 고치고, `Path.Combine`으로 `root` 아래의 `saves` 폴더 안 `slot2.txt` 경로를 만들어 두 경로를 출력하세요.

```text
string root = "C:\Game";
Console.WriteLine(root);
```

**입력 예**

없음

**출력 예**

```text
C:\Game
C:\Game\saves\slot2.txt
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string root = @"C:\Game";
        string path = Path.Combine(root, "saves", "slot2.txt");

        Console.WriteLine(root);
        Console.WriteLine(path);
    }
}
```

- `"C:\Game"`의 `\G`는 없는 이스케이프 시퀀스라 CS1009가 납니다. `@"C:\Game"`이나 `"C:\\Game"`으로 적으면 됩니다.
- `Path.Combine`이 이름 사이에 `\`를 넣어 줍니다.

</details>

### 보통

#### 6. 방명록

이름과 한마디를 입력받아 `guestbook.txt`에 `이름: 한마디` 한 줄로 이어 씁니다. 이름에 `0`을 입력하면 입력을 끝내고, 방명록 전체를 번호와 함께 출력하세요. 방명록에 글이 하나도 없으면 `아직 글이 없습니다.`를 출력합니다. 프로그램을 다시 실행하면 이전 글 뒤에 새 글이 쌓여야 합니다.

**입력 예**

```text
Kim
반가워요
Jinwoo
드래곤 잡으러 갑니다
0
```

**출력 예**

```text
이름: Kim
한마디: 반가워요
이름: Jinwoo
한마디: 드래곤 잡으러 갑니다
이름: 0
[방명록]
1. Kim: 반가워요
2. Jinwoo: 드래곤 잡으러 갑니다
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "guestbook.txt";

        while (true)
        {
            Console.Write("이름: ");
            string name = Console.ReadLine();
            if (name == "0")
            {
                break;
            }

            Console.Write("한마디: ");
            string message = Console.ReadLine();
            File.AppendAllText(path, $"{name}: {message}\n");
        }

        Console.WriteLine("[방명록]");
        if (!File.Exists(path))
        {
            Console.WriteLine("아직 글이 없습니다.");
            return;
        }

        string[] lines = File.ReadAllLines(path);
        for (int i = 0; i < lines.Length; i++)
        {
            Console.WriteLine($"{i + 1}. {lines[i]}");
        }
    }
}
```

- 글이 쌓여야 하므로 `WriteAllText`가 아니라 `AppendAllText`를 쓰고, 끝에 `\n`을 붙여 한 줄씩 나눕니다.
- 첫 실행에서 바로 `0`을 입력하면 파일이 만들어지지 않으므로, 읽기 전에 `File.Exists`로 확인합니다.

</details>

#### 7. 최고 점수 저장

점수를 세 번 입력받습니다. 입력할 때마다 `best.txt`의 최고 점수와 비교해서, 더 높으면 파일에 저장하고 `새 최고 점수! 이전 -> 새 점수`를, 아니면 `최고 점수 N점을 넘지 못했습니다.`를 출력하세요. 파일이 없거나 내용이 숫자가 아니면 최고 점수는 0으로 봅니다. 최고 점수를 읽는 부분은 메서드 `LoadBest`로 만드세요.

**입력 예**

```text
80
60
95
```

**출력 예**

```text
이번 점수: 80
새 최고 점수! 0 -> 80
이번 점수: 60
최고 점수 80점을 넘지 못했습니다.
이번 점수: 95
새 최고 점수! 80 -> 95
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static int LoadBest(string path)
    {
        if (!File.Exists(path))
        {
            return 0;
        }

        int best;
        if (!int.TryParse(File.ReadAllText(path), out best))
        {
            return 0;
        }
        return best;
    }

    static void Main()
    {
        string path = "best.txt";

        for (int i = 0; i < 3; i++)
        {
            Console.Write("이번 점수: ");
            string input = Console.ReadLine();
            int score = int.Parse(input);
            int best = LoadBest(path);

            if (score > best)
            {
                File.WriteAllText(path, $"{score}");
                Console.WriteLine($"새 최고 점수! {best} -> {score}");
            }
            else
            {
                Console.WriteLine($"최고 점수 {best}점을 넘지 못했습니다.");
            }
        }
    }
}
```

- 최고 점수일 때만 `WriteAllText`로 덮어쓰므로 파일에는 언제나 가장 높은 점수 하나만 남습니다.
- 출력 예는 `best.txt`가 없을 때의 첫 실행입니다. 다시 실행하면 파일에 남은 95와 비교합니다.

</details>

#### 8. 기본값이 있는 설정 파일

`settings.txt`에 `Volume=30`, `Language=ko` 두 줄을 저장하세요. 그다음 파일을 읽어 설정 세 개를 채우고 출력합니다. 기본값은 `Volume` 50, `Language` `en`, `FullScreen` `false`이고, 파일에 있는 키만 파일의 값으로 바뀝니다. `=`가 없는 줄은 건너뜁니다.

**입력 예**

없음

**출력 예**

```text
Volume = 30
Language = ko
FullScreen = False
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "settings.txt";
        string[] written = { "Volume=30", "Language=ko" };
        File.WriteAllLines(path, written);

        int volume = 50;
        string language = "en";
        bool fullScreen = false;

        if (File.Exists(path))
        {
            foreach (string line in File.ReadAllLines(path))
            {
                string[] parts = line.Split('=');
                if (parts.Length != 2)
                {
                    continue;
                }

                switch (parts[0])
                {
                    case "Volume":
                        volume = int.Parse(parts[1]);
                        break;
                    case "Language":
                        language = parts[1];
                        break;
                    case "FullScreen":
                        fullScreen = parts[1] == "true";
                        break;
                }
            }
        }

        Console.WriteLine($"Volume = {volume}");
        Console.WriteLine($"Language = {language}");
        Console.WriteLine($"FullScreen = {fullScreen}");
    }
}
```

- 변수를 기본값으로 먼저 채우고, 파일에 있는 키만 덮어씁니다. 파일에 `FullScreen` 줄이 없으므로 기본값 `false`가 남았습니다.
- `parts.Length`가 2가 아닌 줄은 `parts[1]`을 읽기 전에 `continue`로 건너뛰어 `IndexOutOfRangeException`을 막습니다.

</details>

### 어려움

#### 9. 세이브 슬롯 3개

`saves` 폴더에 `slot1.txt`, `slot2.txt`, `slot3.txt` 세 개의 세이브 슬롯을 두고 골드를 저장하는 메뉴 프로그램을 만드세요.

- `1` 저장: 슬롯 번호와 골드를 입력받아 그 슬롯 파일에 저장합니다. 폴더가 없으면 만듭니다.
- `2` 불러오기: 슬롯 번호를 입력받아 그 슬롯의 골드를 출력합니다.
- `3` 목록: 슬롯 세 개의 상태를 출력합니다.
- `0` 종료.
- 슬롯 번호가 1, 2, 3이 아니거나 골드가 숫자가 아니면 안내하고 메뉴로 돌아갑니다. 폴더나 파일이 없을 때, 파일 내용이 숫자가 아닐 때도 프로그램이 멈추지 않고 안내해야 합니다.

**입력 예**

```text
2
1
3
1
2
150
1
4
1
1
abc
3
2
2
9
0
```

**출력 예**

```text
1.저장 2.불러오기 3.목록 0.종료 > 2
슬롯: 1
아직 저장한 슬롯이 없습니다.
1.저장 2.불러오기 3.목록 0.종료 > 3
슬롯 1: 비어 있음
슬롯 2: 비어 있음
슬롯 3: 비어 있음
1.저장 2.불러오기 3.목록 0.종료 > 1
슬롯: 2
골드: 150
슬롯 2에 저장했습니다.
1.저장 2.불러오기 3.목록 0.종료 > 1
슬롯: 4
슬롯 번호는 1, 2, 3 중 하나입니다.
1.저장 2.불러오기 3.목록 0.종료 > 1
슬롯: 1
골드: abc
골드는 숫자로 입력합니다.
1.저장 2.불러오기 3.목록 0.종료 > 3
슬롯 1: 비어 있음
슬롯 2: 골드 150
슬롯 3: 비어 있음
1.저장 2.불러오기 3.목록 0.종료 > 2
슬롯: 2
슬롯 2에서 불러왔습니다. 골드 150
1.저장 2.불러오기 3.목록 0.종료 > 9
없는 메뉴입니다.
1.저장 2.불러오기 3.목록 0.종료 > 0
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static string SlotPath(int slot)
    {
        return Path.Combine("saves", $"slot{slot}.txt");
    }

    static bool ReadSlot(string input, out int slot)
    {
        if (!int.TryParse(input, out slot) || slot < 1 || slot > 3)
        {
            Console.WriteLine("슬롯 번호는 1, 2, 3 중 하나입니다.");
            return false;
        }
        return true;
    }

    static void ShowSlots()
    {
        for (int slot = 1; slot <= 3; slot++)
        {
            string path = SlotPath(slot);
            if (File.Exists(path))
            {
                Console.WriteLine($"슬롯 {slot}: 골드 {File.ReadAllText(path)}");
            }
            else
            {
                Console.WriteLine($"슬롯 {slot}: 비어 있음");
            }
        }
    }

    static void Save(int slot, int gold)
    {
        try
        {
            Directory.CreateDirectory("saves");
            File.WriteAllText(SlotPath(slot), $"{gold}");
            Console.WriteLine($"슬롯 {slot}에 저장했습니다.");
        }
        catch (IOException ex)
        {
            Console.WriteLine($"저장 실패: {ex.Message}");
        }
    }

    static void Load(int slot)
    {
        try
        {
            string text = File.ReadAllText(SlotPath(slot));
            int gold;
            if (int.TryParse(text, out gold))
            {
                Console.WriteLine($"슬롯 {slot}에서 불러왔습니다. 골드 {gold}");
            }
            else
            {
                Console.WriteLine($"슬롯 {slot}의 내용이 망가졌습니다.");
            }
        }
        catch (FileNotFoundException)
        {
            Console.WriteLine($"슬롯 {slot}: 비어 있습니다.");
        }
        catch (DirectoryNotFoundException)
        {
            Console.WriteLine("아직 저장한 슬롯이 없습니다.");
        }
    }

    static void Main()
    {
        while (true)
        {
            Console.Write("1.저장 2.불러오기 3.목록 0.종료 > ");
            string menu = Console.ReadLine();
            int slot;

            if (menu == "0")
            {
                break;
            }
            else if (menu == "1")
            {
                Console.Write("슬롯: ");
                string slotText = Console.ReadLine();
                if (!ReadSlot(slotText, out slot))
                {
                    continue;
                }
                Console.Write("골드: ");
                string goldText = Console.ReadLine();
                int gold;
                if (!int.TryParse(goldText, out gold))
                {
                    Console.WriteLine("골드는 숫자로 입력합니다.");
                    continue;
                }
                Save(slot, gold);
            }
            else if (menu == "2")
            {
                Console.Write("슬롯: ");
                string slotText = Console.ReadLine();
                if (ReadSlot(slotText, out slot))
                {
                    Load(slot);
                }
            }
            else if (menu == "3")
            {
                ShowSlots();
            }
            else
            {
                Console.WriteLine("없는 메뉴입니다.");
            }
        }
    }
}
```

- 슬롯 번호로 경로를 만드는 일을 `SlotPath` 하나에 모아, 저장과 불러오기와 목록이 같은 경로를 쓰게 했습니다.
- `Save`는 쓰기 전에 `Directory.CreateDirectory`를 부릅니다. 폴더가 이미 있어도 예외가 나지 않으므로 매번 불러도 됩니다.
- `Load`는 폴더가 없을 때와 파일이 없을 때를 다른 `catch`로 받아 안내를 다르게 했습니다. 처음 불러오기에서 `아직 저장한 슬롯이 없습니다.`가 나온 것은 `saves` 폴더가 없어 `DirectoryNotFoundException`이 났기 때문입니다.
- 출력 예는 `saves` 폴더가 없을 때의 첫 실행입니다.

</details>

#### 10. 전투 로그 분석

다음 여섯 줄을 `battle.txt`에 저장하세요. 한 줄은 `공격자,피해량`입니다. 그다음 파일을 읽어 공격자별 총 피해량을, 공격자가 처음 나온 순서대로 출력하세요. 배열만 사용합니다.

```text
용사,12
슬라임,3
용사,15
고블린,5
슬라임,4
용사,9
```

**입력 예**

없음

**출력 예**

```text
기록 6줄, 공격자 3명
용사: 총 피해 36
슬라임: 총 피해 7
고블린: 총 피해 5
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    static void Main()
    {
        string path = "battle.txt";
        string[] log =
        {
            "용사,12",
            "슬라임,3",
            "용사,15",
            "고블린,5",
            "슬라임,4",
            "용사,9"
        };
        File.WriteAllLines(path, log);

        string[] lines = File.ReadAllLines(path);
        string[] names = new string[lines.Length];
        int[] totals = new int[lines.Length];
        int count = 0;

        foreach (string line in lines)
        {
            string[] parts = line.Split(',');
            string name = parts[0];
            int damage = int.Parse(parts[1]);

            int index = -1;
            for (int i = 0; i < count; i++)
            {
                if (names[i] == name)
                {
                    index = i;
                    break;
                }
            }

            if (index == -1)
            {
                names[count] = name;
                index = count;
                count++;
            }
            totals[index] += damage;
        }

        Console.WriteLine($"기록 {lines.Length}줄, 공격자 {count}명");
        for (int i = 0; i < count; i++)
        {
            Console.WriteLine($"{names[i]}: 총 피해 {totals[i]}");
        }
    }
}
```

- 공격자 이름은 `names`, 같은 자리의 총 피해는 `totals`에 둡니다. 두 배열의 같은 인덱스가 한 공격자를 나타냅니다.
- 줄마다 `names`에서 이름을 찾고, 없으면 `count` 자리에 새로 넣습니다. 그래서 공격자가 처음 나온 순서가 유지됩니다.
- 공격자 수는 줄 수보다 많을 수 없으므로 두 배열의 크기를 `lines.Length`로 잡았습니다.

</details>

---

[<< 이전 문서](./16-exception-handling.md) / [다음 문서 >>](./18-generics.md)

[상위 문서로 돌아가기](./README.md)

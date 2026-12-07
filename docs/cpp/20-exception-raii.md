# Chapter 20 예외 처리와 RAII

## 학습 목표

- 반환값으로 오류를 알리는 방식의 한계를 말하고 `throw`, `try`, `catch`로 바꿀 수 있다.
- 예외가 함수 호출을 거슬러 올라가 `catch`에 도달하는 과정을 설명할 수 있다.
- 표준 예외 클래스를 골라 던지고 `what()`으로 메시지를 읽을 수 있다.
- 앞 장에서 프로그램을 멈추게 했던 `at`, `stoi`의 예외를 잡아 처리할 수 있다.
- 직접 만든 예외 클래스를 정의해 오류 종류를 구분할 수 있다.
- 예외가 지나갈 때 지역 객체의 소멸자가 호출되는 것을 확인하고 RAII의 뜻을 설명할 수 있다.
- 자원을 관리하는 RAII 클래스를 직접 만들 수 있다.

## 본문

### 20-1 C의 오류 처리 복습

C에서는 함수가 실패했다는 사실을 **반환값**으로 알렸습니다. `fopen`은 파일을 열지 못하면 `NULL`을 돌려주고, `malloc`은 메모리를 얻지 못하면 `NULL`을 돌려줍니다. 호출한 쪽은 반환값을 받을 때마다 검사해야 했습니다.

```c
FILE *fp = fopen("save.txt", "r");
if (fp == NULL)
{
    printf("파일을 열 수 없습니다.\n");
    return 1;
}
```

직접 만든 함수도 같은 방식을 따랐습니다. 성공하면 0, 실패하면 0이 아닌 **오류 코드**를 돌려주는 식입니다. 세이브 파일의 두 줄을 읽어 HP와 골드를 만드는 코드를 이 방식으로 작성하면 다음과 같습니다. 함수 세 개가 `LoadGame` → `LoadPlayer` → `ParseLine` 순서로 서로를 부릅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

// 성공하면 0, 빈 줄이면 1, 숫자가 아닌 글자가 있으면 2를 돌려준다.
int ParseLine(const string& line, int& value)
{
    if (line.empty())
    {
        return 1;
    }
    for (char c : line)
    {
        if (c < '0' || c > '9')
        {
            return 2;
        }
    }
    value = stoi(line);
    return 0;
}

int LoadPlayer(const string& hpLine, const string& goldLine, int& hp, int& gold)
{
    int code = ParseLine(hpLine, hp);
    if (code != 0)
    {
        return code;
    }
    code = ParseLine(goldLine, gold);
    if (code != 0)
    {
        return code;
    }
    return 0;
}

int LoadGame(const string& hpLine, const string& goldLine)
{
    int hp = 0;
    int gold = 0;
    int code = LoadPlayer(hpLine, goldLine, hp, gold);
    if (code != 0)
    {
        return code;
    }
    cout << "불러오기 완료: HP " << hp << ", 골드 " << gold << endl;
    return 0;
}

int main()
{
    int code = LoadGame("120", "500");
    cout << "오류 코드: " << code << endl;

    code = LoadGame("120", "5oo");
    cout << "오류 코드: " << code << endl;
    return 0;
}
```

**실행 결과**

```text
불러오기 완료: HP 120, 골드 500
오류 코드: 0
오류 코드: 2
```

- 첫 번째 호출은 두 줄이 모두 숫자라서 성공하고 0을 돌려줍니다.
- 두 번째 호출의 `"5oo"`에는 숫자 0 대신 영문자 `o`가 들어 있습니다. `ParseLine`이 2를 돌려주고, `LoadPlayer`와 `LoadGame`이 그 값을 차례로 위로 넘겨 `main`까지 올라옵니다.

동작은 하지만 이 방식에는 세 가지 문제가 있습니다.

**문제 1: 모든 단계가 검사하고 위로 넘겨야 한다**

오류를 발견하는 곳은 `ParseLine`이고, 오류를 보고 무엇을 할지 정하는 곳은 `main`입니다. 그 사이에 있는 `LoadPlayer`와 `LoadGame`은 오류에 대해 할 일이 없는데도 `if (code != 0) return code;`를 반복합니다. 함수가 한 단계 늘 때마다 이 줄도 늘어납니다.

**문제 2: 결과와 오류가 반환값 자리를 나눠 쓴다**

`ParseLine`이 하려는 일은 "문자열을 정수로 바꿔 돌려주기"입니다. 그런데 반환값을 오류 코드가 차지했기 때문에 정작 결과는 참조 매개변수 `value`로 내보냅니다. `int hp = ParseLine(line);`처럼 자연스럽게 쓸 수 없습니다.

**문제 3: 검사를 빠뜨려도 아무도 알려 주지 않는다**

`LoadPlayer`에서 검사 한 줄을 빠뜨린 코드입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int ParseLine(const string& line, int& value)
{
    if (line.empty())
    {
        return 1;
    }
    for (char c : line)
    {
        if (c < '0' || c > '9')
        {
            return 2;
        }
    }
    value = stoi(line);
    return 0;
}

int LoadPlayer(const string& hpLine, const string& goldLine, int& hp, int& gold)
{
    int code = ParseLine(hpLine, hp);
    if (code != 0)
    {
        return code;
    }
    ParseLine(goldLine, gold);
    return 0;
}

int main()
{
    int hp = 0;
    int gold = 0;
    int code = LoadPlayer("120", "5oo", hp, gold);

    cout << "오류 코드: " << code << endl;
    cout << "HP " << hp << ", 골드 " << gold << endl;
    return 0;
}
```

**실행 결과**

```text
오류 코드: 0
HP 120, 골드 0
```

- `ParseLine(goldLine, gold);`는 2를 돌려주었지만 그 값을 받는 곳이 없어 버려졌습니다.
- 컴파일러는 경고하지 않고, 프로그램은 오류 코드 0과 함께 골드 0인 채로 계속 진행합니다. 플레이어는 이유도 모른 채 골드를 잃습니다.

C++의 **예외**는 이 세 가지를 해결하려고 만든 기능입니다. 오류를 반환값이 아닌 별도의 길로 보내고, 중간 함수는 아무것도 쓰지 않아도 되며, 처리하지 않은 오류는 조용히 사라지지 않습니다.

### 20-2 `throw`, `try`, `catch`

**예외**는 함수가 하던 일을 계속할 수 없을 때, 그 사실을 반환값과 다른 길로 알리는 값입니다. 예외를 만들어 내보내는 것을 "예외를 **던진다**"고 하고, 내보낸 예외를 받는 것을 "예외를 **잡는다**"고 합니다. 던지고 잡는 문법을 묶어 **예외 처리**라고 합니다. 키워드는 세 개입니다.

| 키워드 | 하는 일 |
|---|---|
| `throw` | 예외를 던진다. 그 자리에서 함수의 실행이 중단된다 |
| `try` | 예외가 나올 수 있는 코드를 중괄호로 감싼다 |
| `catch` | `try` 안에서 던져진 예외를 잡아 처리한다 |

나눗셈 함수로 확인합니다. 0으로는 나눌 수 없으므로 `b`가 0이면 예외를 던집니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

int Divide(int a, int b)
{
    if (b == 0)
    {
        throw runtime_error("0으로 나눌 수 없습니다");
    }
    return a / b;
}

int main()
{
    try
    {
        cout << Divide(10, 2) << endl;
        cout << Divide(10, 0) << endl;
    }
    catch (const runtime_error& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
5
오류: 0으로 나눌 수 없습니다
```

코드를 부분별로 봅니다.

```text
throw runtime_error("0으로 나눌 수 없습니다");
  │         │                 └─ 예외에 담을 설명 문자열
  │         └─────────────────── 던질 예외 객체의 타입
  └───────────────────────────── 이 객체를 예외로 던짐
```

- `runtime_error`는 표준 라이브러리에 들어 있는 예외용 클래스입니다. 헤더 `<stdexcept>`를 포함하면 쓸 수 있습니다. 생성자에 설명 문자열을 넘겨 객체를 만들고, 그 객체를 `throw`로 던집니다.
- `Divide`의 반환형은 `int` 그대로입니다. 결과는 반환값으로, 오류는 예외로 나가므로 서로 자리를 나눠 쓰지 않습니다.

```text
try
{
    예외가 나올 수 있는 코드
}
catch (const runtime_error& e)     ← 잡을 예외의 타입과, 잡은 예외를 부를 이름
{
    예외를 잡았을 때 실행할 코드
}
```

- `catch`의 괄호 안은 함수의 매개변수와 같은 모양입니다. 던져진 객체가 `runtime_error` 타입이면 이 `catch`가 잡고, 잡은 객체를 `e`라는 이름으로 씁니다.
- `e.what()`은 예외 객체에 담긴 설명 문자열을 돌려주는 멤버 함수입니다. 던질 때 넣은 `"0으로 나눌 수 없습니다"`가 그대로 나옵니다.
- `catch`는 `const` 참조로 받습니다. 이유는 20-6에서 다룹니다.

`Divide(10, 2)`는 예외 없이 5를 돌려주어 그대로 출력됩니다. `Divide(10, 0)`은 `throw`를 만나고, 실행은 `catch`로 넘어갑니다.

**어떤 문장이 실행되고 어떤 문장이 건너뛰어지는가**

문장마다 번호를 붙여 출력해 봅니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

int Divide(int a, int b)
{
    if (b == 0)
    {
        throw runtime_error("0으로 나눌 수 없습니다");
    }
    return a / b;
}

int main()
{
    cout << "1. try 앞" << endl;
    try
    {
        cout << "2. 나누기 전" << endl;
        int result = Divide(10, 0);
        cout << "3. 나눈 결과: " << result << endl;
    }
    catch (const runtime_error& e)
    {
        cout << "4. catch 안: " << e.what() << endl;
    }
    cout << "5. catch 뒤" << endl;
    return 0;
}
```

**실행 결과**

```text
1. try 앞
2. 나누기 전
4. catch 안: 0으로 나눌 수 없습니다
5. catch 뒤
```

- 3번이 출력되지 않았습니다. `Divide(10, 0)`에서 예외가 던져지면 `try` 블록의 남은 문장은 모두 건너뜁니다. `result`에는 값이 들어간 적이 없습니다.
- 4번의 `catch` 블록이 실행된 뒤, 실행은 `try` 안으로 돌아가지 않고 `catch` 블록 다음 문장인 5번으로 이어집니다.
- 프로그램은 멈추지 않고 `return 0;`까지 정상적으로 끝납니다.

같은 코드에서 `Divide(10, 0)`을 `Divide(10, 2)`로 바꾸면 흐름이 이렇게 달라집니다.

| 호출 | 실행되는 번호 | 건너뛰는 번호 |
|---|---|---|
| `Divide(10, 0)` 예외 발생 | 1, 2, 4, 5 | 3 |
| `Divide(10, 2)` 예외 없음 | 1, 2, 3, 5 | 4 |

예외가 없으면 `catch` 블록은 없는 것처럼 건너뜁니다. `if`와 `else`처럼 둘 중 한쪽만 실행되는 것이 아니라, `try`가 무사히 끝나면 `catch`를 건너뛰고, `try` 도중에 예외가 나면 그 자리에서 `catch`로 뛰는 구조입니다.

```text
try
{
    문장 A
    문장 B   ── 여기서 예외 ──┐
    문장 C   (건너뜀)         │
}                             │
catch (...)                   │
{                             │
    문장 D   ◀────────────────┘
}
문장 E       ◀── 예외가 있었든 없었든 여기로 이어짐
```

### 20-3 예외가 올라가는 길

20-2의 `throw`는 `Divide` 안에 있고 `try`와 `catch`는 `main`에 있었습니다. 예외는 던져진 함수 안에서 잡히지 않으면 그 함수를 부른 쪽으로 올라갑니다. 거기에도 `try`가 없으면 다시 그 함수를 부른 쪽으로 올라갑니다. 타입이 맞는 `catch`를 만날 때까지 이 과정이 반복됩니다.

20-1의 세 함수를 예외로 다시 작성합니다. 어느 문장이 실행되는지 보이도록 시작과 끝에 출력을 넣었습니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

int ParseLine(const string& line)
{
    cout << "    ParseLine 시작: " << line << endl;
    if (line.empty())
    {
        throw runtime_error("빈 줄입니다");
    }
    for (char c : line)
    {
        if (c < '0' || c > '9')
        {
            throw runtime_error("숫자가 아닌 글자가 있습니다: " + line);
        }
    }
    cout << "    ParseLine 끝" << endl;
    return stoi(line);
}

void LoadPlayer(const string& hpLine, const string& goldLine)
{
    cout << "  LoadPlayer 시작" << endl;
    int hp = ParseLine(hpLine);
    int gold = ParseLine(goldLine);
    cout << "  HP " << hp << ", 골드 " << gold << endl;
    cout << "  LoadPlayer 끝" << endl;
}

void LoadGame(const string& hpLine, const string& goldLine)
{
    cout << "LoadGame 시작" << endl;
    LoadPlayer(hpLine, goldLine);
    cout << "LoadGame 끝" << endl;
}

int main()
{
    try
    {
        LoadGame("120", "5oo");
        cout << "게임을 시작합니다." << endl;
    }
    catch (const runtime_error& e)
    {
        cout << "불러오기 실패: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
LoadGame 시작
  LoadPlayer 시작
    ParseLine 시작: 120
    ParseLine 끝
    ParseLine 시작: 5oo
불러오기 실패: 숫자가 아닌 글자가 있습니다: 5oo
```

- 첫 번째 `ParseLine("120")`은 시작과 끝이 모두 출력되었습니다. 정상적으로 120을 돌려주었습니다.
- 두 번째 `ParseLine("5oo")`는 시작만 출력되고 끝이 없습니다. `throw`에서 함수가 중단되었기 때문입니다.
- `LoadPlayer 끝`과 `LoadGame 끝`도 출력되지 않았습니다. 예외가 두 함수를 지나 올라가면서, 각 함수의 남은 문장을 모두 건너뛰었습니다.
- `main`의 `catch`가 예외를 잡아 메시지를 출력했습니다. `게임을 시작합니다.`도 `try`의 남은 문장이므로 건너뛰었습니다.

예외가 던져지는 순간의 함수 호출 상태를 그림으로 그리면 다음과 같습니다. 아래에 있는 함수가 위에 있는 함수를 불렀습니다.

```text
호출이 쌓인 모습                 예외가 올라가는 길

┌────────────────────┐
│ ParseLine("5oo")   │  throw ──┐  ① 여기에 try가 없음 → 함수 중단
├────────────────────┤          │
│ LoadPlayer(...)    │          │  ② 여기에도 try가 없음 → 함수 중단
├────────────────────┤          │
│ LoadGame(...)      │          │  ③ 여기에도 try가 없음 → 함수 중단
├────────────────────┤          ▼
│ main()             │  catch (const runtime_error& e)  ④ 타입이 맞음 → 잡음
└────────────────────┘
```

20-1의 코드와 비교하면 달라진 점이 분명합니다.

| | 반환 코드 (20-1) | 예외 |
|---|---|---|
| `ParseLine`의 반환값 | 오류 코드. 결과는 참조 매개변수로 | 결과인 `int` |
| `LoadPlayer`, `LoadGame` | 호출마다 `if (code != 0) return code;` | 오류에 관한 코드가 없음 |
| 검사를 빠뜨리면 | 잘못된 값으로 계속 진행 | 빠뜨릴 검사가 없음. 예외는 스스로 올라감 |
| 오류의 내용 | 숫자 1, 2의 뜻을 따로 약속해야 함 | 예외 객체에 메시지가 들어 있음 |

중간 함수는 "성공했을 때 할 일"만 적으면 됩니다. 오류는 발견한 곳에서 던지고, 처리할 수 있는 곳에서 잡습니다.

### 20-4 표준 예외 클래스

`throw` 뒤에는 어떤 타입의 값이든 올 수 있습니다. 정수도 던질 수 있고 `string`도 던질 수 있습니다. `catch`는 괄호 안에 적은 타입과 같은 타입의 예외만 잡습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    try
    {
        throw 404;
    }
    catch (int code)
    {
        cout << "정수를 잡음: " << code << endl;
    }

    try
    {
        throw string("문자열 예외");
    }
    catch (const string& message)
    {
        cout << "string을 잡음: " << message << endl;
    }
    return 0;
}
```

**실행 결과**

```text
정수를 잡음: 404
string을 잡음: 문자열 예외
```

하지만 정수 404만으로는 무슨 오류인지 알 수 없고, 함수마다 다른 타입을 던지면 잡는 쪽이 타입을 일일이 알아야 합니다. 그래서 표준 라이브러리는 예외용 클래스를 미리 만들어 두었고, 표준 라이브러리 자신도 이 클래스들만 던집니다. 직접 작성하는 코드도 이 클래스들을 씁니다.

표준 예외 클래스는 상속으로 묶여 있습니다. 맨 위의 기반 클래스가 `exception`입니다.

```text
exception                      모든 표준 예외의 기반 클래스
├─ logic_error                 코드를 잘못 써서 생기는 오류
│   ├─ invalid_argument        인자의 값이 잘못됨
│   └─ out_of_range            값이나 위치가 허용 범위 밖
├─ runtime_error               실행해 봐야 알 수 있는 실패
└─ bad_alloc                   메모리 할당 실패 (new가 던짐)
```

| 클래스 | 던지는 상황 | 예 |
|---|---|---|
| `invalid_argument` | 함수가 받은 인자가 말이 되지 않을 때 | 빈 이름, 음수 가격 |
| `out_of_range` | 인덱스나 값이 허용 범위를 벗어났을 때 | 레벨 150, 5칸 배열의 10번 |
| `runtime_error` | 코드는 맞지만 실행 환경 때문에 실패했을 때 | 파일 없음, 연결 실패, 데이터 형식 오류 |
| `logic_error` | 위 두 가지에 들지 않는 논리 오류 | 초기화 전에 호출 |

`logic_error`, `invalid_argument`, `out_of_range`, `runtime_error`는 `<stdexcept>`에 있고, 생성자에 설명 문자열을 받습니다. `exception`에는 가상 함수 `what()`이 있고, 파생 클래스들은 생성자에서 받은 문자열을 `what()`으로 돌려줍니다.

세 클래스를 상황에 맞게 던지는 예입니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

void SetName(const string& name)
{
    if (name.empty())
    {
        throw invalid_argument("이름이 비어 있습니다");
    }
    cout << "이름: " << name << endl;
}

void SetLevel(int level)
{
    if (level < 1 || level > 99)
    {
        throw out_of_range("레벨은 1부터 99까지입니다: " + to_string(level));
    }
    cout << "레벨: " << level << endl;
}

void Connect(bool serverOn)
{
    if (!serverOn)
    {
        throw runtime_error("서버에 연결할 수 없습니다");
    }
    cout << "연결 완료" << endl;
}

int main()
{
    try
    {
        SetName("Arin");
        SetName("");
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    try
    {
        SetLevel(150);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    try
    {
        Connect(false);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
이름: Arin
오류: 이름이 비어 있습니다
오류: 레벨은 1부터 99까지입니다: 150
오류: 서버에 연결할 수 없습니다
```

- 세 `catch`는 모두 `const exception&`로 받았는데 `invalid_argument`, `out_of_range`, `runtime_error`를 모두 잡았습니다. 파생 클래스 객체는 기반 클래스 참조로 가리킬 수 있기 때문입니다. Chapter 13의 업캐스팅과 같은 규칙입니다.
- `e`의 타입은 `exception&`이지만 `e.what()`은 실제 객체의 메시지를 돌려줍니다. `what()`이 가상 함수이기 때문입니다.
- 메시지에 문제가 된 값을 넣어 두면 원인을 찾기 쉽습니다. `to_string(level)`로 숫자를 문자열로 바꿔 이어 붙였습니다.

어떤 클래스를 던질지 고를 때는 "호출한 코드를 고치면 없어지는 오류인가"를 기준으로 삼습니다. 빈 이름이나 레벨 150은 호출한 코드가 잘못된 값을 넘긴 것이므로 `logic_error` 쪽이고, 서버가 꺼져 있는 것은 코드를 아무리 고쳐도 일어날 수 있으므로 `runtime_error`입니다.

### 20-5 라이브러리가 던지는 예외 잡기

앞 장들에서 프로그램이 갑자기 멈추던 순간이 있었습니다. `vector`의 `at`에 범위 밖 인덱스를 넘겼을 때, `stoi`에 숫자가 아닌 문자열을 넘겼을 때입니다. 그때 프로그램을 멈춘 것이 예외입니다. 표준 라이브러리가 던진 예외를 아무도 잡지 않았기 때문에 프로그램이 종료된 것입니다. 이제 `try`와 `catch`로 잡을 수 있습니다.

**`vector`의 `at`**

`at`은 인덱스가 범위를 벗어나면 `out_of_range`를 던집니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = { 70, 85, 90 };

    try
    {
        cout << scores.at(1) << endl;
        cout << scores.at(10) << endl;
    }
    catch (const out_of_range& e)
    {
        cout << "범위 밖 인덱스: " << e.what() << endl;
    }

    cout << "프로그램은 계속됩니다." << endl;
    return 0;
}
```

**실행 결과**

```text
85
범위 밖 인덱스: invalid vector subscript
프로그램은 계속됩니다.
```

- `scores.at(10)`에서 예외가 던져졌지만 `catch`가 잡았으므로 프로그램은 끝까지 실행됩니다.
- `what()`의 내용은 라이브러리가 정한 영어 문장입니다. 컴파일러마다 다르므로 사용자에게 보여 줄 문장은 직접 적는 편이 좋습니다.
- `scores[10]`은 예외를 던지지 않습니다. `[]`는 검사를 하지 않으므로 잡을 수도 없습니다. 인덱스를 믿을 수 없을 때 `at`을 쓰는 이유입니다. `string`의 `at`도 똑같이 `out_of_range`를 던집니다.

**`stoi`**

`stoi`는 실패하는 이유에 따라 두 가지 예외를 던집니다.

| 상황 | 예 | 던지는 예외 |
|---|---|---|
| 숫자로 시작하지 않는 문자열 | `stoi("abc")` | `invalid_argument` |
| 숫자지만 `int`에 담을 수 없는 크기 | `stoi("99999999999")` | `out_of_range` |
| 숫자로 시작하고 뒤에 다른 글자가 있음 | `stoi("12abc")` | 예외 없음. 12를 돌려줌 |

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> inputs = { "42", "abc", "99999999999", "12abc" };

    for (const string& text : inputs)
    {
        try
        {
            int value = stoi(text);
            cout << text << " -> " << value << endl;
        }
        catch (const invalid_argument& e)
        {
            cout << text << " -> 숫자가 아닙니다 (" << e.what() << ")" << endl;
        }
        catch (const out_of_range& e)
        {
            cout << text << " -> 너무 큰 수입니다 (" << e.what() << ")" << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
42 -> 42
abc -> 숫자가 아닙니다 (invalid stoi argument)
99999999999 -> 너무 큰 수입니다 (stoi argument out of range)
12abc -> 12
```

- `try` 하나에 `catch`를 두 개 붙였습니다. 던져진 예외의 타입과 맞는 쪽이 실행됩니다. `catch`를 여러 개 쓰는 규칙은 20-6에서 다룹니다.
- `try`와 `catch`가 `for` 안에 있으므로, 한 문자열에서 예외가 나도 다음 문자열로 반복이 이어집니다.
- `"12abc"`는 예외 없이 12가 되었습니다. `stoi`는 앞에서부터 숫자로 읽을 수 있는 데까지만 읽고 나머지는 무시합니다. 문자열 전체가 숫자여야 한다면 20-3의 `ParseLine`처럼 글자를 하나씩 검사합니다.

**`map`의 `at`**

`map`의 `at`은 키가 없으면 `out_of_range`를 던집니다. `[]`는 없는 키를 새로 만들어 버리지만 `at`은 만들지 않습니다.

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Sword"] = 300;

    try
    {
        int potion = prices.at("Potion");
        cout << "Potion: " << potion << endl;

        int elixer = prices.at("Elixer");
        cout << "Elixer: " << elixer << endl;
    }
    catch (const out_of_range& e)
    {
        cout << "없는 아이템입니다 (" << e.what() << ")" << endl;
    }

    cout << "등록된 아이템 수: " << prices.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Potion: 50
없는 아이템입니다 (invalid map<K, T> key)
등록된 아이템 수: 2
```

`Elixer`는 오타라서 없는 키입니다. 예외가 던져졌고, `map`의 크기는 2 그대로입니다.

**`new`**

`new`는 메모리를 얻지 못하면 `NULL`을 돌려주지 않고 `bad_alloc`을 던집니다. `bad_alloc`은 헤더 `<new>`에 있습니다.

```cpp
#include <iostream>
#include <new>
using namespace std;

int main()
{
    size_t count = 1'000'000'000'000;

    try
    {
        char* buffer = new char[count];
        cout << "할당 성공" << endl;
        delete[] buffer;
    }
    catch (const bad_alloc& e)
    {
        cout << "메모리가 부족합니다 (" << e.what() << ")" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
메모리가 부족합니다 (bad allocation)
```

1조 바이트, 곧 약 931GB를 요청했으므로 일반적인 PC에서는 할당에 실패합니다. C의 `malloc`은 반환값이 `NULL`인지 매번 검사해야 했지만, `new`는 실패하면 예외가 올라가므로 반환된 포인터는 언제나 쓸 수 있는 주소입니다.

**메뉴 번호 안전하게 입력받기**

사용자 입력은 무엇이 들어올지 알 수 없습니다. `getline`으로 한 줄을 통째로 읽고 `stoi`를 `try` 안에서 부르면, 숫자가 아닌 입력이 들어와도 프로그램이 멈추지 않습니다. `abc`, `7`, `2`를 차례로 입력한 결과입니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

int ReadMenu()
{
    while (true)
    {
        cout << "1. 공격  2. 방어  3. 도망" << endl;
        cout << "선택: ";

        string line;
        getline(cin, line);

        try
        {
            int choice = stoi(line);
            if (choice >= 1 && choice <= 3)
            {
                return choice;
            }
            cout << "1부터 3까지의 번호를 입력하세요." << endl;
        }
        catch (const exception&)
        {
            cout << "숫자를 입력하세요." << endl;
        }
    }
}

int main()
{
    int choice = ReadMenu();
    cout << choice << "번을 골랐습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
1. 공격  2. 방어  3. 도망
선택: abc
숫자를 입력하세요.
1. 공격  2. 방어  3. 도망
선택: 7
1부터 3까지의 번호를 입력하세요.
1. 공격  2. 방어  3. 도망
선택: 2
2번을 골랐습니다.
```

- `abc`는 `stoi`가 `invalid_argument`를 던져 `catch`로 갑니다. `exception`은 두 예외의 공통 기반 클래스이므로 `const exception&` 하나로 `invalid_argument`와 `out_of_range`를 모두 잡습니다.
- `catch (const exception&)`처럼 이름을 생략했습니다. 잡은 객체를 쓰지 않을 때는 이름을 적지 않아도 됩니다. 이름을 적고 쓰지 않으면 컴파일러가 쓰지 않는 변수라고 경고합니다.
- `7`은 숫자이므로 예외는 없지만 범위 검사에서 걸립니다. 범위를 벗어난 번호는 예외가 아니라 평범한 `if`로 처리했습니다.
- `try`와 `catch`가 `while` 안에 있으므로 올바른 번호가 들어올 때까지 다시 묻습니다.

### 20-6 `catch` 여러 개

`try` 하나에 `catch`를 여러 개 붙일 수 있습니다. 예외가 던져지면 위에서부터 차례로 타입을 비교해, **처음으로 맞는 `catch` 하나만** 실행합니다. `switch`와 달리 아래 `catch`로 이어지지 않습니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void Risky(int kind)
{
    if (kind == 1)
    {
        throw invalid_argument("잘못된 인자");
    }
    if (kind == 2)
    {
        throw out_of_range("범위 밖");
    }
    if (kind == 3)
    {
        throw runtime_error("실행 중 실패");
    }
    if (kind == 4)
    {
        throw 404;
    }
    cout << "문제 없음" << endl;
}

int main()
{
    for (int kind = 0; kind <= 4; kind++)
    {
        cout << "kind " << kind << ": ";
        try
        {
            Risky(kind);
        }
        catch (const invalid_argument& e)
        {
            cout << "invalid_argument 처리: " << e.what() << endl;
        }
        catch (const out_of_range& e)
        {
            cout << "out_of_range 처리: " << e.what() << endl;
        }
        catch (const exception& e)
        {
            cout << "그 밖의 표준 예외 처리: " << e.what() << endl;
        }
        catch (...)
        {
            cout << "알 수 없는 예외 처리" << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
kind 0: 문제 없음
kind 1: invalid_argument 처리: 잘못된 인자
kind 2: out_of_range 처리: 범위 밖
kind 3: 그 밖의 표준 예외 처리: 실행 중 실패
kind 4: 알 수 없는 예외 처리
```

- `kind` 1과 2는 자기 타입의 `catch`에서 잡혔습니다.
- `kind` 3의 `runtime_error`는 전용 `catch`가 없지만 기반 클래스인 `exception`의 `catch`가 잡았습니다.
- `kind` 4는 정수를 던졌습니다. `exception`과 상관없는 타입이므로 앞의 세 `catch`는 모두 맞지 않고, 마지막 `catch (...)`가 잡았습니다.

**`catch (...)`**

괄호 안에 점 세 개를 적은 `catch (...)`는 타입에 상관없이 모든 예외를 잡습니다. 대신 잡은 예외에 이름이 없으므로 `what()`을 부를 수 없고, 무엇이 던져졌는지도 알 수 없습니다. 그래서 다른 `catch`를 모두 적은 뒤 맨 마지막에 둡니다. 맨 마지막이 아닌 자리에 두면 컴파일 오류입니다.

**순서: 구체적인 타입을 먼저**

위에서부터 비교하므로 순서가 결과를 바꿉니다. 기반 클래스의 `catch`는 파생 클래스의 예외도 잡기 때문에, 기반 클래스를 먼저 적으면 그 아래의 파생 클래스 `catch`에는 차례가 오지 않습니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

int main()
{
    try
    {
        throw out_of_range("범위 밖");
    }
    catch (const exception& e)
    {
        cout << "exception 처리: " << e.what() << endl;
    }
    catch (const out_of_range& e)
    {
        cout << "out_of_range 처리: " << e.what() << endl;
    }
    return 0;
}
```

**경고 메시지**

```text
main.cpp(15): warning C4286: 'const std::out_of_range &': 기본 클래스('const std::exception &')에 의해 줄 11에서 catch되었습니다.
```

**실행 결과**

```text
exception 처리: 범위 밖
```

- 컴파일러가 경고 C4286으로 알려 줍니다. `out_of_range`의 `catch`는 그 위에 있는 기반 클래스 `exception`의 `catch`에 먼저 잡히므로 실행될 일이 없다는 뜻입니다.
- 실행하면 실제로 `exception` 쪽이 실행됩니다. `out_of_range`만을 위한 처리를 적어 두었더라도 쓰이지 않습니다.

`catch`는 다음 순서로 적습니다.

| 순서 | 적는 것 | 예 |
|---|---|---|
| 1 | 가장 구체적인 파생 클래스 | `catch (const out_of_range& e)` |
| 2 | 그 기반 클래스 | `catch (const logic_error& e)` |
| 3 | 맨 위 기반 클래스 | `catch (const exception& e)` |
| 4 | 나머지 전부 | `catch (...)` |

필요한 것만 적으면 됩니다. 종류를 구분해서 다르게 처리할 일이 없으면 `catch (const exception& e)` 하나로 충분합니다.

**`const` 참조로 받는 이유**

`catch (exception e)`처럼 값으로 받아도 컴파일은 됩니다. 하지만 값으로 받으면 던져진 객체를 `e`에 복사하고, 이때 `e`의 타입이 `exception`이면 파생 클래스 부분이 잘려 나갑니다. Chapter 13의 객체 잘림과 같은 일입니다. 참조로 받으면 복사가 없고 던져진 객체를 그대로 가리킵니다. 잡은 예외를 고칠 일은 없으므로 `const`를 붙입니다. 예외는 언제나 `const` 참조로 잡습니다.


### 20-7 잡지 않은 예외

예외가 `main`까지 올라왔는데도 맞는 `catch`가 없으면 더 올라갈 곳이 없습니다. 이때 프로그램은 그 자리에서 강제로 종료됩니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void LoadSave()
{
    throw runtime_error("세이브 파일이 없습니다");
}

int main()
{
    cout << "게임을 불러옵니다." << endl;
    LoadSave();
    cout << "게임을 시작합니다." << endl;
    return 0;
}
```

**실행 결과**

```text
게임을 불러옵니다.
```

콘솔에는 첫 줄만 나오고 프로그램이 끝납니다. `게임을 시작합니다.`는 출력되지 않고, `return 0;`에도 도달하지 않습니다. Visual Studio에서 `Ctrl + F5`로 실행하면 다음 순서로 진행됩니다.

1. 콘솔 창에 `게임을 불러옵니다.`가 출력됩니다.
2. Debug 구성에서는 제목이 「Microsoft Visual C++ Runtime Library」인 오류 대화 상자가 뜹니다. 대화 상자에는 실행 파일의 경로와 함께 `abort() has been called`라는 문장이 있습니다. 프로그램이 정상적인 끝에 도달하지 못하고 강제 종료 함수 `abort`가 불렸다는 뜻입니다.

   ![콘솔 창에 게임을 불러옵니다.가 출력되고 abort() has been called 창이 뜬 화면](./img/20-except-01-abort.png)

3. 대화 상자에서 「중단」을 누르면 프로그램이 종료됩니다.

Release 구성에서는 대화 상자 없이 곧바로 종료됩니다. 어느 쪽이든 예외에 담긴 메시지 `세이브 파일이 없습니다`는 화면 어디에도 나오지 않습니다. Chapter 06의 `at`과 Chapter 07의 `stoi`에서 프로그램이 멈췄던 것이 바로 이 상황입니다.

`try`와 `catch`가 있어도 타입이 맞지 않으면 결과는 같습니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void LoadSave()
{
    throw runtime_error("세이브 파일이 없습니다");
}

int main()
{
    try
    {
        cout << "게임을 불러옵니다." << endl;
        LoadSave();
    }
    catch (const invalid_argument& e)
    {
        cout << "잘못된 인자: " << e.what() << endl;
    }
    cout << "게임을 시작합니다." << endl;
    return 0;
}
```

**실행 결과**

```text
게임을 불러옵니다.
```

`runtime_error`는 `invalid_argument`와 상속 관계가 없으므로 이 `catch`는 예외를 잡지 못합니다. 잡지 못한 예외는 `main` 밖으로 나가고 프로그램은 강제 종료됩니다.

**`main`의 마지막 `catch`**

그래서 프로그램의 가장 바깥인 `main`에는 무엇이든 잡는 `catch`를 둡니다. 여기까지 올라온 예외는 복구할 방법이 없는 경우가 많지만, 적어도 무슨 일이 있었는지 알리고 정해진 방식으로 끝낼 수 있습니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void LoadSave()
{
    throw runtime_error("세이브 파일이 없습니다");
}

int main()
{
    try
    {
        cout << "게임을 불러옵니다." << endl;
        LoadSave();
        cout << "게임을 시작합니다." << endl;
    }
    catch (const exception& e)
    {
        cerr << "오류로 종료합니다: " << e.what() << endl;
        return 1;
    }
    catch (...)
    {
        cerr << "알 수 없는 오류로 종료합니다." << endl;
        return 1;
    }
    return 0;
}
```

**실행 결과**

```text
게임을 불러옵니다.
오류로 종료합니다: 세이브 파일이 없습니다
```

- 대화 상자 없이 오류의 내용이 출력되고, `main`이 1을 반환하며 끝납니다. `main`의 반환값 0은 정상 종료, 0이 아닌 값은 오류로 끝났다는 표시입니다.
- `catch (const exception& e)`가 표준 예외를 모두 잡고, `catch (...)`가 그 밖의 예외를 잡습니다.

**`cerr`**

`cerr`는 오류 메시지를 내보내는 출력 스트림입니다. `<iostream>`에 들어 있고 `cout`과 똑같이 `<<`로 씁니다. 콘솔 창에서는 `cout`의 출력과 섞여 똑같이 보이지만, 둘은 서로 다른 통로입니다.

| | `cout` | `cerr` |
|---|---|---|
| 용도 | 프로그램의 정상 출력 | 오류와 경고 메시지 |
| 출력 시점 | 버퍼에 모았다가 출력 | 모으지 않고 바로 출력 |
| 출력을 파일로 돌려 실행하면 | 파일로 들어감 | 화면에 그대로 남음 |

프로그램의 결과만 파일로 저장하도록 실행해도 오류 메시지는 화면에서 볼 수 있고, 프로그램이 갑자기 종료되더라도 그 전에 `cerr`로 보낸 메시지는 이미 출력되어 있습니다. 오류를 알리는 메시지는 `cerr`로 내보냅니다.

### 20-8 직접 만드는 예외 클래스

표준 예외 클래스가 담을 수 있는 정보는 문자열 하나입니다. 잡는 쪽이 오류의 종류를 구분해 다르게 처리하거나, 몇 번째 줄에서 났는지 같은 값을 숫자로 꺼내 쓰려면 예외 클래스를 직접 만듭니다. 표준 예외 클래스를 상속해서 만들면 `what()`을 그대로 물려받고, `catch (const exception& e)`에도 잡힙니다.

세이브 파일을 읽다가 생긴 오류를 나타내는 `SaveFileError`입니다. 파일 이름과 줄 번호를 멤버로 가집니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class SaveFileError : public runtime_error
{
public:
    SaveFileError(const string& fileName, int line, const string& message)
        : runtime_error(fileName + " " + to_string(line) + "번째 줄: " + message),
          m_fileName(fileName),
          m_line(line)
    {
    }

    const string& GetFileName() const
    {
        return m_fileName;
    }

    int GetLine() const
    {
        return m_line;
    }

private:
    string m_fileName;
    int m_line;
};

int ParseStat(const string& fileName, int line, const string& text)
{
    if (text.empty())
    {
        throw SaveFileError(fileName, line, "값이 비어 있습니다");
    }
    for (char c : text)
    {
        if (c < '0' || c > '9')
        {
            throw SaveFileError(fileName, line, "숫자가 아닙니다: " + text);
        }
    }
    return stoi(text);
}

int main()
{
    vector<string> lines = { "120", "15", "5oo" };

    try
    {
        int hp = ParseStat("save.txt", 1, lines[0]);
        int attack = ParseStat("save.txt", 2, lines[1]);
        int gold = ParseStat("save.txt", 3, lines[2]);
        cout << "HP " << hp << ", 공격력 " << attack << ", 골드 " << gold << endl;
    }
    catch (const SaveFileError& e)
    {
        cout << "메시지: " << e.what() << endl;
        cout << "파일: " << e.GetFileName() << endl;
        cout << "줄 번호: " << e.GetLine() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
메시지: save.txt 3번째 줄: 숫자가 아닙니다: 5oo
파일: save.txt
줄 번호: 3
```

- `class SaveFileError : public runtime_error`로 `runtime_error`를 상속했습니다. `SaveFileError`는 `runtime_error`의 한 종류이고, 따라서 `exception`의 한 종류입니다.
- 생성자의 멤버 초기화 목록에서 기반 클래스 생성자 `runtime_error(...)`에 완성된 메시지를 넘겼습니다. `what()`은 이 문자열을 돌려줍니다. `what()`을 다시 만들 필요가 없습니다.
- `catch (const SaveFileError& e)`로 잡으면 `e`가 `SaveFileError` 타입이므로 `GetFileName()`과 `GetLine()`을 부를 수 있습니다. 줄 번호를 숫자로 받았으므로 "3번째 줄로 이동" 같은 처리에 쓸 수 있습니다.

**종류가 다른 오류는 클래스를 나눈다**

상점에서 골드가 모자란 것은 세이브 파일 오류와 전혀 다른 일이고 처리도 다릅니다. 클래스를 하나 더 만들면 `catch`에서 타입으로 구분할 수 있습니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class SaveFileError : public runtime_error
{
public:
    SaveFileError(const string& fileName, int line, const string& message)
        : runtime_error(fileName + " " + to_string(line) + "번째 줄: " + message),
          m_fileName(fileName),
          m_line(line)
    {
    }

    int GetLine() const
    {
        return m_line;
    }

private:
    string m_fileName;
    int m_line;
};

class NotEnoughGold : public runtime_error
{
public:
    NotEnoughGold(int price, int gold)
        : runtime_error("골드가 부족합니다"),
          m_shortage(price - gold)
    {
    }

    int GetShortage() const
    {
        return m_shortage;
    }

private:
    int m_shortage;
};

void Buy(int& gold, const string& item, int price)
{
    if (gold < price)
    {
        throw NotEnoughGold(price, gold);
    }
    gold -= price;
    cout << item << " 구매, 남은 골드 " << gold << endl;
}

void LoadShop(bool broken)
{
    if (broken)
    {
        throw SaveFileError("shop.txt", 7, "가격이 없습니다");
    }
    cout << "상점 목록을 읽었습니다." << endl;
}

void Visit(bool broken, int gold)
{
    try
    {
        LoadShop(broken);
        Buy(gold, "Potion", 50);
        Buy(gold, "Sword", 300);
    }
    catch (const NotEnoughGold& e)
    {
        cout << e.what() << ". " << e.GetShortage() << "골드가 더 필요합니다." << endl;
    }
    catch (const SaveFileError& e)
    {
        cout << "상점을 열 수 없습니다. " << e.what() << endl;
    }
    catch (const exception& e)
    {
        cout << "알 수 없는 오류: " << e.what() << endl;
    }
}

int main()
{
    cout << "[첫 번째 방문]" << endl;
    Visit(false, 200);

    cout << "[두 번째 방문]" << endl;
    Visit(true, 200);
    return 0;
}
```

**실행 결과**

```text
[첫 번째 방문]
상점 목록을 읽었습니다.
Potion 구매, 남은 골드 150
골드가 부족합니다. 150골드가 더 필요합니다.
[두 번째 방문]
상점을 열 수 없습니다. shop.txt 7번째 줄: 가격이 없습니다
```

- 첫 번째 방문에서는 `Potion`을 사고 남은 150골드로 300골드짜리 `Sword`를 사려다 `NotEnoughGold`가 던져졌습니다. `GetShortage()`로 모자란 금액 150을 꺼내 안내했습니다.
- 두 번째 방문에서는 `LoadShop`이 `SaveFileError`를 던졌고, 다른 `catch`가 실행되었습니다.
- 두 클래스 모두 `runtime_error`를 상속했으므로, 종류를 구분하지 않는 코드에서는 `catch (const exception& e)` 하나로 둘 다 잡을 수 있습니다.

예외 클래스를 만들 때는 다음을 따릅니다.

| 항목 | 방법 |
|---|---|
| 기반 클래스 | `runtime_error`나 `logic_error` 등 표준 예외 클래스를 `public`으로 상속 |
| 메시지 | 생성자에서 기반 클래스 생성자에 넘김 |
| 추가 정보 | 멤버 변수로 두고 getter로 읽음 |
| 이름 | 무슨 오류인지 드러나게. `SaveFileError`, `NotEnoughGold` |

### 20-9 다시 던지기

예외를 잡은 곳에서 할 수 있는 일이 일부뿐일 때가 있습니다. 기록은 남길 수 있지만, 게임을 계속할지 타이틀로 돌아갈지는 더 바깥의 코드가 정해야 하는 경우입니다. 이럴 때는 `catch` 안에서 할 일을 한 다음, 인자 없이 **`throw;`**라고 적어 잡았던 예외를 그대로 다시 던집니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void LoadMonsters()
{
    throw runtime_error("monsters.txt 3번째 줄: HP가 숫자가 아닙니다");
}

void StartStage(int stage)
{
    try
    {
        cout << stage << " 스테이지를 준비합니다." << endl;
        LoadMonsters();
        cout << stage << " 스테이지 시작" << endl;
    }
    catch (const exception& e)
    {
        cerr << "[로그] 스테이지 준비 실패: " << e.what() << endl;
        throw;
    }
}

int main()
{
    try
    {
        StartStage(3);
    }
    catch (const exception& e)
    {
        cout << "타이틀 화면으로 돌아갑니다. 원인: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
3 스테이지를 준비합니다.
[로그] 스테이지 준비 실패: monsters.txt 3번째 줄: HP가 숫자가 아닙니다
타이틀 화면으로 돌아갑니다. 원인: monsters.txt 3번째 줄: HP가 숫자가 아닙니다
```

- `StartStage`의 `catch`가 예외를 잡아 로그를 남겼습니다.
- `throw;`가 같은 예외를 다시 던졌고, `main`의 `catch`가 한 번 더 잡았습니다. 메시지가 그대로입니다.
- `throw;`가 없었다면 예외는 `StartStage`에서 처리된 것으로 끝나고, `main`은 스테이지 준비가 실패한 줄 모른 채 진행했을 것입니다.

`throw;`는 `catch (...)` 안에서도 쓸 수 있습니다. 무엇이 던져졌는지 몰라도 정리만 하고 그대로 다시 던질 수 있습니다.

**`throw;`와 `throw e;`**

`throw e;`라고 적어도 다시 던지는 것처럼 보이지만 결과가 다릅니다. `throw e;`는 `e`를 복사해서 **새 예외**를 던지고, 그 타입은 `e`를 선언한 타입입니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void RethrowSame()
{
    try
    {
        throw out_of_range("범위 밖");
    }
    catch (const exception&)
    {
        throw;
    }
}

void RethrowCopy()
{
    try
    {
        throw out_of_range("범위 밖");
    }
    catch (const exception& e)
    {
        throw e;
    }
}

int main()
{
    try
    {
        RethrowSame();
    }
    catch (const out_of_range&)
    {
        cout << "throw;   -> out_of_range로 잡힘" << endl;
    }
    catch (const exception&)
    {
        cout << "throw;   -> exception으로 잡힘" << endl;
    }

    try
    {
        RethrowCopy();
    }
    catch (const out_of_range&)
    {
        cout << "throw e; -> out_of_range로 잡힘" << endl;
    }
    catch (const exception&)
    {
        cout << "throw e; -> exception으로 잡힘" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
throw;   -> out_of_range로 잡힘
throw e; -> exception으로 잡힘
```

- `throw;`는 원래의 `out_of_range` 객체를 그대로 다시 던지므로 바깥에서 `out_of_range`로 잡혔습니다.
- `throw e;`의 `e`는 `const exception&`로 선언되어 있습니다. 그래서 `exception` 타입의 새 객체가 만들어지며 `out_of_range` 부분이 잘려 나갔고, 바깥의 `out_of_range` `catch`는 이 예외를 알아보지 못했습니다. 20-6에서 말한 객체 잘림입니다.

잡은 예외를 다시 던질 때는 `throw;`를 씁니다.

**정보를 덧붙여 새 예외 던지기**

낮은 단계의 예외는 문맥을 모릅니다. `stoi`가 던지는 예외는 어느 파일의 몇 번째 줄인지 알지 못합니다. 문맥을 아는 곳에서 잡아, 정보를 덧붙인 새 예외를 던지면 바깥에서 받는 메시지가 쓸모 있어집니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

int ParseHp(const string& text, int line)
{
    try
    {
        return stoi(text);
    }
    catch (const exception& e)
    {
        throw runtime_error(to_string(line) + "번째 줄의 HP를 읽을 수 없습니다: " + text + " (" + e.what() + ")");
    }
}

int main()
{
    try
    {
        cout << ParseHp("120", 1) << endl;
        cout << ParseHp("많음", 2) << endl;
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
120
오류: 2번째 줄의 HP를 읽을 수 없습니다: 많음 (invalid stoi argument)
```

`stoi`의 예외를 잡고, 줄 번호와 원래 문자열, 원래 메시지를 담은 `runtime_error`를 새로 던졌습니다. 이 경우는 같은 예외를 다시 던지는 것이 아니라 다른 예외로 바꾸는 것이므로 `throw` 뒤에 새 객체를 적습니다.

### 20-10 예외와 누수

예외는 함수의 남은 문장을 건너뜁니다. 건너뛴 문장 가운데 `delete`가 있었다면 그 메모리는 해제되지 않습니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Monster
{
public:
    Monster(const string& name)
        : m_name(name)
    {
        cout << m_name << " 생성" << endl;
    }

    ~Monster()
    {
        cout << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

void Risky(bool fail)
{
    if (fail)
    {
        throw runtime_error("전투 데이터가 손상되었습니다");
    }
    cout << "전투 진행" << endl;
}

void RunBattle(bool fail)
{
    Monster* monster = new Monster("Slime");
    Risky(fail);
    delete monster;
}

int main()
{
    cout << "[정상 경로]" << endl;
    try
    {
        RunBattle(false);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    cout << "[예외 경로]" << endl;
    try
    {
        RunBattle(true);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[정상 경로]
Slime 생성
전투 진행
Slime 소멸
[예외 경로]
Slime 생성
오류: 전투 데이터가 손상되었습니다
```

- 정상 경로에서는 `Slime 생성` 뒤에 `Slime 소멸`이 나옵니다. `delete monster;`가 실행되었습니다.
- 예외 경로에서는 `Slime 소멸`이 없습니다. `Risky`가 던진 예외가 `RunBattle`을 빠져나가면서 `delete monster;`를 건너뛰었습니다. `new`로 만든 `Monster`는 힙에 그대로 남았고, 그 주소를 알던 포인터 `monster`는 함수와 함께 사라졌습니다. 메모리 누수입니다.

`RunBattle`의 코드만 보면 `new`와 `delete`가 짝을 이루고 있어 잘못이 없어 보입니다. 누수는 눈에 보이지 않는 경로, 곧 `Risky`가 예외를 던지는 경로에 있습니다.

**`try`와 `catch`로 고치기**

예외가 지나갈 때도 `delete`가 실행되도록 `catch`에서 해제하고 다시 던지면 됩니다. `RunBattle`만 바꿉니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Monster
{
public:
    Monster(const string& name)
        : m_name(name)
    {
        cout << m_name << " 생성" << endl;
    }

    ~Monster()
    {
        cout << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

void Risky(bool fail)
{
    if (fail)
    {
        throw runtime_error("전투 데이터가 손상되었습니다");
    }
    cout << "전투 진행" << endl;
}

void RunBattle(bool fail)
{
    Monster* monster = new Monster("Slime");
    try
    {
        Risky(fail);
    }
    catch (...)
    {
        delete monster;
        throw;
    }
    delete monster;
}

int main()
{
    cout << "[정상 경로]" << endl;
    try
    {
        RunBattle(false);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    cout << "[예외 경로]" << endl;
    try
    {
        RunBattle(true);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[정상 경로]
Slime 생성
전투 진행
Slime 소멸
[예외 경로]
Slime 생성
Slime 소멸
오류: 전투 데이터가 손상되었습니다
```

두 경로 모두 `Slime 소멸`이 나옵니다. 누수는 없어졌지만 이 방법에는 문제가 있습니다.

- `delete monster;`를 두 번 적었습니다. 정상 경로용과 예외 경로용입니다. 한쪽만 고치고 다른 쪽을 잊기 쉽습니다.
- 자원이 하나 늘 때마다 `try`가 한 겹씩 늘어납니다. 몬스터 두 마리만 되어도 다음과 같습니다.

```cpp
void RunBattle()
{
    Monster* a = new Monster("Slime");
    try
    {
        Monster* b = new Monster("Goblin");
        try
        {
            Risky(true);
        }
        catch (...)
        {
            delete b;
            throw;
        }
        delete b;
    }
    catch (...)
    {
        delete a;
        throw;
    }
    delete a;
}
```

- 함수 중간에 `return`을 추가하면 그 앞에도 `delete`를 적어야 합니다.

하려는 일은 `Risky` 호출 한 줄인데 정리 코드가 그것을 뒤덮었습니다. 정리를 사람이 일일이 적는 한 이 문제는 없어지지 않습니다. 정리가 자동으로 실행되게 만드는 방법이 필요합니다.

### 20-11 스택 풀기와 소멸자

지역 객체는 자기가 선언된 블록이 끝날 때 소멸자가 호출됩니다. 블록이 `}`에 도달해서 끝나든, `return`으로 끝나든 마찬가지입니다. 예외로 블록을 빠져나갈 때도 똑같습니다.

생성자와 소멸자에서 이름을 출력하는 클래스로 확인합니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Tracer
{
public:
    Tracer(const string& name)
        : m_name(name)
    {
        cout << "  " << m_name << " 생성" << endl;
    }

    ~Tracer()
    {
        cout << "  " << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

void Inner()
{
    Tracer t("Inner의 객체");
    cout << "  예외를 던집니다" << endl;
    throw runtime_error("문제 발생");
}

void Middle()
{
    Tracer t("Middle의 객체");
    Inner();
    cout << "  Middle 끝" << endl;
}

void Outer()
{
    Tracer a("Outer의 객체 1");
    Tracer b("Outer의 객체 2");
    Middle();
    cout << "  Outer 끝" << endl;
}

int main()
{
    cout << "try 시작" << endl;
    try
    {
        Outer();
    }
    catch (const exception& e)
    {
        cout << "catch: " << e.what() << endl;
    }
    cout << "프로그램 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
try 시작
  Outer의 객체 1 생성
  Outer의 객체 2 생성
  Middle의 객체 생성
  Inner의 객체 생성
  예외를 던집니다
  Inner의 객체 소멸
  Middle의 객체 소멸
  Outer의 객체 2 소멸
  Outer의 객체 1 소멸
catch: 문제 발생
프로그램 끝
```

- `Middle 끝`과 `Outer 끝`은 출력되지 않았습니다. 예외가 지나간 함수의 남은 문장은 건너뜁니다.
- 그런데 `소멸` 네 줄은 모두 출력되었습니다. 예외가 함수를 빠져나갈 때마다 그 함수의 지역 객체들의 소멸자가 호출되었습니다.
- 소멸 순서는 생성의 반대입니다. 가장 안쪽 `Inner의 객체`부터, 마지막에 `Outer의 객체 1`입니다. 같은 함수 안에서도 나중에 만든 `객체 2`가 먼저 소멸합니다.
- 소멸자가 모두 끝난 다음에야 `catch` 블록이 실행되었습니다.

예외가 `catch`를 찾아 올라가는 동안, 지나가는 함수의 지역 객체를 만든 순서의 반대로 소멸시키는 이 과정을 **스택 풀기**라고 합니다. 지역 변수가 놓이는 메모리 영역인 스택에 쌓인 것을 위에서부터 하나씩 걷어 낸다는 뜻입니다.

```text
throw 직전에 살아 있는 지역 객체          스택 풀기 순서

┌──────────────────────────┐
│ Inner   : t              │  ① t 소멸      ─┐
├──────────────────────────┤                 │
│ Middle  : t              │  ② t 소멸       │ 예외가 올라가는 방향
├──────────────────────────┤                 │
│ Outer   : a, b           │  ③ b 소멸       │
│                          │  ④ a 소멸       ▼
├──────────────────────────┤
│ main    : try ... catch  │  ⑤ catch 블록 실행
└──────────────────────────┘
```

**스택 풀기가 정리해 주지 않는 것**

스택 풀기가 소멸시키는 것은 이미 생성이 끝난 **지역 객체**입니다. `new`로 힙에 만든 객체는 지역 객체가 아니므로 대상이 아닙니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Tracer
{
public:
    Tracer(const string& name)
        : m_name(name)
    {
        cout << "  " << m_name << " 생성" << endl;
    }

    ~Tracer()
    {
        cout << "  " << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

void Risky()
{
    throw runtime_error("문제 발생");
}

void Work()
{
    Tracer local("지역 객체");
    Tracer* heap = new Tracer("new로 만든 객체");
    Risky();
    Tracer later("예외 뒤에 만들 객체");
    delete heap;
}

int main()
{
    try
    {
        Work();
    }
    catch (const exception& e)
    {
        cout << "catch: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
  지역 객체 생성
  new로 만든 객체 생성
  지역 객체 소멸
catch: 문제 발생
```

| 객체 | 소멸자 호출 | 이유 |
|---|---|---|
| `local` | 호출됨 | 생성이 끝난 지역 객체 |
| `heap`이 가리키는 객체 | 호출되지 않음 | 힙에 있는 객체. 지역 변수는 포인터 `heap`뿐이고, 포인터가 사라질 때는 아무 일도 일어나지 않음 |
| `later` | 생성된 적 없음 | 예외가 난 뒤의 선언이라 실행되지 않음 |

여기서 중요한 사실 하나를 얻습니다. **지역 객체의 소멸자에 적은 코드는 함수를 어떤 경로로 빠져나가든 반드시 실행됩니다.** 정리 코드를 소멸자에 넣어 두면 20-10처럼 경로마다 정리를 적을 필요가 없습니다.

### 20-12 RAII

**RAII**는 자원을 객체의 수명에 묶어 관리하는 방법입니다. Resource Acquisition Is Initialization의 머리글자이고, 우리말로는 "자원 획득은 초기화"입니다.

| 이름 조각 | 뜻 |
|---|---|
| Resource | 자원. 얻었으면 반드시 돌려줘야 하는 것. 힙 메모리, 열린 파일 등 |
| Acquisition | 획득. 자원을 얻는 일. `new`, 파일 열기 |
| Is Initialization | 초기화다. 자원을 얻는 일을 객체의 생성자에서 한다 |

이름은 획득 쪽만 말하지만 핵심은 반대쪽에 있습니다. RAII는 세 가지 약속으로 이루어집니다.

1. 자원은 객체의 **생성자**에서 얻는다.
2. 자원은 그 객체의 **소멸자**에서 돌려준다.
3. 그 객체를 **지역 객체**로, 또는 다른 객체의 멤버로 둔다.

이렇게 하면 20-11에서 확인한 규칙에 따라, 블록이 끝나든 `return`하든 예외가 지나가든 소멸자가 호출되어 자원이 반납됩니다. 정리 코드를 적는 곳은 소멸자 한 군데뿐입니다.

Chapter 10의 `unique_ptr`가 바로 RAII 클래스입니다. `unique_ptr`의 소멸자는 자기가 가진 포인터를 `delete`합니다. 20-10의 `RunBattle`을 `unique_ptr`로 바꿉니다.

```cpp
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
using namespace std;

class Monster
{
public:
    Monster(const string& name)
        : m_name(name)
    {
        cout << m_name << " 생성" << endl;
    }

    ~Monster()
    {
        cout << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

void Risky(bool fail)
{
    if (fail)
    {
        throw runtime_error("전투 데이터가 손상되었습니다");
    }
    cout << "전투 진행" << endl;
}

void RunBattle(bool fail)
{
    unique_ptr<Monster> slime = make_unique<Monster>("Slime");
    unique_ptr<Monster> goblin = make_unique<Monster>("Goblin");
    Risky(fail);
}

int main()
{
    cout << "[정상 경로]" << endl;
    try
    {
        RunBattle(false);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    cout << "[예외 경로]" << endl;
    try
    {
        RunBattle(true);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[정상 경로]
Slime 생성
Goblin 생성
전투 진행
Goblin 소멸
Slime 소멸
[예외 경로]
Slime 생성
Goblin 생성
Goblin 소멸
Slime 소멸
오류: 전투 데이터가 손상되었습니다
```

- `RunBattle`에는 `try`도 `delete`도 없습니다. 몬스터가 두 마리인데도 코드는 세 줄입니다.
- 두 경로 모두 `Goblin 소멸`, `Slime 소멸`이 나옵니다. `slime`과 `goblin`은 지역 객체이므로 함수를 어떻게 빠져나가든 소멸자가 호출되고, 소멸자가 `Monster`를 `delete`합니다.
- 20-10의 두 겹 `try`와 비교하면 차이가 분명합니다. 정리를 잊을 수 있는 자리가 아예 없습니다.

**표준 라이브러리의 RAII 클래스**

지금까지 쓴 표준 라이브러리 클래스는 대부분 RAII로 만들어져 있습니다.

| 클래스 | 생성자에서 얻는 것 | 소멸자에서 하는 일 |
|---|---|---|
| `unique_ptr`, `shared_ptr` | `new`로 만든 객체 | `delete` |
| `vector`, `string`, `map` 등 컨테이너 | 원소를 담을 힙 메모리 | 원소를 소멸시키고 메모리 해제 |
| `ifstream`, `ofstream` | 열린 파일 | 버퍼에 남은 내용을 쓰고 파일을 닫음 |

`vector`나 `string`을 쓰면서 메모리를 해제한 적이 없고, Chapter 12에서 `close()`를 부르지 않아도 파일이 닫혔던 이유가 이것입니다. 예외가 나는 경로에서도 똑같이 동작합니다.

```cpp
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

void WriteLog(bool fail)
{
    ofstream fout("battle.log");
    fout << "전투 시작\n";
    if (fail)
    {
        throw runtime_error("전투 중 오류");
    }
    fout << "전투 끝\n";
}

int main()
{
    try
    {
        WriteLog(true);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    ifstream fin("battle.log");
    string line;
    while (getline(fin, line))
    {
        cout << "파일 내용: " << line << endl;
    }
    return 0;
}
```

**실행 결과**

```text
오류: 전투 중 오류
파일 내용: 전투 시작
```

- `WriteLog`는 `close()`를 부르지 않았고, 예외 때문에 함수 끝까지 가지도 못했습니다.
- 그런데도 `main`에서 파일을 다시 열어 읽으면 `전투 시작`이 들어 있습니다. 예외가 `WriteLog`를 빠져나갈 때 `fout`의 소멸자가 버퍼에 있던 내용을 파일에 쓰고 파일을 닫았기 때문입니다.

C에서는 `fopen`과 `fclose`, `malloc`과 `free`의 짝을 사람이 맞췄습니다. C++에서는 자원을 RAII 객체에 맡기고 짝 맞추기를 소멸자에게 넘깁니다.

| 자원 | 직접 관리 | RAII 객체 |
|---|---|---|
| 객체 하나 | `new` / `delete` | `unique_ptr`, `make_unique` |
| 배열 | `new[]` / `delete[]` | `vector` |
| 문자열 | `char` 배열, `strcpy` | `string` |
| 파일 | `fopen` / `fclose` | `ifstream`, `ofstream` |


### 20-13 RAII 클래스 만들기

RAII는 메모리와 파일에만 쓰는 것이 아닙니다. "시작했으면 반드시 끝내야 하는 일"은 모두 같은 모양으로 만들 수 있습니다. 시작하는 일을 생성자에, 끝내는 일을 소멸자에 넣은 클래스를 만들면 됩니다.

**`BattleLogSection`: 머리말과 꼬리말**

전투 로그의 시작과 끝에 구분선을 출력하는 클래스입니다. 생성자가 머리말을, 소멸자가 꼬리말을 출력합니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class BattleLogSection
{
public:
    BattleLogSection(const string& title)
        : m_title(title)
    {
        cout << "===== " << m_title << " 시작 =====" << endl;
    }

    ~BattleLogSection()
    {
        cout << "===== " << m_title << " 끝 =====" << endl;
    }

private:
    string m_title;
};

void Fight(const string& monster, int monsterHp)
{
    BattleLogSection section(monster + " 전투");

    if (monsterHp <= 0)
    {
        throw invalid_argument(monster + "의 HP가 0 이하입니다");
    }
    cout << "Arin의 공격! " << monster << "에게 15 피해" << endl;
    cout << monster << " 남은 HP " << monsterHp - 15 << endl;
}

int main()
{
    try
    {
        Fight("Slime", 30);
        Fight("Goblin", 0);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
===== Slime 전투 시작 =====
Arin의 공격! Slime에게 15 피해
Slime 남은 HP 15
===== Slime 전투 끝 =====
===== Goblin 전투 시작 =====
===== Goblin 전투 끝 =====
오류: Goblin의 HP가 0 이하입니다
```

- `Fight` 안에서 한 일은 `BattleLogSection section(...);` 한 줄을 선언한 것뿐입니다. 꼬리말을 출력하는 코드는 `Fight` 어디에도 없습니다.
- `Slime` 전투는 정상적으로 끝났고 함수가 끝날 때 꼬리말이 나왔습니다.
- `Goblin` 전투는 예외로 중단되었지만 꼬리말이 나왔습니다. 스택 풀기가 `section`의 소멸자를 호출했기 때문입니다. 꼬리말이 나온 다음에 `main`의 `catch`가 실행되었습니다.

`section`이라는 변수는 선언만 하고 한 번도 쓰지 않습니다. RAII 객체는 존재하는 것 자체가 일입니다. 이런 객체를 **가드**라고도 부릅니다.

**`SaveGuard`: 끝까지 성공했을 때만 저장하기**

게임을 저장하다가 중간에 오류가 나면 `save.txt`가 반만 쓰인 채로 남습니다. 그러면 새 저장도 실패하고, 멀쩡하던 이전 저장까지 잃습니다. 이를 막는 흔한 방법은 임시 파일에 먼저 쓰는 것입니다.

1. `save.txt.tmp`라는 임시 파일을 만들어 거기에 쓴다.
2. 끝까지 문제없이 썼으면 임시 파일의 이름을 `save.txt`로 바꾼다. 이전 저장이 새 저장으로 교체된다.
3. 중간에 실패했으면 임시 파일을 지운다. `save.txt`는 건드리지 않았으므로 이전 저장이 그대로 남는다.

3번은 "어떤 경로로 빠져나가든 반드시 해야 하는 정리"이므로 소멸자에 넣습니다. 2번은 성공했을 때만 해야 하므로 멤버 함수 `Commit()`으로 만들어 호출하는 쪽이 직접 부르게 합니다. 파일 이름을 바꾸는 함수는 `<filesystem>`의 `filesystem::rename(원래 이름, 새 이름)`입니다. 새 이름의 파일이 이미 있으면 그 파일을 대체합니다.

```cpp
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class SaveGuard
{
public:
    SaveGuard(const string& path)
        : m_path(path),
          m_tempPath(path + ".tmp"),
          m_out(m_tempPath)
    {
        if (!m_out)
        {
            throw runtime_error(m_tempPath + " 파일을 만들 수 없습니다");
        }
    }

    ~SaveGuard()
    {
        if (!m_committed)
        {
            m_out.close();
            filesystem::remove(m_tempPath);
        }
    }

    ofstream& Out()
    {
        return m_out;
    }

    void Commit()
    {
        m_out.close();
        filesystem::rename(m_tempPath, m_path);
        m_committed = true;
    }

private:
    string m_path;
    string m_tempPath;
    ofstream m_out;
    bool m_committed = false;
};

void SaveGame(const string& name, int hp, int gold)
{
    SaveGuard guard("save.txt");

    guard.Out() << name << "\n";
    if (hp <= 0)
    {
        throw runtime_error("HP가 0 이하인 상태는 저장할 수 없습니다");
    }
    guard.Out() << hp << "\n";
    guard.Out() << gold << "\n";

    guard.Commit();
}

void PrintSave()
{
    ifstream fin("save.txt");
    string name;
    int hp = 0;
    int gold = 0;
    fin >> name >> hp >> gold;
    cout << "save.txt: " << name << " HP " << hp << " 골드 " << gold << endl;
    cout << "임시 파일이 남아 있는가: " << boolalpha << filesystem::exists("save.txt.tmp") << endl;
}

int main()
{
    cout << "[첫 번째 저장]" << endl;
    SaveGame("Arin", 120, 500);
    PrintSave();

    cout << "[두 번째 저장]" << endl;
    try
    {
        SaveGame("Arin", 0, 900);
    }
    catch (const exception& e)
    {
        cout << "저장 실패: " << e.what() << endl;
    }
    PrintSave();
    return 0;
}
```

**실행 결과**

```text
[첫 번째 저장]
save.txt: Arin HP 120 골드 500
임시 파일이 남아 있는가: false
[두 번째 저장]
저장 실패: HP가 0 이하인 상태는 저장할 수 없습니다
save.txt: Arin HP 120 골드 500
임시 파일이 남아 있는가: false
```

- 첫 번째 저장은 `Commit()`까지 도달했습니다. 임시 파일이 `save.txt`로 이름이 바뀌었고, 소멸자는 `m_committed`가 `true`이므로 아무것도 하지 않았습니다.
- 두 번째 저장은 이름 한 줄을 쓴 뒤 예외가 났습니다. `Commit()`은 불리지 않았고, 스택 풀기가 호출한 소멸자가 임시 파일을 지웠습니다.
- 두 번째 저장이 실패한 뒤에도 `save.txt`에는 첫 번째 저장의 내용이 온전히 남아 있습니다. 반만 쓰인 파일은 어디에도 없습니다.

클래스의 각 부분이 맡은 일은 다음과 같습니다.

| 부분 | 하는 일 | RAII에서의 역할 |
|---|---|---|
| 생성자 | 임시 파일을 연다. 못 열면 예외 | 자원 획득 |
| `Out()` | 쓰기용 스트림을 빌려준다 | 자원 사용 |
| `Commit()` | 파일을 닫고 이름을 바꾼다 | 성공 확정 |
| 소멸자 | 확정되지 않았으면 임시 파일을 지운다 | 자원 반납, 되돌리기 |

멤버 변수는 선언한 순서대로 초기화되므로 `m_tempPath`를 `m_out`보다 먼저 선언했습니다. `m_out(m_tempPath)`가 실행될 때 `m_tempPath`에 이미 값이 들어 있어야 하기 때문입니다.

"성공을 확정하지 않으면 소멸자가 되돌린다"는 이 모양은 파일 말고도 쓸 곳이 많습니다. 골드를 먼저 깎고 아이템을 지급하는 거래에서, 지급이 실패하면 골드를 되돌리는 가드도 같은 구조입니다.

### 20-14 생성자와 예외

생성자에는 반환값이 없습니다. 그래서 생성자가 "이 인자로는 객체를 만들 수 없다"는 것을 알릴 방법은 예외뿐입니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp)
        : m_name(name),
          m_hp(hp)
    {
        if (name.empty())
        {
            throw invalid_argument("이름이 비어 있습니다");
        }
        if (hp <= 0)
        {
            throw invalid_argument("HP는 1 이상이어야 합니다: " + to_string(hp));
        }
        cout << m_name << " 생성" << endl;
    }

    ~Player()
    {
        cout << m_name << " 소멸" << endl;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }

private:
    string m_name;
    int m_hp;
};

int main()
{
    try
    {
        Player arin("Arin", 120);
        arin.PrintStatus();

        Player nobody("", -5);
        nobody.PrintStatus();
    }
    catch (const invalid_argument& e)
    {
        cout << "플레이어를 만들 수 없습니다: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Arin 생성
Arin HP 120
Arin 소멸
플레이어를 만들 수 없습니다: 이름이 비어 있습니다
```

- `arin`은 정상적으로 만들어졌습니다.
- `Player nobody("", -5);`는 생성자 안에서 예외가 던져졌습니다. 생성자가 끝까지 실행되지 못했으므로 `nobody`라는 객체는 **만들어진 적이 없습니다**. 그 아래의 `nobody.PrintStatus();`는 실행되지 않습니다.
- `소멸`은 `Arin` 한 줄뿐입니다. 만들어지지 않은 객체의 소멸자는 호출되지 않습니다. `Arin 소멸`은 예외가 `try` 블록을 빠져나갈 때 스택 풀기로 호출된 것입니다.

생성자에서 예외를 던지면 "이름이 비어 있고 HP가 -5인 플레이어" 같은 잘못된 객체가 프로그램 안에 존재할 수 없게 됩니다. 객체가 있다면 그 객체는 생성자의 검사를 통과한 것입니다. 멤버 함수마다 값이 올바른지 다시 확인할 필요가 없습니다.

**생성자가 실패하면 멤버는 어떻게 되는가**

생성자 본문이 실행되기 전에 멤버 변수들이 먼저 만들어집니다. 생성자 본문에서 예외가 나면 그 객체의 소멸자는 호출되지 않지만, **이미 만들어진 멤버들의 소멸자는 호출됩니다.** 이 차이가 결과를 가릅니다.

```cpp
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
using namespace std;

class Weapon
{
public:
    Weapon(const string& name)
        : m_name(name)
    {
        cout << "  " << m_name << " 생성" << endl;
    }

    ~Weapon()
    {
        cout << "  " << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

class RawKnight
{
public:
    RawKnight()
        : m_weapon(new Weapon("RawKnight의 검"))
    {
        throw runtime_error("RawKnight 생성 실패");
    }

    ~RawKnight()
    {
        delete m_weapon;
    }

private:
    Weapon* m_weapon;
};

class SafeKnight
{
public:
    SafeKnight()
        : m_weapon(make_unique<Weapon>("SafeKnight의 검"))
    {
        throw runtime_error("SafeKnight 생성 실패");
    }

private:
    unique_ptr<Weapon> m_weapon;
};

int main()
{
    cout << "[포인터 멤버]" << endl;
    try
    {
        RawKnight knight;
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    cout << "[unique_ptr 멤버]" << endl;
    try
    {
        SafeKnight knight;
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[포인터 멤버]
  RawKnight의 검 생성
오류: RawKnight 생성 실패
[unique_ptr 멤버]
  SafeKnight의 검 생성
  SafeKnight의 검 소멸
오류: SafeKnight 생성 실패
```

- `RawKnight`는 소멸자에 `delete m_weapon;`을 적어 두었지만, 생성자가 실패했으므로 소멸자가 호출되지 않았습니다. `m_weapon`은 그냥 포인터라서 사라질 때 아무 일도 하지 않습니다. 검은 누수되었습니다.
- `SafeKnight`의 `m_weapon`은 `unique_ptr`입니다. 생성자 본문에서 예외가 나자 이미 만들어진 멤버 `m_weapon`의 소멸자가 호출되었고, 검이 해제되었습니다. `SafeKnight`에는 소멸자를 적지도 않았습니다.

클래스가 자원을 가져야 할 때는 포인터 멤버 대신 `unique_ptr`, `vector`, `string`, `ofstream` 같은 RAII 멤버로 가집니다. 20-13의 `SaveGuard`가 `ofstream`을 멤버로 둔 것도 같은 이유입니다.

### 20-15 `noexcept`와 소멸자

소멸자는 스택 풀기 도중에 호출됩니다. 예외 하나가 이미 올라가고 있는데 소멸자가 또 예외를 던지면, 처리해야 할 예외가 동시에 둘이 됩니다. C++은 이 상황을 수습하지 않고 프로그램을 즉시 종료합니다. 그래서 **소멸자 밖으로 예외가 나가면 안 됩니다.**

이 규칙은 스택 풀기 중이 아니어도 적용됩니다. 소멸자에서 예외를 던져 봅니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

class BadGuard
{
public:
    ~BadGuard()
    {
        throw runtime_error("소멸자에서 던진 예외");
    }
};

int main()
{
    try
    {
        BadGuard guard;
        cout << "블록의 끝" << endl;
    }
    catch (const exception& e)
    {
        cout << "catch: " << e.what() << endl;
    }
    cout << "프로그램 끝" << endl;
    return 0;
}
```

**경고 메시지**

```text
main.cpp(10): warning C4297: 'BadGuard::~BadGuard': 함수는 예외를 Throw하지 않도록 지정되었으나 예외를 Throw했습니다.
```

**실행 결과**

```text
블록의 끝
```

- 컴파일러가 먼저 경고합니다. 소멸자는 예외를 던지지 않는 함수로 간주되는데 `throw`가 들어 있다는 뜻입니다.
- 실행하면 `블록의 끝`까지만 나옵니다. `try` 블록이 끝나며 `guard`의 소멸자가 예외를 던졌고, 바로 아래에 맞는 `catch`가 있는데도 잡히지 않았습니다. 20-7의 잡지 않은 예외와 똑같이 프로그램이 강제 종료되었습니다.

**`noexcept`**

함수 선언 뒤에 **`noexcept`**를 붙이면 "이 함수는 예외를 밖으로 내보내지 않는다"는 약속이 됩니다. 약속을 어기고 예외가 `noexcept` 함수 밖으로 나가려 하면, 예외는 올라가지 못하고 프로그램이 즉시 종료됩니다. 소멸자는 따로 적지 않아도 자동으로 `noexcept`입니다. 위 프로그램이 종료된 이유입니다.

절대로 실패할 일이 없는 함수에는 `noexcept`를 직접 붙일 수 있습니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp)
        : m_name(name),
          m_hp(hp)
    {
    }

    int GetHp() const noexcept
    {
        return m_hp;
    }

    bool IsAlive() const noexcept
    {
        return m_hp > 0;
    }

    void TakeDamage(int amount)
    {
        if (amount < 0)
        {
            throw invalid_argument("피해량은 음수일 수 없습니다");
        }
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

private:
    string m_name;
    int m_hp;
};

int main()
{
    Player arin("Arin", 120);

    try
    {
        arin.TakeDamage(50);
        cout << "HP " << arin.GetHp() << ", 생존 " << boolalpha << arin.IsAlive() << endl;
        arin.TakeDamage(-10);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
HP 70, 생존 true
오류: 피해량은 음수일 수 없습니다
```

- `GetHp`와 `IsAlive`는 멤버 변수를 읽기만 하므로 실패할 수 없습니다. `const` 뒤에 `noexcept`를 붙였습니다.
- `TakeDamage`는 예외를 던질 수 있으므로 `noexcept`를 붙이지 않습니다.

| 함수 | `noexcept` |
|---|---|
| 소멸자 | 자동으로 붙음. 적지 않아도 됨 |
| 값을 읽기만 하는 getter | 붙여도 됨 |
| `throw`가 있거나, 예외를 던질 수 있는 함수를 부르는 함수 | 붙이지 않음 |
| `new`, `string`·`vector` 연산처럼 메모리를 할당하는 함수 | 붙이지 않음. 할당은 `bad_alloc`을 던질 수 있음 |

`noexcept`는 읽는 사람에게 "이 호출은 `try`로 감쌀 필요가 없다"고 알려 주고, 컴파일러와 표준 라이브러리가 더 빠른 방법을 고르는 근거가 됩니다. `vector`가 이 약속을 실제로 이용하는 모습은 Chapter 22의 이동 연산에서 다룹니다. 확신이 없으면 붙이지 않습니다. 붙이지 않은 함수는 손해가 없지만, 잘못 붙인 함수는 프로그램을 종료시킵니다.

**소멸자 안에서 예외가 날 수 있는 일을 해야 할 때**

소멸자에서 부르는 함수가 예외를 던질 수 있다면, 그 예외를 소멸자 안에서 잡아 밖으로 나가지 못하게 합니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

void SendLogToServer()
{
    throw runtime_error("서버 연결 끊김");
}

class LogSession
{
public:
    ~LogSession()
    {
        try
        {
            SendLogToServer();
        }
        catch (const exception& e)
        {
            cerr << "[소멸자] 로그 전송 실패: " << e.what() << endl;
        }
    }
};

int main()
{
    try
    {
        LogSession session;
        cout << "블록의 끝" << endl;
    }
    catch (const exception& e)
    {
        cout << "catch: " << e.what() << endl;
    }
    cout << "프로그램 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
블록의 끝
[소멸자] 로그 전송 실패: 서버 연결 끊김
프로그램 끝
```

예외가 소멸자 안에서 처리되었으므로 프로그램은 끝까지 실행됩니다. 소멸자에서는 실패를 기록하는 것까지만 하고 넘어갑니다.

20-13의 `SaveGuard` 소멸자도 같은 문제를 가지고 있습니다. `filesystem::remove`는 파일을 지울 권한이 없는 등의 이유로 실패하면 예외를 던집니다. 소멸자를 다음과 같이 고칩니다.

```cpp
~SaveGuard()
{
    if (!m_committed)
    {
        m_out.close();
        try
        {
            filesystem::remove(m_tempPath);
        }
        catch (const exception& e)
        {
            cerr << "임시 파일을 지우지 못했습니다: " << e.what() << endl;
        }
    }
}
```

### 20-16 예외를 쓸 때와 쓰지 않을 때

예외가 생겼다고 해서 모든 실패를 예외로 바꾸는 것은 아닙니다. 반환값이 더 잘 맞는 실패도 많습니다. 기준은 "이 실패가 **예상되는 평범한 결과**인가, 아니면 **계속 진행할 수 없는 오류**인가"입니다.

| 상황 | 성격 | 알리는 방법 |
|---|---|---|
| 목록에서 찾는 이름이 없음 | 흔히 일어나는 결과 | 반환값. `nullptr`, `end()` 반복자, `string::npos` |
| 사용자가 구매를 취소함 | 정상적인 선택 | 반환값. `bool` |
| 공격이 빗나감, 도망에 실패함 | 게임 규칙의 일부 | 반환값. `bool`이나 `enum class` |
| 세이브 파일의 형식이 깨짐 | 계속 진행할 수 없음 | 예외 |
| 함수에 불가능한 인자가 들어옴 | 호출한 코드의 버그 | 예외 |
| 생성자가 객체를 만들 수 없음 | 반환값이 없음 | 예외 |
| 메모리 할당 실패 | 드물고 심각함 | 예외. `new`가 던짐 |

두 방법을 한 프로그램에서 나눠 쓰는 예입니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

// 찾지 못하는 것은 흔한 결과이므로 nullptr로 알린다.
Monster* FindMonster(vector<Monster>& monsters, const string& name)
{
    for (Monster& m : monsters)
    {
        if (m.name == name)
        {
            return &m;
        }
    }
    return nullptr;
}

// 층 번호가 범위를 벗어나는 것은 호출한 코드의 버그이므로 예외로 알린다.
vector<Monster> LoadFloor(int floor)
{
    if (floor < 1 || floor > 3)
    {
        throw out_of_range("없는 층입니다: " + to_string(floor));
    }
    if (floor == 1)
    {
        return { { "Slime", 30 }, { "Goblin", 45 } };
    }
    return { { "Orc", 80 } };
}

int main()
{
    try
    {
        vector<Monster> monsters = LoadFloor(1);

        Monster* target = FindMonster(monsters, "Goblin");
        if (target != nullptr)
        {
            cout << target->name << " 발견, HP " << target->hp << endl;
        }

        target = FindMonster(monsters, "Dragon");
        if (target == nullptr)
        {
            cout << "Dragon은 이 층에 없습니다." << endl;
        }

        monsters = LoadFloor(7);
        cout << "7층 진입" << endl;
    }
    catch (const exception& e)
    {
        cerr << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Goblin 발견, HP 45
Dragon은 이 층에 없습니다.
오류: 없는 층입니다: 7
```

- `Dragon`을 찾지 못한 것은 오류가 아닙니다. 호출한 쪽이 바로 그 자리에서 `if`로 확인하고 다음 행동을 정합니다. 이런 결과를 예외로 던지면 평범한 분기마다 `try`와 `catch`를 써야 해서 코드가 오히려 읽기 어려워집니다.
- 7층은 존재하지 않습니다. 이 인자가 들어왔다는 것은 호출한 코드 어딘가가 잘못되었다는 뜻이고, `LoadFloor`가 돌려줄 만한 정상적인 값이 없습니다.

예외를 쓸 때 지킬 것을 정리합니다.

| 원칙 | 설명 |
|---|---|
| 던지는 곳 | 오류를 발견했지만 어떻게 할지 정할 수 없는 곳 |
| 잡는 곳 | 무엇을 할지 아는 곳. 다시 묻기, 기본값 쓰기, 타이틀로 돌아가기를 정할 수 있는 곳 |
| 잡지 않는 곳 | 할 수 있는 일이 없는 중간 함수. 그냥 지나가게 둔다 |
| 흐름 제어에 쓰지 않기 | 반복문을 빠져나가거나 정상 결과를 전달하는 용도로 `throw`를 쓰지 않는다 |
| 자원은 RAII로 | `try`와 `catch`는 오류에 대응할 때만 쓰고, 정리는 소멸자에 맡긴다 |

잘 짜인 프로그램에서는 `throw`가 여러 곳에 있고, `try`와 `catch`는 몇 군데에만 있습니다. 정리를 소멸자가 맡으면 `catch`는 정말로 오류에 대응하는 곳에만 남습니다.

값이 없을 수 있다는 것을 반환형으로 나타내는 `optional`은 Chapter 23에서 다룹니다. 코드의 가정이 맞는지 개발 중에 확인하는 `assert`는 Chapter 26에서 다룹니다.

### 20-17 종합: 세이브 파일 로더

세이브 파일을 읽고 쓰는 프로그램입니다. 세이브 파일은 세 줄짜리 텍스트 파일입니다.

```text
이름
HP
골드
```

프로그램이 하는 일은 다음과 같습니다.

- `LoadPlayer`는 파일을 읽어 `Player`를 돌려줍니다. 파일이 없거나, 항목이 모자라거나, 숫자 자리에 숫자가 아닌 값이 있거나, 값이 허용 범위를 벗어나면 `SaveFileError`를 던집니다. 숫자가 `int`에 담을 수 없을 만큼 커서 `stoi`가 던지는 예외는 잡아서 줄 번호가 담긴 `SaveFileError`로 바꿉니다.
- `SavePlayer`는 `SaveGuard`로 임시 파일에 쓴 뒤 확정합니다.
- 메뉴는 불러오기 실패를 잡아 원인을 알리고 새 게임으로 시작합니다. `main`의 가장 바깥에는 마지막 `catch`가 있습니다.

실행 폴더에 다음 네 파일을 미리 만들어 두었습니다. `none.txt`라는 파일은 없습니다.

`save.txt`

```text
Bora
90
700
```

`broken.txt`

```text
Bora
90
7oo
```

`short.txt`

```text
Bora
90
```

`range.txt`

```text
Bora
9999
700
```

```cpp
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class SaveFileError : public runtime_error
{
public:
    SaveFileError(const string& fileName, const string& message)
        : runtime_error(fileName + ": " + message)
    {
    }

    SaveFileError(const string& fileName, int line, const string& message)
        : runtime_error(fileName + " " + to_string(line) + "번째 줄: " + message),
          m_line(line)
    {
    }

    int GetLine() const noexcept
    {
        return m_line;
    }

private:
    int m_line = 0;
};

class SaveGuard
{
public:
    SaveGuard(const string& path)
        : m_path(path),
          m_tempPath(path + ".tmp"),
          m_out(m_tempPath)
    {
        if (!m_out)
        {
            throw SaveFileError(m_tempPath, "파일을 만들 수 없습니다");
        }
    }

    ~SaveGuard()
    {
        if (!m_committed)
        {
            m_out.close();
            try
            {
                filesystem::remove(m_tempPath);
            }
            catch (const exception& e)
            {
                cerr << "임시 파일을 지우지 못했습니다: " << e.what() << endl;
            }
        }
    }

    ofstream& Out()
    {
        return m_out;
    }

    void Commit()
    {
        m_out.close();
        filesystem::rename(m_tempPath, m_path);
        m_committed = true;
    }

private:
    string m_path;
    string m_tempPath;
    ofstream m_out;
    bool m_committed = false;
};

struct Player
{
    string name;
    int hp = 0;
    int gold = 0;
};

Player NewGame()
{
    Player player;
    player.name = "Arin";
    player.hp = 120;
    player.gold = 0;
    return player;
}

string ReadField(ifstream& fin, const string& path, int line, const string& field)
{
    string text;
    if (!getline(fin, text) || text.empty())
    {
        throw SaveFileError(path, line, field + " 항목이 없습니다");
    }
    return text;
}

int ReadNumber(ifstream& fin, const string& path, int line, const string& field, int low, int high)
{
    string text = ReadField(fin, path, line, field);
    for (char c : text)
    {
        if (c < '0' || c > '9')
        {
            throw SaveFileError(path, line, field + " 값이 숫자가 아닙니다: " + text);
        }
    }

    int value = 0;
    try
    {
        value = stoi(text);
    }
    catch (const out_of_range&)
    {
        throw SaveFileError(path, line, field + " 값이 너무 큽니다: " + text);
    }
    if (value < low || value > high)
    {
        throw SaveFileError(path, line, field + " 값이 범위를 벗어났습니다: " + text);
    }
    return value;
}

Player LoadPlayer(const string& path)
{
    ifstream fin(path);
    if (!fin)
    {
        throw SaveFileError(path, "파일을 열 수 없습니다");
    }

    Player player;
    player.name = ReadField(fin, path, 1, "이름");
    player.hp = ReadNumber(fin, path, 2, "HP", 1, 999);
    player.gold = ReadNumber(fin, path, 3, "골드", 0, 999999);
    return player;
}

void SavePlayer(const Player& player, const string& path)
{
    SaveGuard guard(path);
    guard.Out() << player.name << "\n" << player.hp << "\n" << player.gold << "\n";
    guard.Commit();
}

string ReadLine()
{
    cout << "> ";
    string line;
    getline(cin, line);
    return line;
}

int main()
{
    Player player = NewGame();

    try
    {
        while (true)
        {
            cout << "[" << player.name << " HP " << player.hp << " 골드 " << player.gold << "]" << endl;
            cout << "1. 불러오기  2. 저장  3. 종료" << endl;
            string choice = ReadLine();

            if (choice == "1")
            {
                cout << "불러올 파일 이름을 입력하세요." << endl;
                string path = ReadLine();
                try
                {
                    player = LoadPlayer(path);
                    cout << "불러왔습니다." << endl;
                }
                catch (const SaveFileError& e)
                {
                    cerr << "불러오기 실패: " << e.what() << endl;
                    if (e.GetLine() > 0)
                    {
                        cerr << path << "의 " << e.GetLine() << "번째 줄을 확인하세요." << endl;
                    }
                    cout << "새 게임으로 시작합니다." << endl;
                    player = NewGame();
                }
            }
            else if (choice == "2")
            {
                SavePlayer(player, "save.txt");
                cout << "save.txt에 저장했습니다." << endl;
            }
            else if (choice == "3")
            {
                break;
            }
            else
            {
                cout << "1부터 3까지의 번호를 입력하세요." << endl;
            }
        }
    }
    catch (const exception& e)
    {
        cerr << "오류로 종료합니다: " << e.what() << endl;
        return 1;
    }

    cout << "게임을 종료합니다." << endl;
    return 0;
}
```

`1`과 `none.txt`, `1`과 `broken.txt`, `1`과 `short.txt`, `1`과 `range.txt`, `1`과 `save.txt`, `2`, `4`, `3`을 차례로 입력한 결과입니다.

**실행 결과**

```text
[Arin HP 120 골드 0]
1. 불러오기  2. 저장  3. 종료
> 1
불러올 파일 이름을 입력하세요.
> none.txt
불러오기 실패: none.txt: 파일을 열 수 없습니다
새 게임으로 시작합니다.
[Arin HP 120 골드 0]
1. 불러오기  2. 저장  3. 종료
> 1
불러올 파일 이름을 입력하세요.
> broken.txt
불러오기 실패: broken.txt 3번째 줄: 골드 값이 숫자가 아닙니다: 7oo
broken.txt의 3번째 줄을 확인하세요.
새 게임으로 시작합니다.
[Arin HP 120 골드 0]
1. 불러오기  2. 저장  3. 종료
> 1
불러올 파일 이름을 입력하세요.
> short.txt
불러오기 실패: short.txt 3번째 줄: 골드 항목이 없습니다
short.txt의 3번째 줄을 확인하세요.
새 게임으로 시작합니다.
[Arin HP 120 골드 0]
1. 불러오기  2. 저장  3. 종료
> 1
불러올 파일 이름을 입력하세요.
> range.txt
불러오기 실패: range.txt 2번째 줄: HP 값이 범위를 벗어났습니다: 9999
range.txt의 2번째 줄을 확인하세요.
새 게임으로 시작합니다.
[Arin HP 120 골드 0]
1. 불러오기  2. 저장  3. 종료
> 1
불러올 파일 이름을 입력하세요.
> save.txt
불러왔습니다.
[Bora HP 90 골드 700]
1. 불러오기  2. 저장  3. 종료
> 2
save.txt에 저장했습니다.
[Bora HP 90 골드 700]
1. 불러오기  2. 저장  3. 종료
> 4
1부터 3까지의 번호를 입력하세요.
[Bora HP 90 골드 700]
1. 불러오기  2. 저장  3. 종료
> 3
게임을 종료합니다.
```

- `none.txt`는 없는 파일입니다. `LoadPlayer`가 줄 번호 없는 `SaveFileError`를 던졌고, `GetLine()`이 0이므로 줄 안내는 생략되었습니다.
- `broken.txt`의 3번째 줄 `7oo`에는 숫자가 아닌 글자가 있습니다. `ReadNumber`가 글자를 하나씩 검사해 걸러 냈습니다. `stoi`만 믿었다면 예외 없이 7로 읽혔을 것입니다. `SaveFileError`에 담긴 줄 번호 3을 `GetLine()`으로 꺼내 안내했습니다.
- `short.txt`는 두 줄뿐입니다. 3번째 줄을 읽으려던 `getline`이 실패했고 `ReadField`가 항목이 없다는 예외를 던졌습니다.
- `range.txt`는 2번째 줄의 9999가 HP의 허용 범위 1\~999를 벗어납니다. 숫자이기는 하므로 `stoi`는 성공하고, 그 뒤의 범위 검사에서 예외가 던져졌습니다.
- `save.txt`는 정상이라 `Bora`의 상태가 불려 왔고, 이어서 `2`로 저장했습니다. 저장은 `SaveGuard`를 거치므로 쓰는 도중 실패해도 기존 `save.txt`는 남습니다.
- `4`는 메뉴에 없는 번호입니다. 예외가 아니라 `else`로 처리했습니다.
- 불러오기가 네 번 실패하는 동안 프로그램은 한 번도 멈추지 않았습니다. 오류는 `ReadField`와 `ReadNumber`에서 던지고, 무엇을 할지 아는 메뉴에서 잡았습니다. 그 사이의 `LoadPlayer`에는 오류를 전달하는 코드가 없습니다.

이 프로그램에 쓰인 것을 정리하면 다음과 같습니다.

| 쓰인 곳 | 내용 | 절 |
|---|---|---|
| `SaveFileError` | `runtime_error`를 상속한 예외 클래스, 줄 번호 멤버 | 20-8 |
| `ReadNumber`의 `try` | `stoi`의 예외를 잡아 정보를 덧붙인 새 예외로 바꿈 | 20-5, 20-9 |
| `LoadPlayer` | 오류 코드 없이 예외가 지나가게 둠 | 20-3 |
| `SaveGuard` | 임시 파일을 소멸자가 정리하는 RAII 클래스 | 20-13, 20-15 |
| 메뉴의 `catch` | 종류를 아는 예외를 잡아 복구 | 20-6, 20-16 |
| `main`의 바깥 `catch` | 마지막 `catch`와 `cerr` | 20-7 |


## 연습문제

`what()`이 돌려주는 표준 라이브러리의 영어 메시지는 Visual Studio 기준입니다.

### 쉬움

#### 1. 0으로 나누기

정수 두 개를 입력받아 첫 번째를 두 번째로 나눈 몫을 출력하세요. 나눗셈은 함수 `int Divide(int a, int b)`가 하고, `b`가 0이면 `runtime_error`를 던집니다. `main`에서 예외를 잡아 `오류: `와 메시지를 출력합니다.

**입력 예**

```text
7 0
```

**출력 예**

```text
오류: 0으로 나눌 수 없습니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

int Divide(int a, int b)
{
    if (b == 0)
    {
        throw runtime_error("0으로 나눌 수 없습니다");
    }
    return a / b;
}

int main()
{
    int a = 0;
    int b = 0;
    cin >> a >> b;

    try
    {
        cout << Divide(a, b) << endl;
    }
    catch (const runtime_error& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

`7 2`를 입력하면 예외 없이 `3`이 출력됩니다.

</details>

#### 2. 안전한 정수 입력

한 줄을 `getline`으로 읽어 `stoi`로 정수로 바꾸고, 그 값의 두 배를 출력하세요. 숫자가 아니면 `숫자가 아닙니다`, `int`에 담을 수 없는 크기면 `너무 큰 수입니다`를 출력합니다.

**입력 예**

```text
abc
```

**출력 예**

```text
숫자가 아닙니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

int main()
{
    string line;
    getline(cin, line);

    try
    {
        int value = stoi(line);
        cout << value * 2 << endl;
    }
    catch (const invalid_argument&)
    {
        cout << "숫자가 아닙니다" << endl;
    }
    catch (const out_of_range&)
    {
        cout << "너무 큰 수입니다" << endl;
    }
    return 0;
}
```

`21`을 입력하면 `42`, `99999999999`를 입력하면 `너무 큰 수입니다`가 출력됩니다.

</details>

#### 3. `catch` 순서 바로잡기

다음 프로그램은 `범위 오류: 레벨 150`을 출력하려고 만들었지만 다른 줄이 출력됩니다. 이유를 말하고 고치세요.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

void SetLevel(int level)
{
    if (level < 1 || level > 99)
    {
        throw out_of_range("레벨 " + to_string(level));
    }
}

int main()
{
    try
    {
        SetLevel(150);
    }
    catch (const exception& e)
    {
        cout << "일반 오류: " << e.what() << endl;
    }
    catch (const out_of_range& e)
    {
        cout << "범위 오류: " << e.what() << endl;
    }
    return 0;
}
```

고치기 전의 출력은 다음과 같습니다.

```text
일반 오류: 레벨 150
```

**출력 예**

```text
범위 오류: 레벨 150
```

<details><summary>정답</summary>

`catch`는 위에서부터 비교해 처음 맞는 것 하나만 실행합니다. `exception`은 `out_of_range`의 기반 클래스라서 첫 번째 `catch`가 먼저 잡습니다. 컴파일러도 경고 C4286으로 알려 줍니다. 파생 클래스의 `catch`를 위로 올립니다.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

void SetLevel(int level)
{
    if (level < 1 || level > 99)
    {
        throw out_of_range("레벨 " + to_string(level));
    }
}

int main()
{
    try
    {
        SetLevel(150);
    }
    catch (const out_of_range& e)
    {
        cout << "범위 오류: " << e.what() << endl;
    }
    catch (const exception& e)
    {
        cout << "일반 오류: " << e.what() << endl;
    }
    return 0;
}
```

</details>

#### 4. 소멸 순서 예측하기

다음 프로그램의 출력을 예측하세요.

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class Tracer
{
public:
    Tracer(const string& name)
        : m_name(name)
    {
        cout << m_name << " 생성" << endl;
    }

    ~Tracer()
    {
        cout << m_name << " 소멸" << endl;
    }

private:
    string m_name;
};

void Step2()
{
    Tracer c("C");
    throw runtime_error("실패");
}

void Step1()
{
    Tracer b("B");
    Step2();
    cout << "Step1 끝" << endl;
}

int main()
{
    try
    {
        Tracer a("A");
        Step1();
        cout << "try 끝" << endl;
    }
    catch (const exception&)
    {
        cout << "catch" << endl;
    }
    cout << "main 끝" << endl;
    return 0;
}
```

<details><summary>정답</summary>

```text
A 생성
B 생성
C 생성
C 소멸
B 소멸
A 소멸
catch
main 끝
```

예외가 올라가면서 스택 풀기가 일어나 `C`, `B`, `A` 순서로 소멸합니다. 만든 순서의 반대입니다. `a`는 `try` 블록 안의 지역 객체이므로 `catch` 블록이 실행되기 전에 소멸합니다. `Step1 끝`과 `try 끝`은 건너뜁니다.

</details>

#### 5. 누수 고치기

다음 프로그램은 `Potion 소멸`이 출력되지 않습니다. `UsePotion`에서 `new`와 `delete`를 없애고 `unique_ptr`로 바꿔 누수를 고치세요. `try`는 추가하지 않습니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

class Potion
{
public:
    Potion()
    {
        cout << "Potion 생성" << endl;
    }

    ~Potion()
    {
        cout << "Potion 소멸" << endl;
    }

    int GetHeal() const
    {
        return 30;
    }
};

void CheckHp(int hp)
{
    if (hp >= 100)
    {
        throw runtime_error("HP가 이미 가득 찼습니다");
    }
}

void UsePotion(int hp)
{
    Potion* potion = new Potion();
    CheckHp(hp);
    cout << "HP " << hp + potion->GetHeal() << endl;
    delete potion;
}

int main()
{
    try
    {
        UsePotion(100);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

고치기 전의 출력은 다음과 같습니다.

```text
Potion 생성
오류: HP가 이미 가득 찼습니다
```

**출력 예**

```text
Potion 생성
Potion 소멸
오류: HP가 이미 가득 찼습니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <stdexcept>
using namespace std;

class Potion
{
public:
    Potion()
    {
        cout << "Potion 생성" << endl;
    }

    ~Potion()
    {
        cout << "Potion 소멸" << endl;
    }

    int GetHeal() const
    {
        return 30;
    }
};

void CheckHp(int hp)
{
    if (hp >= 100)
    {
        throw runtime_error("HP가 이미 가득 찼습니다");
    }
}

void UsePotion(int hp)
{
    unique_ptr<Potion> potion = make_unique<Potion>();
    CheckHp(hp);
    cout << "HP " << hp + potion->GetHeal() << endl;
}

int main()
{
    try
    {
        UsePotion(100);
    }
    catch (const exception& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

`potion`은 지역 객체이므로 `CheckHp`가 던진 예외가 `UsePotion`을 빠져나갈 때 소멸자가 호출되고, 소멸자가 `Potion`을 해제합니다.

</details>

### 보통

#### 6. 검증하는 생성자

`Player` 클래스의 생성자 `Player(const string& name, int hp, int attack)`가 인자를 검사하게 하세요.

- 이름이 비어 있으면 `invalid_argument`
- HP가 1\~999를 벗어나면 `out_of_range`
- 공격력이 음수이면 `out_of_range`

다음 다섯 후보로 차례로 `Player`를 만들어 `vector<Player>`에 넣습니다. 만들 수 없는 후보는 이유를 출력하고 건너뜁니다. 마지막에 파티 인원과 각 플레이어의 상태를 출력합니다.

| 이름 | HP | 공격력 |
|---|---|---|
| `Arin` | 120 | 15 |
| 빈 문자열 | 100 | 10 |
| `Bora` | 90 | 22 |
| `Ghost` | 0 | 5 |
| `Imp` | 40 | -3 |

**입력 예**

없음

**출력 예**

```text
잘못된 인자: 이름이 비어 있습니다
범위 밖: HP는 1부터 999까지입니다: 0
범위 밖: 공격력은 0 이상이어야 합니다: -3
파티 인원: 2
Arin HP 120 공격력 15
Bora HP 90 공격력 22
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp, int attack)
        : m_name(name),
          m_hp(hp),
          m_attack(attack)
    {
        if (name.empty())
        {
            throw invalid_argument("이름이 비어 있습니다");
        }
        if (hp < 1 || hp > 999)
        {
            throw out_of_range("HP는 1부터 999까지입니다: " + to_string(hp));
        }
        if (attack < 0)
        {
            throw out_of_range("공격력은 0 이상이어야 합니다: " + to_string(attack));
        }
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << " 공격력 " << m_attack << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_attack;
};

struct Candidate
{
    string name;
    int hp;
    int attack;
};

int main()
{
    vector<Candidate> candidates =
    {
        { "Arin", 120, 15 },
        { "", 100, 10 },
        { "Bora", 90, 22 },
        { "Ghost", 0, 5 },
        { "Imp", 40, -3 }
    };

    vector<Player> party;
    for (const Candidate& c : candidates)
    {
        try
        {
            party.emplace_back(c.name, c.hp, c.attack);
        }
        catch (const invalid_argument& e)
        {
            cout << "잘못된 인자: " << e.what() << endl;
        }
        catch (const out_of_range& e)
        {
            cout << "범위 밖: " << e.what() << endl;
        }
    }

    cout << "파티 인원: " << party.size() << endl;
    for (const Player& p : party)
    {
        p.PrintStatus();
    }
    return 0;
}
```

생성자가 예외를 던지면 그 객체는 만들어지지 않으므로 `party`에는 검사를 통과한 플레이어만 들어갑니다. `try`가 `for` 안에 있어서 한 후보가 실패해도 다음 후보로 넘어갑니다.

</details>

#### 7. 정보를 덧붙여 던지기

`void LoadMonster(const string& name)`은 이름이 `Dragon`이면 `runtime_error("Dragon 데이터가 없습니다")`를 던지고, 아니면 `이름 불러옴`을 출력합니다.

`void LoadStage(int stage)`는 `Slime`을 불러오고, 스테이지가 3 이상이면 `Dragon`도 불러온 뒤 `N 스테이지 준비 완료`를 출력합니다. `LoadMonster`가 던진 예외를 잡아, 앞에 `N 스테이지 불러오기 실패: `를 덧붙인 새 `runtime_error`를 던집니다.

스테이지 번호를 입력받아 `LoadStage`를 부르고 `main`에서 예외 메시지를 출력하세요.

**입력 예**

```text
3
```

**출력 예**

```text
Slime 불러옴
3 스테이지 불러오기 실패: Dragon 데이터가 없습니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

void LoadMonster(const string& name)
{
    if (name == "Dragon")
    {
        throw runtime_error("Dragon 데이터가 없습니다");
    }
    cout << name << " 불러옴" << endl;
}

void LoadStage(int stage)
{
    try
    {
        LoadMonster("Slime");
        if (stage >= 3)
        {
            LoadMonster("Dragon");
        }
    }
    catch (const exception& e)
    {
        throw runtime_error(to_string(stage) + " 스테이지 불러오기 실패: " + e.what());
    }
    cout << stage << " 스테이지 준비 완료" << endl;
}

int main()
{
    int stage = 0;
    cin >> stage;

    try
    {
        LoadStage(stage);
    }
    catch (const exception& e)
    {
        cout << e.what() << endl;
    }
    return 0;
}
```

`LoadMonster`는 자기가 몇 스테이지에서 불렸는지 모릅니다. 그것을 아는 `LoadStage`가 예외를 잡아 정보를 덧붙였습니다. 같은 예외를 그대로 올리는 `throw;`와 달리, 여기서는 새 예외 객체를 만들어 던집니다.

</details>

#### 8. 들여쓰기 가드

로그의 들여쓰기 단계를 관리하는 RAII 클래스 `IndentGuard`를 만드세요.

- 전역 변수 `int g_indent = 0;`이 현재 들여쓰기 단계입니다.
- `void Log(const string& message)`는 단계마다 공백 두 칸을 출력한 뒤 메시지를 출력합니다.
- `IndentGuard`의 생성자는 `g_indent`를 1 늘리고 소멸자는 1 줄입니다.

다음 순서로 동작하는 프로그램을 작성합니다.

- `LoadTexture(name)`: `텍스처 이름`을 로그로 남기고, 가드를 만든 뒤, 이름이 `lava`이면 `runtime_error("lava 텍스처가 없습니다")`를 던지고 아니면 `완료`를 로그로 남깁니다.
- `LoadMap(name)`: `맵 이름`을 로그로 남기고, 가드를 만든 뒤, `LoadTexture("grass")`, `LoadTexture("lava")`를 부르고 `맵 완료`를 로그로 남깁니다.
- `main`: `불러오기 시작`을 로그로 남기고, `try` 안에서 가드를 만든 뒤 `LoadMap("volcano")`를 부릅니다. 예외를 잡으면 `오류: 메시지`를 로그로 남기고, 마지막에 `불러오기 끝`을 로그로 남깁니다.

예외가 난 뒤의 로그가 들여쓰기 없이 출력되어야 합니다.

**입력 예**

없음

**출력 예**

```text
불러오기 시작
  맵 volcano
    텍스처 grass
      완료
    텍스처 lava
오류: lava 텍스처가 없습니다
불러오기 끝
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

int g_indent = 0;

void Log(const string& message)
{
    for (int i = 0; i < g_indent; i++)
    {
        cout << "  ";
    }
    cout << message << endl;
}

class IndentGuard
{
public:
    IndentGuard()
    {
        g_indent++;
    }

    ~IndentGuard()
    {
        g_indent--;
    }
};

void LoadTexture(const string& name)
{
    Log("텍스처 " + name);
    IndentGuard guard;

    if (name == "lava")
    {
        throw runtime_error("lava 텍스처가 없습니다");
    }
    Log("완료");
}

void LoadMap(const string& name)
{
    Log("맵 " + name);
    IndentGuard guard;

    LoadTexture("grass");
    LoadTexture("lava");
    Log("맵 완료");
}

int main()
{
    Log("불러오기 시작");
    try
    {
        IndentGuard guard;
        LoadMap("volcano");
    }
    catch (const exception& e)
    {
        Log("오류: " + string(e.what()));
    }
    Log("불러오기 끝");
    return 0;
}
```

예외가 던져질 때 가드 세 개가 살아 있었고 `g_indent`는 3이었습니다. 스택 풀기가 세 가드의 소멸자를 모두 호출해 `g_indent`가 0으로 돌아왔으므로, `오류`와 `불러오기 끝`은 들여쓰기 없이 출력됩니다. 가드 없이 `g_indent++`와 `g_indent--`를 직접 적었다면 예외 경로에서 `--`가 건너뛰어져 들여쓰기가 틀어진 채 남습니다.

</details>

### 어려움

#### 9. 되돌릴 수 있는 거래

상점에서 아이템을 살 때는 골드를 깎고 가방에 아이템을 넣습니다. 골드를 깎은 뒤 가방이 가득 차서 실패하면 골드만 잃습니다. RAII로 이 문제를 막으세요.

- `NotEnoughGold`와 `InventoryFull`은 `runtime_error`를 상속한 예외 클래스입니다.
- `Inventory`는 생성자에서 칸 수를 받고, `Add(이름)`은 가득 찼으면 `InventoryFull`을 던집니다. `Print()`는 가진 아이템을 한 줄로 출력합니다.
- `GoldTransaction`의 생성자는 골드 변수와 가격을 받아, 골드가 모자라면 `NotEnoughGold`를 던지고 아니면 가격만큼 깎습니다. `Commit()`이 불리지 않은 채 소멸하면 깎았던 골드를 되돌립니다.
- `Buy(골드, 가방, 이름, 가격)`은 `GoldTransaction`을 만들고, 가방에 넣고, `Commit()`을 부른 뒤 `이름 구매 완료, 남은 골드 N`을 출력합니다. `Buy` 안에는 `try`를 쓰지 않습니다.

골드 500, 가방 2칸으로 시작합니다. 구매 횟수 N과 N개의 `이름 가격`을 입력받아 차례로 `Buy`를 부르고, 실패하면 이유와 현재 골드를 출력합니다. 마지막에 골드와 가방을 출력합니다.

**입력 예**

```text
4
Potion 50
Sword 300
Shield 100
Elixir 200
```

**출력 예**

```text
Potion 구매 완료, 남은 골드 450
Sword 구매 완료, 남은 골드 150
Shield 구매 실패: 가방이 가득 찼습니다, 현재 골드 150
Elixir 구매 실패: 골드가 부족합니다 (가격 200, 소지 150), 현재 골드 150
골드: 150
가방: Potion Sword
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class NotEnoughGold : public runtime_error
{
public:
    NotEnoughGold(int price, int gold)
        : runtime_error("골드가 부족합니다 (가격 " + to_string(price) + ", 소지 " + to_string(gold) + ")")
    {
    }
};

class InventoryFull : public runtime_error
{
public:
    InventoryFull()
        : runtime_error("가방이 가득 찼습니다")
    {
    }
};

class Inventory
{
public:
    Inventory(int capacity)
        : m_capacity(capacity)
    {
    }

    void Add(const string& item)
    {
        if (static_cast<int>(m_items.size()) >= m_capacity)
        {
            throw InventoryFull();
        }
        m_items.push_back(item);
    }

    void Print() const
    {
        cout << "가방:";
        for (const string& item : m_items)
        {
            cout << " " << item;
        }
        cout << endl;
    }

private:
    int m_capacity;
    vector<string> m_items;
};

class GoldTransaction
{
public:
    GoldTransaction(int& gold, int price)
        : m_gold(&gold),
          m_price(price)
    {
        if (gold < price)
        {
            throw NotEnoughGold(price, gold);
        }
        *m_gold -= m_price;
    }

    ~GoldTransaction()
    {
        if (!m_committed)
        {
            *m_gold += m_price;
        }
    }

    void Commit()
    {
        m_committed = true;
    }

private:
    int* m_gold;
    int m_price;
    bool m_committed = false;
};

void Buy(int& gold, Inventory& inventory, const string& item, int price)
{
    GoldTransaction transaction(gold, price);
    inventory.Add(item);
    transaction.Commit();
    cout << item << " 구매 완료, 남은 골드 " << gold << endl;
}

int main()
{
    int gold = 500;
    Inventory inventory(2);

    int n = 0;
    cin >> n;
    for (int i = 0; i < n; i++)
    {
        string item;
        int price = 0;
        cin >> item >> price;

        try
        {
            Buy(gold, inventory, item, price);
        }
        catch (const exception& e)
        {
            cout << item << " 구매 실패: " << e.what() << ", 현재 골드 " << gold << endl;
        }
    }

    cout << "골드: " << gold << endl;
    inventory.Print();
    return 0;
}
```

- `Shield`를 살 때 골드 100이 먼저 깎여 50이 되었지만, `inventory.Add`가 `InventoryFull`을 던졌습니다. `Commit()`에 도달하지 못했으므로 스택 풀기 때 `transaction`의 소멸자가 100을 되돌려 150이 되었습니다.
- `Elixir`는 `GoldTransaction`의 생성자에서 예외가 났습니다. 생성자가 끝나지 못했으므로 소멸자는 호출되지 않고, 골드는 깎인 적도 되돌려진 적도 없습니다. 생성자에서 골드를 깎는 줄을 검사 뒤에 둔 이유입니다.
- `Buy`에는 `try`가 없고 "성공했을 때 할 일"만 순서대로 적혀 있습니다. 실패했을 때의 되돌리기는 소멸자가 맡습니다.

</details>

#### 10. 명령 인터프리터

한 줄에 명령 하나를 입력받아 실행하는 프로그램을 작성하세요. `quit`이 입력되면 끝납니다. 플레이어는 `Arin`, HP 120/120으로 시작합니다.

| 명령 | 동작 | 출력 |
|---|---|---|
| `status` | 상태 출력 | `Arin HP 120/120` |
| `damage N` | HP를 N만큼 줄임. 0 미만이 되지 않음 | `N 피해, HP 값` |
| `heal N` | HP를 N만큼 늘림. 최대 HP를 넘지 않음 | `N 회복, HP 값` |
| `rename 이름` | 이름을 바꿈 | `이름 변경: 이름` |

오류는 예외 계층으로 구분합니다.

- `CommandError`: `runtime_error`를 상속한, 명령 오류의 기반 클래스
- `UnknownCommand`: `CommandError`를 상속. 표에 없는 명령
- `BadArgument`: `CommandError`를 상속. 인자가 없거나, 숫자가 아니거나, 1 미만인 경우

명령을 실행하는 함수는 예외만 던지고, 입력을 받는 반복문에서 잡습니다. `UnknownCommand`를 잡으면 메시지 다음 줄에 쓸 수 있는 명령 목록을 출력하고, 그 밖의 `CommandError`는 메시지만 출력합니다. 오류가 난 명령은 플레이어의 상태를 바꾸지 않아야 하고, 오류 뒤에도 다음 명령을 계속 받습니다.

**입력 예**

```text
status
damage 50
heal abc
fly 3
heal
heal -5
heal 20
rename Bora
status
quit
```

**출력 예**

```text
Arin HP 120/120
50 피해, HP 70
heal 명령의 인자 오류: 숫자가 아닌 값 abc
알 수 없는 명령입니다: fly
쓸 수 있는 명령: status, damage, heal, rename, quit
heal 명령의 인자 오류: 숫자가 필요합니다
heal 명령의 인자 오류: 1 이상이어야 합니다
20 회복, HP 90
이름 변경: Bora
Bora HP 90/120
종료합니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
using namespace std;

class CommandError : public runtime_error
{
public:
    CommandError(const string& message)
        : runtime_error(message)
    {
    }
};

class UnknownCommand : public CommandError
{
public:
    UnknownCommand(const string& command)
        : CommandError("알 수 없는 명령입니다: " + command)
    {
    }
};

class BadArgument : public CommandError
{
public:
    BadArgument(const string& command, const string& reason)
        : CommandError(command + " 명령의 인자 오류: " + reason)
    {
    }
};

struct Player
{
    string name = "Arin";
    int hp = 120;
    int maxHp = 120;
};

int ReadAmount(const string& command, istringstream& iss)
{
    string text;
    if (!(iss >> text))
    {
        throw BadArgument(command, "숫자가 필요합니다");
    }

    int amount = 0;
    try
    {
        amount = stoi(text);
    }
    catch (const exception&)
    {
        throw BadArgument(command, "숫자가 아닌 값 " + text);
    }

    if (amount < 1)
    {
        throw BadArgument(command, "1 이상이어야 합니다");
    }
    return amount;
}

void Execute(const string& line, Player& player)
{
    istringstream iss(line);
    string command;
    if (!(iss >> command))
    {
        return;
    }

    if (command == "status")
    {
        cout << player.name << " HP " << player.hp << "/" << player.maxHp << endl;
    }
    else if (command == "damage")
    {
        int amount = ReadAmount(command, iss);
        player.hp -= amount;
        if (player.hp < 0)
        {
            player.hp = 0;
        }
        cout << amount << " 피해, HP " << player.hp << endl;
    }
    else if (command == "heal")
    {
        int amount = ReadAmount(command, iss);
        player.hp += amount;
        if (player.hp > player.maxHp)
        {
            player.hp = player.maxHp;
        }
        cout << amount << " 회복, HP " << player.hp << endl;
    }
    else if (command == "rename")
    {
        string name;
        if (!(iss >> name))
        {
            throw BadArgument(command, "이름이 필요합니다");
        }
        player.name = name;
        cout << "이름 변경: " << player.name << endl;
    }
    else
    {
        throw UnknownCommand(command);
    }
}

int main()
{
    Player player;
    string line;

    while (getline(cin, line) && line != "quit")
    {
        try
        {
            Execute(line, player);
        }
        catch (const UnknownCommand& e)
        {
            cout << e.what() << endl;
            cout << "쓸 수 있는 명령: status, damage, heal, rename, quit" << endl;
        }
        catch (const CommandError& e)
        {
            cout << e.what() << endl;
        }
    }
    cout << "종료합니다." << endl;
    return 0;
}
```

- 예외 클래스가 `runtime_error` ← `CommandError` ← `UnknownCommand`, `BadArgument`로 이어집니다. 파생 클래스인 `UnknownCommand`의 `catch`를 먼저, 기반 클래스인 `CommandError`의 `catch`를 나중에 적었습니다. `BadArgument`는 전용 `catch`가 없으므로 `CommandError`의 `catch`가 잡습니다.
- `ReadAmount`는 `stoi`의 예외를 잡아 어느 명령의 인자인지를 담은 `BadArgument`로 바꿔 던집니다.
- `damage`와 `heal`은 인자를 먼저 읽고, 읽기에 성공한 뒤에야 `player`를 바꿉니다. 그래서 `heal abc`나 `heal -5`가 실패해도 HP는 그대로 70입니다.
- `try`와 `catch`가 `while` 안에 있으므로 오류가 난 뒤에도 다음 명령을 받습니다.

</details>

---

[<< 이전 문서](./19-stl-algorithm-lambda.md) / [다음 문서 >>](./21-challenge-rpg.md)

[상위 문서로 돌아가기](./README.md)

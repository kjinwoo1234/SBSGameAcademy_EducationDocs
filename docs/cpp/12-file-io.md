# Chapter 12 파일 입출력

## 학습 목표

- `ofstream`으로 텍스트 파일을 만들고 `cout`과 같은 방법으로 쓸 수 있다.
- `ifstream`과 `>>`, `getline`으로 파일을 끝까지 읽을 수 있다.
- 파일 열기 실패와 읽기 실패를 스트림 상태로 확인할 수 있다.
- 열기 모드로 이어 쓰기와 바이너리 모드를 지정할 수 있다.
- `istringstream`으로 한 줄을 값 여러 개로 나눌 수 있다.
- 클래스에 `Save`와 `Load` 멤버 함수를 만들어 객체를 파일로 저장하고 불러올 수 있다.
- `<filesystem>`으로 파일이 있는지 확인하고 지울 수 있다.

## 본문

### 12-1 C의 파일 입출력과 대응

변수에 든 값은 프로그램이 끝나면 사라집니다. 레벨, 골드, 인벤토리를 다음 실행까지 남겨 두려면 파일에 써야 합니다. C에서는 `FILE *`와 `fopen`, `fprintf`, `fscanf`, `fclose`로 이 일을 했습니다. 캐릭터 이름과 HP를 `save.txt`에 저장하고 다시 읽는 C 프로그램은 다음과 같습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("save.txt", "w");
    if (fp == NULL)
    {
        printf("파일을 열 수 없습니다.\n");
        return 1;
    }
    fprintf(fp, "%s %d\n", "Arin", 120);
    fclose(fp);

    char name[20];
    int hp = 0;

    fp = fopen("save.txt", "r");
    if (fp == NULL)
    {
        printf("파일을 열 수 없습니다.\n");
        return 1;
    }
    fscanf(fp, "%19s %d", name, &hp);
    fclose(fp);

    printf("%s HP %d\n", name, hp);
    return 0;
}
```

**실행 결과**

```text
Arin HP 120
```

같은 일을 하는 C++ 프로그램입니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ofstream fout("save.txt");
    if (!fout)
    {
        cout << "파일을 열 수 없습니다." << endl;
        return 1;
    }
    fout << "Arin" << ' ' << 120 << endl;
    fout.close();

    string name;
    int hp = 0;

    ifstream fin("save.txt");
    if (!fin)
    {
        cout << "파일을 열 수 없습니다." << endl;
        return 1;
    }
    fin >> name >> hp;
    fin.close();

    cout << name << " HP " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120
```

두 프로그램이 만든 `save.txt`의 내용도 같습니다.

**`save.txt` 내용**

```text
Arin 120
```

C++ 프로그램에서 달라진 점은 세 가지입니다.

- `FILE *` 포인터 대신 `ofstream`, `ifstream`이라는 객체를 만듭니다. 쓰기용과 읽기용의 타입이 따로 있어서 `"w"`, `"r"` 같은 모드 문자열을 적지 않습니다.
- `fprintf`와 `fscanf` 대신 `cout`, `cin`에 쓰던 `<<`와 `>>`를 그대로 씁니다. `%s`, `%d` 같은 형식 지정자가 없고, `char name[20]`과 `%19s`로 크기를 맞추던 일도 `string`이 대신합니다.
- `fopen`에 붙던 경고 C4996이 없습니다. `#define _CRT_SECURE_NO_WARNINGS`를 적지 않아도 됩니다.

Chapter 01에서 `cout`을 콘솔로 이어진 출력 스트림이라고 했습니다. `ofstream`과 `ifstream`은 콘솔 대신 파일로 이어진 스트림입니다. 이렇게 파일과 프로그램을 잇는 스트림을 **파일 스트림**이라고 합니다. 스트림의 한쪽 끝이 콘솔에서 파일로 바뀌었을 뿐이므로 쓰는 방법은 `cout`, `cin`과 같습니다.

```text
           <<                                   <<
  값 ───────────▶ cout ───▶ 콘솔 화면      값 ───────────▶ fout ───▶ save.txt
           >>                                   >>
변수 ◀─────────── cin  ◀─── 키보드        변수 ◀─────────── fin  ◀─── save.txt
```

C의 함수와 C++의 파일 스트림은 다음과 같이 대응합니다. 오른쪽 열의 기능을 12-2부터 하나씩 다룹니다.

| 하는 일 | C | C++ |
|---|---|---|
| 헤더 | `<stdio.h>` | `<fstream>` |
| 파일을 가리키는 것 | `FILE *fp` | `ofstream fout`, `ifstream fin` |
| 쓰려고 열기 | `fopen("save.txt", "w")` | `ofstream fout("save.txt");` |
| 읽으려고 열기 | `fopen("save.txt", "r")` | `ifstream fin("save.txt");` |
| 열기 실패 확인 | `if (fp == NULL)` | `if (!fout)` |
| 형식을 갖춰 쓰기 | `fprintf(fp, "%d", hp)` | `fout << hp` |
| 형식을 갖춰 읽기 | `fscanf(fp, "%d", &hp)` | `fin >> hp` |
| 한 줄 읽기 | `fgets(line, size, fp)` | `getline(fin, line)` |
| 닫기 | `fclose(fp)` | `fout.close()` 또는 자동 |
| 바이트 그대로 쓰기 | `fwrite` | `fout.write` |
| 바이트 그대로 읽기 | `fread` | `fin.read` |
| 위치 옮기기와 알아내기 | `fseek`, `ftell` | `fin.seekg`, `fin.tellg` |

### 12-2 `ofstream`으로 쓰기

파일에 쓰는 스트림의 타입은 **`ofstream`**입니다. output file stream을 줄인 이름이고, 헤더 `<fstream>`에 들어 있습니다. 변수를 만들면서 괄호 안에 파일 이름을 주면 그 파일이 열립니다.

```text
ofstream   fout  ( "save.txt" ) ;
   │        │          └─ 열 파일의 이름
   │        └──────────── 스트림 변수의 이름
   └───────────────────── 파일에 쓰는 스트림 타입
```

`fout`은 변수 이름이므로 `out`, `saveFile`처럼 다른 이름을 붙여도 됩니다. 파일이 없으면 새로 만들어지고, 열린 뒤에는 `cout`에 쓰던 것처럼 `<<`로 값을 보냅니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    ofstream fout("save.txt");

    fout << "Arin " << 120 << endl;
    fout << "Bora " << 90 << endl;

    cout << "저장했습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
저장했습니다.
```

**`save.txt` 내용**

```text
Arin 120
Bora 90
```

- 콘솔에는 `cout`으로 보낸 `저장했습니다.`만 나옵니다. `fout`으로 보낸 두 줄은 화면이 아니라 `save.txt`에 들어갑니다.
- `<<`를 이어 쓰는 방법, 문자열과 정수를 섞어 보내는 방법, `endl`로 줄을 바꾸는 방법이 모두 `cout`과 같습니다.
- 파일을 메모장으로 여는 방법은 12-3에서 다룹니다.

변수와 `<iomanip>`의 조작자도 그대로 쓸 수 있습니다. 상점 목록을 표 모양으로 파일에 씁니다.

```cpp
#include <fstream>
#include <iomanip>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string names[3] = { "Potion", "Elixir", "Sword" };
    int prices[3] = { 50, 200, 300 };
    double discount = 12.5;

    ofstream fout("shop.txt");

    fout << left << setw(10) << "Item" << right << setw(6) << "Price" << endl;
    for (int i = 0; i < 3; i++)
    {
        fout << left << setw(10) << names[i] << right << setw(6) << prices[i] << endl;
    }
    fout << "Discount " << fixed << setprecision(2) << discount << "%" << endl;

    cout << "shop.txt에 3개를 썼습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
shop.txt에 3개를 썼습니다.
```

**`shop.txt` 내용**

```text
Item       Price
Potion        50
Elixir       200
Sword        300
Discount 12.50%
```

- `setw(10)`, `left`, `right`, `fixed`, `setprecision(2)`가 `cout`에서와 똑같이 동작합니다.
- 조작자는 보낸 스트림에만 적용됩니다. `fout`에 `fixed`를 보냈다고 `cout`의 실수 출력이 바뀌지는 않습니다.

`cout`에 출력하던 문장을 파일로 보내려면 `cout`을 `fout`으로 바꾸기만 하면 됩니다.

| 콘솔에 출력 | 파일에 쓰기 |
|---|---|
| `cout << "HP: " << hp << endl;` | `fout << "HP: " << hp << endl;` |
| `cout << setw(6) << price;` | `fout << setw(6) << price;` |

`ofstream`으로 파일을 열면 그 파일에 원래 있던 내용은 지워지고 처음부터 다시 씁니다. 위 프로그램을 여러 번 실행해도 `shop.txt`가 늘 다섯 줄인 까닭입니다. 원래 내용 뒤에 이어 쓰는 방법은 12-9에서 다룹니다.

파일에 쓰는 내용은 영문과 숫자로 적습니다. 한글을 파일에 쓰면 저장되는 글자 방식에 따라 다른 프로그램에서 깨져 보일 수 있기 때문입니다. 콘솔에 출력하는 안내문은 한글로 적어도 됩니다.

### 12-3 파일이 만들어지는 곳

`"save.txt"`처럼 폴더 없이 이름만 주면 파일은 프로그램의 작업 디렉터리에 생깁니다. Visual Studio에서 `Ctrl + F5`로 실행하면 작업 디렉터리는 프로젝트 폴더, 곧 `.vcxproj` 파일과 소스 파일이 있는 폴더입니다. C 과정에서 `fopen`으로 만든 파일이 생기던 곳과 같습니다.

```text
CppStudy\                     솔루션 폴더 (CppStudy.sln)
├─ CppStudy\                  프로젝트 폴더 = Ctrl + F5로 실행할 때의 작업 디렉터리
│  ├─ CppStudy.cpp
│  ├─ CppStudy.vcxproj
│  └─ save.txt                ← ofstream fout("save.txt"); 가 만든 파일
└─ x64\
   └─ Debug\
      └─ CppStudy.exe         빌드된 실행 파일
```

**만든 파일을 확인하는 방법**

1. 12-2의 첫 번째 프로그램을 `Ctrl + F5`로 실행합니다. 콘솔에 `저장했습니다.`가 나옵니다.
2. 솔루션 탐색기에서 프로젝트 이름 `CppStudy`를 마우스 오른쪽 버튼으로 누릅니다.
3. 메뉴에서 **파일 탐색기에서 폴더 열기**를 누릅니다. 파일 탐색기가 프로젝트 폴더를 연 채로 나타납니다.
4. 목록에서 `save.txt`를 찾아 더블 클릭합니다. 메모장이 열리고 `Arin 120`, `Bora 90` 두 줄이 보입니다.

파일 탐색기에 `save`로만 보인다면 확장자 표시가 꺼져 있는 것입니다. 파일 탐색기 위쪽 **보기 → 표시 → 파일 확장명**에 체크합니다.

파일 탐색기에서 `x64\Debug\CppStudy.exe`를 더블 클릭해 실행하면 작업 디렉터리가 `.exe`가 있는 폴더로 바뀌고, `save.txt`도 그 폴더에 생깁니다.

| 실행 방법 | 작업 디렉터리 | `"save.txt"`가 생기는 곳 |
|---|---|---|
| Visual Studio에서 `Ctrl + F5` | 프로젝트 폴더 | `CppStudy.vcxproj` 옆 |
| 파일 탐색기에서 `.exe` 더블 클릭 | `.exe`가 있는 폴더 | `CppStudy.exe` 옆 |

**상대 경로와 절대 경로**

작업 디렉터리를 기준으로 찾는 이름이 상대 경로, 드라이브부터 전부 적은 이름이 절대 경로입니다.

| 경로 | 코드에 쓰는 법 | 가리키는 곳 |
|---|---|---|
| 상대 경로 | `"save.txt"` | 작업 디렉터리 안의 `save.txt` |
| 하위 폴더의 상대 경로 | `"saves/slot1.txt"` | 작업 디렉터리 안 `saves` 폴더의 `slot1.txt` |
| 절대 경로 | `"C:/GameData/save.txt"` | C 드라이브 `GameData` 폴더의 `save.txt` |

Windows의 경로 구분 기호는 `\`인데, 문자열 리터럴 안에서 `\`는 이스케이프 문자의 시작입니다. 탐색기에서 복사한 경로를 그대로 붙여 넣으면 엉뚱한 문자열이 됩니다. 경로 문자열을 화면에 출력해 확인합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "[" << "C:\temp\new.txt" << "]" << endl;
    cout << "[" << "C:\\temp\\new.txt" << "]" << endl;
    cout << "[" << "C:/temp/new.txt" << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[C:	emp
ew.txt]
[C:\temp\new.txt]
[C:/temp/new.txt]
```

- 첫 줄의 `\t`는 탭, `\n`은 줄바꿈으로 바뀌었습니다. 이 문자열로는 원하는 파일을 열 수 없고, 컴파일러는 경고도 내지 않습니다.
- `\\`로 두 번 쓰면 `\` 한 글자가 됩니다.
- Windows는 `/`도 경로 구분 기호로 받아 줍니다. 아래 예제는 모두 `/`를 씁니다.

파일 이름은 `string` 변수에 담아 넘겨도 됩니다. 저장할 때와 불러올 때 같은 변수를 쓰면 이름이 어긋나는 실수가 없습니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string path = "slot1.txt";

    ofstream fout(path);
    fout << "Arin 120" << endl;

    cout << path << "에 저장했습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
slot1.txt에 저장했습니다.
```

**`slot1.txt` 내용**

```text
Arin 120
```

### 12-4 열기 실패 확인

파일은 언제나 열리는 것이 아닙니다. 경로 안의 폴더가 없거나, 쓰기가 금지된 곳이거나, 다른 프로그램이 파일을 잡고 있으면 열기에 실패합니다. `ofstream`은 파일은 새로 만들어 주지만 폴더는 만들어 주지 않습니다. 없는 폴더 `saves` 안에 파일을 만들어 봅니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    ofstream fout("saves/slot1.txt");

    fout << "Arin 120" << endl;

    cout << "저장했습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
저장했습니다.
```

프로그램은 오류 없이 끝나고 `저장했습니다.`까지 출력했습니다. 하지만 프로젝트 폴더에는 `saves` 폴더도 `slot1.txt`도 없습니다. 열리지 않은 스트림에 `<<`로 보낸 값은 아무 데도 쓰이지 않고 버려집니다. 오류 창도 뜨지 않으므로 플레이어는 저장된 줄 알고 게임을 끕니다.

그래서 파일을 연 바로 다음 줄에서 열렸는지 확인합니다. 스트림 변수 앞에 `!`를 붙인 `!fout`은 스트림을 쓸 수 없는 상태일 때 참입니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string path = "saves/slot1.txt";

    ofstream fout(path);
    if (!fout)
    {
        cout << path << " 파일을 열 수 없습니다." << endl;
        return 1;
    }

    fout << "Arin 120" << endl;

    cout << "저장했습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
saves/slot1.txt 파일을 열 수 없습니다.
```

- 열기에 실패했으므로 `!fout`이 참이 되어 안내문을 출력하고 `return 1;`로 끝납니다. `main`이 0이 아닌 값을 돌려주면 프로그램이 정상적으로 끝나지 않았다는 뜻입니다.
- `저장했습니다.`는 출력되지 않습니다.
- 프로젝트 폴더에 `saves` 폴더를 직접 만든 뒤 다시 실행하면 `저장했습니다.`가 나오고 `saves` 안에 `slot1.txt`가 생깁니다. 폴더를 코드로 만드는 방법은 12-17에서 다룹니다.

`if (fout)`처럼 `!` 없이 쓰면 반대로 스트림을 쓸 수 있을 때 참입니다. Chapter 04에서 `if (cin >> n)`으로 입력이 성공했는지 확인한 것과 같은 방식입니다.

열렸는지만 묻는 멤버 함수 `is_open()`도 있습니다. 파일이 열려 있으면 `true`를 돌려줍니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    ofstream good("slot1.txt");
    ofstream bad("saves/slot1.txt");

    cout << boolalpha;
    cout << "slot1.txt       is_open: " << good.is_open() << endl;
    cout << "saves/slot1.txt is_open: " << bad.is_open() << endl;
    return 0;
}
```

**실행 결과**

```text
slot1.txt       is_open: true
saves/slot1.txt is_open: false
```

| C | C++ | 참이 되는 때 |
|---|---|---|
| `if (fp == NULL)` | `if (!fout)` 또는 `if (!fout.is_open())` | 열기에 실패했을 때 |
| `if (fp != NULL)` | `if (fout)` 또는 `if (fout.is_open())` | 열렸을 때 |

이 과정의 예제는 `if (!fout)`으로 확인합니다. 읽기용 스트림 `ifstream`도 같은 방법으로 확인하며, 읽을 파일이 없을 때 열기에 실패합니다(12-6).

열기 실패를 예외로 알리는 방법은 Chapter 20에서 다룹니다.

### 12-5 닫기

C에서는 다 쓴 파일을 `fclose(fp);`로 닫았습니다. 파일 스트림은 멤버 함수 `close()`로 닫습니다.

닫기가 왜 필요한지부터 확인합니다. 파일에 쓴 다음, 닫지 않고 같은 프로그램에서 그 파일을 읽어 봅니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ofstream fout("save.txt");
    fout << "Arin 120\n";

    ifstream fin("save.txt");
    string name;
    int hp = 0;
    fin >> name >> hp;

    cout << "읽은 값: [" << name << "] " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
읽은 값: [] 0
```

방금 쓴 `Arin 120`이 읽히지 않았습니다. `<<`로 보낸 값은 곧바로 파일에 들어가지 않고 스트림이 가진 출력 버퍼에 먼저 모입니다. 버퍼의 내용은 버퍼가 가득 차거나, `endl`로 비우거나, 스트림을 닫을 때 파일로 나갑니다. 위 프로그램에서 `fin`이 파일을 열었을 때 `Arin 120`은 아직 버퍼에 있었고 파일은 비어 있었습니다.

```text
fout << "Arin 120\n";        출력 버퍼            save.txt
                         ┌──────────────┐      ┌──────────────┐
                    ───▶ │ Arin 120\n   │      │   비어 있음   │
                         └──────────────┘      └──────────────┘

fout.close();            ┌──────────────┐      ┌──────────────┐
                         │              │ ───▶ │ Arin 120     │
                         └──────────────┘      └──────────────┘
```

쓰기를 마친 곳에서 `close()`를 부르면 버퍼에 남은 내용이 모두 파일로 나가고 파일이 닫힙니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ofstream fout("save.txt");
    fout << "Arin 120\n";
    fout.close();

    ifstream fin("save.txt");
    string name;
    int hp = 0;
    fin >> name >> hp;
    fin.close();

    cout << "읽은 값: [" << name << "] " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
읽은 값: [Arin] 120
```

**자동으로 닫히는 시점**

12-2와 12-3의 프로그램들은 `close()`를 부르지 않았는데도 파일에 내용이 제대로 들어갔습니다. 파일 스트림은 클래스로 만든 객체이고, 이 클래스의 소멸자가 파일을 닫기 때문입니다. 소멸자는 객체의 수명이 끝날 때 자동으로 실행됩니다. `main`의 지역 변수 `fout`은 `main`이 끝날 때 사라지고, 그때 버퍼의 내용이 파일로 나간 뒤 파일이 닫힙니다.

이 성질을 이용하면 `close()`를 적지 않고도 원하는 곳에서 파일을 닫을 수 있습니다. 쓰는 부분을 중괄호 블록으로 감싸면 블록이 끝나는 `}`에서 `fout`이 사라지면서 파일이 닫힙니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    {
        ofstream fout("save.txt");
        fout << "Bora 90\n";
    }

    ifstream fin("save.txt");
    string name;
    int hp = 0;
    fin >> name >> hp;

    cout << "읽은 값: [" << name << "] " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
읽은 값: [Bora] 90
```

- 안쪽 블록의 `}`에서 `fout`의 소멸자가 실행되어 파일이 닫힙니다. 그 뒤에 연 `fin`은 `Bora 90`을 읽습니다.
- 함수 안에서 만든 파일 스트림도 함수가 끝날 때 닫힙니다. 저장하는 코드를 함수 하나로 묶으면 블록을 따로 만들지 않아도 됩니다.

C에서는 `fclose`를 빠뜨리면 파일이 프로그램이 끝날 때까지 열려 있었습니다. 파일 스트림은 변수의 수명이 끝나면 닫히므로, 중간에 `return`으로 함수를 빠져나가도 닫는 일을 빠뜨리지 않습니다.

| 닫는 방법 | 닫히는 때 | 쓰는 경우 |
|---|---|---|
| `fout.close();` | 이 줄을 실행할 때 | 같은 블록 안에서 그 파일을 바로 다시 열어야 할 때 |
| 자동 | 스트림 변수의 수명이 끝날 때 | 그 밖의 모든 경우 |

**닫은 스트림으로 다른 파일 열기**

닫은 스트림 변수는 멤버 함수 `open()`으로 다른 파일을 열 수 있습니다. 파일 이름 없이 스트림 변수만 먼저 만들어 두고 나중에 `open()`으로 여는 것도 됩니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    ofstream fout;

    fout.open("slot1.txt");
    fout << "Arin 120" << endl;
    fout.close();

    fout.open("slot2.txt");
    fout << "Bora 90" << endl;
    fout.close();

    cout << "슬롯 2개를 저장했습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
슬롯 2개를 저장했습니다.
```

**`slot1.txt` 내용**

```text
Arin 120
```

**`slot2.txt` 내용**

```text
Bora 90
```

`open()`으로 연 뒤에도 `if (!fout)`으로 열렸는지 확인할 수 있습니다.

### 12-6 `ifstream`과 `>>`

파일에서 읽는 스트림의 타입은 **`ifstream`**입니다. input file stream을 줄인 이름이고, `ofstream`과 같은 헤더 `<fstream>`에 들어 있습니다. 여는 방법도 같습니다.

```cpp
ifstream fin("save.txt");
```

열린 뒤에는 `cin`에서 쓰던 `>>`로 값을 변수에 읽어 옵니다. `cin >> hp`가 키보드로 친 글자를 `int`로 바꿔 `hp`에 넣듯이, `fin >> hp`는 파일에 적힌 글자를 `int`로 바꿔 `hp`에 넣습니다.

**읽을 파일 준비하기**

읽는 예제는 프로젝트 폴더에 입력 파일이 있어야 합니다. 예제 위에 「입력 파일 `이름`」으로 표시한 내용을 다음 순서로 만들어 둡니다.

1. 솔루션 탐색기에서 프로젝트 이름을 마우스 오른쪽 버튼으로 누르고 **파일 탐색기에서 폴더 열기**를 누릅니다.
2. 열린 폴더의 빈 곳을 마우스 오른쪽 버튼으로 누르고 **새로 만들기 → 텍스트 문서**를 누릅니다.
3. 파일 이름을 표시된 이름으로 바꿉니다. 예를 들어 `save.txt`입니다. 확장자가 보이지 않는 상태라면 12-3의 방법으로 먼저 확장자를 표시합니다. 그러지 않으면 `save.txt.txt`가 만들어집니다.
4. 파일을 더블 클릭해 메모장으로 열고, 표시된 내용을 입력한 뒤 `Ctrl + S`로 저장합니다.

같은 이름의 파일이 이미 있으면 메모장으로 열어 내용만 고칩니다.

**입력 파일 `save.txt`**

```text
Arin 120
```

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("save.txt");
    if (!fin)
    {
        cout << "save.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = 0;
    fin >> name >> hp;

    cout << "이름: " << name << endl;
    cout << "HP: " << hp << endl;
    cout << "피해 20을 입은 뒤: " << hp - 20 << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
HP: 120
피해 20을 입은 뒤: 100
```

- `fin >> name >> hp;`는 파일의 첫 낱말 `Arin`을 `name`에, 그다음 `120`을 `hp`에 넣습니다.
- `hp - 20`이 100으로 계산됩니다. 파일에 글자 `1`, `2`, `0`으로 적혀 있던 것이 `int` 값 120으로 바뀌어 들어왔기 때문입니다.
- 읽는다고 파일 내용이 바뀌지는 않습니다. 다시 실행해도 같은 결과가 나옵니다.

**`>>`가 값을 나누는 기준**

`>>`는 `cin`에서와 마찬가지로 공백, 탭, 줄바꿈을 건너뛰고 다음 값을 읽습니다. 값 사이가 빈칸 하나든 여러 줄이든 결과가 같습니다.

**입력 파일 `hero.txt`**

```text
Bora
   7      90
0.35
```

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("hero.txt");
    if (!fin)
    {
        cout << "hero.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int level = 0;
    int hp = 0;
    double critRate = 0.0;
    fin >> name >> level >> hp >> critRate;

    cout << name << " Lv." << level << " HP " << hp << " 치명타 " << critRate << endl;
    return 0;
}
```

**실행 결과**

```text
Bora Lv.7 HP 90 치명타 0.35
```

값의 종류는 받는 변수의 자료형이 정합니다. `string`이면 낱말 하나, `int`면 정수, `double`이면 실수를 읽습니다. 그래서 파일에 쓴 순서와 읽는 순서, 자료형이 서로 맞아야 합니다.

| 쓸 때 | 읽을 때 |
|---|---|
| `fout << name << ' ' << level << ' ' << hp << endl;` | `fin >> name >> level >> hp;` |

쓸 때는 값 사이에 빈칸이나 줄바꿈을 직접 넣어야 합니다. `fout << level << hp;`처럼 붙여 쓰면 파일에 `790`이 적히고, 읽을 때 7과 90으로 나눌 방법이 없습니다.

**읽을 파일이 없을 때**

`ofstream`은 없는 파일을 새로 만들지만 `ifstream`은 만들지 않습니다. 읽을 파일이 없으면 열기에 실패합니다. 12-4와 같은 방법으로 확인합니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string path = "slot9.txt";

    ifstream fin(path);
    if (!fin)
    {
        cout << path << " 파일이 없습니다. 새 게임으로 시작합니다." << endl;
        return 0;
    }

    string name;
    int hp = 0;
    fin >> name >> hp;
    cout << name << " HP " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
slot9.txt 파일이 없습니다. 새 게임으로 시작합니다.
```

저장 파일이 없는 것은 처음 실행할 때 늘 생기는 일입니다. 오류로 끝내지 않고 새 게임으로 이어 가도록 만들 수 있습니다.

**자료형이 맞지 않을 때**

정수를 읽을 자리에 글자가 있으면 `cin`에서와 똑같이 입력 실패 상태가 됩니다. HP 자리에 `abc`가 적힌 파일을 읽어 봅니다.

**입력 파일 `broken.txt`**

```text
Arin abc 15
```

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("broken.txt");
    if (!fin)
    {
        cout << "broken.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = -1;
    int attack = -1;
    fin >> name >> hp >> attack;

    cout << "name: " << name << endl;
    cout << "hp: " << hp << endl;
    cout << "attack: " << attack << endl;
    cout << boolalpha << "fail: " << fin.fail() << endl;
    return 0;
}
```

**실행 결과**

```text
name: Arin
hp: 0
attack: -1
fail: true
```

- `name`은 정상으로 읽혔습니다.
- `hp`를 읽을 차례에 `abc`가 있어 읽기에 실패했습니다. 실패한 변수에는 0이 들어가고 스트림은 실패 상태가 됩니다.
- 실패 상태의 스트림은 그 뒤의 `>>`를 모두 무시합니다. `attack`은 읽히지 않고 처음 값 -1 그대로입니다. 파일의 `15`는 읽은 적이 없습니다.
- `fin.fail()`이 `true`입니다. `cin.fail()`과 같은 함수입니다.

읽은 값을 쓰기 전에 읽기가 성공했는지 확인하려면 읽는 식 자체를 조건으로 씁니다. Chapter 04의 `if (cin >> n)`과 같은 모양입니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("broken.txt");
    if (!fin)
    {
        cout << "broken.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = 0;
    int attack = 0;

    if (fin >> name >> hp >> attack)
    {
        cout << name << " HP " << hp << " 공격력 " << attack << endl;
    }
    else
    {
        cout << "저장 파일의 형식이 잘못되었습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
저장 파일의 형식이 잘못되었습니다.
```

값 세 개를 모두 읽었을 때만 조건이 참입니다. 하나라도 실패하면 `else`로 갑니다.

### 12-7 파일 끝까지 읽기

몬스터 목록처럼 같은 모양의 줄이 여러 개 있는 파일은 줄 수를 미리 알 수 없습니다. 읽기가 성공하는 동안 반복하면 파일 끝에서 저절로 멈춥니다. Chapter 05의 `while (cin >> x)`를 파일 스트림에 그대로 씁니다.

**입력 파일 `monsters.txt`**

```text
Slime 30 5
Goblin 45 8
Orc 80 12
Dragon 300 30
```

한 줄은 이름, HP, 공격력 순서입니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("monsters.txt");
    if (!fin)
    {
        cout << "monsters.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = 0;
    int attack = 0;
    int count = 0;

    while (fin >> name >> hp >> attack)
    {
        count++;
        cout << count << ". " << name << " HP " << hp << " 공격력 " << attack << endl;
    }

    cout << "모두 " << count << "마리" << endl;
    return 0;
}
```

**실행 결과**

```text
1. Slime HP 30 공격력 5
2. Goblin HP 45 공격력 8
3. Orc HP 80 공격력 12
4. Dragon HP 300 공격력 30
모두 4마리
```

`while (fin >> name >> hp >> attack)`은 다음 순서로 동작합니다.

```text
① 값 세 개를 읽어 본다
② 세 개를 모두 읽었으면 조건이 참 → 몸체 실행 → ①로
③ 더 읽을 것이 없어 실패하면 조건이 거짓 → 반복 끝
```

- 네 번은 읽기에 성공해 몸체가 실행됩니다.
- 다섯 번째에는 파일에 남은 값이 없어 읽기에 실패하고 반복이 끝납니다. 몸체는 읽기에 성공했을 때만 실행됩니다.
- 파일에 줄을 더 적으면 코드를 고치지 않아도 그만큼 더 읽습니다.

**읽은 값을 `vector`에 모으기**

읽으면서 바로 출력하지 않고 `vector`에 담아 두면 파일을 닫은 뒤에도 자료를 쓸 수 있습니다. 같은 `monsters.txt`를 구조체의 `vector`로 읽습니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

int main()
{
    vector<Monster> monsters;

    ifstream fin("monsters.txt");
    if (!fin)
    {
        cout << "monsters.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    Monster m;
    while (fin >> m.name >> m.hp >> m.attack)
    {
        monsters.push_back(m);
    }
    fin.close();

    cout << "읽은 몬스터: " << monsters.size() << "마리" << endl;

    int totalHp = 0;
    size_t strongest = 0;
    for (size_t i = 0; i < monsters.size(); i++)
    {
        totalHp += monsters[i].hp;
        if (monsters[i].attack > monsters[strongest].attack)
        {
            strongest = i;
        }
    }

    cout << "HP 합계: " << totalHp << endl;
    cout << "공격력이 가장 높은 몬스터: " << monsters[strongest].name << endl;
    return 0;
}
```

**실행 결과**

```text
읽은 몬스터: 4마리
HP 합계: 455
공격력이 가장 높은 몬스터: Dragon
```

- `Monster m`에 한 줄을 읽고 `push_back(m)`으로 복사해 넣습니다. 다음 반복에서 `m`을 다시 읽어도 `vector` 안의 원소는 바뀌지 않습니다.
- 다 읽은 뒤에는 파일 없이 `monsters`만으로 합계와 최댓값을 구합니다.
- C에서는 배열 크기를 미리 정하고 그보다 많은 줄이 오면 멈춰야 했습니다. `vector`는 줄 수만큼 늘어납니다.

**`eof()`로 반복하면 생기는 일**

C 과정에서 `while (!feof(fp))`로 읽으면 마지막 기록이 한 번 더 처리되는 실수를 다뤘습니다. C++에서 `feof`에 해당하는 멤버 함수는 `eof()`이고, 같은 실수가 그대로 생깁니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("monsters.txt");
    if (!fin)
    {
        cout << "monsters.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = 0;
    int attack = 0;
    int count = 0;

    while (!fin.eof())
    {
        fin >> name >> hp >> attack;
        count++;
        cout << count << ". " << name << " HP " << hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1. Slime HP 30
2. Goblin HP 45
3. Orc HP 80
4. Dragon HP 300
5. Dragon HP 300
```

`monsters.txt`의 마지막 줄 끝에 줄바꿈이 있는 상태로 실행한 결과이고, `Dragon`이 두 번 나왔습니다. `eof()`는 "읽으려고 했는데 파일 끝이라 읽지 못했다"는 일이 생긴 뒤에야 `true`가 됩니다. 네 번째 줄을 읽은 직후에는 마지막 줄바꿈이 아직 남아 있어 `eof()`가 `false`입니다. 그래서 반복이 한 번 더 돌고, 다섯 번째 읽기는 실패해 변수에 이전 값이 남은 채로 출력됩니다.

| 반복 조건 | 검사하는 때 | 결과 |
|---|---|---|
| `while (!fin.eof())` | 읽기 전 | 마지막 기록이 한 번 더 처리될 수 있음 |
| `while (fin >> name >> hp >> attack)` | 읽은 직후 | 읽기에 성공한 기록만 처리 |

마지막 줄 끝에 줄바꿈이 없는 파일이라면 `eof()` 반복도 우연히 네 번만 돕니다. 파일의 모양에 따라 결과가 달라지는 코드라는 뜻입니다. 파일을 끝까지 읽는 반복문의 조건에는 읽는 식을 씁니다.

### 12-8 `getline`으로 줄 단위 읽기

`>>`는 공백에서 값을 끊습니다. `Small Potion`처럼 빈칸이 들어간 이름이나 설명 문장은 `>>` 한 번으로 읽을 수 없습니다. 한 줄을 통째로 읽으려면 Chapter 07의 `getline`을 씁니다. `cin` 자리에 파일 스트림을 넣습니다.

```cpp
getline(fin, line);
```

`getline`은 줄바꿈 문자를 만날 때까지 읽어 `line`에 넣습니다. 줄바꿈 문자는 읽어서 버리고 `line`에는 넣지 않습니다.

**입력 파일 `items.txt`**

```text
Small Potion: restores 30 HP
Elixir: restores all HP
Iron Sword: attack +10
```

먼저 `>>`와 `getline`이 같은 파일의 첫 부분을 어떻게 읽는지 비교합니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("items.txt");
    if (!fin)
    {
        cout << "items.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string word;
    fin >> word;
    cout << ">>      : [" << word << "]" << endl;

    string rest;
    getline(fin, rest);
    cout << "getline : [" << rest << "]" << endl;

    string line;
    getline(fin, line);
    cout << "getline : [" << line << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
>>      : [Small]
getline : [ Potion: restores 30 HP]
getline : [Elixir: restores all HP]
```

- `>>`는 첫 낱말 `Small`만 읽고 멈췄습니다.
- 바로 다음의 `getline`은 멈춘 곳부터 그 줄의 끝까지 읽습니다. 맨 앞의 빈칸도 그대로 들어옵니다.
- 다음 `getline`은 둘째 줄 전체를 읽습니다.

`getline`도 읽기에 성공했는지를 조건으로 쓸 수 있습니다. `while (getline(fin, line))`은 줄이 남아 있는 동안 반복합니다. 줄 번호를 붙여 출력합니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("items.txt");
    if (!fin)
    {
        cout << "items.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string line;
    int lineNumber = 0;

    while (getline(fin, line))
    {
        lineNumber++;
        cout << lineNumber << ": " << line << " (" << line.size() << "글자)" << endl;
    }

    cout << "모두 " << lineNumber << "줄" << endl;
    return 0;
}
```

**실행 결과**

```text
1: Small Potion: restores 30 HP (28글자)
2: Elixir: restores all HP (23글자)
3: Iron Sword: attack +10 (22글자)
모두 3줄
```

- 읽은 줄은 `string`이므로 `size()`, `find`, `substr` 같은 Chapter 07의 기능을 모두 쓸 수 있습니다.
- 파일 가운데에 빈 줄이 있으면 `getline`은 빈 문자열을 읽고 성공합니다. 빈 줄을 건너뛰려면 몸체에서 `if (line.empty())`로 확인합니다.

C의 `fgets`와 비교하면 다음과 같습니다.

| | C `fgets(line, size, fp)` | C++ `getline(fin, line)` |
|---|---|---|
| 담는 곳 | 크기를 정한 `char` 배열 | `string` |
| 긴 줄 | 배열 크기에서 잘림 | 줄 길이만큼 늘어남 |
| 줄 끝의 `\n` | 배열에 들어옴 | 들어오지 않음 |
| 끝까지 읽기 | `while (fgets(...) != NULL)` | `while (getline(fin, line))` |

**`>>` 다음에 `getline`을 쓸 때**

첫 줄에 개수가 있고 그 아래에 줄 단위 자료가 있는 파일은 `>>`와 `getline`을 함께 써야 합니다. 이때 Chapter 07에서 `cin`으로 겪은 문제가 파일에서도 똑같이 생깁니다.

**입력 파일 `quests.txt`**

```text
3
Defeat 5 slimes
Find the lost sword
Talk to the village chief
```

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("quests.txt");
    if (!fin)
    {
        cout << "quests.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    int count = 0;
    fin >> count;
    cout << "퀘스트 " << count << "개" << endl;

    string line;
    for (int i = 1; i <= count; i++)
    {
        getline(fin, line);
        cout << i << ": [" << line << "]" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
퀘스트 3개
1: []
2: [Defeat 5 slimes]
3: [Find the lost sword]
```

첫 번째 퀘스트가 빈 문자열이고 마지막 퀘스트는 나오지 않았습니다. `fin >> count`는 `3`만 읽고 그 뒤의 줄바꿈 문자를 남겨 둡니다. 첫 `getline`은 남아 있던 줄바꿈 문자까지만 읽어 빈 줄을 돌려줍니다.

```text
3 \n Defeat 5 slimes \n Find the lost sword \n ...
  ▲
  fin >> count 가 멈춘 곳. 첫 getline은 여기부터 \n까지, 곧 빈 문자열을 읽음
```

`>>` 다음, `getline` 앞에서 `fin.ignore`로 그 줄의 나머지를 버립니다. Chapter 05에서 `cin`에 쓴 것과 같은 문장입니다.

```cpp
#include <fstream>
#include <iostream>
#include <limits>
#include <string>
using namespace std;

int main()
{
    ifstream fin("quests.txt");
    if (!fin)
    {
        cout << "quests.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    int count = 0;
    fin >> count;
    fin.ignore(numeric_limits<streamsize>::max(), '\n');
    cout << "퀘스트 " << count << "개" << endl;

    string line;
    for (int i = 1; i <= count; i++)
    {
        getline(fin, line);
        cout << i << ": [" << line << "]" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
퀘스트 3개
1: [Defeat 5 slimes]
2: [Find the lost sword]
3: [Talk to the village chief]
```

`fin.ignore(numeric_limits<streamsize>::max(), '\n');`는 줄바꿈 문자를 만날 때까지 읽어서 버립니다. `3` 뒤에 빈칸이 더 있어도 함께 버려집니다.

### 12-9 열기 모드

**기본 동작: 지우고 새로 쓰기**

`ofstream`으로 파일을 열면 원래 내용이 지워집니다. 한 프로그램 안에서 같은 파일을 두 번 열어 확인합니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    {
        ofstream fout("memo.txt");
        fout << "first line" << endl;
        fout << "second line" << endl;
    }

    {
        ofstream fout("memo.txt");
        fout << "third line" << endl;
    }

    cout << "memo.txt를 두 번 열어 썼습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
memo.txt를 두 번 열어 썼습니다.
```

**`memo.txt` 내용**

```text
third line
```

두 번째로 열 때 앞의 두 줄이 지워졌습니다. 세이브 파일처럼 늘 최신 상태 하나만 남기면 되는 파일에는 이 동작이 맞습니다. 하지만 플레이 기록처럼 쌓여야 하는 파일에는 맞지 않습니다.

**이어 쓰기 `ios::app`**

스트림을 열 때 파일 이름 다음에 **열기 모드**를 줄 수 있습니다. `ios::app`을 주면 원래 내용을 그대로 두고 맨 끝에 이어 씁니다. app은 append(덧붙이다)를 줄인 말입니다.

```cpp
ofstream fout("log.txt", ios::app);
```

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    ofstream fout("log.txt", ios::app);
    if (!fout)
    {
        cout << "log.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    fout << "Game started" << endl;
    fout << "Arin defeated Slime" << endl;

    cout << "기록을 남겼습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
기록을 남겼습니다.
```

프로그램을 두 번 실행한 뒤의 파일입니다.

**`log.txt` 내용**

```text
Game started
Arin defeated Slime
Game started
Arin defeated Slime
```

- 처음 실행할 때는 `log.txt`가 없으므로 새로 만들어집니다.
- 두 번째 실행에서는 앞의 두 줄을 지우지 않고 그 뒤에 두 줄을 더 씁니다. 실행할 때마다 파일이 자랍니다.

**모드의 종류**

열기 모드는 `ios::` 뒤에 이름을 붙인 값입니다.

| 모드 | 뜻 |
|---|---|
| `ios::in` | 읽기용으로 연다 |
| `ios::out` | 쓰기용으로 연다 |
| `ios::trunc` | 열 때 원래 내용을 지운다 |
| `ios::app` | 쓸 때마다 파일 끝에 이어 쓴다 |
| `ios::binary` | 바이너리 모드로 연다 |

모드를 여러 개 함께 줄 때는 비트 OR 연산자 `|`로 묶습니다. C 과정에서 플래그 여러 개를 `|`로 합치던 것과 같은 방식입니다.

```cpp
ofstream fout("save.dat", ios::out | ios::binary);
```

모드를 적지 않으면 `ifstream`은 `ios::in`, `ofstream`은 `ios::out | ios::trunc`로 엽니다. C의 모드 문자열과는 다음과 같이 대응합니다.

| C 모드 문자열 | C++ | 파일이 없으면 | 원래 내용 |
|---|---|---|---|
| `"r"` | `ifstream fin(path);` | 열기 실패 | 그대로 |
| `"w"` | `ofstream fout(path);` | 새로 만듦 | 지움 |
| `"a"` | `ofstream fout(path, ios::app);` | 새로 만듦 | 그대로 두고 끝에 씀 |
| `"r+"` | `fstream file(path, ios::in \| ios::out);` | 열기 실패 | 그대로 |
| `"rb"`, `"wb"` | 위 모드에 `\| ios::binary`를 더함 | | |

`ios::binary`는 12-16에서 다룹니다.

**값을 남겨 두는 프로그램: 실행 횟수**

C 과정에서 만든 실행 횟수 프로그램을 파일 스트림으로 다시 씁니다. 파일에서 지난 횟수를 읽고, 1을 더해 같은 파일에 덮어씁니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string path = "count.txt";
    int count = 0;

    {
        ifstream fin(path);
        if (fin)
        {
            fin >> count;
        }
    }

    count++;

    {
        ofstream fout(path);
        if (!fout)
        {
            cout << path << " 파일을 열 수 없습니다." << endl;
            return 1;
        }
        fout << count << endl;
    }

    cout << count << "번째 실행입니다." << endl;
    return 0;
}
```

프로그램을 세 번 실행했을 때 세 번째 실행의 결과입니다.

**실행 결과**

```text
3번째 실행입니다.
```

**`count.txt` 내용**

```text
3
```

- 처음 실행할 때는 `count.txt`가 없어 `fin`이 열리지 않습니다. `if (fin)`이 거짓이므로 읽지 않고 `count`는 0으로 남습니다. 파일이 없는 것을 오류로 다루지 않고 "처음 실행"으로 다룹니다.
- 읽는 블록이 끝나면 `fin`이 닫힙니다. 그 뒤에 같은 파일을 `ofstream`으로 열어 새 값 하나만 남깁니다.
- 두 번째 실행부터는 파일에 든 값을 읽어 1씩 늘립니다.

**읽기와 쓰기를 함께 하는 `fstream`**

**`fstream`**은 한 스트림으로 읽기와 쓰기를 모두 할 수 있는 타입입니다. 모드에 `ios::in | ios::out`을 줍니다. 이 모드는 원래 내용을 지우지 않으며, 파일이 없으면 열기에 실패합니다. 실행 횟수 프로그램을 `fstream` 하나로 다시 씁니다.

**입력 파일 `count.txt`**

```text
9
```

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    fstream file("count.txt", ios::in | ios::out);
    if (!file)
    {
        cout << "count.txt 파일이 없습니다." << endl;
        return 1;
    }

    int count = 0;
    file >> count;
    count++;

    file.clear();
    file.seekp(0);
    file << count << endl;

    cout << count << "번째 실행입니다." << endl;
    return 0;
}
```

**실행 결과**

```text
10번째 실행입니다.
```

**`count.txt` 내용**

```text
10
```

- `file >> count;`로 9를 읽습니다. 읽고 나면 스트림의 위치는 `9` 뒤에 있습니다.
- `file.clear();`는 읽다가 파일 끝에 닿아 생겼을 수 있는 실패 상태를 지웁니다. `cin.clear()`와 같은 함수입니다.
- `file.seekp(0);`은 쓰는 위치를 파일 맨 앞으로 옮깁니다. 그 뒤에 쓴 `10`이 원래 있던 `9` 자리부터 덮어씁니다. 파일 위치를 옮기는 방법은 12-16에서 다룹니다.
- 덮어쓰는 방식이므로 새 내용이 원래 내용보다 짧으면 뒤쪽에 원래 글자가 남습니다. 텍스트 파일 전체를 고칠 때는 앞의 예처럼 모두 읽은 뒤 `ofstream`으로 새로 쓰는 쪽이 안전합니다.

### 12-10 스트림 상태

스트림은 지금까지의 읽기와 쓰기가 잘 되었는지를 상태로 기억합니다. 12-4의 `if (!fout)`과 12-7의 `while (fin >> ...)`은 모두 이 상태를 본 것입니다. 상태를 직접 묻는 멤버 함수는 다음과 같습니다.

| 멤버 함수 | `true`가 되는 때 |
|---|---|
| `good()` | 아무 문제가 없을 때 |
| `eof()` | 읽다가 파일 끝에 닿았을 때 |
| `fail()` | 열기에 실패했거나, 값을 읽지 못했을 때 |
| `clear()` | 상태를 묻는 함수가 아니라, 상태를 문제 없음으로 되돌리는 함수 |

`if (fin)`은 `!fin.fail()`과 같고, `if (!fin)`은 `fin.fail()`과 같습니다.

값 두 개가 든 파일에서 세 번 읽으면서 상태가 어떻게 바뀌는지 출력합니다. 파일은 프로그램이 직접 만듭니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    {
        ofstream fout("nums.txt");
        fout << "10 20\n";
    }

    ifstream fin("nums.txt");
    int value = 0;

    cout << boolalpha;
    cout << "연 직후    good " << fin.good() << ", eof " << fin.eof() << ", fail " << fin.fail() << endl;

    fin >> value;
    cout << "1번째 읽기 good " << fin.good() << ", eof " << fin.eof() << ", fail " << fin.fail() << ", 값 " << value << endl;

    fin >> value;
    cout << "2번째 읽기 good " << fin.good() << ", eof " << fin.eof() << ", fail " << fin.fail() << ", 값 " << value << endl;

    fin >> value;
    cout << "3번째 읽기 good " << fin.good() << ", eof " << fin.eof() << ", fail " << fin.fail() << ", 값 " << value << endl;
    return 0;
}
```

**실행 결과**

```text
연 직후    good true, eof false, fail false
1번째 읽기 good true, eof false, fail false, 값 10
2번째 읽기 good true, eof false, fail false, 값 20
3번째 읽기 good false, eof true, fail true, 값 20
```

- 두 번째 읽기까지는 문제가 없습니다. 20을 읽은 뒤에도 `eof()`는 `false`입니다. 아직 파일 끝을 넘어 읽으려 한 적이 없기 때문입니다.
- 세 번째 읽기에서 값을 찾다가 파일 끝에 닿았습니다. `eof()`와 `fail()`이 함께 `true`가 됩니다. 값은 읽히지 않아 `value`는 20 그대로입니다. 12-7에서 `Dragon`이 두 번 출력된 까닭이 이것입니다.

같은 프로그램에서 파일 내용만 `"10 abc\n"`으로 바꿔 두 번 읽으면 상태가 다르게 나옵니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    {
        ofstream fout("nums.txt");
        fout << "10 abc\n";
    }

    ifstream fin("nums.txt");
    int value = 0;

    cout << boolalpha;
    fin >> value;
    cout << "1번째 읽기 good " << fin.good() << ", eof " << fin.eof() << ", fail " << fin.fail() << ", 값 " << value << endl;

    fin >> value;
    cout << "2번째 읽기 good " << fin.good() << ", eof " << fin.eof() << ", fail " << fin.fail() << ", 값 " << value << endl;
    return 0;
}
```

**실행 결과**

```text
1번째 읽기 good true, eof false, fail false, 값 10
2번째 읽기 good false, eof false, fail true, 값 0
```

두 번째 읽기는 정수 자리에 `abc`가 있어 실패했습니다. `fail()`은 `true`이지만 `eof()`는 `false`입니다. 파일에는 아직 읽지 않은 내용이 남아 있습니다.

| 읽기가 실패한 뒤의 상태 | 뜻 |
|---|---|
| `eof()`가 `true` | 파일 끝까지 다 읽었다 |
| `eof()`가 `false` | 형식이 틀린 곳에서 멈췄다 |

**끝까지 읽었는지 확인하기**

`while (fin >> ...)` 반복은 파일이 끝났을 때도, 형식이 틀린 줄을 만났을 때도 똑같이 끝납니다. 반복이 끝난 뒤 `eof()`를 보면 둘을 구분할 수 있습니다.

**입력 파일 `monsters.txt`**

```text
Slime 30
Goblin 45
Orc abc
Dragon 300
```

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("monsters.txt");
    if (!fin)
    {
        cout << "monsters.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = 0;
    int count = 0;

    while (fin >> name >> hp)
    {
        count++;
    }

    cout << count << "마리를 읽었습니다." << endl;
    if (fin.eof())
    {
        cout << "파일을 끝까지 읽었습니다." << endl;
    }
    else
    {
        cout << count + 1 << "번째 기록의 형식이 잘못되었습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
2마리를 읽었습니다.
3번째 기록의 형식이 잘못되었습니다.
```

셋째 줄의 `abc`를 `Orc 80`의 `80`으로 고친 파일로 다시 실행합니다.

**입력 파일 `monsters.txt`**

```text
Slime 30
Goblin 45
Orc 80
Dragon 300
```

**실행 결과**

```text
4마리를 읽었습니다.
파일을 끝까지 읽었습니다.
```

`eof()` 확인이 없었다면 첫 번째 파일에서 `Dragon`을 읽지 못한 것을 모른 채 2마리만으로 게임을 진행했을 것입니다.

**잘못된 줄을 건너뛰고 계속 읽기**

실패 상태의 스트림은 더 읽지 못합니다. 계속 읽으려면 Chapter 05의 입력 검증에서 한 것처럼 `clear()`로 상태를 되돌리고 `ignore`로 문제의 줄을 버립니다.

```cpp
#include <fstream>
#include <iostream>
#include <limits>
#include <string>
using namespace std;

int main()
{
    ifstream fin("monsters.txt");
    if (!fin)
    {
        cout << "monsters.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string name;
    int hp = 0;
    int count = 0;
    int record = 0;

    while (true)
    {
        record++;
        if (fin >> name >> hp)
        {
            count++;
            cout << name << " HP " << hp << endl;
        }
        else if (fin.eof())
        {
            break;
        }
        else
        {
            cout << record << "번째 기록을 건너뜁니다." << endl;
            fin.clear();
            fin.ignore(numeric_limits<streamsize>::max(), '\n');
        }
    }

    cout << "읽은 몬스터: " << count << "마리" << endl;
    return 0;
}
```

**입력 파일 `monsters.txt`**

```text
Slime 30
Goblin 45
Orc abc
Dragon 300
```

**실행 결과**

```text
Slime HP 30
Goblin HP 45
3번째 기록을 건너뜁니다.
Dragon HP 300
읽은 몬스터: 3마리
```

- 읽기에 성공하면 기록을 처리합니다.
- 실패했고 `eof()`가 `true`이면 파일이 끝난 것이므로 반복을 끝냅니다.
- 실패했는데 `eof()`가 `false`이면 형식 오류입니다. `clear()`로 실패 상태를 지우고, `ignore`로 그 줄의 남은 부분 `abc`와 줄바꿈을 버린 뒤 다음 줄부터 다시 읽습니다.
- `clear()` 없이 `ignore`만 부르면 실패 상태라서 `ignore`도 무시됩니다. 순서는 `clear()` 다음에 `ignore`입니다.

줄마다 값의 개수까지 확인하려면 한 줄을 통째로 읽은 뒤 그 줄을 나누는 쪽이 정확합니다. 그 방법이 12-11입니다.

### 12-11 `istringstream`

`while (fin >> name >> count >> price)`는 줄을 구분하지 않습니다. `>>`에게 줄바꿈은 빈칸과 같기 때문입니다. 어떤 줄에 값이 하나 빠져 있으면 다음 줄의 첫 값이 그 자리로 당겨져 읽힙니다.

```text
Potion 3 50        → name "Potion", count 3, price 50
Elixir 200         → name "Elixir", count 200, price ← 다음 줄의 "Sword"를 읽으려다 실패
Sword 1 300
```

줄마다 값이 제대로 들어 있는지 확인하려면 순서를 둘로 나눕니다. 먼저 `getline`으로 한 줄을 `string`에 읽고, 그 `string` 안에서 다시 값을 나눕니다. 문자열 안에서 `>>`를 쓰게 해 주는 것이 **`istringstream`**입니다. input string stream을 줄인 이름이고, 헤더 `<sstream>`에 들어 있습니다. `istringstream`처럼 파일이나 콘솔 대신 문자열에 이어진 스트림을 **문자열 스트림**이라고 합니다.

```text
cin  >> name >> count;      키보드에서 읽음
fin  >> name >> count;      파일에서 읽음
iss  >> name >> count;      string 안의 글자에서 읽음
```

변수를 만들 때 괄호 안에 읽을 문자열을 줍니다.

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main()
{
    string line = "Potion 3 50";

    istringstream iss(line);
    string name;
    int count = 0;
    int price = 0;
    iss >> name >> count >> price;

    cout << "이름: " << name << endl;
    cout << "개수: " << count << endl;
    cout << "가격: " << price << endl;
    cout << "합계: " << count * price << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Potion
개수: 3
가격: 50
합계: 150
```

- `iss`는 `line`의 내용을 복사해 가지고, 앞에서부터 `>>`로 값을 내줍니다. `line` 자체는 바뀌지 않습니다.
- `count * price`가 계산됩니다. 문자열 `"3"`과 `"50"`이 `int`로 바뀌어 들어왔습니다.
- 문자열의 끝이 이 스트림의 "파일 끝"입니다. 값을 다 읽은 뒤 더 읽으려 하면 실패 상태가 됩니다. `fail()`, `eof()`도 파일 스트림과 똑같이 동작합니다.

**파일을 줄 단위로 읽어 나누기**

파일에서 한 줄을 읽고, 그 줄로 `istringstream`을 만들어 값을 꺼냅니다. 값 세 개를 모두 읽지 못한 줄은 줄 번호와 함께 알려 주고 넘어갑니다.

**입력 파일 `inventory.txt`**

```text
Potion 3 50
Elixir 200
Sword 1 300

Shield 2 abc
```

```cpp
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("inventory.txt");
    if (!fin)
    {
        cout << "inventory.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string line;
    int lineNumber = 0;
    int total = 0;

    while (getline(fin, line))
    {
        lineNumber++;
        if (line.empty())
        {
            continue;
        }

        istringstream iss(line);
        string name;
        int count = 0;
        int price = 0;

        if (!(iss >> name >> count >> price))
        {
            cout << lineNumber << "번째 줄 형식 오류: " << line << endl;
            continue;
        }

        cout << name << " x" << count << " = " << count * price << endl;
        total += count * price;
    }

    cout << "합계: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
Potion x3 = 150
2번째 줄 형식 오류: Elixir 200
Sword x1 = 300
5번째 줄 형식 오류: Shield 2 abc
합계: 450
```

- `istringstream iss(line);`을 반복문 안에서 만들므로 줄마다 새 스트림이 생깁니다. 앞 줄에서 실패했어도 다음 줄은 깨끗한 상태에서 시작합니다. `clear()`와 `ignore`가 필요 없습니다.
- 둘째 줄은 값이 두 개뿐이라 `price`를 읽다가 문자열 끝에 닿아 실패합니다. 다음 줄의 `Sword`가 당겨져 읽히는 일은 없습니다. `iss`가 가진 것은 그 한 줄뿐이기 때문입니다.
- 넷째 줄은 빈 줄이라 건너뜁니다. 줄 번호는 빈 줄도 세므로 `Shield` 줄이 5번째로 보고됩니다.
- `!(iss >> name >> count >> price)`는 바깥 괄호가 필요합니다. `!`가 `>>`보다 먼저 계산되기 때문입니다.

| 방법 | 줄 구분 | 형식이 틀린 줄 |
|---|---|---|
| `while (fin >> a >> b >> c)` | 하지 않음 | 그 자리에서 멈춤. 줄 번호를 알기 어려움 |
| `getline` 뒤 `istringstream` | 함 | 그 줄만 버리고 계속. 줄 번호를 알 수 있음 |

**문장을 낱말로 나누기**

값의 개수를 모를 때는 `while (iss >> word)`로 문자열이 끝날 때까지 읽습니다. Chapter 07에서 `find`와 `substr`로 하던 일이 세 줄로 줄어듭니다.

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    string command = "use   potion on Arin";

    istringstream iss(command);
    vector<string> words;
    string word;
    while (iss >> word)
    {
        words.push_back(word);
    }

    cout << "낱말 " << words.size() << "개" << endl;
    for (size_t i = 0; i < words.size(); i++)
    {
        cout << i << ": " << words[i] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
낱말 4개
0: use
1: potion
2: on
3: Arin
```

`use`와 `potion` 사이에 빈칸이 세 개 있어도 `>>`가 모두 건너뜁니다.

### 12-12 구분자로 나누기

`Small Potion`처럼 이름에 빈칸이 들어가면 빈칸으로 값을 나눌 수 없습니다. 이럴 때는 값 사이에 쉼표를 넣어 `Small Potion,50,3`처럼 저장합니다. 값을 쉼표로 구분한 텍스트 형식을 CSV라고 하고, 엑셀 같은 표 프로그램도 이 형식을 읽고 씁니다.

`getline`은 세 번째 인자로 구분 문자를 받습니다. 줄바꿈 대신 그 문자를 만날 때까지 읽습니다.

```cpp
getline(iss, token, ',');
```

구분 문자는 `','`처럼 작은따옴표로 쓴 `char` 하나입니다. 읽은 내용에 구분 문자는 들어가지 않습니다.

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main()
{
    string line = "Small Potion,50,3";

    istringstream iss(line);
    string token;
    int index = 0;

    while (getline(iss, token, ','))
    {
        cout << index << ": [" << token << "]" << endl;
        index++;
    }
    return 0;
}
```

**실행 결과**

```text
0: [Small Potion]
1: [50]
2: [3]
```

- 첫 `getline`은 첫 쉼표 앞까지 `Small Potion`을 읽습니다. 가운데 빈칸은 구분 문자가 아니므로 그대로 들어옵니다.
- 마지막 `3` 뒤에는 쉼표가 없습니다. `getline`은 문자열 끝까지 읽어 `3`을 돌려줍니다.
- 그다음 `getline`은 읽을 것이 없어 실패하고 반복이 끝납니다.

**문자열을 숫자로 바꾸기**

`getline`으로 읽은 조각은 모두 `string`입니다. 숫자로 쓰려면 Chapter 07의 `stoi`로 바꿉니다. CSV 한 줄을 구조체로 바꾸는 함수를 만듭니다.

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price = 0;
    int count = 0;
};

Item ParseItem(const string& line)
{
    istringstream iss(line);
    string priceText;
    string countText;

    Item item;
    getline(iss, item.name, ',');
    getline(iss, priceText, ',');
    getline(iss, countText, ',');
    item.price = stoi(priceText);
    item.count = stoi(countText);
    return item;
}

int main()
{
    Item item = ParseItem("Small Potion,50,3");

    cout << "이름: " << item.name << endl;
    cout << "가격: " << item.price << endl;
    cout << "개수: " << item.count << endl;
    cout << "합계: " << item.price * item.count << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Small Potion
가격: 50
개수: 3
합계: 150
```

`stoi`는 숫자로 바꿀 수 없는 문자열을 받으면 프로그램을 멈춥니다. 직접 만든 문자열에는 써도 되지만, 사람이 고칠 수 있는 파일에서 읽은 값에는 안전하지 않습니다.

**이름은 `getline`, 숫자는 `>>`**

숫자 자리를 `>>`로 읽으면 형식이 틀렸을 때 프로그램이 멈추지 않고 스트림이 실패 상태가 됩니다. 이름은 쉼표까지 `getline`으로, 숫자는 `>>`로 읽고, 숫자 사이의 쉼표는 `char` 변수 하나로 받아 냅니다.

**입력 파일 `items.csv`**

```text
Small Potion,50,3
Elixir,200,1
Iron Sword,300
Shield,abc,2
```

```cpp
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price = 0;
    int count = 0;
};

int main()
{
    ifstream fin("items.csv");
    if (!fin)
    {
        cout << "items.csv 파일을 열 수 없습니다." << endl;
        return 1;
    }

    vector<Item> items;
    string line;
    int lineNumber = 0;

    while (getline(fin, line))
    {
        lineNumber++;

        istringstream iss(line);
        Item item;
        char comma = ' ';

        if (getline(iss, item.name, ',') && (iss >> item.price >> comma >> item.count))
        {
            items.push_back(item);
        }
        else
        {
            cout << lineNumber << "번째 줄 형식 오류: " << line << endl;
        }
    }

    cout << "읽은 아이템 " << items.size() << "개" << endl;
    for (const Item& item : items)
    {
        cout << "- " << item.name << ": " << item.price << " G, " << item.count << "개" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
3번째 줄 형식 오류: Iron Sword,300
4번째 줄 형식 오류: Shield,abc,2
읽은 아이템 2개
- Small Potion: 50 G, 3개
- Elixir: 200 G, 1개
```

- `getline(iss, item.name, ',')`이 이름을 읽고 첫 쉼표를 버립니다.
- `iss >> item.price >> comma >> item.count`는 가격, 쉼표 한 글자, 개수를 차례로 읽습니다. `>>`로 `char`를 읽으면 글자 하나를 읽습니다.
- 두 읽기를 `&&`로 묶었습니다. 이름을 읽지 못하면 뒤쪽은 실행하지 않고, 둘 다 성공했을 때만 `vector`에 넣습니다.
- 셋째 줄은 개수가 없어서, 넷째 줄은 가격 자리에 `abc`가 있어서 실패합니다. 프로그램은 멈추지 않고 줄 번호를 알려 줍니다.

파일은 `.csv`라는 확장자를 썼지만 내용은 텍스트입니다. 메모장으로 만들고 열 수 있습니다.

### 12-13 `ostringstream`

`istringstream`의 반대 방향이 **`ostringstream`**입니다. output string stream을 줄인 이름이고, `<<`로 보낸 내용을 파일이나 화면이 아니라 자기 안의 문자열에 모읍니다. 모인 문자열은 멤버 함수 `str()`로 꺼냅니다.

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";
    int hp = 95;
    int maxHp = 120;

    ostringstream oss;
    oss << name << " HP " << hp << "/" << maxHp;

    string text = oss.str();

    cout << text << endl;
    cout << "길이: " << text.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 95/120
길이: 14
```

- `oss << ...`를 실행해도 화면에는 아무것도 나오지 않습니다. 내용은 `oss` 안에 쌓입니다.
- `oss.str()`이 쌓인 내용을 `string`으로 돌려줍니다. 그 뒤로는 보통의 문자열이므로 `size()`를 쓰거나 다른 함수에 넘길 수 있습니다.

Chapter 07에서는 `to_string`과 `+`로 같은 문자열을 만들었습니다. `ostringstream`은 `cout`의 조작자를 그대로 쓸 수 있다는 점이 다릅니다.

| | `to_string`과 `+` | `ostringstream` |
|---|---|---|
| 쓰는 법 | `name + " HP " + to_string(hp)` | `oss << name << " HP " << hp` |
| 폭 맞추기, 채움 문자 | 직접 계산해야 함 | `setw`, `setfill` |
| 실수 자릿수 | 정할 수 없음 | `fixed`, `setprecision` |

**상태 줄을 만드는 함수**

출력할 내용을 문자열로 만들어 돌려주는 함수를 두면, 받은 쪽이 그 문자열을 화면에도 파일에도 보낼 수 있습니다.

```cpp
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp, int maxHp, double critRate)
        : m_name(name), m_hp(hp), m_maxHp(maxHp), m_critRate(critRate)
    {
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

    int GetMaxHp() const
    {
        return m_maxHp;
    }

    double GetCritRate() const
    {
        return m_critRate;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    double m_critRate;
};

string MakeStatusLine(const Player& player)
{
    ostringstream oss;
    oss << left << setw(6) << player.GetName()
        << "HP " << right << setw(3) << player.GetHp() << "/" << player.GetMaxHp()
        << "  Crit " << fixed << setprecision(1) << player.GetCritRate() * 100 << "%";
    return oss.str();
}

int main()
{
    Player arin("Arin", 95, 120, 0.25);
    Player bora("Bora", 7, 90, 0.125);

    cout << MakeStatusLine(arin) << endl;
    cout << MakeStatusLine(bora) << endl;

    ofstream fout("status.txt");
    fout << MakeStatusLine(arin) << endl;
    fout << MakeStatusLine(bora) << endl;
    return 0;
}
```

**실행 결과**

```text
Arin  HP  95/120  Crit 25.0%
Bora  HP   7/90  Crit 12.5%
```

**`status.txt` 내용**

```text
Arin  HP  95/120  Crit 25.0%
Bora  HP   7/90  Crit 12.5%
```

- `MakeStatusLine`은 화면도 파일도 모릅니다. 문자열만 만들어 돌려줍니다.
- `main`은 같은 문자열을 `cout`과 `fout`에 한 번씩 보냅니다. 형식을 바꾸고 싶으면 함수 한 곳만 고치면 됩니다.
- `fixed`, `setprecision(1)`은 `oss`에만 적용됩니다. 함수가 끝나면 `oss`가 사라지므로 `cout`의 설정은 그대로입니다.

**번호가 들어간 파일 이름 만들기**

세이브 슬롯처럼 번호가 붙은 파일 이름도 `ostringstream`으로 만듭니다. `setfill('0')`과 `setw(2)`로 번호를 두 자리로 맞춥니다.

```cpp
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

string MakeSlotPath(int slot)
{
    ostringstream oss;
    oss << "slot" << setfill('0') << setw(2) << slot << ".txt";
    return oss.str();
}

int main()
{
    for (int slot = 1; slot <= 3; slot++)
    {
        string path = MakeSlotPath(slot);

        ofstream fout(path);
        if (!fout)
        {
            cout << path << " 파일을 열 수 없습니다." << endl;
            return 1;
        }
        fout << "Slot " << slot << endl;

        cout << path << " 저장" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
slot01.txt 저장
slot02.txt 저장
slot03.txt 저장
```

**`slot02.txt` 내용**

```text
Slot 2
```

`ofstream fout(path);`가 반복문 안에 있으므로 반복 한 번이 끝날 때마다 파일이 닫히고, 다음 반복에서 새 파일이 열립니다.

### 12-14 객체 저장하고 불러오기

**스트림을 함수에 넘기기**

저장하는 코드를 함수로 나누려면 열려 있는 스트림을 함수에 넘겨야 합니다. 값으로 받는 매개변수를 써 봅니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

void WriteMonster(ofstream out, const string& name, int hp)
{
    out << name << ' ' << hp << endl;
}

int main()
{
    ofstream fout("monsters.txt");
    WriteMonster(fout, "Slime", 30);
    return 0;
}
```

**컴파일 오류**

```text
error C2280: 'std::basic_ofstream<char,std::char_traits<char>>::basic_ofstream(const std::basic_ofstream<char,std::char_traits<char>> &)': 삭제된 함수를 참조하려고 합니다.
```

메시지가 길지만 뜻은 "`ofstream`을 복사하는 함수는 쓸 수 없게 막혀 있다"입니다. 값으로 넘기면 인자가 매개변수로 복사되는데, 스트림은 복사할 수 없습니다. 스트림 객체 하나는 열린 파일 하나와 그 파일의 현재 위치, 버퍼를 맡고 있습니다. 복사본이 생기면 두 객체가 같은 파일을 제각각 쓰고 닫게 되므로 표준 라이브러리가 복사를 금지해 두었습니다. Chapter 10의 `unique_ptr`를 복사할 수 없던 것과 같은 까닭입니다.

스트림은 참조로 넘깁니다. 쓰거나 읽으면 스트림의 상태와 위치가 바뀌므로 `const`가 아닌 참조입니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

void WriteMonster(ofstream& out, const string& name, int hp)
{
    out << name << ' ' << hp << endl;
}

int main()
{
    ofstream fout("monsters.txt");
    if (!fout)
    {
        cout << "monsters.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    WriteMonster(fout, "Slime", 30);
    WriteMonster(fout, "Goblin", 45);

    cout << "2마리를 썼습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
2마리를 썼습니다.
```

**`monsters.txt` 내용**

```text
Slime 30
Goblin 45
```

두 번의 호출이 같은 `fout`에 이어서 씁니다. 함수 안의 `out`은 `main`의 `fout`을 가리키는 다른 이름입니다.

| 매개변수 | 결과 |
|---|---|
| `ofstream out` | 오류 C2280. 스트림은 복사할 수 없음 |
| `ofstream& out` | 호출한 쪽의 스트림에 그대로 씀 |
| `ifstream& in` | 호출한 쪽의 스트림에서 이어서 읽음 |

**`Save`와 `Load` 멤버 함수**

`private` 멤버는 클래스 밖에서 읽거나 쓸 수 없습니다. 그래서 객체를 파일에 쓰고 읽는 일은 그 클래스의 멤버 함수가 맡는 것이 자연스럽습니다. `Player`에 두 함수를 만듭니다.

- `void Save(ofstream& out) const`: 자기 멤버를 `out`에 한 줄로 씁니다. 멤버를 바꾸지 않으므로 `const` 멤버 함수입니다.
- `bool Load(ifstream& in)`: `in`에서 한 줄을 읽어 자기 멤버를 채웁니다. 성공하면 `true`, 실패하면 `false`를 돌려줍니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    Player() = default;
    Player(const string& name, int level, int hp, int maxHp, int gold)
        : m_name(name), m_level(level), m_hp(hp), m_maxHp(maxHp), m_gold(gold)
    {
    }

    void PrintStatus() const
    {
        cout << m_name << " Lv." << m_level << " HP " << m_hp << "/" << m_maxHp << " Gold " << m_gold << endl;
    }

    void Save(ofstream& out) const;
    bool Load(ifstream& in);

private:
    string m_name = "NoName";
    int m_level = 1;
    int m_hp = 100;
    int m_maxHp = 100;
    int m_gold = 0;
};

void Player::Save(ofstream& out) const
{
    out << m_name << ' ' << m_level << ' ' << m_hp << ' ' << m_maxHp << ' ' << m_gold << endl;
}

bool Player::Load(ifstream& in)
{
    string name;
    int level = 0;
    int hp = 0;
    int maxHp = 0;
    int gold = 0;

    if (!(in >> name >> level >> hp >> maxHp >> gold))
    {
        return false;
    }
    if (level < 1 || maxHp < 1 || hp < 0 || hp > maxHp || gold < 0)
    {
        return false;
    }

    m_name = name;
    m_level = level;
    m_hp = hp;
    m_maxHp = maxHp;
    m_gold = gold;
    return true;
}

int main()
{
    Player hero("Arin", 7, 95, 120, 1500);

    {
        ofstream fout("player.txt");
        if (!fout)
        {
            cout << "player.txt 파일을 열 수 없습니다." << endl;
            return 1;
        }
        hero.Save(fout);
    }

    Player loaded;
    cout << "불러오기 전: ";
    loaded.PrintStatus();

    ifstream fin("player.txt");
    if (fin && loaded.Load(fin))
    {
        cout << "불러온 뒤  : ";
        loaded.PrintStatus();
    }
    else
    {
        cout << "player.txt를 불러오지 못했습니다." << endl;
    }

    {
        ofstream fout("broken.txt");
        fout << "Bora 3 500 90 200" << endl;
    }

    ifstream bad("broken.txt");
    if (!loaded.Load(bad))
    {
        cout << "broken.txt를 불러오지 못했습니다." << endl;
    }
    cout << "실패한 뒤  : ";
    loaded.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
불러오기 전: NoName Lv.1 HP 100/100 Gold 0
불러온 뒤  : Arin Lv.7 HP 95/120 Gold 1500
broken.txt를 불러오지 못했습니다.
실패한 뒤  : Arin Lv.7 HP 95/120 Gold 1500
```

**`player.txt` 내용**

```text
Arin 7 95 120 1500
```

- `hero.Save(fout);`이 `hero`의 멤버 다섯 개를 한 줄로 씁니다. 저장 형식을 아는 곳은 `Save`와 `Load` 둘뿐입니다. 멤버가 늘어나면 이 두 함수만 고칩니다.
- `Save`가 쓰는 순서와 `Load`가 읽는 순서는 같아야 합니다. 두 함수를 나란히 두고 함께 고칩니다.
- `Load`는 먼저 지역 변수에 읽고, 읽기와 값 검사가 모두 통과한 뒤에야 멤버에 넣습니다. `broken.txt`는 HP 500이 최대 HP 90보다 커서 검사에서 걸립니다. 이때 `loaded`의 멤버는 하나도 바뀌지 않고 앞에서 불러온 `Arin`의 값 그대로입니다. 멤버에 바로 읽었다면 절반만 바뀐 객체가 남았을 것입니다.
- `if (fin && loaded.Load(fin))`은 파일이 열렸고 불러오기도 성공했을 때만 참입니다. 파일이 없으면 `&&`의 뒤쪽은 실행되지 않습니다.
- `Player loaded;`처럼 인자 없이 만들 수 있도록 기본 생성자를 `= default`로 두었습니다. 불러올 객체는 먼저 기본값으로 만들고 `Load`로 채웁니다.

`cout << player`처럼 쓰게 해 주는 연산자 오버로딩은 Chapter 17에서 다룹니다.

### 12-15 목록 저장하기

인벤토리처럼 개수가 정해지지 않은 목록을 저장할 때는 **개수를 먼저 쓰고** 그 뒤에 원소를 한 줄에 하나씩 씁니다.

```text
3                      ← 아이템 개수
Small Potion,50,3      ← 이름,가격,개수
Elixir,200,1
Iron Sword,300,1
```

개수를 먼저 적어 두면 두 가지가 좋습니다.

- 불러올 때 몇 줄을 읽어야 하는지 압니다. 같은 파일에서 목록 뒤에 다른 자료가 이어져도 목록이 어디서 끝나는지 알 수 있습니다.
- 파일이 중간에 잘렸는지 알 수 있습니다. 3개라고 적혀 있는데 두 줄뿐이면 손상된 파일입니다.

아이템 이름에는 빈칸이 들어갈 수 있으므로 한 줄은 12-12의 CSV 형식으로 씁니다. `Inventory` 클래스에 `Save`와 `Load`를 만듭니다.

```cpp
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price = 0;
    int count = 0;
};

class Inventory
{
public:
    void Add(const string& name, int price, int count)
    {
        m_items.push_back({ name, price, count });
    }

    void Print() const
    {
        cout << "아이템 " << m_items.size() << "종" << endl;
        for (const Item& item : m_items)
        {
            cout << "- " << item.name << " x" << item.count << " (" << item.price << " G)" << endl;
        }
    }

    void Save(ofstream& out) const;
    bool Load(ifstream& in);

private:
    vector<Item> m_items;
};

void Inventory::Save(ofstream& out) const
{
    out << m_items.size() << endl;
    for (const Item& item : m_items)
    {
        out << item.name << ',' << item.price << ',' << item.count << endl;
    }
}

bool Inventory::Load(ifstream& in)
{
    int size = 0;
    if (!(in >> size) || size < 0)
    {
        return false;
    }
    in.ignore(numeric_limits<streamsize>::max(), '\n');

    vector<Item> loaded;
    string line;
    for (int i = 0; i < size; i++)
    {
        if (!getline(in, line))
        {
            return false;
        }

        istringstream iss(line);
        Item item;
        char comma = ' ';
        if (!(getline(iss, item.name, ',') && (iss >> item.price >> comma >> item.count)))
        {
            return false;
        }
        if (item.price < 0 || item.count < 1)
        {
            return false;
        }
        loaded.push_back(item);
    }

    m_items = loaded;
    return true;
}

int main()
{
    Inventory bag;
    bag.Add("Small Potion", 50, 3);
    bag.Add("Elixir", 200, 1);
    bag.Add("Iron Sword", 300, 1);

    {
        ofstream fout("inventory.txt");
        if (!fout)
        {
            cout << "inventory.txt 파일을 열 수 없습니다." << endl;
            return 1;
        }
        bag.Save(fout);
    }

    Inventory loaded;
    ifstream fin("inventory.txt");
    if (fin && loaded.Load(fin))
    {
        loaded.Print();
    }
    else
    {
        cout << "inventory.txt를 불러오지 못했습니다." << endl;
    }

    {
        ofstream fout("cut.txt");
        fout << "3\nSmall Potion,50,3\nElixir,200,1\n";
    }

    Inventory other;
    ifstream cut("cut.txt");
    if (!other.Load(cut))
    {
        cout << "cut.txt를 불러오지 못했습니다." << endl;
    }
    other.Print();
    return 0;
}
```

**실행 결과**

```text
아이템 3종
- Small Potion x3 (50 G)
- Elixir x1 (200 G)
- Iron Sword x1 (300 G)
cut.txt를 불러오지 못했습니다.
아이템 0종
```

**`inventory.txt` 내용**

```text
3
Small Potion,50,3
Elixir,200,1
Iron Sword,300,1
```

`Load`는 다음 순서로 동작합니다.

1. 개수 `size`를 `>>`로 읽습니다. 읽지 못했거나 음수이면 실패입니다.
2. `ignore`로 개수 뒤의 줄바꿈을 버립니다. 버리지 않으면 첫 `getline`이 빈 줄을 읽습니다.
3. `size`번 반복하면서 한 줄을 읽고, `istringstream`으로 이름, 가격, 개수로 나눕니다. 줄이 모자라거나 형식이 틀리거나 값이 범위를 벗어나면 실패입니다.
4. 읽은 아이템은 지역 변수 `loaded`에 모읍니다. 모든 줄이 통과한 뒤에만 `m_items = loaded;`로 바꿉니다.

`cut.txt`는 3개라고 적혀 있지만 두 줄뿐입니다. 세 번째 `getline`이 실패해 `Load`가 `false`를 돌려주고, `other`는 처음의 빈 상태 그대로입니다. 두 줄만 든 반쪽짜리 인벤토리가 만들어지지 않습니다.

`Save`의 `out << m_items.size()`는 `size_t` 값을 그대로 씁니다. `Load`에서는 음수 검사를 하려고 `int`로 읽었습니다.

**여러 객체를 한 파일에**

`Save`와 `Load`가 파일 이름이 아니라 스트림을 받도록 만든 까닭은 한 파일에 여러 객체를 이어서 쓸 수 있기 때문입니다. `Player::Save(fout)` 다음에 `Inventory::Save(fout)`을 부르면 한 파일에 플레이어 한 줄과 인벤토리가 차례로 들어갑니다. 읽을 때도 같은 순서로 `Load`를 부르면 됩니다. 12-18의 세이브 시스템이 이 방법을 씁니다.

### 12-16 바이너리 모드와 `write`/`read`, 파일 위치

지금까지 만든 파일은 모두 텍스트 파일입니다. `fout << 9800`은 정수 9800을 글자 `9`, `8`, `0`, `0`으로 바꿔 4바이트를 씁니다. 메모장으로 열어 읽을 수 있지만, 읽을 때마다 글자를 다시 숫자로 바꿔야 하고 값에 따라 차지하는 길이가 달라집니다.

바이너리 파일은 메모리에 있는 바이트를 변환 없이 그대로 씁니다. `int`는 값이 얼마든 4바이트입니다. C 과정에서 `fwrite`와 `fread`로 하던 일이고, 파일 스트림에서는 멤버 함수 **`write`**와 **`read`**가 맡습니다.

| | 텍스트 파일 | 바이너리 파일 |
|---|---|---|
| 쓰는 법 | `fout << value` | `out.write(주소, 바이트 수)` |
| 읽는 법 | `fin >> value`, `getline` | `in.read(주소, 바이트 수)` |
| `int` 9800의 크기 | 글자 4개, 4바이트 | 4바이트 |
| `int` 1234567890의 크기 | 글자 10개, 10바이트 | 4바이트 |
| 메모장으로 보기 | 읽을 수 있음 | 깨진 글자로 보임 |
| 기록 하나의 크기 | 값에 따라 다름 | 늘 같음 |

**구조체 하나 쓰고 읽기**

점수 기록을 담는 구조체를 바이너리 파일에 씁니다. 이름은 `string`이 아니라 `char` 배열입니다. 그 까닭은 이 절의 끝에서 다룹니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

struct ScoreRecord
{
    char name[16];
    int score;
    int stage;
};

int main()
{
    ScoreRecord record = { "Arin", 9800, 7 };

    {
        ofstream out("score.bin", ios::binary);
        if (!out)
        {
            cout << "score.bin 파일을 열 수 없습니다." << endl;
            return 1;
        }
        out.write(reinterpret_cast<const char*>(&record), sizeof(record));
    }

    ScoreRecord loaded = {};
    ifstream in("score.bin", ios::binary);
    if (!in)
    {
        cout << "score.bin 파일을 열 수 없습니다." << endl;
        return 1;
    }
    in.read(reinterpret_cast<char*>(&loaded), sizeof(loaded));
    if (!in)
    {
        cout << "기록을 읽지 못했습니다." << endl;
        return 1;
    }

    cout << "sizeof(ScoreRecord): " << sizeof(ScoreRecord) << endl;
    cout << loaded.name << " " << loaded.score << "점 스테이지 " << loaded.stage << endl;
    return 0;
}
```

**실행 결과**

```text
sizeof(ScoreRecord): 24
Arin 9800점 스테이지 7
```

`write` 한 줄을 나눠 보면 다음과 같습니다.

```text
out.write( reinterpret_cast<const char*>(&record) , sizeof(record) );
                          │                 │              │
                          │                 │              └─ 쓸 바이트 수: 24
                          │                 └─ record가 있는 메모리의 주소
                          └─ 그 주소를 "char가 줄지어 있는 곳"으로 보게 하는 캐스트
```

- `write`의 첫 인자는 `const char*`입니다. "이 주소부터 바이트를 읽어서 써라"는 뜻입니다. `&record`의 타입은 `ScoreRecord*`라서 그대로는 넘길 수 없고, Chapter 03의 `reinterpret_cast`로 포인터 타입을 바꿉니다. 메모리의 내용은 바뀌지 않고 보는 방법만 바뀝니다.
- 둘째 인자는 바이트 수입니다. `sizeof(record)`는 16 + 4 + 4 = 24입니다.
- `read`는 반대로 파일에서 24바이트를 읽어 `loaded`가 있는 메모리에 채웁니다. 메모리를 고쳐 쓰므로 `const`가 없는 `char*`로 캐스트합니다.
- 24바이트를 다 읽지 못하면 스트림이 실패 상태가 됩니다. `read` 다음의 `if (!in)`이 그것을 확인합니다.
- `score.bin`은 정확히 24바이트입니다. 메모장으로 열면 `Arin` 뒤로 알아볼 수 없는 글자가 보입니다.

스트림을 열 때 `ios::binary`를 붙입니다. 붙이지 않으면 텍스트 모드로 열리고, Windows의 텍스트 모드는 값이 10인 바이트를 쓸 때 13과 10 두 바이트로 바꿉니다. 10은 줄바꿈 문자 `\n`의 값이기 때문입니다. 점수가 마침 10이면 파일이 1바이트 늘어나 그 뒤의 자료가 모두 어긋납니다. `write`와 `read`를 쓰는 스트림은 언제나 `ios::binary`로 엽니다.

| C | C++ |
|---|---|
| `fopen("score.bin", "wb")` | `ofstream out("score.bin", ios::binary);` |
| `fopen("score.bin", "rb")` | `ifstream in("score.bin", ios::binary);` |
| `fwrite(&record, sizeof(record), 1, fp)` | `out.write(reinterpret_cast<const char*>(&record), sizeof(record));` |
| `fread(&record, sizeof(record), 1, fp)` | `in.read(reinterpret_cast<char*>(&record), sizeof(record));` |

C의 `fwrite`는 `void *`를 받아서 캐스트가 필요 없었습니다. C++의 `write`는 `const char*`만 받으므로 캐스트를 적어야 합니다.

**기록 여러 개 쓰고 읽기**

배열 전체를 한 번에 쓸 수 있습니다. 배열 이름은 첫 원소의 주소이고 `sizeof(배열)`은 배열 전체의 바이트 수입니다. 읽을 때는 기록 하나 크기씩 읽기를 반복합니다.

```cpp
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;

struct ScoreRecord
{
    char name[16];
    int score;
    int stage;
};

int main()
{
    ScoreRecord records[4] =
    {
        { "Arin", 9800, 7 },
        { "Bora", 12400, 9 },
        { "Cody", 10, 1 },
        { "Dana", 7350, 5 }
    };

    {
        ofstream out("scores.bin", ios::binary);
        if (!out)
        {
            cout << "scores.bin 파일을 열 수 없습니다." << endl;
            return 1;
        }
        out.write(reinterpret_cast<const char*>(records), sizeof(records));
    }

    ifstream in("scores.bin", ios::binary);
    if (!in)
    {
        cout << "scores.bin 파일을 열 수 없습니다." << endl;
        return 1;
    }

    vector<ScoreRecord> loaded;
    ScoreRecord record = {};
    while (in.read(reinterpret_cast<char*>(&record), sizeof(record)))
    {
        loaded.push_back(record);
    }

    cout << "읽은 기록: " << loaded.size() << "개" << endl;
    for (const ScoreRecord& r : loaded)
    {
        cout << r.name << " " << r.score << "점 스테이지 " << r.stage << endl;
    }
    return 0;
}
```

**실행 결과**

```text
읽은 기록: 4개
Arin 9800점 스테이지 7
Bora 12400점 스테이지 9
Cody 10점 스테이지 1
Dana 7350점 스테이지 5
```

- `sizeof(records)`는 24 × 4 = 96입니다. `write` 한 번으로 기록 네 개가 모두 들어갑니다.
- `while (in.read(...))`는 `while (fin >> x)`와 같은 모양입니다. 24바이트를 온전히 읽었을 때만 참이고, 파일 끝에서 거짓이 됩니다.
- `Cody`의 점수는 10입니다. `ios::binary`로 열었으므로 값 10인 바이트도 그대로 쓰이고 읽힙니다.

**파일 위치: `seekg`와 `tellg`**

스트림은 다음에 읽을 곳을 파일 맨 앞에서부터의 바이트 수로 기억합니다. 읽을 때마다 읽은 만큼 뒤로 갑니다. C의 `ftell`과 `fseek`처럼 이 위치를 알아내고 옮길 수 있습니다.

| C | C++ | 하는 일 |
|---|---|---|
| `ftell(fp)` | `in.tellg()` | 지금 읽는 위치를 돌려줌 |
| `fseek(fp, n, SEEK_SET)` | `in.seekg(n, ios::beg)` | 맨 앞에서 n바이트 뒤로 |
| `fseek(fp, n, SEEK_CUR)` | `in.seekg(n, ios::cur)` | 지금 위치에서 n바이트 뒤로 |
| `fseek(fp, n, SEEK_END)` | `in.seekg(n, ios::end)` | 맨 끝에서 n바이트 뒤로 |
| `rewind(fp)` | `in.seekg(0)` | 맨 앞으로 |

이름 끝의 g는 get, 곧 읽는 쪽을 뜻합니다. 쓰는 스트림에는 이름 끝이 p인 `seekp`와 `tellp`가 있고 쓰는 법은 같습니다. p는 put입니다. 12-9의 `file.seekp(0);`이 이것입니다.

바이너리 파일은 기록 하나의 크기가 늘 같으므로 위치 계산으로 두 가지를 할 수 있습니다.

- 맨 끝으로 간 뒤 위치를 물으면 그 값이 파일 크기입니다. 파일 크기를 기록 크기로 나누면 기록 개수입니다.
- N번째 기록은 `N × 기록 크기` 위치에서 시작합니다. 앞의 기록을 읽지 않고 그곳으로 바로 갈 수 있습니다.

```text
위치   0          24         48         72         96
       ├──────────┼──────────┼──────────┼──────────┤
       │ 0번 Arin │ 1번 Bora │ 2번 Cody │ 3번 Dana │
       └──────────┴──────────┴──────────┴──────────┘
                             ▲
                             seekg(2 * 24, ios::beg)
```

앞의 프로그램이 만든 `scores.bin`을 읽습니다.

```cpp
#include <fstream>
#include <iostream>
using namespace std;

struct ScoreRecord
{
    char name[16];
    int score;
    int stage;
};

int main()
{
    ifstream in("scores.bin", ios::binary);
    if (!in)
    {
        cout << "scores.bin 파일을 열 수 없습니다." << endl;
        return 1;
    }

    in.seekg(0, ios::end);
    long long fileSize = in.tellg();
    long long count = fileSize / sizeof(ScoreRecord);
    cout << "파일 크기: " << fileSize << "바이트" << endl;
    cout << "기록 개수: " << count << "개" << endl;

    ScoreRecord record = {};

    int index = 2;
    in.seekg(index * sizeof(ScoreRecord), ios::beg);
    in.read(reinterpret_cast<char*>(&record), sizeof(record));
    cout << index << "번 기록: " << record.name << " " << record.score << "점" << endl;
    cout << "읽은 뒤의 위치: " << in.tellg() << endl;

    in.seekg(0);
    in.read(reinterpret_cast<char*>(&record), sizeof(record));
    cout << "0번 기록: " << record.name << " " << record.score << "점" << endl;
    return 0;
}
```

**실행 결과**

```text
파일 크기: 96바이트
기록 개수: 4개
2번 기록: Cody 10점
읽은 뒤의 위치: 72
0번 기록: Arin 9800점
```

- `seekg(0, ios::end)`로 맨 끝에 간 뒤의 `tellg()`가 96입니다. 96 ÷ 24 = 4개입니다.
- `tellg()`가 돌려주는 값은 `int`보다 큰 정수 타입이라 `long long` 변수에 받았습니다. `int`에 받으면 경고 C4244가 나옵니다.
- `seekg(2 * 24, ios::beg)`로 48번 위치에 가서 한 기록을 읽으면 2번 기록 `Cody`가 나옵니다. 읽고 나면 위치는 24만큼 늘어 72입니다.
- `seekg(0)`으로 맨 앞에 돌아가 0번 기록을 다시 읽습니다.

파일 끝까지 읽어 스트림이 실패 상태가 된 뒤에는 위치를 옮기기 전에 `in.clear();`를 먼저 부릅니다. 실패 상태의 스트림은 `seekg`도 무시하기 때문입니다.

텍스트 파일은 줄마다 길이가 달라 "N번째 줄"의 위치를 계산할 수 없습니다. 위치 이동은 기록 크기가 같은 바이너리 파일에서 씁니다.

**`string`이나 `vector`가 든 구조체는 쓰면 안 된다**

`write`는 객체가 차지한 메모리를 그대로 씁니다. 구조체 안에 `string`이 있으면 어떻게 되는지, 이름이 100글자인 몬스터를 써서 확인합니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

struct MonsterData
{
    string name;
    int hp = 0;
    int attack = 0;
};

int main()
{
    MonsterData boss;
    for (int i = 0; i < 100; i++)
    {
        boss.name += 'A';
    }
    boss.hp = 300;
    boss.attack = 30;

    {
        ofstream out("boss.bin", ios::binary);
        out.write(reinterpret_cast<const char*>(&boss), sizeof(boss));
    }

    ifstream in("boss.bin", ios::binary);
    in.seekg(0, ios::end);

    cout << "이름의 글자 수: " << boss.name.size() << endl;
    cout << "sizeof(MonsterData): " << sizeof(MonsterData) << endl;
    cout << "파일 크기: " << in.tellg() << "바이트" << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
이름의 글자 수: 100
sizeof(MonsterData): 48
파일 크기: 48바이트
```

`sizeof(MonsterData)`는 Debug 구성에서 48, Release 구성에서 40으로 구성에 따라 다릅니다. 어느 쪽이든 이름 100글자가 들어갈 수 없는 크기입니다. 파일에 이름은 들어가지 않았습니다.

`string` 객체는 글자를 자기 안에 두지 않습니다. 글자는 힙에 따로 있고, 객체 안에는 그 힙 메모리를 가리키는 포인터와 길이가 들어 있습니다. Chapter 10의 동적 할당을 `string`이 안에서 하고 있는 것입니다.

```text
boss (스택)                              힙
┌──────────────────────────┐           ┌──────────────────────┐
│ name: 포인터 ────────────┼──────────▶│ AAAAAAAA ... (100자)  │
│       길이 100           │           └──────────────────────┘
│ hp: 300                  │
│ attack: 30               │           write는 왼쪽 상자만 파일에 씀
└──────────────────────────┘
```

`write`가 파일에 쓴 것은 왼쪽 상자, 곧 포인터 값과 길이와 숫자 두 개입니다. 프로그램을 다시 실행해 이 파일을 `read`로 읽으면 `name` 안에 지난 실행의 주소가 들어갑니다. 그 주소에는 이제 아무것도 없으므로, `name`을 출력하거나 객체가 사라질 때 프로그램이 비정상 종료합니다. `vector`도 원소를 힙에 두므로 똑같습니다.

| 구조체의 멤버 | `write`/`read` |
|---|---|
| `int`, `double`, `char`, `bool` 같은 기본 자료형 | 쓸 수 있음 |
| `char name[16]` 같은 고정 크기 배열 | 쓸 수 있음 |
| `string`, `vector`, 포인터, 스마트 포인터 | 쓰면 안 됨 |

`string`이나 `vector`가 든 객체는 12-14와 12-15처럼 멤버를 하나씩 텍스트로 저장합니다.

### 12-17 `<filesystem>`

파일 스트림은 파일의 내용을 읽고 씁니다. 파일이 있는지 확인하고, 지우고, 폴더를 만드는 일은 헤더 **`<filesystem>`**의 함수가 맡습니다.

이 헤더는 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

`<filesystem>`의 함수는 `std::filesystem`이라는 네임스페이스 안에 있어서 `std::filesystem::exists`처럼 이름이 깁니다. 다음 한 줄을 적어 두면 `fs::exists`로 줄여 쓸 수 있습니다.

```cpp
namespace fs = std::filesystem;
```

이 문장은 `std::filesystem`에 `fs`라는 짧은 이름을 붙입니다. 네임스페이스에 이름을 붙이는 문법은 Chapter 24에서 다룹니다.

| 함수 | 하는 일 | 돌려주는 값 |
|---|---|---|
| `fs::exists(path)` | 파일이나 폴더가 있는지 확인 | `bool` |
| `fs::file_size(path)` | 파일 크기 | 바이트 수 |
| `fs::remove(path)` | 파일 삭제 | 지웠으면 `true`, 지울 것이 없었으면 `false` |
| `fs::create_directory(path)` | 폴더 만들기 | 만들었으면 `true`, 이미 있었으면 `false` |
| `fs::current_path()` | 작업 디렉터리 | 경로 |

`path` 자리에는 문자열 리터럴이나 `string`을 넘깁니다.

**있는지 확인하고, 크기를 재고, 지우기**

```cpp
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
using namespace std;
namespace fs = std::filesystem;

int main()
{
    string path = "temp_save.txt";

    cout << boolalpha;
    cout << "만들기 전 exists: " << fs::exists(path) << endl;

    {
        ofstream fout(path);
        fout << "Arin 120" << endl;
    }

    cout << "만든 뒤 exists: " << fs::exists(path) << endl;
    cout << "file_size: " << fs::file_size(path) << "바이트" << endl;

    cout << "remove 첫 번째: " << fs::remove(path) << endl;
    cout << "remove 두 번째: " << fs::remove(path) << endl;
    cout << "지운 뒤 exists: " << fs::exists(path) << endl;
    return 0;
}
```

**실행 결과**

```text
만들기 전 exists: false
만든 뒤 exists: true
file_size: 10바이트
remove 첫 번째: true
remove 두 번째: false
지운 뒤 exists: false
```

- `fs::exists`는 파일을 열지 않고 있는지만 확인합니다.
- `Arin 120`은 8글자인데 크기는 10바이트입니다. 텍스트 모드에서는 줄바꿈 하나가 파일에 2바이트로 쓰이기 때문입니다.
- `fs::remove`는 파일을 지우고 `true`를 돌려줍니다. 이미 없는 파일을 지우려 하면 아무 일도 하지 않고 `false`를 돌려줍니다.
- `fs::remove`로 지운 파일은 휴지통으로 가지 않고 바로 사라집니다.
- `fs::file_size`는 없는 파일에 부르면 프로그램이 멈춥니다. `fs::exists`로 먼저 확인합니다.
- 열려 있는 파일은 지울 수 없습니다. 위 프로그램은 블록이 끝나 `fout`이 닫힌 뒤에 지웁니다.

**작업 디렉터리 확인하기**

파일이 생각한 곳에 생기지 않을 때 `fs::current_path()`를 출력하면 프로그램이 어느 폴더를 기준으로 삼는지 바로 알 수 있습니다. 돌려주는 값은 경로를 담는 타입이고, 뒤에 `.string()`을 붙이면 `string`이 됩니다.

```cpp
#include <filesystem>
#include <iostream>
using namespace std;
namespace fs = std::filesystem;

int main()
{
    cout << "작업 디렉터리: " << fs::current_path().string() << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
작업 디렉터리: C:\Users\student\source\repos\CppStudy\CppStudy
```

Visual Studio에서 `Ctrl + F5`로 실행하면 12-3의 프로젝트 폴더가 나옵니다.

**폴더 만들기**

12-4에서 `saves/slot1.txt`는 `saves` 폴더가 없어서 열리지 않았습니다. `fs::create_directory`로 폴더를 먼저 만들면 열립니다.

```cpp
#include <filesystem>
#include <fstream>
#include <iostream>
using namespace std;
namespace fs = std::filesystem;

int main()
{
    cout << boolalpha;
    cout << "폴더를 새로 만들었는가: " << fs::create_directory("saves") << endl;

    ofstream fout("saves/slot1.txt");
    if (!fout)
    {
        cout << "saves/slot1.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }
    fout << "Arin 120" << endl;

    cout << "saves/slot1.txt에 저장했습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
폴더를 새로 만들었는가: true
saves/slot1.txt에 저장했습니다.
```

**`saves/slot1.txt` 내용**

```text
Arin 120
```

두 번째 실행부터는 폴더가 이미 있으므로 첫 줄이 `false`로 나오고 저장은 똑같이 됩니다. 폴더가 있든 없든 저장하기 전에 `fs::create_directory`를 한 번 부르면 됩니다.

**저장 파일이 있을 때만 이어하기 보이기**

`fs::exists`의 가장 흔한 쓰임은 메뉴입니다. 저장 파일이 없으면 이어하기를 보이지 않습니다.

```cpp
#include <filesystem>
#include <iostream>
#include <string>
using namespace std;
namespace fs = std::filesystem;

int main()
{
    string path = "save.txt";
    bool hasSave = fs::exists(path);

    cout << "1. 새 게임" << endl;
    if (hasSave)
    {
        cout << "2. 이어하기" << endl;
    }
    cout << "0. 종료" << endl;
    return 0;
}
```

프로젝트 폴더에 `save.txt`가 없을 때의 결과입니다.

**실행 결과**

```text
1. 새 게임
0. 종료
```

`save.txt`를 만들어 두고 다시 실행합니다.

**입력 파일 `save.txt`**

```text
Arin 120
```

**실행 결과**

```text
1. 새 게임
2. 이어하기
0. 종료
```

`ifstream`으로 열어 보고 `if (!fin)`으로 확인해도 파일이 있는지 알 수 있습니다. 내용을 읽을 것이 아니라 있는지만 알고 싶을 때는 `fs::exists`가 뜻이 분명합니다.

### 12-18 종합: 세이브 시스템

플레이어와 인벤토리를 한 파일에 저장하고 불러오는 프로그램입니다. 다음 기능을 함께 씁니다.

| 기능 | 쓰인 곳 |
|---|---|
| `ofstream`, `ifstream`, 열기 실패 확인 | `Player::Save`, `Player::Load` |
| 스트림을 참조로 넘기기 | `Inventory::Save`, `Inventory::Load` |
| 개수를 먼저 쓰는 목록 형식, `getline`과 `istringstream` | `Inventory` |
| 읽기 실패와 값 검사, 실패하면 객체를 바꾸지 않기 | 두 `Load` |
| `fs::exists`, `fs::remove` | 메뉴 |

저장 파일의 첫 줄에는 `SAVE`라는 표시와 형식 버전 번호를 씁니다. 불러올 때 이 줄부터 확인하면 다른 파일을 저장 파일로 잘못 읽거나, 형식이 달라진 옛 저장 파일을 읽는 일을 막을 수 있습니다.

```text
SAVE 1                 ← 표시와 버전
Arin 3 120 260         ← 이름 레벨 HP 골드
3                      ← 아이템 개수
Small Potion,3         ← 이름,개수
Wooden Sword,1
Slime Jelly,2
```

```cpp
#include <filesystem>
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>
using namespace std;
namespace fs = std::filesystem;

const string SavePath = "save.txt";
const int SaveVersion = 1;

struct Item
{
    string name;
    int count = 0;
};

class Inventory
{
public:
    void Clear()
    {
        m_items.clear();
    }

    void Add(const string& name, int count)
    {
        m_items.push_back({ name, count });
    }

    void Print() const
    {
        for (const Item& item : m_items)
        {
            cout << "  " << item.name << " x" << item.count << endl;
        }
    }

    void Save(ofstream& out) const
    {
        out << m_items.size() << endl;
        for (const Item& item : m_items)
        {
            out << item.name << ',' << item.count << endl;
        }
    }

    bool Load(ifstream& in)
    {
        int size = 0;
        if (!(in >> size) || size < 0)
        {
            return false;
        }
        in.ignore(numeric_limits<streamsize>::max(), '\n');

        vector<Item> loaded;
        string line;
        for (int i = 0; i < size; i++)
        {
            if (!getline(in, line))
            {
                return false;
            }
            istringstream iss(line);
            Item item;
            if (!(getline(iss, item.name, ',') && (iss >> item.count)) || item.count < 1)
            {
                return false;
            }
            loaded.push_back(item);
        }
        m_items = loaded;
        return true;
    }

private:
    vector<Item> m_items;
};

class Player
{
public:
    void StartNew(const string& name)
    {
        m_name = name;
        m_level = 1;
        m_hp = 120;
        m_gold = 100;
        m_bag.Clear();
        m_bag.Add("Small Potion", 3);
        m_bag.Add("Wooden Sword", 1);
    }

    void Hunt()
    {
        m_level++;
        m_gold += 80;
        m_bag.Add("Slime Jelly", m_level);
        cout << "슬라임을 사냥했습니다. 레벨 +1, 골드 +80" << endl;
    }

    void Print() const
    {
        cout << m_name << " Lv." << m_level << " HP " << m_hp << " Gold " << m_gold << endl;
        m_bag.Print();
    }

    bool Save(const string& path) const
    {
        ofstream out(path);
        if (!out)
        {
            return false;
        }
        out << "SAVE " << SaveVersion << endl;
        out << m_name << ' ' << m_level << ' ' << m_hp << ' ' << m_gold << endl;
        m_bag.Save(out);
        return out.good();
    }

    bool Load(const string& path)
    {
        ifstream in(path);
        string tag;
        int version = 0;
        if (!(in >> tag >> version) || tag != "SAVE" || version != SaveVersion)
        {
            return false;
        }

        string name;
        int level = 0;
        int hp = 0;
        int gold = 0;
        if (!(in >> name >> level >> hp >> gold) || level < 1 || hp < 0 || gold < 0)
        {
            return false;
        }

        Inventory bag;
        if (!bag.Load(in))
        {
            return false;
        }

        m_name = name;
        m_level = level;
        m_hp = hp;
        m_gold = gold;
        m_bag = bag;
        return true;
    }

private:
    string m_name = "NoName";
    int m_level = 1;
    int m_hp = 120;
    int m_gold = 0;
    Inventory m_bag;
};

int main()
{
    Player player;
    bool playing = false;

    while (true)
    {
        bool hasSave = fs::exists(SavePath);

        cout << "[1 새 게임]";
        if (hasSave)
        {
            cout << " [2 이어하기]";
        }
        if (playing)
        {
            cout << " [3 사냥] [4 저장]";
        }
        if (hasSave)
        {
            cout << " [5 저장 파일 삭제]";
        }
        cout << " [0 종료]" << endl;
        cout << "선택: ";

        int choice = 0;
        if (!(cin >> choice) || choice == 0)
        {
            break;
        }

        if (choice == 1)
        {
            string name;
            cout << "이름: ";
            cin >> name;
            player.StartNew(name);
            playing = true;
            player.Print();
        }
        else if (choice == 2 && hasSave)
        {
            if (player.Load(SavePath))
            {
                playing = true;
                cout << "불러왔습니다." << endl;
                player.Print();
            }
            else
            {
                cout << "저장 파일이 손상되어 불러올 수 없습니다." << endl;
            }
        }
        else if (choice == 3 && playing)
        {
            player.Hunt();
            player.Print();
        }
        else if (choice == 4 && playing)
        {
            if (player.Save(SavePath))
            {
                cout << "저장했습니다." << endl;
            }
            else
            {
                cout << "저장하지 못했습니다." << endl;
            }
        }
        else if (choice == 5 && hasSave)
        {
            fs::remove(SavePath);
            cout << "저장 파일을 지웠습니다." << endl;
        }
        else
        {
            cout << "지금은 고를 수 없는 메뉴입니다." << endl;
        }
        cout << endl;
    }

    cout << "게임을 종료합니다." << endl;
    return 0;
}
```

저장 파일이 없는 상태에서 처음 실행해 `1`, `Arin`, `3`, `3`, `4`, `0`을 차례로 입력한 결과입니다.

**실행 결과**

```text
[1 새 게임] [0 종료]
선택: 1
이름: Arin
Arin Lv.1 HP 120 Gold 100
  Small Potion x3
  Wooden Sword x1

[1 새 게임] [3 사냥] [4 저장] [0 종료]
선택: 3
슬라임을 사냥했습니다. 레벨 +1, 골드 +80
Arin Lv.2 HP 120 Gold 180
  Small Potion x3
  Wooden Sword x1
  Slime Jelly x2

[1 새 게임] [3 사냥] [4 저장] [0 종료]
선택: 3
슬라임을 사냥했습니다. 레벨 +1, 골드 +80
Arin Lv.3 HP 120 Gold 260
  Small Potion x3
  Wooden Sword x1
  Slime Jelly x2
  Slime Jelly x3

[1 새 게임] [3 사냥] [4 저장] [0 종료]
선택: 4
저장했습니다.

[1 새 게임] [2 이어하기] [3 사냥] [4 저장] [5 저장 파일 삭제] [0 종료]
선택: 0
게임을 종료합니다.
```

**`save.txt` 내용**

```text
SAVE 1
Arin 3 120 260
4
Small Potion,3
Wooden Sword,1
Slime Jelly,2
Slime Jelly,3
```

- 처음에는 저장 파일이 없어 `[2 이어하기]`와 `[5 저장 파일 삭제]`가 보이지 않습니다. `4`로 저장한 다음부터 메뉴에 나타납니다. 메뉴를 그릴 때마다 `fs::exists`로 다시 확인하기 때문입니다.
- `Player::Save`가 파일을 열어 표시 줄과 플레이어 줄을 쓰고, 같은 스트림 `out`을 `m_bag.Save(out)`에 넘겨 인벤토리를 이어서 씁니다.
- `Save`의 마지막 줄 `return out.good();`은 쓰는 동안 문제가 없었을 때만 `true`를 돌려줍니다.

프로그램을 다시 실행해 `2`, `3`, `4`, `0`을 입력합니다.

**실행 결과**

```text
[1 새 게임] [2 이어하기] [5 저장 파일 삭제] [0 종료]
선택: 2
불러왔습니다.
Arin Lv.3 HP 120 Gold 260
  Small Potion x3
  Wooden Sword x1
  Slime Jelly x2
  Slime Jelly x3

[1 새 게임] [2 이어하기] [3 사냥] [4 저장] [5 저장 파일 삭제] [0 종료]
선택: 3
슬라임을 사냥했습니다. 레벨 +1, 골드 +80
Arin Lv.4 HP 120 Gold 340
  Small Potion x3
  Wooden Sword x1
  Slime Jelly x2
  Slime Jelly x3
  Slime Jelly x4

[1 새 게임] [2 이어하기] [3 사냥] [4 저장] [5 저장 파일 삭제] [0 종료]
선택: 4
저장했습니다.

[1 새 게임] [2 이어하기] [3 사냥] [4 저장] [5 저장 파일 삭제] [0 종료]
선택: 0
게임을 종료합니다.
```

지난 실행에서 끝난 상태 그대로 레벨 3에서 이어집니다. 변수는 프로그램이 끝날 때 사라졌지만 파일에 남은 값으로 객체를 다시 만들었습니다.

저장 파일이 손상된 경우를 확인합니다. 메모장으로 `save.txt`를 열어 아이템 개수는 4로 둔 채 아이템 줄을 하나만 남깁니다.

**입력 파일 `save.txt`**

```text
SAVE 1
Arin 4 120 340
4
Small Potion,3
```

실행해 `2`, `5`, `0`을 입력합니다.

**실행 결과**

```text
[1 새 게임] [2 이어하기] [5 저장 파일 삭제] [0 종료]
선택: 2
저장 파일이 손상되어 불러올 수 없습니다.

[1 새 게임] [2 이어하기] [5 저장 파일 삭제] [0 종료]
선택: 5
저장 파일을 지웠습니다.

[1 새 게임] [0 종료]
선택: 0
게임을 종료합니다.
```

- `Inventory::Load`가 두 번째 아이템 줄을 읽다가 파일 끝에 닿아 `false`를 돌려주고, `Player::Load`도 `false`를 돌려줍니다. 프로그램은 멈추지 않고 안내문을 보인 뒤 메뉴로 돌아갑니다.
- `Player::Load`는 모든 값을 지역 변수와 지역 객체 `bag`에 읽은 뒤 마지막에 멤버로 옮깁니다. 실패하면 `player`는 바뀌지 않으므로 `playing`도 `false`로 남아 사냥과 저장 메뉴가 나타나지 않습니다.
- `5`로 파일을 지우면 다음 메뉴에서 이어하기가 사라집니다.
- 첫 줄을 `SAVE 2`로 바꾸거나 `SAVE`를 다른 낱말로 바꿔도 같은 안내문이 나옵니다. 버전 번호는 저장 형식을 바꿀 때 `SaveVersion`과 함께 올립니다.

## 연습문제

입력 파일이 있는 문제는 12-6의 방법으로 프로젝트 폴더에 그 파일을 먼저 만듭니다. 입력 예는 키보드로 넣는 값입니다. 출력 파일은 프로그램을 실행한 뒤 프로젝트 폴더에 생기는 파일의 내용입니다.

### 쉬움

#### 1. 세 줄 쓰기

`party.txt`에 파티원 세 명의 이름과 HP를 한 줄에 한 명씩 쓰고, 화면에 `3명을 저장했습니다.`를 출력하세요. 파티원은 `Arin 120`, `Bora 90`, `Cody 150`입니다.

**입력 예**

없음

**출력 예**

```text
3명을 저장했습니다.
```

**출력 파일 `party.txt`**

```text
Arin 120
Bora 90
Cody 150
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
using namespace std;

int main()
{
    ofstream fout("party.txt");
    if (!fout)
    {
        cout << "party.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    fout << "Arin " << 120 << endl;
    fout << "Bora " << 90 << endl;
    fout << "Cody " << 150 << endl;

    cout << "3명을 저장했습니다." << endl;
    return 0;
}
```

`fout`으로 보낸 내용은 파일에, `cout`으로 보낸 내용은 화면에 나옵니다.

</details>

#### 2. 열기 실패 알리기

없는 폴더 `data` 안의 `config.txt`를 쓰기용으로 열어 보고, 열리지 않으면 `data/config.txt 파일을 열 수 없습니다.`를 출력한 뒤 `return 1;`로 끝내세요. 열렸다면 `volume 70`을 쓰고 `저장했습니다.`를 출력합니다. 프로젝트 폴더에 `data` 폴더가 없는 상태에서 실행합니다.

**입력 예**

없음

**출력 예**

```text
data/config.txt 파일을 열 수 없습니다.
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string path = "data/config.txt";

    ofstream fout(path);
    if (!fout)
    {
        cout << path << " 파일을 열 수 없습니다." << endl;
        return 1;
    }

    fout << "volume 70" << endl;
    cout << "저장했습니다." << endl;
    return 0;
}
```

`ofstream`은 파일은 만들지만 폴더는 만들지 않습니다. 확인하지 않으면 아무것도 저장되지 않은 채 `저장했습니다.`가 출력됩니다.

</details>

#### 3. 줄 수 세기

`notes.txt`를 줄 단위로 읽어 전체 줄 수, 빈 줄 수, 내용이 있는 줄 수를 출력하세요.

**입력 파일 `notes.txt`**

```text
Buy potions

Sell the old sword
Meet Bora at the gate
```

**입력 예**

없음

**출력 예**

```text
전체: 4줄
빈 줄: 1줄
내용이 있는 줄: 3줄
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    ifstream fin("notes.txt");
    if (!fin)
    {
        cout << "notes.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    string line;
    int total = 0;
    int blank = 0;
    while (getline(fin, line))
    {
        total++;
        if (line.empty())
        {
            blank++;
        }
    }

    cout << "전체: " << total << "줄" << endl;
    cout << "빈 줄: " << blank << "줄" << endl;
    cout << "내용이 있는 줄: " << total - blank << "줄" << endl;
    return 0;
}
```

`getline`은 빈 줄도 한 줄로 읽고 빈 문자열을 돌려줍니다.

</details>

#### 4. 기록 한 줄 덧붙이기

키보드로 한 줄을 입력받아 `log.txt`의 끝에 덧붙인 다음, `log.txt` 전체를 화면에 출력하세요. 원래 있던 줄은 지워지면 안 됩니다.

**입력 파일 `log.txt`**

```text
Game started
Arin defeated Slime
```

**입력 예**

```text
Arin found a Potion
```

**출력 예**

```text
Game started
Arin defeated Slime
Arin found a Potion
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string message;
    getline(cin, message);

    {
        ofstream fout("log.txt", ios::app);
        if (!fout)
        {
            cout << "log.txt 파일을 열 수 없습니다." << endl;
            return 1;
        }
        fout << message << endl;
    }

    ifstream fin("log.txt");
    string line;
    while (getline(fin, line))
    {
        cout << line << endl;
    }
    return 0;
}
```

`ios::app`으로 열면 원래 내용 뒤에 이어 씁니다. 쓰는 부분을 블록으로 감싸 파일을 닫은 뒤에 다시 열어 읽습니다.

</details>

#### 5. 한 줄을 값으로 나누기

키보드로 `이름 HP 공격력` 한 줄을 `getline`으로 입력받아 `istringstream`으로 나눈 뒤 출력하세요. 공격력만큼 두 번 맞은 뒤의 HP도 출력합니다. 값이 세 개가 아니면 `형식이 잘못되었습니다.`를 출력합니다.

**입력 예**

```text
Goblin 45 8
```

**출력 예**

```text
이름: Goblin
HP: 45
공격력: 8
두 번 맞은 뒤 HP: 29
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main()
{
    string line;
    getline(cin, line);

    istringstream iss(line);
    string name;
    int hp = 0;
    int attack = 0;

    if (!(iss >> name >> hp >> attack))
    {
        cout << "형식이 잘못되었습니다." << endl;
        return 0;
    }

    cout << "이름: " << name << endl;
    cout << "HP: " << hp << endl;
    cout << "공격력: " << attack << endl;
    cout << "두 번 맞은 뒤 HP: " << hp - attack * 2 << endl;
    return 0;
}
```

`istringstream`은 문자열을 입력 스트림처럼 다루게 해 줍니다. `Goblin 45`처럼 값이 모자라면 `attack`을 읽다가 실패합니다.

</details>

### 보통

#### 6. 최고 점수 다섯 개

`highscores.txt`에는 점수가 높은 순서로 이름과 점수가 최대 다섯 줄 들어 있습니다. 새 이름과 점수를 입력받아 순서에 맞는 자리에 넣고, 다섯 개가 넘으면 가장 낮은 기록을 버린 뒤 같은 파일에 다시 저장하세요. 저장한 순위를 화면에도 출력합니다. 파일이 없으면 빈 목록에서 시작합니다. 점수가 같으면 먼저 있던 기록이 위입니다.

**입력 파일 `highscores.txt`**

```text
Bora 12400
Arin 9800
Dana 7350
Evan 5200
Cody 310
```

**입력 예**

```text
Finn 8000
```

**출력 예**

```text
1. Bora 12400
2. Arin 9800
3. Finn 8000
4. Dana 7350
5. Evan 5200
```

**출력 파일 `highscores.txt`**

```text
Bora 12400
Arin 9800
Finn 8000
Dana 7350
Evan 5200
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Score
{
    string name;
    int point = 0;
};

int main()
{
    string path = "highscores.txt";
    vector<Score> scores;

    {
        ifstream fin(path);
        Score s;
        while (fin >> s.name >> s.point)
        {
            scores.push_back(s);
        }
    }

    Score entry;
    cin >> entry.name >> entry.point;

    size_t pos = 0;
    while (pos < scores.size() && scores[pos].point >= entry.point)
    {
        pos++;
    }
    scores.insert(scores.begin() + pos, entry);

    while (scores.size() > 5)
    {
        scores.pop_back();
    }

    {
        ofstream fout(path);
        if (!fout)
        {
            cout << path << " 파일을 열 수 없습니다." << endl;
            return 1;
        }
        for (const Score& s : scores)
        {
            fout << s.name << ' ' << s.point << endl;
        }
    }

    for (size_t i = 0; i < scores.size(); i++)
    {
        cout << i + 1 << ". " << scores[i].name << " " << scores[i].point << endl;
    }
    return 0;
}
```

파일 전체를 `vector`로 읽고, `vector`를 고친 뒤, `ofstream`으로 파일 전체를 다시 씁니다. 텍스트 파일의 가운데에 줄을 끼워 넣는 방법은 없으므로 이 세 단계가 기본입니다. 파일이 없으면 `fin`이 열리지 않아 반복이 한 번도 돌지 않고 빈 목록으로 시작합니다.

</details>

#### 7. 아이템 목록 저장하고 불러오기

`vector<Item>`을 파일에 저장하는 함수 `bool SaveItems(const string& path, const vector<Item>& items)`와 불러오는 함수 `bool LoadItems(const string& path, vector<Item>& items)`를 만드세요. 첫 줄에 개수를 쓰고 그 아래에 `이름,가격,개수`를 한 줄에 하나씩 씁니다. `LoadItems`는 줄이 모자라거나 형식이 틀리면 `items`를 바꾸지 않고 `false`를 돌려줍니다. `main`은 아이템 세 개를 `items.txt`에 저장하고, 다른 `vector`로 불러와 목록과 전체 가치를 출력합니다.

**입력 예**

없음

**출력 예**

```text
3개를 불러왔습니다.
Small Potion: 50 G x 3
Elixir: 200 G x 1
Iron Sword: 300 G x 1
전체 가치: 650 G
```

**출력 파일 `items.txt`**

```text
3
Small Potion,50,3
Elixir,200,1
Iron Sword,300,1
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price = 0;
    int count = 0;
};

bool SaveItems(const string& path, const vector<Item>& items)
{
    ofstream out(path);
    if (!out)
    {
        return false;
    }

    out << items.size() << endl;
    for (const Item& item : items)
    {
        out << item.name << ',' << item.price << ',' << item.count << endl;
    }
    return out.good();
}

bool LoadItems(const string& path, vector<Item>& items)
{
    ifstream in(path);
    int size = 0;
    if (!(in >> size) || size < 0)
    {
        return false;
    }
    in.ignore(numeric_limits<streamsize>::max(), '\n');

    vector<Item> loaded;
    string line;
    for (int i = 0; i < size; i++)
    {
        if (!getline(in, line))
        {
            return false;
        }

        istringstream iss(line);
        Item item;
        char comma = ' ';
        if (!(getline(iss, item.name, ',') && (iss >> item.price >> comma >> item.count)))
        {
            return false;
        }
        loaded.push_back(item);
    }

    items = loaded;
    return true;
}

int main()
{
    vector<Item> items =
    {
        { "Small Potion", 50, 3 },
        { "Elixir", 200, 1 },
        { "Iron Sword", 300, 1 }
    };

    if (!SaveItems("items.txt", items))
    {
        cout << "저장하지 못했습니다." << endl;
        return 1;
    }

    vector<Item> loaded;
    if (!LoadItems("items.txt", loaded))
    {
        cout << "불러오지 못했습니다." << endl;
        return 1;
    }

    cout << loaded.size() << "개를 불러왔습니다." << endl;
    int total = 0;
    for (const Item& item : loaded)
    {
        cout << item.name << ": " << item.price << " G x " << item.count << endl;
        total += item.price * item.count;
    }
    cout << "전체 가치: " << total << " G" << endl;
    return 0;
}
```

`SaveItems` 안의 `out`은 함수가 끝날 때 닫히므로, `main`에서 곧바로 `LoadItems`를 불러도 파일에 내용이 모두 들어가 있습니다. `LoadItems`는 파일이 열리지 않았을 때도 첫 `in >> size`가 실패해 `false`를 돌려줍니다.

</details>

#### 8. 설정 파일 읽기

`config.txt`에는 `키=값` 형식의 설정이 한 줄에 하나씩 있습니다. 다음 규칙으로 읽어 출력하세요.

- 빈 줄과 `#`으로 시작하는 줄은 건너뜁니다.
- 첫 번째 `=`의 앞이 키, 뒤 전체가 값입니다.
- `=`가 없거나 키가 비어 있는 줄은 줄 번호와 함께 형식 오류로 알립니다.
- 마지막에 읽은 설정의 수를 출력하고, 키가 `volume`인 설정이 있으면 그 값을 정수로 바꿔 10을 더한 값을 출력합니다.

**입력 파일 `config.txt`**

```text
# game settings
name=Arin
volume=70

fullscreen=true
difficulty
speed=fast=2
```

**입력 예**

없음

**출력 예**

```text
name = Arin
volume = 70
fullscreen = true
6번째 줄 형식 오류: difficulty
speed = fast=2
설정 4개
볼륨을 10 올리면: 80
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

struct Setting
{
    string key;
    string value;
};

int main()
{
    ifstream fin("config.txt");
    if (!fin)
    {
        cout << "config.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    vector<Setting> settings;
    string line;
    int lineNumber = 0;

    while (getline(fin, line))
    {
        lineNumber++;
        if (line.empty() || line[0] == '#')
        {
            continue;
        }

        size_t pos = line.find('=');
        if (pos == string::npos || pos == 0)
        {
            cout << lineNumber << "번째 줄 형식 오류: " << line << endl;
            continue;
        }

        Setting s;
        s.key = line.substr(0, pos);
        s.value = line.substr(pos + 1);
        settings.push_back(s);
        cout << s.key << " = " << s.value << endl;
    }

    cout << "설정 " << settings.size() << "개" << endl;

    for (const Setting& s : settings)
    {
        if (s.key == "volume")
        {
            istringstream iss(s.value);
            int volume = 0;
            if (iss >> volume)
            {
                cout << "볼륨을 10 올리면: " << volume + 10 << endl;
            }
            else
            {
                cout << "volume의 값이 숫자가 아닙니다." << endl;
            }
        }
    }
    return 0;
}
```

줄 단위로 읽으면 주석과 빈 줄을 쉽게 거를 수 있습니다. 값을 정수로 바꿀 때 `istringstream`을 쓰면 값이 숫자가 아니어도 프로그램이 멈추지 않고 `else`로 갑니다.

</details>

### 어려움

#### 9. 세이브 슬롯 세 개

12-18의 `Player`와 `Inventory`를 써서 슬롯 세 개에 저장하고 불러오는 프로그램을 만드세요. 슬롯 N의 파일은 `slotN.txt`입니다. 메뉴 대신 다음 명령을 한 줄씩 입력받아 처리합니다.

| 명령 | 하는 일 | 출력 |
|---|---|---|
| `new 이름` | 새 게임을 시작한다 | `새 게임: 이름` |
| `hunt` | 사냥한다 | 12-18의 사냥 안내문 |
| `status` | 상태와 인벤토리를 출력한다 | 12-18과 같음 |
| `save N` | 슬롯 N에 저장한다 | `슬롯 N 저장 완료` |
| `load N` | 슬롯 N을 불러온다 | `슬롯 N 불러오기 완료`, 파일이 없으면 `슬롯 N 비어 있음`, 불러오지 못하면 `슬롯 N 손상됨` |
| `delete N` | 슬롯 N의 파일을 지운다 | `슬롯 N 삭제 완료`, 파일이 없으면 `슬롯 N 비어 있음` |
| `list` | 슬롯 세 개의 상태를 보인다 | `슬롯 N: 이름 Lv.레벨`, `슬롯 N: 비어 있음`, `슬롯 N: 손상됨` 중 하나 |
| `quit` | 끝낸다 | 없음 |

슬롯 번호가 1부터 3 사이가 아니면 `슬롯 번호는 1부터 3까지입니다.`를 출력합니다. 게임을 시작하거나 불러오기 전에 `hunt`, `status`, `save`를 입력하면 `먼저 new나 load를 하세요.`를 출력합니다. `list`는 지금 플레이 중인 `player`를 바꾸면 안 됩니다. 프로젝트 폴더에 슬롯 파일이 없는 상태에서 실행합니다.

**입력 예**

```text
hunt
new Arin
hunt
save 1
hunt
save 2
list
load 1
status
delete 2
list
load 3
save 4
quit
```

**출력 예**

```text
먼저 new나 load를 하세요.
새 게임: Arin
슬라임을 사냥했습니다. 레벨 +1, 골드 +80
슬롯 1 저장 완료
슬라임을 사냥했습니다. 레벨 +1, 골드 +80
슬롯 2 저장 완료
슬롯 1: Arin Lv.2
슬롯 2: Arin Lv.3
슬롯 3: 비어 있음
슬롯 1 불러오기 완료
Arin Lv.2 HP 120 Gold 180
  Small Potion x3
  Wooden Sword x1
  Slime Jelly x2
슬롯 2 삭제 완료
슬롯 1: Arin Lv.2
슬롯 2: 비어 있음
슬롯 3: 비어 있음
슬롯 3 비어 있음
슬롯 번호는 1부터 3까지입니다.
```

<details><summary>정답</summary>

```cpp
#include <filesystem>
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>
using namespace std;
namespace fs = std::filesystem;

const int SaveVersion = 1;
const int SlotCount = 3;

struct Item
{
    string name;
    int count = 0;
};

class Inventory
{
public:
    void Clear()
    {
        m_items.clear();
    }

    void Add(const string& name, int count)
    {
        m_items.push_back({ name, count });
    }

    void Print() const
    {
        for (const Item& item : m_items)
        {
            cout << "  " << item.name << " x" << item.count << endl;
        }
    }

    void Save(ofstream& out) const
    {
        out << m_items.size() << endl;
        for (const Item& item : m_items)
        {
            out << item.name << ',' << item.count << endl;
        }
    }

    bool Load(ifstream& in)
    {
        int size = 0;
        if (!(in >> size) || size < 0)
        {
            return false;
        }
        in.ignore(numeric_limits<streamsize>::max(), '\n');

        vector<Item> loaded;
        string line;
        for (int i = 0; i < size; i++)
        {
            if (!getline(in, line))
            {
                return false;
            }
            istringstream iss(line);
            Item item;
            if (!(getline(iss, item.name, ',') && (iss >> item.count)) || item.count < 1)
            {
                return false;
            }
            loaded.push_back(item);
        }
        m_items = loaded;
        return true;
    }

private:
    vector<Item> m_items;
};

class Player
{
public:
    const string& GetName() const
    {
        return m_name;
    }

    int GetLevel() const
    {
        return m_level;
    }

    void StartNew(const string& name)
    {
        m_name = name;
        m_level = 1;
        m_hp = 120;
        m_gold = 100;
        m_bag.Clear();
        m_bag.Add("Small Potion", 3);
        m_bag.Add("Wooden Sword", 1);
    }

    void Hunt()
    {
        m_level++;
        m_gold += 80;
        m_bag.Add("Slime Jelly", m_level);
        cout << "슬라임을 사냥했습니다. 레벨 +1, 골드 +80" << endl;
    }

    void Print() const
    {
        cout << m_name << " Lv." << m_level << " HP " << m_hp << " Gold " << m_gold << endl;
        m_bag.Print();
    }

    bool Save(const string& path) const
    {
        ofstream out(path);
        if (!out)
        {
            return false;
        }
        out << "SAVE " << SaveVersion << endl;
        out << m_name << ' ' << m_level << ' ' << m_hp << ' ' << m_gold << endl;
        m_bag.Save(out);
        return out.good();
    }

    bool Load(const string& path)
    {
        ifstream in(path);
        string tag;
        int version = 0;
        if (!(in >> tag >> version) || tag != "SAVE" || version != SaveVersion)
        {
            return false;
        }

        string name;
        int level = 0;
        int hp = 0;
        int gold = 0;
        if (!(in >> name >> level >> hp >> gold) || level < 1 || hp < 0 || gold < 0)
        {
            return false;
        }

        Inventory bag;
        if (!bag.Load(in))
        {
            return false;
        }

        m_name = name;
        m_level = level;
        m_hp = hp;
        m_gold = gold;
        m_bag = bag;
        return true;
    }

private:
    string m_name = "NoName";
    int m_level = 1;
    int m_hp = 120;
    int m_gold = 0;
    Inventory m_bag;
};

string MakeSlotPath(int slot)
{
    ostringstream oss;
    oss << "slot" << slot << ".txt";
    return oss.str();
}

void PrintSlotList()
{
    for (int slot = 1; slot <= SlotCount; slot++)
    {
        string path = MakeSlotPath(slot);
        cout << "슬롯 " << slot << ": ";

        if (!fs::exists(path))
        {
            cout << "비어 있음" << endl;
            continue;
        }

        Player preview;
        if (preview.Load(path))
        {
            cout << preview.GetName() << " Lv." << preview.GetLevel() << endl;
        }
        else
        {
            cout << "손상됨" << endl;
        }
    }
}

int main()
{
    Player player;
    bool playing = false;
    string command;

    while (cin >> command)
    {
        if (command == "quit")
        {
            break;
        }
        else if (command == "new")
        {
            string name;
            cin >> name;
            player.StartNew(name);
            playing = true;
            cout << "새 게임: " << name << endl;
        }
        else if (command == "list")
        {
            PrintSlotList();
        }
        else if (command == "hunt" || command == "status")
        {
            if (!playing)
            {
                cout << "먼저 new나 load를 하세요." << endl;
            }
            else if (command == "hunt")
            {
                player.Hunt();
            }
            else
            {
                player.Print();
            }
        }
        else if (command == "save" || command == "load" || command == "delete")
        {
            int slot = 0;
            cin >> slot;
            if (slot < 1 || slot > SlotCount)
            {
                cout << "슬롯 번호는 1부터 " << SlotCount << "까지입니다." << endl;
                continue;
            }
            string path = MakeSlotPath(slot);

            if (command == "save")
            {
                if (!playing)
                {
                    cout << "먼저 new나 load를 하세요." << endl;
                }
                else if (player.Save(path))
                {
                    cout << "슬롯 " << slot << " 저장 완료" << endl;
                }
                else
                {
                    cout << "슬롯 " << slot << " 저장 실패" << endl;
                }
            }
            else if (!fs::exists(path))
            {
                cout << "슬롯 " << slot << " 비어 있음" << endl;
            }
            else if (command == "load")
            {
                if (player.Load(path))
                {
                    playing = true;
                    cout << "슬롯 " << slot << " 불러오기 완료" << endl;
                }
                else
                {
                    cout << "슬롯 " << slot << " 손상됨" << endl;
                }
            }
            else
            {
                fs::remove(path);
                cout << "슬롯 " << slot << " 삭제 완료" << endl;
            }
        }
        else
        {
            cout << "알 수 없는 명령: " << command << endl;
        }
    }
    return 0;
}
```

- `Player`와 `Inventory`는 12-18과 같고, 슬롯 목록에 쓸 `GetName`과 `GetLevel`만 더했습니다. `Save`와 `Load`가 파일 이름을 받으므로 슬롯마다 다른 이름을 넘기기만 하면 됩니다.
- `MakeSlotPath`가 번호로 파일 이름을 만듭니다. 파일 이름을 만드는 곳이 하나라서 저장, 불러오기, 삭제, 목록이 늘 같은 파일을 봅니다.
- `PrintSlotList`는 지역 객체 `preview`에 불러와 이름과 레벨만 꺼냅니다. `player`는 건드리지 않습니다.
- `load`와 `delete`는 파일이 있는지 `fs::exists`로 먼저 확인합니다. 파일이 없는 것과 파일이 손상된 것을 구분해 알리기 위해서입니다.
- `load`가 실패하면 `Player::Load`가 멤버를 바꾸지 않으므로 하던 게임이 그대로 남습니다.

</details>

#### 10. 전투 기록 분석기

`battle_log.txt`에는 전투 중에 남긴 기록이 한 줄에 하나씩 있습니다. `공격자 hits 대상 for 피해량` 모양의 줄만 공격 기록이고, 나머지 줄은 세기만 하고 넘어갑니다. 공격자별로 공격 횟수, 총 피해량, 평균 피해량, 가장 큰 한 방을 집계해 `report.txt`에 표로 쓰세요. 공격자는 기록에 처음 나온 순서대로 적고, 마지막 줄에는 총 피해량이 가장 큰 공격자를 적습니다. 평균은 소수 첫째 자리까지 씁니다.

화면에는 전체 줄 수, 공격 기록 수, 그 밖의 줄 수를 출력한 뒤 `report.txt`를 다시 읽어 그대로 출력합니다. 표를 쓰는 부분은 `void WriteReport(ofstream& out, const vector<DamageStat>& stats)` 함수로 만듭니다.

**입력 파일 `battle_log.txt`**

```text
Arin hits Slime for 15
Slime hits Arin for 5
Bora hits Slime for 22
Arin uses Potion
Arin hits Goblin for 15
Bora hits Goblin for 44
Goblin hits Bora for 8
Arin hits Goblin for 30
Dragon appears
```

**입력 예**

없음

**출력 예**

```text
전체 9줄, 공격 기록 7줄, 그 밖의 줄 2줄
Name        Hits  Total    Avg   Max
Arin           3     60   20.0    30
Slime          1      5    5.0     5
Bora           2     66   33.0    44
Goblin         1      8    8.0     8
Top: Bora (66)
```

**출력 파일 `report.txt`**

```text
Name        Hits  Total    Avg   Max
Arin           3     60   20.0    30
Slime          1      5    5.0     5
Bora           2     66   33.0    44
Goblin         1      8    8.0     8
Top: Bora (66)
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
using namespace std;

struct DamageStat
{
    string name;
    int hits = 0;
    int total = 0;
    int maxHit = 0;
};

int FindStat(const vector<DamageStat>& stats, const string& name)
{
    for (size_t i = 0; i < stats.size(); i++)
    {
        if (stats[i].name == name)
        {
            return static_cast<int>(i);
        }
    }
    return -1;
}

void WriteReport(ofstream& out, const vector<DamageStat>& stats)
{
    out << left << setw(10) << "Name" << right << setw(6) << "Hits"
        << setw(7) << "Total" << setw(7) << "Avg" << setw(6) << "Max" << endl;

    size_t top = 0;
    out << fixed << setprecision(1);
    for (size_t i = 0; i < stats.size(); i++)
    {
        const DamageStat& s = stats[i];
        out << left << setw(10) << s.name << right << setw(6) << s.hits
            << setw(7) << s.total << setw(7) << static_cast<double>(s.total) / s.hits
            << setw(6) << s.maxHit << endl;

        if (s.total > stats[top].total)
        {
            top = i;
        }
    }

    if (!stats.empty())
    {
        out << "Top: " << stats[top].name << " (" << stats[top].total << ")" << endl;
    }
}

int main()
{
    ifstream fin("battle_log.txt");
    if (!fin)
    {
        cout << "battle_log.txt 파일을 열 수 없습니다." << endl;
        return 1;
    }

    vector<DamageStat> stats;
    string line;
    int lineCount = 0;
    int attackCount = 0;

    while (getline(fin, line))
    {
        lineCount++;

        istringstream iss(line);
        string attacker;
        string verb;
        string target;
        string word;
        int damage = 0;

        if (!(iss >> attacker >> verb >> target >> word >> damage))
        {
            continue;
        }
        if (verb != "hits" || word != "for" || damage < 0)
        {
            continue;
        }
        attackCount++;

        int index = FindStat(stats, attacker);
        if (index < 0)
        {
            DamageStat s;
            s.name = attacker;
            stats.push_back(s);
            index = static_cast<int>(stats.size()) - 1;
        }

        stats[index].hits++;
        stats[index].total += damage;
        if (damage > stats[index].maxHit)
        {
            stats[index].maxHit = damage;
        }
    }

    cout << "전체 " << lineCount << "줄, 공격 기록 " << attackCount
         << "줄, 그 밖의 줄 " << lineCount - attackCount << "줄" << endl;

    {
        ofstream fout("report.txt");
        if (!fout)
        {
            cout << "report.txt 파일을 열 수 없습니다." << endl;
            return 1;
        }
        WriteReport(fout, stats);
    }

    ifstream report("report.txt");
    while (getline(report, line))
    {
        cout << line << endl;
    }
    return 0;
}
```

- 한 줄을 `istringstream`으로 낱말 넷과 정수 하나로 나눕니다. `Arin uses Potion`은 값이 모자라서, `Dragon appears`도 값이 모자라서 읽기에 실패하고 넘어갑니다. 읽기에 성공해도 둘째 낱말이 `hits`, 넷째 낱말이 `for`가 아니면 공격 기록이 아닙니다.
- `FindStat`으로 공격자가 이미 `stats`에 있는지 찾고, 없으면 새 원소를 끝에 넣습니다. 그래서 처음 나온 순서가 유지됩니다.
- `WriteReport`는 스트림을 참조로 받습니다. 표의 폭은 `setw`로, 평균의 자릿수는 `fixed`와 `setprecision(1)`로 맞춥니다.
- 보고서를 쓰는 블록이 끝나 파일이 닫힌 뒤에 `ifstream`으로 다시 열어 화면에 출력합니다. 화면에 보이는 표가 파일에 실제로 들어간 내용입니다.

</details>

---

[<< 이전 문서](./11-class.md) / [다음 문서 >>](./13-inheritance.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 07 문자열 다루기

## 학습 목표

- C 문자열과 비교해 `string`이 대신 해 주는 일을 설명할 수 있다.
- `size`, `[]`, `at`, 범위 기반 `for`로 문자열의 글자를 다룰 수 있다.
- `+`, `+=`로 문자열을 잇고, 리터럴끼리 더할 때의 오류를 설명할 수 있다.
- `getline`으로 한 줄을 입력받고 `cin >>` 뒤에 쓸 때의 문제를 `cin.ignore`로 해결할 수 있다.
- `substr`, `find`, `insert`, `erase`, `replace`로 문자열을 자르고 찾고 고칠 수 있다.
- `to_string`, `stoi`, `stod`로 숫자와 문자열을 서로 바꿀 수 있다.
- `c_str()`로 C 함수에 문자열을 넘길 수 있다.

## 본문

### 07-1 C 문자열 복습과 불편

C에서 문자열은 `char` 배열이었습니다. 칭호와 이름을 이어 붙이고, 길이를 재고, 이름을 비교하는 프로그램을 C 방식으로 쓰면 다음과 같습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char title[16] = "Brave";
    char name[16] = "Arin";
    char full[32];

    strcpy(full, title);
    strcat(full, " ");
    strcat(full, name);

    printf("%s\n", full);
    printf("길이: %d\n", (int)strlen(full));

    if (strcmp(name, "Arin") == 0)
    {
        printf("주인공입니다.\n");
    }
    return 0;
}
```

**실행 결과**

```text
Brave Arin
길이: 10
주인공입니다.
```

동작은 하지만 쓰는 사람이 챙겨야 할 것이 많습니다.

- **버퍼 크기를 미리 정해야 합니다.** `full[32]`의 32는 "이 정도면 충분하겠지" 하고 고른 숫자입니다.
- **넘쳐도 아무도 막아 주지 않습니다.** 칭호와 이름을 합쳐 32바이트를 넘으면 `strcat`은 배열 바깥의 메모리에 그대로 씁니다. 컴파일 오류도 경고도 없습니다.
- **연산마다 함수 이름을 외워야 합니다.** 복사는 `strcpy`, 잇기는 `strcat`, 길이는 `strlen`, 비교는 `strcmp`입니다. `full = title;`이나 `name == "Arin"`처럼 쓰면 컴파일되지 않거나 주소를 비교하는 엉뚱한 코드가 됩니다.
- **`strcmp`는 같을 때 0을 돌려줍니다.** `== 0`을 빠뜨리면 조건이 거꾸로 됩니다.

같은 프로그램을 C++의 **문자열 객체** `string`으로 쓰면 다음과 같습니다. `string`은 Chapter 02에서 선언, 대입, 출력, `==`, `+`까지 써 보았습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string title = "Brave";
    string name = "Arin";
    string full;

    full = title;
    full += " ";
    full += name;

    cout << full << endl;
    cout << "길이: " << full.size() << endl;

    if (name == "Arin")
    {
        cout << "주인공입니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Brave Arin
길이: 10
주인공입니다.
```

- 배열 크기가 어디에도 없습니다. `string`은 담긴 글자 수에 맞춰 스스로 메모리를 늘립니다. 그래서 넘칠 일이 없습니다.
- 복사는 `=`, 잇기는 `+=`, 비교는 `==`입니다. `int` 변수를 다루던 연산자를 그대로 씁니다.
- 길이는 `full.size()`로 묻습니다. `full` 뒤에 `.`을 찍고 함수 이름을 쓰는 모양은 Chapter 06의 `vector`와 같습니다.

C 함수와 `string` 연산을 짝지으면 다음과 같습니다.

| 하는 일 | C 문자열 | `string` | 다루는 곳 |
|---|---|---|---|
| 길이 | `strlen(s)` | `s.size()` | 07-3 |
| 복사 | `strcpy(a, b)` | `a = b` | 07-2 |
| 잇기 | `strcat(a, b)` | `a += b`, `a + b` | 07-6 |
| 비교 | `strcmp(a, b) == 0` | `a == b` | 07-7 |
| 순서 비교 | `strcmp(a, b) < 0` | `a < b` | 07-7 |
| 한 줄 입력 | `fgets(s, 크기, stdin)` | `getline(cin, s)` | 07-8 |
| 버퍼 크기 | 직접 정함 | 자동으로 늘어남 | 07-16 |

`string`을 쓰려면 `#include <string>`을 적습니다.

### 07-2 `string` 만들기

`string` 변수를 만드는 방법은 네 가지를 주로 씁니다.

| 코드 | 만들어지는 문자열 |
|---|---|
| `string a;` | 글자가 하나도 없는 빈 문자열 |
| `string b = "Arin";` | 리터럴과 같은 내용 |
| `string c(5, '-');` | `'-'`를 5개 이어 붙인 `"-----"` |
| `string d = b;` | `b`와 내용이 같은 새 문자열 |

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a;
    string b = "Arin";
    string c(5, '-');
    string d = b;

    cout << "a: [" << a << "]" << endl;
    cout << "b: [" << b << "]" << endl;
    cout << "c: [" << c << "]" << endl;
    cout << "d: [" << d << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
a: []
b: [Arin]
c: [-----]
d: [Arin]
```

- `string a;`는 초기화하지 않아도 쓰레기 값이 아니라 빈 문자열입니다. `int` 지역 변수와 다른 점입니다.
- `string c(5, '-');`는 괄호 안에 개수와 글자를 차례로 적습니다. 글자는 작은따옴표로 감싼 `char`입니다. `vector<int> v(5, 1);`이 1을 5개 담던 것과 같은 모양입니다. 구분선을 만들 때 편합니다.

**복사하면 별개의 문자열이 된다**

`string d = b;`는 `b`의 글자들을 새 메모리에 복사합니다. 그래서 `d`를 바꿔도 `b`는 그대로입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string b = "Arin";
    string d = b;

    d = "Bora";

    cout << "b: " << b << endl;
    cout << "d: " << d << endl;

    d = b;
    d[0] = 'E';

    cout << "b: " << b << endl;
    cout << "d: " << d << endl;
    return 0;
}
```

**실행 결과**

```text
b: Arin
d: Bora
b: Arin
d: Erin
```

- `d = "Bora";`로 `d`만 바뀌고 `b`는 `Arin` 그대로입니다.
- `d = b;`로 다시 복사한 뒤 `d`의 첫 글자를 `'E'`로 바꿔도 `b`는 바뀌지 않습니다. `d[0]`처럼 글자 하나를 다루는 방법은 07-4에서 다룹니다.

```text
string b = "Arin";          string d = b;   d[0] = 'E';

┌───┬───┬───┬───┐           ┌───┬───┬───┬───┐
│ A │ r │ i │ n │  b        │ E │ r │ i │ n │  d
└───┴───┴───┴───┘           └───┴───┴───┴───┘
  b의 글자들                   d가 따로 가진 글자들
```

C에서 포인터로 문자열을 "복사"하면 결과가 달랐습니다. 포인터 대입은 주소만 복사하므로 두 포인터가 같은 글자들을 가리킵니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char buffer[16] = "Arin";
    char* p = buffer;
    char* q = p;

    q[0] = 'E';

    cout << "p: " << p << endl;
    cout << "q: " << q << endl;
    return 0;
}
```

**실행 결과**

```text
p: Erin
q: Erin
```

`q`로 글자를 바꿨는데 `p`로 출력한 내용도 바뀌었습니다. `p`와 `q`가 같은 배열을 가리키기 때문입니다. `string`은 `=` 한 번으로 글자까지 복사하므로 이런 일이 생기지 않습니다. 선언에서 `*`를 `char* p`처럼 자료형 쪽에 붙여 쓴 것은 이 과정의 표기이며 뜻은 `char *p`와 같습니다.

| 코드 | 복사되는 것 | 한쪽을 바꾸면 |
|---|---|---|
| `char* q = p;` | 주소 | 다른 쪽도 바뀐 것으로 보임 |
| `strcpy(q, p);` | 글자들. 받을 배열은 직접 준비 | 다른 쪽은 그대로 |
| `string d = b;` | 글자들. 메모리는 자동으로 준비 | 다른 쪽은 그대로 |

### 07-3 길이 `size()`와 `empty()`

`size()`는 문자열에 담긴 글자 수를 돌려줍니다. 널 문자는 세지 않습니다. `length()`는 이름만 다르고 `size()`와 똑같은 일을 합니다. `empty()`는 길이가 0이면 `true`를 돌려줍니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";
    string memo;

    cout << "size(): " << name.size() << endl;
    cout << "length(): " << name.length() << endl;

    cout << boolalpha;
    cout << "name.empty(): " << name.empty() << endl;
    cout << "memo.empty(): " << memo.empty() << endl;

    memo = "Potion x3";
    cout << "memo.size(): " << memo.size() << endl;
    cout << "memo.empty(): " << memo.empty() << endl;
    return 0;
}
```

**실행 결과**

```text
size(): 4
length(): 4
name.empty(): false
memo.empty(): true
memo.size(): 9
memo.empty(): false
```

- `"Arin"`은 4글자이므로 `size()`와 `length()`가 모두 4입니다. 이 과정은 `vector`와 이름이 같은 `size()`를 씁니다.
- 빈 문자열 `memo`는 `empty()`가 `true`입니다. `memo.size() == 0`이나 `memo == ""`와 같은 뜻이지만 `empty()`가 의도를 가장 잘 드러냅니다.
- 공백도 글자입니다. `"Potion x3"`은 공백 하나를 포함해 9글자입니다.

`size()`가 돌려주는 값의 자료형은 `vector`와 마찬가지로 부호 없는 정수 `size_t`입니다. 그래서 `int` 변수와 `<`로 비교하면 Chapter 06에서 본 경고 C4018이 나옵니다. 길이를 변수에 담을 때는 `size_t`를 쓰거나 `static_cast<int>(name.size())`로 바꿉니다.

```cpp
size_t length = name.size();
int count = static_cast<int>(name.size());
```

**한글의 길이**

`size()`는 정확히 말하면 글자 수가 아니라 **바이트 수**를 셉니다. 영문자, 숫자, 공백 같은 ASCII 글자는 한 글자가 1바이트라서 둘이 같지만, 한글은 한 글자가 여러 바이트입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string hero = "용사";
    string name = "Arin";

    cout << hero << "의 size(): " << hero.size() << endl;
    cout << name << "의 size(): " << name.size() << endl;
    return 0;
}
```

**실행 결과**

```text
용사의 size(): 4
Arin의 size(): 4
```

- `"용사"`는 두 글자인데 `size()`는 4입니다. 한국어 Windows의 Visual Studio 기본 설정에서는 한글 한 글자를 2바이트로 저장하기 때문입니다.
- 소스 파일을 UTF-8로 저장하고 컴파일하는 환경에서는 한글 한 글자가 3바이트라서 같은 코드가 6을 출력합니다.
- `hero[0]`도 "용"이 아니라 "용"을 이루는 바이트 가운데 첫 번째일 뿐입니다.

한글 문자열을 통째로 저장하고, 잇고, 출력하고, `==`로 비교하는 것은 아무 문제가 없습니다. 달라지는 것은 길이, 위치, 글자 하나를 다루는 연산입니다. 그래서 이 과정에서 길이나 위치가 중요한 예제는 `"Arin"`, `"Potion"` 같은 영문 문자열을 씁니다.

### 07-4 글자 하나씩 다루기

`string`의 글자에는 배열처럼 0부터 시작하는 번호가 붙어 있습니다.

```text
string name = "Arin";

인덱스    0     1     2     3
       ┌─────┬─────┬─────┬─────┐
name   │ 'A' │ 'r' │ 'i' │ 'n' │
       └─────┴─────┴─────┴─────┘
        front()            back()
```

글자 하나를 꺼내는 방법은 `vector`의 원소를 꺼내는 방법과 같습니다.

| 코드 | 뜻 |
|---|---|
| `name[i]` | `i`번 글자. 범위 검사 없음 |
| `name.at(i)` | `i`번 글자. 범위를 벗어나면 오류를 알림 |
| `name.front()` | 첫 글자. `name[0]`과 같음 |
| `name.back()` | 마지막 글자. `name[name.size() - 1]`과 같음 |

꺼낸 글자의 자료형은 `char`입니다. 대입 연산자의 왼쪽에 쓰면 그 자리의 글자를 바꿉니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";

    cout << "name[0]: " << name[0] << endl;
    cout << "name.at(1): " << name.at(1) << endl;
    cout << "front(): " << name.front() << endl;
    cout << "back(): " << name.back() << endl;

    name[0] = 'E';
    name.back() = 'k';
    cout << "바꾼 뒤: " << name << endl;
    return 0;
}
```

**실행 결과**

```text
name[0]: A
name.at(1): r
front(): A
back(): n
바꾼 뒤: Erik
```

- `name[0] = 'E';`는 첫 글자를, `name.back() = 'k';`는 마지막 글자를 바꿉니다. 길이는 그대로 4입니다.
- 대입하는 값은 작은따옴표로 감싼 `char`입니다. `name[0] = "E";`처럼 큰따옴표를 쓰면 문자열을 `char` 자리에 넣으려는 것이라 컴파일 오류입니다.

**범위를 벗어난 접근**

4글자 문자열에서 10번 글자를 읽으면 어떻게 되는지는 `[]`와 `at`이 다릅니다. Chapter 06의 `vector`와 같은 규칙입니다.

- `name[10]`은 검사하지 않습니다. 문자열 바깥의 메모리를 읽으므로 무엇이 나올지 알 수 없고, Visual Studio의 Debug 빌드에서는 `vector` 때와 같은 종류의 오류 창이 뜨며 멈춥니다.
- `name.at(10)`은 범위를 검사해, 벗어났으면 정해진 방식으로 오류를 알리고 프로그램을 끝냅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";

    cout << "3번 글자: " << name.at(3) << endl;
    cout << "10번 글자를 읽습니다." << endl;
    cout << name.at(10) << endl;
    cout << "이 줄은 출력되지 않습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
3번 글자: n
10번 글자를 읽습니다.
```

`name.at(10)`에서 프로그램이 끝나 마지막 줄이 출력되지 않습니다. Debug 빌드로 실행하면 프로그램이 비정상 종료되었다는 오류 창이 함께 뜹니다. 이렇게 오류를 알리는 방식을 예외라고 합니다. 예외는 Chapter 20에서 다룹니다.

인덱스가 올바른 것이 분명하면 `[]`를, 사용자 입력처럼 믿을 수 없는 값이면 먼저 `size()`와 비교하거나 `at`을 씁니다.

**모든 글자 돌기**

글자를 처음부터 끝까지 도는 방법도 `vector`와 같습니다. 인덱스 `for`와 범위 기반 `for`를 모두 쓸 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";

    for (size_t i = 0; i < name.size(); i++)
    {
        cout << i << "번: " << name[i] << endl;
    }

    for (char c : name)
    {
        cout << c << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
0번: A
1번: r
2번: i
3번: n
A r i n 
```

- 인덱스 `for`의 `i`는 `size()`와 비교하므로 `size_t`로 선언합니다. 번호가 필요하거나 글자를 바꿔야 할 때 씁니다.
- `for (char c : name)`은 글자를 앞에서부터 하나씩 `c`에 복사해 줍니다. 읽기만 할 때 간단합니다. `c`는 복사본이라서 `c`를 바꿔도 `name`은 바뀌지 않습니다.
- C의 `char` 배열을 범위 기반 `for`로 돌면 널 문자까지 나왔지만, `string`은 `size()`개의 글자만 돕니다.

**글자 세기**

범위 기반 `for`와 `if`로 특정 글자가 몇 번 나오는지 셉니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text = "Potion Shop";
    int count = 0;

    for (char c : text)
    {
        if (c == 'o')
        {
            count++;
        }
    }

    cout << text << "의 o 개수: " << count << endl;
    return 0;
}
```

**실행 결과**

```text
Potion Shop의 o 개수: 3
```

`c == 'o'`는 `char`끼리의 비교입니다. `Potion`에 2개, `Shop`에 1개가 있어 3입니다. 대문자 `'O'`는 다른 글자라서 세지 않습니다.

### 07-5 `<cctype>` 글자 검사와 변환

글자가 숫자인지, 영문자인지 검사하거나 대소문자를 바꾸는 함수는 C의 `<ctype.h>`에 있습니다. C++에서는 `<cctype>`이라는 이름으로 포함합니다.

| 함수 | 하는 일 |
|---|---|
| `isdigit(c)` | `'0'`\~`'9'`이면 참 |
| `isalpha(c)` | 영문 대문자나 소문자이면 참 |
| `isupper(c)`, `islower(c)` | 대문자이면 참, 소문자이면 참 |
| `isspace(c)` | 공백, 탭, 줄바꿈 같은 공백 문자이면 참 |
| `toupper(c)` | 소문자이면 대문자로 바꾼 값, 아니면 그대로 |
| `tolower(c)` | 대문자이면 소문자로 바꾼 값, 아니면 그대로 |

**글자 검사**

`is`로 시작하는 함수는 조건에 맞으면 0이 아닌 값을, 아니면 0을 돌려줍니다. 돌려주는 값이 꼭 1은 아니므로 `== 1`로 비교하지 말고 `if`의 조건에 그대로 씁니다.

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string text = "Arin Lv 25!";
    int letters = 0;
    int digits = 0;
    int spaces = 0;
    int others = 0;

    for (char c : text)
    {
        if (isalpha(c))
        {
            letters++;
        }
        else if (isdigit(c))
        {
            digits++;
        }
        else if (isspace(c))
        {
            spaces++;
        }
        else
        {
            others++;
        }
    }

    cout << "영문자: " << letters << endl;
    cout << "숫자: " << digits << endl;
    cout << "공백: " << spaces << endl;
    cout << "그 밖: " << others << endl;
    return 0;
}
```

**실행 결과**

```text
영문자: 6
숫자: 2
공백: 2
그 밖: 1
```

영문자는 `A`, `r`, `i`, `n`, `L`, `v` 6개, 숫자는 `2`, `5` 2개, 공백 2개, 그 밖의 글자는 `!` 1개입니다. C에서 `c >= '0' && c <= '9'`라고 쓰던 조건을 `isdigit(c)` 하나로 씁니다.

이 함수들은 ASCII 글자를 위한 것입니다. 한글처럼 ASCII가 아닌 글자의 바이트를 넘기면 결과가 보장되지 않으므로, 영문과 숫자로 된 문자열에만 씁니다.

**`toupper`와 `tolower`는 `int`를 돌려준다**

`toupper`와 `tolower`가 돌려주는 값의 자료형은 `char`가 아니라 `int`입니다. 그래서 결과를 바로 `cout`에 보내면 글자가 아니라 숫자가 출력됩니다.

```cpp
#include <iostream>
#include <cctype>
using namespace std;

int main()
{
    char grade = 'a';

    cout << toupper(grade) << endl;

    char upper = toupper(grade);
    cout << upper << endl;

    cout << static_cast<char>(toupper(grade)) << endl;
    return 0;
}
```

**실행 결과**

```text
65
A
A
```

- 첫 줄의 65는 `'A'`의 ASCII 코드입니다. `cout`은 `int`를 받으면 숫자로 출력합니다.
- `char` 변수에 담으면 `char`가 되어 글자 `A`로 출력됩니다.
- 변수에 담지 않고 바로 출력하려면 `static_cast<char>`로 바꿉니다.

**이름을 대문자로 바꾸기**

문자열의 글자를 바꾸려면 인덱스 `for`로 돌면서 `name[i]`에 대입합니다. 대입하는 순간 `int` 결과가 `char`로 바뀌어 들어갑니다.

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string name = "Arin the Brave";

    for (size_t i = 0; i < name.size(); i++)
    {
        name[i] = toupper(name[i]);
    }
    cout << name << endl;

    for (size_t i = 0; i < name.size(); i++)
    {
        name[i] = tolower(name[i]);
    }
    cout << name << endl;
    return 0;
}
```

**실행 결과**

```text
ARIN THE BRAVE
arin the brave
```

- 공백처럼 영문자가 아닌 글자는 `toupper`와 `tolower`가 그대로 돌려주므로 따로 검사할 필요가 없습니다.
- 범위 기반 `for (char c : name)`에서 `c = toupper(c);`라고 쓰면 복사본만 바뀌고 `name`은 그대로입니다. 그래서 인덱스 `for`를 썼습니다.

### 07-6 `+`와 `+=`

**`+`**는 두 문자열을 이어 붙인 새 문자열을 만듭니다. **`+=`**는 왼쪽 문자열의 끝에 오른쪽을 덧붙입니다. C의 `strcat`이 하던 일이지만 받을 배열의 크기를 걱정할 필요가 없습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string title = "Brave";
    string name = "Arin";

    string full = title + " " + name;
    cout << full << endl;

    string log = "Critical";
    log += " hit";
    log += '!';
    log += '!';
    cout << log << endl;

    cout << "title: " << title << ", name: " << name << endl;
    return 0;
}
```

**실행 결과**

```text
Brave Arin
Critical hit!!
title: Brave, name: Arin
```

- `title + " " + name`은 왼쪽부터 차례로 이어 붙입니다. `title`과 `name`은 바뀌지 않고, 결과가 새 문자열 `full`에 담깁니다.
- `+=`의 오른쪽에는 `string`, 문자열 리터럴, `char` 한 글자를 모두 쓸 수 있습니다. `log += '!';`는 글자 하나를 덧붙입니다.
- `log += " hit";`는 `log = log + " hit";`와 결과가 같습니다. `log.append(" hit");`라고 써도 같은 일을 합니다.

`+`와 `+=`의 차이는 `int`에서와 같습니다.

| 코드 | 바뀌는 것 | 결과가 담기는 곳 |
|---|---|---|
| `a + b` | 없음 | 새 문자열 |
| `a += b` | `a` | `a` |

**리터럴끼리는 더할 수 없다**

`+`의 양쪽이 모두 문자열 리터럴이면 컴파일되지 않습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string status = "HP: " + "120";

    cout << status << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2110: '+': 두 포인터를 더할 수 없습니다.
```

문자열 리터럴 `"HP: "`의 자료형은 `string`이 아니라 C에서 쓰던 `const char` 배열이고, 식 안에서는 첫 글자의 주소인 `const char*`가 됩니다. 그래서 `"HP: " + "120"`은 주소 두 개를 더하라는 뜻이 되고, C에서 배운 대로 포인터끼리의 덧셈은 없습니다.

`+`의 양쪽 가운데 하나만 `string`이면 문자열 잇기가 됩니다.

| 식 | 결과 |
|---|---|
| `name + "!"` | 됨. 왼쪽이 `string` |
| `"<" + name` | 됨. 오른쪽이 `string` |
| `name + ": " + "ready"` | 됨. `name + ": "`가 먼저 계산되어 `string`이 되고, 거기에 `"ready"`를 이음 |
| `"HP: " + "120"` | 오류 C2110. 양쪽이 모두 리터럴 |
| `"[" + "]" + name` | 오류 C2110. 왼쪽부터 계산하므로 `"[" + "]"`가 먼저 |
| `string("HP: ") + "120"` | 됨. 리터럴 하나를 `string`으로 만들어 줌 |

**리터럴에 숫자를 더하면**

리터럴과 `int`를 더하는 코드는 오류 없이 컴파일됩니다. 하지만 숫자가 뒤에 붙지는 않습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a = "HP: " + 2;
    string b = "HP: 120" + 4;

    cout << "[" << a << "]" << endl;
    cout << "[" << b << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[: ]
[120]
```

`"HP: " + 2`는 포인터와 정수의 덧셈입니다. C에서 배운 포인터 연산 그대로, 첫 글자의 주소에서 두 칸 뒤의 주소가 됩니다. 그 주소부터 읽은 문자열로 `string`을 만들었으므로 앞의 두 글자가 잘린 `: `만 남습니다. `"HP: 120" + 4`도 `HP: 1204`가 아니라, 네 칸 뒤에서 시작하는 `120`입니다.

```text
"HP: "         'H'  'P'  ':'  ' '  '\0'
                ▲         ▲
             "HP: "    "HP: " + 2   →  ": "
```

`"HP: " + 120`처럼 문자열 길이보다 큰 수를 더하면 리터럴 바깥의 메모리를 가리키게 됩니다. 컴파일은 되지만 무엇이 출력될지 알 수 없고 프로그램이 멈출 수도 있습니다. 숫자를 문자열 뒤에 붙이려면 숫자를 먼저 문자열로 바꿔야 하며, 그 방법인 `to_string`은 07-13에서 다룹니다. 출력만 할 때는 `cout << "HP: " << 120`처럼 `<<`로 이어 쓰면 됩니다.

### 07-7 비교

`string`은 `int`처럼 비교 연산자로 비교합니다. `==`와 `!=`는 내용이 같은지, `<`, `>`, `<=`, `>=`는 사전 순서로 어느 쪽이 앞인지를 `bool`로 돌려줍니다.

순서 비교는 첫 글자부터 한 글자씩 ASCII 코드를 견주어, 처음으로 다른 글자가 나온 자리에서 결정합니다.

```text
"Arin"  <  "Arum"

 A  r  i  n
 A  r  u  m
 =  =  ↑
       'i'(105) < 'u'(117)  →  "Arin"이 앞
```

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a = "Arin";
    string b = "Bora";
    string c = "Arina";
    string d = "arin";
    string e = "Zed";

    cout << boolalpha;
    cout << "Arin == Bora : " << (a == b) << endl;
    cout << "Arin != Bora : " << (a != b) << endl;
    cout << "Arin < Bora  : " << (a < b) << endl;
    cout << "Arin < Arina : " << (a < c) << endl;
    cout << "Arin == arin : " << (a == d) << endl;
    cout << "Zed < arin   : " << (e < d) << endl;
    return 0;
}
```

**실행 결과**

```text
Arin == Bora : false
Arin != Bora : true
Arin < Bora  : true
Arin < Arina : true
Arin == arin : false
Zed < arin   : true
```

- `"Arin" < "Bora"`: 첫 글자 `'A'`(65)가 `'B'`(66)보다 작으므로 `true`입니다.
- `"Arin" < "Arina"`: 앞의 네 글자가 같고 한쪽이 먼저 끝났습니다. 이때는 짧은 쪽이 앞입니다.
- `"Arin" == "arin"`: 대문자와 소문자는 다른 글자이므로 `false`입니다.
- `"Zed" < "arin"`: 대문자의 ASCII 코드(65\~90)가 소문자(97\~122)보다 모두 작아서, 사전에서는 뒤에 올 `Zed`가 앞으로 판정됩니다. 대소문자를 가리지 않고 비교하려면 07-5의 방법으로 양쪽을 모두 소문자로 바꾼 뒤 비교합니다.

비교식을 `cout`에 넣을 때는 괄호로 감쌉니다. `<<`가 비교 연산자보다 먼저 계산되기 때문입니다.

C의 `strcmp`와 짝지으면 다음과 같습니다.

| C | C++ |
|---|---|
| `strcmp(a, b) == 0` | `a == b` |
| `strcmp(a, b) != 0` | `a != b` |
| `strcmp(a, b) < 0` | `a < b` |
| `strcmp(a, b) > 0` | `a > b` |

비교하는 두 쪽 가운데 하나는 `string`이어야 합니다. `name == "Arin"`은 내용을 비교하지만, 리터럴끼리 쓴 `"Arin" == "Arin"`이나 `char*` 변수끼리의 `==`는 C에서처럼 주소를 비교합니다.

**이름 세 개 정렬하기**

`<`와 `>`로 순서를 판단하면 문자열도 숫자처럼 정렬할 수 있습니다. 이름 세 개를 입력받아 사전 순서로 출력합니다. 맞바꾸기는 C에서 쓰던 대로 임시 변수를 씁니다. `Orc Goblin Slime`을 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a;
    string b;
    string c;

    cout << "이름 세 개: ";
    cin >> a >> b >> c;

    if (a > b)
    {
        string temp = a;
        a = b;
        b = temp;
    }
    if (b > c)
    {
        string temp = b;
        b = c;
        c = temp;
    }
    if (a > b)
    {
        string temp = a;
        a = b;
        b = temp;
    }

    cout << a << " " << b << " " << c << endl;
    return 0;
}
```

**실행 결과**

```text
이름 세 개: Orc Goblin Slime
Goblin Orc Slime
```

| 단계 | `a` | `b` | `c` |
|---|---|---|---|
| 입력 직후 | Orc | Goblin | Slime |
| 첫 번째 `if`: `Orc > Goblin`이라 맞바꿈 | Goblin | Orc | Slime |
| 두 번째 `if`: `Orc > Slime`이 거짓 | Goblin | Orc | Slime |
| 세 번째 `if`: `Goblin > Orc`가 거짓 | Goblin | Orc | Slime |

`string temp = a;`가 글자까지 복사하므로 `int` 두 개를 맞바꾸던 코드와 모양이 같습니다. C의 `char` 배열이었다면 `strcpy`를 세 번 써야 했습니다.

### 07-8 `getline`

`cin >> 변수`는 공백, 탭, 줄바꿈을 만나면 읽기를 멈춥니다. 그래서 띄어쓰기가 있는 칭호를 입력하면 첫 단어만 들어옵니다. `Knight of Dawn`을 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string title;

    cout << "칭호: ";
    cin >> title;

    cout << "[" << title << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
칭호: Knight of Dawn
[Knight]
```

`title`에는 `Knight`만 들어갔고, 나머지 ` of Dawn`은 입력 버퍼에 남아 있습니다.

한 줄 전체를 읽으려면 **`getline`**을 씁니다. `getline(cin, 변수)`는 Enter가 나올 때까지의 모든 글자를 공백까지 포함해 변수에 담습니다. 같은 입력을 `getline`으로 받습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string title;

    cout << "칭호: ";
    getline(cin, title);

    cout << "[" << title << "]" << endl;
    cout << "길이: " << title.size() << endl;
    return 0;
}
```

**실행 결과**

```text
칭호: Knight of Dawn
[Knight of Dawn]
길이: 14
```

- `getline(cin, title);`의 첫 번째 인자는 어디에서 읽을지, 두 번째 인자는 어디에 담을지입니다. `>>`를 쓰지 않는 함수 호출 모양입니다.
- 공백 두 개를 포함해 14글자가 모두 들어왔습니다.
- 줄 끝의 Enter는 버퍼에서 꺼내서 버리고, `title`에는 넣지 않습니다.

| 방식 | 읽는 범위 | 쓰는 곳 |
|---|---|---|
| `cin >> s` | 공백 전까지 한 단어 | 이름, 명령어처럼 띄어쓰기가 없는 값 |
| `getline(cin, s)` | Enter 전까지 한 줄 | 문장, 띄어쓰기가 있는 이름 |

C에서는 한 줄을 읽으려면 `fgets`를 쓰고, 배열 크기를 넘기고, 끝에 딸려 온 `'\n'`을 직접 지웠습니다.

```c
char title[32];

fgets(title, sizeof(title), stdin);
title[strcspn(title, "\n")] = '\0';
```

`getline`은 버퍼 크기를 정하지 않아도 되고, 줄이 아무리 길어도 잘리지 않으며, `'\n'`도 남기지 않습니다.

**여러 줄 읽기**

`getline`도 `cin >> x`처럼 조건에 쓸 수 있습니다. 읽기에 성공하면 참입니다. 빈 줄을 입력할 때까지 메모를 받아 줄 수를 세는 프로그램입니다. 두 줄을 입력하고 세 번째에 Enter만 누른 결과입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string line;
    int count = 0;

    cout << "메모를 입력하세요. 빈 줄이면 끝납니다." << endl;
    while (getline(cin, line))
    {
        if (line.empty())
        {
            break;
        }
        count++;
        cout << count << ": " << line << " (" << line.size() << "글자)" << endl;
    }

    cout << "메모 " << count << "줄" << endl;
    return 0;
}
```

**실행 결과**

```text
메모를 입력하세요. 빈 줄이면 끝납니다.
Buy potion
1: Buy potion (10글자)
Meet Bora at the gate
2: Meet Bora at the gate (21글자)

메모 2줄
```

Enter만 누르면 `getline`은 실패하는 것이 아니라 빈 문자열을 읽습니다. 그래서 `line.empty()`로 끝을 판단합니다.

### 07-9 `cin >>` 뒤의 `getline`

한 프로그램에서 `cin >>`와 `getline`을 함께 쓰면 문제가 하나 생깁니다. 레벨을 숫자로 입력받고 이어서 칭호를 한 줄로 입력받는 프로그램입니다. `7`을 입력하고 Enter를 누른 결과입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    int level;
    string title;

    cout << "레벨: ";
    cin >> level;

    cout << "칭호: ";
    getline(cin, title);

    cout << "Lv." << level << " [" << title << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
레벨: 7
칭호: Lv.7 []
```

칭호를 입력할 기회도 없이 프로그램이 끝났고 `title`은 빈 문자열입니다. 원인은 입력 버퍼에 남은 Enter입니다.

```text
① 7 Enter 입력               버퍼:  '7' '\n'
② cin >> level               '7'을 읽음. '\n' 앞에서 멈춤
                             버퍼:  '\n'
③ getline(cin, title)        '\n'까지 읽는데 맨 앞이 바로 '\n'
                             →  빈 줄을 읽고 끝남
```

`cin >> level`은 숫자만 가져가고 줄 끝의 Enter를 버퍼에 남깁니다. `getline`은 Enter까지 읽는 함수이므로 남아 있던 Enter를 보자마자 "빈 줄 하나를 다 읽었다"고 판단합니다. C에서 `scanf("%d")` 뒤에 `fgets`를 쓸 때 겪은 것과 같은 원인입니다.

고치려면 `getline` 전에 버퍼에 남은 줄의 나머지를 버립니다. Chapter 05에서 잘못된 입력을 버릴 때 쓴 `cin.ignore`가 그 일을 합니다. `7`과 `Knight of Dawn`을 차례로 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
#include <limits>
using namespace std;

int main()
{
    int level;
    string title;

    cout << "레벨: ";
    cin >> level;
    cin.ignore(numeric_limits<streamsize>::max(), '\n');

    cout << "칭호: ";
    getline(cin, title);

    cout << "Lv." << level << " [" << title << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
레벨: 7
칭호: Knight of Dawn
Lv.7 [Knight of Dawn]
```

- `cin.ignore(numeric_limits<streamsize>::max(), '\n');`은 `'\n'`이 나올 때까지, `'\n'`을 포함해 버퍼의 글자를 버립니다. `<limits>`가 필요합니다.
- 버퍼가 비었으므로 `getline`은 새 입력을 기다립니다.

`cin.ignore`가 필요한 자리는 한 곳뿐입니다.

| 앞의 입력 | 뒤의 입력 | `cin.ignore` |
|---|---|---|
| `cin >>` | `cin >>` | 필요 없음. `>>`는 앞쪽의 공백과 Enter를 건너뜀 |
| `getline` | `getline` | 필요 없음. `getline`은 Enter를 남기지 않음 |
| `getline` | `cin >>` | 필요 없음 |
| `cin >>` | `getline` | 필요함 |

### 07-10 `substr`

**`substr`**은 문자열의 일부를 잘라 새 문자열로 돌려줍니다. 잘라 낸 조각을 **부분 문자열**이라고 합니다. 원래 문자열은 바뀌지 않습니다.

| 코드 | 뜻 |
|---|---|
| `s.substr(시작, 길이)` | `시작`번 글자부터 `길이`개 |
| `s.substr(시작)` | `시작`번 글자부터 끝까지 |

두 번째 인자는 끝 위치가 아니라 **길이**입니다.

```text
string item = "Potion:3";

인덱스   0   1   2   3   4   5   6   7
       ┌───┬───┬───┬───┬───┬───┬───┬───┐
       │ P │ o │ t │ i │ o │ n │ : │ 3 │
       └───┴───┴───┴───┴───┴───┴───┴───┘
       └──── substr(0, 6) ─────┘   └ substr(7)
               └ substr(2, 3) ┘
```

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string item = "Potion:3";

    cout << item.substr(0, 6) << endl;
    cout << item.substr(7) << endl;
    cout << item.substr(2, 3) << endl;
    cout << item.substr(4, 100) << endl;
    cout << "[" << item.substr(8) << "]" << endl;
    cout << item.substr(item.size() - 3) << endl;
    cout << "원래 문자열: " << item << endl;
    return 0;
}
```

**실행 결과**

```text
Potion
3
tio
on:3
[]
n:3
원래 문자열: Potion:3
```

- `substr(0, 6)`은 0번부터 6글자 `Potion`, `substr(7)`은 7번부터 끝까지 `3`입니다.
- `substr(2, 3)`은 2번 `t`부터 3글자 `tio`입니다. 2번부터 3번까지가 아닙니다.
- `substr(4, 100)`처럼 길이가 남은 글자 수보다 크면 끝까지만 자릅니다. 오류가 아닙니다.
- `substr(8)`처럼 시작이 `size()`와 같으면 빈 문자열입니다.
- 뒤에서 `n`글자는 `s.substr(s.size() - n)`으로 자릅니다.

잘라 낸 조각은 `string`이므로 변수에 담아 계속 쓸 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string item = "Potion:3";

    string name = item.substr(0, 6);
    string count = item.substr(7);

    cout << "이름: " << name << endl;
    cout << "개수: " << count << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Potion
개수: 3
```

`:`이 6번에 있다는 것을 알고 숫자를 직접 적었습니다. 이름의 길이가 달라져도 되게 하려면 `:`의 위치를 찾아야 하며, 그 방법이 07-11의 `find`입니다. `count`에 담긴 것은 숫자 3이 아니라 문자열 `"3"`입니다. 계산에 쓰려면 07-13의 `stoi`로 바꿉니다.

**시작 위치가 범위를 벗어나면**

시작 위치가 `size()`보다 크면 `at`과 마찬가지로 오류를 알리고 프로그램이 끝납니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string item = "Potion:3";

    cout << "9번부터 자릅니다." << endl;
    cout << item.substr(9) << endl;
    cout << "이 줄은 출력되지 않습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
9번부터 자릅니다.
```

| 인자 | 범위를 벗어났을 때 |
|---|---|
| 시작 위치가 `size()`보다 큼 | 프로그램이 끝남 |
| 시작 위치가 `size()`와 같음 | 빈 문자열 |
| 길이가 남은 글자 수보다 큼 | 끝까지만 자름 |

### 07-11 `find`와 `string::npos`

**`find`**는 문자열 안에서 글자나 문자열을 찾아, 처음 나타나는 위치의 인덱스를 돌려줍니다.

| 코드 | 뜻 |
|---|---|
| `s.find("and")` | `"and"`가 처음 나오는 위치 |
| `s.find('E')` | 글자 `'E'`가 처음 나오는 위치 |
| `s.find("and", 8)` | 8번 위치부터 찾기 시작해 처음 나오는 위치 |
| `s.rfind("and")` | 마지막으로 나오는 위치 |

```text
string text = "Potion and Elixir and Sword";

          11111111112222222
012345678901234567890123456
Potion and Elixir and Sword
       ▲   ▲      ▲
       7   11     18
```

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text = "Potion and Elixir and Sword";

    cout << "find(\"and\")    : " << text.find("and") << endl;
    cout << "find('E')      : " << text.find('E') << endl;
    cout << "find(\"and\", 8) : " << text.find("and", 8) << endl;
    cout << "rfind(\"and\")   : " << text.rfind("and") << endl;
    return 0;
}
```

**실행 결과**

```text
find("and")    : 7
find('E')      : 11
find("and", 8) : 18
rfind("and")   : 18
```

- `find("and")`는 찾은 문자열의 첫 글자 위치 7을 돌려줍니다.
- `find("and", 8)`은 8번부터 찾으므로 7번의 `and`를 지나치고 18을 돌려줍니다.
- `rfind`는 뒤에서부터 찾습니다. 돌려주는 값은 역시 앞에서부터 센 인덱스입니다.

**못 찾았을 때 `string::npos`**

찾는 것이 없으면 `find`는 **`string::npos`**라는 특별한 값을 돌려줍니다. "위치 없음"을 뜻하는 상수입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text = "Potion and Elixir";

    cout << text.find("Shield") << endl;
    cout << string::npos << endl;

    size_t pos = text.find("Shield");
    if (pos == string::npos)
    {
        cout << "Shield 없음" << endl;
    }

    pos = text.find("Elixir");
    if (pos != string::npos)
    {
        cout << "Elixir는 " << pos << "번 위치" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
18446744073709551615
18446744073709551615
Shield 없음
Elixir는 11번 위치
```

- `npos`를 출력하면 18446744073709551615가 나옵니다. `find`가 돌려주는 자료형 `size_t`는 부호 없는 8바이트 정수이고, `npos`는 그 자료형으로 나타낼 수 있는 가장 큰 값입니다. 실제 문자열에서는 나올 수 없는 위치라서 "없음"의 표시로 씁니다.
- 숫자를 외울 필요는 없습니다. 항상 `string::npos`라는 이름과 비교합니다.
- 찾았는지는 `!= string::npos`, 못 찾았는지는 `== string::npos`로 검사합니다.

**자주 하는 실수**

`find`의 결과를 `if`의 조건에 그대로 쓰면 거꾸로 동작합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text = "Potion x3";

    if (text.find("Potion"))
    {
        cout << "Potion 있음" << endl;
    }
    else
    {
        cout << "Potion 없음" << endl;
    }

    if (text.find("Sword"))
    {
        cout << "Sword 있음" << endl;
    }
    else
    {
        cout << "Sword 없음" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Potion 없음
Sword 있음
```

`Potion`은 맨 앞에 있어서 `find`가 0을 돌려주고, 0은 거짓입니다. `Sword`는 없어서 `npos`를 돌려주는데, `npos`는 0이 아닌 큰 수라서 참입니다. 결과가 정확히 반대로 나왔습니다. `find`의 결과는 반드시 `string::npos`와 비교합니다.

위치를 `int` 변수에 담는 것도 피합니다. `int pos = text.find("Sword");`는 다음 경고가 나옵니다.

```text
warning C4267: '초기화 중': 'size_t'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

위치는 `size_t` 변수에 담습니다. `size_t`는 음수가 없으므로 `pos >= 0`이나 `pos != -1` 같은 조건으로 검사하지 않고 `npos`와 비교합니다.

**모든 위치 찾기**

두 번째 인자로 찾기 시작할 위치를 넘기면, 찾은 자리의 다음부터 다시 찾는 반복을 만들 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text = "ha ha ha!";
    int count = 0;

    size_t pos = text.find("ha");
    while (pos != string::npos)
    {
        cout << pos << "번에서 발견" << endl;
        count++;
        pos = text.find("ha", pos + 1);
    }

    cout << "모두 " << count << "번" << endl;
    return 0;
}
```

**실행 결과**

```text
0번에서 발견
3번에서 발견
6번에서 발견
모두 3번
```

| 호출 | 찾기 시작 위치 | 결과 |
|---|---|---|
| `text.find("ha")` | 0 | 0 |
| `text.find("ha", 1)` | 1 | 3 |
| `text.find("ha", 4)` | 4 | 6 |
| `text.find("ha", 7)` | 7 | `npos`. 반복 끝 |

`pos + 1`을 넘기지 않고 `pos`를 그대로 넘기면 같은 자리를 계속 찾아 반복이 끝나지 않습니다.

**`find`와 `substr`로 나누기**

07-10에서는 `:`의 위치 6을 직접 적었습니다. `find`로 위치를 구하면 이름의 길이가 달라져도 나눌 수 있습니다. `Elixir:12`를 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string item;

    cout << "이름:개수 입력: ";
    cin >> item;

    size_t colon = item.find(':');
    if (colon == string::npos)
    {
        cout << "':'이 없습니다." << endl;
    }
    else
    {
        string name = item.substr(0, colon);
        string count = item.substr(colon + 1);

        cout << "이름: " << name << endl;
        cout << "개수: " << count << endl;
    }
    return 0;
}
```

**실행 결과**

```text
이름:개수 입력: Elixir:12
이름: Elixir
개수: 12
```

```text
Elixir:12
012345678
      ▲
      colon = 6

substr(0, colon)    →  0번부터 6글자        →  "Elixir"
substr(colon + 1)   →  7번부터 끝까지       →  "12"
```

- 구분 글자의 위치 `colon`은 그대로 "앞 조각의 길이"가 됩니다. 0번부터 `colon`개가 구분 글자 앞의 전부이기 때문입니다.
- 뒤 조각은 구분 글자 다음 칸인 `colon + 1`에서 시작합니다.
- `:`이 없으면 `colon`이 `npos`이므로 먼저 검사합니다. 검사 없이 `substr(colon + 1)`을 부르면 엉뚱한 결과가 나옵니다.

**채팅 금칙어 검사**

`find`의 결과가 `npos`인지만 보면 "포함하는가"를 검사할 수 있습니다. 채팅 세 줄을 입력받아 `bad`가 들어 있는 줄을 막습니다. `hello everyone`, `you are bad`, `badminton time`을 차례로 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string line;

    for (int i = 0; i < 3; i++)
    {
        cout << "> ";
        getline(cin, line);

        if (line.find("bad") != string::npos)
        {
            cout << "금칙어가 포함되어 전송하지 않습니다." << endl;
        }
        else
        {
            cout << "[Arin] " << line << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
> hello everyone
[Arin] hello everyone
> you are bad
금칙어가 포함되어 전송하지 않습니다.
> badminton time
금칙어가 포함되어 전송하지 않습니다.
```

`find`는 단어 단위가 아니라 글자의 나열을 찾습니다. 그래서 `badminton`도 `bad`를 포함한 것으로 판정됩니다. 대소문자도 구분하므로 `BAD`는 찾지 못합니다.

### 07-12 `insert`, `erase`, `replace`

문자열의 가운데를 고치는 함수 세 가지입니다. 모두 인덱스로 위치를 지정하고, 원래 문자열을 직접 바꿉니다.

| 코드 | 하는 일 |
|---|---|
| `s.insert(위치, 문자열)` | `위치`번 글자 앞에 문자열을 끼워 넣음 |
| `s.erase(위치, 길이)` | `위치`번부터 `길이`개를 지움 |
| `s.erase(위치)` | `위치`번부터 끝까지 지움 |
| `s.replace(위치, 길이, 문자열)` | `위치`번부터 `길이`개를 지우고 그 자리에 문자열을 넣음 |

`vector`의 `insert`와 `erase`는 `v.begin() + 1`처럼 위치를 적었지만, `string`은 인덱스 숫자를 바로 적습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string log = "Arin attacks";

    log.insert(5, "quickly ");
    cout << log << endl;

    log.erase(5, 8);
    cout << log << endl;

    log.replace(0, 4, "Goblin");
    cout << log << endl;

    log.erase(6);
    cout << log << endl;
    cout << "길이: " << log.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin quickly attacks
Arin attacks
Goblin attacks
Goblin
길이: 6
```

```text
"Arin attacks"
      ▲ 5번 앞에 "quickly " 삽입      →  "Arin quickly attacks"

"Arin quickly attacks"
      └──────┘ 5번부터 8글자 삭제     →  "Arin attacks"

"Arin attacks"
 └──┘ 0번부터 4글자를 "Goblin"으로    →  "Goblin attacks"

"Goblin attacks"
       └──────┘ 6번부터 끝까지 삭제   →  "Goblin"
```

- `insert`는 뒤의 글자들을 밀어내고, `erase`는 뒤의 글자들을 당깁니다. 길이가 그만큼 늘거나 줄어듭니다.
- `replace`는 지우는 길이와 넣는 문자열의 길이가 달라도 됩니다. 4글자 `Arin`이 6글자 `Goblin`으로 바뀌어 전체 길이가 2 늘었습니다.
- 위치가 `size()`보다 크면 `substr`과 마찬가지로 프로그램이 끝납니다.

**찾아서 바꾸기**

바꿀 위치는 보통 `find`로 구합니다. 찾은 위치와 찾은 단어의 길이를 `replace`에 넘깁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string log = "Slime attacks Arin";
    string from = "Slime";
    string to = "Dragon";

    size_t pos = log.find(from);
    if (pos != string::npos)
    {
        log.replace(pos, from.size(), to);
    }

    cout << log << endl;
    return 0;
}
```

**실행 결과**

```text
Dragon attacks Arin
```

지울 길이를 5라고 적지 않고 `from.size()`로 썼습니다. 찾는 단어를 바꿔도 코드를 고칠 필요가 없습니다.

**모두 바꾸기**

`replace`는 한 곳만 바꿉니다. 나오는 곳을 모두 바꾸려면 07-11의 "모든 위치 찾기" 반복 안에서 `replace`를 부릅니다. `bad`를 모두 `***`로 가립니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text = "bad slime, bad goblin, badly hurt";
    string from = "bad";
    string to = "***";

    size_t pos = text.find(from);
    while (pos != string::npos)
    {
        text.replace(pos, from.size(), to);
        pos = text.find(from, pos + to.size());
    }

    cout << text << endl;
    return 0;
}
```

**실행 결과**

```text
*** slime, *** goblin, ***ly hurt
```

- 바꾼 뒤에는 `pos + to.size()`부터 다시 찾습니다. 방금 넣은 문자열의 바로 다음 칸입니다.
- 방금 넣은 문자열을 건너뛰어야 하는 이유가 있습니다. `"a"`를 `"aa"`로 바꾸는 경우처럼 새 문자열 안에 찾는 문자열이 들어 있으면, 건너뛰지 않을 때 방금 넣은 것을 또 찾아 반복이 끝나지 않습니다.

### 07-13 숫자와 문자열 바꾸기

숫자 `120`과 문자열 `"120"`은 다른 값입니다. `120`은 `int` 4바이트에 담긴 수이고, `"120"`은 글자 `'1'`, `'2'`, `'0'` 세 개입니다. 서로 자동으로 바뀌지 않으므로 함수로 바꿉니다. 모두 `<string>`에 들어 있습니다.

| 함수 | 방향 | 예 |
|---|---|---|
| `to_string(값)` | 숫자 → 문자열 | `to_string(120)` → `"120"` |
| `stoi(문자열)` | 문자열 → `int` | `stoi("42")` → `42` |
| `stod(문자열)` | 문자열 → `double` | `stod("3.14")` → `3.14` |

`stoi`는 string to int, `stod`는 string to double을 줄인 이름입니다.

**숫자를 문자열로 `to_string`**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    int hp = 120;
    double rate = 3.5;

    string a = to_string(hp);
    string b = to_string(rate);

    cout << a << " (길이 " << a.size() << ")" << endl;
    cout << b << " (길이 " << b.size() << ")" << endl;

    string status = "HP: " + to_string(hp);
    cout << status << endl;
    return 0;
}
```

**실행 결과**

```text
120 (길이 3)
3.500000 (길이 8)
HP: 120
```

- `to_string(120)`은 3글자짜리 문자열 `"120"`입니다.
- `to_string(3.5)`는 `"3.5"`가 아니라 `"3.500000"`입니다. 실수는 `printf`의 `%f`처럼 항상 소수점 아래 6자리로 바뀝니다.
- 07-6에서 실패한 `"HP: " + 120`은 `"HP: " + to_string(120)`으로 씁니다. 오른쪽이 `string`이 되었으므로 문자열 잇기가 됩니다.

`cout`으로 출력만 할 때는 `to_string`이 필요 없습니다. 숫자가 들어간 문장을 **하나의 문자열 변수**로 만들어 두어야 할 때 씁니다. 캐릭터 상태를 한 줄 문자열로 만듭니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";
    int hp = 120;
    int maxHp = 120;

    string status = name + " HP " + to_string(hp) + "/" + to_string(maxHp);
    cout << status << endl;

    hp -= 35;
    status = name + " HP " + to_string(hp) + "/" + to_string(maxHp);
    cout << status << endl;
    cout << "글자 수: " << status.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120
Arin HP 85/120
글자 수: 14
```

`status`는 문자열이므로 `size()`로 길이를 재거나, `vector<string>`에 로그로 쌓거나, 다른 문자열에 다시 이어 붙일 수 있습니다.

**문자열을 숫자로 `stoi`, `stod`**

입력받은 문자열이나 `substr`로 잘라 낸 조각은 숫자처럼 보여도 문자열입니다. `+`를 쓰면 더해지지 않고 이어집니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a = "42";
    string b = "8";

    cout << "문자열 +: " << a + b << endl;
    cout << "stoi 뒤 +: " << stoi(a) + stoi(b) << endl;

    string price = "3.14";
    cout << "stod: " << stod(price) * 2 << endl;

    cout << "stoi(\"12abc\"): " << stoi("12abc") << endl;
    cout << "stoi(\"  7\"): " << stoi("  7") << endl;
    cout << "stoi(\"3.9\"): " << stoi("3.9") << endl;
    return 0;
}
```

**실행 결과**

```text
문자열 +: 428
stoi 뒤 +: 50
stod: 6.28
stoi("12abc"): 12
stoi("  7"): 7
stoi("3.9"): 3
```

- `a + b`는 문자열 잇기라서 `428`, `stoi(a) + stoi(b)`는 정수 덧셈이라서 50입니다.
- `stoi`는 앞에서부터 숫자로 읽을 수 있는 데까지만 읽습니다. `"12abc"`는 12, `"3.9"`는 소수점 앞까지인 3입니다. 반올림하지 않습니다.
- 앞쪽의 공백은 건너뜁니다.

**숫자로 시작하지 않는 문자열**

숫자가 하나도 없는 문자열을 `stoi`에 넘기면 바꿀 수 없으므로 오류를 알리고 프로그램이 끝납니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    cout << "변환을 시작합니다." << endl;

    int count = stoi("abc");

    cout << "count: " << count << endl;
    return 0;
}
```

**실행 결과**

```text
변환을 시작합니다.
```

`stoi("abc")`에서 프로그램이 끝나 `count`는 출력되지 않습니다. 이렇게 오류를 알리는 방식을 예외라고 합니다. 예외는 Chapter 20에서 다룹니다. `int`에 담을 수 없을 만큼 큰 숫자를 넘겨도 같은 일이 생깁니다.

사용자가 입력한 문자열은 믿을 수 없으므로, `stoi`에 넘기기 전에 모든 글자가 숫자인지 `isdigit`으로 검사합니다. `25`, `12a`, `abc`를 차례로 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string text;

    for (int i = 0; i < 3; i++)
    {
        cout << "개수: ";
        cin >> text;

        bool isNumber = text.size() <= 4;
        for (char c : text)
        {
            if (!isdigit(c))
            {
                isNumber = false;
            }
        }

        if (isNumber)
        {
            int count = stoi(text);
            cout << count << "개, 두 배는 " << count * 2 << "개" << endl;
        }
        else
        {
            cout << "숫자가 아닙니다: " << text << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
개수: 25
25개, 두 배는 50개
개수: 12a
숫자가 아닙니다: 12a
개수: abc
숫자가 아닙니다: abc
```

- 숫자가 아닌 글자가 하나라도 있으면 `isNumber`가 `false`가 됩니다. `stoi`라면 12로 읽었을 `12a`도 걸러 냅니다.
- `text.size() <= 4`는 자릿수를 네 자리로 제한해 `int` 범위를 넘는 입력을 막습니다.
- 검사를 통과한 문자열만 `stoi`에 넘기므로 프로그램이 멈추지 않습니다.

### 07-14 `c_str()`

`printf`, `strlen`, `fopen`처럼 C에서 만든 함수는 `string`을 모르고 `const char*`만 받습니다. **`c_str()`**은 `string` 안의 글자들을 널 문자로 끝나는 C 문자열로 볼 수 있게 `const char*`를 돌려줍니다.

```cpp
#include <cstdio>
#include <cstring>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";

    printf("이름: %s\n", name.c_str());
    printf("strlen: %d\n", static_cast<int>(strlen(name.c_str())));

    const char* raw = "Sword";
    string item = raw;
    item += "+1";
    cout << item << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
strlen: 4
Sword+1
```

- `name.c_str()`은 `const char*`이므로 `%s`와 `strlen`에 그대로 넘길 수 있습니다.
- 반대 방향은 함수가 필요 없습니다. `string item = raw;`처럼 `const char*`를 `string`에 대입하면 글자들이 복사됩니다.

| 방향 | 방법 |
|---|---|
| `string` → `const char*` | `s.c_str()` |
| `const char*` → `string` | `string s = p;` 또는 `s = p;` |

`c_str()`이 돌려준 주소는 `string`이 가진 메모리의 주소입니다. `const`가 붙어 있어 그 주소로 글자를 고칠 수 없고, `string`의 내용을 바꾼 뒤에는 그 주소를 더 쓰면 안 됩니다. 필요한 자리에서 바로 `c_str()`을 부르는 것이 안전합니다.

**`string`을 그대로 `printf`에 넘기면**

`c_str()`을 빠뜨리고 `string` 변수를 `%s`에 넘기는 실수가 흔합니다.

```cpp
#include <cstdio>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";

    printf("이름: %s\n", name);
    return 0;
}
```

**컴파일 경고**

```text
warning C4477: 'printf' : 서식 문자열 '%s'에 'char *' 형식의 인수가 필요하지만 variadic 인수 1의 형식이 'std::string'입니다.
```

경고일 뿐이라 실행 파일은 만들어지지만 결과는 보장되지 않습니다. `%s`는 주소를 기대하는데 `string` 객체가 통째로 넘어갔기 때문입니다. 깨진 글자가 나오거나 프로그램이 멈출 수 있고, 우연히 제대로 출력되는 것처럼 보일 수도 있습니다. C4477 경고가 보이면 `.c_str()`을 붙입니다.

C++ 코드에서는 `cout << name`이면 충분합니다. `c_str()`은 C 함수를 꼭 써야 하는 자리에서만 씁니다.

### 07-15 `vector<string>`

`vector`는 `int`뿐 아니라 `string`도 담습니다. `vector<string>`은 "문자열을 담는 벡터"입니다. C에서는 이름 여러 개를 담으려면 `char names[10][16]` 같은 2차원 배열이나 포인터 배열이 필요했습니다.

파티원 이름을 담고, 가장 긴 이름을 찾고, 입력한 이름이 있는지 검색합니다. `Bora`를 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> party = {"Arin", "Bora"};
    party.push_back("Cedric");
    party.push_back("Dana");

    for (size_t i = 0; i < party.size(); i++)
    {
        cout << i + 1 << ". " << party[i] << endl;
    }

    string longest = party[0];
    for (string name : party)
    {
        if (name.size() > longest.size())
        {
            longest = name;
        }
    }
    cout << "가장 긴 이름: " << longest << endl;

    string target;
    cout << "찾을 이름: ";
    cin >> target;

    bool found = false;
    for (size_t i = 0; i < party.size(); i++)
    {
        if (party[i] == target)
        {
            cout << target << "은(는) " << i + 1 << "번입니다." << endl;
            found = true;
        }
    }
    if (!found)
    {
        cout << target << "은(는) 파티에 없습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1. Arin
2. Bora
3. Cedric
4. Dana
가장 긴 이름: Cedric
찾을 이름: Bora
Bora은(는) 2번입니다.
```

- `party.size()`는 이름의 개수이고 `party[i].size()`는 `i`번 이름의 글자 수입니다. 같은 이름의 함수지만 묻는 대상이 다릅니다.
- `party[i]`는 `string`이므로 `==`로 내용을 비교합니다. `party[1][0]`처럼 쓰면 1번 이름의 0번 글자 `'B'`입니다.
- `for (string name : party)`는 이름을 하나씩 `name`에 복사해 줍니다.

**문장을 단어로 나누기**

`find`와 `substr`을 반복하면 한 줄을 공백 기준으로 잘라 `vector<string>`에 담을 수 있습니다. `give Potion to Bora`를 입력한 결과입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    string line;
    vector<string> words;

    cout << "문장: ";
    getline(cin, line);

    size_t start = 0;
    size_t space = line.find(' ');
    while (space != string::npos)
    {
        words.push_back(line.substr(start, space - start));
        start = space + 1;
        space = line.find(' ', start);
    }
    words.push_back(line.substr(start));

    cout << "단어 " << words.size() << "개" << endl;
    for (size_t i = 0; i < words.size(); i++)
    {
        cout << i << ": [" << words[i] << "]" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
문장: give Potion to Bora
단어 4개
0: [give]
1: [Potion]
2: [to]
3: [Bora]
```

`start`는 지금 자를 단어의 첫 글자 위치, `space`는 그 뒤에 처음 나오는 공백의 위치입니다.

```text
give Potion to Bora
0123456789012345678
    ▲      ▲  ▲
    4      11 14
```

| 반복 | `start` | `space` | `substr(start, space - start)` |
|---|---|---|---|
| 1 | 0 | 4 | `give` |
| 2 | 5 | 11 | `Potion` |
| 3 | 12 | 14 | `to` |
| 반복 끝 | 15 | `npos` | 마지막 단어는 `substr(15)` → `Bora` |

- 단어의 길이는 `space - start`입니다. 공백의 위치에서 단어의 시작 위치를 빼면 그 사이의 글자 수가 됩니다.
- 공백을 더 찾지 못하면 반복이 끝납니다. 이때 `start`부터 끝까지가 마지막 단어이므로 반복 뒤에 한 번 더 `push_back`합니다.
- 공백이 두 칸 연달아 있으면 그 사이의 빈 문자열도 단어로 들어갑니다. 빈 단어를 빼려면 `push_back` 전에 `empty()`로 검사합니다.

한 줄을 공백으로 쪼개는 더 간단한 도구 `istringstream`은 Chapter 12에서 다룹니다.

### 07-16 `string`과 메모리

`string`은 `vector`처럼 글자를 담을 메모리를 스스로 관리합니다. 지금 담긴 글자 수가 `size()`이고, 메모리를 새로 받지 않고 담을 수 있는 글자 수가 **용량** `capacity()`입니다. 글자를 하나씩 100개 덧붙이면서 용량이 바뀔 때만 출력합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string text;
    size_t capacity = text.capacity();

    cout << "size " << text.size() << ", capacity " << capacity << endl;

    for (int i = 0; i < 100; i++)
    {
        text += 'a';
        if (text.capacity() != capacity)
        {
            capacity = text.capacity();
            cout << "size " << text.size() << ", capacity " << capacity << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
size 0, capacity 15
size 16, capacity 31
size 32, capacity 47
size 48, capacity 70
size 71, capacity 105
```

- 빈 문자열인데도 용량이 15입니다. Visual Studio의 `string`은 15글자까지는 변수 자신의 안에 있는 작은 공간에 담습니다. 이름이나 명령어 같은 짧은 문자열은 힙 메모리를 쓰지 않습니다.
- 16번째 글자를 넣는 순간 용량이 31로 늘었습니다. 이때 힙에서 더 큰 메모리를 받고, 글자들을 옮겨 담습니다. C에서 `realloc`으로 직접 하던 일입니다.
- 그 뒤로 47, 70, 105로 점점 크게 늘어납니다. 한 글자 넣을 때마다 메모리를 다시 받지 않도록 여유를 두는 것으로, Chapter 06의 `vector`와 같은 방식입니다.
- 용량의 구체적인 숫자는 컴파일러마다 다릅니다. 위 숫자는 Visual Studio x64의 결과입니다.

```text
string name = "Arin";                 4글자: 변수 안의 작은 공간에 저장
┌──────────────────────────┐
│ A r i n \0               │  size 4, capacity 15
└──────────────────────────┘

name = "Arin the Brave Knight";       21글자: 힙에 메모리를 받아 저장
┌──────────────────────────┐         ┌─────────────────────────────────┐
│ 힙 메모리의 주소  ────────┼────────▶│ A r i n   t h e   B r a v e ... │
└──────────────────────────┘         └─────────────────────────────────┘
                                       size 21, capacity 31
```

C 문자열과 견주면 다음과 같습니다.

| 항목 | `char` 배열 | `string` |
|---|---|---|
| 버퍼 크기 | 선언할 때 정함 | 정하지 않음 |
| 더 긴 문자열을 넣으면 | 배열 바깥에 써서 오류 | 메모리를 늘려서 담음 |
| 메모리 해제 | `malloc`으로 받았다면 `free` | 변수가 사라질 때 자동 |
| 대입 `=` | 배열끼리는 불가 | 글자들을 복사 |

`string`을 대입하거나 다른 `string`으로 초기화하면 글자들이 모두 복사됩니다. 긴 문자열을 자주 복사하면 그만큼 시간이 듭니다. 복사 없이 함수에 넘기는 방법은 Chapter 08에서 다룹니다.

### 07-17 종합: 채팅 명령어 해석기

채팅 창에 입력한 한 줄을 해석하는 프로그램입니다. `/`로 시작하면 명령어이고, 아니면 일반 채팅입니다.

| 입력 | 동작 |
|---|---|
| `/say 내용` | 내용을 채팅으로 출력 |
| `/shout 내용` | 내용을 대문자로 바꿔 출력 |
| `/give 아이템 개수` | 아이템을 개수만큼 지급하고 누적 개수를 출력 |
| `/name 새이름` | 캐릭터 이름을 바꿈 |
| `/quit` | 종료 |
| 그 밖의 `/명령` | 알 수 없는 명령어라고 알림 |
| `/` 없이 쓴 줄 | 일반 채팅으로 출력 |

한 줄은 다음 순서로 나눕니다.

```text
/give Potion 3
     ▲
     첫 공백: 앞은 명령어 "/give", 뒤는 인자 "Potion 3"

Potion 3
      ▲
      인자의 첫 공백: 앞은 아이템 "Potion", 뒤는 개수 "3"  →  stoi  →  3
```

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string playerName = "Arin";
    string line;
    int totalItems = 0;
    bool isRunning = true;

    cout << "명령어: /say, /shout, /give, /name, /quit" << endl;

    while (isRunning)
    {
        cout << "> ";
        getline(cin, line);

        if (line.empty())
        {
            continue;
        }

        if (line[0] != '/')
        {
            cout << "[" << playerName << "] " << line << endl;
            continue;
        }

        string command;
        string argument;
        size_t space = line.find(' ');
        if (space == string::npos)
        {
            command = line;
        }
        else
        {
            command = line.substr(0, space);
            argument = line.substr(space + 1);
        }

        if (command == "/quit")
        {
            cout << "채팅을 종료합니다." << endl;
            isRunning = false;
        }
        else if (command == "/say")
        {
            cout << "[" << playerName << "] " << argument << endl;
        }
        else if (command == "/shout")
        {
            for (size_t i = 0; i < argument.size(); i++)
            {
                argument[i] = toupper(argument[i]);
            }
            cout << "[" << playerName << "] " << argument << "!" << endl;
        }
        else if (command == "/name")
        {
            if (argument.empty() || argument.find(' ') != string::npos)
            {
                cout << "사용법: /name 새이름" << endl;
            }
            else
            {
                cout << playerName << " -> " << argument << endl;
                playerName = argument;
            }
        }
        else if (command == "/give")
        {
            size_t split = argument.find(' ');
            if (split == string::npos)
            {
                cout << "사용법: /give 아이템 개수" << endl;
            }
            else
            {
                string item = argument.substr(0, split);
                string countText = argument.substr(split + 1);

                bool isNumber = !countText.empty() && countText.size() <= 4;
                for (char c : countText)
                {
                    if (!isdigit(c))
                    {
                        isNumber = false;
                    }
                }

                if (isNumber)
                {
                    int count = stoi(countText);
                    totalItems += count;

                    string message = item + " x" + to_string(count) + " 지급";
                    cout << message << ", 누적 " << totalItems << "개" << endl;
                }
                else
                {
                    cout << "개수는 숫자로 적습니다: " << countText << endl;
                }
            }
        }
        else
        {
            cout << "알 수 없는 명령어: " << command << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
명령어: /say, /shout, /give, /name, /quit
> hello there
[Arin] hello there
> /say good morning
[Arin] good morning
> /shout dragon is coming
[Arin] DRAGON IS COMING!
> /give Potion 3
Potion x3 지급, 누적 3개
> /give Potion 12
Potion x12 지급, 누적 15개
> /give Elixir many
개수는 숫자로 적습니다: many
> /give Sword
사용법: /give 아이템 개수
> /name Bora
Arin -> Bora
> /say hi
[Bora] hi
> /dance
알 수 없는 명령어: /dance
> /quit
채팅을 종료합니다.
```

쓰인 기능을 차례로 짚으면 다음과 같습니다.

| 코드 | 쓰인 기능 | 절 |
|---|---|---|
| `getline(cin, line)` | 공백이 있는 한 줄 입력 | 07-8 |
| `line.empty()`, `line[0] != '/'` | 빈 줄 검사, 첫 글자 확인 | 07-3, 07-4 |
| `line.find(' ')`, `substr` | 명령어와 인자 나누기 | 07-10, 07-11 |
| `command == "/say"` | 문자열 비교로 분기 | 07-7 |
| `toupper(argument[i])` | 인덱스 `for`로 대문자 변환 | 07-5 |
| `isdigit(c)`, `stoi(countText)` | 검사한 뒤 숫자로 변환 | 07-13 |
| `item + " x" + to_string(count)` | 숫자를 넣어 문자열 만들기 | 07-6, 07-13 |

- `line[0]`을 읽기 전에 `line.empty()`를 먼저 검사합니다. 빈 문자열에는 0번 글자가 없기 때문입니다.
- `/quit`처럼 공백이 없는 줄은 `space`가 `npos`이므로 줄 전체가 명령어이고 `argument`는 빈 문자열로 남습니다.
- `/give Elixir many`는 `many`가 숫자 검사에서 걸러져 `stoi`까지 가지 않습니다. `/give Sword`는 인자 안에 공백이 없어 사용법을 출력합니다.
- `/name Bora` 뒤의 채팅은 `[Bora]`로 출력됩니다. `playerName = argument;`가 글자를 복사해 두었기 때문입니다.
- `switch`는 정수와 `enum class`에만 쓸 수 있고 `string`에는 쓸 수 없으므로, 명령어 분기는 `if`와 `else if`로 합니다.

## 연습문제

정답 프로그램은 안내 문구를 출력하지 않고 바로 입력을 읽습니다. 길이나 위치를 다루는 문제의 입력은 영문자, 숫자, 공백, 기호로만 이루어집니다.

### 쉬움

#### 1. 이름의 길이

이름 하나를 입력받아 이름과 글자 수를 출력하세요.

**입력 예**

```text
Arin
```

**출력 예**

```text
Arin: 4글자
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name;

    cin >> name;
    cout << name << ": " << name.size() << "글자" << endl;
    return 0;
}
```

`size()`는 널 문자를 빼고 담긴 글자 수를 돌려줍니다.

</details>

#### 2. 대문자로 바꾸기

단어 하나를 입력받아 모든 글자를 대문자로 바꿔 출력하세요.

**입력 예**

```text
goblin
```

**출력 예**

```text
GOBLIN
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string word;

    cin >> word;

    for (size_t i = 0; i < word.size(); i++)
    {
        word[i] = toupper(word[i]);
    }

    cout << word << endl;
    return 0;
}
```

글자를 바꿔야 하므로 인덱스 `for`를 씁니다. 범위 기반 `for`의 변수는 복사본이라 원래 문자열이 바뀌지 않습니다.

</details>

#### 3. 한 줄 따라 쓰기

공백이 들어 있는 한 줄을 입력받아 대괄호로 감싸 출력하고, 다음 줄에 글자 수를 출력하세요.

**입력 예**

```text
Welcome to the village
```

**출력 예**

```text
[Welcome to the village]
22글자
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string line;

    getline(cin, line);

    cout << "[" << line << "]" << endl;
    cout << line.size() << "글자" << endl;
    return 0;
}
```

`cin >> line`으로 받으면 `Welcome`만 들어옵니다. 공백 세 개도 글자 수에 포함됩니다.

</details>

#### 4. 앞 세 글자와 뒤 세 글자

세 글자 이상인 단어 하나를 입력받아 앞 세 글자와 뒤 세 글자를 출력하세요.

**입력 예**

```text
Dragonfly
```

**출력 예**

```text
앞 3글자: Dra
뒤 3글자: fly
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string word;

    cin >> word;

    cout << "앞 3글자: " << word.substr(0, 3) << endl;
    cout << "뒤 3글자: " << word.substr(word.size() - 3) << endl;
    return 0;
}
```

`substr`의 두 번째 인자는 길이입니다. 인자를 하나만 주면 그 위치부터 끝까지 자릅니다.

</details>

#### 5. 단어 포함 여부

첫 줄에서 문장을, 둘째 줄에서 찾을 단어를 입력받습니다. 문장에 단어가 들어 있으면 처음 나오는 위치를, 없으면 `없음`을 출력하세요.

**입력 예**

```text
the slime attacks
slime
```

**출력 예**

```text
4번 위치에서 발견
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string line;
    string word;

    getline(cin, line);
    getline(cin, word);

    size_t pos = line.find(word);
    if (pos == string::npos)
    {
        cout << "없음" << endl;
    }
    else
    {
        cout << pos << "번 위치에서 발견" << endl;
    }
    return 0;
}
```

`find`의 결과는 `size_t` 변수에 담고 `string::npos`와 비교합니다. 두 줄 모두 `getline`으로 읽었으므로 `cin.ignore`는 필요 없습니다.

</details>

### 보통

#### 6. 회문 판별

단어 하나를 입력받아 앞에서 읽어도 뒤에서 읽어도 같은 회문인지 출력하세요. 대문자와 소문자는 같은 글자로 봅니다.

**입력 예**

```text
Level
```

**출력 예**

```text
Level: 회문입니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string word;

    cin >> word;

    string lower = word;
    for (size_t i = 0; i < lower.size(); i++)
    {
        lower[i] = tolower(lower[i]);
    }

    bool isPalindrome = true;
    size_t length = lower.size();
    for (size_t i = 0; i < length / 2; i++)
    {
        if (lower[i] != lower[length - 1 - i])
        {
            isPalindrome = false;
        }
    }

    if (isPalindrome)
    {
        cout << word << ": 회문입니다" << endl;
    }
    else
    {
        cout << word << ": 회문이 아닙니다" << endl;
    }
    return 0;
}
```

출력에는 입력한 모양을 그대로 쓰기 위해 `lower`에 복사한 뒤 복사본만 소문자로 바꿉니다. `i`번 글자와 짝이 되는 글자는 `length - 1 - i`번이고, 절반까지만 비교하면 됩니다.

</details>

#### 7. 단어 수 세기

한 줄을 입력받아 단어의 개수를 출력하세요. 단어 사이에 공백이 여러 칸 있을 수 있습니다.

**입력 예**

```text
the brave   knight rests
```

**출력 예**

```text
단어 4개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <cctype>
using namespace std;

int main()
{
    string line;
    int count = 0;
    bool inWord = false;

    getline(cin, line);

    for (char c : line)
    {
        if (isspace(c))
        {
            inWord = false;
        }
        else if (!inWord)
        {
            inWord = true;
            count++;
        }
    }

    cout << "단어 " << count << "개" << endl;
    return 0;
}
```

공백의 개수를 세면 공백이 연달아 있을 때 틀립니다. 공백이 아닌 글자를 만났는데 직전까지 단어 밖이었다면 새 단어가 시작된 것이므로, 그때만 개수를 늘립니다.

</details>

#### 8. 확장자 꺼내기

파일 이름 하나를 입력받아 마지막 `.`을 기준으로 이름과 확장자를 나눠 출력하세요. `.`이 없으면 `확장자 없음`을 출력합니다.

**입력 예**

```text
save.backup.dat
```

**출력 예**

```text
이름: save.backup
확장자: dat
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string file;

    cin >> file;

    size_t dot = file.rfind('.');
    if (dot == string::npos)
    {
        cout << "확장자 없음" << endl;
    }
    else
    {
        cout << "이름: " << file.substr(0, dot) << endl;
        cout << "확장자: " << file.substr(dot + 1) << endl;
    }
    return 0;
}
```

`find`를 쓰면 첫 번째 `.`에서 잘려 확장자가 `backup.dat`가 됩니다. 마지막 `.`을 찾아야 하므로 `rfind`를 씁니다.

</details>

### 어려움

#### 9. 금칙어 필터

금칙어는 `bad`, `noob`, `hack` 세 개입니다. 한 줄을 입력받아 그 안의 금칙어를 모두 같은 길이의 `*`로 가려 출력하고, 가린 횟수를 출력하세요. 대문자와 소문자를 구분하지 않고 찾으며, 금칙어가 아닌 부분은 입력한 대소문자 그대로 출력합니다.

**입력 예**

```text
You BAD Noob, stop hacking, bad boy
```

**출력 예**

```text
You *** ****, stop ****ing, *** boy
가린 횟수: 4
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cctype>
using namespace std;

int main()
{
    vector<string> banned = {"bad", "noob", "hack"};
    string text;
    int count = 0;

    getline(cin, text);

    string lower = text;
    for (size_t i = 0; i < lower.size(); i++)
    {
        lower[i] = tolower(lower[i]);
    }

    for (string word : banned)
    {
        string stars(word.size(), '*');

        size_t pos = lower.find(word);
        while (pos != string::npos)
        {
            text.replace(pos, word.size(), stars);
            lower.replace(pos, word.size(), stars);
            count++;
            pos = lower.find(word, pos + word.size());
        }
    }

    cout << text << endl;
    cout << "가린 횟수: " << count << endl;
    return 0;
}
```

- 원래 문장 `text`와 모두 소문자로 바꾼 복사본 `lower`를 함께 둡니다. 찾기는 `lower`에서 하고, 가리기는 같은 위치의 `text`에 합니다. 두 문자열은 길이가 같아서 위치가 그대로 통합니다.
- 금칙어와 길이가 같은 `*`로 바꾸므로 바꾼 뒤에도 두 문자열의 길이와 위치가 어긋나지 않습니다.
- `lower`도 함께 `*`로 바꿔 두면 같은 자리를 다시 찾지 않습니다.
- `hacking`은 `hack`을 포함하므로 앞의 네 글자만 가려집니다.

</details>

#### 10. 텍스트 명령 인벤토리

한 줄씩 명령을 입력받아 `vector<Item>` 인벤토리를 관리하는 프로그램을 만드세요. `Item`은 이름과 개수를 가진 구조체입니다. 입력이 끝나거나 `quit`이 들어오면 끝납니다.

| 명령 | 동작 |
|---|---|
| `add 이름 개수` | 같은 이름이 있으면 개수를 더하고, 없으면 새로 추가 |
| `use 이름` | 개수를 1 줄이고, 0이 되면 목록에서 삭제. 없는 이름이면 알림 |
| `list` | 가진 아이템을 모두 출력. 없으면 비었다고 알림 |
| `quit` | 종료 |

개수가 1\~9999의 숫자가 아니면 추가하지 않고 알립니다. 그 밖의 줄은 알 수 없는 명령으로 처리합니다.

**입력 예**

```text
list
add Potion 3
add Sword 1
add Potion 2
list
use Sword
use Shield
add Elixir two
list
drop Potion
quit
```

**출력 예**

```text
가방이 비었습니다.
Potion x3 추가
Sword x1 추가
Potion x2 추가
- Potion x5
- Sword x1
Sword 사용, 남은 개수 0
Shield: 가방에 없습니다.
개수가 올바르지 않습니다: two
- Potion x5
알 수 없는 명령: drop Potion
종료합니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <cctype>
using namespace std;

struct Item
{
    string name;
    int count;
};

int main()
{
    vector<Item> bag;
    string line;
    bool isRunning = true;

    while (isRunning && getline(cin, line))
    {
        vector<string> words;
        size_t start = 0;
        size_t space = line.find(' ');
        while (space != string::npos)
        {
            if (space > start)
            {
                words.push_back(line.substr(start, space - start));
            }
            start = space + 1;
            space = line.find(' ', start);
        }
        if (start < line.size())
        {
            words.push_back(line.substr(start));
        }

        if (words.empty())
        {
            continue;
        }

        string command = words[0];

        if (command == "quit" && words.size() == 1)
        {
            cout << "종료합니다." << endl;
            isRunning = false;
        }
        else if (command == "list" && words.size() == 1)
        {
            if (bag.empty())
            {
                cout << "가방이 비었습니다." << endl;
            }
            for (Item item : bag)
            {
                cout << "- " << item.name << " x" << item.count << endl;
            }
        }
        else if (command == "add" && words.size() == 3)
        {
            string name = words[1];
            string countText = words[2];

            bool isNumber = countText.size() <= 4;
            for (char c : countText)
            {
                if (!isdigit(c))
                {
                    isNumber = false;
                }
            }

            if (!isNumber || stoi(countText) == 0)
            {
                cout << "개수가 올바르지 않습니다: " << countText << endl;
            }
            else
            {
                int count = stoi(countText);
                bool found = false;

                for (size_t i = 0; i < bag.size(); i++)
                {
                    if (bag[i].name == name)
                    {
                        bag[i].count += count;
                        found = true;
                    }
                }
                if (!found)
                {
                    bag.push_back({name, count});
                }
                cout << name << " x" << count << " 추가" << endl;
            }
        }
        else if (command == "use" && words.size() == 2)
        {
            string name = words[1];
            int index = -1;

            for (size_t i = 0; i < bag.size(); i++)
            {
                if (bag[i].name == name)
                {
                    index = static_cast<int>(i);
                }
            }

            if (index == -1)
            {
                cout << name << ": 가방에 없습니다." << endl;
            }
            else
            {
                bag[index].count--;
                cout << name << " 사용, 남은 개수 " << bag[index].count << endl;

                if (bag[index].count == 0)
                {
                    bag.erase(bag.begin() + index);
                }
            }
        }
        else
        {
            cout << "알 수 없는 명령: " << line << endl;
        }
    }
    return 0;
}
```

- 한 줄을 07-15의 방법으로 단어 `vector`로 나눈 뒤, 첫 단어와 단어 개수로 명령을 구분합니다. `add Potion`처럼 인자 개수가 맞지 않는 줄은 마지막 `else`로 갑니다.
- `isNumber`가 `false`이면 `||`의 오른쪽을 계산하지 않으므로, 숫자가 아닌 문자열이 `stoi`에 넘어가지 않습니다.
- 같은 이름을 찾을 때 `bag[i].name == name`으로 문자열 내용을 비교합니다. 원소를 고쳐야 하므로 범위 기반 `for`가 아니라 인덱스로 접근합니다.
- 개수가 0이 된 아이템은 `bag.erase(bag.begin() + index)`로 지웁니다. 출력을 먼저 하고 지워야 지워진 원소를 읽지 않습니다.

</details>

---

[<< 이전 문서](./06-array.md) / [다음 문서 >>](./08-function.md)

[상위 문서로 돌아가기](./README.md)

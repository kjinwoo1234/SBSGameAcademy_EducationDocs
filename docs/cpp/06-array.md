# Chapter 06 배열과 벡터

## 학습 목표

- C 배열의 한계 네 가지를 말하고 `std::size`로 배열 길이를 구할 수 있다.
- `std::array`로 길이를 아는 고정 배열을 만들고 통째로 대입하고 비교할 수 있다.
- `vector`를 만들고 `push_back`, `size`, `[]`, `at`, `front`, `back`으로 원소를 다룰 수 있다.
- 범위를 벗어난 접근이 어떤 결과를 내는지 설명하고 `[]`와 `at`을 골라 쓸 수 있다.
- `size_t`가 부호 없는 타입이라는 점과 경고 C4267, C4018의 뜻을 설명하고 고칠 수 있다.
- `pop_back`, `insert`, `erase`, `clear`, `resize`로 원소를 넣고 뺄 수 있다.
- `size`와 `capacity`의 차이, `reserve`의 쓰임을 설명할 수 있다.
- 구조체를 담는 `vector`와 2차원 `vector`를 만들 수 있다.

## 본문

### 06-1 C 배열 복습과 한계

C에서 쓰던 배열은 C++에서도 그대로 쓸 수 있습니다. 선언, 초기화, 인덱스, `sizeof`로 길이 구하기까지 문법이 같고, 출력만 `cout`으로 바뀝니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};
    int length = sizeof(scores) / sizeof(scores[0]);
    int sum = 0;
    int best = scores[0];

    for (int i = 0; i < length; i++)
    {
        sum += scores[i];
        if (scores[i] > best)
        {
            best = scores[i];
        }
    }

    cout << "길이: " << length << endl;
    cout << "첫 칸: " << scores[0] << ", 마지막 칸: " << scores[length - 1] << endl;
    cout << "합계: " << sum << ", 최고: " << best << endl;
    return 0;
}
```

**실행 결과**

```text
길이: 5
첫 칸: 80, 마지막 칸: 60
합계: 405, 최고: 100
```

| 항목 | C 배열의 규칙 |
|---|---|
| 선언 | `int scores[5];` |
| 초기화 | `int scores[5] = {80, 95, 70, 100, 60};` |
| 인덱스 | 0부터 `길이 - 1`까지 |
| 길이 구하기 | `sizeof(scores) / sizeof(scores[0])` |
| 모든 칸 돌기 | `for (int i = 0; i < length; i++)` 또는 범위 기반 for |

이 배열에는 게임을 만들 때 계속 걸리는 한계가 네 가지 있습니다. 하나씩 코드로 확인합니다.

**한계 1: 길이를 실행 중에 정할 수 없다**

몬스터 수를 입력받아 그만큼 칸을 만들고 싶어도, 배열의 길이는 컴파일할 때 정해져 있어야 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int count = 0;

    cin >> count;
    int scores[count];
    return 0;
}
```

**빌드 결과**

```text
CppStudy.cpp(9): error C2131: 식이 상수로 계산되지 않았습니다.
```

`count`의 값은 프로그램을 실행해 입력을 받아야 정해지는데, 배열의 길이 자리에는 컴파일할 때 값이 정해진 상수만 올 수 있습니다. 그래서 C에서는 `int scores[100];`처럼 넉넉하게 잡거나 `malloc`으로 직접 메모리를 빌렸습니다. 넉넉하게 잡으면 대부분의 칸이 낭비되고, 101번째 값이 들어오면 담을 곳이 없습니다.

**한계 2: 쓰고 있는 칸 수를 따로 세어야 한다**

길이 10짜리 배열에 아이템 가격을 3개만 넣었다면, "지금 3칸을 쓰고 있다"는 사실은 배열 어디에도 없습니다. 변수를 하나 더 두고 직접 세어야 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int prices[10] = {};
    int priceCount = 0;

    prices[priceCount] = 50;
    priceCount++;
    prices[priceCount] = 200;
    priceCount++;
    prices[priceCount] = 300;
    priceCount++;

    cout << "배열의 길이: " << sizeof(prices) / sizeof(prices[0]) << endl;
    cout << "넣은 개수: " << priceCount << endl;

    cout << "배열 전체: ";
    for (int p : prices)
    {
        cout << p << ' ';
    }
    cout << endl;

    cout << "넣은 것만: ";
    for (int i = 0; i < priceCount; i++)
    {
        cout << prices[i] << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
배열의 길이: 10
넣은 개수: 3
배열 전체: 50 200 300 0 0 0 0 0 0 0
넣은 것만: 50 200 300
```

- `sizeof`로 구한 길이는 언제나 10입니다. 값을 몇 개 넣었는지는 알려 주지 않습니다.
- 범위 기반 for는 배열 전체를 돌기 때문에 쓰지 않은 칸의 0까지 출력합니다.
- 넣은 것만 다루려면 `priceCount`를 값을 넣을 때마다 올리고, 반복문마다 이 변수를 써야 합니다. 한 군데라도 빠뜨리면 개수가 어긋납니다.

**한계 3: 배열을 통째로 대입할 수 없다**

`int` 변수는 `b = a;`로 복사하지만 배열은 그렇게 쓸 수 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a[3] = {1, 2, 3};
    int b[3] = {0, 0, 0};

    b = a;
    cout << b[0] << endl;
    return 0;
}
```

**빌드 결과**

```text
CppStudy.cpp(9): error C3863: 배열 형식 'int [3]'은(는) 할당할 수 없습니다.
```

배열을 복사하려면 `for`로 한 칸씩 옮기거나 `memcpy`를 써야 합니다. 비교도 같습니다. `a == b`는 컴파일은 되지만 칸의 값이 아니라 두 배열의 시작 주소를 비교하므로, 내용이 같아도 결과는 거짓입니다.

**한계 4: 범위를 벗어나도 막아 주지 않는다**

칸이 5개인 배열의 유효한 인덱스는 0부터 4까지입니다. `scores[5]`는 배열 바로 뒤의 메모리를 읽습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};

    cout << "scores[4]: " << scores[4] << endl;
    cout << "scores[5]: " << scores[5] << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
scores[4]: 60
scores[5]: 32759
```

오류도 경고도 없이 실행되고, `scores[5]` 자리에는 그 메모리에 우연히 들어 있던 쓰레기값이 나옵니다. 이 값은 실행할 때마다, 컴퓨터마다 다를 수 있습니다. 읽기가 아니라 쓰기였다면 다른 변수의 값을 망가뜨립니다.

네 가지 한계와 해결 수단을 정리하면 다음과 같습니다.

| C 배열의 한계 | 해결 수단 | 다루는 곳 |
|---|---|---|
| 길이를 실행 중에 정할 수 없다 | `vector` | 06-4, 06-5 |
| 쓰는 칸 수를 따로 세어야 한다 | `vector`의 `push_back`과 `size()` | 06-5 |
| 통째로 대입하고 비교할 수 없다 | `std::array`, `vector`의 `=`와 `==` | 06-3, 06-13 |
| 범위를 벗어나도 막아 주지 않는다 | `at()` | 06-7 |

### 06-2 `std::size`

배열의 길이를 구하는 `sizeof(scores) / sizeof(scores[0])`는 길고, 배열 이름을 두 번 적다가 틀리기 쉽습니다. C++ 표준 라이브러리의 **`size`** 함수는 배열 이름 하나만 받아 칸 수를 돌려줍니다. 표준 라이브러리의 이름이므로 정식 이름은 `std::size`이고, `using namespace std;`가 있으면 `size`만 씁니다.

`size`는 `<iterator>` 헤더에 들어 있습니다. 뒤에서 쓸 `<array>`나 `<vector>`를 포함해도 함께 들어옵니다.

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

```cpp
#include <iostream>
#include <iterator>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};
    double rates[] = {0.5, 1.5, 2.0};

    cout << "sizeof로 계산: " << sizeof(scores) / sizeof(scores[0]) << endl;
    cout << "size(scores): " << size(scores) << endl;
    cout << "size(rates): " << size(rates) << endl;
    return 0;
}
```

**실행 결과**

```text
sizeof로 계산: 5
size(scores): 5
size(rates): 3
```

- `size(scores)`는 `sizeof` 계산과 같은 5를 돌려줍니다.
- `rates`처럼 길이를 적지 않고 초기화한 배열도 초기화 값의 개수인 3이 나옵니다.
- 자료형이 `int`든 `double`이든 쓰는 법이 같습니다. 한 칸의 크기로 나누는 계산을 `size`가 대신 합니다.

길이가 필요한 계산에 그대로 넣어 쓸 수 있습니다.

```cpp
#include <iostream>
#include <iterator>
using namespace std;

int main()
{
    int damages[] = {15, 22, 8, 30};
    int sum = 0;

    for (int d : damages)
    {
        sum += d;
    }

    cout << "공격 횟수: " << size(damages) << endl;
    cout << "총 피해: " << sum << endl;
    cout << "평균 피해: " << static_cast<double>(sum) / size(damages) << endl;
    return 0;
}
```

**실행 결과**

```text
공격 횟수: 4
총 피해: 75
평균 피해: 18.75
```

초기화 목록에 값을 하나 더 적으면 `size(damages)`도 저절로 5가 됩니다. 길이를 숫자로 따로 적어 둔 곳이 없으므로 고칠 곳도 없습니다.

`size`가 돌려주는 값은 `int`가 아닌 `size_t`라는 타입입니다. 이 타입과 `int`를 섞어 쓸 때의 주의점은 06-8에서 다룹니다.

**포인터에는 쓸 수 없다**

`sizeof` 계산에는 함정이 하나 있었습니다. 배열이 아니라 포인터에 쓰면 오류 없이 틀린 값이 나옵니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};
    int* p = scores;

    cout << sizeof(p) / sizeof(p[0]) << endl;
    return 0;
}
```

**실행 결과**

```text
2
```

`p`는 포인터라서 `sizeof(p)`는 8이고 `sizeof(p[0])`은 4입니다. 8 / 4 = 2라는 엉뚱한 길이가 조용히 나옵니다. 같은 자리에 `size`를 쓰면 컴파일러가 막아 줍니다.

```cpp
#include <iostream>
#include <iterator>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};
    int* p = scores;

    cout << size(p) << endl;
    return 0;
}
```

**빌드 결과**

```text
CppStudy.cpp(10): error C2672: 'std::size': 일치하는 오버로드된 함수가 없습니다.
```

포인터는 첫 칸의 주소만 알고 칸이 몇 개인지는 모릅니다. `size`는 길이를 알 수 있는 대상만 받으므로, 포인터를 넘기면 "맞는 `size` 함수가 없다"는 오류로 알려 줍니다. 틀린 값으로 실행되는 것보다 빌드에서 걸리는 편이 훨씬 고치기 쉽습니다.

| 방법 | 배열에 쓰면 | 포인터에 쓰면 |
|---|---|---|
| `sizeof(a) / sizeof(a[0])` | 길이 | 오류 없이 틀린 값 |
| `size(a)` | 길이 | 컴파일 오류 |

### 06-3 `std::array`

**`std::array`**는 C 배열과 똑같이 길이가 고정된 배열이지만, 자기 길이를 알고 있고 통째로 대입하고 비교할 수 있는 타입입니다. `<array>` 헤더를 포함해서 씁니다.

```cpp
array<int, 5> scores = {80, 95, 70, 100, 60};
```

```text
array < int , 5 >  scores
         │    │      └─ 변수 이름
         │    └──────── 칸의 개수
         └───────────── 칸 하나의 자료형
```

`<`와 `>` 사이는 타입과 길이를 적는 자리입니다. `array<int, 5>` 전체가 하나의 자료형 이름이고 "`int` 5칸짜리 배열"이라고 읽습니다. 이렇게 꺾쇠 안에 타입이나 값을 적어 넣는 문법의 원리는 Chapter 17에서 다룹니다.

| C 배열 | `std::array` |
|---|---|
| `int scores[5];` | `array<int, 5> scores;` |
| `double rates[3];` | `array<double, 3> rates;` |
| `char grades[4];` | `array<char, 4> grades;` |

```cpp
#include <iostream>
#include <array>
using namespace std;

int main()
{
    array<int, 5> scores = {80, 95, 70, 100, 60};

    cout << "길이: " << scores.size() << endl;
    cout << "첫 칸: " << scores[0] << endl;

    scores[2] = 75;

    int sum = 0;
    for (int s : scores)
    {
        cout << s << ' ';
        sum += s;
    }
    cout << endl;
    cout << "합계: " << sum << endl;
    return 0;
}
```

**실행 결과**

```text
길이: 5
첫 칸: 80
80 95 75 100 60
합계: 410
```

- `scores.size()`는 칸의 개수 5를 돌려줍니다. 변수 이름 뒤에 `.`을 찍고 함수를 부르는 모양은 구조체의 멤버에 `.`으로 접근하던 것과 같습니다. `scores`가 가진 기능을 꺼내 쓴다고 읽으면 됩니다.
- `scores[2] = 75;`처럼 `[]`로 읽고 쓰는 법은 C 배열과 같고, 인덱스도 0부터 시작합니다.
- 범위 기반 for도 C 배열과 똑같이 쓸 수 있습니다.
- 초기화하지 않은 `array<int, 5> scores;`의 칸에는 C 배열처럼 쓰레기값이 들어 있습니다. 모두 0으로 시작하려면 `array<int, 5> scores = {};`로 씁니다.

**통째로 대입하고 비교하기**

`std::array`는 `=`로 모든 칸을 복사하고 `==`로 모든 칸을 비교합니다. C에서는 이렇게 썼습니다.

```c
int a[3] = {10, 20, 30};
int b[3];
int same = 1;

for (int i = 0; i < 3; i++)
{
    b[i] = a[i];
}
for (int i = 0; i < 3; i++)
{
    if (a[i] != b[i])
    {
        same = 0;
    }
}
```

`std::array`로는 연산자 하나씩이면 됩니다.

```cpp
#include <iostream>
#include <array>
using namespace std;

int main()
{
    array<int, 3> a = {10, 20, 30};
    array<int, 3> b = {};

    b = a;
    cout << "b: " << b[0] << ' ' << b[1] << ' ' << b[2] << endl;
    cout << boolalpha;
    cout << "a == b: " << (a == b) << endl;

    b[0] = 99;
    cout << "b[0]을 바꾼 뒤 a[0]: " << a[0] << endl;
    cout << "a == b: " << (a == b) << endl;
    cout << "a != b: " << (a != b) << endl;
    return 0;
}
```

**실행 결과**

```text
b: 10 20 30
a == b: true
b[0]을 바꾼 뒤 a[0]: 10
a == b: false
a != b: true
```

- `b = a;` 한 줄이 세 칸을 모두 복사합니다.
- `b`는 `a`와 따로 있는 배열입니다. `b[0]`을 99로 바꿔도 `a[0]`은 10 그대로입니다.
- `a == b`는 같은 자리의 칸끼리 모두 같을 때만 `true`입니다. 한 칸이 달라지자 `false`가 됩니다.

길이가 다른 `array`는 서로 다른 자료형입니다. `array<int, 3>`에 `array<int, 5>`를 대입하면 컴파일 오류가 납니다.

```cpp
#include <iostream>
#include <array>
using namespace std;

int main()
{
    array<int, 3> a = {10, 20, 30};
    array<int, 5> c = {};

    c = a;
    return 0;
}
```

**빌드 결과**

```text
CppStudy.cpp(10): error C2679: 이항 '=': 오른쪽 피연산자로 'std::array<int,3>' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

| 할 일 | C 배열 | `std::array` |
|---|---|---|
| 길이 구하기 | `sizeof(a) / sizeof(a[0])` 또는 `size(a)` | `a.size()` |
| 복사 | `for`로 한 칸씩 또는 `memcpy` | `b = a;` |
| 비교 | `for`로 한 칸씩 | `a == b` |
| 길이 바꾸기 | 불가 | 불가 |

`std::array`는 C 배열의 한계 가운데 "통째로 대입하고 비교"를 해결합니다. `a.size()`는 전체 칸 수만 돌려주므로 값을 몇 개 넣었는지는 여전히 따로 세어야 합니다. 길이도 여전히 컴파일할 때 정해집니다. 요일 7개, 주사위 눈 6개, 장비 슬롯 4개처럼 개수가 절대 바뀌지 않는 데이터에 씁니다.

### 06-4 `vector` 만들기

인벤토리의 아이템, 전투 기록, 화면의 몬스터처럼 게임의 데이터는 대부분 실행 중에 개수가 늘고 줍니다. 이런 데이터에는 **`vector`**를 씁니다. `vector`는 실행 중에 길이가 늘고 줄어드는 배열이며 우리말로 **벡터**라고 부릅니다. `<vector>` 헤더를 포함해서 씁니다.

용어 두 가지를 먼저 정합니다.

- **컨테이너**: 값 여러 개를 담아 관리하는 표준 라이브러리의 타입입니다. `std::array`와 `vector`가 컨테이너입니다.
- **원소**: 컨테이너에 담긴 값 하나하나입니다. C 배열에서 "칸의 값"이라고 부르던 것입니다.

```cpp
vector<int> damages;
vector<int> scores = {80, 95, 70};
```

`vector<int>`는 "`int`를 담는 벡터"라고 읽습니다. `array`와 달리 꺾쇠 안에 길이를 적지 않습니다. 길이는 타입의 일부가 아니라 실행 중에 바뀌는 값이기 때문입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages;
    vector<int> scores = {80, 95, 70};

    cout << "damages의 원소 수: " << damages.size() << endl;
    cout << "scores의 원소 수: " << scores.size() << endl;

    cout << "scores: ";
    for (int s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
damages의 원소 수: 0
scores의 원소 수: 3
scores: 80 95 70
```

- `vector<int> damages;`는 원소가 하나도 없는 빈 벡터를 만듭니다. `int` 변수와 달리 쓰레기값이 든 상태가 아니라, 정확히 "0개"인 상태로 시작합니다.
- `vector<int> scores = {80, 95, 70};`는 원소 세 개로 시작합니다.
- `size()`는 지금 들어 있는 원소의 개수를 돌려줍니다.
- 범위 기반 for로 모든 원소를 순서대로 읽을 수 있습니다.

`scores`를 그림으로 그리면 다음과 같습니다.

```text
vector<int> scores = {80, 95, 70};

 인덱스   [0]   [1]   [2]
        ┌─────┬─────┬─────┐
 원소   │ 80  │ 95  │ 70  │      size() = 3
        └─────┴─────┴─────┘
```

원소는 C 배열처럼 메모리에 나란히 놓이고 인덱스는 0부터 시작합니다. 다른 점은 이 줄이 실행 중에 길어지거나 짧아질 수 있다는 것입니다.

꺾쇠 안의 타입만 바꾸면 다른 자료형의 벡터가 됩니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<double> rates = {0.5, 1.5, 2.0};
    vector<char> grades = {'A', 'C', 'B', 'A'};

    cout << "rates " << rates.size() << "개: ";
    for (double r : rates)
    {
        cout << r << ' ';
    }
    cout << endl;

    cout << "grades " << grades.size() << "개: ";
    for (char g : grades)
    {
        cout << g << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
rates 3개: 0.5 1.5 2
grades 4개: A C B A
```

| 선언 | 뜻 |
|---|---|
| `vector<int> v;` | `int`를 담는 빈 벡터 |
| `vector<int> v = {1, 2, 3};` | 원소 1, 2, 3으로 시작하는 벡터 |
| `vector<double> v;` | `double`을 담는 빈 벡터 |
| `vector<char> v;` | `char`를 담는 빈 벡터 |

한 벡터에는 한 가지 타입만 담습니다. `vector<int>`에 `double` 값을 넣으면 `int` 변수에 넣을 때처럼 소수 부분이 잘립니다.

### 06-5 `push_back`과 `size`, 입력받아 채우기

**`push_back(값)`**은 벡터의 맨 뒤에 원소를 하나 붙입니다. 붙일 때마다 `size()`가 1씩 늘어납니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages;

    cout << "처음 원소 수: " << damages.size() << endl;

    damages.push_back(15);
    cout << "15를 넣은 뒤: " << damages.size() << endl;

    damages.push_back(22);
    cout << "22를 넣은 뒤: " << damages.size() << endl;

    damages.push_back(8);
    cout << "8을 넣은 뒤: " << damages.size() << endl;

    cout << "피해 기록: ";
    for (int d : damages)
    {
        cout << d << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
처음 원소 수: 0
15를 넣은 뒤: 1
22를 넣은 뒤: 2
8을 넣은 뒤: 3
피해 기록: 15 22 8
```

```text
처음                 (비어 있음)                 size() = 0

push_back(15)      ┌─────┐
                   │ 15  │                     size() = 1
                   └─────┘
push_back(22)      ┌─────┬─────┐
                   │ 15  │ 22  │               size() = 2
                   └─────┴─────┘
push_back(8)       ┌─────┬─────┬─────┐
                   │ 15  │ 22  │  8  │         size() = 3
                   └─────┴─────┴─────┘
```

- 원소는 넣은 순서대로 뒤에 붙습니다. 먼저 넣은 15가 인덱스 0, 마지막에 넣은 8이 인덱스 2입니다.
- 06-1의 한계 2에서 직접 세던 `priceCount`가 필요 없습니다. 개수는 벡터가 세고, 필요할 때 `size()`로 묻습니다.
- 길이를 미리 정하지 않았습니다. 네 번째, 다섯 번째 값도 `push_back`만 부르면 들어갑니다.

**개수를 먼저 입력받아 채우기**

입력받은 개수만큼 값을 읽어 벡터에 넣습니다. `3`을 입력한 뒤 `15 22 8`을 입력한 경우입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages;
    int count = 0;

    cout << "공격 횟수: ";
    cin >> count;

    cout << "피해량 " << count << "개: ";
    for (int i = 0; i < count; i++)
    {
        int damage = 0;

        cin >> damage;
        damages.push_back(damage);
    }

    int total = 0;
    for (int d : damages)
    {
        total += d;
    }

    cout << "기록한 횟수: " << damages.size() << endl;
    cout << "총 피해: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
공격 횟수: 3
피해량 3개: 15 22 8
기록한 횟수: 3
총 피해: 45
```

- 값을 임시 변수 `damage`에 읽은 다음 `push_back`으로 벡터에 넣습니다.
- 06-1의 한계 1에서 오류가 났던 "입력받은 개수만큼 담기"가 됩니다. `count`에 3이 들어오든 3000이 들어오든 코드는 그대로입니다.

**끝 표시가 나올 때까지 채우기**

개수를 모를 때는 끝을 알리는 값을 정해 두고 그 값이 나올 때까지 읽습니다. `-1`이 나오면 끝내는 프로그램에 `15 22 8 30 12 -1`을 입력한 경우입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages;

    cout << "피해량을 입력하세요. 끝은 -1: ";
    while (true)
    {
        int damage = 0;

        cin >> damage;
        if (damage == -1)
        {
            break;
        }
        damages.push_back(damage);
    }

    cout << "입력한 개수: " << damages.size() << endl;
    cout << "입력한 값: ";
    for (int d : damages)
    {
        cout << d << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
피해량을 입력하세요. 끝은 -1: 15 22 8 30 12 -1
입력한 개수: 5
입력한 값: 15 22 8 30 12
```

C 배열로 같은 프로그램을 만들려면 최대 개수를 미리 정해야 했습니다.

```c
int damages[100];
int count = 0;

while (count < 100)
{
    int damage = 0;

    scanf("%d", &damage);
    if (damage == -1)
    {
        break;
    }
    damages[count] = damage;
    count++;
}
```

| 비교 | C 배열 | `vector` |
|---|---|---|
| 최대 개수 | `100`처럼 미리 정함 | 정하지 않음 |
| 넣은 개수 | `count` 변수를 직접 관리 | `size()` |
| 꽉 찼는지 검사 | `count < 100`을 직접 검사 | 필요 없음 |
| 뒤에 넣기 | `damages[count] = damage; count++;` | `damages.push_back(damage);` |

### 06-6 `[]`, `front`, `back`

벡터의 원소도 배열처럼 `[인덱스]`로 읽고 씁니다. 인덱스는 0부터 `size() - 1`까지입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> hps = {120, 90, 30, 45};

    cout << "hps[0]: " << hps[0] << endl;
    cout << "hps[3]: " << hps[3] << endl;

    hps[2] = 0;
    hps[0] -= 20;
    hps[1]++;

    cout << "바꾼 뒤: ";
    for (int hp : hps)
    {
        cout << hp << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
hps[0]: 120
hps[3]: 45
바꾼 뒤: 100 91 0 45
```

- `hps[2] = 0;`처럼 대입하면 그 자리의 원소가 바뀝니다.
- `-=`, `++` 같은 연산자도 `int` 변수에 쓰듯이 원소에 쓸 수 있습니다.

`[]`는 이미 있는 원소에만 씁니다. 원소가 4개인 벡터에 `hps[4] = 10;`이라고 써도 다섯 번째 원소가 생기지 않습니다. 원소를 늘리는 것은 `push_back`의 일입니다.

**`front`와 `back`**

첫 원소와 마지막 원소는 자주 쓰여서 전용 함수가 있습니다. **`front()`**는 첫 원소, **`back()`**은 마지막 원소입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};

    cout << "첫 공격: " << damages.front() << endl;
    cout << "마지막 공격: " << damages.back() << endl;
    cout << "인덱스로 읽은 마지막: " << damages[damages.size() - 1] << endl;

    damages.push_back(30);
    cout << "30을 넣은 뒤 마지막: " << damages.back() << endl;

    damages.front() = 99;
    damages.back() += 5;
    cout << "바꾼 뒤: ";
    for (int d : damages)
    {
        cout << d << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
첫 공격: 15
마지막 공격: 8
인덱스로 읽은 마지막: 8
30을 넣은 뒤 마지막: 30
바꾼 뒤: 99 22 8 35
```

- `damages.back()`은 `damages[damages.size() - 1]`과 같은 원소입니다. 훨씬 짧고, 1을 빼는 것을 잊을 일이 없습니다.
- `push_back`으로 원소가 늘면 `back()`이 가리키는 원소도 새 마지막 원소로 바뀝니다.
- `front()`와 `back()`은 대입의 왼쪽에도 쓸 수 있습니다. `damages.front() = 99;`는 `damages[0] = 99;`와 같습니다.

| 식 | 뜻 | 같은 식 |
|---|---|---|
| `v[i]` | 인덱스 `i`의 원소 | |
| `v.front()` | 첫 원소 | `v[0]` |
| `v.back()` | 마지막 원소 | `v[v.size() - 1]` |

`front()`와 `back()`은 원소가 하나 이상 있을 때만 씁니다. 빈 벡터에는 첫 원소도 마지막 원소도 없습니다.

**인덱스 `for`로 돌기**

번호를 붙여 출력하거나 원소를 바꾸려면 인덱스가 필요합니다. 반복 조건의 길이 자리에 `size()`를 씁니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8, 30};

    for (int i = 0; i < damages.size(); i++)
    {
        cout << i + 1 << "번째 공격: " << damages[i] << endl;
    }

    for (int i = 0; i < damages.size(); i++)
    {
        damages[i] *= 2;
    }

    cout << "두 배로 만든 뒤: ";
    for (int d : damages)
    {
        cout << d << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
1번째 공격: 15
2번째 공격: 22
3번째 공격: 8
4번째 공격: 30
두 배로 만든 뒤: 30 44 16 60
```

- `i < damages.size()`는 C 배열의 `i < length`와 같은 역할입니다. 원소가 늘거나 줄어도 조건을 고칠 필요가 없습니다.
- 범위 기반 for는 원소의 복사본을 주기 때문에 원소를 바꿀 수 없습니다. 원소를 바꾸는 반복은 인덱스 `for`로 씁니다.

이 반복문은 잘 동작하지만 `int`인 `i`와 `size()`의 결과를 비교하는 데에는 함정이 하나 숨어 있습니다. 06-8에서 그 함정과 더 안전한 모양을 다룹니다.

### 06-7 범위를 벗어난 접근

벡터의 유효한 인덱스는 0부터 `size() - 1`까지입니다. 원소가 3개인 벡터에서 `v[10]`을 읽으면 어떻게 되는지 확인합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};

    cout << "damages[2]: " << damages[2] << endl;
    cout << "damages[10]: " << damages[10] << endl;
    return 0;
}
```

결과는 프로젝트의 구성에 따라 다릅니다.

**Debug 구성**

Visual Studio의 기본 구성인 Debug로 빌드해 실행하면 `damages[2]: 8`까지 출력한 뒤 프로그램이 멈추고 오류 창이 뜹니다. 창 안에는 다음 문장이 있습니다.

```text
vector subscript out of range
```

![vector subscript out of range가 적힌 Debug Assertion Failed! 창과 콘솔 창](./img/06-range-01-subscript.png)

subscript는 인덱스, out of range는 범위 밖이라는 뜻입니다. "벡터의 인덱스가 범위를 벗어났다"는 말입니다. Debug 구성에서는 표준 라이브러리가 `[]`를 쓸 때마다 인덱스를 검사해서 이렇게 알려 줍니다. 창에서 「중단」을 누르면 프로그램이 끝납니다.

**Release 구성**

Release 구성에는 이 검사가 없습니다. C 배열의 `scores[5]`와 똑같이 벡터 뒤쪽의 엉뚱한 메모리를 읽습니다.

**실행 결과(한 예)**

```text
damages[2]: 8
damages[10]: 4259935
```

쓰레기값이 나오거나, 읽을 수 없는 메모리를 건드려 프로그램이 그냥 꺼집니다. 어느 쪽이 될지는 정해져 있지 않습니다. Debug 구성의 검사는 개발 중에 실수를 찾도록 도와주는 장치일 뿐이고, `[]`는 원래 범위를 검사하지 않는 연산입니다.

**`at()`**

**`at(인덱스)`**는 `[]`와 같은 원소를 돌려주되, 구성과 상관없이 언제나 인덱스가 범위 안인지 먼저 검사합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};

    cout << "damages.at(0): " << damages.at(0) << endl;
    cout << "damages.at(2): " << damages.at(2) << endl;

    damages.at(1) = 50;
    cout << "damages.at(1): " << damages.at(1) << endl;
    return 0;
}
```

**실행 결과**

```text
damages.at(0): 15
damages.at(2): 8
damages.at(1): 50
```

범위 안의 인덱스라면 `at`은 `[]`와 똑같이 읽고 쓸 수 있습니다. 범위 밖의 인덱스를 주면 달라집니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};

    cout << "읽기 전" << endl;
    cout << damages.at(10) << endl;
    cout << "읽은 뒤" << endl;
    return 0;
}
```
**실행 결과**

```text
읽기 전
```

![콘솔 창에 읽기 전만 출력되고 abort() has been called 창이 뜬 화면](./img/06-range-02-at-abort.png)

`읽기 전`만 출력되고 프로그램이 그 자리에서 끝납니다. `읽은 뒤`는 출력되지 않습니다. Debug 구성에서는 `abort() has been called`라는 문장이 든 오류 창이 함께 뜹니다. 쓰레기값을 읽은 채로 계속 실행되는 일은 어떤 구성에서도 일어나지 않습니다.

`at`은 범위 밖의 인덱스를 받으면 값을 돌려주는 대신 "오류가 났다"는 신호를 보내고, 그 신호를 받아 처리하는 코드가 없으면 프로그램이 끝납니다. 이렇게 오류를 알리는 방식을 예외라고 합니다. 예외는 Chapter 20에서 다룹니다.

| 비교 | `v[i]` | `v.at(i)` |
|---|---|---|
| 범위 검사 | 하지 않음 | 항상 함 |
| 범위 밖 인덱스, Debug 구성 | 오류 창이 뜨고 멈춤 | 프로그램이 끝남 |
| 범위 밖 인덱스, Release 구성 | 쓰레기값 또는 비정상 종료 | 프로그램이 끝남 |
| 속도 | 검사가 없어 빠름 | 검사만큼 느림 |

**어느 것을 쓸까**

- 인덱스가 범위 안이라는 것이 코드에서 분명하면 `[]`를 씁니다. `for (int i = 0; i < v.size(); i++)` 안의 `v[i]`가 그런 경우입니다.
- 인덱스가 입력이나 계산에서 나와서 범위 안인지 확신할 수 없으면 `at()`을 씁니다. 잘못된 인덱스가 조용히 쓰레기값을 만드는 대신 바로 그 줄에서 멈추므로 원인을 찾기 쉽습니다.
- 프로그램이 멈추지 않고 "잘못된 번호입니다"라고 안내하게 하려면, 접근하기 전에 `if`로 인덱스를 검사합니다. 이 검사는 06-8에서 만듭니다.

`std::array`에도 `at()`, `front()`, `back()`이 있고 쓰는 법이 같습니다.

### 06-8 `size_t`와 경고 C4267, C4018

`size()`가 돌려주는 값의 타입은 `int`가 아니라 **`size_t`**입니다. `size_t`는 크기와 개수를 나타내는 데 쓰는 **부호 없는 정수** 타입이고, x64 프로그램에서는 8바이트입니다. C에서 `sizeof`의 결과와 `strlen`의 반환값이 이 타입이었습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};
    size_t count = damages.size();

    cout << "원소 수: " << count << endl;
    cout << "sizeof(size_t): " << sizeof(size_t) << endl;
    cout << "sizeof(int): " << sizeof(int) << endl;
    return 0;
}
```

**실행 결과**

```text
원소 수: 3
sizeof(size_t): 8
sizeof(int): 4
```

개수는 음수가 될 수 없으므로 부호 없는 타입을 쓰고, 아주 큰 메모리도 셀 수 있도록 8바이트를 씁니다. 이 타입을 4바이트 부호 있는 정수인 `int`와 섞어 쓸 때 세 가지 일이 생깁니다.

**경고 C4267: `size()`를 `int`에 담을 때**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};
    int count = damages.size();

    cout << "원소 수: " << count << endl;
    return 0;
}
```

**빌드 결과**

```text
CppStudy.cpp(8): warning C4267: '초기화 중': 'size_t'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

![오류 목록 창에 경고 C4267이 표시된 화면](./img/06-size-01-c4267.png)

**실행 결과**

```text
원소 수: 3
```

실행은 되지만 빌드할 때 경고가 나옵니다. 8바이트 값을 4바이트 변수에 넣으므로 값이 `int`의 범위를 넘으면 잘린다는 뜻입니다. 원소가 20억 개를 넘는 벡터는 만들 일이 없으니 실제로 잘리지는 않지만, 경고를 그대로 두면 정말 중요한 경고가 그 사이에 묻힙니다. 고치는 방법은 두 가지입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};
    size_t count = damages.size();
    int countAsInt = static_cast<int>(damages.size());

    cout << "size_t로 받기: " << count << endl;
    cout << "int로 바꿔 받기: " << countAsInt << endl;
    return 0;
}
```

**실행 결과**

```text
size_t로 받기: 3
int로 바꿔 받기: 3
```

- 받는 변수를 `size_t`로 선언하면 타입이 같아서 경고가 없습니다.
- `int`로 써야 하면 `static_cast<int>(damages.size())`로 "알고 바꾼다"는 것을 적습니다. 경고가 사라집니다.

**경고 C4018: 부호 있는 값과 부호 없는 값의 비교**

부호 있는 정수와 부호 없는 정수를 비교하면 컴파일러는 부호 있는 쪽을 부호 없는 타입으로 바꾼 다음 비교합니다. 음수는 부호 없는 타입으로 바뀌면 아주 큰 양수가 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = -10;
    unsigned int shield = 5;

    if (hp < shield)
    {
        cout << "hp가 shield보다 작다" << endl;
    }
    else
    {
        cout << "hp가 shield보다 작지 않다" << endl;
    }
    return 0;
}
```

**빌드 결과**

```text
CppStudy.cpp(9): warning C4018: '<': signed 또는 unsigned가 일치하지 않습니다.
```

![오류 목록 창에 경고 C4018이 표시된 화면](./img/06-size-02-c4018.png)

**실행 결과**

```text
hp가 shield보다 작지 않다
```

-10은 5보다 작은데 결과는 반대로 나왔습니다. `hp`의 -10이 `unsigned int`로 바뀌면서 4294967286이 되었기 때문입니다. 컴파일러는 이런 비교를 발견하면 경고 C4018로 알려 줍니다.

같은 일이 `size()`와의 비교에서도 일어납니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};
    int index = -1;

    if (index < damages.size())
    {
        cout << "범위 안" << endl;
    }
    else
    {
        cout << "범위 밖" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
범위 밖
```

이번에는 결과가 우연히 바라던 대로 나왔습니다. -1이 `size_t`로 바뀌어 아주 큰 수가 되었고, 그 수가 3보다 작지 않아서 `범위 밖`이 된 것입니다. -1을 음수로 알아보고 걸러 낸 것이 아닙니다. 조건을 `index > damages.size()`로 바꾸면 -1이 3보다 "크다"는 결과가 나옵니다.

x64 플랫폼에서 이 프로그램을 빌드하면 경고가 나오지 않습니다. `int`와 8바이트 `size_t`의 비교에는 C4018이 붙지 않기 때문입니다. 플랫폼을 x86으로 바꾸면 `size_t`가 4바이트가 되어, `index < damages.size()` 줄과 06-6의 `i < damages.size()` 줄에 똑같은 C4018 경고가 나옵니다. 경고가 없다고 해서 비교가 안전한 것은 아닙니다.

| 경고 | 나오는 코드 | 뜻 |
|---|---|---|
| C4267 | `int n = v.size();` | 8바이트 `size_t`를 4바이트 `int`에 넣어 값이 잘릴 수 있음 |
| C4018 | `int`와 `unsigned int`의 비교, x86에서 `i < v.size()` | 부호 있는 값이 부호 없는 값으로 바뀌어 비교됨 |

**고치는 방법 1: 인덱스를 `size_t`로**

인덱스를 `size_t`로 선언하면 양쪽이 같은 타입이 되어 어느 플랫폼에서도 경고가 없습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8, 30};

    for (size_t i = 0; i < damages.size(); i++)
    {
        cout << i << ": " << damages[i] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
0: 15
1: 22
2: 8
3: 30
```

0부터 올라가며 벡터 전체를 도는 반복문은 이 모양으로 씁니다.

**고치는 방법 2: `size()`를 `int`로 바꾸기**

인덱스가 음수일 수 있거나 `int` 변수와 계산해야 하면 `size()` 쪽을 `static_cast<int>`로 바꿉니다. 입력받은 번호가 범위 안인지 검사하는 프로그램에 `1`, `-1`, `7`을 차례로 입력한 경우입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};
    int count = static_cast<int>(damages.size());

    for (int turn = 0; turn < 3; turn++)
    {
        int index = 0;

        cout << "몇 번 기록을 볼까요? ";
        cin >> index;

        if (index >= 0 && index < count)
        {
            cout << index << "번 기록: " << damages[index] << endl;
        }
        else
        {
            cout << "0부터 " << count - 1 << "까지만 입력할 수 있습니다." << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
몇 번 기록을 볼까요? 1
1번 기록: 22
몇 번 기록을 볼까요? -1
0부터 2까지만 입력할 수 있습니다.
몇 번 기록을 볼까요? 7
0부터 2까지만 입력할 수 있습니다.
```

- `count`가 `int`이므로 `index >= 0 && index < count`는 `int`끼리의 비교입니다. -1은 -1로 비교됩니다.
- 검사를 통과한 뒤에는 인덱스가 범위 안이라는 것이 분명하므로 `[]`를 씁니다.
- 06-7에서 말한 "멈추지 않고 안내하는" 범위 검사가 이 `if`입니다.

**함정: 빈 벡터의 `size() - 1`**

부호 없는 타입에는 음수가 없습니다. 0에서 1을 빼면 -1이 아니라 그 타입의 가장 큰 값이 됩니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> empty;
    vector<int> damages = {15, 22, 8};

    cout << "damages.size() - 1: " << damages.size() - 1 << endl;
    cout << "empty.size() - 1: " << empty.size() - 1 << endl;
    cout << "int로 바꾼 뒤 빼기: " << static_cast<int>(empty.size()) - 1 << endl;
    return 0;
}
```

**실행 결과**

```text
damages.size() - 1: 2
empty.size() - 1: 18446744073709551615
int로 바꾼 뒤 빼기: -1
```

18446744073709551615는 8바이트 부호 없는 정수의 최댓값입니다. C에서 배운 오버플로와 같은 원리로, 0에서 1을 빼자 한 바퀴 돌아 가장 큰 값이 되었습니다. 그래서 다음 코드는 벡터가 비어 있을 때 위험합니다.

```cpp
for (size_t i = 0; i <= v.size() - 1; i++)
{
    cout << v[i] << endl;
}
```

`v`가 비어 있으면 조건이 `i <= 18446744073709551615`가 되어 반복이 끝나지 않고, 첫 바퀴부터 없는 원소 `v[0]`을 읽습니다. 반복 조건은 `i <= v.size() - 1`이 아니라 `i < v.size()`로 씁니다. `size()`에서 무언가를 빼야 한다면 먼저 `int`로 바꿉니다.

뒤에서 앞으로 도는 반복문이 그런 경우입니다. `size_t i`로 `i >= 0`을 검사하면 `i`가 음수가 될 수 없어서 조건이 언제나 참입니다. 거꾸로 돌 때는 `int` 인덱스를 씁니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8, 30};

    for (int i = static_cast<int>(damages.size()) - 1; i >= 0; i--)
    {
        cout << damages[i] << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
30 8 22 15
```

| 상황 | 쓰는 모양 |
|---|---|
| 앞에서 뒤로 전체 돌기 | `for (size_t i = 0; i < v.size(); i++)` |
| 뒤에서 앞으로 돌기 | `for (int i = static_cast<int>(v.size()) - 1; i >= 0; i--)` |
| 개수를 `int` 변수에 담기 | `int count = static_cast<int>(v.size());` |
| 입력받은 `int` 인덱스 검사 | `index >= 0 && index < static_cast<int>(v.size())` |

### 06-9 범위 기반 for로 `vector` 돌기

Chapter 05에서 C 배열에 쓰던 범위 기반 for는 `vector`와 `std::array`에도 그대로 씁니다. 인덱스도 `size()`도 적지 않으므로 06-8의 타입 문제가 생길 자리가 없습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8, 30};
    vector<double> rates = {0.5, 1.5, 2.0};

    for (int d : damages)
    {
        cout << d << ' ';
    }
    cout << endl;

    for (auto r : rates)
    {
        cout << r << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
15 22 8 30
0.5 1.5 2
```

- `for (int d : damages)`는 "`damages`의 원소를 처음부터 끝까지 하나씩 `d`에 담아 반복한다"는 뜻입니다.
- `auto`를 쓰면 원소의 타입을 컴파일러가 정합니다. `rates`의 원소가 `double`이므로 `r`도 `double`입니다.
- 벡터가 비어 있으면 몸통은 한 번도 실행되지 않습니다.

C에서 배열로 만들던 합계, 최댓값, 개수 세기를 벡터와 범위 기반 for로 다시 씁니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8, 30, 12};

    int total = 0;
    for (int d : damages)
    {
        total += d;
    }

    int best = damages[0];
    for (int d : damages)
    {
        if (d > best)
        {
            best = d;
        }
    }

    int strongCount = 0;
    for (int d : damages)
    {
        if (d >= 15)
        {
            strongCount++;
        }
    }

    cout << "총 피해: " << total << endl;
    cout << "평균 피해: " << static_cast<double>(total) / damages.size() << endl;
    cout << "최대 피해: " << best << endl;
    cout << "15 이상인 공격: " << strongCount << "번" << endl;
    return 0;
}
```

**실행 결과**

```text
총 피해: 87
평균 피해: 17.4
최대 피해: 30
15 이상인 공격: 3번
```

| 패턴 | 시작값 | 반복 안에서 하는 일 |
|---|---|---|
| 합계 | `total = 0` | `total += d;` |
| 최댓값 | `best = 첫 원소` | `d`가 더 크면 `best = d;` |
| 개수 세기 | `count = 0` | 조건에 맞으면 `count++;` |

최댓값의 시작값으로 `damages[0]`을 쓰므로 이 코드는 벡터에 원소가 하나 이상 있을 때만 맞습니다. 입력으로 채운 벡터라면 비어 있는지 먼저 확인합니다. 확인하는 함수 `empty()`는 06-11에서 다룹니다.

**복사본을 준다**

범위 기반 for의 변수는 원소의 복사본입니다. 변수를 바꿔도 벡터는 그대로입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> hps = {120, 90, 30};

    for (int hp : hps)
    {
        hp -= 10;
    }
    cout << "범위 기반 for로 뺀 뒤: ";
    for (int hp : hps)
    {
        cout << hp << ' ';
    }
    cout << endl;

    for (size_t i = 0; i < hps.size(); i++)
    {
        hps[i] -= 10;
    }
    cout << "인덱스 for로 뺀 뒤: ";
    for (int hp : hps)
    {
        cout << hp << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
범위 기반 for로 뺀 뒤: 120 90 30
인덱스 for로 뺀 뒤: 110 80 20
```

- 첫 반복문의 `hp -= 10;`은 복사본에서 10을 뺐을 뿐이라 벡터의 원소는 그대로입니다.
- 원소를 바꾸려면 인덱스 `for`에서 `hps[i]`로 직접 접근합니다.

범위 기반 for로 원소를 직접 바꾸는 `for (int& hp : hps)`는 Chapter 08에서 다룹니다.

| 하려는 일 | 쓰는 반복문 |
|---|---|
| 모든 원소를 읽기만 함 | 범위 기반 for |
| 번호가 필요함 | 인덱스 `for` |
| 원소를 바꿈 | 인덱스 `for` |
| 일부만 돌거나 거꾸로 돎 | 인덱스 `for` |

### 06-10 여러 가지 초기화

벡터를 만드는 방법은 빈 벡터와 `= {값들}` 말고도 더 있습니다. 소괄호와 중괄호의 뜻이 다르므로 주의해서 봅니다.

| 선언 | 결과 |
|---|---|
| `vector<int> a(5);` | 원소 5개, 모두 0 |
| `vector<int> b(5, 1);` | 원소 5개, 모두 1 |
| `vector<int> c{5, 1};` | 원소 2개, 5와 1 |

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> a(5);
    vector<int> b(5, 1);
    vector<int> c{5, 1};

    cout << "a(5)    원소 " << a.size() << "개: ";
    for (int x : a)
    {
        cout << x << ' ';
    }
    cout << endl;

    cout << "b(5, 1) 원소 " << b.size() << "개: ";
    for (int x : b)
    {
        cout << x << ' ';
    }
    cout << endl;

    cout << "c{5, 1} 원소 " << c.size() << "개: ";
    for (int x : c)
    {
        cout << x << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
a(5)    원소 5개: 0 0 0 0 0
b(5, 1) 원소 5개: 1 1 1 1 1
c{5, 1} 원소 2개: 5 1
```

- **소괄호 `(개수)`**: 그 개수만큼 원소를 만들고 0으로 채웁니다. C 배열이나 `std::array`와 달리 쓰레기값이 아니라 항상 0입니다.
- **소괄호 `(개수, 값)`**: 그 개수만큼 원소를 만들고 모두 주어진 값으로 채웁니다.
- **중괄호 `{값, 값}`**: 적은 값들이 그대로 원소가 됩니다. `vector<int> c = {5, 1};`과 같습니다.

`(5, 1)`과 `{5, 1}`은 괄호 모양만 다른데 결과는 전혀 다릅니다. 소괄호는 "몇 개를, 무슨 값으로", 중괄호는 "이 값들을"이라고 읽습니다.

소괄호 초기화는 크기를 먼저 정해 두고 인덱스로 채울 때 씁니다. 개수는 변수여도 됩니다. `4`를 입력한 경우입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int monsterCount = 0;

    cout << "몬스터 수: ";
    cin >> monsterCount;

    vector<int> hps(monsterCount, 30);

    hps[0] = 45;
    for (size_t i = 0; i < hps.size(); i++)
    {
        cout << i << "번 몬스터 HP: " << hps[i] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
몬스터 수: 4
0번 몬스터 HP: 45
1번 몬스터 HP: 30
2번 몬스터 HP: 30
3번 몬스터 HP: 30
```

`hps(monsterCount, 30)`으로 원소가 이미 4개 만들어졌으므로 `hps[0] = 45;`처럼 인덱스로 바로 쓸 수 있습니다. 빈 벡터에서 시작했다면 `push_back`을 먼저 해야 합니다.

| 시작 모양 | 선언 | 그다음 채우는 방법 |
|---|---|---|
| 비어 있음 | `vector<int> v;` | `push_back` |
| 값이 정해져 있음 | `vector<int> v = {1, 2, 3};` | 필요 없음 |
| 개수만 정해져 있음 | `vector<int> v(n);` | `v[i] = 값;` |
| 개수와 같은 값 | `vector<int> v(n, 값);` | 필요한 원소만 `v[i] = 값;` |

### 06-11 `pop_back`, `empty`, `clear`

**`pop_back()`**은 마지막 원소 하나를 없앱니다. `push_back`의 반대입니다. 없앤 값을 돌려주지는 않으므로, 값이 필요하면 `back()`으로 먼저 읽습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8};

    cout << "마지막 원소: " << damages.back() << ", 원소 수: " << damages.size() << endl;

    damages.pop_back();
    cout << "마지막 원소: " << damages.back() << ", 원소 수: " << damages.size() << endl;

    damages.pop_back();
    cout << "마지막 원소: " << damages.back() << ", 원소 수: " << damages.size() << endl;
    return 0;
}
```

**실행 결과**

```text
마지막 원소: 8, 원소 수: 3
마지막 원소: 22, 원소 수: 2
마지막 원소: 15, 원소 수: 1
```

```text
처음           ┌─────┬─────┬─────┐
               │ 15  │ 22  │  8  │     size() = 3
               └─────┴─────┴─────┘
pop_back()     ┌─────┬─────┐
               │ 15  │ 22  │           size() = 2
               └─────┴─────┘
pop_back()     ┌─────┐
               │ 15  │                 size() = 1
               └─────┘
```

**`empty()`**

**`empty()`**는 벡터에 원소가 하나도 없으면 `true`, 하나라도 있으면 `false`를 돌려줍니다. `size() == 0`과 같은 뜻입니다.

빈 벡터에 `pop_back()`을 부르면 안 됩니다. 없앨 원소가 없기 때문입니다. Debug 구성에서는 `pop_back() called on empty vector`라는 문장이 든 오류 창이 뜨고, Release 구성에서는 어떤 일이 일어날지 정해져 있지 않습니다. `back()`과 `front()`도 마찬가지입니다. 그래서 이 함수들을 부르기 전에는 `empty()`로 먼저 확인합니다.

이동 기록을 쌓아 두었다가 최근 것부터 하나씩 되돌리는 예입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<char> moves;

    moves.push_back('W');
    moves.push_back('W');
    moves.push_back('D');
    cout << "기록한 이동: " << moves.size() << "번" << endl;
    cout << boolalpha << "비어 있는가: " << moves.empty() << endl;

    while (!moves.empty())
    {
        cout << moves.back() << " 이동을 되돌립니다." << endl;
        moves.pop_back();
    }

    cout << "비어 있는가: " << moves.empty() << endl;

    if (moves.empty())
    {
        cout << "되돌릴 이동이 없습니다." << endl;
    }
    else
    {
        moves.pop_back();
    }
    return 0;
}
```

**실행 결과**

```text
기록한 이동: 3번
비어 있는가: false
D 이동을 되돌립니다.
W 이동을 되돌립니다.
W 이동을 되돌립니다.
비어 있는가: true
되돌릴 이동이 없습니다.
```

- `while (!moves.empty())`는 "비어 있지 않은 동안"입니다. 마지막 원소를 읽고 없애는 일을 원소가 남지 않을 때까지 반복합니다.
- 나중에 넣은 `D`가 먼저 나옵니다. `push_back`으로 넣고 `back()`과 `pop_back()`으로 꺼내면 마지막에 넣은 것이 먼저 나오는 구조가 되고, 되돌리기 기능은 이 구조로 만듭니다.
- 마지막 `if`처럼 `pop_back()` 앞에 `empty()` 검사를 두면 빈 벡터에서 꺼내는 실수를 막을 수 있습니다.

**`clear()`**

**`clear()`**는 모든 원소를 한 번에 없앱니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {15, 22, 8, 30};

    cout << "clear 전 원소 수: " << damages.size() << endl;

    damages.clear();
    cout << "clear 후 원소 수: " << damages.size() << endl;
    cout << boolalpha << "비어 있는가: " << damages.empty() << endl;

    damages.push_back(7);
    cout << "다시 넣은 뒤: " << damages.size() << "개, 첫 원소 " << damages.front() << endl;
    return 0;
}
```

**실행 결과**

```text
clear 전 원소 수: 4
clear 후 원소 수: 0
비어 있는가: true
다시 넣은 뒤: 1개, 첫 원소 7
```

`clear()`한 벡터는 빈 벡터로 돌아간 것일 뿐이므로 다시 `push_back`으로 채워 쓸 수 있습니다. 전투가 끝날 때마다 피해 기록을 비우는 식으로 씁니다.

| 함수 | 하는 일 | 주의 |
|---|---|---|
| `pop_back()` | 마지막 원소 하나를 없앰 | 빈 벡터에 부르면 안 됨 |
| `empty()` | 비어 있으면 `true` | |
| `clear()` | 모든 원소를 없앰 | 빈 벡터에 불러도 됨 |

### 06-12 `insert`와 `erase`

`push_back`과 `pop_back`은 맨 뒤에서만 일합니다. 중간에 넣거나 중간에서 빼려면 **`insert`**와 **`erase`**를 씁니다. 두 함수는 인덱스 숫자가 아니라 "위치"를 받습니다.

- **`v.begin()`**: 첫 원소의 위치입니다.
- **`v.begin() + i`**: 인덱스 `i`인 원소의 위치입니다.
- **`v.end()`**: 마지막 원소의 바로 다음 위치입니다. 원소가 있는 자리가 아닙니다.

```text
 인덱스      [0]   [1]   [2]
           ┌─────┬─────┬─────┐
           │ 10  │ 20  │ 30  │
           └─────┴─────┴─────┘
            ▲     ▲     ▲     ▲
     begin()│     │     │     │end()
        begin() + 1     begin() + 2
```

`begin()`과 `end()`가 돌려주는 위치 값을 반복자라고 합니다. 반복자는 Chapter 18에서 다룹니다. 지금은 "`begin() + i`는 인덱스 `i`의 자리"라는 것만 알면 됩니다.

**`insert`**

`v.insert(위치, 값)`은 그 위치에 값을 끼워 넣습니다. 그 위치와 그 뒤에 있던 원소는 모두 한 칸씩 뒤로 밀립니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {10, 20, 30};

    v.insert(v.begin() + 1, 99);
    cout << "begin() + 1에 99: ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;

    v.insert(v.begin(), 5);
    cout << "begin()에 5: ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;

    v.insert(v.end(), 77);
    cout << "end()에 77: ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;
    cout << "원소 수: " << v.size() << endl;
    return 0;
}
```

**실행 결과**

```text
begin() + 1에 99: 10 99 20 30
begin()에 5: 5 10 99 20 30
end()에 77: 5 10 99 20 30 77
원소 수: 6
```

```text
v.insert(v.begin() + 1, 99);

 넣기 전     [0]   [1]   [2]
           ┌─────┬─────┬─────┐
           │ 10  │ 20  │ 30  │
           └─────┴─────┴─────┘
                    │     │
                    └──┐  └──┐       20과 30이 한 칸씩 뒤로
                       ▼     ▼
 넣은 뒤     [0]   [1]   [2]   [3]
           ┌─────┬─────┬─────┬─────┐
           │ 10  │ 99  │ 20  │ 30  │
           └─────┴─────┴─────┴─────┘
```

- `v.insert(v.begin() + 1, 99);` 뒤에 99가 인덱스 1에 들어가고, 원래 인덱스 1과 2에 있던 20과 30은 인덱스 2와 3이 됩니다.
- `v.insert(v.begin(), 5);`는 맨 앞에 넣습니다. 모든 원소가 한 칸씩 밀립니다.
- `v.insert(v.end(), 77);`은 마지막 원소 다음 자리에 넣으므로 `v.push_back(77);`과 결과가 같습니다.

**`erase`**

`v.erase(위치)`는 그 위치의 원소를 없앱니다. 뒤에 있던 원소는 모두 한 칸씩 앞으로 당겨집니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {10, 20, 30, 40, 50};

    v.erase(v.begin() + 2);
    cout << "begin() + 2를 지움: ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;

    v.erase(v.begin());
    cout << "begin()을 지움: ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;

    v.erase(v.end() - 1);
    cout << "end() - 1을 지움: ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;
    cout << "원소 수: " << v.size() << endl;
    return 0;
}
```

**실행 결과**

```text
begin() + 2를 지움: 10 20 40 50
begin()을 지움: 20 40 50
end() - 1을 지움: 20 40
원소 수: 2
```

```text
v.erase(v.begin() + 2);

 지우기 전   [0]   [1]   [2]   [3]   [4]
           ┌─────┬─────┬─────┬─────┬─────┐
           │ 10  │ 20  │ 30  │ 40  │ 50  │
           └─────┴─────┴─────┴─────┴─────┘
                             │     │
                          ┌──┘  ┌──┘      40과 50이 한 칸씩 앞으로
                          ▼     ▼
 지운 뒤     [0]   [1]   [2]   [3]
           ┌─────┬─────┬─────┬─────┐
           │ 10  │ 20  │ 40  │ 50  │
           └─────┴─────┴─────┴─────┘
```

- 30을 지우자 40이 인덱스 2로, 50이 인덱스 3으로 당겨졌습니다. 빈칸이 남지 않습니다.
- `v.end()`는 원소가 없는 자리이므로 `v.erase(v.end())`는 쓸 수 없습니다. 마지막 원소의 위치는 `v.end() - 1`이고, `v.erase(v.end() - 1);`은 `v.pop_back();`과 결과가 같습니다.
- `insert`와 `erase`에 주는 위치도 범위 안이어야 합니다. 원소가 3개인 벡터에 `v.erase(v.begin() + 5);`를 쓰면 `v[5]`와 같은 잘못입니다.

원소를 옮기는 일은 벡터가 대신 하지만, 뒤에 있는 원소 수만큼 시간이 듭니다. 맨 뒤에서 넣고 빼는 `push_back`과 `pop_back`은 옮길 원소가 없어서 가장 빠릅니다.

| 함수 | 하는 일 | 다른 원소 |
|---|---|---|
| `v.push_back(값)` | 맨 뒤에 넣음 | 그대로 |
| `v.pop_back()` | 맨 뒤를 없앰 | 그대로 |
| `v.insert(v.begin() + i, 값)` | 인덱스 `i`에 넣음 | `i`부터 뒤로 한 칸씩 밀림 |
| `v.erase(v.begin() + i)` | 인덱스 `i`를 없앰 | `i + 1`부터 앞으로 한 칸씩 당겨짐 |

**조건에 맞는 원소를 모두 지우기**

HP가 0인 몬스터를 모두 지우는 반복문을 만듭니다. 처음 떠오르는 모양은 다음과 같습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> hps = {30, 0, 0, 45, 0};

    for (size_t i = 0; i < hps.size(); i++)
    {
        if (hps[i] == 0)
        {
            hps.erase(hps.begin() + i);
        }
    }

    cout << "남은 HP: ";
    for (int hp : hps)
    {
        cout << hp << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
남은 HP: 30 0 45
```

0이 하나 남았습니다. `i`가 1일 때 `hps[1]`의 0을 지우면 뒤의 원소가 당겨져 두 번째 0이 인덱스 1로 옵니다. 그런데 반복문은 `i++`로 2로 넘어가 버려서, 방금 인덱스 1로 온 0을 검사하지 않습니다.

```text
i = 1에서 지우기 전    30  [0]   0   45   0        hps[1]이 0이므로 지움
i = 1에서 지운 뒤      30  [0]  45    0            뒤의 0이 인덱스 1로 당겨짐
i++ 뒤 i = 2           30   0  [45]   0            인덱스 1의 0은 검사하지 않고 지나감
```

지웠을 때는 같은 인덱스를 한 번 더 검사해야 합니다. `i++`를 `for`의 괄호에서 빼고, 지우지 않았을 때만 `i`를 올립니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> hps = {30, 0, 0, 45, 0};
    size_t i = 0;

    while (i < hps.size())
    {
        if (hps[i] == 0)
        {
            hps.erase(hps.begin() + i);
        }
        else
        {
            i++;
        }
    }

    cout << "남은 HP: ";
    for (int hp : hps)
    {
        cout << hp << ' ';
    }
    cout << endl;
    cout << "남은 몬스터: " << hps.size() << endl;
    return 0;
}
```

**실행 결과**

```text
남은 HP: 30 45
남은 몬스터: 2
```

- 지운 바퀴에는 `i`를 그대로 둡니다. 다음 바퀴에 같은 인덱스로 당겨져 온 원소를 검사합니다.
- 지우지 않은 바퀴에만 `i++`로 다음 원소로 갑니다.
- `hps.size()`는 지울 때마다 줄어들므로, 조건 `i < hps.size()`는 매번 새 길이와 비교합니다.

### 06-13 `vector`끼리 대입과 비교

`vector`도 `std::array`처럼 `=`로 통째로 복사하고 `==`로 통째로 비교합니다. `array`와 달리 길이가 달라도 대입할 수 있습니다. 대입받는 쪽의 길이가 대입하는 쪽에 맞춰 바뀝니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> a = {10, 20, 30};
    vector<int> b;

    b = a;
    cout << "b의 원소 수: " << b.size() << endl;

    b[0] = 99;
    b.push_back(40);

    cout << "a: ";
    for (int x : a)
    {
        cout << x << ' ';
    }
    cout << endl;

    cout << "b: ";
    for (int x : b)
    {
        cout << x << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
b의 원소 수: 3
a: 10 20 30
b: 99 20 30 40
```

- `b = a;`는 `a`의 모든 원소를 `b`에 복사합니다. 비어 있던 `b`의 원소 수가 3이 되었습니다.
- 복사한 뒤의 `a`와 `b`는 서로 다른 벡터입니다. `b[0]`을 바꾸고 `b`에 원소를 더 넣어도 `a`는 그대로입니다.

```text
b = a; 직후

 a  ┌─────┬─────┬─────┐         b  ┌─────┬─────┬─────┐
    │ 10  │ 20  │ 30  │            │ 10  │ 20  │ 30  │     원소를 하나씩 복사한 별개의 벡터
    └─────┴─────┴─────┘            └─────┴─────┴─────┘
```

선언하면서 다른 벡터로 초기화해도 똑같이 복사됩니다. `vector<int> backup = a;`는 `a`의 복사본으로 `backup`을 만듭니다.

**비교**

`a == b`는 원소 수가 같고 같은 자리의 원소가 모두 같을 때만 `true`입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> a = {10, 20, 30};
    vector<int> same = {10, 20, 30};
    vector<int> reordered = {30, 20, 10};
    vector<int> longer = {10, 20, 30, 40};

    cout << boolalpha;
    cout << "a == same: " << (a == same) << endl;
    cout << "a == reordered: " << (a == reordered) << endl;
    cout << "a == longer: " << (a == longer) << endl;
    cout << "a != longer: " << (a != longer) << endl;
    return 0;
}
```

**실행 결과**

```text
a == same: true
a == reordered: false
a == longer: false
a != longer: true
```

- `same`은 `a`와 따로 만든 벡터지만 내용이 같으므로 `true`입니다. 주소가 아니라 원소를 비교합니다.
- 같은 값들이 들어 있어도 순서가 다르면 `false`입니다.
- 원소 수가 다르면 앞부분이 같아도 `false`입니다.

C에서는 배열을 복사하려면 크기를 직접 계산해 `memcpy`에 넘기고, 받는 쪽 배열이 충분히 큰지도 직접 확인해야 했습니다.

```c
int a[3] = {10, 20, 30};
int b[3];

memcpy(b, a, sizeof(a));
```

| 할 일 | C 배열 | `vector` |
|---|---|---|
| 복사 | `memcpy(b, a, sizeof(a));` 또는 `for` | `b = a;` |
| 받는 쪽 크기 | 미리 충분히 잡아야 함 | 자동으로 맞춰짐 |
| 비교 | `for`로 한 칸씩 또는 `memcmp` | `a == b` |
| `a == b`의 뜻 | 시작 주소 비교 | 원소 비교 |

벡터를 복사하면 원소 전체가 복사됩니다. 원소가 10만 개면 10만 개를 옮기므로, 큰 벡터의 `=`는 한 줄이어도 가벼운 연산이 아닙니다.

### 06-14 `size`와 `capacity`

벡터의 원소는 메모리에 나란히 놓입니다. 그런데 `push_back`을 할 때마다 바로 뒤의 메모리가 비어 있다는 보장은 없습니다. 벡터는 이 문제를 풀기 위해 원소 수보다 넉넉한 메모리를 미리 잡아 둡니다.

- `size()`: 지금 들어 있는 원소의 개수입니다.
- **`capacity()`**: 메모리를 다시 잡지 않고 담을 수 있는 원소의 개수입니다. 이 값을 **용량**이라고 합니다.

원소를 10개 넣으면서 두 값을 출력합니다.

```cpp
#include <iostream>
#include <iomanip>
#include <vector>
using namespace std;

int main()
{
    vector<int> v;

    cout << "처음: size " << v.size() << ", capacity " << v.capacity() << endl;

    for (int i = 1; i <= 10; i++)
    {
        v.push_back(i);
        cout << "push_back(" << setw(2) << i << "): size " << setw(2) << v.size()
             << ", capacity " << setw(2) << v.capacity() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
처음: size 0, capacity 0
push_back( 1): size  1, capacity  1
push_back( 2): size  2, capacity  2
push_back( 3): size  3, capacity  3
push_back( 4): size  4, capacity  4
push_back( 5): size  5, capacity  6
push_back( 6): size  6, capacity  6
push_back( 7): size  7, capacity  9
push_back( 8): size  8, capacity  9
push_back( 9): size  9, capacity  9
push_back(10): size 10, capacity 13
```

- `size`는 넣을 때마다 1씩 늘어납니다.
- `capacity`는 1, 2, 3, 4, 6, 9, 13으로 띄엄띄엄 늘어납니다. 5번째를 넣을 때 6으로, 7번째를 넣을 때 9로, 10번째를 넣을 때 13으로 뛰었습니다.
- 6번째, 8번째, 9번째를 넣을 때는 `capacity`가 그대로입니다. 미리 잡아 둔 자리에 값만 넣었기 때문입니다.

용량이 늘어나는 폭은 컴파일러의 표준 라이브러리마다 다릅니다. 위 숫자는 Visual Studio의 결과이며, 꽉 찰 때마다 현재 용량의 절반쯤을 더 잡습니다.

**용량이 꽉 찼을 때 일어나는 일**

`size`와 `capacity`가 같은 상태에서 `push_back`을 부르면 벡터는 다음 순서로 일합니다.

```text
size 4, capacity 4인 벡터에 push_back(5)

① 더 큰 메모리를 새로 잡는다                       capacity 6
   ┌───┬───┬───┬───┐         ┌───┬───┬───┬───┬───┬───┐
   │ 1 │ 2 │ 3 │ 4 │         │   │   │   │   │   │   │
   └───┴───┴───┴───┘         └───┴───┴───┴───┴───┴───┘
     옛 메모리                  새 메모리

② 원소를 모두 새 메모리로 옮긴다
   ┌───┬───┬───┬───┐  ────▶  ┌───┬───┬───┬───┬───┬───┐
   │ 1 │ 2 │ 3 │ 4 │         │ 1 │ 2 │ 3 │ 4 │   │   │
   └───┴───┴───┴───┘         └───┴───┴───┴───┴───┴───┘

③ 새 원소를 넣고 옛 메모리를 돌려준다                size 5, capacity 6
                             ┌───┬───┬───┬───┬───┬───┐
                             │ 1 │ 2 │ 3 │ 4 │ 5 │   │
                             └───┴───┴───┴───┴───┴───┘
```

이 과정을 **재할당**이라고 합니다. 재할당은 원소 수만큼 복사가 일어나는 비싼 일이어서, 벡터는 매번 한 칸씩 늘리지 않고 넉넉히 늘려 재할당 횟수를 줄입니다.

이것은 C에서 `realloc`으로 직접 만들던 동적 배열과 같은 일입니다.

```c
if (count == capacity)
{
    capacity = capacity * 2;
    data = realloc(data, sizeof(int) * capacity);
}
data[count] = value;
count++;
```

C에서는 `data`, `count`, `capacity` 세 변수를 직접 관리하고 마지막에 `free`까지 불러야 했습니다. `vector`는 이 세 가지를 안에 들고 있으면서 `push_back` 한 번에 위 코드를 대신 실행하고, 벡터 변수가 사라질 때 메모리도 알아서 돌려줍니다.

| C의 동적 배열 | `vector` |
|---|---|
| `count` 변수 | `v.size()` |
| `capacity` 변수 | `v.capacity()` |
| `realloc`으로 늘리기 | `push_back`이 자동으로 |
| `free(data);` | 필요 없음 |

`size`와 `capacity`의 관계는 언제나 `size() <= capacity()`입니다. `[]`와 `at`으로 접근할 수 있는 범위는 `capacity`가 아니라 `size`까지입니다. 용량으로 잡아 둔 빈자리는 아직 원소가 아닙니다.

### 06-15 `reserve`와 `resize`

이름이 비슷한 두 함수가 하나는 용량을, 하나는 원소 수를 바꿉니다.

**`reserve`**

**`reserve(개수)`**는 용량을 그 개수 이상으로 미리 잡습니다. 원소 수는 바뀌지 않습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v;

    v.reserve(100);
    cout << "reserve(100) 뒤: size " << v.size() << ", capacity " << v.capacity() << endl;

    for (int i = 1; i <= 100; i++)
    {
        v.push_back(i);
    }
    cout << "100개를 넣은 뒤: size " << v.size() << ", capacity " << v.capacity() << endl;

    v.push_back(101);
    cout << "101번째를 넣은 뒤: size " << v.size() << ", capacity " << v.capacity() << endl;
    return 0;
}
```

**실행 결과**

```text
reserve(100) 뒤: size 0, capacity 100
100개를 넣은 뒤: size 100, capacity 100
101번째를 넣은 뒤: size 101, capacity 150
```

- `reserve(100)` 뒤에도 `size`는 0입니다. 빈 벡터이므로 `v[0]`은 아직 쓸 수 없습니다.
- 100개를 넣는 동안 `capacity`는 100 그대로입니다. 재할당이 한 번도 일어나지 않았습니다.
- 101번째를 넣자 용량이 모자라 재할당이 일어나고 `capacity`가 150으로 늘었습니다. `reserve`는 한도가 아니라 미리 잡아 두는 양입니다.

넣을 개수를 대략 알고 있을 때 `reserve`를 먼저 부르면 재할당과 복사를 피할 수 있습니다. 몬스터를 최대 200마리쯤 만들 스테이지라면 `monsters.reserve(200);`을 한 번 불러 둡니다. 부르지 않아도 결과는 같고 속도만 다릅니다.

**`resize`**

**`resize(개수)`**는 원소 수를 그 개수로 바꿉니다. 늘어나면 새 원소가 0으로 채워지고, 줄어들면 뒤쪽 원소가 사라집니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {10, 20, 30};

    v.resize(5);
    cout << "resize(5): ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;

    v.resize(2);
    cout << "resize(2): ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;

    v.resize(4, 7);
    cout << "resize(4, 7): ";
    for (int x : v)
    {
        cout << x << ' ';
    }
    cout << endl;
    cout << "size " << v.size() << ", capacity " << v.capacity() << endl;
    return 0;
}
```

**실행 결과**

```text
resize(5): 10 20 30 0 0
resize(2): 10 20
resize(4, 7): 10 20 7 7
size 4, capacity 5
```

- `resize(5)`: 원소가 3개에서 5개로 늘고, 새로 생긴 두 원소는 0입니다.
- `resize(2)`: 앞의 2개만 남고 뒤의 30, 0, 0은 사라집니다.
- `resize(4, 7)`: 두 번째 값을 주면 새로 생기는 원소가 그 값으로 채워집니다. 이미 있던 10과 20은 그대로입니다.
- 원소 수를 줄여도 `capacity`는 줄지 않습니다. 잡아 둔 메모리는 그대로 두고 다음에 다시 씁니다.

`resize`로 만든 원소는 실제 원소이므로 인덱스로 바로 읽고 쓸 수 있습니다. 이 점이 `reserve`와 다릅니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> reserved;
    vector<int> resized;

    reserved.reserve(3);
    resized.resize(3);

    cout << "reserve(3): size " << reserved.size() << ", capacity " << reserved.capacity() << endl;
    cout << "resize(3):  size " << resized.size() << ", capacity " << resized.capacity() << endl;

    resized[2] = 50;
    reserved.push_back(50);

    cout << "resized[2]: " << resized[2] << endl;
    cout << "reserved.back(): " << reserved.back() << endl;
    return 0;
}
```

**실행 결과**

```text
reserve(3): size 0, capacity 3
resize(3):  size 3, capacity 3
resized[2]: 50
reserved.back(): 50
```

`resized`는 원소가 3개 있으므로 `resized[2]`에 바로 대입합니다. `reserved`는 자리만 있고 원소가 없으므로 `push_back`으로 넣어야 합니다. `reserved[2] = 50;`이라고 쓰면 06-7의 범위를 벗어난 접근입니다.

`clear()`도 `size`만 0으로 만들고 `capacity`는 그대로 둡니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {1, 2, 3, 4, 5};

    cout << "처음: size " << v.size() << ", capacity " << v.capacity() << endl;
    v.clear();
    cout << "clear 뒤: size " << v.size() << ", capacity " << v.capacity() << endl;
    return 0;
}
```

**실행 결과**

```text
처음: size 5, capacity 5
clear 뒤: size 0, capacity 5
```

| 함수 | `size` | `capacity` | 쓰는 때 |
|---|---|---|---|
| `reserve(n)` | 그대로 | `n` 이상으로 늘어남 | 많이 넣기 전에 재할당을 줄일 때 |
| `resize(n)` | `n`이 됨 | 모자라면 늘어남 | 원소 수를 정해 놓고 인덱스로 쓸 때 |
| `clear()` | 0이 됨 | 그대로 | 내용을 비우고 다시 채울 때 |
| `push_back(값)` | 1 늘어남 | 꽉 찼으면 늘어남 | 하나씩 뒤에 넣을 때 |

### 06-16 구조체를 담는 `vector`

벡터의 꺾쇠 안에는 직접 만든 구조체도 넣을 수 있습니다. 이름, 가격, 개수를 가진 아이템을 구조체로 만들고 가방을 `vector<Item>`으로 만듭니다.

```cpp
#include <iostream>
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
    vector<Item> bag;
    Item sword = {"Sword", 300, 1};

    bag.push_back({"Potion", 50, 3});
    bag.push_back({"Elixir", 200, 1});
    bag.push_back(sword);

    cout << "가방의 아이템 종류: " << bag.size() << endl;
    cout << "첫 아이템: " << bag[0].name << ", 가격 " << bag[0].price << ", 개수 " << bag[0].count << endl;
    cout << "마지막 아이템: " << bag.back().name << endl;

    bag[0].count--;
    cout << "하나 쓴 뒤 " << bag[0].name << " 개수: " << bag[0].count << endl;
    return 0;
}
```

**실행 결과**

```text
가방의 아이템 종류: 3
첫 아이템: Potion, 가격 50, 개수 3
마지막 아이템: Sword
하나 쓴 뒤 Potion 개수: 2
```

- `vector<Item>`은 "`Item`을 담는 벡터"입니다. 원소 하나하나가 `name`, `price`, `count`를 가진 구조체입니다.
- `bag.push_back({"Potion", 50, 3});`의 중괄호는 구조체를 초기화할 때 쓰던 것과 같습니다. 멤버 순서대로 값을 적으면 그 값으로 `Item` 하나가 만들어져 벡터에 들어갑니다.
- `bag.push_back(sword);`처럼 이미 있는 구조체 변수를 넣으면 그 복사본이 들어갑니다.
- `bag[0]`이 `Item` 하나이므로 뒤에 `.`을 붙여 `bag[0].name`, `bag[0].count`로 멤버에 접근합니다. C의 구조체 배열과 같은 모양입니다.
- `bag.back().name`처럼 `back()`과 `front()` 뒤에도 `.`을 붙일 수 있습니다.

```text
vector<Item> bag

            [0]            [1]            [2]
        ┌────────────┬────────────┬────────────┐
 name   │ "Potion"   │ "Elixir"   │ "Sword"    │
 price  │ 50         │ 200        │ 300        │
 count  │ 3          │ 1          │ 1          │
        └────────────┴────────────┴────────────┘
```

**표로 출력하고 총액 구하기**

범위 기반 for의 변수 타입을 `Item`으로 쓰면 원소를 하나씩 받아 멤버를 읽을 수 있습니다.

```cpp
#include <iostream>
#include <iomanip>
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
    vector<Item> bag;

    bag.push_back({"Potion", 50, 3});
    bag.push_back({"Elixir", 200, 1});
    bag.push_back({"Sword", 300, 1});

    int total = 0;

    cout << left << setw(10) << "Name" << right << setw(6) << "Price" << setw(6) << "Count" << endl;
    for (Item item : bag)
    {
        cout << left << setw(10) << item.name << right << setw(6) << item.price << setw(6) << item.count << endl;
        total += item.price * item.count;
    }
    cout << "가방의 총액: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
Name       Price Count
Potion        50     3
Elixir       200     1
Sword        300     1
가방의 총액: 650
```

- `for (Item item : bag)`는 가방의 아이템을 하나씩 `item`에 복사해 줍니다. `for (auto item : bag)`로 써도 같습니다.
- 총액은 합계 패턴 그대로이고, 더하는 값이 `가격 × 개수`일 뿐입니다.
- `item`은 복사본이므로 `item.count--`라고 써도 가방의 아이템은 바뀌지 않습니다. 가방의 아이템을 바꿀 때는 `bag[i].count--`처럼 인덱스로 씁니다.

**이름으로 찾아 바꾸기**

원하는 이름의 아이템을 찾으려면 인덱스 `for`로 하나씩 비교합니다. 찾은 인덱스를 기억해 두면 그 원소를 고치거나 지울 수 있습니다. `Elixir`를 입력한 경우입니다.

```cpp
#include <iostream>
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
    vector<Item> bag;

    bag.push_back({"Potion", 50, 3});
    bag.push_back({"Elixir", 200, 1});
    bag.push_back({"Sword", 300, 1});

    string target;
    int foundIndex = -1;

    cout << "사용할 아이템 이름: ";
    cin >> target;

    for (size_t i = 0; i < bag.size(); i++)
    {
        if (bag[i].name == target)
        {
            foundIndex = static_cast<int>(i);
            break;
        }
    }

    if (foundIndex == -1)
    {
        cout << "가방에 없는 아이템: " << target << endl;
    }
    else
    {
        bag[foundIndex].count--;
        cout << target << " 사용. 남은 개수: " << bag[foundIndex].count << endl;
        if (bag[foundIndex].count == 0)
        {
            bag.erase(bag.begin() + foundIndex);
            cout << "다 쓴 아이템을 가방에서 지웠습니다." << endl;
        }
    }

    cout << "가방: ";
    for (Item item : bag)
    {
        cout << item.name << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
사용할 아이템 이름: Elixir
Elixir 사용. 남은 개수: 0
다 쓴 아이템을 가방에서 지웠습니다.
가방: Potion Sword
```

- `foundIndex`를 -1로 시작해 "아직 못 찾음"을 나타냅니다. 인덱스는 0 이상이므로 -1은 어떤 원소와도 겹치지 않습니다.
- `bag[i].name == target`은 `string`끼리의 비교입니다. 찾으면 인덱스를 기억하고 `break`로 반복을 끝냅니다.
- `i`는 `size_t`이고 `foundIndex`는 -1을 담아야 해서 `int`이므로 `static_cast<int>(i)`로 바꿔 넣습니다.
- 개수가 0이 된 아이템은 `erase`로 지웁니다. 뒤에 있던 `Sword`가 한 칸 앞으로 당겨집니다.

### 06-17 2차원 `vector`

벡터의 원소로 벡터를 넣으면 2차원 배열처럼 쓸 수 있습니다.

```cpp
vector<vector<int>> tileMap(5, vector<int>(8, 0));
```

```text
vector< vector<int> >  tileMap( 5 , vector<int>(8, 0) );
        └────┬────┘             │   └───────┬───────┘
     원소 하나가 int 벡터        │    각 원소의 초깃값: 0이 8개인 벡터
                                └─ 원소 5개
```

06-10의 `(개수, 값)` 초기화를 두 번 쓴 것입니다. 바깥 벡터는 원소가 5개이고, 그 원소 하나하나가 0이 8개 든 `vector<int>`입니다. 결과는 5행 8열의 표이고 모든 칸이 0입니다. C의 `int tileMap[5][8] = {0};`에 해당합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<vector<int>> tileMap(5, vector<int>(8, 0));

    for (size_t x = 0; x < tileMap[0].size(); x++)
    {
        tileMap[0][x] = 1;
        tileMap[4][x] = 1;
    }
    for (size_t y = 0; y < tileMap.size(); y++)
    {
        tileMap[y][0] = 1;
        tileMap[y][7] = 1;
    }
    tileMap[2][3] = 1;
    tileMap[2][4] = 1;

    cout << "행 수: " << tileMap.size() << ", 열 수: " << tileMap[0].size() << endl;

    for (size_t y = 0; y < tileMap.size(); y++)
    {
        for (size_t x = 0; x < tileMap[y].size(); x++)
        {
            if (tileMap[y][x] == 1)
            {
                cout << '#';
            }
            else
            {
                cout << '.';
            }
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
행 수: 5, 열 수: 8
########
#......#
#..##..#
#......#
########
```

- `tileMap[y]`는 `y`번째 행, 곧 `vector<int>` 하나입니다. 거기에 `[x]`를 한 번 더 붙인 `tileMap[y][x]`가 칸 하나입니다. 행이 먼저, 열이 나중인 순서는 C의 2차원 배열과 같습니다.
- `tileMap.size()`는 바깥 벡터의 원소 수이므로 행의 수 5입니다.
- `tileMap[0].size()`는 0번째 행 벡터의 원소 수이므로 열의 수 8입니다.
- 출력은 C에서 맵을 그리던 중첩 반복문 그대로입니다. 바깥 반복이 행, 안쪽 반복이 열을 돕니다.

| 식 | 타입 | 뜻 |
|---|---|---|
| `tileMap` | `vector<vector<int>>` | 맵 전체 |
| `tileMap[y]` | `vector<int>` | `y`번째 행 |
| `tileMap[y][x]` | `int` | `y`행 `x`열의 칸 |
| `tileMap.size()` | `size_t` | 행의 수 |
| `tileMap[y].size()` | `size_t` | `y`번째 행의 칸 수 |

**입력받은 크기로 만들기**

C의 2차원 배열은 행과 열의 수가 상수여야 했습니다. 2차원 벡터는 입력받은 값으로 크기를 정할 수 있습니다. `3 6`을 입력한 경우입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int rows = 0;
    int cols = 0;

    cout << "행과 열의 수: ";
    cin >> rows >> cols;

    vector<vector<char>> board(rows, vector<char>(cols, '.'));

    board[1][2] = 'P';
    board[rows - 1][cols - 1] = 'G';

    for (size_t y = 0; y < board.size(); y++)
    {
        for (size_t x = 0; x < board[y].size(); x++)
        {
            cout << board[y][x];
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
행과 열의 수: 3 6
......
..P...
.....G
```

**행마다 길이가 다른 2차원 벡터**

각 행이 따로따로인 벡터이므로 행마다 길이가 달라도 됩니다. 중괄호를 겹쳐 초기화하거나, 행 벡터를 만들어 `push_back`으로 붙입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<vector<int>> drops = {{50, 50, 200}, {300}, {50, 200}};
    vector<int> bossDrops = {500, 500, 300, 200};

    drops.push_back(bossDrops);
    drops[1].push_back(50);

    for (size_t stage = 0; stage < drops.size(); stage++)
    {
        cout << stage + 1 << "스테이지 보상 " << drops[stage].size() << "개: ";
        for (int price : drops[stage])
        {
            cout << price << ' ';
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1스테이지 보상 3개: 50 50 200
2스테이지 보상 2개: 300 50
3스테이지 보상 2개: 50 200
4스테이지 보상 4개: 500 500 300 200
```

- `{{50, 50, 200}, {300}, {50, 200}}`은 길이가 3, 1, 2인 행 세 개를 만듭니다.
- `drops.push_back(bossDrops);`는 행을 하나 더 붙입니다. 행의 수가 4가 됩니다.
- `drops[1].push_back(50);`은 1번 행에만 원소를 하나 더 넣습니다. 다른 행의 길이는 그대로입니다.
- 행마다 길이가 다르므로 안쪽 반복은 `drops[0].size()`가 아니라 그 행의 길이 `drops[stage].size()`를 쓰거나, 예제처럼 범위 기반 for로 그 행을 돕니다.

```text
drops
 [0]  ┌─────┬─────┬─────┐
      │ 50  │ 50  │ 200 │
      └─────┴─────┴─────┘
 [1]  ┌─────┬─────┐
      │ 300 │ 50  │
      └─────┴─────┘
 [2]  ┌─────┬─────┐
      │ 50  │ 200 │
      └─────┴─────┘
 [3]  ┌─────┬─────┬─────┬─────┐
      │ 500 │ 500 │ 300 │ 200 │
      └─────┴─────┴─────┴─────┘
```

| 비교 | C 2차원 배열 | 2차원 `vector` |
|---|---|---|
| 선언 | `int m[5][8] = {0};` | `vector<vector<int>> m(5, vector<int>(8, 0));` |
| 칸 접근 | `m[y][x]` | `m[y][x]` |
| 행의 수 | `sizeof(m) / sizeof(m[0])` | `m.size()` |
| 열의 수 | `sizeof(m[0]) / sizeof(m[0][0])` | `m[y].size()` |
| 크기 정하는 때 | 컴파일할 때 | 실행 중 |
| 행마다 다른 길이 | 불가 | 가능 |

### 06-18 종합: 인벤토리 관리

`vector<Item>` 하나로 가방을 만들고 메뉴로 관리하는 프로그램입니다. 쓰인 기능은 다음과 같습니다.

| 기능 | 쓰인 곳 |
|---|---|
| 구조체를 담는 `vector`, `push_back` | 아이템 추가 |
| `empty()`, 인덱스 범위 검사, `static_cast<int>` | 아이템 사용 |
| `erase`와 `begin() + i` | 다 쓴 아이템 지우기 |
| 인덱스 `for`와 `size_t` | 번호를 붙인 목록 |
| 범위 기반 for | 총액 |
| 입력 검증 루프와 `bool` 플래그 | 메뉴 |

`3`, `1`과 `Sword 300 1`, `abc`, `2`와 `2`, `3`, `4`, `2`와 `9`, `0`을 차례로 입력한 경우입니다.

```cpp
#include <iostream>
#include <iomanip>
#include <limits>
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
    vector<Item> bag;
    bool isRunning = true;

    bag.push_back({"Potion", 50, 3});
    bag.push_back({"Elixir", 200, 1});

    while (isRunning)
    {
        int menu = 0;

        cout << "\n1. 추가  2. 사용  3. 목록  4. 총액  0. 종료" << endl;
        while (true)
        {
            cout << "선택: ";
            if (cin >> menu && menu >= 0 && menu <= 4)
            {
                break;
            }
            cout << "0부터 4까지의 숫자를 입력하세요." << endl;
            cin.clear();
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
        }

        if (menu == 0)
        {
            isRunning = false;
        }
        else if (menu == 1)
        {
            Item item;

            cout << "이름 가격 개수: ";
            cin >> item.name >> item.price >> item.count;
            bag.push_back(item);
            cout << item.name << " " << item.count << "개를 가방에 넣었습니다." << endl;
        }
        else if (menu == 2)
        {
            if (bag.empty())
            {
                cout << "가방이 비어 있습니다." << endl;
            }
            else
            {
                int number = 0;

                cout << "사용할 아이템 번호: ";
                cin >> number;

                if (number >= 1 && number <= static_cast<int>(bag.size()))
                {
                    int index = number - 1;

                    bag[index].count--;
                    cout << bag[index].name << " 사용. 남은 개수: " << bag[index].count << endl;
                    if (bag[index].count == 0)
                    {
                        cout << "다 쓴 " << bag[index].name << " 항목을 지웁니다." << endl;
                        bag.erase(bag.begin() + index);
                    }
                }
                else
                {
                    cout << "없는 번호입니다." << endl;
                }
            }
        }
        else if (menu == 3)
        {
            if (bag.empty())
            {
                cout << "가방이 비어 있습니다." << endl;
            }
            for (size_t i = 0; i < bag.size(); i++)
            {
                cout << i + 1 << ". " << left << setw(10) << bag[i].name
                     << right << setw(5) << bag[i].price << "G" << setw(4) << bag[i].count << "개" << endl;
            }
        }
        else
        {
            int total = 0;

            for (Item item : bag)
            {
                total += item.price * item.count;
            }
            cout << "아이템 " << bag.size() << "종류, 총액 " << total << "G" << endl;
        }
    }

    cout << "게임을 종료합니다." << endl;
    return 0;
}
```

**실행 결과**

```text

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: 3
1. Potion       50G   3개
2. Elixir      200G   1개

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: 1
이름 가격 개수: Sword 300 1
Sword 1개를 가방에 넣었습니다.

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: abc
0부터 4까지의 숫자를 입력하세요.
선택: 2
사용할 아이템 번호: 2
Elixir 사용. 남은 개수: 0
다 쓴 Elixir 항목을 지웁니다.

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: 3
1. Potion       50G   3개
2. Sword       300G   1개

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: 4
아이템 2종류, 총액 450G

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: 2
사용할 아이템 번호: 9
없는 번호입니다.

1. 추가  2. 사용  3. 목록  4. 총액  0. 종료
선택: 0
게임을 종료합니다.
```

- 가방의 크기를 정한 곳이 없습니다. 아이템을 추가하면 `push_back`이 벡터를 늘리고, 목록과 총액은 `bag.size()`와 범위 기반 for가 그때의 원소 수만큼 돕니다.
- 메뉴 번호는 Chapter 05의 입력 검증 루프로 받습니다. `abc`를 입력하면 안내를 출력하고 다시 묻습니다.
- 화면의 번호는 1부터 시작하고 인덱스는 0부터 시작하므로 `index = number - 1`로 바꿉니다. 바꾸기 전에 `number >= 1 && number <= static_cast<int>(bag.size())`로 범위를 검사하므로 그 뒤로는 `bag[index]`를 안심하고 씁니다.
- `Elixir`의 개수가 0이 되자 `erase`로 지웠습니다. 그 뒤의 목록에서 `Sword`가 3번에서 2번으로 당겨집니다.
- `erase`를 부르기 전에 이름을 출력합니다. 지운 뒤의 `bag[index]`는 당겨져 온 다른 아이템이거나, 마지막 원소를 지운 경우에는 범위 밖입니다.
- 총액은 값을 읽기만 하므로 범위 기반 for를 쓰고, 번호를 붙이는 목록과 원소를 바꾸는 사용에는 인덱스를 씁니다.

`main` 하나에 모든 메뉴가 들어 있어 길어졌습니다. 메뉴마다 함수로 나누려면 벡터를 함수에 넘겨야 합니다. `vector`를 함수에 넘기는 방법은 Chapter 08에서 다룹니다.

## 연습문제

입력이 있는 문제의 정답 코드는 안내 문구를 출력하지 않고 값만 읽습니다. 용량이 나오는 출력은 Visual Studio x64 기준입니다.

### 쉬움

#### 1. 벡터 만들어 출력하기

빈 `vector<int> golds`를 만들고 `push_back`으로 100, 250, 40을 차례로 넣으세요. 원소 수를 출력하고, 범위 기반 for로 모든 원소를 한 줄에 출력하세요.

**입력 예**

입력이 없습니다.

**출력 예**

```text
원소 수: 3
100 250 40
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> golds;

    golds.push_back(100);
    golds.push_back(250);
    golds.push_back(40);

    cout << "원소 수: " << golds.size() << endl;
    for (int g : golds)
    {
        cout << g << ' ';
    }
    cout << endl;
    return 0;
}
```

길이를 정하지 않고 빈 벡터로 시작합니다. `push_back`을 부를 때마다 뒤에 원소가 하나씩 붙습니다.

</details>

#### 2. 합계와 평균

첫 줄에 점수의 개수, 둘째 줄에 그 개수만큼의 점수가 주어집니다. 점수를 `vector<int>`에 담은 뒤 합계와 평균을 출력하세요. 평균은 소수 부분까지 출력합니다.

**입력 예**

```text
4
80 95 70 100
```

**출력 예**

```text
합계: 345
평균: 86.25
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores;
    int count = 0;

    cin >> count;
    for (int i = 0; i < count; i++)
    {
        int score = 0;

        cin >> score;
        scores.push_back(score);
    }

    int sum = 0;
    for (int s : scores)
    {
        sum += s;
    }

    cout << "합계: " << sum << endl;
    cout << "평균: " << static_cast<double>(sum) / scores.size() << endl;
    return 0;
}
```

`sum`을 `double`로 바꾼 뒤 나눠야 소수 부분이 남습니다. 나누는 수로 `count` 대신 `scores.size()`를 쓰면 벡터에 실제로 든 개수로 계산합니다.

</details>

#### 3. 번호를 검사하고 읽기

`vector<int> hps = {120, 90, 30, 45};`가 있습니다. 인덱스 세 개를 입력받아, 범위 안이면 `at()`으로 그 원소를 출력하고 범위 밖이면 `없는 번호`라고 출력하세요.

**입력 예**

```text
2 5 -1
```

**출력 예**

```text
2번 HP: 30
5번: 없는 번호
-1번: 없는 번호
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> hps = {120, 90, 30, 45};
    int count = static_cast<int>(hps.size());

    for (int turn = 0; turn < 3; turn++)
    {
        int index = 0;

        cin >> index;
        if (index >= 0 && index < count)
        {
            cout << index << "번 HP: " << hps.at(index) << endl;
        }
        else
        {
            cout << index << "번: 없는 번호" << endl;
        }
    }
    return 0;
}
```

`size()`를 `int`로 바꿔 두었으므로 -1도 음수로 비교됩니다. `if`로 걸러 낸 뒤라서 `at()`이 프로그램을 끝내는 일은 없지만, 입력에서 온 인덱스에 `at()`을 써 두면 검사를 빠뜨린 실수가 생겨도 쓰레기값 대신 바로 멈춥니다.

</details>

#### 4. 원하는 자리에 넣기

첫 줄에 개수, 둘째 줄에 값들, 셋째 줄에 넣을 인덱스와 값이 주어집니다. 그 인덱스에 값을 `insert`로 넣고 전체를 출력하세요. 인덱스는 0부터 원소 수까지 쓸 수 있고, 그 밖이면 `넣을 수 없는 위치입니다.`를 출력하세요.

**입력 예**

```text
4
10 20 30 40
2 99
```

**출력 예**

```text
10 20 99 30 40
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v;
    int count = 0;

    cin >> count;
    for (int i = 0; i < count; i++)
    {
        int value = 0;

        cin >> value;
        v.push_back(value);
    }

    int index = 0;
    int newValue = 0;

    cin >> index >> newValue;

    if (index >= 0 && index <= static_cast<int>(v.size()))
    {
        v.insert(v.begin() + index, newValue);
        for (int x : v)
        {
            cout << x << ' ';
        }
        cout << endl;
    }
    else
    {
        cout << "넣을 수 없는 위치입니다." << endl;
    }
    return 0;
}
```

`insert`는 인덱스가 원소 수와 같을 때도 쓸 수 있습니다. 그 위치는 `end()`이고 맨 뒤에 넣는다는 뜻입니다. 그래서 검사 조건이 `<`가 아니라 `<=`입니다.

</details>

#### 5. 짝수만 모으기

첫 줄에 개수, 둘째 줄에 정수들이 주어집니다. 짝수만 골라 새 벡터 `evens`에 담고, 짝수의 개수와 값을 출력하세요. 짝수가 하나도 없으면 `짝수가 없습니다.`를 출력하세요.

**입력 예**

```text
7
3 8 12 5 7 20 1
```

**출력 예**

```text
짝수 3개: 8 12 20
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> numbers;
    vector<int> evens;
    int count = 0;

    cin >> count;
    for (int i = 0; i < count; i++)
    {
        int number = 0;

        cin >> number;
        numbers.push_back(number);
    }

    for (int n : numbers)
    {
        if (n % 2 == 0)
        {
            evens.push_back(n);
        }
    }

    if (evens.empty())
    {
        cout << "짝수가 없습니다." << endl;
    }
    else
    {
        cout << "짝수 " << evens.size() << "개: ";
        for (int e : evens)
        {
            cout << e << ' ';
        }
        cout << endl;
    }
    return 0;
}
```

결과가 몇 개일지 미리 알 수 없으므로 빈 벡터에 `push_back`으로 모읍니다. C 배열이었다면 최악의 경우를 생각해 원본과 같은 길이의 배열을 잡고 개수를 따로 세어야 했습니다.

</details>

### 보통

#### 6. 약한 몬스터 걸러 내기

첫 줄에 몬스터 수, 둘째 줄에 몬스터들의 HP, 셋째 줄에 기준값이 주어집니다. HP가 기준값보다 작은 몬스터를 벡터에서 모두 `erase`로 지우고, 남은 HP와 지운 수를 출력하세요. 조건에 맞는 값이 연달아 있어도 빠짐없이 지워야 합니다.

**입력 예**

```text
7
30 0 12 45 8 60 3
15
```

**출력 예**

```text
남은 HP: 30 45 60
지운 수: 4
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> hps;
    int count = 0;
    int limit = 0;

    cin >> count;
    for (int i = 0; i < count; i++)
    {
        int hp = 0;

        cin >> hp;
        hps.push_back(hp);
    }
    cin >> limit;

    int removedCount = 0;
    size_t i = 0;

    while (i < hps.size())
    {
        if (hps[i] < limit)
        {
            hps.erase(hps.begin() + i);
            removedCount++;
        }
        else
        {
            i++;
        }
    }

    cout << "남은 HP: ";
    for (int hp : hps)
    {
        cout << hp << ' ';
    }
    cout << endl;
    cout << "지운 수: " << removedCount << endl;
    return 0;
}
```

지운 바퀴에는 `i`를 올리지 않습니다. `erase` 뒤에는 다음 원소가 같은 인덱스로 당겨져 오므로, `i`를 올리면 그 원소를 건너뜁니다. 입력 예의 `0 12`처럼 지울 값이 붙어 있을 때 차이가 드러납니다.

</details>

#### 7. 점수표와 최고 득점자

첫 줄에 인원수가 주어지고, 이어서 한 줄에 한 명씩 이름과 점수가 주어집니다. 이름과 점수를 가진 구조체 `Player`를 만들어 `vector<Player>`에 담으세요. 점수표, 평균, 최고 득점자를 출력하세요. 최고 점수가 여러 명이면 먼저 입력된 사람을 고릅니다. 이름은 공백 없는 영문입니다.

**입력 예**

```text
4
Arin 82
Bora 95
Kai 67
Dana 95
```

**출력 예**

```text
Arin      82
Bora      95
Kai       67
Dana      95
평균: 84.75
최고 득점자: Bora 95점
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int score = 0;
};

int main()
{
    vector<Player> players;
    int count = 0;

    cin >> count;
    for (int i = 0; i < count; i++)
    {
        Player player;

        cin >> player.name >> player.score;
        players.push_back(player);
    }

    int sum = 0;
    size_t bestIndex = 0;

    for (size_t i = 0; i < players.size(); i++)
    {
        cout << left << setw(8) << players[i].name << right << setw(4) << players[i].score << endl;
        sum += players[i].score;
        if (players[i].score > players[bestIndex].score)
        {
            bestIndex = i;
        }
    }

    cout << "평균: " << static_cast<double>(sum) / players.size() << endl;
    cout << "최고 득점자: " << players[bestIndex].name << " " << players[bestIndex].score << "점" << endl;
    return 0;
}
```

구조체 변수 `player`에 입력을 받은 다음 `push_back`으로 복사해 넣습니다. 최고 득점자는 이름까지 출력해야 하므로 점수가 아니라 인덱스를 기억합니다.

</details>

#### 8. 중복 없이 담기

몬스터 번호가 공백으로 구분되어 주어지고 끝에 `-1`이 있습니다. 처음 나온 번호만 벡터에 담고, 이미 담긴 번호는 버리세요. 담긴 번호를 처음 나온 순서대로 출력하고, 버린 개수를 출력하세요.

**입력 예**

```text
3 7 3 1 7 7 9 -1
```

**출력 예**

```text
만난 몬스터 4종류: 3 7 1 9
버린 중복: 3개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> seen;
    int skippedCount = 0;

    while (true)
    {
        int id = 0;

        cin >> id;
        if (id == -1)
        {
            break;
        }

        bool isFound = false;
        for (int s : seen)
        {
            if (s == id)
            {
                isFound = true;
                break;
            }
        }

        if (isFound)
        {
            skippedCount++;
        }
        else
        {
            seen.push_back(id);
        }
    }

    cout << "만난 몬스터 " << seen.size() << "종류: ";
    for (int s : seen)
    {
        cout << s << ' ';
    }
    cout << endl;
    cout << "버린 중복: " << skippedCount << "개" << endl;
    return 0;
}
```

넣기 전에 벡터 전체를 돌며 같은 값이 있는지 찾습니다. 찾았는지를 `bool` 변수에 기록하고, 반복이 끝난 뒤 그 값에 따라 넣거나 버립니다. 처음에는 벡터가 비어 있어 찾는 반복이 한 번도 돌지 않고 바로 담깁니다.

</details>

### 어려움

#### 9. 인벤토리 겹치기

가방을 `vector<Item>`으로 만듭니다. `Item`은 이름과 개수를 가집니다. 첫 줄에 명령의 수가 주어지고, 이어서 한 줄에 하나씩 `명령 이름 개수`가 주어집니다.

- `add 이름 개수`: 가방에 같은 이름이 있으면 개수를 더하고 `이름 합치기: 합친 개수`를 출력합니다. 없으면 새로 넣고 `이름 새로 추가: 개수`를 출력합니다.
- `use 이름 개수`: 가방에 없으면 `이름: 없는 아이템`을, 가진 개수가 모자라면 `이름: 개수 부족`을 출력합니다. 쓸 수 있으면 개수를 줄이고 `이름 사용: 남은 개수`를 출력합니다. 남은 개수가 0이면 가방에서 지우고 `이름 삭제`를 출력합니다.

모든 명령을 처리한 뒤 `가방 N종류`를 출력하고, 이어서 한 줄에 하나씩 `이름 개수개`를 출력하세요. 가방이 비었으면 `가방이 비어 있습니다.`만 출력합니다.

**입력 예**

```text
7
add Potion 3
add Elixir 1
add Potion 2
use Elixir 1
use Sword 1
use Potion 9
use Potion 4
```

**출력 예**

```text
Potion 새로 추가: 3
Elixir 새로 추가: 1
Potion 합치기: 5
Elixir 사용: 0
Elixir 삭제
Sword: 없는 아이템
Potion: 개수 부족
Potion 사용: 1
가방 1종류
Potion 1개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int count = 0;
};

int main()
{
    vector<Item> bag;
    int commandCount = 0;

    cin >> commandCount;
    for (int turn = 0; turn < commandCount; turn++)
    {
        string command;
        string name;
        int amount = 0;

        cin >> command >> name >> amount;

        int foundIndex = -1;
        for (size_t i = 0; i < bag.size(); i++)
        {
            if (bag[i].name == name)
            {
                foundIndex = static_cast<int>(i);
                break;
            }
        }

        if (command == "add")
        {
            if (foundIndex == -1)
            {
                bag.push_back({name, amount});
                cout << name << " 새로 추가: " << amount << endl;
            }
            else
            {
                bag[foundIndex].count += amount;
                cout << name << " 합치기: " << bag[foundIndex].count << endl;
            }
        }
        else if (command == "use")
        {
            if (foundIndex == -1)
            {
                cout << name << ": 없는 아이템" << endl;
            }
            else if (bag[foundIndex].count < amount)
            {
                cout << name << ": 개수 부족" << endl;
            }
            else
            {
                bag[foundIndex].count -= amount;
                cout << name << " 사용: " << bag[foundIndex].count << endl;
                if (bag[foundIndex].count == 0)
                {
                    bag.erase(bag.begin() + foundIndex);
                    cout << name << " 삭제" << endl;
                }
            }
        }
    }

    if (bag.empty())
    {
        cout << "가방이 비어 있습니다." << endl;
    }
    else
    {
        cout << "가방 " << bag.size() << "종류" << endl;
        for (Item item : bag)
        {
            cout << item.name << " " << item.count << "개" << endl;
        }
    }
    return 0;
}
```

두 명령 모두 "같은 이름이 가방의 몇 번에 있는가"가 먼저 필요하므로 찾는 반복을 명령 분기 앞에 한 번만 둡니다. 못 찾은 경우를 -1로 나타내고, 그 뒤의 코드는 `foundIndex`만 보고 갈라집니다. 개수를 바꾸는 일은 복사본이 아닌 `bag[foundIndex]`에 직접 합니다. 삭제 메시지는 `erase` 뒤에도 남아 있는 변수 `name`으로 출력합니다. `erase` 뒤의 `bag[foundIndex]`는 다른 아이템이거나 범위 밖입니다.

</details>

#### 10. 가격순 순위표

첫 줄에 아이템 수가 주어지고, 이어서 한 줄에 하나씩 이름과 가격이 주어집니다. `vector<Item>`에 담은 뒤 버블 정렬을 직접 구현해 가격이 높은 순서로 정렬하고 순위표를 출력하세요. 가격이 같으면 먼저 입력된 아이템이 앞에 옵니다. 이름은 공백 없는 영문입니다.

**입력 예**

```text
5
Potion 50
Sword 300
Elixir 200
Shield 300
Bomb 120
```

**출력 예**

```text
순위  이름        가격
 1    Sword        300
 2    Shield       300
 3    Elixir       200
 4    Bomb         120
 5    Potion        50
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price = 0;
};

int main()
{
    vector<Item> items;
    int count = 0;

    cin >> count;
    for (int i = 0; i < count; i++)
    {
        Item item;

        cin >> item.name >> item.price;
        items.push_back(item);
    }

    for (size_t pass = 0; pass + 1 < items.size(); pass++)
    {
        for (size_t j = 0; j + 1 < items.size() - pass; j++)
        {
            if (items[j].price < items[j + 1].price)
            {
                Item temp = items[j];

                items[j] = items[j + 1];
                items[j + 1] = temp;
            }
        }
    }

    cout << "순위  이름        가격" << endl;
    for (size_t i = 0; i < items.size(); i++)
    {
        cout << setw(2) << i + 1 << "    " << left << setw(10) << items[i].name
             << right << setw(6) << items[i].price << endl;
    }
    return 0;
}
```

이웃한 두 원소를 비교해 뒤쪽 가격이 더 크면 자리를 바꾸는 일을 반복합니다. 한 바퀴가 끝나면 가장 싼 아이템이 맨 뒤에 자리를 잡으므로, 다음 바퀴는 한 칸 덜 돕니다. 구조체는 `=`로 통째로 복사되므로 `Item temp`를 써서 `int`를 바꾸듯 바꿉니다.

반복 조건을 `pass < items.size() - 1`이 아니라 `pass + 1 < items.size()`로 쓴 것은 벡터가 비어 있을 때 `size() - 1`이 아주 큰 수가 되는 것을 피하기 위해서입니다. 가격이 같을 때는 `<`가 거짓이라 자리를 바꾸지 않으므로 `Sword`와 `Shield`의 입력 순서가 유지됩니다.

</details>

---

[<< 이전 문서](./05-loops.md) / [다음 문서 >>](./07-string.md)

[상위 문서로 돌아가기](./README.md)

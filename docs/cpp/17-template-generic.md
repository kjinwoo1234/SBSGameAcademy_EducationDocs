# Chapter 17 템플릿과 제네릭 프로그래밍

## 학습 목표

- 타입만 다른 함수 여러 개를 함수 템플릿 하나로 바꿀 수 있다.
- 템플릿 인자가 추론되는 경우와 직접 적어야 하는 경우를 구분할 수 있다.
- 템플릿이 타입에 요구하는 연산을 오류 메시지에서 찾아낼 수 있다.
- `<`, `==`, `+`, `<<` 연산자를 직접 만든 타입에 오버로딩할 수 있다.
- 클래스 템플릿을 만들고 `Stack<int>`, `Stack<string>`처럼 사용할 수 있다.
- 템플릿 코드를 헤더에 두어야 하는 이유를 설명할 수 있다.
- `pair`를 만들고 사용할 수 있다.

## 본문

### 17-1 타입만 다른 함수들

두 값 가운데 큰 값을 돌려주는 함수를 `int`, `double`, `string`에 대해 만들면 다음과 같습니다. 함수 오버로딩 덕분에 이름은 하나로 쓸 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int MaxValue(int a, int b)
{
    return (a > b) ? a : b;
}

double MaxValue(double a, double b)
{
    return (a > b) ? a : b;
}

string MaxValue(const string& a, const string& b)
{
    return (a > b) ? a : b;
}

int main()
{
    string first = "Arin";
    string second = "Bora";

    cout << MaxValue(15, 22) << endl;
    cout << MaxValue(2.5, 1.8) << endl;
    cout << MaxValue(first, second) << endl;
    return 0;
}
```

**실행 결과**

```text
22
2.5
Bora
```

- 세 함수의 본문은 `return (a > b) ? a : b;`로 글자 하나 다르지 않습니다. 다른 것은 매개변수와 반환값의 타입뿐입니다.
- `string`의 `>`는 사전 순서로 비교하므로 `"Bora"`가 `"Arin"`보다 큽니다.

이 방식은 타입이 늘어날 때마다 문제가 커집니다.

| 문제 | 내용 |
|---|---|
| 복사본이 늘어남 | `long long`, `float`, `char`가 필요해질 때마다 같은 본문을 다시 붙여 넣어야 합니다. |
| 고칠 곳이 여러 군데 | 비교 기준을 바꾸려면 모든 복사본을 똑같이 고쳐야 하고, 하나라도 빠뜨리면 타입마다 동작이 달라집니다. |
| 없는 타입은 호출이 막힘 | 복사본을 만들지 않은 타입으로 호출하면 컴파일되지 않거나, 다른 타입으로 변환된 뒤 호출됩니다. |

세 번째 문제는 바로 확인할 수 있습니다. 위 세 함수만 있는 상태에서 `long long` 값 두 개를 넘깁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int MaxValue(int a, int b)
{
    return (a > b) ? a : b;
}

double MaxValue(double a, double b)
{
    return (a > b) ? a : b;
}

string MaxValue(const string& a, const string& b)
{
    return (a > b) ? a : b;
}

int main()
{
    long long gold = 3000000000LL;
    long long price = 5LL;

    cout << MaxValue(gold, price) << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(25): error C2668: 'MaxValue': 오버로드된 함수에 대한 호출이 모호합니다.
main.cpp(10): note: 'double MaxValue(double,double)'일 수 있습니다.
main.cpp(5): note: 또는       'int MaxValue(int,int)'
main.cpp(25): note: 인수 목록 '(__int64, __int64)'을(를) 일치시키는 동안
```

`long long`은 `int`로도 `double`로도 바꿀 수 있어서 컴파일러가 어느 함수를 부를지 정하지 못합니다. 해결하려면 `long long MaxValue(long long a, long long b)`를 또 만들어야 합니다.

C에서는 이런 중복을 함수 매크로로 줄였습니다.

```c
#define MAX(a, b) ((a) > (b) ? (a) : (b))
```

매크로는 타입을 가리지 않지만, 컴파일 전에 글자만 바꿔 넣는 것이라서 타입 검사를 받지 못하고 `MAX(i++, j)`처럼 인자가 두 번 계산되는 문제가 있습니다. C++에는 타입 검사를 받으면서 타입만 비워 둘 수 있는 문법이 있습니다.

### 17-2 함수 템플릿

**함수 템플릿**은 타입 자리를 비워 둔 함수의 틀입니다. 함수 앞에 `template <typename T>`를 적고, 타입이 들어갈 자리에 `T`를 씁니다.

```cpp
template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}
```

```text
template <typename T>
   │         │     └─ 타입 매개변수의 이름
   │         └─────── 뒤에 오는 이름이 타입을 받는다는 표시
   └───────────────── 바로 아래 함수가 템플릿이라는 표시

T MaxValue(T a, T b)
│          │    └─ 두 번째 매개변수의 타입
│          └────── 첫 번째 매개변수의 타입
└───────────────── 반환 타입
```

`T`를 **타입 매개변수**라고 합니다. 함수의 매개변수 `a`, `b`가 호출할 때 값으로 채워지듯이, 타입 매개변수 `T`는 호출할 때 타입으로 채워집니다. 이름은 자유롭게 지을 수 있지만 타입이 하나일 때는 관례로 `T`를 씁니다.

17-1의 세 함수를 지우고 이 템플릿 하나로 바꿉니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}

int main()
{
    string first = "Arin";
    string second = "Bora";
    long long gold = 3000000000LL;
    long long price = 5LL;

    cout << MaxValue(15, 22) << endl;
    cout << MaxValue(2.5, 1.8) << endl;
    cout << MaxValue(first, second) << endl;
    cout << MaxValue(gold, price) << endl;
    cout << MaxValue('A', 'Z') << endl;
    return 0;
}
```

**실행 결과**

```text
22
2.5
Bora
3000000000
Z
```

- `MaxValue(15, 22)`는 인자가 둘 다 `int`이므로 `T`가 `int`로 채워집니다. `MaxValue(2.5, 1.8)`에서는 `T`가 `double`입니다.
- `MaxValue(first, second)`에서는 `T`가 `string`입니다.
- 17-1에서 오류가 났던 `long long` 호출도 그대로 됩니다. `char`처럼 미리 생각하지 않은 타입도 됩니다.
- 함수 본문은 한 곳에만 있습니다. 비교 기준을 바꾸려면 이 한 곳만 고칩니다.

호출하는 쪽은 일반 함수를 부를 때와 똑같이 씁니다. 인자의 타입을 보고 `T`를 정하는 일은 컴파일러가 합니다.

| 호출 | 인자의 타입 | `T` |
|---|---|---|
| `MaxValue(15, 22)` | `int`, `int` | `int` |
| `MaxValue(2.5, 1.8)` | `double`, `double` | `double` |
| `MaxValue(first, second)` | `string`, `string` | `string` |
| `MaxValue(gold, price)` | `long long`, `long long` | `long long` |
| `MaxValue('A', 'Z')` | `char`, `char` | `char` |

`typename` 자리에 `class`를 써도 뜻이 같습니다. 오래된 코드나 다른 사람의 코드에서는 다음 모양도 자주 보입니다.

```cpp
template <class T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}
```

여기서 `class`는 클래스를 만든다는 뜻이 아니라 "타입 매개변수"라는 표시일 뿐이며, `int` 같은 기본 타입도 그대로 받을 수 있습니다. 이 과정은 `typename`으로 통일합니다.

타입에 매이지 않게 코드를 한 번만 작성하고 여러 타입에 쓰는 방식을 **제네릭 프로그래밍**이라고 합니다. C++에서는 템플릿이 그 도구입니다.

### 17-3 인스턴스화

템플릿은 그 자체로는 함수가 아닙니다. 컴파일러는 템플릿이 어떤 타입으로 쓰였는지 보고, 그 타입을 `T` 자리에 넣은 진짜 함수를 만들어 냅니다. 이 과정을 **인스턴스화**라고 합니다.

```text
                                       ┌─▶ int MaxValue(int a, int b)
template <typename T>                  │      MaxValue(15, 22)가 쓰임
T MaxValue(T a, T b)   ── 인스턴스화 ──┤
{ ... }                                ├─▶ double MaxValue(double a, double b)
                                       │      MaxValue(2.5, 1.8)이 쓰임
      템플릿 (틀)                       │
                                       └─▶ string MaxValue(string a, string b)
                                              MaxValue(first, second)가 쓰임

                                           만들어진 함수들 (실제로 호출됨)
```

17-2의 프로그램을 컴파일하면 컴파일러는 `int`, `double`, `string`, `long long`, `char`용 함수 다섯 개를 만듭니다. 17-1에서 손으로 복사하던 일을 컴파일러가 대신 하는 셈입니다. 실행 파일 안에는 타입마다 별개의 함수가 들어 있습니다.

타입마다 함수가 따로 만들어진다는 것은 `sizeof(T)`를 출력해 보면 드러납니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
void ShowSize(T value)
{
    cout << value << " : " << sizeof(T) << "바이트" << endl;
}

int main()
{
    ShowSize(15);
    ShowSize(2.5);
    ShowSize('A');
    ShowSize(3000000000LL);
    return 0;
}
```

**실행 결과**

```text
15 : 4바이트
2.5 : 8바이트
A : 1바이트
3000000000 : 8바이트
```

같은 줄 `sizeof(T)`가 호출마다 다른 값을 냅니다. 한 함수가 실행 중에 타입을 바꾸는 것이 아니라, `T`가 `int`인 함수, `double`인 함수, `char`인 함수, `long long`인 함수가 따로 만들어졌고 각 호출이 자기 타입의 함수로 연결되었기 때문입니다.

`static` 지역 변수로도 확인할 수 있습니다. `static` 지역 변수는 함수마다 하나씩 있고 호출이 끝나도 값이 남습니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
int CountCalls(T value)
{
    static int count = 0;
    count++;
    return count;
}

int main()
{
    cout << "int 1회째: " << CountCalls(10) << endl;
    cout << "int 2회째: " << CountCalls(20) << endl;
    cout << "int 3회째: " << CountCalls(30) << endl;
    cout << "double 1회째: " << CountCalls(1.5) << endl;
    cout << "int 4회째: " << CountCalls(40) << endl;
    return 0;
}
```

**실행 결과**

```text
int 1회째: 1
int 2회째: 2
int 3회째: 3
double 1회째: 1
int 4회째: 4
```

- `int`로 세 번 부른 뒤 `double`로 부르면 4가 아니라 1이 나옵니다. `CountCalls`의 `double` 버전은 `int` 버전과 다른 함수이고, 자기만의 `count`를 가집니다.
- 다시 `int`로 부르면 `int` 버전의 `count`가 이어져 4가 됩니다.

인스턴스화의 성질을 정리하면 다음과 같습니다.

| 성질 | 내용 |
|---|---|
| 쓴 타입만 만들어짐 | 프로그램이 `MaxValue`를 `int`로만 부르면 `int` 버전만 만들어집니다. 쓰지 않은 타입의 함수는 실행 파일에 들어가지 않습니다. |
| 컴파일할 때 끝남 | 어떤 타입의 함수를 만들지는 컴파일할 때 모두 정해집니다. 실행 중에는 일반 함수를 부르는 것과 차이가 없습니다. |
| 타입마다 검사함 | 컴파일러는 `T`에 실제 타입을 넣은 뒤 그 함수를 컴파일합니다. 그 타입으로 본문이 컴파일되지 않으면 그때 오류가 납니다. |
| 틀만으로는 호출할 수 없음 | `T`가 정해지지 않으면 만들 함수가 없습니다. 템플릿은 반드시 타입이 정해진 뒤에 쓰입니다. |

### 17-4 타입 추론과 직접 지정

컴파일러가 인자의 타입을 보고 `T`를 정하는 것을 템플릿 인자의 타입 추론이라고 합니다. `T`에 채워지는 실제 타입을 **템플릿 인자**라고 합니다. 추론은 대부분 뜻대로 되지만, 되지 않는 경우와 뜻과 다르게 되는 경우가 있습니다.

**두 인자의 타입이 다를 때**

`MaxValue(T a, T b)`는 두 매개변수가 같은 `T`입니다. `int`와 `double`을 함께 넘기면 어떻게 되는지 봅니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}

int main()
{
    cout << MaxValue(2, 2.5) << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(12): error C2672: 'MaxValue': 일치하는 오버로드된 함수가 없습니다.
main.cpp(5): note: 'T MaxValue(T,T)'일 수 있습니다.
main.cpp(12): note: 'T MaxValue(T,T)': 템플릿 매개 변수 'T'이(가) 모호합니다.
main.cpp(12): note: 'double'일 수 있습니다.
main.cpp(12): note: 또는      'int'
```

첫 번째 인자 `2`를 보면 `T`는 `int`여야 하고, 두 번째 인자 `2.5`를 보면 `T`는 `double`이어야 합니다. `T`는 하나인데 후보가 둘이라서 "모호하다"는 오류가 납니다.

일반 함수 `double MaxValue(double a, double b)`였다면 `2`가 `2.0`으로 변환되어 호출되었을 것입니다. 템플릿은 다릅니다. 타입 추론은 인자의 타입을 있는 그대로 보고, `int`를 `double`로 바꿔 주는 암시적 변환을 하지 않습니다.

해결 방법은 두 가지입니다.

1. 함수 이름 뒤 `< >` 안에 템플릿 인자를 직접 적습니다. `MaxValue<double>(2, 2.5)`는 "`T`를 `double`로 한 함수를 불러라"는 뜻입니다. `T`가 이미 정해졌으므로 추론이 필요 없고, `2`는 일반 함수 호출처럼 `2.0`으로 변환됩니다.
2. 인자의 타입을 맞춥니다. `2.0`으로 적거나 `static_cast<double>`로 변환합니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}

int main()
{
    int level = 2;
    double bonus = 2.5;

    cout << MaxValue<double>(2, 2.5) << endl;
    cout << MaxValue(2.0, 2.5) << endl;
    cout << MaxValue(static_cast<double>(level), bonus) << endl;
    return 0;
}
```

**실행 결과**

```text
2.5
2.5
2.5
```

직접 적는 타입은 결과를 담을 수 있는 쪽으로 고릅니다. `<int>`로 적으면 `2.5`가 `int`로 변환되면서 소수 부분이 잘립니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}

int main()
{
    cout << MaxValue<int>(2, 2.5) << endl;
    return 0;
}
```

**빌드 경고**

```text
main.cpp(12): warning C4244: '인수': 'double'에서 'T'(으)로 변환하면서 데이터가 손실될 수 있습니다.
        with
        [
            T=int
        ]
```

**실행 결과**

```text
2
```

`2.5`가 2로 잘린 뒤 2와 2를 비교했으므로 2가 나옵니다. 컴파일러가 경고 C4244로 알려 주는 축소 변환입니다.

**문자열 리터럴을 넘길 때**

추론은 되지만 뜻과 다르게 되는 경우입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}

int main()
{
    cout << MaxValue("b", "a") << endl;
    cout << MaxValue("a", "b") << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
b
a
```

두 번째 줄은 `b`가 나와야 하는데 `a`가 나왔습니다. `"b"`와 `"a"`는 `string`이 아니라 `char` 배열이고, 함수에 넘기면 첫 글자의 주소가 됩니다. 그래서 `T`는 `const char*`로 추론되고, `a > b`는 글자가 아니라 **주소 두 개**를 비교합니다. 어느 리터럴이 더 뒤쪽 주소에 놓이는지는 컴파일러가 정하므로 결과는 환경에 따라 달라질 수 있습니다.

`T`를 `string`으로 직접 적으면 두 리터럴이 `string`으로 변환되고 사전 순서로 비교됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
T MaxValue(T a, T b)
{
    return (a > b) ? a : b;
}

int main()
{
    cout << MaxValue<string>("b", "a") << endl;
    cout << MaxValue<string>("a", "b") << endl;
    return 0;
}
```

**실행 결과**

```text
b
b
```

**인자에서 `T`를 알 수 없을 때**

`T`가 매개변수 목록에 나오지 않으면 추론할 단서가 없습니다. 반환 타입에만 `T`를 쓰는 함수가 그렇습니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
T ConvertTo(double value)
{
    return static_cast<T>(value);
}

int main()
{
    cout << ConvertTo(3.7) << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(12): error C2672: 'ConvertTo': 일치하는 오버로드된 함수가 없습니다.
main.cpp(5): note: 'T ConvertTo(double)'일 수 있습니다.
main.cpp(12): note: 'T ConvertTo(double)': 'T'의 템플릿 인수를 추론할 수 없습니다.
```

인자 `3.7`은 `double` 매개변수 `value`에 들어갈 뿐이고, `T`가 무엇인지는 알려 주지 않습니다. 이런 템플릿은 호출할 때마다 템플릿 인자를 적어야 합니다.

```cpp
#include <iostream>
using namespace std;

template <typename T>
T ConvertTo(double value)
{
    return static_cast<T>(value);
}

int main()
{
    cout << ConvertTo<int>(3.7) << endl;
    cout << ConvertTo<double>(3.7) << endl;
    cout << ConvertTo<char>(65.2) << endl;
    return 0;
}
```

**실행 결과**

```text
3
3.7
A
```

| 상황 | 추론 | 쓰는 법 |
|---|---|---|
| 모든 `T` 자리의 인자 타입이 같음 | 됨 | `MaxValue(15, 22)` |
| `T` 자리의 인자 타입이 서로 다름 | 안 됨. 오류 C2672 | `MaxValue<double>(2, 2.5)` 또는 인자 타입 맞추기 |
| 문자열 리터럴 | `const char*`로 추론되어 주소를 비교 | `MaxValue<string>("b", "a")` |
| `T`가 매개변수에 없음 | 안 됨. 오류 C2672 | `ConvertTo<int>(3.7)` |

### 17-5 큰 타입을 위한 `const T&`

`T MaxValue(T a, T b)`는 인자를 값으로 받습니다. `T`가 `int`일 때는 문제가 없지만 `string`일 때는 호출할 때 문자열 두 개가 복사되고, 반환할 때 한 번 더 복사됩니다. `T`에 어떤 타입이 올지 모르는 템플릿에서는 큰 타입이 올 때를 대비해 매개변수를 `const T&`로 받는 것이 기본입니다. 일반 함수에서 `string`을 `const string&`로 받던 것과 같은 이유입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
const T& MaxValue(const T& a, const T& b)
{
    return (a > b) ? a : b;
}

int main()
{
    string first = "Arin";
    string second = "Bora";
    int slimeHp = 30;
    int goblinHp = 45;

    string winner = MaxValue(first, second);
    cout << winner << endl;
    cout << MaxValue(slimeHp, goblinHp) << endl;
    cout << MaxValue(120, 90) << endl;
    return 0;
}
```

**실행 결과**

```text
Bora
45
120
```

- `const T&`에서 추론되는 `T`는 여전히 `string`, `int`입니다. `const`와 `&`는 `T`에 포함되지 않고 매개변수에 붙습니다.
- `a`와 `b`는 `first`와 `second`의 다른 이름이므로 복사가 일어나지 않습니다. `const`이므로 함수 안에서 값을 바꿀 수도 없습니다.
- `const` 참조는 `120` 같은 리터럴도 받을 수 있습니다.
- 반환 타입도 `const T&`라서 반환할 때 복사하지 않습니다. `string winner = ...`처럼 값 변수로 받으면 그때 한 번 복사됩니다.

반환된 참조는 인자로 넘긴 것을 가리킵니다. `MaxValue(120, 90)`의 결과는 그 줄에서 바로 쓰거나 값 변수에 담고, `const int& r = MaxValue(120, 90);`처럼 참조 변수로 붙잡아 두지 않습니다. 줄이 끝나면 임시 값 `120`이 사라져 댕글링 참조가 됩니다.

매개변수가 `const T&`일 때는 길이가 다른 문자열 리터럴을 넘기면 추론에 실패합니다. `"Arin"`은 `char` 5칸 배열, `"Bo"`는 3칸 배열로 서로 다른 타입이기 때문입니다. 이때도 `MaxValue<string>("Arin", "Bo")`로 적으면 됩니다.

**값을 바꾸는 템플릿: `Swap`**

인자를 바꿔야 하는 함수는 `const`가 없는 `T&`로 받습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
void Swap(T& a, T& b)
{
    T temp = a;
    a = b;
    b = temp;
}

int main()
{
    int hp = 120;
    int mp = 40;
    string weapon = "Sword";
    string offhand = "Shield";

    Swap(hp, mp);
    Swap(weapon, offhand);

    cout << "hp " << hp << ", mp " << mp << endl;
    cout << "weapon " << weapon << ", offhand " << offhand << endl;
    return 0;
}
```

**실행 결과**

```text
hp 40, mp 120
weapon Shield, offhand Sword
```

- 함수 본문 안에서도 `T`를 타입으로 쓸 수 있습니다. `T temp = a;`는 `T`가 `int`일 때 `int temp = a;`, `string`일 때 `string temp = a;`가 됩니다.
- C에서는 `void SwapInt(int *a, int *b)`를 타입마다 만들거나 `void *`와 크기를 넘겨 바이트 단위로 바꿨습니다. 템플릿은 타입 검사를 그대로 받으면서 한 번만 작성합니다.
- 표준 라이브러리의 `std::swap`이 바로 이런 함수 템플릿입니다.

**컨테이너를 받는 템플릿: `PrintAll`**

타입 매개변수는 `vector<T>`처럼 다른 타입의 일부로도 쓸 수 있습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename T>
void PrintAll(const vector<T>& items)
{
    cout << "[ ";
    for (const T& item : items)
    {
        cout << item << " ";
    }
    cout << "]" << endl;
}

int main()
{
    vector<int> scores = { 80, 95, 70 };
    vector<string> party = { "Arin", "Bora" };
    vector<double> rates = { 0.5, 1.25 };

    PrintAll(scores);
    PrintAll(party);
    PrintAll(rates);
    return 0;
}
```

**실행 결과**

```text
[ 80 95 70 ]
[ Arin Bora ]
[ 0.5 1.25 ]
```

- `PrintAll(scores)`의 인자는 `vector<int>`입니다. 컴파일러는 이것을 매개변수 `vector<T>`와 맞춰 보고 `T`를 `int`로 추론합니다.
- `vector<string>`을 넘기면 `T`는 `string`이고, 반복문의 `const T& item`은 `const string& item`이 됩니다.
- 벡터가 아닌 것을 넘기면 맞춰 볼 수 없어 오류가 납니다. `PrintAll(10)`은 컴파일되지 않습니다.

### 17-6 템플릿이 타입에 요구하는 것

템플릿은 아무 타입이나 받는 것처럼 보이지만, 본문에서 쓰는 연산을 그 타입이 지원해야 합니다. `MaxValue`의 본문은 `a > b`이므로 `T`는 `>`로 비교할 수 있어야 합니다. 아이템 구조체를 넘겨 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;
};

template <typename T>
const T& MaxValue(const T& a, const T& b)
{
    return (a > b) ? a : b;
}

int main()
{
    Item potion{ "Potion", 50 };
    Item sword{ "Sword", 300 };

    Item best = MaxValue(potion, sword);
    cout << best.name << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(14): error C2678: 이항 '>': 왼쪽 피연산자로 'const T' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
        with
        [
            T=Item
        ]
...
main.cpp(14): note: 템플릿 인스턴스화 컨텍스트(가장 오래된 인스턴스화 컨텍스트)가
main.cpp(22): note: 컴파일되는 함수 템플릿 인스턴스화 'const T &MaxValue<Item>(const T &,const T &)'에 대한 참조를 확인하세요.
        with
        [
            T=Item
        ]
```

![출력 창의 빌드 출력에 C2678과 템플릿 인스턴스화 위치가 보이는 화면](./img/17-template-01-c2678.png)

`...`으로 줄인 자리에는 출력 창에서 100줄이 넘는 내용이 나옵니다. 대부분 `note` 줄이고, 표준 라이브러리에 있는 `>` 연산자 후보를 하나씩 대 보고 맞지 않았다고 알려 주는 내용입니다. 전부 읽을 필요는 없고, 다음 순서로 필요한 줄만 찾습니다.

1. **첫 번째 `error` 줄을 읽습니다.** `main.cpp(14)`는 템플릿 안의 `return (a > b) ? a : b;` 줄입니다. 메시지는 "이항 `>`: 왼쪽 피연산자로 `const T` 형식을 사용하는 연산자가 없다"입니다. 바로 아래 `with [ T=Item ]`이 `T`가 무엇이었는지 알려 줍니다. 합치면 "`Item`끼리 `>`로 비교할 방법이 없다"는 뜻입니다.
2. **맨 끝의 `note` 줄에서 호출한 곳을 찾습니다.** "함수 템플릿 인스턴스화 `const T &MaxValue<Item>(const T &,const T &)`에 대한 참조를 확인하세요" 앞의 `main.cpp(22)`가 이 템플릿을 `Item`으로 쓰게 만든 줄, 곧 `MaxValue(potion, sword)`입니다.
3. **둘을 잇습니다.** 22번 줄에서 `Item`으로 `MaxValue`를 불렀고, 그래서 만들어진 함수의 14번 줄에서 `Item`에 없는 `>`가 필요했습니다.

오류가 난 줄은 템플릿 안이지만 템플릿이 틀린 것은 아닙니다. `int`와 `string`으로는 잘 동작했습니다. 원인은 `Item`이 `>`를 지원하지 않는 데 있고, 고칠 곳은 `Item`입니다.

구조체는 `=`로 대입하고 `.`으로 멤버를 꺼낼 수는 있지만 `>`, `==`, `+`, `<<`는 처음부터 주어지지 않습니다. 가격으로 비교할지 이름으로 비교할지 컴파일러는 알 수 없기 때문입니다.

지금까지 만든 템플릿이 `T`에 요구하는 연산은 다음과 같습니다.

| 템플릿 | 본문에서 쓰는 식 | `T`가 지원해야 하는 것 |
|---|---|---|
| `MaxValue` | `a > b` | `>` 비교 |
| `Swap` | `T temp = a;`, `a = b;` | 복사와 대입 |
| `PrintAll` | `cout << item` | `<<` 출력 |
| `ShowSize` | `cout << value` | `<<` 출력 |

템플릿을 쓸 때는 "이 템플릿이 내 타입에 무엇을 요구하는가"를 먼저 봅니다. 요구하는 연산이 타입에 없으면 그 연산을 만들어 주면 됩니다.

### 17-7 연산자 오버로딩: `<`와 `>`

`int`끼리의 `a > b`는 언어에 정해져 있지만, `Item`끼리의 `a > b`는 뜻이 정해져 있지 않습니다. C++에서는 직접 만든 타입에 대해 연산자가 할 일을 함수로 정의할 수 있습니다. 이것을 **연산자 오버로딩**이라고 합니다. 같은 이름의 함수를 매개변수에 따라 여러 개 만드는 함수 오버로딩처럼, 같은 연산자 기호가 피연산자의 타입에 따라 다른 함수로 연결됩니다.

연산자 함수의 이름은 `operator` 뒤에 연산자 기호를 붙인 것입니다. `>`를 정의하려면 `operator>`라는 멤버 함수를 만듭니다.

```cpp
bool operator>(const Item& other) const
{
    return price > other.price;
}
```

```text
bool operator>(const Item& other) const
 │      │            │              └─ 왼쪽 피연산자를 바꾸지 않음
 │      │            └──────────────── 오른쪽 피연산자
 │      └───────────────────────────── 함수 이름: operator + 기호
 └──────────────────────────────────── 비교 결과는 참 또는 거짓
```

`a > b`라고 쓰면 컴파일러는 이것을 `a.operator>(b)`로 바꿔 호출합니다. 왼쪽 피연산자 `a`가 멤버 함수를 호출하는 객체가 되고, 오른쪽 피연산자 `b`가 인자가 됩니다. 그래서 함수 안의 `price`는 왼쪽 것의 가격이고 `other.price`는 오른쪽 것의 가격입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator>(const Item& other) const
    {
        return price > other.price;
    }
};

template <typename T>
const T& MaxValue(const T& a, const T& b)
{
    return (a > b) ? a : b;
}

int main()
{
    Item potion{ "Potion", 50 };
    Item sword{ "Sword", 300 };

    cout << boolalpha;
    cout << "sword > potion: " << (sword > potion) << endl;
    cout << "sword.operator>(potion): " << sword.operator>(potion) << endl;
    cout << "potion > sword: " << (potion > sword) << endl;

    Item best = MaxValue(potion, sword);
    cout << "더 비싼 아이템: " << best.name << endl;
    return 0;
}
```

**실행 결과**

```text
sword > potion: true
sword.operator>(potion): true
potion > sword: false
더 비싼 아이템: Sword
```

- `sword > potion`과 `sword.operator>(potion)`은 같은 호출입니다. 두 번째 모양은 원리를 보이려고 적은 것이고, 실제 코드에서는 첫 번째 모양만 씁니다.
- 17-6에서 오류가 났던 `MaxValue(potion, sword)`가 컴파일됩니다. 템플릿은 한 글자도 고치지 않았습니다. `Item`이 `>`를 갖추자 템플릿의 요구가 채워진 것입니다.
- "더 비싸다"를 `>`의 뜻으로 정한 것은 이 프로그램의 결정입니다. `return name > other.name;`으로 쓰면 이름의 사전 순서가 기준이 됩니다.

**`const`를 빠뜨렸을 때**

연산자 함수 끝의 `const`는 "이 함수는 왼쪽 피연산자를 바꾸지 않는다"는 약속입니다. 비교는 값을 읽기만 하므로 항상 붙입니다. 빠뜨리면 `const T&`로 받는 템플릿에서 쓸 수 없습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator>(const Item& other)
    {
        return price > other.price;
    }
};

template <typename T>
const T& MaxValue(const T& a, const T& b)
{
    return (a > b) ? a : b;
}

int main()
{
    Item potion{ "Potion", 50 };
    Item sword{ "Sword", 300 };

    cout << MaxValue(potion, sword).name << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(19): error C2678: 이항 '>': 왼쪽 피연산자로 'const T' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
        with
        [
            T=Item
        ]
main.cpp(10): note: 'bool Item::operator >(const Item &)'일 수 있습니다.
main.cpp(19): note: 'bool Item::operator >(const Item &)': 'this' 포인터를 'const T'에서 'Item &'(으)로 변환할 수 없습니다.
        with
        [
            T=Item
        ]
main.cpp(19): note: 변환하면서 한정자가 손실됩니다.
...
```

같은 C2678이지만 이번에는 바로 아래 `note`가 원인을 알려 줍니다. `Item::operator >`를 찾기는 했는데, 템플릿 안의 `a`는 `const Item&`이고 `const`가 아닌 멤버 함수는 `const` 객체에서 부를 수 없어서 쓰지 못했다는 뜻입니다. "한정자가 손실됩니다"의 한정자가 `const`입니다.

**`<`도 함께 만들기**

`>`를 만들었다고 `<`가 따라 생기지는 않습니다. 연산자마다 따로 정의합니다. 한쪽을 만들어 두면 다른 쪽은 그것을 이용해 한 줄로 쓸 수 있습니다. `a > b`는 `b < a`와 같기 때문입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator<(const Item& other) const
    {
        return price < other.price;
    }

    bool operator>(const Item& other) const
    {
        return other < *this;
    }
};

template <typename T>
const T& MaxValue(const T& a, const T& b)
{
    return (a > b) ? a : b;
}

template <typename T>
const T& MinValue(const T& a, const T& b)
{
    return (a < b) ? a : b;
}

int main()
{
    Item potion{ "Potion", 50 };
    Item elixir{ "Elixir", 200 };
    Item sword{ "Sword", 300 };

    cout << "가장 비싼 것: " << MaxValue(MaxValue(potion, elixir), sword).name << endl;
    cout << "가장 싼 것: " << MinValue(MinValue(potion, elixir), sword).name << endl;
    return 0;
}
```

**실행 결과**

```text
가장 비싼 것: Sword
가장 싼 것: Potion
```

- `operator>` 안의 `*this`는 왼쪽 피연산자 자신입니다. `other < *this`는 "오른쪽 것이 나보다 작은가"이고, 이것이 곧 "내가 오른쪽 것보다 큰가"입니다.
- 비교 기준은 `operator<` 한 곳에만 적혀 있습니다. 기준을 이름순으로 바꾸려면 그 한 줄만 고치면 `>`도 함께 바뀝니다.
- 표준 라이브러리에서 원소의 순서를 따지는 기능은 대부분 `<`로 비교합니다. 직접 만든 타입에 비교 연산자를 하나만 만든다면 `<`를 만듭니다.

### 17-8 `==`와 `!=`

좌표를 나타내는 `Vec2`는 "같은 위치인가"를 자주 묻습니다. `==`를 정의하지 않으면 `a.x == b.x && a.y == b.y`를 매번 써야 합니다.

```cpp
bool operator==(const Vec2& other) const
{
    return x == other.x && y == other.y;
}

bool operator!=(const Vec2& other) const
{
    return !(*this == other);
}
```

`!=`는 `==`의 결과를 뒤집어 정의합니다. 두 연산자가 서로 어긋날 수 없게 하기 위해서입니다. 멤버가 늘어나 `==`를 고쳐도 `!=`는 그대로 맞습니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    bool operator==(const Vec2& other) const
    {
        return x == other.x && y == other.y;
    }

    bool operator!=(const Vec2& other) const
    {
        return !(*this == other);
    }
};

int main()
{
    Vec2 player{ 3, 2 };
    Vec2 chest{ 3, 2 };
    Vec2 door{ 5, 0 };

    cout << boolalpha;
    cout << "player == chest: " << (player == chest) << endl;
    cout << "player == door: " << (player == door) << endl;
    cout << "player != door: " << (player != door) << endl;
    return 0;
}
```

**실행 결과**

```text
player == chest: true
player == door: false
player != door: true
```

- `player`와 `chest`는 서로 다른 변수이지만 `x`와 `y`가 모두 같으므로 `==`가 참입니다. 주소가 아니라 내용을 비교하도록 정의했기 때문입니다.
- `!(*this == other)`의 `*this == other`는 바로 위의 `operator==`를 부릅니다.

`!=`가 있으면 "도착할 때까지 이동"을 조건식 하나로 쓸 수 있습니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    bool operator==(const Vec2& other) const
    {
        return x == other.x && y == other.y;
    }

    bool operator!=(const Vec2& other) const
    {
        return !(*this == other);
    }
};

int main()
{
    Vec2 pos{ 0, 0 };
    Vec2 goal{ 3, 2 };
    int steps = 0;

    while (pos != goal)
    {
        if (pos.x < goal.x)
        {
            pos.x++;
        }
        else
        {
            pos.y++;
        }
        steps++;
        cout << steps << "걸음: (" << pos.x << ", " << pos.y << ")" << endl;
    }

    cout << "도착" << endl;
    return 0;
}
```

**실행 결과**

```text
1걸음: (1, 0)
2걸음: (2, 0)
3걸음: (3, 0)
4걸음: (3, 1)
5걸음: (3, 2)
도착
```

`while (pos != goal)`은 "위치가 목표와 다른 동안"으로 읽힙니다. 연산자를 정의해 두면 직접 만든 타입도 `int`를 다루듯이 쓸 수 있습니다.

### 17-9 `+`, `-`, `+=`

좌표에 방향을 더해 새 위치를 구하는 계산은 `x`끼리, `y`끼리 더하는 일입니다. 산술 연산자도 같은 방법으로 정의합니다.

```cpp
Vec2 operator+(const Vec2& other) const
{
    return Vec2{ x + other.x, y + other.y };
}
```

`a + b`는 `a`도 `b`도 바꾸지 않고 새 값을 만들어 냅니다. `int`의 `3 + 4`가 3도 4도 바꾸지 않고 7을 만드는 것과 같습니다. 그래서 `operator+`는 `const` 멤버 함수이고, 반환 타입은 참조가 아닌 `Vec2` 값입니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    Vec2 operator+(const Vec2& other) const
    {
        return Vec2{ x + other.x, y + other.y };
    }

    Vec2 operator-(const Vec2& other) const
    {
        return Vec2{ x - other.x, y - other.y };
    }
};

int main()
{
    Vec2 pos{ 3, 2 };
    Vec2 right{ 1, 0 };
    Vec2 down{ 0, 1 };

    Vec2 next = pos + right;
    Vec2 diagonal = pos + right + down;
    Vec2 back = pos - right;

    cout << "pos: (" << pos.x << ", " << pos.y << ")" << endl;
    cout << "next: (" << next.x << ", " << next.y << ")" << endl;
    cout << "diagonal: (" << diagonal.x << ", " << diagonal.y << ")" << endl;
    cout << "back: (" << back.x << ", " << back.y << ")" << endl;
    return 0;
}
```

**실행 결과**

```text
pos: (3, 2)
next: (4, 2)
diagonal: (4, 3)
back: (2, 2)
```

- `pos + right`는 `pos.operator+(right)`이고, 결과인 새 `Vec2`가 `next`에 들어갑니다. `pos`는 `(3, 2)` 그대로입니다.
- `pos + right + down`은 왼쪽부터 계산됩니다. `pos + right`가 만든 `(4, 2)`에 다시 `+ down`이 호출됩니다. 결과가 `Vec2` 값이기 때문에 이렇게 이어 쓸 수 있습니다.

**`+=`와 정수 곱**

`pos += dir`은 `pos` 자신을 바꿉니다. 그래서 `operator+=`는 `const`가 아니고, 바뀐 자신을 `*this`로 돌려줍니다. 반환 타입은 `Vec2&`입니다.

방향에 칸 수를 곱하는 `dir * 3`은 오른쪽 피연산자가 `Vec2`가 아니라 `int`입니다. 연산자 함수의 매개변수 타입은 자유롭게 정할 수 있습니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    Vec2 operator+(const Vec2& other) const
    {
        return Vec2{ x + other.x, y + other.y };
    }

    Vec2& operator+=(const Vec2& other)
    {
        x += other.x;
        y += other.y;
        return *this;
    }

    Vec2 operator*(int scale) const
    {
        return Vec2{ x * scale, y * scale };
    }
};

int main()
{
    Vec2 pos{ 0, 0 };
    Vec2 right{ 1, 0 };
    Vec2 down{ 0, 1 };

    pos += right;
    cout << "pos += right 뒤: (" << pos.x << ", " << pos.y << ")" << endl;

    pos += down * 3;
    cout << "pos += down * 3 뒤: (" << pos.x << ", " << pos.y << ")" << endl;

    Vec2 dash = right * 5;
    cout << "dash: (" << dash.x << ", " << dash.y << ")" << endl;
    cout << "right: (" << right.x << ", " << right.y << ")" << endl;
    return 0;
}
```

**실행 결과**

```text
pos += right 뒤: (1, 0)
pos += down * 3 뒤: (1, 3)
dash: (5, 0)
right: (1, 0)
```

- `pos += right;`는 `pos.operator+=(right)`입니다. `pos`의 `x`와 `y`가 직접 바뀝니다.
- `down * 3`은 `down.operator*(3)`으로 `(0, 3)`을 만들고, 그 값이 `pos`에 더해집니다. 연산자 우선순위는 기본 타입과 같아서 `*`가 `+=`보다 먼저 계산됩니다. 오버로딩으로 우선순위를 바꿀 수는 없습니다.
- `right * 5`는 새 값을 만들 뿐이므로 `right`는 `(1, 0)` 그대로입니다.

| 연산자 | 하는 일 | `const` | 반환 타입 | 반환하는 것 |
|---|---|---|---|---|
| `a + b` | 새 값을 만듦 | 붙임 | `Vec2` | 계산한 새 값 |
| `a += b` | `a`를 바꿈 | 붙이지 않음 | `Vec2&` | `*this` |
| `a == b` | 비교함 | 붙임 | `bool` | 참 또는 거짓 |

`+`를 만들어도 `+=`가 생기지 않고, `+=`를 만들어도 `+`가 생기지 않습니다. 둘 다 쓰려면 둘 다 정의합니다.

**왼쪽 피연산자가 내 타입이 아닐 때**

멤버 연산자 함수는 왼쪽 피연산자가 그 타입일 때만 불립니다. `right * 5`는 `right.operator*(5)`가 되지만, `5 * right`는 왼쪽이 `int`라서 부를 멤버 함수가 없습니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    Vec2 operator*(int scale) const
    {
        return Vec2{ x * scale, y * scale };
    }
};

int main()
{
    Vec2 right{ 1, 0 };

    Vec2 dash = 5 * right;
    cout << dash.x << ", " << dash.y << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(19): error C2677: 이항 '*': 'Vec2' 형식을 사용하는 전역 연산자가 없거나 허용되는 변환이 없습니다.
```

메시지의 "전역 연산자"는 클래스 밖에 정의한 연산자 함수를 가리킵니다. 왼쪽이 `int`이고 오른쪽이 `Vec2`인 `*`는 멤버 함수로 만들 수 없으므로, 클래스 밖에 그런 함수가 있는지 찾았는데 없었다는 뜻입니다.

### 17-10 `<<`로 출력하기

**멤버가 아닌 연산자 함수**

연산자 함수는 클래스 밖에 일반 함수로도 만들 수 있습니다. 이때는 호출하는 객체가 없으므로 왼쪽 피연산자와 오른쪽 피연산자를 모두 매개변수로 받습니다.

| 만드는 곳 | 정의 | `a * b`가 바뀌는 모양 |
|---|---|---|
| 멤버 함수 | `Vec2 Vec2::operator*(int scale) const` | `a.operator*(b)` |
| 멤버가 아닌 함수 | `Vec2 operator*(int scale, const Vec2& v)` | `operator*(a, b)` |

`5 * right`는 멤버가 아닌 함수로 만들면 됩니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    Vec2 operator*(int scale) const
    {
        return Vec2{ x * scale, y * scale };
    }
};

Vec2 operator*(int scale, const Vec2& v)
{
    return v * scale;
}

int main()
{
    Vec2 right{ 1, 0 };

    Vec2 a = right * 5;
    Vec2 b = 5 * right;
    cout << "right * 5: " << a.x << ", " << a.y << endl;
    cout << "5 * right: " << b.x << ", " << b.y << endl;
    return 0;
}
```

**실행 결과**

```text
right * 5: 5, 0
5 * right: 5, 0
```

- `right * 5`는 멤버 함수 `right.operator*(5)`로, `5 * right`는 클래스 밖의 `operator*(5, right)`로 연결됩니다.
- 바깥 함수는 순서만 바꿔 멤버 함수를 부릅니다. 계산식은 한 곳에만 있습니다.

**`cout << pos` 만들기**

지금까지 `Vec2`를 출력할 때마다 `"(" << pos.x << ", " << pos.y << ")"`를 적었습니다. `cout << pos`로 쓰고 싶다면 `<<`를 정의하면 됩니다.

`cout << pos`에서 왼쪽 피연산자는 `cout`이고 오른쪽 피연산자가 `pos`입니다. 왼쪽이 `Vec2`가 아니므로 `Vec2`의 멤버 함수로는 만들 수 없습니다. `cout`의 타입은 표준 라이브러리의 `ostream` 클래스인데, 표준 라이브러리 클래스에 멤버 함수를 추가할 수도 없습니다. 그래서 `<<`는 **멤버가 아닌 함수**로 만듭니다.

```cpp
ostream& operator<<(ostream& os, const Vec2& v)
{
    os << "(" << v.x << ", " << v.y << ")";
    return os;
}
```

```text
ostream& operator<<(ostream& os, const Vec2& v)
   │                    │              └─ 오른쪽 피연산자: 출력할 값. 바꾸지 않으므로 const 참조
   │                    └──────────────── 왼쪽 피연산자: 출력 스트림. cout이 여기로 들어옴
   └───────────────────────────────────── 받은 스트림을 그대로 돌려줌
```

- `ostream`은 `cout`의 타입입니다. 스트림은 복사할 수 없고 출력하면 내부 상태가 바뀌므로 `const`가 없는 참조 `ostream&`로 받습니다.
- 함수 안에서는 `cout`이 아니라 매개변수 `os`에 출력합니다.
- 마지막에 `os`를 반환합니다. 이것이 `<<`를 이어 쓸 수 있게 해 줍니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;

    Vec2 operator+(const Vec2& other) const
    {
        return Vec2{ x + other.x, y + other.y };
    }
};

ostream& operator<<(ostream& os, const Vec2& v)
{
    os << "(" << v.x << ", " << v.y << ")";
    return os;
}

int main()
{
    Vec2 pos{ 3, 2 };
    Vec2 right{ 1, 0 };

    cout << pos << endl;
    cout << "현재 " << pos << ", 다음 " << pos + right << endl;
    return 0;
}
```

**실행 결과**

```text
(3, 2)
현재 (3, 2), 다음 (4, 2)
```

`cout << pos << endl;`은 왼쪽부터 다음 순서로 실행됩니다.

```text
cout << pos << endl;

① cout << pos          →  operator<<(cout, pos) 호출, "(3, 2)" 출력
                           반환값은 cout
② (반환된 cout) << endl →  줄 바꿈 출력
```

함수가 `os`를 반환하지 않고 `void`였다면 ①의 결과가 없어서 뒤의 `<< endl`을 붙일 수 없습니다. `cout << 10 << "점"`처럼 기본 타입을 이어 출력할 수 있는 것도 표준 라이브러리의 `<<`가 모두 스트림을 반환하기 때문입니다.

`pos + right`처럼 계산 결과를 바로 출력할 수도 있습니다. `+`가 `<<`보다 우선순위가 높아서 먼저 계산됩니다.

**`private` 멤버가 있는 클래스**

`Vec2`는 멤버가 `public`이라 바깥 함수에서 `v.x`를 읽을 수 있었습니다. 멤버가 `private`인 클래스는 사정이 다릅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
public:
    Item(const string& name, int price)
        : m_name(name), m_price(price)
    {
    }

private:
    string m_name;
    int m_price;
};

ostream& operator<<(ostream& os, const Item& item)
{
    os << item.m_name << " " << item.m_price << "G";
    return os;
}

int main()
{
    Item potion("Potion", 50);

    cout << potion << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(20): error C2248: 'Item::m_name': private 멤버('Item' 클래스에서 선언)에 액세스할 수 없습니다.
main.cpp(20): error C2248: 'Item::m_price': private 멤버('Item' 클래스에서 선언)에 액세스할 수 없습니다.
```

`operator<<`는 `Item`의 멤버 함수가 아니므로 `private` 멤버에 접근할 수 없습니다. 해결 방법은 두 가지입니다.

첫째, `public` getter를 통해 읽습니다. `GetName()`, `GetPrice()`가 이미 있는 클래스라면 이 방법이 가장 간단합니다.

```cpp
ostream& operator<<(ostream& os, const Item& item)
{
    os << item.GetName() << " " << item.GetPrice() << "G";
    return os;
}
```

둘째, 클래스가 이 함수를 **프렌드**로 지정합니다. 프렌드는 클래스가 지정한 바깥 함수에게 `private` 멤버 접근을 허용하는 것입니다. 클래스 안에 함수의 선언을 적고 맨 앞에 `friend`를 붙입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
public:
    Item(const string& name, int price)
        : m_name(name), m_price(price)
    {
    }

    friend ostream& operator<<(ostream& os, const Item& item);

private:
    string m_name;
    int m_price;
};

ostream& operator<<(ostream& os, const Item& item)
{
    os << item.m_name << " " << item.m_price << "G";
    return os;
}

int main()
{
    Item potion("Potion", 50);
    Item sword("Sword", 300);

    cout << potion << endl;
    cout << sword << endl;
    return 0;
}
```

**실행 결과**

```text
Potion 50G
Sword 300G
```

- `friend` 선언은 클래스 안에 적혀 있지만 이 함수는 멤버 함수가 아닙니다. 정의는 여전히 클래스 밖에 있고, `item.m_name`처럼 매개변수를 통해 멤버에 접근합니다.
- `friend` 선언은 `public`, `private` 어느 구역에 적어도 뜻이 같습니다.
- 누구를 프렌드로 둘지는 클래스가 정합니다. 바깥 함수가 스스로 프렌드라고 주장할 수는 없으므로 캡슐화가 깨지지 않습니다. 프렌드는 `<<`처럼 그 클래스의 일부나 다름없는 함수에만 씁니다.

**파일에도 같은 함수로**

`operator<<`의 첫 매개변수는 `ostream&`입니다. 파일에 쓰는 `ofstream`은 `ostream`의 파생 클래스이므로, 기반 클래스 참조 매개변수에 그대로 넘길 수 있습니다. `cout`용으로 만든 함수 하나로 파일에도 씁니다.

```cpp
#include <iostream>
#include <fstream>
#include <string>
using namespace std;

struct Vec2
{
    int x;
    int y;
};

ostream& operator<<(ostream& os, const Vec2& v)
{
    os << "(" << v.x << ", " << v.y << ")";
    return os;
}

int main()
{
    Vec2 pos{ 3, 2 };

    ofstream fout("pos.txt");
    fout << "저장 위치 " << pos << endl;
    fout.close();

    ifstream fin("pos.txt");
    string line;
    getline(fin, line);
    cout << "파일 내용: " << line << endl;
    return 0;
}
```

**실행 결과**

```text
파일 내용: 저장 위치 (3, 2)
```

- `fout << "저장 위치 " << pos`에서 `os`로 들어오는 것은 `cout`이 아니라 `fout`입니다. 함수 안에서 `cout` 대신 `os`에 출력해야 하는 이유입니다.
- 함수 안에서 `cout`에 직접 출력했다면 파일에는 아무것도 쓰이지 않고 화면에 나왔을 것입니다.

### 17-11 연산자 오버로딩을 쓸 때의 기준

연산자 오버로딩은 코드를 짧게 만들지만, 읽는 사람이 뜻을 짐작할 수 없으면 오히려 해가 됩니다. `pos + dir`은 누구나 좌표의 덧셈으로 읽습니다. `player + monster`는 무슨 일이 일어나는지 알 수 없습니다. 전투인지, 파티에 넣는 것인지, 능력치를 합치는 것인지 함수 본문을 열어 봐야 합니다. 이런 동작은 `player.Attack(monster)`처럼 이름 있는 함수로 만듭니다.

| 기준 | 지키는 예 | 어기는 예 |
|---|---|---|
| 기호를 보면 뜻이 떠오른다 | 좌표의 `+`, 가격 비교 `<`, 출력 `<<` | `player + monster`, `inventory - 3` |
| 기본 타입과 같은 식으로 동작한다 | `a + b`는 `a`를 바꾸지 않음 | `a + b`가 `a`를 바꿈 |
| 짝이 되는 연산자가 서로 맞는다 | `!=`는 `==`의 반대, `>`는 `<`를 뒤집은 것 | `a == b`와 `a != b`가 둘 다 참 |
| 기준이 여러 가지일 수 있으면 이름을 쓴다 | `IsCheaperThan(other)`, `HasSameName(other)` | 가격인지 이름인지 알 수 없는 `<` |

자주 오버로딩하는 연산자와 만드는 방법은 다음과 같습니다.

| 연산자 | 쓰임 | 만드는 곳 | 반환 타입 | 본문에서 다룬 곳 |
|---|---|---|---|---|
| `<`, `>` | 크기 비교, 정렬 기준 | 멤버 함수, `const` | `bool` | 17-7 |
| `==`, `!=` | 같은지 비교 | 멤버 함수, `const` | `bool` | 17-8 |
| `+`, `-`, `*` | 새 값을 만드는 계산 | 멤버 함수, `const` | 값 | 17-9 |
| `+=`, `-=` | 자신을 바꾸는 계산 | 멤버 함수 | 자신의 참조 | 17-9 |
| `<<` | 스트림 출력 | 멤버가 아닌 함수 | `ostream&` | 17-10 |

오버로딩으로 바꿀 수 없는 것도 있습니다.

- 새 기호를 만들 수 없습니다. `**`나 `<>` 같은 연산자는 정의할 수 없습니다.
- 우선순위와 피연산자의 개수는 바뀌지 않습니다. `*`는 언제나 `+`보다 먼저 계산됩니다.
- `int + int`처럼 기본 타입끼리의 연산은 다시 정의할 수 없습니다. 피연산자 가운데 하나는 직접 만든 타입이어야 합니다.

대입 연산자 `operator=`는 Chapter 22에서, 인덱스 연산자 `operator[]`는 Chapter 23에서 다룹니다.

### 17-12 클래스 템플릿

타입만 다른 중복은 클래스에서도 생깁니다. 정수 하나를 담는 `IntBox`와 문자열 하나를 담는 `StringBox`를 만들면 멤버 변수의 타입만 다르고 나머지는 똑같습니다. **클래스 템플릿**은 타입 자리를 비워 둔 클래스의 틀입니다. 함수 템플릿과 똑같이 `template <typename T>`를 클래스 앞에 붙이고, 멤버 변수와 멤버 함수에서 `T`를 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
class Box
{
public:
    Box(const T& value)
        : m_value(value)
    {
    }

    const T& Get() const
    {
        return m_value;
    }

    void Set(const T& value)
    {
        m_value = value;
    }

private:
    T m_value;
};

int main()
{
    Box<int> gold(500);
    Box<string> owner("Arin");
    Box<double> rate(1.5);

    cout << gold.Get() << endl;
    cout << owner.Get() << endl;
    cout << rate.Get() << endl;

    gold.Set(gold.Get() + 300);
    owner.Set("Bora");
    cout << owner.Get() << "의 골드: " << gold.Get() << endl;
    return 0;
}
```

**실행 결과**

```text
500
Arin
1.5
Bora의 골드: 800
```

- `Box<int>`는 "`T`를 `int`로 채운 `Box`"입니다. 컴파일러는 `T m_value;`를 `int m_value;`로, `const T& Get() const`를 `const int& Get() const`로 바꾼 클래스를 만들어 냅니다. 클래스 템플릿의 인스턴스화입니다.
- `Box<string>`, `Box<double>`도 같은 방식으로 각각 만들어집니다.
- 객체를 만들 때 이름 옆 `< >` 안에 타입을 적습니다. 함수 템플릿은 인자에서 `T`를 추론했지만, 클래스 템플릿은 타입을 적는 것이 기본입니다.

`Box`만으로는 타입이 아닙니다. `Box<int>`처럼 템플릿 인자까지 적어야 타입이 됩니다. 그리고 `Box<int>`와 `Box<string>`은 이름의 앞부분만 같을 뿐 서로 관계없는 별개의 클래스입니다. `Box<int>` 변수에 `Box<string>` 객체를 대입할 수 없습니다.

타입마다 다른 클래스가 만들어진다는 것은 크기로 확인할 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
class Box
{
public:
    Box(const T& value)
        : m_value(value)
    {
    }

private:
    T m_value;
};

int main()
{
    cout << "Box<char>: " << sizeof(Box<char>) << "바이트" << endl;
    cout << "Box<int>: " << sizeof(Box<int>) << "바이트" << endl;
    cout << "Box<double>: " << sizeof(Box<double>) << "바이트" << endl;
    return 0;
}
```

**실행 결과**

```text
Box<char>: 1바이트
Box<int>: 4바이트
Box<double>: 8바이트
```

멤버 변수가 `T m_value` 하나뿐이므로 객체의 크기는 `T`의 크기와 같습니다. 템플릿을 썼다고 객체에 덧붙는 것은 없습니다.

Chapter 06부터 써 온 `vector<int>`, `vector<string>`의 `< >`가 바로 이것입니다. `vector`는 표준 라이브러리에 들어 있는 클래스 템플릿이고, `vector<int>`는 원소 타입 `T`를 `int`로 채운 클래스입니다. `unique_ptr<Monster>`, `array<int, 5>`도 클래스 템플릿입니다.

| 지금까지 쓴 것 | 템플릿 | 템플릿 인자 |
|---|---|---|
| `vector<int>` | `vector` | `int` |
| `vector<string>` | `vector` | `string` |
| `unique_ptr<Monster>` | `unique_ptr` | `Monster` |
| `array<int, 5>` | `array` | `int`, `5` |

### 17-13 클래스 템플릿 만들기

쓸모 있는 클래스 템플릿을 하나 만듭니다. **스택**은 나중에 넣은 것을 먼저 꺼내는 자료 구조입니다. 접시를 쌓아 두고 맨 위 접시부터 꺼내는 것과 같습니다. 되돌리기 기능이 대표적인 쓰임입니다. 가장 최근에 한 일부터 거꾸로 취소하기 때문입니다.

```text
Push(3)     Push(-1)    Push(5)     Pop()       Top()
                        ┌────┐
            ┌────┐      │  5 │      ┌────┐      ┌────┐
┌────┐      │ -1 │      │ -1 │      │ -1 │      │ -1 │ ◀ 맨 위: -1
│  3 │      │  3 │      │  3 │      │  3 │      │  3 │
└────┘      └────┘      └────┘      └────┘      └────┘
```

`Stack<T>`는 `vector<T>`를 멤버로 가지고, 벡터의 맨 뒤를 스택의 맨 위로 씁니다.

| 멤버 함수 | 하는 일 | 벡터에서 쓰는 것 |
|---|---|---|
| `Push(value)` | 맨 위에 넣음 | `push_back` |
| `Pop()` | 맨 위 것을 버림 | `pop_back` |
| `Top()` | 맨 위 것을 읽음 | `back` |
| `IsEmpty()` | 비었는지 확인 | `empty` |
| `Size()` | 들어 있는 개수 | `size` |

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename T>
class Stack
{
public:
    void Push(const T& value)
    {
        m_items.push_back(value);
    }

    void Pop()
    {
        if (!m_items.empty())
        {
            m_items.pop_back();
        }
    }

    const T& Top() const
    {
        return m_items.back();
    }

    bool IsEmpty() const
    {
        return m_items.empty();
    }

    int Size() const
    {
        return static_cast<int>(m_items.size());
    }

private:
    vector<T> m_items;
};

int main()
{
    Stack<int> moves;
    int x = 0;

    int inputs[3] = { 3, -1, 5 };
    for (int move : inputs)
    {
        x += move;
        moves.Push(move);
        cout << move << "칸 이동, 위치 " << x << endl;
    }

    cout << "기록 " << moves.Size() << "개" << endl;

    while (!moves.IsEmpty())
    {
        int last = moves.Top();
        moves.Pop();
        x -= last;
        cout << last << "칸 이동을 되돌림, 위치 " << x << endl;
    }
    return 0;
}
```

**실행 결과**

```text
3칸 이동, 위치 3
-1칸 이동, 위치 2
5칸 이동, 위치 7
기록 3개
5칸 이동을 되돌림, 위치 2
-1칸 이동을 되돌림, 위치 3
3칸 이동을 되돌림, 위치 0
```

- 이동할 때마다 이동량을 `Push`합니다. 되돌릴 때는 `Top`으로 가장 최근 이동량을 읽고 `Pop`으로 버린 뒤, 그만큼 반대로 움직입니다.
- 넣은 순서는 3, -1, 5이고 꺼낸 순서는 5, -1, 3입니다.
- 멤버 변수 `vector<T> m_items`는 `Stack<int>`에서 `vector<int>`가 됩니다. 클래스 템플릿 안에서 다른 클래스 템플릿에 `T`를 넘겨 쓴 것입니다.
- `Top`은 비어 있는 스택에서 부르면 안 됩니다. 부르기 전에 `IsEmpty`로 확인합니다. `Pop`은 비어 있으면 아무 일도 하지 않게 만들었습니다.

같은 템플릿을 `string`으로 쓰면 메시지 기록이 됩니다. `Stack` 클래스는 위와 같고 `main`만 다릅니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename T>
class Stack
{
public:
    void Push(const T& value)
    {
        m_items.push_back(value);
    }

    void Pop()
    {
        if (!m_items.empty())
        {
            m_items.pop_back();
        }
    }

    const T& Top() const
    {
        return m_items.back();
    }

    bool IsEmpty() const
    {
        return m_items.empty();
    }

    int Size() const
    {
        return static_cast<int>(m_items.size());
    }

private:
    vector<T> m_items;
};

int main()
{
    Stack<string> log;

    log.Push("Arin의 공격! Slime에게 15 피해");
    log.Push("Slime의 공격! Arin에게 5 피해");
    log.Push("Arin의 공격! Slime에게 15 피해");
    log.Push("Slime을 쓰러뜨렸다");

    cout << "최근 메시지부터 " << log.Size() << "개" << endl;
    while (!log.IsEmpty())
    {
        cout << "- " << log.Top() << endl;
        log.Pop();
    }
    return 0;
}
```

**실행 결과**

```text
최근 메시지부터 4개
- Slime을 쓰러뜨렸다
- Arin의 공격! Slime에게 15 피해
- Slime의 공격! Arin에게 5 피해
- Arin의 공격! Slime에게 15 피해
```

`Stack<int>`와 `Stack<string>`을 위해 클래스를 두 번 만들지 않았습니다. `Stack<Vec2>`, `Stack<Item>`도 그대로 됩니다. `Stack`이 `T`에 요구하는 것은 벡터에 넣을 수 있도록 복사가 된다는 것뿐입니다.

### 17-14 멤버 함수를 클래스 밖에 정의하기

Chapter 11에서 멤버 함수의 선언은 클래스 안에 두고 정의는 `void Player::TakeDamage(int amount)`처럼 클래스 밖에 적었습니다. 클래스 템플릿도 그렇게 할 수 있지만 적는 모양이 조금 깁니다.

```cpp
template <typename T>
void Stack<T>::Push(const T& value)
{
    m_items.push_back(value);
}
```

```text
template <typename T>            ← 정의마다 다시 적음
void Stack<T>::Push(const T& value)
       │
       └─ 클래스 이름은 Stack이 아니라 Stack<T>
```

- 클래스 밖에서는 `T`가 무엇인지 알 수 없으므로, 멤버 함수 정의마다 `template <typename T>`를 다시 적습니다.
- `Stack`은 타입이 아니라 템플릿 이름입니다. 범위 지정 연산자 `::` 앞에는 `Stack<T>`를 적습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

template <typename T>
class Stack
{
public:
    void Push(const T& value);
    void Pop();
    const T& Top() const;
    bool IsEmpty() const;

private:
    vector<T> m_items;
};

template <typename T>
void Stack<T>::Push(const T& value)
{
    m_items.push_back(value);
}

template <typename T>
void Stack<T>::Pop()
{
    if (!m_items.empty())
    {
        m_items.pop_back();
    }
}

template <typename T>
const T& Stack<T>::Top() const
{
    return m_items.back();
}

template <typename T>
bool Stack<T>::IsEmpty() const
{
    return m_items.empty();
}

int main()
{
    Stack<int> damage;
    damage.Push(15);
    damage.Push(22);

    cout << damage.Top() << endl;
    damage.Pop();
    cout << damage.Top() << endl;
    return 0;
}
```

**실행 결과**

```text
22
15
```

**정의를 `.cpp` 파일로 옮기면**

일반 클래스는 선언을 `Player.h`에, 정의를 `Player.cpp`에 두었습니다. 같은 방식으로 `Stack`을 나눠 봅니다.

```cpp
// Stack.h
#pragma once
#include <vector>

template <typename T>
class Stack
{
public:
    void Push(const T& value);
    void Pop();
    const T& Top() const;
    bool IsEmpty() const;

private:
    std::vector<T> m_items;
};
```

```cpp
// Stack.cpp
#include "Stack.h"

template <typename T>
void Stack<T>::Push(const T& value)
{
    m_items.push_back(value);
}

template <typename T>
void Stack<T>::Pop()
{
    if (!m_items.empty())
    {
        m_items.pop_back();
    }
}

template <typename T>
const T& Stack<T>::Top() const
{
    return m_items.back();
}

template <typename T>
bool Stack<T>::IsEmpty() const
{
    return m_items.empty();
}
```

```cpp
// main.cpp
#include <iostream>
#include "Stack.h"
using namespace std;

int main()
{
    Stack<int> damage;
    damage.Push(15);
    damage.Push(22);

    cout << damage.Top() << endl;
    damage.Pop();
    cout << damage.Top() << endl;
    return 0;
}
```

**빌드 결과**

```text
main.obj : error LNK2019: "public: void __cdecl Stack<int>::Push(int const &)" (?Push@?$Stack@H@@QEAAXAEBH@Z)main 함수에서 참조되는 확인할 수 없는 외부 기호
main.obj : error LNK2019: "public: void __cdecl Stack<int>::Pop(void)" (?Pop@?$Stack@H@@QEAAXXZ)main 함수에서 참조되는 확인할 수 없는 외부 기호
main.obj : error LNK2019: "public: int const & __cdecl Stack<int>::Top(void)const " (?Top@?$Stack@H@@QEBAAEBHXZ)main 함수에서 참조되는 확인할 수 없는 외부 기호
a.exe : fatal error LNK1120: 3개의 확인할 수 없는 외부 참조입니다.
```

컴파일 오류는 없고 링크 단계에서 LNK2019가 납니다. `main.cpp`가 부른 `Stack<int>::Push`, `Pop`, `Top`의 본체를 어디에서도 찾지 못했다는 뜻입니다. `Stack.cpp`에 정의를 다 적었는데 왜 없는지는 파일별로 컴파일 과정을 따라가 보면 알 수 있습니다.

```text
Stack.cpp를 컴파일할 때
  - 템플릿 정의는 보임
  - 그런데 이 파일 안에는 Stack<int>를 쓰는 코드가 없음
  → 인스턴스화할 타입이 없으므로 함수를 하나도 만들지 않음

main.cpp를 컴파일할 때
  - Stack<int>를 씀. Push, Pop, Top이 필요함
  - 그런데 Stack.h에는 선언만 있고 본문이 없음
  → 함수를 만들 수 없어 "다른 파일에 있겠지" 하고 호출만 남김

링크할 때
  - Stack<int>::Push를 찾았으나 어느 파일에도 없음 → LNK2019
```

템플릿은 틀일 뿐이고, 실제 함수는 타입이 정해지는 순간 만들어집니다. 타입이 정해지는 곳은 `main.cpp`인데, 그 자리에서 컴파일러가 함수를 만들려면 본문이 보여야 합니다. 일반 함수는 선언만 보고 호출해도 링커가 다른 파일의 본체와 이어 주지만, 템플릿은 쓰는 파일에서 본문이 보이지 않으면 본체 자체가 생기지 않습니다.

**규칙: 템플릿은 헤더에 전부 둔다**

템플릿은 선언과 정의를 모두 헤더 파일에 둡니다. `Stack.cpp`는 만들지 않습니다.

```cpp
// Stack.h
#pragma once
#include <vector>

template <typename T>
class Stack
{
public:
    void Push(const T& value);
    void Pop();
    const T& Top() const;
    bool IsEmpty() const;

private:
    std::vector<T> m_items;
};

template <typename T>
void Stack<T>::Push(const T& value)
{
    m_items.push_back(value);
}

template <typename T>
void Stack<T>::Pop()
{
    if (!m_items.empty())
    {
        m_items.pop_back();
    }
}

template <typename T>
const T& Stack<T>::Top() const
{
    return m_items.back();
}

template <typename T>
bool Stack<T>::IsEmpty() const
{
    return m_items.empty();
}
```

```cpp
// main.cpp
#include <iostream>
#include <string>
#include "Stack.h"
using namespace std;

int main()
{
    Stack<int> damage;
    damage.Push(15);
    damage.Push(22);
    cout << damage.Top() << endl;

    Stack<string> names;
    names.Push("Arin");
    names.Push("Bora");
    cout << names.Top() << endl;
    return 0;
}
```

**실행 결과**

```text
22
Bora
```

- `main.cpp`가 `Stack.h`를 포함하면 선언과 정의가 모두 보입니다. `Stack<int>`와 `Stack<string>`에 필요한 함수가 `main.cpp`를 컴파일할 때 만들어집니다.
- 헤더에서는 `using namespace std;`를 쓰지 않고 `std::vector`처럼 `std::`를 붙입니다. 헤더에 그 줄을 쓰면 헤더를 포함하는 모든 파일에 영향을 주기 때문입니다.
- 일반 함수의 정의를 헤더에 두면 여러 `.cpp`가 포함할 때 같은 함수가 중복되어 링크 오류가 나지만, 템플릿은 여러 파일에서 같은 타입으로 인스턴스화되어도 링커가 하나로 합쳐 줍니다.
- 멤버 함수를 17-13처럼 클래스 안에 정의해도 됩니다. 어느 쪽이든 헤더 안에 있으면 됩니다.

| 종류 | 선언 | 정의 |
|---|---|---|
| 일반 클래스 `Player` | `Player.h` | `Player.cpp` |
| 클래스 템플릿 `Stack<T>` | `Stack.h` | `Stack.h` |
| 일반 함수 | 헤더 | `.cpp` |
| 함수 템플릿 `MaxValue` | 헤더 | 헤더 |

`<vector>`, `<string>` 같은 표준 헤더가 선언만이 아니라 구현 전체를 담고 있는 것도 같은 이유입니다.

### 17-15 타입 매개변수 여러 개와 값 매개변수

**타입 매개변수 여러 개**

타입 매개변수는 쉼표로 나눠 여러 개 둘 수 있습니다. 이름과 값을 묶는 구조체를 템플릿으로 만들면 이름의 타입과 값의 타입을 따로 고를 수 있습니다. `struct`에도 `class`와 똑같이 `template`을 붙입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename K, typename V>
struct Entry
{
    K key;
    V value;
};

int main()
{
    Entry<string, int> price{ "Potion", 50 };
    Entry<int, string> slot{ 1, "Sword" };
    Entry<string, double> rate{ "Critical", 0.2 };

    cout << price.key << " -> " << price.value << endl;
    cout << slot.key << " -> " << slot.value << endl;
    cout << rate.key << " -> " << rate.value << endl;

    vector<Entry<string, int>> shop;
    shop.push_back(Entry<string, int>{ "Potion", 50 });
    shop.push_back(Entry<string, int>{ "Elixir", 200 });
    shop.push_back(Entry<string, int>{ "Sword", 300 });

    int total = 0;
    for (const Entry<string, int>& e : shop)
    {
        total += e.value;
    }
    cout << "상점 물건 " << shop.size() << "개, 가격 합계 " << total << endl;
    return 0;
}
```

**실행 결과**

```text
Potion -> 50
1 -> Sword
Critical -> 0.2
상점 물건 3개, 가격 합계 550
```

- `Entry<string, int>`에서 `K`는 `string`, `V`는 `int`입니다. 템플릿 인자는 선언한 순서대로 채워집니다.
- `Entry<string, int>`와 `Entry<int, string>`은 순서만 바뀌었어도 서로 다른 타입입니다.
- `vector<Entry<string, int>>`처럼 템플릿 인자 자리에 또 다른 템플릿으로 만든 타입을 넣을 수 있습니다.

**값을 받는 매개변수**

템플릿 매개변수는 타입만이 아니라 정수 값도 받을 수 있습니다. `typename` 대신 `int`처럼 값의 타입을 적습니다.

```cpp
template <typename T, int N>
class FixedArray
{
private:
    T m_data[N]{};
};
```

`FixedArray<int, 5>`라고 쓰면 `T`는 `int`, `N`은 `5`로 채워져 멤버가 `int m_data[5]{};`인 클래스가 만들어집니다. 배열의 크기가 타입의 일부가 되는 것입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T, int N>
class FixedArray
{
public:
    int Size() const
    {
        return N;
    }

    bool Set(int index, const T& value)
    {
        if (index < 0 || index >= N)
        {
            return false;
        }
        m_data[index] = value;
        return true;
    }

    bool Get(int index, T& out) const
    {
        if (index < 0 || index >= N)
        {
            return false;
        }
        out = m_data[index];
        return true;
    }

private:
    T m_data[N]{};
};

int main()
{
    FixedArray<int, 3> potions;
    FixedArray<string, 2> party;

    potions.Set(0, 5);
    potions.Set(2, 1);
    party.Set(0, "Arin");
    party.Set(1, "Bora");

    for (int i = 0; i < potions.Size(); i++)
    {
        int count = 0;
        potions.Get(i, count);
        cout << "포션 칸 " << i << ": " << count << "개" << endl;
    }

    if (!potions.Set(3, 9))
    {
        cout << "3번 칸은 없습니다" << endl;
    }

    string name;
    if (party.Get(1, name))
    {
        cout << "파티 1번: " << name << endl;
    }

    cout << "FixedArray<int, 3>: " << sizeof(FixedArray<int, 3>) << "바이트" << endl;
    cout << "FixedArray<int, 10>: " << sizeof(FixedArray<int, 10>) << "바이트" << endl;
    return 0;
}
```

**실행 결과**

```text
포션 칸 0: 5개
포션 칸 1: 0개
포션 칸 2: 1개
3번 칸은 없습니다
파티 1번: Bora
FixedArray<int, 3>: 12바이트
FixedArray<int, 10>: 40바이트
```

- `Size()`는 멤버 변수 없이 `N`을 그대로 반환합니다. `N`은 컴파일할 때 정해진 값이라 객체 안에 저장할 필요가 없습니다.
- `Set`과 `Get`은 인덱스가 0 이상 `N` 미만인지 검사하고, 범위 밖이면 아무것도 하지 않고 `false`를 반환합니다. 일반 배열은 범위 밖 인덱스를 막아 주지 않았습니다.
- `T m_data[N]{};`의 `{}`는 모든 칸을 0에 해당하는 값으로 초기화합니다. 값을 넣지 않은 1번 칸이 0으로 나옵니다.
- 객체 크기는 `int` 3개인 12바이트, `int` 10개인 40바이트입니다. 크기 정보를 따로 들고 있지 않으므로 일반 배열과 크기가 같습니다.
- `FixedArray<int, 3>`과 `FixedArray<int, 10>`은 서로 다른 타입입니다.

값 매개변수에는 컴파일할 때 값이 정해지는 상수만 넣을 수 있습니다. 리터럴이나 `const`, `constexpr` 상수는 되고, 실행 중에 값이 정해지는 변수는 안 됩니다.

```cpp
#include <iostream>
using namespace std;

template <typename T, int N>
class FixedArray
{
public:
    int Size() const
    {
        return N;
    }

private:
    T m_data[N]{};
};

int main()
{
    int count = 3;

    FixedArray<int, count> slots;
    cout << slots.Size() << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(21): error C2971: 'FixedArray': 템플릿 인수 'N': 'count': 비정적 저장 기간을 사용하는 변수는 비형식 인수로 사용할 수 없습니다.
```

메시지의 "비정적 저장 기간을 사용하는 변수"는 `count` 같은 일반 지역 변수를 가리키고, "비형식 인수"는 타입이 아닌 템플릿 인자, 곧 값 매개변수에 넣는 인자를 가리킵니다. 일반 변수의 값은 실행 중에 정해지므로 템플릿 인자로 쓸 수 없습니다. `const int Count = 3;` 또는 `constexpr int Count = 3;`으로 바꾸면 컴파일됩니다. 실행 중에 크기가 정해져야 한다면 `vector`를 씁니다.

Chapter 06에서 쓴 `array<int, 5>`가 이 모양의 클래스 템플릿입니다. 첫 번째 인자가 원소의 타입, 두 번째 인자가 원소의 개수입니다. `array`가 자기 크기를 알고 `size()`를 제공하면서도 일반 배열과 크기가 같은 이유를 `FixedArray`에서 확인했습니다.

### 17-16 `pair`

값 두 개를 묶는 일은 매우 흔해서 표준 라이브러리에 클래스 템플릿이 준비되어 있습니다. `pair`는 타입 매개변수가 두 개이고 멤버 변수가 `first`와 `second` 두 개인 구조체입니다. 17-15의 `Entry<K, V>`에서 멤버 이름만 바뀐 모양입니다. `<utility>` 헤더에 있습니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

int main()
{
    pair<string, int> best("Arin", 120);
    cout << best.first << " HP " << best.second << endl;

    best.second -= 30;
    cout << best.first << " HP " << best.second << endl;

    pair<string, int> rival = make_pair("Bora", 90);
    cout << rival.first << " HP " << rival.second << endl;

    pair<int, int> pos{ 3, 2 };
    cout << "위치 (" << pos.first << ", " << pos.second << ")" << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120
Arin HP 90
Bora HP 90
위치 (3, 2)
```

- `pair<string, int>`는 첫 번째 값이 `string`, 두 번째 값이 `int`인 쌍입니다.
- `first`와 `second`는 `public` 멤버 변수입니다. 함수가 아니므로 괄호 없이 읽고 씁니다.
- `make_pair(a, b)`는 두 값으로 `pair`를 만들어 돌려주는 함수 템플릿입니다.
- 두 타입이 같아도 됩니다. `pair<int, int>`는 좌표나 범위를 잠깐 묶을 때 씁니다.

**비교**

`pair`에는 `==`와 `<`가 미리 정의되어 있습니다. `==`는 두 멤버가 모두 같을 때 참입니다. `<`는 `first`를 먼저 비교하고, `first`가 같을 때만 `second`를 비교합니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

int main()
{
    pair<int, string> a(120, "Arin");
    pair<int, string> b(90, "Bora");
    pair<int, string> c(120, "Cara");
    pair<int, string> d(120, "Arin");

    cout << boolalpha;
    cout << "a == d: " << (a == d) << endl;
    cout << "a == c: " << (a == c) << endl;
    cout << "b < a: " << (b < a) << endl;
    cout << "a < c: " << (a < c) << endl;
    return 0;
}
```

**실행 결과**

```text
a == d: true
a == c: false
b < a: true
a < c: true
```

- `b < a`는 `first`인 90과 120만으로 결정됩니다.
- `a < c`는 `first`가 120으로 같으므로 `second`인 `"Arin"`과 `"Cara"`를 비교합니다.
- `pair`의 `<`는 `first`와 `second`를 각각 `<`로 비교합니다. 템플릿이 타입에 연산을 요구하는 또 하나의 예입니다. `pair<int, string>`이 비교되는 것은 `int`와 `string`에 `<`가 있기 때문입니다.

**함수에서 값 두 개 돌려주기**

함수는 값을 하나만 반환합니다. C에서는 결과가 둘이면 포인터 매개변수로 받아 냈습니다. `pair`를 반환하면 두 결과를 하나의 반환값으로 돌려줄 수 있습니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

pair<int, int> MinMax(const vector<int>& values)
{
    int low = values[0];
    int high = values[0];

    for (int v : values)
    {
        if (v < low)
        {
            low = v;
        }
        if (v > high)
        {
            high = v;
        }
    }
    return make_pair(low, high);
}

int main()
{
    vector<int> damages = { 15, 22, 8, 30, 12 };

    pair<int, int> range = MinMax(damages);
    cout << "최소 피해 " << range.first << ", 최대 피해 " << range.second << endl;

    vector<pair<string, int>> ranking;
    ranking.push_back(make_pair("Arin", 120));
    ranking.push_back(make_pair("Bora", 90));

    for (const pair<string, int>& entry : ranking)
    {
        cout << entry.first << ": " << entry.second << endl;
    }
    return 0;
}
```

**실행 결과**

```text
최소 피해 8, 최대 피해 30
Arin: 120
Bora: 90
```

- `MinMax`는 한 번의 순회로 최솟값과 최댓값을 구해 `pair<int, int>`로 반환합니다. 받는 쪽은 `first`와 `second`로 꺼냅니다.
- `vector<pair<string, int>>`는 이름과 점수처럼 짝을 이루는 값의 목록에 씁니다. 구조체를 따로 정의하지 않아도 됩니다.

`first`, `second`는 무엇이 들어 있는지 이름으로 알려 주지 않습니다. 잠깐 쓰고 버리는 묶음에는 `pair`가 편하지만, 여러 곳에서 오래 쓰는 데이터는 `name`, `hp`처럼 멤버 이름이 있는 구조체가 읽기 좋습니다.

`pair`를 `auto [a, b]`로 한 번에 풀어 받는 구조적 바인딩은 Chapter 18에서 다룹니다.

### 17-17 타입 인자 생략

함수 템플릿은 인자를 보고 `T`를 추론했습니다. 클래스 템플릿도 생성자에 넘긴 인자를 보고 템플릿 인자를 추론할 수 있습니다. 이때는 `< >`를 통째로 생략합니다. 이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

template <typename T>
class Box
{
public:
    Box(const T& value)
        : m_value(value)
    {
    }

    const T& Get() const
    {
        return m_value;
    }

private:
    T m_value;
};

int main()
{
    pair pos(3, 2);
    pair rate(5, 0.25);
    vector scores{ 80, 95, 70 };
    Box gold(500);
    Box title(string("Hunter"));

    cout << pos.first << ", " << pos.second << endl;
    cout << rate.first << ", " << rate.second << endl;
    cout << scores.size() << "개, 첫 점수 " << scores[0] << endl;
    cout << gold.Get() << endl;
    cout << title.Get() << endl;
    return 0;
}
```

**실행 결과**

```text
3, 2
5, 0.25
3개, 첫 점수 80
500
Hunter
```

| 선언 | 추론된 타입 |
|---|---|
| `pair pos(3, 2);` | `pair<int, int>` |
| `pair rate(5, 0.25);` | `pair<int, double>` |
| `vector scores{ 80, 95, 70 };` | `vector<int>` |
| `Box gold(500);` | `Box<int>` |
| `Box title(string("Hunter"));` | `Box<string>` |

- 생략해도 타입이 없어지는 것은 아닙니다. `pos`의 타입은 여전히 `pair<int, int>`이고, 컴파일러가 대신 적어 준 것뿐입니다.
- 직접 만든 `Box`도 생성자 `Box(const T& value)`의 인자에서 `T`가 추론됩니다.
- 생성자에 넘기는 인자가 없으면 추론할 단서가 없습니다. `Stack<int> moves;`나 `vector<int> v;`처럼 빈 상태로 만드는 객체는 `< >`를 적어야 합니다.

**추론이 뜻과 다를 때**

17-4에서 문자열 리터럴은 `const char*`로 추론되었습니다. 클래스 템플릿에서도 똑같습니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

int main()
{
    pair best("Arin", 120);

    cout << best.first.size() << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(10): error C2228: '.size' 왼쪽에는 클래스/구조체/공용 구조체가 있어야 합니다.
main.cpp(10): note: 형식은 '_Ty1'입니다.
        with
        [
            _Ty1=const char *
        ]
```

`best`는 `pair<string, int>`가 아니라 `pair<const char*, int>`로 추론되었습니다. 오류 메시지의 `_Ty1=const char *`가 `first`의 타입을 알려 줍니다. 포인터에는 `size()` 같은 멤버 함수가 없습니다. 출력만 하면 `Arin`이 똑같이 나오기 때문에 `string`의 기능을 쓰려는 순간에야 드러납니다.

`string`으로 담으려면 타입을 적습니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

int main()
{
    pair<string, int> best("Arin", 120);
    pair rival(string("Bora"), 90);

    cout << best.first << " " << best.first.size() << "글자" << endl;
    cout << rival.first << " " << rival.first.size() << "글자" << endl;
    return 0;
}
```

**실행 결과**

```text
Arin 4글자
Bora 4글자
```

타입이 한눈에 보이는 `pair pos(3, 2);` 같은 경우에만 생략하고, 문자열 리터럴이 들어가거나 타입이 중요한 곳에서는 `pair<string, int>`처럼 적는 편이 안전합니다. `vector names{ "Arin", "Bora" };`도 `vector<string>`이 아니라 `vector<const char*>`가 됩니다.

### 17-18 종합: 범용 `Inventory<T>`

용량 제한이 있는 가방을 클래스 템플릿으로 만듭니다. 무엇을 담을지는 `T`로 비워 두고, 담는 타입이 갖춰야 할 연산은 연산자 오버로딩으로 채웁니다.

| 멤버 함수 | 하는 일 | `T`에 요구하는 연산 |
|---|---|---|
| `Add(item)` | 빈자리가 있으면 넣고 `true`, 가득 찼으면 `false` | 복사 |
| `Find(item)` | 같은 것의 위치를 반환, 없으면 -1 | `==` |
| `Remove(item)` | 같은 것을 찾아 지우고 `true`, 없으면 `false` | `==` |
| `Best()` | 가장 큰 것의 주소를 반환, 비었으면 `nullptr` | `<` |
| `Print()` | 전부 출력 | `<<` |

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator==(const Item& other) const
    {
        return name == other.name;
    }

    bool operator<(const Item& other) const
    {
        return price < other.price;
    }
};

ostream& operator<<(ostream& os, const Item& item)
{
    os << item.name << "(" << item.price << "G)";
    return os;
}

template <typename T>
class Inventory
{
public:
    Inventory(int capacity)
        : m_capacity(capacity)
    {
    }

    int Size() const
    {
        return static_cast<int>(m_items.size());
    }

    bool Add(const T& item)
    {
        if (Size() >= m_capacity)
        {
            return false;
        }
        m_items.push_back(item);
        return true;
    }

    int Find(const T& item) const
    {
        for (int i = 0; i < Size(); i++)
        {
            if (m_items[i] == item)
            {
                return i;
            }
        }
        return -1;
    }

    bool Remove(const T& item)
    {
        int index = Find(item);
        if (index == -1)
        {
            return false;
        }
        m_items.erase(m_items.begin() + index);
        return true;
    }

    const T* Best() const
    {
        if (m_items.empty())
        {
            return nullptr;
        }

        int best = 0;
        for (int i = 1; i < Size(); i++)
        {
            if (m_items[best] < m_items[i])
            {
                best = i;
            }
        }
        return &m_items[best];
    }

    void Print() const
    {
        cout << "[" << Size() << "/" << m_capacity << "]";
        for (const T& item : m_items)
        {
            cout << " " << item;
        }
        cout << endl;
    }

private:
    vector<T> m_items;
    int m_capacity;
};

int main()
{
    Inventory<Item> bag(3);
    bag.Add(Item{ "Potion", 50 });
    bag.Add(Item{ "Sword", 300 });
    bag.Add(Item{ "Elixir", 200 });
    if (!bag.Add(Item{ "Shield", 150 }))
    {
        cout << "가방이 가득 찼습니다: Shield" << endl;
    }
    bag.Print();

    cout << "Sword 위치: " << bag.Find(Item{ "Sword", 0 }) << endl;
    cout << "Shield 위치: " << bag.Find(Item{ "Shield", 0 }) << endl;

    const Item* best = bag.Best();
    if (best != nullptr)
    {
        cout << "가장 비싼 아이템: " << *best << endl;
    }

    bag.Remove(Item{ "Sword", 0 });
    bag.Print();

    Inventory<string> titles(5);
    titles.Add("Rookie");
    titles.Add("Slayer");
    titles.Add("Hunter");
    titles.Print();
    cout << "Hunter 위치: " << titles.Find("Hunter") << endl;
    cout << "사전 순으로 마지막: " << *titles.Best() << endl;
    return 0;
}
```

**실행 결과**

```text
가방이 가득 찼습니다: Shield
[3/3] Potion(50G) Sword(300G) Elixir(200G)
Sword 위치: 1
Shield 위치: -1
가장 비싼 아이템: Sword(300G)
[2/3] Potion(50G) Elixir(200G)
[3/5] Rookie Slayer Hunter
Hunter 위치: 2
사전 순으로 마지막: Slayer
```

- `Inventory<Item>`과 `Inventory<string>`은 같은 템플릿에서 만들어졌습니다. 가방의 규칙인 용량 제한, 찾기, 지우기, 최고 고르기는 한 번만 작성했습니다.
- `Item`의 `==`는 이름이 같으면 같은 아이템으로 봅니다. 그래서 `Find(Item{ "Sword", 0 })`처럼 가격을 아무 값으로 채운 아이템으로도 찾을 수 있습니다. `<`는 가격을 비교하므로 `Best`는 가장 비싼 아이템을 고릅니다.
- `string`은 `==`, `<`, `<<`를 이미 갖추고 있어서 아무것도 추가하지 않고 담을 수 있습니다. `string`의 `<`는 사전 순서이므로 `Best`는 사전 순으로 마지막인 `Slayer`를 고릅니다.
- `titles.Add("Rookie")`에서 `T`는 이미 `string`으로 정해져 있으므로, 문자열 리터럴이 `const string&` 매개변수에 맞게 `string`으로 변환됩니다.
- `Best`는 벡터 안의 원소를 가리키는 주소를 반환합니다. 가방이 비었을 때 돌려줄 원소가 없으므로 포인터로 반환하고 `nullptr`로 "없음"을 알립니다. 이 주소는 그 뒤에 가방에 넣거나 지우면 무효가 될 수 있으므로 받은 자리에서 바로 씁니다.

**요구하는 연산이 없는 타입을 담으면**

`<<`가 없는 타입을 담고 `Print`를 부릅니다. `Inventory`의 `Size`, `Add`, `Find`, `Print`는 위와 같고, 담는 타입과 `main`이 다릅니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Gem
{
    int grade;
};

template <typename T>
class Inventory
{
public:
    Inventory(int capacity)
        : m_capacity(capacity)
    {
    }

    int Size() const
    {
        return static_cast<int>(m_items.size());
    }

    bool Add(const T& item)
    {
        if (Size() >= m_capacity)
        {
            return false;
        }
        m_items.push_back(item);
        return true;
    }

    int Find(const T& item) const
    {
        for (int i = 0; i < Size(); i++)
        {
            if (m_items[i] == item)
            {
                return i;
            }
        }
        return -1;
    }

    void Print() const
    {
        cout << "[" << Size() << "/" << m_capacity << "]";
        for (const T& item : m_items)
        {
            cout << " " << item;
        }
        cout << endl;
    }

private:
    vector<T> m_items;
    int m_capacity;
};

int main()
{
    Inventory<Gem> pouch(2);
    pouch.Add(Gem{ 3 });
    pouch.Print();
    return 0;
}
```

**빌드 결과**

```text
main.cpp(52): error C2679: 이항 '<<': 오른쪽 피연산자로 'const T' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
        with
        [
            T=Gem
        ]
...
main.cpp(52): note: 템플릿 인스턴스화 컨텍스트(가장 오래된 인스턴스화 컨텍스트)가
main.cpp(64): note: 컴파일되는 클래스 템플릿 인스턴스화 'Inventory<Gem>'에 대한 참조를 확인하세요.
main.cpp(47): note: 클래스 템플릿 멤버 함수 'void Inventory<Gem>::Print(void) const'을(를) 컴파일하는 중입니다.
main.cpp(66): note: 'main'에서 'Inventory<Gem>::Print'에 대한 첫 번째 참조를 확인하세요.
```

17-6에서 읽은 순서 그대로 읽습니다.

1. 첫 번째 `error` 줄: `main.cpp(52)`는 `Print` 안의 `cout << " " << item;`입니다. "이항 `<<`: 오른쪽 피연산자로 `const T` 형식을 사용하는 연산자가 없다"이고 `T=Gem`입니다. `Gem`을 `<<`로 출력할 방법이 없다는 뜻입니다.
2. 맨 끝의 `note` 줄: `main.cpp(66)`의 `pouch.Print();`가 `Inventory<Gem>::Print`를 처음 쓴 줄입니다. 이 줄 때문에 `Print`가 `Gem`용으로 만들어졌습니다.
3. 고칠 곳은 템플릿이 아니라 `Gem`입니다. `ostream& operator<<(ostream& os, const Gem& gem)`을 만들어 주면 됩니다.

오류가 `Find`가 아니라 `Print`에서만 난 점도 눈여겨봅니다. `Gem`에는 `==`도 없으므로 `Find` 역시 `Gem`으로는 컴파일되지 않을 함수입니다. 그런데도 오류가 없는 것은, 클래스 템플릿의 멤버 함수는 **호출된 것만 인스턴스화**되기 때문입니다. 이 프로그램은 `Find`를 부르지 않았으므로 `Inventory<Gem>::Find`는 만들어지지 않았고 검사도 받지 않았습니다. `pouch.Print();` 줄을 지우면 이 프로그램은 오류 없이 컴파일됩니다. 타입은 자기가 실제로 쓰는 멤버 함수의 요구만 채우면 됩니다.

비교 기준을 타입에 고정하지 않고 함수를 호출하는 자리에서 바로 적는 람다는 Chapter 19에서 다룹니다.

## 연습문제

정답 코드는 템플릿과 `main`을 한 소스 파일에 적습니다. 오류 메시지와 크기가 나오는 출력은 Visual Studio x64, C++17 기준입니다.

### 쉬움

#### 1. `MinValue` 템플릿

두 값 가운데 작은 값을 돌려주는 함수 템플릿 `MinValue`를 만드세요. `MinValue(4, 2)`, `MinValue(9.5, 9.1)`, 그리고 `string` 변수 `"Bora"`와 `"Arin"`을 넘긴 결과를 차례로 출력합니다.

**입력 예**

없음

**출력 예**

```text
2
9.1
Arin
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
const T& MinValue(const T& a, const T& b)
{
    return (a < b) ? a : b;
}

int main()
{
    string first = "Bora";
    string second = "Arin";

    cout << MinValue(4, 2) << endl;
    cout << MinValue(9.5, 9.1) << endl;
    cout << MinValue(first, second) << endl;
    return 0;
}
```

`T`는 차례로 `int`, `double`, `string`으로 추론됩니다. `string`의 `<`는 사전 순서로 비교합니다.

</details>

#### 2. 추론 실패 고치기

아래 프로그램은 `main`의 두 줄이 모두 컴파일되지 않습니다. 템플릿은 그대로 두고 호출하는 쪽만 고쳐서 출력 예처럼 나오게 하세요.

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
T Add(T a, T b)
{
    return a + b;
}

int main()
{
    cout << Add(10, 2.5) << endl;
    cout << Add("Ar", "in") << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
12.5
Arin
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
T Add(T a, T b)
{
    return a + b;
}

int main()
{
    cout << Add<double>(10, 2.5) << endl;
    cout << Add<string>("Ar", "in") << endl;
    return 0;
}
```

- `Add(10, 2.5)`는 `T`가 `int`인지 `double`인지 정할 수 없어 추론에 실패합니다.
- `Add("Ar", "in")`은 `T`가 `const char*`로 추론되고, 포인터끼리는 `+`로 더할 수 없어 템플릿 안에서 오류가 납니다. `Add<string>`으로 적으면 `string`의 `+`로 이어 붙입니다.

</details>

#### 3. 아이템에 `<` 만들기

`name`과 `price`를 가진 `Item` 구조체에 가격을 비교하는 `operator<`를 만드세요. 아이템 두 개의 이름과 가격을 입력받아, 1번의 `MinValue` 템플릿으로 더 싼 아이템의 이름을 출력합니다.

**입력 예**

```text
Elixir 200
Potion 50
```

**출력 예**

```text
더 싼 아이템: Potion
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator<(const Item& other) const
    {
        return price < other.price;
    }
};

template <typename T>
const T& MinValue(const T& a, const T& b)
{
    return (a < b) ? a : b;
}

int main()
{
    Item first;
    Item second;

    cin >> first.name >> first.price;
    cin >> second.name >> second.price;

    cout << "더 싼 아이템: " << MinValue(first, second).name << endl;
    return 0;
}
```

`MinValue`가 `T`에 요구하는 연산은 `<` 하나입니다. `operator<`에 `const`를 붙여야 `const T&` 매개변수에서 부를 수 있습니다.

</details>

#### 4. `Box<T>` 만들기

값 하나를 담는 클래스 템플릿 `Box`를 만드세요. 생성자로 값을 받고 `Get`, `Set` 멤버 함수를 제공합니다. `Box<string>`에 `"Arin"`, `Box<int>`에 `120`을 담은 뒤, HP에서 15를 빼고 출력합니다.

**입력 예**

없음

**출력 예**

```text
Arin HP 105
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
class Box
{
public:
    Box(const T& value)
        : m_value(value)
    {
    }

    const T& Get() const
    {
        return m_value;
    }

    void Set(const T& value)
    {
        m_value = value;
    }

private:
    T m_value;
};

int main()
{
    Box<string> name("Arin");
    Box<int> hp(120);

    hp.Set(hp.Get() - 15);
    cout << name.Get() << " HP " << hp.Get() << endl;
    return 0;
}
```

</details>

#### 5. 합계 템플릿

벡터의 모든 원소를 `+`로 더한 결과를 반환하는 함수 템플릿 `SumAll`을 만드세요. 합계 변수는 `T total{};`로 시작합니다. `vector<int>` `{ 80, 95, 70 }`, `vector<double>` `{ 0.5, 1.25 }`, `vector<string>` `{ "Ar", "in" }`의 결과를 출력합니다.

**입력 예**

없음

**출력 예**

```text
245
1.75
Arin
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename T>
T SumAll(const vector<T>& items)
{
    T total{};
    for (const T& item : items)
    {
        total = total + item;
    }
    return total;
}

int main()
{
    vector<int> scores = { 80, 95, 70 };
    vector<double> rates = { 0.5, 1.25 };
    vector<string> parts = { "Ar", "in" };

    cout << SumAll(scores) << endl;
    cout << SumAll(rates) << endl;
    cout << SumAll(parts) << endl;
    return 0;
}
```

`T total{};`는 `int`에서는 0, `double`에서는 0.0, `string`에서는 빈 문자열이 됩니다. `string`의 `+`는 이어 붙이기이므로 같은 템플릿이 문자열 연결도 합니다. 이 템플릿이 `T`에 요구하는 것은 `{}` 초기화와 `+`입니다.

</details>

### 보통

#### 6. `Clamp` 템플릿

값을 아래 한계와 위 한계 사이로 맞추는 함수 템플릿 `Clamp(value, low, high)`를 만드세요. `value`가 `low`보다 작으면 `low`, `high`보다 크면 `high`, 그 사이면 `value`를 반환합니다. 비교에는 `<`만 씁니다. HP를 입력받아 0 이상 120 이하로 맞춘 값을 출력하고, 이어서 `Clamp(0.05, 0.1, 0.9)`와 `string`으로 `"Mango"`를 `"Apple"`과 `"Kiwi"` 사이로 맞춘 결과를 출력합니다.

**입력 예**

```text
150
```

**출력 예**

```text
HP: 120
배율: 0.1
이름: Kiwi
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

template <typename T>
const T& Clamp(const T& value, const T& low, const T& high)
{
    if (value < low)
    {
        return low;
    }
    if (high < value)
    {
        return high;
    }
    return value;
}

int main()
{
    int hp = 0;
    cin >> hp;

    cout << "HP: " << Clamp(hp, 0, 120) << endl;
    cout << "배율: " << Clamp(0.05, 0.1, 0.9) << endl;
    cout << "이름: " << Clamp<string>("Mango", "Apple", "Kiwi") << endl;
    return 0;
}
```

- "크다"를 `high < value`로 적으면 `<` 하나만 요구하는 템플릿이 됩니다. `<`만 정의한 타입도 쓸 수 있습니다.
- 문자열 리터럴 세 개는 길이가 달라 추론되지 않으므로 `Clamp<string>`으로 적습니다. `"Mango"`는 사전 순으로 `"Kiwi"`보다 뒤이므로 `"Kiwi"`로 맞춰집니다.
- 반환된 참조는 그 줄에서 바로 출력합니다.

</details>

#### 7. `Queue<T>` 만들기

먼저 넣은 것을 먼저 꺼내는 클래스 템플릿 `Queue<T>`를 `vector<T>` 멤버로 만드세요. `Enqueue`는 맨 뒤에 넣고, `Dequeue`는 맨 앞 것을 버리고, `Front`는 맨 앞 것을 읽습니다. `IsEmpty`와 `Size`도 만듭니다. `Queue<string>`에 `Arin`, `Slime`, `Bora`, `Goblin`을 넣어 행동 순서를 출력하고, `Queue<int>`에 피해량 15, 22, 8을 넣어 HP 80에서 차례로 깎으며 출력합니다.

**입력 예**

없음

**출력 예**

```text
대기 4명
1번째 행동: Arin
2번째 행동: Slime
3번째 행동: Bora
4번째 행동: Goblin
피해 15 적용, 남은 HP 65
피해 22 적용, 남은 HP 43
피해 8 적용, 남은 HP 35
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename T>
class Queue
{
public:
    void Enqueue(const T& value)
    {
        m_items.push_back(value);
    }

    void Dequeue()
    {
        if (!m_items.empty())
        {
            m_items.erase(m_items.begin());
        }
    }

    const T& Front() const
    {
        return m_items.front();
    }

    bool IsEmpty() const
    {
        return m_items.empty();
    }

    int Size() const
    {
        return static_cast<int>(m_items.size());
    }

private:
    vector<T> m_items;
};

int main()
{
    Queue<string> turns;
    turns.Enqueue("Arin");
    turns.Enqueue("Slime");
    turns.Enqueue("Bora");
    turns.Enqueue("Goblin");

    cout << "대기 " << turns.Size() << "명" << endl;
    int order = 1;
    while (!turns.IsEmpty())
    {
        cout << order << "번째 행동: " << turns.Front() << endl;
        turns.Dequeue();
        order++;
    }

    Queue<int> damages;
    damages.Enqueue(15);
    damages.Enqueue(22);
    damages.Enqueue(8);

    int hp = 80;
    while (!damages.IsEmpty())
    {
        int damage = damages.Front();
        damages.Dequeue();
        hp -= damage;
        cout << "피해 " << damage << " 적용, 남은 HP " << hp << endl;
    }
    return 0;
}
```

- 17-13의 `Stack<T>`와 달라진 곳은 읽고 버리는 쪽입니다. 스택은 벡터의 뒤(`back`, `pop_back`)를, 큐는 벡터의 앞(`front`, `erase(begin())`)을 씁니다.
- `Front`가 반환하는 참조는 `Dequeue` 뒤에는 쓸 수 없으므로, `int damage = damages.Front();`처럼 값으로 복사해 둔 다음 `Dequeue`를 부릅니다.

</details>

#### 8. 정렬 템플릿

벡터를 작은 것부터 정렬하는 함수 템플릿 `BubbleSort`를 만드세요. 이웃한 두 원소를 `<`로 비교해 순서가 틀리면 `std::swap`으로 바꾸는 과정을 반복합니다. 첫 줄에 개수, 둘째 줄에 정수들을 입력받아 정렬해 출력하고, 이름 벡터 `{ "Cara", "Arin", "Bora" }`와 가격으로 `<`를 정의한 `Item` 벡터 `Sword` 300, `Potion` 50, `Elixir` 200, `Shield` 150도 정렬해 출력합니다. `Item`은 `Potion(50G)` 형식으로 출력합니다.

**입력 예**

```text
5
30 12 45 8 22
```

**출력 예**

```text
8 12 22 30 45
Arin Bora Cara
Potion(50G) Shield(150G) Elixir(200G) Sword(300G)
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator<(const Item& other) const
    {
        return price < other.price;
    }
};

ostream& operator<<(ostream& os, const Item& item)
{
    os << item.name << "(" << item.price << "G)";
    return os;
}

template <typename T>
void BubbleSort(vector<T>& items)
{
    int count = static_cast<int>(items.size());
    for (int pass = 0; pass < count - 1; pass++)
    {
        for (int i = 0; i < count - 1 - pass; i++)
        {
            if (items[i + 1] < items[i])
            {
                swap(items[i], items[i + 1]);
            }
        }
    }
}

template <typename T>
void PrintAll(const vector<T>& items)
{
    for (size_t i = 0; i < items.size(); i++)
    {
        if (i > 0)
        {
            cout << " ";
        }
        cout << items[i];
    }
    cout << endl;
}

int main()
{
    int count = 0;
    cin >> count;

    vector<int> numbers;
    for (int i = 0; i < count; i++)
    {
        int n = 0;
        cin >> n;
        numbers.push_back(n);
    }

    vector<string> names = { "Cara", "Arin", "Bora" };
    vector<Item> items = { Item{ "Sword", 300 }, Item{ "Potion", 50 }, Item{ "Elixir", 200 }, Item{ "Shield", 150 } };

    BubbleSort(numbers);
    BubbleSort(names);
    BubbleSort(items);

    PrintAll(numbers);
    PrintAll(names);
    PrintAll(items);
    return 0;
}
```

- `BubbleSort`가 `T`에 요구하는 것은 `<`와 맞바꾸기입니다. `int`와 `string`은 이미 갖추고 있고, `Item`은 `operator<`를 만들어 주었습니다.
- `PrintAll`은 `<<`를 요구합니다. `Item`용 `operator<<`가 없으면 `PrintAll(items)`에서 오류가 납니다.
- 정렬 기준은 `Item::operator<` 안에 있습니다. `return name < other.name;`으로 바꾸면 같은 `BubbleSort`가 이름순으로 정렬합니다.

</details>

### 어려움

#### 9. 2차원 맵 템플릿 `Grid<T>`

가로와 세로 크기를 생성자로 받는 2차원 격자 클래스 템플릿 `Grid<T>`를 만드세요.

- 생성자 `Grid(width, height, fill)`: 모든 칸을 `fill`로 채웁니다. 칸은 `vector<T>` 하나에 `y * width + x` 순서로 저장합니다.
- `IsInside(x, y)`: 좌표가 격자 안이면 `true`
- `Set(x, y, value)`: 격자 안이면 넣고 `true`, 밖이면 `false`
- `Get(x, y, out)`: 격자 안이면 `out`에 담고 `true`, 밖이면 `false`
- `Width()`, `Height()`
- `Grid<T>`를 `<<`로 출력하는 함수 템플릿: 한 행을 한 줄에, 칸 사이는 공백 하나로 구분합니다.

가로 5, 세로 3인 `Grid<char>` 맵을 `.`으로 채운 뒤 `(0, 0)`에 `P`, `(2, 0)`과 `(2, 1)`에 `#`, `(4, 2)`에 `G`를 놓습니다. 같은 크기의 `Grid<int>` 비용 맵은 1로 채운 뒤 `(1, 1)`을 3, `(3, 2)`를 5로 바꿉니다. `(5, 0)`에 넣으려 시도해 실패 메시지를 출력하고, 두 맵을 출력합니다.

이어서 `R`, `L`, `U`, `D`로 이루어진 경로를 입력받아 `(0, 0)`에서 출발합니다. 한 칸 움직일 때마다 들어간 칸의 비용을 더합니다. 맵 밖이나 `#` 칸으로는 움직일 수 없고, 그런 명령을 만나면 `막힘`을 출력하고 멈춥니다. 마지막에 이동 비용의 합과 도착한 칸의 글자를 출력합니다.

**입력 예**

```text
DDRRRR
```

**출력 예**

```text
(5, 0)은 맵 밖입니다
P . # . .
. . # . .
. . . . G
1 1 1 1 1
1 3 1 1 1
1 1 1 5 1
이동 비용: 10
도착 칸: G
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

template <typename T>
class Grid
{
public:
    Grid(int width, int height, const T& fill)
        : m_width(width), m_height(height)
    {
        for (int i = 0; i < width * height; i++)
        {
            m_cells.push_back(fill);
        }
    }

    int Width() const
    {
        return m_width;
    }

    int Height() const
    {
        return m_height;
    }

    bool IsInside(int x, int y) const
    {
        return x >= 0 && x < m_width && y >= 0 && y < m_height;
    }

    bool Set(int x, int y, const T& value)
    {
        if (!IsInside(x, y))
        {
            return false;
        }
        m_cells[y * m_width + x] = value;
        return true;
    }

    bool Get(int x, int y, T& out) const
    {
        if (!IsInside(x, y))
        {
            return false;
        }
        out = m_cells[y * m_width + x];
        return true;
    }

private:
    int m_width;
    int m_height;
    vector<T> m_cells;
};

template <typename T>
ostream& operator<<(ostream& os, const Grid<T>& grid)
{
    for (int y = 0; y < grid.Height(); y++)
    {
        for (int x = 0; x < grid.Width(); x++)
        {
            T cell{};
            grid.Get(x, y, cell);
            if (x > 0)
            {
                os << " ";
            }
            os << cell;
        }
        os << "\n";
    }
    return os;
}

int main()
{
    Grid<char> map(5, 3, '.');
    map.Set(0, 0, 'P');
    map.Set(2, 0, '#');
    map.Set(2, 1, '#');
    map.Set(4, 2, 'G');

    Grid<int> cost(5, 3, 1);
    cost.Set(1, 1, 3);
    cost.Set(3, 2, 5);

    if (!map.Set(5, 0, 'X'))
    {
        cout << "(5, 0)은 맵 밖입니다" << endl;
    }

    cout << map;
    cout << cost;

    string route;
    cin >> route;

    int x = 0;
    int y = 0;
    int total = 0;
    for (size_t i = 0; i < route.size(); i++)
    {
        int nextX = x;
        int nextY = y;
        if (route[i] == 'R')
        {
            nextX++;
        }
        else if (route[i] == 'L')
        {
            nextX--;
        }
        else if (route[i] == 'D')
        {
            nextY++;
        }
        else if (route[i] == 'U')
        {
            nextY--;
        }

        char tile = ' ';
        if (!map.Get(nextX, nextY, tile) || tile == '#')
        {
            cout << "막힘" << endl;
            break;
        }

        int stepCost = 0;
        cost.Get(nextX, nextY, stepCost);
        total += stepCost;
        x = nextX;
        y = nextY;
    }

    char arrived = ' ';
    map.Get(x, y, arrived);
    cout << "이동 비용: " << total << endl;
    cout << "도착 칸: " << arrived << endl;
    return 0;
}
```

- 2차원 좌표를 1차원 인덱스 `y * m_width + x`로 바꾸는 계산은 `Set`과 `Get` 안에만 있습니다. 범위 검사도 `IsInside` 한 곳에서 합니다.
- `operator<<`도 함수 템플릿으로 만들 수 있습니다. 매개변수 `const Grid<T>&`에서 `T`가 추론되므로 `cout << map`은 `T`가 `char`인 버전, `cout << cost`는 `T`가 `int`인 버전으로 연결됩니다.
- `operator<<`는 멤버가 아니므로 `public` 멤버 함수 `Width`, `Height`, `Get`만 써서 구현했습니다. `friend`가 필요 없습니다.
- `map.Get(nextX, nextY, tile)`이 `false`이면 맵 밖입니다. `||`의 단축 평가 때문에 그때는 `tile == '#'`을 검사하지 않습니다.
- 같은 템플릿으로 글자 맵과 숫자 맵을 만들었습니다. 둘을 같은 좌표로 조회해 "지나갈 수 있는가"와 "얼마가 드는가"를 따로 관리합니다.

</details>

#### 10. 정렬 상태를 유지하는 `SortedList<T>`

원소가 언제나 작은 것부터 정렬된 상태로 들어 있는 클래스 템플릿 `SortedList<T>`를 만드세요. 비교에는 `<`만 씁니다. 두 값 `a`, `b`는 `a < b`도 `b < a`도 아닐 때 같은 값으로 봅니다.

- 생성자 `SortedList(allowDuplicates)`: 같은 값을 여러 개 허용할지 정합니다.
- `Insert(value)`: 앞에서부터 훑어 `value`보다 작지 않은 첫 원소의 자리를 찾고 그 앞에 끼워 넣습니다. 중복을 허용하지 않는 리스트에 같은 값이 이미 있으면 넣지 않고 `false`를 반환합니다.
- `Contains(value)`: 같은 값이 있으면 `true`
- `Size()`
- `Print()`: 공백으로 구분해 한 줄에 출력

첫 줄에 개수, 둘째 줄에 정수들을 입력받아 중복을 허용하지 않는 `SortedList<int>`에 차례로 넣고, 리스트와 거절된 개수를 출력합니다. 이어서 가격으로 `<`를 정의한 `Item`을 중복을 허용하는 `SortedList<Item>`에 `Sword` 300, `Potion` 50, `Shield` 150, `Bomb` 150 순서로 넣어 출력하고, 가격이 150인 아이템이 있는지 출력합니다. `Item`은 `Potion(50G)` 형식으로 출력합니다.

**입력 예**

```text
7
30 12 45 12 8 30 22
```

**출력 예**

```text
8 12 22 30 45
거절된 중복: 2개
Potion(50G) Bomb(150G) Shield(150G) Sword(300G)
150G짜리 있음: true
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
    int price;

    bool operator<(const Item& other) const
    {
        return price < other.price;
    }
};

ostream& operator<<(ostream& os, const Item& item)
{
    os << item.name << "(" << item.price << "G)";
    return os;
}

template <typename T>
class SortedList
{
public:
    SortedList(bool allowDuplicates)
        : m_allowDuplicates(allowDuplicates)
    {
    }

    int Size() const
    {
        return static_cast<int>(m_items.size());
    }

    bool Insert(const T& value)
    {
        int index = FindPosition(value);
        if (!m_allowDuplicates && IsSameAt(index, value))
        {
            return false;
        }
        m_items.insert(m_items.begin() + index, value);
        return true;
    }

    bool Contains(const T& value) const
    {
        return IsSameAt(FindPosition(value), value);
    }

    void Print() const
    {
        for (int i = 0; i < Size(); i++)
        {
            if (i > 0)
            {
                cout << " ";
            }
            cout << m_items[i];
        }
        cout << endl;
    }

private:
    int FindPosition(const T& value) const
    {
        int index = 0;
        while (index < Size() && m_items[index] < value)
        {
            index++;
        }
        return index;
    }

    bool IsSameAt(int index, const T& value) const
    {
        return index < Size() && !(value < m_items[index]);
    }

    vector<T> m_items;
    bool m_allowDuplicates;
};

int main()
{
    int count = 0;
    cin >> count;

    SortedList<int> numbers(false);
    int rejected = 0;
    for (int i = 0; i < count; i++)
    {
        int n = 0;
        cin >> n;
        if (!numbers.Insert(n))
        {
            rejected++;
        }
    }
    numbers.Print();
    cout << "거절된 중복: " << rejected << "개" << endl;

    SortedList<Item> shop(true);
    shop.Insert(Item{ "Sword", 300 });
    shop.Insert(Item{ "Potion", 50 });
    shop.Insert(Item{ "Shield", 150 });
    shop.Insert(Item{ "Bomb", 150 });
    shop.Print();

    cout << boolalpha;
    cout << "150G짜리 있음: " << shop.Contains(Item{ "", 150 }) << endl;
    return 0;
}
```

- `FindPosition`은 `value`보다 작은 원소를 모두 지나친 자리, 곧 "`value`보다 작지 않은 첫 원소"의 인덱스를 반환합니다. 모든 원소가 `value`보다 작으면 `Size()`를 반환하고, 그때 `begin() + index`는 맨 끝 자리입니다.
- 그 자리의 원소는 `value`보다 작지 않다는 것이 이미 보장됩니다. 여기에 `value`도 그 원소보다 작지 않다면 둘은 같은 값입니다. `IsSameAt`은 이 한 번의 비교로 같음을 판정하므로 `T`에 `==`를 요구하지 않습니다.
- 넣을 때마다 제자리에 끼워 넣으므로 따로 정렬하는 과정이 없습니다.
- 중복을 허용하는 리스트에서는 새 값이 같은 값들 앞에 들어갑니다. `Bomb`이 `Shield`보다 나중에 들어갔지만 앞에 있는 이유입니다.
- `Item`의 "같음"은 `<`의 기준인 가격으로 정해집니다. 그래서 `Contains(Item{ "", 150 })`처럼 이름을 비운 아이템으로 가격만 물어볼 수 있습니다.
- `FindPosition`과 `IsSameAt`은 클래스 안에서만 쓰는 도우미이므로 `private`에 두었습니다.

</details>

---

[<< 이전 문서](./16-challenge-oop.md) / [다음 문서 >>](./18-stl-container.md)

[상위 문서로 돌아가기](./README.md)

# Chapter 26 디버깅과 테스트 기초

## 학습 목표

- 버그를 컴파일 오류, 링크 오류, 비정상 종료, 논리 오류로 나누고 각각에 맞는 도구를 고를 수 있다.
- 버그를 재현, 관찰, 가설, 검증의 순서로 추적하고 그 과정을 기록할 수 있다.
- 중단점을 걸고 `F5`, `F10`, `F11`, `Shift + F11`로 실행을 한 단계씩 진행할 수 있다.
- 지역, 조사식, 호출 스택 창에서 변수와 호출 경로를 확인할 수 있다.
- 조건부 중단점으로 원하는 순간에만 멈출 수 있다.
- 프로그램이 비정상 종료했을 때 호출 스택에서 원인 줄을 찾을 수 있다.
- 디버그 힙이 채우는 `0xCDCDCDCD`, `0xDDDDDDDD` 같은 값을 보고 메모리 실수를 짐작할 수 있다.
- `__FILE__`과 `__LINE__`을 찍는 로그 매크로를 만들고 Debug 구성에서만 켤 수 있다.
- `assert`와 `static_assert`로 코드의 가정을 적고, `assert`와 예외를 쓸 곳을 구분할 수 있다.
- 입출력과 계산을 나눠 테스트하기 쉬운 함수를 만들 수 있다.
- `CHECK` 매크로로 작은 테스트 실행 파일을 만들고 CTest로 돌릴 수 있다.

## 본문

### 26-1 버그의 종류

**버그**는 프로그램이 의도와 다르게 동작하게 만드는 코드의 잘못입니다. 버그를 찾아 고치는 일을 **디버깅**이라고 합니다. 버그는 언제 드러나느냐에 따라 네 가지로 나눌 수 있고, 종류마다 쓰는 도구가 다릅니다.

예제는 점수 목록의 평균을 구하는 `CalcAverage` 함수입니다. 70, 85, 90의 평균은 245 / 3 = 81.666...이어야 합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

double CalcAverage(const vector<int>& scores)
{
    int total = 0;
    int count = static_cast<int>(scores.size());
    for (int i = 1; i < count; i++)
    {
        total += scores[i];
    }
    return total / count;
}

int main()
{
    vector<int> scores = {70, 85, 90};
    double average = CalcAverage(scores);
    cout << "평균: " << average << endl;
    return 0;
}
```

**실행 결과**

```text
평균: 58
```

빌드도 되고 실행도 끝까지 되었지만 결과가 틀렸습니다. 이렇게 프로그램은 멈추지 않는데 결과가 틀린 것을 **논리 오류**라고 합니다. 같은 함수에서 다른 종류의 버그도 만들어 봅니다.

| 바꾼 곳 | 나타나는 증상 | 버그의 종류 |
|---|---|---|
| `cout` 줄 끝의 `;`를 지움 | 빌드가 실패하고 오류 목록에 `C2143`이 나옴 | 컴파일 오류 |
| `CalcAverage`의 본문을 지우고 원형만 남김 | 빌드가 실패하고 `LNK2019`가 나옴 | 링크 오류 |
| `scores`를 빈 `vector`로 바꿈 | 실행 중에 프로그램이 강제로 끝남 | 실행 중 비정상 종료 |
| 지금 코드 그대로 | 실행은 끝나는데 평균이 58 | 논리 오류 |

실제로 빌드해 보면 다음 메시지가 나옵니다.

```text
CppStudy.cpp(21): error C2143: 구문 오류: ';'이(가) 'return' 앞에 없습니다.

CppStudy.obj : error LNK2019: "double __cdecl CalcAverage(class std::vector<int,class std::allocator<int> > const &)" (?CalcAverage@@YANAEBV?$vector@HV?$allocator@H@std@@@std@@@Z)main 함수에서 참조되는 확인할 수 없는 외부 기호
```

`scores`가 비어 있으면 `count`가 0이 되어 `total / count`가 정수를 0으로 나눕니다. `Ctrl + F5`로 실행하면 콘솔 창에 아무 출력 없이 `-1073741676 코드(0xc0000094)와 함께 종료되었습니다.`라는 줄이 나옵니다. `0xC0000094`는 정수를 0으로 나눴다는 뜻의 코드입니다.

네 종류는 드러나는 시점이 다르고, 그래서 찾는 도구도 다릅니다.

| 종류 | 드러나는 때 | 알려 주는 것 | 주로 쓰는 도구 |
|---|---|---|---|
| 컴파일 오류 | 빌드할 때 | 컴파일러가 파일 이름, 줄 번호, 오류 코드를 알려 줌 | 오류 목록 창 |
| 링크 오류 | 빌드의 마지막 단계 | 링커가 찾지 못한 함수나 변수 이름을 알려 줌 | 오류 목록 창, 출력 창 |
| 실행 중 비정상 종료 | 실행할 때 | 종료 코드나 오류 창만 보임. 어느 줄인지는 안 알려 줌 | 디버거 |
| 논리 오류 | 결과를 확인할 때 | 아무도 알려 주지 않음 | 디버거, 로그, 테스트 |

컴파일 오류와 링크 오류는 C 과정에서 많이 만나 봤습니다. 나머지 두 가지, 곧 어디서 잘못되었는지 아무도 알려 주지 않는 버그는 디버거와 테스트로 찾습니다. **디버거**는 실행 중인 프로그램을 멈추고 그 순간의 변수 값을 보여 주는 도구이고, **테스트**는 함수에 정해진 입력을 넣고 결과가 맞는지 자동으로 확인하는 프로그램입니다.

### 26-2 디버깅 절차

논리 오류를 만났을 때 의심 가는 곳을 이것저것 고쳐 보는 것은 가장 느린 방법입니다. 우연히 결과가 맞아도 왜 맞았는지 모르고, 다른 곳을 망가뜨렸는지도 모릅니다. 디버깅은 다음 네 단계를 차례로 밟습니다.

| 단계 | 하는 일 | 결과물 |
|---|---|---|
| 1. 재현 | 버그가 매번 나타나는 입력을 찾음 | 입력, 기대한 결과, 실제 결과 |
| 2. 관찰 | 값과 흐름을 확인해 어디서 틀어지는지 좁힘 | 처음으로 값이 틀어진 곳 |
| 3. 가설 | 원인을 **하나만** 골라 문장으로 적음 | "이것 때문에 이렇게 된다" |
| 4. 검증 | 그 원인 하나만 고치고 같은 입력으로 다시 실행 | 기대한 결과가 나오는지 여부 |

**재현**은 같은 입력으로 같은 버그를 언제든 다시 일으킬 수 있게 만드는 것입니다. 가끔만 나는 버그는 관찰할 수 없으므로, 입력을 고정하고 난수가 있으면 시드를 고정해서 매번 나게 만듭니다. **가설**이 하나여야 하는 이유는 검증 결과를 해석하기 위해서입니다. 두 곳을 한꺼번에 고쳤는데 결과가 맞으면 어느 쪽이 원인이었는지 알 수 없고, 결과가 틀리면 둘 다 틀렸는지 하나만 틀렸는지 알 수 없습니다.

`CalcAverage`의 버그를 이 절차로 기록하면 다음과 같습니다.

| 단계 | 기록 |
|---|---|
| 재현 | 입력 `{70, 85, 90}`, 기대 81.6667, 실제 58. 다섯 번 실행해 다섯 번 모두 58 |
| 관찰 | 58 × 3 = 174이고 85 + 90 = 175. 175 / 3을 정수로 나누면 58. 첫 점수 70이 합에서 빠진 것으로 보임 |
| 가설 1 | 반복이 `i = 1`에서 시작해서 `scores[0]`을 더하지 않는다 |
| 검증 1 | `i = 0`으로 고치고 다시 실행. 결과 81. 70은 들어갔지만 소수 부분이 사라짐. 가설 1은 맞고 버그가 하나 더 있음 |
| 가설 2 | `total`과 `count`가 둘 다 `int`라서 `total / count`가 정수 나눗셈이 된다 |
| 검증 2 | `static_cast<double>(total) / count`로 고치고 다시 실행. 결과 81.6667. 기대와 같음 |

두 번째 버그는 첫 번째를 고친 뒤에야 드러났습니다. 한 번에 하나씩 고치고 매번 검증했기 때문에 결과 81이 "아직 남은 버그가 있다"는 정보가 되었습니다.

두 가설을 모두 반영한 함수는 다음과 같습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

double CalcAverage(const vector<int>& scores)
{
    int total = 0;
    int count = static_cast<int>(scores.size());
    for (int i = 0; i < count; i++)
    {
        total += scores[i];
    }
    return static_cast<double>(total) / count;
}

int main()
{
    vector<int> scores = {70, 85, 90};
    double average = CalcAverage(scores);
    cout << "평균: " << average << endl;
    return 0;
}
```

**실행 결과**

```text
평균: 81.6667
```

피해야 할 습관도 정리해 둡니다.

| 습관 | 문제 |
|---|---|
| 여러 곳을 한꺼번에 고치기 | 무엇이 원인이었는지 알 수 없음 |
| 재현 입력 없이 고치기 | 고쳐졌는지 확인할 방법이 없음 |
| 결과가 맞을 때까지 숫자를 바꿔 보기 | 원인은 그대로 두고 증상만 가림. 다른 입력에서 다시 틀림 |
| 기록하지 않기 | 같은 가설을 두 번 시험하거나, 이미 확인한 것을 잊음 |

관찰 단계는 지금처럼 출력만 보고 계산으로 할 수도 있지만, 대부분은 프로그램 속을 들여다봐야 합니다. 그때 쓰는 도구가 디버거입니다.

### 26-3 중단점과 디버그 실행

**중단점**은 프로그램을 실행하다가 멈출 줄에 붙이는 표시입니다. 프로그램을 디버거와 함께 실행하면 중단점이 있는 줄에 닿았을 때 그 줄을 실행하기 직전에 멈춥니다. 멈춘 동안에는 변수 값을 보고, 한 줄씩 진행할 수 있습니다.

26-1의 처음 프로그램, 곧 버그가 두 개 있는 `CalcAverage`를 소스 파일에 그대로 넣습니다. 이 절과 다음 두 절에서 말하는 줄 번호는 이 프로그램의 줄 번호입니다.

```text
 5  double CalcAverage(const vector<int>& scores)
 6  {
 7      int total = 0;
 8      int count = static_cast<int>(scores.size());
 9      for (int i = 1; i < count; i++)
10      {
11          total += scores[i];
12      }
13      return total / count;
14  }
15
16  int main()
17  {
18      vector<int> scores = {70, 85, 90};
19      double average = CalcAverage(scores);
20      cout << "평균: " << average << endl;
21      return 0;
22  }
```

1. 위쪽 도구 모음의 구성 목록이 **Debug**, 플랫폼이 **x64**인지 확인합니다. Release 구성은 실행 속도를 위해 코드를 바꿔 번역하므로 한 줄씩 따라가기 어렵고, 변수 값이 보이지 않기도 합니다.
2. 19번 줄 `double average = CalcAverage(scores);`의 줄 번호 왼쪽 회색 여백을 클릭합니다. 빨간 점이 생기면 중단점이 걸린 것입니다. 커서를 그 줄에 두고 `F9`를 눌러도 됩니다. 한 번 더 클릭하거나 `F9`를 다시 누르면 중단점이 지워집니다.

   ![19번 줄 왼쪽 여백에 빨간 중단점이 찍힌 편집기](./img/26-bp-01-set.png)

3. `F5`를 누르거나 메뉴에서 **디버그 → 디버깅 시작**을 고릅니다. 콘솔 창이 열리고 프로그램이 실행됩니다.
4. 실행이 19번 줄에서 멈추고 Visual Studio가 앞으로 나옵니다. 빨간 점 위에 **노란 화살표**가 겹쳐 보입니다. 노란 화살표는 **다음에 실행할 줄**을 가리킵니다. 아직 19번 줄은 실행되지 않았으므로 `average`에는 아직 쓰레기 값이 들어 있습니다.

   ![19번 줄에서 멈춰 노란 화살표가 보이고 위쪽에 디버그 도구 모음이 나타난 화면](./img/26-bp-02-hit.png)

5. 디버깅을 끝내려면 `Shift + F5`를 누르거나 메뉴에서 **디버그 → 디버깅 중지**를 고릅니다. 프로그램이 그 자리에서 종료됩니다.

지금까지 쓴 `Ctrl + F5`와 `F5`의 차이를 정리합니다.

| 실행 방법 | 메뉴 | 중단점 | 프로그램이 끝난 뒤 |
|---|---|---|---|
| `Ctrl + F5` | 디버그 → 디버깅하지 않고 시작 | 무시함 | 콘솔 창이 "아무 키나 누르세요"를 띄우고 기다림 |
| `F5` | 디버그 → 디버깅 시작 | 그 줄에서 멈춤 | 콘솔 창이 기다리지 않고 닫힐 수 있음 |

`F5`로 실행했을 때 프로그램이 끝나자마자 콘솔 창이 닫혀서 결과를 못 봤다면, `main`의 `return 0;` 줄에 중단점을 하나 걸어 두면 됩니다.

### 26-4 한 줄씩 실행하기

멈춘 뒤에는 키 하나로 한 줄씩 진행합니다. 진행할 때마다 노란 화살표가 다음 줄로 옮겨 갑니다. 디버깅 중에는 위쪽에 **디버그 도구 모음**이 나타나고, 같은 기능의 단추가 있습니다.

| 키 | 메뉴 이름 | 하는 일 |
|---|---|---|
| `F10` | 프로시저 단위 실행 | 지금 줄을 실행하고 다음 줄에서 멈춤. 함수 호출이 있으면 그 함수를 통째로 실행하고 넘어감 |
| `F11` | 한 단계씩 코드 실행 | 지금 줄에 함수 호출이 있으면 그 함수 안의 첫 줄로 들어가서 멈춤 |
| `Shift + F11` | 프로시저 나가기 | 지금 함수의 남은 줄을 모두 실행하고, 이 함수를 부른 줄로 돌아가서 멈춤 |
| `F5` | 계속 | 다음 중단점까지 실행. 중단점이 더 없으면 끝까지 실행 |
| `Ctrl + F10` | 커서까지 실행 | 커서를 둔 줄까지 실행하고 멈춤. 중단점을 따로 걸지 않아도 됨 |

`F10`과 `F11`은 함수 호출이 있는 줄에서만 다릅니다. 호출된 함수 안이 궁금하면 `F11`, 그 함수는 믿을 수 있으면 `F10`입니다. `cout`이나 `vector`처럼 표준 라이브러리 함수는 `F11`을 눌러도 들어가지 않고 넘어갑니다. Visual Studio가 내 코드만 따라가도록 기본 설정되어 있기 때문입니다.

19번 줄에 멈춘 상태에서 `CalcAverage` 안으로 들어가 합이 어떻게 쌓이는지 따라가 봅니다.

1. 19번 줄에서 `F11`을 누릅니다. 화살표가 `CalcAverage`의 여는 중괄호인 6번 줄로 옮겨 갑니다.
2. `F10`을 세 번 누릅니다. 7번, 8번 줄이 실행되고 화살표는 9번 줄 `for`에 있습니다.
3. `F10`을 계속 누르면서 화살표의 위치와 `i`, `total`을 봅니다. 값은 다음 절의 지역 창에서 확인하며, 지금은 결과만 표로 봅니다.

| 화살표 위치 | 방금 실행된 일 | `i` | `total` |
|---|---|---|---|
| 9번 줄 | 2단계에서 7번, 8번 줄 실행 | 아직 없음 | 0 |
| 11번 줄 | `int i = 1`, `1 < 3` 검사 | 1 | 0 |
| 9번 줄 | `total += scores[1]` | 1 | 85 |
| 11번 줄 | `i++`, `2 < 3` 검사 | 2 | 85 |
| 9번 줄 | `total += scores[2]` | 2 | 175 |
| 13번 줄 | `i++`, `3 < 3` 검사가 거짓 | 3 | 175 |

첫 번째로 11번 줄에 도착했을 때 `i`가 이미 1입니다. `scores[0]`인 70은 한 번도 더해지지 않습니다. 26-2에서 출력 결과로 추측한 가설 1이 눈으로 확인되었습니다.

4. 13번 줄에서 `Shift + F11`을 누릅니다. 함수의 나머지가 실행되고 화살표가 `main`의 19번 줄로 돌아옵니다. 자동 창에는 `CalcAverage`가 돌려준 값 58이 보입니다.
5. `F10`을 한 번 누르면 19번 줄의 대입이 끝나고 화살표가 20번 줄로 갑니다. 여기서 `F5`를 누르면 남은 줄이 모두 실행됩니다.

중단점 없이 `CalcAverage` 안의 13번 줄에서 바로 멈추고 싶다면, 13번 줄을 클릭해 커서를 두고 `Ctrl + F10`을 누릅니다. 프로그램이 시작되어 13번 줄 직전에서 멈춥니다.

### 26-5 변수 들여다보기

멈춘 동안 변수 값을 보는 방법은 네 가지입니다. 창이 보이지 않으면 디버깅 중에 메뉴의 **디버그 → 창**에서 엽니다.

| 창 | 여는 방법 | 보여 주는 것 |
|---|---|---|
| 자동 | 디버그 → 창 → 자동 | 지금 줄과 바로 앞 줄에 나오는 변수, 방금 끝난 함수의 반환값 |
| 지역 | 디버그 → 창 → 지역 | 지금 함수의 모든 지역 변수와 매개변수 |
| 조사식 | 디버그 → 창 → 조사식 → 조사식 1 | 직접 입력한 변수나 식. 다른 함수로 옮겨 가도 계속 보임 |
| 데이터 팁 | 편집기에서 변수 위에 마우스를 올림 | 그 변수의 값. 화살표를 눌러 펼칠 수 있음 |

**지역 창**

`CalcAverage`의 11번 줄에서 처음 멈췄을 때 지역 창은 다음과 같습니다. Visual Studio 2026에서는 창 아래쪽 탭에 「로컬」이라고 표시되고, 변수는 이름순으로 정렬됩니다.

```text
이름        값                  형식
count       3                   int
i           1                   int
scores      { size=3 }          const std::vector<int,std::allocator<int>> &
total       0                   int
```

![11번 줄에서 멈춘 상태의 로컬 창에 count 3, i 1, scores { size=3 }, total 0이 보이는 화면](./img/26-watch-01-locals.png)

`scores` 왼쪽의 삼각형을 누르면 `[0] 70`, `[1] 85`, `[2] 90`처럼 원소가 펼쳐집니다. 바로 앞 줄 실행으로 값이 바뀐 변수는 빨간 글씨로 표시되므로, `F10`을 누를 때마다 무엇이 바뀌었는지 한눈에 보입니다.

**조사식 창**

**조사식**은 디버거가 멈출 때마다 계산해서 보여 주도록 등록한 식입니다. 조사식 1 창의 빈 줄을 클릭하고 식을 입력한 뒤 `Enter`를 누릅니다. 변수 이름뿐 아니라 계산식과 멤버 함수 호출도 쓸 수 있습니다. 13번 줄에서 멈춘 상태에서 두 식을 넣으면 다음과 같이 보입니다.

```text
이름              값        형식
scores.size()     3         unsigned __int64
total / count     58        int
```

![조사식 1 창에 scores.size() 3과 total / count 58이 보이는 화면](./img/26-watch-02-watch.png)

`total / count`의 형식이 `int`이고 값이 58입니다. 반환형은 `double`이지만 나눗셈 자체는 정수끼리 한 것이 여기서 드러납니다. 가설 2의 근거입니다.

**값을 바꿔서 가설 시험하기**

지역 창과 조사식 창의 값은 직접 고칠 수 있습니다. 코드를 고치고 다시 빌드하지 않아도 "이 값이 이랬다면 결과가 맞을까"를 바로 시험할 수 있습니다.

1. 11번 줄에서 처음 멈췄을 때 지역 창의 `i` 값 1을 두 번 클릭합니다.
2. `0`을 입력하고 `Enter`를 누릅니다. `i`가 0으로 바뀝니다.
3. `F5`를 눌러 끝까지 실행합니다.

콘솔 창에 `평균: 81`이 나옵니다. 반복이 0부터 돌았다면 70이 들어간다는 가설 1이 맞다는 증거입니다. 이렇게 바꾼 값은 이번 실행에만 적용되고 코드는 그대로이므로, 확인한 뒤에는 코드를 직접 고칩니다.

**여러 가지 객체 펼쳐 보기**

`vector`, `string`, 클래스 객체, `unique_ptr`는 디버거가 알아보기 쉽게 정리해서 보여 줍니다. 다음 프로그램의 `return 0;` 줄에 중단점을 걸고 `F5`로 실행합니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Monster
{
public:
    Monster(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};

int main()
{
    vector<int> scores = {70, 85, 90};
    string playerName = "Arin";
    Monster slime("Slime", 30, 5);
    unique_ptr<Monster> boss = make_unique<Monster>("Dragon", 300, 30);

    cout << playerName << "의 점수 " << scores.size() << "개" << endl;
    slime.PrintStatus();
    boss->PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin의 점수 3개
Slime HP 30/30
Dragon HP 300/300
```

멈춘 뒤 지역 창은 다음과 같습니다.

```text
이름          값
scores        { size=3 }
playerName    "Arin"
slime         {m_name="Slime" m_hp=30 m_maxHp=30 ...}
boss          unique_ptr {m_name="Dragon" m_hp=300 m_maxHp=300 ...}
```

| 종류 | 값 칸에 보이는 것 | 펼치면 보이는 것 |
|---|---|---|
| `vector` | 원소 개수 `{ size=3 }` | `[0]`, `[1]`, `[2]` 원소와 `[capacity]` |
| `string` | 따옴표로 감싼 내용 `"Arin"` | 글자 하나하나와 `[size]`, `[capacity]` |
| 클래스 객체 | 멤버 변수 몇 개 | 모든 멤버 변수. `private` 멤버도 보임 |
| `unique_ptr` | 가리키는 객체의 멤버. 비어 있으면 `empty` | 가리키는 객체 |

편집기에서 `scores` 위에 마우스를 올리면 같은 내용이 **데이터 팁**으로 뜹니다. 데이터 팁의 삼각형을 눌러 펼치면 원소가 보입니다. 잠깐 값 하나를 확인할 때는 데이터 팁, 여러 줄을 진행하면서 계속 볼 때는 조사식 창이 편합니다.

![scores 위에 펼친 데이터 팁에 [0] 70, [1] 85, [2] 90이 보이는 화면](./img/26-watch-03-datatip.png)

### 26-6 호출 스택

함수는 다른 함수를 부르고, 그 함수가 또 다른 함수를 부릅니다. 멈춘 순간에 "지금 이 함수를 누가 불렀는가"를 위에서부터 차례로 보여 주는 것이 **호출 스택** 창입니다. C 과정에서 함수가 호출되면 스택에 그 함수의 칸이 쌓이고, 끝나면 치워진다고 배웠습니다. 호출 스택 창은 지금 쌓여 있는 칸들을 맨 위부터 나열한 것입니다.

다음 프로그램은 `Game::Run`이 `Battle::Start`를 부르고, `Battle::Start`가 `CalcDamage`를 부릅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int defense;
};

int CalcDamage(int attack, int defense)
{
    int damage = attack - defense;
    return damage;
}

class Battle
{
public:
    void Start(const Monster& target)
    {
        int damage = CalcDamage(15, target.defense);
        cout << "Arin의 공격! " << target.name << "에게 " << damage << " 피해" << endl;
    }
};

class Game
{
public:
    void Run()
    {
        Battle battle;
        battle.Start(Monster{"Slime", 2});
        battle.Start(Monster{"Orc", 20});
    }
};

int main()
{
    Game game;
    game.Run();
    return 0;
}
```

**실행 결과**

```text
Arin의 공격! Slime에게 13 피해
Arin의 공격! Orc에게 -5 피해
```

피해가 음수로 나왔습니다. `CalcDamage` 안에서 이 값이 만들어지는 순간을 보고, 그때 누가 이 함수를 불렀는지 확인합니다.

1. 14번 줄 `return damage;`에 중단점을 걸고 `F5`를 누릅니다.
2. 첫 번째로 멈췄을 때 `damage`는 13입니다. Slime의 경우이므로 `F5`를 한 번 더 누릅니다.
3. 두 번째로 멈췄을 때 `damage`는 -5입니다. 메뉴에서 **디버그 → 창 → 호출 스택**을 엽니다.

호출 스택 창은 다음과 같습니다.

```text
   이름                                                   언어
➔  CppStudy.exe!CalcDamage(int attack, int defense) 줄 14  C++
   CppStudy.exe!Battle::Start(const Monster & target) 줄 22  C++
   CppStudy.exe!Game::Run() 줄 34                          C++
   CppStudy.exe!main() 줄 41                               C++
   [외부 코드]
```

![호출 스택 창에 CalcDamage 줄 14, Battle::Start 줄 22, Game::Run 줄 34, main 줄 41이 보이는 화면](./img/26-stack-01-callstack.png)

- 맨 위 줄이 지금 멈춘 함수입니다. 노란 화살표가 붙어 있습니다.
- 한 줄 아래로 내려갈수록 "나를 부른 함수"입니다. `CalcDamage`는 `Battle::Start`의 22번 줄에서 불렸고, `Battle::Start`는 `Game::Run`의 34번 줄에서 불렸습니다. 34번 줄은 Orc를 넘긴 두 번째 호출입니다.
- `[외부 코드]`는 `main`을 부른 C 런타임 라이브러리처럼 내가 쓰지 않은 코드를 한 줄로 접어 둔 것입니다.

4. 호출 스택 창에서 `Battle::Start` 줄을 두 번 클릭합니다. 편집기가 22번 줄로 옮겨 가고 초록색 화살표가 그 줄을 가리킵니다. 지역 창도 `Battle::Start`의 지역 변수로 바뀌어 `target`이 `{name="Orc" defense=20}`으로 보입니다.
5. `Game::Run` 줄을 두 번 클릭하면 34번 줄로 갑니다. 다시 맨 위 줄을 두 번 클릭하면 `CalcDamage`로 돌아옵니다.

프레임을 옮겨 다녀도 실행 위치는 그대로입니다. 바뀌는 것은 편집기와 지역 창이 보여 주는 함수뿐입니다. 이렇게 확인해 보면 방어력 20이 공격력 15보다 큰데 `CalcDamage`가 이 경우를 처리하지 않는다는 것을 알 수 있습니다. 고칠 곳은 `CalcDamage` 한 곳입니다. 피해가 1보다 작으면 1로 정하는 `if`를 넣습니다.

### 26-7 조건부 중단점

반복문 안에 중단점을 걸면 반복할 때마다 멈춥니다. 100번 도는 반복에서 38번째만 이상하다면 `F5`를 37번 눌러야 합니다. **조건부 중단점**은 조건식이 참일 때만 멈추는 중단점입니다.

다음 프로그램은 몬스터 100마리에게 공격력 36으로 한 번씩 공격합니다. 방어력은 0부터 39까지 차례로 돌아가며 정해집니다. 공격을 받은 몬스터의 HP는 50보다 커질 수 없어야 합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

struct Monster
{
    int hp;
    int defense;
};

int CalcDamage(int attack, int defense)
{
    return attack - defense;
}

int main()
{
    vector<Monster> monsters;
    for (int i = 0; i < 100; i++)
    {
        monsters.push_back(Monster{50, i % 40});
    }

    const int attack = 36;
    for (int i = 0; i < 100; i++)
    {
        int damage = CalcDamage(attack, monsters[i].defense);
        monsters[i].hp -= damage;
    }

    int healed = 0;
    for (const Monster& m : monsters)
    {
        if (m.hp > 50)
        {
            healed++;
        }
    }
    cout << "공격받고 HP가 오히려 늘어난 몬스터: " << healed << "마리" << endl;
    return 0;
}
```

**실행 결과**

```text
공격받고 HP가 오히려 늘어난 몬스터: 6마리
```

어느 몬스터인지 모른다고 하고, 38번째 몬스터, 곧 `i`가 37일 때 무슨 일이 일어나는지 봅니다.

1. 28번 줄 `monsters[i].hp -= damage;`에 중단점을 겁니다.
2. 빨간 점을 마우스 오른쪽 단추로 클릭하고 **조건**을 고릅니다. 편집기 안에 **중단점 설정** 창이 열립니다.
3. **조건** 확인란이 체크되어 있고, 왼쪽 목록이 **조건식**, 가운데 목록이 **true일 경우**인지 확인합니다.
4. 오른쪽 입력 칸에 `i == 37`을 입력하고 `Enter`를 누른 뒤 **닫기**를 누릅니다. 빨간 점 안에 흰색 `+` 표시가 생깁니다. 조건이 붙은 중단점이라는 뜻입니다.
5. `F5`를 누릅니다. 37번은 지나가고 `i`가 37일 때 한 번만 멈춥니다. 지역 창에서 `damage`는 -1, `monsters[i]`를 펼치면 `hp`는 50, `defense`는 37입니다.
6. `F10`을 한 번 누르면 `hp`가 51이 됩니다. 음수 피해를 빼서 HP가 늘어난 것입니다.

조건 칸에는 C++ 식을 그대로 씁니다. 상황에 따라 다음처럼 바꿉니다.

| 설정 | 입력 | 멈추는 때 |
|---|---|---|
| 조건식, true일 경우 | `i == 37` | 38번째 반복에서 한 번 |
| 조건식, true일 경우 | `damage < 0` | 피해가 음수인 첫 반복. 몇 번째인지 몰라도 됨 |
| 조건식, true일 경우 | `monsters[i].hp < 0` | 어떤 몬스터의 HP가 음수일 때 |
| 적중 횟수, `=` | `38` | 이 줄에 38번째로 도착했을 때 |

증상을 그대로 조건으로 쓰는 `damage < 0`이 가장 실용적입니다. 몇 번째에서 틀리는지 모를 때도 처음으로 틀어지는 순간에 정확히 멈춥니다. **적중 횟수**는 중단점 설정 창의 왼쪽 목록에서 조건식 대신 고르며, 그 줄에 몇 번째로 도착했는지를 기준으로 멈춥니다.

조건부 중단점은 멈출 때마다 조건식을 계산하므로 수백만 번 도는 반복에서는 실행이 눈에 띄게 느려집니다. 그때는 26-10의 로그를 함께 씁니다.

### 26-8 비정상 종료 추적하기

프로그램이 비정상 종료하면 `Ctrl + F5`로 실행했을 때는 종료 코드만 보입니다. `F5`로 실행하면 Visual Studio가 종료 직전의 순간에서 프로그램을 멈춰 주고, 그때 호출 스택을 보면 원인 줄을 찾을 수 있습니다. 자주 만나는 세 가지를 차례로 일으켜 봅니다.

**널 포인터 역참조**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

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

int main()
{
    vector<Monster> monsters = {{"Slime", 30}, {"Goblin", 45}};

    Monster* target = FindMonster(monsters, "Goblin");
    cout << "Goblin HP " << target->hp << endl;

    target = FindMonster(monsters, "Dragon");
    cout << "Dragon HP " << target->hp << endl;
    return 0;
}
```

**실행 결과**

```text
Goblin HP 45
```

`Ctrl + F5`로 실행하면 첫 줄만 출력되고 `-1073741819 코드(0xc0000005)와 함께 종료되었습니다.`가 나옵니다. `0xC0000005`는 C 과정에서 본 **액세스 위반**입니다. `F5`로 실행하면 다음과 같이 진행됩니다.

1. 32번 줄 옆에 노란 화살표가 멈추고 **예외가 발생함** 창이 뜹니다.

   ![32번 줄에서 멈춘 예외가 발생함 창에 읽기 액세스 위반과 target이 nullptr였다는 설명이 보이는 화면](./img/26-crash-01-nullptr.png)

2. 창에는 `예외가 throw됨: 읽기 액세스 위반입니다.`라는 문장과 함께 `target`이 `nullptr`였다는 설명이 나옵니다.
3. 지역 창에서 `target`의 값이 `0x0000000000000000`인 것을 확인합니다.

이 경우는 멈춘 곳이 이미 내 코드입니다. `FindMonster`가 찾지 못하면 `nullptr`를 돌려준다는 약속을 확인하지 않고 썼습니다. `if (target != nullptr)`로 검사한 뒤에 써야 합니다.

**`vector` 범위를 벗어난 인덱스**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int SumDamage(const vector<int>& damages)
{
    int total = 0;
    for (size_t i = 0; i <= damages.size(); i++)
    {
        total += damages[i];
    }
    return total;
}

int main()
{
    vector<int> damages = {15, 22, 8};
    cout << "총 피해 계산 시작" << endl;
    cout << "총 피해: " << SumDamage(damages) << endl;
    return 0;
}
```

**실행 결과**

```text
총 피해 계산 시작
```

Debug 구성에서는 `vector`의 `[]`가 인덱스를 검사합니다. 범위를 벗어나면 Chapter 06에서 만난 오류 창이 뜹니다. 창 제목은 **Debug Assertion Failed!**이고, Expression 줄에 `vector subscript out of range`가 적혀 있습니다. 이번에는 이 창에서 원인 줄을 찾아갑니다.

1. `F5`로 실행해 창이 뜨면 **다시 시도**를 누릅니다. **중단**을 누르면 프로그램이 그냥 끝나고, **다시 시도**를 누르면 디버거가 그 자리에서 멈춥니다.

   ![vector subscript out of range가 적힌 Debug Assertion Failed! 창](./img/26-crash-02-subscript.png)

2. "중단점을 트리거했습니다"라는 창이 뜨면 **중단**을 누릅니다. 편집기에는 처음 보는 `vector` 헤더 파일이 열립니다. 표준 라이브러리 안에서 멈췄기 때문입니다.
3. 호출 스택 창을 봅니다.

```text
   이름
   ucrtbased.dll!...
   CppStudy.exe!std::vector<int,std::allocator<int>>::operator[](const unsigned __int64 _Pos) 줄 1949
➔  CppStudy.exe!SumDamage(const std::vector<int,std::allocator<int>> & damages) 줄 10
   CppStudy.exe!main() 줄 19
   [외부 코드]
```

4. 위에서부터 읽어 내려가다가 **처음으로 나오는 내 함수**를 찾습니다. `ucrtbased.dll`과 `std::vector`는 라이브러리이고, `SumDamage`가 처음 나오는 내 함수입니다. 그 줄을 두 번 클릭합니다.
5. 편집기가 10번 줄 `total += damages[i];`로 옮겨 가고, 지역 창에서 `i`가 3인 것이 보입니다. 원소가 3개이므로 인덱스는 2까지입니다. 조건 `i <= damages.size()`를 `i < damages.size()`로 고칩니다.

라이브러리 안에서 멈췄을 때 그 라이브러리 코드를 읽을 필요는 없습니다. 라이브러리는 잘못된 값을 받은 쪽이고, 잘못된 값을 넘긴 것은 내 코드입니다.

**잡지 않은 예외**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int ParseLevel(const string& text)
{
    return stoi(text);
}

int main()
{
    vector<string> lines = {"3", "7", "abc"};
    for (const string& line : lines)
    {
        int level = ParseLevel(line);
        cout << "레벨 " << level << endl;
    }
    return 0;
}
```

**실행 결과**

```text
레벨 3
레벨 7
```

`"abc"`는 숫자가 아니므로 `stoi`가 `invalid_argument` 예외를 던지고, 아무도 잡지 않습니다. Chapter 20의 잡지 않은 예외와 같은 상황이라서 `Ctrl + F5`로는 `abort() has been called` 창만 보입니다. `F5`로 실행하면 다음과 같습니다.

1. **처리되지 않은 예외** 창이 뜨고, `Microsoft C++ 예외: std::invalid_argument, 메모리 위치 0x...`라는 문장이 보입니다. 어떤 예외인지가 여기에 나옵니다.
2. 호출 스택 창은 다음과 같습니다.

```text
   이름
   KernelBase.dll!...
   vcruntime140d.dll!_CxxThrowException(...)
   CppStudy.exe!std::_Xinvalid_argument(const char * _Message)
   CppStudy.exe!std::stoi(const std::string & _Str, unsigned __int64 * _Idx, int _Base)
➔  CppStudy.exe!ParseLevel(const std::string & text) 줄 8
   CppStudy.exe!main() 줄 16
   [외부 코드]
```

3. 처음 나오는 내 함수 `ParseLevel`을 두 번 클릭하면 8번 줄이고, 지역 창에서 `text`가 `"abc"`입니다. 한 줄 아래 `main`을 두 번 클릭하면 16번 줄이고, `line`이 `"abc"`입니다.

원인은 숫자가 아닌 글자를 그대로 `stoi`에 넘긴 것입니다. 해결 방법은 입력을 먼저 검사하거나, Chapter 20처럼 `try`와 `catch`로 `invalid_argument`를 잡아 "잘못된 줄"로 처리하는 것입니다.

세 경우의 공통 순서를 정리합니다.

| 순서 | 하는 일 |
|---|---|
| 1 | `F5`로 같은 입력을 넣어 다시 실행한다 |
| 2 | 멈춘 창의 문장에서 종류를 읽는다. 액세스 위반, `vector subscript out of range`, 예외 이름 |
| 3 | 호출 스택을 위에서부터 읽어 처음 나오는 내 함수를 두 번 클릭한다 |
| 4 | 그 함수의 지역 변수에서 잘못된 값을 찾는다 |
| 5 | 그 값이 어디서 왔는지 한 줄 아래 프레임으로 내려가며 따라간다 |

### 26-9 포인터와 메모리 문제 찾기

Debug 구성은 메모리를 일부러 눈에 띄는 값으로 채워 둡니다. 쓰레기 값처럼 보이는 숫자가 사실은 "여기는 초기화되지 않았다", "여기는 이미 해제되었다"를 알려 주는 표시입니다.

| 16진수 값 | `int`로 읽으면 | 채우는 때 | 뜻 |
|---|---|---|---|
| `0xCDCDCDCD` | -842150451 | `new`로 받은 직후 | 힙 메모리를 받았지만 아무것도 쓰지 않았음 |
| `0xDDDDDDDD` | -572662307 | `delete`로 해제한 직후 | 이미 해제한 메모리를 읽고 있음 |
| `0xCCCCCCCC` | -858993460 | 함수가 시작될 때 지역 변수 자리 | 스택의 변수를 초기화하지 않았음 |

표의 첫 줄과 셋째 줄은 초기화를 빠뜨린 경우입니다. 생성자가 멤버 `int m_attack;`을 초기화하지 않으면, 힙에 `new`로 만든 객체의 `m_attack`은 -842150451, 스택에 만든 객체의 `m_attack`은 -858993460으로 보입니다. 디버거에서 이런 값을 보면 계산이 틀린 것이 아니라 값을 넣는 코드가 빠졌다는 뜻입니다. Release 구성에서는 메모리를 채우지 않으므로 그때그때 다른 값이 나오고, 0이 나와서 버그가 숨기도 합니다.

**해제된 메모리를 가리키는 포인터**

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

int main()
{
    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Monster>(Monster{"Slime", 30}));
    field.push_back(make_unique<Monster>(Monster{"Goblin", 45}));
    field.push_back(make_unique<Monster>(Monster{"Orc", 80}));

    Monster* target = field[1].get();
    cout << "타깃 HP: " << target->hp << endl;

    field.erase(field.begin() + 1);
    cout << "지운 뒤 타깃 HP: " << target->hp << endl;
    cout << "16진수: " << hex << target->hp << dec << endl;
    return 0;
}
```

**실행 결과(Debug 구성)**

```text
타깃 HP: 45
지운 뒤 타깃 HP: -572662307
16진수: dddddddd
```

`erase`가 `unique_ptr`를 지우면서 Goblin 객체를 `delete`했고, `target`은 그 자리를 계속 가리키는 댕글링 포인터가 되었습니다. 프로그램은 멈추지 않고 `dddddddd`를 읽었습니다. 지역 창에서 `target`을 펼쳤을 때 멤버가 `0xdddddddd` 같은 값으로 가득하면 해제된 메모리를 쓰고 있다고 의심합니다. 이 프로그램도 Release 구성에서는 45가 그대로 나오기도 해서, 버그가 있는 줄 모르고 넘어가기 쉽습니다.

**누수가 생긴 줄 찾기**

Chapter 10의 CRT 누수 보고서는 몇 바이트가 샜는지는 알려 주지만, `new`로 받은 메모리가 어느 줄에서 할당되었는지는 알려 주지 않았습니다. 다음처럼 `new`를 매크로로 바꿔 두면 보고서에 파일 이름과 줄 번호가 나옵니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
using namespace std;

#ifdef _DEBUG
#define new new (_NORMAL_BLOCK, __FILE__, __LINE__)
#endif

struct Item
{
    int id;
    int price;
    int count;
};

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    int* scores = new int[5];
    Item* potion = new Item{1, 50, 3};
    Item* sword = new Item{2, 300, 1};
    cout << "할당 세 번" << endl;

    delete[] scores;
    delete potion;
    return 0;
}
```

**실행 결과**

```text
할당 세 번
```

`F5`로 실행한 뒤 출력 창에는 다음 보고서가 나옵니다.

**실행 결과(한 예)**

```text
Detected memory leaks!
Dumping objects ->
CppStudy.cpp(24) : {181} normal block at 0x000001E8D7D7C060, 12 bytes long.
 Data: <    ,       > 02 00 00 00 2C 01 00 00 01 00 00 00
Object dump complete.
```

- `#define new new (_NORMAL_BLOCK, __FILE__, __LINE__)`는 소스 파일의 `new`를 디버그 힙에 파일 이름과 줄 번호를 넘기는 형태로 바꿉니다. Debug 구성에만 있는 기능이므로 `#ifdef _DEBUG`로 감쌌습니다. 모든 `#include`보다 아래에 적어야 헤더 파일 안의 `new`를 건드리지 않습니다.
- `CppStudy.cpp(24)`는 24번 줄 `Item* sword = new Item{2, 300, 1};`에서 받은 메모리가 남았다는 뜻입니다. Visual Studio에서는 파일 이름 앞에 전체 경로가 붙습니다.
- `Data:`의 `02 00 00 00`은 `id` 2, `2C 01 00 00`은 `price` 300, `01 00 00 00`은 `count` 1입니다.

메모리 실수를 디버거에서 알아보는 표지를 정리합니다.

| 보이는 것 | 의심할 것 |
|---|---|
| 값이 `0xCDCDCDCD`, `0xCCCCCCCC` | 초기화하지 않은 변수나 멤버 |
| 값이 `0xDDDDDDDD` | 해제한 뒤에 쓰는 포인터나 참조 |
| 포인터 값이 `0x0000000000000000` | `nullptr` 검사 누락 |
| 포인터 값이 `0xCCCCCCCCCCCCCCCC` | 초기화하지 않은 포인터 |
| 출력 창의 `Detected memory leaks!` | `delete` 누락. 위의 매크로로 줄을 찾음 |

### 26-10 로그로 추적하기

디버거로 멈추는 것이 어울리지 않는 경우도 있습니다. 게임처럼 시간에 따라 움직이는 프로그램은 멈추는 순간 흐름이 달라지고, 수천 번 도는 반복에서 한 번씩 멈추면 끝이 없습니다. 이럴 때는 실행 중에 정보를 출력해 두고 끝난 뒤에 읽습니다. 이렇게 남기는 출력을 **로그**라고 합니다.

로그는 프로그램의 원래 출력과 섞이지 않도록 `cerr`로 보냅니다. 어느 줄에서 찍었는지 알 수 있도록 C 과정에서 배운 `__FILE__`과 `__LINE__`을 함께 찍습니다. Debug 구성에서만 켜지도록 `#ifdef _DEBUG`로 감싸면 Release 구성에서는 로그 코드가 통째로 사라집니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

string FileNameOf(const string& path)
{
    size_t pos = path.rfind('\\');
    if (pos == string::npos)
    {
        return path;
    }
    return path.substr(pos + 1);
}

#ifdef _DEBUG
#define LOG(msg) cerr << "[" << FileNameOf(__FILE__) << ":" << __LINE__ << "] " << msg << endl
#else
#define LOG(msg)
#endif

int CalcDamage(int attack, int defense)
{
    LOG("입력 attack=" << attack << " defense=" << defense);
    int damage = attack - defense;
    if (damage < 1)
    {
        LOG("최소 피해 1 적용");
        damage = 1;
    }
    LOG("결과 " << damage);
    return damage;
}

int main()
{
    int toSlime = CalcDamage(15, 2);
    cout << "Slime에게 " << toSlime << " 피해" << endl;

    int toOrc = CalcDamage(15, 20);
    cout << "Orc에게 " << toOrc << " 피해" << endl;
    return 0;
}
```

**실행 결과(Debug 구성)**

```text
[CppStudy.cpp:23] 입력 attack=15 defense=2
[CppStudy.cpp:30] 결과 13
Slime에게 13 피해
[CppStudy.cpp:23] 입력 attack=15 defense=20
[CppStudy.cpp:27] 최소 피해 1 적용
[CppStudy.cpp:30] 결과 1
Orc에게 1 피해
```

**실행 결과(Release 구성)**

```text
Slime에게 13 피해
Orc에게 1 피해
```

- `LOG("결과 " << damage)`처럼 인자에 `<<`를 이어 쓸 수 있습니다. 매크로가 `msg` 자리에 글자를 그대로 붙여 넣어 `cerr << ... << "결과 " << damage << endl`이 되기 때문입니다.
- Visual Studio에서 `__FILE__`은 소스 파일의 전체 경로입니다. 너무 길어서 `FileNameOf`로 마지막 `\` 뒤의 파일 이름만 잘라 냈습니다.
- 로그는 **입력**, **어느 분기로 갔는지**, **결과** 세 가지를 남깁니다. 두 번째 호출에서 `최소 피해 1 적용` 줄이 찍힌 것으로 `if` 안으로 들어갔다는 것을 확인할 수 있습니다. 26-6에서 음수 피해가 나던 Orc의 경우입니다.
- Release 구성에서는 `LOG(...)`가 빈 매크로로 바뀌어 `;`만 남습니다. 로그를 지우지 않아도 완성된 프로그램에는 영향이 없습니다.
- `cerr`는 `cout`과 같은 콘솔 창에 보이지만 다른 통로입니다. 그래서 나중에 로그만 따로 파일로 모으도록 바꾸기 쉽습니다.

디버거와 로그는 서로 대신하는 도구가 아니라 상황에 맞춰 고르는 도구입니다.

| 기준 | 디버거 | 로그 |
|---|---|---|
| 준비 | 중단점 클릭만 하면 됨 | 코드에 줄을 넣고 다시 빌드 |
| 보이는 것 | 멈춘 순간의 모든 변수 | 찍기로 정한 값만 |
| 시간 | 멈춘 동안 프로그램이 기다림 | 프로그램이 원래 속도로 돌아감 |
| 반복이 많을 때 | 조건부 중단점이 필요하고 느려짐 | 전부 남기고 나중에 찾아 읽음 |
| 흐름 전체 보기 | 한 순간씩만 보임 | 처음부터 끝까지 순서대로 남음 |
| 남기기 | 디버깅을 끝내면 사라짐 | 파일로 남겨 비교할 수 있음 |

### 26-11 `assert`

함수를 만들 때는 늘 무언가를 가정합니다. `CalcAverage`는 점수가 하나 이상 있다고 가정하고 `count`로 나눕니다. 이 가정을 주석으로만 적어 두면 아무도 검사하지 않습니다. `<cassert>`의 **`assert`**는 가정을 코드로 적고, 실행 중에 그 가정이 깨지면 그 자리에서 프로그램을 멈추는 매크로입니다.

```cpp
#include <cassert>
#include <iostream>
#include <vector>
using namespace std;

double CalcAverage(const vector<int>& scores)
{
    int count = static_cast<int>(scores.size());
    assert(count > 0);

    int total = 0;
    for (int i = 0; i < count; i++)
    {
        total += scores[i];
    }
    return static_cast<double>(total) / count;
}

int main()
{
    vector<int> scores = {70, 85, 90};
    cout << "평균: " << CalcAverage(scores) << endl;

    vector<int> empty;
    double average = CalcAverage(empty);
    cout << "빈 목록의 평균: " << average << endl;
    return 0;
}
```

**실행 결과(Debug 구성)**

```text
평균: 81.6667
Assertion failed: count > 0, file CppStudy.cpp, line 9
```

![콘솔 창의 Assertion failed 줄과 abort() has been called가 적힌 Debug Error! 창](./img/26-assert-01-debug-error.png)

- `assert(조건);`은 조건이 참이면 아무 일도 하지 않습니다. 첫 번째 호출은 `count`가 3이라 그냥 지나갑니다.
- 조건이 거짓이면 조건식의 글자, 파일 이름, 줄 번호를 `cerr`로 출력하고 프로그램을 강제로 끝냅니다. Visual Studio에서는 `file` 뒤에 소스 파일의 전체 경로가 나옵니다.
- 강제 종료는 `abort`로 하므로 Debug 구성에서는 `abort() has been called`라고 적힌 **Debug Error!** 창이 뜹니다. `F5`로 실행했다면 이 창에서 **다시 시도**를 누릅니다. 디버거가 멈추고, 호출 스택에서 처음 나오는 내 함수 `CalcAverage`를 두 번 클릭하면 9번 줄 `assert(count > 0);`이 보입니다. 한 줄 아래 `main`을 두 번 클릭하면 빈 목록을 넘긴 25번 줄이 보입니다.

`assert`는 C 과정에서 배운 `NDEBUG` 매크로가 정의되어 있으면 빈 문장으로 바뀝니다. Visual Studio의 Release 구성은 `NDEBUG`를 정의하므로, Release 구성에서는 `assert`가 통째로 사라집니다. 도구 모음의 구성 목록을 **Release**로 바꾸고 같은 프로그램을 실행하면 다음과 같습니다.

**실행 결과(Release 구성)**

```text
평균: 81.6667
빈 목록의 평균: -nan(ind)
```

검사가 사라졌으므로 0으로 나눈 결과인 `-nan(ind)`, 곧 "숫자가 아님"이 그대로 출력되었습니다. `assert`는 개발하는 동안 실수를 빨리 드러내는 도구이고, 완성된 프로그램을 지키는 장치가 아닙니다.

**`assert` 안에 꼭 필요한 일을 넣지 않기**

Release 구성에서 `assert`가 사라진다는 것은 괄호 안의 식도 실행되지 않는다는 뜻입니다.

```cpp
#include <cassert>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

bool RemoveItem(vector<string>& items, const string& name)
{
    for (size_t i = 0; i < items.size(); i++)
    {
        if (items[i] == name)
        {
            items.erase(items.begin() + i);
            return true;
        }
    }
    return false;
}

int main()
{
    vector<string> items = {"Potion", "Sword", "Shield"};
    assert(RemoveItem(items, "Potion"));
    cout << "남은 아이템: " << items.size() << "개" << endl;
    return 0;
}
```

| 구성 | 실행 결과 |
|---|---|
| Debug | `남은 아이템: 2개` |
| Release | `남은 아이템: 3개` |

Release 구성에서는 `RemoveItem` 호출 자체가 사라져서 아이템이 지워지지 않았습니다. 해야 할 일은 `assert` 밖에서 하고, `assert`에는 결과만 넘깁니다.

```cpp
bool removed = RemoveItem(items, "Potion");
assert(removed);
```

이렇게 고치면 두 구성 모두 `남은 아이템: 2개`가 나옵니다.

**`assert`와 예외 나눠 쓰기**

Chapter 20에서는 함수에 불가능한 인자가 들어오는 것도 예외로 알렸습니다. `assert`도 같은 상황을 알릴 수 있지만 Release 구성에서 사라진다는 점이 다릅니다. 그래서 둘은 맡는 일이 다릅니다.

| 기준 | `assert` | 예외 |
|---|---|---|
| 잡는 실수 | 프로그래머의 실수. 일어나면 안 되는 일 | 실행 중에 일어날 수 있는 일 |
| 예 | 빈 목록으로 평균 계산, 인덱스가 크기보다 큼, `nullptr`를 넘기지 않기로 한 함수에 `nullptr` | 세이브 파일이 없음, 사용자가 숫자 대신 글자를 입력함, 네트워크 끊김 |
| Release 구성 | 사라짐 | 그대로 동작함 |
| 일어난 뒤 | 프로그램이 멈추고 코드를 고침 | `catch`에서 다시 묻기, 기본값 쓰기 같은 대처를 함 |

판단 기준은 "코드를 고쳐서 없앨 수 있는가"입니다. 내 프로그램 안의 약속이라서 호출하는 쪽 코드를 고치면 다시는 안 생기는 일이면 `assert`, 코드가 완벽해도 사용자 입력이나 파일처럼 바깥 사정으로 생길 수 있는 일이면 예외입니다. Release 구성에서도 반드시 막아야 하는 검사라면 프로그래머의 실수라도 예외를 씁니다.

### 26-12 `static_assert`

`assert`는 실행해야 검사합니다. 그런데 자료형의 크기나 상수 값처럼 **빌드할 때 이미 정해지는 것**은 실행할 필요 없이 컴파일러가 검사할 수 있습니다. **`static_assert`**는 컴파일 시간에 조건을 검사해서, 거짓이면 빌드를 실패시킵니다. 헤더 파일 없이 바로 쓸 수 있습니다.

```cpp
#include <iostream>
using namespace std;

struct SaveHeader
{
    char magic[4];
    int version;
    int playerCount;
    int checksum;
};

static_assert(sizeof(SaveHeader) == 16, "저장 형식 크기가 바뀜");

constexpr int MaxParty = 4;
static_assert(MaxParty <= 8);

int main()
{
    cout << "SaveHeader 크기: " << sizeof(SaveHeader) << "바이트" << endl;
    cout << "최대 파티 인원: " << MaxParty << "명" << endl;
    return 0;
}
```

**실행 결과**

```text
SaveHeader 크기: 16바이트
최대 파티 인원: 4명
```

- `static_assert(조건, "메시지");`의 조건은 컴파일할 때 값을 알 수 있는 식이어야 합니다. `sizeof`, `constexpr` 상수, 리터럴이 해당합니다.
- 메시지는 빼도 됩니다. 이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).
- 조건이 참이면 아무 코드도 남기지 않습니다. 실행 결과에도, 실행 속도에도 영향이 없습니다.

`SaveHeader`는 파일에 그대로 쓰는 구조체라고 합시다. 누군가 `bool hardcore;` 멤버를 추가하면 C 과정에서 배운 패딩 때문에 크기가 20바이트로 바뀌고, 예전에 저장한 파일을 읽을 수 없게 됩니다. 이 변경을 빌드 단계에서 막습니다.

```cpp
struct SaveHeader
{
    char magic[4];
    int version;
    int playerCount;
    int checksum;
    bool hardcore;
};
```

빌드하면 다음 오류가 납니다.

```text
CppStudy.cpp(13): error C2338: static assertion failed: '저장 형식 크기가 바뀜'
```

`MaxParty`를 10으로 바꾸면 메시지 없는 두 번째 검사가 실패합니다.

```text
CppStudy.cpp(15): error C2607: 정적 어설션이 실패했습니다.
```

메시지를 적어 둔 쪽이 무엇이 잘못되었는지 바로 알려 줍니다. 그래서 메시지는 "무엇을 지키려는 검사인가"를 적습니다.

| 구분 | `assert` | `static_assert` |
|---|---|---|
| 검사하는 때 | 실행할 때 | 빌드할 때 |
| 검사할 수 있는 것 | 변수 값을 포함한 모든 식 | 컴파일 시간에 정해지는 식 |
| 실패하면 | 프로그램이 멈춤 | 빌드가 실패함 |
| Release 구성 | 사라짐 | 언제나 검사함 |

### 26-13 테스트가 필요한 이유

버그 하나를 고치면 다른 곳이 깨지는 일이 자주 있습니다. 예전에 잘 되던 기능이 새 수정 때문에 다시 틀리는 것을 **회귀**라고 합니다. 회귀를 막으려면 수정할 때마다 예전 기능도 다시 확인해야 하는데, 손으로 매번 확인하기는 어렵습니다.

다음 프로그램은 점수를 등급으로 바꾸는 `GradeOf`를 여러 점수로 확인합니다. 100을 넘는 점수는 잘못된 점수이므로 `?`가 나와야 합니다.

```cpp
#include <iostream>
using namespace std;

char GradeOf(int score)
{
    if (score >= 90)
    {
        return 'A';
    }
    else if (score >= 80)
    {
        return 'B';
    }
    else if (score >= 70)
    {
        return 'C';
    }
    else if (score >= 60)
    {
        return 'D';
    }
    return 'F';
}

void Check(int score, char expected)
{
    char actual = GradeOf(score);
    cout << score << "점: 기대 " << expected << ", 실제 " << actual;
    cout << (actual == expected ? "  통과" : "  실패") << endl;
}

int main()
{
    Check(95, 'A');
    Check(90, 'A');
    Check(89, 'B');
    Check(60, 'D');
    Check(59, 'F');
    Check(101, '?');
    return 0;
}
```

**실행 결과**

```text
95점: 기대 A, 실제 A  통과
90점: 기대 A, 실제 A  통과
89점: 기대 B, 실제 B  통과
60점: 기대 D, 실제 D  통과
59점: 기대 F, 실제 F  통과
101점: 기대 ?, 실제 A  실패
```

101점의 버그를 고치려고 `A`의 조건을 다음처럼 바꿨다고 합시다.

```cpp
if (score > 90 && score <= 100)
{
    return 'A';
}
else if (score > 100)
{
    return '?';
}
```

같은 `main`으로 다시 실행합니다.

**실행 결과**

```text
95점: 기대 A, 실제 A  통과
90점: 기대 A, 실제 B  실패
89점: 기대 B, 실제 B  통과
60점: 기대 D, 실제 D  통과
59점: 기대 F, 실제 F  통과
101점: 기대 ?, 실제 ?  통과
```

101점은 고쳐졌지만 `>=`를 `>`로 바꾸는 바람에 잘 되던 90점이 `B`가 되었습니다. 101점만 확인했다면 이 회귀를 모르고 넘어갔을 것입니다. 예전에 확인한 경우를 모두 코드로 남겨 두었기 때문에 수정하자마자 드러났습니다.

이렇게 함수 하나에 정해진 입력을 넣고 결과를 기대값과 비교하는 작은 프로그램을 **단위 테스트**라고 합니다. 단위는 함수나 클래스처럼 따로 떼어 확인할 수 있는 작은 조각을 말합니다. 단위 테스트는 코드를 고칠 때마다 다시 실행합니다. 몇 초 만에 끝나므로 부담이 없고, 실패한 줄이 곧 회귀가 생긴 곳입니다.

### 26-14 테스트하기 쉬운 코드

테스트는 함수를 부르고 결과를 비교합니다. 그러려면 함수가 결과를 **반환값**으로 돌려줘야 합니다. 다음 함수는 테스트할 수 없습니다.

```cpp
void AttackFromInput()
{
    int attack = 0;
    int defense = 0;
    cout << "공격력과 방어력: ";
    cin >> attack >> defense;

    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    cout << "피해 " << damage << endl;
}
```

- 입력을 `cin`에서 직접 읽으므로 테스트 코드가 값을 넘길 수 없습니다. 테스트할 때마다 사람이 키보드로 입력해야 합니다.
- 결과를 `cout`으로 출력만 하고 돌려주지 않으므로 테스트 코드가 결과를 받아 비교할 수 없습니다.
- 입력, 계산, 출력이 한 함수에 섞여 있어서, 계산이 틀렸는지 출력이 틀렸는지 나눠 볼 수 없습니다.

계산만 떼어 내서 값을 받고 값을 돌려주는 함수로 만듭니다. 입력과 출력은 `main`이 맡습니다. 치명타 여부도 함수 안에서 정하지 않고 매개변수로 받습니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense, bool critical)
{
    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    if (critical)
    {
        damage *= 2;
    }
    return damage;
}

int main()
{
    int attack = 0;
    int defense = 0;
    cout << "공격력과 방어력: ";
    cin >> attack >> defense;
    cout << "피해 " << CalcDamage(attack, defense, false) << endl;
    cout << "치명타 피해 " << CalcDamage(attack, defense, true) << endl;
    return 0;
}
```

`15 20`을 입력했을 때의 실행 결과입니다.

**실행 결과**

```text
공격력과 방어력: 15 20
피해 1
치명타 피해 2
```

이제 `CalcDamage(15, 20, true) == 2`처럼 한 줄로 확인할 수 있습니다. 입출력이 없는 이런 함수는 같은 인자를 넣으면 언제나 같은 결과가 나오므로 테스트하기 가장 쉽습니다.

**난수는 밖에서 받기**

치명타처럼 난수로 정하는 일은 실행할 때마다 결과가 달라서 테스트할 수 없어 보입니다. Chapter 19의 `mt19937`은 같은 **시드**로 만들면 언제나 같은 순서의 수를 내놓습니다. 함수 안에서 `random_device`로 엔진을 만들지 말고, 엔진을 참조 매개변수로 받으면 테스트에서는 시드를 고정한 엔진을 넘길 수 있습니다.

```cpp
#include <iostream>
#include <random>
using namespace std;

bool RollCritical(mt19937& rng, int percent)
{
    uniform_int_distribution<int> dist(1, 100);
    return dist(rng) <= percent;
}

int main()
{
    mt19937 first(42);
    mt19937 second(42);

    cout << "first : ";
    for (int i = 0; i < 10; i++)
    {
        cout << (RollCritical(first, 30) ? 'O' : '.');
    }
    cout << endl;

    cout << "second: ";
    for (int i = 0; i < 10; i++)
    {
        cout << (RollCritical(second, 30) ? 'O' : '.');
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
first : ...O....O.
second: ...O....O.
```

시드가 같은 두 엔진이 똑같은 치명타 순서를 만들었습니다. 몇 번을 다시 실행해도 같습니다. 게임에서는 `random_device`로 시드를 정한 엔진을 넘기고, 테스트에서는 시드를 고정한 엔진을 넘깁니다. 확률이 0일 때 한 번도 치명타가 안 나는지, 100일 때 언제나 나는지도 확인할 수 있습니다.

테스트하기 쉬운 함수의 조건을 정리합니다.

| 조건 | 바꾸는 방법 |
|---|---|
| 필요한 값을 모두 매개변수로 받는다 | `cin`, 전역 변수 대신 매개변수 |
| 결과를 반환값으로 돌려준다 | `cout` 대신 `return` |
| 실행마다 달라지는 것은 밖에서 받는다 | 난수 엔진, 현재 시각을 매개변수로 |
| 한 가지 일만 한다 | 입력, 계산, 출력을 다른 함수로 나눔 |

### 26-15 가장 단순한 테스트 프로그램

게임과 테스트가 같은 `CalcDamage`를 쓰도록 파일을 나눕니다. 계산은 `Damage.cpp`에 두고, 게임의 `main`과 테스트의 `main`을 서로 다른 실행 파일로 만듭니다. 한 실행 파일에는 `main`이 하나만 있어야 하기 때문입니다.

```text
Damage
├── CMakeLists.txt
├── src
│   ├── Damage.h
│   ├── Damage.cpp
│   └── main.cpp
└── tests
    └── test_damage.cpp
```

```cpp
// src/Damage.h
#pragma once

#include <random>

int CalcDamage(int attack, int defense, bool critical);
bool RollCritical(std::mt19937& rng, int percent);
```

```cpp
// src/Damage.cpp
#include "Damage.h"

int CalcDamage(int attack, int defense, bool critical)
{
    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    if (critical)
    {
        damage *= 2;
    }
    return damage;
}

bool RollCritical(std::mt19937& rng, int percent)
{
    std::uniform_int_distribution<int> dist(1, 100);
    return dist(rng) <= percent;
}
```

```cpp
// src/main.cpp
#include <iostream>
#include <random>
#include "Damage.h"
using namespace std;

int main()
{
    random_device rd;
    mt19937 rng(rd());

    for (int turn = 1; turn <= 3; turn++)
    {
        bool critical = RollCritical(rng, 30);
        int damage = CalcDamage(15, 2, critical);
        cout << turn << "턴: Arin의 공격! Slime에게 " << damage << " 피해";
        if (critical)
        {
            cout << " (치명타)";
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과(한 예)**

```text
1턴: Arin의 공격! Slime에게 26 피해 (치명타)
2턴: Arin의 공격! Slime에게 26 피해 (치명타)
3턴: Arin의 공격! Slime에게 13 피해
```

`CMakeLists.txt`에는 Chapter 25에서 배운 대로 실행 파일 타깃을 두 개 만듭니다. 테스트 타깃은 테스트 코드와 시험할 `Damage.cpp`를 함께 빌드합니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Damage LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(game src/main.cpp src/Damage.cpp)
add_executable(test_damage tests/test_damage.cpp src/Damage.cpp)

target_include_directories(test_damage PRIVATE src)

if (MSVC)
    target_compile_options(game PRIVATE /source-charset:utf-8)
    target_compile_options(test_damage PRIVATE /source-charset:utf-8)
endif()
```

**`assert`로 만든 첫 테스트**

먼저 26-11의 `assert`로 테스트를 만들어 봅니다.

```cpp
// tests/test_damage.cpp
#include <cassert>
#include <iostream>
#include "Damage.h"
using namespace std;

int main()
{
    assert(CalcDamage(15, 2, false) == 13);
    assert(CalcDamage(15, 20, false) == 1);
    assert(CalcDamage(15, 20, true) == 2);
    assert(CalcDamage(15, 2, true) == 26);
    cout << "모든 테스트 통과" << endl;
    return 0;
}
```

`cmake --build build`로 빌드하고 `build\Debug\test_damage.exe`를 실행하면 `모든 테스트 통과`가 나옵니다. 이제 누군가 치명타를 "공격력을 두 배로"로 바꿨다고 합시다.

```cpp
int CalcDamage(int attack, int defense, bool critical)
{
    if (critical)
    {
        attack *= 2;
    }
    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    return damage;
}
```

치명타 피해가 (15 - 2) × 2 = 26이 아니라 15 × 2 - 2 = 28이 됩니다. 테스트를 다시 빌드해 실행합니다.

**실행 결과(Debug 구성, 한 예)**

```text
Assertion failed: CalcDamage(15, 20, true) == 2, file C:\cpp\Damage\tests\test_damage.cpp, line 11
```

**실행 결과(Release 구성)**

```text
모든 테스트 통과
```

`assert` 테스트에는 문제가 세 가지 있습니다.

- 첫 실패에서 프로그램이 멈춥니다. 12번 줄의 `CalcDamage(15, 2, true) == 26`도 틀렸지만 검사되지 않았습니다. 실패가 몇 개인지 한 번에 알 수 없습니다.
- Release 구성에서는 검사가 모두 사라져서, 버그가 있는데도 `모든 테스트 통과`가 나옵니다. 테스트를 Release 구성으로 돌리면 아무것도 확인하지 않습니다.
- 멈출 때마다 오류 창이 떠서 사람이 눌러 줘야 합니다. 26-17처럼 테스트를 자동으로 돌릴 수 없습니다.

**`CHECK` 매크로로 바꾸기**

실패해도 멈추지 않고, 실패한 곳을 출력하고, 실패 수를 세는 매크로를 직접 만듭니다. C 과정에서 배운 문자열화 연산자 `#`와 `do { ... } while (0)`을 씁니다.

```cpp
// tests/test_damage.cpp
#include <iostream>
#include <random>
#include "Damage.h"
using namespace std;

int g_checkCount = 0;
int g_failCount = 0;

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        g_checkCount++;                                          \
        if (!(expr))                                             \
        {                                                        \
            g_failCount++;                                       \
            cerr << __FILE__ << "(" << __LINE__ << "): 실패: "   \
                 << #expr << endl;                               \
        }                                                        \
    } while (0)

void TestCalcDamage()
{
    CHECK(CalcDamage(15, 2, false) == 13);
    CHECK(CalcDamage(15, 14, false) == 1);
    CHECK(CalcDamage(15, 15, false) == 1);
    CHECK(CalcDamage(15, 20, false) == 1);
    CHECK(CalcDamage(15, 2, true) == 26);
    CHECK(CalcDamage(15, 20, true) == 2);
}

void TestRollCritical()
{
    mt19937 rng(42);
    bool anyCritical = false;
    bool allCritical = true;
    for (int i = 0; i < 100; i++)
    {
        if (RollCritical(rng, 0))
        {
            anyCritical = true;
        }
        if (!RollCritical(rng, 100))
        {
            allCritical = false;
        }
    }
    CHECK(!anyCritical);
    CHECK(allCritical);

    mt19937 first(7);
    mt19937 second(7);
    bool same = true;
    for (int i = 0; i < 20; i++)
    {
        if (RollCritical(first, 30) != RollCritical(second, 30))
        {
            same = false;
        }
    }
    CHECK(same);
}

int main()
{
    TestCalcDamage();
    TestRollCritical();

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

치명타 버그가 있는 `Damage.cpp`로 실행한 결과입니다. Debug 구성과 Release 구성의 결과가 같습니다.

**실행 결과(한 예)**

```text
C:\cpp\Damage\tests\test_damage.cpp(28): 실패: CalcDamage(15, 2, true) == 26
C:\cpp\Damage\tests\test_damage.cpp(29): 실패: CalcDamage(15, 20, true) == 2
검사 9개, 실패 2개
```

버그를 되돌리고 다시 실행하면 다음과 같습니다.

**실행 결과**

```text
검사 9개, 실패 0개
```

- `#expr`는 인자로 받은 식을 그대로 문자열로 바꿉니다. 그래서 실패한 식이 글자 그대로 출력됩니다.
- `__FILE__`과 `__LINE__`은 `CHECK`를 쓴 자리의 파일과 줄 번호로 바뀝니다. 컴파일러의 오류 메시지와 같은 `파일(줄)` 모양이라 고칠 곳을 바로 찾을 수 있습니다.
- 실패해도 다음 검사로 넘어가므로, 두 실패가 모두 보입니다. 하나는 방어력이 작을 때, 하나는 클 때 틀린다는 것을 함께 보고 원인을 좁힐 수 있습니다.
- 실패가 하나라도 있으면 `main`이 1을 돌려줍니다. 0이 아닌 종료 코드는 "실패했다"는 약속이고, 다음 절의 CTest가 이 값으로 통과와 실패를 판단합니다.
- `assert`가 아니므로 Release 구성에서도 똑같이 검사합니다.

| 비교 | `assert` 테스트 | `CHECK` 테스트 |
|---|---|---|
| 첫 실패 뒤 | 멈춤 | 다음 검사로 계속 |
| Release 구성 | 아무것도 검사하지 않음 | 똑같이 검사 |
| 실패 보고 | 식, 파일, 줄 | 식, 파일, 줄, 실패 수 |
| 종료 코드 | 실패하면 비정상 종료 | 실패하면 1, 통과하면 0 |

### 26-16 테스트 케이스 고르기

입력이 될 수 있는 값을 모두 넣어 볼 수는 없습니다. 그래서 버그가 숨어 있을 만한 값을 골라 **테스트 케이스**로 만듭니다. 테스트 케이스는 입력 하나와 그때 기대하는 결과 하나의 짝입니다. 세 종류를 고루 고릅니다.

| 종류 | 고르는 값 | 찾아내는 버그 |
|---|---|---|
| 정상값 | 흔히 들어오는 평범한 값 | 기본 계산이 틀림 |
| 경계값 | 0, 1, 최댓값, 조건이 바뀌는 바로 그 값과 그 양옆 | `<`와 `<=`를 헷갈림, 하나 모자라거나 넘침 |
| 오류 상황 | 들어오면 안 되는 값 | 검사 누락, 예외를 던지지 않음 |

버그는 경계에 몰려 있습니다. 26-13의 회귀도 90점이라는 경계값에서 드러났습니다. 조건문이 `score >= 90`이면 89, 90 두 값을 모두 넣어야 `>=`가 `>`로 바뀌었을 때 잡을 수 있습니다.

`GradeOf`가 0\~100이 아닌 점수를 받으면 `invalid_argument` 예외를 던지도록 바꾸고, 세 종류의 케이스를 고릅니다.

| 종류 | 입력 | 기대 결과 |
|---|---|---|
| 정상값 | 95, 75 | `A`, `C` |
| 경계값 | 100, 90, 89, 60, 59, 0 | `A`, `A`, `B`, `D`, `F`, `F` |
| 오류 상황 | -1, 101 | `invalid_argument` 예외 |
| 오류가 아님 | 50 | 예외 없음 |

예외가 나는지를 확인할 때는 `try`와 `catch`로 감싼 도우미 함수를 만들어 `bool`로 바꿉니다. 그러면 `CHECK` 하나로 확인할 수 있습니다.

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

int g_checkCount = 0;
int g_failCount = 0;

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        g_checkCount++;                                          \
        if (!(expr))                                             \
        {                                                        \
            g_failCount++;                                       \
            cerr << __FILE__ << "(" << __LINE__ << "): 실패: "   \
                 << #expr << endl;                               \
        }                                                        \
    } while (0)

char GradeOf(int score)
{
    if (score < 0 || score > 100)
    {
        throw invalid_argument("점수는 0~100이어야 합니다");
    }
    if (score >= 90)
    {
        return 'A';
    }
    else if (score >= 80)
    {
        return 'B';
    }
    else if (score >= 70)
    {
        return 'C';
    }
    else if (score >= 60)
    {
        return 'D';
    }
    return 'F';
}

bool ThrowsInvalidArgument(int score)
{
    try
    {
        GradeOf(score);
    }
    catch (const invalid_argument&)
    {
        return true;
    }
    return false;
}

int main()
{
    CHECK(GradeOf(95) == 'A');
    CHECK(GradeOf(75) == 'C');

    CHECK(GradeOf(100) == 'A');
    CHECK(GradeOf(90) == 'A');
    CHECK(GradeOf(89) == 'B');
    CHECK(GradeOf(60) == 'D');
    CHECK(GradeOf(59) == 'F');
    CHECK(GradeOf(0) == 'F');

    CHECK(ThrowsInvalidArgument(-1));
    CHECK(ThrowsInvalidArgument(101));
    CHECK(!ThrowsInvalidArgument(50));

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

**실행 결과**

```text
검사 11개, 실패 0개
```

- `ThrowsInvalidArgument`는 `GradeOf`가 `invalid_argument`를 던지면 `true`, 아무것도 던지지 않고 끝나면 `false`를 돌려줍니다.
- `CHECK(!ThrowsInvalidArgument(50))`은 정상 점수에서 예외가 **나지 않는지**를 확인합니다. 0점도 정상 점수이므로, 검사 조건을 `score <= 0`처럼 잘못 쓰면 `GradeOf(0)`에서 예외가 나 아래 설명처럼 테스트 프로그램이 멈춥니다.
- 다른 종류의 예외를 던지면 `catch`에 걸리지 않고 테스트 프로그램이 멈춥니다. 그것도 실패를 알려 주는 결과입니다.

클래스의 멤버 함수도 같은 방법으로 고릅니다. 26-18의 `Inventory::Remove(name, count)`는 아이템을 `count`개 빼고, 그만큼 없으면 아무것도 빼지 않고 `false`를 돌려줍니다. Potion 3개가 든 가방으로 케이스를 고르면 다음과 같습니다.

| 종류 | 호출 | 기대 반환값 | 기대하는 남은 개수 |
|---|---|---|---|
| 정상값 | `Remove("Potion", 1)` | `true` | 2 |
| 경계값 | `Remove("Potion", 3)` | `true` | 0 |
| 경계값 | `Remove("Potion", 4)` | `false` | 3 |
| 오류 상황 | `Remove("Sword", 1)` | `false` | Potion 3 그대로 |

반환값만 확인하지 말고, 호출 뒤의 상태도 함께 확인합니다. `Remove("Potion", 4)`가 `false`를 돌려주면서 몰래 3개를 빼 버리는 버그는 남은 개수를 봐야 잡힙니다.

### 26-17 CMake와 CTest

테스트 실행 파일이 여러 개가 되면 하나씩 실행해서 결과를 읽기 번거롭습니다. **CTest**는 CMake에 들어 있는 테스트 실행 도구입니다. `CMakeLists.txt`에 테스트를 등록해 두면 명령 하나로 모두 실행하고, 각 테스트의 종료 코드가 0이면 통과, 0이 아니면 실패로 집계합니다.

26-15의 `CMakeLists.txt` 끝에 두 줄을 추가합니다.

```cmake
enable_testing()
add_test(NAME damage COMMAND test_damage)
```

| 명령 | 뜻 |
|---|---|
| `enable_testing()` | 이 프로젝트에서 CTest를 쓰겠다고 알림. `add_test`보다 먼저 적음 |
| `add_test(NAME damage COMMAND test_damage)` | `damage`라는 이름의 테스트를 등록. 실행할 명령은 `test_damage` 타깃이 만든 실행 파일 |

`COMMAND` 뒤에 타깃 이름을 쓰면 CMake가 구성에 따라 `build\Debug\test_damage.exe`나 `build\Release\test_damage.exe`로 바꿔 줍니다.

Chapter 25에서처럼 「x64 Native Tools Command Prompt for VS」를 열고 `Damage` 폴더로 이동한 뒤 다음 순서로 실행합니다.

1. `cmake -S . -B build`로 구성합니다. `CMakeLists.txt`를 바꿨으므로 다시 구성합니다.
2. `cmake --build build`로 빌드합니다. Debug 구성으로 `game.exe`와 `test_damage.exe`가 만들어집니다.
3. `ctest --test-dir build -C Debug`로 테스트를 실행합니다.

`--test-dir build`는 빌드 폴더의 위치, `-C Debug`는 어느 구성의 실행 파일로 테스트할지입니다. Visual Studio 생성기는 한 빌드 폴더에 여러 구성을 두므로 `-C`를 빼면 CTest가 실행 파일을 찾지 못합니다.

**실행 결과(한 예)**

```text
Test project C:/cpp/Damage/build
    Start 1: damage
1/1 Test #1: damage ...........................   Passed    0.03 sec

100% tests passed, 0 tests failed out of 1

Total Test time (real) =   0.06 sec
```

- `1/1 Test #1: damage ... Passed`는 등록한 테스트 1개 가운데 1번 `damage`가 통과했다는 뜻입니다. 오른쪽은 걸린 시간입니다.
- `100% tests passed, 0 tests failed out of 1`이 전체 요약입니다. 테스트가 여러 개면 여기에 모두 집계됩니다.
- 테스트 프로그램이 출력한 `검사 9개, 실패 0개`는 보이지 않습니다. CTest는 통과한 테스트의 출력을 보여 주지 않습니다.

**실패한 테스트 읽기**

26-15의 치명타 버그를 다시 넣고 `cmake --build build`로 빌드한 뒤 `ctest --test-dir build -C Debug`를 실행하면 `1/1 Test #1: damage ...***Failed`와 `0% tests passed, 1 tests failed out of 1`이 나옵니다. `test_damage`가 1을 돌려줬으므로 실패가 된 것입니다. 그런데 이 출력에는 무엇이 실패했는지가 보이지 않습니다. 실패한 테스트의 출력까지 보려면 `--output-on-failure`를 붙입니다.

```text
ctest --test-dir build -C Debug --output-on-failure
```

**실행 결과(한 예)**

```text
Test project C:/cpp/Damage/build
    Start 1: damage
1/1 Test #1: damage ...........................***Failed    0.01 sec
C:\cpp\Damage\tests\test_damage.cpp(28): 실패: CalcDamage(15, 2, true) == 26
C:\cpp\Damage\tests\test_damage.cpp(29): 실패: CalcDamage(15, 20, true) == 2
검사 9개, 실패 2개


0% tests passed, 1 tests failed out of 1

Total Test time (real) =   0.01 sec

The following tests FAILED:
	  1 - damage (Failed)
Errors while running CTest
```

이제 `CHECK`가 남긴 파일, 줄, 식이 보입니다. 테스트를 돌릴 때는 처음부터 `--output-on-failure`를 붙여 두는 것이 편합니다. 코드를 고칠 때마다 `cmake --build build`와 `ctest`를 이어서 실행하는 습관을 들이면 회귀가 생긴 순간에 알 수 있습니다.

Visual Studio에서 이 폴더를 CMake 프로젝트로 열었다면 메뉴의 **테스트 → 테스트 탐색기**에 `damage`가 나타나고, 그 창에서 모두 실행할 수도 있습니다. 결과는 명령 프롬프트의 `ctest`와 같습니다.

### 26-18 종합: 버그 세 개 잡기

상점과 가방을 맡는 `Inventory` 모듈에 버그 세 개가 숨어 있습니다. 테스트로 버그를 드러내고, 디버거로 원인을 찾고, 고친 뒤 모든 테스트가 통과하는 것을 확인합니다.

```text
Shop
├── CMakeLists.txt
├── src
│   ├── Shop.h
│   ├── Shop.cpp
│   └── main.cpp
└── tests
    ├── Check.h
    └── test_shop.cpp
```

```cpp
// src/Shop.h
#pragma once

#include <string>
#include <vector>

struct Item
{
    std::string name;
    int price;
    int count;
};

class Inventory
{
public:
    void Add(const std::string& name, int price, int count);
    bool Remove(const std::string& name, int count);
    int CountOf(const std::string& name) const;
    int TotalValue() const;
    void RemoveEmpty();
    int Size() const;

private:
    std::vector<Item> m_items;
};

int DiscountedPrice(int price, int percent);
```

```cpp
// src/Shop.cpp
#include "Shop.h"

void Inventory::Add(const std::string& name, int price, int count)
{
    for (Item& item : m_items)
    {
        if (item.name == name)
        {
            item.count += count;
            return;
        }
    }
    m_items.push_back(Item{name, price, count});
}

bool Inventory::Remove(const std::string& name, int count)
{
    for (Item& item : m_items)
    {
        if (item.name == name)
        {
            if (item.count < count)
            {
                return false;
            }
            item.count -= count;
            return true;
        }
    }
    return false;
}

int Inventory::CountOf(const std::string& name) const
{
    for (const Item& item : m_items)
    {
        if (item.name == name)
        {
            return item.count;
        }
    }
    return 0;
}

int Inventory::TotalValue() const
{
    int total = 0;
    for (size_t i = 0; i + 1 < m_items.size(); i++)
    {
        total += m_items[i].price * m_items[i].count;
    }
    return total;
}

void Inventory::RemoveEmpty()
{
    for (size_t i = 0; i < m_items.size(); i++)
    {
        if (m_items[i].count == 0)
        {
            m_items.erase(m_items.begin() + i);
        }
    }
}

int Inventory::Size() const
{
    return static_cast<int>(m_items.size());
}

int DiscountedPrice(int price, int percent)
{
    int discount = price * (percent / 100);
    return price - discount;
}
```

```cpp
// src/main.cpp
#include <iostream>
#include "Shop.h"
using namespace std;

int main()
{
    Inventory bag;
    bag.Add("Potion", 50, 3);
    bag.Add("Elixir", 200, 1);
    bag.Add("Sword", 300, 1);
    cout << "가방 가치: " << bag.TotalValue() << "골드" << endl;

    bag.Remove("Potion", 3);
    bag.Remove("Elixir", 1);
    bag.RemoveEmpty();
    cout << "남은 아이템 종류: " << bag.Size() << "개" << endl;

    cout << "Sword 10% 할인가: " << DiscountedPrice(300, 10) << "골드" << endl;
    return 0;
}
```

**실행 결과**

```text
가방 가치: 350골드
남은 아이템 종류: 2개
Sword 10% 할인가: 300골드
```

기대한 결과는 Potion 50 × 3 + Elixir 200 + Sword 300 = 650골드, Potion과 Elixir를 모두 뺀 뒤 남은 종류 1개, 할인가 270골드입니다. 세 줄이 모두 틀렸습니다.

테스트 프로그램을 만듭니다. `CHECK` 매크로는 여러 테스트 파일에서 쓸 수 있도록 헤더로 옮기고, 전역 변수는 Chapter 24의 `inline` 변수로 만듭니다.

```cpp
// tests/Check.h
#pragma once

#include <iostream>

inline int g_checkCount = 0;
inline int g_failCount = 0;

#define CHECK(expr)                                                \
    do                                                             \
    {                                                              \
        g_checkCount++;                                            \
        if (!(expr))                                               \
        {                                                          \
            g_failCount++;                                         \
            std::cerr << __FILE__ << "(" << __LINE__ << "): 실패: " \
                      << #expr << std::endl;                       \
        }                                                          \
    } while (0)
```

```cpp
// tests/test_shop.cpp
#include <iostream>
#include "Check.h"
#include "Shop.h"
using namespace std;

void TestAddAndCount()
{
    Inventory bag;
    bag.Add("Potion", 50, 3);
    bag.Add("Potion", 50, 2);
    CHECK(bag.CountOf("Potion") == 5);
    CHECK(bag.CountOf("Sword") == 0);
    CHECK(bag.Size() == 1);
}

void TestRemove()
{
    Inventory bag;
    bag.Add("Potion", 50, 3);
    CHECK(!bag.Remove("Potion", 4));
    CHECK(bag.CountOf("Potion") == 3);
    CHECK(bag.Remove("Potion", 3));
    CHECK(bag.CountOf("Potion") == 0);
    CHECK(!bag.Remove("Sword", 1));
}

void TestTotalValue()
{
    Inventory bag;
    CHECK(bag.TotalValue() == 0);
    bag.Add("Potion", 50, 3);
    CHECK(bag.TotalValue() == 150);
    bag.Add("Elixir", 200, 1);
    bag.Add("Sword", 300, 1);
    CHECK(bag.TotalValue() == 650);
}

void TestRemoveEmpty()
{
    Inventory bag;
    bag.Add("Potion", 50, 0);
    bag.Add("Elixir", 200, 0);
    bag.Add("Sword", 300, 1);
    bag.RemoveEmpty();
    CHECK(bag.Size() == 1);
    CHECK(bag.CountOf("Sword") == 1);
}

void TestDiscount()
{
    CHECK(DiscountedPrice(300, 0) == 300);
    CHECK(DiscountedPrice(300, 10) == 270);
    CHECK(DiscountedPrice(200, 50) == 100);
    CHECK(DiscountedPrice(300, 100) == 0);
}

int main()
{
    TestAddAndCount();
    TestRemove();
    TestTotalValue();
    TestRemoveEmpty();
    TestDiscount();

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

모듈은 Chapter 25의 라이브러리 타깃으로 만들고, 게임과 테스트가 함께 씁니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Shop LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(shop STATIC src/Shop.cpp)
target_include_directories(shop PUBLIC src)

add_executable(game src/main.cpp)
target_link_libraries(game PRIVATE shop)

add_executable(test_shop tests/test_shop.cpp)
target_link_libraries(test_shop PRIVATE shop)

if (MSVC)
    target_compile_options(shop PRIVATE /source-charset:utf-8)
    target_compile_options(game PRIVATE /source-charset:utf-8)
    target_compile_options(test_shop PRIVATE /source-charset:utf-8)
endif()

enable_testing()
add_test(NAME shop COMMAND test_shop)
```

구성하고 빌드한 뒤 테스트를 실행합니다.

```text
cmake -S . -B build
cmake --build build
ctest --test-dir build -C Debug --output-on-failure
```

**실행 결과(한 예)**

```text
Test project C:/cpp/Shop/build
    Start 1: shop
1/1 Test #1: shop .............................***Failed    0.03 sec
C:\cpp\Shop\tests\test_shop.cpp(33): 실패: bag.TotalValue() == 150
C:\cpp\Shop\tests\test_shop.cpp(36): 실패: bag.TotalValue() == 650
C:\cpp\Shop\tests\test_shop.cpp(46): 실패: bag.Size() == 1
C:\cpp\Shop\tests\test_shop.cpp(53): 실패: DiscountedPrice(300, 10) == 270
C:\cpp\Shop\tests\test_shop.cpp(54): 실패: DiscountedPrice(200, 50) == 100
검사 17개, 실패 5개


0% tests passed, 1 tests failed out of 1

Total Test time (real) =   0.01 sec

The following tests FAILED:
	  1 - shop (Failed)
Errors while running CTest
```

검사 17개 가운데 12개는 통과했고, 실패는 `TotalValue`, `RemoveEmpty`, `DiscountedPrice` 세 함수에서 나왔습니다. 하나씩 재현, 관찰, 가설, 검증의 순서로 고칩니다. 디버거로 테스트를 따라가려면 Visual Studio에서 **파일 → 열기 → 폴더**로 `Shop` 폴더를 열고, 도구 모음의 「시작 항목 선택」 목록에서 `test_shop.exe`를 고른 뒤 `F5`로 실행합니다.

**버그 1: `TotalValue`**

| 단계 | 기록 |
|---|---|
| 재현 | `test_shop.cpp` 33번 줄. Potion 50골드 3개만 든 가방의 가치가 150이 아님 |
| 관찰 | `test_shop.cpp` 33번 줄에 중단점을 걸고 `F5`. 멈추면 `F11`로 `TotalValue` 안에 들어가 `F10`으로 진행. 49번 줄 `for`에서 51번 줄로 가지 않고 바로 `return total;`로 감. 조사식 `m_items.size()`는 1, `i + 1 < m_items.size()`는 `false` |
| 가설 | 조건 `i + 1 < m_items.size()` 때문에 마지막 아이템을 더하지 않는다. 아이템이 1개면 한 번도 더하지 않는다 |
| 검증 | 조건을 `i < m_items.size()`로 고치고 테스트 실행. `TotalValue` 실패 2개가 사라지고 실패 3개 |

게임 실행 파일의 결과 350골드도 이것으로 설명됩니다. 마지막 Sword 300골드가 빠졌습니다.

**버그 2: `RemoveEmpty`**

| 단계 | 기록 |
|---|---|
| 재현 | `test_shop.cpp` 46번 줄. 0개인 Potion, 0개인 Elixir, 1개인 Sword에서 빈 아이템을 지우면 1종류가 남아야 하는데 그렇지 않음 |
| 관찰 | `Shop.cpp` 62번 줄 `m_items.erase(...)`에 중단점을 걸고 `F5`. 첫 번째로 멈췄을 때 `i`는 0, 조사식 `m_items[i].name`은 `"Potion"`. `F10`으로 지운 뒤 `m_items[0].name`이 `"Elixir"`로 바뀜. `F5`를 누르자 다시 멈추지 않고 함수가 끝남 |
| 가설 | 지운 자리로 다음 아이템 Elixir가 당겨졌는데 `i++`로 그 자리를 건너뛴다 |
| 검증 | 지웠을 때는 `i`를 늘리지 않도록 고치고 테스트 실행. 실패 2개 |

반복하면서 `vector`의 원소를 지우면 뒤의 원소가 한 칸씩 당겨집니다. 지운 뒤에는 같은 인덱스를 한 번 더 봐야 합니다.

```cpp
void Inventory::RemoveEmpty()
{
    size_t i = 0;
    while (i < m_items.size())
    {
        if (m_items[i].count == 0)
        {
            m_items.erase(m_items.begin() + i);
        }
        else
        {
            i++;
        }
    }
}
```

**버그 3: `DiscountedPrice`**

| 단계 | 기록 |
|---|---|
| 재현 | `test_shop.cpp` 53번, 54번 줄. 300골드 10% 할인이 270이 아니고, 200골드 50% 할인이 100이 아님. 0%와 100%는 통과 |
| 관찰 | `Shop.cpp` 74번 줄 `int discount = ...`에 조건 `percent == 10`인 조건부 중단점을 걸고 `F5`. 멈추면 조사식에 `percent / 100`과 `price * (percent / 100)`을 넣음. 두 값 모두 0 |
| 가설 | `percent / 100`이 정수 나눗셈이라 100보다 작은 퍼센트는 모두 0이 된다. 그래서 할인이 0과 100%에서만 맞는다 |
| 검증 | `price * percent / 100`으로 곱셈을 먼저 하게 고치고 테스트 실행. 실패 0개 |

0%와 100%만 테스트했다면 이 버그를 놓쳤을 것입니다. 경계값만이 아니라 그 사이의 평범한 값도 케이스에 넣어야 하는 이유입니다.

세 곳을 고친 `Shop.cpp`의 바뀐 부분입니다.

```cpp
int Inventory::TotalValue() const
{
    int total = 0;
    for (size_t i = 0; i < m_items.size(); i++)
    {
        total += m_items[i].price * m_items[i].count;
    }
    return total;
}

int DiscountedPrice(int price, int percent)
{
    int discount = price * percent / 100;
    return price - discount;
}
```

`RemoveEmpty`는 위에서 고친 모양 그대로입니다. 다시 빌드하고 테스트를 실행합니다.

**실행 결과(한 예)**

```text
Test project C:/cpp/Shop/build
    Start 1: shop
1/1 Test #1: shop .............................   Passed    0.02 sec

100% tests passed, 0 tests failed out of 1

Total Test time (real) =   0.04 sec
```

게임도 다시 실행합니다.

**실행 결과**

```text
가방 가치: 650골드
남은 아이템 종류: 1개
Sword 10% 할인가: 270골드
```

세 버그는 모두 빌드도 되고 실행도 끝까지 되는 논리 오류였습니다. 테스트가 어느 함수의 어느 입력에서 틀리는지 알려 주었고, 디버거가 그 함수 안에서 값이 틀어지는 순간을 보여 주었습니다. 이제 테스트 17개가 이 세 버그를 지키고 있으므로, 나중에 누가 같은 실수를 다시 하면 `ctest`가 바로 알려 줍니다.

## 연습문제

테스트 문제의 정답은 실패 메시지를 `cerr`로, 요약 줄을 `cout`으로 출력합니다. 출력 예는 모든 검사가 통과했을 때의 콘솔 모습입니다.

### 쉬움

#### 1. 버그 종류 나누기

다음 네 상황이 26-1의 네 가지 버그 가운데 어느 것인지 쓰고, 원인을 찾을 때 처음 쓸 도구를 하나씩 고르세요. 도구는 오류 목록 창, 디버거, 테스트 가운데에서 고르고, 답은 번호마다 한 줄로 씁니다.

1. 빌드하자 `error C2065: 'totl': 선언되지 않은 식별자`가 나온다.
2. 빌드하자 `error LNK2019`와 함께 `CalcDamage`가 확인할 수 없는 외부 기호라는 메시지가 나온다.
3. `Ctrl + F5`로 실행하자 출력 도중에 `-1073741819 코드(0xc0000005)와 함께 종료되었습니다.`가 나온다.
4. 50골드짜리 Potion 3개를 샀는데 골드가 150이 아니라 100만 줄었다.

<details><summary>정답</summary>

```text
1. 컴파일 오류, 오류 목록 창
2. 링크 오류, 오류 목록 창
3. 실행 중 비정상 종료, 디버거
4. 논리 오류, 디버거
```

- 1은 변수 이름 `total`을 `totl`로 잘못 쓴 컴파일 오류입니다. 오류 목록 창의 줄을 두 번 클릭하면 그 줄로 갑니다.
- 2는 `CalcDamage`의 원형은 있는데 정의가 없거나, 정의가 든 `.cpp` 파일이 빌드에 빠진 링크 오류입니다.
- 3의 `0xC0000005`는 액세스 위반입니다. `F5`로 다시 실행하면 멈춘 줄과 호출 스택이 보입니다.
- 4는 결과만 틀린 논리 오류입니다. 디버거로 계산을 따라가도 되고, 구매 금액을 계산하는 함수에 3개짜리 케이스를 넣은 테스트를 만들어도 됩니다.

</details>

#### 2. 디버거 단축키 빈칸 채우기

빈칸 ①\~⑥에 알맞은 키를 쓰세요.

| 하고 싶은 일 | 키 |
|---|---|
| 커서가 있는 줄에 중단점을 걸거나 지움 | ① |
| 디버깅을 시작하거나, 멈춘 상태에서 다음 중단점까지 실행 | ② |
| 지금 줄을 실행하고 다음 줄에서 멈춤. 함수 호출은 통째로 실행 | ③ |
| 지금 줄의 함수 안으로 들어가서 멈춤 | ④ |
| 지금 함수의 나머지를 실행하고 부른 곳으로 돌아감 | ⑤ |
| 디버깅을 멈추고 프로그램을 끝냄 | ⑥ |

<details><summary>정답</summary>

```text
① F9
② F5
③ F10
④ F11
⑤ Shift + F11
⑥ Shift + F5
```

③은 프로시저 단위 실행, ④는 한 단계씩 코드 실행, ⑤는 프로시저 나가기입니다. 함수 호출이 없는 줄에서는 ③과 ④가 똑같이 동작합니다.

</details>

#### 3. 호출 스택에서 내 코드 찾기

어떤 프로그램을 `F5`로 실행했더니 Debug Assertion Failed! 창에 `vector subscript out of range`가 나왔습니다. 다시 시도를 누른 뒤 호출 스택 창은 다음과 같았습니다.

```text
   ucrtbased.dll!...
   CppStudy.exe!std::vector<Item,std::allocator<Item>>::operator[](const unsigned __int64 _Pos) 줄 1949
   CppStudy.exe!Inventory::PrintAll() 줄 41
   CppStudy.exe!Shop::Open() 줄 18
   CppStudy.exe!main() 줄 9
   [외부 코드]
```

다음 세 물음에 답하세요.

1. 가장 먼저 두 번 클릭할 줄은 어느 것입니까?
2. `Inventory::PrintAll`을 부른 함수와 그 줄 번호는 무엇입니까?
3. 1에서 연 줄에서 지역 창으로 무엇을 확인해야 합니까?

<details><summary>정답</summary>

```text
1. CppStudy.exe!Inventory::PrintAll() 줄 41
2. Shop::Open, 18번 줄
3. [] 안에 쓴 인덱스 변수의 값과 vector의 size
```

- 위의 두 줄 `ucrtbased.dll`과 `std::vector<...>::operator[]`는 라이브러리입니다. 위에서부터 읽어 처음 나오는 내 함수가 `Inventory::PrintAll`이므로 그 줄을 엽니다.
- 호출 스택은 아래 줄이 위 줄을 부른 함수입니다. `PrintAll`의 바로 아래 줄이 `Shop::Open() 줄 18`입니다.
- `vector subscript out of range`는 인덱스가 0보다 작거나 `size()` 이상이라는 뜻입니다. 41번 줄의 인덱스가 `size()`와 같다면 반복 조건의 `<=`를 의심합니다.

</details>

#### 4. `static_assert`로 상수 지키기

아이템 한 개를 저장하는 구조체 `ItemRecord`는 `int` 멤버 `id`, `price`, `count`를 가집니다. 가방 칸 수는 `constexpr int MaxInventory = 40;`입니다. `static_assert` 두 개로 `ItemRecord`가 12바이트인지, `MaxInventory`가 64 이하인지 빌드할 때 검사하세요. 각 검사에는 무엇을 지키려는지 메시지를 붙이고, `main`에서는 두 값을 출력하세요.

**입력 예**

없음

**출력 예**

```text
ItemRecord: 12바이트
가방: 40칸
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

struct ItemRecord
{
    int id;
    int price;
    int count;
};

constexpr int MaxInventory = 40;

static_assert(sizeof(ItemRecord) == 12, "ItemRecord 크기가 바뀜");
static_assert(MaxInventory <= 64, "가방은 64칸을 넘을 수 없음");

int main()
{
    cout << "ItemRecord: " << sizeof(ItemRecord) << "바이트" << endl;
    cout << "가방: " << MaxInventory << "칸" << endl;
    return 0;
}
```

`MaxInventory`를 80으로 바꾸면 실행 파일이 만들어지지 않고 다음 오류가 납니다.

```text
CppStudy.cpp(14): error C2338: static assertion failed: '가방은 64칸을 넘을 수 없음'
```

`sizeof(ItemRecord)`와 `MaxInventory`는 둘 다 빌드할 때 정해지는 값이라 `static_assert`로 검사할 수 있습니다.

</details>

#### 5. `Max` 함수 테스트

두 정수 가운데 큰 값을 돌려주는 `int Max(int a, int b)`를 만들고, 26-15의 `CHECK` 매크로로 검사 세 개를 쓰세요. 첫 인자가 클 때, 둘째 인자가 클 때, 두 값이 같을 때를 하나씩 확인합니다. 마지막에 검사 수와 실패 수를 출력하고, 실패가 있으면 1을 돌려줍니다.

**입력 예**

없음

**출력 예**

```text
검사 3개, 실패 0개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int g_checkCount = 0;
int g_failCount = 0;

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        g_checkCount++;                                          \
        if (!(expr))                                             \
        {                                                        \
            g_failCount++;                                       \
            cerr << __FILE__ << "(" << __LINE__ << "): 실패: "   \
                 << #expr << endl;                               \
        }                                                        \
    } while (0)

int Max(int a, int b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

int main()
{
    CHECK(Max(3, 7) == 7);
    CHECK(Max(7, 3) == 7);
    CHECK(Max(5, 5) == 5);

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

두 값이 같은 경우는 `a > b`가 거짓이 되는 경계값입니다. 조건을 `a >= b`로 바꿔도 결과가 같으므로 이 테스트는 통과합니다. 첫 인자가 큰 경우와 둘째 인자가 큰 경우를 모두 넣어야 `return a;`만 있는 잘못된 함수도 잡을 수 있습니다.

</details>

### 보통

#### 6. 하나 모자란 반복 찾기

다음 프로그램은 점수 `n`개를 입력받아 최고 점수와 그 위치를 출력해야 합니다. 그런데 아래 입력에서 `최고 점수 90, 위치 3`이 나옵니다. 재현, 관찰, 가설, 검증을 한 줄씩 기록하고 프로그램을 고치세요.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int IndexOfMax(const vector<int>& scores)
{
    int best = 0;
    int count = static_cast<int>(scores.size());
    for (int i = 1; i < count - 1; i++)
    {
        if (scores[i] > scores[best])
        {
            best = i;
        }
    }
    return best;
}

int main()
{
    int n = 0;
    cin >> n;

    vector<int> scores;
    for (int i = 0; i < n; i++)
    {
        int score = 0;
        cin >> score;
        scores.push_back(score);
    }

    int index = IndexOfMax(scores);
    cout << "최고 점수 " << scores[index] << ", 위치 " << index << endl;
    return 0;
}
```

**입력 예**

```text
5
70 85 60 90 95
```

**출력 예**

```text
최고 점수 95, 위치 4
```

<details><summary>정답</summary>

| 단계 | 기록 |
|---|---|
| 재현 | 입력 `5`, `70 85 60 90 95`. 기대 `최고 점수 95, 위치 4`, 실제 `최고 점수 90, 위치 3` |
| 관찰 | `if` 줄에 중단점을 걸고 `F5`, `F5`를 누를 때마다 `i`를 확인. 1, 2, 3에서 멈추고 4에서는 멈추지 않음. 조사식 `count - 1`은 4 |
| 가설 | 조건 `i < count - 1` 때문에 마지막 인덱스 4를 검사하지 않는다 |
| 검증 | 조건을 `i < count`로 고치고 같은 입력으로 실행. `최고 점수 95, 위치 4` |

```cpp
#include <iostream>
#include <vector>
using namespace std;

int IndexOfMax(const vector<int>& scores)
{
    int best = 0;
    int count = static_cast<int>(scores.size());
    for (int i = 1; i < count; i++)
    {
        if (scores[i] > scores[best])
        {
            best = i;
        }
    }
    return best;
}

int main()
{
    int n = 0;
    cin >> n;

    vector<int> scores;
    for (int i = 0; i < n; i++)
    {
        int score = 0;
        cin >> score;
        scores.push_back(score);
    }

    int index = IndexOfMax(scores);
    cout << "최고 점수 " << scores[index] << ", 위치 " << index << endl;
    return 0;
}
```

최고 점수가 맨 끝에 있는 입력을 골랐기 때문에 버그가 드러났습니다. 최댓값이 가운데 있는 입력으로는 틀린 프로그램도 맞는 답을 냅니다. 반복의 시작 `i = 1`은 `best = 0`으로 0번을 이미 후보로 삼았으므로 맞습니다.

</details>

#### 7. `Clamp` 테스트와 예외 테스트

`int Clamp(int value, int low, int high)`는 `value`가 `low`보다 작으면 `low`, `high`보다 크면 `high`, 그 사이면 `value`를 돌려줍니다. `low`가 `high`보다 크면 `invalid_argument` 예외를 던집니다. 이 함수를 만들고 `CHECK`로 정상값 3개, 경계값 3개, 오류 상황 2개를 검사하세요. 오류 상황에는 예외가 나야 하는 경우와 나면 안 되는 경우를 하나씩 넣습니다.

**입력 예**

없음

**출력 예**

```text
검사 8개, 실패 0개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

int g_checkCount = 0;
int g_failCount = 0;

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        g_checkCount++;                                          \
        if (!(expr))                                             \
        {                                                        \
            g_failCount++;                                       \
            cerr << __FILE__ << "(" << __LINE__ << "): 실패: "   \
                 << #expr << endl;                               \
        }                                                        \
    } while (0)

int Clamp(int value, int low, int high)
{
    if (low > high)
    {
        throw invalid_argument("low가 high보다 큽니다");
    }
    if (value < low)
    {
        return low;
    }
    if (value > high)
    {
        return high;
    }
    return value;
}

bool ThrowsInvalidArgument(int value, int low, int high)
{
    try
    {
        Clamp(value, low, high);
    }
    catch (const invalid_argument&)
    {
        return true;
    }
    return false;
}

int main()
{
    CHECK(Clamp(50, 0, 100) == 50);
    CHECK(Clamp(-5, 0, 100) == 0);
    CHECK(Clamp(130, 0, 100) == 100);

    CHECK(Clamp(0, 0, 100) == 0);
    CHECK(Clamp(100, 0, 100) == 100);
    CHECK(Clamp(7, 7, 7) == 7);

    CHECK(ThrowsInvalidArgument(5, 10, 0));
    CHECK(!ThrowsInvalidArgument(5, 0, 10));

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

- 정상값은 범위 안, 아래, 위를 하나씩 넣었습니다.
- 경계값은 `low`, `high`와 정확히 같은 값, 그리고 `low`와 `high`가 같은 좁은 범위입니다. 비교 조건을 잘못 쓰면 이런 값에서 엉뚱한 쪽 값을 돌려주는 일이 많습니다.
- `ThrowsInvalidArgument`는 26-16의 도우미 함수와 같은 모양입니다. `!ThrowsInvalidArgument(5, 0, 10)`은 정상 범위에서 예외를 던지지 않는지 확인합니다.

</details>

#### 8. 시드를 받는 주사위 함수

주사위 함수가 처음에는 다음처럼 함수 안에서 `random_device`로 엔진을 만들었습니다. 이 함수는 결과가 매번 달라서 테스트할 수 없습니다.

```cpp
int RollDice()
{
    random_device rd;
    mt19937 rng(rd());
    uniform_int_distribution<int> dist(1, 6);
    return dist(rng);
}
```

엔진을 참조 매개변수로 받는 `int RollDice(mt19937& rng)`로 바꾸고, `CHECK`로 다음 세 가지를 검사하세요.

1. 시드가 같은 두 엔진으로 20번씩 굴리면 결과가 모두 같다.
2. 1000번 굴린 결과가 모두 1\~6 안에 있다.
3. 1000번 굴리면 1부터 6까지 모든 눈이 한 번 이상 나온다.

**입력 예**

없음

**출력 예**

```text
검사 3개, 실패 0개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <random>
using namespace std;

int g_checkCount = 0;
int g_failCount = 0;

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        g_checkCount++;                                          \
        if (!(expr))                                             \
        {                                                        \
            g_failCount++;                                       \
            cerr << __FILE__ << "(" << __LINE__ << "): 실패: "   \
                 << #expr << endl;                               \
        }                                                        \
    } while (0)

int RollDice(mt19937& rng)
{
    uniform_int_distribution<int> dist(1, 6);
    return dist(rng);
}

void TestSameSeed()
{
    mt19937 first(2024);
    mt19937 second(2024);
    bool same = true;
    for (int i = 0; i < 20; i++)
    {
        if (RollDice(first) != RollDice(second))
        {
            same = false;
        }
    }
    CHECK(same);
}

void TestRange()
{
    mt19937 rng(7);
    bool inRange = true;
    bool seen[7] = {};
    for (int i = 0; i < 1000; i++)
    {
        int face = RollDice(rng);
        if (face < 1 || face > 6)
        {
            inRange = false;
        }
        else
        {
            seen[face] = true;
        }
    }
    CHECK(inRange);

    bool allFaces = true;
    for (int face = 1; face <= 6; face++)
    {
        if (!seen[face])
        {
            allFaces = false;
        }
    }
    CHECK(allFaces);
}

int main()
{
    TestSameSeed();
    TestRange();

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

- 엔진을 밖에서 받으므로 테스트는 시드를 고정한 엔진을 넘기고, 게임은 `random_device`로 시드를 정한 엔진을 넘깁니다.
- `seen` 배열은 눈 1\~6을 인덱스로 쓰려고 칸을 7개 만들고 0번 칸은 쓰지 않았습니다.
- 3번 검사는 시드 7로 고정했기 때문에 언제나 같은 결과가 나옵니다. 시드를 고정하지 않았다면 아주 드물게 실패하는 불안정한 테스트가 됩니다.

</details>

### 어려움

#### 9. 전투 계산 모듈에 테스트 두르기

다음 전투 계산 함수 네 개에는 버그가 모두 네 개 있습니다. 규칙은 함수 위의 설명과 같습니다. `CHECK`로 12개 이상의 검사를 만들어 버그를 모두 드러낸 뒤, 고쳐서 모든 검사를 통과시키세요.

```cpp
// 피해는 공격력 - 방어력이고, 최소 1이다.
int CalcDamage(int attack, int defense)
{
    int damage = attack - defense;
    if (damage < 0)
    {
        damage = 0;
    }
    return damage;
}

// 피해를 받은 뒤의 HP를 돌려준다. HP는 0 아래로 내려가지 않는다.
int ApplyDamage(int hp, int damage)
{
    return hp - damage;
}

// HP가 1 이상이면 살아 있다.
bool IsAlive(int hp)
{
    return hp >= 0;
}

// 살아 있는 몬스터의 수를 센다.
int CountAlive(const vector<int>& hps)
{
    int alive = 0;
    for (size_t i = 1; i < hps.size(); i++)
    {
        if (IsAlive(hps[i]))
        {
            alive++;
        }
    }
    return alive;
}
```

**입력 예**

없음

**출력 예**

```text
검사 14개, 실패 0개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int g_checkCount = 0;
int g_failCount = 0;

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        g_checkCount++;                                          \
        if (!(expr))                                             \
        {                                                        \
            g_failCount++;                                       \
            cerr << __FILE__ << "(" << __LINE__ << "): 실패: "   \
                 << #expr << endl;                               \
        }                                                        \
    } while (0)

int CalcDamage(int attack, int defense)
{
    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    return damage;
}

int ApplyDamage(int hp, int damage)
{
    int result = hp - damage;
    if (result < 0)
    {
        result = 0;
    }
    return result;
}

bool IsAlive(int hp)
{
    return hp > 0;
}

int CountAlive(const vector<int>& hps)
{
    int alive = 0;
    for (size_t i = 0; i < hps.size(); i++)
    {
        if (IsAlive(hps[i]))
        {
            alive++;
        }
    }
    return alive;
}

int main()
{
    CHECK(CalcDamage(15, 2) == 13);
    CHECK(CalcDamage(15, 14) == 1);
    CHECK(CalcDamage(15, 15) == 1);
    CHECK(CalcDamage(15, 20) == 1);

    CHECK(ApplyDamage(30, 13) == 17);
    CHECK(ApplyDamage(30, 30) == 0);
    CHECK(ApplyDamage(30, 45) == 0);
    CHECK(ApplyDamage(30, 0) == 30);

    CHECK(IsAlive(1));
    CHECK(!IsAlive(0));
    CHECK(!IsAlive(-5));

    CHECK(CountAlive({30, 0, 45}) == 2);
    CHECK(CountAlive({45, 0, 0}) == 1);
    CHECK(CountAlive({}) == 0);

    cout << "검사 " << g_checkCount << "개, 실패 " << g_failCount << "개" << endl;
    if (g_failCount > 0)
    {
        return 1;
    }
    return 0;
}
```

고치기 전의 함수로 같은 검사를 돌리면 `검사 14개, 실패 5개`가 나옵니다. 실패한 검사와 버그는 다음과 같습니다.

| 실패한 검사 | 버그 | 고친 내용 |
|---|---|---|
| `CalcDamage(15, 15) == 1`, `CalcDamage(15, 20) == 1` | 최소 피해를 0으로 처리 | `damage < 1`이면 1 |
| `ApplyDamage(30, 45) == 0` | HP가 음수가 됨 | 결과가 0보다 작으면 0 |
| `!IsAlive(0)` | HP 0을 살아 있다고 봄 | `hp > 0` |
| `CountAlive({45, 0, 0}) == 1` | 0번 몬스터를 세지 않음 | `i = 0`부터 |

- `CountAlive({30, 0, 45}) == 2`는 고치기 전에도 통과합니다. 0번 몬스터를 빼먹는 버그와 HP 0을 살아 있다고 세는 버그가 서로 상쇄되었기 때문입니다. 버그 두 개가 서로를 가리는 일은 흔하므로, 함수마다 경계값을 따로 검사하고 여러 입력을 넣어야 합니다.
- 버그를 하나씩 고치고 매번 테스트를 실행합니다. `IsAlive`만 먼저 고치면 `CountAlive({30, 0, 45}) == 2`가 새로 실패하는 것처럼, 서로 가리던 버그가 드러나면서 실패 수가 줄지 않을 수도 있습니다. 네 곳을 모두 고치면 실패가 0개가 됩니다. 이것이 버그 하나에 가설 하나를 검증하는 과정입니다.

</details>

#### 10. 미니 테스트 프레임워크

`CHECK`만으로는 어느 테스트 함수가 실패했는지 요약되지 않고, 테스트 함수를 만들 때마다 `main`에 호출을 직접 추가해야 합니다. 다음 기능을 가진 작은 테스트 프레임워크를 만드세요.

- `TEST(이름) { ... }`처럼 쓰면 그 함수가 자동으로 목록에 등록된다. `main`을 고치지 않아도 된다.
- `CHECK(식)`이 실패하면 `  줄번호번 줄 실패: 식`을 출력하고, 지금 실행 중인 테스트를 실패로 표시한다.
- `RunAllTests()`가 등록된 테스트를 차례로 실행하며 `[통과] 이름` 또는 `[실패] 이름`을 출력하고, 마지막에 테스트 수와 실패 수를 출력한다. 실패가 있으면 1, 없으면 0을 돌려준다.

다음 두 함수와 세 테스트로 프레임워크를 확인하세요. `GradeOf`에는 일부러 넣은 경계 버그가 있어서 마지막 테스트가 실패해야 합니다. 출력 예의 줄 번호는 정답 코드의 줄 번호입니다.

```cpp
int CalcDamage(int attack, int defense)
{
    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    return damage;
}

char GradeOf(int score)
{
    if (score > 90)
    {
        return 'A';
    }
    else if (score >= 80)
    {
        return 'B';
    }
    return 'C';
}

TEST(DamageNormal)
{
    CHECK(CalcDamage(15, 2) == 13);
}

TEST(DamageMinimum)
{
    CHECK(CalcDamage(15, 15) == 1);
    CHECK(CalcDamage(15, 20) == 1);
}

TEST(GradeBoundary)
{
    CHECK(GradeOf(90) == 'A');
    CHECK(GradeOf(89) == 'B');
}
```

**입력 예**

없음

**출력 예**

```text
[통과] DamageNormal
[통과] DamageMinimum
  101번 줄 실패: GradeOf(90) == 'A'
[실패] GradeBoundary
테스트 3개, 실패 1개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

using TestFunc = void (*)();

struct TestCase
{
    const char* name;
    TestFunc func;
};

vector<TestCase> g_tests;
bool g_currentFailed = false;

struct TestRegistrar
{
    TestRegistrar(const char* name, TestFunc func)
    {
        g_tests.push_back(TestCase{name, func});
    }
};

#define TEST(name)                                  \
    void name();                                    \
    TestRegistrar g_registrar_##name(#name, name);  \
    void name()

#define CHECK(expr)                                              \
    do                                                           \
    {                                                            \
        if (!(expr))                                             \
        {                                                        \
            g_currentFailed = true;                              \
            cout << "  " << __LINE__ << "번 줄 실패: " << #expr  \
                 << endl;                                        \
        }                                                        \
    } while (0)

int RunAllTests()
{
    int failed = 0;
    for (const TestCase& test : g_tests)
    {
        g_currentFailed = false;
        test.func();
        if (g_currentFailed)
        {
            failed++;
            cout << "[실패] " << test.name << endl;
        }
        else
        {
            cout << "[통과] " << test.name << endl;
        }
    }
    cout << "테스트 " << g_tests.size() << "개, 실패 " << failed << "개" << endl;
    if (failed > 0)
    {
        return 1;
    }
    return 0;
}

int CalcDamage(int attack, int defense)
{
    int damage = attack - defense;
    if (damage < 1)
    {
        damage = 1;
    }
    return damage;
}

char GradeOf(int score)
{
    if (score > 90)
    {
        return 'A';
    }
    else if (score >= 80)
    {
        return 'B';
    }
    return 'C';
}

TEST(DamageNormal)
{
    CHECK(CalcDamage(15, 2) == 13);
}

TEST(DamageMinimum)
{
    CHECK(CalcDamage(15, 15) == 1);
    CHECK(CalcDamage(15, 20) == 1);
}

TEST(GradeBoundary)
{
    CHECK(GradeOf(90) == 'A');
    CHECK(GradeOf(89) == 'B');
}

int main()
{
    return RunAllTests();
}
```

- `TEST(DamageNormal)`은 다음 세 줄로 바뀝니다. 함수 원형, 등록용 전역 객체, 그리고 뒤에 오는 `{ ... }`가 본문이 되는 함수 머리입니다.

```text
void DamageNormal();
TestRegistrar g_registrar_DamageNormal("DamageNormal", DamageNormal);
void DamageNormal()
```

- `##`은 C 과정에서 배운 이름 붙이기 연산자로, 테스트마다 다른 전역 객체 이름을 만듭니다. `#name`은 함수 이름을 문자열로 바꿔 출력에 씁니다.
- 전역 객체는 `main`보다 먼저 만들어지므로, `TestRegistrar`의 생성자가 `main` 시작 전에 테스트를 `g_tests`에 넣어 둡니다. 같은 파일 안의 전역 변수는 적힌 순서대로 만들어지므로 `g_tests`를 매크로보다 위에 정의했습니다.
- `GradeOf`의 `score > 90`을 `score >= 90`으로 고치면 `[통과] GradeBoundary`와 `테스트 3개, 실패 0개`가 나오고 0을 돌려줍니다.

CTest와 연결하려면 이 파일을 `tests/test_all.cpp`로 두고 `CMakeLists.txt`에 다음을 추가합니다.

```cmake
add_executable(test_all tests/test_all.cpp)

enable_testing()
add_test(NAME all COMMAND test_all)
```

`RunAllTests()`가 실패하면 1을 돌려주고 `main`이 그 값을 그대로 돌려주므로, `ctest --test-dir build -C Debug --output-on-failure`를 실행하면 버그가 있을 때 `all`이 `***Failed`로 표시되고 위의 출력이 함께 보입니다. 버그를 고치면 `100% tests passed`가 나옵니다.

</details>

---

[<< 이전 문서](./25-cmake-basics.md) / [다음 문서 >>](./27-console-game-snake-tetris.md)

[상위 문서로 돌아가기](./README.md)

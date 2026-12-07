# Chapter 11 도전! 프로그래밍 1

## 학습 목표

- 문제를 입력, 처리, 출력으로 나누고, 처리 순서를 말로 적은 뒤 코드로 옮길 수 있다.
- 처리 단계를 함수로 나누고, 함수 하나만 따로 호출해서 제대로 동작하는지 시험할 수 있다.
- 보통 값과 경계값으로 프로그램을 시험하고, 범위 밖의 입력을 다시 받는 함수를 만들 수 있다.
- 조건문, 반복문, 배열, 함수를 조합해 숫자 맞히기 게임, 성적표, 메뉴 프로그램을 완성할 수 있다.
- 반복문 안의 `switch`에서 `break`가 어디까지 빠져나가는지 설명하고, 메뉴 반복을 올바르게 끝낼 수 있다.

## 본문

### 11-1 문제를 입력, 처리, 출력으로 나누기

Chapter 01부터 Chapter 10까지 만든 프로그램은 모두 같은 모양이었습니다. 값을 받고(`scanf`), 계산하거나 판단하고(연산자, `if`, 반복문, 함수), 결과를 보여 줍니다(`printf`). 이 세 부분을 **입력**, **처리**, **출력**이라고 부릅니다.

```text
   입력                 처리                      출력
+---------+     +----------------------+     +---------+
|  scanf  | --> | 계산, 조건, 반복,    | --> | printf  |
| 키보드  |     | 배열, 함수           |     | 콘솔 창 |
+---------+     +----------------------+     +---------+
```

수학의 함수 f(x) = 3x + 4가 "x를 받아서 → 규칙대로 계산하고 → 결과를 내놓는다"였던 것과 같은 모양입니다. 프로그램 전체가 커다란 함수 하나라고 생각하면 됩니다.

새 문제를 받았을 때 곧바로 코드를 적기 시작하면, 무엇을 받아서 무엇을 내놓아야 하는지 흐려진 채로 길을 잃기 쉽습니다. 다음 다섯 단계를 차례로 밟으면 처음 보는 문제도 코드로 옮길 수 있습니다.

| 단계 | 할 일 | 만들어지는 것 |
|---|---|---|
| 1 | 입력과 출력의 예를 하나 이상 직접 적습니다 | 입력 예, 출력 예 |
| 2 | 입력을 출력으로 바꾸는 순서를 우리말로 적습니다 | 처리 순서 |
| 3 | 값을 담을 변수와 자료형을 정합니다 | 변수 표 |
| 4 | 처리 순서를 한 줄씩 코드로 옮깁니다 | 소스 코드 |
| 5 | 여러 입력으로 실행해 출력 예와 비교합니다 | 확인된 프로그램 |

아래 문제로 다섯 단계를 직접 밟아 봅니다.

> 국어, 영어, 수학 점수 세 개를 입력받아 합계와 평균을 출력하고, 평균이 60점 이상이면 합격, 아니면 불합격을 출력하세요. 평균은 소수 첫째 자리까지 출력합니다.

**1단계: 입력과 출력의 예 적기**

예를 직접 적어 보면 출력의 모양(문구, 줄 수, 소수 자릿수)이 정해집니다. 계산은 손으로 합니다. 80 + 75 + 62 = 217이고, 217 ÷ 3 = 72.333…이므로 소수 첫째 자리까지는 72.3입니다.

```text
입력 예:  80 75 62

출력 예:  합계: 217
          평균: 72.3
          결과: 합격
```

**2단계: 처리 순서를 말로 적기**

1. 점수 세 개를 입력받습니다.
2. 세 점수를 더해 합계를 구합니다.
3. 합계를 3으로 나누어 평균을 구합니다. 정수끼리 나누면 소수점 아래가 버려지므로 3.0으로 나눕니다.
4. 합계와 평균을 출력합니다.
5. 평균이 60 이상이면 합격, 아니면 불합격을 출력합니다.

3번처럼 "정수끼리 나누면 소수점이 버려진다"는 함정을 말로 적는 단계에서 미리 잡아 두면, 코드에서 실수하지 않습니다.

**3단계: 변수와 자료형 정하기**

| 변수 | 자료형 | 담는 값 |
|---|---|---|
| `kor`, `eng`, `math` | `int` | 국어, 영어, 수학 점수 |
| `sum` | `int` | 합계. 정수끼리 더하므로 정수 |
| `avg` | `double` | 평균. 소수점이 있으므로 실수 |

**4단계: 코드로 옮기기**

`scanf`를 쓰므로 Chapter 06에서처럼 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다. 주석으로 입력, 처리, 출력 부분을 나누어 두면 2단계의 순서와 코드를 나란히 비교할 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int kor, eng, math;
    int sum;
    double avg;

    /* 입력 */
    scanf("%d %d %d", &kor, &eng, &math);

    /* 처리 */
    sum = kor + eng + math;
    avg = sum / 3.0;

    /* 출력 */
    printf("합계: %d\n", sum);
    printf("평균: %.1f\n", avg);
    if (avg >= 60)
    {
        printf("결과: 합격\n");
    }
    else
    {
        printf("결과: 불합격\n");
    }
    return 0;
}
```

**입력**

```text
80 75 62
```

**출력**

```text
합계: 217
평균: 72.3
결과: 합격
```

**코드 해석**

| 처리 순서 | 코드 |
|---|---|
| 1. 점수 세 개 입력 | `scanf("%d %d %d", &kor, &eng, &math);` |
| 2. 합계 | `sum = kor + eng + math;` |
| 3. 평균 | `avg = sum / 3.0;` |
| 4. 합계와 평균 출력 | `printf` 두 줄 |
| 5. 합격 여부 | `if (avg >= 60)`과 `else` |

- 말로 적은 순서가 한 줄 또는 몇 줄의 코드로 그대로 옮겨졌습니다. 순서를 먼저 적어 두면 코드는 번역에 가까워집니다.
- `sum / 3.0`은 실수 3.0이 섞여 있어서 실수로 계산됩니다. `sum / 3`으로 적었다면 `217 / 3`이 정수 나눗셈이 되어 72가 되고, 출력은 `72.0`이 됩니다.
- `%.1f`는 소수 둘째 자리에서 반올림해 첫째 자리까지 보여 줍니다. 72.333…은 `72.3`으로 출력됩니다.

**5단계: 여러 입력으로 확인하기**

1단계에서 적은 출력 예와 실제 출력이 같은지 비교합니다. 하나만 맞는다고 끝이 아닙니다. 불합격이 나와야 하는 입력도 넣어 봅니다.

**입력**

```text
50 60 55
```

**출력**

```text
합계: 165
평균: 55.0
결과: 불합격
```

165 ÷ 3 = 55이므로 평균은 `55.0`이고, 60보다 작아서 `else` 쪽이 실행되었습니다. 합격 쪽과 불합격 쪽 입력을 하나씩 넣어 보면 `if`와 `else`가 모두 한 번씩 실행되어, 두 갈래가 모두 맞는지 확인할 수 있습니다.

### 11-2 처리 단계를 함수로 나누기

11-1의 프로그램은 짧아서 `main` 하나에 다 들어갔습니다. 프로그램이 길어지면 `main`이 수십 줄이 되어 어디가 입력이고 어디가 계산인지 한눈에 보이지 않습니다. 이때 처리 단계마다 이름을 붙여 함수로 떼어 냅니다. Chapter 10에서 함수를 쓰는 이유로 든 "다시 쓰기, 읽기 쉬움, 고치기 쉬움"이 여기서 그대로 쓰입니다.

같은 문제를 함수 세 개로 나누어 봅니다.

| 함수 | 하는 일 | 받는 값 | 돌려주는 값 |
|---|---|---|---|
| `average3` | 세 수의 평균 계산 | 정수 세 개 | 평균 (`double`) |
| `is_pass` | 합격인지 판단 | 평균 | 합격이면 1, 아니면 0 |
| `print_report` | 결과 세 줄 출력 | 합계, 평균 | 없음 (`void`) |

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

double average3(int a, int b, int c);
int is_pass(double avg);
void print_report(int sum, double avg);

int main(void)
{
    int kor, eng, math;
    int sum;
    double avg;

    /* 입력 */
    scanf("%d %d %d", &kor, &eng, &math);

    /* 처리 */
    sum = kor + eng + math;
    avg = average3(kor, eng, math);

    /* 출력 */
    print_report(sum, avg);
    return 0;
}

double average3(int a, int b, int c)
{
    return (a + b + c) / 3.0;
}

int is_pass(double avg)
{
    return avg >= 60;
}

void print_report(int sum, double avg)
{
    printf("합계: %d\n", sum);
    printf("평균: %.1f\n", avg);
    if (is_pass(avg))
    {
        printf("결과: 합격\n");
    }
    else
    {
        printf("결과: 불합격\n");
    }
}
```

**입력**

```text
80 75 62
```

**출력**

```text
합계: 217
평균: 72.3
결과: 합격
```

**코드 해석**

출력은 11-1과 똑같습니다. 달라진 것은 코드의 짜임입니다. 호출이 이어지는 모습을 그리면 다음과 같습니다.

```text
main
 |
 +-- scanf로 80, 75, 62 입력
 |
 +-- average3(80, 75, 62) 호출 ----> 72.333...을 돌려줌
 |
 +-- print_report(217, 72.333...) 호출
      |
      +-- 합계, 평균 출력
      +-- is_pass(72.333...) 호출 ----> 1을 돌려줌
      +-- "결과: 합격" 출력
```

- 맨 위의 함수 원형 세 줄이 목차 역할을 합니다. 파일을 열면 어떤 함수가 있는지 먼저 보이고, 바로 아래 `main`만 읽어도 "입력하고, 합계와 평균을 구하고, 보고서를 출력한다"는 전체 흐름이 보입니다.
- `is_pass`는 비교 연산 `avg >= 60`의 결과 1 또는 0을 그대로 돌려줍니다. `if (is_pass(avg))`는 반환값이 1이면 참, 0이면 거짓으로 읽습니다.
- 합격 기준이 70점으로 바뀌면 `is_pass` 안의 숫자 하나만 고치면 됩니다. 기준이 쓰이는 곳이 프로그램 안에 여러 군데여도 고칠 곳은 한 군데입니다.

함수로 나눌 때 기준은 "이 부분에 짧은 이름을 붙일 수 있는가"입니다. `average3`, `is_pass`처럼 하는 일이 한 단어나 두 단어로 설명되면 좋은 함수입니다. 이름을 붙이기 어렵다면 한 함수에 너무 많은 일을 넣었다는 신호입니다.

### 11-3 보통 값과 경계값으로 시험하기

#### 함수 하나만 따로 시험하기

함수로 나누면 좋은 점이 하나 더 있습니다. 프로그램 전체를 실행하지 않고 함수 하나만 따로 불러서 맞게 동작하는지 확인할 수 있습니다. `is_pass`만 시험하는 `main`을 잠깐 만들어 봅니다.

```c
#include <stdio.h>

int is_pass(double avg)
{
    return avg >= 60;
}

int main(void)
{
    printf("59.7 -> %d\n", is_pass(59.7));
    printf("60.0 -> %d\n", is_pass(60.0));
    printf("60.3 -> %d\n", is_pass(60.3));
    return 0;
}
```

**출력**

```text
59.7 -> 0
60.0 -> 1
60.3 -> 1
```

**코드 해석**

- 60.0은 `60.0 >= 60`이 참이라 1입니다. 60점 이상이 합격이므로 60점은 합격이어야 하고, 결과가 그렇게 나왔습니다.
- 시험할 값으로 60 바로 아래(59.7), 60 그 자체, 60 바로 위(60.3)를 골랐습니다. 이렇게 조건의 결과가 참에서 거짓으로 바뀌는 바로 그 지점의 값을 **경계값**이라고 합니다.

#### 경계값에서 드러나는 실수

조건을 `avg >= 60`이 아니라 `avg > 60`으로 잘못 적었다고 해 봅니다. 11-2 프로그램의 `is_pass`를 다음처럼 바꾸고 실행합니다.

```c
int is_pass(double avg)
{
    return avg > 60;
}
```

보통의 점수를 넣어 보면 아무 문제가 없어 보입니다.

| 입력 | 평균 | 출력된 결과 | 맞는 결과 |
|---|---|---|---|
| `70 80 90` | 80.0 | 합격 | 합격 |
| `30 40 50` | 40.0 | 불합격 | 불합격 |

이번에는 경계값 60을 넣습니다.

**입력**

```text
60 60 60
```

**출력**

```text
합계: 180
평균: 60.0
결과: 불합격
```

평균이 딱 60점인데 불합격이 나왔습니다. `60.0 > 60`은 거짓이기 때문입니다. 80점이나 40점처럼 경계에서 먼 값으로는 `>`와 `>=`의 차이가 드러나지 않고, 경계값을 넣어야 비로소 보입니다. `>=`로 되돌리면 `결과: 합격`이 나옵니다.

프로그램을 시험할 때는 입력을 다음처럼 골고루 고릅니다.

| 종류 | 입력 예 | 평균 | 맞는 결과 | 고른 이유 |
|---|---|---|---|---|
| 보통 값 (합격 쪽) | `80 75 62` | 72.3 | 합격 | 평범한 경우가 되는지 |
| 보통 값 (불합격 쪽) | `50 60 55` | 55.0 | 불합격 | 다른 갈래도 되는지 |
| 경계값 | `60 60 60` | 60.0 | 합격 | `>=`와 `>`를 구분하는지 |
| 경계 바로 아래 | `59 60 60` | 59.7 | 불합격 | 60에 아주 가까워도 불합격인지 |
| 가장 작은 값 | `0 0 0` | 0.0 | 불합격 | 입력 범위의 끝 |
| 가장 큰 값 | `100 100 100` | 100.0 | 합격 | 입력 범위의 끝 |

`59 60 60`은 합계가 179이고 평균이 59.666…이라서 `%.1f`로 출력하면 `59.7`입니다. 반올림해서 보여 줄 뿐 실제 값은 60보다 작으므로 불합격이 맞습니다.

#### 범위 밖의 입력 다시 받기

점수는 0부터 100까지인데, 사용자가 120이나 -5를 입력하면 이상한 합계와 평균이 나옵니다. 입력이 범위 안에 들어올 때까지 다시 묻는 함수를 만들어 두면, 점수뿐 아니라 메뉴 번호, 학생 수처럼 범위가 정해진 모든 입력에 다시 쓸 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int read_in_range(int min, int max)
{
    int n;
    scanf("%d", &n);
    while (n < min || n > max)
    {
        printf("%d부터 %d 사이로 다시 입력하세요: ", min, max);
        scanf("%d", &n);
    }
    return n;
}

int main(void)
{
    int score;

    printf("점수: ");
    score = read_in_range(0, 100);
    printf("입력한 점수: %d\n", score);
    return 0;
}
```

**실행 결과** (120, -5, 85를 차례로 입력)

```text
점수: 120
0부터 100 사이로 다시 입력하세요: -5
0부터 100 사이로 다시 입력하세요: 85
입력한 점수: 85
```

**코드 해석**

| 입력 | `n < 0` | `n > 100` | `while` 조건 | 하는 일 |
|---|---|---|---|---|
| 120 | 거짓 | 참 | 참 | 다시 묻기 |
| -5 | 참 | 거짓 | 참 | 다시 묻기 |
| 85 | 거짓 | 거짓 | 거짓 | 반복을 끝내고 85를 돌려줌 |

- `while`의 조건은 "범위 밖인가"입니다. 범위 밖이면 다시 묻고, 범위 안이면 반복을 끝냅니다.
- 범위를 매개변수 `min`, `max`로 받기 때문에 `read_in_range(1, 100)`, `read_in_range(1, 30)`처럼 범위만 바꾸어 어디에든 쓸 수 있습니다.
- 안내 문구 `점수: `는 함수 밖에서 출력합니다. 그래야 같은 함수를 "비밀 수: ", "학생 수: "처럼 다른 안내 문구와 함께 쓸 수 있습니다.
- 이 함수는 숫자를 입력한다고 가정합니다. 숫자 대신 `abc` 같은 글자를 입력하면 `scanf`가 값을 읽지 못하고 글자가 입력 버퍼에 그대로 남아서, 다시 입력하라는 문구가 끝없이 출력됩니다. 그럴 때는 Chapter 08의 무한 루프처럼 `Ctrl + C`로 프로그램을 멈춥니다.

### 11-4 예제 프로그램 1: 숫자 맞히기 게임

두 사람이 하는 숫자 맞히기 게임을 만듭니다.

- 출제자가 1부터 100 사이의 비밀 수를 입력합니다. 범위 밖이면 다시 입력받습니다.
- 도전자가 비밀 수를 보지 못하도록 빈 줄 30개를 출력해 화면을 위로 밀어 올립니다.
- 도전자는 최대 7번 추측합니다. 추측이 비밀 수보다 작으면 `업!`, 크면 `다운!`, 같으면 `정답!`을 출력합니다.
- 맞히면 몇 번 만에 맞혔는지, 7번 안에 못 맞히면 정답을 출력합니다.

#### 설계

| 구분 | 내용 |
|---|---|
| 입력 | 비밀 수 1개, 추측한 수 여러 개 (모두 1부터 100) |
| 처리 | 추측과 비밀 수를 비교, 추측 횟수 세기, 맞혔는지 기억하기 |
| 출력 | 힌트(`업!`, `다운!`, `정답!`), 마지막 결과 한 줄 |

| 변수 | 자료형 | 담는 값 |
|---|---|---|
| `secret` | `int` | 비밀 수 |
| `guess` | `int` | 이번에 추측한 수 |
| `tries` | `int` | 지금까지 추측한 횟수, 0에서 시작 |
| `solved` | `int` | 맞혔으면 1, 아직이면 0 |
| `MAX_TRY` | `const int` | 기회 횟수 7 |

| 함수 | 하는 일 |
|---|---|
| `read_in_range(min, max)` | 범위 안의 수를 입력받아 돌려줌 (11-3에서 만든 것) |
| `hide_screen()` | 빈 줄 30개 출력 |
| `check_guess(guess, secret)` | 힌트를 출력하고, 맞혔으면 1, 아니면 0을 돌려줌 |

게임이 진행되는 흐름은 다음과 같습니다.

```text
[시작]
   |
   v
비밀 수 입력, 화면 밀어 올리기
   |
   v
+--> 기회가 남았고 아직 못 맞혔나? --- 아니요 ---> 맞혔나?
|          | 예                                   | 예: "N번 만에 맞혔습니다!"
|          v                                      | 아니요: "실패! 정답은 N입니다."
|    추측 입력, tries 1 증가                       v
|          |                                    [끝]
|          v
|    check_guess: 힌트 출력, solved 갱신
|          |
+----------+
```

프로그램을 한 번에 다 적고 나서 실행하면, 오류가 났을 때 어느 부분이 틀렸는지 찾기 어렵습니다. 작은 부분을 만들고 실행해서 확인한 뒤 다음 부분을 붙이는 순서로 만듭니다.

#### 1단계: 판정 함수 만들고 따로 시험하기

게임의 핵심은 추측과 비밀 수를 비교하는 부분입니다. 이 함수부터 만들고, 정해 둔 값으로 세 갈래를 모두 시험합니다.

```c
#include <stdio.h>

int check_guess(int guess, int secret)
{
    if (guess > secret)
    {
        printf("다운!\n");
        return 0;
    }
    else if (guess < secret)
    {
        printf("업!\n");
        return 0;
    }
    printf("정답!\n");
    return 1;
}

int main(void)
{
    printf("반환값: %d\n", check_guess(50, 37));
    printf("반환값: %d\n", check_guess(20, 37));
    printf("반환값: %d\n", check_guess(37, 37));
    return 0;
}
```

**출력**

```text
다운!
반환값: 0
업!
반환값: 0
정답!
반환값: 1
```

**코드 해석**

- 50은 37보다 커서 `다운!`, 20은 작아서 `업!`, 37은 같아서 `정답!`입니다. 세 갈래가 모두 의도대로 동작합니다.
- 힌트가 `반환값:`보다 먼저 출력되었습니다. `printf("반환값: %d\n", check_guess(50, 37));`에서 `printf`가 출력하려면 먼저 인자의 값을 알아야 합니다. 그래서 인자 자리의 `check_guess(50, 37)`이 먼저 실행되어 `다운!`을 출력하고 0을 돌려준 뒤에, 바깥의 `printf`가 `반환값: 0`을 출력합니다. Chapter 10에서 `f(f(0))`을 안쪽부터 계산한 것과 같은 순서입니다.
- 맞혔을 때는 `if`와 `else if`를 모두 건너뛰고 맨 아래의 `printf("정답!\n");`과 `return 1;`에 도착합니다. 앞의 두 갈래는 `return 0;`으로 함수를 끝내므로 아래까지 내려오지 않습니다.

#### 2단계: 맞힐 때까지 반복하기

판정 함수가 맞게 동작하는 것을 확인했으니 반복을 붙입니다. 아직 비밀 수는 코드에 37로 정해 두고, 기회 제한도 두지 않습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int check_guess(int guess, int secret)
{
    if (guess > secret)
    {
        printf("다운!\n");
        return 0;
    }
    else if (guess < secret)
    {
        printf("업!\n");
        return 0;
    }
    printf("정답!\n");
    return 1;
}

int main(void)
{
    const int SECRET = 37;
    int guess;
    int tries = 0;
    int solved = 0;

    while (!solved)
    {
        printf("추측: ");
        scanf("%d", &guess);
        tries++;
        solved = check_guess(guess, SECRET);
    }
    printf("%d번 만에 맞혔습니다!\n", tries);
    return 0;
}
```

**실행 결과** (50, 25, 37을 차례로 입력)

```text
추측: 50
다운!
추측: 25
업!
추측: 37
정답!
3번 만에 맞혔습니다!
```

**코드 해석**

| 회차 | `guess` | 힌트 | `tries` | `solved` | `!solved` |
|---|---|---|---|---|---|
| 시작 | | | 0 | 0 | 1 (계속) |
| 1 | 50 | 다운! | 1 | 0 | 1 (계속) |
| 2 | 25 | 업! | 2 | 0 | 1 (계속) |
| 3 | 37 | 정답! | 3 | 1 | 0 (끝) |

- `solved`는 "맞혔는가"를 1과 0으로 기억하는 변수입니다. 이렇게 어떤 상태가 참인지 거짓인지를 담아 두는 변수를 **플래그 변수**라고 합니다. Chapter 04에서 비트 하나로 켜짐과 꺼짐을 나타낸 플래그와 같은 생각입니다.
- `while (!solved)`는 "아직 못 맞혔으면 계속"이라고 읽습니다. `check_guess`가 1을 돌려주는 순간 `!solved`가 0이 되어 반복이 끝납니다.
- `tries`는 반복할 때마다 1씩 늘어나므로, 반복이 끝났을 때 추측한 횟수가 들어 있습니다.

#### 3단계: 완성하기

남은 일은 세 가지입니다. 비밀 수를 출제자에게 입력받고, 화면을 밀어 올려 숨기고, 기회를 7번으로 제한합니다. 11-3의 `read_in_range`를 가져와서 비밀 수와 추측을 모두 1부터 100 사이로 받습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int read_in_range(int min, int max);
void hide_screen(void);
int check_guess(int guess, int secret);

int main(void)
{
    const int MAX_TRY = 7;
    int secret;
    int guess;
    int tries = 0;
    int solved = 0;

    /* 출제자: 비밀 수 정하기 */
    printf("[출제자] 비밀 수(1부터 100): ");
    secret = read_in_range(1, 100);
    hide_screen();

    /* 도전자: 맞히기 */
    printf("[도전자] 기회는 %d번입니다.\n", MAX_TRY);
    while (tries < MAX_TRY && !solved)
    {
        printf("%d번째 추측: ", tries + 1);
        guess = read_in_range(1, 100);
        tries++;
        solved = check_guess(guess, secret);
    }

    /* 결과 */
    if (solved)
    {
        printf("%d번 만에 맞혔습니다!\n", tries);
    }
    else
    {
        printf("실패! 정답은 %d입니다.\n", secret);
    }
    return 0;
}

int read_in_range(int min, int max)
{
    int n;
    scanf("%d", &n);
    while (n < min || n > max)
    {
        printf("%d부터 %d 사이로 다시 입력하세요: ", min, max);
        scanf("%d", &n);
    }
    return n;
}

void hide_screen(void)
{
    int i;
    for (i = 0; i < 30; i++)
    {
        printf("\n");
    }
}

int check_guess(int guess, int secret)
{
    if (guess > secret)
    {
        printf("다운!\n");
        return 0;
    }
    else if (guess < secret)
    {
        printf("업!\n");
        return 0;
    }
    printf("정답!\n");
    return 1;
}
```

**실행 결과 1** (비밀 수로 150, 64를 입력하고, 50, 75, 62, 68, 64를 추측)

`hide_screen`이 출력하는 빈 줄 30개는 `(빈 줄 30개)` 한 줄로 줄여 적었습니다.

```text
[출제자] 비밀 수(1부터 100): 150
1부터 100 사이로 다시 입력하세요: 64
(빈 줄 30개)
[도전자] 기회는 7번입니다.
1번째 추측: 50
업!
2번째 추측: 75
다운!
3번째 추측: 62
업!
4번째 추측: 68
다운!
5번째 추측: 64
정답!
5번 만에 맞혔습니다!
```

**실행 결과 2** (비밀 수로 99를 입력하고, 10, 20, 30, 40, 50, 60, 70을 추측)

```text
[출제자] 비밀 수(1부터 100): 99
(빈 줄 30개)
[도전자] 기회는 7번입니다.
1번째 추측: 10
업!
2번째 추측: 20
업!
3번째 추측: 30
업!
4번째 추측: 40
업!
5번째 추측: 50
업!
6번째 추측: 60
업!
7번째 추측: 70
업!
실패! 정답은 99입니다.
```

**코드 해석**

반복을 계속할지는 두 조건을 `&&`로 묶어 정합니다. 둘 다 참일 때만 계속합니다.

| 상황 | `tries < MAX_TRY` | `!solved` | 전체 | 결과 |
|---|---|---|---|---|
| 기회가 남았고 아직 못 맞힘 | 참 | 참 | 참 | 한 번 더 추측 |
| 맞힘 | 참 또는 거짓 | 거짓 | 거짓 | 반복 끝, `solved`가 1 |
| 7번 모두 틀림 | 거짓 | 참 | 거짓 | 반복 끝, `solved`가 0 |

- 반복이 끝난 이유는 두 가지일 수 있습니다. 그래서 반복 뒤에서 `solved`를 다시 보고 어느 쪽인지 가려 결과를 출력합니다. 7번째 추측에서 맞히면 `tries < MAX_TRY`와 `!solved`가 둘 다 거짓이 되지만, `solved`가 1이므로 `7번 만에 맞혔습니다!`가 출력됩니다. `tries`가 7인지로 판단했다면 이 경우를 실패로 잘못 출력했을 것입니다.
- 실행 결과 1에서 150은 `read_in_range` 안에서 다시 묻느라 비밀 수가 되지 못했습니다. 추측도 같은 함수로 받으므로 0이나 101을 입력하면 기회를 쓰지 않고 다시 묻습니다. `tries++`가 `read_in_range`가 돌려준 뒤에 실행되기 때문입니다.
- `MAX_TRY`를 `const int`로 만들어 두었으므로, 기회를 10번으로 바꾸려면 숫자 하나만 고치면 됩니다. 안내 문구의 `기회는 %d번입니다`도 `MAX_TRY`를 출력하므로 함께 바뀝니다.
- 실행 결과 1의 추측 50, 75, 62, 68, 64는 남은 범위의 가운데를 골라 후보를 절반씩 줄여 가는 전략입니다. 틀릴 때마다 후보가 절반 이하로 줄어 100개가 50, 25, 12, 6, 3, 1개가 됩니다. 여섯 번 틀리면 후보가 하나만 남으므로, 1부터 100 사이의 어떤 수든 일곱 번째 안에는 맞힐 수 있습니다. 기회를 7번으로 정한 이유입니다.

### 11-5 예제 프로그램 2: 성적표

학생들의 점수를 받아 성적표를 출력하는 프로그램을 만듭니다.

- 학생 수(1부터 30)를 입력받고, 학생마다 점수(0부터 100)를 입력받습니다.
- 학생마다 번호, 점수, 학점을 표 모양으로 출력합니다. 학점은 90점 이상 A, 80점 이상 B, 70점 이상 C, 60점 이상 D, 그 밖에는 F입니다.
- 평균, 최고 점수와 그 학생 번호, 최저 점수와 그 학생 번호를 출력합니다.
- 학점별 인원을 `*` 막대로 출력합니다.

#### 설계

| 구분 | 내용 |
|---|---|
| 입력 | 학생 수 `n`, 점수 `n`개 |
| 처리 | 합계, 최고와 최저의 위치, 학점 계산, 학점별 인원 세기 |
| 출력 | 성적표, 평균, 최고, 최저, 학점별 막대 |

| 변수 | 자료형 | 담는 값 |
|---|---|---|
| `scores[30]` | `int` 배열 | 점수. 최대 30명 |
| `n` | `int` | 학생 수 |
| `sum` | `int` | 점수 합계 |
| `max_i`, `min_i` | `int` | 최고, 최저 점수가 있는 칸의 인덱스 |
| `count[5]` | `int` 배열 | 학점 A, B, C, D, F의 인원 |
| `letters` | `char` 배열 | 문자열 `"ABCDF"`. 0번부터 4번 칸이 학점 글자 |

| 함수 | 하는 일 |
|---|---|
| `read_in_range(min, max)` | 범위 안의 수를 입력받아 돌려줌 (11-3) |
| `grade_of(score)` | 점수 하나를 받아 학점 글자를 돌려줌 |
| `grade_index(grade)` | 학점 글자를 받아 `count`의 칸 번호(0부터 4)를 돌려줌 |
| `print_bar(n)` | `*`를 `n`개 출력하고 줄을 바꿈 |

함수에는 배열 전체가 아니라 `scores[i]`처럼 칸 하나의 값을 넘깁니다. 칸 하나는 `int` 값 하나이므로 Chapter 10에서처럼 값에 의한 전달로 넘어갑니다. 배열 전체를 함수에 넘기는 방법은 Chapter 14에서 다룹니다.

학점 글자와 `count` 배열의 칸은 다음처럼 짝을 짓습니다.

```text
인덱스      [0]   [1]   [2]   [3]   [4]   [5]
letters  |  'A' | 'B' | 'C' | 'D' | 'F' | '\0' |
count    |   0  |  0  |  0  |  0  |  0  |
```

`count[0]`은 A를 받은 인원, `count[4]`는 F를 받은 인원입니다. 학점은 E를 건너뛰고 F로 가기 때문에 `'F' - 'A'`처럼 아스키 코드를 빼서 칸 번호를 구하면 5가 나와 맞지 않습니다. 그래서 `grade_index`가 글자마다 칸 번호를 직접 정해 줍니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int read_in_range(int min, int max);
char grade_of(int score);
int grade_index(char grade);
void print_bar(int n);

int main(void)
{
    int scores[30];
    int count[5] = { 0 };
    char letters[] = "ABCDF";
    int n, i;
    int sum = 0;
    int max_i = 0, min_i = 0;
    char g;

    /* 입력 */
    printf("학생 수: ");
    n = read_in_range(1, 30);
    for (i = 0; i < n; i++)
    {
        printf("%d번 점수: ", i + 1);
        scores[i] = read_in_range(0, 100);
    }

    /* 처리 */
    for (i = 0; i < n; i++)
    {
        sum += scores[i];
        if (scores[i] > scores[max_i])
        {
            max_i = i;
        }
        if (scores[i] < scores[min_i])
        {
            min_i = i;
        }
        g = grade_of(scores[i]);
        count[grade_index(g)]++;
    }

    /* 출력 */
    printf("\n번호  점수  학점\n");
    for (i = 0; i < n; i++)
    {
        printf("%4d  %4d  %4c\n", i + 1, scores[i], grade_of(scores[i]));
    }
    printf("평균: %.1f\n", (double)sum / n);
    printf("최고: %d점 (%d번)\n", scores[max_i], max_i + 1);
    printf("최저: %d점 (%d번)\n", scores[min_i], min_i + 1);
    for (i = 0; i < 5; i++)
    {
        printf("%c %d명 |", letters[i], count[i]);
        print_bar(count[i]);
    }
    return 0;
}

int read_in_range(int min, int max)
{
    int n;
    scanf("%d", &n);
    while (n < min || n > max)
    {
        printf("%d부터 %d 사이로 다시 입력하세요: ", min, max);
        scanf("%d", &n);
    }
    return n;
}

char grade_of(int score)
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

int grade_index(char grade)
{
    switch (grade)
    {
    case 'A':
        return 0;
    case 'B':
        return 1;
    case 'C':
        return 2;
    case 'D':
        return 3;
    default:
        return 4;
    }
}

void print_bar(int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("*");
    }
    printf("\n");
}
```

**실행 결과** (학생 수 5, 점수 95, 72, 88, 52, 85를 입력)

```text
학생 수: 5
1번 점수: 95
2번 점수: 72
3번 점수: 88
4번 점수: 52
5번 점수: 85

번호  점수  학점
   1    95     A
   2    72     C
   3    88     B
   4    52     F
   5    85     B
평균: 78.4
최고: 95점 (1번)
최저: 52점 (4번)
A 1명 |*
B 2명 |**
C 1명 |*
D 0명 |
F 1명 |*
```

**코드 해석**

처리 부분의 반복 하나가 합계, 최고, 최저, 학점별 인원을 한꺼번에 구합니다. 회차마다 변수가 바뀌는 모습은 다음과 같습니다.

| `i` | `scores[i]` | `sum` | `max_i` | `min_i` | 학점 | 늘어나는 칸 |
|---|---|---|---|---|---|---|
| 시작 | | 0 | 0 | 0 | | |
| 0 | 95 | 95 | 0 | 0 | A | `count[0]` |
| 1 | 72 | 167 | 0 | 1 | C | `count[2]` |
| 2 | 88 | 255 | 0 | 1 | B | `count[1]` |
| 3 | 52 | 307 | 0 | 3 | F | `count[4]` |
| 4 | 85 | 392 | 0 | 3 | B | `count[1]` |

- 반복이 끝나면 `count`는 `{ 1, 2, 1, 0, 1 }`입니다. 평균은 392 ÷ 5 = 78.4입니다.
- `max_i`와 `min_i`는 값이 아니라 **인덱스**를 기억합니다. 인덱스를 알면 `scores[max_i]`로 값도 알 수 있고, `max_i + 1`로 학생 번호도 알 수 있습니다. 인덱스는 0부터, 학생 번호는 1부터 세므로 1을 더합니다.
- `count[grade_index(g)]++;`는 안쪽부터 읽습니다. `g`가 `'B'`이면 `grade_index('B')`가 1을 돌려주고, 식은 `count[1]++;`가 됩니다.
- `grade_of`는 `if`, `else if`를 위에서부터 차례로 검사하므로 88점은 `score >= 90`에서 거짓, `score >= 80`에서 참이 되어 `'B'`를 돌려줍니다. 조건을 `score >= 60`부터 적으면 95점도 첫 조건에서 `'D'`가 되므로, 큰 기준부터 적습니다.
- `grade_index`는 `case`마다 `break` 대신 `return`을 씁니다. `return`은 함수 전체를 끝내므로 다음 `case`로 이어서 실행될 일이 없습니다.
- 표의 제목 줄 `번호  점수  학점`은 한글 두 글자가 콘솔 창에서 영문 네 칸 너비를 차지합니다. 그래서 값 줄을 `%4d  %4d  %4c`로 출력하면 네 칸씩 오른쪽 정렬되어 제목과 세로줄이 맞습니다.
- 출력 부분 첫 줄 `printf("\n번호  점수  학점\n");` 맨 앞의 `\n`은 입력과 성적표 사이에 빈 줄을 하나 넣습니다.

### 11-6 예제 프로그램 3: 메뉴 프로그램

게임의 마을 화면처럼 메뉴를 보여 주고, 사용자가 고른 번호에 따라 일을 한 뒤 다시 메뉴로 돌아오는 프로그램을 만듭니다. 메뉴 프로그램의 뼈대는 "반복 + 입력 + `switch`"입니다.

#### 반복문 안의 switch와 break

먼저 뼈대만 만들어 봅니다. 0을 고르면 끝나도록 `case 0:`에 `break`를 적었습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int choice;

    while (1)
    {
        printf("1. 인사  0. 종료\n");
        printf("선택: ");
        scanf("%d", &choice);

        switch (choice)
        {
        case 1:
            printf("안녕하세요!\n");
            break;
        case 0:
            printf("종료합니다.\n");
            break;
        default:
            printf("없는 메뉴입니다.\n");
            break;
        }
    }
    return 0;
}
```

**실행 결과** (1, 0, 0을 차례로 입력)

```text
1. 인사  0. 종료
선택: 1
안녕하세요!
1. 인사  0. 종료
선택: 0
종료합니다.
1. 인사  0. 종료
선택: 0
종료합니다.
1. 인사  0. 종료
선택: 
```

`종료합니다.`가 출력되었는데 프로그램이 끝나지 않고 메뉴가 다시 나옵니다. 몇 번을 0을 입력해도 같습니다. 이 프로그램은 `Ctrl + C`를 누르거나 콘솔 창을 닫아야 끝납니다.

`break`는 자신을 감싸고 있는 **가장 가까운** `switch`나 반복문 하나만 빠져나갑니다. `case 0:`의 `break`를 감싸고 있는 가장 가까운 것은 `while`이 아니라 `switch`입니다.

```text
while (1)
{
    ...
    switch (choice)
    {
    case 0:
        printf("종료합니다.\n");
        break;   ----+
    }                |  switch만 빠져나옴
    <----------------+
    (여기서 while의 본문이 끝나므로, 다시 while의 처음으로)
}
```

`switch`를 빠져나오면 `while` 본문의 끝이므로 반복의 처음으로 돌아가 메뉴를 또 출력합니다. Chapter 07에서 `switch`의 `break`를, Chapter 08에서 반복문의 `break`를 따로 배웠는데, 둘을 겹쳐 쓰면 이런 차이가 생깁니다.

해결 방법은 반복의 조건 자체를 "0을 고르지 않았으면 계속"으로 만드는 것입니다. 메뉴는 최소 한 번은 보여 줘야 하므로 `do-while`이 잘 맞습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int choice;

    do
    {
        printf("1. 인사  0. 종료\n");
        printf("선택: ");
        scanf("%d", &choice);

        switch (choice)
        {
        case 1:
            printf("안녕하세요!\n");
            break;
        case 0:
            printf("종료합니다.\n");
            break;
        default:
            printf("없는 메뉴입니다.\n");
            break;
        }
    } while (choice != 0);

    return 0;
}
```

**실행 결과** (1, 7, 0을 차례로 입력)

```text
1. 인사  0. 종료
선택: 1
안녕하세요!
1. 인사  0. 종료
선택: 7
없는 메뉴입니다.
1. 인사  0. 종료
선택: 0
종료합니다.
```

**코드 해석**

- 0을 고르면 `case 0:`에서 `종료합니다.`를 출력하고 `break`로 `switch`를 빠져나옵니다. 여기까지는 앞의 코드와 같습니다.
- 그다음 `do-while`의 조건 `choice != 0`을 검사합니다. `choice`가 0이므로 거짓이 되어 반복이 끝납니다.
- 7처럼 없는 번호는 `default:`로 가서 안내만 하고, `7 != 0`이 참이므로 메뉴로 돌아갑니다.

#### 모험가 마을 완성하기

뼈대에 게임 기능을 붙입니다. 메뉴는 다음 네 가지입니다.

| 번호 | 메뉴 | 하는 일 |
|---|---|---|
| 1 | 상태 | HP와 골드를 출력합니다 |
| 2 | 사냥 | HP가 30 줄고 골드가 40 늘어납니다. HP가 30 이하면 사냥할 수 없습니다 |
| 3 | 포션 구매 | 골드 50을 내고 HP를 50 회복합니다. HP는 100을 넘지 않습니다. 골드가 50보다 적으면 살 수 없습니다 |
| 0 | 종료 | 프로그램을 끝냅니다 |

HP와 골드는 상태 보기, 사냥, 포션 구매가 모두 읽고 바꾸는 값입니다. Chapter 10의 골드 예제처럼 여러 함수가 함께 써야 하는 값이므로 전역 변수로 만듭니다. 메뉴 하나마다 함수 하나를 만들고, `main`의 `switch`는 번호에 맞는 함수를 호출하기만 합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int hp = 100;
int gold = 0;

void print_menu(void);
void show_status(void);
void hunt(void);
void buy_potion(void);

int main(void)
{
    int choice;

    do
    {
        print_menu();
        scanf("%d", &choice);

        switch (choice)
        {
        case 1:
            show_status();
            break;
        case 2:
            hunt();
            break;
        case 3:
            buy_potion();
            break;
        case 0:
            printf("모험을 마칩니다.\n");
            break;
        default:
            printf("없는 메뉴입니다.\n");
            break;
        }
    } while (choice != 0);

    return 0;
}

void print_menu(void)
{
    printf("\n[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료\n");
    printf("선택: ");
}

void show_status(void)
{
    printf("HP %d/100, 골드 %d\n", hp, gold);
}

void hunt(void)
{
    if (hp <= 30)
    {
        printf("HP가 부족해서 사냥할 수 없습니다.\n");
        return;
    }
    hp -= 30;
    gold += 40;
    printf("사냥 성공! HP -30, 골드 +40\n");
}

void buy_potion(void)
{
    if (gold < 50)
    {
        printf("골드가 부족합니다. (필요: 50, 보유: %d)\n", gold);
        return;
    }
    gold -= 50;
    hp += 50;
    if (hp > 100)
    {
        hp = 100;
    }
    printf("포션을 마셨습니다. HP %d\n", hp);
}
```

**실행 결과** (2, 2, 2, 2, 3, 3, 3, 1, 0을 차례로 입력)

```text

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 2
사냥 성공! HP -30, 골드 +40

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 2
사냥 성공! HP -30, 골드 +40

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 2
사냥 성공! HP -30, 골드 +40

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 2
HP가 부족해서 사냥할 수 없습니다.

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 3
포션을 마셨습니다. HP 60

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 3
포션을 마셨습니다. HP 100

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 3
골드가 부족합니다. (필요: 50, 보유: 20)

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 1
HP 100/100, 골드 20

[1] 상태 [2] 사냥 [3] 포션 구매 [0] 종료
선택: 0
모험을 마칩니다.
```

**코드 해석**

선택할 때마다 전역 변수 `hp`와 `gold`가 바뀌는 모습입니다.

| 선택 | 실행된 함수 | 조건 | `hp` | `gold` |
|---|---|---|---|---|
| 시작 | | | 100 | 0 |
| 2 | `hunt` | `100 <= 30` 거짓 → 사냥 | 70 | 40 |
| 2 | `hunt` | `70 <= 30` 거짓 → 사냥 | 40 | 80 |
| 2 | `hunt` | `40 <= 30` 거짓 → 사냥 | 10 | 120 |
| 2 | `hunt` | `10 <= 30` 참 → `return;` | 10 | 120 |
| 3 | `buy_potion` | `120 < 50` 거짓 → 구매 | 60 | 70 |
| 3 | `buy_potion` | 구매 후 110 → 100으로 맞춤 | 100 | 20 |
| 3 | `buy_potion` | `20 < 50` 참 → `return;` | 100 | 20 |
| 1 | `show_status` | | 100 | 20 |
| 0 | | 반복 끝 | 100 | 20 |

- 출력 맨 첫 줄이 빈 줄인 것은 `print_menu`가 `\n`으로 시작하기 때문입니다. 메뉴 앞에 빈 줄이 하나씩 들어가서 회차가 눈으로 구분됩니다.
- `hunt`와 `buy_potion`은 할 수 없는 상황을 맨 위에서 먼저 검사하고 `return;`으로 끝냅니다. Chapter 10에서 본 것처럼 `void` 함수도 `return;`으로 중간에 끝낼 수 있습니다. 이렇게 하면 아래쪽 코드는 "할 수 있는 상황"만 생각하고 적으면 됩니다.
- 두 번째 포션에서 HP는 60 + 50 = 110이 되었다가 `if (hp > 100)`에 걸려 100이 되었습니다. 값이 정해진 최댓값을 넘지 않게 맞추는 이 모양은 게임에서 자주 씁니다.
- `main`은 메뉴 번호를 함수에 연결해 주기만 합니다. 메뉴가 열 개로 늘어도 `main`의 모양은 그대로이고 `case`만 늘어납니다.

#### 메뉴 하나 더하기

이 짜임에서는 기능을 더할 때 고칠 곳이 정해져 있습니다. HP를 10 회복하는 [4] 휴식을 더해 봅니다.

| 고칠 곳 | 내용 |
|---|---|
| 함수 원형 | `void rest(void);` 한 줄 추가 |
| `print_menu` | 메뉴 문구에 `[4] 휴식` 추가 |
| `main`의 `switch` | `case 4:`에서 `rest();` 호출 |
| 함수 정의 | `rest` 함수 작성 |

```c
void rest(void);
```

```c
void print_menu(void)
{
    printf("\n[1] 상태 [2] 사냥 [3] 포션 구매 [4] 휴식 [0] 종료\n");
    printf("선택: ");
}
```

```c
        case 4:
            rest();
            break;
```

```c
void rest(void)
{
    hp += 10;
    if (hp > 100)
    {
        hp = 100;
    }
    printf("휴식했습니다. HP %d\n", hp);
}
```

함수 원형은 다른 원형들 아래에, `case 4:`는 `case 3:`의 `break;` 다음 줄에, `rest` 정의는 파일 맨 아래에 넣습니다.

**실행 결과** (2, 4, 0을 차례로 입력)

```text

[1] 상태 [2] 사냥 [3] 포션 구매 [4] 휴식 [0] 종료
선택: 2
사냥 성공! HP -30, 골드 +40

[1] 상태 [2] 사냥 [3] 포션 구매 [4] 휴식 [0] 종료
선택: 4
휴식했습니다. HP 80

[1] 상태 [2] 사냥 [3] 포션 구매 [4] 휴식 [0] 종료
선택: 0
모험을 마칩니다.
```

사냥으로 70이 된 HP가 휴식으로 80이 되었습니다. 이미 있던 `hunt`, `buy_potion`은 한 글자도 고치지 않았습니다. 함수로 나누어 두면 새 기능이 기존 기능을 망가뜨릴 걱정이 줄어듭니다.

## 연습문제

`scanf`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다. 안내 문구를 출력하는 문제의 출력 예는 콘솔 창에 보이는 그대로, 입력한 값까지 함께 적었습니다.

### 쉬움

#### 1. 게임 타이틀 화면

최고 점수를 정수로 입력받아 아래처럼 출력하세요. 최고 점수는 다섯 자리로, 빈 자리는 0으로 채웁니다.

**입력 예**

```text
1500
```

**출력 예**

```text
=== "SPACE WAR" ===
Best: 01500
Path: C:\game\war.exe
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int best;

    scanf("%d", &best);
    printf("=== \"SPACE WAR\" ===\n");
    printf("Best: %05d\n", best);
    printf("Path: C:\\game\\war.exe\n");
    return 0;
}
```

큰따옴표는 `\"`, 역슬래시는 `\\`로 적습니다. `%05d`는 다섯 칸에 맞추고 빈 칸을 0으로 채웁니다.

</details>

#### 2. 플레이 시간

플레이 시간을 초 단위 정수로 입력받아 `시:분:초` 모양으로 출력하세요. 시, 분, 초는 모두 두 자리로, 빈 자리는 0으로 채웁니다.

**입력 예**

```text
3725
```

**출력 예**

```text
01:02:05
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int total, h, m, s;

    scanf("%d", &total);
    h = total / 3600;
    m = total % 3600 / 60;
    s = total % 60;
    printf("%02d:%02d:%02d\n", h, m, s);
    return 0;
}
```

1시간은 3600초입니다. 3725 / 3600 = 1시간, 남은 3725 % 3600 = 125초를 60으로 나누면 2분, 3725 % 60 = 5초입니다. `%`와 `/`는 우선순위가 같아서 왼쪽부터 계산하므로 `total % 3600 / 60`은 `(total % 3600) / 60`과 같습니다.

</details>

#### 3. 동전 거스름돈

거스름돈 금액을 입력받아 500원, 100원, 50원, 10원 동전으로 줄 때 각 동전의 개수를 출력하세요. 큰 동전부터 최대한 많이 씁니다. 금액은 10의 배수입니다.

**입력 예**

```text
1880
```

**출력 예**

```text
500원: 3개
100원: 3개
50원: 1개
10원: 3개
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int money;

    scanf("%d", &money);
    printf("500원: %d개\n", money / 500);
    money %= 500;
    printf("100원: %d개\n", money / 100);
    money %= 100;
    printf("50원: %d개\n", money / 50);
    money %= 50;
    printf("10원: %d개\n", money / 10);
    return 0;
}
```

1880 / 500 = 3개이고 남는 돈은 1880 % 500 = 380원입니다. 380원에서 100원 3개, 남는 80원에서 50원 1개, 남는 30원에서 10원 3개입니다. `money %= 500;`은 "500원으로 주고 남은 돈"으로 `money`를 바꿉니다.

</details>

#### 4. 대소문자 뒤집기

문자 하나를 입력받아 소문자면 대문자로, 대문자면 소문자로 바꾸고, 영문자가 아니면 그대로 둡니다. 바꾸기 전과 후의 문자와 아스키 코드를 출력하세요.

**입력 예 1**

```text
g
```

**출력 예 1**

```text
g -> G (103 -> 71)
```

**입력 예 2**

```text
7
```

**출력 예 2**

```text
7 -> 7 (55 -> 55)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char c, r;

    scanf(" %c", &c);
    if (c >= 'a' && c <= 'z')
    {
        r = c - 32;
    }
    else if (c >= 'A' && c <= 'Z')
    {
        r = c + 32;
    }
    else
    {
        r = c;
    }
    printf("%c -> %c (%d -> %d)\n", c, r, c, r);
    return 0;
}
```

아스키 코드에서 소문자는 대문자보다 32 큽니다. 같은 `char` 값을 `%c`로 출력하면 글자, `%d`로 출력하면 코드 번호가 나옵니다.

</details>

#### 5. 입장료 함수

나이를 받아 입장료를 돌려주는 함수 `int ticket_price(int age)`를 만드세요. 7세 이하는 0원, 8세부터 19세까지는 5000원, 20세부터 64세까지는 10000원, 65세 이상은 3000원입니다. `main`에서 나이를 입력받아 요금을 출력합니다.

**입력 예**

```text
15
```

**출력 예**

```text
요금: 5000원
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int ticket_price(int age)
{
    if (age <= 7)
    {
        return 0;
    }
    else if (age <= 19)
    {
        return 5000;
    }
    else if (age <= 64)
    {
        return 10000;
    }
    return 3000;
}

int main(void)
{
    int age;

    scanf("%d", &age);
    printf("요금: %d원\n", ticket_price(age));
    return 0;
}
```

위의 조건이 거짓일 때만 아래 조건을 검사하므로, `age <= 19`에 도착했다면 이미 8세 이상입니다. 그래서 `age >= 8 && age <= 19`처럼 아래쪽 끝을 다시 적지 않아도 됩니다.

</details>

#### 6. 사칙연산 계산기

`정수 연산자 정수` 모양의 식을 입력받아 결과를 소수 둘째 자리까지 출력하세요. 연산자는 `+`, `-`, `*`, `/` 중 하나입니다. 0으로 나누거나 모르는 연산자가 들어오면 `계산할 수 없습니다.`를 출력합니다.

**입력 예 1**

```text
7 / 2
```

**출력 예 1**

```text
7 / 2 = 3.50
```

**입력 예 2**

```text
5 / 0
```

**출력 예 2**

```text
계산할 수 없습니다.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a, b;
    char op;
    double result = 0;
    int ok = 1;

    scanf("%d %c %d", &a, &op, &b);

    switch (op)
    {
    case '+':
        result = a + b;
        break;
    case '-':
        result = a - b;
        break;
    case '*':
        result = a * b;
        break;
    case '/':
        if (b == 0)
        {
            ok = 0;
        }
        else
        {
            result = (double)a / b;
        }
        break;
    default:
        ok = 0;
        break;
    }

    if (ok)
    {
        printf("%d %c %d = %.2f\n", a, op, b, result);
    }
    else
    {
        printf("계산할 수 없습니다.\n");
    }
    return 0;
}
```

형식 문자열의 `%c` 앞 공백이 `7` 뒤의 공백을 건너뛰고 `/`를 읽습니다. `(double)a / b`로 형 변환해야 7 / 2가 3이 아니라 3.5가 됩니다. `ok`는 계산할 수 있는지를 기억하는 플래그 변수입니다.

</details>

#### 7. 상태 이상 표시

캐릭터의 상태 이상을 정수 하나로 입력받습니다. 0번 비트는 독, 1번 비트는 기절, 2번 비트는 화상입니다. 각 상태가 켜져 있으면 `O`, 꺼져 있으면 `X`를 출력하세요.

**입력 예**

```text
5
```

**출력 예**

```text
독: O
기절: X
화상: O
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    const unsigned int POISON = 1u << 0;
    const unsigned int STUN = 1u << 1;
    const unsigned int BURN = 1u << 2;
    int input;
    unsigned int state;

    scanf("%d", &input);
    state = (unsigned int)input;

    printf("독: %c\n", (state & POISON) != 0 ? 'O' : 'X');
    printf("기절: %c\n", (state & STUN) != 0 ? 'O' : 'X');
    printf("화상: %c\n", (state & BURN) != 0 ? 'O' : 'X');
    return 0;
}
```

5는 2진수로 `101`이라 0번과 2번 비트가 켜져 있습니다. `state & STUN`은 `101 & 010 = 000`이므로 기절은 `X`입니다. 비트 연산은 `unsigned`로 하므로 입력받은 값을 `unsigned int`로 바꿔 담았습니다.

</details>

#### 8. 세 수 중 가장 큰 수

두 수 중 큰 수를 돌려주는 `int max2(int a, int b)`를 만들고, 이 함수를 이용해 세 수 중 가장 큰 수를 돌려주는 `int max3(int a, int b, int c)`를 만드세요.

**입력 예**

```text
4 9 2
```

**출력 예**

```text
9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int max2(int a, int b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

int max3(int a, int b, int c)
{
    return max2(max2(a, b), c);
}

int main(void)
{
    int a, b, c;

    scanf("%d %d %d", &a, &b, &c);
    printf("%d\n", max3(a, b, c));
    return 0;
}
```

안쪽의 `max2(4, 9)`가 9를 돌려주고, 바깥은 `max2(9, 2)`가 되어 9입니다.

</details>

#### 9. 거듭제곱 함수

정수 `base`와 0 이상의 정수 `exp`를 받아 `base`의 `exp`제곱을 돌려주는 함수 `int power(int base, int exp)`를 반복문으로 만드세요.

**입력 예**

```text
2 10
```

**출력 예**

```text
1024
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int power(int base, int exp)
{
    int result = 1;
    int i;

    for (i = 0; i < exp; i++)
    {
        result *= base;
    }
    return result;
}

int main(void)
{
    int base, exp;

    scanf("%d %d", &base, &exp);
    printf("%d\n", power(base, exp));
    return 0;
}
```

`result`는 곱하기를 쌓아 가므로 0이 아니라 1에서 시작합니다. `exp`가 0이면 반복이 한 번도 돌지 않아 1을 돌려주는데, 어떤 수의 0제곱은 1이므로 맞습니다.

</details>

#### 10. 재귀로 합 구하기

1부터 `n`까지의 합을 돌려주는 재귀 함수 `int sum_to(int n)`을 만드세요. `n`은 1 이상입니다.

**입력 예**

```text
10
```

**출력 예**

```text
55
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int sum_to(int n)
{
    if (n == 1)
    {
        return 1;
    }
    return n + sum_to(n - 1);
}

int main(void)
{
    int n;

    scanf("%d", &n);
    printf("%d\n", sum_to(n));
    return 0;
}
```

종료 조건은 `n == 1`일 때 1입니다. 그 밖에는 "1부터 n까지의 합 = n + (1부터 n - 1까지의 합)"을 그대로 옮겼습니다.

</details>

#### 11. 줄 맞춘 구구단

단을 입력받아 구구단을 출력하세요. 곱한 결과는 두 칸에 오른쪽 정렬합니다.

**입력 예**

```text
7
```

**출력 예**

```text
7 x 1 =  7
7 x 2 = 14
7 x 3 = 21
7 x 4 = 28
7 x 5 = 35
7 x 6 = 42
7 x 7 = 49
7 x 8 = 56
7 x 9 = 63
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int dan, i;

    scanf("%d", &dan);
    for (i = 1; i <= 9; i++)
    {
        printf("%d x %d = %2d\n", dan, i, dan * i);
    }
    return 0;
}
```

`%2d`가 한 자리 수 7 앞에 빈칸 하나를 넣어 14, 21과 끝자리를 맞춥니다.

</details>

#### 12. 함수로 별 삼각형

`*`를 `n`개 출력하고 줄을 바꾸는 함수 `void print_stars(int n)`을 만들고, 이 함수를 반복해서 호출해 높이 `h`의 직각삼각형을 출력하세요.

**입력 예**

```text
4
```

**출력 예**

```text
*
**
***
****
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_stars(int n)
{
    int i;

    for (i = 0; i < n; i++)
    {
        printf("*");
    }
    printf("\n");
}

int main(void)
{
    int h, row;

    scanf("%d", &h);
    for (row = 1; row <= h; row++)
    {
        print_stars(row);
    }
    return 0;
}
```

Chapter 08의 중첩 반복문에서 안쪽 반복을 함수로 떼어 낸 모양입니다. `main`에는 "줄마다 별을 줄 번호만큼 찍는다"는 뜻만 남습니다.

</details>

#### 13. 짝수와 홀수 세기

정수의 개수 `n`을 입력받고, 이어서 정수 `n`개를 입력받아 짝수와 홀수가 각각 몇 개인지 출력하세요.

**입력 예**

```text
6
3 8 5 11 7 2
```

**출력 예**

```text
짝수: 2개
홀수: 4개
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n, i, x;
    int even = 0, odd = 0;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &x);
        if (x % 2 == 0)
        {
            even++;
        }
        else
        {
            odd++;
        }
    }
    printf("짝수: %d개\n", even);
    printf("홀수: %d개\n", odd);
    return 0;
}
```

값을 한 번씩 보고 바로 세면 되므로 배열에 저장하지 않아도 됩니다. 8과 2가 짝수, 3, 5, 11, 7이 홀수입니다.

</details>

#### 14. 평균 이상인 값

정수 5개를 입력받아 배열에 저장하고, 평균을 소수 첫째 자리까지 출력한 뒤 평균 이상인 값을 입력 순서대로 한 줄에 출력하세요.

**입력 예**

```text
70 85 60 95 80
```

**출력 예**

```text
평균: 78.0
평균 이상: 85 95 80
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[5];
    int i;
    int sum = 0;
    double avg;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
        sum += a[i];
    }
    avg = (double)sum / 5;

    printf("평균: %.1f\n", avg);
    printf("평균 이상: ");
    for (i = 0; i < 5; i++)
    {
        if (a[i] >= avg)
        {
            printf("%d ", a[i]);
        }
    }
    printf("\n");
    return 0;
}
```

합계는 390이고 평균은 78.0입니다. 평균은 값을 모두 읽은 뒤에야 알 수 있으므로, 값을 배열에 저장해 두었다가 두 번째 반복에서 다시 봅니다. 이 문제에 배열이 필요한 이유입니다.

</details>

#### 15. 단어 분석

공백 없는 단어 하나(99글자 이하)를 입력받아 글자 수, 대문자 개수, 숫자 개수를 출력하세요.

**입력 예**

```text
Hello2World9
```

**출력 예**

```text
길이: 12
대문자: 2개
숫자: 2개
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int i;
    int upper = 0, digit = 0;

    scanf("%s", word);
    for (i = 0; word[i] != '\0'; i++)
    {
        if (word[i] >= 'A' && word[i] <= 'Z')
        {
            upper++;
        }
        else if (word[i] >= '0' && word[i] <= '9')
        {
            digit++;
        }
    }
    printf("길이: %d\n", i);
    printf("대문자: %d개\n", upper);
    printf("숫자: %d개\n", digit);
    return 0;
}
```

반복은 `'\0'`을 만나면 끝나므로, 끝났을 때의 `i`가 곧 글자 수입니다. 숫자 글자 `'0'`부터 `'9'`도 아스키 코드가 연속이라 범위로 검사할 수 있습니다.

</details>

### 보통

#### 16. 소수 찾기

1과 자기 자신으로만 나누어떨어지는 2 이상의 정수를 소수라고 합니다. 소수면 1, 아니면 0을 돌려주는 함수 `int is_prime(int n)`을 만들고, `n`을 입력받아 2부터 `n`까지의 소수와 그 개수를 출력하세요.

**입력 예**

```text
20
```

**출력 예**

```text
2 3 5 7 11 13 17 19
개수: 8
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int is_prime(int n)
{
    int i;

    if (n < 2)
    {
        return 0;
    }
    for (i = 2; i < n; i++)
    {
        if (n % i == 0)
        {
            return 0;
        }
    }
    return 1;
}

int main(void)
{
    int n, i;
    int count = 0;

    scanf("%d", &n);
    for (i = 2; i <= n; i++)
    {
        if (is_prime(i))
        {
            printf("%d ", i);
            count++;
        }
    }
    printf("\n");
    printf("개수: %d\n", count);
    return 0;
}
```

`is_prime`은 2부터 `n - 1`까지 나누어 보다가 나누어떨어지는 수를 하나라도 찾으면 그 자리에서 `return 0;`으로 끝납니다. 반복을 끝까지 통과하면 나누어떨어지는 수가 없었다는 뜻이므로 1을 돌려줍니다.

</details>

#### 17. 자릿수의 합과 뒤집은 수

양의 정수를 받아 각 자릿수의 합을 돌려주는 `int digit_sum(int n)`과, 자릿수를 거꾸로 뒤집은 수를 돌려주는 `int reverse_number(int n)`을 만드세요.

**입력 예**

```text
12345
```

**출력 예**

```text
자릿수 합: 15
뒤집은 수: 54321
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int digit_sum(int n)
{
    int sum = 0;

    while (n > 0)
    {
        sum += n % 10;
        n /= 10;
    }
    return sum;
}

int reverse_number(int n)
{
    int r = 0;

    while (n > 0)
    {
        r = r * 10 + n % 10;
        n /= 10;
    }
    return r;
}

int main(void)
{
    int n;

    scanf("%d", &n);
    printf("자릿수 합: %d\n", digit_sum(n));
    printf("뒤집은 수: %d\n", reverse_number(n));
    return 0;
}
```

`n % 10`은 마지막 자리, `n /= 10`은 마지막 자리를 떼어 냅니다. `reverse_number`의 진행은 다음과 같습니다.

| `n` | `n % 10` | `r` |
|---|---|---|
| 12345 | 5 | 5 |
| 1234 | 4 | 54 |
| 123 | 3 | 543 |
| 12 | 2 | 5432 |
| 1 | 1 | 54321 |

`digit_sum` 안에서 `n`을 0이 될 때까지 바꿨지만 `main`의 `n`은 12345 그대로입니다. 값에 의한 전달로 복사본만 바뀌었기 때문에, 두 번째 함수에도 12345가 그대로 넘어갑니다.

</details>

#### 18. 회문 판별

앞에서 읽어도 뒤에서 읽어도 같은 단어를 회문이라고 합니다. 공백 없는 단어 하나(99글자 이하)를 입력받아 회문인지 출력하세요.

**입력 예 1**

```text
level
```

**출력 예 1**

```text
level: 회문입니다
```

**입력 예 2**

```text
hello
```

**출력 예 2**

```text
hello: 회문이 아닙니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int len = 0;
    int i;
    int same = 1;

    scanf("%s", word);
    while (word[len] != '\0')
    {
        len++;
    }

    for (i = 0; i < len / 2; i++)
    {
        if (word[i] != word[len - 1 - i])
        {
            same = 0;
            break;
        }
    }

    if (same)
    {
        printf("%s: 회문입니다\n", word);
    }
    else
    {
        printf("%s: 회문이 아닙니다\n", word);
    }
    return 0;
}
```

`i`번 칸과 짝이 되는 칸은 뒤에서 `i`번째인 `len - 1 - i`번 칸입니다. `level`은 0번과 4번(`l`, `l`), 1번과 3번(`e`, `e`)이 같으므로 회문입니다. 가운데 2번 칸은 짝이 자기 자신이라 비교하지 않으므로 반복은 `len / 2`번이면 됩니다. `hello`는 0번 `h`와 4번 `o`에서 바로 다르다는 것이 밝혀집니다.

</details>

#### 19. 배열 회전

정수 5개와 회전 수 `k`를 입력받아, 배열의 값을 오른쪽으로 `k`칸씩 옮겨 출력하세요. 오른쪽 끝을 넘어간 값은 왼쪽 앞으로 돌아옵니다.

**입력 예**

```text
1 2 3 4 5
2
```

**출력 예**

```text
4 5 1 2 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[5];
    int b[5];
    int i, k;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }
    scanf("%d", &k);

    for (i = 0; i < 5; i++)
    {
        b[(i + k) % 5] = a[i];
    }

    for (i = 0; i < 5; i++)
    {
        printf("%d ", b[i]);
    }
    printf("\n");
    return 0;
}
```

`i`번 칸의 값은 `i + k`번 칸으로 가는데, 5 이상이 되면 `% 5`로 앞으로 돌아옵니다.

| `i` | `a[i]` | `(i + 2) % 5` |
|---|---|---|
| 0 | 1 | 2 |
| 1 | 2 | 3 |
| 2 | 3 | 4 |
| 3 | 4 | 0 |
| 4 | 5 | 1 |

`a` 안에서 바로 옮기면 아직 옮기지 않은 값을 덮어쓰게 되므로, 새 배열 `b`에 옮겨 담습니다.

</details>

#### 20. 등수 매기기

학생 수 `n`(1부터 30)과 점수 `n`개를 입력받아 학생마다 등수를 출력하세요. 등수는 "자기보다 점수가 높은 학생 수 + 1"입니다. 점수가 같으면 등수도 같습니다.

**입력 예**

```text
5
70 95 80 95 60
```

**출력 예**

```text
1번 70점 4등
2번 95점 1등
3번 80점 3등
4번 95점 1등
5번 60점 5등
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int s[30];
    int n, i, j, rank;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &s[i]);
    }

    for (i = 0; i < n; i++)
    {
        rank = 1;
        for (j = 0; j < n; j++)
        {
            if (s[j] > s[i])
            {
                rank++;
            }
        }
        printf("%d번 %d점 %d등\n", i + 1, s[i], rank);
    }
    return 0;
}
```

바깥 반복이 학생 한 명을 고르면, 안쪽 반복이 모든 학생과 비교해 더 높은 점수를 셉니다. 70점보다 높은 점수는 95, 80, 95 세 개라서 4등입니다. 95점보다 높은 점수는 없으므로 두 학생 모두 1등이고, 그다음 80점은 95점 두 개 때문에 3등입니다.

</details>

#### 21. 기회가 정해진 숫자 맞히기

비밀 수를 `const int SECRET = 73;`으로 정해 두고, 최대 5번 추측하는 게임을 만드세요. 틀리면 `업!` 또는 `다운!`과 남은 기회를 출력하고, 맞히면 몇 번 만에 맞혔는지 출력합니다. 5번 모두 틀리면 `실패! 정답: 73`을 출력합니다.

**입력 예**

```text
50
80
70
75
73
```

**출력 예**

```text
추측: 50
업! (남은 기회 4번)
추측: 80
다운! (남은 기회 3번)
추측: 70
업! (남은 기회 2번)
추측: 75
다운! (남은 기회 1번)
추측: 73
정답! 5번 만에 맞혔습니다.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    const int SECRET = 73;
    const int MAX_TRY = 5;
    int guess;
    int tries = 0;
    int solved = 0;

    while (tries < MAX_TRY && !solved)
    {
        printf("추측: ");
        scanf("%d", &guess);
        tries++;
        if (guess == SECRET)
        {
            solved = 1;
        }
        else if (guess < SECRET)
        {
            printf("업! (남은 기회 %d번)\n", MAX_TRY - tries);
        }
        else
        {
            printf("다운! (남은 기회 %d번)\n", MAX_TRY - tries);
        }
    }

    if (solved)
    {
        printf("정답! %d번 만에 맞혔습니다.\n", tries);
    }
    else
    {
        printf("실패! 정답: %d\n", SECRET);
    }
    return 0;
}
```

`tries`를 먼저 1 늘린 뒤 `MAX_TRY - tries`를 계산하므로, 첫 추측이 틀리면 남은 기회는 4번입니다. 반복이 끝난 이유가 "맞혀서"인지 "기회를 다 써서"인지는 `solved`로 가립니다.

</details>

#### 22. 자판기

넣은 돈을 입력받고, 메뉴를 한 번 출력한 뒤 0을 고를 때까지 음료를 고르게 하세요. 콜라 1200원, 사이다 1000원, 물 600원입니다. 잔액이 모자라면 사지 않습니다. 0을 고르면 남은 돈을 500원과 100원 동전으로 돌려줍니다. 넣는 돈은 100의 배수입니다. 잔액을 받아 가격을 빼고 새 잔액을 돌려주는 함수 `int buy(int balance, int price)`를 만들어 쓰세요.

**입력 예**

```text
5000
1
1
2
1
3
0
```

**출력 예**

```text
투입 금액: 5000
[1] 콜라 1200 [2] 사이다 1000 [3] 물 600 [0] 반환
선택: 1
콜라: 구매 완료, 잔액 3800원
선택: 1
콜라: 구매 완료, 잔액 2600원
선택: 2
사이다: 구매 완료, 잔액 1600원
선택: 1
콜라: 구매 완료, 잔액 400원
선택: 3
물: 잔액이 부족합니다 (잔액 400원)
선택: 0
반환: 500원 0개, 100원 4개
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int buy(int balance, int price)
{
    if (balance < price)
    {
        printf("잔액이 부족합니다 (잔액 %d원)\n", balance);
        return balance;
    }
    balance -= price;
    printf("구매 완료, 잔액 %d원\n", balance);
    return balance;
}

int main(void)
{
    int balance;
    int choice;

    printf("투입 금액: ");
    scanf("%d", &balance);
    printf("[1] 콜라 1200 [2] 사이다 1000 [3] 물 600 [0] 반환\n");

    do
    {
        printf("선택: ");
        scanf("%d", &choice);

        switch (choice)
        {
        case 1:
            printf("콜라: ");
            balance = buy(balance, 1200);
            break;
        case 2:
            printf("사이다: ");
            balance = buy(balance, 1000);
            break;
        case 3:
            printf("물: ");
            balance = buy(balance, 600);
            break;
        case 0:
            printf("반환: 500원 %d개, 100원 %d개\n", balance / 500, balance % 500 / 100);
            break;
        default:
            printf("없는 메뉴입니다.\n");
            break;
        }
    } while (choice != 0);

    return 0;
}
```

`buy` 안에서 `balance`를 바꿔도 `main`의 `balance`는 바뀌지 않으므로, 돌려받은 값을 `balance = buy(...)`로 다시 담습니다. 잔액이 모자랄 때는 받은 값을 그대로 돌려주므로 잔액이 그대로 남습니다. 0을 고르면 `case 0:`에서 돈을 돌려주고, `do-while`의 조건 `choice != 0`이 거짓이 되어 끝납니다.

</details>

### 어려움

#### 23. 턴제 전투

플레이어(HP 100)와 몬스터(HP 80)가 싸우는 전투를 만드세요. 규칙은 다음과 같습니다.

- 턴마다 `[턴 N] 플레이어 HP / 몬스터 HP` 줄과 선택 안내를 출력하고 행동을 입력받습니다.
- 1 공격: 몬스터 HP 15 감소. 2 강공격: 몬스터 HP 30 감소, 반동으로 플레이어 HP 10 감소. 3 회복: 회복약을 하나 써서 플레이어 HP 25 회복(최대 100). 회복약은 2개이고, 없으면 `회복약이 없습니다.`를 출력합니다. 그 밖의 번호는 `아무것도 하지 못했습니다.`를 출력합니다.
- 플레이어의 행동 뒤에 몬스터 HP가 0 이하면 `승리!`, 플레이어 HP가 0 이하면 `패배...`를 출력하고 끝냅니다.
- 끝나지 않았으면 몬스터가 플레이어 HP를 12 깎습니다. 이때 플레이어 HP가 0 이하면 `패배...`를 출력하고 끝냅니다.

HP와 회복약 개수는 전역 변수로 두고, 플레이어의 행동은 `void player_turn(int choice)`, 몬스터의 공격은 `void monster_turn(void)` 함수로 만드세요.

**입력 예**

```text
2
2
3
1
1
```

**출력 예**

```text
[턴 1] 플레이어 100 / 몬스터 80
1.공격 2.강공격 3.회복 선택: 2
강공격! 몬스터에게 30 피해, 반동 10
몬스터의 공격! 12 피해
[턴 2] 플레이어 78 / 몬스터 50
1.공격 2.강공격 3.회복 선택: 2
강공격! 몬스터에게 30 피해, 반동 10
몬스터의 공격! 12 피해
[턴 3] 플레이어 56 / 몬스터 20
1.공격 2.강공격 3.회복 선택: 3
회복! HP 81 (남은 회복약 1개)
몬스터의 공격! 12 피해
[턴 4] 플레이어 69 / 몬스터 20
1.공격 2.강공격 3.회복 선택: 1
공격! 몬스터에게 15 피해
몬스터의 공격! 12 피해
[턴 5] 플레이어 57 / 몬스터 5
1.공격 2.강공격 3.회복 선택: 1
공격! 몬스터에게 15 피해
승리!
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int player_hp = 100;
int monster_hp = 80;
int potions = 2;

void player_turn(int choice)
{
    switch (choice)
    {
    case 1:
        monster_hp -= 15;
        printf("공격! 몬스터에게 15 피해\n");
        break;
    case 2:
        monster_hp -= 30;
        player_hp -= 10;
        printf("강공격! 몬스터에게 30 피해, 반동 10\n");
        break;
    case 3:
        if (potions > 0)
        {
            potions--;
            player_hp += 25;
            if (player_hp > 100)
            {
                player_hp = 100;
            }
            printf("회복! HP %d (남은 회복약 %d개)\n", player_hp, potions);
        }
        else
        {
            printf("회복약이 없습니다.\n");
        }
        break;
    default:
        printf("아무것도 하지 못했습니다.\n");
        break;
    }
}

void monster_turn(void)
{
    player_hp -= 12;
    printf("몬스터의 공격! 12 피해\n");
}

int main(void)
{
    int turn = 1;
    int choice;

    while (1)
    {
        printf("[턴 %d] 플레이어 %d / 몬스터 %d\n", turn, player_hp, monster_hp);
        printf("1.공격 2.강공격 3.회복 선택: ");
        scanf("%d", &choice);
        player_turn(choice);

        if (monster_hp <= 0)
        {
            printf("승리!\n");
            break;
        }
        if (player_hp <= 0)
        {
            printf("패배...\n");
            break;
        }

        monster_turn();
        if (player_hp <= 0)
        {
            printf("패배...\n");
            break;
        }
        turn++;
    }
    return 0;
}
```

| 턴 | 행동 | 행동 후 (플레이어 / 몬스터) | 몬스터 공격 후 플레이어 |
|---|---|---|---|
| 1 | 강공격 | 90 / 50 | 78 |
| 2 | 강공격 | 68 / 20 | 56 |
| 3 | 회복 | 81 / 20 | 69 |
| 4 | 공격 | 69 / 5 | 57 |
| 5 | 공격 | 57 / -10 | 승리로 끝 |

`main`의 `break`들은 `switch` 안이 아니라 `while` 바로 안의 `if`에 있으므로 `while`을 빠져나갑니다. `switch`는 `player_turn` 함수 안으로 옮겨 두었기 때문에, 11-6에서 본 "`break`가 `switch`만 빠져나가는 문제"가 생기지 않습니다.

</details>

#### 24. 이웃끼리 바꾸어 정렬하기

정수의 개수 `n`(2부터 100)과 정수 `n`개를 입력받아 작은 값부터 정렬하세요. 방법은 다음과 같습니다.

- 0번과 1번, 1번과 2번, …처럼 이웃한 두 칸을 앞에서부터 차례로 비교해, 앞 칸이 더 크면 두 값을 바꿉니다. 이렇게 한 바퀴를 돌면 가장 큰 값이 맨 뒤로 갑니다.
- 맨 뒤 칸은 자리가 정해졌으므로, 다음 바퀴는 그 앞 칸까지만 비교합니다. 이것을 `n - 1`바퀴 반복합니다.

한 바퀴가 끝날 때마다 배열 전체를 출력하고, 마지막에 결과를 출력하세요.

**입력 예**

```text
5
5 1 4 2 8
```

**출력 예**

```text
1회차: 1 4 2 5 8
2회차: 1 2 4 5 8
3회차: 1 2 4 5 8
4회차: 1 2 4 5 8
결과: 1 2 4 5 8
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[100];
    int n, i, j, k, temp;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    for (i = 0; i < n - 1; i++)
    {
        for (j = 0; j < n - 1 - i; j++)
        {
            if (a[j] > a[j + 1])
            {
                temp = a[j];
                a[j] = a[j + 1];
                a[j + 1] = temp;
            }
        }

        printf("%d회차: ", i + 1);
        for (k = 0; k < n; k++)
        {
            printf("%d ", a[k]);
        }
        printf("\n");
    }

    printf("결과: ");
    for (k = 0; k < n; k++)
    {
        printf("%d ", a[k]);
    }
    printf("\n");
    return 0;
}
```

1회차에서 비교와 교환은 다음처럼 일어납니다.

| 비교한 칸 | 값 | 바꿈 | 비교 후 배열 |
|---|---|---|---|
| 0, 1 | 5, 1 | 예 | 1 5 4 2 8 |
| 1, 2 | 5, 4 | 예 | 1 4 5 2 8 |
| 2, 3 | 5, 2 | 예 | 1 4 2 5 8 |
| 3, 4 | 5, 8 | 아니요 | 1 4 2 5 8 |

2회차에서는 1번과 2번 칸의 4와 2가 바뀌어 정렬이 끝나고, 3회차와 4회차에는 바뀌는 칸이 없습니다. 안쪽 반복의 조건 `j < n - 1 - i`는 `a[j + 1]`이 배열 밖으로 나가지 않게 하고, 이미 자리가 정해진 뒤쪽 `i`칸을 다시 비교하지 않게 합니다. 두 값을 바꿀 때는 Chapter 09의 뒤집기처럼 임시 변수 `temp`를 씁니다.

</details>

#### 25. 달력 출력

연도, 월, 그 달 1일의 요일 번호(0은 일요일, 1은 월요일, …, 6은 토요일)를 입력받아 그 달의 달력을 출력하세요. 윤년이면 1을 돌려주는 `int is_leap(int year)`와 그 달의 날짜 수를 돌려주는 `int days_in_month(int year, int month)`를 만들어 쓰세요. 윤년은 4로 나누어떨어지면서 100으로 나누어떨어지지 않는 해, 또는 400으로 나누어떨어지는 해입니다. 날짜는 네 칸에 오른쪽 정렬하고, 토요일 다음에는 줄을 바꿉니다.

**입력 예**

```text
2024 2 4
```

**출력 예**

```text
2024년 2월
  일  월  화  수  목  금  토
                   1   2   3
   4   5   6   7   8   9  10
  11  12  13  14  15  16  17
  18  19  20  21  22  23  24
  25  26  27  28  29
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int is_leap(int year)
{
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}

int days_in_month(int year, int month)
{
    switch (month)
    {
    case 2:
        if (is_leap(year))
        {
            return 29;
        }
        return 28;
    case 4:
    case 6:
    case 9:
    case 11:
        return 30;
    default:
        return 31;
    }
}

int main(void)
{
    int year, month, start;
    int days, day, i;

    scanf("%d %d %d", &year, &month, &start);
    days = days_in_month(year, month);

    printf("%d년 %d월\n", year, month);
    printf("  일  월  화  수  목  금  토\n");
    for (i = 0; i < start; i++)
    {
        printf("    ");
    }
    for (day = 1; day <= days; day++)
    {
        printf("%4d", day);
        if ((start + day) % 7 == 0)
        {
            printf("\n");
        }
    }
    if ((start + days) % 7 != 0)
    {
        printf("\n");
    }
    return 0;
}
```

2024는 4로 나누어떨어지고 100으로는 나누어떨어지지 않으므로 윤년이고, 2월은 29일입니다. 1일이 목요일(4)이므로 앞에 빈칸 네 칸 분량(공백 16개)을 먼저 출력합니다. 날짜 `day`가 놓이는 요일 칸은 `(start + day - 1) % 7`이므로, `(start + day) % 7 == 0`이면 방금 출력한 날짜가 토요일 칸입니다. 3일은 4 + 3 = 7, 10일은 14라서 그 뒤에서 줄이 바뀝니다. 마지막 날 29일은 4 + 29 = 33이고 7로 나누어떨어지지 않으므로, 반복이 끝난 뒤 줄을 한 번 바꿔 마무리합니다. 한글 요일 이름 한 글자는 콘솔 창에서 두 칸을 차지하므로 `"  일"`이 날짜 한 칸 `%4d`와 같은 네 칸 너비가 됩니다.

</details>

---

[<< 이전 문서](./10-functions.md) / [다음 문서 >>](./12-pointer-basics.md)

[상위 문서로 돌아가기](./README.md)

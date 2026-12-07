# Chapter 07 배열

## 학습 목표

- 1차원 배열을 만들고 인덱스로 요소를 읽고 쓸 수 있다.
- `Length`와 `for`, `foreach`로 배열을 순회할 수 있다.
- 범위를 벗어난 인덱스가 어떤 오류를 내는지 설명할 수 있다.
- 합계, 최댓값, 찾기, 뒤집기를 배열로 구현할 수 있다.
- 문자열을 문자의 나열로 다루고 `Split`, `Substring`, `IndexOf`를 쓸 수 있다.
- 2차원 배열을 만들고 중첩 반복문으로 순회할 수 있다.

## 본문

### 07-1 배열이 필요한 이유

시험 점수 다섯 개를 모아 합계와 평균을 구한다고 해 봅니다. 지금까지 배운 방법으로는 점수마다 변수를 하나씩 만들어야 합니다.

```csharp
int score1 = 80;
int score2 = 95;
int score3 = 70;
int score4 = 100;
int score5 = 65;

int sum = score1 + score2 + score3 + score4 + score5;
double average = (double)sum / 5;
```

점수가 5개일 때는 버틸 만합니다. 그런데 점수가 30개라면 변수 30개를 선언하고, 덧셈 식에 30개를 모두 적어야 합니다. 점수를 하나 더하면 선언, 덧셈 식, 나누는 수 `5`까지 세 군데를 고쳐야 합니다.

반복문으로 줄이고 싶어도 방법이 없습니다. `score1`, `score2`는 이름이 비슷할 뿐 서로 아무 관계가 없는 변수라서, "`i`번째 점수"라는 식을 쓸 수 없습니다.

```text
score1   score2   score3   score4   score5
┌────┐   ┌────┐   ┌────┐   ┌────┐   ┌────┐
│ 80 │   │ 95 │   │ 70 │   │100 │   │ 65 │      이름만 비슷한 변수 다섯 개
└────┘   └────┘   └────┘   └────┘   └────┘
```

**배열**은 같은 타입의 값을 담는 칸을 번호 순서대로 이어 붙이고, 그 전체에 이름 하나를 붙인 것입니다. 배열 안의 칸 하나하나를 **요소**라고 하고, 각 칸의 번호를 **인덱스**라고 합니다. 인덱스는 0부터 셉니다. 칸의 개수는 배열의 **길이**입니다.

```text
scores
인덱스    0      1      2      3      4
       ┌──────┬──────┬──────┬──────┬──────┐
       │  80  │  95  │  70  │ 100  │  65  │      이름 하나, 칸 다섯 개
       └──────┴──────┴──────┴──────┴──────┘
```

칸에 번호가 붙어 있으므로 "`i`번 칸"이라고 말할 수 있고, 반복문의 `i`를 0부터 4까지 바꾸면 모든 칸을 차례로 다룰 수 있습니다. 같은 계산을 배열로 쓰면 다음과 같습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 80, 95, 70, 100, 65 };

        int sum = 0;
        for (int i = 0; i < scores.Length; i++)
        {
            sum += scores[i];
        }
        Console.WriteLine($"합계: {sum}");
        Console.WriteLine($"평균: {(double)sum / scores.Length}");
    }
}
```

**실행 결과**

```text
합계: 410
평균: 82
```

- 점수 다섯 개가 변수 하나 `scores`에 들어 있습니다.
- `scores[i]`는 `scores`의 `i`번 칸입니다. `for`가 `i`를 0, 1, 2, 3, 4로 바꾸면서 다섯 칸을 모두 더합니다.
- 점수가 30개로 늘어도 `{ }` 안에 값만 더 적으면 됩니다. 나머지 코드는 그대로입니다.

| 용어 | 뜻 |
|---|---|
| 배열 | 같은 타입의 칸을 번호 순서로 이어 붙이고 이름 하나를 붙인 것 |
| 요소 | 배열 안의 칸 하나, 또는 그 칸에 든 값 |
| 인덱스 | 요소의 번호. 0부터 시작 |
| 길이 | 요소의 개수 |

### 07-2 배열 만들기 `new int[5]`

배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다.

```csharp
int[] scores = new int[5];
```

```text
int[]    scores   =   new   int[5]   ;
  │        │      │    │      │
  │        │      │    │      └─ int 칸 5개짜리
  │        │      │    └──────── 새로 만든다
  │        │      └───────────── 오른쪽에서 만든 배열을 왼쪽 변수에 넣는다
  │        └──────────────────── 변수 이름
  └───────────────────────────── 타입: int 배열
```

- `int[]`는 "`int` 값을 담는 배열"이라는 타입입니다. 타입 이름 뒤에 `[]`를 붙이면 그 타입의 배열이 됩니다. `double[]`은 `double` 배열, `string[]`은 `string` 배열입니다.
- `new`는 "새로 만든다"는 뜻의 예약어입니다. `new int[5]`가 실행되는 순간 `int` 칸 5개가 실제로 생깁니다.
- `[5]`가 길이입니다. 한 번 만든 배열의 길이는 바뀌지 않습니다.

배열의 칸 하나는 `배열이름[인덱스]`로 꺼냅니다. `scores[0]`은 0번 칸, `scores[4]`는 4번 칸입니다. 인덱스의 규칙은 07-4에서 자세히 다룹니다.

**기본값**

`new int[5]`로 만든 칸에는 아직 아무 값도 넣지 않았습니다. 그래도 C#은 배열을 만들 때 모든 칸을 그 타입의 **기본값**으로 채워 둡니다. 네 가지 타입의 배열을 만들고 값을 넣지 않은 채 출력해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = new int[5];
        double[] rates = new double[3];
        bool[] cleared = new bool[3];
        string[] names = new string[3];

        Console.WriteLine(scores[0]);
        Console.WriteLine(scores[4]);
        Console.WriteLine(rates[0]);
        Console.WriteLine(cleared[0]);
        Console.WriteLine($"[{names[0]}]");
    }
}
```

**실행 결과**

```text
0
0
0
False
[]
```

| 배열 타입 | 기본값 | 출력 |
|---|---|---|
| `int[]`, `long[]` | 0 | `0` |
| `double[]`, `float[]` | 0.0 | `0` |
| `bool[]` | `false` | `False` |
| `string[]` | 아직 문자열이 없음 | 아무것도 출력되지 않음 |

- `double`의 0.0은 `0`으로 출력됩니다.
- `string` 배열의 칸에는 빈 문자열 `""`조차 들어 있지 않습니다. 아직 아무 문자열도 없는 상태이며 Chapter 09에서 `null`이라고 부릅니다. 대괄호 사이에 아무것도 출력되지 않은 것으로 확인할 수 있습니다.

Chapter 02에서 초기화하지 않은 지역 변수 `int gold;`를 출력하면 CS0165 오류가 났습니다. 배열의 칸은 다릅니다. `new`로 만든 순간 기본값이 들어가므로 바로 읽어도 됩니다.

칸에 값을 넣을 때는 변수에 대입하듯 `scores[0] = 80;`처럼 `배열이름[인덱스] = 값;`으로 씁니다.

`[ ]` 안의 길이는 숫자 리터럴이 아니어도 됩니다. `int count = 4;`를 먼저 적고 `new int[count]`라고 쓰면 실행할 때 그 값만큼 칸이 생깁니다. 입력받은 개수만큼 배열을 만드는 07-10에서 이 방법을 씁니다.

### 07-3 초기화 목록 `{ ... }`

넣을 값을 미리 알고 있다면 배열을 만들면서 값을 한꺼번에 넣을 수 있습니다. 중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.

```csharp
int[] scores = { 60, 85, 70, 90 };
```

- 길이를 따로 적지 않습니다. 나열한 값이 4개이므로 길이 4인 배열이 생깁니다.
- 값은 적은 순서대로 0번 칸부터 들어갑니다.

```text
scores
┌────┬────┬────┬────┐
│ 60 │ 85 │ 70 │ 90 │
└────┴────┴────┴────┘
  0    1    2    3
```

`string`과 `double` 배열도 같은 방법으로 만듭니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 60, 85, 70, 90 };
        string[] names = { "슬라임", "고블린", "오크" };
        double[] rates = { 0.5, 1.0, 1.5 };

        Console.WriteLine(scores[0]);
        Console.WriteLine(scores[3]);
        Console.WriteLine(names[1]);
        Console.WriteLine(rates[2]);
    }
}
```

**실행 결과**

```text
60
90
고블린
1.5
```

- `scores[0]`은 첫 값 60, `scores[3]`은 네 번째 값 90입니다.
- `names[1]`은 두 번째 문자열 `고블린`입니다.

**같은 배열을 만드는 세 가지 모양**

초기화 목록 앞에 `new int[]`나 `new int[4]`를 붙여도 같은 배열이 만들어집니다.

| 모양 | 뜻 |
|---|---|
| `int[] a = { 1, 2, 3 };` | 가장 짧은 모양. 이 과정은 주로 이 모양을 씁니다 |
| `int[] a = new int[] { 1, 2, 3 };` | 길이는 값의 개수로 정해짐 |
| `int[] a = new int[3] { 1, 2, 3 };` | 길이를 적었으면 값의 개수가 길이와 같아야 함 |

`new int[3] { 60, 85 }`처럼 길이를 적은 모양에서 값의 개수가 길이와 다르면 빌드 오류 CS0847 `길이가 '3'인 배열 이니셜라이저가 필요합니다`가 납니다. **이니셜라이저**는 초기화 목록을 가리키는 말입니다. 값의 타입도 배열의 타입과 맞아야 합니다. `int[]`의 초기화 목록에 `2.5`를 섞으면 `double`을 `int`로 암시적으로 바꿀 수 없어 빌드 오류 CS0266이 나므로, 실수를 담으려면 `double[]`로 만듭니다.

`{ ... }`만 쓰는 짧은 모양은 변수를 선언하는 줄에서만 쓸 수 있습니다. 이미 있는 배열 변수에 새 배열을 대입할 때는 `scores = new int[] { 90, 100 };`처럼 `new int[]`를 붙입니다. 이때 배열의 길이가 바뀌는 것이 아니라, 변수에 칸이 2개인 새 배열이 들어갑니다.

### 07-4 인덱스와 `Length`

**인덱스**는 0부터 시작합니다. 첫 요소가 0번, 두 번째 요소가 1번입니다. 인덱스는 "첫 칸에서 몇 칸 떨어져 있는가"로 생각하면 0부터 시작하는 이유가 자연스럽습니다. 첫 칸은 첫 칸에서 0칸 떨어져 있습니다.

배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다. 길이가 4이면 인덱스는 0, 1, 2, 3이므로 마지막 인덱스는 언제나 `Length - 1`입니다.

```text
scores.Length == 4

인덱스    0     1     2     3
       ┌────┬────┬────┬────┐
       │ 60 │ 85 │ 70 │ 90 │
       └────┴────┴────┴────┘
         ▲                ▲
     scores[0]      scores[scores.Length - 1]
      첫 요소           마지막 요소
```

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 60, 85, 70, 90 };

        Console.WriteLine($"길이: {scores.Length}");
        Console.WriteLine($"첫 요소: {scores[0]}");
        Console.WriteLine($"마지막 요소: {scores[scores.Length - 1]}");

        scores[0] = 65;
        scores[1] += 10;
        scores[3]++;
        Console.WriteLine($"바꾼 뒤: {scores[0]} {scores[1]} {scores[2]} {scores[3]}");
    }
}
```

**실행 결과**

```text
길이: 4
첫 요소: 60
마지막 요소: 90
바꾼 뒤: 65 95 70 91
```

- `scores.Length`는 4이고, `scores[scores.Length - 1]`은 `scores[3]`, 곧 마지막 값 90입니다.
- 마지막 요소를 `scores[3]`이라고 숫자로 적어도 되지만, 값을 하나 더 넣으면 마지막 인덱스가 4로 바뀝니다. `Length - 1`로 쓰면 배열의 길이가 바뀌어도 고칠 필요가 없습니다.
- 인덱스를 붙인 요소 하나는 `int` 변수 하나와 똑같이 쓸 수 있습니다. `=`로 대입하고 `+=`, `++`로 값을 바꿀 수 있습니다.

| 줄 | `scores[0]` | `scores[1]` | `scores[2]` | `scores[3]` |
|---|---|---|---|---|
| 처음 | 60 | 85 | 70 | 90 |
| `scores[0] = 65;` | 65 | 85 | 70 | 90 |
| `scores[1] += 10;` | 65 | 95 | 70 | 90 |
| `scores[3]++;` | 65 | 95 | 70 | 91 |

`[ ]` 안에는 정수가 되는 식이면 무엇이든 쓸 수 있습니다. `int i = 1;`일 때 `scores[i]`는 `scores[1]`, `scores[i + 1]`은 `scores[2]`입니다. 반복문의 `i`로 모든 칸을 차례로 다룰 수 있는 것이 이 덕분입니다.

`Length`는 `new int[5]`처럼 값을 넣지 않은 배열에서도 칸의 개수 5를 알려 줍니다. `Length`는 읽기만 할 수 있어서 `scores.Length = 10;`처럼 대입하면 빌드 오류 CS0200이 납니다. 배열의 길이는 만들 때 정해지고 그 뒤로 바뀌지 않으므로, 칸이 더 필요하면 더 긴 배열을 새로 만들어야 합니다. 크기가 늘어나는 `List<T>`는 Chapter 16에서 다룹니다.

### 07-5 범위를 벗어난 인덱스

길이가 4인 배열의 인덱스는 0\~3입니다. 반복문으로 배열을 돌 때 조건을 `i <= scores.Length`로 쓰는 실수가 가장 흔한데, 이렇게 쓰면 존재하지 않는 4번 칸까지 읽게 됩니다. 실행해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 60, 85, 70, 90 };

        Console.WriteLine("출력 시작");
        for (int i = 0; i <= scores.Length; i++)
        {
            Console.WriteLine(scores[i]);
        }
        Console.WriteLine("출력 끝");
    }
}
```

**실행 결과**

```text
출력 시작
60
85
70
90
Unhandled exception. System.IndexOutOfRangeException: Index was outside the bounds of the array.
   at Program.Main() in ...\Program.cs:line 12
```

- 빌드는 성공했습니다. 컴파일러는 인덱스가 범위 안인지 검사하지 않습니다.
- 네 값은 잘 출력되고, `i`가 4가 된 다섯 번째 회차에 `scores[4]`에서 프로그램이 멈췄습니다. `출력 끝`은 출력되지 않았습니다.
- `IndexOutOfRangeException`은 "인덱스가 범위를 벗어났다"는 뜻입니다. `Index was outside the bounds of the array.`는 "인덱스가 배열의 경계 밖에 있다"는 설명입니다.
- 마지막 줄은 문제가 생긴 곳입니다. `line 12`가 소스 코드의 12번 줄 `Console.WriteLine(scores[i]);`입니다. `in` 뒤의 경로는 프로젝트 폴더에 따라 다릅니다.

| `i` | `i <= 4` | 실행 |
|---|---|---|
| 0 | True | `scores[0]` 출력 → 60 |
| 1 | True | `scores[1]` 출력 → 85 |
| 2 | True | `scores[2]` 출력 → 70 |
| 3 | True | `scores[3]` 출력 → 90 |
| 4 | True | `scores[4]` → 예외 |

`i`가 4일 때도 조건 `4 <= 4`가 참이라서 없는 칸을 읽었습니다. 조건을 `i < scores.Length`로 고치면 `i`는 3에서 멈춥니다. 배열을 도는 `for`의 조건은 `i < 배열.Length`로 씁니다.

이렇게 실행 중에 생긴 문제 때문에 프로그램이 계속할 수 없는 상황을 **예외**라고 합니다. Chapter 03에서 숫자가 아닌 글자를 `int.Parse`에 넣었을 때 본 `FormatException`도 예외입니다. `scores[-1]`처럼 음수 인덱스를 써도 같은 예외가 납니다. 예외를 잡는 방법은 Chapter 14에서 다룹니다. 지금은 인덱스가 언제나 0 이상, `Length - 1` 이하가 되도록 코드를 씁니다.

### 07-6 `for`로 순회하기

배열의 모든 요소를 처음부터 끝까지 하나씩 방문하는 것을 **순회**라고 합니다. `for`의 반복 변수 `i`를 0부터 `Length - 1`까지 바꾸면서 인덱스로 쓰면 됩니다. 모든 몬스터의 체력을 10씩 올린 다음 `인덱스: 값` 모양으로 출력해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] hps = { 30, 50, 80, 45 };

        for (int i = 0; i < hps.Length; i++)
        {
            hps[i] += 10;
        }

        for (int i = 0; i < hps.Length; i++)
        {
            Console.WriteLine($"{i}: {hps[i]}");
        }
    }
}
```

**실행 결과**

```text
0: 40
1: 60
2: 90
3: 55
```

| 회차 | `i` | `i < 4` | 출력 |
|---|---|---|---|
| 1 | 0 | True | `0: 40` |
| 2 | 1 | True | `1: 60` |
| 3 | 2 | True | `2: 90` |
| 4 | 3 | True | `3: 55` |
| 끝 | 4 | False | 반복 종료 |

- 첫 번째 `for`는 `hps[i] += 10;`으로 칸마다 값을 바꾸고, 두 번째 `for`는 출력만 합니다. 하는 일이 다르면 반복문을 나눠 쓰는 편이 읽기 쉽습니다.
- 두 `for`에 모두 `int i`가 있지만 오류가 아닙니다. `for`의 괄호 안에서 만든 변수는 그 `for`가 끝나면 사라지기 때문입니다.
- `i`가 인덱스이므로 `{i}`로 번호를, `hps[i]`로 값을 함께 출력할 수 있습니다. 사람에게 보여 줄 번호를 1부터 매기려면 `{i + 1}`로 출력합니다.

뒤에서부터 순회하려면 Chapter 06의 카운트다운처럼 `for (int i = hps.Length - 1; i >= 0; i--)`로 씁니다. `i`는 3, 2, 1, 0 순서로 바뀝니다. 조건을 `i > 0`으로 쓰면 0번 칸을 빠뜨립니다.

조건에 숫자 `4` 대신 `hps.Length`를 쓰면 배열에 값을 늘리거나 줄여도 반복문을 고칠 필요가 없습니다.

### 07-7 `foreach`

값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다. `foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다.

```text
foreach (string name in names)
           │      │       │
           │      │       └─ 꺼낼 배열
           │      └───────── 꺼낸 요소를 담을 변수 이름
           └──────────────── 그 변수의 타입: 배열 요소의 타입과 같게
```

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] names = { "슬라임", "고블린", "오크", "박쥐" };

        foreach (string name in names)
        {
            Console.WriteLine($"{name}이(가) 나타났다!");
        }
    }
}
```

**실행 결과**

```text
슬라임이(가) 나타났다!
고블린이(가) 나타났다!
오크이(가) 나타났다!
박쥐이(가) 나타났다!
```

- 첫 회차에 `name`은 `names[0]`의 값 `슬라임`, 다음 회차에 `고블린`이 됩니다.
- 인덱스 변수, 조건, `i++`가 없습니다. 범위를 벗어날 걱정도 없습니다.
- `in`은 "~ 안의"라는 뜻으로 읽습니다. "`names` 안의 각 `name`에 대해"라고 읽으면 됩니다.

**`foreach`의 변수에는 대입할 수 없다**

`foreach`의 변수는 배열의 칸이 아니라, 칸에서 꺼낸 값을 담은 읽기 전용 변수입니다. 여기에 대입하면 빌드 오류가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] hps = { 30, 50, 80 };

        foreach (int hp in hps)
        {
            hp = hp + 10;
        }
        Console.WriteLine(hps[0]);
    }
}
```

**빌드 오류**

```text
Program.cs(11,13): error CS1656: 'foreach 반복 변수'인 'hp'에는 할당할 수 없습니다.
```

요소의 값을 바꾸려면 인덱스가 필요하므로 07-6처럼 `for`와 `hps[i] += 10;`으로 씁니다.

`foreach`는 몇 번째 요소인지도 알려 주지 않습니다. 번호가 필요하면 `for`를 쓰거나, 바깥에 변수를 두고 회차마다 1씩 늘려 직접 셉니다.

| | `for` | `foreach` |
|---|---|---|
| 인덱스 | `i`로 알 수 있음 | 알 수 없음 |
| 요소 값 바꾸기 | `arr[i] = 값;` 가능 | 불가능 (CS1656) |
| 순서 | 거꾸로, 건너뛰기 가능 | 처음부터 끝까지 한 방향 |
| 범위 실수 | `<=` 실수로 예외가 날 수 있음 | 날 수 없음 |
| 알맞은 곳 | 값 바꾸기, 인덱스가 필요한 일 | 읽기만 하는 일: 출력, 합계, 세기 |

### 07-8 합계·평균·최댓값

배열을 순회하면서 값을 모으는 일은 Chapter 06의 누적 패턴과 같습니다. 반복 전에 결과 변수를 준비하고, 회차마다 요소 하나로 결과를 갱신합니다. 몬스터 다섯 마리의 이름과 체력을 두 배열에 나눠 담고 시작합니다.

```text
인덱스      0        1        2        3        4
names   "슬라임"  "고블린"  "오크"   "박쥐"   "드래곤"
hps        30       80       45      120       60
```

같은 인덱스의 요소끼리 짝이 됩니다. `names[3]`이 `박쥐`이므로 박쥐의 체력은 `hps[3]`인 120입니다. 이렇게 같은 인덱스로 짝을 맞춘 배열을 함께 쓰면 이름과 값을 같이 다룰 수 있습니다.

합계와 평균, 그리고 체력이 가장 높은 몬스터를 차례로 구합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] names = { "슬라임", "고블린", "오크", "박쥐", "드래곤" };
        int[] hps = { 30, 80, 45, 120, 60 };

        int sum = 0;
        for (int i = 0; i < hps.Length; i++)
        {
            sum += hps[i];
        }
        double average = (double)sum / hps.Length;

        int maxIndex = 0;
        for (int i = 1; i < hps.Length; i++)
        {
            if (hps[i] > hps[maxIndex])
            {
                maxIndex = i;
            }
        }

        Console.WriteLine($"체력 합계: {sum}");
        Console.WriteLine($"체력 평균: {average:F1}");
        Console.WriteLine($"체력 최고: {names[maxIndex]} {hps[maxIndex]}, 인덱스 {maxIndex}");
    }
}
```

**실행 결과**

```text
체력 합계: 335
체력 평균: 67.0
체력 최고: 박쥐 120, 인덱스 3
```

- 합계는 Chapter 06의 누적 패턴입니다. `sum`을 반복 전에 0으로 초기화하고 회차마다 요소 하나를 더합니다.
- 평균은 `(double)sum / hps.Length`입니다. `sum / hps.Length`로 쓰면 정수 나눗셈이 되어 67이 나옵니다.
- 최댓값은 값 대신 인덱스 `maxIndex`를 기억합니다. 인덱스를 알면 `hps[maxIndex]`로 값을, `names[maxIndex]`로 이름을 꺼낼 수 있습니다.
- `maxIndex`는 첫 요소의 인덱스 0에서 시작하므로 비교는 `i = 1`부터 합니다.

| `i` | `hps[i]` | `hps[maxIndex]` | `hps[i] > hps[maxIndex]` | `maxIndex` |
|---|---|---|---|---|
| 시작 | | | | 0 |
| 1 | 80 | 30 | True | 1 |
| 2 | 45 | 80 | False | 1 |
| 3 | 120 | 80 | True | 3 |
| 4 | 60 | 120 | False | 3 |

최솟값은 비교를 `hps[i] < hps[minIndex]`처럼 반대로 쓰면 됩니다. 값으로 최댓값을 구할 때도 `int max = hps[0];`처럼 첫 요소에서 시작합니다. `max`를 0에서 시작하면 `{ -5, -3, -8 }`처럼 모든 값이 음수인 배열에서 배열에 없는 0이 최댓값으로 나옵니다.

### 07-9 찾기와 세기

배열에서 원하는 값이 몇 번 칸에 있는지 찾으려면 앞에서부터 하나씩 비교합니다. 이런 방법을 **선형 검색**이라고 합니다. 찾으면 그 인덱스를, 끝까지 없으면 -1을 결과로 씁니다. -1은 어떤 배열에서도 올바른 인덱스가 아니므로 "없음"을 나타내기 좋습니다.

조건에 맞는 요소가 몇 개인지 세려면 0에서 시작하는 변수를 두고 조건이 참일 때마다 1씩 늘립니다. 두 가지를 한 프로그램에서 해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 55, 80, 60, 45, 90, 72 };
        int target = 45;
        int foundIndex = -1;

        for (int i = 0; i < scores.Length; i++)
        {
            if (scores[i] == target)
            {
                foundIndex = i;
                break;
            }
        }

        if (foundIndex == -1)
        {
            Console.WriteLine($"{target}점: 없음");
        }
        else
        {
            Console.WriteLine($"{target}점: {foundIndex}번 칸");
        }

        int passCount = 0;
        foreach (int score in scores)
        {
            if (score >= 60)
            {
                passCount++;
            }
        }
        Console.WriteLine($"60점 이상: {passCount}명");
    }
}
```

**실행 결과**

```text
45점: 3번 칸
60점 이상: 4명
```

| `i` | `scores[i]` | `scores[i] == 45` | `foundIndex` |
|---|---|---|---|
| 시작 | | | -1 |
| 0 | 55 | False | -1 |
| 1 | 80 | False | -1 |
| 2 | 60 | False | -1 |
| 3 | 45 | True | 3, `break` |

- `foundIndex`는 "아직 못 찾음"을 뜻하는 -1에서 시작합니다. 찾는 순간 인덱스를 기록하고 `break`로 반복을 끝냅니다. 이미 찾았으니 나머지 칸은 볼 필요가 없습니다.
- 반복이 끝난 뒤 `foundIndex`가 여전히 -1이면 끝까지 못 찾은 것입니다. `target`을 100으로 바꾸면 `100점: 없음`이 출력됩니다.
- 세기는 끝까지 다 봐야 하므로 `break`를 쓰지 않습니다. 80, 60, 90, 72 네 개가 60 이상입니다. 60은 `>=`이므로 포함됩니다.

위치는 필요 없고 있는지만 알면 될 때는 `bool hasKey = false;`처럼 `false`에서 시작하는 변수를 두고, 찾는 순간 `true`로 바꾼 뒤 `break`합니다. 이렇게 어떤 일이 일어났는지 기록해 두는 `bool` 변수를 **플래그**라고 부릅니다.

### 07-10 입력으로 배열 채우기

지금까지는 값을 코드에 적어 두었습니다. 입력으로 개수를 받고 그만큼 배열을 만들면, 실행할 때마다 다른 개수의 값을 다룰 수 있습니다. 07-2에서 본 것처럼 `new int[n]`의 `n`은 변수여도 됩니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("학생 수: ");
        int n = int.Parse(Console.ReadLine());
        int[] scores = new int[n];

        for (int i = 0; i < n; i++)
        {
            Console.Write($"{i + 1}번 점수: ");
            scores[i] = int.Parse(Console.ReadLine());
        }

        int sum = 0;
        foreach (int score in scores)
        {
            sum += score;
        }
        Console.WriteLine($"합계: {sum}, 평균: {(double)sum / n:F2}");
    }
}
```

**실행 결과** (입력: 3, 80, 95, 72)

```text
학생 수: 3
1번 점수: 80
2번 점수: 95
3번 점수: 72
합계: 247, 평균: 82.33
```

- 처음 입력한 3으로 `new int[3]`을 만들었습니다.
- `for`가 회차마다 한 번씩 `ReadLine`을 불러 `scores[0]`, `scores[1]`, `scores[2]`를 채웁니다.
- 안내 문구에는 `i + 1`을 써서 사람에게 익숙한 1번부터 보여 줍니다.
- 다 채운 뒤에는 코드에 적어 둔 배열과 똑같이 다룹니다.

`int.Parse(Console.ReadLine())` 줄에 나오는 초록 물결선 CS8604는 Chapter 03에서 본 입력 알림이므로 그대로 둡니다. 입력을 모두 배열에 저장해 두었기 때문에, 다 받은 뒤에 거꾸로 출력하는 것처럼 원하는 순서로 다시 꺼낼 수도 있습니다.

### 07-11 배열 다루는 도구

**직접 뒤집기**

배열의 순서를 뒤집으려면 양 끝의 두 요소를 맞바꾸고, 한 칸씩 안쪽으로 들어오면서 반복합니다. 인덱스 두 개 `left`와 `right`를 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 10, 20, 30, 40, 50 };
        int left = 0;
        int right = scores.Length - 1;

        while (left < right)
        {
            int temp = scores[left];
            scores[left] = scores[right];
            scores[right] = temp;
            left++;
            right--;
        }

        foreach (int score in scores)
        {
            Console.Write($"{score} ");
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
50 40 30 20 10 
```

```text
처음      [10, 20, 30, 40, 50]   left=0, right=4
1회차 뒤  [50, 20, 30, 40, 10]   0번과 4번을 바꿈 → left=1, right=3
2회차 뒤  [50, 40, 30, 20, 10]   1번과 3번을 바꿈 → left=2, right=2
left < right가 거짓 → 끝. 가운데 30은 제자리
```

- 두 값을 맞바꿀 때는 임시 변수 `temp`가 필요합니다. `scores[left] = scores[right];`를 먼저 하면 원래 `scores[left]` 값이 사라지기 때문입니다.
- 반복은 길이의 절반만큼만 일어납니다. 끝까지 바꾸면 두 번 뒤집어 원래대로 돌아옵니다.

**`Array`의 도구들**

배열을 뒤집고, 정렬하고, 찾는 일은 자주 필요해서 C#이 미리 만들어 두었습니다. `Math.Max`처럼 `Array.` 뒤에 이름을 적어 부릅니다.

| 도구 | 하는 일 |
|---|---|
| `Array.Reverse(배열)` | 배열의 순서를 뒤집음 |
| `Array.Sort(배열)` | 작은 값부터 큰 값 순서로 정렬함 |
| `Array.IndexOf(배열, 값)` | 값이 처음 나오는 인덱스. 없으면 -1 |

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 72, 95, 60, 88, 45 };
        string[] names = { "슬라임", "고블린", "오크", "고블린" };

        Array.Sort(scores);
        foreach (int score in scores)
        {
            Console.Write($"{score} ");
        }
        Console.WriteLine();

        Array.Reverse(scores);
        foreach (int score in scores)
        {
            Console.Write($"{score} ");
        }
        Console.WriteLine();

        Console.WriteLine($"고블린: {Array.IndexOf(names, "고블린")}");
        Console.WriteLine($"드래곤: {Array.IndexOf(names, "드래곤")}");
    }
}
```

**실행 결과**

```text
45 60 72 88 95
95 88 72 60 45
고블린: 1
드래곤: -1
```

- **정렬**은 값을 크기 순서대로 늘어놓는 것입니다. `Array.Sort`는 작은 값이 앞으로 오는 **오름차순**으로 정렬합니다. 문자열 배열은 사전 순서로, 한글은 가나다 순서로 정렬됩니다.
- 정렬한 뒤 `Array.Reverse`로 뒤집으면 큰 값부터 늘어놓는 **내림차순**이 됩니다.
- 두 도구 모두 새 배열을 돌려주지 않고 `scores` 자체를 바꿉니다.
- `고블린`은 1번과 3번 칸에 있지만 `Array.IndexOf`는 앞에서부터 찾으므로 처음 나오는 1을 돌려줍니다. 없는 값은 07-9에서 정한 약속처럼 -1입니다.

정렬은 배열 안의 값 자체를 옮깁니다. 07-8처럼 이름 배열과 점수 배열을 인덱스로 짝지어 둔 상태에서 점수 배열만 정렬하면 짝이 어긋납니다. 이름과 점수를 한 객체로 묶는 방법은 Chapter 09에서, 객체 배열을 기준을 정해 정렬하는 방법은 Chapter 17에서 다룹니다.

### 07-12 배열 변수 대입

Chapter 02에서 `int y = x;`처럼 변수를 다른 변수에 대입하면 값이 복사되었습니다. 복사한 쪽을 바꿔도 원래 변수는 그대로입니다. 배열 변수로 같은 일을 하면 결과가 다릅니다. 아래에서 `b`는 `a`를 대입한 변수이고, `c`는 반복문으로 칸을 하나씩 옮겨 만든 복사본입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] a = { 10, 20, 30 };
        int[] b = a;
        int[] c = new int[a.Length];

        for (int i = 0; i < a.Length; i++)
        {
            c[i] = a[i];
        }

        b[0] = 99;
        c[1] = 77;

        Console.WriteLine($"a: {a[0]} {a[1]} {a[2]}");
        Console.WriteLine($"b: {b[0]} {b[1]} {b[2]}");
        Console.WriteLine($"c: {c[0]} {c[1]} {c[2]}");
    }
}
```

**실행 결과**

```text
a: 99 20 30
b: 99 20 30
c: 10 77 30
```

- `b[0]`만 99로 바꿨는데 `a[0]`도 99가 되었습니다.
- `c[1]`을 77로 바꿔도 `a`는 그대로입니다. `c`는 `new int[a.Length]`로 칸을 새로 만들고 값을 하나씩 옮긴 다른 배열이기 때문입니다.

`int[] b = a;`는 칸을 복사하지 않습니다. 배열 변수에는 칸들이 들어 있는 것이 아니라 "칸들이 어디 있는지"가 들어 있고, 대입하면 그 위치만 복사됩니다. 그래서 `a`와 `b`는 같은 배열을 부르는 두 이름이 됩니다.

```text
 a ──┐
     ▼
   ┌────┬────┬────┐
   │ 99 │ 20 │ 30 │   a와 b가 함께 쓰는 배열 하나
   └────┴────┴────┘
     ▲
 b ──┘

 c ──▶ ┌────┬────┬────┐
       │ 10 │ 77 │ 30 │   c만 쓰는 다른 배열
       └────┴────┴────┘
```

이렇게 동작하는 이유는 Chapter 09와 21에서 다룹니다. 배열 변수끼리 `==`로 비교할 때도 값이 아니라 같은 배열을 가리키는지를 비교합니다. `a == b`는 `True`이고, 값이 모두 같아도 따로 만든 배열끼리는 `False`입니다. 값이 모두 같은지 알려면 반복문으로 요소를 하나씩 비교합니다.

### 07-13 문자열은 문자의 나열

`string`은 `char`가 순서대로 늘어선 것입니다. 그래서 배열처럼 `[인덱스]`로 문자 하나를 꺼낼 수 있고, `Length`로 글자 수를 알 수 있습니다. Chapter 03에서 쓴 `Length`가 바로 이것입니다.

```text
name = "Jinwoo"

인덱스   0     1     2     3     4     5
      ┌─────┬─────┬─────┬─────┬─────┬─────┐
      │ 'J' │ 'i' │ 'n' │ 'w' │ 'o' │ 'o' │      name.Length == 6
      └─────┴─────┴─────┴─────┴─────┴─────┘
```

```csharp
using System;

class Program
{
    static void Main()
    {
        string name = "Jinwoo";

        Console.WriteLine($"글자 수: {name.Length}");
        Console.WriteLine($"첫 글자: {name[0]}");
        Console.WriteLine($"마지막 글자: {name[name.Length - 1]}");

        int oCount = 0;
        foreach (char c in name)
        {
            Console.Write($"[{c}]");
            if (c == 'o')
            {
                oCount++;
            }
        }
        Console.WriteLine();
        Console.WriteLine($"o의 개수: {oCount}");
    }
}
```

**실행 결과**

```text
글자 수: 6
첫 글자: J
마지막 글자: o
[J][i][n][w][o][o]
o의 개수: 2
```

- `name[0]`의 타입은 `char`입니다. 문자열에서 꺼낸 글자 하나는 문자입니다.
- 인덱스 규칙은 배열과 같습니다. 마지막 글자는 `name[name.Length - 1]`이고, 범위를 벗어나면 `IndexOutOfRangeException`이 납니다.
- `foreach (char c in name)`은 글자를 하나씩 `char` 변수 `c`에 꺼냅니다. 작은따옴표로 쓴 문자 리터럴 `'o'`와 비교해 개수를 셌습니다.
- 한글도 한 글자가 문자 하나입니다. `"파이어볼"`의 `Length`는 4입니다.

**문자열의 글자는 바꿀 수 없다**

배열과 다른 점이 하나 있습니다. 문자열의 글자는 읽을 수만 있고 바꿀 수 없습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string name = "Jinwoo";
        name[0] = 'K';
        Console.WriteLine(name);
    }
}
```

**빌드 오류**

```text
Program.cs(8,9): error CS0200: 'string.this[int]' 속성 또는 인덱서는 읽기 전용이므로 할당할 수 없습니다.
```

`string.this[int]`는 문자열 뒤에 붙이는 `[인덱스]`를 가리키는 이름입니다. 07-4의 `Length`와 같은 CS0200 오류로, `[ ]`로 읽기만 할 수 있다는 뜻입니다. 바뀐 문자열이 필요하면 새 문자열을 만들어 변수에 다시 담습니다. Chapter 03의 `ToUpper`와 `Replace`가 원래 문자열을 바꾸지 않고 새 문자열을 돌려준 것도 같은 이유입니다.

새 문자열은 빈 문자열 `""`에서 시작해 글자를 하나씩 이어 붙여 만들 수도 있습니다. `string`에 `char`를 `+`로 더하면 글자가 뒤에 붙은 새 문자열이 됩니다. `string reversed = "";`를 두고 `i`를 `name.Length - 1`부터 0까지 줄이며 `reversed += name[i];`를 반복하면 `"oownij"`가 만들어지고, `name`은 그대로 남습니다.

### 07-14 `Substring`과 `IndexOf`

세이브 파일에 `Player=Kim`처럼 "이름=값" 모양의 줄이 있다고 해 봅니다. `=` 앞의 `Player`와 뒤의 `Kim`을 따로 꺼내려면 두 가지 도구가 필요합니다.

| 도구 | 하는 일 |
|---|---|
| `문자열.IndexOf(찾을 것)` | 찾을 문자나 문자열이 처음 나오는 인덱스. 없으면 -1 |
| `문자열.Substring(시작)` | 시작 인덱스부터 끝까지 잘라 낸 새 문자열 |
| `문자열.Substring(시작, 길이)` | 시작 인덱스부터 길이만큼 잘라 낸 새 문자열 |

```text
line = "Player=Kim"

인덱스  0   1   2   3   4   5   6   7   8   9
       P   l   a   y   e   r   =   K   i   m

line.IndexOf('=')       → 6
line.Substring(0, 6)    → "Player"   0번부터 6글자
line.Substring(7)       → "Kim"      7번부터 끝까지
```

**`=`를 기준으로 나누기**

두 도구를 합쳐 `Player=Kim`을 이름과 값으로 나눕니다. `=`의 위치를 먼저 찾고, 그 앞과 뒤를 잘라 냅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = "Player=Kim";
        int eq = line.IndexOf('=');

        string key = line.Substring(0, eq);
        string value = line.Substring(eq + 1);

        Console.WriteLine($"이름: [{key}]");
        Console.WriteLine($"값: [{value}]");
    }
}
```

**실행 결과**

```text
이름: [Player]
값: [Kim]
```

- `eq`는 6입니다. `Substring(0, eq)`는 0번부터 6글자이므로 `=` 바로 앞까지입니다.
- `Substring(eq + 1)`은 `=` 다음 칸인 7번부터 끝까지입니다. `eq`부터 자르면 `=Kim`이 나옵니다.
- 대괄호를 붙여 출력해 앞뒤에 공백이 섞이지 않았는지 확인했습니다.

`=`가 없는 줄이면 `IndexOf`가 -1을 돌려줍니다. 이 값을 그대로 `Substring(0, eq)`에 넣으면 "0번부터 -1글자"라는 말이 안 되는 요청이 되어 `ArgumentOutOfRangeException` 예외가 납니다. 그래서 `IndexOf`의 결과는 쓰기 전에 `if (eq == -1)`로 먼저 확인합니다.

`Substring`은 잘라 낸 새 문자열을 돌려주고 원래 문자열 `line`은 바꾸지 않습니다. Chapter 03의 `Contains`는 있는지만 `True`/`False`로 알려 주고, `IndexOf`는 어디 있는지까지 알려 줍니다. `line.IndexOf("Kim")`처럼 문자열을 찾으면 그 문자열이 시작하는 인덱스 7을 돌려줍니다.

### 07-15 `Split`과 `string.Join`

`문자열.Split(구분 문자)`는 문자열을 구분 문자가 나오는 곳마다 잘라서 조각들을 `string[]` 배열로 돌려줍니다.

```text
"10 20 30".Split(' ')

"10 20 30"  ──▶  ┌──────┬──────┬──────┐
                 │ "10" │ "20" │ "30" │     string[], Length 3
                 └──────┴──────┴──────┘
```

`string.Join(사이에 넣을 문자열, 배열)`은 `Split`의 반대입니다. 배열의 요소 사이사이에 문자열을 넣어 이어 붙인 문자열 하나를 만듭니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = "10 20 30";
        string[] parts = line.Split(' ');
        int sum = 0;

        for (int i = 0; i < parts.Length; i++)
        {
            Console.WriteLine($"[{parts[i]}]");
            sum += int.Parse(parts[i]);
        }
        Console.WriteLine($"조각 수: {parts.Length}, 합계: {sum}");

        string[] names = { "슬라임", "고블린", "오크" };
        Console.WriteLine(string.Join(", ", names));
    }
}
```

**실행 결과**

```text
[10]
[20]
[30]
조각 수: 3, 합계: 60
슬라임, 고블린, 오크
```

- 구분 문자는 `char`이므로 작은따옴표로 씁니다. 조각에는 구분 문자인 공백이 들어 있지 않습니다.
- 조각은 아직 문자열입니다. `"10" + "20"`은 `1020`이 되므로, 계산하려면 조각마다 `int.Parse`로 바꿉니다.
- `string.Join`은 요소와 요소 사이에만 `", "`를 넣습니다. 맨 끝에는 붙지 않습니다. `int` 배열도 같은 방법으로 이어 붙일 수 있습니다.

한 줄에 공백으로 띄워 입력한 여러 숫자를 받을 때 이 방법을 씁니다. `string line = Console.ReadLine();`으로 받은 줄을 `line.Split(' ')`로 나누고, 조각 수 `parts.Length`만큼 `new int[parts.Length]`를 만들어 조각을 하나씩 변환해 채웁니다. `line.Split` 줄에 나오는 CS8602 경고도 Chapter 03에서 본 입력 알림이라 그대로 둡니다. 쉼표로 구분된 줄은 `Split(',')`로 나눕니다.

`Split`은 구분 문자가 나올 때마다 정확히 자릅니다. `"10  20"`처럼 공백이 연달아 두 번 나오면 그 사이에 빈 문자열 `""` 조각이 생겨 조각이 3개가 되고, 빈 조각을 `int.Parse`에 넣으면 `FormatException`이 납니다. 입력할 때는 공백을 한 번씩만 넣습니다.

### 07-16 2차원 배열

지금까지의 배열은 칸이 한 줄로 늘어서 있었습니다. 이런 배열을 **1차원 배열**이라고 합니다. 게임의 맵이나 바둑판처럼 가로세로로 칸이 늘어선 자료에는 **2차원 배열**을 씁니다. 가로줄을 **행**, 세로줄을 **열**이라고 합니다.

```csharp
int[,] map = new int[3, 4];
```

- `int[,]`는 "`int`의 2차원 배열"이라는 타입입니다. 대괄호 안의 쉼표가 차원이 두 개라는 표시입니다.
- `new int[3, 4]`는 3행 4열, 모두 12칸을 만듭니다. 앞이 행의 수, 뒤가 열의 수입니다.
- 칸 하나는 `map[행, 열]`로 씁니다. 행과 열 모두 인덱스가 0부터 시작합니다.

```text
              열 0    열 1    열 2    열 3
            ┌──────┬──────┬──────┬──────┐
     행 0   │ 0,0  │ 0,1  │ 0,2  │ 0,3  │
            ├──────┼──────┼──────┼──────┤
     행 1   │ 1,0  │ 1,1  │ 1,2  │ 1,3  │      map[1, 2]는 1행 2열
            ├──────┼──────┼──────┼──────┤
     행 2   │ 2,0  │ 2,1  │ 2,2  │ 2,3  │
            └──────┴──────┴──────┴──────┘
```

2차원 배열도 값을 한꺼번에 넣어 만들 수 있습니다. 행 하나를 중괄호로 묶고, 행들을 다시 중괄호로 묶습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[,] map = new int[3, 4];
        map[1, 2] = 5;

        Console.WriteLine(map[1, 2]);
        Console.WriteLine(map[2, 0]);
        Console.WriteLine($"전체 칸 수: {map.Length}");

        int[,] scores =
        {
            { 80, 95, 70 },
            { 60, 85, 90 }
        };

        Console.WriteLine($"0행 1열: {scores[0, 1]}");
        Console.WriteLine($"1행 2열: {scores[1, 2]}");
    }
}
```

**실행 결과**

```text
5
0
전체 칸 수: 12
0행 1열: 95
1행 2열: 90
```

- 값을 넣지 않은 `map[2, 0]`은 1차원 배열처럼 기본값 0입니다.
- 2차원 배열의 `Length`는 전체 칸 수 3 × 4 = 12입니다. 행의 수나 열의 수가 아닙니다.
- `scores`는 안쪽 중괄호가 2개이므로 2행, 중괄호마다 값이 3개이므로 3열입니다. 첫 번째 안쪽 중괄호가 0행입니다.
- 범위를 벗어나면 1차원 배열처럼 `IndexOutOfRangeException`이 납니다. `map[3, 0]`은 행이 0\~2뿐이라 범위 밖입니다.

모든 행의 칸 수는 같아야 합니다. 한 행만 짧게 쓰면 07-3에서 본 CS0847 오류가 납니다. `char[,]`로 만들면 `'O'`와 `'X'`를 담는 틱택토 판 같은 글자 판이 됩니다.

### 07-17 2차원 배열 순회

2차원 배열의 모든 칸을 돌려면 Chapter 06의 중첩 반복문을 씁니다. 바깥 반복이 행을, 안쪽 반복이 열을 맡습니다. 이때 행과 열의 수는 `GetLength`로 구합니다.

| 식 | 뜻 | `new int[3, 4]`일 때 |
|---|---|---|
| `map.GetLength(0)` | 행의 수 | 3 |
| `map.GetLength(1)` | 열의 수 | 4 |
| `map.Length` | 전체 칸 수 | 12 |

`GetLength`의 괄호 안 숫자는 몇 번째 차원인지를 뜻합니다. 대괄호 `[3, 4]`에서 첫 번째 자리인 0번이 행, 두 번째 자리인 1번이 열입니다.

**타일 맵 그리기**

0은 길, 1은 벽인 맵을 2차원 배열에 담고, 0은 `.`, 1은 `#`으로 그려 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[,] map =
        {
            { 1, 1, 1, 1, 1, 1 },
            { 1, 0, 0, 0, 0, 1 },
            { 1, 0, 1, 1, 0, 1 },
            { 1, 0, 0, 0, 0, 1 },
            { 1, 1, 1, 1, 1, 1 }
        };

        int wallCount = 0;
        for (int row = 0; row < map.GetLength(0); row++)
        {
            for (int col = 0; col < map.GetLength(1); col++)
            {
                if (map[row, col] == 1)
                {
                    Console.Write('#');
                    wallCount++;
                }
                else
                {
                    Console.Write('.');
                }
            }
            Console.WriteLine();
        }
        Console.WriteLine($"벽 {wallCount}칸");
    }
}
```

**실행 결과**

```text
######
#....#
#.##.#
#....#
######
벽 20칸
```

- 5행 6열 맵이 그대로 그림이 되었습니다. 코드의 초기화 목록과 출력 모양이 같아서 맵을 고치기 쉽습니다.
- 그리면서 벽의 수도 함께 셌습니다. 2차원 배열에서도 세기는 1차원과 같습니다.
- 바깥 `for`가 `row`를 0\~4로 바꾸고, 행마다 안쪽 `for`가 `col`을 0\~5로 바꿉니다. 안쪽 반복이 끝날 때마다 `Console.WriteLine();`으로 줄을 바꿉니다. 이 줄이 없으면 30칸이 한 줄에 붙어 나옵니다.

행마다 합계를 구할 때는 `int sum = 0;`을 바깥 `for` 안에 두어 행이 바뀔 때마다 0에서 다시 시작합니다. `foreach (int tile in map)`처럼 2차원 배열에도 `foreach`를 쓸 수 있습니다. 0행부터 행 순서대로 모든 칸을 꺼내지만 행과 열 번호는 알 수 없으므로, 전체 합계처럼 위치가 필요 없는 일에 씁니다.

## 연습문제

입력이 있는 문제의 정답 코드는 안내 문구를 출력하지 않고 값만 읽습니다.

### 쉬움

#### 1. 인덱스와 값 출력하기

정수 5개를 한 줄에 하나씩 입력받아 배열에 저장한 뒤, `인덱스: 값` 모양으로 모두 출력하세요.

**입력 예**

```text
30
50
80
45
120
```

**출력 예**

```text
0: 30
1: 50
2: 80
3: 45
4: 120
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] values = new int[5];

        for (int i = 0; i < values.Length; i++)
        {
            values[i] = int.Parse(Console.ReadLine());
        }

        for (int i = 0; i < values.Length; i++)
        {
            Console.WriteLine($"{i}: {values[i]}");
        }
    }
}
```

입력을 받는 반복과 출력하는 반복을 나눴습니다. `i`가 인덱스이므로 번호와 값을 함께 출력할 수 있습니다.

</details>

#### 2. 최댓값과 최솟값

첫 줄에 개수 N을, 다음 N줄에 정수를 하나씩 입력받아 가장 큰 값과 가장 작은 값을 출력하세요.

**입력 예**

```text
5
72
95
-3
88
45
```

**출력 예**

```text
최댓값: 95
최솟값: -3
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = int.Parse(Console.ReadLine());
        int[] values = new int[n];

        for (int i = 0; i < n; i++)
        {
            values[i] = int.Parse(Console.ReadLine());
        }

        int max = values[0];
        int min = values[0];
        for (int i = 1; i < values.Length; i++)
        {
            if (values[i] > max)
            {
                max = values[i];
            }
            if (values[i] < min)
            {
                min = values[i];
            }
        }

        Console.WriteLine($"최댓값: {max}");
        Console.WriteLine($"최솟값: {min}");
    }
}
```

`max`와 `min`을 모두 첫 요소에서 시작하므로 음수가 섞여 있어도 배열 안의 값만 답이 됩니다. 반복 하나에서 두 값을 함께 갱신했습니다.

</details>

#### 3. 짝수 세기

한 줄에 공백으로 띄워 입력한 정수들 가운데 짝수가 몇 개인지 출력하세요.

**입력 예**

```text
3 8 5 12 7 6
```

**출력 예**

```text
짝수: 3개
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = Console.ReadLine();
        string[] parts = line.Split(' ');
        int count = 0;

        foreach (string part in parts)
        {
            int value = int.Parse(part);
            if (value % 2 == 0)
            {
                count++;
            }
        }

        Console.WriteLine($"짝수: {count}개");
    }
}
```

`Split(' ')`으로 나눈 조각을 하나씩 `int.Parse`로 바꾼 뒤, 2로 나눈 나머지가 0이면 셉니다. 8, 12, 6이 짝수입니다.

</details>

#### 4. 첫 글자와 마지막 글자

단어 하나를 입력받아 글자 수, 첫 글자, 마지막 글자를 출력하세요.

**입력 예**

```text
Dragon
```

**출력 예**

```text
글자 수: 6
첫 글자: D
마지막 글자: n
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string word = Console.ReadLine();

        Console.WriteLine($"글자 수: {word.Length}");
        Console.WriteLine($"첫 글자: {word[0]}");
        Console.WriteLine($"마지막 글자: {word[word.Length - 1]}");
    }
}
```

문자열도 배열처럼 첫 글자는 `[0]`, 마지막 글자는 `[Length - 1]`입니다.

</details>

#### 5. 거꾸로 출력하기

몬스터 이름들을 한 줄에 공백으로 띄워 입력받아, 입력한 순서의 반대로 한 줄에 출력하세요.

**입력 예**

```text
슬라임 고블린 오크 박쥐
```

**출력 예**

```text
박쥐 오크 고블린 슬라임
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = Console.ReadLine();
        string[] names = line.Split(' ');

        for (int i = names.Length - 1; i >= 0; i--)
        {
            Console.Write($"{names[i]} ");
        }
        Console.WriteLine();
    }
}
```

`i`를 마지막 인덱스 `Length - 1`에서 시작해 0까지 줄이면 뒤에서부터 순회합니다. 조건을 `i >= 0`으로 써야 0번 칸까지 출력합니다.

</details>

### 보통

#### 6. 두 번째로 큰 값

한 줄에 공백으로 띄워 서로 다른 정수를 2개 이상 입력받아 두 번째로 큰 값을 출력하세요. `Array.Sort`를 쓰지 말고, 값을 비교하는 반복은 한 번만 돌려서 구하세요.

**입력 예**

```text
72 95 60 88 45
```

**출력 예**

```text
두 번째로 큰 값: 88
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = Console.ReadLine();
        string[] parts = line.Split(' ');
        int[] values = new int[parts.Length];

        for (int i = 0; i < parts.Length; i++)
        {
            values[i] = int.Parse(parts[i]);
        }

        int first = Math.Max(values[0], values[1]);
        int second = Math.Min(values[0], values[1]);

        for (int i = 2; i < values.Length; i++)
        {
            if (values[i] > first)
            {
                second = first;
                first = values[i];
            }
            else if (values[i] > second)
            {
                second = values[i];
            }
        }

        Console.WriteLine($"두 번째로 큰 값: {second}");
    }
}
```

`first`는 가장 큰 값, `second`는 두 번째로 큰 값입니다. 처음 두 값으로 둘을 정한 뒤 나머지를 하나씩 봅니다.

| `values[i]` | 경우 | `first` | `second` |
|---|---|---|---|
| 시작 | 72, 95 중 큰 값과 작은 값 | 95 | 72 |
| 60 | 둘 다보다 작음 | 95 | 72 |
| 88 | `second`보다만 큼 | 95 | 88 |
| 45 | 둘 다보다 작음 | 95 | 88 |

새 값이 `first`보다 크면 원래 `first`가 두 번째로 내려가므로 `second = first;`를 먼저 해야 합니다.

</details>

#### 7. 회문 판별

단어 하나를 입력받아 앞에서 읽어도 뒤에서 읽어도 같으면 `회문입니다`, 아니면 `회문이 아닙니다`를 출력하세요.

**입력 예**

```text
level
```

**출력 예**

```text
회문입니다
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string word = Console.ReadLine();
        int left = 0;
        int right = word.Length - 1;
        bool isPalindrome = true;

        while (left < right)
        {
            if (word[left] != word[right])
            {
                isPalindrome = false;
                break;
            }
            left++;
            right--;
        }

        if (isPalindrome)
        {
            Console.WriteLine("회문입니다");
        }
        else
        {
            Console.WriteLine("회문이 아닙니다");
        }
    }
}
```

07-11의 직접 뒤집기처럼 인덱스 두 개를 양 끝에서 안쪽으로 옮기며 글자를 비교합니다. 한 번이라도 다르면 플래그 `isPalindrome`을 `false`로 바꾸고 멈춥니다. `dragon`을 입력하면 첫 글자 `d`와 마지막 글자 `n`이 달라 `회문이 아닙니다`가 나옵니다.

</details>

#### 8. 맵에 플레이어 표시하기

아래 맵에서 0은 길, 1은 벽입니다. 플레이어의 위치 `행 열`을 한 줄에 입력받아, 그 칸은 `P`, 벽은 `#`, 길은 `.`으로 맵을 그리세요. 입력한 칸이 벽이면 맵 대신 `벽 위에는 설 수 없습니다.`를 출력하세요.

```csharp
int[,] map =
{
    { 1, 1, 1, 1, 1, 1 },
    { 1, 0, 0, 0, 0, 1 },
    { 1, 0, 1, 1, 0, 1 },
    { 1, 0, 0, 0, 0, 1 },
    { 1, 1, 1, 1, 1, 1 }
};
```

**입력 예**

```text
1 3
```

**출력 예**

```text
######
#..P.#
#.##.#
#....#
######
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int[,] map =
        {
            { 1, 1, 1, 1, 1, 1 },
            { 1, 0, 0, 0, 0, 1 },
            { 1, 0, 1, 1, 0, 1 },
            { 1, 0, 0, 0, 0, 1 },
            { 1, 1, 1, 1, 1, 1 }
        };

        string line = Console.ReadLine();
        string[] parts = line.Split(' ');
        int playerRow = int.Parse(parts[0]);
        int playerCol = int.Parse(parts[1]);

        if (map[playerRow, playerCol] == 1)
        {
            Console.WriteLine("벽 위에는 설 수 없습니다.");
        }
        else
        {
            for (int row = 0; row < map.GetLength(0); row++)
            {
                for (int col = 0; col < map.GetLength(1); col++)
                {
                    if (row == playerRow && col == playerCol)
                    {
                        Console.Write('P');
                    }
                    else if (map[row, col] == 1)
                    {
                        Console.Write('#');
                    }
                    else
                    {
                        Console.Write('.');
                    }
                }
                Console.WriteLine();
            }
        }
    }
}
```

07-17의 타일 맵 그리기에 플레이어 칸을 먼저 확인하는 조건을 하나 더했습니다. 플레이어 칸인지 먼저 검사해야 그 칸에 `.` 대신 `P`가 나옵니다. `2 2`를 입력하면 벽이므로 맵 대신 안내 문구가 나옵니다.

</details>

### 어려움

#### 9. 버블 정렬 직접 구현

한 줄에 공백으로 띄워 입력한 정수들을 `Array.Sort` 없이 오름차순으로 정렬하세요. 이웃한 두 값을 앞에서부터 비교해 앞의 값이 더 크면 맞바꾸기를 끝까지 하면 가장 큰 값이 맨 뒤로 갑니다. 이 과정을 한 회차로 하여 `길이 - 1`회 반복하는 방법을 **버블 정렬**이라고 합니다. 회차마다 배열의 상태를 출력하고, 마지막에 결과를 출력하세요.

**입력 예**

```text
5 3 8 1 4
```

**출력 예**

```text
1회차: 3 5 1 4 8
2회차: 3 1 4 5 8
3회차: 1 3 4 5 8
4회차: 1 3 4 5 8
정렬 결과: 1 3 4 5 8
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        string line = Console.ReadLine();
        string[] parts = line.Split(' ');
        int[] values = new int[parts.Length];

        for (int i = 0; i < parts.Length; i++)
        {
            values[i] = int.Parse(parts[i]);
        }

        for (int pass = 1; pass < values.Length; pass++)
        {
            for (int j = 0; j < values.Length - pass; j++)
            {
                if (values[j] > values[j + 1])
                {
                    int temp = values[j];
                    values[j] = values[j + 1];
                    values[j + 1] = temp;
                }
            }
            Console.WriteLine($"{pass}회차: {string.Join(" ", values)}");
        }

        Console.WriteLine($"정렬 결과: {string.Join(" ", values)}");
    }
}
```

- 안쪽 `for`가 `values[j]`와 `values[j + 1]`을 비교해 앞이 크면 07-11처럼 `temp`로 맞바꿉니다.
- 1회차가 끝나면 가장 큰 8이 맨 뒤에 자리를 잡습니다. 그래서 `pass`회차에는 뒤쪽 `pass - 1`칸을 다시 볼 필요가 없고, 안쪽 반복의 조건을 `j < values.Length - pass`로 줄였습니다.
- `j + 1`이 마지막 인덱스를 넘지 않도록 `j`는 `Length - pass - 1`까지만 갑니다. 조건을 `j < values.Length`로 쓰면 `values[j + 1]`에서 `IndexOutOfRangeException`이 납니다.

</details>

#### 10. CSV 한 줄 성적표

첫 줄에 학생 수 N을, 다음 N줄에 `이름,점수,점수,…` 모양의 줄을 입력받아 학생마다 이름과 평균을 소수 첫째 자리까지 출력하고, 마지막 줄에 평균이 가장 높은 학생을 출력하세요. 한 줄의 점수 개수는 정해져 있지 않습니다.

**입력 예**

```text
3
Kim,80,90,70
Lee,95,85,100
Park,60,75,72
```

**출력 예**

```text
Kim 평균 80.0
Lee 평균 93.3
Park 평균 69.0
최고: Lee 93.3
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = int.Parse(Console.ReadLine());
        string[] names = new string[n];
        double[] averages = new double[n];

        for (int i = 0; i < n; i++)
        {
            string line = Console.ReadLine();
            string[] parts = line.Split(',');

            int sum = 0;
            for (int j = 1; j < parts.Length; j++)
            {
                sum += int.Parse(parts[j]);
            }

            names[i] = parts[0];
            averages[i] = (double)sum / (parts.Length - 1);
            Console.WriteLine($"{names[i]} 평균 {averages[i]:F1}");
        }

        int best = 0;
        for (int i = 1; i < n; i++)
        {
            if (averages[i] > averages[best])
            {
                best = i;
            }
        }
        Console.WriteLine($"최고: {names[best]} {averages[best]:F1}");
    }
}
```

- `Split(',')`의 0번 조각은 이름, 1번부터 끝까지는 점수입니다. 그래서 점수 반복은 `j = 1`부터 시작하고, 점수 개수는 `parts.Length - 1`입니다.
- 이름과 평균을 같은 인덱스로 짝지은 두 배열 `names`, `averages`에 저장해 두었다가, 07-8처럼 최댓값의 인덱스 `best`를 찾아 이름과 평균을 함께 출력합니다.
- `(double)sum`으로 바꿔 나눠야 Lee의 평균이 93이 아니라 93.3으로 나옵니다.

</details>

---

[<< 이전 문서](./06-loops.md) / [다음 문서 >>](./08-method.md)

[상위 문서로 돌아가기](./README.md)

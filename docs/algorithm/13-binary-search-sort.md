# Chapter 13 이진 탐색과 List 정렬

## 학습 목표
- 정렬된 배열에서 찾을 범위를 반씩 줄이는 이진 탐색을 반복문으로 구현할 수 있다.
- 순차 탐색과 이진 탐색의 비교 횟수를 세어 차이를 설명할 수 있다.
- `List.Sort()`로 정렬하고, 람다로 점수 내림차순과 같은 점수일 때 이름순 같은 기준을 정할 수 있다.

## 본문

> **먼저 읽고 오세요.** 이 장의 13-6부터 람다 `(a, b) => …`를 씁니다. C# 과정 Chapter 19 **람다**를 아직 읽지 않았다면 먼저 읽고 오세요. 13-5까지는 람다 없이 따라 할 수 있습니다.

### 13-1 처음부터 하나씩 찾기

아이템 번호가 작은 순서로 정렬된 배열이 있습니다. 이 안에서 56번 아이템이 몇 번 칸에 있는지 찾으려면 어떻게 할까요? 가장 쉬운 방법은 0번 칸부터 하나씩 보며 같은 값이 나올 때까지 비교하는 것입니다. 이것을 **순차 탐색**이라고 하고, Chapter 02에서 만든 `Find`가 바로 이 방법이었습니다. 끝까지 봐도 없으면 "없음"을 뜻하는 `-1`을 돌려주기로 약속합니다.

비교 횟수도 함께 알고 싶으므로 C# Chapter 08의 `out` 매개변수로 하나 더 돌려줍니다. 아래를 실행해 있는 값과 없는 값을 찾을 때 비교가 몇 번인지 확인해 보세요.

```csharp
using System;

class Program
{
    static int LinearSearch(int[] a, int target, out int compares)
    {
        compares = 0;
        for (int i = 0; i < a.Length; i++)
        {
            compares++;
            if (a[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] items = { 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 };

        int index = LinearSearch(items, 56, out int c1);
        Console.WriteLine($"56 찾기: {index}번 칸, 비교 {c1}번");

        index = LinearSearch(items, 50, out int c2);
        Console.WriteLine($"50 찾기: {index}번 칸, 비교 {c2}번");
    }
}
```

**예상 출력**

```text
56 찾기: 7번 칸, 비교 8번
50 찾기: -1번 칸, 비교 10번
```

**코드 해석**
- 같은 값을 만나면 `return i;`로 칸 번호를 돌려주고 바로 끝납니다.
- 없는 값 50은 10칸을 모두 비교한 뒤 `-1`을 돌려줍니다. 칸이 100만 개이면 100만 번입니다.
- `out int c1`은 호출하면서 변수를 바로 만들고, 메서드가 넣어 준 비교 횟수를 받습니다.

### 13-2 반씩 줄이는 아이디어

"1부터 100 사이 숫자 맞히기" 게임을 떠올려 봅시다. 답을 말하면 상대가 "업" 또는 "다운"만 알려 줍니다. 1, 2, 3 순서로 부르면 최대 100번이 걸리지만, 가운데인 50부터 부르면 한 번에 절반이 지워집니다. "업"이면 51~100만 남고, 다시 가운데 75를 부르면 또 절반이 지워집니다. 이렇게 하면 7번 안에 반드시 맞힙니다.

13-1의 배열도 정렬되어 있으므로 같은 방법을 쓸 수 있습니다. 찾을 범위의 왼쪽 끝을 `low`, 오른쪽 끝을 `high`, 가운데를 `mid`라고 합시다. `a[mid]`가 찾는 값보다 작으면 답은 오른쪽 절반에 있으므로 `low = mid + 1`로, 크면 왼쪽 절반에 있으므로 `high = mid - 1`로 범위를 줄입니다. `low`가 `high`보다 커지면 범위가 비었으므로 값이 없는 것입니다. 범위를 매번 둘로 나눈다고 해서 **이진 탐색**이라고 부릅니다.

50을 찾는 과정을 표로 따라가 봅시다. 배열은 `{ 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 }`입니다.

| 비교 | `low` | `high` | `mid` | `a[mid]` | 판단 |
|---|---|---|---|---|---|
| 1 | 0 | 9 | 4 | 25 | 50보다 작다. `low = 5` |
| 2 | 5 | 9 | 7 | 56 | 50보다 크다. `high = 6` |
| 3 | 5 | 6 | 5 | 31 | 50보다 작다. `low = 6` |
| 4 | 6 | 6 | 6 | 42 | 50보다 작다. `low = 7` |
| 끝 | 7 | 6 | | | `low > high`, 없음 |

순차 탐색은 10번 비교했지만 이진 탐색은 4번 만에 "없다"고 결론 냅니다. 단, 배열이 **정렬되어 있을 때만** 씁니다. 뒤섞인 배열에서는 "가운데보다 작으니 왼쪽은 볼 필요 없다"는 판단이 틀리기 때문입니다.

### 13-3 반복문으로 이진 탐색 만들기

표의 한 줄을 반복 한 번으로 옮기면 됩니다. 가운데는 `low + (high - low) / 2`로 구합니다. `(low + high) / 2`와 값은 같지만, 칸 번호가 아주 클 때 두 수를 더하다가 `int` 범위를 넘는 일을 막아 줍니다. 아래를 실행해 13-2의 표와 같은 비교 횟수가 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int BinarySearch(int[] a, int target, out int compares)
    {
        compares = 0;
        int low = 0;
        int high = a.Length - 1;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            compares++;

            if (a[mid] == target)
            {
                return mid;
            }
            else if (a[mid] < target)
            {
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] items = { 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 };

        int index = BinarySearch(items, 56, out int c1);
        Console.WriteLine($"56 찾기: {index}번 칸, 비교 {c1}번");

        index = BinarySearch(items, 50, out int c2);
        Console.WriteLine($"50 찾기: {index}번 칸, 비교 {c2}번");
    }
}
```

**예상 출력**

```text
56 찾기: 7번 칸, 비교 2번
50 찾기: -1번 칸, 비교 4번
```

**코드 해석**
- `while (low <= high)`는 "찾을 범위에 칸이 하나라도 남아 있는 동안"입니다. 칸이 하나 남았을 때도 `low == high`이므로 검사합니다.
- `a[mid] < target`이면 `mid`를 포함한 왼쪽은 모두 작으므로 `low = mid + 1`로 건너뜁니다. 반대쪽도 같은 이유로 `high = mid - 1`입니다.
- `mid + 1`, `mid - 1`의 `1`을 빼먹고 `low = mid`라고 쓰면 범위가 줄지 않아 끝나지 않을 수 있습니다. 이진 탐색에서 가장 흔한 실수입니다.

### 13-4 비교 횟수 비교

칸 수가 커질수록 차이가 얼마나 벌어질까요? 0, 2, 4, …처럼 짝수 100만 개를 담은 배열을 만들고, 맨 앞 값, 가운데 값, 맨 끝 값, 없는 값을 두 방법으로 찾아봅시다. 아래는 13-1의 `LinearSearch`와 13-3의 `BinarySearch`를 한 `Program`에 모으고 `Main`만 새로 쓴 코드입니다. 그대로 실행해 보세요.

```csharp
using System;

class Program
{
    static int LinearSearch(int[] a, int target, out int compares)
    {
        compares = 0;
        for (int i = 0; i < a.Length; i++)
        {
            compares++;
            if (a[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static int BinarySearch(int[] a, int target, out int compares)
    {
        compares = 0;
        int low = 0;
        int high = a.Length - 1;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            compares++;

            if (a[mid] == target)
            {
                return mid;
            }
            else if (a[mid] < target)
            {
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] big = new int[1000000];
        for (int i = 0; i < big.Length; i++)
        {
            big[i] = i * 2;
        }

        int[] targets = { 0, 1000000, 1999998, 7 };
        foreach (int t in targets)
        {
            LinearSearch(big, t, out int linear);
            BinarySearch(big, t, out int binary);
            Console.WriteLine($"{t} 찾기: 순차 {linear}번, 이진 {binary}번");
        }
    }
}
```

**예상 출력**

```text
0 찾기: 순차 1번, 이진 19번
1000000 찾기: 순차 500001번, 이진 19번
1999998 찾기: 순차 1000000번, 이진 20번
7 찾기: 순차 1000000번, 이진 20번
```

**코드 해석**
- `big[i] = i * 2`로 0부터 1999998까지 짝수를 정렬된 순서로 채웠습니다. 7은 홀수라 없습니다.
- 순차 탐색은 맨 앞 값 0에서만 빠르고, 뒤쪽 값이나 없는 값은 100만 번 가까이 비교합니다.
- 이진 탐색은 어느 값이든 20번을 넘지 않습니다. 메서드가 돌려주는 칸 번호는 쓰지 않으므로 받지 않았습니다.

이진 탐색의 비교 횟수는 "칸 수를 반으로 몇 번 나누면 1칸이 되는가"와 같습니다. 100만은 반으로 약 20번 나누면 1이 됩니다. 칸 수가 2배가 되어도 비교는 1번만 늘어나므로, 이런 증가를 **O(log n)**이라고 씁니다. log는 "몇 번 나누면 1이 되는가"를 세는 수학 기호라고 기억하면 됩니다.

| 칸 수 n | 순차 탐색 최대 | 이진 탐색 최대 |
|---|---|---|
| 1,000 | 1,000번 | 10번 |
| 1,000,000 | 1,000,000번 | 20번 |
| 1,000,000,000 | 1,000,000,000번 | 30번 |

배열을 정렬하는 데에는 한 번 찾는 것보다 시간이 더 듭니다. 그래서 한 번만 찾을 거라면 순차 탐색이 낫고, 정렬해 둔 표에서 **여러 번** 찾을 때 이진 탐색이 이득입니다.

### 13-5 `List.Sort()`로 정렬하기

Chapter 06의 정렬은 O(n²)이라 칸이 많으면 느립니다. C#의 `List<T>`에는 훨씬 빠른 방법으로 짠 정렬 메서드 **`Sort()`**가 이미 들어 있습니다. `scores.Sort();`처럼 괄호를 비워 부르면 숫자는 작은 순서, 문자열은 사전 순서로 리스트 안의 값을 직접 다시 늘어놓습니다. 내림차순이 필요하면 정렬한 뒤 순서를 뒤집는 **`Reverse()`**를 부릅니다.

아래를 실행해 숫자와 이름이 정렬되는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> scores = new List<int> { 820, 1250, 970, 640 };
        scores.Sort();
        Console.WriteLine(string.Join(" ", scores));

        scores.Reverse();
        Console.WriteLine(string.Join(" ", scores));

        List<string> names = new List<string> { "하은", "도윤", "서연", "민준" };
        names.Sort();
        Console.WriteLine(string.Join(" ", names));
    }
}
```

**예상 출력**

```text
640 820 970 1250
1250 970 820 640
도윤 민준 서연 하은
```

**코드 해석**
- `new List<int> { … }`는 C# Chapter 20처럼 리스트를 만들면서 값을 바로 넣습니다.
- `scores.Sort();`는 새 리스트를 만들지 않고 `scores` 안의 순서를 바꿉니다. `Reverse()`도 같습니다.
- `string.Join(" ", scores)`는 리스트 값을 공백으로 이어 한 줄 문자열로 만듭니다. `foreach`로 하나씩 찍는 것과 같은 결과를 짧게 씁니다.
- 한글 이름은 가나다순으로 정렬됩니다.

### 13-6 람다로 정렬 기준 정하기

랭킹은 숫자 하나가 아니라 이름과 점수를 함께 가진 객체의 목록입니다. `List<Player>`에 `Sort()`만 부르면 C#은 `Player` 두 개 중 무엇이 앞인지 알 수 없어 실행 중에 오류를 냅니다. 그래서 **비교하는 방법**을 람다로 넘겨줍니다. `players.Sort((a, b) => …)`의 람다는 두 사람 `a`, `b`를 받아 정수 하나를 돌려줍니다. 음수이면 `a`가 앞, 양수이면 `b`가 앞, `0`이면 둘이 같다는 뜻입니다.

이 규칙은 C# Chapter 18의 `CompareTo`가 돌려주는 값과 똑같습니다. `a.Score.CompareTo(b.Score)`는 `a` 점수가 작을 때 음수이므로 **오름차순**이 됩니다. 두 자리를 바꿔 `b.Score.CompareTo(a.Score)`라고 쓰면 점수가 큰 쪽이 앞으로 오는 **내림차순**이 됩니다. C# Chapter 19의 `Array.Sort`에 넘긴 람다와 같은 모양입니다.

아래를 실행해 점수가 높은 순서로 정렬되는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Player
{
    public string Name;
    public int Score;

    public Player(string name, int score)
    {
        Name = name;
        Score = score;
    }
}

class Program
{
    static void Main()
    {
        List<Player> players = new List<Player>
        {
            new Player("민준", 820),
            new Player("서연", 1250),
            new Player("도윤", 970),
            new Player("지호", 640)
        };

        players.Sort((a, b) => b.Score.CompareTo(a.Score));

        for (int i = 0; i < players.Count; i++)
        {
            Console.WriteLine($"{i + 1}위 {players[i].Name} {players[i].Score}");
        }
    }
}
```

**예상 출력**

```text
1위 서연 1250
2위 도윤 970
3위 민준 820
4위 지호 640
```

**코드 해석**
- `(a, b) => b.Score.CompareTo(a.Score)`는 "두 사람을 받아 `b` 점수와 `a` 점수를 비교한 값을 돌려준다"는 람다입니다.
- `a`가 820점, `b`가 1250점이면 `1250.CompareTo(820)`이 양수이므로 `b`인 서연이 앞으로 갑니다.
- 리스트 길이는 배열의 `Length`가 아니라 `Count`입니다.

### 13-7 점수가 같으면 이름순으로

Chapter 06의 삽입 정렬은 같은 점수끼리 원래 순서를 지키는 안정 정렬이었습니다. 그런데 `List.Sort`는 **안정 정렬이 아닙니다**. 점수가 같은 두 사람의 순서는 원래 순서와 상관없이 바뀔 수 있습니다. 랭킹이 볼 때마다 달라 보이면 안 되므로, "점수가 같으면 이름 가나다순" 같은 두 번째 기준을 직접 정해 줍니다.

조건이 둘이라 람다 본문이 한 줄로 끝나지 않습니다. 이럴 때는 `=>` 뒤에 중괄호 `{ }`를 열고 메서드 본문처럼 여러 줄을 쓴 뒤 `return`으로 값을 돌려줍니다. C# Chapter 19에서 배운 **문 람다**입니다. 13-6 코드에서 명단과 람다만 바뀌었습니다. 아래를 실행해 점수가 같은 두 쌍이 이름순으로 놓이는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Player
{
    public string Name;
    public int Score;

    public Player(string name, int score)
    {
        Name = name;
        Score = score;
    }
}

class Program
{
    static void Main()
    {
        List<Player> players = new List<Player>
        {
            new Player("하은", 1250),
            new Player("민준", 820),
            new Player("서연", 1250),
            new Player("도윤", 970),
            new Player("가온", 820)
        };

        players.Sort((a, b) =>
        {
            if (a.Score != b.Score)
            {
                return b.Score.CompareTo(a.Score);
            }
            return a.Name.CompareTo(b.Name);
        });

        for (int i = 0; i < players.Count; i++)
        {
            Console.WriteLine($"{i + 1}위 {players[i].Name} {players[i].Score}");
        }
    }
}
```

**예상 출력**

```text
1위 서연 1250
2위 하은 1250
3위 도윤 970
4위 가온 820
5위 민준 820
```

**코드 해석**
- `(a, b) => { … }`의 중괄호 안은 메서드 본문과 같습니다. 모든 갈래에서 `return`으로 정수를 돌려줘야 합니다.
- 점수가 다르면 13-6과 같은 내림차순 결과를 돌려주고, 같을 때만 다음 줄로 내려가 이름을 비교합니다.
- `a.Name.CompareTo(b.Name)`은 문자열의 사전 순서를 비교합니다. 이름은 `a`, `b` 순서 그대로 썼으므로 오름차순, 곧 가나다순입니다.
- 하은이 서연보다 먼저 들어 있었지만, 이름 기준 덕분에 서연이 언제나 위에 옵니다.

> **Unity에서는** 같은 C#이므로 랭킹 UI, 인벤토리 정렬 버튼, "가까운 적부터 공격" 목록에 이 장의 `List.Sort`와 람다를 그대로 씁니다. 거리순 정렬이면 `(a, b) => a.distance.CompareTo(b.distance)` 모양입니다. 레벨별 필요 경험치처럼 정렬된 표에서 "지금 경험치가 어느 구간인가"를 찾을 때 이진 탐색을 씁니다. C#의 `List`에도 `BinarySearch` 메서드가 들어 있습니다.

## 연습문제

### 1. 숫자 맞히기 자동 플레이

1부터 100 사이의 비밀 숫자 73을 컴퓨터가 이진 탐색으로 맞히게 하세요. 부를 때마다 숫자와 결과를 출력합니다. 입력은 없고, 비밀 숫자는 `int secret = 73;`으로 둡니다. `low = 1`, `high = 100`에서 시작하고 `mid = low + (high - low) / 2`로 가운데를 구합니다.

```text
50 업
75 다운
62 업
68 업
71 업
73 정답
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int secret = 73;
        int low = 1;
        int high = 100;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;

            if (mid == secret)
            {
                Console.WriteLine($"{mid} 정답");
                break;
            }
            else if (mid < secret)
            {
                Console.WriteLine($"{mid} 업");
                low = mid + 1;
            }
            else
            {
                Console.WriteLine($"{mid} 다운");
                high = mid - 1;
            }
        }
    }
}
```

`mid`가 비밀 숫자와 같으면 `정답`을 출력하고 `break`로 반복을 끝냅니다. 작으면 `업`과 `low = mid + 1`, 크면 `다운`과 `high = mid - 1`로 13-3과 같이 범위를 줄입니다.

</details>

### 2. 몬스터 이름 정렬

몬스터 이름 리스트를 **글자 수가 적은 순서**로, 글자 수가 같으면 가나다순으로 정렬하세요. 입력은 없고, 리스트는 `{ "슬라임", "해골병사", "용", "고블린", "박쥐" }`입니다. `List<string>`과 `Sort`에 문 람다를 쓰고, 글자 수는 `.Length`로 구합니다.

```text
용 박쥐 고블린 슬라임 해골병사
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> names = new List<string> { "슬라임", "해골병사", "용", "고블린", "박쥐" };

        names.Sort((a, b) =>
        {
            if (a.Length != b.Length)
            {
                return a.Length.CompareTo(b.Length);
            }
            return a.CompareTo(b);
        });

        Console.WriteLine(string.Join(" ", names));
    }
}
```

13-7과 같은 모양입니다. 첫 기준인 글자 수가 다를 때는 `a.Length.CompareTo(b.Length)`로 오름차순을 돌려주고, 같을 때만 `a.CompareTo(b)`로 이름을 비교합니다. 고블린과 슬라임은 둘 다 세 글자라 가나다순으로 놓입니다.

</details>

### 3. 경험치로 레벨 찾기

레벨별 필요 누적 경험치 표 `{ 0, 100, 250, 450, 700, 1000 }`에서 0번 칸이 레벨 1입니다. 경험치를 받아 현재 레벨을 출력하세요. 경험치 이하인 값 중 **가장 오른쪽 칸 번호 + 1**이 레벨입니다. 입력은 없고, 경험치 `0`, `520`, `1000`, `5000`을 차례로 검사합니다. 순차 탐색이 아니라 이진 탐색을 쓰고, `a[mid] <= exp`이면 `mid`를 답 후보로 적어 두고 `low = mid + 1`로 오른쪽을 더 찾습니다.

```text
경험치 0: 레벨 1
경험치 520: 레벨 4
경험치 1000: 레벨 6
경험치 5000: 레벨 6
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int FindLevel(int[] a, int exp)
    {
        int low = 0;
        int high = a.Length - 1;
        int answer = 0;

        while (low <= high)
        {
            int mid = low + (high - low) / 2;

            if (a[mid] <= exp)
            {
                answer = mid;
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return answer + 1;
    }

    static void Main()
    {
        int[] table = { 0, 100, 250, 450, 700, 1000 };
        int[] exps = { 0, 520, 1000, 5000 };

        foreach (int exp in exps)
        {
            Console.WriteLine($"경험치 {exp}: 레벨 {FindLevel(table, exp)}");
        }
    }
}
```

같은 값을 찾아도 바로 끝내지 않고, 조건을 만족하는 칸 `answer`를 적어 둔 채 오른쪽을 계속 봅니다. 520은 450(3번 칸)까지 만족하므로 레벨 4입니다. 표의 마지막 값보다 큰 5000은 끝 칸인 5번 칸이 답이 되어 레벨 6입니다.

</details>

---

[<< 이전 문서](./12-collision-check.md) / [다음 문서 >>](./14-weighted-random-shuffle.md)

[상위 문서로 돌아가기](./README.md)

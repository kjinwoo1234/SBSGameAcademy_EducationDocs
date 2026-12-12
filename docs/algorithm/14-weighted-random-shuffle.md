# Chapter 14 가중치 랜덤과 셔플

## 학습 목표
- 시드를 넣은 `Random`으로 같은 난수 순서를 다시 만들고, 시드가 필요한 이유를 설명할 수 있다.
- 확률 표와 가중치 합으로 드롭 테이블을 만들고, 1만 번 뽑아 비율이 맞는지 확인할 수 있다.
- 피셔-예이츠 셔플로 배열을 고르게 섞고, 잘못된 셔플이 어느 순서로 치우치는지 숫자로 보일 수 있다.

## 본문

### 14-1 Random으로 난수 받기

게임에는 매번 결과가 달라야 재미있는 곳이 많습니다. 몬스터가 떨어뜨리는 아이템, 공격이 치명타로 들어갈지, 카드 덱의 순서가 그렇습니다. 이렇게 미리 알 수 없게 뽑은 수를 **난수**라고 합니다.

C#에서는 **`Random`** 클래스가 난수를 만들어 줍니다. `Random`은 C#에 이미 들어 있는 클래스라서 직접 만들 필요가 없고, C# Chapter 09에서 만든 클래스처럼 `new`로 객체를 만들어 씁니다. `Random random = new Random();`은 난수를 만들어 주는 객체 하나를 만들어 `random` 변수에 담는 줄입니다. `using System;`이 맨 위에 있으면 `Console`처럼 바로 쓸 수 있습니다.

객체를 만든 뒤에는 **`Next`** 메서드를 불러 정수 난수를 받습니다. 부르는 방법은 두 가지입니다.

| 부르는 법 | 돌려주는 값 | 예 |
|---|---|---|
| `random.Next(n)` | `0` 이상 `n` 미만의 정수 | `Next(100)`은 `0`부터 `99`까지 |
| `random.Next(a, b)` | `a` 이상 `b` 미만의 정수 | `Next(1, 7)`은 `1`부터 `6`까지 |

두 방법 모두 끝 수는 결과에 들어가지 않는다는 점이 가장 자주 틀리는 곳입니다. 주사위는 1부터 6까지이므로 `Next(1, 6)`이 아니라 `Next(1, 7)`이라고 써야 합니다. `Next(n)`은 14-3에서 확률을 다룰 때 씁니다.

아래 코드를 실행해 주사위를 다섯 번 굴려 보세요. 몇 번 다시 실행해 결과가 바뀌는지도 확인합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Random random = new Random();

        for (int i = 1; i <= 5; i++)
        {
            int dice = random.Next(1, 7);
            Console.WriteLine($"{i}번째 주사위: {dice}");
        }
    }
}
```

**예상 출력** — 숫자는 실행할 때마다 다름

```text
1번째 주사위: 1
2번째 주사위: 4
3번째 주사위: 6
4번째 주사위: 6
5번째 주사위: 3
```

**코드 해석**
- `new Random()`으로 난수를 만들어 주는 객체를 **한 번만** 만들고, 반복문 안에서는 `Next`만 여러 번 부릅니다.
- `random.Next(1, 7)`의 `7`은 결과에 들어가지 않으므로 `1`부터 `6`까지 나옵니다.
- 같은 숫자가 연달아 나와도 이상한 것이 아닙니다. 매번 새로 굴리는 것이므로 앞 결과를 기억하지 않습니다.

### 14-2 시드로 같은 결과 다시 만들기

난수가 매번 다르면 곤란한 순간도 있습니다. 테스트하던 사람이 "3번째 던전에서 적이 벽 속에 생겼다"고 알려 줘도, 다시 실행하면 다른 던전이 나와서 그 상황을 다시 볼 수 없습니다. 친구와 같은 맵으로 기록 경쟁을 하고 싶을 때도 마찬가지입니다.

해결 아이디어는 "난수를 만드는 출발점을 정해 두면 그다음 순서도 정해진다"입니다. 컴퓨터의 난수는 사실 정해진 계산을 이어 가며 만드는 숫자 줄이라서, 첫 숫자만 같으면 뒤의 줄도 똑같이 나옵니다. 이 출발점 숫자를 **시드(seed)**라고 합니다. 씨앗이라는 뜻이고, `new Random(42)`처럼 괄호 안에 정수로 넣습니다. 시드를 넣지 않은 `new Random()`은 실행할 때마다 다른 시드를 알아서 고릅니다.

아래를 실행해 시드가 같은 두 `Random`이 같은 주사위 순서를 내는지 확인해 보세요. 여러 번 실행해도 다섯 줄이 그대로입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Random first = new Random(42);
        Random second = new Random(42);

        for (int i = 1; i <= 5; i++)
        {
            Console.WriteLine($"{first.Next(1, 7)} {second.Next(1, 7)}");
        }
    }
}
```

**예상 출력**

```text
5 5
1 1
1 1
4 4
2 2
```

**코드 해석**
- `first`와 `second`는 서로 다른 객체지만 시드가 `42`로 같아서 같은 숫자 줄을 냅니다.
- 시드를 `43`으로 바꾸면 전혀 다른 순서가 나옵니다. 시드가 비슷하다고 결과가 비슷하지는 않습니다.
- 뒤의 예제는 모두 시드를 넣었으므로, 실행하면 예상 출력과 같은 숫자가 나옵니다.

> **주의:** `Random`을 반복문 안에서 매번 `new Random()`으로 새로 만들지 마세요. 지금의 .NET은 객체마다 다른 시드를 골라 주지만, 옛 .NET Framework처럼 현재 시각으로 시드를 정하는 환경에서는 아주 짧은 시간에 만든 여러 객체의 시드가 같아져 같은 숫자만 나올 수 있습니다. 객체는 하나 만들어 두고 계속 `Next`를 부르는 것이 원칙입니다.

### 14-3 확률을 숫자 범위로 바꾸기

기획서에는 "치명타 확률 30%"처럼 퍼센트로 적힙니다. 이것을 코드로 옮기는 방법은 간단합니다. `random.Next(100)`은 `0`부터 `99`까지 백 개의 수 중 하나를 고르게 돌려줍니다. 그중 `30`보다 작은 수는 `0`부터 `29`까지 정확히 서른 개이므로, `Next(100) < 30`이 참일 확률은 30%입니다. 이렇게 뽑은 수를 **굴림값(roll)**이라고 부르겠습니다.

아래를 실행해 공격 여덟 번 중 치명타가 몇 번 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Random random = new Random(7);
        int criticalChance = 30;

        for (int attack = 1; attack <= 8; attack++)
        {
            int roll = random.Next(100);
            if (roll < criticalChance)
            {
                Console.WriteLine($"{attack}번째 공격: roll={roll} 치명타!");
            }
            else
            {
                Console.WriteLine($"{attack}번째 공격: roll={roll} 보통");
            }
        }
    }
}
```

**예상 출력**

```text
1번째 공격: roll=38 보통
2번째 공격: roll=87 보통
3번째 공격: roll=66 보통
4번째 공격: roll=5 치명타!
5번째 공격: roll=36 보통
6번째 공격: roll=67 보통
7번째 공격: roll=4 치명타!
8번째 공격: roll=95 보통
```

**코드 해석**
- `criticalChance`에 퍼센트 숫자를 그대로 둡니다. 기획이 바뀌면 이 숫자만 고치면 됩니다.
- `roll < criticalChance`는 `<`입니다. `<=`로 쓰면 `0`부터 `30`까지 서른한 개가 되어 31%가 됩니다.
- 여덟 번 중 두 번이면 25%입니다. 30%라고 해서 열 번에 정확히 세 번 나오지는 않습니다. 횟수가 적으면 결과가 들쭉날쭉합니다.

### 14-4 가중치 합으로 뽑기: 드롭 테이블

슬라임을 잡으면 "꽝, 물약, 금화, 전설의 검" 중 하나가 떨어진다고 합시다. 선택지가 둘이면 14-3처럼 한 번 비교하면 되지만, 넷이면 확률을 어떻게 나눌까요? 이렇게 아이템마다 나올 확률을 적은 표를 **드롭 테이블**이라고 합니다.

| 아이템 | 가중치 | 확률 |
|---|---|---|
| 꽝 | 10 | 10 / 20 = 50% |
| 물약 | 6 | 6 / 20 = 30% |
| 금화 | 3 | 3 / 20 = 15% |
| 전설의 검 | 1 | 1 / 20 = 5% |

**가중치**는 "다른 것에 비해 몇 배 잘 나오는가"를 적은 숫자입니다. 퍼센트와 달리 합이 100이 아니어도 됩니다. 가중치를 모두 더한 값을 **가중치 합**이라 하고, 각 확률은 `내 가중치 / 가중치 합`입니다. 새 아이템을 넣을 때 다른 숫자를 고치지 않아도 되는 것이 장점입니다.

뽑는 방법은 길이 20짜리 막대를 아이템마다 가중치만큼 칸을 나눠 칠해 두고, 그 막대 위에 무작위로 점을 찍는 것과 같습니다.

```text
굴림값:  0 1 2 3 4 5 6 7 8 9 | 10 11 12 13 14 15 | 16 17 18 | 19
아이템:  꽝 ................ | 물약 ............ | 금화 .... | 전설의 검
```

코드에서는 `Next(가중치 합)`으로 굴림값을 뽑은 뒤, 앞에서부터 "굴림값이 이 아이템 가중치보다 작은가?"를 묻습니다. 아니면 굴림값에서 그 가중치를 빼고 다음 아이템으로 넘어갑니다. 아래를 실행해 슬라임 여섯 마리의 드롭을 확인해 보세요.

```csharp
using System;

class Program
{
    static int PickIndex(int[] weights, Random random)
    {
        int total = 0;
        for (int i = 0; i < weights.Length; i++)
        {
            total += weights[i];
        }

        int roll = random.Next(total);
        for (int i = 0; i < weights.Length; i++)
        {
            if (roll < weights[i])
            {
                return i;
            }
            roll -= weights[i];
        }
        return weights.Length - 1;
    }

    static void Main()
    {
        string[] items = { "꽝", "물약", "금화", "전설의 검" };
        int[] weights = { 10, 6, 3, 1 };
        Random random = new Random(3);

        for (int monster = 1; monster <= 6; monster++)
        {
            int index = PickIndex(weights, random);
            Console.WriteLine($"{monster}번째 슬라임 드롭: {items[index]}");
        }
    }
}
```

**예상 출력**

```text
1번째 슬라임 드롭: 꽝
2번째 슬라임 드롭: 물약
3번째 슬라임 드롭: 금화
4번째 슬라임 드롭: 꽝
5번째 슬라임 드롭: 물약
6번째 슬라임 드롭: 꽝
```

**코드 해석**
- `items`와 `weights`는 같은 인덱스끼리 짝입니다. `items[1]`이 `"물약"`이고 그 가중치가 `weights[1]`인 `6`입니다.
- `PickIndex`는 아이템 이름이 아니라 **인덱스**를 돌려줍니다. 그래서 같은 메서드를 몬스터 종류마다 다른 표에 다시 쓸 수 있습니다.
- 첫 반복문이 가중치 합 `20`을 구하고, `random.Next(total)`이 `0`부터 `19`까지의 굴림값을 뽑습니다.
- 굴림값이 `13`이라고 해 봅시다. 꽝의 `10`보다 작지 않으므로 `10`을 빼서 `3`이 됩니다. 물약의 `6`보다 작으므로 인덱스 `1`을 돌려줍니다. 위 막대 그림에서 `10~15`가 물약인 것과 같습니다.
- 마지막 `return weights.Length - 1;`은 반복문이 끝까지 돌았을 때를 위한 줄입니다. 굴림값은 항상 가중치 합보다 작으므로 실제로는 반복문 안에서 끝나지만, 메서드가 모든 경우에 값을 돌려줘야 컴파일되므로 둡니다.

### 14-5 1만 번 뽑아 비율 확인하기

여섯 마리만 보면 전설의 검이 한 번도 안 나왔습니다. 그렇다고 코드가 틀렸는지는 알 수 없습니다. 14-3에서 봤듯이 횟수가 적으면 결과가 들쭉날쭉하기 때문입니다. 대신 **아주 많이** 뽑으면 실제 비율이 표의 확률에 가까워집니다. 그래서 드롭 테이블을 만들면 1만 번쯤 뽑아 세어 보는 것이 가장 쉬운 검사입니다.

세는 데는 아이템 개수만큼의 정수 배열 `counts`를 씁니다. 뽑힌 인덱스 칸을 `counts[index]++`로 하나씩 올리면 됩니다. 비율은 `횟수 * 100.0 / 전체 횟수`로 구합니다. `100.0`처럼 소수점을 붙여야 C# Chapter 04의 정수 나눗셈 문제를 피할 수 있습니다. 출력의 `{percent:F1}`은 C# Chapter 02에서 본 대로 소수 첫째 자리까지만 보여 달라는 표시입니다.

아래를 실행해 네 아이템의 비율이 50%, 30%, 15%, 5%에 가까운지 확인해 보세요.

```csharp
using System;

class Program
{
    static int PickIndex(int[] weights, Random random)
    {
        int total = 0;
        for (int i = 0; i < weights.Length; i++)
        {
            total += weights[i];
        }

        int roll = random.Next(total);
        for (int i = 0; i < weights.Length; i++)
        {
            if (roll < weights[i])
            {
                return i;
            }
            roll -= weights[i];
        }
        return weights.Length - 1;
    }

    static void Main()
    {
        string[] items = { "꽝", "물약", "금화", "전설의 검" };
        int[] weights = { 10, 6, 3, 1 };
        int[] counts = new int[items.Length];
        Random random = new Random(2026);
        int tries = 10000;

        int total = 0;
        for (int i = 0; i < weights.Length; i++)
        {
            total += weights[i];
        }

        for (int t = 0; t < tries; t++)
        {
            int index = PickIndex(weights, random);
            counts[index]++;
        }

        for (int i = 0; i < items.Length; i++)
        {
            double percent = counts[i] * 100.0 / tries;
            double expected = weights[i] * 100.0 / total;
            Console.WriteLine($"{items[i]}: {counts[i]}번, {percent:F1}% (기대 {expected:F1}%)");
        }
    }
}
```

**예상 출력**

```text
꽝: 5013번, 50.1% (기대 50.0%)
물약: 3034번, 30.3% (기대 30.0%)
금화: 1450번, 14.5% (기대 15.0%)
전설의 검: 503번, 5.0% (기대 5.0%)
```

**코드 해석**
- `new int[items.Length]`로 만든 `counts`는 칸마다 `0`에서 시작합니다. 네 칸의 합은 항상 `tries`인 `10000`입니다.
- `Main`도 `PickIndex`와 같은 반복문으로 가중치 합 `total`을 구해 `expected`에 씁니다. `20`을 직접 적으면 가중치를 바꿨을 때 기대 비율이 틀리게 나옵니다. 실제 비율과 기대 비율의 차이가 1보다 작으면 뽑기 코드가 맞다고 봐도 됩니다. 1만 번 뽑아도 0.5 정도의 차이는 흔히 생깁니다.
- `tries`를 `100`으로 줄여 실행해 보세요. 비율이 기대값에서 훨씬 멀어집니다. 많이 뽑을수록 확률에 가까워진다는 것을 직접 볼 수 있습니다.
- 가중치 하나를 일부러 `0`으로 바꿔 보는 것도 좋은 검사입니다. 그 아이템이 `0번` 나와야 합니다.

### 14-6 피셔-예이츠 셔플

카드 게임의 덱, 로그라이크의 방 순서, 퀴즈 문제 순서처럼 **이미 있는 것들의 순서만 무작위로 바꾸고** 싶을 때가 있습니다. 매번 아무 카드나 뽑으면 같은 카드가 두 번 나올 수 있으니, 배열을 통째로 섞어 두고 앞에서부터 꺼내 쓰는 편이 편합니다. 이 일을 **셔플(shuffle)**이라고 합니다.

고르게 섞는 표준 방법은 **피셔-예이츠 셔플**입니다. 생각은 이렇습니다. 맨 마지막 칸에 올 카드를 아직 안 정한 칸 전체에서 하나 골라 그 자리와 바꿉니다. 이제 마지막 칸은 정해졌으니 빼고, 그 앞 칸에 올 카드를 남은 칸에서 골라 바꿉니다. 이것을 맨 앞까지 반복합니다. 카드 더미에서 한 장씩 뽑아 뒤에서부터 늘어놓는 것과 같습니다.

```text
[A 2 3 4]  i=3: 0~3 중 j를 골라 3번 칸과 바꿈 → 3번 칸 확정
[A 2 3|4]  i=2: 0~2 중 j를 골라 2번 칸과 바꿈 → 2번 칸 확정
[A 2|3 4]  i=1: 0~1 중 j를 골라 1번 칸과 바꿈 → 1번 칸 확정
[A|2 3 4]  0번 칸은 남은 한 장이므로 저절로 확정
```

두 칸을 바꾸는 **교환(swap)**은 임시 변수 `temp`에 한쪽을 잠시 맡겨 두고 바꿉니다. 아래를 실행해 카드 여덟 장이 섞이는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Shuffle(string[] cards, Random random)
    {
        for (int i = cards.Length - 1; i > 0; i--)
        {
            int j = random.Next(i + 1);
            string temp = cards[i];
            cards[i] = cards[j];
            cards[j] = temp;
        }
    }

    static void Main()
    {
        string[] cards = { "A", "2", "3", "4", "5", "6", "7", "8" };
        Random random = new Random(10);

        Shuffle(cards, random);
        Console.WriteLine(string.Join(" ", cards));

        Shuffle(cards, random);
        Console.WriteLine(string.Join(" ", cards));
    }
}
```

**예상 출력**

```text
2 7 A 3 4 5 6 8
2 A 4 6 8 5 7 3
```

**코드 해석**
- `for (int i = cards.Length - 1; i > 0; i--)`는 마지막 인덱스부터 `1`까지 거꾸로 돕니다. 인덱스 `0`은 마지막에 남은 한 장이라 돌 필요가 없습니다.
- `random.Next(i + 1)`은 `0`부터 `i`까지입니다. 자기 자신 `i`도 뽑힐 수 있어야 "그 카드가 그 자리에 그대로 남는" 경우도 공평하게 생깁니다.
- `temp`에 `cards[i]`를 맡겨 두고, `cards[i]`에 `cards[j]`를 넣고, `cards[j]`에 맡겨 둔 값을 넣습니다. 세 줄 중 하나라도 빠지면 카드 한 장이 사라지고 다른 카드가 두 장이 됩니다.
- 배열은 참조로 넘어가므로 `Shuffle` 안에서 섞은 결과가 `Main`의 `cards`에 그대로 남습니다.
- **`string.Join(" ", cards)`**는 배열의 칸들을 사이에 `" "`를 끼워 한 문자열로 이어 붙입니다. 첫 인자가 사이에 끼울 글자, 둘째 인자가 배열입니다.

### 14-7 잘못된 셔플의 치우침

피셔-예이츠보다 더 쉬워 보이는 방법이 있습니다. "앞에서부터 각 칸을 **배열 전체 중 아무 칸**과 바꾼다"입니다. 실행하면 섞인 것처럼 보이기 때문에 실수로 자주 씁니다. 하지만 이 방법은 어떤 순서가 다른 순서보다 더 잘 나옵니다.

이유는 경우의 수에 있습니다. 카드 세 장 `A B C`를 놓는 순서는 `3 × 2 × 1 = 6`가지입니다. 잘못된 방법은 칸마다 세 칸 중 하나를 고르니 `3 × 3 × 3 = 27`가지 길이 생깁니다. 27은 6으로 나누어떨어지지 않으므로 여섯 순서가 똑같은 횟수로 나올 수 없습니다. 피셔-예이츠는 `3 × 2 × 1 = 6`가지 길이 여섯 순서에 하나씩 대응합니다.

말로만 믿지 말고 세어 봅시다. 아래는 두 방법으로 `A B C`를 6만 번씩 섞고, 나온 순서를 C# Chapter 20의 `Dictionary`로 셉니다. 공평하다면 순서마다 약 1만 번이어야 합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void FisherYates(string[] a, Random random)
    {
        for (int i = a.Length - 1; i > 0; i--)
        {
            int j = random.Next(i + 1);
            string temp = a[i];
            a[i] = a[j];
            a[j] = temp;
        }
    }

    static void WrongShuffle(string[] a, Random random)
    {
        for (int i = 0; i < a.Length; i++)
        {
            int j = random.Next(a.Length);
            string temp = a[i];
            a[i] = a[j];
            a[j] = temp;
        }
    }

    static void Main()
    {
        string[] orders = { "ABC", "ACB", "BAC", "BCA", "CAB", "CBA" };
        Dictionary<string, int> right = new Dictionary<string, int>();
        Dictionary<string, int> wrong = new Dictionary<string, int>();
        foreach (string order in orders)
        {
            right[order] = 0;
            wrong[order] = 0;
        }

        Random random = new Random(1);
        int tries = 60000;
        for (int t = 0; t < tries; t++)
        {
            string[] a = { "A", "B", "C" };
            FisherYates(a, random);
            right[a[0] + a[1] + a[2]]++;

            string[] b = { "A", "B", "C" };
            WrongShuffle(b, random);
            wrong[b[0] + b[1] + b[2]]++;
        }

        Console.WriteLine("순서  피셔-예이츠  잘못된 셔플");
        foreach (string order in orders)
        {
            Console.WriteLine($"{order}   {right[order]}        {wrong[order]}");
        }
    }
}
```

**예상 출력**

```text
순서  피셔-예이츠  잘못된 셔플
ABC   10105        8875
ACB   9839        11248
BAC   10042        10985
BCA   9953        11120
CAB   10036        8842
CBA   10025        8930
```

**코드 해석**
- 두 메서드의 차이는 두 줄뿐입니다. 피셔-예이츠는 뒤에서부터 돌며 `Next(i + 1)`로 **아직 안 정한 칸**만 고르고, 잘못된 셔플은 앞에서부터 돌며 `Next(a.Length)`로 **늘 전체**에서 고릅니다.
- `a[0] + a[1] + a[2]`는 문자열 셋을 이어 붙여 `"BCA"` 같은 키를 만듭니다. 그 키의 횟수를 `++`로 올립니다.
- 피셔-예이츠 열은 모두 1만 근처입니다. 잘못된 셔플 열은 `ACB`, `BAC`, `BCA`가 약 1만 1천 번, 나머지 셋이 약 8천 9백 번으로 갈립니다. 27가지 길 중 5개씩과 4개씩이 나눠 가진 결과입니다.
- 카드가 많아질수록 치우침은 더 복잡해지고 눈으로는 알아채기 어렵습니다. 셔플은 피셔-예이츠 모양을 그대로 외워 쓰는 것이 안전합니다.

| 방법 | 반복 방향 | 바꿀 칸 고르기 | 결과 |
|---|---|---|---|
| 피셔-예이츠 | 뒤에서 앞으로 | `Next(i + 1)` 아직 안 정한 칸만 | 모든 순서가 같은 확률 |
| 잘못된 셔플 | 앞에서 뒤로 | `Next(a.Length)` 늘 전체 | 일부 순서가 더 잘 나옴 |

> **Unity에서는** 난수를 `UnityEngine.Random.Range(최솟값, 최댓값)`으로 받습니다. 정수로 부르면 최댓값이 결과에 들어가지 않는 점이 `Next(a, b)`와 같고, `Random.value`는 `0`부터 `1` 사이 실수를 돌려줍니다. 시드는 `Random.InitState(42)`로 정합니다. `PickIndex`와 `Shuffle`을 Unity 스크립트로 옮길 때는 `Random` 매개변수를 빼고, `random.Next(n)`을 `Random.Range(0, n)`으로 바꾸면 됩니다.

## 연습문제

### 1. 회피 판정

회피 확률 25%인 캐릭터가 공격을 10번 받을 때 회피했는지 출력하세요. 입력은 없고 `new Random(5)`를 씁니다. `1번째: 회피` 또는 `1번째: 맞음` 형태로 10줄을 출력하고, 마지막 줄에 `회피 3번`처럼 회피 횟수를 출력합니다. `random.Next(100)`과 회피 확률 변수 `dodgeChance`를 비교합니다.

```text
1번째: 맞음
2번째: 맞음
3번째: 맞음
4번째: 맞음
5번째: 맞음
6번째: 맞음
7번째: 회피
8번째: 맞음
9번째: 맞음
10번째: 회피
회피 2번
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Random random = new Random(5);
        int dodgeChance = 25;
        int dodgeCount = 0;

        for (int attack = 1; attack <= 10; attack++)
        {
            if (random.Next(100) < dodgeChance)
            {
                Console.WriteLine($"{attack}번째: 회피");
                dodgeCount++;
            }
            else
            {
                Console.WriteLine($"{attack}번째: 맞음");
            }
        }
        Console.WriteLine($"회피 {dodgeCount}번");
    }
}
```

`random.Next(100) < dodgeChance`가 참일 확률이 25%입니다. 회피할 때마다 `dodgeCount++`로 세고, 반복문이 끝난 뒤 한 번 출력합니다.

</details>

### 2. 보물 상자 드롭 테이블

보물 상자 드롭 테이블 `일반 70, 희귀 25, 전설 5`를 만들고 1만 번 열어 비율을 출력하세요. 입력은 없고 시드는 자유입니다. 본문의 `PickIndex`를 그대로 쓰고, 비율은 `{값:F1}`로 출력합니다. 숫자는 시드에 따라 조금씩 다르지만 70%, 25%, 5%에 가까워야 합니다. 아래는 `new Random(2026)`의 결과입니다.

```text
일반: 70.9%
희귀: 24.0%
전설: 5.0%
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int PickIndex(int[] weights, Random random)
    {
        int total = 0;
        for (int i = 0; i < weights.Length; i++)
        {
            total += weights[i];
        }

        int roll = random.Next(total);
        for (int i = 0; i < weights.Length; i++)
        {
            if (roll < weights[i])
            {
                return i;
            }
            roll -= weights[i];
        }
        return weights.Length - 1;
    }

    static void Main()
    {
        string[] items = { "일반", "희귀", "전설" };
        int[] weights = { 70, 25, 5 };
        int[] counts = new int[items.Length];
        Random random = new Random(2026);
        int tries = 10000;

        for (int t = 0; t < tries; t++)
        {
            int index = PickIndex(weights, random);
            counts[index]++;
        }

        for (int i = 0; i < items.Length; i++)
        {
            double percent = counts[i] * 100.0 / tries;
            Console.WriteLine($"{items[i]}: {percent:F1}%");
        }
    }
}
```

14-5 코드에서 `items`와 `weights`만 바꾸고, 기대 비율 출력을 뺐습니다. `PickIndex`는 가중치 합을 스스로 구하므로 표가 바뀌어도 고칠 곳이 없습니다.

</details>

### 3. 이번 주 보상 뽑기

`1`부터 `10`까지 든 정수 배열을 피셔-예이츠로 섞어 앞의 세 개를 "이번 주 보상"으로 출력하세요. 입력은 없고 `new Random(99)`를 씁니다. `이번 주 보상: ? ? ?` 한 줄을 출력하며, 세 숫자는 서로 달라야 합니다. `string[]`이 아니라 `int[]`를 섞도록 `Shuffle`을 고치고, `temp`의 타입도 함께 바꿉니다.

```text
이번 주 보상: 4 3 7
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Shuffle(int[] values, Random random)
    {
        for (int i = values.Length - 1; i > 0; i--)
        {
            int j = random.Next(i + 1);
            int temp = values[i];
            values[i] = values[j];
            values[j] = temp;
        }
    }

    static void Main()
    {
        int[] values = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
        Random random = new Random(99);

        Shuffle(values, random);
        Console.WriteLine($"이번 주 보상: {values[0]} {values[1]} {values[2]}");
    }
}
```

매개변수를 `int[] values`로, 임시 변수를 `int temp`로 바꿨습니다. 셔플은 자리만 바꾸므로 앞의 세 숫자가 겹칠 수 없습니다.

</details>

---

[<< 이전 문서](./13-binary-search-sort.md) / [다음 문서 >>](./15-list-queue.md)

[상위 문서로 돌아가기](./README.md)

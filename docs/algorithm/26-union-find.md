# Chapter 26 서로소 집합

## 학습 목표
- 번호마다 "내 위는 누구인가"를 적은 `parent` 배열로 묶음을 나타내고, `Find`로 대표를 찾아 두 번호가 같은 묶음인지 판정할 수 있다.
- 두 묶음을 대표끼리 이어 합치는 `Union`을 만들고, 대표를 찾으며 지나온 번호를 대표에 바로 붙여 다음 물음을 빠르게 할 수 있다.
- 비용이 작은 연결부터 보면서 서로 다른 묶음을 잇는 것만 골라, 모든 곳을 가장 적은 비용으로 이을 수 있다.

## 본문

### 26-1 같은 묶음인지 묻기

온라인 게임에서 플레이어 6명이 0번부터 5번까지 번호를 받았습니다. 플레이어끼리 동맹을 맺으면 두 사람이 속한 편이 통째로 하나가 됩니다. 0번과 1번이 동맹이고 1번과 3번이 동맹이면, 0번과 3번은 직접 동맹을 맺지 않았어도 같은 편입니다. 게임은 공격이 들어갈 때마다 "이 둘은 같은 편인가"를 물어야 합니다.

이렇게 여럿을 몇 개의 묶음으로 나누되, 한 사람이 두 묶음에 동시에 들지 않는 것을 **서로소 집합**이라고 합니다. 서로소는 겹치는 것이 없다는 뜻입니다. 여기에 필요한 일은 두 가지뿐입니다.

| 할 일 | 뜻 |
|---|---|
| 합치기 | 두 사람이 속한 묶음을 하나로 만든다 |
| 같은 묶음인지 묻기 | 두 사람이 지금 같은 묶음에 있는지 답한다 |

Chapter 24의 방법으로도 답할 수 있습니다. 동맹을 간선으로 보고, 한 사람에서 출발해 DFS로 다른 사람에게 닿는지 보면 됩니다. 하지만 물을 때마다 그래프를 다시 돌아야 합니다. 공격은 1초에도 수십 번 일어나므로 물음 하나가 훨씬 가벼워야 합니다.

가장 먼저 떠오르는 방법은 사람마다 **묶음 번호**를 적어 두는 것입니다. `group[i]`가 i번이 속한 묶음의 번호입니다. 처음에는 모두 혼자이므로 자기 번호를 묶음 번호로 씁니다. 두 사람의 묶음 번호가 같으면 같은 편입니다.

```text
번호     0  1  2  3  4  5
group    0  1  2  3  4  5     처음: 모두 혼자
```

합칠 때는 한쪽 묶음 번호를 가진 사람을 전부 찾아 다른 쪽 번호로 고쳐 씁니다.

```csharp
using System;

class Program
{
    static void Merge(int[] group, int a, int b)
    {
        int from = group[a];
        int to = group[b];
        for (int i = 0; i < group.Length; i++)
        {
            if (group[i] == from)
            {
                group[i] = to;
            }
        }
    }

    static void Main()
    {
        int[] group = { 0, 1, 2, 3, 4, 5 };

        Merge(group, 0, 1);
        Console.WriteLine($"0과 1을 합친 뒤: {string.Join(" ", group)}");
        Merge(group, 2, 3);
        Console.WriteLine($"2와 3을 합친 뒤: {string.Join(" ", group)}");
        Merge(group, 1, 3);
        Console.WriteLine($"1과 3을 합친 뒤: {string.Join(" ", group)}");

        Console.WriteLine($"0과 2는 같은 편인가? {group[0] == group[2]}");
        Console.WriteLine($"0과 4는 같은 편인가? {group[0] == group[4]}");
    }
}
```

**예상 출력**

```text
0과 1을 합친 뒤: 1 1 2 3 4 5
2와 3을 합친 뒤: 1 1 3 3 4 5
1과 3을 합친 뒤: 3 3 3 3 4 5
0과 2는 같은 편인가? True
0과 4는 같은 편인가? False
```

**코드 해석**
- `group[0] == group[2]`는 배열 칸 두 개만 읽습니다. 묻는 일은 사람 수와 상관없이 한 번에 끝나므로 Chapter 02의 O(1)입니다.
- `Merge`는 `from` 번호를 가진 사람이 누구인지 모르므로 배열 전체를 훑습니다. 세 번째 `Merge(group, 1, 3)`은 0번과 1번 두 칸을 고치려고 여섯 칸을 모두 봤습니다. 합치는 일은 O(n)입니다.
- `from`과 `to`를 반복 전에 변수에 담아 둔 것은, 반복 도중 `group[a]`가 바뀌어도 처음 번호로 비교하기 위해서입니다.

플레이어가 10만 명이고 동맹이 10만 번 맺어지면 `Merge`의 반복은 모두 100억 번 돕니다. 묻는 일은 빠른데 합치는 일이 느립니다. 합칠 때 한 칸만 고치는 방법이 필요합니다.

### 26-2 대표를 가리키는 `parent` 배열

묶음 번호를 모두에게 적어 두면 합칠 때 모두를 고쳐야 합니다. 그래서 적는 내용을 바꿉니다. 사람마다 "내 묶음이 무엇인지는 이 사람에게 물어보라"고 **한 사람**만 가리키게 합니다. 가리키는 상대를 **부모**라고 부르고, 배열 이름을 `parent`로 둡니다. `parent[i]`는 i번이 가리키는 사람의 번호입니다.

가리키는 사람이 자기 자신이면, 더 물어볼 곳이 없다는 뜻입니다. 이 사람이 그 묶음의 **대표**입니다. 묶음마다 대표는 한 명입니다.

```text
번호     0  1  2  3  4  5
parent   1  3  3  3  4  5

    3        4    5        3, 4, 5는 자기 자신을 가리키는 대표
   / \
  1   2                    1과 2는 3을 가리킨다
  |
  0                        0은 1을 가리킨다
```

화살표를 따라 위로 올라가면 언젠가 자기 자신을 가리키는 사람에 닿습니다. 0번은 `parent[0]`인 1번으로, 1번은 `parent[1]`인 3번으로 올라가고, 3번은 `parent[3]`이 3이므로 거기서 멈춥니다. 0번의 대표는 3번입니다. 모양이 Chapter 18의 트리와 같은데, 화살표가 부모에서 자식으로 내려가지 않고 자식에서 부모로 올라갑니다. 필요한 일이 "위로 올라가 대표 찾기"뿐이라 자식 목록은 갖고 있을 필요가 없습니다.

두 사람이 같은 묶음인지는 **대표가 같은지**로 판정합니다. 같은 묶음에 속한 사람은 누구에게서 출발해도 같은 대표에 닿기 때문입니다. 대표를 찾는 메서드를 `Find`라고 부릅니다.

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        while (parent[x] != x)
        {
            x = parent[x];
        }
        return x;
    }

    static void Main()
    {
        int[] parent = { 1, 3, 3, 3, 4, 5 };

        for (int i = 0; i < parent.Length; i++)
        {
            Console.WriteLine($"{i}번의 대표: {Find(parent, i)}");
        }

        Console.WriteLine($"0과 2는 같은 편인가? {Find(parent, 0) == Find(parent, 2)}");
        Console.WriteLine($"0과 4는 같은 편인가? {Find(parent, 0) == Find(parent, 4)}");
    }
}
```

**예상 출력**

```text
0번의 대표: 3
1번의 대표: 3
2번의 대표: 3
3번의 대표: 3
4번의 대표: 4
5번의 대표: 5
0과 2는 같은 편인가? True
0과 4는 같은 편인가? False
```

**코드 해석**
- `while (parent[x] != x)`는 "자기 자신을 가리키지 않는 동안"입니다. 그동안 `x = parent[x];`로 한 칸씩 위로 올라갑니다.
- `Find(parent, 0)`은 0 → 1 → 3으로 두 번 올라가 3을 돌려줍니다. `Find(parent, 3)`은 처음부터 `parent[3] == 3`이라 반복에 들어가지 않고 3을 돌려줍니다.
- 0번과 2번은 서로를 가리키지 않지만 둘 다 대표가 3이라 같은 편입니다. `parent[0] == parent[2]`처럼 부모를 비교하면 1과 3이 달라서 틀린 답이 나옵니다. 비교하는 것은 늘 `Find`의 결과입니다.

### 26-3 대표끼리 이어 합치기

처음에는 모두 혼자이므로 모두가 자기 자신을 가리킵니다. `parent[i] = i`로 채우면 묶음 n개가 생깁니다.

두 묶음을 합칠 때는 한쪽이 다른 쪽을 가리키게 하면 됩니다. 이때 누가 누구를 가리키게 할지가 중요합니다. 합치려는 두 사람을 곧바로 이어 보겠습니다.

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        while (parent[x] != x)
        {
            x = parent[x];
        }
        return x;
    }

    static void WrongUnion(int[] parent, int a, int b)
    {
        parent[a] = b;
    }

    static void Main()
    {
        int[] parent = { 0, 1, 2, 3 };

        WrongUnion(parent, 0, 1);
        Console.WriteLine($"0과 1을 합친 뒤: {string.Join(" ", parent)}");
        Console.WriteLine($"0과 1은 같은 편인가? {Find(parent, 0) == Find(parent, 1)}");

        WrongUnion(parent, 0, 2);
        Console.WriteLine($"0과 2를 합친 뒤: {string.Join(" ", parent)}");
        Console.WriteLine($"0과 1은 같은 편인가? {Find(parent, 0) == Find(parent, 1)}");
    }
}
```

**예상 출력**

```text
0과 1을 합친 뒤: 1 1 2 3
0과 1은 같은 편인가? True
0과 2를 합친 뒤: 2 1 2 3
0과 1은 같은 편인가? False
```

0번과 2번을 합쳤더니 0번과 1번의 동맹이 깨졌습니다. 0번은 한 사람만 가리킬 수 있는데, 1번을 가리키던 칸에 2를 덮어썼기 때문입니다. 0번 혼자 2번 쪽으로 옮겨 갔고 1번은 남겨졌습니다.

```text
0과 1을 합친 뒤      0과 2를 합친 뒤

    1    2               1    2
    |                         |
    0                         0        1번이 혼자 남았다
```

옮겨야 하는 것은 0번 한 사람이 아니라 0번이 속한 묶음 전체입니다. 묶음 전체를 한 번에 옮기려면 그 묶음의 **대표**를 옮기면 됩니다. 묶음의 모든 사람은 위로 올라가면 대표에 닿으므로, 대표가 다른 묶음을 가리키게 하면 모두가 그 묶음에 닿습니다. 대표는 자기 자신을 가리키고 있었으니 덮어써도 끊어지는 연결이 없습니다.

합치는 메서드를 `Union`이라고 부릅니다. 순서는 세 단계입니다.

1. `a`의 대표와 `b`의 대표를 `Find`로 찾는다.
2. 두 대표가 같으면 이미 같은 묶음이므로 아무것도 하지 않는다.
3. 다르면 한쪽 대표가 다른 쪽 대표를 가리키게 한다.

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        while (parent[x] != x)
        {
            x = parent[x];
        }
        return x;
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int[] parent = new int[6];
        for (int i = 0; i < parent.Length; i++)
        {
            parent[i] = i;
        }

        Union(parent, 0, 1);
        Console.WriteLine($"0과 1을 합친 뒤: {string.Join(" ", parent)}");
        Union(parent, 0, 2);
        Console.WriteLine($"0과 2를 합친 뒤: {string.Join(" ", parent)}");
        Union(parent, 3, 4);
        Console.WriteLine($"3과 4를 합친 뒤: {string.Join(" ", parent)}");
        Union(parent, 4, 0);
        Console.WriteLine($"4와 0을 합친 뒤: {string.Join(" ", parent)}");
        Union(parent, 1, 3);
        Console.WriteLine($"1과 3을 합친 뒤: {string.Join(" ", parent)}");

        Console.WriteLine($"0과 1은 같은 편인가? {Find(parent, 0) == Find(parent, 1)}");
        Console.WriteLine($"0과 3은 같은 편인가? {Find(parent, 0) == Find(parent, 3)}");
        Console.WriteLine($"0과 5는 같은 편인가? {Find(parent, 0) == Find(parent, 5)}");
    }
}
```

**예상 출력**

```text
0과 1을 합친 뒤: 1 1 2 3 4 5
0과 2를 합친 뒤: 1 2 2 3 4 5
3과 4를 합친 뒤: 1 2 2 4 4 5
4와 0을 합친 뒤: 1 2 2 4 2 5
1과 3을 합친 뒤: 1 2 2 4 2 5
0과 1은 같은 편인가? True
0과 3은 같은 편인가? True
0과 5는 같은 편인가? False
```

**코드 해석**
- `Union(parent, 0, 2)`에서 0번의 대표는 1번입니다. 고쳐 쓴 칸은 `parent[0]`이 아니라 `parent[1]`입니다. 0번은 여전히 1번을 가리키고, 1번이 2번을 가리키게 되어 0번과 1번이 함께 2번 묶음으로 들어갔습니다.
- `Union(parent, 4, 0)`은 4번의 대표 4와 0번의 대표 2를 찾아 `parent[4] = 2`로 이었습니다. 3번은 4번을 가리키고 있었으므로 3번도 따라옵니다.
- `Union(parent, 1, 3)`은 두 대표가 모두 2라서 `return`으로 끝납니다. 배열이 바뀌지 않았습니다. 이 확인을 빼고 `parent[2] = 2`를 해도 여기서는 결과가 같지만, 26-5와 26-6에서는 "이미 같은 묶음이었는가"가 바로 필요한 답이 됩니다.
- 어느 `Union`도 배열 칸을 하나만 고칩니다. 26-1의 `Merge`처럼 전체를 훑지 않습니다.

마지막 상태를 그림으로 그리면 이렇습니다.

```text
번호     0  1  2  3  4  5
parent   1  2  2  4  2  5

      2          5
     / \
    1   4
    |   |
    0   3
```

### 26-4 올라가는 길 줄이기

합치는 일은 한 칸만 고치게 되었습니다. 대신 묻는 일이 `Find` 두 번으로 바뀌었고, `Find`는 대표까지 올라가는 걸음 수만큼 시간이 걸립니다. 합치는 순서가 나쁘면 이 길이 한 줄로 길게 늘어집니다. 8명을 0번과 1번, 0번과 2번, 0번과 3번 순서로 계속 합쳐 보겠습니다. 걸음 수를 세는 `CountSteps`는 `Find`와 같은 반복에 세는 변수만 더한 것입니다.

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        while (parent[x] != x)
        {
            x = parent[x];
        }
        return x;
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static int CountSteps(int[] parent, int x)
    {
        int steps = 0;
        while (parent[x] != x)
        {
            x = parent[x];
            steps++;
        }
        return steps;
    }

    static void Main()
    {
        int[] parent = new int[8];
        for (int i = 0; i < parent.Length; i++)
        {
            parent[i] = i;
        }

        for (int i = 1; i < parent.Length; i++)
        {
            Union(parent, 0, i);
        }

        Console.WriteLine($"parent: {string.Join(" ", parent)}");
        Console.WriteLine($"0번에서 대표까지 걸음 수: {CountSteps(parent, 0)}");
        Console.WriteLine($"6번에서 대표까지 걸음 수: {CountSteps(parent, 6)}");
    }
}
```

**예상 출력**

```text
parent: 1 2 3 4 5 6 7 7
0번에서 대표까지 걸음 수: 7
6번에서 대표까지 걸음 수: 1
```

0 → 1 → 2 → 3 → 4 → 5 → 6 → 7로 한 줄이 되었습니다. `Union(parent, 0, i)`를 부를 때마다 0번의 대표가 새로 온 사람 밑으로 들어갔기 때문입니다. 사람이 n명이면 0번의 `Find`는 n - 1걸음을 올라갑니다. 묻는 일이 다시 O(n)이 되었습니다.

여기서 눈여겨볼 점은, `Find`가 0번에서 7번까지 올라가는 동안 **지나온 사람 모두의 대표를 이미 알게 된다**는 것입니다. 0, 1, 2, 3, 4, 5, 6번의 대표는 모두 7번입니다. 답을 알았으니 이들이 7번을 직접 가리키도록 `parent`를 고쳐 두면, 다음에 누가 물어도 한 걸음에 끝납니다. 누가 누구를 거쳐 대표에 닿는지는 중요하지 않고, 어느 대표에 닿는지만 중요하므로 이렇게 고쳐도 묶음은 그대로입니다.

지나온 칸을 고치려면 대표를 찾은 뒤에 왔던 길을 되돌아가야 합니다. Chapter 05의 재귀가 바로 그런 흐름입니다. 호출이 대표까지 쌓였다가, 값을 돌려주며 돌아오는 길에 칸을 하나씩 고칩니다.

```csharp
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }
```

- `parent[x] == x`이면 `x`가 대표입니다. 이것이 종료 조건입니다.
- 아니면 부모의 대표를 `Find(parent, parent[x])`로 구합니다. 부모의 대표가 곧 `x`의 대표입니다.
- 구한 대표를 `parent[x]`에 적습니다. 이 한 줄이 `x`를 대표에 직접 붙입니다.

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static int CountSteps(int[] parent, int x)
    {
        int steps = 0;
        while (parent[x] != x)
        {
            x = parent[x];
            steps++;
        }
        return steps;
    }

    static void Main()
    {
        int[] parent = { 1, 2, 3, 4, 5, 6, 7, 7 };

        Console.WriteLine($"Find 전: {string.Join(" ", parent)}");
        Console.WriteLine($"0번에서 대표까지 걸음 수: {CountSteps(parent, 0)}");

        Console.WriteLine($"0번의 대표: {Find(parent, 0)}");

        Console.WriteLine($"Find 후: {string.Join(" ", parent)}");
        Console.WriteLine($"0번에서 대표까지 걸음 수: {CountSteps(parent, 0)}");
        Console.WriteLine($"3번에서 대표까지 걸음 수: {CountSteps(parent, 3)}");
    }
}
```

**예상 출력**

```text
Find 전: 1 2 3 4 5 6 7 7
0번에서 대표까지 걸음 수: 7
0번의 대표: 7
Find 후: 7 7 7 7 7 7 7 7
0번에서 대표까지 걸음 수: 1
3번에서 대표까지 걸음 수: 1
```

**코드 해석**
- `Find(parent, 0)`은 `Find(parent, 1)`, `Find(parent, 2)`로 이어져 `Find(parent, 7)`에서 7을 돌려줍니다. 돌아오는 길에 `parent[6] = 7`, `parent[5] = 7`의 순서로 `parent[0] = 7`까지 적습니다.
- `Find`를 한 번 불렀을 뿐인데 0번뿐 아니라 길 위에 있던 3번도 한 걸음이 되었습니다.
- 처음 한 번은 여전히 일곱 걸음을 올라갑니다. 줄어드는 것은 그다음부터입니다. `Find`를 부를수록 길이 짧아지므로, 여러 번 묻고 합치는 동안 `Find` 한 번에 드는 걸음은 평균으로 보면 몇 걸음 안쪽에 머뭅니다.

이제부터 `Find`는 이 재귀 모양을 씁니다. `Union`은 고칠 것이 없습니다. `Union`이 안에서 `Find`를 부르므로 합칠 때도 길이 함께 줄어듭니다.

```text
Find 전                        Find 후

7                                      7
|                              / / / / \ \ \
6                             0 1 2 3   4 5 6
|
5
|
…
|
0
```

### 26-5 묶음 수 세기와 필요 없는 연결 찾기

던전을 자동으로 만드는 게임을 생각해 봅니다. 방 6개를 먼저 놓고, 방과 방 사이에 통로를 하나씩 뚫습니다. 통로를 뚫을 때마다 알고 싶은 것이 둘 있습니다.

- 이 통로가 없어도 두 방은 이미 오갈 수 있었는가
- 지금 던전은 서로 오갈 수 없는 덩어리 몇 개로 나뉘어 있는가

방을 사람으로, 통로를 동맹으로 바꿔 읽으면 26-3과 같은 일입니다. 통로 양 끝 방의 대표가 이미 같다면, 두 방은 다른 통로들을 거쳐 이어져 있다는 뜻입니다. 이 통로는 없어도 됩니다. 대표가 다르면 이 통로가 덩어리 둘을 하나로 만들고, 덩어리 수는 정확히 1 줄어듭니다. 처음에 덩어리는 방의 수만큼 있습니다.

통로 하나는 양 끝 방 번호 두 개입니다. i번째 통로의 한쪽 끝을 `linkA[i]`, 반대쪽 끝을 `linkB[i]`에 적었습니다.

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int roomCount = 6;
        int[] linkA = { 0, 2, 1, 0, 4, 3 };
        int[] linkB = { 1, 3, 2, 3, 5, 1 };

        int[] parent = new int[roomCount];
        for (int i = 0; i < roomCount; i++)
        {
            parent[i] = i;
        }

        int groups = roomCount;
        for (int i = 0; i < linkA.Length; i++)
        {
            int a = linkA[i];
            int b = linkB[i];
            if (Find(parent, a) == Find(parent, b))
            {
                Console.WriteLine($"{a}-{b} 통로: 이미 이어져 있음");
                continue;
            }
            Union(parent, a, b);
            groups--;
            Console.WriteLine($"{a}-{b} 통로: 덩어리 둘을 이음, 남은 덩어리 {groups}");
        }

        Console.WriteLine($"덩어리 수: {groups}");
    }
}
```

**예상 출력**

```text
0-1 통로: 덩어리 둘을 이음, 남은 덩어리 5
2-3 통로: 덩어리 둘을 이음, 남은 덩어리 4
1-2 통로: 덩어리 둘을 이음, 남은 덩어리 3
0-3 통로: 이미 이어져 있음
4-5 통로: 덩어리 둘을 이음, 남은 덩어리 2
3-1 통로: 이미 이어져 있음
덩어리 수: 2
```

**코드 해석**
- `0-3` 통로를 볼 때 0번 방과 3번 방은 0-1, 1-2, 2-3 통로로 이미 이어져 있습니다. `Find` 두 번으로 그 사실을 알아냅니다. DFS로 길을 따라가 보지 않았습니다.
- `groups--`는 `Union`이 실제로 두 덩어리를 이었을 때만 실행됩니다. 이미 이어진 통로는 위의 `continue`에서 걸러졌습니다.
- 마지막 덩어리 2개는 방 0, 1, 2, 3과 방 4, 5입니다. `groups`가 1이 되면 모든 방이 이어진 것입니다.

Chapter 24에서는 그래프가 다 만들어진 뒤에 DFS로 덩어리를 셌습니다. 여기서는 간선이 하나씩 **추가되는 도중에** 그때그때 답합니다. 통로가 새로 생길 때마다 DFS를 처음부터 다시 돌리지 않아도 됩니다. 반대로 통로를 **없애는** 일은 `parent` 배열로 할 수 없습니다. 대표를 한 번 다른 대표에 이으면 원래 누가 어느 묶음이었는지 남지 않기 때문입니다. 합치기만 있고 떼어 내기가 없는 곳에 맞는 도구입니다.

### 26-6 가장 적은 비용으로 전부 잇기

방 5개짜리 던전에 통로 후보가 7개 있고, 후보마다 파는 비용이 다릅니다. 모든 방을 서로 오갈 수 있게 하되 비용의 합을 가장 작게 하고 싶습니다. 방끼리 직접 이어져 있지 않아도, 다른 방을 거쳐 갈 수 있으면 이어진 것으로 칩니다.

```text
통로 후보 (방-방: 비용)

0-1: 4      1-3: 6      3-4: 1
0-2: 3      2-3: 5
1-2: 2      2-4: 7
```

먼저 통로가 몇 개 필요한지부터 봅니다. 26-5에서 덩어리 둘을 잇는 통로 하나가 덩어리 수를 1 줄였습니다. 방이 5개면 덩어리 5개에서 시작해 1개가 되어야 하므로 그런 통로가 정확히 4개 필요합니다. 방이 n개면 n - 1개입니다. 이미 이어진 두 방을 잇는 통로는 덩어리 수를 줄이지 못하고 비용만 늘립니다. 그런 통로는 하나도 고르지 않아야 합니다.

그러면 고를 통로는 "서로 다른 덩어리를 잇는 통로" 4개이고, 남은 일은 그중 싼 것을 고르는 것입니다. Chapter 22의 탐욕법대로 해 봅니다.

1. 통로 후보를 비용이 작은 순서로 정렬한다.
2. 앞에서부터 하나씩 본다. 양 끝 방이 이미 같은 덩어리면 건너뛴다.
3. 다른 덩어리면 그 통로를 고르고 두 덩어리를 합친다.
4. 고른 통로가 n - 1개가 되면 끝낸다.

"이미 같은 덩어리인가"를 통로마다 물어야 하고, 고를 때마다 덩어리를 합쳐야 합니다. `Find`와 `Union`이 딱 그 두 가지 일을 합니다.

| 순서 | 통로 | 비용 | 양 끝의 덩어리 | 결정 | 고른 뒤 덩어리 |
|---|---|---|---|---|---|
| 1 | 3-4 | 1 | 다름 | 고름 | {0} {1} {2} {3, 4} |
| 2 | 1-2 | 2 | 다름 | 고름 | {0} {1, 2} {3, 4} |
| 3 | 0-2 | 3 | 다름 | 고름 | {0, 1, 2} {3, 4} |
| 4 | 0-1 | 4 | 같음 | 건너뜀 | {0, 1, 2} {3, 4} |
| 5 | 2-3 | 5 | 다름 | 고름 | {0, 1, 2, 3, 4} |

네 번째 통로 0-1은 비용이 4로 다섯 번째보다 싸지만 고르지 않습니다. 0번 방과 1번 방은 2번 방을 거쳐 이미 오갈 수 있기 때문입니다. 다섯 번째 통로를 고르면 통로가 4개가 되어 끝납니다. 비용의 합은 1 + 2 + 3 + 5 = 11입니다.

Chapter 22에서 탐욕법은 통하는 문제와 틀리는 문제가 따로 있다고 했습니다. 이 방법이 통하는 이유는 이렇습니다. 지금 보는 통로가 서로 다른 두 덩어리 A와 B를 잇는다고 합시다. 비용이 작은 순서로 보고 있으므로, A에서 바깥으로 나가는 통로 가운데 아직 안 본 것은 모두 이 통로보다 비싸거나 같습니다. 모든 방을 이으려면 A에서 바깥으로 나가는 통로가 언젠가 적어도 하나는 있어야 합니다. 이 통로를 고르지 않은 답이 있다면, 그 답에서 A와 바깥을 잇는 통로 하나를 빼고 이 통로를 넣어도 전체는 여전히 이어져 있고 비용은 늘지 않습니다. 싼 통로를 지금 골라서 손해 볼 일이 없습니다.

통로 하나는 방 번호 둘과 비용, 값 셋이 함께 다닙니다. C# Chapter 15-1의 `struct`로 묶어 `Edge`라는 타입을 만듭니다. 정렬은 C# Chapter 19-8의 방법으로 `Array.Sort`에 "비용끼리 비교한다"는 람다를 넘깁니다.

```csharp
using System;

struct Edge
{
    public int A;
    public int B;
    public int Cost;

    public Edge(int a, int b, int cost)
    {
        A = a;
        B = b;
        Cost = cost;
    }
}

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int roomCount = 5;
        Edge[] edges =
        {
            new Edge(0, 1, 4),
            new Edge(0, 2, 3),
            new Edge(1, 2, 2),
            new Edge(1, 3, 6),
            new Edge(2, 3, 5),
            new Edge(3, 4, 1),
            new Edge(2, 4, 7)
        };

        Array.Sort(edges, (x, y) => x.Cost.CompareTo(y.Cost));

        int[] parent = new int[roomCount];
        for (int i = 0; i < roomCount; i++)
        {
            parent[i] = i;
        }

        int picked = 0;
        int total = 0;
        foreach (Edge e in edges)
        {
            if (picked == roomCount - 1)
            {
                break;
            }
            if (Find(parent, e.A) == Find(parent, e.B))
            {
                Console.WriteLine($"{e.A}-{e.B} 통로(비용 {e.Cost}): 건너뜀");
                continue;
            }
            Union(parent, e.A, e.B);
            picked++;
            total += e.Cost;
            Console.WriteLine($"{e.A}-{e.B} 통로(비용 {e.Cost}): 고름");
        }

        Console.WriteLine($"고른 통로 {picked}개, 비용 합계 {total}");
    }
}
```

**예상 출력**

```text
3-4 통로(비용 1): 고름
1-2 통로(비용 2): 고름
0-2 통로(비용 3): 고름
0-1 통로(비용 4): 건너뜀
2-3 통로(비용 5): 고름
고른 통로 4개, 비용 합계 11
```

**코드 해석**
- `Array.Sort(edges, (x, y) => x.Cost.CompareTo(y.Cost));`가 통로를 비용이 작은 순서로 다시 늘어놓습니다. `x.Cost`가 작으면 음수가 나와 `x`가 앞에 옵니다.
- `Find(parent, e.A) == Find(parent, e.B)`가 표의 "양 끝의 덩어리" 칸입니다. 같으면 `continue`로 다음 통로로 넘어갑니다.
- `picked == roomCount - 1`이면 모든 방이 이어졌으므로 `break`로 끝냅니다. 비용 6과 7인 통로는 보지도 않았습니다. 이 확인이 없어도 남은 통로는 모두 "같은 덩어리"로 건너뛰게 되어 답은 같습니다.
- 반복이 끝났는데 `picked`가 `roomCount - 1`보다 작다면, 후보를 다 써도 이을 수 없는 방이 있다는 뜻입니다.

건너뛸지 판정하는 일을 `Find` 대신 DFS로 할 수도 있습니다. 그러면 통로 하나를 볼 때마다 지금까지 고른 통로로 그래프를 돌아야 해서, 통로가 많아질수록 느려집니다. `Find`는 26-4에서 길을 줄여 두었으므로 통로 하나에 몇 걸음이면 됩니다. 전체에서 가장 오래 걸리는 부분은 맨 앞의 정렬입니다.

### 26-7 간선이 배열의 배열로 주어질 때

통로 목록을 `struct` 대신 **배열의 배열**로 받는 경우도 많습니다. `int[]`가 정수 여러 개를 담는 배열이듯, `int[][]`는 `int[]` 여러 개를 담는 배열입니다. 칸 하나하나가 따로 만든 `int[]` 배열입니다. C# Chapter 07-16의 2차원 배열 `int[,]`와는 다른 타입이고, 칸을 고를 때 `links[i, 2]`가 아니라 `links[i][2]`로 대괄호를 두 번 씁니다.

```text
int[][] links

links[0] → { 0, 1, 4 }      links[0][0]은 0, links[0][1]은 1, links[0][2]는 4
links[1] → { 0, 2, 3 }
links[2] → { 1, 2, 2 }
```

`links[i]`가 통로 하나이고, 그 안의 0번 칸과 1번 칸이 양 끝 방 번호, 2번 칸이 비용이라고 약속하면 `Edge`와 같은 내용을 담을 수 있습니다. `links.Length`는 통로의 수입니다. 정렬할 때는 람다가 받는 `x`와 `y`가 각각 `int[]` 하나이므로 `x[2]`와 `y[2]`를 비교합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[][] links =
        {
            new int[] { 0, 1, 4 },
            new int[] { 0, 2, 3 },
            new int[] { 1, 2, 2 },
            new int[] { 3, 4, 1 }
        };

        Console.WriteLine($"통로 수: {links.Length}");
        Console.WriteLine($"첫 통로: {links[0][0]}번 방과 {links[0][1]}번 방, 비용 {links[0][2]}");

        Array.Sort(links, (x, y) => x[2].CompareTo(y[2]));

        foreach (int[] link in links)
        {
            Console.WriteLine($"{link[0]}-{link[1]} 비용 {link[2]}");
        }
    }
}
```

**예상 출력**

```text
통로 수: 4
첫 통로: 0번 방과 1번 방, 비용 4
3-4 비용 1
1-2 비용 2
0-2 비용 3
0-1 비용 4
```

**코드 해석**
- `new int[] { 0, 1, 4 }`가 칸 하나에 들어갈 배열을 만듭니다. `links`에는 이런 배열이 4개 들어 있습니다.
- `foreach (int[] link in links)`에서 `link`는 통로 하나인 `int[]`입니다. 26-6의 `e.A`, `e.B`, `e.Cost` 자리에 `link[0]`, `link[1]`, `link[2]`를 쓰면 같은 코드가 됩니다.
- `Array.Sort`는 `links` 안의 순서를 직접 바꿉니다. 정렬 뒤에 `links[0]`은 처음의 `{ 0, 1, 4 }`가 아니라 `{ 3, 4, 1 }`입니다.

### 26-8 프로그래머스에서 풀어 보기

- 섬 연결하기: https://school.programmers.co.kr/learn/courses/30/lessons/42861
  26-6의 생각을 씁니다. 비용이 작은 연결부터 보면서 `Find`로 대표가 다른 것만 골라 `Union`으로 합치고 비용을 더합니다. 입력은 2차원 배열 `int[,]`로 들어옵니다. 2차원 배열은 행 단위로 정렬할 수 없으므로, 행마다 26-6의 `Edge`에 옮겨 담아 정렬합니다.

## 연습문제

### 1. 같은 편인지 답하기

플레이어 8명이 0번부터 7번까지 있습니다. 아래 순서로 동맹을 맺은 뒤, 질문마다 두 플레이어가 같은 편인지 `True` 또는 `False`로 출력하세요. `parent` 배열과 `Find`, `Union`을 씁니다.

```text
동맹: 0-1, 2-3, 4-5, 1-3, 6-7
질문: 0-2, 0-4, 5-4, 6-0, 3-0
```

**예상 출력**

```text
0-2: True
0-4: False
5-4: True
6-0: False
3-0: True
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int[] allyA = { 0, 2, 4, 1, 6 };
        int[] allyB = { 1, 3, 5, 3, 7 };
        int[] askA = { 0, 0, 5, 6, 3 };
        int[] askB = { 2, 4, 4, 0, 0 };

        int[] parent = new int[8];
        for (int i = 0; i < parent.Length; i++)
        {
            parent[i] = i;
        }

        for (int i = 0; i < allyA.Length; i++)
        {
            Union(parent, allyA[i], allyB[i]);
        }

        for (int i = 0; i < askA.Length; i++)
        {
            bool same = Find(parent, askA[i]) == Find(parent, askB[i]);
            Console.WriteLine($"{askA[i]}-{askB[i]}: {same}");
        }
    }
}
```

동맹을 모두 `Union`으로 합친 다음, 질문마다 `Find` 결과 두 개를 비교합니다. 0번과 2번은 직접 동맹을 맺지 않았지만 0-1, 1-3, 2-3 동맹으로 같은 대표에 닿습니다.

</details>

### 2. 묶음 수와 가장 큰 묶음

플레이어 10명이 0번부터 9번까지 있고, 아래 순서로 동맹을 맺었습니다. 편이 모두 몇 개인지, 가장 큰 편은 몇 명인지 출력하세요.

```text
동맹: 0-1, 1-2, 3-4, 5-6, 6-7, 7-8, 2-0
```

**예상 출력**

```text
편의 수: 4
가장 큰 편의 인원: 4
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int[] allyA = { 0, 1, 3, 5, 6, 7, 2 };
        int[] allyB = { 1, 2, 4, 6, 7, 8, 0 };

        int[] parent = new int[10];
        for (int i = 0; i < parent.Length; i++)
        {
            parent[i] = i;
        }

        for (int i = 0; i < allyA.Length; i++)
        {
            Union(parent, allyA[i], allyB[i]);
        }

        int[] size = new int[parent.Length];
        for (int i = 0; i < parent.Length; i++)
        {
            size[Find(parent, i)]++;
        }

        int groups = 0;
        int largest = 0;
        for (int i = 0; i < size.Length; i++)
        {
            if (size[i] > 0)
            {
                groups++;
            }
            if (size[i] > largest)
            {
                largest = size[i];
            }
        }

        Console.WriteLine($"편의 수: {groups}");
        Console.WriteLine($"가장 큰 편의 인원: {largest}");
    }
}
```

`size[Find(parent, i)]++`가 사람마다 자기 대표의 칸을 1 올립니다. 대표가 아닌 번호의 칸은 0으로 남으므로, 0보다 큰 칸의 수가 편의 수이고 가장 큰 값이 가장 큰 편의 인원입니다. `parent[i]`가 아니라 `Find(parent, i)`로 세어야 합니다. `parent[i]`는 대표가 아니라 바로 위 사람일 수 있습니다. 편은 {0, 1, 2}, {3, 4}, {5, 6, 7, 8}, {9}입니다. 마지막 동맹 2-0은 이미 같은 편이라 아무것도 바꾸지 않습니다.

</details>

### 3. 모든 방이 처음 이어지는 순간

방 6개가 0번부터 5번까지 있고, 통로가 아래 순서로 하나씩 뚫립니다. 몇 번째 통로를 뚫었을 때 모든 방이 처음으로 이어지는지 출력하세요. 끝까지 이어지지 않으면 `끝까지 이어지지 않습니다.`를 출력합니다.

```text
통로: 0-1, 1-2, 0-2, 3-4, 4-5, 3-5, 2-3, 0-5
```

**예상 출력**

```text
7번째 통로에서 모든 방이 이어집니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int roomCount = 6;
        int[] linkA = { 0, 1, 0, 3, 4, 3, 2, 0 };
        int[] linkB = { 1, 2, 2, 4, 5, 5, 3, 5 };

        int[] parent = new int[roomCount];
        for (int i = 0; i < roomCount; i++)
        {
            parent[i] = i;
        }

        int groups = roomCount;
        int answer = -1;
        for (int i = 0; i < linkA.Length; i++)
        {
            if (Find(parent, linkA[i]) != Find(parent, linkB[i]))
            {
                Union(parent, linkA[i], linkB[i]);
                groups--;
            }
            if (groups == 1)
            {
                answer = i + 1;
                break;
            }
        }

        if (answer == -1)
        {
            Console.WriteLine("끝까지 이어지지 않습니다.");
        }
        else
        {
            Console.WriteLine($"{answer}번째 통로에서 모든 방이 이어집니다.");
        }
    }
}
```

26-5처럼 덩어리 수를 방의 수에서 시작해, 서로 다른 덩어리를 잇는 통로를 만날 때만 1 줄입니다. 세 번째 통로 0-2와 여섯 번째 통로 3-5는 이미 이어진 방을 잇기 때문에 덩어리 수가 줄지 않습니다. 일곱 번째 통로 2-3이 남은 두 덩어리를 이어 `groups`가 1이 됩니다. 배열 번호는 0부터라서 `i + 1`이 "몇 번째"입니다.

</details>

### 4. 이미 뚫린 통로가 있을 때

방 6개가 0번부터 5번까지 있습니다. 통로 0-1과 3-4는 이미 뚫려 있어 비용이 들지 않습니다. 아래 후보 가운데 몇 개를 더 파서 모든 방을 잇되, 추가 비용의 합이 가장 작게 하세요. 새로 파는 통로의 수와 추가 비용을 출력합니다.

```text
후보 (방-방: 비용)

1-2: 4      4-5: 2      0-3: 7
0-2: 3      3-5: 1
2-3: 6      1-4: 5
```

**예상 출력**

```text
새로 파는 통로 3개, 추가 비용 9
```

<details><summary>정답</summary>

```csharp
using System;

struct Edge
{
    public int A;
    public int B;
    public int Cost;

    public Edge(int a, int b, int cost)
    {
        A = a;
        B = b;
        Cost = cost;
    }
}

class Program
{
    static int Find(int[] parent, int x)
    {
        if (parent[x] == x)
        {
            return x;
        }
        parent[x] = Find(parent, parent[x]);
        return parent[x];
    }

    static void Union(int[] parent, int a, int b)
    {
        int rootA = Find(parent, a);
        int rootB = Find(parent, b);
        if (rootA == rootB)
        {
            return;
        }
        parent[rootA] = rootB;
    }

    static void Main()
    {
        int roomCount = 6;
        Edge[] edges =
        {
            new Edge(1, 2, 4),
            new Edge(0, 2, 3),
            new Edge(2, 3, 6),
            new Edge(4, 5, 2),
            new Edge(3, 5, 1),
            new Edge(1, 4, 5),
            new Edge(0, 3, 7)
        };

        int[] parent = new int[roomCount];
        for (int i = 0; i < roomCount; i++)
        {
            parent[i] = i;
        }

        Union(parent, 0, 1);
        Union(parent, 3, 4);

        Array.Sort(edges, (x, y) => x.Cost.CompareTo(y.Cost));

        int picked = 0;
        int total = 0;
        foreach (Edge e in edges)
        {
            if (Find(parent, e.A) == Find(parent, e.B))
            {
                continue;
            }
            Union(parent, e.A, e.B);
            picked++;
            total += e.Cost;
        }

        Console.WriteLine($"새로 파는 통로 {picked}개, 추가 비용 {total}");
    }
}
```

이미 뚫린 통로는 후보를 보기 전에 먼저 `Union`으로 합쳐 둡니다. 그러면 덩어리가 {0, 1}, {2}, {3, 4}, {5} 네 개에서 시작하고, 나머지는 26-6과 같습니다. 비용 순으로 3-5(1)를 고르고, 4-5(2)는 3번과 4번이 이미 이어져 있어 건너뜁니다. 0-2(3)를 고르고, 1-2(4)는 건너뛰고, 1-4(5)를 고르면 모든 방이 이어집니다. 1 + 3 + 5 = 9입니다. 처음 덩어리가 4개였으므로 새 통로는 3개면 됩니다.

</details>

---

[<< 이전 문서](./25-bfs-shortest-path.md) / ...

[상위 문서로 돌아가기](./README.md)

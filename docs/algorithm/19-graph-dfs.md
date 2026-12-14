# Chapter 19 그래프와 DFS

## 학습 목표
- 점과 연결로 이루어진 그래프를 간선 목록, 인접 리스트, 인접 행렬로 저장하고 서로 바꿀 수 있다.
- 방문 표시를 남기는 재귀 DFS로 한 정점에서 갈 수 있는 모든 정점을 방문하고, 이어진 덩어리의 수와 크기를 셀 수 있다.
- 간선 하나를 끊어 보거나 간선에 방향을 두어, 같은 DFS로 다른 질문에 답할 수 있다.
- 막힌 길에서 표시를 지우고 되돌아가 다른 길을 시험하는 DFS를 만들 수 있다.

## 본문

### 19-1 그래프: 정점과 간선

던전 지도가 있습니다. 방이 여섯 개 있고 몇몇 방 사이에 통로가 있습니다.

```text
 [0 입구] ───── [1 복도] ───── [3 연못]
     │                            │
 [2 창고] ───── [4 보물방] ──── [5 보스방]
```

이 지도에서 중요한 것은 두 가지뿐입니다. 어떤 방들이 있는가, 그리고 어느 방과 어느 방이 통로로 이어져 있는가입니다. 방이 지도의 어디에 그려져 있는지, 통로가 얼마나 긴지는 적혀 있지 않습니다. 이렇게 점들과 점 사이의 연결만으로 이루어진 구조를 **그래프**라고 합니다. 점 하나는 **정점**, 연결 하나는 **간선**이라고 부릅니다. 여기서는 방이 정점이고 통로가 간선입니다. 위 그래프는 정점이 6개, 간선이 6개입니다.

그래프는 Chapter 13의 트리보다 넓은 말입니다. 트리는 루트에서 어떤 노드로 가는 길이 하나뿐이었습니다. 위 던전에서는 입구에서 보스방으로 가는 길이 둘입니다. 복도와 연못을 지나도 되고, 창고와 보물방을 지나도 됩니다. 길이 다시 만나 한 바퀴 도는 고리가 생기므로 트리가 아닙니다. 트리는 고리가 없고 모두 이어져 있는 특별한 모양의 그래프입니다.

게임에는 그래프로 볼 수 있는 것이 많습니다.

| 게임 속 대상 | 정점 | 간선 |
|---|---|---|
| 던전 | 방 | 통로 |
| 월드맵 | 마을 | 길, 포털 |
| 스킬 트리 | 스킬 | "이것을 배워야 저것을 배운다" |
| 친구 목록 | 플레이어 | 친구 관계 |
| Chapter 03의 격자 맵 | 칸 | 위·아래·왼쪽·오른쪽으로 붙은 칸 |

어떤 문제를 그래프로 풀려면 먼저 "무엇이 정점이고 무엇이 간선인가"를 정합니다.

### 19-2 간선 목록을 인접 리스트로

그래프를 글로 적는 가장 쉬운 방법은 통로를 하나씩 나열하는 것입니다. "0번과 1번이 이어짐, 0번과 2번이 이어짐"처럼 적습니다. 이것을 **간선 목록**이라고 합니다.

간선 하나는 정점 번호 두 개이므로 칸이 2개인 `int` 배열에 담을 수 있습니다. 간선이 여러 개이므로 그런 배열을 다시 배열에 담습니다. C#에서는 타입을 `int[][]`로 적습니다. "`int[]`를 칸으로 갖는 배열"이라는 뜻입니다. C# Chapter 07의 2차원 배열 `int[,]`와 달리 칸마다 배열이 따로 하나씩 들어 있어서, `edges[i]`가 `i`번째 간선 배열이고 `edges[i][0]`과 `edges[i][1]`이 그 간선의 두 정점입니다.

간선 목록만으로 "입구와 바로 이어진 방은 어디인가"에 답해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

        int[][] edges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 1, 3 },
            new int[] { 2, 4 },
            new int[] { 3, 5 },
            new int[] { 4, 5 },
        };

        int room = 0;
        int looked = 0;
        Console.Write($"{names[room]}의 이웃: ");
        for (int i = 0; i < edges.Length; i++)
        {
            looked++;
            if (edges[i][0] == room)
            {
                Console.Write(names[edges[i][1]] + " ");
            }
            else if (edges[i][1] == room)
            {
                Console.Write(names[edges[i][0]] + " ");
            }
        }
        Console.WriteLine();
        Console.WriteLine($"살펴본 간선: {looked}개");
    }
}
```

**예상 출력**

```text
입구의 이웃: 복도 창고 
살펴본 간선: 6개
```

**코드 해석**
- `new int[] { 0, 1 }`이 간선 하나입니다. `edges`에는 이런 배열이 6개 들어 있고 `edges.Length`는 간선 수 6입니다.
- 통로는 양쪽으로 다닐 수 있으므로 `{ 0, 1 }`은 "0에서 1로"와 "1에서 0으로"를 모두 뜻합니다. 그래서 찾는 방이 앞 칸에 있는지와 뒤 칸에 있는지를 둘 다 봅니다.
- 이웃은 둘뿐인데 간선 6개를 모두 살펴보았습니다. 간선 목록에는 "0번 방의 통로만 모아 둔 곳"이 없기 때문입니다.

탐색은 "지금 방의 이웃은 어디인가"를 방마다 묻습니다. 물을 때마다 간선을 전부 훑으면 간선이 수만 개인 지도에서는 너무 느립니다. 그래서 탐색을 시작하기 전에 간선 목록을 한 번만 훑어 **정점마다 이웃 목록**을 만들어 둡니다. 0번 방의 목록에는 `1, 2`, 1번 방의 목록에는 `0, 3`이 들어갑니다. 이것을 **인접 리스트**라고 합니다. 인접은 "바로 붙어 있다"는 뜻입니다.

```text
0 입구   → 1, 2
1 복도   → 0, 3
2 창고   → 0, 4
3 연못   → 1, 5
4 보물방 → 2, 5
5 보스방 → 3, 4
```

방마다 이웃 수가 다르고 간선을 읽으면서 하나씩 늘어나므로, 이웃 목록은 Chapter 07의 동적 배열인 `List<int>`가 알맞습니다. `List<T>`는 C# Chapter 18의 18-11에서 배운 타입입니다. 방 번호마다 리스트가 하나씩 필요하므로 `List<int>`를 칸으로 갖는 배열 `List<int>[]`를 만듭니다. 아래를 실행해 방마다 이웃이 맞게 저장되었는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            int a = edge[0];
            int b = edge[1];
            graph[a].Add(b);
            graph[b].Add(a);
        }
        return graph;
    }

    static void Main()
    {
        string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

        int[][] edges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 1, 3 },
            new int[] { 2, 4 },
            new int[] { 3, 5 },
            new int[] { 4, 5 },
        };

        List<int>[] graph = BuildGraph(names.Length, edges);

        for (int i = 0; i < graph.Length; i++)
        {
            Console.Write($"{i} {names[i]}: ");
            foreach (int next in graph[i])
            {
                Console.Write(names[next] + " ");
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
0 입구: 복도 창고 
1 복도: 입구 연못 
2 창고: 입구 보물방 
3 연못: 복도 보스방 
4 보물방: 창고 보스방 
5 보스방: 연못 보물방 
```

**코드 해석**
- `new List<int>[count]`는 리스트를 담을 **칸**만 만듭니다. 칸은 처음에 `null`이므로 `for`로 칸마다 `new List<int>()`를 넣어야 `Add`할 수 있습니다.
- 간선 하나를 읽을 때 `graph[a].Add(b)`와 `graph[b].Add(a)`를 함께 합니다. 통로가 양쪽으로 통하므로 두 방의 목록에 서로를 넣습니다.
- 간선 목록은 `BuildGraph`에서 한 번만 훑습니다. 그 뒤로 `graph[i]`를 보면 `i`번 방의 이웃만 바로 나옵니다.
- 방 이름은 `names` 배열에 따로 두고 그래프에는 번호만 저장합니다. 출력할 때 `names[next]`로 번호를 이름으로 바꿉니다.

정점 번호가 0이 아니라 **1부터** 매겨진 자료도 많습니다. 정점이 `n`개이고 번호가 1부터 `n`까지라면 `new List<int>[n + 1]`처럼 칸을 하나 더 만들고 0번 칸을 비워 둡니다. 번호에서 매번 1을 빼는 것보다 실수가 적습니다. 이때 칸을 채우는 `for`와 정점을 도는 `for`는 `i = 1`부터 `i <= n`까지 돕니다.

### 19-3 인접 행렬

그래프를 저장하는 방법이 하나 더 있습니다. 정점이 `n`개이면 `n`행 `n`열짜리 표를 만들고, `a`번과 `b`번이 이어져 있으면 `a`행 `b`열 칸에 1을, 아니면 0을 적습니다. 이 표를 **인접 행렬**이라고 합니다. 행렬은 숫자를 행과 열로 늘어놓은 표를 가리키는 수학 용어입니다. C# Chapter 07의 2차원 배열 `int[,]`로 만들 수 있습니다.

같은 던전을 인접 행렬에 담고, 두 방이 바로 이어져 있는지 물어봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

        int[][] edges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 1, 3 },
            new int[] { 2, 4 },
            new int[] { 3, 5 },
            new int[] { 4, 5 },
        };

        int count = names.Length;
        int[,] linked = new int[count, count];
        foreach (int[] edge in edges)
        {
            linked[edge[0], edge[1]] = 1;
            linked[edge[1], edge[0]] = 1;
        }

        Console.WriteLine("  0 1 2 3 4 5");
        for (int r = 0; r < count; r++)
        {
            Console.Write(r + " ");
            for (int c = 0; c < count; c++)
            {
                Console.Write(linked[r, c] + " ");
            }
            Console.WriteLine();
        }

        Console.WriteLine($"입구와 창고가 바로 이어져 있는가: {linked[0, 2] == 1}");
        Console.WriteLine($"입구와 보스방이 바로 이어져 있는가: {linked[0, 5] == 1}");
    }
}
```

**예상 출력**

```text
  0 1 2 3 4 5
0 0 1 1 0 0 0 
1 1 0 0 1 0 0 
2 1 0 0 0 1 0 
3 0 1 0 0 0 1 
4 0 0 1 0 0 1 
5 0 0 0 1 1 0 
입구와 창고가 바로 이어져 있는가: True
입구와 보스방이 바로 이어져 있는가: False
```

**코드 해석**
- 0행을 가로로 읽으면 `0 1 1 0 0 0`입니다. 1번과 2번 열이 1이므로 입구의 이웃은 복도와 창고입니다. 행 하나가 그 방의 이웃 정보입니다.
- 간선 하나에 칸 두 개를 1로 만듭니다. 그래서 표는 왼쪽 위에서 오른쪽 아래로 그은 대각선을 기준으로 양쪽이 같은 모양입니다.
- "두 방이 바로 이어져 있는가"는 칸 하나 `linked[0, 2]`만 보면 됩니다. 인접 리스트라면 0번 방의 이웃 목록을 훑어 2가 있는지 찾아야 합니다.
- 반대로 "0번 방의 이웃을 모두 대라"는 0행의 칸 6개를 전부 봐야 합니다. 이웃이 둘뿐이어도 그렇습니다.

두 방법은 잘하는 일이 다릅니다.

| 항목 | 인접 리스트 | 인접 행렬 |
|---|---|---|
| 저장하는 것 | 정점마다 이웃 번호 목록 | 정점 쌍마다 0 또는 1 |
| 차지하는 칸 수 | 간선 수의 두 배 | 정점 수 × 정점 수 |
| 한 정점의 이웃 모두 보기 | 이웃 수만큼 | 정점 수만큼 |
| 두 정점이 바로 이어졌는지 | 이웃 목록을 훑음 | 칸 하나 |

정점이 10,000개이고 정점마다 통로가 서너 개뿐인 지도를 인접 행렬로 만들면 칸이 1억 개 필요하고 거의 모두 0입니다. 탐색은 이웃을 모두 보는 일을 되풀이하므로 이런 지도에는 인접 리스트가 알맞습니다. 정점이 수백 개 이하이거나 자료가 처음부터 표 모양으로 주어질 때는 인접 행렬을 그대로 써도 됩니다.

표가 2차원 배열 `int[,]`가 아니라 19-2의 `int[][]`로 주어지기도 합니다. 그때는 `linked[r, c]` 대신 `linked[r][c]`로 적는 것만 다릅니다. 자기 자신과의 칸 `linked[r][r]`에 1을 적어 둔 표도 있습니다. 뜻은 "자기 자신과는 이어져 있다"이고, 이웃을 찾을 때는 무시합니다.

### 19-4 재귀 DFS

입구에서 갈 수 있는 모든 방을 둘러보려고 합니다. 미로를 걷는 사람처럼 해 봅니다. 통로가 보이면 일단 들어가고, 들어간 방에서 또 통로가 보이면 또 들어갑니다. 막다른 곳이거나 이미 가 본 방만 남으면 한 걸음 되돌아와 다른 통로로 갑니다. 이렇게 **깊이 먼저** 들어가는 탐색을 **깊이 우선 탐색**이라고 하고, 영어 Depth-First Search의 앞 글자를 따서 **DFS**라고 부릅니다.

할 일을 한 문장으로 쓰면 "방을 방문하고, 이웃 방 중 안 가 본 곳마다 같은 일을 한다"입니다. 자기와 같은 일을 다시 시키므로 Chapter 05의 재귀로 씁니다.

그래프에는 고리가 있으므로 가 본 방을 기억하지 않으면 입구, 복도, 연못, 보스방, 보물방, 창고, 입구로 끝없이 돕니다. 방마다 "가 봤다"를 적어 둘 **방문 표시**가 필요합니다. 방은 번호로 구분하므로 `bool[] visited`를 만들어 `visited[방 번호]`에 적습니다. Chapter 13의 트리 순회에 방문 표시가 없었던 것은 트리에 고리가 없어서 같은 노드에 두 번 닿을 길이 없었기 때문입니다.

아래 `Main`은 19-2의 `BuildGraph`로 그래프를 만든 뒤 `Dfs`를 부릅니다. 실행해 방문 순서를 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static void Dfs(List<int>[] graph, bool[] visited, int room)
    {
        visited[room] = true;
        Console.Write(names[room] + " ");

        foreach (int next in graph[room])
        {
            if (!visited[next])
            {
                Dfs(graph, visited, next);
            }
        }
    }

    static void Main()
    {
        int[][] edges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 1, 3 },
            new int[] { 2, 4 },
            new int[] { 3, 5 },
            new int[] { 4, 5 },
        };
        List<int>[] graph = BuildGraph(names.Length, edges);

        bool[] visited = new bool[names.Length];
        Dfs(graph, visited, 0);
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
입구 복도 연못 보스방 보물방 창고 
```

**코드 해석**
- `names`는 `Dfs`와 `Main`이 함께 쓰므로 C# Chapter 11의 `static` 필드로 두었습니다.
- `Dfs`는 들어오자마자 `visited[room] = true`로 표시부터 합니다. 표시를 이웃을 다 돈 뒤에 하면 그 사이에 고리를 타고 같은 방으로 다시 들어옵니다.
- `visited`는 배열이므로 재귀 호출에 넘겨도 모두 같은 배열을 봅니다. 깊은 호출이 남긴 표시를 돌아온 호출도 그대로 봅니다. C# Chapter 08의 08-10에서 배운 성질입니다.
- 종료 조건을 따로 쓰지 않았습니다. 안 가 본 이웃이 없으면 `foreach`가 재귀 없이 끝나고 메서드가 돌아갑니다. 방은 한 번씩만 표시되므로 호출은 많아야 방 수만큼 일어납니다.

호출이 쌓였다가 돌아오는 모습을 차례로 적으면 이렇습니다. 들여쓰기 한 단이 호출 한 겹입니다.

```text
Dfs(입구)                 이웃: 복도, 창고
  Dfs(복도)               이웃: 입구(가 봄), 연못
    Dfs(연못)             이웃: 복도(가 봄), 보스방
      Dfs(보스방)         이웃: 연못(가 봄), 보물방
        Dfs(보물방)       이웃: 창고, 보스방
          Dfs(창고)       이웃: 입구(가 봄), 보물방(가 봄) → 돌아감
        보물방으로 돌아옴  남은 이웃: 보스방(가 봄) → 돌아감
      보스방으로 돌아옴    남은 이웃 없음 → 돌아감
    연못으로 돌아옴        남은 이웃 없음 → 돌아감
  복도로 돌아옴            남은 이웃 없음 → 돌아감
입구로 돌아옴              남은 이웃: 창고(가 봄) → 끝
```

입구의 첫 이웃 복도로 들어간 뒤 연못, 보스방, 보물방, 창고까지 한 줄로 깊이 들어갔습니다. 입구와 바로 붙은 창고가 **맨 마지막**에 방문되었습니다. 입구로 돌아와 둘째 이웃 창고를 보았을 때는 이미 표시가 되어 있어서 들어가지 않았습니다. DFS의 방문 순서는 가까운 순서가 아닙니다. 이웃 목록에 먼저 적힌 쪽으로 끝까지 들어간 순서입니다.

### 19-5 이어진 덩어리 세기

DFS를 한 번 돌리면 시작 정점에서 **갈 수 있는** 정점에 모두 표시가 남습니다. 갈 수 없는 정점에는 표시가 남지 않습니다. 이 성질로 그래프가 몇 덩어리로 나뉘어 있는지 셀 수 있습니다.

지진으로 통로 여러 개가 무너진 던전이 있습니다. 방은 8개이고 남은 통로는 6개입니다.

```text
 [0] ── [3]       [1] ── [4]       [2] ── [5] ── [7]
   \    /
    [6]
```

서로 오갈 수 있는 방들의 묶음을 구역이라고 부르겠습니다. 구조대는 한 구역 안에서만 움직일 수 있으므로 구역마다 한 팀씩 보내야 합니다. 몇 팀이 필요한지 구합니다.

방법은 이렇습니다. 0번 방부터 차례로 봅니다. 아직 표시가 없는 방을 만나면 새 구역을 하나 찾은 것이므로 수를 1 올리고, 그 방에서 DFS를 돌려 같은 구역의 방에 모두 표시합니다. 이미 표시된 방은 앞에서 찾은 구역에 속하므로 지나칩니다.

이번에는 그래프가 인접 행렬로 주어졌다고 하고, 인접 리스트로 바꾸지 않고 행렬 위에서 바로 DFS를 돌립니다. 이웃을 찾는 줄만 달라집니다.

```csharp
using System;

class Program
{
    static void Visit(int[,] linked, bool[] visited, int room)
    {
        visited[room] = true;
        Console.Write(room + " ");

        for (int next = 0; next < visited.Length; next++)
        {
            if (linked[room, next] == 1 && !visited[next])
            {
                Visit(linked, visited, next);
            }
        }
    }

    static void Main()
    {
        int[,] linked =
        {
            { 0, 0, 0, 1, 0, 0, 1, 0 },
            { 0, 0, 0, 0, 1, 0, 0, 0 },
            { 0, 0, 0, 0, 0, 1, 0, 0 },
            { 1, 0, 0, 0, 0, 0, 1, 0 },
            { 0, 1, 0, 0, 0, 0, 0, 0 },
            { 0, 0, 1, 0, 0, 0, 0, 1 },
            { 1, 0, 0, 1, 0, 0, 0, 0 },
            { 0, 0, 0, 0, 0, 1, 0, 0 },
        };

        bool[] visited = new bool[8];
        int groups = 0;

        for (int start = 0; start < visited.Length; start++)
        {
            if (!visited[start])
            {
                groups++;
                Console.Write($"구역 {groups}: ");
                Visit(linked, visited, start);
                Console.WriteLine();
            }
        }

        Console.WriteLine($"필요한 구조대: {groups}팀");
    }
}
```

**예상 출력**

```text
구역 1: 0 3 6 
구역 2: 1 4 
구역 3: 2 5 7 
필요한 구조대: 3팀
```

**코드 해석**
- `Visit`의 `for`는 0번부터 7번까지 모든 방을 `next`로 놓고 `linked[room, next] == 1`인지 봅니다. 인접 리스트의 `foreach (int next in graph[room])`이 하던 일을 행 하나를 훑는 것으로 바꾼 것입니다.
- `visited` 배열은 `Main`에서 **하나만** 만들어 끝까지 씁니다. 구역 1을 돌 때 남긴 표시가 남아 있어야 `start`가 3이나 6일 때 새 구역으로 세지 않습니다.
- `start`가 0일 때 `Visit`이 0, 3, 6에 표시했습니다. `start`가 1일 때 표시가 없으므로 둘째 구역을 찾았고, 2일 때 셋째 구역을 찾았습니다. 3부터 7까지는 모두 표시가 있어 지나쳤습니다.
- `groups`가 오른 횟수는 `Main`의 `for`가 DFS를 **새로 시작한** 횟수입니다. 구역 안에서 일어난 재귀 호출은 세지 않습니다.

이렇게 서로 오갈 수 있는 정점의 묶음 하나를 그래프의 **연결 요소**라고 합니다. 친구 관계 그래프에서 연결 요소는 "친구의 친구로 이어지는 무리"이고, 월드맵 그래프에서는 "배 없이 걸어서 오갈 수 있는 땅"입니다.

### 19-6 닿는 정점 세기와 간선 하나 끊어 보기

19-4의 `Dfs`는 방 이름을 출력하기만 했습니다. 재귀 메서드가 값을 돌려주게 하면 "여기서 갈 수 있는 정점이 몇 개인가"를 셀 수 있습니다. 생각은 Chapter 05의 재귀와 같습니다. "나에게서 닿는 정점 수"는 "나 하나"에 "안 가 본 이웃마다 그 이웃에게서 닿는 정점 수"를 더한 것입니다.

섬 일곱 개를 다리로 잇는 중입니다. 모래섬과 얼음섬 사이 다리는 아직 공사 중이라 건널 수 없습니다.

```text
 [1 숲섬] ── [0 본섬] ── [2 모래섬] ── [3 화산섬]
                             ┊ 공사 중
                         [4 얼음섬] ── [5 안개섬]
                             │
                         [6 해적섬]
```

본섬에서 갈 수 있는 섬과 얼음섬에서 갈 수 있는 섬을 각각 셉니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static int CountReach(List<int>[] graph, bool[] visited, int island)
    {
        visited[island] = true;
        int count = 1;

        foreach (int next in graph[island])
        {
            if (!visited[next])
            {
                count += CountReach(graph, visited, next);
            }
        }
        return count;
    }

    static void Main()
    {
        int[][] bridges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 2, 3 },
            new int[] { 4, 5 },
            new int[] { 4, 6 },
        };
        List<int>[] graph = BuildGraph(7, bridges);

        int fromMain = CountReach(graph, new bool[7], 0);
        int fromIce = CountReach(graph, new bool[7], 4);

        Console.WriteLine($"본섬에서 갈 수 있는 섬: {fromMain}개");
        Console.WriteLine($"얼음섬에서 갈 수 있는 섬: {fromIce}개");
    }
}
```

**예상 출력**

```text
본섬에서 갈 수 있는 섬: 4개
얼음섬에서 갈 수 있는 섬: 3개
```

**코드 해석**
- `int count = 1`의 1은 지금 서 있는 섬 자신입니다. 이웃에게서 돌아온 수를 `count`에 더해 위로 돌려줍니다.
- 본섬에서 시작하면 숲섬이 1을 돌려주고, 모래섬은 자신 1에 화산섬의 1을 더해 2를 돌려줍니다. 본섬은 1 + 1 + 2로 4를 돌려줍니다.
- 두 번의 물음은 서로 상관이 없으므로 `new bool[7]`로 방문 표시를 **따로** 만들어 넘겼습니다. 19-5처럼 하나를 이어 쓰면 둘째 물음이 첫째 물음의 표시에 막힙니다. 표시를 이어 쓸지 새로 만들지는 물음이 이어지는지에 따라 정합니다.
- 시작 섬 자신을 빼고 세려면 결과에서 1을 뺍니다.

이제 공사가 끝나 다리 여섯 개가 모두 놓였습니다. 일곱 섬은 한 덩어리이고 고리가 없습니다. 이런 모양에서는 다리 하나가 끊기면 섬들이 반드시 두 덩어리로 갈립니다. 태풍이 다리를 하나 끊는다고 할 때, 다리마다 섬이 몇 개와 몇 개로 갈리는지 미리 알아 둡니다.

다리를 끊으려고 인접 리스트에서 실제로 지웠다가 다시 넣을 필요는 없습니다. DFS가 이웃으로 건너가려는 순간에 "이 다리가 끊긴 그 다리인가"를 보고, 맞으면 **건너지 않으면** 됩니다. 끊긴 다리의 한쪽 끝에서 DFS로 센 수가 한 덩어리의 크기이고, 전체 섬 수에서 그 수를 빼면 나머지 덩어리의 크기입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "본섬", "숲섬", "모래섬", "화산섬", "얼음섬", "안개섬", "해적섬" };

    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static int CountSide(List<int>[] graph, bool[] visited, int island, int cutA, int cutB)
    {
        visited[island] = true;
        int count = 1;

        foreach (int next in graph[island])
        {
            bool isCut = (island == cutA && next == cutB) || (island == cutB && next == cutA);
            if (isCut || visited[next])
            {
                continue;
            }
            count += CountSide(graph, visited, next, cutA, cutB);
        }
        return count;
    }

    static void Main()
    {
        int[][] bridges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 2, 3 },
            new int[] { 2, 4 },
            new int[] { 4, 5 },
            new int[] { 4, 6 },
        };
        int total = names.Length;
        List<int>[] graph = BuildGraph(total, bridges);

        foreach (int[] bridge in bridges)
        {
            int a = bridge[0];
            int b = bridge[1];
            int side = CountSide(graph, new bool[total], a, a, b);
            int other = total - side;
            Console.WriteLine($"{names[a]}-{names[b]} 다리가 끊기면: {side}개와 {other}개");
        }
    }
}
```

**예상 출력**

```text
본섬-숲섬 다리가 끊기면: 6개와 1개
본섬-모래섬 다리가 끊기면: 2개와 5개
모래섬-화산섬 다리가 끊기면: 6개와 1개
모래섬-얼음섬 다리가 끊기면: 4개와 3개
얼음섬-안개섬 다리가 끊기면: 6개와 1개
얼음섬-해적섬 다리가 끊기면: 6개와 1개
```

**코드 해석**
- `isCut`은 "지금 건너려는 다리가 끊긴 다리인가"입니다. 다리는 양쪽에서 건널 수 있으므로 `cutA`에서 `cutB`로 가는 경우와 `cutB`에서 `cutA`로 가는 경우를 둘 다 막습니다.
- `Main`은 다리 여섯 개를 하나씩 끊어 봅니다. 가능한 경우가 다리 수만큼뿐이므로 전부 해 보는 것입니다. 다리마다 `new bool[total]`로 방문 표시를 새로 만듭니다.
- 끊긴 다리의 한쪽 끝 `a`에서 세기 시작합니다. `a`쪽 덩어리가 `side`개이면 `b`쪽은 `total - side`개이므로 DFS를 한 번만 돌려도 됩니다.
- 모래섬-얼음섬 다리가 끊길 때 4개와 3개로 가장 고르게 갈립니다. 두 수의 차이는 `Math.Abs(side - other)`로 구하고, 가장 작은 차이는 C# Chapter 04의 `Math.Min`으로 갱신해 가며 찾을 수 있습니다.

그래프를 고치지 않고 **DFS가 지나갈 수 있는 조건만 바꾸어** 다른 상황을 시험했습니다. "열쇠가 있어야 지나는 문", "레벨이 모자라면 못 가는 길"도 같은 자리에서 조건 한 줄로 처리합니다.

### 19-7 방향이 있는 간선

지금까지의 통로와 다리는 양쪽으로 다닐 수 있었습니다. 한쪽으로만 통하는 연결도 있습니다. 스킬 트리의 "베기를 배워야 강타를 배울 수 있다"는 베기에서 강타로 가는 연결이지, 강타에서 베기로 가는 연결이 아닙니다. 간선에 방향이 있는 그래프를 **방향 그래프**라고 합니다. 그림에서는 화살표로 그립니다.

```text
 [0 베기] → [1 강타] ──┐
                       ├→ [3 돌진] → [4 방패치기] → [5 분쇄]
 [2 회전베기] ─────────┘
```

방향 그래프를 인접 리스트에 담을 때는 `graph[a].Add(b)` **한 줄만** 씁니다. `graph[b].Add(a)`를 쓰지 않으므로 `b`에서 `a`로는 갈 수 없습니다.

스킬마다 두 가지를 알고 싶습니다.

- 이 스킬을 배우기 전에 먼저 배워야 하는 스킬은 몇 개인가
- 이 스킬을 배워야 열리는 스킬은 몇 개인가

둘째 물음은 화살표를 따라 DFS를 돌려 닿는 스킬을 세면 됩니다. 돌진에서 화살표를 따라가면 방패치기와 분쇄에 닿습니다. 첫째 물음은 화살표를 **거꾸로** 따라가야 합니다. 그래서 그래프를 두 개 만듭니다. 하나는 화살표 방향대로 담고, 다른 하나는 모든 화살표를 뒤집어 담습니다. 뒤집은 그래프에서 DFS를 돌리면 "나에게 오는 길 위에 있는 스킬"에 닿습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "베기", "강타", "회전베기", "돌진", "방패치기", "분쇄" };

    static int CountReach(List<int>[] graph, bool[] visited, int skill)
    {
        visited[skill] = true;
        int count = 1;

        foreach (int next in graph[skill])
        {
            if (!visited[next])
            {
                count += CountReach(graph, visited, next);
            }
        }
        return count;
    }

    static void Main()
    {
        int[][] rules =
        {
            new int[] { 0, 1 },
            new int[] { 1, 3 },
            new int[] { 2, 3 },
            new int[] { 3, 4 },
            new int[] { 4, 5 },
        };

        int total = names.Length;
        List<int>[] opens = new List<int>[total];
        List<int>[] needs = new List<int>[total];
        for (int i = 0; i < total; i++)
        {
            opens[i] = new List<int>();
            needs[i] = new List<int>();
        }

        foreach (int[] rule in rules)
        {
            opens[rule[0]].Add(rule[1]);
            needs[rule[1]].Add(rule[0]);
        }

        for (int i = 0; i < total; i++)
        {
            int before = CountReach(needs, new bool[total], i) - 1;
            int after = CountReach(opens, new bool[total], i) - 1;

            Console.Write($"{names[i]}: 먼저 배울 스킬 {before}개, 뒤에 열리는 스킬 {after}개");
            if (before + after == total - 1)
            {
                Console.Write(" / 배우는 차례가 정해짐");
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
베기: 먼저 배울 스킬 0개, 뒤에 열리는 스킬 4개
강타: 먼저 배울 스킬 1개, 뒤에 열리는 스킬 3개
회전베기: 먼저 배울 스킬 0개, 뒤에 열리는 스킬 3개
돌진: 먼저 배울 스킬 3개, 뒤에 열리는 스킬 2개 / 배우는 차례가 정해짐
방패치기: 먼저 배울 스킬 4개, 뒤에 열리는 스킬 1개 / 배우는 차례가 정해짐
분쇄: 먼저 배울 스킬 5개, 뒤에 열리는 스킬 0개 / 배우는 차례가 정해짐
```

**코드 해석**
- 규칙 `{ 0, 1 }`은 "0번을 배워야 1번이 열린다"입니다. `opens[0]`에 1을 넣고, 뒤집은 그래프 `needs[1]`에 0을 넣습니다. 두 그래프는 간선이 같고 방향만 반대입니다.
- `CountReach`는 19-6의 것과 같습니다. 방향이 있어도 DFS 코드는 달라지지 않습니다. 인접 리스트에 한쪽 방향만 들어 있으므로 저절로 화살표 방향으로만 갑니다.
- `CountReach`는 자기 자신도 세므로 1을 뺐습니다.
- 분쇄의 규칙은 "방패치기를 배워야 한다" 하나뿐인데 먼저 배울 스킬은 5개로 나왔습니다. 방패치기에는 돌진이, 돌진에는 강타와 회전베기가 필요하기 때문입니다. 규칙에 직접 적히지 않은 관계까지 DFS가 따라가서 찾았습니다.

마지막 `if`는 두 수를 더해 봅니다. 돌진은 앞에 3개, 뒤에 2개로 합이 5입니다. 자신을 뺀 나머지 스킬 5개가 모두 돌진의 앞이나 뒤로 정해졌다는 뜻입니다. 그러면 돌진은 어떤 순서로 배우든 반드시 네 번째입니다. 베기는 합이 4입니다. 회전베기와는 앞뒤가 정해져 있지 않으므로 베기를 첫 번째로 배울 수도, 두 번째로 배울 수도 있습니다.

"A가 B보다 앞"이라는 관계 몇 개만 알고 있을 때, 어떤 대상의 **자리가 확정되는지**는 이렇게 판정합니다. 앞으로 닿는 수와 뒤로 닿는 수를 더해 나머지 전부가 되는지 봅니다. 대회에서 "A가 B를 이겼다"는 기록 일부만 가지고 순위가 확정된 선수를 찾을 때도 같은 방법을 씁니다.

### 19-8 막히면 되돌아가는 DFS

지금까지의 DFS는 **정점**에 방문 표시를 했습니다. 한 번 간 방은 다시 가지 않았고, 표시는 한 번 남기면 지우지 않았습니다. 물음이 "어디까지 갈 수 있는가"였기 때문입니다.

물음이 "**모든 간선을 한 번씩** 지나는 길이 있는가"로 바뀌면 두 가지가 달라집니다.

- 표시를 정점이 아니라 **간선**에 합니다. 같은 장소를 여러 번 지나도 되지만 같은 간선은 한 번만 씁니다.
- 가다가 막히면 방금 쓴 간선의 표시를 **지우고** 되돌아가 다른 간선을 시험합니다. 그 간선은 다른 차례에 써야 할 수도 있기 때문입니다.

한 번만 탈 수 있는 일방통행 포털이 네 개 있습니다. 마을에서 출발해 네 포털을 모두 타려고 합니다.

```text
마을 → 광산      마을 → 늪      늪 → 탑      탑 → 마을
```

마을에서 광산으로 먼저 가 보면 광산에는 나가는 포털이 없어 거기서 끝납니다. 포털 세 개가 남았으므로 실패입니다. 광산행을 무르고 마을로 돌아와 늪으로 가면 탑, 마을을 거쳐 마지막에 광산으로 갈 수 있습니다. 사람이 종이에 길을 그리다가 지우고 다시 그리는 것과 같습니다. 표시를 했다가 돌아올 때 지우는 방법은 Chapter 16의 되돌리기와 같은 생각입니다.

포털은 이름이 붙은 장소 사이를 잇습니다. 장소를 번호로 바꾸지 않고 `string[][]`에 출발지와 도착지 이름을 그대로 담습니다. 인접 리스트도 만들지 않습니다. 표시를 간선에 해야 하므로 간선 목록을 훑으며 "아직 안 썼고, 출발지가 지금 장소인 포털"을 찾습니다.

길이 여러 가지일 때는 도착지 이름이 사전 순서로 앞선 쪽을 먼저 타기로 합니다. 그렇게 하려고 탐색 전에 포털 목록을 도착지 이름으로 정렬합니다. `Array.Sort`에 람다로 기준을 넘기는 방법은 C# Chapter 19의 19-8, 문자열의 `CompareTo`는 C# Chapter 18의 18-8에서 배웠습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool Ride(string[][] portals, bool[] used, List<string> path, string place)
    {
        if (path.Count == portals.Length + 1)
        {
            return true;
        }

        for (int i = 0; i < portals.Length; i++)
        {
            if (used[i] || portals[i][0] != place)
            {
                continue;
            }

            string next = portals[i][1];
            used[i] = true;
            path.Add(next);
            Console.WriteLine($"탑승: {place} → {next}");

            if (Ride(portals, used, path, next))
            {
                return true;
            }

            used[i] = false;
            path.RemoveAt(path.Count - 1);
            Console.WriteLine($"무름: {place} → {next}");
        }
        return false;
    }

    static void Main()
    {
        string[][] portals =
        {
            new string[] { "마을", "늪" },
            new string[] { "늪", "탑" },
            new string[] { "탑", "마을" },
            new string[] { "마을", "광산" },
        };

        Array.Sort(portals, (a, b) => a[1].CompareTo(b[1]));

        bool[] used = new bool[portals.Length];
        List<string> path = new List<string>();
        path.Add("마을");

        bool found = Ride(portals, used, path, "마을");

        Console.WriteLine($"모두 탈 수 있는가: {found}");
        Console.WriteLine($"경로: {string.Join(" → ", path)}");
    }
}
```

**예상 출력**

```text
탑승: 마을 → 광산
무름: 마을 → 광산
탑승: 마을 → 늪
탑승: 늪 → 탑
탑승: 탑 → 마을
탑승: 마을 → 광산
모두 탈 수 있는가: True
경로: 마을 → 늪 → 탑 → 마을 → 광산
```

**코드 해석**
- `path`에는 출발지 하나가 먼저 들어 있고 포털을 탈 때마다 장소가 하나 늘어납니다. `path.Count == portals.Length + 1`이면 포털을 모두 탄 것이므로 `true`를 돌려주며 끝냅니다.
- `Ride`가 `bool`을 돌려줍니다. 안쪽 호출이 `true`를 돌려주면 바깥 호출도 곧바로 `true`를 돌려주어, 성공한 순간 모든 호출이 차례로 끝납니다. 이때 `path`는 지우지 않으므로 성공한 경로가 그대로 남습니다.
- 안쪽 호출이 `false`를 돌려주면 그 길은 막힌 것입니다. `used[i] = false`로 표시를 지우고 `path.RemoveAt(path.Count - 1)`로 방금 넣은 장소를 뺍니다. 넣은 순서의 반대로 정확히 되돌려 놓아야 다음 포털을 시험할 때 상태가 맞습니다.
- 정렬 뒤 목록에서 광산행이 늪행보다 앞에 있으므로 광산부터 시험했습니다. 광산에서는 탈 포털이 없어 `for`가 그냥 끝나고 `false`가 돌아왔습니다. 출력의 둘째 줄이 그 되돌아감입니다.
- 마을을 두 번 지났습니다. 표시가 정점이 아니라 간선에 있으므로 문제가 되지 않습니다.

도착지 이름순으로 정렬해 두고 앞에서부터 시험하면 **처음 성공한 경로가 사전 순서로 가장 앞선 경로**입니다. 갈림길마다 이름이 앞선 쪽을 먼저 끝까지 시험하고, 그쪽이 모두 실패했을 때만 다음 쪽으로 넘어가기 때문입니다. 경로를 배열로 돌려줘야 한다면 C# Chapter 20의 20-4에서 배운 `path.ToArray()`를 씁니다.

표시를 지우지 않는 DFS는 정점마다 한 번만 들어가므로 빠릅니다. 표시를 지우는 DFS는 같은 간선을 여러 번 시험하므로 간선이 많아지면 시험할 경우가 급격히 늘어납니다. "닿을 수 있는가"를 묻는 문제에 표시를 지우는 DFS를 쓰면 답은 같아도 쓸데없이 느려집니다. 물음이 "갈 수 있는 곳"인지 "조건에 맞는 길 하나"인지 먼저 구분합니다.

### 19-9 DFS와 BFS

그래프를 둘러보는 방법은 DFS 말고도 있습니다. 시작 정점에서 간선 하나로 갈 수 있는 정점을 먼저 모두 보고, 그다음 간선 두 개로 갈 수 있는 정점을 모두 보는 식으로 한 겹씩 넓혀 가는 방법입니다. **너비 우선 탐색**, 영어 앞 글자를 따서 **BFS**라고 합니다. BFS는 Chapter 20에서 만듭니다.

두 탐색은 "방문 표시를 남기며 이웃으로 퍼진다"는 뼈대가 같고, 다음에 갈 곳을 무엇에 담아 두느냐가 다릅니다. 재귀 DFS는 다음에 갈 곳을 호출 스택에 쌓아 둡니다. 가장 나중에 쌓인 곳부터 가므로 깊이 들어갑니다. 재귀를 쓰지 않고 Chapter 08의 스택에 직접 담아도 DFS가 됩니다. BFS는 Chapter 09의 큐에 담아, 먼저 발견한 곳부터 갑니다.

| 항목 | DFS | BFS |
|---|---|---|
| 다음 갈 곳을 담는 곳 | 재귀 호출 스택 또는 스택 | 큐 |
| 퍼지는 모양 | 한 길로 끝까지 갔다가 되돌아옴 | 시작점에서 한 겹씩 넓게 |
| 19-1 던전의 방문 순서 | 입구 복도 연못 보스방 보물방 창고 | 입구 복도 창고 연못 보물방 보스방 |
| 가장 짧은 길 | 보장하지 않음 | 간선 수 기준으로 보장 |
| 알맞은 물음 | 갈 수 있는가, 덩어리가 몇 개인가, 조건에 맞는 길이 있는가 | 가장 적은 걸음으로 몇 걸음인가 |

19-4의 DFS는 입구 바로 옆 창고를 다섯 걸음을 돌아 맨 마지막에 찾았습니다. DFS가 어떤 방에 처음 닿은 길은 가장 짧은 길이 아닐 수 있습니다. "갈 수 있는가"와 "몇 개인가"에는 DFS가 짧고 편하고, "가장 가까운 길"에는 BFS를 씁니다.

> **Unity에서는** Hierarchy 창의 부모·자식 오브젝트가 트리이고, 길 찾기 시스템인 **NavMesh**는 걸을 수 있는 바닥을 작은 다각형으로 나누어 서로 붙은 다각형끼리 이은 그래프입니다. 방과 통로 대신 다각형과 "붙어 있음"이 정점과 간선이 됩니다.

### 19-10 프로그래머스에서 풀어 보기

프로그래머스의 C# 문제는 간선 목록과 인접 행렬을 2차원 배열 `int[,]`로 줍니다. `edges[i][0]` 대신 `edges[i, 0]`으로 읽고, 줄 수는 `edges.Length` 대신 `edges.GetLength(0)`으로 구합니다.

- [네트워크](https://school.programmers.co.kr/learn/courses/30/lessons/43162): 19-5의 이어진 덩어리 세기를 씁니다. 그래프가 2차원 배열 `int[,]` 인접 행렬로 주어집니다.
- [전력망을 둘로 나누기](https://school.programmers.co.kr/learn/courses/30/lessons/86971): 19-2의 1부터 시작하는 번호로 인접 리스트를 만들고, 19-6처럼 간선을 하나씩 끊어 한쪽 덩어리의 크기를 셉니다.
- [여행경로](https://school.programmers.co.kr/learn/courses/30/lessons/43164): 19-8의 간선에 표시하고 막히면 되돌아가는 DFS를 씁니다.
- [순위](https://school.programmers.co.kr/learn/courses/30/lessons/49191): 19-7의 방향 그래프와 뒤집은 그래프에서 닿는 정점 수를 더합니다.

## 연습문제

### 1. 인접 행렬을 인접 리스트로

마을 다섯 곳의 길이 아래 인접 행렬로 주어집니다. 이것을 `List<int>[]` 인접 리스트로 바꾼 뒤, 마을 번호마다 이웃 번호를 출력하세요.

```csharp
int[,] linked =
{
    { 0, 1, 0, 0, 1 },
    { 1, 0, 1, 0, 1 },
    { 0, 1, 0, 0, 0 },
    { 0, 0, 0, 0, 0 },
    { 1, 1, 0, 0, 0 },
};
```

**예상 출력**

```text
0: 1 4 
1: 0 2 4 
2: 1 
3: 
4: 0 1 
```

<details><summary>정답</summary>

행 `r`을 훑어 1인 칸의 열 번호 `c`를 `graph[r]`에 넣습니다. 행렬에는 `r`행 `c`열과 `c`행 `r`열이 둘 다 1로 적혀 있으므로 `graph[c].Add(r)`은 따로 하지 않습니다. 하면 이웃이 두 번씩 들어갑니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[,] linked =
        {
            { 0, 1, 0, 0, 1 },
            { 1, 0, 1, 0, 1 },
            { 0, 1, 0, 0, 0 },
            { 0, 0, 0, 0, 0 },
            { 1, 1, 0, 0, 0 },
        };

        int count = 5;
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < count; i++)
        {
            graph[i] = new List<int>();
        }

        for (int r = 0; r < count; r++)
        {
            for (int c = 0; c < count; c++)
            {
                if (linked[r, c] == 1)
                {
                    graph[r].Add(c);
                }
            }
        }

        for (int i = 0; i < count; i++)
        {
            Console.Write($"{i}: ");
            foreach (int next in graph[i])
            {
                Console.Write(next + " ");
            }
            Console.WriteLine();
        }
    }
}
```

3번 마을은 어느 마을과도 이어져 있지 않아 이웃 목록이 비어 있습니다. 이런 정점도 혼자서 덩어리 하나입니다.

</details>

### 2. 두 방이 이어져 있는가

19-5의 무너진 던전을 간선 목록으로 적으면 아래와 같습니다. 방은 0번부터 7번까지 8개입니다. 두 방 번호를 받아 한 방에서 다른 방으로 갈 수 있으면 `true`를 돌려주는 메서드 `CanReach`를 DFS로 만들고, 0번과 6번, 0번과 5번, 7번과 2번에 대해 결과를 출력하세요.

```csharp
int[][] edges =
{
    new int[] { 0, 3 },
    new int[] { 3, 6 },
    new int[] { 0, 6 },
    new int[] { 1, 4 },
    new int[] { 2, 5 },
    new int[] { 5, 7 },
};
```

**예상 출력**

```text
0번과 6번: True
0번과 5번: False
7번과 2번: True
```

<details><summary>정답</summary>

지금 방이 목적지이면 `true`를 돌려줍니다. 아니면 안 가 본 이웃으로 들어가 보고, 어느 한 이웃에서라도 `true`가 돌아오면 곧바로 `true`를 돌려줍니다. 모든 이웃이 실패하면 `false`입니다. 물음마다 방문 표시를 새로 만듭니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static bool CanReach(List<int>[] graph, bool[] visited, int room, int goal)
    {
        if (room == goal)
        {
            return true;
        }

        visited[room] = true;
        foreach (int next in graph[room])
        {
            if (!visited[next] && CanReach(graph, visited, next, goal))
            {
                return true;
            }
        }
        return false;
    }

    static void Main()
    {
        int[][] edges =
        {
            new int[] { 0, 3 },
            new int[] { 3, 6 },
            new int[] { 0, 6 },
            new int[] { 1, 4 },
            new int[] { 2, 5 },
            new int[] { 5, 7 },
        };
        List<int>[] graph = BuildGraph(8, edges);

        Console.WriteLine($"0번과 6번: {CanReach(graph, new bool[8], 0, 6)}");
        Console.WriteLine($"0번과 5번: {CanReach(graph, new bool[8], 0, 5)}");
        Console.WriteLine($"7번과 2번: {CanReach(graph, new bool[8], 7, 2)}");
    }
}
```

`false`가 돌아와도 `visited` 표시는 지우지 않습니다. 물음이 "갈 수 있는가"이므로 한 번 가 본 방은 다시 볼 필요가 없습니다.

</details>

### 3. 가장 큰 구역

2번의 던전에 8번 방이 새로 발견되었고 7번 방과 통로로 이어져 있습니다. 방은 모두 9개입니다. 서로 오갈 수 있는 방의 묶음 가운데 방이 가장 많은 묶음의 방 수를 출력하세요.

**예상 출력**

```text
구역 수: 3
가장 큰 구역의 방 수: 4
```

<details><summary>정답</summary>

19-5의 "표시가 없는 방에서 DFS를 새로 시작한다"와 19-6의 "닿는 정점 수를 돌려준다"를 합칩니다. 새로 시작할 때마다 돌아온 수가 그 구역의 크기이므로, 가장 큰 값을 기억합니다. 방문 표시는 하나를 끝까지 씁니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static int CountReach(List<int>[] graph, bool[] visited, int room)
    {
        visited[room] = true;
        int count = 1;

        foreach (int next in graph[room])
        {
            if (!visited[next])
            {
                count += CountReach(graph, visited, next);
            }
        }
        return count;
    }

    static void Main()
    {
        int[][] edges =
        {
            new int[] { 0, 3 },
            new int[] { 3, 6 },
            new int[] { 0, 6 },
            new int[] { 1, 4 },
            new int[] { 2, 5 },
            new int[] { 5, 7 },
            new int[] { 7, 8 },
        };
        List<int>[] graph = BuildGraph(9, edges);

        bool[] visited = new bool[9];
        int groups = 0;
        int biggest = 0;

        for (int start = 0; start < 9; start++)
        {
            if (!visited[start])
            {
                groups++;
                int size = CountReach(graph, visited, start);
                biggest = Math.Max(biggest, size);
            }
        }

        Console.WriteLine($"구역 수: {groups}");
        Console.WriteLine($"가장 큰 구역의 방 수: {biggest}");
    }
}
```

</details>

### 4. 끊기면 안 되는 통로

19-1의 던전에 비밀방과 감옥이 추가되었습니다. 방은 8개, 통로는 8개입니다.

```text
 [0 입구] ───── [1 복도] ───── [3 연못]
     │                            │
 [2 창고] ───── [4 보물방] ──── [5 보스방] ── [6 비밀방] ── [7 감옥]
```

통로 하나가 무너졌을 때 입구에서 갈 수 없는 방이 생기는 통로를 모두 찾아, 그 통로와 갈 수 없게 되는 방의 수를 출력하세요.

**예상 출력**

```text
보스방-비밀방 통로가 무너지면 못 가는 방: 2개
비밀방-감옥 통로가 무너지면 못 가는 방: 1개
```

<details><summary>정답</summary>

19-6의 `CountSide`를 그대로 쓰되, 시작을 끊긴 통로의 끝이 아니라 **입구**로 합니다. 입구에서 닿는 방 수가 전체보다 적으면 그 통로는 끊기면 안 되는 통로입니다. 입구에서 보스방까지는 길이 둘이므로 고리 위의 통로는 하나가 무너져도 모든 방에 갈 수 있습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방", "비밀방", "감옥" };

    static List<int>[] BuildGraph(int count, int[][] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        foreach (int[] edge in edges)
        {
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static int CountSide(List<int>[] graph, bool[] visited, int room, int cutA, int cutB)
    {
        visited[room] = true;
        int count = 1;

        foreach (int next in graph[room])
        {
            bool isCut = (room == cutA && next == cutB) || (room == cutB && next == cutA);
            if (isCut || visited[next])
            {
                continue;
            }
            count += CountSide(graph, visited, next, cutA, cutB);
        }
        return count;
    }

    static void Main()
    {
        int[][] edges =
        {
            new int[] { 0, 1 },
            new int[] { 0, 2 },
            new int[] { 1, 3 },
            new int[] { 2, 4 },
            new int[] { 3, 5 },
            new int[] { 4, 5 },
            new int[] { 5, 6 },
            new int[] { 6, 7 },
        };
        int total = names.Length;
        List<int>[] graph = BuildGraph(total, edges);

        foreach (int[] edge in edges)
        {
            int reach = CountSide(graph, new bool[total], 0, edge[0], edge[1]);
            if (reach < total)
            {
                Console.WriteLine($"{names[edge[0]]}-{names[edge[1]]} 통로가 무너지면 못 가는 방: {total - reach}개");
            }
        }
    }
}
```

</details>

### 5. 성벽 순찰

성에 초소 네 곳과 양쪽으로 다닐 수 있는 길 네 개가 있습니다. 초소는 0번 정문, 1번 동탑, 2번 북탑, 3번 서탑입니다. 순찰병은 정문에서 출발해 **모든 길을 한 번씩만** 지나야 합니다. 같은 초소는 여러 번 지나도 됩니다. 길 목록의 앞에서부터 시험하는 DFS로 순찰 경로를 찾아 출력하세요.

```csharp
int[][] roads =
{
    new int[] { 0, 3 },
    new int[] { 0, 1 },
    new int[] { 1, 2 },
    new int[] { 2, 0 },
};
```

**예상 출력**

```text
경로: 정문 → 동탑 → 북탑 → 정문 → 서탑
```

<details><summary>정답</summary>

19-8과 같이 길마다 사용 표시를 하고, 막히면 표시를 지우고 경로에서 뺍니다. 다른 점은 길이 양쪽으로 통한다는 것입니다. 지금 초소가 길의 앞 칸에 있으면 뒤 칸으로, 뒤 칸에 있으면 앞 칸으로 건너갑니다. 길 하나에 표시가 하나이므로 어느 쪽으로 건넜든 그 길은 다시 쓰지 못합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool Patrol(int[][] roads, bool[] used, List<int> path, int post)
    {
        if (path.Count == roads.Length + 1)
        {
            return true;
        }

        for (int i = 0; i < roads.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            int next;
            if (roads[i][0] == post)
            {
                next = roads[i][1];
            }
            else if (roads[i][1] == post)
            {
                next = roads[i][0];
            }
            else
            {
                continue;
            }

            used[i] = true;
            path.Add(next);

            if (Patrol(roads, used, path, next))
            {
                return true;
            }

            used[i] = false;
            path.RemoveAt(path.Count - 1);
        }
        return false;
    }

    static void Main()
    {
        string[] names = { "정문", "동탑", "북탑", "서탑" };
        int[][] roads =
        {
            new int[] { 0, 3 },
            new int[] { 0, 1 },
            new int[] { 1, 2 },
            new int[] { 2, 0 },
        };

        List<int> path = new List<int>();
        path.Add(0);

        if (Patrol(roads, new bool[roads.Length], path, 0))
        {
            Console.Write("경로: ");
            for (int i = 0; i < path.Count; i++)
            {
                if (i > 0)
                {
                    Console.Write(" → ");
                }
                Console.Write(names[path[i]]);
            }
            Console.WriteLine();
        }
        else
        {
            Console.WriteLine("모든 길을 한 번씩 지나는 경로가 없습니다.");
        }
    }
}
```

목록의 첫 길을 따라 서탑으로 먼저 가면 서탑에서 나갈 길이 없어 실패합니다. DFS는 그 길의 표시를 지우고 정문으로 돌아와 동탑 쪽을 시험하고, 북탑을 거쳐 정문으로 돌아온 뒤 마지막에 서탑으로 갑니다.

</details>

---

[<< 이전 문서](./18-dynamic-programming.md) / [다음 문서 >>](./20-bfs-shortest-path.md)

[상위 문서로 돌아가기](./README.md)

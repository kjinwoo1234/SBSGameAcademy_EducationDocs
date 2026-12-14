# 게임 알고리즘 자습 자료

C# 과정과 나란히 진행하며 **게임에 자주 쓰는 계산, 자료구조, 알고리즘**을 콘솔 프로그램으로 직접 만들어 보는 자료입니다.
Part 01에서는 순서도, 시간 복잡도, 2차원 배열 맵, 수학 기초 문제, 재귀, 정렬처럼 문제를 푸는 기본기를 다집니다. C# 과정 Chapter 08 메서드를 배운 날부터 시작합니다.
Part 02에서는 벡터, 내적, 삼각함수, 보간, 충돌 판정처럼 게임 안의 움직임과 판정을 계산합니다.
Part 03에서는 동적 배열, 스택, 큐, 연결 리스트, 해시 테이블, set, 트리, 힙을 원리부터 직접 만들고, C#이 주는 같은 자료구조와 견줍니다.
Part 04에서는 이진 탐색, 모든 경우 만들기, 탐욕법, 표를 채워 푸는 방법처럼 문제를 푸는 기법을 배웁니다.
Part 05에서는 그래프를 만들고 DFS, BFS, 서로소 집합으로 탐색합니다.
장 번호는 배우는 순서입니다. 앞 장에서 만든 코드와 약속(맵 글자, `Vec2`, `Cell`, `IntList`)을 뒤 장에서 그대로 쓰므로 순서대로 진행합니다.

## 권장 대상

- C# 기초 문법을 마치고 유니티로 넘어가기 전에 게임 계산을 익히고 싶은 학습자
- 게임 속 움직임, 판정, 길 찾기가 어떻게 계산되는지 궁금한 학습자

## 선수지식

- [C#](../csharp/README.md) 과정 Chapter 08 메서드까지. 그 뒤로는 C# 과정과 나란히 장 하나씩 진행하며, 각 장이 쓰는 C# 장은 그 장보다 먼저 배우도록 순서를 맞췄습니다.
- 장 첫머리나 처음 쓰는 곳에 먼저 읽을 C# 장을 적었습니다. 예를 들어 Chapter 07은 C# Chapter 15 struct를, Chapter 12는 C# Chapter 18 제네릭을 먼저 읽고 시작합니다.
- 수학은 중학교 수준의 사칙연산과 좌표 평면이면 충분합니다. 피타고라스 정리, 삼각함수, 라디안은 필요한 장에서 처음부터 설명합니다.

## 완주 후 역량

- 문제를 순서도와 의사코드로 나누고, 반복 횟수로 알고리즘이 얼마나 느려지는지 가늠할 수 있다.
- 벡터, 내적, 삼각함수, 보간, 충돌 판정으로 게임 속 움직임과 판정을 계산할 수 있다.
- 동적 배열, 스택, 큐, 연결 리스트, 해시 테이블, set, 트리, 힙을 직접 구현하고 쓰임새를 고를 수 있다.
- 재귀, 정렬, 이진 탐색, 되돌리기, 탐욕법, 표 채우기로 문제를 풀 수 있다.
- 그래프를 만들고 DFS, BFS, 서로소 집합으로 이어진 묶음과 최단 경로를 찾을 수 있다.

## 읽기 전에

- **실행 환경**: 모든 예제는 C# 과정과 같은 Visual Studio 콘솔 앱입니다. `class Program`과 `static void Main()` 뼈대도 C# 과정과 같습니다.
- **유니티 연결**: 장 끝의 「Unity에서는」 단락에서 같은 개념이 유니티의 무엇인지 짚습니다. 유니티 코드는 이 과정에서 따로 실습하지 않습니다.
- **연습 문제 사이트**: 장 끝의 「프로그래머스에서 풀어 보기」 절에 그 장의 내용으로 풀 수 있는 프로그래머스 문제 주소를 적었습니다. 문제는 프로그래머스에서 C#을 골라 풉니다.
- 본 과정 문서에는 설치용 공식 주소와 연습 문제 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

### Part 01. 알고리즘 기초

- [Chapter 01 알고리즘과 순서도·의사코드](./01-algorithm-flowchart.md)
- [Chapter 02 반복 횟수로 보는 시간 복잡도](./02-time-complexity.md)
- [Chapter 03 2차원 배열로 만드는 미로](./03-grid-map.md)
- [Chapter 04 수학 기초 문제](./04-math-basics.md)
- [Chapter 05 재귀](./05-recursion.md)
- [Chapter 06 버블·선택·삽입 정렬](./06-simple-sort.md)

### Part 02. 게임 계산

- [Chapter 07 struct로 만드는 Vector2](./07-vector2-struct.md)
- [Chapter 08 내적으로 앞뒤와 시야 판정](./08-dot-product.md)
- [Chapter 09 각도와 라디안, sin·cos 원운동](./09-angle-sin-cos.md)
- [Chapter 10 Lerp와 이징](./10-lerp-easing.md)
- [Chapter 11 점·원·사각형 충돌 판정](./11-collision-check.md)

### Part 03. 자료구조

- [Chapter 12 동적 배열](./12-dynamic-array.md)
- [Chapter 13 스택](./13-stack.md)
- [Chapter 14 큐와 시간 흐름 흉내 내기](./14-queue-simulation.md)
- [Chapter 15 연결 리스트](./15-linked-list.md)
- [Chapter 16 해시 테이블과 map](./16-hash-table-map.md)
- [Chapter 17 set](./17-hash-set.md)
- [Chapter 18 트리](./18-tree.md)
- [Chapter 19 힙과 우선순위 큐](./19-heap-priority-queue.md)

### Part 04. 문제 풀이 기법

- [Chapter 20 이진 탐색과 List 정렬](./20-binary-search-sort.md)
- [Chapter 21 순열과 되돌리기](./21-permutation-backtracking.md)
- [Chapter 22 탐욕법](./22-greedy.md)
- [Chapter 23 표를 채워 푸는 문제](./23-dynamic-programming.md)

### Part 05. 그래프

- [Chapter 24 그래프와 DFS](./24-graph-dfs.md)
- [Chapter 25 BFS로 최단 경로 찾기](./25-bfs-shortest-path.md)
- [Chapter 26 서로소 집합](./26-union-find.md)

---

[상위 문서로 돌아가기](../../README.md)

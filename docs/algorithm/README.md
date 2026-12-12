# 게임 알고리즘 자습 자료

C# 과정과 나란히 진행하며 **게임에 자주 쓰는 계산과 알고리즘**을 콘솔 프로그램으로 직접 만들어 보는 자료입니다.
Part 01에서는 순서도, 시간 복잡도, 2차원 배열 맵, 수학 기초 문제, 재귀, 정렬처럼 문제를 푸는 기본기를 다집니다. C# 과정 Chapter 08 메서드를 배운 날부터 시작합니다.
Part 02에서는 상태 머신, 벡터, 충돌, 이진 탐색, 랜덤, 길 찾기처럼 게임 안에서 바로 쓰는 것을 배웁니다.
Part 03에서는 스택과 큐, 연결 리스트, 트리와 그래프를 직접 만듭니다.
Part 04에서는 C# 과정 Chapter 27을 마친 뒤 게임 루프와 델타 타임을 배우고, 콘솔 미니 로그라이크 한 편을 완성합니다.
장 번호는 배우는 순서입니다. 앞 장에서 만든 코드와 약속(맵 글자, `Vec2`, `Cell`)을 뒤 장에서 그대로 쓰므로 순서대로 진행합니다.

## 권장 대상

- C# 기초 문법을 마치고 유니티로 넘어가기 전에 게임 계산을 익히고 싶은 학습자
- 게임 속 움직임, 판정, 길 찾기가 어떻게 계산되는지 궁금한 학습자

## 선수지식

- [C#](../csharp/README.md) 과정 Chapter 08 메서드까지. 그 뒤로는 C# 과정과 나란히 장 하나씩 진행하며, 각 장이 쓰는 C# 장은 그 장보다 먼저 배우도록 순서를 맞췄습니다.
- 장 첫머리나 처음 쓰는 곳에 먼저 읽을 C# 장을 적었습니다. 예를 들어 Chapter 08은 C# Chapter 15 struct를, Chapter 13은 C# Chapter 19 람다를, Chapter 22는 C# Chapter 27 콘솔 게임을 먼저 읽고 시작합니다.
- 수학은 중학교 수준의 사칙연산과 좌표 평면이면 충분합니다. 피타고라스 정리, 삼각함수, 라디안은 필요한 장에서 처음부터 설명합니다.

## 완주 후 역량

- 문제를 순서도와 의사코드로 나누고, 반복 횟수로 알고리즘이 얼마나 느려지는지 가늠할 수 있다.
- 벡터, 내적, 삼각함수, 보간, 충돌 판정으로 게임 속 움직임과 판정을 계산할 수 있다.
- 가중치 랜덤, 상태 머신, 게임 루프, BFS, 랜덤 워크로 콘솔 로그라이크 한 편을 만들 수 있다.
- 재귀, 정렬, 이진 탐색, 스택, 큐, 연결 리스트, 트리, 그래프를 직접 구현하고 쓰임새를 고를 수 있다.

## 읽기 전에

- **실행 환경**: 모든 예제는 C# 과정과 같은 Visual Studio 콘솔 앱입니다. `class Program`과 `static void Main()` 뼈대도 C# 과정과 같습니다.
- **유니티 연결**: 장 끝의 「Unity에서는」 단락에서 같은 개념이 유니티의 무엇인지 짚습니다. 유니티 코드는 이 과정에서 따로 실습하지 않습니다.
- 본 과정 문서에는 설치용 공식 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

### Part 01. 알고리즘 기초

- [Chapter 01 알고리즘과 순서도·의사코드](./01-algorithm-flowchart.md)
- [Chapter 02 반복 횟수로 보는 시간 복잡도](./02-time-complexity.md)
- [Chapter 03 2차원 배열로 만드는 콘솔 맵](./03-grid-map.md)
- [Chapter 04 수학 기초 문제](./04-math-basics.md)
- [Chapter 05 재귀: 팩토리얼과 피보나치](./05-recursion.md)
- [Chapter 06 버블·선택·삽입 정렬](./06-simple-sort.md)

### Part 02. 게임 알고리즘

- [Chapter 07 enum과 switch로 만드는 상태 머신](./07-state-machine.md)
- [Chapter 08 struct로 만드는 Vector2](./08-vector2-struct.md)
- [Chapter 09 내적으로 앞뒤와 시야 판정](./09-dot-product.md)
- [Chapter 10 각도와 라디안, sin·cos 원운동](./10-angle-sin-cos.md)
- [Chapter 11 Lerp와 이징](./11-lerp-easing.md)
- [Chapter 12 점·원·사각형 충돌 판정](./12-collision-check.md)
- [Chapter 13 이진 탐색과 List 정렬](./13-binary-search-sort.md)
- [Chapter 14 가중치 랜덤과 셔플](./14-weighted-random-shuffle.md)
- [Chapter 15 List와 Queue로 할 일 관리하기](./15-list-queue.md)
- [Chapter 16 BFS로 최단 경로 찾기](./16-bfs-shortest-path.md)
- [Chapter 17 플레이어를 따라오는 적](./17-chasing-enemy.md)
- [Chapter 18 랜덤 워크로 던전 만들기](./18-random-walk-dungeon.md)

### Part 03. 자료구조와 그래프 탐색

- [Chapter 19 스택과 큐 직접 만들기](./19-stack-queue.md)
- [Chapter 20 연결 리스트](./20-linked-list.md)
- [Chapter 21 트리와 그래프, DFS와 BFS](./21-tree-graph.md)

### Part 04. 실시간 게임 완성

- [Chapter 22 게임 루프와 델타 타임](./22-game-loop-delta-time.md)
- [Chapter 23 콘솔 미니 로그라이크](./23-mini-roguelike.md)

---

[상위 문서로 돌아가기](../../README.md)

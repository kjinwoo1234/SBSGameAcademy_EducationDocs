# 알고리즘 장의 C# 선수 장 근거

`.internal/chapter-order.html`의 `X`에 적는 `al…<cs…` 관계의 근거다. `docs/algorithm/`의 각 장이 쓰는 C# 문법이 그 장에서 처음 나오는 줄과, 그 문법을 `docs/csharp/`에서 처음 가르치는 줄을 한 행에 하나씩 적었다.

- `al 21-6`은 알고리즘 21장 6절, `al 21 연습`은 알고리즘 21장 연습문제, `cs 09-2`는 C# 09장 2절이다.
- `L382`는 그 장 파일의 382번째 줄이고, `「」` 안은 그 줄에 글자 그대로 있는 문장이다.
- 알고리즘 장이 스스로 설명하고 쓰는 문법은 관계 표에 넣지 않고 「관계 아님으로 판단한 것」에 적었다.

## X에 적는 규칙

- 알고리즘 장마다 장 전체에 필요한 가장 뒤 C# 장 하나만 `X`에 적는다. 그보다 앞의 C# 장은 C# 과목의 장 순서로 따라온다.
- `chapter-order.html` 머리 주석이 절 단위 예외로 적어 둔 절은 뺀다. 19-6, 19-7과 19장 연습문제 3은 C# 11이 필요하고 21-6은 C# 09가 필요하다.
- 알고리즘 과목의 장 순서로 이미 따라오는 관계는 `X`에 적지 않는다. 알고리즘 05장은 04장 뒤에 배우고 04장이 C# 30 뒤이므로 `al5<cs30`은 적지 않는다. `B`에 든 18장과 21장은 앞 번호 장에서 이어지지 않으므로 따로 적는다.

## 장별 요약

| 알고리즘 장 | 장 전체에 필요한 가장 뒤 C# 장 | 그 C# 장이 필요한 절 | 그 절을 빼면 | X |
|---|---|---|---|---|
| 01 순서도·의사코드 | cs 07 | 01-6, 연습 1 | cs 06 | `al1<cs7` |
| 02 시간 복잡도 | cs 08 | 02-2~02-5, 연습 3 | cs 07 | `al2<cs8` |
| 03 2차원 배열 콘솔 맵 | cs 24 | 03-6, 03-7, 연습 2·3 | cs 08 | `al3<cs24` |
| 04 struct로 Vector2 | cs 30 | 04-1부터 모든 절 | 뺄 절 없음 | `al4<cs30` |
| 05 내적, 시야 판정 | cs 30 | 모든 절 | 뺄 절 없음 | 04장 뒤라 적지 않음 |
| 06 각도, sin·cos | cs 30 | 06-2~06-5, 연습 2 | cs 08 | 04장 뒤라 적지 않음 |
| 07 Lerp와 이징 | cs 30 | 07-3, 연습 2 | cs 08 | 04장 뒤라 적지 않음 |
| 08 충돌 판정 | cs 30 | 모든 절 | 뺄 절 없음 | 04장 뒤라 적지 않음 |
| 09 가중치 랜덤, 셔플 | cs 25 | 09-7 | cs 24 | 04장 뒤라 적지 않음 |
| 10 상태 머신 | cs 29 | 10-2를 뺀 모든 코드 절 | cs 08 | 04장 뒤라 적지 않음 |
| 11 게임 루프, 델타 타임 | cs 24 | 11-2, 11-7, 연습 2·3 | cs 20 | 04장 뒤라 적지 않음 |
| 12 List와 Queue | cs 30 | 12-1, 12-2, 12-6, 연습 1 | cs 25 | 04장 뒤라 적지 않음 |
| 13 BFS 최단 경로 | cs 30 | 13-1부터 모든 절 | 뺄 절 없음 | 04장 뒤라 적지 않음 |
| 14 따라오는 적 | cs 30 | 모든 절 | 뺄 절 없음 | 04장 뒤라 적지 않음 |
| 15 랜덤 워크 던전 | cs 30 | 15-2부터 모든 절 | cs 08 | 04장 뒤라 적지 않음 |
| 16 콘솔 미니 로그라이크 | cs 30 | 16-1부터 모든 절 | 뺄 절 없음 | 04장 뒤라 적지 않음 |
| 17 A* 미리 보기 | cs 25 | 17-2 | cs 08 | 04장 뒤라 적지 않음 |
| 18 수학 기초 문제 | cs 16 | 18-4 | cs 08 | `al18<cs16` |
| 19 재귀 | cs 11 | 19-6, 19-7, 연습 3 | cs 08 | 18장 뒤라 적지 않음 |
| 20 재귀 플러드 필 | cs 30 | 20-6, 연습 3 | cs 11 | `al20<cs30` |
| 21 버블·선택·삽입 정렬 | cs 09 | 21-6 | cs 08 | `al21<cs8` |
| 22 이진 탐색, List 정렬 | cs 17 | 22-6, 22-7, 연습 2 | cs 16 | `al22<cs17` |
| 23 스택과 큐 만들기 | cs 30 | 23-6, 연습 3 | cs 25 | `al23<cs30` |
| 24 연결 리스트 | cs 21 | 머리말, 24-2, 24-6 | cs 16 | 23장 뒤라 적지 않음 |
| 25 트리와 그래프 | cs 25 | 25-6, 연습 3 | cs 16 | 23장 뒤라 적지 않음 |

## 관계

| 필요한 장·절 | 쓰는 문법 | 알고리즘 본문 줄과 인용 | 먼저 배울 C# 장·절 | C# 본문 줄과 인용 |
|---|---|---|---|---|
| al 01-6 | 출력 Console.WriteLine | L214 「반복이 끝난 뒤 `Console.WriteLine`이 입출력 평행사변형입니다.」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다.」 |
| al 01-6 | 변수 선언과 초기화, 문자열 보간 | L190 「int max = scores[0];」 | cs 02-2 | L115 「`int`는 정수를 담는 자료형입니다.」 |
| al 01-7 | 입력 int.Parse(Console.ReadLine()) | L301 「C# 과정 Chapter 03에서 배운 대로 입력한 글자를 정수로 바꿉니다」 | cs 03-6 | L386 「숫자 모양의 문자열을 `int` 값으로 바꿔 돌려줍니다」 |
| al 01-6 | 비교 연산자, 증감 연산자 | L193 「if (scores[i] > max)」 | cs 04-8 | L521 「두 값을 비교해 결과를 `bool` 값 `true` 또는 `false`로 만듭니다」 |
| al 01-3 | 조건문 if, else, else if | L72 「C#의 `if`와 `else`가 바로 이 갈림길입니다.」 | cs 05-5 | L320 「`if`의 조건식이 `false`일 때 실행할 블록입니다」 |
| al 01-1 | 반복문 while, for | L37 「끝나는 조건이 없는 `while`은 프로그램을 멈추지 않게 만듭니다.」 | cs 06-3 | L76 「**`while`**은 조건식이 참인 동안 블록을 되풀이하는 반복문입니다.」 |
| al 01-6 | 1차원 배열 초기화 목록 | L188 「int[] scores = { 72, 95, 64, 88 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.」 |
| al 01-6 | 배열 인덱스와 Length | L191 「for (int i = 1; i < scores.Length; i++)」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다.」 |
| al 01-6 | for로 배열 순회 | L212 「`for (int i = 1; i < scores.Length; i++)`는 `i를 1부터 칸 수 - 1까지 반복`입니다.」 | cs 07-6 | L348 「배열의 모든 요소를 처음부터 끝까지 하나씩 방문하는 것을 **순회**라고 합니다.」 |
| al 01 연습 | 1차원 배열 초기화 목록, 인덱스, Length | L376 「int[] scores = { 72, 95, 64, 88 };」 | cs 07-3 | L170 「int[] scores = { 60, 85, 70, 90 };」 |
| al 02-1 | 출력 Console.WriteLine | L34 「Console.WriteLine($"반복으로 더하기: 합 {sum}, 반복 {count}번");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 02-1 | 변수 int, 문자열 보간 | L34 「Console.WriteLine($"반복으로 더하기: 합 {sum}, 반복 {count}번");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 02-1 | 산술 연산자, 증감 `++`, 복합 대입 `+=` | L36 「int formula = n * (n + 1) / 2;」 | cs 04-2 | L77 「**산술 연산자**는 숫자를 계산하는 연산자입니다」 |
| al 02-3 | if | L136 「if (items[i] == target)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 02-1 | for, 02-2부터 중첩 for | L29 「for (int i = 1; i <= n; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 02-2 | 1차원 배열 초기화 목록 | L90 「int[] sizes = { 10, 100, 1000 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 02-2 | foreach | L91 「foreach (int n in sizes)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 02-3 | 배열 인덱스와 Length | L133 「for (int i = 0; i < items.Length; i++)」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다」 |
| al 02-2 | static 메서드 정의와 호출 | L65 「static int CountLinear(int n)」 | cs 08-2 | L127 「만든 메서드를 이름으로 불러 실행하는 것을 **호출**한다고 합니다」 |
| al 02-2 | 매개변수 | L65 「static int CountLinear(int n)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 02-2 | 반환값 return | L72 「return count;」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 02-3 | 배열을 매개변수로 넘기기 | L125 「static int First(int[] items)」 | cs 08-10 | L1469 「배열을 인자로 넘기면 결과가 다릅니다」 |
| al 02-3 | out 매개변수 | L174 「C# 과정 Chapter 08의 `out`으로 비교 횟수 `steps`를 함께 돌려받습니다」 | cs 08-12 | L1625 「이럴 때 **`out` 매개변수**를 씁니다」 |
| al 03-1 | 출력 Console.WriteLine | L47 「Console.WriteLine(line);」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 03-2 | 변수, char, 문자열 보간 | L96 「Console.WriteLine($"가로 {width}칸, 세로 {height}줄");」 | cs 02-14 | L886 「이것을 **문자열 보간**이라고 합니다」 |
| al 03-5 | 단락 평가, 논리 연산자 | L332 「C# 과정 Chapter 04의 단락 평가 덕분에」 | cs 04-10 | L692 「**오른쪽 식을 아예 계산하지 않습니다**」 |
| al 03-4 | if, if-else | L207 「if (map[y, x] == '@')」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 03-3 | 중첩 for (03-6부터 while (true)와 break도) | L147 「for (int y = 0; y < height; y++)」 | cs 06-13 | L1261 「반복문 안에 반복문이 있는 것을 **중첩 반복문**이라고 합니다」 |
| al 03-1 | 1차원 배열과 초기화 목록 | L65 「문자열 여섯 개를 담은 배열입니다」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 03-1 | foreach | L45 「foreach (string line in lines)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 03-2 | 배열 Length | L94 「int height = lines.Length;」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다」 |
| al 03-3 | 2차원 배열 | L123 「C# 과정 Chapter 07에서 `int[,]`로 배운 2차원 배열입니다」 | cs 07-16 | L1039 「`int[,]`는 "`int`의 2차원 배열"이라는 타입입니다」 |
| al 03-3 | GetLength | L170 「Console.WriteLine($"세로 {map.GetLength(0)}, 가로 {map.GetLength(1)}");」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다」 |
| al 03-5 | IndexOutOfRangeException | L280 「C# 과정 Chapter 07에서 본 `IndexOutOfRangeException`이 나서 프로그램이 멈춥니다」 | cs 07-5 | L331 「`IndexOutOfRangeException`은 "인덱스가 범위를 벗어났다"는 뜻입니다」 |
| al 03-3 | static 메서드 정의와 호출 | L141 「static char[,] LoadMap(string[] lines)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 03-3 | 매개변수와 인자 | L169 「char[,] map = LoadMap(lines);」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 03-3 | 반환값과 return | L154 「return map;」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다」 |
| al 03-3 | 배열을 메서드에 넘기고 돌려받기 | L188 「`lines[y][x]`를 `map[y, x]`에 한 글자씩 옮깁니다」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다」 |
| al 03-4 | out 매개변수 | L274 「`FindPlayer`는 C# 과정 Chapter 08의 `out`으로 좌표 두 개를 돌려줍니다」 | cs 08-12 | L1625 「이럴 때 **`out` 매개변수**를 씁니다」 |
| al 03-5 | return으로 일찍 끝내기 | L289 「return false;」 | cs 08-6 | L961 「**메서드를 그 자리에서 끝내는** 일을 합니다」 |
| al 03-6 | Console.ReadKey(true).Key, ConsoleKey | L340 「키 하나는 C# 과정 Chapter 24의 `Console.ReadKey(true).Key`로 읽고」 | cs 24-4 | L221 「**`Console.ReadKey(true)`**는 키보드의 키 하나를 읽습니다」 |
| al 03-6 | Console.SetCursorPosition | L356 「Console.SetCursorPosition(0, 0);」 | cs 24-2 | L84 「**`Console.SetCursorPosition(x, y)`**는 커서를 원하는 칸으로 옮깁니다」 |
| al 03-7 | Put 메서드 | L541 「`Put`은 C# 과정 Chapter 24에서 쓴 것과 같은 메서드입니다」 | cs 24-2 | L102 「static void Put(int x, int y, char c)」 |
| al 03-7 | 처음 한 번만 그리고 바뀐 칸만 다시 찍기 | L445 「C# 과정 Chapter 24의 뱀 게임처럼 맵은 처음에 한 번만 그리고」 | cs 24-9 | L774 「벽은 처음에 한 번만 그렸고」 |
| al 03 연습 | 연습 1의 GetLength 두 겹 for | L605 「for (int y = 0; y < map.GetLength(0); y++)」 | cs 07-17 | L1109 「`GetLength`의 괄호 안 숫자는 몇 번째 차원인지를 뜻합니다」 |
| al 03 연습 | 연습 2·3의 ReadKey, SetCursorPosition, Put | L670 「ConsoleKey key = Console.ReadKey(true).Key;」 | cs 24-4 | L224 「ConsoleKey key = Console.ReadKey(true).Key;」 |
| al 04-1 | 출력 Console.WriteLine | L50 「Console.WriteLine($"플레이어 위치: {player}");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 04-1 | 문자열 보간 | L50 「Console.WriteLine($"플레이어 위치: {player}");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 04-4 | 형 변환 캐스트 (float) | L200 「C# 과정 Chapter 04의 형 변환 `(float)`을 앞에 붙입니다」 | cs 04-13 | L972 「`(float)`로 바꾼 `pi`는 `float`가 담을 수 있는 자리까지만 남아」 |
| al 04-5 | 조건문 if-else | L271 「if (d <= attackRange)」 | cs 05-5 | L320 「합격이 아니면 "불합격"이라고 알려 주고 싶다면 **`else`**를 붙입니다」 |
| al 04-6 | 반복문 for | L331 「for (int step = 1; step <= 2; step++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 04-5 | 1차원 배열 초기화 목록 | L265 「Vec2[] enemies = { new Vec2(5, 5), new Vec2(4, 2), new Vec2(2, -3) };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 04-5 | foreach | L268 「foreach (Vec2 enemy in enemies)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다」 |
| al 04 연습 | static 메서드 정의와 매개변수 | L474 「static void Check(Vec2 player, Vec2 treasure)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 04-4 | 타입 안의 인스턴스 메서드 | L205 「public float Length()」 | cs 09-4 | L238 「클래스에는 필드뿐 아니라 메서드도 넣을 수 있습니다」 |
| al 04-1 | 생성자 | L30 「public Vec2(float x, float y)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 04-1 | ToString 재정의 | L36 「public override string ToString()」 | cs 13-7 | L701 「`ToString()`을 재정의할 때는 반드시 `public override string ToString()`으로 적습니다」 |
| al 04-1 | struct 선언과 값 형식 | L10 「Chapter 30은 Chapter 21의 값 형식 설명을 이어받으므로」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 04-1 | struct의 생성자·메서드 (Vec2) | L16 「C# 과정 Chapter 30에서 만든 `struct Vec2`가 바로 2차원 벡터입니다」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 04-1 | struct의 ToString 재정의 | L10 「`struct`, 생성자, `ToString` 재정의, 연산자 오버로딩을 그대로 씁니다」 | cs 30-2 | L89 「Chapter 13에서 `class`에 하던 대로 `public override string ToString()`을 만들어」 |
| al 04-2 | 연산자 오버로딩 + - | L88 「C# 과정 Chapter 30의 연산자 오버로딩으로 `+`와 `-`를 정의합니다」 | cs 30-10 | L715 「메서드 이름 자리에 `operator +`처럼 `operator`와 기호를 씁니다」 |
| al 04-3 | 연산자 오버로딩 * (Vec2 * float) | L148 「public static Vec2 operator *(Vec2 v, float k)」 | cs 30-11 | L801 「왼쪽이 `Vec2`, 오른쪽이 `float`인 `operator *`를 정의하고」 |
| al 05-1 | 출력 Console.WriteLine | L52 「Console.WriteLine($"Dot{a}{b} = {Vec2.Dot(a, b)}");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 05-1 | float 자료형과 f 리터럴, 문자열 보간 | L23 「public float X;」 | cs 02-6 | L378 「`float` 리터럴은 숫자 뒤에 `f`를 붙입니다」 |
| al 05-1 | 산술·비교 연산자 | L34 「return a.X * b.X + a.Y * b.Y;」 | cs 04-2 | L77 「**산술 연산자**는 숫자를 계산하는 연산자입니다」 |
| al 05-2 | if / else if / else | L161 「else if (dot < 0)」 | cs 05-6 | L433 「경우가 셋 이상이면 **`else if`**로 갈래를 이어 붙입니다」 |
| al 05-2 | 배열 초기화 목록 | L150 「Vec2[] targets = { new Vec2(5, 1), new Vec2(-3, 2),」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 05-2 | foreach | L152 「foreach (Vec2 target in targets)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 05-1 | 매개변수 있는 메서드 정의 | L32 「public static float Dot(Vec2 a, Vec2 b)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 05-1 | 반환형과 return | L70 「반환 자료형이 `Vec2`가 아니라 `float`입니다」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 05-4 | return으로 일찍 끝내기 | L309 「시야 거리 `6`보다 멀면 바로 `false`를 돌려줍니다」 | cs 08-6 | L961 「**메서드를 그 자리에서 끝내는** 일을 합니다」 |
| al 05-2 | 타입 안에 넣은 인스턴스 메서드 | L118 「public float Length()」 | cs 09-4 | L238 「클래스에는 필드뿐 아니라 메서드도 넣을 수 있습니다」 |
| al 05-1 | 생성자와 new | L47 「Vec2 a = new Vec2(1, 0);」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 05-1 | public 필드 | L23 「public float X;」 | cs 09-9 | L728 「지금까지는 필드에 `public`을 붙였기 때문에」 |
| al 05-1 | ToString 재정의 | L37 「public override string ToString()」 | cs 13-7 | L631 「`ToString()`을 재정의하면 객체를 바로 출력할 수 있습니다」 |
| al 05-1 | struct 선언 | L21 「struct Vec2」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 05-1 | struct에 생성자·메서드 넣기 | L26 「public Vec2(float x, float y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 05-2 | 연산자 오버로딩 | L113 「public static Vec2 operator -(Vec2 a, Vec2 b)」 | cs 30-10 | L703 「연산자의 뜻을 정해 주는 것을 **연산자 오버로딩**이라고 합니다」 |
| al 06-1 | 콘솔 출력 Console.WriteLine | L43 「Console.WriteLine($"π = {Math.PI}");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다.」 |
| al 06-1 | float 자료형, 문자열 보간과 서식 | L31 「static float DegToRad(float degrees)」 | cs 02-6 | L378 「**`float`**도 실수 자료형입니다.」 |
| al 06-1 | 캐스트 `(float)`, 연습 3의 나머지 `%` | L33 「return degrees * (float)Math.PI / 180;」 | cs 04-3 | L139 「값 앞에 괄호로 타입 이름을 적으면 그 값을 그 타입으로 바꿉니다.」 |
| al 06-2 | if | L138 「if (degrees < 0)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다.」 |
| al 06-3 | for, 06-6의 중첩 for | L200 「for (int i = 0; i < count; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다.」 |
| al 06-1 | 1차원 배열 초기화 목록 | L45 「float[] degrees = { 0, 45, 90, 180, 360 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.」 |
| al 06-1 | foreach | L46 「foreach (float d in degrees)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다.」 |
| al 06-6 | 2차원 배열 | L344 「char[,] canvas = new char[height, width];」 | cs 07-16 | L1039 「대괄호 안의 쉼표가 차원이 두 개라는 표시입니다.」 |
| al 06-1 | static 메서드 정의, 매개변수 | L31 「static float DegToRad(float degrees)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 06-1 | 반환값 return | L33 「return degrees * (float)Math.PI / 180;」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다.」 |
| al 06-2 | 타입 안의 인스턴스 메서드 | L124 「public float Length()」 | cs 09-4 | L238 「클래스에는 필드뿐 아니라 메서드도 넣을 수 있습니다.」 |
| al 06-2 | 생성자와 new | L103 「public Vec2(float x, float y)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다.」 |
| al 06-2 | ToString 재정의 | L145 「public override string ToString()」 | cs 13-7 | L701 「`ToString()`을 재정의할 때는 반드시 `public override string ToString()`으로 적습니다.」 |
| al 06-2 | struct | L98 「struct Vec2」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다.」 |
| al 06-2 | 생성자와 메서드를 가진 struct | L103 「public Vec2(float x, float y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다.」 |
| al 06-2 | 연산자 오버로딩 | L109 「public static Vec2 operator +(Vec2 a, Vec2 b)」 | cs 30-10 | L715 「메서드 이름 자리에 `operator +`처럼 `operator`와 기호를 씁니다.」 |
| al 06-4 | 본문이 C# 30장을 직접 가리킴, deltaTime | L233 「프레임 사이 시간을 C# 과정 Chapter 30처럼 `deltaTime`이라는 변수에 둡니다.」 | cs 30-11 | L799 「한 프레임에 걸린 시간을 흔히 `deltaTime`이라고 부릅니다.」 |
| al 07-1 | 콘솔 출력 | L40 「Console.WriteLine($"t={t}: 문 높이 {Lerp(closed, open, t)}");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 07-1 | float 변수와 f 리터럴 | L34 「float closed = 0;」 | cs 02-6 | L378 「`float` 리터럴은 숫자 뒤에 `f`를 붙입니다」 |
| al 07-2 | 정수 나눗셈과 실수 나눗셈 | L125 「둘 다 `float`라 실수 나눗셈입니다」 | cs 04-3 | L134 「피연산자가 둘 다 정수이면 결과도 정수입니다」 |
| al 07-2 | if | L84 「if (t < 0)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 07-2 | for | L101 「for (float elapsed = 0; elapsed <= 3; elapsed += 0.5f)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 07-1 | 1차원 배열 초기화 목록 | L37 「float[] ts = { 0, 0.25f, 0.5f, 0.75f, 1 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 07-1 | foreach | L38 「foreach (float t in ts)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다」 |
| al 07-1 | static 메서드 정의 | L27 「static float Lerp(float a, float b, float t)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 07-1 | 매개변수 | L60 「매개변수 순서는 **출발, 도착, 진행률**입니다」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 07-1 | 반환값과 return | L29 「return a + (b - a) * t;」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 07-3 | 생성자 | L143 「public Vec2(float x, float y)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 07-3 | ToString 재정의 | L169 「public override string ToString()」 | cs 13-7 | L631 「`ToString()`은 `object`에 `virtual`로 정의되어 있고」 |
| al 07-3 | struct | L138 「struct Vec2」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 07-3 | struct의 필드·생성자 | L143 「public Vec2(float x, float y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 07-3 | struct의 ToString 재정의 | L169 「public override string ToString()」 | cs 30-2 | L89 「`public override string ToString()`을 만들어 원하는 모양을 돌려주면 됩니다」 |
| al 07-3 | 연산자 오버로딩 +, - | L149 「public static Vec2 operator +(Vec2 a, Vec2 b)」 | cs 30-10 | L703 「연산자의 뜻을 정해 주는 것을 **연산자 오버로딩**이라고 합니다」 |
| al 07-3 | 연산자 오버로딩 * | L159 「public static Vec2 operator *(Vec2 v, float k)」 | cs 30-11 | L801 「왼쪽이 `Vec2`, 오른쪽이 `float`인 `operator *`를 정의하고」 |
| al 07 연습 | 연산자 오버로딩 +, - (문제 2 정답) | L495 「public static Vec2 operator +(Vec2 a, Vec2 b)」 | cs 30-10 | L703 「연산자의 뜻을 정해 주는 것을 **연산자 오버로딩**이라고 합니다」 |
| al 08-1 | 출력 Console.WriteLine | L99 「Console.WriteLine($"버튼 범위 {button}");」 | cs 01-6 | L7 「`Console.WriteLine`과 `Console.Write`로 글자를 출력하고」 |
| al 08-1 | 문자열 보간 | L63 「return $"({X}, {Y})";」 | cs 02-14 | L886 「이것을 **문자열 보간**이라고 합니다」 |
| al 08-1 | 비교 연산자와 && | L92 「return p.X >= r.X && p.X <= r.X + r.Width」 | cs 04-9 | L621 「양쪽이 모두 `true`일 때만」 |
| al 08-5 | if | L339 「if (expected == actual)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 08 연습 | for와 break | L467 「for (int i = 0; i < 6; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 08-1 | 배열 초기화 목록 | L101 「Vec2[] clicks = { new Vec2(3, 2), new Vec2(6, 3),」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 08-1 | foreach | L102 「foreach (Vec2 click in clicks)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 08-1 | static 메서드 정의, 매개변수 | L90 「static bool PointInRect(Vec2 p, Rect r)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**」 |
| al 08-1 | bool 반환 | L90 「static bool PointInRect(Vec2 p, Rect r)」 | cs 08-4 | L705 「static bool IsAlive(int hp)」 |
| al 08-1 | 생성자와 new | L98 「Rect button = new Rect(2, 1, 4, 2);」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 08-5 | 정적 클래스, 유틸 클래스 | L297 「C# 과정 Chapter 11의 유틸 클래스처럼 정적 클래스 **`Collision`**에」 | cs 11-9 | L672 「이런 정적 메서드만 모아 두는 클래스에는」 |
| al 08-5 | 유틸 클래스 | L389 「`public static` 메서드만 가진 유틸 클래스입니다」 | cs 11-10 | L750 「**유틸 클래스**는 여러 곳에서 되풀이되는 작은 일을 정적 메서드로 모아 둔 정적 클래스입니다」 |
| al 08-5 | 클래스 이름으로 부르는 정적 메서드 | L297 「`Collision.CircleCircle(…)`처럼 클래스 이름으로 부릅니다」 | cs 11-4 | L218 「이런 메서드를 **정적 메서드**라고 하며」 |
| al 08-5 | static 필드 | L391 「`static` 필드 `total`, `passed`로 개수를 셉니다」 | cs 11-2 | L101 「이런 필드를 **정적 필드**라고 합니다」 |
| al 08-1 | ToString 재정의 | L61 「public override string ToString()」 | cs 13-7 | L631 「`ToString()`은 `object`에 `virtual`로 정의되어 있고」 |
| al 08-1 | struct | L15 「Chapter 04의 `Vec2`처럼 `struct Rect`로 묶습니다」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 08-1 | struct의 생성자와 메서드 | L74 「public Rect(float x, float y, float width, float height)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 08-1 | struct의 ToString 재정의 | L82 「public override string ToString()」 | cs 30-2 | L89 「`public override string ToString()`을 만들어 원하는 모양을 돌려주면 됩니다」 |
| al 08-1 | 연산자 오버로딩 | L46 「public static Vec2 operator -(Vec2 a, Vec2 b)」 | cs 30-10 | L703 「연산자의 뜻을 정해 주는 것을 **연산자 오버로딩**이라고 합니다」 |
| al 08-2 | 연산자 오버로딩 사용 | L136 「return (p - center).Length() <= radius;」 | cs 30-10 | L739 「public static Vec2 operator -(Vec2 a, Vec2 b)」 |
| al 09-1 | 출력 Console.WriteLine | L30 「Console.WriteLine($"{i}번째 주사위: {dice}");」 | cs 01-5 | L237 「큰따옴표 안의 글자가 콘솔 창에 나왔습니다」 |
| al 09-5 | 출력 서식 `:F1`, 문자열 보간 | L228 「C# Chapter 02에서 본 대로 소수 첫째 자리까지만」 | cs 02-15 | L956 「Console.WriteLine($"F1: {hitRate:F1}");」 |
| al 09-5 | 정수 나눗셈과 실수 나눗셈 | L228 「C# Chapter 04의 정수 나눗셈 문제를 피할 수 있습니다」 | cs 04-3 | L134 「피연산자가 둘 다 정수이면 결과도 정수입니다」 |
| al 09-3 | if-else | L113 「if (roll < criticalChance)」 | cs 05-5 | L320 「합격이 아니면 "불합격"이라고 알려 주고 싶다면 **`else`**를 붙입니다」 |
| al 09-1 | for | L27 「for (int i = 1; i <= 5; i++)」 | cs 06-6 | L390 「는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 09-4 | 1차원 배열 초기화 목록 | L194 「int[] weights = { 10, 6, 3, 1 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 09-4 | 배열 인덱스와 Length | L174 「for (int i = 0; i < weights.Length; i++)」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다」 |
| al 09-5 | 배열 만들기 new int[n] | L261 「int[] counts = new int[items.Length];」 | cs 07-2 | L92 「배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다」 |
| al 09-7 | foreach | L402 「foreach (string order in orders)」 | cs 07-7 | L399 「는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다」 |
| al 09-4 | static 메서드 정의와 매개변수 | L171 「static int PickIndex(int[] weights, Random random)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**」 |
| al 09-4 | 반환값 return | L219 「`PickIndex`는 아이템 이름이 아니라 **인덱스**를 돌려줍니다」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 09-6 | 배열을 메서드에 넘기기 | L358 「배열은 참조로 넘어가므로 `Shuffle` 안에서 섞은 결과가」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다」 |
| al 09-1 | Random 객체와 Next | L12 「C# Chapter 24에서 뱀 게임의 먹이 자리를 정할 때」 | cs 24-7 | L472 「C#에서는 **`Random`** 클래스의 객체를 만들고」 |
| al 09-7 | Dictionary<string, int> | L367 「나온 순서를 C# Chapter 25의 `Dictionary`로 셉니다」 | cs 25-10 | L747 「는 **키**와 **값**을 한 쌍으로 담는 컬렉션입니다」 |
| al 09-7 | Dictionary 인덱서로 넣기 | L404 「right[order] = 0;」 | cs 25-12 | L921 「딕셔너리에 쌍을 넣는 방법은 두 가지입니다」 |
| al 10-1 | enum 선언과 enum 변수 (본문이 C# 29장을 직접 가리킴) | L12 「C# Chapter 29에서 `enum`으로 "정해진 몇 가지 중 하나"인 값을 만들고」 | cs 29-2 | L103 「C#에서는 `enum` 예약어로 선언합니다.」 |
| al 10-1 | enum 값을 `case`로 나누는 switch | L51 「case MonsterState.Idle:」 | cs 29-4 | L279 「`case` 뒤에 `enum` 멤버를 적고, 멤버마다 할 일을 씁니다.」 |
| al 10-1 | enum 값을 출력하면 멤버 이름이 나옴 | L44 「Console.WriteLine($"지금 상태: {state}");」 | cs 29-9 | L628 「지금까지 `Console.WriteLine(state)`가 이름을 출력한 것도」 |
| al 10-3 | enum을 매개변수·반환형으로 쓰기 | L134 「static MonsterState NextState(MonsterState state, int distance, int stateTurns)」 | cs 29-5 | L340 「매개변수, 반환형, 프로퍼티의 타입이 모두 됩니다.」 |
| al 10-5 | enum 배열 | L308 「MonsterState[] decided =」 | cs 29-3 | L223 「`enum`으로 배열도 만들 수 있습니다.」 |
| al 10-5 | enum 값의 `!=` 비교 | L320 「if (next != state)」 | cs 29-3 | L221 「`enum` 값은 `==`와 `!=`로 비교합니다.」 |
| al 10-3 | static 메서드 정의와 호출 | L163 「Console.WriteLine(NextState(MonsterState.Idle, 8, 0));」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 10-3 | 매개변수 | L112 「지금 상태와 거리, 그 상태로 지낸 턴 수를 받아 다음 상태를 돌려줍니다.」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 10-3 | 반환값과 return | L139 「if (distance <= DetectRange) { return MonsterState.Chase; }」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다.」 |
| al 10-5 | 배열 인덱스와 Length | L315 「for (int turn = 0; turn < decided.Length; turn++)」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다.」 |
| al 10-6 | 1차원 배열 초기화 목록 | L423 「int[] playerXs = { 10, 10, 10, 8, 6, 5, 5, 7, 10, 13, 13, 13 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.」 |
| al 10 연습 | foreach | L570 「foreach (string command in commands)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다.」 |
| al 10-5 | for | L315 「for (int turn = 0; turn < decided.Length; turn++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다.」 |
| al 10-1 | switch, if | L49 「switch (state)」 | cs 05-14 | L1526 「정해진 몇 개의 값 중 어느 것과 같은지에 따라 갈래를 나눌 때는 **`switch` 문**을 씁니다.」 |
| al 10-3 | 비교 연산자 (연습 1번의 문자열 `==` 포함) | L139 「if (distance <= DetectRange) { return MonsterState.Chase; }」 | cs 04-8 | L521 「**비교 연산자**는 두 값을 비교해 결과를 `bool` 값」 |
| al 10-1 | 변수, bool, 문자열 보간, const | L44 「Console.WriteLine($"지금 상태: {state}");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다.」 |
| al 10-1 | Console.WriteLine 출력 | L52 「Console.WriteLine("가만히 서 있다");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다.」 |
| al 11-1 | 출력 Console.WriteLine | L42 「Console.WriteLine($"{frame}프레임: x={x}");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 11-1 | 변수·자료형, 문자열 보간 | L42 「Console.WriteLine($"{frame}프레임: x={x}");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 11-5 | 정수 나눗셈, 캐스트, 논리 연산자 | L256 「`1 / fps`라고 쓰면 C# Chapter 04의 정수 나눗셈이 되어 `0`이 됩니다」 | cs 04-3 | L134 「피연산자가 둘 다 정수이면 결과도 정수입니다」 |
| al 11-2 | 조건문 if | L89 「if (Console.KeyAvailable)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 11-1 | 반복문 for, while | L34 「for (int frame = 1; frame <= 5; frame++)」 | cs 06-1 | L51 「**반복문**은 같은 문을 조건이 참인 동안 되풀이해서 실행하는 문입니다」 |
| al 11-4 | static 메서드 정의 | L185 「static float MoveOneSecond(int fps)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 11-4 | 매개변수 | L185 「static float MoveOneSecond(int fps)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 11-4 | 반환값 | L185 「static float MoveOneSecond(int fps)」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다」 |
| al 11-1 | Thread.Sleep | L63 「`Thread.Sleep(100)`은 C# Chapter 24에서 본 대로 0.1초 쉽니다」 | cs 20-1 | L18 「는 지정한 시간 동안 프로그램을 그 자리에 세워 두는 메서드입니다」 |
| al 11-2 | Console.KeyAvailable | L69 「C# Chapter 24에서 쓴 **`Console.KeyAvailable`**이 그 질문에 답합니다」 | cs 24-5 | L298 「은 지금 읽을 수 있는 키가 있는지를 알려 주는 `bool` 프로퍼티입니다」 |
| al 11-2 | Console.ReadKey, ConsoleKey | L91 「ConsoleKey key = Console.ReadKey(true).Key;」 | cs 24-4 | L221 「**`Console.ReadKey(true)`**는 키보드의 키 하나를 읽습니다」 |
| al 11-2 | Console.SetCursorPosition | L122 「그리기는 C# Chapter 24처럼 `Console.SetCursorPosition(0, 0)`으로 같은 자리에 덮어씁니다」 | cs 24-2 | L84 「**`Console.SetCursorPosition(x, y)`**는 커서를 원하는 칸으로 옮깁니다」 |
| al 11-2 | Console.CursorVisible | L81 「Console.CursorVisible = false;」 | cs 24-2 | L145 「**`Console.CursorVisible = false;`**는 깜빡이는 커서를 숨깁니다」 |
| al 11-2 | Console.Clear | L82 「Console.Clear();」 | cs 24-3 | L212 「첫 문장이 1초 동안 보이다가 `Console.Clear()`로 사라지고」 |
| al 11 연습 | ConsoleKey.Spacebar | L546 「`ConsoleKey.Spacebar`는 C# Chapter 24에서 본 `Space` 키 이름입니다」 | cs 24-4 | L232 「`ConsoleKey.Spacebar`, `ConsoleKey.Enter`」 |
| al 12-1 | 출력 Console.WriteLine | L44 「Console.WriteLine($"플레이어 {player}, 계단 {stairs}");」 | cs 01-4 | L131 「Console.WriteLine("Hello, World!");」 |
| al 12-1 | 문자열 보간 | L34 「return $"({X}, {Y})";」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 12-1 | 논리 연산자 && | L50 「bool same = player.X == stairs.X && player.Y == stairs.Y;」 | cs 04-9 | L617 「**논리 연산자**는 `bool` 값을 묶거나 뒤집어 새 `bool` 값을 만듭니다」 |
| al 12-2 | if | L138 「if (map[y, x] == 'E')」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 12-2 | for | L164 「for (int i = 0; i < enemies.Count; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 12-2 | 1차원 배열 초기화 목록 | L150 「string[] lines =」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 12-2 | foreach | L180 「foreach (Cell e in enemies)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 12-2 | static 메서드 정의와 반환 | L131 「static List<Cell> FindEnemies(char[,] map)」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다」 |
| al 12-1 | override ToString | L32 「public override string ToString()」 | cs 13-7 | L631 「그래서 `ToString()`을 재정의하면 객체를 바로 출력할 수 있습니다」 |
| al 12-1 | struct | L21 「struct Cell」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 12-1 | struct 생성자 | L26 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 12-1 | struct 대입은 값 복사, 본문이 C# 30장을 지목 | L66 「C# Chapter 30에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다」 | cs 30-3 | L141 「`struct` 변수를 다른 변수에 대입하면 필드 전체가 복사됩니다」 |
| al 12-2 | List<T>와 Add | L133 「List<Cell> enemies = new List<Cell>();」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」 |
| al 12-2 | List 안 struct 요소 수정 CS1612, 본문이 C# 30장을 지목 | L75 「C# Chapter 30에서 본 대로 `List`의 `enemies[i]`는 **복사본**을 돌려주므로」 | cs 30-9 | L619 「`get`이 복사본을 돌려주므로 `list[0].X = 7;`은 CS1612 오류가 납니다」 |
| al 12-3 | List<T>.RemoveAt | L227 「wrong.RemoveAt(i);」 | cs 16-12 | L944 「그 인덱스의 요소를 뺌, 뒤 요소는 한 칸씩 당겨짐」 |
| al 12-3 | 컬렉션 이니셜라이저, 본문이 C# 25장을 지목 | L253 「C# Chapter 25에서 본 것처럼 만들면서 값을 채우는 모양입니다」 | cs 25-2 | L71 「이렇게 만들면서 요소를 넣는 문법을 **컬렉션 이니셜라이저**라고 합니다」 |
| al 12-4 | Queue<T>, Enqueue, Dequeue, 본문이 C# 25장을 지목 | L268 「C# Chapter 25의 **`Queue`**가 바로 이 일을 합니다」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 12-4 | while | L289 「while (plan.Count > 0)」 | cs 06-3 | L76 「**`while`**은 조건식이 참인 동안 블록을 되풀이하는 반복문입니다」 |
| al 12-5 | Queue<T> | L334 「Queue<char> buffer = new Queue<char>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 12-6 | Queue<T>에 struct 담기 | L420 「Queue<Cell> cells = new Queue<Cell>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 12-6 | struct 생성자 | L423 「cells.Enqueue(new Cell(0, 0));」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 12-6 | Stack<T>, 본문이 C# 25장을 지목 | L461 「같은 코드에서 `Queue`를 C# Chapter 25의 `Stack`으로 바꾸면 결과가 완전히 달라집니다」 | cs 25-8 | L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」 |
| al 12 연습 | struct 생성자 | L495 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 12 연습 | List<T>와 Add | L527 「List<Cell> gold = new List<Cell>();」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」 |
| al 12 연습 | 컬렉션 이니셜라이저 | L587 「List<int> hp = new List<int> { 3, 0, 7, 0, 0, 2, 0 };」 | cs 25-2 | L71 「이렇게 만들면서 요소를 넣는 문법을 **컬렉션 이니셜라이저**라고 합니다」 |
| al 12 연습 | Queue<T> | L631 「Queue<char> buffer = new Queue<char>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 13-1 | Console.WriteLine 출력 | L92 「Console.WriteLine($"{c}의 이웃");」 | cs 01-6 | L253 「### 01-6 `Console.WriteLine`」 |
| al 13-1 | 문자열 보간 | L97 「갈 수 있나? {IsWalkable(map, nx, ny)}");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다.」 |
| al 13-3 | 단락 평가 | L276 「C# Chapter 04의 단락 평가 덕분에, 맵 밖이면 `IsWalkable`이 `false`로 끝나」 | cs 04-10 | L692 「왼쪽만 보고 결과가 정해지면 계산을 거기서 끊는다는 뜻으로 이것을 **단락 평가**라고 합니다.」 |
| al 13-1 | if 조건문 | L72 「if (map[y, x] == '#')」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다.」 |
| al 13-1 | for, 중첩 반복문 | L93 「for (int d = 0; d < 4; d++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다.」 |
| al 13-1 | 1차원 배열 초기화 목록 | L47 「static int[] DirX = { 0, 0, -1, 1 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.」 |
| al 13-1 | 문자열에서 인덱스로 글자 꺼내기 | L60 「map[y, x] = lines[y][x];」 | cs 07-13 | L834 「그래서 배열처럼 `[인덱스]`로 문자 하나를 꺼낼 수 있고」 |
| al 13-1 | 2차원 배열 | L54 「char[,] map = new char[height, width];」 | cs 07-16 | L1039 「`int[,]`는 "`int`의 2차원 배열"이라는 타입입니다.」 |
| al 13-1 | GetLength | L68 「y >= map.GetLength(0)」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다.」 |
| al 13-5 | foreach | L467 「foreach (Cell c in path)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다.」 |
| al 13-1 | 메서드 매개변수 | L66 「static bool IsWalkable(char[,] map, int x, int y)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 13-1 | 반환형과 return | L63 「        return map;」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다.」 |
| al 13-5 | 배열을 메서드에 넘기면 호출한 쪽도 바뀜 | L485 「배열은 참조로 넘어가므로 `Bfs`가 채운 내용이 `Main`의 `parent`에 남습니다.」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다.」 |
| al 13-1 | static 필드 | L23 「`Program` 안, 메서드 밖에 C# Chapter 11의 `static` 필드로 둡니다.」 | cs 11-2 | L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다.」 |
| al 13-1 | ToString 재정의 | L39 「public override string ToString()」 | cs 13-7 | L631 「`ToString()`은 `object`에 `virtual`로 정의되어 있고」 |
| al 13-5 | List<T>, Count | L429 「List<Cell> path = new List<Cell>();」 | cs 16-11 | L854 「가장 많이 쓰는 것이 **리스트** `List<T>`입니다.」 |
| al 13-5 | List의 Insert(0, 값) | L438 「path.Insert(0, c);」 | cs 16-12 | L943 「그 인덱스에 값을 끼워 넣음, 뒤 요소는 한 칸씩 밀림」 |
| al 13-1 | struct | L28 「struct Cell」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다.」 |
| al 13-2 | Queue<T>, Enqueue, Dequeue, Count | L153 「Queue<Cell> cells = new Queue<Cell>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다.」 |
| al 13-1 | struct의 생성자 | L33 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다.」 |
| al 13-1 | struct의 ToString 재정의 | L41 「return $"({X}, {Y})";」 | cs 30-2 | L89 「Chapter 13에서 `class`에 하던 대로 `public override string ToString()`을 만들어」 |
| al 13-5 | struct 배열 | L459 「Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];」 | cs 30-9 | L618 「배열의 요소 `arr[0]`은 배열 안의 칸, 곧 변수 그 자체입니다.」 |
| al 14-1 | 콘솔 출력 Console.WriteLine | L89 「Console.WriteLine();」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 14-1 | 변수, 문자열 보간 | L120 「Console.WriteLine($"턴 {turn}  적 {enemies.Count}마리  Esc로 끝내기   ");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 14 연습 | 나머지 연산 % | L577 「나머지 연산 `%`는 C# Chapter 04에서 배웠습니다」 | cs 04-4 | L232 「`%`는 나눗셈의 **나머지**를 구하는 연산자입니다」 |
| al 14-1 | 조건문 if, else if | L25 「if (map[y, x] == target)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 14-4 | 반복문 for, while (true), break, continue | L389 「반복 안의 `continue`는 C# Chapter 06에서 본 대로 그 이웃을 건너뛰고 다음 방향으로 넘어갑니다」 | cs 06-11 | L1023 「**`continue`**는 이번 회차의 남은 본문을 건너뛰고 다음 회차로 넘어가는 문입니다」 |
| al 14-1 | 1차원 배열 초기화 목록 | L95 「string[] lines =」 | cs 07-3 | L167 「넣을 값을 미리 알고 있다면 배열을 만들면서 값을 한꺼번에 넣을 수 있습니다」 |
| al 14-3 | foreach | L284 「foreach (Cell e in enemies)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 14-1 | 2차원 배열 | L108 「char[,] map = LoadMap(lines);」 | cs 07-16 | L1039 「`int[,]`는 "`int`의 2차원 배열"이라는 타입입니다」 |
| al 14-1 | 2차원 배열 GetLength | L21 「for (int y = 0; y < map.GetLength(0); y++)」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다」 |
| al 14-1 | static 메서드 정의와 호출 | L51 「static bool SameCell(Cell a, Cell b)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 14-1 | 매개변수 | L56 「static int EnemyIndexAt(List<Cell> enemies, Cell c)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 14-1 | 반환값 return | L53 「return a.X == b.X && a.Y == b.Y;」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 14-4 | static 필드 | L326 「Cell n = new Cell(e.X + DirX[d], e.Y + DirY[d]);」 | cs 11-2 | L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다」 |
| al 14-2 | ToString 재정의한 값의 보간 출력 | L214 「Console.WriteLine($"{turn}턴: 적 {enemy}");」 | cs 13-7 | L701 「`ToString()`을 재정의할 때는 반드시 `public override string ToString()`으로 적습니다」 |
| al 14-1 | List<T> 생성, Add, Count, 인덱스 | L36 「List<Cell> enemies = new List<Cell>();」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」 |
| al 14-2 | struct 값 복사 | L248 「`Cell`은 값 복사이기 때문입니다」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 14-1 | Console.SetCursorPosition | L70 「Console.SetCursorPosition(0, 0);」 | cs 24-2 | L84 「**`Console.SetCursorPosition(x, y)`**는 커서를 원하는 칸으로 옮깁니다」 |
| al 14-1 | Console.CursorVisible | L114 「Console.CursorVisible = false;」 | cs 24-2 | L145 「**`Console.CursorVisible = false;`**는 깜빡이는 커서를 숨깁니다」 |
| al 14-1 | Console.Clear | L115 「Console.Clear();」 | cs 24-3 | L161 「화면 전체를 지우고 커서를 `(0, 0)`으로」 |
| al 14-1 | Console.ReadKey, ConsoleKey | L122 「ConsoleKey key = Console.ReadKey(true).Key;」 | cs 24-4 | L221 「**`Console.ReadKey(true)`**는 키보드의 키 하나를 읽습니다」 |
| al 14-5 | Console.ReadKey, ConsoleKey | L441 「ConsoleKey key = Console.ReadKey(true).Key;」 | cs 24-4 | L231 「그 가운데 `.Key`가 어떤 키인지를 나타내는 **`ConsoleKey`** 타입의 값입니다」 |
| al 14-1 | 생성자가 있는 struct | L27 「return new Cell(x, y);」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 14-2 | struct를 메서드에 넘기면 복사본 | L248 「로 받아야 적이 움직입니다」 | cs 30-5 | L300 「`struct`를 메서드의 인자로 넘기면 매개변수에 복사본이 들어갑니다」 |
| al 15-1 | 출력 Console.Write, Console.WriteLine | L42 「Console.Write(map[y, x]);」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다.」 |
| al 15-3 | float와 f 리터럴, 문자열 보간 | L149 「float floorRatio = 0.4f;」 | cs 02-6 | L378 「`float` 리터럴은 숫자 뒤에 `f`를 붙입니다.」 |
| al 15-3 | 캐스트 (int) | L201 「`(int)`는 C# Chapter 04의 캐스트로, `89.6`에서 소수 부분을 버립니다.」 | cs 04-3 | L139 「값 앞에 괄호로 타입 이름을 적으면 그 값을 그 타입으로 바꿉니다. 이것을 **캐스트**라고 합니다.」 |
| al 15-2 | if와 논리 연산자로 합친 조건 | L103 「if (nx >= 1 && nx <= width - 2 && ny >= 1 && ny <= height - 2)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다.」 |
| al 15-1 | 중첩 for, 15-3부터 while | L28 「for (int x = 0; x < width; x++)」 | cs 06-13 | L1261 「반복문 안에 반복문이 있는 것을 **중첩 반복문**이라고 합니다.」 |
| al 15-1 | 2차원 배열 | L25 「char[,] map = new char[height, width];」 | cs 07-16 | L1039 「`int[,]`는 "`int`의 2차원 배열"이라는 타입입니다.」 |
| al 15-1 | GetLength | L38 「for (int y = 0; y < map.GetLength(0); y++)」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다.」 |
| al 15-2 | 1차원 배열 인덱스 | L101 「int nx = walker.X + DirX[d];」 | cs 07-4 | L233 「**인덱스**는 0부터 시작합니다.」 |
| al 15 연습 | 배열 초기화 목록 | L522 「static int[] DirX = { 0, 0, -1, 1 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.」 |
| al 15-1 | static 메서드 정의와 호출 | L36 「static void PrintMap(char[,] map)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고, 만든 메서드를 이름으로 불러 실행하는 것을 **호출**한다고 합니다.」 |
| al 15-1 | 매개변수 | L23 「static char[,] FillWalls(int width, int height)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 15-1 | 반환값과 return | L33 「return map;」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다.」 |
| al 15-1 | 배열을 메서드에 넘기고 돌려받기 | L50 「char[,] map = FillWalls(12, 5);」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다.」 |
| al 15-2 | new로 객체 만들기, 객체의 메서드 호출 | L93 「Random random = new Random(1);」 | cs 09-2 | L143 「`new 클래스이름()`으로 만든 실물을 **객체**라고 합니다.」 |
| al 15-2 | static 필드 | L85 「`Program` 맨 위에 `DirX`, `DirY`를 넣은 뒤」 | cs 11-2 | L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다.」 |
| al 15 연습 | ToString 재정의 | L514 「public override string ToString()」 | cs 13-7 | L631 「그래서 `ToString()`을 재정의하면 객체를 바로 출력할 수 있습니다.」 |
| al 15-5 | List<T>, Add, Count, 인덱스 | L318 「List<Cell> cells = new List<Cell>();」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다.」 |
| al 15-5 | using System.Collections.Generic | L313 「15-4 코드의 맨 위에 `using System.Collections.Generic;`을 더하고」 | cs 16-11 | L856 「맨 위에 `using System.Collections.Generic;`을 적습니다.」 |
| al 15-5 | RemoveAt | L336 「freeCells.RemoveAt(index);」 | cs 16-12 | L1003 「`RemoveAt(2)`는 그때 2번에 있던 `방패`를 뺐습니다.」 |
| al 15-2 | Random, Next, 시드를 넣은 Random | L100 「int d = random.Next(4);」 | cs 24-7 | L472 「C#에서는 **`Random`** 클래스의 객체를 만들고 **`Next`** 메서드로 난수를 받습니다.」 |
| al 15 연습 | Queue<T>, Enqueue, Dequeue | L879 「Queue<Cell> queue = new Queue<Cell>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다.」 |
| al 15-2 | 생성자가 있는 struct | L95 「Cell walker = new Cell(width / 2, height / 2);」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다.」 |
| al 15 연습 | struct 정의 | L508 「public Cell(int x, int y)」 | cs 30-1 | L18 「만드는 모양도 거의 같고, 맨 앞의 예약어만 `struct`입니다.」 |
| al 16-3 | 출력 Console.WriteLine, Console.Write | L229 「Console.WriteLine();」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 16-1 | const, 자료형 int·float·bool·char·string, 문자열 보간 | L74 「const int Width = 40;」 | cs 02-11 | L680 「자료형 앞에 `const`를 붙이면 값을 바꿀 수 없는 **상수**가 됩니다」 |
| al 16-3 | 비교·논리 연산자, 복합 대입, 증감 | L193 「return a.X == b.X && a.Y == b.Y;」 | cs 04-9 | L617 「**논리 연산자**는 `bool` 값을 묶거나 뒤집어 새 `bool` 값을 만듭니다」 |
| al 16-2 | if, else if, else, switch | L164 「if (dist[c.Y, c.X] < SafeDistance)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 16-2 | for, while, break | L155 「for (int i = 0; i < 4; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 16-1 | 1차원 배열과 초기화 목록 | L86 「static int[] DirX = { 0, 0, -1, 1 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 16-1 | 2차원 배열 | L94 「static char[,] dungeon;」 | cs 07-16 | L1033 「게임의 맵이나 바둑판처럼 가로세로로 칸이 늘어선 자료에는 **2차원 배열**을 씁니다」 |
| al 16-2 | GetLength | L140 「Cell[,] parent = new Cell[dungeon.GetLength(0), dungeon.GetLength(1)];」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다」 |
| al 16-4 | foreach | L443 「foreach (Enemy e in enemies)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 16-1 | static 메서드 정의 | L27 「코드는 **메서드를 역할별로 나눠** 씁니다」 | cs 08-1 | L97 「C#에서 이런 묶음을 **메서드**(method)라고 합니다」 |
| al 16-2 | 매개변수 | L119 「static Cell TakeRandom(List<Cell> freeCells, Random random)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 16-2 | 반환값과 return | L124 「return picked;」 | cs 08-4 | L551 「돌려주는 값을 **반환값**이라고 합니다」 |
| al 16-1 | 클래스 정의와 필드 | L53 「class Enemy」 | cs 09-2 | L141 「클래스 안에 선언한 변수를 **필드**라고 합니다」 |
| al 16-1 | 생성자 | L107 「`Enemy`의 생성자는 위치와 HP를 받고, 상태는 늘 `Patrol`에서 시작합니다」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 16-1 | public 필드 | L55 「public Cell Pos;」 | cs 09-9 | L728 「지금까지는 필드에 `public`을 붙였기 때문에 `Main`에서 필드를 마음대로 바꿀 수 있었습니다」 |
| al 16-1 | 객체 변수는 참조 | L106 「적은 위치, HP, 상태를 매 턴 고치므로 참조로 다루는 `class`가 편합니다」 | cs 09-5 | L360 「이렇게 객체를 가리키는 값을 **참조**라고 합니다」 |
| al 16-1 | static 필드 | L41 「C# Chapter 11의 **`static` 필드**로 `Program` 안에 한 번만 둡니다」 | cs 11-2 | L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다」 |
| al 16-1 | List<T> | L96 「static List<Enemy> enemies;」 | cs 16-11 | L854 「C#이 준비한 컬렉션 가운데 가장 많이 쓰는 것이 **리스트** `List<T>`입니다」 |
| al 16-2 | List<T>의 Count, RemoveAt, for 순회 | L123 「freeCells.RemoveAt(index);」 | cs 16-12 | L1003 「`RemoveAt(2)`는 그때 2번에 있던 `방패`를 뺐습니다」 |
| al 16-1 | struct 선언 | L43 「Chapter 12의 `struct Cell`을 그대로 붙여 넣습니다」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 16-1 | Random, Next | L93 「static Random random;」 | cs 24-7 | L472 「C#에서는 **`Random`** 클래스의 객체를 만들고」 |
| al 16-3 | Console.SetCursorPosition | L210 「Console.SetCursorPosition(0, 0);」 | cs 24-2 | L84 「**`Console.SetCursorPosition(x, y)`**는 커서를 원하는 칸으로 옮깁니다」 |
| al 16-3 | Console.CursorVisible | L296 「Console.CursorVisible = false;」 | cs 24-2 | L145 「**`Console.CursorVisible = false;`**는 깜빡이는 커서를 숨깁니다」 |
| al 16-3 | Console.Clear | L297 「Console.Clear();」 | cs 24-3 | L154 「**`Console.Clear()`**는 화면을 모두 지우고」 |
| al 16-3 | Console.ReadKey(true) | L304 「ConsoleKey key = Console.ReadKey(true).Key;」 | cs 24-4 | L221 「**`Console.ReadKey(true)`**는 키보드의 키 하나를 읽습니다」 |
| al 16-3 | ConsoleKey | L244 「if (key == ConsoleKey.UpArrow」 | cs 24-4 | L232 「`ConsoleKey`도 `ConsoleColor`처럼 이름이 정해진 값입니다」 |
| al 16-7 | Queue<T> | L646 「Queue<Cell> queue = new Queue<Cell>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 16-1 | enum | L46 「enum MonsterState」 | cs 29-2 | L103 「**열거형**은 정해진 선택지 몇 개에 이름을 붙여 만든 새 타입입니다」 |
| al 16-4 | enum과 switch | L391 「case MonsterState.Patrol:」 | cs 29-4 | L279 「`case` 뒤에 `enum` 멤버를 적고, 멤버마다 할 일을 씁니다」 |
| al 16-7 | struct의 생성자 | L554 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 16-1 | List<T>에 든 struct는 복사본 | L106 「C# Chapter 30에서 본 대로 `List`에 든 `struct`는 꺼낼 때마다 복사본이라」 | cs 30-9 | L619 「`List<T>`의 `list[0]`은 **인덱서**라는 특별한 프로퍼티를 부르는 것입니다」 |
| al 17-2 | 출력 Console.Write | L92 「Console.Write(map[y, x]);」 | cs 01-7 | L351 「`Console.Write`는 `WriteLine`처럼 글자를 출력하지만」 |
| al 17-2 | 변수, 문자열 보간 | L96 「Console.WriteLine($"도착까지 꺼낸 칸 {taken}개, 실제 최단 거리 16걸음");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 17-2 | 논리 연산자 &&, ! | L57 「if (IsWalkable(map, nx, ny) && !visited[ny, nx])」 | cs 04-9 | L617 「**논리 연산자**는 `bool` 값을 묶거나 뒤집어 새 `bool` 값을 만듭니다」 |
| al 17-2 | 조건문 if | L47 「if (c.X == goal.X && c.Y == goal.Y)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 17-2 | 반복문 while, for | L43 「while (queue.Count > 0)」 | cs 06-3 | L76 「**`while`**은 조건식이 참인 동안 블록을 되풀이하는 반복문입니다」 |
| al 17-2 | 1차원 배열 초기화 목록 | L69 「string[] lines =」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 17-2 | 2차원 배열 | L37 「bool[,] visited = new bool[map.GetLength(0), map.GetLength(1)];」 | cs 07-16 | L1039 「`int[,]`는 "`int`의 2차원 배열"이라는 타입입니다」 |
| al 17-2 | 2차원 배열 순회 GetLength | L88 「for (int y = 0; y < map.GetLength(0); y++)」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다」 |
| al 17-2 | static 메서드 정의, 매개변수 | L35 「static int CountUntilGoal(char[,] map, Cell start, Cell goal)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 17-2 | 반환값 return | L49 「return taken;」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다」 |
| al 17-2 | 메서드에 넘긴 배열의 요소 바꾸기 | L51 「map[c.Y, c.X] = '+';」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다」 |
| al 17-2 | Queue<T> | L38 「Queue<Cell> queue = new Queue<Cell>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 17-3 | 문자열 인덱스 | L156 「if (lines[y][x] == '#')」 | cs 07-13 | L834 「배열처럼 `[인덱스]`로 문자 하나를 꺼낼 수 있고」 |
| al 17-3 | static 메서드 정의, 매개변수 | L136 「static int Manhattan(int x1, int y1, int x2, int y2)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 17 연습 | 메서드 호출 | L277 「Console.WriteLine($"(0, 0): {Manhattan(0, 0, 6, 2)}");」 | cs 08-2 | L127 「만든 메서드를 이름으로 불러 실행하는 것을 **호출**한다고 합니다」 |
| al 18-1 | 콘솔 출력 Console.WriteLine | L40 「Console.WriteLine(line);」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 18-1 | 변수, 문자열 보간 | L28 「string line = $"{turn}턴";」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 18 연습 | 입력 ReadLine, int.Parse | L647 「int a = int.Parse(Console.ReadLine());」 | cs 03-6 | L386 「은 숫자 모양의 문자열을 `int` 값으로 바꿔 돌려줍니다」 |
| al 18-1 | 나머지 연산자 % (본문이 C# 장을 직접 가리킴) | L13 「나머지 연산자 `%`는 C# Chapter 04에서 배웠습니다」 | cs 04-4 | L232 「`%`는 나눗셈의 **나머지**를 구하는 연산자입니다」 |
| al 18-1 | 조건문 if | L30 「if (turn % 2 == 0)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 18-1 | 반복문 for, while | L26 「for (int turn = 1; turn <= 6; turn++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 18-4 | foreach | L223 「foreach (int d in small)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다」 |
| al 18-7 | 1차원 배열 초기화 목록 | L414 「int[] values = { 0, 5, 13, 255 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 18-8 | 문자열을 foreach로 한 글자씩 순회 | L459 「foreach (char c in text)」 | cs 07-13 | L885 「`foreach (char c in name)`은 글자를 하나씩 `char` 변수 `c`에 꺼냅니다」 |
| al 18-5 | static 메서드 정의와 호출 | L294 「int tile = Gcd(1920, 1080);」 | cs 08-2 | L127 「만든 메서드를 이름으로 불러 실행하는 것을 **호출**한다고 합니다」 |
| al 18-5 | 매개변수와 인자 | L280 「static int Gcd(int a, int b)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 18-5 | 반환형과 return | L289 「    return a;」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 18-6 | 메서드가 다른 메서드를 호출 | L343 「return a / Gcd(a, b) * b;」 | cs 08-8 | L1288 「메서드 안에서 다른 메서드를 호출할 수 있습니다」 |
| al 18-7 | return으로 일찍 끝내기 | L400 「return "0";」 | cs 08-6 | L961 「**메서드를 그 자리에서 끝내는** 일을 합니다」 |
| al 18-4 | List<T> 선언과 Add | L207 「List<int> small = new List<int>();」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」 |
| al 18-4 | List<T>의 Count와 인덱스로 for 순회 | L227 「for (int k = big.Count - 1; k >= 0; k--)」 | cs 16-12 | L939 「`for`의 조건에는 `Length` 대신 `Count`를 씁니다」 |
| al 19-1 | 콘솔 출력 Console.WriteLine | L28 「Console.WriteLine("발사!");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 19-2 | 문자열 보간 (그 밖에 long, 문자열 연결) | L77 「Console.WriteLine($"Gcd({a}, {b}) -> Gcd({b}, {a % b})");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 19-2 | 나머지 연산자 % | L78 「return Gcd(b, a % b);」 | cs 04-4 | L232 「`%`는 나눗셈의 **나머지**를 구하는 연산자입니다」 |
| al 19-1 | if | L26 「if (n == 0)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 19-5 | for | L237 「for (int n = 1; n <= 10; n++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 19-4 | 배열 초기화 목록 | L190 「int[] values = { 0, 1, 5, 10, 20 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 19-4 | foreach | L192 「foreach (int n in values)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다」 |
| al 19-7 | 크기를 정해 배열 만들기 new long[n + 1], 인덱스 접근 | L356 「memo = new long[n + 1];」 | cs 07-2 | L92 「배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다」 |
| al 19-1 | static 메서드 정의와 호출 | L24 「static void CountDown(int n)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 19-1 | 매개변수와 인자 | L33 「CountDown(n - 1);」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 19-1 | return으로 메서드 일찍 끝내기 | L55 「`n == 0`일 때는 더 부르지 않고 `return`으로 끝냅니다」 | cs 08-6 | L961 「`return`은 값을 돌려주는 일과 함께 **메서드를 그 자리에서 끝내는** 일을 합니다」 |
| al 19-1 | 메서드 안에서 메서드 호출 (본문이 C# 08장을 직접 가리킴) | L15 「C# Chapter 08에서 메서드 안에서 다른 메서드를 불렀습니다」 | cs 08-8 | L1288 「메서드 안에서 다른 메서드를 호출할 수 있습니다」 |
| al 19-2 | 반환형과 반환값 | L70 「static int Gcd(int a, int b)」 | cs 08-4 | L548 「계산한 결과를 호출한 쪽에 **돌려주는** 메서드를 만들려면 두 가지가 필요합니다」 |
| al 19-6 | static 필드 (본문이 C# 11장을 직접 가리킴) | L273 「호출 횟수를 C# Chapter 11의 `static` 필드로 세어 확인해 봅시다」 | cs 11-2 | L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다」 |
| al 19-7 | static 필드 (배열) | L331 「static long[] memo;」 | cs 11-2 | L101 「이런 필드를 **정적 필드**라고 합니다」 |
| al 19 연습 | static 필드 (연습 3 정답) | L523 「static long[] memo;」 | cs 11-2 | L101 「이런 필드를 **정적 필드**라고 합니다」 |
| al 20-2 | Console.Write 출력 | L63 「Console.Write(map[y, x]);」 | cs 01-7 | L351 「글자를 출력하지만 **줄을 바꾸지 않습니다**」 |
| al 20-2 | char 자료형 | L69 「static void Fill(char[,] map, int x, int y, char from, char to)」 | cs 02-9 | L551 「**`char`**는 **문자** 한 개를 담는 자료형입니다」 |
| al 20-2 | 비교 연산자 | L75 「if (map[y, x] != from)」 | cs 04-8 | L521 「**비교 연산자**는 두 값을 비교해 결과를 `bool` 값」 |
| al 20-2 | if | L119 「`Fill`의 첫 `if`는 맵 밖, 둘째 `if`는 `from`이 아닌 칸에서 멈추는 종료 조건입니다」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 20-2 | for | L47 「for (int y = 0; y < height; y++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 20-2 | 1차원 배열 초기화 목록 | L89 「string[] lines =」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 20-2 | 문자열 인덱스 | L51 「map[y, x] = lines[y][x];」 | cs 07-13 | L834 「배열처럼 `[인덱스]`로 문자 하나를 꺼낼 수 있고」 |
| al 20-2 | 2차원 배열 | L45 「char[,] map = new char[height, width];」 | cs 07-16 | L1033 「가로세로로 칸이 늘어선 자료에는 **2차원 배열**을 씁니다」 |
| al 20-2 | 메서드 정의와 호출 | L57 「static void PrintMap(char[,] map)」 | cs 08-2 | L127 「만든 메서드를 이름으로 불러 실행하는 것을 **호출**한다고 합니다」 |
| al 20-2 | 매개변수 | L69 「static void Fill(char[,] map, int x, int y, char from, char to)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 20-2 | 반환값 | L41 「static char[,] LoadMap(string[] lines)」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 20-2 | return으로 일찍 끝내기 | L32 「종료 조건은 두 가지입니다. 맵 밖이면 멈추고」 | cs 08-6 | L961 「**메서드를 그 자리에서 끝내는** 일을 합니다」 |
| al 20-2 | 배열을 메서드에 넘겨 요소 바꾸기 | L80 「map[y, x] = to;」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다」 |
| al 20-5 | static 필드 | L307 「static int painted = 0;」 | cs 11-2 | L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다」 |
| al 20-6 | 생성자 | L385 「public Cell(int x, int y)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 20-6 | ToString 재정의 | L391 「public override string ToString()」 | cs 13-7 | L701 「`ToString()`을 재정의할 때는 반드시 `public override string ToString()`으로 적습니다」 |
| al 20-6 | struct | L380 「struct Cell」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 20-6 | Stack<T> | L372 「이 일을 C# Chapter 25의 `Stack`에 직접 맡기면 됩니다」 | cs 25-8 | L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」 |
| al 20-6 | 생성자가 있는 struct | L385 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 20 연습 | 1차원 배열 초기화 목록 | L647 「char[] labels = { 'A', 'B', 'C' };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 20 연습 | Stack<T> | L724 「Stack<Cell> stack = new Stack<Cell>();」 | cs 25-8 | L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」 |
| al 20 연습 | 생성자가 있는 struct | L699 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 21-1 | 콘솔 출력 Console.Write | L34 「Console.Write(v + " ");」 | cs 01-7 | L351 「글자를 출력하지만 **줄을 바꾸지 않습니다**」 |
| al 21-1 | 변수 선언과 대입 | L25 「int temp = a[i];」 | cs 02-2 | L107 「변수를 다루는 동작은 세 가지입니다.」 |
| al 21 연습 | 문자열 Length | L603 「while (j >= 0 && words[j].Length > key.Length)」 | cs 03-10 | L821 「**`Length`**는 문자열에 든 글자 수입니다.」 |
| al 21-4 | 단락 평가 (본문이 C# 04장을 직접 가리킴) | L254 「C# Chapter 04의 단락 평가 덕분에 `j`가 `-1`이 되면 `a[j]`를 읽지 않습니다.」 | cs 04-10 | L692 「이것을 **단락 평가**라고 합니다.」 |
| al 21-2 | if | L96 「if (a[i] > a[i + 1])」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다.」 |
| al 21-2 | for, 중첩 반복, while, break | L94 「for (int i = 0; i < n - 1 - pass; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다.」 |
| al 21-1 | 1차원 배열 초기화 목록 | L41 「int[] scores = { 5, 3, 8, 1, 4 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다.」 |
| al 21-1 | foreach | L32 「foreach (int v in a)」 | cs 07-7 | L399 「값을 처음부터 끝까지 읽기만 할 때는 **`foreach`** 문이 더 간단합니다.」 |
| al 21-2 | 배열 Length | L91 「int n = a.Length;」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다.」 |
| al 21-5 | 개수만 정해 배열 만들기 | L271 「int[] b = new int[a.Length];」 | cs 07-2 | L92 「배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다.」 |
| al 21 연습 | new int[] { ... } | L515 「Run(new int[] { 2, 1, 3, 4, 5 });」 | cs 07-3 | L229 「`{ ... }`만 쓰는 짧은 모양은 변수를 선언하는 줄에서만 쓸 수 있습니다.」 |
| al 21 연습 | string[] | L614 「string[] words = { "sword", "bow", "axe", "shield", "dagger" };」 | cs 07-2 | L108 「`string[]`은 `string` 배열입니다.」 |
| al 21-1 | 메서드 정의와 호출 | L23 「static void Swap(int[] a, int i, int j)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 21-1 | 매개변수와 인자 | L44 「Swap(scores, 0, 3);」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 21-2 | 메서드가 메서드를 부름 | L98 「Swap(a, i, i + 1);」 | cs 08-8 | L1288 「메서드 안에서 다른 메서드를 호출할 수 있습니다.」 |
| al 21-5 | 반환값과 return | L286 「static int BubbleSort(int[] a)」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다.」 |
| al 21-5 | 배열을 돌려주는 메서드 | L269 「static int[] Copy(int[] a)」 | cs 08-10 | L1469 「새 배열을 만들어 돌려주는 `CreateHps`」 |
| al 21-6 | 클래스 정의 (본문이 C# 09장을 직접 가리킴) | L382 「이름과 점수를 함께 다루므로 C# Chapter 09의 클래스로 묶고」 | cs 09-2 | L100 「클래스는 `class` 예약어 뒤에 이름을 적고」 |
| al 21-6 | 필드 | L389 「public string Name;」 | cs 09-3 | L165 「객체마다 자기 필드를 따로 가집니다.」 |
| al 21-6 | 생성자 | L392 「public ScoreEntry(string name, int score)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다.」 |
| al 21-6 | 객체 배열 | L449 「`ScoreEntry[]`는 클래스 객체를 담은 배열입니다.」 | cs 09-12 | L1078 「`Monster[]`는 몬스터 객체를 담는 배열입니다.」 |
| al 22-1 | 출력 Console.WriteLine | L42 「Console.WriteLine($"56 찾기: {index}번 칸, 비교 {c1}번");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 22-1 | 변수, 문자열 보간 | L45 「Console.WriteLine($"50 찾기: {index}번 칸, 비교 {c2}번");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 22 연습 | 문자열 Length | L484 「if (a.Length != b.Length)」 | cs 03-10 | L821 「**`Length`**는 문자열에 든 글자 수입니다.」 |
| al 22-3 | 정수 나눗셈 | L97 「int mid = low + (high - low) / 2;」 | cs 04-3 | L134 「피연산자가 둘 다 정수이면 결과도 정수입니다」 |
| al 22-3 | 조건문 if, else if | L104 「else if (a[mid] < target)」 | cs 05-6 | L433 「경우가 셋 이상이면 **`else if`**로 갈래를 이어 붙입니다」 |
| al 22-1 | 반복문 for, while, break | L26 「for (int i = 0; i < a.Length; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 22-1 | 1차원 배열 초기화 목록 | L39 「int[] items = { 3, 8, 12, 17, 25, 31, 42, 56, 63, 77 };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 22-1 | 배열 Length | L26 「for (int i = 0; i < a.Length; i++)」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다」 |
| al 22-4 | 크기만 정해 배열 만들기 | L193 「int[] big = new int[1000000];」 | cs 07-2 | L92 「배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다.」 |
| al 22-4 | foreach | L200 「foreach (int t in targets)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다」 |
| al 22-1 | static 메서드 정의, 매개변수 | L23 「static int LinearSearch(int[] a, int target, out int compares)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 22-1 | 반환값 return | L58 「같은 값을 만나면 `return i;`로 칸 번호를 돌려주고 바로 끝납니다」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다」 |
| al 22-1 | out 매개변수 | L16 「C# Chapter 08의 `out` 매개변수로 하나 더 돌려줍니다」 | cs 08-12 | L1625 「이럴 때 **`out` 매개변수**를 씁니다」 |
| al 22-5 | List<T> | L236 「C#의 `List<T>`에는 훨씬 빠른 방법으로 짠 정렬 메서드 **`Sort()`**가 이미 들어 있습니다」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」 |
| al 22-6 | 클래스, 필드 | L290 「public string Name;」 | cs 09-2 | L100 「클래스는 `class` 예약어 뒤에 이름을 적고, 중괄호 안에 담을 값을 변수처럼 선언해서 만듭니다」 |
| al 22-6 | 생성자 | L293 「public Player(string name, int score)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 22-6 | 객체를 담는 List | L304 「List<Player> players = new List<Player>」 | cs 16-13 | L1019 「`T` 자리에는 내가 만든 클래스도 들어갑니다」 |
| al 22-6 | CompareTo | L280 「이 규칙은 C# Chapter 16의 `CompareTo`가 돌려주는 값과 똑같습니다」 | cs 16-8 | L514 「`a.CompareTo(b)`는 `a`와 `b`를 비교해 정수 하나를 돌려줍니다」 |
| al 22-6 | 람다 식 | L10 「C# 과정 Chapter 17 **람다**를 아직 읽지 않았다면 먼저 읽고 오세요」 | cs 17-3 | L192 「**람다 식**은 이 메서드를 이름 없이 그 자리에서 바로 적는 방법입니다」 |
| al 22-6 | 정렬 기준을 넘기는 비교 람다 | L280 「C# Chapter 17의 `Array.Sort`에 넘긴 람다와 같은 모양입니다」 | cs 17-8 | L520 「비교 람다는 요소 두 개 `a`, `b`를 받아 정수 하나를 돌려줍니다」 |
| al 22-6 | List.Sort에 람다 넘기기 | L312 「players.Sort((a, b) => b.Score.CompareTo(a.Score));」 | cs 17-10 | L692 「리스트의 메서드는 `list.Sort(...)`처럼 리스트 변수 뒤에 점을 찍고 부릅니다」 |
| al 22-7 | 문 람다 | L340 「C# Chapter 17에서 배운 **문 람다**입니다」 | cs 17-4 | L264 「`{ }` 블록인 람다를 **문 람다**라고 합니다」 |
| al 22 연습 | 문 람다 | L464 「`List<string>`과 `Sort`에 문 람다를 쓰고, 글자 수는 `.Length`로 구합니다」 | cs 17-4 | L264 「`{ }` 블록인 람다를 **문 람다**라고 합니다」 |
| al 23-1 | 출력 Console.WriteLine | L64 「Console.WriteLine($"맨 위: {stack.Peek()}");」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 23-1 | 변수·자료형, 문자열 보간 | L64 「Console.WriteLine($"맨 위: {stack.Peek()}");」 | cs 02-14 | L886 「문자열 앞에 `$`를 붙이면 문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 23-3 | 나머지 연산자 % | L200 「칸 수가 5이면 `(4 + 1) % 5`가 0입니다」 | cs 04-4 | L232 「`%`는 나눗셈의 **나머지**를 구하는 연산자입니다」 |
| al 23-2 | 조건문 if | L119 「if (IsFull())」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 23-2 | 반복문 while, for, continue | L155 「while (!stack.IsEmpty())」 | cs 06-3 | L76 「**`while`**은 조건식이 참인 동안 블록을 되풀이하는 반복문입니다」 |
| al 23-1 | 1차원 배열 new int[n] | L28 「items = new int[capacity];」 | cs 07-2 | L92 「배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다」 |
| al 23-2 | 배열 Length | L114 「return count == items.Length;」 | cs 07-4 | L235 「배열 이름 뒤에 `.Length`를 붙이면 배열의 길이를 얻습니다」 |
| al 23-5 | 문자열을 foreach로 한 글자씩 순회 | L324 「foreach (char c in text)」 | cs 07-13 | L885 「`foreach (char c in name)`은 글자를 하나씩 `char` 변수 `c`에 꺼냅니다」 |
| al 23-6 | 2차원 배열 | L418 「char[,] map = new char[lines.Length, lines[0].Length];」 | cs 07-16 | L1033 「게임의 맵이나 바둑판처럼 가로세로로 칸이 늘어선 자료에는 **2차원 배열**을 씁니다」 |
| al 23-6 | 2차원 배열 GetLength | L405 「y >= map.GetLength(0)」 | cs 07-17 | L1101 「이때 행과 열의 수는 `GetLength`로 구합니다」 |
| al 23-1 | 메서드 정의, 반환값 | L43 「public int Pop()」 | cs 08-4 | L548 「계산한 결과를 호출한 쪽에 **돌려주는** 메서드를 만들려면 두 가지가 필요합니다」 |
| al 23-5 | static 메서드 정의와 호출 | L320 「static bool IsBalanced(string text)」 | cs 08-2 | L127 「메서드를 만드는 것을 **정의**한다고 하고」 |
| al 23-1 | 클래스·객체·필드 | L21 「class IntStack」 | cs 09-2 | L100 「클래스는 `class` 예약어 뒤에 이름을 적고」 |
| al 23-1 | 생성자 | L82 「생성자에서 `capacity`칸짜리 배열을 만듭니다」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 23-1 | 접근 제한자 public | L37 「public void Push(int value)」 | cs 09-9 | L728 「지금까지는 필드에 `public`을 붙였기 때문에 `Main`에서 필드를 마음대로 바꿀 수 있었습니다」 |
| al 23-6 | override ToString | L395 「public override string ToString()」 | cs 13-7 | L631 「`ToString()`은 `object`에 `virtual`로 정의되어 있고」 |
| al 23-2 | throw | L91 「문제가 있으면 C# Chapter 14의 `throw`로 뜻이 분명한 메시지를 던집니다」 | cs 14-9 | L639 「**`throw`** 문으로 예외 객체를 던집니다」 |
| al 23-2 | try-catch | L150 「catch (Exception ex)」 | cs 14-3 | L137 「예외가 날 수 있는 코드를 `try` 블록에 넣고, 예외가 났을 때 할 일을 `catch` 블록에 적습니다」 |
| al 23-2 | catch의 예외 변수 ex.Message | L152 「Console.WriteLine(ex.Message);」 | cs 14-4 | L222 「잡은 예외 객체를 그 변수로 받습니다」 |
| al 23-6 | struct 값 형식, 넣을 때 복사 | L498 「`Cell`은 `struct`라서 넣는 순간의 값이 복사되어 저장됩니다」 | cs 21-1 | L51 「`class` 대신 **`struct`**라고 쓰면 값 형식이 만들어집니다」 |
| al 23-1 | Stack<T>, Queue<T>의 꺼내는 순서 | L12 「C# Chapter 25에서 `Stack<T>`는 나중에 넣은 값이 먼저 나오고」 | cs 25-8 | L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」 |
| al 23-5 | Stack<T> 선언, Push, Pop | L322 「Stack<char> open = new Stack<char>();」 | cs 25-8 | L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」 |
| al 23-5 | Stack<T>의 Count로 빈 스택 검사 | L332 「if (open.Count == 0)」 | cs 25-9 | L673 「빈 스택의 예외는 큐와 마찬가지로 꺼내기 전에 `Count`를 확인하거나」 |
| al 23-6 | struct에 생성자 넣기 | L389 「public Cell(int x, int y)」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 23-6 | struct의 ToString 재정의 | L497 「`{player}`처럼 문자열에 넣으면 `ToString`이 `(x, y)` 모양으로 찍어 줍니다」 | cs 30-2 | L89 「`struct`도 마찬가지입니다」 |
| al 23 연습 | struct Cell, Stack<Cell> | L716 「Stack<Cell> redo = new Stack<Cell>();」 | cs 30-1 | L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」 |
| al 24 | 참조 형식(class 변수는 객체를 가리킨다), 본문이 직접 지정 | L10 「C# 과정 Chapter 21 **메모리 관리**의 21-1」 | cs 21-1 | L44 「변수 칸에 참조가 들어가고 실제 객체는 힙에 있는 타입을 **참조 형식**이라고 합니다」 |
| al 24-1 | 출력 Console.WriteLine | L43 「Console.WriteLine();」 | cs 01-6 | L255 「`Console.WriteLine`은 콘솔에 글자를 한 줄 출력하는 명령입니다」 |
| al 24-1 | 변수, 문자열 보간 | L44 「Console.WriteLine($"옮긴 횟수: {moves}");」 | cs 02-14 | L882 「이럴 때 쓰는 것이 문자열 보간입니다」 |
| al 24-1 | 증감 연산자 | L31 「for (int i = count; i > 0; i--)」 | cs 04-7 | L39 「변수를 1 늘리거나 줄임」 |
| al 24-1 | for 반복문 | L25 「for (int i = 0; i < count; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 24-1 | 1차원 배열 | L23 「int[] items = new int[8];」 | cs 07-2 | L92 「배열을 만드는 첫 번째 방법은 칸의 개수만 정해서 만드는 것입니다」 |
| al 24-1 | List의 Insert(0, 값) | L14 「`List`의 `Insert(0, 값)`으로 새 머리를 맨 앞에 넣었습니다」 | cs 16-12 | L943 「그 인덱스에 값을 끼워 넣음, 뒤 요소는 한 칸씩 밀림」 |
| al 24-2 | 클래스 정의, 필드, 본문이 직접 지정 | L66 「노드는 C# Chapter 09의 클래스로 만듭니다」 | cs 09-2 | L100 「클래스는 `class` 예약어 뒤에 이름을 적고, 중괄호 안에 담을 값을 변수처럼 선언해서 만듭니다」 |
| al 24-2 | 생성자 | L87 「public Node(int value)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 24-2 | 객체 변수 대입은 복사가 아니라 참조 | L122 「노드를 복사하는 것이 아닙니다」 | cs 09-5 | L376 「`Monster b = a;`는 객체를 복사하지 않고 화살표만 복사합니다」 |
| al 24-2 | class 타입 변수에는 참조가 들어간다, 본문이 직접 지정 | L66 「C# Chapter 21에서 본 것처럼 `class` 타입 변수에는 객체를 가리키는 화살표가 들어가므로」 | cs 21-1 | L42 「힙에 있는 `Player` 객체가 어디 있는지 알려 주는 **참조**만 들어 있습니다」 |
| al 24-2 | while 반복문 | L105 「while (current != null)」 | cs 06-3 | L76 「**`while`**은 조건식이 참인 동안 블록을 되풀이하는 반복문입니다」 |
| al 24-3 | 클래스 안의 메서드 | L167 「public void AddFirst(int value)」 | cs 09-4 | L238 「클래스에는 필드뿐 아니라 메서드도 넣을 수 있습니다」 |
| al 24-3 | 접근 제한자를 적지 않은 필드 | L159 「Node head;」 | cs 09-9 | L814 「접근 제한자를 아무것도 적지 않으면 `private`으로 정해집니다」 |
| al 24-3 | 반환값과 return | L164 「return count;」 | cs 08-4 | L550 「메서드 이름 앞에 `void` 대신 돌려줄 값의 타입을 적습니다」 |
| al 24-4 | if 조건문 | L223 「if (head == null)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 24-4 | return으로 일찍 끝내기 | L260 「첫 `AddLast(10)`은 리스트가 비어 있어 `head = newNode;`로 끝납니다」 | cs 08-6 | L961 「`return`은 값을 돌려주는 일과 함께 **메서드를 그 자리에서 끝내는** 일을 합니다」 |
| al 24-5 | 객체를 반환하는 메서드 | L270 「public Node Find(int value)」 | cs 09-11 | L1058 「`CreateSlime`은 반환형이 `Monster`인 메서드입니다」 |
| al 24-6 | 가비지 컬렉터, 본문이 직접 지정 | L319 「아무도 가리키지 않게 된 20 노드는 C# Chapter 21의 GC가 알아서 치웁니다」 | cs 21-8 | L678 「대신 **가비지 컬렉터**(GC)가 알아서 정리합니다」 |
| al 24-7 | List<T> | L472 「배열과 그것을 바탕으로 한 `List<T>`는 칸이 나란히 붙어 있어 번호로 바로 찾아가지만」 | cs 16-11 | L854 「C#이 준비한 컬렉션 가운데 가장 많이 쓰는 것이 **리스트** `List<T>`입니다」 |
| al 24-8 | 제네릭 타입 인자 <string> | L508 「LinkedList<string> log = new LinkedList<string>();」 | cs 16-5 | L329 「클래스에도 타입 매개변수를 붙일 수 있습니다」 |
| al 24-8 | static 메서드 정의와 매개변수 | L497 「static void AddLog(LinkedList<string> log, string message)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 24-8 | 배열 초기화 목록 | L509 「string[] messages = { "슬라임 등장", "공격 12", "슬라임 처치", "금화 5", "박쥐 등장" };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 24-8 | foreach (배열) | L511 「foreach (string m in messages)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고 본문을 실행하기를 끝까지 반복합니다」 |
| al 24-8 | foreach (컬렉션) | L516 「foreach (string line in log)」 | cs 16-12 | L939 「리스트도 배열처럼 `for`와 `foreach`로 돕니다」 |
| al 25-2 | Console.Write | L124 「Console.Write(node.Value + " ");」 | cs 01-7 | L351 「글자를 출력하지만 **줄을 바꾸지 않습니다**」 |
| al 25-4 | 문자열 보간 | L290 「Console.Write($"{i} {names[i]}: ");」 | cs 02-14 | L886 「문자열 안의 `{ }` 자리에 변수 값을 넣을 수 있습니다」 |
| al 25-5 | 논리 연산자 `!` | L344 「if (!visited[next])」 | cs 04-9 | L617 「**논리 연산자**는 `bool` 값을 묶거나 뒤집어 새 `bool` 값을 만듭니다」 |
| al 25-2 | if | L120 「if (node == null)」 | cs 05-3 | L88 「**`if` 문**은 조건식이 `true`일 때만 정해진 문을 실행합니다」 |
| al 25-4 | for, while | L276 「for (int i = 0; i < graph.Length; i++)」 | cs 06-6 | L390 「**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다」 |
| al 25-4 | 1차원 배열, 초기화 목록 | L273 「string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };」 | cs 07-3 | L167 「중괄호 안에 값을 쉼표로 나열한 것을 **초기화 목록**이라고 합니다」 |
| al 25-1 | foreach | L46 「foreach (SkillNode child in node.Children)」 | cs 07-7 | L399 「`foreach`는 배열의 요소를 하나씩 꺼내 변수에 담고」 |
| al 25-1 | static 메서드 정의, 매개변수 | L43 「static void PrintTree(SkillNode node, string indent)」 | cs 08-3 | L355 「메서드 정의의 괄호 안에 선언한 변수를 **매개변수**(parameter)라고 하고」 |
| al 25-6 | 반환값 | L404 「static int[] Bfs(List<int>[] graph, int start)」 | cs 08-4 | L551 「본문에서 `return 값;`으로 값을 돌려줍니다」 |
| al 25-4 | 배열을 메서드에 넘겨 요소 바꾸기 | L265 「static void AddEdge(List<int>[] graph, int a, int b)」 | cs 08-10 | L1469 「메서드 안에서 배열의 요소를 바꾸면 호출한 쪽의 배열도 바뀝니다」 |
| al 25-1 | 클래스, 필드, 객체 만들기 | L30 「class SkillNode」 | cs 09-2 | L100 「클래스는 `class` 예약어 뒤에 이름을 적고」 |
| al 25-2 | null | L87 「자식이 없는 쪽은 Chapter 24처럼 `null`입니다」 | cs 09-6 | L384 「이 상태를 **`null`**이라고 합니다」 |
| al 25-1 | 생성자 | L35 「public SkillNode(string name)」 | cs 09-7 | L513 「생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다」 |
| al 25-5 | static 필드 | L379 「C# Chapter 11의 `static` 필드로 두었습니다」 | cs 11-2 | L101 「이런 필드를 **정적 필드**라고 합니다」 |
| al 25-1 | List<T>, Add | L24 「노드마다 자식 목록을 `List`로 들고 있게 합니다」 | cs 16-11 | L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」 |
| al 25-1 | List<T>를 foreach로 순회 | L46 「foreach (SkillNode child in node.Children)」 | cs 16-12 | L939 「리스트도 배열처럼 `for`와 `foreach`로 돕니다」 |
| al 25 연습 | List<T>.Count | L527 「if (node.Children.Count == 0)」 | cs 16-11 | L899 「요소 개수는 `Count`로 읽고, 처음에는 0입니다」 |
| al 25-6 | Queue<T>, Enqueue, Dequeue | L412 「Queue<int> queue = new Queue<int>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |
| al 25 연습 | Queue<T> (연습 3) | L655 「Queue<int> queue = new Queue<int>();」 | cs 25-6 | L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」 |

## 판정 필요

아래 항목은 어느 쪽으로 보느냐에 따라 `X`가 달라진다. 지금 `X`는 모두 관계로 넣지 않은 쪽이다. 단 18-4는 관계로 넣은 쪽이다.

- al 01-1: 본문은 메서드를 이미 배운 것으로 적지만, 이 장의 코드와 연습문제에는 `Main` 말고 직접 정의하거나 호출하는 메서드가 없다. 이 문장만으로 cs 08을 선수 장으로 볼지 정해야 한다. L13 「C# 과정에서 변수·조건문·반복문·메서드를 배웠습니다.」 / cs 08 L127 「메서드를 만드는 것을 **정의**한다고 하고」 관계로 보면 `al1<cs7`이 `al1<cs8`로 바뀐다.
- al 02-5: `Stopwatch`를 「클래스」라 부르고 클래스 타입 변수에 객체를 담아 `watch.Stop()`처럼 부르지만, 클래스와 객체가 무엇인지는 설명하지 않는다. 사용형만 알려 주는 것으로 충분한지, cs 09가 필요한지 애매하다. L312 「같은 변수 `watch`에 새 초시계를 다시 넣어 두 번째 측정을 합니다」 / cs 09 L100 「클래스는 `class` 예약어 뒤에 이름을 적고, 중괄호 안에 담을 값을 변수처럼 선언해서 만듭니다」 관계로 보면 `al2<cs8`이 `al2<cs9`로 바뀐다.
- al 18-4: `List<int>`를 처음 보는 사람에게 설명하는 문장 없이 쓴다. L195 「작은 약수는 `small` 목록에 차례로 쌓이고」 장 순서 그래프가 이 장을 C# 08 바로 뒤에 두면 List를 가르치는 장과 어긋난다. 목록 두 개를 쓰지 않게 예제를 바꾸면 이 절도 메서드 장까지로 끝난다. / cs 16 L854 「C#이 준비한 컬렉션 가운데 가장 많이 쓰는 것이 **리스트** `List<T>`입니다」 18-4를 19-6이나 21-6처럼 절 단위 예외로 두면 `al18<cs16`이 `al18<cs8`로 바뀐다.
- al 19-3: 호출 스택을 C# 25장의 Stack에 빗대어 설명한다. 코드에는 Stack을 쓰지 않고 같은 문단이 접시 비유로 스스로 설명하므로, 25장이 선수인지 참고 언급인지 본문만으로 정할 수 없다. L107 「C# Chapter 25의 `Stack`처럼 마지막에 올라간 호출이 가장 먼저 끝나고 내려옵니다」 / cs 25 L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」 관계로 보면 알고리즘 19장에 필요한 가장 뒤 C# 장이 cs 25가 된다. `al18<cs16`만으로는 따라오지 않으므로 `al19<cs25`가 생긴다.
- al 19-8: try-catch로도 잡히지 않는다는 한 문장만 있고 코드에는 try-catch가 없다. 14장을 배운 사람에게 하는 덧붙임인지 선수 관계인지 본문만으로 정할 수 없다. L420 「C# Chapter 14의 `try-catch`로 감싸도 스택 오버플로는 잡히지 않습니다」 / cs 14 L137 「예외가 날 수 있는 코드를 `try` 블록에 넣고」 관계로 보면 cs 14가 필요해지지만 `al18<cs16` 뒤라 `X`는 그대로다. 18-4를 예외로 돌려 `al18<cs8`이 되면 `al19<cs14`가 생긴다.
- al 22-5 컬렉션 이니셜라이저: 본문이 C# 25장을 직접 가리키면서 같은 문장에서 뜻도 설명한다. 장 머리의 안내는 C# 17장만 선수로 들고 22-5까지는 람다 없이 된다고만 한다. 이것을 관계로 넣으면 22-5의 선수 장이 cs 16에서 cs 25로 올라가고 이 장 전체의 가장 뒤 장도 cs 25가 된다. L271 「`new List<int> { … }`는 C# Chapter 25처럼 리스트를 만들면서 값을 바로 넣습니다」, L10 「22-5까지는 람다 없이 따라 할 수 있습니다」 / cs 25 L71 「이렇게 만들면서 요소를 넣는 문법을 **컬렉션 이니셜라이저**라고 합니다」. 알고리즘 12장도 같은 문법을 같은 방식으로 이미 썼다. al 12 L253 「C# Chapter 25에서 본 것처럼 만들면서 값을 채우는 모양입니다」 관계로 보면 `al22<cs17`이 `al22<cs25`로 바뀐다.

## X가 달라지지 않는 애매한 점

어느 쪽으로 보아도 그 장에 필요한 가장 뒤 C# 장이 같거나, 알고리즘 과목 순서로 이미 따라오는 것이다. 본문이 가리키는 C# 장과 그 문법을 처음 가르치는 C# 장이 다를 때는 처음 가르치는 장을 관계 표에 적었다.

- al 03-2: cs 24를 코드에 쓰지 않고 좌표 방향을 견주는 말로만 가리킨다. 이 한 문장 때문에 03-2가 cs 24를 필요로 한다고 볼지 정해야 한다. L71 「C# 과정 Chapter 24의 `Console.SetCursorPosition(x, y)`와 같은 방향입니다」 / cs 24 L84 「**`Console.SetCursorPosition(x, y)`**는 커서를 원하는 칸으로 옮깁니다」
- al 03-6: cs 24를 직접 가리키지만 같은 절이 ReadKey와 SetCursorPosition의 동작을 한 문장씩 다시 설명한다. cs 24를 꼭 먼저 배워야 하는지, 이 장 설명만으로 되는지는 본문만으로 정해지지 않는다. 표에는 직접 가리키는 문장을 근거로 관계로 넣었다. L438 「`Console.ReadKey(true)`는 키를 누를 때까지 기다립니다」 / cs 24 L221 「**`Console.ReadKey(true)`**는 키보드의 키 하나를 읽습니다」
- al 04-5 static 메서드를 타입 이름으로 호출: 이 장이 호출 방법을 한 문장으로 말하지만 `static`이 무엇인지는 설명하지 않는다. 선수 지식 가정인지 스스로 가르치는지 애매하다. L246 「`static`이라 `Vec2.Distance(a, b)`처럼 타입 이름으로 부릅니다」 / cs 11 L218 「메서드 앞에도 `static`을 붙일 수 있습니다」
- al 04-7 DivideByZeroException: 본문은 C# 14장을 가리키지만 이 예외와 `NaN`을 처음 설명하는 곳은 C# 04-5다. 또 이 문장은 정수와 비교하는 언급이고 예제 코드는 예외 처리를 쓰지 않는다. L366 「정수였다면 C# 과정 Chapter 14의 `DivideByZeroException`으로 프로그램이 멈추지만」 / cs 04 L314 「`DivideByZeroException`은 "0으로 나누려 했다"는 예외이고」
- al 05-1 static 메서드를 타입 안에 두고 타입 이름으로 부르기: al 05 L16 「`Vec2` 안에 `static` 메서드 `Dot`으로 둡니다」는 설명 없이 쓰고, 알고리즘 앞 장 al 04 L246 「`static`이라 `Vec2.Distance(a, b)`처럼 타입 이름으로 부릅니다」가 한 문장으로만 설명한다. 이 한 문장이 처음 보는 사람용 설명인지, cs 11 L218 「객체 없이 `클래스이름.메서드()`로 호출합니다」를 선수로 가정한 것인지 애매하다. 어느 쪽이든 가장 뒤 장 cs 30에는 영향이 없다.
- al 06-2 static 메서드를 타입 이름으로 부르기 `Vec2.FromAngle`: 이 장은 설명 없이 쓴다. 알고리즘 04장에 한 문장짜리 설명이 있어 cs 11-4가 선수인지 애매하다. al 06 L91 「이것을 `Vec2`의 `static` 메서드 `FromAngle`로 묶어」 / al 04 L246 「`static`이라 `Vec2.Distance(a, b)`처럼 타입 이름으로 부릅니다.」 / cs 11 L218 「객체 없이 `클래스이름.메서드()`로 호출합니다.」
- al 06-2 `Vec2` 전체: 이 장은 struct, 생성자, 연산자 오버로딩을 설명하지 않고 알고리즘 04장 것을 이어 쓴다. 04장도 스스로 가르치지 않고 C# 30장과 21장을 먼저 읽으라고 한다. 그래서 위 표에 cs 21, cs 30 관계로 넣었는데, 이것을 al 06의 직접 관계로 둘지 al 04를 거친 관계로 둘지는 정해야 한다. al 06 L93 「Chapter 04의 연산자와 `Length`에 각도 메서드 두 개를 더했고」 / al 04 L10 「`struct`, 생성자, `ToString` 재정의, 연산자 오버로딩을 그대로 씁니다.」
- al 06-6 2차원 배열: 알고리즘 03장이 `char[,]`를 다시 설명하면서도 C# 07장에서 배웠다고 적는다. 위 표에는 cs 07-16 관계로 넣었다. al 06 L329 「Chapter 03처럼 `char[,]` 격자를 공백으로 채우고」 / al 03 L123 「C# 과정 Chapter 07에서 `int[,]`로 배운 2차원 배열입니다.」
- al 07-3: `Vec2` 안의 `static` 메서드를 타입 이름으로 부른다. 이 장은 설명하지 않고, 알고리즘 04장이 한 문장으로만 설명한다. 정적 메서드를 처음 가르치는 곳은 cs 11-4다. 알고리즘 04장의 한 문장을 스스로 가르친 것으로 볼지 정해야 한다. L133 「`Vec2` 안에 `static` 메서드 `Lerp`를 덧붙입니다」 / algorithm/04-vector2-struct.md L246 「`static`이라 `Vec2.Distance(a, b)`처럼 타입 이름으로 부릅니다」 / cs 11 L218 「객체 없이 `클래스이름.메서드()`로 호출합니다」
- al 08-1: struct, 생성자, ToString 재정의, 연산자 오버로딩은 이 장이 설명하지 않고 알고리즘 04장의 `Vec2`를 가리키는데, 알고리즘 04장도 스스로 가르치지 않고 cs 30을 먼저 읽으라고 한다. al 08에서 cs 30으로 직접 관계를 그릴지, al 04를 거친 간접 관계로 둘지는 본문만으로 정해지지 않는다. L15 「Chapter 04의 `Vec2`처럼 `struct Rect`로 묶습니다」 / al 04 L10 「연산자 오버로딩을 그대로 씁니다」 / cs 30 L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」
- al 09-1 Random: 본문이 C# 24장을 직접 가리켜 관계 표에 넣었지만, 같은 절이 `Next`의 범위를 다시 설명한다. Random을 이 장이 스스로 가르친다고 보면 al 09-1~09-6과 연습문제는 cs 08까지로 내려간다. `new Random()`으로 객체를 만드는 문법 자체는 이 장이 처음부터 설명하지 않는다. L14 「다시 정리하면 `random.Next(n)`은 `0` 이상 `n` 미만의 정수를」 / cs 24 L472 「C#에서는 **`Random`** 클래스의 객체를 만들고」. Random은 C# 24장 말고 다른 C# 장에는 나오지 않고, 알고리즘 01~08장에도 나오지 않는다.
- al 10-3, al 10-6, al 10 연습: `const`를 `Main` 안이 아니라 `class Program` 바로 아래에 둔다. 이 장은 놓는 자리를 설명하지 않는다. L129 「const int DetectRange = 4;」, L108 「코드에서 `const` 상수로 이름을 붙여 둡니다.」 / C#에서 `const` 자체는 cs 02-11 L680 「자료형 앞에 `const`를 붙이면 값을 바꿀 수 없는 **상수**가 됩니다.」(예제는 `Main` 안), 클래스 안 상수는 cs 11-7 L478 「클래스 안에 `public const int StartLevel = 1;`처럼 적은 **상수**는」에서 처음 나온다. 알고리즘 01~09장에는 클래스 바로 아래 `const`가 없다. cs 11을 선수로 볼지 cs 02로 충분한지 정해야 한다. 어느 쪽이든 가장 뒤 장은 cs 29로 같다.
- al 11-1: 본문은 Thread.Sleep을 C# 24장에서 봤다고 적지만 C#에서 처음 가르치는 곳은 20-1이고 24장도 20장을 가리킨다. 위 표에는 가장 앞 장인 cs 20-1로 넣었다. L63 「`Thread.Sleep(100)`은 C# Chapter 24에서 본 대로 0.1초 쉽니다」 / cs 24 L43 「대기에는 Chapter 20의 `Thread.Sleep(밀리초)`를 씁니다」
- al 11-1: 게임 루프 개념을 C# 24장에서 배운 것으로 가리키면서 이 절이 다시 정의도 한다. 11-1이 cs 24-1을 필요로 하는지 애매하다. 11-1의 코드만 보면 cs 20까지면 된다. L14 「C# Chapter 24의 뱀 게임이 바로 이 구조였습니다」 / cs 24 L18 「이 되풀이 구조를 **게임 루프**라고 합니다」
- al 12-2: 본문은 `List`를 C# 25장 것으로 지목하지만 `List<T>`를 처음 가르치는 곳은 cs 16-11이다. 위 표에는 cs 16-11로 적었다. L71 「C# Chapter 25의 **`List`**는 `Add`로 얼마든지 늘릴 수 있습니다」 / cs 25 L17 「가장 많이 쓰는 컬렉션으로 `List<T>`를 만났습니다」
- al 12-3: 본문은 `RemoveAt`을 C# 24장에서 쓴 것으로 지목하지만 처음 가르치는 곳은 cs 16-12이고, C# 24장도 16장 것이라고 적는다. 위 표에는 cs 16-12로 적었다. L210 「C# Chapter 24의 뱀 꼬리에서 쓴 `RemoveAt(인덱스)`가 그 자리의 원소를 빼고」 / cs 24 L873 「Chapter 16의 `List<T>` 메서드 두 개로 이것을 합니다」
- al 12-5: `const`를 메서드 밖 클래스 안에 적는다. cs 02-11은 `Main` 안의 `const`만 가르치고, 클래스 안 상수는 cs 11-7에서 처음 설명한다. 알고리즘 10장이 같은 모양을 먼저 쓰지만 자리를 설명하지는 않는다. cs 02로 볼지 cs 11로 볼지 정해야 한다. L328 「const int MaxBuffer = 2;」 / cs 02 L680 「자료형 앞에 `const`를 붙이면 값을 바꿀 수 없는 **상수**가 됩니다」 / cs 11 L478 「클래스 안에 `public const int StartLevel = 1;`처럼 적은 **상수**는」 / al 10 L108 「코드에서 `const` 상수로 이름을 붙여 둡니다」
- al 12-1: `struct` 예약어와 대입 복사는 cs 21-1이 먼저 가르치지만 본문은 C# 30장을 지목한다. 표에는 `struct` 예약어를 cs 21-1로, 값 복사를 본문이 지목한 cs 30-3으로 적었다. L66 「C# Chapter 30에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다」 / cs 21 L98 「`Point b = a;`는 `a` 칸의 내용 `X = 10`을 `b` 칸에 통째로 복사합니다」
- al 13-5: 본문은 `Insert(0, 값)`의 출처로 C# 24장을 가리키지만, C# 본문에서는 16-12가 먼저 가르친다. 관계 표에는 가장 앞 장인 cs 16-12로 적었다. 본문이 가리킨 cs 24를 따를지 정해야 한다. L386 「C# Chapter 24의 `Insert(0, 값)`으로 목록 **맨 앞**에 넣으면」 / cs 24 L877 「인덱스 `0`, 곧 맨 앞에 새 머리를 넣는다.」
- al 13-2: `Queue`를 이 장은 설명 없이 쓰고, 알고리즘 12장도 스스로 가르치지 않고 C# 25장을 가리킨다. 그래서 cs 25-6 관계로 적었지만, 알고리즘 12장을 거쳐 오는 관계로만 볼지는 정해야 한다. L121 「Chapter 12-6에서 칸을 꺼낼 때마다 이웃을 큐에 넣었더니」 / al 12 L268 「C# Chapter 25의 **`Queue`**가 바로 이 일을 합니다.」
- al 13-1: `struct Cell`도 같은 경우다. 이 장은 알고리즘 12장과 같다고만 하고, 알고리즘 12장과 04장은 C# 30장을 선수로 둔다. L23 「`Cell`은 Chapter 12와 같습니다.」 / al 12 L66 「C# Chapter 30에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다.」 / al 04 L10 「이 장은 C# 과정 Chapter 30 **struct와 값 형식**의 `struct`, 생성자, `ToString` 재정의」
- al 15-6: 본문은 `Bfs`를 호출만 하고, `Queue<T>`를 쓰는 `Bfs` 몸통은 알고리즘 13장에서 붙여 넣게 한다. 이 장 본문 코드에는 `Queue`가 없고 연습문제 3 정답에만 나온다. 15-6이 cs 25를 필요로 한다고 볼지 정해야 한다. L391 「15-5 코드의 `Program` 안에 Chapter 13의 `IsWalkable`과 `Bfs`를 붙여 넣고」 / al 13 L230 「Queue<Cell> queue = new Queue<Cell>();」 / cs 25 L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다.」
- al 15-2: `Cell` 정의는 본문에 없고 알고리즘 12장 것을 붙이게 한다. 표에는 생성자가 있는 struct를 처음 가르치는 cs 30-1로 적었다. cs 21은 필드만 있는 struct만 가르친다. 본문 15-2~15-6을 cs 30 선수로 볼지, 알고리즘 12장을 거친 간접 관계로만 볼지 정해야 한다. L85 「15-1 코드의 `class Program` 위에 Chapter 12의 `Cell`을 붙이고」 / al 12 L14 「Chapter 04에서 실수 두 개를 `struct Vec2`로 묶었던 것처럼, 칸 좌표 두 개도 하나로 묶으면 됩니다.」 / cs 21 L51 「여기서는 필드만 있는 가장 작은 `struct`만 씁니다.」
- al 16-8: 확장 아이디어 표의 한 칸이 C# 15장을 직접 가리키지만, 발표용 선택 과제이고 이 장에 파일 입출력 코드는 없다. 필수 선수 관계로 볼지 정해야 한다. L1091 「게임 끝에 금화 수를 파일에 쓰고 다음 실행에 읽기」 / cs 15 L75 「**`File.WriteAllText(경로, 내용)`**는 문자열 하나를 통째로 파일에 씁니다」
- al 16-7: `Queue<T>`는 이 장 본문이 새로 쓰는 문법이 아니라 알고리즘 13장의 `Bfs`를 그대로 붙여 넣은 코드에만 나온다. 이 장의 관계로 둘지 알고리즘 12·13장의 관계로만 둘지 정해야 한다. L116 「내용은 한 글자도 바꾸지 않습니다」 / cs 25 L428 「이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다」
- al 17-2 struct Cell과 생성자: 이 장에는 `struct Cell` 선언이 없고 Chapter 13 코드의 것을 그대로 두라고만 한다. 이 장 코드에 보이는 것은 `new Cell(x, y)`와 `.X`, `.Y`뿐이라, cs 30을 이 장의 선수로 넣을지 al 12·13을 거쳐서만 필요한 것으로 볼지 본문만으로 정할 수 없다. L32 「`Cell`, `DirX`, `DirY`, `LoadMap`, `IsWalkable`은 그대로 둡니다」, L60 「queue.Enqueue(new Cell(nx, ny));」 / al 12 L66 「C# Chapter 30에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다」 / cs 30 L18 「`struct`도 `class`처럼 필드, 생성자, 메서드를 가질 수 있습니다」
- al 17-2 static 필드 DirX, DirY: 선언은 Chapter 13 코드에 있고 이 장은 읽기만 한다. 위 Cell과 같은 이유로 cs 11을 이 장의 선수로 넣을지 정할 수 없다. L55 「int nx = c.X + DirX[d];」 / al 13 L23 「`Program` 안, 메서드 밖에 C# Chapter 11의 `static` 필드로 둡니다」 / cs 11 L101 「필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다」
- al 23-1: 첫 문장이 C# 25장을 직접 가리키지만, 23-1~23-4의 코드는 `Stack<T>`·`Queue<T>`를 쓰지 않고 스택 개념도 이 절이 다시 설명한다. 23-1~23-4에 cs 25가 꼭 필요한지는 본문만으로 정하기 어렵다. 위 표에는 직접 가리키는 문장을 근거로 관계에 넣었다. L12 「C# Chapter 25에서 `Stack<T>`는 나중에 넣은 값이 먼저 나오고」 / L14 「스택은 접시 더미입니다. 접시는 맨 위에만 올리고 맨 위에서만 꺼냅니다」 / cs 25 L597 「이 모양을 프로그램으로 옮긴 컬렉션이 `Stack<T>`입니다」
- al 24-1: 도입 문장이 C# 24장 뱀 게임을 이미 본 것으로 말하지만, 24-1의 예제 코드는 배열과 for만 쓰고 뱀 게임 코드를 쓰지 않는다. `List`의 `Insert(0, 값)` 자체는 cs 16-12가 먼저 가르친다. cs 24를 선수 장으로 볼지 판정이 필요하다. L14 「C# Chapter 24의 뱀 게임은 `List`의 `Insert(0, 값)`으로 새 머리를 맨 앞에 넣었습니다」 / cs 24 L877 「인덱스 `0`, 곧 맨 앞에 새 머리를 넣는다」
- al 24-8: `First`, `Last`를 "속성"이라고만 부르고 속성이 무엇인지는 설명하지 않는다. 읽기만 하므로 필드처럼 써도 따라올 수 있어, C# 10장 프로퍼티가 선수인지 애매하다. L487 「맨 앞과 맨 뒤 노드는 `First`, `Last` 속성으로 얻고, 노드의 값은 `.Value`로 읽습니다」 / cs 10 L85 「**프로퍼티**는 밖에서 보면 필드처럼 `p.Level`로 읽고 쓰지만」, cs 10 L487 「메시지의 **속성**은 프로퍼티를 가리키는 다른 번역어입니다」
- al 24-2: `null`과 `NullReferenceException`은 이 장이 직접 설명하지만 cs 09-6도 같은 내용을 가르친다. 이 장의 설명이 처음 보는 사람용인지 복습인지 본문만으로는 정할 수 없다. 어느 쪽이든 cs 09는 클래스 때문에 이미 선수 장이다. L68 「`null`은 참조 타입 변수가 **아무 객체도 가리키지 않는다**는 뜻의 값이고」 / cs 09 L384 「화살표가 아무 객체도 가리키지 않는 상태도 있는데, 이 상태를 **`null`**이라고 합니다」
- al 25-1 List<T>: 이 장은 `List`를 설명 없이 쓰고, 알고리즘 과목에서 `List`를 처음 쓰는 12장은 C# 25장을 가리킨다. algorithm/12-list-queue.md L71 「C# Chapter 25의 **`List`**는 `Add`로 얼마든지 늘릴 수 있습니다」. 그런데 C# 본문에서 `List<T>`를 처음 가르치는 곳은 16-11이다. cs 16 L854 「리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다」. 위 표에는 가장 앞 장인 cs 16으로 적었다. al 12의 문장대로 보면 al 25-1, 25-4, 25-5, 연습 1도 cs 25가 된다.

## 관계 아님으로 판단한 것

- al 01-6 최댓값 찾기 방법: cs 07-8도 같은 방법을 가르치지만 이 장이 직접 설명한다. L153 「첫 장을 일단 "지금까지 가장 큰 수"로 들고」
- al 01-2 순서도 기호, al 01-4 의사코드: C# 문법이 아니고 이 장이 직접 설명한다. L101 「사람의 말로 쓰되, 코드처럼 한 줄에 한 가지 일만 적고」
- al 02-5 Stopwatch: 이 장이 직접 설명한다. L237 「C#에는 초시계처럼 시간을 재는 **`Stopwatch`** 클래스가 있습니다」 C# 과목에서는 cs 20-9가 처음 가르치지만(cs 20 L477 「**`Stopwatch`**는 경과 시간을 재는 클래스로」) 이 장은 그 장을 가리키지 않는다.
- al 02-5 using System.Diagnostics: 이 장이 직접 설명한다. L237 「파일 맨 위에 `using System.Diagnostics;`를 적어야 쓸 수 있습니다」
- al 02-5 소수 자릿수 서식 `:F3`: 이 장이 직접 설명한다. L245 「`:F3`을 붙이면 소수 셋째 자리까지만 반올림해 보여 줍니다」
- al 03-2 문자열에서 글자 꺼내기와 문자열 Length: 이 장이 직접 설명한다. L73 「문자열은 글자가 한 줄로 늘어선 것이라 배열처럼 `[번호]`로 글자 하나를 꺼낼 수 있습니다」 같은 내용은 cs 07-13에도 있다. cs 07 L834 「그래서 배열처럼 `[인덱스]`로 문자 하나를 꺼낼 수 있고」
- al 03-3 문자열은 고칠 수 없다는 것: 이 장이 직접 설명한다. L121 「C#의 문자열은 한번 만들면 안의 글자를 고칠 수 없게 정해져 있기 때문입니다」
- al 03-6 Console.Clear: 이 장이 직접 설명한다. L349 「`Console.Clear()`로 화면을 지우면 빈 화면이 잠깐씩 보여 깜빡입니다」
- al 03-6 Console.CursorVisible: 이 장이 직접 설명한다. L441 「`Console.CursorVisible = false`로 깜빡이는 커서를 숨기고, 끝날 때 되돌립니다」
- al 04-1 float와 f 접미사: 이 장이 직접 설명한다. L16 「`float`는 `double`보다 자릿수가 적은 실수 자료형이고, 값 뒤에 `0.5f`처럼 `f`를 붙여 씁니다」
- al 04-4 Math.Sqrt: 이 장이 직접 설명한다. L200 「괄호 안에 수를 넣으면 제곱근을 `double`로 돌려줍니다」
- al 04-4 서식 지정 :F2: 이 장이 직접 설명하고, 알고리즘 02장이 먼저 가르쳤다. L202 「`{값:F2}`라고 쓰면 소수 둘째 자리까지만 보여 줍니다」 / al 02 L245 「`:F3`을 붙이면 소수 셋째 자리까지만 반올림해 보여 줍니다」
- al 04-5 struct 배열과 foreach: struct를 배열에 담는 것은 이 장이 직접 말한다. L295 「`Vec2[]`처럼 `struct`도 배열에 담아 `foreach`로 돌 수 있습니다」
- al 04-7 NaN: 이 장이 직접 설명한다. L366 「`NaN`은 "숫자가 아님"이라는 뜻이고」
- al 05 본문에 C# 과목 장을 직접 가리키는 문장은 없다. al 05 L205 「C# 메서드는 Chapter 06에서 배웁니다」의 Chapter 06은 알고리즘 06장이다. cs 30 선수 표시는 알고리즘 앞 장에 있다: al 04 L10 「`struct`, 생성자, `ToString` 재정의, 연산자 오버로딩을 그대로 씁니다」. al 04는 이 문법들을 스스로 가르치지 않고 cs 30으로 넘기므로, 같은 코드를 다시 쓰는 al 05에도 위 표의 관계를 그대로 적었다.
- al 05-2 Math.Sqrt: al 05 L120 「return (float)Math.Sqrt(X * X + Y * Y);」. 알고리즘 앞 장이 직접 설명한다. al 04 L240 「`Math.Sqrt`로 제곱근을 구합니다」
- al 05-2 (float) 캐스트: 알고리즘 앞 장이 직접 설명한다. al 04 L241 「`(float)`이 `double` 결과를 `float`로 바꿉니다」
- al 05-3 서식 :F2: al 05 L221 「정규화한 내적 {unit:F2}");」. 알고리즘 앞 장이 직접 설명한다. al 04 L202 「`{값:F2}`라고 쓰면 소수 둘째 자리까지만 보여 줍니다」
- al 05-2 struct 배열 순회: al 04 L295 「`Vec2[]`처럼 `struct`도 배열에 담아 `foreach`로 돌 수 있습니다」는 배열과 foreach를 아는 사람에게 하는 말이라 설명으로 보지 않았다. 그래서 배열과 foreach는 위 표에 cs 07 관계로 남겼다.
- al 06-1 Math.PI: 이 장이 직접 설명한다. L15 「C#에서는 **`Math.PI`**에 들어 있습니다.」
- al 06-2 Math.Cos, Math.Sin: 이 장이 직접 설명한다. L91 「C#에서는 **`Math.Cos(라디안)`**과 **`Math.Sin(라디안)`**이 이 값을 `double`로 돌려줍니다.」
- al 06-5 Math.Atan2: 이 장이 직접 설명한다. L283 「방향의 y와 x를 넣으면 그 방향의 각도를 라디안으로 돌려줍니다.」
- al 06-6 Math.Round: 이 장이 직접 설명한다. L331 「**`Math.Round(값)`**은 값에 가장 가까운 정수를 `double`로 돌려주고」
- al 06-2 Math.Sqrt: 알고리즘 04장에서 이미 설명했다. al 04 L240 「`Math.Sqrt`로 제곱근을 구합니다.」
- al 06-5 struct 배열 `Vec2[]`: 알고리즘 04장에서 이미 설명했다. al 04 L295 「`Vec2[]`처럼 `struct`도 배열에 담아 `foreach`로 돌 수 있습니다.」
- al 06-4 프레임과 deltaTime의 뜻: 이 장이 직접 설명한다. 다만 같은 줄에서 C# 30장을 가리키므로 표에는 관계로 넣었다. L233 「한 번 그리는 것을 **프레임**이라 하고」
- al 06-2 지수 표기 `E-08`: 이 장이 직접 설명한다. L182 「`E-08`은 "소수점을 왼쪽으로 8칸 옮긴다"는 뜻이라」
- al 07-4 `new string(글자, 개수)`: 이 장이 직접 설명한다. C# 과목에는 이 생성자를 쓰는 줄이 없다. L212 「는 같은 글자를 개수만큼 이어 붙인 문자열을 만듭니다」
- al 07-2 `float` 변수로 도는 `for`: 이 장이 직접 설명한다. L127 「`for`의 변수도 `float`로 두고 `0.5f`씩 늘릴 수 있습니다」
- al 07-3 `struct Vec2`와 연산자: 알고리즘 04장이 스스로 가르치지 않고 C# 30장을 선수로 둔다. 그래서 위 표에 cs 30 관계로 넣었다. L131 「Chapter 04의 연산으로 공식이 그대로 쓰입니다」 / algorithm/04-vector2-struct.md L10 「연산자 오버로딩을 그대로 씁니다」
- al 08-1 Math.Sqrt와 (float) 캐스트: 알고리즘 04장이 직접 설명한다. al 04 L200 「C#에서는 **`Math.Sqrt(값)`**으로 구합니다」
- al 08-2 서식 :F2: 알고리즘 04장이 직접 설명한다. al 04 L202 「`{값:F2}`라고 쓰면 소수 둘째 자리까지만 보여 줍니다」
- al 08-1 struct 배열과 foreach: 알고리즘 04장이 이미 다뤘다. al 04 L295 「`Vec2[]`처럼 `struct`도 배열에 담아 `foreach`로 돌 수 있습니다」
- al 08-1 float와 f 접미사: 알고리즘 04장이 직접 설명한다. al 04 L16 「값 뒤에 `0.5f`처럼 `f`를 붙여 씁니다」
- al 08-3 LengthSquared: 이 장이 직접 설명한다. L182 「제곱근을 빼고 돌려주는 `LengthSquared()`를 두었습니다」
- al 08-5 테스트 표(cs 27-13 테스트 메서드): 이 장이 직접 설명한다. L299 「코드가 맞는지 확인하려고 돌리는 코드를 **테스트**라고 합니다」
- al 08-1 문장을 두 줄로 나누기: 이 장이 직접 설명한다. L122 「C#은 `;`이 나올 때까지를 한 문장으로 보므로 줄을 바꿔도 됩니다」
- al 09-2 시드: 이 장이 직접 설명한다. L55 「이 출발점 숫자를 **시드(seed)**라고 합니다」
- al 09-6 교환: 이 장이 직접 설명한다. L315 「임시 변수 `temp`에 한쪽을 잠시 맡겨 두고 바꿉니다」
- al 09-6 string.Join: 이 장이 직접 설명한다. L359 「는 배열의 칸들을 사이에 `" "`를 끼워 한 문자열로 이어 붙입니다」 C# 쪽은 cs 07-15 L987 「배열의 요소 사이사이에 문자열을 넣어 이어 붙인 문자열 하나를 만듭니다」에서 먼저 가르치므로 관계로 넣어도 cs 07을 넘지 않는다.
- al 10-1 상태 머신·상태 변수: cs 29-12에도 상태 변수가 나오지만 이 장이 직접 설명한다. L24 「`enum` 변수 하나에 지금 상태를 담으면, 두 상태가 동시에 켜질 수가 없습니다.」
- al 10-5 문자열 안의 `\"`: 이 장이 직접 설명한다. L347 「는 문자열 안에 큰따옴표 글자를 넣는 표기입니다.」
- al 10-6 입력(ReadLine/ReadKey): 쓰지 않는다. L354 「플레이어 위치는 키 입력 대신 턴마다 미리 정한 배열 `playerXs`로 줍니다.」
- al 10-6 Math.Abs: 쓰지 않고 부호를 직접 바꾼다. L354 「음수가 나오면 `-`를 붙여 양수로 바꿉니다.」
- al 10 연습 3번: 코드 없이 표만 적는다. L753 「코드는 쓰지 않습니다.」
- 클래스·객체·프로퍼티·제네릭·람다·Random·Thread.Sleep 등: 이 장 코드에 없다. 모든 예제가 `class Program`의 static 메서드와 `Main`뿐이다. L41 「static void Main()」
- al 11-3 Stopwatch, Elapsed.TotalMilliseconds: 알고리즘 02-5가 직접 설명한다. al 02 L237 「C#에는 초시계처럼 시간을 재는 **`Stopwatch`** 클래스가 있습니다」, 이 장 L128 「Chapter 02에서 코드 실행 시간을 잴 때 쓴 **`Stopwatch`**로 잽니다」. C#에서는 20-9가 처음이지만 필요하지 않다.
- al 11-3 Elapsed.TotalSeconds: 이 장이 직접 설명한다. L128 「시작한 뒤 지난 시간을 초 단위 `double`로 줍니다」
- al 11-3 서식 `:F3`: 알고리즘 02-5가 직접 설명한다. al 02 L245 「붙이면 소수 셋째 자리까지만 반올림해 보여 줍니다」, 이 장 L172 「`{deltaTime:F3}`은 Chapter 02에서 본 대로 소수 셋째 자리까지 보여 줍니다」
- al 11-5 Vec2, al 11-1 프레임: C#이 아니라 알고리즘 앞 장을 가리킨다. L260 「Chapter 04의 `Vec2`로 위치를 두어도 똑같습니다」
- al 12-2 2차원 배열 `char[,]`과 `GetLength`: 알고리즘 03장에서 이미 가르쳤고 이 장은 그 코드를 그대로 쓴다. L77 「`LoadMap`과 `IsWalkable`은 Chapter 03과 같습니다」 / al 03 L132 「가로·세로를 따로 알아야 하므로 `GetLength`를 씁니다」
- al 12-2 문자열 인덱스 `lines[y][x]`: 알고리즘 03장에서 이미 가르쳤다. L112 「map[y, x] = lines[y][x];」 / al 03 L73 「배열처럼 `[번호]`로 글자 하나를 꺼낼 수 있습니다」
- al 12-2 `out`: 코드에 쓰지 않고 03장과 견주는 문장에만 나온다. L202 「찾은 좌표를 `out`이 아니라 `List<Cell>`에 모아 돌려준다는 것」
- al 12-2 `foreach` 변수의 struct 수정 오류: 이 장이 직접 설명한다. L206 「`foreach`의 `e`도 복사본이라 `e.X += 1;`이 컴파일 오류가 나므로」
- al 12-3 `string.Join`: 알고리즘 09장에서 이미 가르쳤다. L212 「한 줄로 보려고 Chapter 09의 `string.Join`을 씁니다」 / al 09 L359 「배열의 칸들을 사이에 `" "`를 끼워 한 문자열로 이어 붙입니다」
- al 12-3 `foreach` 안에서 지울 때의 `InvalidOperationException`: 이 장이 직접 설명한다. L262 「목록을 도는 중에 목록이 바뀌었다는 뜻입니다」
- al 12-4 `Peek`: 이 장이 직접 설명한다. L268 「맨 앞의 값을 **꺼내지 않고 보기만** 합니다」
- al 12-5 `Console.KeyAvailable`: 코드에 쓰지 않고 알고리즘 11장을 가리키는 문장에만 나온다. L320 「실제 키 입력은 Chapter 11처럼 `Console.KeyAvailable`로 받지만」
- al 13-1 방향 배열: 이 장이 직접 설명한다. L14 「`dx` 값 넷과 `dy` 값 넷을 **같은 순서로** 배열 두 개에 담아 두면」
- al 13-2 방문 표시 bool 2차원 배열의 기본값: 이 장이 직접 설명한다. L123 「`new bool[height, width]`로 만들면 모든 칸이 `false`에서 시작합니다.」
- al 13-1 LoadMap, IsWalkable: C# 문법이 아니라 알고리즘 03장에서 만든 메서드다. L23 「`LoadMap`과 `IsWalkable`은 Chapter 03과 같고」
- al 14-1 Queue<T>: 이 장은 큐를 직접 쓰지 않고 앞 장의 `Bfs`를 그대로 부른다. L16 「`Bfs`, `BuildPath`는 그대로 두고」
- al 14-1 struct Cell 정의: 이 장에서 새로 정의하지 않고 알고리즘 12장 것을 쓴다. L14 「플레이어 위치는 Chapter 12의 `Cell` 하나로 두고」. 다만 알고리즘 12장도 struct를 처음부터 가르치지 않고 C# 30장을 가리키므로(al 12 L66 「C# Chapter 30에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다」) 위 표의 cs 30 관계는 남긴다.
- al 14-2 `NextStepToward`, al 14-4 `StepTowardPlayer`, 거리 지도: 문법이 아니라 이 장이 직접 설명하는 알고리즘이다. L256 「이렇게 한 목표까지의 거리를 맵 전체에 적어 둔 배열을 **거리 지도**라고 부릅니다」
- al 15-4 시드가 같으면 같은 난수 순서: 알고리즘 09-2가 설명한다. L208 「Chapter 09-2에서 시드가 같으면 난수 순서가 같다는 것을 보았습니다.」 / al 09 L55 「이 출발점 숫자를 **시드(seed)**라고 합니다.」
- al 15-2 방향 배열 `DirX`, `DirY`로 네 방향 고르기: 알고리즘 13장의 기법이다. L83 「방향은 Chapter 13의 방향 배열 `DirX`, `DirY`에서」
- al 15-1 `[height, width]`로 세로를 먼저 쓰는 약속: 알고리즘 03장이 정했다. L75 「Chapter 03의 약속대로 `new char[height, width]`처럼 세로가 먼저입니다.」
- al 15-6 BFS 거리 배열로 연결 확인: 알고리즘 13장의 `Bfs`를 쓰고 검사 방법은 이 장이 설명한다. L389 「시작 칸에서 BFS를 한 번 돌리면, 이어진 칸은 모두 거리가 `-1`이 아닌 값이 됩니다.」
- al 16-8 KeyAvailable과 델타 타임: C# 장이 아니라 알고리즘 11장을 가리킨다. L1092 「`ReadKey` 대신 `KeyAvailable`과 델타 타임으로」
- al 16-2 IsWalkable, Bfs, FillWalls, GenerateDungeon, FloorCells, PickIndex: 알고리즘 과목의 앞 장에서 만든 메서드를 가져온다. L116 「먼저 앞 장의 메서드를 `Program` 안에 붙여 넣습니다」
- al 16-4 foreach 안에서 struct를 고치면 나는 컴파일 오류: 알고리즘 12장을 가리킨다. L475 「Chapter 12-2의 `struct Cell` 목록이라면 컴파일 오류가 났을 자리입니다」
- al 17-3 Math.Abs: 이 장이 직접 설명한다. L125 「C#에서는 **`Math.Abs(값)`**이 절댓값을 돌려줍니다」
- al 17-1, al 17-4, al 17-5, al 17-6, 연습 2·3: C# 코드가 없고 표와 손 계산만 있다. L188 「A* 전체는 코드로 만들지 않습니다」
- al 18-7 `Convert.ToString(값, 2)`: 둘째 인자의 뜻을 이 장이 직접 설명한다. L436 「두 번째 인자 `2`는 "2진수로 써 달라"는 뜻입니다」 `Convert` 자체는 cs 04-14(L989 「`Convert`는 여러 타입 사이의 변환 메서드를 모아 둔 것입니다」)에 있어 cs 04 행에 포함된다.
- al 18-8 `Convert.ToInt32(문자열, 2)`: 이 장이 직접 설명한다. L494 「`Convert.ToInt32(t, 2)`의 `2`도 "이 문자열은 2진수"라는 뜻입니다」
- al 18-4 `Math.Sqrt`: 이름만 나오고 코드에서는 쓰지 않는다. L193 「반복 조건은 `i <= Math.Sqrt(n)` 대신 `i * i <= n`으로 씁니다」
- al 18-7 숫자와 문자열의 `+`: 이 장이 직접 설명한다. L434 「숫자와 문자열을 `+`하면 문자열 잇기가 됩니다」
- 클래스·프로퍼티·상속·예외·람다·LINQ·2차원 배열·Random·콘솔 커서 API는 이 장에 나오지 않는다. L24 「static void Main()」은 C# 01장의 기본 뼈대다.
- al 19-1 재귀 호출: 이 장이 직접 설명한다. C# 과목에는 재귀를 가르치는 절이 없다. L15 「메서드가 자기 자신을 다시 부르는 것을 **재귀**라고 하고」
- al 19-3 호출 스택: 이 장이 직접 설명한다. L107 「프로그램은 아직 끝나지 않은 메서드 호출을 접시처럼 위로 쌓아 둡니다」
- al 19-4 long 범위 초과: 이 장이 직접 설명한다. L213 「`long`도 `20!`까지만 담을 수 있습니다」
- al 19-7 배열 새 칸의 기본값 0: 이 장이 직접 설명한다. L373 「C# 배열의 새 칸은 모두 `0`입니다」
- al 19-8 스택 오버플로: 이 장이 직접 설명한다. C# 과목에는 이 낱말이 나오지 않는다. L379 「호출이 너무 많이 쌓여 공간을 넘치면 프로그램이 그 자리에서 강제로 끝납니다」
- al 20-2 재귀 호출: 알고리즘 19장이 가르친다. al 19 L15 「메서드가 자기 자신을 다시 부르는 것을 **재귀**라고 하고」
- al 20-5 호출 스택과 스택 오버플로: 알고리즘 19장이 가르친다. al 19 L107 「이 쌓인 더미를 **호출 스택**이라고 합니다」, al 19 L379 「이것을 **스택 오버플로**라고 하고」
- al 20-2 LoadMap: 알고리즘 03장에서 만든 메서드다. L118 「`LoadMap`은 Chapter 03에서 만든 그대로이고」
- al 20-2 GetLength: 이 장이 직접 설명한다. L118 「`GetLength(0)`이 세로 줄 수, `GetLength(1)`이 가로 칸 수입니다」
- al 20-3 bool 2차원 배열의 기본값: 이 장이 직접 설명한다. L200 「`new bool[세로, 가로]`의 칸은 처음에 모두 `false`입니다」
- al 20-6 Queue: 코드에 쓰지 않고 바꿔 쓸 수 있다는 말만 한다. L461 「Chapter 13의 BFS와 같은 모양이 됩니다」
- al 20-6 struct Cell: 알고리즘 12장이 만들지만 struct 자체는 알고리즘 04장이 C# 30장을 먼저 읽으라고 하므로 관계로 남긴다. al 12 L14 「정수 `X`, `Y`를 담는 `struct`를 따로 만들고」, al 04 L10 「이 장은 C# 과정 Chapter 30 **struct와 값 형식**의 `struct`, 생성자」
- al 21-1 temp로 두 칸 맞바꾸기: 이 장이 직접 설명한다. L16 「원래 값을 잠깐 담아 둘 변수 `temp`를 씁니다.」
- al 21-1 배열을 넘기면 호출한 쪽도 바뀜: cs 08-10과 같은 내용이지만 이 장이 직접 설명한다. L59 「배열을 메서드에 넘기면 메서드 안에서 바꾼 칸이 `Main`의 `scores`에도 그대로 보입니다.」
- al 21-5 Chapter 02, al 21-6 Chapter 22 `List.Sort`: 알고리즘 과목의 장을 가리키고 이 장 코드에서는 쓰지 않는다. L372 「큰 데이터에는 Chapter 22의 `List.Sort`처럼 더 빠른 방법을 씁니다.」
- al 22-5 인자 없는 Sort()와 Reverse(): C#에서는 25-4가 가르치지만 이 장이 직접 설명한다. L236 「내림차순이 필요하면 정렬한 뒤 순서를 뒤집는 **`Reverse()`**를 부릅니다」
- al 22-5 string.Join에 리스트 넘기기: 이 장이 직접 설명한다. L273 「`string.Join(" ", scores)`는 리스트 값을 공백으로 이어 한 줄 문자열로 만듭니다」
- al 22-1 호출 자리에서 out 변수 선언: 이 장이 직접 설명한다. L60 「`out int c1`은 호출하면서 변수를 바로 만들고, 메서드가 넣어 준 비교 횟수를 받습니다」
- al 22-3 int 범위 넘침: 이 장이 직접 설명한다. L82 「두 수를 더하다가 `int` 범위를 넘는 일을 막아 줍니다」
- al 22-6 비교 람다가 돌려주는 값의 규칙: 이 장이 직접 설명한다. L278 「음수이면 `a`가 앞, 양수이면 `b`가 앞, `0`이면 둘이 같다는 뜻입니다」
- al 22-6 List의 Count: 이 장이 직접 설명한다. L334 「리스트 길이는 배열의 `Length`가 아니라 `Count`입니다」
- al 22-7 문자열 CompareTo: 이 장이 직접 설명한다. L401 「`a.Name.CompareTo(b.Name)`은 문자열의 사전 순서를 비교합니다」
- al 23-1 Peek: 이 장이 직접 설명한다. L14 「꺼내지 않고 맨 위 값만 보는 것은 **Peek**입니다」
- al 23-4 Enqueue·Dequeue: 직접 만드는 `IntQueue`의 메서드이고 이 장이 설명한다. L204 「**Enqueue**는 그 칸에 넣고 `count`를 늘리고」
- al 23-5 중괄호 없는 한 줄 if: 이 장이 직접 설명한다. L372 「`if` 뒤에 문장이 하나뿐이면 중괄호 없이 한 줄로 쓸 수 있습니다」
- al 23-6 Console.ReadKey: 코드에서 쓰지 않고 알고리즘 03장을 가리키기만 한다. L496 「이 자리에 Chapter 03의 `Console.ReadKey(true).Key` 루프를 넣으면 됩니다」
- al 23-6 IsWalkable·LoadMap: 알고리즘 03장에서 만든 메서드다. L378 「맵과 `IsWalkable`은 Chapter 03의 약속 그대로입니다」
- al 23-6 Cell: 알고리즘 12장에서 만든 struct를 그대로 쓴다. 알고리즘 12장과 04장은 struct를 스스로 가르치지 않고 C# 30장을 가리키므로 C# 선수 관계는 위 표에 남겼다. L497 「`Cell`은 Chapter 12에서 만든 그대로라」
- al 23 연습 3 Clear: 문제 글이 직접 설명한다. L641 「새 이동 때 스택을 모두 비우는 `redo.Clear();`를 부릅니다」
- al 24-8 `LinkedList<T>`와 그 메서드: 이 장이 직접 설명한다. C# 과목에는 `LinkedList`가 나오지 않는다. L487 「앞뒤 넣기는 `AddFirst(값)`, `AddLast(값)`, 앞뒤 빼기는 `RemoveFirst()`, `RemoveLast()`입니다」
- al 24-8 `using System.Collections.Generic;`: 이 장이 직접 알려 준다. L487 「`using System.Collections.Generic;`이 필요하고」
- al 24-2 nullable 경고(cs 26): 뒤에서 배운다고 미루는 문장이라 선수 관계가 아니다. L127 「이 경고를 다루는 방법은 C# 과정 Chapter 26에서 배웁니다」
- al 24-2 자기 타입을 가리키는 필드 `Next`: 이 장이 직접 설명한다. L66 「`Next`의 타입이 `Node` 자신이라는 점이 핵심입니다」
- al 24-1, 24-5 O(n)·O(1)과 밀기·순차 탐색: C#이 아니라 알고리즘 과목 앞 장의 내용이다. L57 「Chapter 21 삽입 정렬의 밀기와 같습니다」, L265 「Chapter 22의 순차 탐색과 같습니다」
- al 25-1 재귀: 알고리즘 19장에서 배운 것을 쓴다. L24 「Chapter 19의 재귀가 잘 맞습니다」
- al 25-1 필드 선언과 함께 초기화: 이 장이 직접 설명한다. L81 「`Children` 필드는 선언하면서 `new List<SkillNode>()`로 빈 목록을 만들어 둡니다」
- al 25-2 자기 타입을 가리키는 필드 `Left`, `Right`: 알고리즘 24장의 노드와 같은 모양이고 이 장이 직접 설명한다. L151 「점을 따라 화살표를 차례로 타고 내려갑니다」
- al 25-4 `List<int>[]` 리스트의 배열: 이 장이 직접 설명한다. L313 「`new List<int>[6]`은 리스트 6개를 담을 **칸**만 만듭니다」
- al 25-5 방문 표시 `bool[] visited`: 알고리즘 20장에서 배운 것을 쓴다. L321 「Chapter 20의 방문 표시 `bool[] visited`를 씁니다」
- al 25-6 거리 배열 `dist`와 BFS 뼈대: 알고리즘 13장에서 배운 것을 쓴다. L470 「Chapter 13의 거리 배열과 같은 약속입니다」
- al 25 연습 3 `List<T>.Reverse()`: 알고리즘 22장이 먼저 설명했고 이 장도 쓰임을 적는다. algorithm/22-binary-search-sort.md L236 「내림차순이 필요하면 정렬한 뒤 순서를 뒤집는 **`Reverse()`**를 부릅니다」 / L630 「보스방부터 거꾸로 쌓였으므로 `Reverse()`로 뒤집습니다」
- al 25 연습 3 부모 배열 `parent`: 알고리즘 13장에서 배운 것을 쓴다. L622 「25-6의 BFS에 Chapter 13처럼 **부모 배열**을 더해」

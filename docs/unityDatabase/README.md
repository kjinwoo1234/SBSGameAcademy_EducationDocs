# 유니티 데이터베이스 자습 자료 (C# · SQLite)

[Unity 3D 과정](../unity3d/README.md)에서 만든 **Lantern**에 저장 기능을 붙이며 게임 데이터를 다루는 방법을 배우는 자료입니다.
껐다 켜도 남는 세이브 파일에서 출발해, 기획자의 데이터 표, SQL과 관계형 데이터베이스, 게임 안의 SQLite, 여러 사람의 점수를 모으는 작은 웹 서버까지 차례로 만듭니다.
마지막 장에서 Lantern에 체크포인트 저장과 타이틀 화면의 이어하기를 붙여 마무리합니다.

> 이 자료는 **C#과 유니티 기준**입니다. Part 02의 SQL 문법은 다른 언어·엔진에서도 그대로 쓰지만, 세이브 파일·SQLite 연동·웹 요청 코드는 유니티 전용입니다.

![Lantern의 타이틀 화면과 저장 흐름: 왼쪽은 새 게임과 이어하기 버튼이 있는 타이틀, 가운데는 불이 켜진 등불 기둥 체크포인트, 오른쪽은 DB Browser for SQLite로 연 랭킹 테이블](./img/00-database-overview.png)

## 권장 대상

- Unity 3D 과정을 마치고 Lantern 프로젝트를 가지고 있는 학습자
- 게임의 저장, 데이터 표, 서버의 데이터가 어떻게 돌아가는지 처음 배우는 학습자

## 선수지식

- [C#](../csharp/README.md) 과정 Chapter 01~32. 그 가운데 Chapter 15 파일 입출력, 16 제네릭, 17 람다, 19와 27 async, 20 `using`, 24 컬렉션, 25 null 연산자, 32 코루틴과 `Awaitable`을 이 과정에서 그대로 씁니다.
- [Unity 2D 과정](../unity/README.md) Chapter 01~35. 특히 Chapter 10 ScriptableObject, 26 체크포인트, 31 타이틀 화면, 33 PlayerPrefs와 `GameSettings`를 이어서 씁니다.
- [Unity 3D 과정](../unity3d/README.md) Chapter 01~24와 Chapter 29 인벤토리. `Lantern.Player`, `Lantern.Combat`의 `Health`, `Lantern.Items`의 `ItemData`와 `Inventory`를 고치거나 저장합니다.

## 완주 후 역량

- `persistentDataPath`에 JSON 세이브 파일을 저장 슬롯과 버전 번호로 관리하고, 깨진 파일을 안전하게 처리할 수 있다.
- CSV 데이터 표를 에디터 메뉴로 ScriptableObject 에셋에 옮길 수 있다.
- SQL로 테이블을 만들고, 행을 넣고 고치고 지우고, 조건과 순서와 집계와 JOIN으로 원하는 데이터를 꺼낼 수 있다.
- 게임 데이터를 기본 키와 외래 키로 이어진 테이블로 설계할 수 있다.
- Unity에서 SQLite 데이터베이스를 매개변수와 트랜잭션으로 안전하게 쓸 수 있다.
- C# 콘솔로 JSON 웹 API 서버를 만들고, Unity에서 `UnityWebRequest`로 그 서버와 주고받을 수 있다.

## 읽기 전에

- **에디터 버전**: Unity 3D 과정과 같은 Unity 6(6000.6)의 영어 에디터 기준입니다. 메뉴와 창 이름은 화면에 보이는 영어 그대로 적었습니다.
- **프로젝트**: 새 프로젝트를 만들지 않고 3D 과정의 `MyLantern` 프로젝트에 이어서 만듭니다. 이 과정에서 만드는 스크립트는 `Lantern.Save`, `Lantern.Ranking` 같은 이름 공간에 둡니다.
- **도구**: SQL 실습은 무료 프로그램 DB Browser for SQLite로 합니다. 설치는 Chapter 04에서 다룹니다. 서버 실습은 C# 과정에서 쓴 Visual Studio 콘솔 앱으로 합니다.
- **순서**: Chapter 01~03은 Unity, Chapter 04~07은 DB Browser, Chapter 08은 Unity, Chapter 09는 Visual Studio, Chapter 10~11은 다시 Unity입니다. Chapter 10을 하는 동안에는 Chapter 09의 서버를 켜 둡니다.
- 본 과정 문서에는 설치용 공식 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

### Part 01. 파일로 저장하기

- [Chapter 01 저장이 필요한 이유와 파일 저장](./01-save-file-basics.md)
- [Chapter 02 JsonUtility로 세이브·로드](./02-json-save-load.md)
- [Chapter 03 CSV와 ScriptableObject로 데이터 테이블](./03-data-table-csv.md)

### Part 02. SQL과 관계형 데이터베이스

- [Chapter 04 관계형 데이터베이스와 SELECT](./04-relational-db-select.md)
- [Chapter 05 INSERT·UPDATE·DELETE](./05-insert-update-delete.md)
- [Chapter 06 기본 키·외래 키와 JOIN](./06-key-join.md)
- [Chapter 07 게임 DB 설계와 정규화](./07-table-design.md)

### Part 03. 게임에서 데이터베이스 쓰기

- [Chapter 08 유니티에서 SQLite 쓰기](./08-unity-sqlite.md)
- [Chapter 09 웹 API와 작은 랭킹 서버](./09-web-api-server.md)
- [Chapter 10 UnityWebRequest로 랭킹 올리고 받기](./10-unitywebrequest-ranking.md)

### Part 04. 마무리

- [Chapter 11 Lantern에 세이브·로드 붙이기](./11-lantern-save-load.md)

---

[상위 문서로 돌아가기](../../README.md)

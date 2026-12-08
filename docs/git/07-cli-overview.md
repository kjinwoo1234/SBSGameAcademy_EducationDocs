# Chapter 7 CLI 환경에서 Git 명령어 살펴보기

## 학습 목표
- CLI를 쓰는 이유를 실무 관점에서 설명한다.
- 프로젝트 폴더에서 Git Bash를 열고 경로 이동·저장소 상태를 확인한다.
- `git init`, `git add`, `git commit`, `git log`를 SourceTree의 생성, 스테이지에 올리기, 커밋, History와 짝지어 사용한다.
- `git remote add`, `git push`, `git clone`, `git pull`로 원격 저장소를 연결하고 주고받는다.

## 본문

<a id="ch7-1"></a>
### 7-1 왜 CLI를 사용할까?

**CLI**는 **Command Line Interface**의 약자로, 한국어로는 “명령줄 인터페이스”입니다. 마우스로 버튼을 누르는 GUI와 달리, 텍스트 명령으로 Git을 조작합니다. **스크립트 자동화**, **서버 SSH 환경**, **상세 옵션 제어**에는 CLI가 GUI보다 유리한 경우가 많습니다. Chapter 0부터 Chapter 6까지는 SourceTree와 GitHub 웹 화면으로 감을 익혔습니다. 이제 SourceTree에서 누르던 단추를 하나씩 명령으로 옮깁니다.

아래 표를 읽고 GUI와 CLI의 차이를 한 번씩 말로 정리해 보세요.

| GUI | CLI |
|-----|-----|
| 시각적·입문에 쉬움 | 로그·옵션·자동화에 강함 |
| 화면마다 다름 | 명령어는 도구 간 동일 개념 |

**표 해석**
- GUI는 클릭 위치가 도구마다 달라질 수 있습니다.
- CLI는 `git status`처럼 **같은 이름**으로 상태를 물을 수 있어 문서·자동화에 맞습니다.

---

<a id="ch7-2"></a>
### 7-2 Git Bash 시작하기

Windows에서는 **Git for Windows**에 포함된 **Git Bash**가 흔합니다. Bash는 명령을 입력하는 창입니다. `pwd`는 지금 폴더 경로를 보여 주고, `ls`는 목록을, `cd 폴더`는 그 폴더로 이동합니다. 경로에 공백이 있으면 따옴표로 감쌉니다. Git Bash는 Chapter 0에서 Git을 설치할 때 함께 설치되었습니다.

먼저 연습할 빈 폴더를 만들고 그 폴더에서 Git Bash를 엽니다.

1. 탐색기에서 `C:\work\my-repo` 폴더를 새로 만들고 그 안으로 들어갑니다. Chapter 0에서 만든 저장소 폴더와 겹치지 않게 새 폴더를 씁니다.
2. 폴더 안 빈 곳을 마우스 오른쪽 단추로 누릅니다. Windows 11에서는 짧은 메뉴가 먼저 나오므로 맨 아래 **추가 옵션 표시**를 누릅니다.

![폴더 빈 곳을 오른쪽 단추로 누른 메뉴의 추가 옵션 표시](./img/quickstart_1.png)

3. 펼쳐진 메뉴에서 **Open Git Bash here**를 누릅니다. 바로 위의 **Open Git GUI here**는 다른 프로그램이니 고르지 않습니다.

![추가 옵션 메뉴의 Open Git Bash here](./img/quickstart_2.png)

4. 검은 Git Bash 창이 열립니다. 창 제목에 지금 폴더 경로가, 첫 줄 끝에 노란 글자로 현재 위치가 보이고, 그 아래 `$` 뒤에 명령을 입력합니다.

![Git Bash 창](./img/quickstart_3.png)

그림의 창은 `Downloads` 폴더에서 열려 있습니다. 이처럼 다른 폴더에서 열렸다면 `cd`로 연습 폴더까지 이동합니다. 아래를 순서대로 입력해 보세요. `my-repo`는 본인 연습 폴더 경로로 바꿉니다.

```bash
cd "/c/work/my-repo"
pwd
```

**예상 출력**

```text
/c/work/my-repo
```

**명령 해석**
- `cd "…"` — 작업할 저장소 폴더로 이동합니다. 따옴표는 공백 있는 경로를 하나의 인자로 묶습니다.
- `pwd` — 이동이 맞았는지 현재 경로를 확인합니다.

폴더에 왔으면 `git status`로 Git이 이 폴더를 저장소로 아는지 먼저 확인합니다. 저장소 폴더라면 출력에 `On branch` 같은 줄이 보입니다. 방금 만든 빈 폴더는 아직 저장소가 아니라서 아래처럼 나옵니다.

```bash
git status
```

**예상 출력**

```text
fatal: not a git repository (or any of the parent directories): .git
```

**명령 해석**
- `fatal: not a git repository` — 이 폴더와 그 위 폴더 어디에도 `.git`이 없어 저장소가 아니라는 뜻입니다. 7-3에서 `git init`으로 이 폴더를 저장소로 만듭니다.

---

<a id="ch7-3"></a>
### 7-3 기본 Git 명령어 살펴보기

Chapter 0에서 SourceTree로 한 일은 모두 Git 명령 하나씩에 대응합니다. SourceTree는 단추를 누를 때 뒤에서 이 명령을 대신 실행합니다.

| SourceTree 동작 | Git 명령 |
|------|---------|
| **생성** | `git init` |
| **파일 상태** | `git status` |
| **+** / **모두 스테이지에 올리기** | `git add` |
| 메시지를 적고 **커밋** | `git commit -m "메시지"` |
| **History** | `git log` |

#### 저장소 만들기: `git init`

`git init`은 지금 폴더를 **저장소**로 만듭니다. SourceTree의 **생성**과 같은 일입니다. 실행하면 폴더 안에 `.git`이라는 숨김 폴더가 생기고, 이후 모든 커밋 기록이 이 `.git` 안에 쌓입니다. `.git`을 지우면 기록도 함께 사라집니다.

**주의:** `git init`은 반드시 **본인 프로젝트 폴더**나 연습 폴더 안에서 실행합니다. Git은 `.git`이 있는 폴더 아래의 모든 파일을 기록할 대상으로 봅니다. 바탕화면이나 사용자 폴더처럼 큰 폴더에서 실행하면 관계없는 파일까지 모두 대상이 됩니다. 실행 전에 `pwd`로 위치를 꼭 확인합니다.

7-2에서 연 `my-repo` 폴더의 Git Bash에서 아래를 입력합니다. `ls -a`의 `-a`는 이름이 `.`으로 시작하는 숨김 항목까지 보여 주는 옵션입니다.

```bash
pwd
git init
ls -a
```

**예상 출력**

```text
/c/work/my-repo
Initialized empty Git repository in C:/work/my-repo/.git/
./  ../  .git/
```

**명령 해석**
- `git init` — `Initialized empty Git repository`는 커밋이 하나도 없는 빈 저장소를 만들었다는 뜻입니다. 뒤의 경로가 `.git`이 생긴 위치입니다.
- `ls -a` — `.git/`이 보이면 저장소가 된 것입니다. `./`와 `../`는 현재 폴더와 위 폴더를 가리키는 표시입니다.

#### 첫 커밋 남기기: `git add`, `git commit`

탐색기에서 `my-repo` 폴더를 열고 **보기** > **표시** > **파일 확장명**을 켭니다. Windows는 기본으로 `.txt` 같은 **확장명**을 숨기기 때문에, 이 설정을 켜지 않고 새 텍스트 문서의 이름을 `README.md`로 바꾸면 실제 파일 이름은 `README.md.txt`가 됩니다. 확장명이 보이는 상태에서 새 텍스트 문서를 만들고 이름을 `.txt`까지 모두 지워 `README.md`로 바꿉니다. 확장명을 바꾸겠냐는 창이 뜨면 **예**를 누릅니다. 파일을 열어 아무 문장이나 한 줄 적어 저장합니다. 그다음 Git Bash에서 아래를 입력합니다.

```bash
git add README.md
git commit -m "Add README"
```

**예상 출력**

```text
[main (root-commit) f6e5d4c] Add README
 1 file changed, 1 insertion(+)
 create mode 100644 README.md
```

**명령 해석**
- `git add README.md` — SourceTree에서 파일 오른쪽 **+**를 눌러 **스테이지에 올라간 파일**로 옮긴 것과 같습니다.
- `git commit -m "Add README"` — 메시지 칸에 `Add README`를 적고 **커밋**을 누른 것과 같습니다. 출력 첫 줄의 `main`은 브랜치 이름, `root-commit`은 이 저장소의 첫 커밋이라는 표시, `f6e5d4c`는 커밋 번호의 앞부분입니다. 커밋 번호는 사람마다 다르게 나옵니다.

`git add README.md`에서 `fatal: pathspec 'README.md' did not match any files`가 나오면 그 이름의 파일이 폴더에 없다는 뜻입니다. `ls`를 입력해 `README.md.txt`가 보이면 탐색기에서 파일 확장명을 켜고 이름을 `README.md`로 고친 뒤 다시 `git add README.md`를 입력합니다.

#### 상태와 차이 보기: `git status`, `git diff`

로컬에서 자주 쓰는 흐름은 **상태 보기 → 차이 확인 → 스테이징 → 커밋 → 로그 확인**입니다. `README.md`에 한 줄을 더 적어 저장한 뒤, 상태와 차이를 보는 명령부터 실행해 보세요.

```bash
git status
git diff
```

**예상 출력**

```text
On branch main
Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
        modified:   README.md
```

`git diff`는 아직 스테이징하지 않은 줄 단위 차이를 보여 줍니다. 변경이 없으면 출력이 비어 있을 수 있습니다.

**명령 해석**
- `git status` — 현재 브랜치와 수정·스테이징 상태를 요약합니다.
- `git diff` — 작업 트리와 스테이징 영역 사이의 내용 차이를 봅니다.

#### 다시 커밋하고 기록 보기: `git log`

이어서 스테이징과 커밋입니다. `-m`은 커밋 메시지를 **같은 줄에 문자열로** 붙일 때 씁니다. `add -p`는 파일 전체가 아니라 **변경 덩어리를 골라** 스테이징할 때 씁니다. 처음이면 `git add README.md`처럼 파일 단위로 연습해도 됩니다.

```bash
git add README.md
git commit -m "Update README"
git log --oneline -n 5
```

**예상 출력**

```text
a1b2c3d Update README
f6e5d4c Add README
```

**명령 해석**
- `git add README.md` — 해당 파일을 다음 커밋 후보로 올립니다.
- `git commit -m "…"` — `-m` 뒤 따옴표 문자열이 커밋 메시지입니다.
- `git log --oneline -n 5` — 최근 커밋을 한 줄 요약으로 최대 5개 보여 줍니다. SourceTree **History**의 커밋 줄 목록과 같은 내용이며, 가장 최근 커밋이 맨 위에 옵니다.

`git add -p`와 `git log --graph --decorate` 같은 옵션은 익숙해진 뒤 같은 명령에 붙여 확장하면 됩니다. 브랜치를 만들고 합치는 명령은 다음 장에서 다룹니다.

---

<a id="ch7-4"></a>
### 7-4 원격 저장소 관련 Git 명령어 살펴보기

원격 작업은 **원격을 연결**하고 **어디를 원격으로 아는지 확인**한 뒤, **가져오기**와 **보내기**를 구분합니다.

| SourceTree 동작 | Git 명령 |
|------|---------|
| **설정** > **원격** > **추가** | `git remote add origin <주소>` |
| **Push** | `git push` |
| **클론** | `git clone <주소>` |
| **Pull** | `git pull` |

#### 원격 연결하기: `git remote add`

Chapter 0의 0-4처럼 GitHub에서 **Add a README file**을 체크하지 않은 빈 저장소를 새로 만들고 **HTTPS** 주소를 복사합니다. 그다음 7-3의 `my-repo` 폴더 Git Bash에서 아래를 입력합니다.

**주의:** `USER`와 `REPO`는 **본인 GitHub 계정 이름**과 **방금 만든 저장소 이름**으로 바꿉니다. 복사한 주소를 그대로 붙여 넣어도 됩니다. Git Bash에서는 `Ctrl+V` 대신 `Shift+Insert`로 붙여 넣습니다.

```bash
git remote add origin https://github.com/USER/REPO.git
git remote -v
```

**예상 출력**

```text
origin  https://github.com/USER/REPO.git (fetch)
origin  https://github.com/USER/REPO.git (push)
```

**명령 해석**
- `git remote add origin …` — 복사한 주소에 `origin`이라는 이름을 붙여 등록합니다. SourceTree **원격 저장소 정보** 창에서 **원격 이름**에 `origin`, **URL / 경로**에 주소를 넣고 **확인**을 누른 것과 같습니다. 성공하면 아무것도 출력하지 않습니다.
- `git remote -v` — `-v`는 상세 보기입니다. 원격 이름과 URL이 함께 나옵니다. 가져올 때(`fetch`)와 보낼 때(`push`) 쓰는 주소가 한 줄씩 나오며, 보통 둘이 같습니다.

#### 처음 올리기: `git branch -M main`, `git push -u`

```bash
git branch -M main
git push -u origin main
```

**예상 출력**

```text
Enumerating objects: 6, done.
...
To https://github.com/USER/REPO.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
```

**명령 해석**
- `git branch -M main` — 지금 브랜치 이름을 `main`으로 맞춥니다. Chapter 0에서 기본 브랜치를 `main`으로 설치했다면 이미 `main`이라 바뀌는 것이 없습니다. GitHub가 새 저장소 화면에 안내하는 명령이라 함께 익혀 둡니다.
- `git push -u origin main` — 로컬 `main`의 커밋을 `origin`의 `main`으로 올립니다. SourceTree **Push** 창에서 `origin`을 고르고 `main`을 체크한 뒤 **Push**를 누른 것과 같습니다.
- `-u` — 로컬 `main`과 `origin/main`을 짝지어 기억합니다. 출력 마지막 줄 `set up to track`이 그 표시이고, SourceTree Push 창의 **추적?** 칸과 같은 설정입니다. 한 번 해 두면 다음부터는 `git push`, `git pull`만 쳐도 같은 원격과 브랜치를 씁니다.
- 처음 올릴 때 GitHub 로그인 창이 뜨면 브라우저에서 로그인하고 허용합니다. 브라우저에서 GitHub 저장소 페이지를 새로고침하면 올린 `README.md`가 보입니다.

가져오기와 보내기는 역할이 다릅니다. 아래 표를 먼저 읽고, 연습 저장소에서 `fetch`와 `status`만 순서대로 실행해 보세요.

| 명령 | 하는 일 |
|------|---------|
| `git fetch origin` | 원격 갱신 정보를 가져옴. 로컬 `main` 커밋은 바로 안 바뀔 수 있음 |
| `git pull origin main` | fetch 후 현재 브랜치에 통합. 설정에 따라 merge 또는 rebase |
| `git push origin main` | 로컬 커밋을 원격 `main`으로 보냄 |

```bash
git fetch origin
git status
```

**명령 해석**
- `fetch`만 하면 원격 추적 정보(`origin/main` 등)가 갱신되고, 내가 체크아웃한 `main` 끝은 그대로일 수 있습니다.
- 그래서 `git log main`과 `git log origin/main`이 달라 보일 수 있습니다.
- `pull`은 가져오면서 현재 브랜치까지 맞추고, `push`는 내 커밋을 원격으로 보냅니다. `push`가 거절되면 원격에 없는 새 커밋이 있는 경우가 많아, 먼저 `fetch`/`pull`로 맞춘 뒤 다시 보냅니다.

#### 처음 받기와 새 커밋 받기: `git clone`, `git pull`

다른 PC에서 프로젝트를 **처음** 받을 때는 `git clone`을 씁니다. SourceTree **클론**과 같은 일로, GitHub의 기록 전체를 `.git`과 함께 **새 폴더로 복사**하고 `origin`도 미리 연결해 둡니다. 이미 받아 둔 폴더에 팀원이 올린 새 커밋만 반영할 때는 `git pull`을 씁니다. SourceTree **Pull**과 같은 일입니다.

| 명령 | 언제 쓰나 |
|------|-----------|
| `git clone <주소>` | 프로젝트를 이 PC에 처음 받을 때. 새 폴더가 생김 |
| `git pull` | 이미 있는 저장소 폴더에 원격의 새 커밋을 반영할 때 |

**주의:** 클론은 **새 폴더가 생겨도 되는 위치**에서 실행합니다. `git init`을 한 `my-repo` 폴더 안에서 클론하지 않습니다. 탐색기에서 `C:\work\clone-test` 폴더를 새로 만들고 그 안에서 **Open Git Bash here**로 Git Bash를 연 뒤 아래를 입력합니다. `USER`와 `REPO`는 본인 값으로 바꿉니다.

```bash
git clone https://github.com/USER/REPO.git
cd REPO
git pull
```

**예상 출력**

```text
Cloning into 'REPO'...
...
Already up to date.
```

**명령 해석**
- `git clone …` — `Cloning into 'REPO'...`는 저장소 이름과 같은 `REPO` 폴더를 만들어 그 안에 복사한다는 뜻입니다. 클론한 폴더에서는 `git remote add`와 `git push -u`를 다시 할 필요가 없습니다.
- `cd REPO` — 클론으로 생긴 폴더 안으로 들어갑니다. 저장소 명령은 `.git`이 있는 그 폴더 안에서 실행해야 합니다.
- `git pull` — 원격에 새 커밋이 없으면 `Already up to date.`가 나옵니다. 새 커밋이 있으면 받아 온 파일과 줄 수가 짧게 출력되고 폴더의 파일이 바뀝니다.

이 장 범위는 CLI 이유·Bash 이동·로컬 기본 명령·원격 fetch/pull/push 구분입니다. 브랜치 생성·병합·리베이스·태그는 다음 장에서 이어갑니다.

### 연습문제

**문제 1**
- 문제: `fetch`만 했을 때 `git log origin/main`과 `git log main`이 달라질 수 있는 이유를 두 문장 이내로 설명하세요.
- 입력: 없음. 본문 7-4를 근거로 서술
- 출력: fetch는 원격 추적 정보를 갱신하고 로컬 `main` 끝은 바로 안 바꿀 수 있다는 설명이 포함된 문장
- 조건: “그냥 다르다”만 쓰지 말 것

**문제 2**
- 문제: `git push`가 rejected될 때 가장 먼저 의심할 원인 두 가지를 쓰세요.
- 입력: 없음
- 출력: 원인 두 줄. 예: 원격에 로컬에 없는 커밋이 있음 / 권한·보호 규칙으로 직접 푸시가 막힘
- 조건: 본문 7-4와 앞 장 브랜치 보호 맥락 중 최소 하나를 포함해도 됨

**문제 3**
- 문제: `git commit -m "Fix typo"`에서 `-m`과 따옴표의 역할을 각각 한 줄로 쓰세요.
- 입력: 없음
- 출력: `-m` = 메시지 옵션, 따옴표 = 메시지 문자열 경계(공백 포함)라는 요지
- 조건: 본문 7-3 기준

**문제 4**
- 문제: 빈 폴더를 저장소로 만들 때와 GitHub에 있는 저장소를 이 PC에 처음 받을 때 쓰는 Git 명령을 각각 쓰고, SourceTree에서 같은 일을 하는 단추 이름을 함께 쓰세요.
- 입력: 없음
- 출력: 두 줄. 각 줄에 상황, Git 명령, SourceTree 단추
- 조건: 본문 7-3, 7-4 기준

### 정답 포인트
- 문제 1: `fetch`는 `origin/main` 같은 원격 추적 정보를 갱신하고, 체크아웃 중인 `main` 포인터는 즉시 옮기지 않을 수 있다.
- 문제 2: 원격에 새 커밋이 있어 이력이 갈라짐; 권한 부족 또는 브랜치 보호로 직접 푸시 거부.
- 문제 3: `-m`은 커밋 메시지를 인자로 넘기는 옵션이고, 따옴표는 공백 포함 메시지를 하나의 문자열로 묶는다.
- 문제 4: 빈 폴더를 저장소로 만들 때는 `git init`, SourceTree **생성**. 처음 받을 때는 `git clone <주소>`, SourceTree **클론**.

---

[<< 이전 문서](./06-github-features.md) / [다음 문서 >>](./08-cli-branch.md)

[상위 문서로 돌아가기](./README.md)

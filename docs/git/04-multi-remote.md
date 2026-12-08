# Chapter 4 둘 이상의 원격 저장소로 협업하기

## 학습 목표

- 포크(fork) 저장소와 upstream 원격을 구성한다.
- 오픈소스 기여 흐름(PR)을 말로 설명한다.
- 리베이스(rebase)의 목적과 위험을 구분한다.

## 본문

<a id="ch4-1"></a>

### 4-1 포크: 원격 저장소를 복사해서 새로운 원격 저장소 만들기

**포크**는 GitHub에서 다른 사람의 저장소를 **내 계정 아래 복제**하는 기능입니다. 포크한 저장소는 원본과 따로 움직이는 별개의 원격입니다. 내 PC에서는 **`origin`**을 내 포크, **`upstream`**을 원본으로 두는 구성을 흔히 씁니다.

| 원격 이름 | 가리키는 곳 | 하는 일 |
| --- | --- | --- |
| `origin` | 내 포크 | 내 커밋을 푸시하는 곳 |
| `upstream` | 원본 저장소 | 원본의 새 커밋을 받아 오는 곳 |

#### 포크하고 클론하기

연습할 원본은 강사가 알려 준 연습용 저장소나 짝의 GitHub 저장소를 씁니다. 아래 순서로 포크하고 내 PC로 받습니다.

1. 브라우저에서 원본 저장소 페이지를 열고 로그인합니다.
2. 페이지 오른쪽 위의 **Fork**를 누릅니다.
3. **Create a new fork** 화면에서 **Owner**가 내 계정인지 확인하고 **Create fork**를 누릅니다. 주소가 `https://github.com/YOU/REPO`인 내 포크 페이지가 열립니다.

![Create a new fork 화면](./img/04-github-create-fork.png)

1. **Owner**: 내 계정
2. **Repository name**: 원본과 같은 이름
3. **Create fork** 단추

4. 내 포크 페이지에서 HTTPS 주소를 복사하고, [Chapter 0](./00-quickstart.md)의 0-5 클론하기와 같은 순서로 SourceTree에서 클론합니다. 클론한 저장소에는 `origin`이 내 포크 주소로 이미 연결되어 있습니다.

#### upstream 원격 추가하기

원본의 새 커밋을 받으려면 원본 주소를 두 번째 원격으로 추가합니다. [Chapter 0](./00-quickstart.md)의 0-4에서 `origin`을 추가한 것과 같은 창을 씁니다.

1. 원본 저장소 페이지에서 HTTPS 주소를 복사합니다. 주소는 `https://github.com/ORIGINAL/REPO.git` 꼴입니다.
2. SourceTree에서 클론한 저장소 탭을 열고 도구 모음 오른쪽 끝의 **설정**을 누릅니다.
3. **저장소 설정** 창의 **원격** 탭에서 **추가**를 누릅니다.
4. **원격 저장소 정보** 창의 **원격 이름**에 `upstream`을 적고, **URL / 경로**에 원본 주소를 붙여 넣은 뒤 **확인**을 누릅니다.
5. **원격 저장소 경로** 목록에 `origin`과 `upstream` 두 줄이 보이면 **확인**을 눌러 창을 닫습니다.

![저장소 설정의 원격 저장소 경로](./img/04-sourcetree-remote-upstream.png)

1. **원격** 탭
2. 내 포크 주소가 적힌 `origin` 줄
3. 원본 주소가 적힌 `upstream` 줄

#### upstream 가져오기

원격을 추가했다고 원본의 기록이 바로 내려오지는 않습니다. Git의 **fetch**는 원격의 새 커밋 정보를 가져오기만 하고 내 브랜치와 작업 폴더는 그대로 두는 동작입니다. SourceTree 한국어 화면에서는 이 단추를 **패치**라고 부릅니다.

1. 도구 모음의 **패치**를 누릅니다.
2. **패치** 창에서 **모든 원격 저장소에서 가져오기**를 체크하고 **확인**을 누릅니다.
3. 왼쪽 사이드바의 **원격**을 펼치고, 그 아래 `origin`과 `upstream`도 펼칩니다.

![패치 창과 upstream이 생긴 사이드바](./img/04-sourcetree-fetch-upstream.png)

1. **패치** 창의 **모든 원격 저장소에서 가져오기** 체크
2. 사이드바 **원격** 아래의 `origin`과 `upstream`
3. 그래프의 `upstream/main` 레이블

예상 결과:

```text
사이드바 원격 아래에 origin과 upstream이 함께 보인다.
upstream을 펼치면 main이 있고, History 그래프에 upstream/main 레이블이 붙은 커밋이 보인다.
```

**절차 해석.** `upstream/main`은 원본 `main`이 마지막으로 가져온 시점에 어디를 가리켰는지 보여 주는 표시입니다. 내 `main`과 따로 움직이므로, 원본에 새 커밋이 생기면 다시 **패치**해야 레이블이 따라옵니다. 포크와 upstream을 팀 전략과 함께 다시 보는 내용은 [Chapter 14](./14-branch-comparison-fork-team-pr.md)에서 이어집니다.

---

<a id="ch4-2"></a>

### 4-2 원본 저장소에 풀 리퀘스트 보내고 병합하기

내 포크의 브랜치에서 **원본 저장소로 PR**을 엽니다. base는 원본 `main`입니다. 원본 메인테이너가 리뷰한 뒤 **Merge**하면 원본에 반영됩니다. 포크의 `main`은 자동으로 갱신되지 않으므로, 주기적으로 upstream을 가져와 맞춥니다.

#### 내 포크에서 원본으로 PR 보내기

작업 브랜치를 만들고 커밋한 뒤 **내 포크**에 푸시합니다.

1. 도구 모음의 **브랜치**를 누릅니다. **새 브랜치** 칸에 `feature/readme`를 적고, **새 브랜치 체크아웃**이 체크된 것을 확인한 뒤 **브랜치생성**을 누릅니다.

![브랜치 창의 새 브랜치 탭](./img/04-sourcetree-new-branch.png)

1. **새 브랜치** 칸의 `feature/readme`
2. **새 브랜치 체크아웃** 체크
3. **브랜치생성** 단추

2. 사이드바 **브랜치** 아래에 생긴 `feature` 폴더를 펼치고, 그 안의 `readme`가 굵게 표시되는지 봅니다. 이름에 `/`가 들어간 브랜치는 `/` 앞부분이 폴더처럼 묶여 보입니다. 굵은 브랜치가 지금 작업 중인 브랜치입니다.
3. 탐색기에서 `README.md`를 열어 맨 끝에 한 줄을 더하고 저장합니다.
4. **파일 상태**에서 `README.md` 오른쪽의 **+**를 눌러 스테이지에 올립니다. 메시지 칸에 `README 설명 추가`를 적고 **커밋**을 누릅니다.
5. 도구 모음의 **Push**를 누릅니다. **다음 저장소에 푸시**가 `origin`인지 확인하고, **푸시할 브랜치**에서 `feature/readme`를 체크한 뒤 **Push**를 누릅니다.

![Push 창에서 feature/readme를 origin에 올리기](./img/04-sourcetree-push-feature.png)

1. **다음 저장소에 푸시**: `origin`
2. **푸시할 브랜치**의 `feature/readme` 줄 **푸시?** 체크
3. **Push** 단추

예상 결과:

```text
History 그래프 맨 위 커밋에 feature/readme와 origin/feature/readme 레이블이 함께 붙어 있다.
main과 upstream/main 레이블은 그보다 한 칸 아래 커밋에 그대로 있다.
```

원본에는 쓰기 권한이 없으므로 푸시는 `upstream`이 아니라 `origin`으로 합니다. 이제 GitHub에서 PR을 엽니다.

1. 브라우저에서 내 포크 페이지 `https://github.com/YOU/REPO`를 엽니다.
2. 위쪽에 나온 **Compare & pull request**를 누릅니다. 보이지 않으면 **Pull requests** 탭에서 **New pull request**를 누릅니다.
3. **base repository**가 `ORIGINAL/REPO`, **base**가 `main`인지 확인합니다.
4. **head repository**가 `YOU/REPO`, **compare**가 `feature/readme`인지 확인합니다.
5. 제목과 본문에 변경 요약을 적고 **Create pull request**를 누릅니다.

![포크에서 원본으로 여는 PR 화면](./img/04-github-fork-pr.png)

1. **base repository**: 원본 `ORIGINAL/REPO`, 그림에서는 `teacher/game-team`
2. **base**: `main`
3. **head repository**: 내 포크 `YOU/REPO`, 그림에서는 `student/game-team`
4. **compare**: `feature/readme`
5. **Create pull request** 단추

PR은 원본 저장소의 **Pull requests** 탭에 열립니다. 원본 메인테이너가 리뷰하고 **Merge pull request**를 누르면 내 커밋이 원본 `main`에 들어갑니다.

#### 포크의 main을 원본과 맞추기

원본 `main`에 새 커밋이 생기면, 아래 순서로 포크의 `main`을 upstream과 맞춰 보세요. PR이 원본에 병합된 뒤라면 그 병합 커밋이 새 커밋입니다.

1. 사이드바 **브랜치** 아래의 `main`을 더블클릭해 체크아웃합니다. `main`이 굵게 바뀝니다.
2. 도구 모음의 **Pull**을 누릅니다.
3. **Pull** 창의 **원격 저장소에서 가져오기**를 `upstream`으로 바꿉니다. **가져오기 위한 원격 브랜치**가 비어 있으면 **새로고침**을 누른 뒤 `main`을 고르고 **Pull**을 누릅니다. 원본의 새 커밋을 가져와 내 `main`에 병합합니다.

![Pull 창에서 upstream의 main 가져오기](./img/04-sourcetree-pull-upstream.png)

1. **원격 저장소에서 가져오기**: `upstream`
2. **가져오기 위한 원격 브랜치**: `main`
3. **Pull** 단추

4. 도구 모음의 **Push**를 누르고 **다음 저장소에 푸시**가 `origin`, **푸시할 브랜치**에서 `main`이 체크된 것을 확인한 뒤 **Push**를 누릅니다.

예상 결과:

```text
History 그래프에서 main, origin/main, upstream/main 레이블이 모두 같은 맨 위 커밋에 붙어 있다.
원본에 새 커밋이 없었다면 Pull 뒤에도 그래프가 바뀌지 않는다.
```

한 커밋에 레이블이 셋 이상 붙으면 SourceTree는 둘만 보여 주고 나머지는 레이블 오른쪽의 작은 상자로 접습니다. 그 상자에 마우스를 올리면 붙은 레이블이 모두 보입니다.

![upstream과 맞춘 main](./img/04-sourcetree-synced-main.png)

1. 접힌 상자에 마우스를 올려 본 레이블 목록: `main`, `upstream/main`, `origin/main`이 같은 커밋에 붙음
2. 사이드바에서 굵게 표시된 `main`

**절차 해석.** **Pull**은 패치와 병합을 한 번에 합니다. 가져올 원격을 `upstream`으로 바꾸면 원본 `main`을 내 `main`에 합치고, **Push**로 그 결과를 **내 포크**에 올립니다. 포크의 `main`에는 직접 커밋하지 않으므로 이 병합은 레이블만 앞으로 옮기는 fast-forward로 끝나 병합 커밋 메시지를 적을 일이 없습니다. 원본에 기여하는 길은 GitHub에서 PR을 여는 것 하나입니다.

---

<a id="ch4-3"></a>

### 4-3 리베이스: 묵은 커밋을 새 커밋으로 이력 조작하기

**리베이스**는 현재 브랜치의 커밋들을 **다른 베이스 위에 다시 쌓는** 동작입니다. 다시 쌓인 커밋은 내용이 같아도 새 커밋이라 해시가 바뀝니다. 그래프는 갈래 없이 일직선에 가깝게 정리됩니다.

| 병합 | 리베이스 |
|-------|--------|
| 갈래가 있으면 병합 커밋이 남는다 | 커밋을 새로 만들어 일직선 이력이 된다 |
| 이미 올린 커밋은 그대로 둔다 | 이미 올린 커밋을 바꾸므로 강제 푸시가 필요하다 |
| 공유 브랜치에도 안전하다 | 나 혼자 쓰는 브랜치에서만 한다 |

#### 리베이스할 상황 만들기

리베이스가 실제로 일어나려면 원본 `main`에 내 브랜치에 없는 새 커밋이 있어야 합니다.

1. 4-2에서 맞춘 `main`이 체크아웃된 상태에서 도구 모음의 **브랜치**를 누르고 `feature/note` 브랜치를 만듭니다.
2. 탐색기에서 `note.txt`를 만들어 한 줄을 적고 저장합니다. **파일 상태**에서 스테이지에 올리고 `note 추가`로 커밋합니다.
3. **Push**로 `feature/note`를 `origin`에 올립니다.
4. 짝이나 강사에게 원본 `main`에 커밋을 하나 더해 달라고 부탁합니다. 짝의 PR이 원본에 병합되어도 됩니다.
5. 도구 모음의 **패치**를 누르고 **모든 원격 저장소에서 가져오기**를 체크한 뒤 **확인**을 누릅니다.

예상 결과:

```text
History 그래프가 두 갈래로 나뉜다.
한 갈래 끝에는 feature/note와 origin/feature/note, 다른 갈래 끝에는 upstream/main이 붙어 있다.
```

![리베이스 전 두 갈래로 나뉜 그래프](./img/04-sourcetree-before-rebase.png)

1. `feature/note`와 `origin/feature/note`가 붙은 내 갈래
2. `upstream/main`이 붙은 원본 갈래
3. 두 갈래가 갈라진 `main` 커밋

#### upstream 최신 위로 리베이스하기

SourceTree 한국어 화면에서는 리베이스를 **재배치**라고 부릅니다.

1. 사이드바 **브랜치** 아래 `feature` 폴더의 `note`가 굵게 표시되어 체크아웃된 상태인지 확인합니다.
2. History 그래프에서 `upstream/main` 레이블이 붙은 커밋을 오른쪽 클릭하고 **재배치...** 항목을 누릅니다.
3. **재배치 확인** 창이 뜨면 **확인**을 누릅니다.

![그래프의 오른쪽 클릭 메뉴에서 재배치 고르기](./img/04-sourcetree-rebase-menu.png)

1. `upstream/main` 레이블이 붙은 커밋
2. 오른쪽 클릭 메뉴의 **재배치...**

예상 결과:

```text
feature/note 커밋이 upstream/main 바로 위로 옮겨져 그래프가 한 줄로 이어진다.
origin/feature/note 레이블은 옛 note 추가 커밋에 남아 따로 떨어진 갈래로 보인다.
```

![리베이스 뒤 그래프](./img/04-sourcetree-after-rebase.png)

1. `upstream/main` 바로 위로 옮겨진 `feature/note`
2. 옛 `note 추가` 커밋에 남은 `origin/feature/note`

같은 `note 추가` 커밋이 두 개로 보이는 것이 리베이스가 커밋을 **새로 만든다**는 증거입니다. 두 커밋을 각각 눌러 아래 정보 칸의 커밋 해시를 비교하면 서로 다릅니다.

**충돌이 나면** SourceTree가 충돌 안내 창을 띄웁니다. Chapter 3의 3-4처럼 파일의 충돌 표시를 정리해 저장하고 **파일 상태**에서 그 파일을 스테이지에 올린 뒤, 메뉴 **액션**의 **재배치 계속**을 누릅니다. 리베이스를 그만두고 원래대로 돌아가려면 같은 메뉴의 **재배치 중단**을 누릅니다.

#### 리베이스한 브랜치 푸시하기

`origin/feature/note`가 가리키는 옛 커밋은 이제 내 브랜치에 없습니다. 그대로 **Push**하면 원격이 거절합니다. 원격 브랜치를 내 브랜치로 덮어쓰는 **강제 푸시**가 필요합니다.

1. 메뉴 **도구**의 **옵션**을 열고 **Git** 탭 아래쪽의 **강제 푸시 가능**을 체크한 뒤 **확인**을 누릅니다. 그 아래 **안전한 강제 푸시 사용 (--force-with-lease)** 항목은 처음부터 체크되어 있으니 그대로 둡니다. 이 설정이 켜져 있으면 내가 마지막으로 가져온 뒤 원격에 다른 사람의 커밋이 올라와 있을 때 덮어쓰지 않고 멈춥니다.
2. 도구 모음의 **Push**를 누르고 **푸시할 브랜치**에서 `feature/note`를 체크합니다.
3. 창 아래쪽의 **강제 푸시**를 체크하고 **Push**를 누릅니다. **강제 푸시** 경고 창이 뜨면 **예**를 누릅니다.

![Push 창에서 강제 푸시하기](./img/04-sourcetree-force-push.png)

1. **푸시할 브랜치**의 `feature/note` 줄 **푸시?** 체크
2. **강제 푸시** 체크
3. **Push** 단추

예상 결과:

```text
떨어져 있던 옛 갈래가 사라지고, feature/note와 origin/feature/note가 같은 맨 위 커밋에 붙는다.
```

**강제 푸시는 내 포크의 나 혼자 쓰는 브랜치에만 합니다.** 팀원이 같은 브랜치를 받아 쓰고 있으면, 팀원 PC에는 옛 커밋이 남아 있어 다음 Pull 때 이력이 어긋납니다. `main`처럼 여러 사람이 함께 쓰는 브랜치에서는 리베이스 대신 병합을 씁니다. 같은 동작을 명령으로 하는 법은 [Chapter 7](./07-cli-overview.md)부터 Git Bash로 배우고, 브랜치와 함께 다루는 법은 [Chapter 8](./08-cli-branch.md)에서 이어집니다.

## 연습문제

### 1. origin과 upstream

포크해서 클론한 저장소를 기준으로 `origin`과 `upstream`이 각각 무엇을 가리키는지 한 문장씩 쓰세요.

<details><summary>정답</summary>

`origin`은 내 계정 아래 만든 포크이고, 내 커밋을 푸시하는 곳입니다. `upstream`은 포크해 온 원본 저장소이고, 원본의 새 커밋을 받아 오는 곳입니다.

</details>

### 2. upstream 추가하고 확인하기

포크를 클론한 저장소에 SourceTree로 `upstream`을 추가하고 **패치**하세요. 제대로 되었는지 SourceTree 화면의 어디에서 확인하는지 두 군데를 쓰세요. `origin`의 주소는 바꾸지 않습니다.

<details><summary>정답</summary>

1. **설정**의 **원격** 탭에서 **추가**를 누르고 **원격 이름** `upstream`, **URL / 경로**에 원본 주소를 넣습니다.
2. **패치** 창에서 **모든 원격 저장소에서 가져오기**를 체크하고 **확인**을 누릅니다.

확인할 곳은 두 군데입니다.

- **저장소 설정** 창의 **원격 저장소 경로** 목록에 `origin`은 내 포크 주소, `upstream`은 원본 주소로 두 줄이 보입니다.
- 사이드바 **원격** 아래에 `upstream`이 생기고 그 안에 `main`이 보이며, History 그래프에 `upstream/main` 레이블이 붙은 커밋이 있습니다.

</details>

### 3. 포크의 main 맞추기 순서

원본 `main`에 새 커밋이 생겼습니다. 포크의 `main`을 원본과 맞추는 SourceTree 조작을 순서대로 늘어놓으세요.

- (가) **Push**에서 `origin`, `main`을 골라 푸시한다.
- (나) 사이드바에서 `main`을 더블클릭해 체크아웃한다.
- (다) **Pull**에서 원격을 `upstream`, 브랜치를 `main`으로 골라 **Pull**을 누른다.

<details><summary>정답</summary>

(나) → (다) → (가). 먼저 `main`으로 옮겨 와야 Pull한 내용이 `main`에 합쳐지고, 합친 결과를 내 포크인 `origin`에 올립니다.

</details>

### 4. 리베이스 뒤 그래프

`feature/note`를 `upstream/main` 위로 리베이스한 직후, 푸시하기 전 History 그래프에 `note 추가` 커밋이 두 개 보입니다. 왜 두 개인지, 그리고 강제 푸시를 한 뒤 어떻게 바뀌는지 쓰세요.

<details><summary>정답</summary>

리베이스는 커밋을 옮기는 것이 아니라 새 베이스 위에 같은 내용의 커밋을 **새로 만듭니다.** 새 커밋에는 `feature/note`가, 원격에 올라가 있던 옛 커밋에는 `origin/feature/note`가 붙어 있어 두 개로 보이고, 해시도 서로 다릅니다. 강제 푸시하면 원격 브랜치가 새 커밋을 가리키게 되어 옛 갈래가 사라지고 두 레이블이 같은 커밋에 붙습니다.

</details>

### 5. 강제 푸시가 위험한 경우

팀원이 이미 같은 브랜치를 받아 쓰고 있는데 그 브랜치를 리베이스하고 강제 푸시하면 왜 문제가 되는지 설명하세요.

<details><summary>정답</summary>

리베이스는 이미 공유된 커밋을 해시가 다른 새 커밋으로 바꿉니다. 강제 푸시로 원격이 새 커밋을 가리키면, 팀원 PC에는 옛 커밋이 그대로 남아 다음 Pull 때 같은 내용의 커밋이 두 벌로 섞이거나 충돌이 납니다. 그래서 리베이스와 강제 푸시는 나 혼자 쓰는 브랜치에서만 합니다.

</details>

---

[<< 이전 문서](./03-collaboration-sourcetree.md) / [다음 문서 >>](./05-advanced-workflows.md)

[상위 문서로 돌아가기](./README.md)

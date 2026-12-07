# Chapter 24 파일 입출력

## 학습 목표

- 프로그램이 끝나면 변수의 값이 사라지는 이유와, 파일에 저장하면 값이 남는 이유를 설명할 수 있다.
- 스트림과 `FILE *`의 뜻을 설명하고, `fopen` → 읽기·쓰기 → `fclose` 흐름으로 파일을 다룰 수 있다.
- Visual Studio에서 실행한 프로그램이 만든 파일이 어느 폴더에 생기는지 찾을 수 있다.
- 개방 모드 `"r"`, `"w"`, `"a"`와 `b`가 붙은 모드의 차이를 설명하고 알맞은 모드를 고를 수 있다.
- `fopen`의 실패를 `NULL`로 확인하고 `perror`로 원인을 출력할 수 있다.
- `fputc`/`fgetc`, `fputs`/`fgets`, `fprintf`/`fscanf`로 텍스트 파일을 쓰고 읽을 수 있다.
- 텍스트 모드와 바이너리 모드에서 줄바꿈이 어떻게 저장되는지 바이트 값으로 확인할 수 있다.
- `fwrite`/`fread`로 배열과 구조체를 파일에 저장하고 다시 불러올 수 있다.
- `ftell`, `fseek`, `rewind`로 파일 위치 지시자를 옮겨 원하는 레코드를 읽고 고칠 수 있다.
- 읽기 함수의 반환값과 `feof`, `ferror`로 파일 끝과 오류를 구분할 수 있다.
- Visual Studio의 오류 C4996과 `fopen_s`의 관계를 설명할 수 있다.

## 본문

### 24-1 파일이 필요한 이유

게임을 끄고 다시 켜도 레벨과 아이템이 그대로 남아 있는 것은 그 값을 어딘가에 **저장**해 두었기 때문입니다. 지금까지 만든 프로그램은 값을 모두 변수에 담았습니다. 변수는 메모리에 있고, 메모리의 값은 프로그램이 끝나면 사라집니다.

실행할 때마다 실행 횟수를 하나씩 늘리려는 프로그램입니다.

```c
#include <stdio.h>

int main(void)
{
    int play_count = 0;

    play_count++;
    printf("실행 횟수: %d\n", play_count);
    return 0;
}
```

**실행 결과** (첫 번째 실행)

```text
실행 횟수: 1
```

**실행 결과** (두 번째 실행)

```text
실행 횟수: 1
```

몇 번을 실행해도 `1`이 나옵니다. 프로그램이 시작될 때마다 `play_count`가 새로 만들어져 0으로 초기화되고, 프로그램이 끝나면 그 메모리는 운영체제에 돌려주어 값이 사라지기 때문입니다.

값을 다음 실행까지 남기려면 메모리가 아니라 저장 장치(SSD, 하드디스크)에 써야 합니다. 저장 장치에 이름을 붙여 저장한 데이터 묶음을 **파일**이라고 합니다. `main.c`도, Visual Studio가 만든 실행 파일도 모두 파일입니다.

| | 메모리(변수) | 파일(저장 장치) |
|---|---|---|
| 값이 남는 기간 | 프로그램이 끝나면 사라짐 | 지울 때까지 남음 |
| 찾는 방법 | 변수 이름, 주소 | 파일 이름(경로) |
| 속도 | 매우 빠름 | 메모리보다 느림 |
| 쓰임 | 계산 중인 값 | 세이브 데이터, 설정, 기록, 로그 |

프로그램이 파일에 데이터를 쓰는 것을 **파일 출력**, 파일에서 데이터를 읽어 오는 것을 **파일 입력**이라고 하고, 둘을 합쳐 **파일 입출력**이라고 합니다. 실행 횟수를 파일에 저장해 두면 실행할 때마다 1, 2, 3으로 늘어나게 만들 수 있습니다(24-13).

### 24-2 스트림과 `FILE` 포인터

`printf`는 화면에 글자를 내보내고 `scanf`는 키보드에서 글자를 받아 옵니다. 이렇게 데이터가 한 방향으로 줄지어 흘러가는 통로를 **스트림**이라고 합니다. 물이 흐르는 개울(stream)처럼 바이트가 차례로 흘러간다는 뜻입니다.

프로그램이 시작되면 스트림 세 개가 자동으로 열려 있습니다.

| 이름 | 뜻 | 연결된 곳 | 쓰는 함수의 예 |
|---|---|---|---|
| `stdin` | 표준 입력 | 키보드 | `scanf`, `getchar`, `fgets(..., stdin)` |
| `stdout` | 표준 출력 | 콘솔 화면 | `printf`, `putchar`, `puts` |
| `stderr` | 표준 오류 | 콘솔 화면 | 오류 메시지 출력 |

파일도 똑같이 스트림으로 다룹니다. 파일을 **열면** 프로그램과 파일 사이에 스트림이 하나 새로 생기고, 그 스트림으로 바이트를 보내거나 받아 옵니다.

```text
            stdin                          stdout, stderr
 키보드  ─────────▶  ┌──────────┐  ─────────▶  콘솔 화면
                     │ 프로그램 │
 파일    ◀────────▶  └──────────┘
        파일 스트림(fopen으로 엶)
```

열린 스트림 하나하나는 `stdio.h`에 정의된 구조체 자료형 **`FILE`**로 관리됩니다. `FILE` 구조체 안에는 어느 파일과 연결되었는지, 지금 몇 번째 바이트를 읽거나 쓸 차례인지, 임시로 모아 둔 데이터가 무엇인지 같은 정보가 들어 있습니다. 프로그램은 이 구조체를 직접 만들거나 멤버를 꺼내 쓰지 않고, 그 주소인 **`FILE *`**(파일 포인터)만 받아서 함수에 넘깁니다. `stdin`, `stdout`, `stderr`도 모두 `FILE *` 값입니다.

```text
FILE *fp ───────▶ ┌─────────────── FILE 구조체 ───────────────┐
(파일 포인터)      │ 연결된 파일: score.txt                     │
                  │ 파일 위치 지시자: 지금 읽고 쓸 바이트 번호   │
                  │ 버퍼: 디스크로 보내기 전에 모아 두는 메모리   │
                  │ 끝 표시, 오류 표시                         │
                  └───────────────────────────────────────────┘
```

**버퍼**는 데이터를 잠시 모아 두는 메모리입니다. 저장 장치는 메모리보다 훨씬 느려서, 글자 하나를 쓸 때마다 디스크에 쓰면 프로그램이 매우 느려집니다. 그래서 파일에 쓴 데이터는 먼저 버퍼에 모였다가, 버퍼가 차거나 파일을 닫을 때 한꺼번에 디스크로 갑니다. Chapter 06의 입력 버퍼와 같은 원리입니다.

스트림을 받는 출력 함수 `fprintf`로 `stdout`이 정말 `FILE *`인지 확인합니다. `fprintf`는 `printf`와 쓰는 법이 같고, 맨 앞에 어느 스트림에 쓸지 `FILE *`를 하나 더 받습니다. 이름의 `f`는 file입니다.

```c
#include <stdio.h>

int main(void)
{
    int score = 95;

    printf("점수: %d\n", score);
    fprintf(stdout, "점수: %d\n", score);
    fprintf(stderr, "오류 메시지도 화면에 나옵니다\n");
    return 0;
}
```

**실행 결과**

```text
점수: 95
점수: 95
오류 메시지도 화면에 나옵니다
```

- `printf("...")`는 `fprintf(stdout, "...")`와 똑같이 동작합니다. `printf`는 "`stdout`에 쓰는 `fprintf`"입니다.
- `stderr`도 콘솔 화면에 연결되어 있어서 같은 화면에 나옵니다. 오류 메시지를 `stdout`과 다른 통로로 보내 두면, 나중에 정상 출력만 파일로 모으는 것처럼 둘을 따로 다룰 수 있습니다.
- 첫 인자를 `stdout` 대신 파일의 `FILE *`로 바꾸면 같은 글자가 화면이 아니라 파일로 갑니다.

파일을 다루는 순서는 언제나 세 단계입니다.

```text
① 열기    fopen     파일과 연결된 스트림을 만들고 FILE *를 받음
② 읽기·쓰기          FILE *를 넘겨서 읽기 함수, 쓰기 함수 호출
③ 닫기    fclose    버퍼에 남은 데이터를 디스크에 쓰고 스트림을 정리
```

②에서 쓰는 함수는 한 번에 다루는 단위에 따라 네 쌍이 있습니다.

| 단위 | 쓰기 | 읽기 | 절 |
|---|---|---|---|
| 문자 하나 | `fputc` | `fgetc` | 24-7 |
| 문자열 한 줄 | `fputs` | `fgets` | 24-9, 24-10 |
| 형식 지정(`%d`, `%s` 등) | `fprintf` | `fscanf` | 24-11, 24-12 |
| 바이트 덩어리(배열, 구조체) | `fwrite` | `fread` | 24-14, 24-15 |

### 24-3 파일 열기와 닫기: `fopen`, `fclose`

**`fopen`**은 파일을 여는 함수입니다.

```c
FILE *fopen(const char *filename, const char *mode);
```

| 부분 | 뜻 | 예 |
|---|---|---|
| `filename` | 열 파일의 이름(경로) | `"hello.txt"` |
| `mode` | 무엇을 하려고 여는지 정하는 **개방 모드** | `"w"`(쓰기), `"r"`(읽기) |
| 반환값 | 성공하면 열린 스트림의 `FILE *`, 실패하면 `NULL` | |

**`fclose`**는 다 쓴 파일을 닫는 함수입니다. `fclose(fp);`처럼 `fopen`이 돌려준 `FILE *`를 넘깁니다. 버퍼에 남아 있던 데이터를 디스크에 쓰고, 스트림을 정리합니다. 성공하면 0을 돌려줍니다.

파일 `hello.txt`를 만들어 두 줄을 쓰는 프로그램입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;

    fp = fopen("hello.txt", "w");
    if (fp == NULL)
    {
        printf("파일을 열 수 없습니다\n");
        return 1;
    }

    fprintf(fp, "Hello, File!\n");
    fprintf(fp, "Score: %d\n", 95);
    fclose(fp);

    printf("hello.txt에 저장했습니다\n");
    return 0;
}
```

**실행 결과**

```text
hello.txt에 저장했습니다
```

**만들어진 `hello.txt`의 내용** (메모장으로 연 모습)

```text
Hello, File!
Score: 95
```

- `fopen("hello.txt", "w")`는 `hello.txt`를 쓰기용(`"w"`, write)으로 엽니다. 파일이 없으면 새로 만듭니다.
- `fp == NULL`이면 열기에 실패한 것입니다. 실패한 채로 `fp`를 쓰면 프로그램이 비정상 종료되므로, 메시지를 출력하고 `return 1;`로 끝냅니다. `main`에서 0이 아닌 값을 돌려주는 것은 "정상 종료가 아니다"라는 표시입니다.
- `fprintf(fp, ...)`는 `printf`와 같은 서식으로 화면 대신 파일에 씁니다. 콘솔에는 아무것도 나오지 않습니다.
- `fclose(fp);`로 닫아야 버퍼에 모인 두 줄이 디스크에 확실히 기록됩니다.
- 파일에 쓰는 글자는 영어와 숫자로 씁니다. 한글은 저장 방식(인코딩)에 따라 메모장에서 깨져 보일 수 있습니다.

`fclose`를 빠뜨리면 생기는 문제는 다음과 같습니다.

| 문제 | 이유 |
|---|---|
| 데이터가 일부 저장되지 않을 수 있음 | 버퍼에만 있고 디스크에 아직 안 간 데이터가, 프로그램이 비정상 종료되면 사라짐 |
| 같은 파일을 다시 열 때 내용이 어긋남 | 앞에서 쓴 내용이 아직 버퍼에 남아 있을 수 있음 |
| 오래 실행되는 프로그램에서 파일이 더 열리지 않음 | 동시에 열어 둘 수 있는 스트림 수에 한계가 있음 |

`fopen`이 돌려준 `FILE *` 하나마다 `fclose`를 한 번씩 부르는 습관을 들입니다.

**Visual Studio 오류 C4996.** 첫 줄 `#define _CRT_SECURE_NO_WARNINGS`를 지우고 빌드하면 오류 목록에 다음 오류가 나오고 빌드가 실패합니다.

```text
오류 C4996 'fopen': This function or variable may be unsafe. Consider using fopen_s instead. To disable deprecation, use _CRT_SECURE_NO_WARNINGS. See online help for details.
```

Chapter 06에서 `scanf`에 나온 C4996과 같은 오류입니다. Visual Studio가 Microsoft의 함수 `fopen_s`를 쓰라고 권하는 것이고, `fopen`은 C 표준 함수라서 코드가 틀린 것은 아닙니다. 해결 방법도 같습니다. 프로젝트 속성의 전처리기 정의에 `_CRT_SECURE_NO_WARNINGS`를 넣거나, 파일 맨 첫 줄(`#include`보다 위)에 `#define _CRT_SECURE_NO_WARNINGS`를 씁니다. 파일을 읽는 `fscanf`도 같은 오류를 내므로, 파일을 다루는 예제는 모두 맨 첫 줄에 이 줄을 둡니다. `fopen_s`는 24-19에서 다룹니다.

### 24-4 파일이 만들어지는 위치

24-3의 프로그램은 `"hello.txt"`처럼 폴더 없이 이름만 주었습니다. 이렇게 이름만 쓰면 프로그램의 **작업 디렉터리**에 파일이 생깁니다. 작업 디렉터리는 프로그램이 "지금 있는 폴더"로 여기는 폴더입니다. 디렉터리는 폴더의 다른 이름입니다.

Visual Studio에서 Ctrl+F5(디버그하지 않고 시작)나 F5로 실행하면 작업 디렉터리는 **프로젝트 폴더**, 즉 `main.c`가 있는 폴더입니다. 실행 파일 `.exe`가 있는 폴더가 아닙니다. Chapter 02처럼 바탕 화면의 `MyProgramming` 폴더에 `Project1`을 만들었다면 폴더 구조는 다음과 같습니다.

```text
바탕 화면\MyProgramming\
└─ Project1\                  솔루션 폴더 (Project1.sln)
   ├─ Project1\               프로젝트 폴더 = Visual Studio에서 실행할 때의 작업 디렉터리
   │  ├─ main.c
   │  ├─ Project1.vcxproj
   │  └─ hello.txt            ← fopen("hello.txt", "w")가 만든 파일
   └─ x64\
      └─ Debug\
         └─ Project1.exe      빌드된 실행 파일
```

새 프로젝트를 만들 때 「솔루션 및 프로젝트를 같은 디렉터리에 배치」를 체크했다면 솔루션 폴더와 프로젝트 폴더가 하나로 합쳐집니다. 이때도 `hello.txt`는 `main.c` 옆에 생깁니다.

**만든 파일을 확인하는 방법**

1. 솔루션 탐색기에서 프로젝트 이름(`Project1`)을 마우스 오른쪽 버튼으로 누릅니다.
2. 메뉴에서 **파일 탐색기에서 폴더 열기**를 누릅니다. 파일 탐색기가 프로젝트 폴더를 연 채로 나타납니다.
3. 목록에서 `hello.txt`를 찾아 더블 클릭합니다. 메모장이 열리고 파일 내용이 보입니다.
4. Visual Studio 안에서 열고 싶다면 메뉴 **파일 → 열기 → 파일**(Ctrl+O)을 누르고 프로젝트 폴더의 `hello.txt`를 고릅니다. 코드 창 옆에 새 탭으로 열립니다.

파일 탐색기에서 `.txt`가 보이지 않고 `hello`로만 보인다면 확장자 표시가 꺼져 있는 것입니다. 파일 탐색기 위쪽 **보기**를 누르고 **표시 → 파일 확장명**에 체크하면 `hello.txt`로 보입니다.

**`.exe`를 직접 실행할 때.** 파일 탐색기에서 `x64\Debug\Project1.exe`를 더블 클릭해 실행하면 작업 디렉터리가 `.exe`가 있는 `x64\Debug` 폴더가 됩니다. 그래서 `hello.txt`도 `x64\Debug` 폴더에 생깁니다. 같은 코드라도 어떻게 실행했는지에 따라 파일이 생기는 곳이 달라집니다.

| 실행 방법 | 작업 디렉터리 | `"hello.txt"`가 생기는 곳 |
|---|---|---|
| Visual Studio에서 Ctrl+F5 또는 F5 | 프로젝트 폴더 | `main.c` 옆 |
| 파일 탐색기에서 `.exe` 더블 클릭 | `.exe`가 있는 폴더 | `Project1.exe` 옆 |

Visual Studio에서 실행할 때의 작업 디렉터리는 프로젝트 설정에 들어 있습니다. 메뉴 **프로젝트 → 속성**을 누르고, 왼쪽 목록에서 **구성 속성 → 디버깅**을 고르면 오른쪽 **작업 디렉터리** 줄에 `$(ProjectDir)`이 보입니다. `$(ProjectDir)`은 "프로젝트 폴더"를 뜻하는 Visual Studio의 이름입니다. 이 값은 바꾸지 않고 그대로 둡니다.

**상대 경로와 절대 경로.** `"hello.txt"`처럼 작업 디렉터리를 기준으로 찾는 이름을 **상대 경로**, `C:\MyData\hello.txt`처럼 드라이브부터 전부 적은 이름을 **절대 경로**라고 합니다.

| 경로 | C 문자열로 쓰는 법 | 가리키는 곳 |
|---|---|---|
| 상대 경로 | `"hello.txt"` | 작업 디렉터리 안의 `hello.txt` |
| 상대 경로(하위 폴더) | `"save\\slot1.txt"` | 작업 디렉터리 안 `save` 폴더의 `slot1.txt` |
| 절대 경로 | `"C:\\MyData\\hello.txt"` | C 드라이브 `MyData` 폴더의 `hello.txt` |

Windows의 경로 구분 기호는 `\`인데, C 문자열 안에서 `\`는 이스케이프 문자의 시작입니다. 그래서 Chapter 02에서 배운 대로 `\\`로 두 번 씁니다. Windows는 `/`도 경로 구분 기호로 받아 주므로 `"save/slot1.txt"`라고 써도 됩니다. `fopen`은 폴더를 만들어 주지 않습니다. 경로 안의 폴더가 없으면 `"w"` 모드로 열어도 실패합니다(24-6).

### 24-5 개방 모드

`fopen`의 두 번째 인자인 개방 모드는 "파일로 무엇을 할지"를 정하는 문자열입니다. 모드에 따라 파일이 없을 때와 있을 때 일어나는 일이 다릅니다.

| 모드 | 뜻 | 파일이 없으면 | 파일이 있으면 | 쓰는 위치 |
|---|---|---|---|---|
| `"r"` | 읽기(read) | 실패(`NULL`) | 처음부터 읽음 | 쓰기 불가 |
| `"w"` | 쓰기(write) | 새로 만듦 | **내용을 모두 지우고** 처음부터 씀 | 처음부터 |
| `"a"` | 덧붙이기(append) | 새로 만듦 | 내용을 그대로 둠 | 항상 끝 |
| `"r+"` | 읽기와 쓰기 | 실패(`NULL`) | 내용을 그대로 둠 | 위치 지시자가 가리키는 곳 |
| `"w+"` | 쓰기와 읽기 | 새로 만듦 | 내용을 모두 지움 | 위치 지시자가 가리키는 곳 |
| `"a+"` | 덧붙이기와 읽기 | 새로 만듦 | 내용을 그대로 둠 | 항상 끝 |

모드 끝에 `b`를 붙이면 **바이너리 모드**가 됩니다: `"rb"`, `"wb"`, `"ab"`, `"r+b"`, `"w+b"`, `"a+b"`. `b`가 없는 모드는 **텍스트 모드**입니다. 두 모드의 차이는 24-8에서 바이트 값으로 확인합니다. 입문 단계에서 주로 쓰는 모드는 `"r"`, `"w"`, `"a"`, `"rb"`, `"wb"`, 그리고 레코드를 고칠 때 쓰는 `"r+b"`(24-17)입니다.

**`"w"`: 기존 내용을 지우고 쓰기**

같은 파일을 `"w"`로 두 번 열어 한 줄씩 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;

    fp = fopen("mode_w.txt", "w");
    if (fp == NULL)
    {
        return 1;
    }
    fprintf(fp, "first\n");
    fclose(fp);

    fp = fopen("mode_w.txt", "w");
    if (fp == NULL)
    {
        return 1;
    }
    fprintf(fp, "second\n");
    fclose(fp);

    printf("완료\n");
    return 0;
}
```

**실행 결과**

```text
완료
```

**`mode_w.txt`의 내용**

```text
second
```

두 번째 `fopen(..., "w")`가 파일을 여는 순간 첫 번째에 쓴 `first`가 지워집니다. `"w"`는 파일을 빈 상태로 만든 뒤 처음부터 씁니다. 세이브 파일을 새 내용으로 통째로 바꿀 때는 이 성질이 필요하지만, 남겨야 할 기록이 있는 파일을 `"w"`로 열면 그 기록이 모두 사라집니다.

**`"a"`: 끝에 덧붙이기**

같은 프로그램에서 모드만 `"a"`로 바꿉니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;

    fp = fopen("mode_a.txt", "a");
    if (fp == NULL)
    {
        return 1;
    }
    fprintf(fp, "first\n");
    fclose(fp);

    fp = fopen("mode_a.txt", "a");
    if (fp == NULL)
    {
        return 1;
    }
    fprintf(fp, "second\n");
    fclose(fp);

    printf("완료\n");
    return 0;
}
```

**실행 결과**

```text
완료
```

**`mode_a.txt`의 내용** (한 번 실행한 뒤)

```text
first
second
```

**`mode_a.txt`의 내용** (한 번 더 실행한 뒤)

```text
first
second
first
second
```

- 처음 실행할 때 `mode_a.txt`가 없으므로 첫 `fopen`이 새로 만듭니다.
- 두 번째 `fopen(..., "a")`는 내용을 지우지 않고, `second`를 `first` 뒤에 씁니다.
- 프로그램을 다시 실행해도 기존 두 줄이 남고 그 뒤에 두 줄이 더 붙습니다. 게임의 접속 기록이나 오류 로그처럼 계속 쌓아 가는 파일에 씁니다.

**`"r"`: 읽기, 파일이 없으면 실패**

`"r"`은 이미 있는 파일을 읽을 때 씁니다. 없는 파일을 `"r"`로 열면 `NULL`이 돌아옵니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;

    fp = fopen("hello.txt", "r");
    if (fp == NULL)
    {
        printf("hello.txt: 열기 실패\n");
    }
    else
    {
        printf("hello.txt: 열기 성공\n");
        fclose(fp);
    }

    fp = fopen("nothing.txt", "r");
    if (fp == NULL)
    {
        printf("nothing.txt: 열기 실패\n");
    }
    else
    {
        printf("nothing.txt: 열기 성공\n");
        fclose(fp);
    }
    return 0;
}
```

**실행 결과** (24-3의 프로그램으로 `hello.txt`를 만들어 둔 상태, `nothing.txt`는 없음)

```text
hello.txt: 열기 성공
nothing.txt: 열기 실패
```

- 프로젝트 폴더에 `hello.txt`가 있으므로 첫 번째 `fopen`은 성공합니다.
- `nothing.txt`는 없으므로 두 번째 `fopen`은 `NULL`을 돌려줍니다. `"r"`은 파일을 새로 만들지 않습니다.
- 열기에 성공했을 때만 `fclose`를 부릅니다. `NULL`은 닫을 스트림이 없다는 뜻이기 때문입니다.

### 24-6 열기 실패 확인과 `perror`

`fopen`은 여러 이유로 실패합니다.

| 실패하는 경우 | 예 |
|---|---|
| `"r"`, `"r+"`로 없는 파일을 엶 | `fopen("nothing.txt", "r")` |
| 경로 안의 폴더가 없음 | `fopen("no_folder\\save.txt", "w")` |
| 파일 이름에 쓸 수 없는 글자가 있음 | `fopen("a?b.txt", "w")` (Windows는 `?`, `*`, `:` 등을 파일 이름에 못 씀) |
| 쓰기가 금지된 곳에 씀 | 읽기 전용 파일, 권한이 없는 시스템 폴더 |

그래서 `fopen` 바로 다음에는 언제나 `NULL`인지 확인합니다. 확인하지 않고 `NULL`인 `fp`를 `fprintf`나 `fclose`에 넘기면, Visual Studio의 디버그 빌드에서는 「Debug Assertion Failed!」 창이 뜨고 프로그램이 비정상 종료됩니다.

실패했을 때 이유까지 알고 싶으면 **`perror`**를 씁니다. `perror("글자")`는 넘겨준 글자 뒤에 `: `와 마지막으로 일어난 오류의 원인을 붙여서 `stderr`에 출력합니다. 이름은 print error의 줄임말입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;

    fp = fopen("nothing.txt", "r");
    if (fp == NULL)
    {
        perror("nothing.txt");
    }
    else
    {
        fclose(fp);
    }

    fp = fopen("no_folder\\save.txt", "w");
    if (fp == NULL)
    {
        perror("no_folder\\save.txt");
    }
    else
    {
        fclose(fp);
    }
    return 0;
}
```

**실행 결과** (프로젝트 폴더에 `nothing.txt` 파일과 `no_folder` 폴더가 없는 상태)

```text
nothing.txt: No such file or directory
no_folder\save.txt: No such file or directory
```

- `No such file or directory`는 "그런 파일이나 폴더가 없다"는 뜻입니다.
- 두 번째는 `"w"` 모드인데도 실패했습니다. `"w"`는 파일은 새로 만들지만, 그 파일이 들어갈 폴더 `no_folder`까지 만들지는 않습니다.
- 문자열 `"no_folder\\save.txt"`의 `\\`는 화면에 `\` 하나로 출력됩니다.

파일을 여는 코드는 보통 다음 모양으로 씁니다. `fopen`이 실패하면 `perror`로 원인을 출력하고 `return 1;`로 끝냅니다.

```c
fp = fopen("data.txt", "r");
if (fp == NULL)
{
    perror("data.txt");
    return 1;
}
```

### 24-7 문자 단위 입출력: `fputc`, `fgetc`, `EOF`

**`fputc`**는 문자 하나를 스트림에 쓰는 함수입니다. `fputc(문자, fp);`처럼 씁니다. 콘솔의 `putchar`가 `stdout`에 문자 하나를 쓰는 것과 같은 일을 파일에 합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("abc.txt", "w");

    if (fp == NULL)
    {
        perror("abc.txt");
        return 1;
    }

    fputc('A', fp);
    fputc('B', fp);
    fputc('C', fp);
    fputc('\n', fp);
    fclose(fp);

    printf("abc.txt에 문자 4개를 썼습니다\n");
    return 0;
}
```

**실행 결과**

```text
abc.txt에 문자 4개를 썼습니다
```

**`abc.txt`의 내용**

```text
ABC
```

`fputc`를 네 번 불러 `'A'`, `'B'`, `'C'`, 줄바꿈 문자를 차례로 썼습니다. 파일의 쓰기 위치는 한 글자를 쓸 때마다 한 칸씩 뒤로 갑니다.

**`fgetc`**는 스트림에서 문자 하나를 읽어 그 문자의 코드를 `int`로 돌려주는 함수입니다. 더 읽을 문자가 없으면 **`EOF`**를 돌려줍니다. `EOF`는 End Of File(파일의 끝)의 줄임말로, `stdio.h`에 `-1`로 정해져 있는 이름입니다. `abc.txt`를 `fgetc`로 다섯 번 읽어 봅니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("abc.txt", "r");
    int ch;
    int i;

    if (fp == NULL)
    {
        perror("abc.txt");
        return 1;
    }

    for (i = 1; i <= 5; i++)
    {
        ch = fgetc(fp);
        printf("%d번째 fgetc: %d\n", i, ch);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
1번째 fgetc: 65
2번째 fgetc: 66
3번째 fgetc: 67
4번째 fgetc: 10
5번째 fgetc: -1
```

```text
abc.txt     'A'   'B'   'C'   '\n'  │ (끝)
코드         65    66    67    10   │
fgetc 순서    1     2     3     4   │  5 → EOF(-1)
```

- 1~4번째는 파일에 있는 문자 `'A'`, `'B'`, `'C'`, `'\n'`의 아스키 코드 65, 66, 67, 10입니다.
- 5번째는 읽을 문자가 없으므로 `EOF`, 즉 -1입니다.

**`fgetc`의 결과를 `int`에 담는 이유.** `fgetc`는 문자 0~255 중 하나 또는 `EOF`(-1)를 돌려줍니다. 서로 다른 값이 257가지라서 1바이트 `char`에는 다 담을 수 없습니다. `char`에 담으면 코드 255인 바이트와 `EOF`가 같은 값이 되어, 파일 중간에서 끝났다고 착각할 수 있습니다. 그래서 `fgetc`의 결과는 `int` 변수에 받습니다.

**`EOF`가 나올 때까지 읽기.** 파일 끝까지 한 글자씩 읽는 반복문은 "읽고, `EOF`가 아니면 처리하고, 다시 읽기" 순서입니다.

```c
ch = fgetc(fp);
while (ch != EOF)
{
    /* ch 처리 */
    ch = fgetc(fp);
}
```

같은 반복을 보통 한 줄로 줄여서 씁니다.

```c
while ((ch = fgetc(fp)) != EOF)
{
    /* ch 처리 */
}
```

대입식 `ch = fgetc(fp)`는 대입한 값 자체를 결과로 가집니다. 그래서 `(ch = fgetc(fp)) != EOF`는 "읽은 문자를 `ch`에 넣고, 그 값이 `EOF`가 아니면 계속"이라는 뜻입니다. 바깥 괄호를 빼고 `ch = fgetc(fp) != EOF`라고 쓰면 `!=`가 `=`보다 먼저 계산되어 `ch`에 비교 결과 1이나 0이 들어가므로, 괄호를 꼭 씁니다.

이 모양으로 파일의 글자 수와 줄 수를 셉니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int ch;
    int chars = 0;
    int lines = 0;

    fp = fopen("colors.txt", "w");
    if (fp == NULL)
    {
        perror("colors.txt");
        return 1;
    }
    fprintf(fp, "red\ngreen\nblue\n");
    fclose(fp);

    fp = fopen("colors.txt", "r");
    if (fp == NULL)
    {
        perror("colors.txt");
        return 1;
    }
    while ((ch = fgetc(fp)) != EOF)
    {
        printf("%c", ch);
        chars++;
        if (ch == '\n')
        {
            lines++;
        }
    }
    fclose(fp);

    printf("글자 수: %d\n", chars);
    printf("줄 수: %d\n", lines);
    return 0;
}
```

**실행 결과**

```text
red
green
blue
글자 수: 15
줄 수: 3
```

- 읽은 문자를 `printf("%c", ch)`로 그대로 출력하므로 파일 내용이 화면에 보입니다.
- 글자 수는 `red\n`(4) + `green\n`(6) + `blue\n`(5) = 15입니다. 줄바꿈 문자도 한 글자로 셉니다.
- 줄 수는 `'\n'`을 만난 횟수 3입니다.

### 24-8 텍스트 모드와 바이너리 모드

모드에 `b`가 있고 없고의 차이는 **줄바꿈 문자를 바꾸느냐**입니다. C 프로그램 안에서 줄바꿈은 `'\n'`(코드 10) 한 글자입니다. 그런데 Windows의 텍스트 파일은 줄바꿈을 `'\r'`(코드 13)과 `'\n'`(코드 10) 두 바이트로 저장하는 것이 규칙입니다. `'\r'`은 커서를 줄 맨 앞으로 보내는 이스케이프 문자입니다(Chapter 02).

| 모드 | 쓸 때 | 읽을 때 |
|---|---|---|
| 텍스트 모드(`"r"`, `"w"`, `"a"`) | `'\n'`을 `'\r'` `'\n'` 두 바이트로 바꿔 저장 | `'\r'` `'\n'`을 `'\n'` 하나로 바꿔 읽음 |
| 바이너리 모드(`"rb"`, `"wb"`, `"ab"`) | 바꾸지 않고 그대로 저장 | 바꾸지 않고 그대로 읽음 |

같은 세 글자 `'A'`, `'B'`, `'\n'`을 `"w"`와 `"wb"`로 각각 저장한 뒤, 두 파일을 `"rb"`와 `"r"`로 읽어 바이트 값을 출력합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_bytes(const char *path, const char *mode)
{
    FILE *fp = fopen(path, mode);
    int ch;

    if (fp == NULL)
    {
        perror(path);
        return;
    }
    printf("%s를 \"%s\"로 읽기:", path, mode);
    while ((ch = fgetc(fp)) != EOF)
    {
        printf(" %d", ch);
    }
    printf("\n");
    fclose(fp);
}

int main(void)
{
    FILE *fp;

    fp = fopen("text.txt", "w");
    if (fp == NULL)
    {
        perror("text.txt");
        return 1;
    }
    fputc('A', fp);
    fputc('B', fp);
    fputc('\n', fp);
    fclose(fp);

    fp = fopen("binary.txt", "wb");
    if (fp == NULL)
    {
        perror("binary.txt");
        return 1;
    }
    fputc('A', fp);
    fputc('B', fp);
    fputc('\n', fp);
    fclose(fp);

    print_bytes("text.txt", "rb");
    print_bytes("text.txt", "r");
    print_bytes("binary.txt", "rb");
    print_bytes("binary.txt", "r");
    return 0;
}
```

**실행 결과**

```text
text.txt를 "rb"로 읽기: 65 66 13 10
text.txt를 "r"로 읽기: 65 66 10
binary.txt를 "rb"로 읽기: 65 66 10
binary.txt를 "r"로 읽기: 65 66 10
```

```text
                  디스크에 실제로 저장된 바이트
text.txt   ("w")   65('A') 66('B') 13('\r') 10('\n')    4바이트
binary.txt ("wb")  65('A') 66('B') 10('\n')             3바이트
```

- 첫 줄: `"w"`로 쓴 `text.txt`에는 `'\n'`이 `13 10` 두 바이트로 저장되어 있습니다. `"rb"`는 바꾸지 않고 읽으므로 실제 바이트 4개가 그대로 보입니다.
- 둘째 줄: 같은 파일을 `"r"`로 읽으면 `13 10`이 `10` 하나로 바뀌어, 프로그램에는 `fputc`로 쓴 세 글자 그대로 돌아옵니다.
- 셋째, 넷째 줄: `"wb"`로 쓴 `binary.txt`에는 `10` 하나만 저장됩니다. `"r"`로 읽어도 앞에 `13`이 없으므로 바뀔 것이 없습니다.
- 두 파일을 메모장으로 열면 둘 다 `AB` 한 줄로 똑같이 보입니다. 차이는 바이트에만 있습니다.

정리하면, 사람이 메모장으로 읽고 고칠 **텍스트 파일**은 텍스트 모드로, 숫자와 구조체를 메모리 모양 그대로 저장하는 **바이너리 파일**은 바이너리 모드로 엽니다. 바이너리 데이터 안에 우연히 코드 10인 바이트가 들어 있을 때 텍스트 모드로 쓰면 그 앞에 13이 끼어들어 데이터가 망가지기 때문입니다. 쓸 때와 읽을 때 같은 종류의 모드를 씁니다.

### 24-9 문자열 쓰기: `fputs`

**`fputs`**는 문자열 하나를 스트림에 쓰는 함수입니다. `fputs(문자열, fp);`처럼 씁니다. 문자열을 `'\0'` 앞까지 쓰고, 줄바꿈을 **자동으로 붙이지 않습니다**. 콘솔의 `puts`가 끝에 줄바꿈을 붙이는 것과 다른 점입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("fputs.txt", "w");

    if (fp == NULL)
    {
        perror("fputs.txt");
        return 1;
    }

    fputs("first", fp);
    fputs("second\n", fp);
    fputs("third\n", fp);
    fclose(fp);

    fputs("first", stdout);
    fputs("second\n", stdout);
    fputs("third\n", stdout);
    return 0;
}
```

**실행 결과**

```text
firstsecond
third
```

**`fputs.txt`의 내용**

```text
firstsecond
third
```

- 같은 세 번의 `fputs`를 파일과 `stdout`에 한 번씩 했으므로 파일 내용과 화면 출력이 같습니다.
- `"first"`에는 `\n`이 없어서 다음 `"second\n"`이 같은 줄에 바로 붙었습니다. 줄을 바꾸려면 문자열 안에 `\n`을 직접 넣습니다.

### 24-10 줄 단위 읽기: `fgets`

**`fgets`**는 스트림에서 한 줄을 읽어 `char` 배열에 담는 함수입니다. Chapter 20에서 `stdin`으로 쓴 그 함수이고, 마지막 인자에 `stdin` 대신 파일의 `FILE *`를 넘기면 파일에서 읽습니다.

```c
char *fgets(char *buf, int size, FILE *fp);
```

| 부분 | 뜻 |
|---|---|
| `buf` | 읽은 글자를 담을 배열 |
| `size` | 배열의 크기. 많아야 `size - 1`글자를 읽고 끝에 `'\0'`을 붙임 |
| `fp` | 읽을 스트림 |
| 반환값 | 성공하면 `buf`, 한 글자도 읽지 못하고 파일 끝에 닿으면 `NULL` |

`fgets`는 다음 셋 중 하나가 일어나면 멈춥니다.

1. 줄바꿈 문자 `'\n'`을 읽었을 때. 이때 `'\n'`도 배열에 **넣습니다**.
2. `size - 1`글자를 읽었을 때.
3. 파일 끝에 닿았을 때.

**파일의 모든 줄 읽기.** `fgets`가 `NULL`을 돌려줄 때까지 반복하면 첫 줄부터 마지막 줄까지 차례로 읽습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char line[64];
    int n = 0;

    fp = fopen("jobs.txt", "w");
    if (fp == NULL)
    {
        perror("jobs.txt");
        return 1;
    }
    fputs("Knight\n", fp);
    fputs("Archer\n", fp);
    fputs("Mage\n", fp);
    fclose(fp);

    fp = fopen("jobs.txt", "r");
    if (fp == NULL)
    {
        perror("jobs.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), fp) != NULL)
    {
        n++;
        printf("%d: %s", n, line);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
1: Knight
2: Archer
3: Mage
```

- `sizeof(line)`은 배열 크기 64입니다. 한 줄이 63글자 이하이면 한 번에 한 줄씩 읽힙니다.
- `printf("%d: %s", n, line)`에 `\n`이 없는데도 줄이 바뀌는 이유는 `line` 끝에 파일의 `'\n'`이 들어 있기 때문입니다.
- 세 줄을 읽은 뒤 네 번째 `fgets`는 읽을 글자가 없어 `NULL`을 돌려주고 반복이 끝납니다.

첫 번째 `fgets` 직후의 `line` 배열은 다음과 같습니다.

```text
line   [0]  [1]  [2]  [3]  [4]  [5]  [6]   [7]  ... [63]
값     'K'  'n'  'i'  'g'  'h'  't'  '\n'  '\0'  ...
```

**배열보다 긴 줄.** 배열이 작으면 한 줄이 여러 번에 나뉘어 읽힙니다. 크기 8짜리 배열로 `Hello, World!` 한 줄을 읽습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char buf[8];
    int n = 0;

    fp = fopen("long.txt", "w");
    if (fp == NULL)
    {
        perror("long.txt");
        return 1;
    }
    fputs("Hello, World!\n", fp);
    fclose(fp);

    fp = fopen("long.txt", "r");
    if (fp == NULL)
    {
        perror("long.txt");
        return 1;
    }
    while (fgets(buf, sizeof(buf), fp) != NULL)
    {
        n++;
        printf("%d번째 읽기: [%s]\n", n, buf);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
1번째 읽기: [Hello, ]
2번째 읽기: [World!
]
```

```text
파일의 한 줄   H e l l o , ␣ │ W o r l d ! \n
               └─ 1번째 7글자 ┘ └─ 2번째 7글자 ┘
```

- 배열 크기가 8이므로 한 번에 최대 7글자를 읽고 8번째 칸에 `'\0'`을 넣습니다. 1번째 읽기는 쉼표 뒤의 공백까지 7글자 `Hello, `입니다.
- 2번째 읽기는 남은 `World!`와 `'\n'`, 모두 7글자입니다. 읽은 문자열 안에 `'\n'`이 들어 있어서 `]`가 다음 줄에 출력됩니다.
- 한 줄을 통째로 읽으려면 가장 긴 줄보다 넉넉한 배열을 씁니다.

**끝의 줄바꿈 지우기.** `fgets`로 읽은 줄 끝의 `'\n'`이 필요 없을 때는 그 자리에 `'\0'`을 넣어 문자열을 거기서 끝냅니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char line[64];
    int i;

    fp = fopen("jobs.txt", "r");
    if (fp == NULL)
    {
        perror("jobs.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), fp) != NULL)
    {
        for (i = 0; line[i] != '\0'; i++)
        {
            if (line[i] == '\n')
            {
                line[i] = '\0';
                break;
            }
        }
        printf("[%s]\n", line);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과** (위에서 만든 `jobs.txt`)

```text
[Knight]
[Archer]
[Mage]
```

```text
지우기 전  'K' 'n' 'i' 'g' 'h' 't' '\n' '\0'
지운 뒤    'K' 'n' 'i' 'g' 'h' 't' '\0' '\0'
                                    └─ 문자열은 여기서 끝
```

`'\n'` 자리에 `'\0'`이 들어가 `]`가 단어 바로 뒤에 붙었습니다. 파일의 마지막 줄 끝에 `'\n'`이 없거나 줄이 배열보다 길어 `'\n'`을 못 읽은 경우에는 `'\0'`을 먼저 만나 반복이 그냥 끝납니다.

### 24-11 형식 지정 쓰기: `fprintf`

`fprintf`는 `printf`의 모든 형식 지정자와 출력 서식(폭, 정렬, 정밀도)을 그대로 쓸 수 있습니다. 구조체 배열의 내용을 표 모양으로 파일에 저장하고, `fgets`로 다시 읽어 화면에 보입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[10];
    int price;
} Item;

int main(void)
{
    Item shop[3] = { {"Potion", 50}, {"Sword", 300}, {"Shield", 150} };
    FILE *fp;
    char line[64];
    int i;

    fp = fopen("shop.txt", "w");
    if (fp == NULL)
    {
        perror("shop.txt");
        return 1;
    }
    for (i = 0; i < 3; i++)
    {
        fprintf(fp, "%-8s%5d\n", shop[i].name, shop[i].price);
    }
    fclose(fp);

    fp = fopen("shop.txt", "r");
    if (fp == NULL)
    {
        perror("shop.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), fp) != NULL)
    {
        printf("%s", line);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
Potion     50
Sword     300
Shield    150
```

```text
열        이름(%-8s)  가격(%5d)
칸 수     8칸         5칸
Potion    Potion__    ___50
Sword     Sword___    __300
Shield    Shield__    __150
```

- `%-8s`는 이름을 8칸에 왼쪽 정렬, `%5d`는 가격을 5칸에 오른쪽 정렬합니다. 그래서 파일의 모든 줄이 13글자 + 줄바꿈입니다.
- 화면에 보이는 표는 파일에 저장된 글자를 `fgets`로 읽어 그대로 출력한 것입니다. 메모장으로 `shop.txt`를 열어도 같은 표가 보입니다.

### 24-12 형식 지정 읽기: `fscanf`

**`fscanf`**는 `scanf`와 쓰는 법이 같고, 맨 앞에 읽을 스트림 `FILE *`를 하나 더 받습니다. 키보드 대신 파일의 글자를 형식에 맞게 해석해서, 넘겨받은 주소에 값을 넣습니다. `%d`, `%lf`, `%s`는 앞의 공백과 줄바꿈을 건너뛰는 것도 `scanf`와 같습니다.

`fscanf`의 **반환값**은 값을 넣는 데 성공한 변수의 개수입니다. 첫 번째 값을 읽기도 전에 파일 끝에 닿으면 `EOF`(-1)를 돌려줍니다. 반환값을 출력해 확인합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char name[20];
    int score = 0;
    int result;

    fp = fopen("ok.txt", "w");
    if (fp == NULL)
    {
        perror("ok.txt");
        return 1;
    }
    fprintf(fp, "Kim 95\n");
    fclose(fp);

    fp = fopen("bad.txt", "w");
    if (fp == NULL)
    {
        perror("bad.txt");
        return 1;
    }
    fprintf(fp, "Lee abc\n");
    fclose(fp);

    fp = fopen("ok.txt", "r");
    if (fp == NULL)
    {
        perror("ok.txt");
        return 1;
    }
    result = fscanf(fp, "%19s %d", name, &score);
    printf("ok.txt 1번째: 반환값 %d, %s %d\n", result, name, score);
    result = fscanf(fp, "%19s %d", name, &score);
    printf("ok.txt 2번째: 반환값 %d\n", result);
    fclose(fp);

    score = 0;
    fp = fopen("bad.txt", "r");
    if (fp == NULL)
    {
        perror("bad.txt");
        return 1;
    }
    result = fscanf(fp, "%19s %d", name, &score);
    printf("bad.txt 1번째: 반환값 %d, %s %d\n", result, name, score);
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
ok.txt 1번째: 반환값 2, Kim 95
ok.txt 2번째: 반환값 -1
bad.txt 1번째: 반환값 1, Lee 0
```

| 호출 | 파일에 남은 글자 | 일어난 일 | 반환값 |
|---|---|---|---|
| ok.txt 1번째 | `Kim 95\n` | `%19s` → `Kim`, `%d` → 95 | 2 |
| ok.txt 2번째 | `\n` | 줄바꿈을 건너뛰자 파일 끝, 하나도 못 읽음 | -1 (`EOF`) |
| bad.txt 1번째 | `Lee abc\n` | `%19s` → `Lee`, `%d`는 `a`를 정수로 읽지 못해 멈춤 | 1 |

- 성공한 개수가 형식 지정자 수 2와 같을 때만 두 값을 모두 믿고 쓸 수 있습니다.
- bad.txt에서 `%d`는 실패했으므로 `score`에는 아무것도 쓰이지 않고 직전에 넣은 0이 남았습니다.
- `%19s`는 Chapter 06과 같이 `name[20]`이 넘치지 않도록 최대 19글자만 읽게 하는 길이 제한입니다.

**반환값으로 반복하기.** "한 줄에 이름과 점수"인 파일을 끝까지 읽을 때는 `fscanf`의 반환값이 2인 동안 반복합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char name[20];
    int score;
    int total = 0;
    int count = 0;

    fp = fopen("scores.txt", "w");
    if (fp == NULL)
    {
        perror("scores.txt");
        return 1;
    }
    fprintf(fp, "Kim 95\n");
    fprintf(fp, "Lee 88\n");
    fprintf(fp, "Park 72\n");
    fclose(fp);

    fp = fopen("scores.txt", "r");
    if (fp == NULL)
    {
        perror("scores.txt");
        return 1;
    }
    while (fscanf(fp, "%19s %d", name, &score) == 2)
    {
        printf("%-5s %3d\n", name, score);
        total += score;
        count++;
    }
    fclose(fp);

    printf("인원: %d명\n", count);
    printf("평균: %.1f\n", (double)total / count);
    return 0;
}
```

**실행 결과**

```text
Kim    95
Lee    88
Park   72
인원: 3명
평균: 85.0
```

- 반복마다 `fscanf`가 한 줄의 이름과 점수를 읽어 2를 돌려줍니다.
- 네 번째 호출은 파일 끝이라 `EOF`(-1)를 돌려주고, `== 2`가 거짓이 되어 반복이 끝납니다.
- 합계 95 + 88 + 72 = 255를 3으로 나누어 85.0입니다. `(double)`로 바꾸지 않으면 정수 나눗셈이 됩니다.

`fscanf`의 `%s`는 공백 전까지만 읽습니다. 이름에 공백이 들어가는 `Kim Minsu` 같은 데이터는 한 줄씩 `fgets`로 읽어야 합니다.

### 24-13 값을 남겨 두는 프로그램: 실행 횟수 저장

24-1의 실행 횟수 프로그램을 파일로 고칩니다. 순서는 "파일에서 읽기 → 값 바꾸기 → 파일에 다시 쓰기"입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int count = 0;

    fp = fopen("count.txt", "r");
    if (fp != NULL)
    {
        if (fscanf(fp, "%d", &count) != 1)
        {
            count = 0;
        }
        fclose(fp);
    }

    count++;
    printf("실행 횟수: %d\n", count);

    fp = fopen("count.txt", "w");
    if (fp == NULL)
    {
        perror("count.txt");
        return 1;
    }
    fprintf(fp, "%d\n", count);
    fclose(fp);
    return 0;
}
```

**실행 결과** (첫 번째 실행)

```text
실행 횟수: 1
```

**실행 결과** (두 번째 실행)

```text
실행 횟수: 2
```

**실행 결과** (세 번째 실행)

```text
실행 횟수: 3
```

| 실행 | 시작할 때 `count.txt` | `"r"` 열기 | `count` | 끝날 때 `count.txt` |
|---|---|---|---|---|
| 1번째 | 없음 | 실패, `count`는 0 그대로 | 0 → 1 | `1` |
| 2번째 | `1` | 성공, 1을 읽음 | 1 → 2 | `2` |
| 3번째 | `2` | 성공, 2를 읽음 | 2 → 3 | `3` |

- 첫 실행에는 파일이 없어서 `"r"` 열기가 실패합니다. 이 경우는 오류가 아니라 "아직 기록이 없다"는 뜻이므로 0부터 시작합니다.
- 파일은 있는데 숫자가 아닌 내용이 들어 있으면 `fscanf`가 1을 돌려주지 않으므로 `count`를 0으로 둡니다.
- 쓸 때는 `"w"`로 열어 이전 숫자를 지우고 새 숫자를 씁니다. `"a"`로 열면 `1`, `2`, `3`이 줄줄이 쌓입니다.
- 프로젝트 폴더의 `count.txt`를 지우고 실행하면 다시 1부터 셉니다.

### 24-14 바이너리 쓰기와 읽기: `fwrite`, `fread`

`fprintf`는 정수 `30`을 글자 `'3'`, `'0'`으로 바꿔서 저장합니다. **`fwrite`**는 값을 글자로 바꾸지 않고, 메모리에 있는 바이트를 그대로 파일에 복사합니다. **`fread`**는 반대로 파일의 바이트를 그대로 메모리에 복사합니다.

```c
size_t fwrite(const void *ptr, size_t size, size_t count, FILE *fp);
size_t fread(void *ptr, size_t size, size_t count, FILE *fp);
```

| 부분 | 뜻 | 예 |
|---|---|---|
| `ptr` | 쓸 데이터(`fwrite`) 또는 읽어 담을 곳(`fread`)의 시작 주소 | 배열 이름, `&변수` |
| `size` | 항목 하나의 바이트 수 | `sizeof(int)` |
| `count` | 항목 개수 | `3` |
| `fp` | 스트림 | |
| 반환값 | 실제로 쓰거나 읽은 **항목 개수** | 성공하면 `count`와 같음 |

`ptr`의 자료형 `void *`는 Chapter 19에서 배운 "어떤 자료형의 주소든 받는 포인터"입니다. 그래서 `int` 배열도 구조체도 넘길 수 있습니다. **`size_t`**는 `sizeof`의 결과와 같은 자료형으로, 0 이상의 정수를 담습니다. Chapter 04에서 `sizeof`의 결과를 출력할 때 쓴 `%zu`로 출력합니다.

```text
fwrite(out_data, sizeof(int), 3, fp);
          │           │       │
          │           │       └─ 3개를
          │           └───────── 4바이트짜리 항목
          └───────────────────── out_data 주소부터
                                 → 4 × 3 = 12바이트를 파일에 복사
```

정수 배열을 저장하고 다시 읽습니다. 바이너리 데이터이므로 `"wb"`와 `"rb"`로 엽니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int out_data[3] = {10, 20, 30};
    int in_data[5] = {0, 0, 0, 0, 0};
    size_t written;
    size_t read_count;
    int i;

    fp = fopen("nums.bin", "wb");
    if (fp == NULL)
    {
        perror("nums.bin");
        return 1;
    }
    written = fwrite(out_data, sizeof(int), 3, fp);
    fclose(fp);
    printf("쓴 개수: %zu\n", written);

    fp = fopen("nums.bin", "rb");
    if (fp == NULL)
    {
        perror("nums.bin");
        return 1;
    }
    read_count = fread(in_data, sizeof(int), 5, fp);
    fclose(fp);
    printf("읽은 개수: %zu\n", read_count);

    for (i = 0; i < 5; i++)
    {
        printf("in_data[%d] = %d\n", i, in_data[i]);
    }
    return 0;
}
```

**실행 결과**

```text
쓴 개수: 3
읽은 개수: 3
in_data[0] = 10
in_data[1] = 20
in_data[2] = 30
in_data[3] = 0
in_data[4] = 0
```

- `fwrite`는 `int` 3개, 12바이트를 썼고 3을 돌려주었습니다.
- `fread`에는 5개를 읽으라고 했지만 파일에 `int` 3개분만 있어서 3을 돌려주었습니다. 반환값으로 실제로 몇 개를 읽었는지 확인합니다.
- `in_data[3]`, `in_data[4]`는 읽힌 것이 없어 초기값 0 그대로입니다.

**바이너리 파일의 실제 바이트.** `nums.bin`을 메모장으로 열면 알아볼 수 없는 글자가 보이거나 거의 비어 보입니다. 글자가 아니라 정수의 메모리 모양이 들어 있기 때문입니다. `fgetc`로 한 바이트씩 읽어 16진수로 출력합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int ch;
    int count = 0;

    fp = fopen("nums.bin", "rb");
    if (fp == NULL)
    {
        perror("nums.bin");
        return 1;
    }
    while ((ch = fgetc(fp)) != EOF)
    {
        printf("%02x ", ch);
        count++;
    }
    printf("\n");
    fclose(fp);

    printf("파일 크기: %d바이트\n", count);
    return 0;
}
```

**실행 결과** (위 프로그램으로 `nums.bin`을 만든 상태)

```text
0a 00 00 00 14 00 00 00 1e 00 00 00 
파일 크기: 12바이트
```

```text
바이트 번호  0  1  2  3 │ 4  5  6  7 │ 8  9 10 11
값(16진수)  0a 00 00 00│14 00 00 00│1e 00 00 00
            └── 10 ───┘└── 20 ───┘└── 30 ───┘
```

- 10은 16진수로 `0x0000000a`, 20은 `0x00000014`, 30은 `0x0000001e`입니다. `int` 하나가 4바이트씩 차지해 모두 12바이트입니다.
- 각 정수의 바이트가 `0a 00 00 00`처럼 **가장 낮은 자리 바이트부터** 저장되어 있습니다. Windows PC의 CPU는 정수를 메모리에 이 순서로 둡니다. 이 순서를 **리틀 엔디언**이라고 하고, `fwrite`는 메모리 모양 그대로 복사하므로 파일에도 같은 순서로 들어갑니다.

텍스트로 저장하는 방법과 바이너리로 저장하는 방법을 비교하면 다음과 같습니다.

| | 텍스트(`fprintf`/`fscanf`) | 바이너리(`fwrite`/`fread`) |
|---|---|---|
| `30`을 저장한 모양 | 글자 `'3'` `'0'` | 바이트 `1e 00 00 00` |
| 메모장으로 읽기 | 읽고 고칠 수 있음 | 알아볼 수 없음 |
| 숫자 하나의 크기 | 자릿수만큼 달라짐 | 자료형 크기로 일정 |
| 실수 저장 | `%.2f`처럼 쓴 자릿수까지만 남음 | 메모리 값 그대로, 오차 없이 복원 |
| 다른 컴퓨터에서 읽기 | 대체로 그대로 읽힘 | 자료형 크기, 바이트 순서가 같아야 함 |

### 24-15 구조체를 파일에 저장하기

`fwrite`와 `fread`는 구조체를 저장할 때 가장 편리합니다. 구조체 하나는 메모리에서 연속된 바이트이므로, 구조체의 주소와 `sizeof(구조체)`를 넘기면 멤버 전체가 한 번에 저장됩니다. 게임의 세이브 파일을 만드는 기본 방법입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    Player party[3] = { {"Hero", 5, 120}, {"Mage", 3, 80}, {"Archer", 4, 95} };
    Player loaded[3];
    FILE *fp;
    size_t n;
    size_t i;

    printf("Player 크기: %zu바이트\n", sizeof(Player));

    fp = fopen("party.dat", "wb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }
    n = fwrite(party, sizeof(Player), 3, fp);
    fclose(fp);
    printf("%zu명 저장\n", n);

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }
    n = fread(loaded, sizeof(Player), 3, fp);
    fclose(fp);
    printf("%zu명 불러옴\n", n);

    for (i = 0; i < n; i++)
    {
        printf("%-6s 레벨 %d, HP %d\n", loaded[i].name, loaded[i].level, loaded[i].hp);
    }
    return 0;
}
```

**실행 결과**

```text
Player 크기: 24바이트
3명 저장
3명 불러옴
Hero   레벨 5, HP 120
Mage   레벨 3, HP 80
Archer 레벨 4, HP 95
```

- `Player` 하나는 `name` 16바이트 + `level` 4바이트 + `hp` 4바이트 = 24바이트입니다. 이 구조체는 멤버 사이에 패딩이 없습니다.
- `fwrite(party, sizeof(Player), 3, fp)`는 `party` 배열 전체 72바이트를 한 번에 씁니다.
- `fread`로 같은 크기만큼 `loaded`에 읽어 오면 세 사람의 이름, 레벨, HP가 그대로 복원됩니다. 반복은 실제로 읽은 개수 `n`만큼만 돕니다.

`party.dat` 안의 배치는 다음과 같습니다. 이 모양 하나하나를 **레코드**라고 부릅니다. 레코드는 같은 모양으로 반복되는 데이터 한 묶음입니다.

```text
Player 하나(24바이트)
바이트  0                             15 │ 16 ~ 19 │ 20 ~ 23
        name: 'H' 'e' 'r' 'o' '\0' 0 ... 0│ level 5 │ hp 120

party.dat (72바이트)
위치    0          24         48         72
        ┌──────────┬──────────┬──────────┐
        │  Hero    │  Mage    │  Archer  │
        └──────────┴──────────┴──────────┘
         0번 레코드  1번 레코드  2번 레코드  ← 72가 파일 끝
```

구조체를 바이너리로 저장할 때 지킬 점이 세 가지 있습니다.

1. **같은 구조체 정의로 읽어야 합니다.** 파일에는 멤버 이름 없이 바이트만 있습니다. 나중에 구조체에 멤버를 추가하거나 순서를 바꾸면, 예전에 저장한 파일의 바이트가 엉뚱한 멤버에 들어갑니다.
2. **패딩도 함께 저장됩니다.** `char` 하나 뒤에 `int`가 오는 구조체에는 빈 바이트(패딩)가 끼어 있습니다(Chapter 22). `fwrite`는 패딩까지 그대로 쓰므로 파일 크기는 언제나 `sizeof(구조체) × 개수`입니다.
3. **포인터 멤버는 가리키는 내용이 저장되지 않습니다.** 멤버가 `char *name`이면 파일에는 이름 글자가 아니라 주소 8바이트가 저장됩니다. 주소는 실행할 때마다 달라지므로 다시 읽으면 쓸 수 없는 값입니다. 파일에 저장할 구조체의 문자열은 `char name[16]`처럼 배열로 둡니다.

### 24-16 파일 위치 지시자: `ftell`, `fseek`, `rewind`

스트림의 `FILE` 구조체에는 "다음에 읽거나 쓸 바이트 번호"가 들어 있습니다. 이것을 **파일 위치 지시자**라고 합니다. `"r"`이나 `"w"` 계열 모드로 파일을 열면 위치는 0이고, 읽거나 쓸 때마다 그 바이트 수만큼 뒤로 움직입니다. 지금까지는 이 위치가 저절로 앞에서 뒤로만 움직였습니다. 세 함수로 위치를 확인하거나 옮길 수 있습니다.

| 함수 | 하는 일 | 반환값 |
|---|---|---|
| `ftell(fp)` | 현재 위치를 파일 처음부터의 바이트 수로 알려 줌 | 위치(`long`), 실패하면 -1 |
| `fseek(fp, offset, origin)` | 기준 `origin`에서 `offset`바이트 떨어진 곳으로 위치를 옮김 | 성공 0, 실패 0이 아닌 값 |
| `rewind(fp)` | 위치를 파일 처음(0)으로 되돌림 | 없음 |

`fseek`의 기준 `origin`은 세 가지입니다.

| 기준 | 뜻 | 예 | 옮겨지는 곳 |
|---|---|---|---|
| `SEEK_SET` | 파일 처음 | `fseek(fp, 48, SEEK_SET)` | 48번 바이트 |
| `SEEK_CUR` | 현재 위치 | `fseek(fp, 24, SEEK_CUR)` | 지금보다 24바이트 뒤 |
| `SEEK_END` | 파일 끝 | `fseek(fp, 0, SEEK_END)` | 파일 끝 |

`offset`이 음수이면 기준보다 앞쪽으로 옮깁니다. 아래 예제는 모두 24-15의 프로그램이 만든 `party.dat`(72바이트, 레코드 3개)를 읽습니다. `long` 값은 `%ld`로 출력합니다.

위치는 바이트 단위이므로 바이너리 파일에서 다루기 쉽습니다. 텍스트 모드로 연 파일은 줄바꿈이 디스크에서 2바이트라서, 프로그램이 읽은 글자 수와 `ftell`의 값이 다를 수 있습니다.

**`ftell`: 현재 위치 확인**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    FILE *fp;
    Player p;

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }

    printf("처음 위치: %ld\n", ftell(fp));
    fread(&p, sizeof(Player), 1, fp);
    printf("%s를 읽은 뒤 위치: %ld\n", p.name, ftell(fp));
    fread(&p, sizeof(Player), 1, fp);
    printf("%s를 읽은 뒤 위치: %ld\n", p.name, ftell(fp));
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
처음 위치: 0
Hero를 읽은 뒤 위치: 24
Mage를 읽은 뒤 위치: 48
```

`fread`로 `Player` 하나(24바이트)를 읽을 때마다 위치가 24씩 늘어납니다. 위치 지시자가 "어디까지 읽었는지"를 기억하기 때문에, 같은 `fread`를 다시 부르면 다음 레코드가 읽힙니다.

**`fseek`와 `SEEK_SET`: 원하는 레코드로 바로 가기**

레코드 크기가 모두 24바이트이므로 i번 레코드는 `i × 24`번 바이트에서 시작합니다. 앞의 레코드를 읽지 않고 그 위치로 바로 옮겨 읽을 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    FILE *fp;
    Player p;
    long rec = (long)sizeof(Player);

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }

    fseek(fp, 2 * rec, SEEK_SET);
    fread(&p, sizeof(Player), 1, fp);
    printf("2번 레코드: %s 레벨 %d, HP %d\n", p.name, p.level, p.hp);

    fseek(fp, 0 * rec, SEEK_SET);
    fread(&p, sizeof(Player), 1, fp);
    printf("0번 레코드: %s 레벨 %d, HP %d\n", p.name, p.level, p.hp);

    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
2번 레코드: Archer 레벨 4, HP 95
0번 레코드: Hero 레벨 5, HP 120
```

- `fseek(fp, 2 * rec, SEEK_SET)`은 처음에서 48바이트 떨어진 곳, 즉 2번 레코드의 시작으로 옮깁니다.
- 읽는 순서는 파일 순서와 상관없습니다. 2번을 읽은 뒤 다시 0번으로 돌아갔습니다. 이렇게 원하는 위치로 바로 가서 읽는 것을 **임의 접근**이라고 합니다.
- `sizeof`의 결과는 `size_t`이고 `fseek`의 `offset`은 `long`입니다. `(long)`으로 형 변환해 `rec`에 담아 두면 자료형이 맞지 않는다는 경고 C4267 없이 쓸 수 있습니다.

**`SEEK_END`: 파일 크기와 레코드 수 구하기**

위치를 파일 끝으로 옮긴 뒤 `ftell`로 위치를 물으면 그 값이 곧 파일 크기입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    FILE *fp;
    long size;
    long rec = (long)sizeof(Player);

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }

    fseek(fp, 0, SEEK_END);
    size = ftell(fp);
    printf("파일 크기: %ld바이트\n", size);
    printf("레코드 수: %ld개\n", size / rec);
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
파일 크기: 72바이트
레코드 수: 3개
```

파일 크기 72를 레코드 크기 24로 나누면 저장된 사람 수 3이 나옵니다. 레코드 수를 파일 안에 따로 적어 두지 않아도 알 수 있습니다.

**`SEEK_CUR`: 현재 위치에서 건너뛰기**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    FILE *fp;
    Player p;
    long rec = (long)sizeof(Player);

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }

    fread(&p, sizeof(Player), 1, fp);
    printf("읽음: %s (위치 %ld)\n", p.name, ftell(fp));

    fseek(fp, rec, SEEK_CUR);
    printf("한 명 건너뜀 (위치 %ld)\n", ftell(fp));

    fread(&p, sizeof(Player), 1, fp);
    printf("읽음: %s (위치 %ld)\n", p.name, ftell(fp));

    fseek(fp, -2 * rec, SEEK_CUR);
    printf("두 명 앞으로 (위치 %ld)\n", ftell(fp));

    fread(&p, sizeof(Player), 1, fp);
    printf("읽음: %s (위치 %ld)\n", p.name, ftell(fp));
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
읽음: Hero (위치 24)
한 명 건너뜀 (위치 48)
읽음: Archer (위치 72)
두 명 앞으로 (위치 24)
읽음: Mage (위치 48)
```

| 단계 | 호출 | 위치 변화 |
|---|---|---|
| 1 | `fread` (Hero) | 0 → 24 |
| 2 | `fseek(fp, rec, SEEK_CUR)` | 24 → 24 + 24 = 48 |
| 3 | `fread` (Archer) | 48 → 72 |
| 4 | `fseek(fp, -2 * rec, SEEK_CUR)` | 72 → 72 - 48 = 24 |
| 5 | `fread` (Mage) | 24 → 48 |

**`rewind`: 처음으로 돌아가기**

파일을 끝까지 읽은 뒤 처음부터 다시 읽으려면 `rewind`를 부릅니다. `fseek(fp, 0, SEEK_SET)`과 같은 위치로 옮기고, 파일 끝 표시와 오류 표시(24-18)도 지웁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    FILE *fp;
    Player p;
    int count = 0;

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }

    while (fread(&p, sizeof(Player), 1, fp) == 1)
    {
        count++;
    }
    printf("끝까지 읽은 인원: %d명 (위치 %ld)\n", count, ftell(fp));

    rewind(fp);
    printf("rewind 후 위치: %ld\n", ftell(fp));

    fread(&p, sizeof(Player), 1, fp);
    printf("다시 읽은 첫 레코드: %s\n", p.name);
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
끝까지 읽은 인원: 3명 (위치 72)
rewind 후 위치: 0
다시 읽은 첫 레코드: Hero
```

`fread`가 1을 돌려주는 동안 반복하므로 레코드 3개를 읽고, 네 번째 `fread`가 0을 돌려줄 때 멈춥니다. 위치는 파일 끝 72입니다. `rewind` 뒤에는 위치가 0이 되어 첫 레코드 `Hero`가 다시 읽힙니다. 파일을 닫았다가 다시 열지 않아도 됩니다.

### 24-17 레코드 고쳐 쓰기: `"r+b"`

`party.dat`에서 Mage의 HP만 200으로 바꾸려고 합니다. `"wb"`로 열면 파일이 비워져 세 사람이 모두 사라지고, `"ab"`로 열면 끝에만 쓸 수 있습니다. 기존 내용을 그대로 두고 원하는 위치에 쓰려면 읽기와 쓰기를 함께 하는 **`"r+b"`**로 엽니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    FILE *fp;
    Player p;
    long rec = (long)sizeof(Player);

    fp = fopen("party.dat", "r+b");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }

    fseek(fp, 1 * rec, SEEK_SET);
    fread(&p, sizeof(Player), 1, fp);
    printf("고치기 전: %s HP %d\n", p.name, p.hp);

    p.hp = 200;
    fseek(fp, 1 * rec, SEEK_SET);
    fwrite(&p, sizeof(Player), 1, fp);

    rewind(fp);
    while (fread(&p, sizeof(Player), 1, fp) == 1)
    {
        printf("%-6s 레벨 %d, HP %d\n", p.name, p.level, p.hp);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과** (24-15의 프로그램으로 `party.dat`를 만든 직후)

```text
고치기 전: Mage HP 80
Hero   레벨 5, HP 120
Mage   레벨 3, HP 200
Archer 레벨 4, HP 95
```

```text
① fseek 24로 이동 → fread로 Mage 읽음      위치 24 → 48
② p.hp = 200 (메모리의 p만 바뀜)
③ fseek 24로 다시 이동 → fwrite로 덮어씀   위치 24 → 48
④ rewind → 처음부터 세 명 출력

party.dat   [ Hero ][ Mage(HP 80 → 200) ][ Archer ]
              0      24                   48         72
```

- ①에서 Mage를 읽으면 위치가 48로 넘어갑니다. 그대로 `fwrite`하면 Archer 자리를 덮어쓰므로, ③에서 다시 24로 옮긴 뒤 씁니다.
- `fwrite`는 Mage 레코드 24바이트만 덮어쓰고 나머지 바이트는 건드리지 않습니다. 파일 크기는 72바이트 그대로입니다.
- `"r+b"`처럼 읽기와 쓰기를 함께 하는 모드에서는 읽기에서 쓰기로, 쓰기에서 읽기로 바꿀 때 사이에 `fseek`나 `rewind`를 불러야 합니다. 위 코드의 ③과 ④가 그 역할도 합니다.
- 이 프로그램을 실행한 뒤에는 `party.dat`의 Mage HP가 200으로 남습니다. 처음 상태로 돌리려면 24-15의 프로그램을 다시 실행합니다.

### 24-18 파일 끝과 오류 확인: `feof`, `ferror`

스트림에는 **파일 끝 표시**와 **오류 표시**가 있습니다. 읽기 함수가 파일 끝에 닿아 더 읽지 못하면 파일 끝 표시가 켜지고, 읽거나 쓰는 중에 문제가 생기면 오류 표시가 켜집니다. 두 표시는 함수로 확인합니다.

| 함수 | 뜻 | 반환값 |
|---|---|---|
| `feof(fp)` | 파일 끝 표시가 켜져 있는가 | 켜져 있으면 0이 아닌 값, 아니면 0 |
| `ferror(fp)` | 오류 표시가 켜져 있는가 | 켜져 있으면 0이 아닌 값, 아니면 0 |

**자주 하는 실수: `while (!feof(fp))`.** `feof`를 반복 조건에 쓰면 마지막 줄이 두 번 처리됩니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char line[32];

    fp = fopen("ab.txt", "w");
    if (fp == NULL)
    {
        perror("ab.txt");
        return 1;
    }
    fputs("A\n", fp);
    fputs("B\n", fp);
    fclose(fp);

    fp = fopen("ab.txt", "r");
    if (fp == NULL)
    {
        perror("ab.txt");
        return 1;
    }
    while (!feof(fp))
    {
        fgets(line, sizeof(line), fp);
        printf("읽음: %s", line);
    }
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
읽음: A
읽음: B
읽음: B
```

| 반복 | `feof` 검사 | `fgets` | `line` | 출력 |
|---|---|---|---|---|
| 1 | 끝 표시 꺼짐 → 계속 | `"A\n"` 읽음 | `"A\n"` | `읽음: A` |
| 2 | 끝 표시 꺼짐 → 계속 | `"B\n"` 읽음, `'\n'`에서 멈춤 | `"B\n"` | `읽음: B` |
| 3 | 끝 표시 아직 꺼짐 → 계속 | 파일 끝에 닿아 `NULL`, 끝 표시 켜짐 | 바뀌지 않음 `"B\n"` | `읽음: B` |
| 4 | 끝 표시 켜짐 → 반복 끝 | | | |

`feof`는 "다음에 읽을 것이 없는가"를 미리 알려 주는 함수가 아닙니다. 읽기 함수가 **실제로 끝에 닿아 실패한 뒤에야** 켜지는 표시입니다. 2번째 반복에서 `B\n`을 읽은 `fgets`는 `'\n'`에서 멈췄기 때문에 아직 끝을 확인하지 않았습니다. 그래서 3번째 반복이 한 번 더 돌고, 실패한 `fgets`가 바꾸지 않은 `line`의 `B`가 다시 출력됩니다.

**올바른 방법.** 반복은 읽기 함수의 반환값으로 멈추고, 멈춘 **뒤에** `feof`와 `ferror`로 이유를 확인합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char line[32];

    fp = fopen("ab.txt", "r");
    if (fp == NULL)
    {
        perror("ab.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), fp) != NULL)
    {
        printf("읽음: %s", line);
    }

    if (ferror(fp))
    {
        printf("읽는 도중 오류가 났습니다\n");
    }
    else if (feof(fp))
    {
        printf("파일 끝까지 읽었습니다\n");
    }
    fclose(fp);
    return 0;
}
```

**실행 결과** (위에서 만든 `ab.txt`)

```text
읽음: A
읽음: B
파일 끝까지 읽었습니다
```

읽기 함수마다 "더 읽지 못했다"를 알리는 반환값이 있습니다. 반복 조건에는 이 반환값을 씁니다.

| 함수 | 반복을 계속하는 조건 | 멈췄을 때의 값 |
|---|---|---|
| `fgetc` | `(ch = fgetc(fp)) != EOF` | `EOF` |
| `fgets` | `fgets(...) != NULL` | `NULL` |
| `fscanf` | `fscanf(...) == 형식 지정자 수` | 그보다 작은 수 또는 `EOF` |
| `fread` | `fread(..., n, fp) == n` | `n`보다 작은 수 |

**오류 표시가 켜지는 경우.** 쓰기 전용 `"w"`로 연 스트림에서 읽으려고 하면 읽기가 실패하고, 이번에는 파일 끝이 아니라 오류 표시가 켜집니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int ch;

    fp = fopen("write_only.txt", "w");
    if (fp == NULL)
    {
        perror("write_only.txt");
        return 1;
    }

    ch = fgetc(fp);
    printf("fgetc 결과: %d\n", ch);
    if (ferror(fp))
    {
        printf("오류 표시: 켜짐\n");
    }
    if (feof(fp))
    {
        printf("파일 끝 표시: 켜짐\n");
    }
    fclose(fp);
    return 0;
}
```

**실행 결과**

```text
fgetc 결과: -1
오류 표시: 켜짐
```

`fgetc`는 파일 끝일 때와 오류일 때 모두 `EOF`(-1)를 돌려줍니다. 반환값만으로는 둘을 구분할 수 없으므로, 구분이 필요할 때 `ferror`와 `feof`를 씁니다. 여기서는 `"w"` 스트림에서 읽으려 한 것이 오류이므로 오류 표시만 켜졌습니다.

### 24-19 Visual Studio의 `fopen_s`

C4996 오류 메시지가 쓰라고 권하는 **`fopen_s`**는 Microsoft가 만든 `fopen`의 대신 함수입니다. 쓰는 모양이 다릅니다.

```c
errno_t fopen_s(FILE **pFile, const char *filename, const char *mode);
```

| | `fopen` | `fopen_s` |
|---|---|---|
| 열린 스트림을 받는 방법 | 반환값 `FILE *` | 첫 인자로 넘긴 `FILE *` 변수의 주소(`FILE **`)에 넣어 줌 |
| 성공과 실패 확인 | 반환값이 `NULL`인지 | 반환값(`errno_t`, 정수)이 0이면 성공, 0이 아니면 실패 |
| C 표준 | 표준 함수, 모든 컴파일러에서 빌드됨 | Visual Studio 전용으로 보면 됨 |
| Visual Studio에서 | `_CRT_SECURE_NO_WARNINGS` 없으면 C4996 | 경고 없음 |

```c
#include <stdio.h>

int main(void)
{
    FILE *fp = NULL;
    errno_t err;

    err = fopen_s(&fp, "safe.txt", "w");
    if (err != 0)
    {
        printf("열기 실패, 오류 번호 %d\n", err);
        return 1;
    }

    fprintf(fp, "opened by fopen_s\n");
    fclose(fp);
    printf("safe.txt에 저장했습니다\n");
    return 0;
}
```

**실행 결과**

```text
safe.txt에 저장했습니다
```

- `fopen_s`는 결과 `FILE *`를 바깥 변수 `fp`에 넣어 주어야 하므로 `fp`의 주소 `&fp`를 받습니다. 함수 안에서 포인터 변수를 바꾸려면 그 포인터의 주소, 즉 포인터의 포인터를 넘긴다는 Chapter 17의 내용과 같은 원리입니다.
- `errno_t`는 오류 번호를 담는 정수 자료형입니다. 0이면 성공입니다.
- `#define _CRT_SECURE_NO_WARNINGS` 없이도 C4996 없이 빌드됩니다.

이 과정은 다른 컴파일러에서도 그대로 빌드되는 표준 함수 `fopen`을 쓰고, `#define _CRT_SECURE_NO_WARNINGS`로 C4996을 끕니다. 회사나 팀의 코드가 `fopen_s`를 쓰고 있다면 위 표의 차이만 알면 읽고 고칠 수 있습니다.

## 연습문제

### 쉬움

#### 1. 한 줄 저장하기

`memo.txt`에 `I love C.` 한 줄을 저장하고 화면에 `저장 완료`를 출력하세요.

입력: 없음

출력:

```text
저장 완료
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("memo.txt", "w");

    if (fp == NULL)
    {
        perror("memo.txt");
        return 1;
    }
    fprintf(fp, "I love C.\n");
    fclose(fp);

    printf("저장 완료\n");
    return 0;
}
```

`memo.txt`의 내용은 `I love C.` 한 줄입니다.

</details>

#### 2. 한 줄 읽기

1번에서 만든 `memo.txt`의 첫 줄을 `fgets`로 읽어 화면에 출력하세요.

입력: 없음

출력:

```text
I love C.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("memo.txt", "r");
    char line[64];

    if (fp == NULL)
    {
        perror("memo.txt");
        return 1;
    }
    if (fgets(line, sizeof(line), fp) != NULL)
    {
        printf("%s", line);
    }
    fclose(fp);
    return 0;
}
```

`line`에 줄바꿈까지 들어 있으므로 `printf`에 `\n`을 붙이지 않습니다.

</details>

#### 3. 숫자 저장하기

1부터 5까지의 정수를 한 줄에 하나씩 `numbers.txt`에 저장하고 `5개 저장`을 출력하세요.

입력: 없음

출력:

```text
5개 저장
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("numbers.txt", "w");
    int i;

    if (fp == NULL)
    {
        perror("numbers.txt");
        return 1;
    }
    for (i = 1; i <= 5; i++)
    {
        fprintf(fp, "%d\n", i);
    }
    fclose(fp);

    printf("5개 저장\n");
    return 0;
}
```

`numbers.txt`에는 `1`부터 `5`까지 다섯 줄이 저장됩니다.

</details>

#### 4. 숫자 합계

3번에서 만든 `numbers.txt`의 정수를 `fscanf`로 모두 읽어 합계를 출력하세요.

입력: 없음

출력:

```text
합계: 15
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("numbers.txt", "r");
    int n;
    int sum = 0;

    if (fp == NULL)
    {
        perror("numbers.txt");
        return 1;
    }
    while (fscanf(fp, "%d", &n) == 1)
    {
        sum += n;
    }
    fclose(fp);

    printf("합계: %d\n", sum);
    return 0;
}
```

</details>

#### 5. 없는 파일 열기

`nothing.txt`를 `"r"` 모드로 열고, 열기에 실패하면 `nothing.txt를 열 수 없습니다`를 출력한 뒤 끝내세요. 프로젝트 폴더에 `nothing.txt`는 없습니다.

입력: 없음

출력:

```text
nothing.txt를 열 수 없습니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("nothing.txt", "r");

    if (fp == NULL)
    {
        printf("nothing.txt를 열 수 없습니다\n");
        return 1;
    }
    printf("열기 성공\n");
    fclose(fp);
    return 0;
}
```

`"r"`은 없는 파일을 만들지 않으므로 `fopen`이 `NULL`을 돌려줍니다.

</details>

#### 6. 알파벳 저장하기

`fputc`와 반복문으로 `'A'`부터 `'E'`까지 다섯 글자와 줄바꿈을 `alpha.txt`에 쓰고, 안내 문장을 출력하세요.

입력: 없음

출력:

```text
alpha.txt에 5글자를 저장했습니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("alpha.txt", "w");
    char ch;

    if (fp == NULL)
    {
        perror("alpha.txt");
        return 1;
    }
    for (ch = 'A'; ch <= 'E'; ch++)
    {
        fputc(ch, fp);
    }
    fputc('\n', fp);
    fclose(fp);

    printf("alpha.txt에 5글자를 저장했습니다\n");
    return 0;
}
```

`alpha.txt`의 내용은 `ABCDE` 한 줄입니다.

</details>

#### 7. 글자 수 세기

6번에서 만든 `alpha.txt`를 `fgetc`로 읽어 줄바꿈을 뺀 글자 수를 출력하세요.

입력: 없음

출력:

```text
글자 수: 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("alpha.txt", "r");
    int ch;
    int count = 0;

    if (fp == NULL)
    {
        perror("alpha.txt");
        return 1;
    }
    while ((ch = fgetc(fp)) != EOF)
    {
        if (ch != '\n')
        {
            count++;
        }
    }
    fclose(fp);

    printf("글자 수: %d\n", count);
    return 0;
}
```

</details>

#### 8. 기록 덧붙이기

영어 단어 하나(공백 없음, 19글자 이하)를 입력받아 `log.txt`의 끝에 한 줄로 덧붙이고, 입력한 단어 뒤에 ` 추가`를 붙여 출력하세요. 프로그램을 다시 실행해도 이전 단어가 지워지면 안 됩니다.

입력:

```text
apple
```

출력:

```text
apple 추가
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char word[20];

    scanf("%19s", word);

    fp = fopen("log.txt", "a");
    if (fp == NULL)
    {
        perror("log.txt");
        return 1;
    }
    fprintf(fp, "%s\n", word);
    fclose(fp);

    printf("%s 추가\n", word);
    return 0;
}
```

`apple`로 한 번, `banana`로 한 번 실행하면 `log.txt`는 `apple`, `banana` 두 줄이 됩니다. `"w"`로 열면 마지막 단어 하나만 남습니다.

</details>

#### 9. 줄 수 세기

`four.txt`에 `one`, `two`, `three`, `four`를 한 줄씩 쓴 뒤, 다시 열어 `fgets`로 줄 수를 세어 출력하세요.

입력: 없음

출력:

```text
줄 수: 4
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char line[64];
    int count = 0;

    fp = fopen("four.txt", "w");
    if (fp == NULL)
    {
        perror("four.txt");
        return 1;
    }
    fputs("one\ntwo\nthree\nfour\n", fp);
    fclose(fp);

    fp = fopen("four.txt", "r");
    if (fp == NULL)
    {
        perror("four.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), fp) != NULL)
    {
        count++;
    }
    fclose(fp);

    printf("줄 수: %d\n", count);
    return 0;
}
```

</details>

#### 10. 이름과 점수 저장하기

영어 이름(공백 없음, 19글자 이하)과 점수를 입력받아 `player.txt`에 `이름 점수` 모양으로 한 줄 저장하고, 저장한 내용을 출력하세요.

입력:

```text
Kim 95
```

출력:

```text
저장: Kim 95
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char name[20];
    int score = 0;

    scanf("%19s %d", name, &score);

    fp = fopen("player.txt", "w");
    if (fp == NULL)
    {
        perror("player.txt");
        return 1;
    }
    fprintf(fp, "%s %d\n", name, score);
    fclose(fp);

    printf("저장: %s %d\n", name, score);
    return 0;
}
```

</details>

#### 11. 이름과 점수 읽기

10번에서 만든 `player.txt`를 `fscanf`로 읽어 출력하세요.

입력: 없음

출력:

```text
이름: Kim, 점수: 95
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp = fopen("player.txt", "r");
    char name[20];
    int score;

    if (fp == NULL)
    {
        perror("player.txt");
        return 1;
    }
    if (fscanf(fp, "%19s %d", name, &score) == 2)
    {
        printf("이름: %s, 점수: %d\n", name, score);
    }
    else
    {
        printf("파일 내용이 올바르지 않습니다\n");
    }
    fclose(fp);
    return 0;
}
```

</details>

#### 12. 파일 크기 구하기

`size.bin`을 `"wb"`로 열어 `fputs`로 `12345`를 쓴 뒤, `"rb"`로 다시 열어 `fseek`와 `ftell`로 파일 크기를 구해 출력하세요.

입력: 없음

출력:

```text
파일 크기: 5바이트
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    long size;

    fp = fopen("size.bin", "wb");
    if (fp == NULL)
    {
        perror("size.bin");
        return 1;
    }
    fputs("12345", fp);
    fclose(fp);

    fp = fopen("size.bin", "rb");
    if (fp == NULL)
    {
        perror("size.bin");
        return 1;
    }
    fseek(fp, 0, SEEK_END);
    size = ftell(fp);
    fclose(fp);

    printf("파일 크기: %ld바이트\n", size);
    return 0;
}
```

</details>

#### 13. 정수 배열 저장하고 합 구하기

정수 배열 `{1, 2, 3, 4}`를 `fwrite`로 `arr.bin`에 저장한 뒤, `fread`로 다른 배열에 읽어 합을 출력하세요.

입력: 없음

출력:

```text
합계: 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int out_data[4] = {1, 2, 3, 4};
    int in_data[4] = {0, 0, 0, 0};
    int sum = 0;
    int i;

    fp = fopen("arr.bin", "wb");
    if (fp == NULL)
    {
        perror("arr.bin");
        return 1;
    }
    fwrite(out_data, sizeof(int), 4, fp);
    fclose(fp);

    fp = fopen("arr.bin", "rb");
    if (fp == NULL)
    {
        perror("arr.bin");
        return 1;
    }
    if (fread(in_data, sizeof(int), 4, fp) != 4)
    {
        printf("읽기 실패\n");
        fclose(fp);
        return 1;
    }
    fclose(fp);

    for (i = 0; i < 4; i++)
    {
        sum += in_data[i];
    }
    printf("합계: %d\n", sum);
    return 0;
}
```

</details>

#### 14. 구조체 하나 저장하기

아래 구조체로 `{"Potion", 50}`을 `item.dat`에 `fwrite`로 저장하고, 다른 변수에 `fread`로 읽어 출력하세요.

```c
typedef struct
{
    char name[16];
    int price;
} Item;
```

입력: 없음

출력:

```text
Potion 50
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int price;
} Item;

int main(void)
{
    Item out_item = {"Potion", 50};
    Item in_item;
    FILE *fp;

    fp = fopen("item.dat", "wb");
    if (fp == NULL)
    {
        perror("item.dat");
        return 1;
    }
    fwrite(&out_item, sizeof(Item), 1, fp);
    fclose(fp);

    fp = fopen("item.dat", "rb");
    if (fp == NULL)
    {
        perror("item.dat");
        return 1;
    }
    if (fread(&in_item, sizeof(Item), 1, fp) == 1)
    {
        printf("%s %d\n", in_item.name, in_item.price);
    }
    fclose(fp);
    return 0;
}
```

구조체 변수 하나를 저장할 때는 주소 `&out_item`과 개수 1을 넘깁니다.

</details>

#### 15. 대문자 세기

`title.txt`에 `Hello World C`와 줄바꿈을 쓴 뒤, 다시 열어 `fgetc`로 대문자의 개수를 세어 출력하세요.

입력: 없음

출력:

```text
대문자 수: 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int ch;
    int count = 0;

    fp = fopen("title.txt", "w");
    if (fp == NULL)
    {
        perror("title.txt");
        return 1;
    }
    fputs("Hello World C\n", fp);
    fclose(fp);

    fp = fopen("title.txt", "r");
    if (fp == NULL)
    {
        perror("title.txt");
        return 1;
    }
    while ((ch = fgetc(fp)) != EOF)
    {
        if (ch >= 'A' && ch <= 'Z')
        {
            count++;
        }
    }
    fclose(fp);

    printf("대문자 수: %d\n", count);
    return 0;
}
```

대문자는 `H`, `W`, `C` 세 개입니다.

</details>

### 보통

#### 16. 평균과 1등

`exam.txt`에 `Kim 82`, `Lee 95`, `Park 77`을 한 줄씩 쓴 뒤, 다시 열어 `fscanf`로 읽어 평균(소수점 아래 1자리)과 가장 높은 점수를 받은 사람을 출력하세요.

입력: 없음

출력:

```text
평균: 84.7
1등: Lee 95
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    FILE *fp;
    char name[20];
    char best_name[20] = "";
    int score;
    int best_score = 0;
    int total = 0;
    int count = 0;

    fp = fopen("exam.txt", "w");
    if (fp == NULL)
    {
        perror("exam.txt");
        return 1;
    }
    fprintf(fp, "Kim 82\nLee 95\nPark 77\n");
    fclose(fp);

    fp = fopen("exam.txt", "r");
    if (fp == NULL)
    {
        perror("exam.txt");
        return 1;
    }
    while (fscanf(fp, "%19s %d", name, &score) == 2)
    {
        total += score;
        count++;
        if (count == 1 || score > best_score)
        {
            best_score = score;
            strcpy(best_name, name);
        }
    }
    fclose(fp);

    if (count == 0)
    {
        printf("데이터가 없습니다\n");
        return 0;
    }
    printf("평균: %.1f\n", (double)total / count);
    printf("1등: %s %d\n", best_name, best_score);
    return 0;
}
```

합계는 82 + 95 + 77 = 254이고, 254 / 3 = 84.666...을 소수점 아래 1자리로 반올림하면 84.7입니다. 첫 사람은 비교할 대상이 없으므로 `count == 1`일 때 그대로 1등으로 둡니다.

</details>

#### 17. 줄 번호 붙여 복사하기

`fruits.txt`에 `apple`, `banana`, `cherry`를 한 줄씩 씁니다. 이 파일을 한 줄씩 읽어 앞에 `번호. `를 붙여 `numbered.txt`에 쓰고, `numbered.txt`를 다시 읽어 화면에 출력하세요.

입력: 없음

출력:

```text
1. apple
2. banana
3. cherry
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *src;
    FILE *dst;
    char line[64];
    int n = 0;

    src = fopen("fruits.txt", "w");
    if (src == NULL)
    {
        perror("fruits.txt");
        return 1;
    }
    fputs("apple\nbanana\ncherry\n", src);
    fclose(src);

    src = fopen("fruits.txt", "r");
    if (src == NULL)
    {
        perror("fruits.txt");
        return 1;
    }
    dst = fopen("numbered.txt", "w");
    if (dst == NULL)
    {
        perror("numbered.txt");
        fclose(src);
        return 1;
    }
    while (fgets(line, sizeof(line), src) != NULL)
    {
        n++;
        fprintf(dst, "%d. %s", n, line);
    }
    fclose(src);
    fclose(dst);

    dst = fopen("numbered.txt", "r");
    if (dst == NULL)
    {
        perror("numbered.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), dst) != NULL)
    {
        printf("%s", line);
    }
    fclose(dst);
    return 0;
}
```

파일 두 개를 동시에 열 때는 `FILE *` 변수도 두 개 씁니다. `dst` 열기에 실패하면 이미 열린 `src`를 닫고 끝냅니다. `line`에 줄바꿈이 들어 있으므로 `"%d. %s"`에 `\n`을 붙이지 않습니다.

</details>

#### 18. 번호로 레코드 찾기

`Player` 세 명 `{"Hero", 5, 120}`, `{"Mage", 3, 80}`, `{"Archer", 4, 95}`를 `party.dat`에 저장합니다. 그다음 레코드 번호(0부터)를 입력받아, 파일 크기로 레코드 수를 구하고 번호가 범위 안이면 `fseek`로 그 레코드만 읽어 출력하세요. 범위 밖이면 `없는 번호입니다`를 출력합니다.

```c
typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;
```

입력 1:

```text
1
```

출력 1:

```text
Mage 레벨 3, HP 80
```

입력 2:

```text
5
```

출력 2:

```text
없는 번호입니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    Player party[3] = { {"Hero", 5, 120}, {"Mage", 3, 80}, {"Archer", 4, 95} };
    Player p;
    FILE *fp;
    long rec = (long)sizeof(Player);
    long count;
    int index = 0;

    fp = fopen("party.dat", "wb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }
    fwrite(party, sizeof(Player), 3, fp);
    fclose(fp);

    scanf("%d", &index);

    fp = fopen("party.dat", "rb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }
    fseek(fp, 0, SEEK_END);
    count = ftell(fp) / rec;

    if (index < 0 || index >= count)
    {
        printf("없는 번호입니다\n");
    }
    else
    {
        fseek(fp, index * rec, SEEK_SET);
        fread(&p, sizeof(Player), 1, fp);
        printf("%s 레벨 %d, HP %d\n", p.name, p.level, p.hp);
    }
    fclose(fp);
    return 0;
}
```

파일 크기 72를 24로 나누면 레코드 수 3이므로, 번호는 0~2만 올바릅니다. 1번 레코드는 24번 바이트에서 시작합니다.

</details>

#### 19. 단어 수 세기

`words.txt`에 `C is fun`과 `file io is easy`를 한 줄씩 쓴 뒤, 다시 열어 `fscanf`의 `%s`로 단어 수를 세어 출력하세요.

입력: 없음

출력:

```text
단어 수: 7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    char word[32];
    int count = 0;

    fp = fopen("words.txt", "w");
    if (fp == NULL)
    {
        perror("words.txt");
        return 1;
    }
    fprintf(fp, "C is fun\nfile io is easy\n");
    fclose(fp);

    fp = fopen("words.txt", "r");
    if (fp == NULL)
    {
        perror("words.txt");
        return 1;
    }
    while (fscanf(fp, "%31s", word) == 1)
    {
        count++;
    }
    fclose(fp);

    printf("단어 수: %d\n", count);
    return 0;
}
```

`%s`는 공백과 줄바꿈을 건너뛰고 단어 하나씩 읽으므로 `C`, `is`, `fun`, `file`, `io`, `is`, `easy` 일곱 번 성공합니다.

</details>

#### 20. 최고 기록 저장하기

점수 하나를 입력받습니다. `best.txt`에 저장된 최고 기록(파일이 없으면 0)보다 높으면 `best.txt`를 새 점수로 바꾸고 `새 최고 기록! 점수`를 출력합니다. 높지 않으면 `최고 기록은 점수입니다`를 출력합니다. `best.txt`가 없는 상태에서 70, 50, 90 순서로 세 번 실행한 결과입니다.

입력 1:

```text
70
```

출력 1:

```text
새 최고 기록! 70
```

입력 2:

```text
50
```

출력 2:

```text
최고 기록은 70입니다
```

입력 3:

```text
90
```

출력 3:

```text
새 최고 기록! 90
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    int score = 0;
    int best = 0;

    scanf("%d", &score);

    fp = fopen("best.txt", "r");
    if (fp != NULL)
    {
        if (fscanf(fp, "%d", &best) != 1)
        {
            best = 0;
        }
        fclose(fp);
    }

    if (score > best)
    {
        fp = fopen("best.txt", "w");
        if (fp == NULL)
        {
            perror("best.txt");
            return 1;
        }
        fprintf(fp, "%d\n", score);
        fclose(fp);
        printf("새 최고 기록! %d\n", score);
    }
    else
    {
        printf("최고 기록은 %d입니다\n", best);
    }
    return 0;
}
```

파일이 없을 때 `"r"` 열기가 실패하는 것은 "기록 없음"이므로 `best`를 0으로 둡니다. 기록이 바뀔 때만 `"w"`로 열어 덮어씁니다.

</details>

#### 21. HP 고치기

18번과 같은 세 명을 `party.dat`에 저장합니다. 그다음 레코드 번호와 새 HP를 입력받아 `"r+b"`로 그 레코드의 HP만 바꾸고, 처음부터 모든 레코드를 읽어 출력하세요. 번호는 0~2만 입력한다고 가정합니다.

입력:

```text
2 150
```

출력:

```text
Hero   레벨 5, HP 120
Mage   레벨 3, HP 80
Archer 레벨 4, HP 150
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int hp;
} Player;

int main(void)
{
    Player party[3] = { {"Hero", 5, 120}, {"Mage", 3, 80}, {"Archer", 4, 95} };
    Player p;
    FILE *fp;
    long rec = (long)sizeof(Player);
    int index = 0;
    int new_hp = 0;

    fp = fopen("party.dat", "wb");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }
    fwrite(party, sizeof(Player), 3, fp);
    fclose(fp);

    scanf("%d %d", &index, &new_hp);

    fp = fopen("party.dat", "r+b");
    if (fp == NULL)
    {
        perror("party.dat");
        return 1;
    }
    fseek(fp, index * rec, SEEK_SET);
    fread(&p, sizeof(Player), 1, fp);
    p.hp = new_hp;
    fseek(fp, index * rec, SEEK_SET);
    fwrite(&p, sizeof(Player), 1, fp);

    rewind(fp);
    while (fread(&p, sizeof(Player), 1, fp) == 1)
    {
        printf("%-6s 레벨 %d, HP %d\n", p.name, p.level, p.hp);
    }
    fclose(fp);
    return 0;
}
```

읽은 뒤에는 위치가 다음 레코드로 넘어가므로, 쓰기 전에 `fseek`로 같은 레코드의 시작으로 다시 옮깁니다. 쓰기 뒤 읽기 전에는 `rewind`가 위치를 옮겨 줍니다.

</details>

#### 22. 대문자로 바꿔 복사하기

`lower.txt`에 `Hello, C!`와 줄바꿈을 씁니다. 이 파일을 `fgetc`로 한 글자씩 읽어 소문자는 대문자로 바꾸고 나머지는 그대로 `upper.txt`에 `fputc`로 쓴 뒤, `upper.txt`를 읽어 화면에 출력하세요.

입력: 없음

출력:

```text
HELLO, C!
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *src;
    FILE *dst;
    int ch;

    src = fopen("lower.txt", "w");
    if (src == NULL)
    {
        perror("lower.txt");
        return 1;
    }
    fputs("Hello, C!\n", src);
    fclose(src);

    src = fopen("lower.txt", "r");
    if (src == NULL)
    {
        perror("lower.txt");
        return 1;
    }
    dst = fopen("upper.txt", "w");
    if (dst == NULL)
    {
        perror("upper.txt");
        fclose(src);
        return 1;
    }
    while ((ch = fgetc(src)) != EOF)
    {
        if (ch >= 'a' && ch <= 'z')
        {
            ch = ch - 'a' + 'A';
        }
        fputc(ch, dst);
    }
    fclose(src);
    fclose(dst);

    dst = fopen("upper.txt", "r");
    if (dst == NULL)
    {
        perror("upper.txt");
        return 1;
    }
    while ((ch = fgetc(dst)) != EOF)
    {
        printf("%c", ch);
    }
    fclose(dst);
    return 0;
}
```

소문자와 대문자의 아스키 코드 차이를 이용해 `ch - 'a' + 'A'`로 바꿉니다. 쉼표, 공백, `!`, 줄바꿈은 바꾸지 않고 그대로 씁니다.

</details>

### 어려움

#### 23. 게임 저장과 불러오기

아래 구조체로 간단한 세이브 기능을 만드세요.

```c
typedef struct
{
    char name[16];
    int level;
    int gold;
} SaveData;
```

1. `save.dat`를 `"rb"`로 엽니다. 열리지 않으면 `새 게임을 시작합니다`를 출력하고 데이터를 `{"Hero", 1, 0}`으로 시작합니다.
2. 열리면 `fread`로 하나를 읽습니다. 성공하면 `불러오기: 이름 레벨 n, 골드 n`을 출력합니다. 실패하면 `세이브 파일이 손상되어 새 게임을 시작합니다`를 출력하고 `{"Hero", 1, 0}`으로 시작합니다.
3. 사냥을 한 번 해서 레벨을 1, 골드를 50 올리고 `사냥 완료: 이름 레벨 n, 골드 n`을 출력합니다.
4. `"wb"`로 `save.dat`에 저장하고 `저장 완료`를 출력합니다.

`save.dat`가 없는 상태에서 두 번 실행한 결과입니다.

입력: 없음

출력 (첫 번째 실행):

```text
새 게임을 시작합니다
사냥 완료: Hero 레벨 2, 골드 50
저장 완료
```

출력 (두 번째 실행):

```text
불러오기: Hero 레벨 2, 골드 50
사냥 완료: Hero 레벨 3, 골드 100
저장 완료
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int gold;
} SaveData;

int load_game(SaveData *data)
{
    FILE *fp = fopen("save.dat", "rb");
    size_t n;

    if (fp == NULL)
    {
        return 0;
    }
    n = fread(data, sizeof(SaveData), 1, fp);
    fclose(fp);
    if (n != 1)
    {
        return -1;
    }
    return 1;
}

int save_game(const SaveData *data)
{
    FILE *fp = fopen("save.dat", "wb");
    size_t n;

    if (fp == NULL)
    {
        return 0;
    }
    n = fwrite(data, sizeof(SaveData), 1, fp);
    fclose(fp);
    return n == 1;
}

int main(void)
{
    SaveData new_game = {"Hero", 1, 0};
    SaveData data = new_game;
    int result;

    result = load_game(&data);
    if (result == 1)
    {
        printf("불러오기: %s 레벨 %d, 골드 %d\n", data.name, data.level, data.gold);
    }
    else if (result == 0)
    {
        printf("새 게임을 시작합니다\n");
        data = new_game;
    }
    else
    {
        printf("세이브 파일이 손상되어 새 게임을 시작합니다\n");
        data = new_game;
    }

    data.level++;
    data.gold += 50;
    printf("사냥 완료: %s 레벨 %d, 골드 %d\n", data.name, data.level, data.gold);

    if (save_game(&data))
    {
        printf("저장 완료\n");
    }
    else
    {
        printf("저장 실패\n");
    }
    return 0;
}
```

| 실행 | `load_game` 결과 | 사냥 전 | 사냥 후(저장되는 값) |
|---|---|---|---|
| 1번째 | 0 (파일 없음) | Hero 1, 0 | Hero 2, 50 |
| 2번째 | 1 (불러오기 성공) | Hero 2, 50 | Hero 3, 100 |

불러오기와 저장을 함수로 나누고, 결과를 반환값으로 알립니다. `load_game`은 구조체의 주소를 받아 그 자리에 읽어 넣고, `save_game`은 바꾸지 않으므로 `const SaveData *`로 받습니다. `fread`가 일부만 읽고 실패하면 `data`의 일부가 망가졌을 수 있으므로 `new_game`으로 다시 채웁니다.

</details>

#### 24. 점수 순위 파일 만들기

`class.txt`에 다섯 명의 점수 `Kim 82`, `Lee 95`, `Park 77`, `Choi 88`, `Jung 91`을 한 줄씩 씁니다. 이 파일을 읽어 구조체 배열(최대 10명)에 담고, 점수가 높은 순으로 정렬해 `ranked.txt`에 `순위 이름 점수` 모양으로 씁니다. 마지막으로 `ranked.txt`를 읽어 화면에 출력하세요.

```c
typedef struct
{
    char name[16];
    int score;
} Student;
```

입력: 없음

출력:

```text
1 Lee 95
2 Jung 91
3 Choi 88
4 Kim 82
5 Park 77
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int score;
} Student;

int main(void)
{
    Student list[10];
    Student tmp;
    FILE *fp;
    char line[64];
    int count = 0;
    int i;
    int j;

    fp = fopen("class.txt", "w");
    if (fp == NULL)
    {
        perror("class.txt");
        return 1;
    }
    fprintf(fp, "Kim 82\nLee 95\nPark 77\nChoi 88\nJung 91\n");
    fclose(fp);

    fp = fopen("class.txt", "r");
    if (fp == NULL)
    {
        perror("class.txt");
        return 1;
    }
    while (count < 10 && fscanf(fp, "%15s %d", list[count].name, &list[count].score) == 2)
    {
        count++;
    }
    fclose(fp);

    for (i = 0; i < count - 1; i++)
    {
        for (j = 0; j < count - 1 - i; j++)
        {
            if (list[j].score < list[j + 1].score)
            {
                tmp = list[j];
                list[j] = list[j + 1];
                list[j + 1] = tmp;
            }
        }
    }

    fp = fopen("ranked.txt", "w");
    if (fp == NULL)
    {
        perror("ranked.txt");
        return 1;
    }
    for (i = 0; i < count; i++)
    {
        fprintf(fp, "%d %s %d\n", i + 1, list[i].name, list[i].score);
    }
    fclose(fp);

    fp = fopen("ranked.txt", "r");
    if (fp == NULL)
    {
        perror("ranked.txt");
        return 1;
    }
    while (fgets(line, sizeof(line), fp) != NULL)
    {
        printf("%s", line);
    }
    fclose(fp);
    return 0;
}
```

읽기 조건의 `count < 10`을 `&&` 앞에 두어, 배열이 다 차면 `fscanf`를 부르지 않고 멈춥니다. 정렬은 이웃한 두 사람을 비교해 점수가 낮은 쪽을 뒤로 보내는 일을 반복합니다. 바깥 반복이 한 번 끝날 때마다 남은 사람 중 가장 낮은 점수가 맨 뒤로 갑니다.

| 바깥 반복 | 끝난 뒤 순서 |
|---|---|
| 시작 | Kim 82, Lee 95, Park 77, Choi 88, Jung 91 |
| i = 0 | Lee 95, Kim 82, Choi 88, Jung 91, Park 77 |
| i = 1 | Lee 95, Choi 88, Jung 91, Kim 82, Park 77 |
| i = 2 | Lee 95, Jung 91, Choi 88, Kim 82, Park 77 |
| i = 3 | Lee 95, Jung 91, Choi 88, Kim 82, Park 77 |

구조체는 `tmp = list[j];`처럼 대입 한 번으로 멤버 전체가 복사되므로 이름과 점수를 함께 바꿀 수 있습니다.

</details>

#### 25. 16진수 덤프 만들기

파일의 바이트를 한 줄에 8개씩 보여 주는 프로그램을 만드세요. 먼저 `dump.txt`를 `"w"`로 열어 `Hi, C!`, `OK` 두 줄을 씁니다. 그다음 `"rb"`로 열어 `fread`로 8바이트씩 읽고, 한 줄에 다음을 출력합니다.

- 그 줄 첫 바이트의 위치를 16진수 4자리로 쓰고 `:`
- 바이트마다 공백 하나와 16진수 2자리. 8개보다 적으면 모자란 바이트마다 공백 3칸
- 공백 2칸 뒤에 각 바이트를 글자로. 코드 32~126이면 그 글자, 아니면 `.`

입력: 없음

출력:

```text
0000: 48 69 2c 20 43 21 0d 0a  Hi, C!..
0008: 4f 4b 0d 0a              OK..
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    FILE *fp;
    unsigned char buf[8];
    size_t n;
    size_t i;
    unsigned int offset = 0;

    fp = fopen("dump.txt", "w");
    if (fp == NULL)
    {
        perror("dump.txt");
        return 1;
    }
    fprintf(fp, "Hi, C!\nOK\n");
    fclose(fp);

    fp = fopen("dump.txt", "rb");
    if (fp == NULL)
    {
        perror("dump.txt");
        return 1;
    }

    n = fread(buf, 1, 8, fp);
    while (n > 0)
    {
        printf("%04x:", offset);
        for (i = 0; i < 8; i++)
        {
            if (i < n)
            {
                printf(" %02x", buf[i]);
            }
            else
            {
                printf("   ");
            }
        }
        printf("  ");
        for (i = 0; i < n; i++)
        {
            if (buf[i] >= 32 && buf[i] <= 126)
            {
                printf("%c", buf[i]);
            }
            else
            {
                printf(".");
            }
        }
        printf("\n");
        offset += (unsigned int)n;
        n = fread(buf, 1, 8, fp);
    }
    fclose(fp);
    return 0;
}
```

`"w"`로 썼으므로 각 줄바꿈이 `0d 0a` 두 바이트로 저장되어 파일은 모두 12바이트입니다.

| `fread` 호출 | 읽은 바이트 | 반환값 `n` |
|---|---|---|
| 1번째 | `H` `i` `,` 공백 `C` `!` `\r` `\n` | 8 |
| 2번째 | `O` `K` `\r` `\n` | 4 |
| 3번째 | 없음 | 0 → 반복 끝 |

`fread(buf, 1, 8, fp)`는 크기 1바이트짜리 항목을 8개 읽으라는 뜻이라서, 반환값이 그대로 읽은 바이트 수입니다. 두 번째 줄은 4바이트뿐이므로 빈 4칸에 공백 3칸씩 12칸을 채워 글자 열의 시작 위치를 첫 줄과 맞춥니다. `0d`(13)와 `0a`(10)는 화면에 찍을 수 없는 문자라서 `.`으로 보입니다.

</details>

---

[<< 이전 문서](./23-challenge-3.md) / [다음 문서 >>](./25-memory-dynamic-allocation.md)

[상위 문서로 돌아가기](./README.md)

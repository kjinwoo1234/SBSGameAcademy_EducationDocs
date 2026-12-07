# Chapter 25 CMake 빌드 기초

## 학습 목표

- Visual Studio 프로젝트 파일과 CMake가 맡는 일이 어떻게 다른지 설명할 수 있다.
- 「x64 Native Tools Command Prompt for VS」를 열고 `cmake --version`으로 CMake를 확인할 수 있다.
- `CMakeLists.txt`에 프로젝트, C++ 표준, 실행 파일 타깃을 적을 수 있다.
- `cmake -S . -B build`로 구성하고 `cmake --build build`로 빌드한 뒤 실행 파일을 실행할 수 있다.
- 구성 출력과 빌드 출력을 읽고 결과 파일이 어디에 생기는지 찾을 수 있다.
- Debug와 Release 구성을 `--config`로 골라 빌드하고 두 결과의 차이를 설명할 수 있다.
- `target_include_directories`, `target_compile_options`, `target_compile_definitions`로 타깃의 헤더 폴더, 컴파일 옵션, 매크로를 정할 수 있다.
- `add_library`와 `target_link_libraries`로 정적 라이브러리를 만들어 실행 파일 두 개가 함께 쓰게 할 수 있다.
- `add_subdirectory`로 라이브러리의 `CMakeLists.txt`를 하위 폴더에 나눌 수 있다.
- Ninja 생성기로 빌드하고 Visual Studio 생성기와의 차이를 설명할 수 있다.
- 같은 폴더를 Visual Studio에서 CMake 프로젝트로 열어 실행할 수 있다.
- CMake가 내는 대표적인 오류 메시지를 읽고 원인을 고칠 수 있다.

## 본문

### 25-1 프로젝트 파일의 한계

지금까지 Visual Studio에서 프로젝트를 만들면 폴더 안에 `.sln`과 `.vcxproj` 파일이 생겼습니다. 이 파일들이 빌드에 필요한 정보를 모두 들고 있습니다.

| 파일 | 담고 있는 내용 |
|---|---|
| `.sln` | 솔루션에 들어 있는 프로젝트 목록 |
| `.vcxproj` | 컴파일할 소스 파일 목록, C++ 언어 표준, 추가 포함 디렉터리, 경고 수준, 전처리기 정의 같은 설정 |

이 방식에는 불편한 점이 있습니다.

- `.vcxproj`는 Visual Studio와 MSBuild만 읽습니다. 다른 편집기, Linux나 macOS의 컴파일러, 코드를 자동으로 빌드하는 서버는 이 파일을 쓰지 못합니다.
- 설정을 바꾸는 방법이 마우스 클릭입니다. Chapter 01에서 C++ 언어 표준을 C++17로 바꿀 때 프로젝트 속성 창을 몇 단계 열어야 했습니다. 어떤 설정을 바꿨는지 글로 남지 않으니 다른 사람에게 알려 주기도 어렵습니다.
- `.vcxproj`는 XML 형식이라 사람이 직접 읽고 고치기 어렵습니다.

**CMake**는 이 문제를 푸는 도구입니다. 빌드에 필요한 내용을 `CMakeLists.txt`라는 텍스트 파일 하나에 적어 두면, CMake가 그 컴퓨터에 있는 도구에 맞는 빌드 파일을 만들어 줍니다. Windows에서는 `.sln`/`.vcxproj`를 만들고, 다른 운영체제에서는 그곳의 빌드 도구가 읽는 파일을 만듭니다. 언리얼 엔진 같은 큰 프로젝트도 이처럼 글로 적은 빌드 설명에서 프로젝트 파일을 만들어 씁니다.

CMake로 빌드하는 과정은 두 단계입니다.

```text
 CMakeLists.txt         빌드 시스템 파일               실행 파일
 (사람이 쓴 설명) ──구성──▶ (.slnx, .vcxproj 등) ──빌드──▶ hello.exe
                   cmake -S . -B build          cmake --build build
```

| 용어 | 뜻 |
|---|---|
| **구성** | `CMakeLists.txt`를 읽고 빌드 시스템 파일을 만드는 단계입니다. 영어로 configure라고 합니다. |
| **빌드** | 만들어진 빌드 시스템 파일대로 컴파일하고 링크해 실행 파일을 만드는 단계입니다. |
| **생성기** | 구성 단계에서 어떤 빌드 시스템 파일을 만들지 정하는 CMake의 부품입니다. 영어로 generator라고 합니다. |

`CMakeLists.txt`에는 "어떤 소스 파일로 어떤 실행 파일을 만드는가"만 적고, Visual Studio 버전이나 컴파일러 경로는 적지 않습니다. 그런 정보는 CMake가 구성할 때 직접 찾습니다. 이 과정의 실습은 모두 Windows와 Visual Studio에서 진행합니다.

### 25-2 명령 프롬프트 열기와 CMake 확인

CMake는 명령 프롬프트에 명령을 입력해 사용합니다. Visual Studio를 설치할 때 「C++를 사용한 데스크톱 개발」 워크로드를 골랐다면 CMake도 함께 설치되어 있습니다. 다만 일반 명령 프롬프트는 CMake와 컴파일러의 위치를 모르므로, Visual Studio가 경로를 미리 맞춰 둔 전용 명령 프롬프트를 엽니다.

1. 키보드의 Windows 키를 누르거나 시작 버튼을 누릅니다.
2. 검색 칸에 `x64 Native`를 입력합니다.
3. 검색 결과에서 「x64 Native Tools Command Prompt for VS」를 눌러 실행합니다. 이름에 `x64`가 들어간 것을 고릅니다. `x86`으로 시작하는 것은 32비트 프로그램을 만드는 프롬프트입니다.

창이 열리면 CMake가 있는지 확인합니다. `>` 앞은 현재 폴더, `>` 뒤의 글자가 입력하는 명령이고, 그 아래가 출력입니다.

```text
C:\Program Files\Microsoft Visual Studio\18\Community>cmake --version
cmake version 4.3.1-msvc1

CMake suite maintained and supported by Kitware (kitware.com/cmake).
```

- `cmake version 4.3.1-msvc1`이 CMake의 버전입니다. 뒤의 `msvc1`은 Visual Studio에 함께 들어 있는 CMake라는 표시입니다. 버전 숫자는 설치한 Visual Studio에 따라 다를 수 있습니다. 이 장의 파일은 3.20 이상이면 모두 동작합니다.

컴파일러도 확인합니다. `cl`은 Visual Studio의 C++ 컴파일러입니다.

```text
C:\Program Files\Microsoft Visual Studio\18\Community>cl
Microsoft (R) C/C++ Optimizing Compiler Version 19.51.36256 for x64
Copyright (c) Microsoft Corporation. All rights reserved.

사용법: cl [ option... ] filename... [ /link linkoption... ]
```

- 첫 줄 끝의 `for x64`가 64비트 프로그램을 만드는 컴파일러라는 뜻입니다. Visual Studio에서 플랫폼을 x64로 맞춘 것과 같습니다.
- 소스 파일 이름을 주지 않았으므로 사용법만 보여 주고 끝납니다.

일반 「명령 프롬프트」에서 같은 명령을 입력하면 명령을 찾지 못합니다.

```text
C:\Users\student>cmake --version
'cmake'은(는) 내부 또는 외부 명령, 실행할 수 있는 프로그램, 또는
배치 파일이 아닙니다.
```

이 메시지가 나오면 창을 닫고 「x64 Native Tools Command Prompt for VS」를 다시 엽니다. 이 프롬프트에서도 `cmake`를 찾지 못하면 CMake 구성 요소가 설치되지 않은 것입니다.

1. 시작 메뉴에서 「Visual Studio Installer」를 실행합니다.
2. 설치된 Visual Studio 옆의 「수정」을 누릅니다.
3. 위쪽의 「개별 구성 요소」 탭을 누르고 검색 칸에 `CMake`를 입력합니다.
4. 「Windows용 C++ CMake 도구」에 체크하고 오른쪽 아래의 「수정」을 누릅니다.
5. 설치가 끝나면 명령 프롬프트를 새로 열고 `cmake --version`을 다시 입력합니다.

이 장에서 쓰는 명령 프롬프트 명령은 다음과 같습니다.

| 명령 | 하는 일 | 예 |
|---|---|---|
| `cd 폴더` | 현재 폴더를 바꿉니다. | `cd C:\cpp\hello` |
| `mkdir 폴더` | 폴더를 만듭니다. 중간 폴더도 함께 만듭니다. | `mkdir C:\cpp\hello` |
| `dir /b` | 현재 폴더의 파일과 폴더 이름만 보여 줍니다. | `dir /b build` |
| `type 파일` | 텍스트 파일의 내용을 출력합니다. | `type CMakeLists.txt` |
| `notepad 파일` | 메모장으로 파일을 엽니다. 없는 파일이면 새로 만듭니다. | `notepad main.cpp` |
| `move 원본 대상` | 파일이나 폴더를 옮깁니다. | `move src\*.h include\` |
| `findstr 글자 파일` | 파일에서 글자가 들어 있는 줄을 찾아 보여 줍니다. | `findstr GENERATOR build\CMakeCache.txt` |
| `rmdir /s /q 폴더` | 폴더를 안의 내용까지 묻지 않고 지웁니다. | `rmdir /s /q build` |

`rmdir /s /q`는 휴지통을 거치지 않고 바로 지웁니다. 지울 폴더 이름을 한 번 더 확인하고 입력합니다.

### 25-3 가장 작은 프로젝트

소스 파일 하나로 실행 파일 하나를 만드는 프로젝트부터 시작합니다. 실습 폴더는 `C:\cpp` 아래에 둡니다. 경로에 한글이나 공백이 없으면 오류 메시지를 읽기 쉽습니다.

```text
C:\Program Files\Microsoft Visual Studio\18\Community>mkdir C:\cpp\hello

C:\Program Files\Microsoft Visual Studio\18\Community>cd C:\cpp\hello

C:\cpp\hello>notepad main.cpp
```

메모장이 열리고 새 파일을 만들지 묻는 창이 나오면 「예」를 누릅니다. 다음 코드를 입력하고 `Ctrl + S`로 저장합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "Hello, CMake!" << endl;
    return 0;
}
```

같은 방법으로 `notepad CMakeLists.txt`를 입력해 다음 세 줄을 저장합니다. 파일 이름은 대소문자까지 정확히 `CMakeLists.txt`여야 합니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Hello LANGUAGES CXX)
add_executable(hello main.cpp)
```

두 파일이 제대로 있는지 확인합니다.

```text
C:\cpp\hello>dir /b
CMakeLists.txt
main.cpp

C:\cpp\hello>type CMakeLists.txt
cmake_minimum_required(VERSION 3.20)
project(Hello LANGUAGES CXX)
add_executable(hello main.cpp)
```

`CMakeLists.txt`의 한 줄 한 줄은 `명령(인자 인자 ...)` 모양입니다. C++ 함수 호출과 비슷하지만 인자 사이를 쉼표가 아니라 공백으로 구분합니다.

| 줄 | 뜻 |
|---|---|
| `cmake_minimum_required(VERSION 3.20)` | 이 파일은 CMake 3.20 이상에서 동작하도록 썼다는 선언입니다. 더 낮은 버전의 CMake로 구성하면 오류를 내고 멈춥니다. 파일의 맨 첫 줄에 씁니다. |
| `project(Hello LANGUAGES CXX)` | 프로젝트 이름을 `Hello`로 정하고, 쓰는 언어가 C++임을 알립니다. `CXX`는 CMake에서 C++을 가리키는 이름입니다. 솔루션 파일 이름이 이 이름을 따릅니다. |
| `add_executable(hello main.cpp)` | `main.cpp`를 컴파일해 `hello`라는 실행 파일을 만들라는 명령입니다. |

`add_executable`이 만드는 `hello`처럼, CMake가 빌드해서 만들어 내는 결과물 하나를 **타깃**이라고 합니다. 실행 파일 하나가 타깃 하나이고, 25-11에서 만드는 라이브러리도 타깃입니다. 첫 번째 인자가 타깃 이름이고, 그 뒤가 컴파일할 소스 파일 목록입니다. Windows에서는 타깃 이름에 `.exe`가 붙어 `hello.exe`가 만들어집니다.

### 25-4 구성하기

`CMakeLists.txt`가 있는 폴더에서 다음 명령으로 구성합니다.

```text
C:\cpp\hello>cmake -S . -B build
-- Building for: Visual Studio 18 2026
-- Selecting Windows SDK version 10.0.26100.0 to target Windows 10.0.26300.
-- The CXX compiler identification is MSVC 19.51.36256.0
-- Detecting CXX compiler ABI info
-- Detecting CXX compiler ABI info - done
-- Check for working CXX compiler: C:/Program Files/Microsoft Visual Studio/18/Community/VC/Tools/MSVC/14.51.36231/bin/Hostx64/x64/cl.exe - skipped
-- Detecting CXX compile features
-- Detecting CXX compile features - done
-- Configuring done (3.7s)
-- Generating done (0.0s)
-- Build files have been written to: C:/cpp/hello/build
```

명령의 두 옵션은 폴더 두 개를 가리킵니다.

| 옵션 | 뜻 | 이 명령에서 |
|---|---|---|
| `-S` | 소스 폴더. `CMakeLists.txt`가 있는 폴더입니다. S는 source입니다. | `.`은 현재 폴더 `C:\cpp\hello` |
| `-B` | 빌드 폴더. 만들어진 파일이 들어갈 폴더입니다. B는 build입니다. 없으면 새로 만듭니다. | `build`는 `C:\cpp\hello\build` |

출력은 위에서부터 다음 순서로 읽습니다.

| 출력 줄 | 뜻 |
|---|---|
| `Building for: Visual Studio 18 2026` | 생성기를 따로 정하지 않았으므로 설치된 Visual Studio에 맞는 생성기를 골랐습니다. Visual Studio 2022가 설치된 컴퓨터에서는 `Visual Studio 17 2022`로 나옵니다. |
| `Selecting Windows SDK version ...` | Windows 프로그램을 만들 때 필요한 SDK 버전을 골랐습니다. |
| `The CXX compiler identification is MSVC 19.51...` | C++ 컴파일러로 MSVC를 찾았습니다. `cl`을 입력했을 때 나온 버전과 같습니다. |
| `Detecting ...` | 컴파일러가 어떤 기능을 지원하는지 시험해 봅니다. |
| `Configuring done` | `CMakeLists.txt`를 다 읽었습니다. 괄호 안은 걸린 시간입니다. |
| `Generating done` | 빌드 시스템 파일을 다 썼습니다. |
| `Build files have been written to: C:/cpp/hello/build` | 만든 파일이 들어 있는 폴더입니다. 구성이 성공했다는 마지막 확인입니다. |

CMake의 출력은 `Configuring`과 `Generating`을 나눠 보여 주지만, 이 과정에서는 둘을 합쳐 구성이라고 부릅니다. 구성은 처음 한 번만 하면 됩니다.

빌드 폴더에 무엇이 생겼는지 봅니다.

```text
C:\cpp\hello>dir /b build
ALL_BUILD.dir
ALL_BUILD.vcxproj
ALL_BUILD.vcxproj.filters
CMakeCache.txt
CMakeFiles
cmake_install.cmake
hello.dir
Hello.slnx
hello.vcxproj
hello.vcxproj.filters
ZERO_CHECK.dir
ZERO_CHECK.vcxproj
ZERO_CHECK.vcxproj.filters

C:\cpp\hello>dir /b
build
CMakeLists.txt
main.cpp
```

- `Hello.slnx`는 솔루션 파일입니다. `project(Hello ...)`의 이름을 따랐습니다. `.slnx`는 Visual Studio 2026이 쓰는 새 솔루션 형식이고, Visual Studio 2022 생성기에서는 `Hello.sln`이 만들어집니다.
- `hello.vcxproj`는 `hello` 타깃의 프로젝트 파일입니다. Visual Studio에서 새 프로젝트를 만들었을 때 생기던 파일과 같은 종류입니다. 이번에는 사람이 아니라 CMake가 썼습니다.
- `ALL_BUILD`는 모든 타깃을 한꺼번에 빌드하는 프로젝트이고, `ZERO_CHECK`는 빌드할 때마다 `CMakeLists.txt`가 바뀌었는지 확인하는 프로젝트입니다. 둘 다 CMake가 자동으로 넣습니다.
- `CMakeCache.txt`는 구성할 때 고른 값을 기억하는 파일입니다. 25-15에서 다룹니다.
- 소스 폴더에는 `build` 폴더 하나만 늘었습니다. `main.cpp` 옆에 `.vcxproj`나 `.obj` 같은 파일이 섞이지 않습니다.

이렇게 소스 폴더와 빌드 폴더를 나누는 방식을 아웃 오브 소스 빌드라고 합니다. 빌드 결과를 모두 지우고 싶으면 `build` 폴더만 지우면 되고, 소스 파일은 건드리지 않습니다. 파일 탐색기로 `C:\cpp\hello`를 열어 보면 `build` 폴더 하나와 사람이 쓴 파일 두 개만 보입니다.

### 25-5 빌드하고 실행하기

구성이 끝났으면 빌드합니다. `--build` 뒤에는 빌드 폴더를 적습니다.

```text
C:\cpp\hello>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/hello/CMakeLists.txt
  main.cpp
  hello.vcxproj -> C:\cpp\hello\build\Debug\hello.exe
  Building Custom Rule C:/cpp/hello/CMakeLists.txt
```

- `cmake --build`는 직접 컴파일하지 않고, 생성기에 맞는 빌드 도구를 대신 불러 줍니다. Visual Studio 생성기의 빌드 도구는 MSBuild이므로 첫 줄에 `msbuild 버전`이 나옵니다. Visual Studio에서 `Ctrl + F5`를 누를 때 내부에서 일하는 것도 MSBuild입니다.
- `Checking Build System`은 `ZERO_CHECK`가 `CMakeLists.txt`의 변경 여부를 확인한 줄입니다.
- `main.cpp`는 이 파일을 컴파일했다는 뜻입니다.
- `hello.vcxproj -> C:\cpp\hello\build\Debug\hello.exe`는 링크까지 끝나 실행 파일이 만들어진 위치입니다.

실행 파일은 `build` 바로 아래가 아니라 구성 이름의 폴더인 `build\Debug`에 생깁니다. 구성을 따로 고르지 않으면 Debug로 빌드됩니다.

```text
C:\cpp\hello>dir /b build\Debug
hello.exe
hello.pdb

C:\cpp\hello>build\Debug\hello.exe
Hello, CMake!
```

`hello.pdb`는 디버깅에 쓰는 정보 파일입니다. Visual Studio 디버거가 이 파일을 읽습니다.

아무것도 바꾸지 않고 한 번 더 빌드하면 컴파일하는 줄이 없습니다.

```text
C:\cpp\hello>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  hello.vcxproj -> C:\cpp\hello\build\Debug\hello.exe
```

MSBuild는 소스 파일과 만들어 둔 `.obj` 파일의 수정 시간을 비교해, 바뀐 파일만 다시 컴파일합니다. `main.cpp`에 한 줄을 더해 저장하고 빌드합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "Hello, CMake!" << endl;
    cout << "Arin HP 120/120" << endl;
    return 0;
}
```

```text
C:\cpp\hello>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  main.cpp
  hello.vcxproj -> C:\cpp\hello\build\Debug\hello.exe

C:\cpp\hello>build\Debug\hello.exe
Hello, CMake!
Arin HP 120/120
```

`main.cpp`가 바뀌었으므로 다시 컴파일되었습니다. 코드를 고칠 때마다 다시 할 일은 `cmake --build build`와 실행 두 가지입니다. 구성은 다시 하지 않아도 됩니다.

#### 한글이 깨질 때

이번에는 한글 문장을 출력하는 줄을 더합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "Hello, CMake!" << endl;
    cout << "Arin HP 120/120" << endl;
    cout << "모험을 시작합니다." << endl;
    return 0;
}
```

```text
C:\cpp\hello>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  main.cpp
C:\cpp\hello\main.cpp(1,1): warning C4819: 현재 코드 페이지(949)에서 표시할 수 없는 문자가 파일에 들어 있습니다. 데이터가 손실되지 않게 하려면 해당 파일을 유니코드 형식으로 저장하십시오. [C:\cpp\hello\build\hello.vcxproj]
  hello.vcxproj -> C:\cpp\hello\build\Debug\hello.exe

C:\cpp\hello>build\Debug\hello.exe
Hello, CMake!
Arin HP 120/120
紐⑦뿕???쒖옉?⑸땲??
```

빌드는 되었지만 경고 C4819가 나오고 한글이 깨졌습니다.

- 메모장은 파일을 UTF-8이라는 형식으로 저장합니다. UTF-8에서 한글 한 글자는 3바이트입니다.
- 컴파일러는 파일에 형식 표시가 없으면 한국어 Windows의 기본 형식인 코드 페이지 949로 읽습니다. 949에서 한글 한 글자는 2바이트입니다.
- 3바이트짜리 글자를 2바이트씩 끊어 읽었으니 엉뚱한 글자가 되었습니다. C4819는 949로 읽을 수 없는 바이트가 있다는 경고입니다.

컴파일러에게 소스 파일을 UTF-8로 읽으라고 알려 주면 됩니다. `CMakeLists.txt`의 마지막에 한 줄을 더합니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Hello LANGUAGES CXX)
add_executable(hello main.cpp)
target_compile_options(hello PRIVATE /source-charset:utf-8)
```

`target_compile_options`는 타깃에 컴파일러 옵션을 더하는 명령이고, `/source-charset:utf-8`은 "소스 파일을 UTF-8로 읽어라"라는 `cl` 옵션입니다. 이 명령은 25-10에서 자세히 다룹니다.

```text
C:\cpp\hello>cmake --build build
CMake is re-running because C:/cpp/hello/build/CMakeFiles/generate.stamp is out-of-date.
  the file 'C:/cpp/hello/CMakeLists.txt'
  is newer than 'C:/cpp/hello/build/CMakeFiles/generate.stamp.depend'
  result='-1'
-- Selecting Windows SDK version 10.0.26100.0 to target Windows 10.0.26300.
-- Configuring done (0.0s)
-- Generating done (0.1s)
-- Build files have been written to: C:/cpp/hello/build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/hello/CMakeLists.txt
  main.cpp
  hello.vcxproj -> C:\cpp\hello\build\Debug\hello.exe
  Building Custom Rule C:/cpp/hello/CMakeLists.txt

C:\cpp\hello>build\Debug\hello.exe
Hello, CMake!
Arin HP 120/120
모험을 시작합니다.
```

- 첫 줄 `CMake is re-running because ...`는 `CMakeLists.txt`가 마지막 구성보다 새 파일이어서 CMake가 스스로 다시 구성했다는 뜻입니다. `CMakeLists.txt`를 고친 뒤에도 `cmake --build build`만 입력하면 됩니다.
- 경고가 사라지고 한글이 제대로 나왔습니다. 컴파일러는 UTF-8로 읽은 한글을 실행 파일 안에는 949 형식으로 넣으므로, Chapter 07에서 본 것처럼 한글 한 글자는 여전히 2바이트입니다.

`cl`에는 `/utf-8`이라는 옵션도 있습니다. 이 옵션은 실행 파일 안의 문자열까지 UTF-8로 넣기 때문에, 949 형식을 쓰는 한국어 Windows 콘솔에서는 출력이 다시 깨집니다. 이 과정에서는 `/source-charset:utf-8`을 씁니다.

### 25-6 Debug와 Release

Visual Studio에서 도구 모음의 「Debug」를 「Release」로 바꿔 빌드하던 것을 CMake에서는 `--config`로 합니다.

```text
C:\cpp\hello>cmake --build build --config Release
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/hello/CMakeLists.txt
  main.cpp
  hello.vcxproj -> C:\cpp\hello\build\Release\hello.exe
  Building Custom Rule C:/cpp/hello/CMakeLists.txt

C:\cpp\hello>dir /b build\Release
hello.exe

C:\cpp\hello>build\Release\hello.exe
Hello, CMake!
Arin HP 120/120
모험을 시작합니다.
```

- 다시 구성하지 않았는데 Release 빌드가 됐습니다. Visual Studio 생성기가 만든 프로젝트 하나에 Debug, Release, RelWithDebInfo, MinSizeRel 네 구성이 모두 들어 있기 때문입니다. 이런 생성기를 다중 구성 생성기라고 합니다.
- 결과는 `build\Release`에 생겼습니다. Debug 결과 `build\Debug\hello.exe`는 그대로 남아 있습니다.
- Release 폴더에는 `.pdb`가 없습니다. Release 구성은 기본으로 디버깅 정보를 만들지 않습니다.

| `--config` 값 | 최적화 | 디버깅 정보 | 쓰는 때 |
|---|---|---|---|
| `Debug` | 하지 않음 | 있음 | 개발하면서 디버거로 따라갈 때. `--config`를 생략하면 이것 |
| `Release` | 속도 위주 | 없음 | 배포하거나 속도를 잴 때 |
| `RelWithDebInfo` | 속도 위주 | 있음 | 최적화된 상태로 디버깅할 때 |
| `MinSizeRel` | 크기 위주 | 없음 | 파일 크기를 줄일 때 |

두 실행 파일의 크기를 비교합니다.

```text
C:\cpp\hello>dir build\Debug\hello.exe build\Release\hello.exe
 F 드라이브의 볼륨: SSD 1T
 볼륨 일련 번호: 522D-B887

 C:\cpp\hello\build\Debug 디렉터리

2026-12-02  오후 12:40            58,368 hello.exe
               1개 파일              58,368 바이트

 C:\cpp\hello\build\Release 디렉터리

2026-12-02  오후 12:40            12,800 hello.exe
               1개 파일              12,800 바이트
               0개 디렉터리  150,160,773,120 바이트 남음
```

같은 코드인데 Debug 결과가 4배 넘게 큽니다. Debug 구성은 디버깅을 돕는 검사 코드와 정보를 실행 파일에 함께 넣기 때문입니다.

속도 차이도 확인합니다. `C:\cpp\speed` 폴더에 다음 `main.cpp`를 만들고, `CMakeLists.txt`는 `hello`의 것에서 이름만 `Speed`와 `speed`로 바꿉니다. `clock()`은 C에서 쓰던 `<ctime>`의 함수로, 프로그램이 시작된 뒤 지난 시간을 돌려줍니다. `CLOCKS_PER_SEC`로 나누면 초 단위가 됩니다.

```cpp
#include <iostream>
#include <vector>
#include <ctime>
using namespace std;

int main()
{
    clock_t start = clock();

    vector<int> numbers;
    for (int i = 0; i < 10'000'000; i++)
    {
        numbers.push_back(i % 100);
    }

    long long sum = 0;
    for (int n : numbers)
    {
        sum += n;
    }

    clock_t end = clock();
    cout << "합계: " << sum << endl;
    cout << "걸린 시간: " << (end - start) * 1000 / CLOCKS_PER_SEC << "ms" << endl;
    return 0;
}
```

`cmake -S . -B build`로 구성한 뒤 Debug와 Release를 모두 빌드하고 차례로 실행합니다.

**실행 결과(한 예)**

```text
C:\cpp\speed>build\Debug\speed.exe
합계: 495000000
걸린 시간: 342ms

C:\cpp\speed>build\Release\speed.exe
합계: 495000000
걸린 시간: 27ms
```

합계는 같고 시간은 10배 넘게 차이 납니다. 걸린 시간은 컴퓨터와 실행할 때마다 달라지지만, Release가 훨씬 빠르다는 점은 같습니다. 속도를 재거나 완성된 프로그램을 나눠 줄 때는 Release로 빌드합니다.

인터넷의 CMake 설명에서 `-DCMAKE_BUILD_TYPE=Release`라는 옵션을 자주 볼 수 있습니다. `-D`는 구성할 때 변수 값을 정하는 옵션입니다. 이 옵션을 Visual Studio 생성기에 주면 어떻게 되는지 봅니다.

```text
C:\cpp\speed>cmake -S . -B build-rel -DCMAKE_BUILD_TYPE=Release
-- Building for: Visual Studio 18 2026
...
-- Configuring done (2.7s)
-- Generating done (0.0s)
CMake Warning:
  Manually-specified variables were not used by the project:

    CMAKE_BUILD_TYPE


-- Build files have been written to: C:/cpp/speed/build-rel

C:\cpp\speed>cmake --build build-rel
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/speed/CMakeLists.txt
  main.cpp
  speed.vcxproj -> C:\cpp\speed\build-rel\Debug\speed.exe
  Building Custom Rule C:/cpp/speed/CMakeLists.txt
```

- `CMAKE_BUILD_TYPE` 변수를 쓰지 않았다는 경고가 나옵니다.
- 빌드 결과는 `build-rel\Debug`에 생겼습니다. Release로 빌드되지 않았습니다.

Visual Studio 생성기는 구성을 빌드할 때 `--config`로 고릅니다. `CMAKE_BUILD_TYPE`은 구성 하나만 담는 생성기에서 쓰는 변수이며 25-13에서 씁니다.

### 25-7 C++ 표준 정하기

Visual Studio의 새 프로젝트는 C++14로 컴파일하므로 Chapter 01에서 속성 창을 열어 C++17로 바꿨습니다. CMake가 만든 프로젝트도 따로 정하지 않으면 컴파일러의 기본 표준을 씁니다. `C:\cpp\std17` 폴더에 C++17 문법인 초기화 구문이 있는 `if`를 쓴 프로그램을 만듭니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    if (int gold = 500; gold >= 300)
    {
        cout << "Sword를 살 수 있습니다. 골드 " << gold << endl;
    }
    return 0;
}
```

`CMakeLists.txt`는 지금까지와 같은 네 줄입니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Std17 LANGUAGES CXX)
add_executable(std17 main.cpp)
target_compile_options(std17 PRIVATE /source-charset:utf-8)
```

구성한 뒤 빌드하면 오류가 납니다.

```text
C:\cpp\std17>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  main.cpp
C:\cpp\std17\main.cpp(6,23): error C2429: 언어 기능 'if/switch의 init-statements'에 컴파일러 플래그 '/std:c++17'이(가) 필요합니다. [C:\cpp\std17\build\std17.vcxproj]

C:\cpp\std17>findstr LanguageStandard build\std17.vcxproj

```

- C2429는 이 문법에 C++17이 필요하다는 오류입니다. 구조적 바인딩 `auto [x, y]` 같은 다른 C++17 문법도 같은 오류를 냅니다.
- 프로젝트 파일에서 언어 표준을 적는 `LanguageStandard`를 찾아도 아무 줄도 나오지 않습니다. 표준을 정하지 않았으므로 컴파일러의 기본값인 C++14로 컴파일했습니다.

`project` 줄과 `add_executable` 줄 사이에 세 줄을 넣습니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Std17 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(std17 main.cpp)
target_compile_options(std17 PRIVATE /source-charset:utf-8)
```

`set(변수 값)`은 CMake 변수에 값을 넣는 명령입니다.

| 줄 | 뜻 |
|---|---|
| `set(CMAKE_CXX_STANDARD 17)` | 이 뒤에 만드는 타깃은 C++17로 컴파일합니다. |
| `set(CMAKE_CXX_STANDARD_REQUIRED ON)` | 컴파일러가 C++17을 지원하지 않으면 더 낮은 표준으로 넘어가지 않고 구성 단계에서 오류를 냅니다. |
| `set(CMAKE_CXX_EXTENSIONS OFF)` | 컴파일러마다 따로 붙인 확장 문법을 끄고 표준 C++만 씁니다. MSVC에서는 차이가 없지만 다른 컴파일러에서 같은 코드가 다르게 컴파일되는 일을 막습니다. |

세 줄은 반드시 `add_executable`보다 위에 씁니다. 타깃은 만들어지는 순간의 변수 값을 가져가므로, 아래에 쓰면 이미 만들어진 타깃에는 적용되지 않습니다.

```text
C:\cpp\std17>cmake --build build
CMake is re-running because C:/cpp/std17/build/CMakeFiles/generate.stamp is out-of-date.
...
  main.cpp
  std17.vcxproj -> C:\cpp\std17\build\Debug\std17.exe
  Building Custom Rule C:/cpp/std17/CMakeLists.txt

C:\cpp\std17>build\Debug\std17.exe
Sword를 살 수 있습니다. 골드 500

C:\cpp\std17>findstr LanguageStandard build\std17.vcxproj
      <LanguageStandard>stdcpp17</LanguageStandard>
      <LanguageStandard>stdcpp17</LanguageStandard>
      <LanguageStandard>stdcpp17</LanguageStandard>
      <LanguageStandard>stdcpp17</LanguageStandard>
```

빌드가 성공하고, 프로젝트 파일의 네 구성에 모두 `stdcpp17`이 들어갔습니다. Chapter 01에서 속성 창의 「C++ 언어 표준」을 「ISO C++17 표준(/std:c++17)」으로 바꾼 것과 같은 결과입니다. 이제 이 설정은 `CMakeLists.txt`에 글로 남아, 이 폴더를 받은 사람은 누구나 같은 표준으로 빌드합니다. 이후 이 장의 모든 `CMakeLists.txt`에는 이 세 줄이 들어갑니다.

### 25-8 소스 파일 여러 개

Chapter 24에서 한 것처럼 클래스마다 `.h`와 `.cpp`로 나눈 `Player`와 `Monster` 프로젝트를 CMake로 빌드합니다. `C:\cpp\game` 폴더에 소스 파일을 `src` 폴더로 모읍니다.

```text
C:\cpp\game
├─ CMakeLists.txt
└─ src
   ├─ main.cpp
   ├─ Player.h
   ├─ Player.cpp
   ├─ Monster.h
   └─ Monster.cpp
```

```cpp
// src/Player.h
#pragma once
#include <string>

namespace game
{
    class Monster;

    class Player
    {
    public:
        Player(const std::string& name, int hp, int attack);

        const std::string& GetName() const;
        bool IsAlive() const;
        void TakeDamage(int amount);
        void Heal(int amount);
        void Attack(Monster& target) const;
        void PrintStatus() const;

    private:
        std::string m_name;
        int m_hp;
        int m_maxHp;
        int m_attack;
    };
}
```

```cpp
// src/Player.cpp
#include "Player.h"
#include "Monster.h"
#include <iostream>
using namespace std;

namespace game
{
    Player::Player(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    const string& Player::GetName() const
    {
        return m_name;
    }

    bool Player::IsAlive() const
    {
        return m_hp > 0;
    }

    void Player::TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void Player::Heal(int amount)
    {
        m_hp = m_maxHp;
    }

    void Player::Attack(Monster& target) const
    {
        cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

    void Player::PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
}
```

`Monster.h`와 `Monster.cpp`는 `Player`와 같은 모양입니다. `Heal`이 없고, `Attack`이 `Player&`를 받습니다.

```cpp
// src/Monster.h
#pragma once
#include <string>

namespace game
{
    class Player;

    class Monster
    {
    public:
        Monster(const std::string& name, int hp, int attack);

        const std::string& GetName() const;
        bool IsAlive() const;
        void TakeDamage(int amount);
        void Attack(Player& target) const;
        void PrintStatus() const;

    private:
        std::string m_name;
        int m_hp;
        int m_maxHp;
        int m_attack;
    };
}
```

```cpp
// src/Monster.cpp
#include "Monster.h"
#include "Player.h"
#include <iostream>
using namespace std;

namespace game
{
    Monster::Monster(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    const string& Monster::GetName() const
    {
        return m_name;
    }

    bool Monster::IsAlive() const
    {
        return m_hp > 0;
    }

    void Monster::TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void Monster::Attack(Player& target) const
    {
        cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

    void Monster::PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
}
```

```cpp
// src/main.cpp
#include "Player.h"
#include "Monster.h"
#include <iostream>
using namespace std;

int main()
{
    game::Player arin("Arin", 120, 15);
    game::Monster slime("Slime", 30, 5);

    int turn = 1;
    while (arin.IsAlive() && slime.IsAlive())
    {
        cout << "[턴 " << turn << "]" << endl;
        arin.Attack(slime);
        if (slime.IsAlive())
        {
            slime.Attack(arin);
        }
        turn++;
    }

    arin.Heal(3);
    arin.PrintStatus();
    slime.PrintStatus();
    return 0;
}
```

`add_executable`에는 컴파일할 `.cpp` 파일을 모두 나열합니다. 경로는 `CMakeLists.txt`가 있는 폴더를 기준으로 적고, 폴더 구분은 `/`로 씁니다. 처음에는 `Monster.cpp`를 빠뜨려 봅니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Game LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(game src/main.cpp src/Player.cpp)
target_compile_options(game PRIVATE /source-charset:utf-8)
```

```text
C:\cpp\game>cmake -S . -B build
...
-- Build files have been written to: C:/cpp/game/build

C:\cpp\game>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/game/CMakeLists.txt
  main.cpp
  Player.cpp
  코드를 생성하고 있습니다...
main.obj : error LNK2019: "public: __cdecl game::Monster::Monster(class std::basic_string<char,struct std::char_traits<char>,class std::allocator<char> > const &,int,int)" (??0Monster@game@@QEAA@AEBV?$basic_string@DU?$char_traits@D@std@@V?$allocator@D@2@@std@@HH@Z)main 함수에서 참조되는 확인할 수 없는 외부 기호 [C:\cpp\game\build\game.vcxproj]
main.obj : error LNK2019: "public: bool __cdecl game::Monster::IsAlive(void)const " (?IsAlive@Monster@game@@QEBA_NXZ)main 함수에서 참조되는 확인할 수 없는 외부 기호 [C:\cpp\game\build\game.vcxproj]
...
C:\cpp\game\build\Debug\game.exe : fatal error LNK1120: 6개의 확인할 수 없는 외부 참조입니다. [C:\cpp\game\build\game.vcxproj]
```

- 컴파일은 `main.cpp`, `Player.cpp` 두 파일만 했습니다. `Monster.cpp`는 목록에 없으므로 컴파일되지 않았습니다.
- 링크 단계에서 `Monster`의 생성자, `IsAlive` 같은 함수의 정의를 찾지 못해 LNK2019가 났습니다. Chapter 24의 24-16에서 LNK2019의 원인으로 꼽은 `.cpp` 파일이 프로젝트에 없는 경우입니다. Visual Studio에서는 솔루션 탐색기에서 파일을 추가했지만, CMake에서는 `add_executable`의 목록에 이름을 더합니다.

```cmake
add_executable(game src/main.cpp src/Player.cpp src/Monster.cpp)
```

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
  1>Checking Build System
  Building Custom Rule C:/cpp/game/CMakeLists.txt
  Monster.cpp
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe
  Building Custom Rule C:/cpp/game/CMakeLists.txt

C:\cpp\game>build\Debug\game.exe
[턴 1]
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
[턴 2]
Arin의 공격! Slime에게 15 피해
Arin HP 120/120
Slime HP 0/30
```

- `CMakeLists.txt`를 고쳤으므로 CMake가 스스로 다시 구성했습니다.
- 이번에는 새로 들어온 `Monster.cpp`만 컴파일했습니다. `main.cpp`와 `Player.cpp`는 바뀌지 않았으니 전에 만든 `.obj`를 그대로 링크합니다.
- 헤더 파일은 목록에 적지 않았습니다. 헤더는 `#include`로 `.cpp` 안에 들어가서 함께 컴파일되므로, 컴파일할 파일 목록에는 `.cpp`만 있으면 됩니다.

CMake에는 `file(GLOB ...)`처럼 폴더 안의 `.cpp`를 자동으로 모으는 명령도 있습니다. 그러나 이렇게 모은 목록은 구성할 때 한 번만 만들어집니다. 새 `.cpp` 파일을 추가해도 `CMakeLists.txt`가 바뀌지 않았으니 CMake가 다시 구성하지 않고, 새 파일은 빌드에서 빠집니다. 파일 이름을 직접 나열하면 파일을 추가하는 순간 `CMakeLists.txt`도 바뀌므로 이런 일이 없고, 어떤 파일이 빌드에 들어가는지 글로 보입니다. CMake 공식 문서도 소스 파일을 직접 나열하라고 권합니다.

### 25-9 헤더 폴더 지정

프로젝트가 커지면 헤더 파일을 `include` 폴더로 따로 모읍니다. 다른 프로젝트에 보여 줄 선언은 `include`에, 구현은 `src`에 둡니다. `include` 안에 프로젝트 이름의 폴더를 하나 더 두고 헤더를 그 안에 넣습니다.

```text
C:\cpp\game
├─ CMakeLists.txt
├─ include
│  └─ game
│     ├─ Player.h
│     └─ Monster.h
└─ src
   ├─ main.cpp
   ├─ Player.cpp
   └─ Monster.cpp
```

`.cpp` 파일의 `#include`도 폴더 이름을 넣어 바꿉니다.

```cpp
#include "game/Player.h"
#include "game/Monster.h"
```

이 상태로 빌드하면 헤더를 찾지 못합니다.

```text
C:\cpp\game>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  Monster.cpp
  Player.cpp
  main.cpp
C:\cpp\game\src\Monster.cpp(2,10): error C1083: 포함 파일을 열 수 없습니다. 'game/Monster.h': No such file or directory [C:\cpp\game\build\game.vcxproj]
C:\cpp\game\src\Player.cpp(2,10): error C1083: 포함 파일을 열 수 없습니다. 'game/Player.h': No such file or directory [C:\cpp\game\build\game.vcxproj]
C:\cpp\game\src\main.cpp(2,10): error C1083: 포함 파일을 열 수 없습니다. 'game/Player.h': No such file or directory [C:\cpp\game\build\game.vcxproj]
  코드를 생성하고 있습니다...
```

`#include "..."`는 먼저 그 `.cpp`가 있는 `src` 폴더에서 `game/Player.h`를 찾습니다. `src\game\Player.h`는 없으므로 C1083이 났습니다. Chapter 24의 24-15에서는 프로젝트 속성의 「추가 포함 디렉터리」에 `$(ProjectDir)include`를 넣어 해결했습니다. CMake에서는 `target_include_directories`를 씁니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Game LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(game src/main.cpp src/Player.cpp src/Monster.cpp)
target_include_directories(game PRIVATE include)
target_compile_options(game PRIVATE /source-charset:utf-8)
```

`target_include_directories(타깃 PRIVATE 폴더)`는 그 타깃을 컴파일할 때 헤더를 찾을 폴더를 더합니다. 폴더 경로는 `CMakeLists.txt`가 있는 폴더 기준입니다. `PRIVATE`은 이 설정을 `game` 타깃에만 적용한다는 뜻이며 25-11에서 다른 값과 비교합니다. `target_`으로 시작하는 명령은 모두 첫 번째 인자로 타깃 이름을 받으므로 `add_executable`보다 아래에 씁니다.

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
  main.cpp
  Player.cpp
  Monster.cpp
  코드를 생성하고 있습니다...
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe

C:\cpp\game>findstr AdditionalIncludeDirectories build\game.vcxproj
      <AdditionalIncludeDirectories>C:\cpp\game\include;%(AdditionalIncludeDirectories)</AdditionalIncludeDirectories>
      <AdditionalIncludeDirectories>C:\cpp\game\include;%(AdditionalIncludeDirectories)</AdditionalIncludeDirectories>
...
```

이제 `C:\cpp\game\include` 아래에서 `game/Player.h`를 찾으므로 세 파일이 모두 컴파일됩니다. 프로젝트 파일을 보면 CMake가 이 폴더를 「추가 포함 디렉터리」에 해당하는 `AdditionalIncludeDirectories` 항목에 넣었습니다. 실행 결과는 25-8과 같습니다.

`#include "Player.h"`가 아니라 `#include "game/Player.h"`로 쓰는 것은 헤더 이름이 겹치지 않게 하려는 것입니다. 25-11에서 `engine` 라이브러리를 더하면 `#include "engine/Log.h"`처럼 어느 쪽 헤더인지 경로만 보고 알 수 있습니다.

### 25-10 컴파일 옵션과 매크로

Visual Studio 프로젝트 속성의 「경고 수준」과 「전처리기 정의」도 `CMakeLists.txt`에 적습니다.

| 할 일 | Visual Studio 속성 | CMake 명령 |
|---|---|---|
| 컴파일러 옵션 더하기 | C/C++ → 명령줄 → 추가 옵션, 경고 수준 | `target_compile_options(타깃 PRIVATE 옵션...)` |
| 매크로 정의 | C/C++ → 전처리기 → 전처리기 정의 | `target_compile_definitions(타깃 PRIVATE 이름=값...)` |

`main.cpp`의 `main` 첫 줄에서 게임 버전을 출력하도록 한 줄을 더합니다. 이 줄은 파일의 9번째 줄이 됩니다. `GAME_VERSION`은 어떤 파일에서도 `#define`하지 않았습니다.

```cpp
int main()
{
    cout << "게임 버전 " << GAME_VERSION << endl;

    game::Player arin("Arin", 120, 15);
    ...
}
```

`CMakeLists.txt`의 마지막 부분을 다음과 같이 바꿉니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Game LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(game src/main.cpp src/Player.cpp src/Monster.cpp)
target_include_directories(game PRIVATE include)
target_compile_definitions(game PRIVATE GAME_VERSION="1.0")

if (MSVC)
    target_compile_options(game PRIVATE /W4 /source-charset:utf-8)
endif()
```

- `target_compile_definitions(game PRIVATE GAME_VERSION="1.0")`는 `game`의 모든 소스 파일 맨 위에 `#define GAME_VERSION "1.0"`을 적은 것과 같습니다. 값 없이 `CHEAT_MODE`처럼 이름만 쓰면 `#define CHEAT_MODE`가 되어 `#ifdef CHEAT_MODE`로 검사할 수 있습니다.
- `/W4`는 경고 수준 4입니다. Visual Studio 새 프로젝트의 기본값인 `/W3`보다 경고를 더 많이 보여 줍니다. CMake가 만든 프로젝트는 경고 수준을 적지 않으면 `/W3`보다 낮은 수준으로 컴파일하므로, `/W3`에서 보이던 C4244 같은 경고도 나오지 않습니다. 경고 수준은 꼭 직접 적습니다.
- `if (MSVC)`와 `endif()` 사이의 줄은 컴파일러가 MSVC일 때만 적용됩니다. `MSVC`는 컴파일러가 MSVC이면 참이 되는 CMake 변수입니다. `/W4`와 `/source-charset:utf-8`은 `cl`의 옵션이라 다른 컴파일러는 알아듣지 못하므로 이렇게 감쌉니다.
- 한 명령에 옵션을 여러 개 적을 때는 공백으로 구분합니다.

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
  main.cpp
  Player.cpp
C:\cpp\game\src\Player.cpp(33,27): warning C4100: 'amount': 참조되지 않은 매개 변수 [C:\cpp\game\build\game.vcxproj]
  Monster.cpp
  코드를 생성하고 있습니다...
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe

C:\cpp\game>build\Debug\game.exe
게임 버전 1.0
[턴 1]
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
[턴 2]
Arin의 공격! Slime에게 15 피해
Arin HP 120/120
Slime HP 0/30
```

- 첫 줄에 `게임 버전 1.0`이 나왔습니다. `GAME_VERSION`이 `CMakeLists.txt`에서 정의되었습니다.
- `/W4`에서 새 경고 C4100이 나왔습니다. `Player.cpp` 33번째 줄의 `Heal`이 매개변수 `amount`를 받기만 하고 쓰지 않는다는 경고입니다. 실제로 `Heal(3)`을 불렀는데 HP가 115에서 3만큼이 아니라 최대값 120까지 찼습니다. `/W3`에서는 보이지 않던 버그를 `/W4`가 찾아 주었습니다.

`Heal`을 고칩니다.

```cpp
    void Player::Heal(int amount)
    {
        m_hp += amount;
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
        }
    }
```

```text
C:\cpp\game>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  Player.cpp
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe

C:\cpp\game>build\Debug\game.exe
게임 버전 1.0
[턴 1]
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
[턴 2]
Arin의 공격! Slime에게 15 피해
Arin HP 118/120
Slime HP 0/30
```

- 바뀐 `Player.cpp` 하나만 다시 컴파일했고 경고가 사라졌습니다.
- HP가 115에 3을 더한 118이 되었습니다.

### 25-11 라이브러리 타깃

여러 실행 파일이 같은 코드를 쓸 때가 있습니다. 게임 본체 `game`과, 개발 중에 주사위 결과를 확인하는 작은 도구 `tool`이 둘 다 난수와 로그 출력 함수를 쓴다고 합시다. 같은 `.cpp`를 두 `add_executable`에 모두 적으면 같은 파일을 두 번 컴파일합니다.

이럴 때 공통 코드를 **정적 라이브러리**로 묶습니다. 정적 라이브러리는 여러 `.obj` 파일을 하나로 묶은 `.lib` 파일이고, 실행 파일을 링크할 때 필요한 부분이 실행 파일 안으로 복사됩니다. 실행 파일과 달리 `main`이 없어서 혼자 실행할 수 없습니다.

공통 코드를 `engine` 네임스페이스에 둡니다.

```text
C:\cpp\game
├─ CMakeLists.txt
├─ include
│  ├─ engine
│  │  ├─ Log.h
│  │  └─ Random.h
│  └─ game
│     ├─ Player.h
│     └─ Monster.h
└─ src
   ├─ engine
   │  ├─ Log.cpp
   │  └─ Random.cpp
   ├─ main.cpp
   ├─ Player.cpp
   ├─ Monster.cpp
   └─ tool.cpp
```

```cpp
// include/engine/Log.h
#pragma once
#include <string>

namespace engine
{
    void Log(const std::string& message);
}
```

```cpp
// src/engine/Log.cpp
#include "engine/Log.h"
#include <iostream>

namespace engine
{
    void Log(const std::string& message)
    {
        std::cout << "[LOG] " << message << std::endl;
    }
}
```

```cpp
// include/engine/Random.h
#pragma once

namespace engine
{
    void SetSeed(unsigned int seed);
    int RandomInt(int min, int max);
}
```

```cpp
// src/engine/Random.cpp
#include "engine/Random.h"
#include <random>

namespace engine
{
    namespace
    {
        std::mt19937 s_generator(12345);
    }

    void SetSeed(unsigned int seed)
    {
        s_generator.seed(seed);
    }

    int RandomInt(int min, int max)
    {
        std::uniform_int_distribution<int> dist(min, max);
        return dist(s_generator);
    }
}
```

`tool.cpp`는 시드를 7로 정하고 주사위를 다섯 번 굴립니다.

```cpp
// src/tool.cpp
#include "engine/Random.h"
#include "engine/Log.h"
#include <iostream>
using namespace std;

int main()
{
    engine::SetSeed(7);
    engine::Log("주사위를 5번 굴립니다");

    for (int i = 1; i <= 5; i++)
    {
        cout << i << "번째: " << engine::RandomInt(1, 6) << endl;
    }
    return 0;
}
```

`main.cpp`에는 `#include "engine/Log.h"`를 더하고, 전투 앞뒤에 로그를 남깁니다.

```cpp
    engine::Log("전투 시작");
    game::Player arin("Arin", 120, 15);
    ...
    engine::Log("전투 종료");

    arin.Heal(3);
```

`CMakeLists.txt`에 라이브러리 타깃과 두 번째 실행 파일을 더합니다. 처음에는 라이브러리의 포함 폴더를 `PRIVATE`으로 적어 봅니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Game LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(engine STATIC src/engine/Random.cpp src/engine/Log.cpp)
target_include_directories(engine PRIVATE include)

add_executable(game src/main.cpp src/Player.cpp src/Monster.cpp)
target_include_directories(game PRIVATE include)
target_compile_definitions(game PRIVATE GAME_VERSION="1.0")
target_link_libraries(game PRIVATE engine)

add_executable(tool src/tool.cpp)
target_link_libraries(tool PRIVATE engine)

if (MSVC)
    target_compile_options(engine PRIVATE /W4 /source-charset:utf-8)
    target_compile_options(game PRIVATE /W4 /source-charset:utf-8)
    target_compile_options(tool PRIVATE /W4 /source-charset:utf-8)
endif()
```

| 명령 | 뜻 |
|---|---|
| `add_library(engine STATIC 소스...)` | 소스 파일들을 컴파일해 `engine`이라는 정적 라이브러리 타깃을 만듭니다. Windows에서는 `engine.lib` 파일이 됩니다. |
| `target_link_libraries(game PRIVATE engine)` | `game`을 링크할 때 `engine` 라이브러리를 함께 링크합니다. Visual Studio 속성의 「추가 종속성」에 `.lib`를 넣던 일입니다. CMake는 `engine`을 먼저 빌드하는 순서도 알아서 맞춥니다. |

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
  Building Custom Rule C:/cpp/game/CMakeLists.txt
  Random.cpp
  Log.cpp
  코드를 생성하고 있습니다...
  engine.vcxproj -> C:\cpp\game\build\Debug\engine.lib
  main.cpp
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe
  Building Custom Rule C:/cpp/game/CMakeLists.txt
  tool.cpp
C:\cpp\game\src\tool.cpp(2,10): error C1083: 포함 파일을 열 수 없습니다. 'engine/Random.h': No such file or directory [C:\cpp\game\build\tool.vcxproj]
```

- `engine.lib`가 먼저 만들어지고 `game.exe`도 만들어졌습니다. `game`은 자기 포함 폴더로 `include`를 가지고 있어서 `engine/Log.h`를 찾았습니다.
- `tool`은 포함 폴더를 따로 적지 않았으므로 `engine/Random.h`를 찾지 못했습니다. `engine`의 포함 폴더가 `PRIVATE`이라 `engine` 자신을 컴파일할 때만 쓰였기 때문입니다.

라이브러리를 쓰는 쪽은 그 라이브러리의 헤더가 필요합니다. 포함 폴더를 `PUBLIC`으로 바꾸면, 이 라이브러리를 링크하는 타깃에도 같은 폴더가 전달됩니다.

```cmake
target_include_directories(engine PUBLIC include)
```

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
  engine.vcxproj -> C:\cpp\game\build\Debug\engine.lib
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe
  tool.cpp
  tool.vcxproj -> C:\cpp\game\build\Debug\tool.exe

C:\cpp\game>dir /b build\Debug
engine.lib
engine.pdb
game.exe
game.pdb
tool.exe
tool.pdb

C:\cpp\game>build\Debug\game.exe
게임 버전 1.0
[LOG] 전투 시작
[턴 1]
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
[턴 2]
Arin의 공격! Slime에게 15 피해
[LOG] 전투 종료
Arin HP 118/120
Slime HP 0/30

C:\cpp\game>build\Debug\tool.exe
[LOG] 주사위를 5번 굴립니다
1번째: 1
2번째: 2
3번째: 5
4번째: 2
5번째: 3
```

- `tool`에는 포함 폴더를 적지 않았지만, `engine`을 링크하면서 `engine`의 `PUBLIC` 포함 폴더를 받아 컴파일되었습니다.
- `Random.cpp`와 `Log.cpp`는 한 번만 컴파일되어 `engine.lib`가 되었고, `game.exe`와 `tool.exe`가 둘 다 이 라이브러리를 링크했습니다.
- `tool`은 시드를 7로 고정했으므로 몇 번을 실행해도 같은 다섯 수가 나옵니다.

| 키워드 | 그 타깃을 컴파일할 때 | 그 타깃을 링크하는 쪽에 전달 |
|---|---|---|
| `PRIVATE` | 적용 | 전달하지 않음 |
| `PUBLIC` | 적용 | 전달 |

정리하면, 라이브러리의 헤더가 쓰는 쪽에도 필요하면 `PUBLIC`, 라이브러리 안에서만 쓰면 `PRIVATE`입니다. 실행 파일은 그것을 링크하는 타깃이 없으므로 보통 `PRIVATE`을 씁니다.

### 25-12 하위 폴더의 `CMakeLists.txt`

라이브러리가 커지면 그 라이브러리의 파일과 빌드 설명을 한 폴더에 모읍니다. `engine` 폴더를 만들고 `engine`의 헤더와 소스를 옮깁니다.

```text
C:\cpp\game>mkdir engine\include engine\src

C:\cpp\game>move include\engine engine\include\
        1개의 디렉터리를 이동했습니다.

C:\cpp\game>move src\engine\*.cpp engine\src\
C:\cpp\game\src\engine\Log.cpp
C:\cpp\game\src\engine\Random.cpp
        2개 파일을 이동했습니다.

C:\cpp\game>rmdir src\engine

```

`engine` 폴더 안에 라이브러리 전용 `CMakeLists.txt`를 만듭니다. 이 파일 안의 경로는 이 파일이 있는 `engine` 폴더를 기준으로 합니다.

```cmake
# engine/CMakeLists.txt
add_library(engine STATIC src/Random.cpp src/Log.cpp)
target_include_directories(engine PUBLIC include)

if (MSVC)
    target_compile_options(engine PRIVATE /W4 /source-charset:utf-8)
endif()
```

`#`으로 시작하는 줄은 CMake의 주석입니다. 맨 위의 `CMakeLists.txt`에서는 `engine`에 관한 줄을 지우고 `add_subdirectory(engine)` 한 줄을 넣습니다.

```cmake
# CMakeLists.txt
cmake_minimum_required(VERSION 3.20)
project(Game LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_subdirectory(engine)

add_executable(game src/main.cpp src/Player.cpp src/Monster.cpp)
target_include_directories(game PRIVATE include)
target_compile_definitions(game PRIVATE GAME_VERSION="1.0")
target_link_libraries(game PRIVATE engine)

add_executable(tool src/tool.cpp)
target_link_libraries(tool PRIVATE engine)

if (MSVC)
    target_compile_options(game PRIVATE /W4 /source-charset:utf-8)
    target_compile_options(tool PRIVATE /W4 /source-charset:utf-8)
endif()
```

- `add_subdirectory(engine)`은 `engine` 폴더의 `CMakeLists.txt`를 읽어 그 안의 명령을 실행합니다. 거기서 만든 `engine` 타깃은 맨 위 파일에서도 이름으로 쓸 수 있습니다.
- `cmake_minimum_required`, `project`, C++ 표준 설정은 맨 위 파일에만 씁니다. `set`으로 정한 변수는 `add_subdirectory`로 읽는 하위 폴더에도 그대로 적용되므로, `engine`도 C++17로 컴파일됩니다.
- `add_subdirectory`는 `engine` 타깃을 쓰는 `target_link_libraries`보다 위에 둡니다.

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
  1>Checking Build System
  Building Custom Rule C:/cpp/game/engine/CMakeLists.txt
  Random.cpp
  Log.cpp
  코드를 생성하고 있습니다...
  engine.vcxproj -> C:\cpp\game\build\engine\Debug\engine.lib
  main.cpp
  Player.cpp
  Monster.cpp
  코드를 생성하고 있습니다...
  game.vcxproj -> C:\cpp\game\build\Debug\game.exe
  tool.cpp
  tool.vcxproj -> C:\cpp\game\build\Debug\tool.exe

C:\cpp\game>dir /b build\engine\Debug
engine.lib
engine.pdb
```

- 빌드 폴더에도 소스와 같은 모양으로 `build\engine` 폴더가 생기고, `engine.lib`는 그 아래 `Debug`에 생깁니다.
- `game.exe`와 `tool.exe`의 위치와 실행 결과는 25-11과 같습니다.

최종 폴더 구조는 다음과 같습니다. 라이브러리는 자기 폴더 안에서 완결되고, 맨 위 `CMakeLists.txt`는 실행 파일 두 개와 `add_subdirectory` 한 줄만 다룹니다.

```text
C:\cpp\game
├─ CMakeLists.txt          프로젝트 설정, game, tool
├─ engine
│  ├─ CMakeLists.txt       engine 라이브러리
│  ├─ include
│  │  └─ engine
│  │     ├─ Log.h
│  │     └─ Random.h
│  └─ src
│     ├─ Log.cpp
│     └─ Random.cpp
├─ include
│  └─ game
│     ├─ Monster.h
│     └─ Player.h
└─ src
   ├─ main.cpp
   ├─ Monster.cpp
   ├─ Player.cpp
   └─ tool.cpp
```

### 25-13 다른 생성기

생성기를 바꾸면 같은 `CMakeLists.txt`에서 다른 빌드 도구용 파일이 만들어집니다. **Ninja**는 빌드 속도에 집중한 작은 빌드 도구이고, Visual Studio에 함께 설치되어 있어 「x64 Native Tools Command Prompt for VS」에서 바로 쓸 수 있습니다. 생성기는 구성할 때 `-G`로 고릅니다.

```text
C:\cpp\game>cmake -S . -B build-ninja -G Ninja -DCMAKE_BUILD_TYPE=Release
-- The CXX compiler identification is MSVC 19.51.36256.0
-- Detecting CXX compiler ABI info
-- Detecting CXX compiler ABI info - done
-- Check for working CXX compiler: C:/Program Files/Microsoft Visual Studio/18/Community/VC/Tools/MSVC/14.51.36231/bin/Hostx64/x64/cl.exe - skipped
-- Detecting CXX compile features
-- Detecting CXX compile features - done
-- Configuring done (0.9s)
-- Generating done (0.0s)
-- Build files have been written to: C:/cpp/game/build-ninja
```

- 빌드 폴더를 `build-ninja`로 따로 정했습니다. `build`는 이미 Visual Studio 생성기로 구성한 폴더라 같이 쓸 수 없습니다. 이유는 25-15에서 봅니다.
- `Building for:` 줄이 없습니다. `-G`로 생성기를 직접 골랐기 때문입니다.
- Ninja 생성기는 빌드 폴더 하나에 구성 하나만 담는 단일 구성 생성기입니다. 그래서 어떤 구성으로 빌드할지 `-DCMAKE_BUILD_TYPE=Release`로 구성할 때 정합니다. 이번에는 사용하지 않았다는 경고가 나오지 않습니다.

```text
C:\cpp\game>cmake --build build-ninja
[1/9] Building CXX object engine\CMakeFiles\engine.dir\src\Log.cpp.obj
[2/9] Building CXX object CMakeFiles\game.dir\src\Monster.cpp.obj
[3/9] Building CXX object CMakeFiles\tool.dir\src\tool.cpp.obj
[4/9] Building CXX object CMakeFiles\game.dir\src\main.cpp.obj
[5/9] Building CXX object CMakeFiles\game.dir\src\Player.cpp.obj
[6/9] Building CXX object engine\CMakeFiles\engine.dir\src\Random.cpp.obj
[7/9] Linking CXX static library engine\engine.lib
[8/9] Linking CXX executable game.exe
[9/9] Linking CXX executable tool.exe

C:\cpp\game>dir /b build-ninja
.ninja_deps
.ninja_log
build.ninja
CMakeCache.txt
CMakeFiles
cmake_install.cmake
engine
game.exe
tool.exe

C:\cpp\game>build-ninja\game.exe
게임 버전 1.0
[LOG] 전투 시작
[턴 1]
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
[턴 2]
Arin의 공격! Slime에게 15 피해
[LOG] 전투 종료
Arin HP 118/120
Slime HP 0/30
```

- 빌드 명령은 `cmake --build`로 같습니다. 이번에는 MSBuild 대신 Ninja가 불렸고, `[1/9]`처럼 전체 작업 아홉 개 가운데 몇 번째인지 보여 줍니다. 컴파일 여섯 개는 동시에 진행되므로 순서가 실행할 때마다 다를 수 있습니다.
- 빌드 폴더에는 `.sln`이나 `.vcxproj`가 없고 Ninja가 읽는 `build.ninja`가 있습니다.
- 실행 파일은 `Release` 같은 구성 폴더 없이 `build-ninja` 바로 아래에 생깁니다. 폴더에 구성이 하나뿐이기 때문입니다.
- 소스와 `CMakeLists.txt`를 하나도 고치지 않고 다른 도구로 빌드했습니다.

| 항목 | Visual Studio 생성기 | Ninja 생성기 |
|---|---|---|
| 고르는 방법 | 기본값. `-G`를 생략하면 이것 | `-G Ninja` |
| 만드는 파일 | `.slnx`, `.vcxproj` | `build.ninja` |
| 빌드 도구 | MSBuild | Ninja |
| 한 빌드 폴더의 구성 | 여러 개 | 한 개 |
| 구성을 고르는 때 | 빌드할 때 `--config Release` | 구성할 때 `-DCMAKE_BUILD_TYPE=Release` |
| 결과 위치 | `build\Release\game.exe` | `build-ninja\game.exe` |
| Visual Studio에서 솔루션으로 열기 | 됨 | 안 됨 |

Debug와 Release를 모두 Ninja로 만들려면 `build-ninja-debug`와 `build-ninja-release`처럼 구성마다 빌드 폴더를 하나씩 만듭니다. MSVC로 구성할 때 `-DCMAKE_BUILD_TYPE`을 적지 않으면 Debug로 구성됩니다. 어떤 구성인지 헷갈리지 않도록 Ninja로 구성할 때는 항상 적습니다.

### 25-14 Visual Studio에서 열기

CMake 프로젝트를 Visual Studio에서 편집하고 실행하는 방법은 두 가지입니다.

#### 방법 1: 생성된 솔루션 열기

Visual Studio 생성기로 구성했다면 빌드 폴더에 솔루션 파일이 있습니다.

1. 파일 탐색기에서 `C:\cpp\hello\build` 폴더를 엽니다.
2. `Hello.slnx`를 두 번 눌러 Visual Studio로 엽니다. 명령 프롬프트에서 `start build\Hello.slnx`를 입력해도 됩니다.
3. 솔루션 탐색기에 `ALL_BUILD`, `hello`, `ZERO_CHECK` 세 프로젝트가 보입니다.
4. `hello`를 오른쪽 클릭하고 「시작 프로젝트로 설정」을 누릅니다. 처음에는 `ALL_BUILD`가 시작 프로젝트입니다. `ALL_BUILD`는 실행 파일을 만들지 않으므로, 그대로 실행하면 프로그램을 시작할 수 없다는 오류 창이 나옵니다.
5. `Ctrl + F5`로 실행합니다.

이 솔루션은 CMake가 만든 파일입니다. 소스 파일을 고치는 것은 괜찮지만, 프로젝트 속성 창에서 설정을 바꾸면 다음에 CMake가 다시 구성할 때 원래대로 덮어씁니다. 설정은 언제나 `CMakeLists.txt`에서 바꿉니다.

#### 방법 2: 폴더 열기

Visual Studio는 `CMakeLists.txt`가 있는 폴더를 직접 열 수 있습니다. 명령 프롬프트 없이 Visual Studio 안에서 구성과 빌드를 모두 합니다.

1. Visual Studio를 실행하고 시작 창에서 「로컬 폴더 열기」를 누릅니다. 이미 열려 있다면 메뉴에서 파일 → 열기 → 폴더를 누릅니다.
2. `C:\cpp\hello` 폴더를 고르고 「폴더 선택」을 누릅니다.
3. Visual Studio가 `CMakeLists.txt`를 찾아 스스로 구성합니다. 아래쪽 출력 창에 `cmake -S . -B build`를 입력했을 때와 비슷한 구성 출력이 나오고, 끝에 구성이 완료되었다는 줄이 나올 때까지 기다립니다.
4. 위쪽 도구 모음의 구성 목록에 `x64-Debug`가 선택되어 있는지 확인합니다.
5. 도구 모음 가운데의 「시작 항목 선택」 목록을 펼쳐 `hello.exe`를 고릅니다.
6. `Ctrl + F5`로 실행합니다.

- 이 방법의 빌드 결과는 `build`가 아니라 `C:\cpp\hello\out\build\x64-Debug` 아래에 생깁니다. Visual Studio는 명령 프롬프트에서 만든 `build` 폴더와 따로 자기 빌드 폴더를 씁니다.
- 솔루션 탐색기에는 `.sln` 대신 폴더 모양 그대로 파일이 보입니다. 여기서 `CMakeLists.txt`를 열어 고치고 저장하면 Visual Studio가 바로 다시 구성합니다.
- `C:\cpp\game`처럼 실행 파일 타깃이 여러 개인 폴더를 열면 「시작 항목 선택」 목록에 `game.exe`와 `tool.exe`가 함께 나옵니다. 실행할 것을 골라 `Ctrl + F5`를 누릅니다.

| 방법 | 구성하는 곳 | 빌드 폴더 | 설정을 바꾸는 곳 |
|---|---|---|---|
| 생성된 솔루션 열기 | 명령 프롬프트 `cmake -S . -B build` | `build` | `CMakeLists.txt` |
| 폴더 열기 | Visual Studio가 자동으로 | `out\build\x64-Debug` | `CMakeLists.txt` |

### 25-15 다시 구성하기와 정리

구성할 때 CMake는 고른 생성기, 찾은 컴파일러 경로, `-D`로 준 값을 빌드 폴더의 `CMakeCache.txt`에 적어 둡니다. 다음 구성이나 빌드에서는 이 파일을 읽어 같은 값을 다시 씁니다.

```text
C:\cpp\game>findstr CMAKE_GENERATOR: build\CMakeCache.txt
CMAKE_GENERATOR:INTERNAL=Visual Studio 18 2026

C:\cpp\game>findstr CMAKE_BUILD_TYPE: build-ninja\CMakeCache.txt
CMAKE_BUILD_TYPE:STRING=Release
```

- `build` 폴더는 Visual Studio 생성기로 구성했다고 기억합니다.
- `build-ninja` 폴더는 Release로 구성했다고 기억합니다. 그래서 `cmake --build build-ninja`에 아무것도 적지 않아도 Release로 빌드됩니다.

이미 구성한 폴더에 다른 생성기를 쓰려고 하면 CMake가 거부합니다.

```text
C:\cpp\game>cmake -S . -B build -G Ninja
CMake Error: Error: generator : Ninja
Does not match the generator used previously: Visual Studio 18 2026
Either remove the CMakeCache.txt file and CMakeFiles directory or choose a different binary directory.
```

메시지는 `CMakeCache.txt`와 `CMakeFiles`를 지우거나 다른 빌드 폴더를 고르라고 알려 줍니다. 25-13에서 Ninja용으로 `build-ninja`를 따로 만든 이유입니다.

빌드 폴더에는 CMake와 컴파일러가 만든 파일만 들어 있습니다. 그래서 구성이 꼬였거나 처음부터 깨끗하게 다시 하고 싶으면 빌드 폴더를 통째로 지우고 다시 구성하면 됩니다.

```text
C:\cpp\game>rmdir /s /q build

C:\cpp\game>dir /b
build-ninja
CMakeLists.txt
engine
include
src
```

`build`가 사라졌고, 사람이 쓴 파일은 그대로입니다. `cmake -S . -B build`로 다시 구성하면 처음과 같은 출력이 나옵니다.

Git으로 프로젝트를 관리할 때 빌드 폴더는 커밋하지 않습니다. 언제든 다시 만들 수 있고, 다른 사람의 컴퓨터에서는 컴파일러 경로나 Visual Studio 버전이 달라 맞지 않습니다. 프로젝트 폴더 맨 위에 `.gitignore` 파일을 만들어 다음 줄을 넣습니다.

```text
build/
build-*/
out/
.vs/
```

| 줄 | 무시하는 폴더 |
|---|---|
| `build/` | 명령 프롬프트에서 만든 빌드 폴더 |
| `build-*/` | `build-ninja`처럼 `build-`로 시작하는 빌드 폴더 |
| `out/` | Visual Studio의 폴더 열기가 만든 빌드 폴더 |
| `.vs/` | Visual Studio가 창 배치 같은 개인 설정을 저장하는 폴더 |

커밋하는 것은 `CMakeLists.txt`, 소스와 헤더, `.gitignore`입니다. 이 파일들만 받으면 누구나 `cmake -S . -B build`부터 다시 시작할 수 있습니다.

### 25-16 자주 만나는 오류

| 메시지 | 원인 | 해결 |
|---|---|---|
| `'cmake'은(는) 내부 또는 외부 명령, 실행할 수 있는 프로그램, 또는 배치 파일이 아닙니다.` | 일반 명령 프롬프트를 열었거나 CMake 구성 요소가 없습니다. | 「x64 Native Tools Command Prompt for VS」를 엽니다. 그래도 같으면 Visual Studio Installer에서 「Windows용 C++ CMake 도구」를 설치합니다. |
| `The source directory "..." does not appear to contain CMakeLists.txt.` | `-S`가 가리키는 폴더에 `CMakeLists.txt`가 없습니다. | `cd`로 `CMakeLists.txt`가 있는 폴더로 옮기거나 `-S` 뒤의 경로를 고칩니다. |
| `Cannot find source file:` | `add_executable`이나 `add_library`에 적은 파일 이름 또는 경로가 실제와 다릅니다. | 메시지에 나온 이름을 `dir /b`로 확인한 실제 이름과 비교해 고칩니다. |
| `Does not match the generator used previously` | 이미 구성한 빌드 폴더에 다른 생성기를 골랐습니다. | 다른 빌드 폴더 이름을 쓰거나 빌드 폴더를 지우고 다시 구성합니다. |
| `Manually-specified variables were not used by the project: CMAKE_BUILD_TYPE` | Visual Studio 생성기에 `-DCMAKE_BUILD_TYPE`을 주었습니다. | 빌드할 때 `--config Release`를 씁니다. |
| `error LNK2019: ... 확인할 수 없는 외부 기호` | 함수를 정의한 `.cpp`가 타깃의 소스 목록에 없거나 라이브러리를 링크하지 않았습니다. | `add_executable`에 `.cpp`를 더하거나 `target_link_libraries`를 씁니다. |
| `error C1083: 포함 파일을 열 수 없습니다.` | 헤더가 있는 폴더를 타깃의 포함 폴더로 알려 주지 않았습니다. | `target_include_directories`를 쓰고, 라이브러리의 헤더라면 `PUBLIC`으로 적습니다. |
| `error C2065: 'GAME_VERSION': 선언되지 않은 식별자입니다.` | 코드가 쓰는 매크로를 정의하지 않았습니다. | `target_compile_definitions`에 매크로를 적습니다. |
| `warning C4819: 현재 코드 페이지(949)에서 표시할 수 없는 문자가 ...` | UTF-8로 저장한 소스를 949 형식으로 읽었습니다. 한글 출력이 깨집니다. | `target_compile_options`에 `/source-charset:utf-8`을 더합니다. |

C2065는 25-10에서 `GAME_VERSION`을 `CMakeLists.txt`에 적기 전에 빌드했다면 다음처럼 나옵니다.

```text
C:\cpp\game\src\main.cpp(9,33): error C2065: 'GAME_VERSION': 선언되지 않은 식별자입니다. [C:\cpp\game\build\game.vcxproj]
```

`Cannot find source file`의 실제 출력은 다음과 같습니다. `src/Monster.cpp`를 `src/Monstr.cpp`로 잘못 적었습니다.

```text
C:\cpp\game>cmake --build build
CMake is re-running because C:/cpp/game/build/CMakeFiles/generate.stamp is out-of-date.
...
-- Configuring done (0.0s)
CMake Error at CMakeLists.txt:11 (add_executable):
  Cannot find source file:

    src/Monstr.cpp


CMake Error at CMakeLists.txt:11 (add_executable):
  No SOURCES given to target: game


CMake Generate step failed.  Build files cannot be regenerated correctly.
```

- `CMakeLists.txt:11`은 `CMakeLists.txt`의 11번째 줄, 곧 `add_executable` 줄에서 오류가 났다는 뜻입니다.
- 두 번째 오류 `No SOURCES given to target`은 첫 번째 오류 때문에 따라 나온 것입니다. 첫 번째 오류만 고치면 함께 사라집니다.
- 이 오류는 컴파일보다 먼저, 구성 단계에서 납니다. `msbuild` 줄이 나오기 전에 멈춘 것을 보면 알 수 있습니다.

다음은 `src` 폴더로 들어가 구성한 경우입니다.

```text
C:\cpp\game\src>cmake -S . -B build
CMake Error: The source directory "C:/cpp/game/src" does not appear to contain CMakeLists.txt.
Specify --help for usage, or press the help button on the CMake GUI.
```

CMake 오류는 `CMake Error`로 시작하고, 컴파일러와 링커 오류는 `error C...`, `error LNK...`로 시작합니다. 앞의 것은 `CMakeLists.txt`나 명령을, 뒤의 것은 소스 코드나 타깃 설정을 고칩니다.

### 25-17 종합: CMake 프로젝트를 처음부터 빌드하기

25-12의 `C:\cpp\game`을 처음 받은 사람이 명령 프롬프트에서 Release 실행 파일을 만들기까지의 과정입니다. 쓰는 파일은 `CMakeLists.txt` 두 개와 소스, 헤더입니다.

```cmake
# CMakeLists.txt
cmake_minimum_required(VERSION 3.20)
project(Game LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_subdirectory(engine)

add_executable(game src/main.cpp src/Player.cpp src/Monster.cpp)
target_include_directories(game PRIVATE include)
target_compile_definitions(game PRIVATE GAME_VERSION="1.0")
target_link_libraries(game PRIVATE engine)

add_executable(tool src/tool.cpp)
target_link_libraries(tool PRIVATE engine)

if (MSVC)
    target_compile_options(game PRIVATE /W4 /source-charset:utf-8)
    target_compile_options(tool PRIVATE /W4 /source-charset:utf-8)
endif()
```

```cmake
# engine/CMakeLists.txt
add_library(engine STATIC src/Random.cpp src/Log.cpp)
target_include_directories(engine PUBLIC include)

if (MSVC)
    target_compile_options(engine PRIVATE /W4 /source-charset:utf-8)
endif()
```

1. 시작 메뉴에서 「x64 Native Tools Command Prompt for VS」를 엽니다.
2. `cd C:\cpp\game`으로 프로젝트 폴더에 들어갑니다.
3. `cmake -S . -B build`로 구성합니다.
4. `cmake --build build --config Release`로 빌드합니다.
5. `build\Release\game.exe`와 `build\Release\tool.exe`를 실행합니다.

```text
C:\cpp\game>cmake -S . -B build
-- Building for: Visual Studio 18 2026
-- Selecting Windows SDK version 10.0.26100.0 to target Windows 10.0.26300.
-- The CXX compiler identification is MSVC 19.51.36256.0
-- Detecting CXX compiler ABI info
-- Detecting CXX compiler ABI info - done
-- Check for working CXX compiler: C:/Program Files/Microsoft Visual Studio/18/Community/VC/Tools/MSVC/14.51.36231/bin/Hostx64/x64/cl.exe - skipped
-- Detecting CXX compile features
-- Detecting CXX compile features - done
-- Configuring done (1.4s)
-- Generating done (0.0s)
-- Build files have been written to: C:/cpp/game/build

C:\cpp\game>cmake --build build --config Release
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/game/engine/CMakeLists.txt
  Random.cpp
  Log.cpp
  코드를 생성하고 있습니다...
  engine.vcxproj -> C:\cpp\game\build\engine\Release\engine.lib
  Building Custom Rule C:/cpp/game/CMakeLists.txt
  main.cpp
  Player.cpp
  Monster.cpp
  코드를 생성하고 있습니다...
  game.vcxproj -> C:\cpp\game\build\Release\game.exe
  Building Custom Rule C:/cpp/game/CMakeLists.txt
  tool.cpp
  tool.vcxproj -> C:\cpp\game\build\Release\tool.exe
  Building Custom Rule C:/cpp/game/CMakeLists.txt

C:\cpp\game>build\Release\game.exe
게임 버전 1.0
[LOG] 전투 시작
[턴 1]
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
[턴 2]
Arin의 공격! Slime에게 15 피해
[LOG] 전투 종료
Arin HP 118/120
Slime HP 0/30

C:\cpp\game>build\Release\tool.exe
[LOG] 주사위를 5번 굴립니다
1번째: 1
2번째: 2
3번째: 5
4번째: 2
5번째: 3
```

빌드 출력에서 다음을 확인할 수 있습니다.

- 구성 출력에 오류나 경고가 없고 `Build files have been written to`로 끝났습니다.
- `engine.lib`가 먼저 만들어지고, 그다음 `game.exe`와 `tool.exe`가 링크되었습니다. `target_link_libraries`에서 순서를 알아냈습니다.
- `/W4`로 빌드했는데 경고가 하나도 없습니다.
- 결과는 모두 `Release` 폴더에 있고, `engine.lib`는 `build\engine\Release`에 있습니다.

같은 폴더를 Visual Studio에서 열려면 「로컬 폴더 열기」로 `C:\cpp\game`을 고르고, 구성이 끝난 뒤 「시작 항목 선택」에서 `game.exe`를 골라 `Ctrl + F5`를 누릅니다. 명령 프롬프트와 Visual Studio가 같은 `CMakeLists.txt`를 읽으므로 두 곳의 실행 결과는 같습니다.

이 장에서 쓴 명령을 정리하면 다음과 같습니다.

| 명령 | 하는 일 |
|---|---|
| `cmake_minimum_required(VERSION 3.20)` | 필요한 CMake 최소 버전 |
| `project(이름 LANGUAGES CXX)` | 프로젝트 이름과 언어 |
| `set(CMAKE_CXX_STANDARD 17)` 외 두 줄 | C++17로 컴파일 |
| `add_executable(타깃 소스...)` | 실행 파일 타깃 |
| `add_library(타깃 STATIC 소스...)` | 정적 라이브러리 타깃 |
| `target_include_directories(타깃 PRIVATE/PUBLIC 폴더)` | 헤더를 찾을 폴더 |
| `target_compile_options(타깃 PRIVATE 옵션...)` | 컴파일러 옵션 |
| `target_compile_definitions(타깃 PRIVATE 매크로...)` | 매크로 정의 |
| `target_link_libraries(타깃 PRIVATE 라이브러리)` | 라이브러리 링크 |
| `add_subdirectory(폴더)` | 하위 폴더의 `CMakeLists.txt` 읽기 |
| `if (MSVC) ... endif()` | MSVC일 때만 적용 |
| `cmake -S 소스폴더 -B 빌드폴더` | 구성 |
| `cmake -S . -B 폴더 -G Ninja -DCMAKE_BUILD_TYPE=Release` | Ninja로 Release 구성 |
| `cmake --build 빌드폴더 --config Release` | 빌드. Visual Studio 생성기에서 구성 고르기 |

테스트 실행 파일을 `ctest`로 돌리는 방법은 Chapter 26에서 다룹니다.

## 연습문제

모든 명령은 「x64 Native Tools Command Prompt for VS」에서 입력합니다. 실행 결과의 구성 출력은 길어서 `...`로 줄였습니다.

### 쉬움

#### 1. 빌드 순서 맞추기

`C:\cpp\coin`에 `main.cpp`와 `CMakeLists.txt`를 이미 저장했습니다. 이 프로그램을 처음 실행하기까지 할 일을 순서대로 늘어놓으세요.

- ㉠ `cmake --build build`
- ㉡ `cmake -S . -B build`
- ㉢ `build\Debug\coin.exe`
- ㉣ `cd C:\cpp\coin`
- ㉤ 「x64 Native Tools Command Prompt for VS」 열기

<details><summary>정답</summary>

㉤ → ㉣ → ㉡ → ㉠ → ㉢

명령 프롬프트를 열고 `CMakeLists.txt`가 있는 폴더로 들어간 뒤, 구성하고, 빌드하고, Debug 폴더의 실행 파일을 실행합니다. 구성 전에 빌드하면 `build` 폴더가 없어서 빌드할 수 없습니다.

</details>

#### 2. 세 줄 채우기

`C:\cpp\coin\main.cpp`는 다음과 같습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 500;
    cout << "Gold " << gold << endl;
    return 0;
}
```

같은 폴더의 `CMakeLists.txt` 빈칸을 채워 프로젝트 이름은 `Coin`, 실행 파일 이름은 `coin`이 되게 하고, 구성과 빌드 명령의 빈칸도 채우세요.

```text
cmake_minimum_required(VERSION ____)
______(Coin LANGUAGES CXX)
______________(coin ________)

cmake __ . __ build
cmake _______ build
```

**출력 예**

```text
Gold 500
```

<details><summary>정답</summary>

```cmake
cmake_minimum_required(VERSION 3.20)
project(Coin LANGUAGES CXX)
add_executable(coin main.cpp)
```

```text
C:\cpp\coin>cmake -S . -B build
-- Building for: Visual Studio 18 2026
...
-- Build files have been written to: C:/cpp/coin/build

C:\cpp\coin>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/coin/CMakeLists.txt
  main.cpp
  coin.vcxproj -> C:\cpp\coin\build\Debug\coin.exe
  Building Custom Rule C:/cpp/coin/CMakeLists.txt

C:\cpp\coin>build\Debug\coin.exe
Gold 500
```

`add_executable`의 첫 인자가 실행 파일 이름이므로 `coin.exe`가 만들어집니다. `-S`는 소스 폴더, `-B`는 빌드 폴더입니다.

</details>

#### 3. Release 결과 찾기

문제 2의 `coin`을 Release로 빌드하고, Release 실행 파일이 들어 있는 폴더의 파일 목록을 본 뒤 실행하세요. 다시 구성하지 않습니다.

**출력 예**

```text
coin.exe
Gold 500
```

<details><summary>정답</summary>

```text
C:\cpp\coin>cmake --build build --config Release
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/coin/CMakeLists.txt
  main.cpp
  coin.vcxproj -> C:\cpp\coin\build\Release\coin.exe
  Building Custom Rule C:/cpp/coin/CMakeLists.txt

C:\cpp\coin>dir /b build\Release
coin.exe

C:\cpp\coin>build\Release\coin.exe
Gold 500
```

Visual Studio 생성기는 빌드 폴더 하나에 여러 구성을 담으므로 `--config Release`만 붙여 빌드합니다. 결과는 `build\Release`에 생기고, Release 구성은 `.pdb`를 만들지 않아 `coin.exe` 하나만 보입니다.

</details>

#### 4. 찾을 수 없는 소스 파일

`C:\cpp\shop`에 다음 파일이 있습니다.

```cpp
// Price.h
#pragma once

int TotalPrice(int price, int count);
```

```cpp
// Price.cpp
#include "Price.h"

int TotalPrice(int price, int count)
{
    return price * count;
}
```

```cpp
// main.cpp
#include "Price.h"
#include <iostream>
using namespace std;

int main()
{
    cout << "Potion x3: " << TotalPrice(50, 3) << endl;
    return 0;
}
```

```cmake
cmake_minimum_required(VERSION 3.20)
project(Shop LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(shop main.cpp Prise.cpp)
```

구성하면 다음 오류가 납니다. 원인을 찾아 고치고 빌드해 실행하세요.

```text
C:\cpp\shop>cmake -S . -B build
...
-- Configuring done (1.4s)
CMake Error at CMakeLists.txt:8 (add_executable):
  Cannot find source file:

    Prise.cpp


CMake Error at CMakeLists.txt:8 (add_executable):
  No SOURCES given to target: shop


CMake Generate step failed.  Build files cannot be regenerated correctly.
```

**출력 예**

```text
Potion x3: 150
```

<details><summary>정답</summary>

8번째 줄의 `Prise.cpp`가 실제 파일 이름 `Price.cpp`와 다릅니다.

```cmake
add_executable(shop main.cpp Price.cpp)
```

```text
C:\cpp\shop>cmake -S . -B build
-- Selecting Windows SDK version 10.0.26100.0 to target Windows 10.0.26300.
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: C:/cpp/shop/build

C:\cpp\shop>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/shop/CMakeLists.txt
  main.cpp
  Price.cpp
  코드를 생성하고 있습니다...
  shop.vcxproj -> C:\cpp\shop\build\Debug\shop.exe
  Building Custom Rule C:/cpp/shop/CMakeLists.txt

C:\cpp\shop>build\Debug\shop.exe
Potion x3: 150
```

처음 구성이 실패해 빌드 파일이 만들어지지 않았으므로 `cmake -S . -B build`를 다시 실행합니다. 컴파일러 확인은 처음 구성 때 끝나서 이번 출력은 짧습니다.

</details>

#### 5. OX 퀴즈

다음 문장이 맞으면 O, 틀리면 X를 쓰세요.

1. `cmake -S . -B build`에서 `-S`는 빌드 폴더, `-B`는 소스 폴더를 가리킨다.
2. Visual Studio 생성기로 구성한 폴더에서 Release로 빌드하려면 `cmake --build build --config Release`를 쓴다.
3. Visual Studio 생성기로 구성할 때 `-DCMAKE_BUILD_TYPE=Release`를 주면 `cmake --build build`가 Release로 빌드한다.
4. `CMakeLists.txt`를 고친 뒤에는 `cmake --build build`만 입력해도 CMake가 스스로 다시 구성한다.
5. 다른 사람도 빌드할 수 있도록 `build` 폴더를 Git에 커밋한다.

<details><summary>정답</summary>

1. X. `-S`가 소스 폴더, `-B`가 빌드 폴더입니다.
2. O.
3. X. `CMAKE_BUILD_TYPE`을 쓰지 않았다는 경고가 나오고 결과는 `Debug` 폴더에 생깁니다. 이 변수는 Ninja 같은 단일 구성 생성기에서 씁니다.
4. O. 빌드 출력의 첫 줄에 `CMake is re-running because ...`가 나옵니다.
5. X. 빌드 폴더는 언제든 다시 만들 수 있고 컴퓨터마다 내용이 다르므로 `.gitignore`에 넣습니다. `CMakeLists.txt`와 소스만 커밋합니다.

</details>

### 보통

#### 6. 두 폴더 프로젝트 옮기기

Visual Studio에서 만들던 가방 프로젝트를 CMake로 옮깁니다. `C:\cpp\bag`의 구조와 파일은 다음과 같습니다.

```text
C:\cpp\bag
├─ include
│  └─ Inventory.h
└─ src
   ├─ main.cpp
   └─ Inventory.cpp
```

```cpp
// include/Inventory.h
#pragma once
#include <string>
#include <vector>

class Inventory
{
public:
    void Add(const std::string& item);
    void Print() const;

private:
    std::vector<std::string> m_items;
};
```

```cpp
// src/Inventory.cpp
#include "Inventory.h"
#include <iostream>
using namespace std;

void Inventory::Add(const string& item)
{
    m_items.push_back(item);
}

void Inventory::Print() const
{
    cout << "가방 (" << m_items.size() << "개)" << endl;
    for (size_t i = 0; i < m_items.size(); i++)
    {
        cout << i + 1 << ". " << m_items[i] << endl;
    }
}
```

```cpp
// src/main.cpp
#include "Inventory.h"

int main()
{
    Inventory bag;
    bag.Add("Potion");
    bag.Add("Sword");
    bag.Add("Shield");
    bag.Print();
    return 0;
}
```

`C:\cpp\bag\CMakeLists.txt`를 쓰세요. 실행 파일 이름은 `bag`, C++17, 경고 수준 4, 소스는 UTF-8로 읽게 하고, 소스 코드는 고치지 않습니다.

**출력 예**

```text
가방 (3개)
1. Potion
2. Sword
3. Shield
```

<details><summary>정답</summary>

```cmake
cmake_minimum_required(VERSION 3.20)
project(Bag LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(bag src/main.cpp src/Inventory.cpp)
target_include_directories(bag PRIVATE include)

if (MSVC)
    target_compile_options(bag PRIVATE /W4 /source-charset:utf-8)
endif()
```

```text
C:\cpp\bag>cmake -S . -B build
...
-- Build files have been written to: C:/cpp/bag/build

C:\cpp\bag>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/bag/CMakeLists.txt
  main.cpp
  Inventory.cpp
  코드를 생성하고 있습니다...
  bag.vcxproj -> C:\cpp\bag\build\Debug\bag.exe
  Building Custom Rule C:/cpp/bag/CMakeLists.txt

C:\cpp\bag>build\Debug\bag.exe
가방 (3개)
1. Potion
2. Sword
3. Shield
```

- 소스 경로는 `CMakeLists.txt` 기준이라 `src/`를 붙입니다. 헤더는 목록에 적지 않습니다.
- `#include "Inventory.h"`를 `src`에서 찾을 수 없으므로 `include` 폴더를 포함 폴더로 지정합니다.
- 한글 `"가방 ("`을 출력하므로 `/source-charset:utf-8`이 필요합니다.

</details>

#### 7. 버전 매크로

`C:\cpp\title\main.cpp`는 다음과 같고, 소스 어디에도 `#define`이 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << GAME_NAME << " " << GAME_VERSION << endl;

#ifdef CHEAT_MODE
    cout << "치트 모드: 골드 99999" << endl;
#endif

    return 0;
}
```

`CMakeLists.txt`에서 `GAME_NAME`을 `"Dungeon"`, `GAME_VERSION`을 `"2.1"`로 정의하고 `CHEAT_MODE`도 정의하세요. 실행 파일 이름은 `title`입니다.

**출력 예**

```text
Dungeon 2.1
치트 모드: 골드 99999
```

<details><summary>정답</summary>

```cmake
cmake_minimum_required(VERSION 3.20)
project(Title LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(title main.cpp)
target_compile_definitions(title PRIVATE GAME_NAME="Dungeon" GAME_VERSION="2.1" CHEAT_MODE)

if (MSVC)
    target_compile_options(title PRIVATE /W4 /source-charset:utf-8)
endif()
```

```text
C:\cpp\title>cmake --build build
...
  main.cpp
  title.vcxproj -> C:\cpp\title\build\Debug\title.exe
  Building Custom Rule C:/cpp/title/CMakeLists.txt

C:\cpp\title>build\Debug\title.exe
Dungeon 2.1
치트 모드: 골드 99999
```

- 매크로 여러 개는 공백으로 구분해 한 명령에 적습니다.
- `CHEAT_MODE`처럼 값 없이 쓰면 `#define CHEAT_MODE`와 같아서 `#ifdef CHEAT_MODE`가 참이 됩니다. `CMakeLists.txt`에서 `CHEAT_MODE`를 지우고 다시 빌드하면 `Dungeon 2.1` 한 줄만 나옵니다.

</details>

#### 8. 실행 파일 두 개가 쓰는 라이브러리

`C:\cpp\combat`에 피해 계산 함수와 이를 쓰는 프로그램 두 개가 있습니다.

```text
C:\cpp\combat
├─ include
│  └─ combat
│     └─ Damage.h
└─ src
   ├─ combat
   │  └─ Damage.cpp
   ├─ battle.cpp
   └─ table.cpp
```

```cpp
// include/combat/Damage.h
#pragma once

namespace combat
{
    int CalcDamage(int attack, int defense);
}
```

```cpp
// src/combat/Damage.cpp
#include "combat/Damage.h"
#include <algorithm>

namespace combat
{
    int CalcDamage(int attack, int defense)
    {
        return std::max(attack - defense, 1);
    }
}
```

```cpp
// src/battle.cpp
#include "combat/Damage.h"
#include <iostream>
using namespace std;

int main()
{
    int damage = combat::CalcDamage(15, 4);
    cout << "Arin의 공격! Orc에게 " << damage << " 피해" << endl;
    return 0;
}
```

```cpp
// src/table.cpp
#include "combat/Damage.h"
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << "공격력 15의 피해표" << endl;
    for (int defense = 0; defense <= 20; defense += 5)
    {
        cout << "방어력 " << setw(2) << defense << " -> 피해 "
             << setw(2) << combat::CalcDamage(15, defense) << endl;
    }
    return 0;
}
```

`Damage.cpp`를 정적 라이브러리 `combat`으로 만들고, 실행 파일 `battle`과 `table`이 이 라이브러리를 링크하게 `CMakeLists.txt`를 쓰세요. `Damage.cpp`는 한 번만 컴파일되어야 하고, `battle`과 `table`에는 포함 폴더를 따로 적지 않습니다.

**출력 예**

```text
C:\cpp\combat>build\Debug\battle.exe
Arin의 공격! Orc에게 11 피해

C:\cpp\combat>build\Debug\table.exe
공격력 15의 피해표
방어력  0 -> 피해 15
방어력  5 -> 피해 10
방어력 10 -> 피해  5
방어력 15 -> 피해  1
방어력 20 -> 피해  1
```

<details><summary>정답</summary>

```cmake
cmake_minimum_required(VERSION 3.20)
project(Combat LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(combat STATIC src/combat/Damage.cpp)
target_include_directories(combat PUBLIC include)

add_executable(battle src/battle.cpp)
target_link_libraries(battle PRIVATE combat)

add_executable(table src/table.cpp)
target_link_libraries(table PRIVATE combat)

if (MSVC)
    target_compile_options(combat PRIVATE /W4 /source-charset:utf-8)
    target_compile_options(battle PRIVATE /W4 /source-charset:utf-8)
    target_compile_options(table PRIVATE /W4 /source-charset:utf-8)
endif()
```

```text
C:\cpp\combat>cmake --build build
msbuild 버전 18.9.1+a81b43525(.NET Framework용)

  1>Checking Build System
  Building Custom Rule C:/cpp/combat/CMakeLists.txt
  Damage.cpp
  combat.vcxproj -> C:\cpp\combat\build\Debug\combat.lib
  Building Custom Rule C:/cpp/combat/CMakeLists.txt
  battle.cpp
  battle.vcxproj -> C:\cpp\combat\build\Debug\battle.exe
  Building Custom Rule C:/cpp/combat/CMakeLists.txt
  table.cpp
  table.vcxproj -> C:\cpp\combat\build\Debug\table.exe
  Building Custom Rule C:/cpp/combat/CMakeLists.txt

C:\cpp\combat>dir /b build\Debug
battle.exe
battle.pdb
combat.lib
combat.pdb
table.exe
table.pdb
```

- 빌드 출력에서 `Damage.cpp`는 한 번만 컴파일되었고, `combat.lib`가 만들어진 뒤 두 실행 파일이 링크되었습니다.
- `combat`의 포함 폴더를 `PUBLIC`으로 적었으므로, `combat`을 링크하는 `battle`과 `table`도 `combat/Damage.h`를 찾습니다. `PRIVATE`으로 적으면 `battle.cpp`에서 C1083이 납니다.

</details>

### 어려움

#### 9. 데이터 파일 경로 맞추기

`C:\cpp\rpg`는 상점 목록을 `data/items.txt` 파일에서 읽는 프로그램입니다.

```text
C:\cpp\rpg
├─ CMakeLists.txt
├─ data
│  └─ items.txt
├─ include
│  └─ rpg
│     └─ ItemDatabase.h
└─ src
   ├─ ItemDatabase.cpp
   └─ main.cpp
```

```text
Potion 50
Elixir 200
Sword 300
Shield 150
```

```cpp
// include/rpg/ItemDatabase.h
#pragma once
#include <string>
#include <vector>

namespace rpg
{
    struct Item
    {
        std::string name;
        int price;
    };

    class ItemDatabase
    {
    public:
        bool Load(const std::string& path);
        void Print() const;

    private:
        std::vector<Item> m_items;
    };
}
```

```cpp
// src/ItemDatabase.cpp
#include "rpg/ItemDatabase.h"
#include <fstream>
#include <iostream>
#include <iomanip>
using namespace std;

namespace rpg
{
    bool ItemDatabase::Load(const string& path)
    {
        ifstream fin(path);
        if (!fin.is_open())
        {
            return false;
        }

        Item item;
        while (fin >> item.name >> item.price)
        {
            m_items.push_back(item);
        }
        return true;
    }

    void ItemDatabase::Print() const
    {
        cout << "상점 목록 (" << m_items.size() << "개)" << endl;
        for (const auto& item : m_items)
        {
            cout << left << setw(8) << item.name << right << setw(5) << item.price << " G" << endl;
        }
    }
}
```

```cpp
// src/main.cpp
#include "rpg/ItemDatabase.h"
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string path = "data/items.txt";

    rpg::ItemDatabase db;
    if (!db.Load(path))
    {
        cout << "파일을 열 수 없습니다: " << path << endl;
        return 1;
    }
    db.Print();
    return 0;
}
```

```cmake
cmake_minimum_required(VERSION 3.20)
project(Rpg LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(rpg src/main.cpp src/ItemDatabase.cpp)
target_include_directories(rpg PRIVATE include)

if (MSVC)
    target_compile_options(rpg PRIVATE /W4 /source-charset:utf-8)
endif()
```

빌드한 뒤 두 곳에서 실행하면 결과가 다릅니다. `cd build\Debug && .\rpg.exe`는 `build\Debug` 폴더로 들어가 그 안의 `rpg.exe`를 실행하는 명령입니다.

```text
C:\cpp\rpg>build\Debug\rpg.exe
상점 목록 (4개)
Potion     50 G
Elixir    200 G
Sword     300 G
Shield    150 G

C:\cpp\rpg>cd build\Debug && .\rpg.exe
파일을 열 수 없습니다: data/items.txt
```

`"data/items.txt"` 같은 상대 경로는 실행 파일이 있는 폴더가 아니라 프로그램을 실행한 현재 폴더를 기준으로 찾습니다. 그래서 `C:\cpp\rpg`에서 실행하면 찾고, `build\Debug`에서 실행하면 못 찾습니다. Visual Studio의 폴더 열기로 실행할 때도 현재 폴더가 `C:\cpp\rpg`가 아니어서 실패할 수 있습니다.

어디에서 실행해도 `data` 폴더를 찾도록, `CMakeLists.txt`에서 매크로 `DATA_DIR`에 `data` 폴더의 전체 경로를 넣고 `main.cpp`가 그 매크로로 경로를 만들게 고치세요. CMake 변수 `CMAKE_CURRENT_SOURCE_DIR`에는 지금 읽고 있는 `CMakeLists.txt`가 있는 폴더의 전체 경로가 들어 있고, `"${변수}"`라고 쓰면 그 자리에 변수 값이 들어갑니다.

**출력 예**

```text
C:\cpp\rpg>build\Debug\rpg.exe
상점 목록 (4개)
Potion     50 G
Elixir    200 G
Sword     300 G
Shield    150 G

C:\cpp\rpg>cd build\Debug && .\rpg.exe
상점 목록 (4개)
Potion     50 G
Elixir    200 G
Sword     300 G
Shield    150 G
```

<details><summary>정답</summary>

```cmake
cmake_minimum_required(VERSION 3.20)
project(Rpg LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(rpg src/main.cpp src/ItemDatabase.cpp)
target_include_directories(rpg PRIVATE include)
target_compile_definitions(rpg PRIVATE DATA_DIR="${CMAKE_CURRENT_SOURCE_DIR}/data")

if (MSVC)
    target_compile_options(rpg PRIVATE /W4 /source-charset:utf-8)
endif()
```

`main.cpp`에서는 경로를 만드는 한 줄만 바꿉니다.

```cpp
    string path = string(DATA_DIR) + "/items.txt";
```

```text
C:\cpp\rpg>cmake --build build
CMake is re-running because C:/cpp/rpg/build/CMakeFiles/generate.stamp is out-of-date.
...
  main.cpp
  ItemDatabase.cpp
  코드를 생성하고 있습니다...
  rpg.vcxproj -> C:\cpp\rpg\build\Debug\rpg.exe
  Building Custom Rule C:/cpp/rpg/CMakeLists.txt

C:\cpp\rpg>build\Debug\rpg.exe
상점 목록 (4개)
Potion     50 G
Elixir    200 G
Sword     300 G
Shield    150 G

C:\cpp\rpg>cd build\Debug && .\rpg.exe
상점 목록 (4개)
Potion     50 G
Elixir    200 G
Sword     300 G
Shield    150 G
```

- 구성할 때 `${CMAKE_CURRENT_SOURCE_DIR}`가 `C:/cpp/rpg`로 바뀌므로, 컴파일러는 `#define DATA_DIR "C:/cpp/rpg/data"`를 받습니다. 경로가 현재 폴더와 상관없는 전체 경로라 어디에서 실행해도 같은 파일을 엽니다.
- 매크로 정의가 바뀌면 그 타깃의 소스 파일이 모두 다시 컴파일되므로 `ItemDatabase.cpp`도 다시 컴파일되었습니다.
- `DATA_DIR`은 `const char*` 문자열 리터럴이라 `+`로 바로 이을 수 없어서 `string(DATA_DIR)`로 `string`을 만든 뒤 잇습니다.
- 이 방법은 소스 폴더가 있는 컴퓨터에서 개발할 때 쓰는 방법입니다. 실행 파일만 다른 컴퓨터로 옮기면 그 경로가 없으므로, 배포할 때는 `data` 폴더를 실행 파일 옆에 함께 복사하고 상대 경로를 씁니다.

</details>

#### 10. 생성기 두 개, 구성 두 개

문제 8의 `C:\cpp\combat`을 Visual Studio 생성기와 Ninja 생성기로 각각 Debug와 Release 두 구성씩, 모두 네 가지로 빌드하세요. 빌드 폴더는 Visual Studio 생성기에 `build`, Ninja에 `build-ninja-debug`와 `build-ninja-release`를 씁니다. 네 `battle.exe`의 위치를 `dir /s /b`로 확인하고, 생성기별로 구성을 고르는 시점과 결과 위치, 파일 크기의 차이를 표로 정리하세요.

**출력 예**

```text
C:\cpp\combat>dir /s /b build\battle.exe build-ninja-debug\battle.exe build-ninja-release\battle.exe
C:\cpp\combat\build\Debug\battle.exe
C:\cpp\combat\build\Release\battle.exe
C:\cpp\combat\build-ninja-debug\battle.exe
C:\cpp\combat\build-ninja-release\battle.exe
```

<details><summary>정답</summary>

```text
C:\cpp\combat>cmake -S . -B build
...
-- Build files have been written to: C:/cpp/combat/build

C:\cpp\combat>cmake --build build --config Debug
...
  battle.vcxproj -> C:\cpp\combat\build\Debug\battle.exe
...
  table.vcxproj -> C:\cpp\combat\build\Debug\table.exe

C:\cpp\combat>cmake --build build --config Release
...
  battle.vcxproj -> C:\cpp\combat\build\Release\battle.exe
...
  table.vcxproj -> C:\cpp\combat\build\Release\table.exe

C:\cpp\combat>cmake -S . -B build-ninja-debug -G Ninja -DCMAKE_BUILD_TYPE=Debug
...
-- Build files have been written to: C:/cpp/combat/build-ninja-debug

C:\cpp\combat>cmake --build build-ninja-debug
[1/6] Building CXX object CMakeFiles\combat.dir\src\combat\Damage.cpp.obj
[2/6] Linking CXX static library combat.lib
[3/6] Building CXX object CMakeFiles\battle.dir\src\battle.cpp.obj
[4/6] Building CXX object CMakeFiles\table.dir\src\table.cpp.obj
[5/6] Linking CXX executable battle.exe
[6/6] Linking CXX executable table.exe

C:\cpp\combat>cmake -S . -B build-ninja-release -G Ninja -DCMAKE_BUILD_TYPE=Release
...
-- Build files have been written to: C:/cpp/combat/build-ninja-release

C:\cpp\combat>cmake --build build-ninja-release
...
[6/6] Linking CXX executable table.exe

C:\cpp\combat>dir /s /b build\battle.exe build-ninja-debug\battle.exe build-ninja-release\battle.exe
C:\cpp\combat\build\Debug\battle.exe
C:\cpp\combat\build\Release\battle.exe
C:\cpp\combat\build-ninja-debug\battle.exe
C:\cpp\combat\build-ninja-release\battle.exe
```

| 생성기 | 구성 | 구성을 고른 때 | `battle.exe` 위치 | 크기 |
|---|---|---|---|---|
| Visual Studio | Debug | 빌드할 때 `--config Debug` | `build\Debug` | 59,392 바이트 |
| Visual Studio | Release | 빌드할 때 `--config Release` | `build\Release` | 13,312 바이트 |
| Ninja | Debug | 구성할 때 `-DCMAKE_BUILD_TYPE=Debug` | `build-ninja-debug` | 59,392 바이트 |
| Ninja | Release | 구성할 때 `-DCMAKE_BUILD_TYPE=Release` | `build-ninja-release` | 13,312 바이트 |

- Visual Studio 생성기는 빌드 폴더 하나로 두 구성을 모두 만들고, 결과를 구성 이름의 하위 폴더에 나눕니다.
- Ninja는 빌드 폴더 하나에 구성 하나라서 폴더를 두 개 만들었고, 결과는 빌드 폴더 바로 아래에 있습니다.
- 같은 컴파일러를 쓰므로 생성기가 달라도 같은 구성의 실행 파일 크기는 같습니다. 크기를 가르는 것은 생성기가 아니라 Debug와 Release의 차이입니다.
- `dir /s /b build\battle.exe`는 `build` 아래의 모든 폴더에서 `battle.exe`를 찾으므로 `Debug`와 `Release` 두 개가 나옵니다.

</details>

---

[<< 이전 문서](./24-namespace-header-design.md) / [다음 문서 >>](./26-debug-test-basics.md)

[상위 문서로 돌아가기](./README.md)

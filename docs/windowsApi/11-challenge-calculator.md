# Chapter 11 도전! Win32 계산기

## 학습 목표

- EDIT·BUTTON·`WM_COMMAND`로 간단한 계산기 UI를 구성할 수 있다.
- 버튼 ID마다 입력 문자열을 이어 붙이거나 계산할 수 있다.
- Part 05까지 배운 컨트롤·메시지를 한 프로그램에 연결할 수 있다.

## 본문

### 11-1 목표 화면

두 숫자와 연산이 아니라, 입문용으로 **표시창 하나 + 숫자·연산 버튼**이면 충분합니다.

```text
┌────────────────────┐
│  [  표시 EDIT  ]   │
│  7  8  9  /        │
│  4  5  6  *        │
│  1  2  3  -        │
│  0  C  =  +        │
└────────────────────┘
```

### 11-2 설계 힌트

1. `WM_CREATE`에서 EDIT와 BUTTON들을 `CreateWindow`로 만듭니다.
2. 숫자 버튼 ID를 `1000 + 숫자`처럼 규칙적으로 둡니다.
3. `WM_COMMAND`에서 ID를 보고 EDIT 텍스트를 `GetDlgItemText`로 읽어 뒤에 글자를 붙이고, `SetDlgItemText`로 다시 씁니다.
4. `=`에서는 문자열을 파싱해 계산합니다. 입문은 `a + b` 한 번만 지원해도 됩니다.
5. `C`는 EDIT를 비웁니다.

문자열을 숫자로 바꿀 때는 `_wtoi` 또는 직접 파싱을 씁니다. 복잡한 수식 엔진은 이 장 범위가 아닙니다.

### 11-3 최소 동작 예

숫자와 `+`, `=`만 있는 골격입니다. 버튼을 더 붙여 완성해 보세요.

```cpp
// WM_CREATE에서
HINSTANCE hInst = GetModuleHandle(NULL);
CreateWindow(L"EDIT", L"0",
    WS_CHILD | WS_VISIBLE | WS_BORDER | ES_RIGHT,
    10, 10, 200, 28, hwnd, (HMENU)1, hInst, NULL);
CreateWindow(L"BUTTON", L"1", WS_CHILD | WS_VISIBLE,
    10, 50, 40, 40, hwnd, (HMENU)1001, hInst, NULL);
CreateWindow(L"BUTTON", L"+", WS_CHILD | WS_VISIBLE,
    60, 50, 40, 40, hwnd, (HMENU)2001, hInst, NULL);
CreateWindow(L"BUTTON", L"=", WS_CHILD | WS_VISIBLE,
    110, 50, 40, 40, hwnd, (HMENU)2002, hInst, NULL);
```

`WndProc` 안에서는 `WinMain`의 `hInstance`를 바로 쓸 수 없습니다. **`GetModuleHandle(NULL)`**은 지금 실행 중인 프로그램의 인스턴스 핸들을 돌려주므로, `WM_CREATE` 맨 위에서 `hInst`에 받아 두고 컨트롤을 만들 때 넘깁니다.

### 11-4 EDIT에 글자 쓰기

EDIT 내용을 읽을 때는 `GetDlgItemText`를 썼습니다. 반대로 EDIT에 글자를 넣을 때는 **`SetDlgItemText`**를 씁니다. 부모 창, 컨트롤 ID, 넣을 문자열을 넘기면 EDIT 내용이 그 문자열로 바뀝니다.

```cpp
case WM_COMMAND:
    if (LOWORD(wParam) == 1001)
    {
        wchar_t text[64];
        GetDlgItemText(hwnd, 1, text, 64);
        wcscat_s(text, 64, L"1");
        SetDlgItemText(hwnd, 1, text);
    }
    return 0;
```

`1` 버튼을 누를 때마다 EDIT 내용 뒤에 `1`이 붙습니다. 처음 `0`에서 시작하면 `01`, `011`처럼 보입니다. `wcscat_s`는 앞 문자열 뒤에 뒤 문자열을 이어 붙이는 함수입니다.

계산 결과처럼 숫자를 넣을 때는 `swprintf_s`로 문자열을 만든 뒤 넘깁니다. `swprintf_s`는 `printf`와 같은 서식으로 화면 대신 배열에 문자열을 만드는 함수입니다.

```cpp
wchar_t result[64];
swprintf_s(result, 64, L"%d", 15);
SetDlgItemText(hwnd, 1, result);
```

`SetDlgItemText(hwnd, 1, L"")`처럼 빈 문자열을 넘기면 EDIT가 비워집니다.

**이 장에서 배울 것**

```text
윈도우 · 버튼 · EDIT · WM_COMMAND
```

### 연습문제

**문제 1**

- 문제: 숫자 0~9 버튼과 `+`, `-`, `=`, `C`를 배치하세요.
- 입력: 없음
- 출력: 계산기 형태의 창
- 조건: 모든 버튼에 서로 다른 ID

**문제 2**

- 문제: `12+3=` 순서로 누르면 결과에 `15`가 보이게 하세요.
- 입력: 버튼 클릭
- 출력: EDIT에 `15`
- 조건: `WM_COMMAND`만으로 흐름 완성

**문제 3**

- 문제: 잘못된 식에서 프로그램이 죽지 않게, 실패 시 `"오류"`를 EDIT에 넣으세요.
- 입력: 불완전한 식
- 출력: `오류` 또는 무시
- 조건: 예외로 크래시 내지 않기

### 정답 포인트

- 문제 1: `WM_CREATE`에서 컨트롤 생성
- 문제 2: 피연산자·연산자 상태 변수 후 `=`에서 계산하고 `swprintf_s`와 `SetDlgItemText`로 EDIT에 결과 쓰기
- 문제 3: 파싱 실패 분기

---

[<< 이전 문서](./10-menu-controls.md) / [다음 문서 >>](./12-timer.md)

[상위 문서로 돌아가기](./README.md)

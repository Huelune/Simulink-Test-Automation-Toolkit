# MATLAB 실행 요청

작성: 2026-10-15. 결과를 붙여 주면 해당 절은 지운다. 자주 쓰는 명령(처음부터 다시 만들기, 팀 제출 트리 결과 보기)은 `commands.md`에 있다.

블록은 고른 클론을 먼저 pull하고(`git pull --ff-only`, 이어서 `rehash`) 점검 함수 `st_todo_check` 하나만 부른다. 명령 기록에서
블록을 다시 불러도 그때 할 점검이 돈다.
블록마다 `clearvars`로 시작한다. 앞서 돌린 블록의 변수가 함수 이름을 가리면 엉뚱한 오류가 난다.
블록은 고른 툴킷 폴더에 머문다. 모델마다 클론이 있고, 툴킷은 현재 폴더의 `st_setup.m`을 먼저 보고 어느 클론인지 정한다.
화면에는 개수, Simulink 블록 종류 이름, 정해 둔 안내 문구만 찍는다. 테스트 케이스·모델·블록
이름, 경로, 계정은 찍지 않는다(회사 내부 정보).

## 32. 처음부터 다시 만들고 팀 제출 트리 결과를 Test Manager에서 보기

왜: 31절의 트리 결과 보기를 처음부터 다시 만들기와 한 번에 한다. 고른 클론의 예전 결과·Harness·Test File을 지우고 1단계부터
3·5·4단계까지 다시 만든 뒤(22절과 같다), 새로 만든 팀 제출 트리에서 Test Manager 결과를 가져와 보여 주고 CVF를 건 보고서를
띄운다. 트리는 따로 고르지 않는다. 그 실행의 트리를 바로 연다. 두 번째 모델의 클론이면 저장해 둔 C 헤더 폴더도 그대로 쓴다.
지운 결과와 Harness는 되돌릴 수 없다. 오래 걸린다.

화면: 위에는 다시 만들기 화면(22절과 같음), 그 아래 `--- 팀 제출 트리 결과 보기` 줄부터 트리 결과가 붙는다. 다시 만들기 중간에
결함 점검이 실행 폴더의 결과로 보고서를 한 번 띄우고, 트리 결과 보기가 한 번 더 띄우므로 브라우저 탭이 CUT마다 두 개씩 생긴다.

순서:
1. 저장할 모델은 저장한다.
2. 아래 블록을 붙여 넣는다. 끝이 `st_todo_check(32)`이다. 툴킷 폴더 창에서 다시 만들 모델의 클론을 고른다. 두 모델 모두면
   클론마다 한 번씩 돌린다.

```matlab
clearvars; toolkitDir = uigetdir(pwd, '툴킷 폴더(st_setup.m이 있는 폴더)를 고르세요');
if ~isequal(toolkitDir, 0), cd(toolkitDir); [pullStatus, ~] = system('set GIT_TERMINAL_PROMPT=0&& git pull --ff-only -q'); rehash; clear st_setup st_todo_check; if pullStatus, disp('git pull 실패 | cmd에서 이 클론 폴더로 가서 git pull을 해 보세요'); else, evalc('st_setup'); st_todo_check(32); end, end
```

확인할 것:

- 위쪽: 단위 테스트 실패 0, `Excel 검사 ... 실패 0`, `1단계(FORCE, 결과 정리 포함) OK`, `standalone 파이프라인 OK`,
  `5단계 최종 문서 OK`, `4단계 분류 OK`
- 아래쪽: `고른 폴더 | 팀 제출 트리 | CUT 폴더 <수> | Test Manager 결과 파일 있음`, `Test File 열림 | Test Case <수>`,
  `Test Manager 결과 가져옴 | Test Case <수>`,
  Test Case마다 Iteration 수, `CVF 적용 보고서 | OK <수> | 실패 0`

돌려줄 것: 화면 캡처 한 장. 화면 끝에 `<수>줄 더 있음`이 나오면 그대로 보낸다.

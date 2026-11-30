# 자주 쓰는 MATLAB 명령

todo.md와 달리 이 문서의 절은 지우지 않는다. 블록은 고른 클론을 먼저 pull하고(`git pull --ff-only`, 이어서 `rehash`)
`st_todo_check`의 고정 번호(0, 31)를 부른다. 명령 기록에서 다시 불러도 그때 받은 코드로 돈다.
블록마다 `clearvars`로 시작하고, 고른 툴킷 폴더에 머문다. 모델마다 클론이 있으니 두 모델이면 클론마다 한 번씩 돌린다.
화면에는 개수와 정해 둔 안내 문구만 나온다. 이상한 줄이 있으면 그 화면 한 장을 보낸다.

## 1. 모두 지우고 처음부터 다시 만들기

언제: 모델이나 Excel을 바꿔서 결과물 전체를 새로 만들 때.

고른 클론의 예전 결과, 대상마다 Harness와 그 입력(`<Harness>_HarnessInputs*.mat`), Test File을 지우고, 1단계부터 3·5·4단계
(standalone, 최종 문서, 팀 제출 트리)까지 다시 만든다. 지운 것은 되돌릴 수 없다. 오래 걸린다.

순서:
1. 저장할 모델은 저장한다. 저장 안 한 모델이 있으면 아무것도 지우지 않고 멈춘다.
2. 아래 블록을 붙여 넣고, 툴킷 폴더 창에서 다시 만들 모델의 클론을 고른다.

```matlab
clearvars; toolkitDir = uigetdir(pwd, '툴킷 폴더(st_setup.m이 있는 폴더)를 고르세요');
if ~isequal(toolkitDir, 0), cd(toolkitDir); [pullStatus, ~] = system('set GIT_TERMINAL_PROMPT=0&& git pull --ff-only -q'); rehash; clear st_setup st_todo_check; if pullStatus, disp('git pull 실패 | cmd에서 이 클론 폴더로 가서 git pull을 해 보세요'); else, evalc('st_setup'); st_todo_check(0); end, end
```

확인할 것: 단위 테스트 실패 0, `Harness 지움 a / 대상 n`에서 a = n, `1단계(FORCE, 결과 정리 포함) OK`,
`standalone 파이프라인 OK`, `5단계 최종 문서 OK`, `4단계 분류 OK`.

## 2. 팀 제출 트리를 골라 Test Manager에서 결과 보기

언제: 팀 제출 트리(테스트 케이스·테스트 보고서·프로젝트)의 Test Manager 결과와 CVF를 건 Coverage 보고서를 볼 때.

단위 테스트를 돌린 뒤, 가장 최근 standalone 실행의 트리를 다시 만든다(실행은 다시 하지 않는다). 그다음 폴더 고르기 창에서
트리(결과 루트 안, 모델 이름 폴더)나 그 복사본을 고르면, 그 트리의 Test File을 열고 Test Manager 결과를 가져오고, CUT마다
`프로젝트`의 standalone 모델을 열어 CVF를 건 Coverage 보고서를 브라우저에 띄운다. 트리 안의 파일만 쓰므로 트리를 어디로
옮겨도 같고, 트리 안의 파일은 바꾸지 않는다. 결과 파일이 없는 예전 트리는 새로 만든 트리를 다시 복사해 쓴다.

순서:
1. 저장할 모델은 저장한다. 열린 모델과 Test Manager는 모두 닫힌다.
2. 아래 블록을 붙여 넣는다. 툴킷 폴더 창에서 결과를 볼 모델의 클론을 고르고, 다음 창에서 트리를 고른다.

```matlab
clearvars; toolkitDir = uigetdir(pwd, '툴킷 폴더(st_setup.m이 있는 폴더)를 고르세요');
if ~isequal(toolkitDir, 0), cd(toolkitDir); [pullStatus, ~] = system('set GIT_TERMINAL_PROMPT=0&& git pull --ff-only -q'); rehash; clear st_setup st_todo_check; if pullStatus, disp('git pull 실패 | cmd에서 이 클론 폴더로 가서 git pull을 해 보세요'); else, evalc('st_setup'); st_todo_check(31); end, end
```

확인할 것:

- `4단계 분류 다시 | CUT <수> | Test Manager 결과 넣음 예`
- `고른 폴더 | 팀 제출 트리 | CUT 폴더 <수> | Test Manager 결과 파일 있음`, `Test File 열림 | Test Case <수>`,
  `Test Manager 결과 가져옴 | Test Case <수>`
- Test Case마다 Iteration 통과·실패 수가 standalone 결과와 같고, Test Browser에 Test Case가 보이는가.
- `CVF 적용 보고서 | OK <수> | 실패 0`, 그리고 Test Manager 창과 브라우저 보고서가 뜨는가.

트리를 다시 만들지 않고 보기만 하려면 `st_setup` 뒤에 `st_show_team_tree_results`만 부른다. 인자 없이 부르면 트리를 고르는
창이 뜬다.

# 오리반 잔향노트 v0.1

오늘의 배움이 내일의 질문으로,
오늘도 성장하는 우리, 오리반.

**기말과제용 개발판입니다. 가상 데이터 시연부터 진행하세요.** 실제 학교 사용은 학교 승인, 개인정보·외부 AI 처리 조건, 운영 보안 검토가 별도로 필요합니다.

## 1. 처음에는 체험판부터

별도 제공한 `오리반_잔향노트_체험.html`은 인터넷 서버 없이 Chrome/Edge에서 열 수 있습니다. 외부 웹폰트를 불러오지 못하면 시스템 글꼴로 표시됩니다. 가상 학생 20명은 각 번호(1~20), 처음에는 `1234`로 로그인하고 첫 로그인 때 다른 숫자 4자리로 변경합니다. 체험 모드에서는 브라우저 저장소에만 데이터가 남습니다. 교사 체험은 비밀번호 없이 들어가 가상 학급을 관리할 수 있습니다. 실제 학생 정보는 절대 입력하지 마세요.

시연 순서:
1. 학생 체험 → 1번 → 1234 → 새 PIN 설정 → 2교시 수학 → 배움의 시작 질문 작성 및 저장 → 배움의 잔향 작성 → 배움 기록 완료.
2. 로그아웃 → 교사 체험 → 가상 5학년 1반 → 기록 확인 → 학생 기록 → AI 피드백 추천(예시 문구) → 수정 또는 그대로 보내기.
3. 교사 수업 설정 → 단원 관리 → 해당 수학 단원 마무리.
4. 로그아웃 → 학생 체험 → 변경한 PIN → 선생님의 잔향 확인 → 나의 배움 책장 → 단원 기록집 → 해당 단원 → 나의 기록집 완성 → 이전/다음 페이지. 인쇄에서 PDF 저장 가능.
5. 교사 수업 설정에서 모둠 지정, 연속 차시 지정, 프로젝트 생성/마무리를 체험. 기록을 작성하기 전 차시를 설정해야 합니다.

## 2. GitHub에 코드 올리기

1. ZIP의 압축을 풉니다. `ori-note` 폴더를 열고 그 **안의 파일과 폴더**를 업로드합니다. `index.html`, `app.js`, `domain.js`, `style.css`, `package.json`, `vercel.json`, `api/`, `supabase/`, `tests/`가 저장소 최상위에 있어야 합니다.
2. GitHub → New repository (예: `ori-resonance-note`) → Add file → Upload files → Commit changes. 숨김 파일 `.gitignore`와 `.env.example`도 포함하세요(실제 키를 넣은 `.env`는 업로드 금지).
3. 개발판의 실제 비밀값은 코드가 아닌 Vercel 환경변수에만 넣습니다.

## 3. Supabase 초기 설정

1. Supabase Dashboard → New project → 프로젝트 생성. 비밀번호는 안전하게 보관하세요.
2. SQL Editor → New query → `supabase/schema.sql` **전체** 복사 → Run. 새 프로젝트에서 실행하세요. 기존 운영 DB에 무검토로 실행하지 마세요.
3. Table Editor에서 `ori_classes`, `ori_sessions`, `ori_login_attempts` 생성 확인. Storage의 `ori-private` 버킷이 Public OFF인지 확인합니다. SQL 조회용 View `ori_learning_records`, `ori_students`도 생성됩니다.
4. Authentication → Users → Add user → 교사 이메일과 강한 비밀번호로 계정 생성(필요한 경우 이메일 확인 처리). 학생 계정은 Auth 화면에서 직접 생성하지 않습니다. 웹앱의 교사 관리실에서 학생 명단을 일괄 등록합니다.
5. Project Settings / API 또는 Connect 메뉴에서 Project URL, Publishable(또는 anon) key, 서버용 service_role key 확인. service_role은 브라우저, GitHub, 채팅에 노출하지 않습니다.

## 4. Vercel 연결

1. Vercel Dashboard → Add New → Project → 위 GitHub 저장소 Import.
2. Framework Preset: Other. Root Directory는 저장소 최상위. 별도의 빌드 명령이나 출력 폴더를 지정할 필요가 없습니다. Node.js 22.x, 기본 npm install. 서버 기능은 `api/ori.js`.
3. Environment Variables에 아래 이름 그대로 입력(실제 값 사용). 초기 Deploy 이후 추가했다면 Redeploy 해야 합니다.

| Key | Value |
|---|---|
| SUPABASE_URL | https://프로젝트.supabase.co |
| SUPABASE_ANON_KEY | Publishable key 또는 anon key |
| SUPABASE_SERVICE_ROLE_KEY | 서버 전용 service_role key |
| TEACHER_EMAILS | 위 Authentication에서 만든 교사 이메일, 여러 명은 쉼표로 구분 |
| DEMO_PIN_MODE | false (실제 계정의 공통 1234 사용 금지). 가상 데이터 전용 비공개 시연 환경에서만 true |
| ENABLE_AI | false로 시작. 검토 완료 후 true |
| GEMINI_API_KEY | Google AI Studio에서 받은 키(서버 전용) |
| GEMINI_MODEL | 본인 API 계정에서 실제 사용 가능한 모델 ID. 예: 모델 목록에서 확인된 Flash 모델 ID |

4. Deploy → 배포 주소 열기. 교사 관리실 → 등록한 이메일/비밀번호로 로그인. 새 학년도·학교·학년·반을 만들고 학생 명단 붙여넣기. `sample-roster.txt`는 가상 학생 20명의 예시입니다.
5. 학급 코드와 학생별 초기 비밀번호를 개별 안내. `DEMO_PIN_MODE=false`일 때는 계정별 랜덤 임시 비밀번호와 10자 이상 새 비밀번호가 적용됩니다. `true`는 기말과제 가상 데이터 시연 전용입니다. 초기 인증 변경 전에는 학생 기록에 접근하지 못합니다. 교사 초기화 시 새 임시 비밀번호 발급 및 학생 세션 종료.
6. 교사 수업 설정 → 기본 시간표 및 단원/프로젝트 설정 → 학생 로그인으로 기록 작성. 같은 배포 주소에서 다른 기기의 교사 계정으로 확인합니다.

**주의:** Vercel 및 Supabase의 화면 명칭, 무료 요금제·쿼터·AI 모델 목록은 변경될 수 있습니다. 모델명을 임의로 추측하지 않고 Google AI Studio의 실제 사용 가능 모델을 확인해 설정하세요. Vercel 환경변수에서 AI 기능을 꺼 두어도 나머지 기록 기능이 작동합니다.

## 5. 파일 구조

- `index.html` / `style.css` / `app.js`: 학생용·교사용 화면, 스프링노트, 4대 메뉴, 15개 색상, 학교안심 웹폰트, 임시저장, 사진 압축, 플립북 등.
- `domain.js`: 기록/시간표/모둠/단원/책/권한/피드백/질문 등의 공통 처리 규칙.
- `api/ori.js`: Vercel 서버 함수, 교사 Supabase Auth 로그인, 학생 서버 인증, 세션, 저장·접근 제어, 비공개 Storage, Gemini 호출.
- `supabase/schema.sql`: 실제 데이터 저장 테이블, RLS, 로그인 제한 함수, 비공개 버킷, 조회용 뷰.
- `tests/domain.test.js`: 핵심 로직 자동 테스트. `npm test`로 실행(추가 라이브러리 없이 Node 22).
- `sample-roster.txt`: 가상 학생 20명 등록 예시.
- `vercel.json`, `package.json`, `.env.example`, `.gitignore`: 배포 설정.

## 6. DB 설계에서 달라진 부분

초기 통합 명세서의 완전 정규화 다중 테이블 대신, 개발판에서는 복잡한 동시 편집과 저장을 단순화하기 위해 **학급별 JSONB 스냅샷(ori_classes.state) + revision 낙관적 잠금**으로 구성했습니다. 여러 학급과 교사 계정은 관계형 테이블에서 분리하며 학생/단원/차시/기록/제출 버전/사진 경로/피드백/질문/책 등은 학급 스냅샷 내부의 ID로 연결합니다. `ori_sessions`와 `ori_login_attempts`는 별도 테이블이며 사진은 Supabase Storage에 저장됩니다. 조회 뷰는 SQL에서 학생 및 기록을 확인하기 위한 것입니다. 실제 다학급·장기간 운용에서는 노트/버전/사진/질문/피드백을 정규화한 테이블로 마이그레이션하고 인덱스 및 페이지네이션, 보존·삭제 기능, 세션 정리 작업을 설계하는 것이 필요합니다.

브라우저가 직접 DB를 조회하지 않습니다. 서비스 역할을 사용하는 서버에서 세션/학급/소유/공개 범위 검사 후 최소한의 데이터를 반환합니다. 데이터 테이블은 RLS 활성화 및 anon/authenticated 권한 제거. 즉, 초기 설계의 각 역할별 Supabase Auth JWT/RLS 직접 조회 구조와 달리 **학생은 서버측 별도 인증, 교사는 Supabase Auth**입니다. 서비스 역할을 쓰는 만큼 서버 보안 검증이 핵심입니다. 교사·학생 간 접근 및 실제 학교 사용에 대한 독립적 보안 점검 전에는 운영용으로 보지 마세요.

## 7. 구현과 검증 범위

- 개발판에 기본 기록/과목·단원/날짜·연속 차시/모둠/프로젝트/피드백/질문 분류/포트폴리오/책장 넘김/사진/공개 범위/교사 관리/CSV/브라우저 PDF 인쇄 기능의 코드를 포함했습니다.
- 브라우저 체험: 학생 첫 로그인·PIN 변경, 시작 질문, 제출, 교사 AI 예시 피드백, 단원 종료, 기록집 생성, 페이지 넘김 흐름 확인. 브라우저는 외부 웹폰트가 차단된 테스트 환경에서 DOM 실행으로 테스트했으므로 실제 폰트 로딩 확인은 배포 후 필요합니다.
- 자동 테스트 10개: 요일·연속 차시, 접근 분리, 공개 기록과 비공개 초안, 시작 질문, 모둠 권한/충돌, 버전과 질문 ID, 단원·학기 책, 프로젝트 교과 변화, 명단/PIN, 사진 참조 및 삭제.
- Gemini 실제 응답, Supabase SQL 실행·실제 계정 인증·클라우드 저장·Storage 다운로드·Vercel 배포는 계정/키가 없어서 미검증. AI 체험 기능은 텍스트 빈도/고정 예시이며 실제 생성형 AI가 아닙니다.
- 초안/제출 이력 보존, 시간표는 작성된 기록이 있는 차시의 변경·합치기·해제를 막는 보수적인 방식입니다. 기록 보존 상태에서의 차시 마이그레이션 UI는 후속 개발이 필요합니다.
- 모둠 공동 기록은 낙관적 충돌 감지 방식(실시간 동시 타이핑 없음). 클라우드의 기본 화면은 약 20초 간격으로 최신 상태를 요청하고, 새로고침 버튼을 사용할 수 있습니다. 푸시 알림은 아닙니다.
- 기록집 페이지는 HTML 기반 CSS 넘김이며 글이 긴 경우 분할합니다. 모든 글 길이/사진 조합의 완벽한 인쇄 레이아웃은 추가 테스트가 필요합니다. 활동 사진은 8장까지, 1600px 긴 변 기준 자동 압축(서버 최대 약 850KB 전송). 단원 성찰/학기 문집은 선택 작성입니다.
- 브라우저 자동 임시저장은 입력 중단 5초 후 서버에 저장, 페이지 이동 시 저장 시도. 연결 장애 시 현재 화면의 입력은 남지만 앱을 강제 종료한 뒤 오프라인 복구를 보장하지 않습니다.
- 실제 학생 데이터의 사용은 보안, 소프트웨어 심의, 개인정보 처리 근거 및 외부 AI 전송 조건 검토가 선행되어야 합니다. 교사 승인 없이 AI 피드백 자동 전송하지 않습니다. AI 전송 시 이름/학교 필드를 제외하나 학생 글 자체에 개인정보가 있을 수 있으므로 교사가 내용을 검토해야 합니다. 민감한 내용은 AI에 보내지 마세요. AI는 기본 OFF입니다.

## 8. 배포 후 반드시 확인할 것

- [ ] 실제 교사 Auth 로그인, 학급 2개 생성/전환, 학생 일괄 등록/초기 인증 변경, 교사 초기화.
- [ ] 타 학급 코드/다른 학생 식별자/직접 API 요청으로 다른 기록·사진 접근 차단, 학생이 교사 기능 실행 불가.
- [ ] Supabase Table Editor에서 저장된 데이터 확인. 서로 다른 브라우저/기기에서 재로그인 후 데이터 유지 확인.
- [ ] 사진 여러 장 업로드 후 비공개 Storage 확인, 공개 철회 후 새 서명 URL 발급 차단(이미 발급된 URL은 최대 60초 유효).
- [ ] 연속 차시 및 모둠 변경, 공동 수정 충돌, 5초 임시저장/중복 클릭 및 네트워크 실패.
- [ ] 교사 피드백 실제 전송, 학생 포스트잇과 보완 이력.
- [ ] AI 사용 조건 확인 후 환경변수 설정 → 실제 Gemini 호출 검증, 오류 발생 시 수동 작성.
- [ ] 플립북/모바일/크롬북, 키보드 이동, 학교안심 웹폰트, PDF 인쇄, CSV.
- [ ] 제출: 배포 URL, GitHub URL, DB schema 및 관계/JSONB 모델 설명, 핵심 기능 시연, 테스트 결과, 개인정보·AI 한계.

## 참고 문서
- KERIS 학교안심폰트: https://copyright.keris.or.kr/wft/fntDwnld
- 산뜻돋움: https://noonnu.cc/en/font_page/1221
- 분필: https://noonnu.cc/font_page/1205
- 알림장: https://copyright.keris.or.kr/wft/fntDwnldView?fntGrpId=GFT202408200000000000007
- Supabase JS: https://supabase.com/docs/reference/javascript/initializing
- Vercel 환경변수: https://vercel.com/docs/environment-variables
- Gemini API: https://ai.google.dev/gemini-api/docs/text-generation

폰트 파일은 ZIP에 포함하지 않았습니다. CSS에서 웹폰트를 참조하며 실제 배포 시 사용 조건, 출처 및 로딩을 확인하세요.

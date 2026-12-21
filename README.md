# 목장 기도노트

가정교회 목장 식구들이 매주 나누는 기도제목을 모아 두는 모바일 웹앱입니다.
카톡에 올린 `이름: 기도제목` 글을 그대로 붙여넣으면 사람별·문장별로 정리되고,
각 제목을 **기도 중 / 기도 응답 / 제목 변경 / 기도 끝**으로 기록해 한 해 리포트로 볼 수 있습니다.

**서버가 필요 없습니다.**
- 화면: GitHub Pages (무료, 고정 주소)
- 데이터: Supabase (무료 Postgres DB)

## 파일

| 파일 | 하는 일 |
|---|---|
| `index.html` | 앱 화면 전체 |
| `config.js` | Supabase 주소와 공개 키 (여기만 채우면 됨) |
| `supabase.sql` | DB 표·암호·기능을 한 번에 만드는 SQL |
| `.github/workflows/keepalive.yml` | 무료 DB가 쉬지 않도록 사흘마다 깨움 |

## 처음 설정 (20분 정도)

### 1. Supabase 프로젝트 만들기
1. https://supabase.com 가입 → **New project** (지역은 Seoul 또는 Tokyo)
2. 왼쪽 **SQL Editor** → `supabase.sql` 내용을 통째로 붙여넣기
3. 맨 아래 `'여기에-목장-암호'`를 실제 목장 암호로 바꾸고 **Run**
4. **Project Settings → API**에서 `Project URL`과 `anon public` 키를 복사

### 2. config.js 채우기
```js
window.APP_CONFIG = {
  supabaseUrl: 'https://xxxx.supabase.co',
  supabaseAnonKey: 'eyJhbGciOi...'
};
```
anon 키는 공개돼도 괜찮은 키입니다. 기도제목 표는 바깥에서 직접 읽거나 쓸 수 없게 잠겨 있고,
목장 암호가 맞을 때만 앱이 정해진 기능(읽기·저장·삭제)으로 접근합니다.

### 3. GitHub Pages로 공개
저장소 **Settings → Pages → Branch: main / (root) → Save**.
1~2분 뒤 `https://아이디.github.io/저장소이름/` 주소가 생깁니다.

### 4. 휴대폰에서 쓰기
1. 아이폰 사파리로 주소 열기 → 목장 암호 입력 (한 번만)
2. 공유 버튼 → **홈 화면에 추가** → 앱처럼 아이콘으로 실행
3. 단톡방 공지에 주소와 암호를 올려 두기

## 운영 메모
- **암호 바꾸기:** `supabase.sql`의 맨 아래 `insert` 문만 새 암호로 다시 실행. 식구들은 다음 접속 때 새 암호를 입력합니다.
- **백업:** Supabase **Table Editor → prayers → Export to CSV**. 연말에 한 번 받아 두세요.
- **무료 DB 쉬는 문제:** Supabase 무료 프로젝트는 일주일 정도 활동이 없으면 일시정지됩니다.
  `keepalive.yml`이 사흘마다 깨우지만 보장되지는 않으니, 멈췄다면 Supabase 대시보드에서 **Restore**를 누르세요.
- **용량:** 기도제목 1개가 1KB 안팎이라, 무료 DB 용량(500MB)으로 수십 년 써도 충분합니다.

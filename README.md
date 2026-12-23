# 눈밭에 카드 남기기

방문자는 눈덩이를 굴려 눈사람을 만들고, 카드를 써서 눈덩이에 넣어요. 카드 내용은 로그인한 주인만 읽을 수 있어요.

| 파일 | 하는 일 |
| --- | --- |
| `index.html` | 페이지 전체. 빌드 과정이 없어요 |
| `setup.sql` | 카드 저장소와 권한 설정 (Supabase에서 한 번 실행) |

`index.html`을 그냥 열면 연습 모드로 돌아가요. 이때 쓴 카드는 그 브라우저에만 남아요.

## 1. 카드 저장소 만들기 (Supabase)

1. [supabase.com](https://supabase.com)에서 새 프로젝트를 만들어요. 무료 요금제로 충분해요.
2. **Authentication > Users > Add user**에서 내 이메일과 비밀번호로 계정을 하나 만들어요. **Auto Confirm User**를 켜 두세요. 가장 먼저 만든 계정이 눈밭 주인이 돼요.
3. **SQL Editor**에 `setup.sql` 전체를 붙여 넣고 실행해요. 2번을 먼저 하지 않으면 안내 메시지와 함께 멈춰요.
4. 프로젝트 주소(`https://….supabase.co`)와 **Settings > API Keys**의 publishable 키를 복사해요.

## 2. index.html에 적기

파일 위쪽 `YARD_CONFIG`만 고치면 돼요.

```js
window.YARD_CONFIG = {
  ownerName: "다연",
  supabaseUrl: "https://abcdefgh.supabase.co",
  supabaseKey: "sb_publishable_...",
};
```

publishable 키는 공개돼도 되는 키라 GitHub에 올려도 괜찮아요. **`sb_secret_`으로 시작하는 키는 절대 넣지 마세요.** 그 키가 있으면 누구나 카드를 읽을 수 있어요.

## 3. 배포하기 (하나만 고르세요)

**GitHub Pages**: 공개 저장소에 파일을 올리고 **Settings > Pages**에서 Source를 `Deploy from a branch`, 브랜치를 `main`, 폴더를 `/ (root)`로 정해요. 주소는 `https://아이디.github.io/저장소이름/`이에요.

**Vercel**: **Add New > Project**에서 저장소를 가져와 Framework Preset을 `Other`로 두고 배포해요.

## 4. 링크를 돌리기 전에 확인하기

1. 배포한 주소를 시크릿 창에서 열어요. "연습 모드예요"가 보이지 않아야 해요.
2. 카드를 하나 써요.
3. 다른 창에서 **주인 전용**으로 로그인하고 그 카드가 열리는지 봐요.

## 알아 두기

- 방문자에게 공개되는 것은 눈덩이 개수, 리본 색, 장식뿐이에요. 보낸 이름과 내용은 서버가 내보내지 않아요.
- 눈사람은 각자의 브라우저에만 저장돼요. 다른 기기나 시크릿 창에서는 보이지 않아요.
- 장난 방지로 1분에 20장, 전부 3000장까지만 받아요. 숫자는 `setup.sql`의 `leave_card`에서 바꿀 수 있어요.
- Supabase 무료 프로젝트는 한동안 아무도 쓰지 않으면 일시정지돼요. 그러면 대시보드에서 다시 켜 주세요.

# 잔향 0.1.0 배경 보관과 영상 포맷

[설계 문서](design/README.md) · [기존 21곡 미리듣기와 측정 결과](MusicReview/Album.md) · 합성 악기로 편곡한 117분 41초의 스테레오 ALAC 음원을 장면별로 반복한다.

## 판타지

[아홉 장면 한눈에 보기](../docs/screenshots/fantasy.png) · [8초 움직임 미리보기](../docs/screenshots/fantasy-motion.mp4) · [90초 음악 미리듣기](MusicReview/Fantasy.m4a)

판타지 장면은 그림을 자르지 않고 원본 비율로 표시한다. 미리듣기는 각 곡의 34초 지점부터 10초씩 메뉴 순서대로 이어 놓았다. 전체 곡은 총 33분 4초이며 통합 음량은 각각 −20 LUFS다.

| 시작 | 장면 | 음악 | 움직임 |
|---|---|---|---|
| 0:00 | [용의 해안 · 흰 절벽의 마을](Backgrounds/dragoncape/scene.json) | [꽃잎을 따라](Backgrounds/dragoncape/dragoncape.m4a) | 흰 날개용, 꽃잎, 물빛 정령 |
| 0:10 | [거울 하늘 · 폭포 위의 집](Backgrounds/mirrorfalls/scene.json) | [거꾸로 흐르는 강](Backgrounds/mirrorfalls/mirrorfalls.m4a) | 하늘고래, 폭포와 물안개, 굴뚝 연기 |
| 0:20 | [잠든 용 · 이끼 골짜기](Backgrounds/mossvale/scene.json) | [낮잠을 깨우는 시냇물](Backgrounds/mossvale/mossvale.m4a) | 용의 턱 아래 시냇물, 정령, 나비 |
| 0:30 | [구름 항구 · 절벽 위의 성](Backgrounds/skyport/scene.json) | [바람을 싣는 배](Backgrounds/skyport/skyport.m4a) | 날개 달린 범선 두 척, 갈매기, 구름 |
| 0:40 | [순례길 · 흰 탑을 향해](Backgrounds/pilgrim/scene.json) | [풀밭의 발걸음](Backgrounds/pilgrim/pilgrim.m4a) | 흰 날개용, 풀밭의 정령과 꽃잎 |
| 0:50 | [고목의 성 · 빛을 건너서](Backgrounds/elderwood/scene.json) | [뿌리 아래의 종소리](Backgrounds/elderwood/elderwood.m4a) | 숲의 정령, 반딧불, 물안개 |
| 1:00 | [운벽 · 붉은 지붕의 왕국](Backgrounds/cloudwall/scene.json) | [구름 너머의 나팔](Backgrounds/cloudwall/cloudwall.m4a) | 하늘고래 두 마리, 구름, 강물 |
| 1:10 | [백탑만 · 여름의 성](Backgrounds/whitebay/scene.json) | [돛에 닿는 햇살](Backgrounds/whitebay/whitebay.m4a) | 하늘을 나는 범선, 윤슬, 나비 |
| 1:20 | [룬 봉우리 · 풍차 마을](Backgrounds/runehill/scene.json) | [바람의 문자](Backgrounds/runehill/runehill.m4a) | 풍차 날개, 봉우리의 룬 문자, 모닥불, 폭포 |

## 은하수 해변 · 오로라의 밤

[장면 설정](Backgrounds/starshore/scene.json)에서 풍등이 떠오르고 작은 범선이 달빛 아래를 지난다. 오로라와 별똥별, 반딧불, 해변의 파도도 움직인다. [별이 밀려오는 밤](Backgrounds/starshore/starshore.m4a)은 새로 합성한 4분 12초 곡이다. 통합 음량은 −20 LUFS, 최대 피크는 −3.1 dBTP다. 파도 소리는 따로 재생한다.

## 무지개 낙원

[paradise](Backgrounds/paradise)는 정지 이미지 위에 `clouds` 효과로 구름과 바닷물이 흐르게 하고, `tide` 효과로 해안선 곡선을 따라 파도 거품이 밀려왔다 빠지게 한다. 달빛, 노을, 오두막 불빛과 수면 반사를 함께 올린다. 음악은 순환 스테레오 ALAC이고, 공유 파도 음원(`waves: true`)을 함께 쓴다.

## 새 파노라마

세 장면은 각각 PNG, 실시간 Core Animation 효과와 스테레오 음악으로 구성된다. [전곡 검토와 편곡 비교](MusicReview/README.md)는 별도로 보관한다.

| 장면 | 영상 | 음악 |
|---|---|---|
| [반딧불 들길](Backgrounds/firefly) | 풀밭과 길 위를 나는 반딧불, 별똥별 | 풀벌레가 잠들기 전 · 나일론 기타, 목관과 풀벌레 소리 |
| [노을빛 산장](Backgrounds/hearth) | 눈발, 굴뚝 연기, 창빛, 개울의 반사광 | 눈꽃 오르골 · 오르골과 피아노, 벽난로 소리 |
| [분홍빛 비행운](Backgrounds/skytrail) | 휘어지는 비행운과 저녁 도시의 불빛 | 구름 너머로 · 하프와 피아노, 전자 건반 |

## 화면 자동 잠자기 방지

잔향을 실행하면 화면이 유휴 상태에서 자동으로 꺼지지 않는다. 창을 숨기거나 소리를 꺼도 유지된다. 앱을 종료하면 요청이 해제되며 시스템 설정은 변경하지 않는다. 수동 잠자기와 화면 잠금은 그대로 사용할 수 있다.

## 언어

앱은 시스템 언어가 한국어이면 한국어로, 그 외에는 영어로 표시한다. 한국어 이름은 잔향, 영어 이름은 Janhyang이다. 장면 이름과 곡명도 같이 바뀐다. 언어를 바꾼 뒤에는 앱을 다시 실행한다. 앱 파일 이름은 `잔향.app`을 유지한다.

## 재생과 창 복원

잔향 창을 클릭한 뒤 ← 키로 이전 곡, → 키로 다음 곡을 선택한다. 풍경과 음악이 목록 순서대로 함께 바뀌며 처음과 끝은 연결된다. 음소거 상태도 유지된다. ↑ 키로 음악 음량을 한 칸 올리고 ↓ 키로 한 칸 내린다. 음량은 0부터 5까지다. 파도 음량도 같은 칸으로 고른다.

조작부는 마우스 커서가 창 위에 있을 때만 보인다. 커서가 창 밖으로 나가면 숨는다. 위쪽 음소거 버튼은 음악과 파도 소리를 끄거나 켠다. 아래쪽 랜덤 버튼과 다음 곡 버튼은 장면을 바꾸고, 설정 버튼은 오른쪽 아래에 있다. 시작할 때의 무작위 선택은 메뉴에서 따로 끌 수 있다. 창을 숨겼다면 Dock 아이콘을 누르거나 앱에서 ⌘0을 누른다. 종료는 ⌘Q다.

## 배경 설정

[오로라 호수](Backgrounds/aurora/scene.json)처럼 각 폴더에 scene.json을 둔다. 앱은 시작할 때 번들 안의 Scenes 폴더를 읽는다. 프로젝트 설정을 변경하면 다시 빌드하고 앱을 재실행한다. 빌드 시 설정을 검사하고 추가로 `잔향.app/Contents/MacOS/Janhyang --render-scenes`를 실행하면 실제 레이어 생성도 검사한다.

- order는 메뉴 순서, title과 icon은 장면 이름과 SF Symbol이다. image와 track에는 확장자를 뺀 고유 파일명을 쓴다. song은 곡명, waves는 파도 음원 사용 여부다. 그림에 부서지는 파도가 있는 장면에만 true를 둔다.
- wide가 true면 1920×1080, false면 1440×2560 좌표를 사용한다. 왼쪽 위가 원점이며 오른쪽과 아래로 값이 증가한다.
- objects 배열 순서대로 효과를 쌓는다. 빈 배열이면 원본 이미지나 영상 위에 효과를 덧붙이지 않는다. 모든 항목에 enabled, speed, opacity, offset을 선택적으로 지정한다. 기본값은 true, 1배속, 불투명도 1, 이동량 [0,0]이다.
- at은 위치, size는 폭과 높이, count는 수량, period는 주기(초), path는 좌표 목록이다. 효과별 필드는 아래 예시를 따른다.

| 종류 | 설정 예시 |
|---|---|
| aurora, meteor, ripples, motes, light | [오로라 띠와 반사 경로, 유성, 물결, 입자, 조명](Backgrounds/aurora/scene.json) |
| balloon | [초원](Backgrounds/meadow/scene.json)과 [협곡](Backgrounds/valley/scene.json)의 [열기구](Backgrounds/meadow/balloon.png). path의 두 점 사이를 period초 동안 이동한다. |
| sailboat | [황금빛 항로의 범선](Backgrounds/citadel/scene.json). 범선 이미지는 [clipper.png](Backgrounds/citadel/clipper.png)를 쓴다. path에 먼 곳과 가까운 곳의 수면 좌표를 순서대로 지정한다. count로 배 수를, period로 한 척의 이동 시간을 정한다. |
| stream, rings, swallow, bird, sparkle | [물줄기와 파문, 제비와 새, 윤슬](Backgrounds/platform/scene.json). 제비 경로는 시작점 뒤에 제어점 두 개와 끝점을 반복한다. |
| breeze, butterfly, beacon | [꽃잎과 나비](Backgrounds/meadow/scene.json), [등대](Backgrounds/coast/scene.json) |
| convoy, flecks, transit, water | [차량 행렬과 빛의 이동 경로](Backgrounds/caravan/scene.json), [수면 반짝임](Backgrounds/lagoon/scene.json) |
| clouds, tide | [구름·수면 흐름과 곡선 해변 파도](Backgrounds/paradise/scene.json) |

## 권장 구성

전체 31개 장면은 PNG, scene.json의 objects, M4A로 구성한다. 열차와 비행운은 path에 시작점, 제어점 두 개, 끝점을 순서대로 넣는다. 눈과 반딧불은 at과 size로 배치 범위를, delta로 이동 폭을, count로 개수를 설정한다. 굴뚝 연기는 at에서 delta 방향으로 퍼진다.

| 용도 | 파일 | 선택 이유 |
|---|---|---|
| 최종 배경 | PNG 31장 | 재압축 손실 없이 현재 색과 구도를 보존한다. |
| 배포 용량 절감 후보 | 무손실 WebP | 이번 비교에서 PNG보다 약 25% 작고 디코딩한 픽셀이 일치했다. |
| 선택 기능 (현재 미사용) | 무음 H.264 MP4, 1080×1920 또는 1920×1080, 24fps | AVPlayerLooper로 재생한다. |
| 음악과 환경음 | ALAC M4A | 영상 길이와 무관하게 반복하고 파도 음량을 분리한다. |

예를 들어 오로라 호수는 [aurora](Backgrounds/aurora)에 aurora.png와 aurora.m4a를 둔다. 향후 영상 이름은 aurora.mp4로 맞춘다. 파도 음원은 여러 장면이 [surf.m4a](Backgrounds/surf.m4a)를 공유한다.

## 이미지 비교 결과

해안 도시 추가 전 PNG 15장을 같은 크기로 인코딩해 비교했다. MB는 1,000,000바이트 기준이다.

| 포맷 | 15장 합계 | 원본 대비 RGB PSNR |
|---|---:|---:|
| PNG | 40.23 MB | 기준 |
| 무손실 WebP | 30.18 MB | 픽셀 일치 |
| JPEG 품질 95 | 11.31 MB | 34.81 dB |
| HEIC 품질 90 | 9.25 MB | 36.96 dB |

WebP는 cwebp의 lossless 옵션으로 ICC 프로필을 보존했다. JPEG와 HEIC는 macOS sips로 인코딩했다. ImageIO로 읽고 sRGB 8비트로 렌더링한 뒤 RGB 전체 표본의 평균제곱오차로 PSNR을 계산했다. 수치가 클수록 픽셀 오차가 작다. 포맷별 품질 숫자의 척도는 다르다. 하늘의 색 띠와 작은 별빛은 별도 육안 검토가 필요하다. 이번에는 앱에 들어가는 배경 파일을 변경하지 않았다.

## 영상 추가 시 확인 사항

- 가로 16:9, 세로 9:16 또는 판타지 장면의 원본 구도를 유지한다. 원본을 확대하는 대신 목표 해상도에서 렌더링한다.
- 15~30초 루프부터 시험한다. 첫 프레임과 마지막 프레임 사이에서 움직임이 자연스럽게 이어지는지 확인한다. 4 Mbps로 20초를 인코딩하면 용량은 대략 10 MB다.
- [해안 도시](Backgrounds/coastalcity/scene.json)는 정지 배경에 열차와 햇빛, 수면 반사를 실시간으로 올린다. 전자피아노와 브러시 리듬으로 편곡했다.
- scene.json의 선택 항목 `video`에 확장자를 뺀 MP4 이름을 등록한다. 창을 숨기거나 움직임을 정지하면 영상이 멈춘다. 소리는 별도로 제어한다. 각각 다시 시작하면 두 트랙의 재생 위치가 다를 수 있다.
- [무지개 낙원](Backgrounds/paradise/scene.json)은 영상 파일을 쓰지 않고 이미지와 효과 스크립트로 움직인다.
- 앱이 종료된 상태에서 `open 잔향.app --args --scene=paradise`로 이번 실행에 한해 해당 장면을 지정할 수 있다.

[Apple의 HEIF 및 HEVC 안내](https://support.apple.com/en-us/116944) · [Apple의 AVPlayerLooper 문서](https://developer.apple.com/documentation/avfoundation/avplayerlooper) · [Google의 WebP 안내](https://developers.google.com/speed/webp)

## 재빌드

저장소 루트에서 `./Project/build.sh`를 실행하면 잔향.app과 배포용 잔향.zip을 함께 만든다. 별도 출력 폴더를 첫 번째 인수로 지정할 수도 있다. 빌드는 임시 폴더에서 새 번들을 만들고 서명과 장면 설정을 검사한 뒤 기존 앱과 ZIP을 교체한다. 따라서 Backgrounds에서 지운 파일은 앱에 남지 않는다. ZIP은 `ditto -c -k --norsrc --keepParent`로 만든다. 번들 ID는 `local.asimov.reverberation`이다.

`main`에 푸시하면 GitHub Actions가 실행 번호를 앱의 빌드 번호로 사용하고, `v<버전>.<빌드>` 태그와 DMG를 [Releases](https://github.com/K-Asimov/reverberation/releases)에 게시한다. 마지막 커밋 메시지에 `[skip release]`가 있으면 배포를 건너뛴다.

1. [Latest Release](https://github.com/K-Asimov/reverberation/releases/latest)에서 `Janhyang-<버전>.<빌드>.dmg`를 받는다.
2. DMG를 열고 `잔향.app`을 Applications 폴더로 옮긴다.
3. `잔향.app`을 실행한다.

서명은 ad-hoc이다. macOS가 실행을 막으면 시스템 설정 → 개인정보 보호 및 보안에서 확인 후 열기를 누른다. 이 확인은 한 번만 하면 된다.

음원은 이미 포함되어 있다. NumPy, SciPy, FFmpeg가 설치된 환경에서 `python3 Project/Source/arrange.py /tmp/janhyang-audio`를 실행하면 30곡을 합성하고 ‘풀잎 사이로’는 MusicReview/Picnic.m4a에서 복사한다. 결과를 검토한 뒤 각 장면 폴더의 동명 파일을 교체하고 다시 빌드한다. `Project/Source/sound.sh`는 파도 소리를 만든다. ambient.sh는 구버전 비교용이다.

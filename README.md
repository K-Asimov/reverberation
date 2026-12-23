# 잔향

잔향은 macOS에서 풍경과 음악을 함께 재생하는 앱이다. 영어 이름은 Janhyang이다. 작은 창에 장면이 뜨고, 장면마다 배경, 움직임, 음악이 함께 바뀐다.

## 화면

<p align="center">
  <img src="docs/screenshots/paradise.png" width="240" alt="열대 해변 · 무지개 낙원" />
  <img src="docs/screenshots/paradise-controls.png" width="240" alt="조작부가 보이는 잔향 창" />
</p>

![운해 · 황금빛 항로](docs/screenshots/citadel.png)

[판타지 9개 장면](docs/screenshots/fantasy.png) · [판타지 음악 미리듣기](Project/MusicReview/Fantasy.m4a)

## 기능

- 장면 31개를 메뉴나 방향키로 고른다.
- 장면 음악을 반복 재생한다. 파도가 보이는 장면에서는 파도 소리도 따로 재생한다.
- 배경 위에 실시간 효과를 올린다.
- 음량은 0부터 5까지 칸으로 고른다. 음소거해도 움직임은 계속된다.
- 마우스 커서가 창 위에 있을 때만 조작부가 보인다.
- 창 크기와 위치를 저장한다. 화면이 크면 창을 2배로 키우고, 다시 1배로 돌릴 수 있다.
- 앱이 실행되는 동안 화면이 유휴 상태에서 꺼지지 않는다.
- 시스템 언어가 한국어이면 한국어로, 그 외에는 영어로 표시한다.

## 요구 사항

- macOS
- Apple Silicon Mac

배포 파일은 Apple Silicon용이다.

## 다운로드

1. [Latest Release](https://github.com/K-Asimov/reverberation/releases/latest)에서 `Janhyang-<버전>.<빌드>.dmg`를 받는다.
2. DMG를 열고 `잔향.app`을 Applications 폴더로 옮긴다.
3. `잔향.app`을 실행한다.

서명은 ad-hoc이다. macOS가 실행을 막으면 시스템 설정 → 개인정보 보호 및 보안에서 확인 후 열기를 누른다. 이 확인은 한 번만 하면 된다.

## 사용

잔향 창을 클릭한 뒤 아래 키를 쓴다.

| 키 | 동작 |
|---|---|
| ← | 이전 장면 |
| → | 다음 장면 |
| ↑ | 음악 음량 한 칸 올리기 |
| ↓ | 음악 음량 한 칸 내리기 |
| ⌘0 | 숨긴 창 다시 열기 |
| ⌘Q | 종료 |

커서를 창 위에 올리면 위쪽에 음소거와 음량, 아래쪽에 랜덤, 다음 곡, 설정이 나타난다. 설정 버튼은 오른쪽 아래다. 화면이 크면 다음 곡 옆에 2배 버튼이 있다. 누르면 창을 2배로 키운다. 다시 누르면 1배로 돌아간다. 창은 배경을 끌어 옮긴다.

## 소스에서 빌드

macOS에서 Xcode Command Line Tools가 필요하다. 저장소 루트에서 실행한다.

```sh
./Project/build.sh
```

빌드가 끝나면 저장소 루트에 `잔향.app`과 `잔향.zip`이 생긴다.

`main`에 푸시하면 GitHub Actions가 실행 번호를 앱의 빌드 번호로 사용하고, `v<버전>.<빌드>` 태그와 DMG를 [Releases](https://github.com/K-Asimov/reverberation/releases)에 게시한다. 마지막 커밋 메시지에 `[skip release]`가 있으면 배포를 건너뛴다.

## 문서

- [배경과 장면 설정](Project/README.md)
- [설계 문서](Project/design/README.md)

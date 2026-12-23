# 잔향 harness

대상: 잔향 0.1.0(3).

이 프로젝트에는 별도 XCTest 타깃이 없다. 검증은 빌드 스크립트, 실행 파일의 장면 검사, 화면 캡처, 음원 측정으로 한다.

## 1. 통과 기준

1. `./Project/build.sh`가 종료 코드 0으로 끝난다.
2. `codesign --verify --deep --strict 잔향.app`가 통과한다.
3. `잔향.app/Contents/MacOS/Janhyang --validate-scenes`가 통과한다.
4. 필요하면 `--render-scenes`가 장면 수와 효과 수를 출력한다.
5. `잔향.zip`이 있고 `unzip -t 잔향.zip`이 통과한다.
6. 화면이나 음원을 바꾼 경우, 해당 장면의 실제 창 또는 측정값으로 확인한다.

장면 검사의 기대 출력:

```
31 scenes, 290 objects
```

장면 수나 효과 수를 바꾸면 이 문서와 [개발사양.md](개발사양.md)의 숫자를 함께 고친다.

기대 버전은 `0.1.0`, 빌드는 `3`이다.

## 2. 빌드 harness

작업 루트에서 실행한다.

```sh
./Project/build.sh
```

`build.sh`가 하는 검사:

1. 새 임시 번들을 만든다.
2. 컴파일한다.
3. ad-hoc 서명 후 strict 검증을 한다.
4. `--validate-scenes`를 실행한다.
5. 성공한 뒤에만 루트의 앱과 ZIP을 교체한다.

빌드가 실패하면 루트 앱을 성공한 결과로 보지 않는다. `set -eu`이므로 중간 명령 실패 시 스크립트가 멈춘다.

`main`에 푸시하면 GitHub Actions가 실행 번호를 앱의 빌드 번호로 사용하고, `v<버전>.<빌드>` 태그와 DMG를 [Releases](https://github.com/K-Asimov/reverberation/releases)에 게시한다. 마지막 커밋 메시지에 `[skip release]`가 있으면 배포를 건너뛴다.

추가 확인:

```sh
codesign --verify --deep --strict 잔향.app
unzip -t 잔향.zip
defaults read "$PWD/잔향.app/Contents/Info.plist" CFBundleShortVersionString
defaults read "$PWD/잔향.app/Contents/Info.plist" CFBundleVersion
```

## 3. 장면 harness

```sh
APP="잔향.app/Contents/MacOS/Janhyang"
"$APP" --validate-scenes
"$APP" --render-scenes
```

`--validate-scenes`는 JSON 해석, 그림·음악 존재, 효과 필드 규칙, 영어 장면 이름과 곡명을 검사한다.

`--render-scenes`는 장면마다 레이어를 만들고, 배경 그림이 있는지와 각 효과 레이어에 하위 레이어가 있는지를 본다. 출력 예:

```
31 scenes, 290 objects
citadel 13
```

이 검사는 움직임이 눈에 보이는지까지는 판정하지 않는다.

특정 장면으로 GUI를 열려면 앱이 종료된 상태에서 실행한다.

```sh
open 잔향.app --args --scene=citadel
```

## 4. 화면 harness

화면 변경은 정지 화면 한 장으로 끝내지 않는다.

1. 대상 장면으로 앱을 연다.
2. 창 위치를 확인한다.
3. `screencapture -x`로 화면을 저장한다.
4. 2–3초 뒤에 다시 저장한다.
5. 창 영역만 잘라 픽셀 차이를 본다.
6. 효과가 그림의 구조물 위에 있는지 확인한다. 물 위의 불빛, 해안선과 어긋난 파도, 그림과 맞지 않는 입자는 실패로 본다.

판정 기준:

- 차이 맵에 의도한 구름, 물길, 불빛, 입자 위치가 나타난다.
- 연속 화면에서 같은 물체가 이동하거나 밝기가 바뀐다.
- 정지해야 할 배경 전체가 깜빡이지 않는다.

## 5. 음원 harness

```sh
ffprobe -v error -show_entries stream=codec_name,sample_rate,channels -show_entries format=duration -of compact \
  Project/Backgrounds/citadel/citadel.m4a
```

장면 음악과 `surf.m4a`는 ALAC, 32000 Hz, 2채널이다.

앨범 측정 기록은 [MusicReview/Album.md](../MusicReview/Album.md)에 있다. 전곡 목표 음량은 −20 LUFS다. 음원을 바꾸면 다시 측정하고 그 문서를 갱신한다.

파도 음량은 음악과 따로 확인한다. `waves: true` 장면에서만 파도 음량 칸이 보여야 한다.

## 6. 언어 harness

```sh
open 잔향.app --args --scene=citadel -AppleLanguages "(en)"
open 잔향.app --args --scene=citadel -AppleLanguages "(ko)"
```

영어 실행의 앱 이름은 `Janhyang`, 한국어 실행은 `잔향`이어야 한다. 영어 메뉴에는 `Playback`, 한국어 메뉴에는 `재생`이 보여야 한다. 번들에 `en.lproj`와 `ko.lproj`가 있어야 한다.

## 7. 조작 harness

1. 앱 실행 후 창이 뜨고 음악이 재생된다.
2. 메뉴에서 장면을 바꾸면 그림과 음악이 함께 바뀐다.
3. 창을 클릭한 뒤 ←/→로 이전·다음 장면이 바뀐다. 끝에서 처음으로 이어진다.
4. 음소거 후 장면을 바꿔도 음소거가 유지된다.
5. ↑/↓로 음악 음량 칸이 바뀌고, 다시 실행 후 값이 유지된다.
6. 파도 장면과 아닌 장면에서 파도 음량 칸 표시가 바뀐다.
7. 위쪽에는 음소거와 음량 칸이 있고, 아래쪽에는 랜덤, 다음 곡, 설정이 있다. 설정은 오른쪽 아래다. 화면이 2배 창을 담으면 다음 곡 옆에 2배 버튼이 있다. 누르면 창이 2배가 되고, 다시 누르면 1배로 돌아간다.
8. 움직임 멈추기 후 효과가 정지한다.
9. 창 숨기기 후 Dock 또는 ⌘0으로 다시 연다.
10. 앱 종료 후 화면 잠자기 방지 요청이 해제된다.
11. 마우스 커서가 창 밖에 있으면 조작부가 숨고, 창 위에 있으면 나타난다.

## 8. 번들 내용 harness

```sh
ls 잔향.app/Contents/Resources/Scenes | wc -l
ls 잔향.app/Contents/Resources/*.png | wc -l
ls 잔향.app/Contents/Resources/*.m4a | wc -l
```

기대값:

- Scenes JSON 31개
- PNG 36개. 장면 배경 31개와 `clipper.png`, `balloon.png`, `airship.png`, `skywhale.png`, `skydragon.png`
- M4A 32개. 장면 음악 31개와 `surf.m4a`
- MP4 0개

`Backgrounds`에서 장면을 지우면 다시 빌드한 앱에도 그 장면이 없어야 한다.

## 9. 실패 시

1. 컴파일 오류면 `Project/Source`의 Swift 파일을 본다.
2. `--validate-scenes` 실패면 해당 `scene.json`과 빠진 PNG/M4A를 본다. 오류에는 파일 이름 또는 `objects[index] type`이 나온다.
3. `--render-scenes` 실패면 효과 레이어가 비었는지 본다.
4. 화면이 이상하면 `scene.json` 좌표와 효과 종류를 먼저 고친다. 공통 효과 코드를 바꾸면 그 효과를 쓰는 다른 장면도 다시 캡처한다.
5. 음원만 바꿨으면 앱 재빌드 후 해당 장면 음악을 다시 듣는다.

# UniTask 개발 과정 기록

이 기록은 대화에서 확인된 개발 환경 준비와 의사결정을 정리한다. 실제 실행·테스트 결과가 확인되지 않은 항목은 완료로 표시하지 않는다.

## 2026-11-16 — 저장소 및 개발 방향
- 개인 GitHub 저장소 `shin6234/UniTask`를 Private으로 준비했다.
- 앱 프로그래밍 수업에 맞춰 Flutter 모바일 앱으로 개발하기로 했다.
- PRD를 먼저 정리하고 이후 프로젝트 구현을 진행하기로 했다.

## 2026-11-16~17 — Flutter 개발 환경
- Windows 환경에서 Flutter 경로를 확인했다.
- 확인된 Flutter 버전: 3.47.4 stable.
- 확인된 Dart 버전: 3.14.0 stable.
- Android Studio 내장 JDK 경로를 Flutter 설정에 지정했다.
- Dart 패키지 네트워크 연결 과정에서 SocketException이 발생한 로그가 있어 패키지 다운로드 및 빌드 성공 여부는 별도 확인이 필요하다.

## 2026-11-19 — GitHub 기획 문서
- `docs/PRD_v1.0.md` 및 `README.md`를 main 브랜치에 추가했다.
- PRD 변경 이력, 화면 설계, 개발 기록, 테스트 계획 및 초기 Flutter 소스 구조를 추가하는 작업을 진행한다.

## 현재 상태
- 기획 문서: 저장소에 반영
- Flutter 개발 환경: 버전 및 JDK 경로 확인 기록 있음
- Flutter 앱 실행/빌드: 이 저장소 기준으로 아직 검증되지 않음
- 자동/수동 테스트: 실제 실행 결과 미기록

## 다음 개발 단계
1. 로컬에서 `app/` 폴더를 Flutter 프로젝트로 열기
2. `flutter pub get` 실행
3. `flutter analyze` 실행 후 경고 수정
4. 에뮬레이터 또는 실제 기기에서 화면 확인
5. 기능별 테스트 결과를 `TEST_PLAN.md`에 기록

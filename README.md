# UniTask

대학생을 위한 스마트한 일정·과제·시험 관리 앱

UniTask는 여러 과목의 수업 일정, 과제 마감일, 시험 일정을 한곳에서 관리하고 오늘 해야 할 일을 쉽게 파악하도록 돕는 Flutter 모바일 앱 프로젝트입니다.

## 핵심 기능

- 오늘의 일정 및 할 일 확인
- 마감 임박 과제 확인 (마감일까지 3일 이하)
- 과제 등록, 진행 상태 및 완료 관리
- 오늘부터 7일 / 다음 7일 일정 조회
- 시험 일정 및 D-day 확인
- 완료 과제 및 시험 보관

## 저장소 구성

- `docs/PRD_v1.0.md`: 현재 제품 요구사항 문서
- `docs/prd-history/`: PRD 변경 이력 및 이전 기획 요약
- `docs/design/`: 화면 설계 및 UI 기준
- `docs/development/`: 개발 과정 기록 및 테스트 계획
- `app/`: Flutter 앱 초기 UI 프로토타입 및 위젯 테스트

## 개발 환경

- Flutter 3.x
- Dart 3.x

## 실행

```powershell
cd app
flutter pub get
flutter run
```

## 분석 및 테스트

```powershell
flutter analyze
flutter test
```

## 현재 구현 상태

현재 Flutter 코드는 홈·일정·과제 화면의 UI 흐름을 확인하기 위한 초기 프로토타입이며, 화면에는 예시 데이터가 사용됩니다. 영구 데이터 저장, 실제 과제 등록/수정, 자동 보관, 시험 관리, 로그인 및 서버 연동은 아직 구현되지 않았습니다.

테스트 코드는 추가했지만 이 저장소의 실행 환경에서 Flutter 빌드와 테스트를 실행한 결과는 아직 확인되지 않았습니다. 실행 결과는 `docs/development/TEST_PLAN.md`에 기록합니다.

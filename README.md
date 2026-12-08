# Watchlist · 미국 주식 관심 종목 대시보드

관심 있는 미국 주식·ETF의 현재가, 등락률, 당일 가격 흐름을 한 화면에서 보는 Flutter 앱입니다.
터미널 느낌의 어두운 화면에, 미국 장이 열려 있는 동안에만 30분마다 자동으로 새로고침합니다.

## 기능

- **관심 종목 목록**: 현재가, 등락률, 당일 5분 간격 미니 차트(CustomPainter로 직접 그림)
- **종목 검색·추가**: 티커나 회사명으로 검색 (입력이 멈추고 0.4초 뒤 요청), 주식·ETF만 표시
- **삭제**: 종목을 왼쪽으로 밀어서 삭제
- **정렬**: 등락률 / 가격 / 심볼 / 등록 순, 선택한 정렬은 기기에 저장
- **자동 갱신**: 미국 정규장(뉴욕 09:30~16:00, 서머타임 반영)에만 30분마다 갱신, 남은 시간 표시
- **기기 저장**: 관심 종목과 정렬 방식을 `shared_preferences`에 저장

## 구조

```
lib/
├── main.dart                     앱 시작점, 테마
├── models/stock.dart             Stock · SearchResult 모델, 정렬 방식과 정렬 함수
├── services/
│   ├── yahoo_finance_api.dart    시세·검색 요청과 응답 해석 (여러 종목 동시 요청)
│   ├── watchlist_storage.dart    관심 종목·정렬 저장/불러오기
│   └── market_hours.dart         미국 장 시간 계산 (서머타임 반영)
├── screens/market_screen.dart    메인 화면 (상태 관리, 자동 갱신)
├── widgets/
│   ├── stock_row.dart            종목 한 줄
│   ├── sparkline.dart            미니 차트
│   ├── search_sheet.dart         검색 바텀시트
│   └── common.dart               아이콘 버튼, 상태 라벨, 로딩, 안내 화면
└── theme/tokens.dart             색·글꼴·상자 스타일
test/logic_test.dart              장 시간, 응답 해석, 정렬 테스트
```

## 실행

```bash
flutter pub get
flutter run
flutter test   # 로직 테스트
```

## 참고

- 시세는 Yahoo Finance 공개 엔드포인트를 사용합니다. 공식 API가 아니어서 응답 형식이나 접근 정책이 바뀔 수 있습니다.
- 장 시간 계산에 미국 공휴일은 반영하지 않습니다.

## 변경 이력

- **v1.2**: 1,200줄짜리 `main.dart`를 모델·서비스·화면·위젯으로 분리, 시세를 종목별로 동시에 요청, 서머타임을 반영한 장 시간 계산, 깨져 있던 기본 테스트를 로직 테스트로 교체
- **v1.1**: 불필요한 기능 제거, 터미널 감성 다크 UI 적용

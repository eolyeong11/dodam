# 도담 — 시니어 노하우 기록 iOS 앱 프로토타입 (SwiftUI)

Figma 「UX 디자인 프로젝트 (3) › 전시회 시니어 프로토타입」을 **SwiftUI 네이티브 앱**으로 구현했어요.
웹(HTML/CSS/JS + Capacitor) 버전을 Swift로 다시 만든 것이고, 화면·문구·모션·흐름은 웹 버전과 같아요.

## 실행 방법

1. `Dodam.xcodeproj`를 Xcode로 열어요.
2. 상단에서 시뮬레이터(예: iPhone 18 Pro)를 고르고 ▶ 버튼을 눌러요.

**실제 아이폰에 설치하려면**
1. 아이폰을 USB로 연결하고 Xcode 상단 기기 목록에서 선택
2. 왼쪽 `Dodam` 프로젝트 → `Signing & Capabilities` → `Team`에서 본인 Apple ID 선택
   (무료 Apple ID도 가능, 7일마다 다시 설치 필요)
3. ▶ 실행 → 아이폰의 `설정 › 일반 › VPN 및 기기 관리`에서 개발자 앱 신뢰

**특정 화면으로 바로 이동하기**
Xcode 메뉴 `Product › Scheme › Edit Scheme… › Run › Arguments`에 `-screen home`처럼 넣으면 그 화면에서 시작해요.
화면 이름은 `Dodam/Core/Router.swift`의 `Route.named`에 있어요.

## 요구 사항

- Xcode 16 이상 (프로젝트는 Xcode 27.1로 만들었어요)
- iOS 17 이상
- 외부 라이브러리 없음

## 폴더 구성

```
Dodam/
├─ App/DodamApp.swift        앱 진입점, 알림 탭 처리
├─ Core/
│  ├─ Theme.swift            색상·폰트(Pretendard)·줄 간격·좌표 도우미
│  ├─ Router.swift           화면 목록(Route)과 화면 이동(push / fade / reset)
│  ├─ RootView.swift         393pt 디자인을 기기 폭에 맞춰 확대, 화면 스택·토스트·배너
│  ├─ Components.swift       버튼, 상단바, 페이지, 모달, 페이저, 탭 등 공통 UI
│  ├─ MotionView.swift       Figma 모션(variant + Smart Animate) 재생기
│  ├─ Native.swift           로컬 알림, 후기 읽어주기(음성 합성)
│  └─ Store.swift            프로토타입 상태(기기, 프로필, 계좌, 책)
├─ Screens/                  화면 (Figma 섹션별)
├─ Resources/
│  ├─ Fonts/                 Pretendard (OFL)
│  └─ Motion/                Figma 모션 데이터(JSON)
└─ Assets.xcassets           이미지 (SVG는 @3x PNG로 변환)
```

## 화면 구성 (Figma 섹션 → 화면)

| Figma 섹션 | 화면 | 파일 |
|---|---|---|
| 스플래시 / 온보딩 | `splash`(로그인 포함) `permissions` `devices` `registering` `registered` `intro` `welcome` | `Screens/Onboarding.swift` |
| 홈 | `home` `menu` `alarms` `record`(음성·카메라·직접 입력) `camera` | `Screens/Home.swift` |
| 나의 정보 | `myInfo` `profileEdit` `myDevices` `revenue` `account` `revenueDetail` | `Screens/MyPage.swift` |
| 후기 확인 | `reviews` `reviewDetail` | `Screens/Reviews.swift` |
| 발행한 노하우 | `library` `bookDetail` `recipe` `videoPlayer` | `Screens/Library.swift` |
| 도담이 관리하기 | `dodamCare` `dodamRank` | `Screens/Dodam.swift` |
| 노하우 발행 흐름 | `bookNotice` `bookComplete` `publishReview` `contentReview` `contentEdit` `videoEdit` `published` `moneyNotice` `reviewNotice` `reviewRead` | `Screens/Publish.swift` |

## 동작 메모

- 기록 화면에서 **대화 마치기 → 마치기**를 누르면 6초 뒤 "노하우를 모두 배웠어요", 14초 뒤 "후기를 확인해보세요" 알림이 와요.
  알림을 누르면 해당 화면으로 이동해요. 알림 권한을 거절했다면 앱 안의 배너로 대신 보여줘요.
- 후기 읽기 화면은 iOS 음성 합성(한국어)으로 후기를 읽어줘요.
- 카메라·음성 인식은 프로토타입이라 실제 장치를 쓰지 않고 연출로 보여줘요.

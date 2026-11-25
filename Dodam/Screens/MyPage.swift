import SwiftUI

struct Avatar: View {
    var size: CGFloat = 100
    var border: CGFloat = 1.25

    var body: some View {
        let k = size / 100
        AbsoluteLayout {
            LinearGradient(stops: [.init(color: .orange50, location: 0.024), .init(color: .orange30, location: 0.889)],
                           startPoint: UnitPoint(x: 0.2, y: 0), endPoint: UnitPoint(x: 0.8, y: 1))
            Img("avatar-face").frame(width: 103.28 * k, height: 105.39 * k).offset(x: -1.64 * k, y: 13.54 * k)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Color.dark10, lineWidth: border))
    }
}

/// white card row with a right chevron
struct RowLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title).pd(28, .semibold, lh: 1).foregroundStyle(Color.dark50)
                Spacer()
                Chevron()
            }
            .padding(.horizontal, 20)
            .frame(height: 96)
            .cardStyle()
        }
        .buttonStyle(.dim)
    }
}

struct Field<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        // 6034:11513 — 28 medium dark/40 label, 14 gap, 24 between fields
        VStack(alignment: .leading, spacing: 14) {
            Text(label).pd(28, .medium, lh: 1).foregroundStyle(Color.gray48)
            content()
        }
        .padding(.bottom, 24)
    }
}

struct InputBox: View {
    @Binding var text: String
    var numeric = false
    var onCommit: () -> Void = {}
    @FocusState private var focused: Bool

    var body: some View {
        TextField("", text: $text)
            .focused($focused)
            .keyboardType(numeric ? .numbersAndPunctuation : .default)
            .font(.pd(28, .medium))
            .tracking(-0.56)
            .foregroundStyle(Color.dark50)
            .tint(.orange50)
            .padding(.horizontal, 19)
            .frame(height: 72)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.silver5))
            .bordered(focused ? .orange30 : .silver30, radius: 14)
            .onSubmit(onCommit)
            .onChange(of: focused) { _, f in if !f { onCommit() } }
    }
}

// MARK: - 나의 정보 (6034:11377)

struct MyInfoScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @State private var confirm: ConfirmRequest?

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("나의 정보")
                VStack(spacing: 16) {
                    VStack(spacing: 16) {
                        HStack(spacing: 25) {
                            Avatar()
                            VStack(alignment: .leading, spacing: 14) {
                                (Text(state.profileName).font(.pd(36, .semibold)).foregroundColor(.dark50) + Text("님"))
                                    .font(.pd(26, .medium)).foregroundStyle(Color.gray48)
                                Text("\(state.profileAge)세").pd(26, .medium, lh: 1).foregroundStyle(Color.gray80)
                            }
                            Spacer()
                        }
                        BlockButton(title: "정보 수정하기", kind: .soft) { router.go(.profileEdit) }
                    }
                    .padding(.vertical, 24)
                    .padding(.horizontal, 20)
                    .cardStyle()
                    RowLink(title: "등록된 기기 관리") { router.go(.myDevices) }
                    RowLink(title: "수익 관리") { router.go(.revenue) }
                }
            }
            HStack(spacing: 11) {
                BlockButton(title: "로그아웃", kind: .gray) {
                    confirm = ConfirmRequest(text: Text("\(state.profileName)님,\n로그아웃하시겠습니까?"), ok: "로그아웃") { router.reset(.splash(skip: true)) }
                }
                BlockButton(title: "탈퇴") {
                    confirm = ConfirmRequest(text: Text("\(state.profileName)님,\n정말로 ") + Text("탈퇴").foregroundColor(.orange50) + Text("하시겠습니까?"), ok: "탈퇴") { router.reset(.splash()) }
                }
            }
            .padding(.horizontal, 16)
            .pinBottom(m.b(94))
            TopBar(left: .menu(.me))
            ConfirmModal(request: $confirm.animation(.easeOut(duration: 0.2)))
        }
    }
}

// MARK: - 프로필 수정 (6034:11707)

struct ProfileEditScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @State private var name = ""
    @State private var age = ""

    var body: some View {
        Screen {
            Page(top: 88) {
                // 6034:11711 — 160pt avatar, 46pt edit badge at its bottom-right
                ZStack(alignment: .bottomTrailing) {
                    Avatar(size: 160, border: 2)
                    Image(systemName: "pencil")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 46)
                        .background(Circle().fill(Color.dark50))
                        .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                }
                .frame(width: 160, height: 160)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 24)
                Field(label: "이름") { InputBox(text: $name, onCommit: commit) }
                Field(label: "나이") { InputBox(text: $age, numeric: true, onCommit: commit) }
            }
            TopBar(style: .white)
        }
        .onAppear {
            name = state.profileName
            age = "\(state.profileAge)세"
        }
    }

    private func commit() {
        let newAge = Int(age.filter(\.isNumber)) ?? state.profileAge
        guard name != state.profileName || newAge != state.profileAge else { return }
        if !name.isEmpty { state.profileName = name }
        state.profileAge = newAge
        age = "\(newAge)세"
        router.showToast("정보를 저장했어요.", seconds: 1.2)
    }
}

// MARK: - 등록된 기기 관리 (6034:11585, 6034:11624, 6034:11675)

struct MyDevicesScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @State private var confirm: ConfirmRequest?

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("등록된\n기기 관리")
                VStack(spacing: 14) {
                    ForEach(state.devices, id: \.self) { k in
                        ZStack(alignment: .topLeading) {
                            DeviceCardImage(key: k, robotX: 127, robotY: 39)
                            Text(DEVICES[k]!.name).pd(28, .semibold, lh: 1.3, tracking: -0.56).foregroundStyle(Color.dark50)
                                .frame(width: 361).position(x: 180.5, y: 217)
                            Button {
                                confirm = ConfirmRequest(text: Text("[\(DEVICES[k]!.name)]").font(.pd(28, .bold)) + Text("\n정말 삭제하시겠습니까?"), ok: "삭제") {
                                    withAnimation(.easeOut(duration: 0.3)) { state.devices.removeAll { $0 == k } }
                                }
                            } label: { Img("btn-minus").frame(width: 56, height: 56) }
                            .buttonStyle(.press(0.94))
                            .at(361 - 20 - 56, 20)
                        }
                        .frame(width: 361, height: 283, alignment: .topLeading)
                        .cardStyle()
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                    BlockButton(title: "기기 추가하기") { router.go(.devices) }
                }
            }
            TopBar()
            ConfirmModal(request: $confirm.animation(.easeOut(duration: 0.2)))
        }
        .onAppear {
            if state.devices.isEmpty { state.devices = DEVICE_ORDER }
        }
    }
}

// MARK: - 수익 관리 (6034:11435)

struct RevenueScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @State private var grown = false

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("수익 관리")
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("9월 수익").pd(30, .semibold, lh: 1)
                        Text("57,500원").pd(44, .bold, lh: 1).foregroundStyle(LinearGradient.v([.orange50, .orange40])).padding(.top, -2)
                        Text("지난 달보다 27,500원 늘었어요!").pd(24, lh: 1).foregroundStyle(Color.gray80).padding(.bottom, 8)
                        chart
                        VStack(alignment: .leading, spacing: 18) {
                            HStack(alignment: .top, spacing: 10) {
                                Img("crown").frame(width: 35, height: 29)
                                Text("수익 1위 책").pd(30, .medium, lh: 1).foregroundStyle(Color.orange50)
                            }
                            Text("해외 1인 가구를 위한\n명절 부엌").pd(28, .medium, lh: 1.3)
                            Text("50,000원").pd(40, .bold, lh: 1).foregroundStyle(Color.gray48)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 20)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.silver10))
                        BlockButton(title: "자세히 보기", bg: .gray48) { router.go(.revenueDetail) }
                    }
                    .foregroundStyle(Color.dark50)
                    .padding(.vertical, 28)
                    .padding(.horizontal, 20)
                    .cardStyle()

                    VStack(alignment: .leading, spacing: 16) {
                        Text("정산 계좌").pd(30, .semibold, lh: 1).foregroundStyle(Color.dark50)
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(spacing: 12) {
                                Img("bank-woori").frame(width: 40, height: 40).clipShape(Circle())
                                Text(state.bank).pd(32, .bold, lh: 1).foregroundStyle(Color.dark50)
                            }
                            Text(state.accountNumber).pd(32, lh: 1).foregroundStyle(Color.gray48)
                            Text(state.accountHolder).pd(32, lh: 1).foregroundStyle(Color.gray80)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 26)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.silver10))
                        BlockButton(title: "정보 수정하기", kind: .soft) { router.go(.account) }
                    }
                    .padding(.vertical, 28)
                    .padding(.horizontal, 20)
                    .cardStyle()
                }
            }
            TopBar()
        }
        .onAppear {
            withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.7)) { grown = true }
        }
    }

    private var chart: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 16).fill(LinearGradient.v([.silver5, .silver10]))
            Rectangle().fill(Color.dark20).frame(height: 1).padding(.horizontal, 20).padding(.bottom, 72)
            HStack(alignment: .bottom, spacing: 32) {
                bar(height: 100, amount: "30,000원", month: "8월", current: false)
                bar(height: 139, amount: "57,500원", month: "9월", current: true)
            }
            .padding(.bottom, 72)
        }
        .frame(height: 279)
    }

    private func bar(height: CGFloat, amount: String, month: String, current: Bool) -> some View {
        UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30)
            .fill(current ? AnyShapeStyle(LinearGradient.v([.orange50, .orange30])) : AnyShapeStyle(Color.gray80))
            .frame(width: 92, height: grown ? height : 0)
            .overlay(alignment: .top) {
                Text(amount).pd(24, current ? .medium : .regular, lh: 1).foregroundStyle(current ? Color.orange50 : .gray80)
                    .fixedSize().offset(y: -38)
            }
            .overlay(alignment: .bottom) {
                Text(month).pd(28, current ? .medium : .regular, lh: 1).foregroundStyle(current ? Color.dark50 : .gray80)
                    .fixedSize().offset(y: 42)
            }
    }
}

// MARK: - 정산 계좌 (6034:11497)

private let BANKS = ["우리은행", "국민은행", "신한은행", "하나은행", "농협은행", "카카오뱅크"]

struct AccountScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @State private var bank = ""
    @State private var number = ""
    @State private var holder = ""

    var body: some View {
        Screen {
            Page {
                PageTitle("계좌 정보", bottom: 24)
                Field(label: "은행") {
                    Menu {
                        Picker("은행", selection: $bank) {
                            ForEach(BANKS, id: \.self) { Text($0).tag($0) }
                        }
                    } label: {
                        HStack {
                            Text(bank).font(.pd(28, .medium)).tracking(-0.56).foregroundStyle(Color.dark50)
                            Spacer()
                            Img("ic-chevron-left").frame(width: 48, height: 48).rotationEffect(.degrees(-90))
                        }
                        .padding(.leading, 19).padding(.trailing, 11)
                        .frame(height: 72)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.silver5))
                        .bordered(.silver30, radius: 14)
                    }
                }
                Field(label: "계좌번호") { InputBox(text: $number, numeric: true) }
                Field(label: "예금주") { InputBox(text: $holder) }
                HStack(spacing: 11) {
                    BlockButton(title: "삭제", kind: .gray) { number = ""; holder = "" }
                    BlockButton(title: "저장", bg: .gray48) {
                        state.bank = bank
                        state.accountNumber = number
                        state.accountHolder = holder
                        router.back()
                        router.showToast("계좌 정보를 저장했어요.")
                    }
                }
            }
            TopBar(style: .white)
        }
        .onAppear {
            bank = state.bank
            number = state.accountNumber
            holder = state.accountHolder
        }
    }
}

// MARK: - 월별 수익 자세히 보기 (6034:11538, 6074:17028)

private let MONTHLY: [(label: String, items: [(String, String)])] = [
    ("2026년 9월", [("좋은 사과\n고르는 방법", "7,500"), ("목도리 모양을\n바꾸는 실 조임 요령", "2,500"), ("화랑대 숨은 맛집에\n담긴 이야기", "5,000")]),
    ("2026년 10월", [("해외 1인 가구를\n위한 명절 부엌", "50,000"), ("좋은 사과\n고르는 방법", "2,500")]),
]

struct RevenueDetailScreen: View {
    @State private var i = MONTHLY.count - 1

    var body: some View {
        Screen {
            Page {
                HStack(spacing: 12) {
                    let parts = MONTHLY[i].label.split(separator: " ")
                    (Text(String(parts[0]) + " ") + Text(String(parts[1])).font(.pd(36, .medium)))
                        .pd(36, lh: 1, tracking: -0.72).foregroundStyle(Color.dark50)
                    Spacer()
                    navButton(flip: false, enabled: i > 0) { i -= 1 }
                    navButton(flip: true, enabled: i < MONTHLY.count - 1) { i += 1 }
                }
                .padding(.bottom, 16)
                VStack(spacing: 16) {
                    ForEach(Array(MONTHLY[i].items.enumerated()), id: \.offset) { _, item in
                        VStack(alignment: .leading, spacing: 14) {
                            Text(item.0).pd(28, .semibold, lh: 1.3).foregroundStyle(Color.dark50)
                            (Text("수익 ") + Text("\(item.1)원").font(.pd(28, .semibold)).foregroundColor(.orange50))
                                .pd(28, lh: 1).foregroundStyle(Color.dark50)
                                .padding(.vertical, 14).padding(.horizontal, 20)
                                .background(RoundedRectangle(cornerRadius: 16).fill(.white))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 19)
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.silver5))
                        .bordered(.silver10, radius: 20)
                    }
                }
                .id(i)
                .transition(.opacity)
            }
            TopBar(style: .white)
        }
    }

    private func navButton(flip: Bool, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.easeOut(duration: 0.3)) { action() } } label: {
            Img("ic-chevron-left-white").frame(width: 40, height: 40).scaleEffect(x: flip ? -1 : 1)
                .frame(width: 56, height: 56)
                .background(Circle().fill(enabled ? Color.dark50 : .line))
        }
        .disabled(!enabled)
        .buttonStyle(.press(0.94))
    }
}

import SwiftUI

@main
struct OTPStudioApp: App {
    var body: some Scene {
        WindowGroup { StudioView() }
    }
}

struct StudioView: View {
    @AppStorage("studio.theme") private var theme = "system"
    @State private var selectedScenario = Scenario.success
    @State private var entries: [Entry] = []
    @State private var confirmClear = false
    private let accent = Color(red: 0.22, green: 0.48, blue: 0.98)
    private var surface: Color { Color(uiColor: .secondarySystemGroupedBackground) }

    enum Scenario: String, CaseIterable, Identifiable {
        case success = "Thành công"
        case invalid = "Mã không hợp lệ"
        case expired = "Mã hết hạn"
        case unavailable = "Dịch vụ gián đoạn"
        var id: String { rawValue }
        var icon: String {
            self == .success ? "checkmark.circle.fill" : "exclamationmark.circle.fill"
        }
    }

    struct Entry: Identifiable {
        let id = UUID()
        let date = Date()
        let scenario: Scenario
    }

    var body: some View {
        TabView {
            NavigationStack { dashboard }
                .tabItem { Label("Tổng quan", systemImage: "square.grid.2x2") }
            NavigationStack { history }
                .tabItem { Label("Nhật ký", systemImage: "clock.arrow.circlepath") }
            NavigationStack { settings }
                .tabItem { Label("Cài đặt", systemImage: "gearshape") }
        }
        .tint(accent)
        .preferredColorScheme(theme == "dark" ? .dark : theme == "light" ? .light : nil)
    }

    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("OTP Studio").font(.largeTitle.bold())
                        Text("Giao diện kiểm thử").font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(accent)
                        .frame(width: 48, height: 48)
                        .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 14) {
                    Label("OFFLINE PREVIEW", systemImage: "checkmark.shield.fill")
                        .font(.caption.weight(.semibold))
                    Text("Kiểm thử xác thực").font(.title.bold())
                    HStack(spacing: 12) {
                        metric("Phiên thử", entries.count)
                        metric("Thành công", entries.filter { $0.scenario == .success }.count)
                    }
                }
                .foregroundStyle(.white)
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    LinearGradient(colors: [Color(red: 0.08, green: 0.16, blue: 0.34), accent],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 26)
                )

                VStack(alignment: .leading, spacing: 16) {
                    Text("Phiên kiểm thử").font(.headline)
                    HStack {
                        Image(systemName: "iphone").foregroundStyle(accent)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Thiết bị mẫu").font(.subheadline.weight(.medium))
                            Text("TEST-001").font(.caption.monospaced()).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("Local").font(.caption.weight(.semibold)).foregroundStyle(accent)
                    }
                    Divider()
                    Picker("Kịch bản", selection: $selectedScenario) {
                        ForEach(Scenario.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }.pickerStyle(.menu)
                    Button {
                        entries.insert(Entry(scenario: selectedScenario), at: 0)
                    } label: {
                        Label("Xem kết quả mẫu", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .foregroundStyle(.white)
                            .background(accent, in: RoundedRectangle(cornerRadius: 16))
                    }.buttonStyle(.plain)
                }
                .padding(20)
                .background(surface, in: RoundedRectangle(cornerRadius: 24))
                Text("Kết quả gần nhất").font(.headline)
                if let latest = entries.first {
                    entryRow(latest).padding(16)
                        .background(surface, in: RoundedRectangle(cornerRadius: 20))
                } else {
                    Text("Chưa có kết quả.").font(.subheadline).foregroundStyle(.secondary)
                }
            }.padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
    }

    private func metric(_ label: String, _ count: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(count.formatted()).font(.title2.bold().monospacedDigit())
            Text(label).font(.caption)
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))
    }

    private func entryRow(_ item: Entry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: item.scenario.icon)
                .font(.title2)
                .foregroundStyle(item.scenario == .success ? Color.green : Color.orange)
            Text(item.scenario.rawValue).font(.subheadline.weight(.medium))
            Spacer()
            Text(item.date, style: .time).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var history: some View {
        Group {
            if entries.isEmpty {
                ContentUnavailableView("Chưa có nhật ký", systemImage: "clock")
            } else {
                List(entries) { item in entryRow(item) }
            }
        }
        .navigationTitle("Nhật ký")
        .toolbar {
            if !entries.isEmpty {
                Button("Xóa", role: .destructive) { confirmClear = true }
            }
        }
        .confirmationDialog("Xóa nhật ký mẫu?", isPresented: $confirmClear, titleVisibility: .visible) {
            Button("Xóa nhật ký", role: .destructive) { entries.removeAll() }
            Button("Hủy", role: .cancel) {}
        }
    }

    private var settings: some View {
        Form {
            Section("Giao diện") {
                Picker("Chủ đề", selection: $theme) {
                    Text("Hệ thống").tag("system")
                    Text("Sáng").tag("light")
                    Text("Tối").tag("dark")
                }
            }
            Section("Thông tin") {
                LabeledContent("Phiên bản", value: "1.0")
                LabeledContent("Môi trường", value: "Offline preview")
            }
        }.navigationTitle("Cài đặt")
    }
}

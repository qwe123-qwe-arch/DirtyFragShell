import SwiftUI

struct ContentView: View {
    @State private var bootAutoStart = false
    @State private var autoRetry = true
    @State private var keepAwake = true
    @State private var phase: Double = 0
    @State private var logs: [String] = [
        "[init] 壳层启动，未加载任何内核组件",
        "[init] 平台：iOS（无 dfroot.ko 支持）"
    ]
    @State private var showAlert = false

    private let bg = LinearGradient(
        colors: [Color(red: 0.07, green: 0.05, blue: 0.11),
                 Color(red: 0.13, green: 0.09, blue: 0.20)],
        startPoint: .top, endPoint: .bottom
    )
    private let accent = Color(red: 0.62, green: 0.45, blue: 1.0)

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    header
                    statusCard
                    progressCard
                    switchCard
                    logCard
                    actionButton
                    footnote
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 20)
            }
        }
        .alert("无法执行", isPresented: $showAlert) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("该功能依赖 Android 内核模块（dfroot.ko）与内核提权链，iOS 上不存在对等机制。此版本仅保留界面。")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("DirtyFrag")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            Text("iOS 移植壳 · 界面演示")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusCard: some View {
        VStack(spacing: 0) {
            row("内核模块", "dfroot.ko", "不可用", .red)
            divider
            row("SU 守护进程", "dfroot:boot", "未运行", .orange)
            divider
            row("Exploit 阶段", "exploitPhase", phase > 0 ? "已触发" : "未开始", accent)
        }
        .background(cardBG)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("两段进度")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.6))
            HStack(spacing: 8) {
                segment(filled: phase >= 0.5)
                segment(filled: phase >= 1.0)
            }
            .frame(height: 8)
            Slider(value: $phase, in: 0...1, step: 0.5)
                .tint(accent)
                .onChange(of: phase) { _, v in
                    logs.append("[ui] 进度设为 \(Int(v * 100))%")
                }
        }
        .padding(16)
        .background(cardBG)
    }

    private var switchCard: some View {
        VStack(spacing: 12) {
            toggleRow("开机自启", $bootAutoStart)
            toggleRow("自动重试", $autoRetry)
            toggleRow("保持唤醒", $keepAwake)
        }
        .padding(16)
        .background(cardBG)
    }

    private var logCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("日志")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Button("清空") { logs.removeAll() }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(accent)
            }
            ForEach(Array(logs.suffix(8).enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .background(cardBG)
    }

    private var actionButton: some View {
        Button {
            logs.append("[exploit] 尝试启动 → 内核组件缺失，终止")
            logs.append("[exploit] iOS: kernel module loading unsupported")
            showAlert = true
        } label: {
            Text("执行提权")
                .font(.system(size: 16, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(accent.opacity(0.9))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var footnote: some View {
        Text("原包为 Android 内核提权工具（df.root / libdfroot.so / dfroot.ko）。iOS 端无法加载内核模块，界面以下功能均为占位。")
            .font(.system(size: 11))
            .foregroundStyle(.white.opacity(0.4))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var cardBG: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
    }

    private var divider: some View {
        Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1)
    }

    private func row(_ title: String, _ sub: String, _ value: String, _ color: Color) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                Text(sub).font(.system(size: 11, design: .monospaced)).foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .bold))
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(color.opacity(0.18))
                .foregroundStyle(color)
                .clipShape(Capsule())
        }
        .padding(14)
    }

    private func segment(filled: Bool) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.12))
                RoundedRectangle(cornerRadius: 4)
                    .fill(accent)
                    .frame(width: filled ? geo.size.width : 0)
                    .animation(.easeOut(duration: 0.25), value: filled)
            }
        }
    }

    private func toggleRow(_ title: String, _ binding: Binding<Bool>) -> some View {
        HStack {
            Text(title).font(.system(size: 14, weight: .medium)).foregroundStyle(.white)
            Spacer()
            Toggle("", isOn: binding)
                .labelsHidden()
                .tint(accent)
        }
    }
}

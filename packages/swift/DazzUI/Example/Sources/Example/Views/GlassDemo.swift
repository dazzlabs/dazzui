#if os(macOS)
  import DazzUI
  import SwiftUI

  /// Two renderings of the same controls share one set of preview state.
  struct GlassDemo: View {
    @State private var dark: Bool
    @State private var feedback = ProcessInfo.processInfo.arguments.contains("-feedback")
    @State private var unlocked = false
    @State private var failed = false
    @State private var showNotice = true
    @State private var expanded = false
    @State private var downloadPaused = false
    @State private var source = "英语"
    @State private var target = "简体中文"
    @State private var captureAction = ""
    @State private var paused = false
    @State private var locked = false
    @State private var large = false
    @State private var stopped = false

    init(dark: Bool) {
      _dark = State(initialValue: dark)
    }

    var body: some View {
      comparison
        .theme(dark ? ThemeName.brightDark : .brightLight)
        .preferredColorScheme(dark ? .dark : .light)
    }

    private struct GlassStatus: View {
      @Environment(\.isGlassActive) private var active
      var body: some View {
        if !active { Text("系统不支持或已降低透明度，两侧均使用标准材质").font(.caption) }
      }
    }

    private var comparison: some View {
      VStack(spacing: 16) {
        HStack {
          Text("组合控件材质对比").font(.system(size: 23, weight: .semibold))
          Spacer()
          SegmentedControl(
            items: [
              SegmentedItem(value: false, label: "工具栏"), SegmentedItem(value: true, label: "操作与反馈"),
            ],
            value: feedback, onValueChange: { feedback = $0 }
          ).fixedSize()
          Spacer()
          GlassStatus().surfaceMaterial(.glass)
          DazzUI.IconButton(
            label: dark ? "浅色" : "深色", variant: .recessed, action: { dark.toggle() }
          ) {
            Image(systemName: dark ? "sun.max" : "moon")
          }
        }
        HStack(spacing: 20) {
          column(.standard)
          column(.glass)
        }
      }
      .padding(24)
      .background(Color(nsColor: .windowBackgroundColor))
    }

    private func column(_ material: SurfaceMaterial) -> some View {
      VStack(spacing: 14) {
        Text(material == .glass ? "液态玻璃" : "标准材质")
          .font(.headline).frame(maxWidth: .infinity, alignment: .leading)
        if feedback {
          sample("解锁完整版", colors: [.orange, .yellow]) { unlock }
          sample("消息提示", colors: [.mint, .cyan]) {
            VStack(spacing: 12) {
              notice
              SwiftUI.Button(failed ? "查看成功提示" : "查看失败提示") {
                failed.toggle()
                showNotice = true
              }.buttonStyle(.plain).font(.caption).foregroundStyle(.secondary)
            }
          }
          sample("模型下载", colors: [.indigo, .blue]) {
            VStack(spacing: 10) {
              downloads
              HStack {
                Text("本地翻译模型").font(.caption)
                DazzUI.Button(downloadPaused ? "继续" : "暂停", size: .small, variant: .recessed) {
                  downloadPaused.toggle()
                }
              }
              .opacity(expanded ? 1 : 0)
              .allowsHitTesting(expanded)
              .accessibilityHidden(!expanded)
            }
          }
        } else {
          sample("语言选择器", colors: [.teal, .blue]) { languages }
          sample("截图操作栏", colors: [.orange, .pink]) { capture }
          sample("实时字幕", colors: [.indigo, .purple]) { captions }
        }
      }
      .surfaceMaterial(material)
    }

    private func sample<V: View>(_ title: String, colors: [Color], @ViewBuilder controls: () -> V)
      -> some View
    {
      VStack(alignment: .leading, spacing: 0) {
        Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
        controls().frame(maxWidth: .infinity, maxHeight: .infinity)
      }
      .padding(14)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background {
        ZStack {
          LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            .opacity(0.20)
          GeometryReader { proxy in
            let width = proxy.size.width
            ForEach(0..<3) { i in
              Capsule().fill(colors[i % 2].opacity(0.20))
                .frame(width: width * 0.24, height: width * 0.60)
                .rotationEffect(.degrees(38))
                .position(x: width * (0.23 + Double(i) * 0.27), y: proxy.size.height * 0.68)
            }
          }
        }
      }
      .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var vars: ThemeVariables { Theme(dark ? .brightDark : .brightLight).vars }

    private var unlock: some View {
      HStack(spacing: 22) {
        unlockButton(compact: false)
        unlockButton(compact: true)
      }
    }

    private func unlockButton(compact: Bool) -> some View {
      Pressable(action: { unlocked.toggle() }, cornerRadius: 14) { state in
        let active = unlocked || state.hovered
        let gold = vars.warn.opacity(state.pressed ? 0.48 : active ? 0.32 : 0.18)
        let phase: ControlState = state.pressed ? .pressed : active ? .hovered : .normal
        HStack(spacing: 6) {
          Image(systemName: unlocked ? "checkmark" : "key.fill")
            .font(.system(size: 11, weight: .bold))
            .frame(width: 20, height: 20)
            .background(vars.warn.opacity(0.25), in: Circle())
          if !compact {
            Text(unlocked ? "完整版已解锁" : "解锁完整版")
              .font(.system(size: 12, weight: .semibold))
            Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
          }
        }
        .foregroundStyle(vars.controlColor(.tinted, .content, tint: .warning, state: phase))
        .padding(.leading, 4).padding(.trailing, compact ? 4 : 9)
        .frame(height: 28)
        .controlSurfaceItem(state, cornerRadius: 14)
        .controlSurface(
          cornerRadius: 14,
          standardBackground: vars.controlColor(.tinted, .surface, tint: .warning, state: phase),
          glassTint: gold
        )
      }
      .accessibilityLabel(unlocked ? "重置解锁示例" : "解锁完整版")
    }

    @ViewBuilder private var notice: some View {
      if showNotice {
        DazzUI.Toast(
          tint: failed ? .danger : .success, onDismiss: { showNotice = false },
          dismissLabel: "关闭",
          leading: {
            Image(systemName: failed ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
          },
          message: { Text(failed ? "下载中断，请检查网络" : "翻译结果已复制") },
          trailing: {
            DazzUI.Button(failed ? "重试" : "撤销", size: .small, variant: .recessed) {
              if failed { failed = false } else { showNotice = false }
            }
          }
        )
      } else {
        DazzUI.Button("显示消息", variant: .recessed) { showNotice = true }
      }
    }

    private var downloads: some View {
      HStack(spacing: 22) {
        downloadButton(compact: false)
        downloadButton(compact: true)
      }
    }

    private func downloadButton(compact: Bool) -> some View {
      let radius: CGFloat = compact ? 18 : 14
      return Pressable(action: { expanded.toggle() }, cornerRadius: radius) { state in
        HStack(spacing: 10) {
          ZStack {
            Circle().stroke(.secondary.opacity(0.22), lineWidth: 2.5)
            Circle().trim(from: 0, to: 0.64)
              .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
              .rotationEffect(.degrees(-90))
            Image(systemName: downloadPaused ? "pause.fill" : "arrow.down")
              .font(.system(size: 12, weight: .bold))
          }
          .frame(width: 23, height: 23)
          if !compact {
            VStack(alignment: .leading, spacing: 3) {
              Text(downloadPaused ? "下载已暂停" : "正在下载模型").font(.system(size: 12, weight: .semibold))
              Text("640 MB / 1 GB").font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Text("64%").font(.system(size: 12, weight: .medium)).monospacedDigit()
            Image(systemName: expanded ? "chevron.up" : "chevron.down").font(.system(size: 10))
          }
        }
        .padding(.horizontal, compact ? 6 : 13)
        .frame(height: compact ? 35 : 52)
        .controlSurfaceItem(
          state, selected: expanded, cornerRadius: radius,
          standardBackground: Color.accentColor.opacity(
            state.pressed ? 0.22 : expanded ? 0.16 : state.hovered ? 0.09 : 0)
        )
        .controlSurface(
          cornerRadius: radius, standardBackground: Color(nsColor: .controlBackgroundColor))
      }
      .accessibilityLabel("模型下载进度 64%")
    }

    private var languages: some View {
      HStack(spacing: 3) {
        language($source)
        DazzUI.IconButton(
          label: "交换语言", size: .small, variant: .recessed,
          action: {
            (source, target) = (target, source)
          }
        ) { Image(systemName: "arrow.left.arrow.right") }
        language($target)
      }
      .padding(6)
      .controlSurface(cornerRadius: 24, standardBackground: Color(nsColor: .controlBackgroundColor))
    }

    private func language(_ value: Binding<String>) -> some View {
      let items = ["英语", "简体中文", "日语", "韩语", "法语"].map { name in
        DazzUI.MenuItem(name, checked: value.wrappedValue == name) {
          value.wrappedValue = name
        }
      }
      return DazzUI.Menu(items: items, align: .center) { menu in
        DazzUI.Toggle(
          pressed: menu.open, tint: menu.open ? .primary : .neutral,
          accessibilityName: value.wrappedValue,
          action: menu.toggle
        ) {
          HStack(spacing: 5) {
            Text(value.wrappedValue)
            Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold))
          }
        }
      }
      .menuPresentation(.native)
      .fixedSize()
    }

    private var capture: some View {
      HStack(spacing: 4) {
        DazzUI.IconButton(label: "取消", action: { captureAction = "已取消" }) {
          Image(systemName: "xmark")
        }
        DazzUI.Button("重选", variant: .plain, tint: .neutral, leading: Image(systemName: "crop")) {
          captureAction = "重新选择区域"
        }
        DazzUI.Button(
          "复制", variant: .plain, tint: .neutral, leading: Image(systemName: "doc.on.doc")
        ) {
          captureAction = "已复制"
        }
        DazzUI.Button("提取并翻译", variant: .filled) { captureAction = "已提取并翻译" }
      }
      .padding(6)
      .controlSurface(cornerRadius: 24, standardBackground: Color(nsColor: .controlBackgroundColor))
      .overlay(alignment: .bottom) {
        Text(captureAction).font(.caption).offset(y: 22)
      }
    }

    private var captions: some View {
      VStack(spacing: 9) {
        HStack(spacing: 6) {
          Circle().fill(stopped ? Color.secondary : paused ? .orange : .green).frame(
            width: 7, height: 7)
          Text("\(source) → \(target)").font(.system(size: 12, weight: .medium))
          SwiftUI.Divider().frame(height: 14)
          DazzUI.Toggle(
            pressed: paused, tint: paused ? .primary : .neutral, enabled: !stopped && !locked,
            glyphOnly: true,
            accessibilityName: paused ? "继续" : "暂停", action: { paused.toggle() }
          ) {
            Image(systemName: paused ? "play.fill" : "pause.fill")
          }
          DazzUI.Toggle(
            pressed: large, tint: large ? .primary : .neutral, enabled: !locked, glyphOnly: true,
            accessibilityName: "大号字幕", action: { large.toggle() }
          ) {
            Image(systemName: "textformat.size")
          }
          DazzUI.Toggle(
            pressed: locked, tint: locked ? .primary : .neutral, glyphOnly: true,
            accessibilityName: locked ? "解锁" : "锁定", action: { locked.toggle() }
          ) {
            Image(systemName: locked ? "lock" : "lock.open")
          }
          DazzUI.IconButton(
            label: stopped ? "开始" : "停止", enabled: !locked,
            action: {
              stopped.toggle()
              paused = false
            }
          ) { Image(systemName: stopped ? "mic" : "stop.fill") }
        }
        .padding(.leading, 14).padding(.trailing, 6).padding(.vertical, 5)
        .controlSurface(
          cornerRadius: 24, standardBackground: Color(nsColor: .controlBackgroundColor))
        Text(stopped ? "字幕已停止" : paused ? "字幕已暂停" : "我们从这里开始。")
          .font(.system(size: large ? 19 : 15, weight: .medium))
          .foregroundStyle(.white).padding(.horizontal, 16).padding(.vertical, 6)
          .background(Color.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 8))
      }
    }
  }
#endif

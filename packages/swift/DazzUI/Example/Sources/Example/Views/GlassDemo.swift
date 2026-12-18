#if os(macOS)
  import DazzUI
  import SwiftUI

  /// Two renderings of the same controls share one set of preview state.
  struct GlassDemo: View {
    @State private var dark: Bool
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
        sample("语言选择器", colors: [.teal, .blue]) { languages }
        sample("截图操作栏", colors: [.orange, .pink]) { capture }
        sample("实时字幕", colors: [.indigo, .purple]) { captions }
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

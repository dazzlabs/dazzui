import DazzUI
import SwiftUI

/// A working settings window for checking composition across multiple panes.
struct SettingsDemo: View {
  @Environment(\.theme) private var theme
  @State var pane = "翻译"
  @State private var panel: String?
  @State private var display = "跟随系统"
  @State private var fallback = "简体中文"
  @State private var enabled = true
  @State private var submit = "Enter"
  @State private var confirmReset = false
  @State private var favorites = ["简体中文", "English", "日本語"]
  private let languages = ["简体中文", "English", "日本語", "Français"]

  var body: some View {
    HStack(spacing: 0) {
      DazzUI.Sidebar(collapsible: .none) {
        SidebarContent {
          SidebarGroup { menu(["外观", "快捷键"]) }
          SidebarGroup("服务") { menu(["翻译"]) }
          SidebarGroup("支持") { menu(["许可证", "关于"]) }
        }
      }
      SettingsPage(alignment: .top) {
        switch pane {
        case "外观":
          PreferenceSection(label: "界面") {
            PreferenceRow(title: "显示语言", trailing: {
              picker(["跟随系统"] + languages, $display)
            })
          }
        case "快捷键":
          PreferenceSection(label: "全局快捷键", footer: "在任何应用中都可以使用。") {
            PreferenceRow(title: "显示迷你窗口", trailing: { Text("⌥ Space") })
            PreferenceRow(title: "划词翻译", trailing: { Text("⌥ D") })
            PreferenceRow(title: "截图翻译", trailing: { Text("⌥ S") })
            PreferenceRow(title: "剪贴板翻译", trailing: { Text("⌥ V") })
          }
          PreferenceSection(label: "应用内快捷键", footer: "仅在当前应用中生效。") {
            PreferenceRow(title: "提交翻译", trailing: { picker(["Enter", "⌘ Enter"], $submit) })
          }
          PreferenceSection(label: "恢复默认设置") {
            PreferenceRow(title: "重置快捷键", trailing: {
              DazzUI.Button("恢复默认设置…", size: .small, variant: .recessed, enabled: submit != "Enter") {
                confirmReset = true
              }
            })
          }
          .alert("重置快捷键", isPresented: $confirmReset) {
            SwiftUI.Button("取消", role: .cancel) {}
            SwiftUI.Button("重置") { submit = "Enter" }
          }
        case "关于":
          PreferenceSection(label: "关于") {
            PreferenceRow(title: "DazzUI", subtitle: "SwiftUI · 设置示例")
          }
        default:
          translation
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .background(theme.vars.colorSurface)
    .foregroundStyle(theme.vars.colorContent)
    .font(theme.vars.bodyMedium.font)
    .windowDialog(isPresented: Binding(get: { panel != nil }, set: { if !$0 { panel = nil } })) {
      Dialog(onDismiss: { panel = nil }) {
        DialogHeader(panel ?? "")
        DialogBody {
          if panel == "常用语言" {
            PreferenceSection {
              ForEach(languages, id: \.self) { name in
                PreferenceRow(title: name, trailing: {
                  Switch(checked: favorites.contains(name), onCheckedChange: { selected in
                    if selected { favorites.append(name) } else { favorites.removeAll { $0 == name } }
                  })
                })
              }
            }
          } else {
            PreferenceSection {
              PreferenceRow(title: panel == "许可证" ? "授权状态" : "服务状态",
                trailing: { Text(panel == "许可证" ? "未激活" : "可用") })
            }
          }
        }
        DialogFooter { DazzUI.Button("完成") { panel = nil } }
      }
    }
  }

  private func menu(_ items: [String]) -> some View {
    SidebarMenu {
      ForEach(items, id: \.self) { item in
        SidebarMenuItem {
          SidebarMenuButton(active: pane == item, action: {
            if item == "许可证" { panel = item } else { pane = item }
          }) { Text(item) }
        }
      }
    }
  }

  private func picker(_ values: [String], _ value: Binding<String>) -> some View {
    Select(options: values.map { SelectOption(value: $0, label: $0) }, selection: value)
  }

  @ViewBuilder private var translation: some View {
    PreferenceSection(label: "可用服务", variant: .grouped) {
      ForEach(["系统翻译", "本地翻译", "云端翻译"], id: \.self) { name in
        PreferenceRow(title: name, onOpen: { panel = name }, trailing: {
          if name == "系统翻译" { Badge("默认", size: .small) }
        })
      }
    }
    PreferenceSection(label: "常用语言") {
      PreferenceRow(title: "语言列表", subtitle: favorites.isEmpty ? "未设置" : favorites.joined(separator: " · "),
        onOpen: { panel = "常用语言" })
    }
    PreferenceSection(label: "翻译目标") {
      PreferenceRow(title: "英语", trailing: { Text("简体中文") })
      PreferenceRow(title: "简体中文", trailing: { Text("English") })
    }
    PreferenceSection(label: "回退语言") {
      PreferenceRow(title: "未匹配到翻译目标时使用", trailing: {
        picker(languages, $fallback).disabled(!enabled)
        Switch(checked: enabled, onCheckedChange: { enabled = $0 })
      })
    }
  }
}

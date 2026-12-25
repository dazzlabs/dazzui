import SwiftUI
import DazzUIMobile

// MARK: - TextField

struct TextFieldExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var displayName = "Alex Rivera"
  @State private var roundedInput = ""
  @State private var email = "alex@example.com"
  @State private var amount = 42.5
  @State private var password = "example-passphrase"
  @State private var confirmPassword = "example-passphrase"
  @State private var showPassword = false
  @State private var expandingNote = "Adaptive vertical text field grows smoothly as you add lines."
  @State private var editorText = "Native TextEditor for longer multi-paragraph notes and comments."
  @State private var submittedMessage = "Press Return in a field to test onSubmit."

  private static let amountFormatter: NumberFormatter = {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.minimumFractionDigits = 0
    formatter.maximumFractionDigits = 2
    return formatter
  }()

  private var emailLooksValid: Bool {
    email.contains("@") && email.contains(".")
  }

  private var passwordsMatch: Bool {
    !password.isEmpty && password == confirmPassword
  }

  var body: some View {
    Form {
      Section("Text Field Styles") {
        TextField("Display Name", text: $displayName)
          .submitLabel(.done)
          .onSubmit { submittedMessage = "Submitted display name: \(displayName)" }
          .listRowBackground(palette.cell)

        TextField("Rounded border style", text: $roundedInput)
          .textFieldStyle(.roundedBorder)
          .submitLabel(.send)
          .onSubmit { submittedMessage = "Submitted rounded input: \(roundedInput)" }
          .listRowBackground(palette.cell)

        HStack {
          Text(submittedMessage)
            .font(.caption)
            .foregroundStyle(palette.colorContentSecondary)
          Spacer()
          Text("\(displayName.count) chars")
            .font(.caption.weight(.medium))
            .monospacedDigit()
            .foregroundStyle(palette.accentText)
        }
        .listRowBackground(palette.cell)
      }

      Section("Formatted & Validated Input") {
        HStack {
          TextField("Email Address", text: $email)
            #if os(iOS)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            #endif
            .autocorrectionDisabled()

          ExampleIconView(emailLooksValid ? .checkCircleFilled : .alertCircle, size: 18)
            .foregroundStyle(emailLooksValid ? palette.successText : palette.warnText)
        }
        .listRowBackground(palette.cell)

        LabeledContent("Numeric Value") {
          TextField("Amount", value: $amount, formatter: Self.amountFormatter)
            .multilineTextAlignment(.trailing)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
        }
        .listRowBackground(palette.cell)
      }

      Section("Secure Input") {
        HStack(spacing: 8) {
          Group {
            if showPassword {
              TextField("Password", text: $password)
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
                .autocorrectionDisabled()
            } else {
              SecureField("Password", text: $password)
            }
          }

          Button {
            showPassword.toggle()
          } label: {
            ExampleIconView(showPassword ? .eyeOff : .eye, size: 18)
              .foregroundStyle(palette.colorContentSecondary)
          }
          .buttonStyle(.plain)
          .accessibilityLabel(showPassword ? "Hide password" : "Show password")
        }
        .listRowBackground(palette.cell)

        SecureField("Confirm Password", text: $confirmPassword)
          .listRowBackground(palette.cell)

        HStack(spacing: 6) {
          ExampleIconView(passwordsMatch ? .shieldCheck : .shieldX, size: 14)
          Text(passwordsMatch ? "Passphrases match" : "Passphrases do not match")
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(passwordsMatch ? palette.successText : palette.dangerText)
        .listRowBackground(palette.cell)
      }

      Section("Multiline Input") {
        TextField("Expanding Note", text: $expandingNote, axis: .vertical)
          .lineLimit(3...6)
          .listRowBackground(palette.cell)

        VStack(alignment: .leading, spacing: 6) {
          Text("TextEditor")
            .font(.caption.weight(.medium))
            .foregroundStyle(palette.colorContentSecondary)
          TextEditor(text: $editorText)
            .frame(minHeight: 96)
            .padding(6)
            .background(palette.colorSurfaceInset, in: RoundedRectangle(cornerRadius: 8))
            .overlay(
              RoundedRectangle(cornerRadius: 8)
                .strokeBorder(palette.separator, lineWidth: 1)
            )
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Disabled States") {
        TextField("Disabled Field", text: .constant("Read-only text value"))
          .disabled(true)
          .listRowBackground(palette.cell)

        SecureField("Disabled Secure Field", text: .constant("secret-value"))
          .disabled(true)
          .listRowBackground(palette.cell)
      }
    }
    .formStyle(.grouped)
    .mobileBackground()
  }
}

// MARK: - Search

struct SearchExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var query = ""
  @State private var scope: SearchScopeOption = .all

  private var trimmedQuery: String {
    query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  }

  private var filteredItems: [SearchCatalogItem] {
    SearchCatalogItem.catalog.filter { item in
      let matchesScope = scope == .all || item.scope == scope
      guard matchesScope else { return false }
      if trimmedQuery.isEmpty { return true }
      return item.name.lowercased().contains(trimmedQuery)
        || item.detail.lowercased().contains(trimmedQuery)
        || item.scope.title.lowercased().contains(trimmedQuery)
    }
  }

  var body: some View {
    List {
      Section("Filter Controls") {
        Picker("Scope", selection: $scope) {
          ForEach(SearchScopeOption.allCases) { option in
            Text(option.title).tag(option)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            ForEach(["Picker", "Surface", "Slider", "Badge", "Alert"], id: \.self) { term in
              Button {
                query = query == term ? "" : term
              } label: {
                Text(term)
                  .font(.caption.weight(.medium))
              }
              .buttonStyle(.bordered)
              #if os(iOS)
              .buttonBorderShape(.capsule)
              #endif
              .controlSize(.small)
              .tint(query.caseInsensitiveCompare(term) == .orderedSame ? palette.accent : palette.colorContentSecondary)
            }
          }
          .padding(.vertical, 2)
        }
        .listRowBackground(palette.cell)

        if !trimmedQuery.isEmpty || scope != .all {
          HStack {
            Text("\(filteredItems.count) matching items")
              .font(.caption)
              .monospacedDigit()
              .foregroundStyle(palette.colorContentSecondary)
            Spacer()
            Button("Clear Filters") {
              query = ""
              scope = .all
            }
            .buttonStyle(.borderless)
            .font(.caption.weight(.semibold))
          }
          .listRowBackground(palette.cell)
        }
      }

      Section {
        if filteredItems.isEmpty {
          VStack(spacing: 8) {
            ExampleIconView(.search, size: 24)
              .foregroundStyle(palette.colorContentSubtle)
            Text("No results for \"\(query)\"")
              .font(.headline)
              .foregroundStyle(palette.colorContent)
            Text("Try another keyword or switch the active scope.")
              .font(.subheadline)
              .foregroundStyle(palette.colorContentSecondary)
              .multilineTextAlignment(.center)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 20)
          .listRowBackground(palette.cell)
        } else {
          ForEach(filteredItems) { item in
            HStack(spacing: 12) {
              ExampleIconView(item.icon, size: 16)
                .foregroundStyle(palette.ink(for: item.tone))
                .frame(width: 28, height: 28)
                .background(palette.surface(for: item.tone), in: RoundedRectangle(cornerRadius: 7))

              VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                  .font(.body.weight(.medium))
                  .foregroundStyle(palette.colorContent)
                Text(item.detail)
                  .font(.caption)
                  .foregroundStyle(palette.colorContentSecondary)
              }

              Spacer()

              Text(item.scope.title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(palette.ink(for: item.tone))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(palette.surface(for: item.tone), in: Capsule())
            }
            .listRowBackground(palette.cell)
          }
        }
      } header: {
        Text("Results (\(filteredItems.count))")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    #if os(iOS) || os(macOS)
    .searchable(text: $query, prompt: "Search controls, tokens, or symbols") {
      ForEach(["Picker", "Surface", "Slider", "Badge"], id: \.self) { suggestion in
        Text(suggestion).searchCompletion(suggestion)
      }
    }
    .searchScopes($scope) {
      ForEach(SearchScopeOption.allCases) { option in
        Text(option.title).tag(option)
      }
    }
    #else
    .searchable(text: $query, prompt: "Search controls, tokens, or symbols")
    #endif
    .mobileBackground()
  }
}

private enum SearchScopeOption: String, CaseIterable, Identifiable, Hashable {
  case all
  case controls
  case tokens
  case symbols

  var id: String { rawValue }

  var title: String {
    switch self {
    case .all: return "All"
    case .controls: return "Controls"
    case .tokens: return "Tokens"
    case .symbols: return "Symbols"
    }
  }
}

private struct SearchCatalogItem: Identifiable {
  let id: String
  let name: String
  let detail: String
  let icon: ExampleIcon
  let scope: SearchScopeOption
  let tone: MobileTone

  static let catalog: [SearchCatalogItem] = [
    SearchCatalogItem(id: "button", name: "Button", detail: "Prominent, bordered, and role actions", icon: .handTap, scope: .controls, tone: .accent),
    SearchCatalogItem(id: "slider", name: "Slider", detail: "Continuous and stepped range adjustment", icon: .sliders, scope: .controls, tone: .info),
    SearchCatalogItem(id: "picker", name: "DatePicker", detail: "Compact, graphical, and bounded dates", icon: .calendar, scope: .controls, tone: .accent),
    SearchCatalogItem(id: "alert", name: "Alert", detail: "Modal confirmation and error prompts", icon: .alertTriangle, scope: .controls, tone: .warning),
    SearchCatalogItem(id: "surface", name: "Surface Token", detail: "Primary canvas, cell, and inset grounds", icon: .layers, scope: .tokens, tone: .neutral),
    SearchCatalogItem(id: "accent", name: "Accent Token", detail: "Primary tint and legible on-accent ink", icon: .droplet, scope: .tokens, tone: .accent),
    SearchCatalogItem(id: "hairline", name: "Hairline Token", detail: "Separator and semantic border strokes", icon: .lines, scope: .tokens, tone: .info),
    SearchCatalogItem(id: "badge", name: "Status Badge", detail: "Vector icon with tonal wash capsule", icon: .badgeCheck, scope: .symbols, tone: .success),
    SearchCatalogItem(id: "bell", name: "Notification Bell", detail: "Alert indicator icon for feeds", icon: .bellBadge, scope: .symbols, tone: .danger),
  ]
}

// MARK: - Slider

struct SliderExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var continuousValue = 64.0
  @State private var isDraggingContinuous = false
  @State private var steppedValue = 5.0
  @State private var volume = 0.72
  @State private var warningLevel = 0.45
  @State private var dangerLimit = 0.8

  var body: some View {
    List {
      Section("Continuous Slider") {
        VStack(alignment: .leading, spacing: 8) {
          HStack {
            Text("Brightness")
              .font(.subheadline.weight(.medium))
              .foregroundStyle(palette.colorContent)
            Spacer()
            Text("\(Int(continuousValue.rounded()))%")
              .font(.caption.weight(.semibold))
              .monospacedDigit()
              .foregroundStyle(isDraggingContinuous ? palette.onAccent : palette.accentText)
              .padding(.horizontal, 8)
              .padding(.vertical, 3)
              .background(
                isDraggingContinuous ? palette.accent : palette.accentSurface,
                in: Capsule()
              )
          }

          Slider(
            value: $continuousValue,
            in: 0...100,
            onEditingChanged: { editing in
              isDraggingContinuous = editing
            }
          )
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Stepped Slider") {
        VStack(alignment: .leading, spacing: 10) {
          HStack {
            Text("Step Interval")
              .font(.subheadline.weight(.medium))
              .foregroundStyle(palette.colorContent)
            Spacer()
            Text("Level \(Int(steppedValue)) / 10")
              .font(.caption.weight(.medium))
              .monospacedDigit()
              .foregroundStyle(palette.colorContentSecondary)
          }

          Slider(value: $steppedValue, in: 0...10, step: 1) {
            Text("Level")
          } minimumValueLabel: {
            Text("0")
              .font(.caption)
              .monospacedDigit()
              .foregroundStyle(palette.colorContentSubtle)
          } maximumValueLabel: {
            Text("10")
              .font(.caption)
              .monospacedDigit()
              .foregroundStyle(palette.colorContentSubtle)
          }

          HStack(spacing: 8) {
            ForEach([0.0, 5.0, 10.0], id: \.self) { preset in
              Button("\(Int(preset))") {
                steppedValue = preset
              }
              .buttonStyle(.bordered)
              .controlSize(.small)
            }
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Labeled & Semantic Tints") {
        VStack(alignment: .leading, spacing: 14) {
          Slider(value: $volume, in: 0...1) {
            Text("Volume")
          } minimumValueLabel: {
            ExampleIconView(.speakerLow, size: 16)
              .foregroundStyle(palette.colorContentSecondary)
          } maximumValueLabel: {
            ExampleIconView(.speakerHigh, size: 16)
              .foregroundStyle(palette.accentText)
          }

          VStack(alignment: .leading, spacing: 4) {
            HStack {
              Text("Warning Threshold")
                .font(.caption.weight(.medium))
                .foregroundStyle(palette.warnText)
              Spacer()
              Text("\(Int((warningLevel * 100).rounded()))%")
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(palette.colorContentSecondary)
            }
            Slider(value: $warningLevel, in: 0...1)
              .tint(palette.warn)
          }

          VStack(alignment: .leading, spacing: 4) {
            HStack {
              Text("Critical Limit")
                .font(.caption.weight(.medium))
                .foregroundStyle(palette.dangerText)
              Spacer()
              Text("\(Int((dangerLimit * 100).rounded()))%")
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(palette.colorContentSecondary)
            }
            Slider(value: $dangerLimit, in: 0...1)
              .tint(palette.danger)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }

      Section("Disabled State") {
        VStack(alignment: .leading, spacing: 6) {
          LabeledContent("Locked Value", value: "60%")
          Slider(value: .constant(0.6), in: 0...1)
            .disabled(true)
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

// MARK: - Stepper

struct StepperExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var quantity = 3
  @State private var percentage = 50
  @State private var sampleFontSize = 16
  @State private var qualityIndex = 1

  private let qualityLevels: [(label: String, tone: MobileTone)] = [
    ("Low", .neutral),
    ("Balanced", .info),
    ("High", .success),
    ("Maximum", .warning),
  ]

  var body: some View {
    List {
      Section("Bounded Range") {
        Stepper(value: $quantity, in: 1...20) {
          HStack {
            ExampleLabel("Quantity", icon: .package)
              .foregroundStyle(palette.colorContent)
            Spacer()
            Text("\(quantity)")
              .font(.subheadline.weight(.semibold))
              .monospacedDigit()
              .foregroundStyle(palette.accentText)
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("Custom Step Interval") {
        Stepper(value: $percentage, in: 0...100, step: 5) {
          HStack {
            ExampleLabel("Opacity", icon: .contrast)
              .foregroundStyle(palette.colorContent)
            Spacer()
            Text("\(percentage)%")
              .font(.subheadline.weight(.medium))
              .monospacedDigit()
              .foregroundStyle(palette.colorContentSecondary)
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("Custom Increment & Decrement") {
        let current = qualityLevels[qualityIndex]
        Stepper {
          HStack(spacing: 8) {
            Text("Quality")
              .foregroundStyle(palette.colorContent)
            Text(current.label)
              .font(.caption.weight(.semibold))
              .foregroundStyle(palette.ink(for: current.tone))
              .padding(.horizontal, 8)
              .padding(.vertical, 3)
              .background(palette.surface(for: current.tone), in: Capsule())
              .overlay(
                Capsule().strokeBorder(palette.hairline(for: current.tone), lineWidth: 1)
              )
          }
        } onIncrement: {
          qualityIndex = min(qualityIndex + 1, qualityLevels.count - 1)
        } onDecrement: {
          qualityIndex = max(qualityIndex - 1, 0)
        }
        .listRowBackground(palette.cell)
      }

      Section("Live Typography Preview") {
        Stepper("Text Size: \(sampleFontSize) pt", value: $sampleFontSize, in: 12...28, step: 2)
          .monospacedDigit()
          .listRowBackground(palette.cell)

        Text("The quick brown fox jumps over the lazy dog.")
          .font(.system(size: CGFloat(sampleFontSize)))
          .foregroundStyle(palette.colorContent)
          .padding(.vertical, 4)
          .listRowBackground(palette.cell)
      }

      Section("Disabled State") {
        Stepper("Locked Counter: 4", value: .constant(4), in: 0...10)
          .disabled(true)
          .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

// MARK: - DatePicker

struct DatePickerExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var eventDate = Date()
  @State private var birthday = Date()
  @State private var reminderTime = Date()
  @State private var boundedDate = Date()
  @State private var graphicalDate = Date()
  #if os(iOS)
  @State private var wheelDate = Date()
  @State private var selectedDates: Set<DateComponents> = []
  #endif

  private var thirtyDayRange: ClosedRange<Date> {
    let start = Calendar.current.startOfDay(for: Date())
    let end = Calendar.current.date(byAdding: .day, value: 30, to: start) ?? start
    return start...end
  }

  var body: some View {
    List {
      Section("Compact Pickers") {
        DatePicker("Date & Time", selection: $eventDate)
          .datePickerStyle(.compact)
          .listRowBackground(palette.cell)

        DatePicker("Date Only", selection: $birthday, displayedComponents: .date)
          .datePickerStyle(.compact)
          .listRowBackground(palette.cell)

        DatePicker("Time Only", selection: $reminderTime, displayedComponents: .hourAndMinute)
          .datePickerStyle(.compact)
          .listRowBackground(palette.cell)
      }

      Section("Constrained Range (Next 30 Days)") {
        DatePicker(
          "Schedule",
          selection: $boundedDate,
          in: thirtyDayRange,
          displayedComponents: [.date, .hourAndMinute]
        )
        .datePickerStyle(.compact)
        .listRowBackground(palette.cell)

        LabeledContent(
          "Selected",
          value: boundedDate.formatted(date: .abbreviated, time: .shortened)
        )
        .listRowBackground(palette.cell)
      }

      Section("Graphical Style") {
        DatePicker("Calendar", selection: $graphicalDate, displayedComponents: .date)
          .datePickerStyle(.graphical)
          .listRowBackground(palette.cell)
      }

      #if os(iOS)
      Section("Wheel Style (iOS)") {
        DatePicker("Wheel Picker", selection: $wheelDate, displayedComponents: [.date, .hourAndMinute])
          .datePickerStyle(.wheel)
          .labelsHidden()
          .frame(maxWidth: .infinity)
          .listRowBackground(palette.cell)
      }

      Section("Multi-Date Selection (iOS)") {
        MultiDatePicker("Select Dates", selection: $selectedDates)
          .listRowBackground(palette.cell)

        LabeledContent("Selected Days", value: "\(selectedDates.count)")
          .monospacedDigit()
          .listRowBackground(palette.cell)
      }
      #endif

      Section("Disabled State") {
        DatePicker("Locked Date", selection: .constant(Date()), displayedComponents: .date)
          .disabled(true)
          .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

// MARK: - ColorPicker

struct ColorPickerExampleView: View {
  @Environment(\.mobilePalette) private var palette

  @State private var accentSample: Color = .blue
  @State private var highlightSample: Color = .purple.opacity(0.65)
  @State private var opaqueColor: Color = .green
  @State private var translucentColor: Color = .orange.opacity(0.75)

  var body: some View {
    List {
      Section("Live Swatch Preview") {
        HStack(spacing: 12) {
          RoundedRectangle(cornerRadius: 12)
            .fill(accentSample)
            .frame(width: 52, height: 52)
            .overlay(
              RoundedRectangle(cornerRadius: 12)
                .strokeBorder(palette.hairlineStrong, lineWidth: 1)
            )

          RoundedRectangle(cornerRadius: 12)
            .fill(highlightSample)
            .frame(width: 52, height: 52)
            .overlay(
              RoundedRectangle(cornerRadius: 12)
                .strokeBorder(palette.hairlineStrong, lineWidth: 1)
            )

          VStack(alignment: .leading, spacing: 3) {
            Text("Custom Swatch Pair")
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(palette.colorContent)
            Text("Pick colours below or sync with the active theme accent.")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)

        Button {
          accentSample = palette.accent
          highlightSample = palette.accentSurface
        } label: {
          ExampleLabel("Match Active Theme Accent", icon: .eyedropper)
        }
        .listRowBackground(palette.cell)
      }

      Section("Opacity Modes") {
        ColorPicker("Opaque Colour", selection: $opaqueColor, supportsOpacity: false)
          .listRowBackground(palette.cell)

        ColorPicker("Colour with Opacity", selection: $translucentColor, supportsOpacity: true)
          .listRowBackground(palette.cell)
      }

      Section("Custom Labels") {
        ColorPicker(selection: $accentSample, supportsOpacity: false) {
          ExampleLabel("Primary Swatch", icon: .palette)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)

        ColorPicker(selection: $highlightSample, supportsOpacity: true) {
          VStack(alignment: .leading, spacing: 2) {
            Text("Highlight Wash")
              .foregroundStyle(palette.colorContent)
            Text("Supports translucent alpha values")
              .font(.caption)
              .foregroundStyle(palette.colorContentSecondary)
          }
        }
        .listRowBackground(palette.cell)
      }

      Section("Disabled State") {
        ColorPicker("Locked Colour", selection: .constant(.gray), supportsOpacity: false)
          .disabled(true)
          .listRowBackground(palette.cell)
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

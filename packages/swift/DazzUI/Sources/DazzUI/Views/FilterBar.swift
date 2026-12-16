#if os(macOS)
  import SwiftUI
  import FluentIcons

  /// A finite domain for a filter. Field names must be unique.
  public struct FilterField {
    public let name: String
    public let values: [String]
    public let operators: [String]
    public init(_ name: String, values: [String], operators: [String] = ["is", "is not"]) {
      self.name = name
      self.values = values
      self.operators = operators
    }
  }

  public struct FilterCondition: Identifiable {
    public let id: UUID
    public var field: String
    public var operation: String
    public var value: String
    public init(_ field: String, _ operation: String, _ value: String, id: UUID = UUID()) {
      self.field = field
      self.operation = operation
      self.value = value
      self.id = id
    }
  }

  public struct FilterBar: View {
    public var fields: [FilterField]
    @Binding private var filters: [FilterCondition]
    @Environment(\.theme) private var theme

    public init(fields: [FilterField], filters: Binding<[FilterCondition]>) {
      self.fields = fields
      _filters = filters
    }
    private var available: [FilterField] {
      fields.filter { !$0.operators.isEmpty && !$0.values.isEmpty }
    }
    private func choose(_ field: FilterField, id: UUID? = nil) {
      guard let operation = field.operators.first, let value = field.values.first else { return }
      if let id {
        guard let i = filters.firstIndex(where: { $0.id == id }), filters[i].field != field.name
        else { return }
        filters[i] = FilterCondition(field.name, operation, value, id: id)
      } else {
        filters.append(FilterCondition(field.name, operation, value))
      }
    }
    private func part(_ value: String, _ options: [String], _ select: @escaping (String) -> Void)
      -> some View
    {
      Menu(
        items: options.map { option in
          MenuItem(option, checked: value == option, onSelect: { select(option) })
        }, align: .start
      ) { state in
        Button(
          size: .small, variant: .plain, tint: .neutral, enabled: !options.isEmpty,
          action: state.toggle
        ) { Text(value) }
      }
    }
    public var body: some View {
      ViewThatFits(in: .horizontal) {
        chips.fixedSize()
        ScrollView(.horizontal, showsIndicators: false) { chips }
          .frame(height: theme.vars.metrics(.small).size)
      }
    }

    private var chips: some View {
      let v = theme.vars
      return HStack(spacing: v.spacing15) {
        ForEach(filters) { filter in
          let field = available.first { $0.name == filter.field }
          HStack(spacing: 0) {
            part(filter.field, available.map(\.name)) { name in
              if let next = available.first(where: { $0.name == name }) {
                choose(next, id: filter.id)
              }
            }
            Text("·")
            part(filter.operation, field?.operators ?? []) { operation in
              if let i = filters.firstIndex(where: { $0.id == filter.id }) {
                filters[i].operation = operation
              }
            }
            Text("·")
            part(filter.value, field?.values ?? []) { value in
              if let i = filters.firstIndex(where: { $0.id == filter.id }) {
                filters[i].value = value
              }
            }
            IconButton(label: "Remove " + filter.field, icon: .dismiss12Regular, size: .small) {
              filters.removeAll { $0.id == filter.id }
            }
          }.foregroundStyle(v.colorContentMuted)
            .background(v.colorSurfaceMuted, in: RoundedRectangle(cornerRadius: v.radiusSmall))
            .fixedSize()
        }
        Menu(
          items: available.map { field in MenuItem(field.name, onSelect: { choose(field) }) },
          align: .start
        ) { state in
          Button(
            size: .small, variant: .outlined, tint: .neutral, enabled: !available.isEmpty,
            action: state.toggle
          ) { Text("+ Filter") }
        }
      }.accessibilityElement(children: .contain).accessibilityLabel("Filters")
    }
  }
#endif

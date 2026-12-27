// macOS probes select exactly one native backend in a separate build directory.
#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
public typealias View = SwiftCompose.View
public typealias ViewBuilder = SwiftCompose.ViewBuilder
public typealias State<Value> = SwiftCompose.State<Value>
public typealias Binding<Value> = SwiftCompose.Binding<Value>
#elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
public typealias View = SwiftArkUI.View
public typealias ViewBuilder = SwiftArkUI.ViewBuilder
public typealias State<Value> = SwiftArkUI.State<Value>
public typealias Binding<Value> = SwiftArkUI.Binding<Value>
#elseif canImport(SwiftUI)
import SwiftUI
public typealias View = SwiftUI.View
public typealias ViewBuilder = SwiftUI.ViewBuilder
public typealias State<Value> = SwiftUI.State<Value>
public typealias Binding<Value> = SwiftUI.Binding<Value>
#else
#error("Select a supported UI framework")
#endif

# Specs

The rules the design system is built to. `AGENTS.md` carries the commands
and the layout; these carry the reasons.

| Spec | What it covers |
| --- | --- |
| [Tokens](tokens.md) | How a value is decided: the token pipeline, the three layers, and the colour system's washes, grades and recipes. |
| [Themes](themes.md) | The twelve drawn themes, the imported ones, and how each platform carries a theme. |
| [Components](components.md) | How the React package is built and how a component is drawn — the model every port follows. |
| [SwiftUI](swiftui.md) | Allowed dependencies, native services and portability rules for DazzUI for SwiftUI. |
| [Mobile](mobile.md) | Native mobile contract for `DazzUIMobile`: three-platform dispatch, `ds` color scheme projections, `IconProvider`, and mobile package boundaries. |
| [Conformance](conformance.md) | How an implementation is shown to draw what React draws: scenes and addresses, readings, tolerances, expectations and the viewer. |
| [Playgrounds](playgrounds.md) | How a story is written once, in the React example, and compiled into the other platforms' examples. |

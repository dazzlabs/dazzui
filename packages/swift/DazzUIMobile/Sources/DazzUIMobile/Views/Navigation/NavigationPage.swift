/// Standalone navigation page with title bar, optional back action, and transient toast/snackbar.
public struct NavigationPage<Content: View> {
  let title: String
  let showBack: Bool
  let onBack: (() -> Void)?
  let largeTitle: Bool
  let toastMessage: String?
  let toastRevision: Int
  let content: Content

  public init(
    title: String,
    showBack: Bool = false,
    onBack: (() -> Void)? = nil,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    @ViewBuilder content: () -> Content
  ) {
    self.title = title
    self.showBack = showBack
    self.onBack = onBack
    self.largeTitle = largeTitle
    self.toastMessage = toastMessage
    self.toastRevision = toastRevision
    self.content = content()
  }
}

import SwiftUI

private struct MarkdownStyleConfigKey: EnvironmentKey {
    static let defaultValue = MarkdownStyleConfig.baseline()
}

public extension EnvironmentValues {
    var markdownStyleConfig: MarkdownStyleConfig {
        get { self[MarkdownStyleConfigKey.self] }
        set { self[MarkdownStyleConfigKey.self] = newValue }
    }
}

struct MarkdownThemeModifier: ViewModifier {
    @Environment(\.markdownStyleConfig) private var parentConfig
    let theme: MarkdownTheme

    func body(content: Content) -> some View {
        var config = parentConfig
        theme.apply(to: &config, traitCollection: .current)
        return content.environment(\.markdownStyleConfig, config)
    }
}

public extension View {
    func markdownTheme(_ theme: MarkdownTheme) -> some View {
        modifier(MarkdownThemeModifier(theme: theme))
    }

    func markdownTheme(@MarkdownThemeBuilder _ content: () -> MarkdownThemeGroup) -> some View {
        markdownTheme(MarkdownTheme(content: content()))
    }
}

import SwiftUI
import UIKit

public struct MarkdownTheme: Sendable {
    private let content: any MarkdownThemeContent

    public init(@MarkdownThemeBuilder _ content: () -> MarkdownThemeGroup) {
        self.content = content()
    }

    init(content: any MarkdownThemeContent) {
        self.content = content
    }

    func apply(to config: inout MarkdownStyleConfig, traitCollection: UITraitCollection) {
        content.apply(to: &config, traitCollection: traitCollection)
    }

    public static let `default` = MarkdownTheme {
        Paragraph()
            .font(.body)
            .foregroundStyle(Color.primary)
        Heading(1)
            .font(.largeTitle)
            .bold()
        Heading(2)
            .font(.title)
            .bold()
        Heading(3)
            .font(.title2)
            .bold()
        Link()
            .foregroundStyle(.tint)
            .underline()
        Strong()
        Emphasis()
        Code()
            .foregroundStyle(Color.secondary)
            .backgroundStyle(Color(uiColor: .quaternarySystemFill))
        BlockImage()
        InlineImage()
        ThematicBreak()
        CodeBlock()
        Blockquote()
    }
}

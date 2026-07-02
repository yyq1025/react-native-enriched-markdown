import SwiftUI
import UIKit

public struct EnrichedMarkdownText: View {
    private let markdown: String

    @Environment(\.markdownStyleConfig) private var styleConfig
    @Environment(\.markdownLinkPressHandler) private var onLinkPress
    @StateObject private var renderStore = MarkdownRenderStore()

    public init(_ markdown: String) {
        self.markdown = markdown
    }

    public var body: some View {
        MarkdownTextViewRepresentable(
            attributedText: renderStore.attributedText,
            styleConfig: styleConfig,
            onLinkPress: onLinkPress
        )
        .fixedSize(horizontal: false, vertical: true)
        .onAppear {
            renderStore.schedule(markdown: markdown, config: styleConfig)
        }
        .onChange(of: markdown) { newValue in
            renderStore.schedule(markdown: newValue, config: styleConfig)
        }
        .onChange(of: styleConfig) { newValue in
            renderStore.schedule(markdown: markdown, config: newValue)
        }
        .onDisappear {
            renderStore.invalidate()
        }
    }
}

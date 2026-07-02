import UIKit

enum BlockquoteBorderDrawer {
    static func draw(
        in context: CGContext,
        textStorage: NSTextStorage,
        textLayoutManager: NSTextLayoutManager,
        contentManager: NSTextContentManager,
        containerWidth: CGFloat,
        origin: CGPoint,
        visibleCharacterRange: NSRange,
        config: BlockDecorationConfig
    ) {
        drawBackgrounds(
            in: context,
            textStorage: textStorage,
            textLayoutManager: textLayoutManager,
            contentManager: contentManager,
            containerWidth: containerWidth,
            origin: origin,
            visibleCharacterRange: visibleCharacterRange,
            config: config
        )
        drawBorders(
            in: context,
            textStorage: textStorage,
            textLayoutManager: textLayoutManager,
            contentManager: contentManager,
            containerWidth: containerWidth,
            origin: origin,
            visibleCharacterRange: visibleCharacterRange,
            config: config
        )
    }

    static func drawBackgrounds(
        in context: CGContext,
        textStorage: NSTextStorage,
        textLayoutManager: NSTextLayoutManager,
        contentManager: NSTextContentManager,
        containerWidth: CGFloat,
        origin: CGPoint,
        visibleCharacterRange: NSRange,
        config: BlockDecorationConfig
    ) {
        enumerateBlockquoteParagraphs(
            textStorage: textStorage,
            textLayoutManager: textLayoutManager,
            contentManager: contentManager,
            visibleCharacterRange: visibleCharacterRange
        ) { attrs, paragraphFrame, _ in
            let bgColor = (attrs[MarkdownAttribute.blockquoteBackgroundColor] as? UIColor) ?? config.blockquoteBackgroundColor
            guard bgColor.cgColor.alpha > 0 else { return }

            context.saveGState()
            context.setFillColor(bgColor.cgColor)
            context.fill(CGRect(
                x: origin.x,
                y: origin.y + paragraphFrame.origin.y,
                width: containerWidth,
                height: paragraphFrame.height
            ))
            context.restoreGState()
        }
    }

    static func drawBorders(
        in context: CGContext,
        textStorage: NSTextStorage,
        textLayoutManager: NSTextLayoutManager,
        contentManager: NSTextContentManager,
        containerWidth: CGFloat,
        origin: CGPoint,
        visibleCharacterRange: NSRange,
        config: BlockDecorationConfig
    ) {
        let borderWidth = config.blockquoteBorderWidth
        let gapWidth = config.blockquoteGapWidth
        let levelSpacing = borderWidth + gapWidth
        let borderColor = config.blockquoteBorderColor
        var borderPath = UIBezierPath()

        enumerateBlockquoteParagraphs(
            textStorage: textStorage,
            textLayoutManager: textLayoutManager,
            contentManager: contentManager,
            visibleCharacterRange: visibleCharacterRange
        ) { attrs, paragraphFrame, depthNum in
            let baseY = origin.y + paragraphFrame.origin.y
            let isRTL = paragraphIsRTL(attrs[.paragraphStyle] as? NSParagraphStyle)

            for level in 0 ... depthNum {
                let borderX = isRTL
                    ? origin.x + containerWidth - borderWidth - (levelSpacing * CGFloat(level))
                    : origin.x + (levelSpacing * CGFloat(level))
                let borderRect = CGRect(x: borderX, y: baseY, width: borderWidth, height: paragraphFrame.height)
                borderPath.append(UIBezierPath(rect: borderRect))
            }
        }

        if !borderPath.isEmpty {
            context.saveGState()
            context.setFillColor(borderColor.cgColor)
            context.addPath(borderPath.cgPath)
            context.fillPath()
            context.restoreGState()
        }
    }

    private static func enumerateBlockquoteParagraphs(
        textStorage: NSTextStorage,
        textLayoutManager: NSTextLayoutManager,
        contentManager: NSTextContentManager,
        visibleCharacterRange: NSRange,
        handler: ([NSAttributedString.Key: Any], CGRect, Int) -> Void
    ) {
        guard visibleCharacterRange.length > 0 else { return }

        let string = textStorage.string as NSString
        var location = visibleCharacterRange.location
        let end = NSMaxRange(visibleCharacterRange)

        while location < end {
            let paragraphRange = string.paragraphRange(for: NSRange(location: location, length: 0))
            defer { location = NSMaxRange(paragraphRange) }

            guard paragraphRange.length > 0, paragraphRange.location < textStorage.length else { continue }

            let attrs = textStorage.attributes(at: paragraphRange.location, effectiveRange: nil)
            guard let depthNum = MarkdownAttributeValue.intValue(from: attrs[MarkdownAttribute.blockquoteDepth]) else {
                continue
            }

            let paragraphFrame = paragraphFrame(
                for: paragraphRange,
                textLayoutManager: textLayoutManager,
                contentManager: contentManager
            )
            guard !paragraphFrame.isNull else { continue }

            handler(attrs, paragraphFrame, depthNum)
        }
    }

    private static func paragraphFrame(
        for paragraphRange: NSRange,
        textLayoutManager: NSTextLayoutManager,
        contentManager: NSTextContentManager
    ) -> CGRect {
        guard let textRange = TextLayoutHelpers.textRange(paragraphRange, in: contentManager) else {
            return .null
        }

        var paragraphFrame = CGRect.null
        textLayoutManager.enumerateTextSegments(
            in: textRange,
            type: .standard,
            options: []
        ) { _, segmentFrame, _, _ in
            if paragraphFrame.isNull {
                paragraphFrame = segmentFrame
            } else {
                paragraphFrame = paragraphFrame.union(segmentFrame)
            }
            return true
        }
        return paragraphFrame
    }

    private static func paragraphIsRTL(_ style: NSParagraphStyle?) -> Bool {
        guard let style else {
            return UIView.userInterfaceLayoutDirection(
                for: UIView.appearance().semanticContentAttribute
            ) == .rightToLeft
        }
        if style.baseWritingDirection != .natural {
            return style.baseWritingDirection == .rightToLeft
        }
        return UIView.userInterfaceLayoutDirection(
            for: UIView.appearance().semanticContentAttribute
        ) == .rightToLeft
    }
}

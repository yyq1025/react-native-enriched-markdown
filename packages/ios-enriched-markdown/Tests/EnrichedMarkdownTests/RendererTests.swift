import UIKit
import XCTest
@testable import EnrichedMarkdown

final class RendererTests: XCTestCase {
    private var config: MarkdownStyleConfig!

    override func setUp() {
        super.setUp()
        config = MarkdownStyleConfig.baseline()
    }

    func testPlainTextUsesParagraphFont() {
        let result = MarkdownRenderer.render("Hello world", config: config)
        XCTAssertEqual(result.string, "Hello world")

        var effectiveRange = NSRange()
        let attributes = result.attributes(at: 0, effectiveRange: &effectiveRange)
        let font = attributes[.font] as? UIFont
        XCTAssertNotNil(font)
        XCTAssertEqual(effectiveRange.length, result.length)
    }

    func testBoldTextHasBoldTrait() {
        let result = MarkdownRenderer.render("**bold**", config: config)
        XCTAssertTrue(result.string.contains("bold"))

        var foundBold = false
        result.enumerateAttribute(.font, in: NSRange(location: 0, length: result.length)) { value, range, _ in
            guard let font = value as? UIFont else { return }
            if result.string[range] == "bold" {
                XCTAssertTrue(font.fontDescriptor.symbolicTraits.contains(.traitBold))
                foundBold = true
            }
        }
        XCTAssertTrue(foundBold)
    }

    func testItalicTextHasItalicTrait() {
        let result = MarkdownRenderer.render("*italic*", config: config)
        XCTAssertTrue(result.string.contains("italic"))

        var foundItalic = false
        result.enumerateAttribute(.font, in: NSRange(location: 0, length: result.length)) { value, range, _ in
            guard let font = value as? UIFont else { return }
            if result.string[range] == "italic" {
                XCTAssertTrue(font.fontDescriptor.symbolicTraits.contains(.traitItalic))
                foundItalic = true
            }
        }
        XCTAssertTrue(foundItalic)
    }

    func testBoldAndItalicCombined() {
        let result = MarkdownRenderer.render("***both***", config: config)

        var foundBoth = false
        result.enumerateAttribute(.font, in: NSRange(location: 0, length: result.length)) { value, range, _ in
            guard let font = value as? UIFont else { return }
            if result.string[range] == "both" {
                let traits = font.fontDescriptor.symbolicTraits
                XCTAssertTrue(traits.contains(.traitBold))
                XCTAssertTrue(traits.contains(.traitItalic))
                foundBoth = true
            }
        }
        XCTAssertTrue(foundBoth)
    }

    func testThemeOverrideAppliesStrongColor() {
        var customConfig = config!
        customConfig.strong.foregroundColor = .systemRed

        let result = MarkdownRenderer.render("**bold**", config: customConfig)

        var foundRed = false
        result.enumerateAttribute(.foregroundColor, in: NSRange(location: 0, length: result.length)) { value, range, _ in
            guard let color = value as? UIColor else { return }
            if result.string[range] == "bold" {
                XCTAssertEqual(color, UIColor.systemRed)
                foundRed = true
            }
        }
        XCTAssertTrue(foundRed)
    }

    func testMultipleParagraphsPreserveStructure() {
        let result = MarkdownRenderer.render("First\n\nSecond", config: config)
        XCTAssertTrue(result.string.contains("First"))
        XCTAssertTrue(result.string.contains("Second"))
        XCTAssertTrue(result.string.contains("\n"))
    }

    func testNestedBoldWithItalicInside() {
        let result = MarkdownRenderer.render("**bold *italic* bold**", config: config)
        XCTAssertTrue(result.string.contains("italic"))

        var italicFound = false
        result.enumerateAttribute(.font, in: NSRange(location: 0, length: result.length)) { value, range, _ in
            guard let font = value as? UIFont else { return }
            let substring = (result.string as NSString).substring(with: range)
            if substring.contains("italic") {
                XCTAssertTrue(font.fontDescriptor.symbolicTraits.contains(.traitItalic))
                italicFound = true
            }
        }
        XCTAssertTrue(italicFound)
    }
    func testTopLevelParagraphMarginBottomUsesParagraphSpacing() {
        var customConfig = config!
        customConfig.paragraph.marginBottom = 80

        let result = MarkdownRenderer.render("First paragraph.\n\nSecond paragraph.", config: customConfig)

        let firstParagraph = (result.string as NSString).range(of: "First paragraph.")
        XCTAssertNotEqual(firstParagraph.location, NSNotFound)

        let style = result.attribute(.paragraphStyle, at: firstParagraph.location, effectiveRange: nil) as? NSParagraphStyle
        XCTAssertEqual(style?.paragraphSpacing, 80)
    }

}

private extension String {
    subscript(range: NSRange) -> String {
        (self as NSString).substring(with: range)
    }
}

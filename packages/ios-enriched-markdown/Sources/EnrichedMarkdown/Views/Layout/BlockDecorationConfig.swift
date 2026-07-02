import UIKit

struct BlockDecorationConfig {
    var codeBlockBackgroundColor: UIColor = UIColor(red: 0.12, green: 0.16, blue: 0.22, alpha: 1)
    var codeBlockBorderColor: UIColor = UIColor(red: 0.22, green: 0.25, blue: 0.29, alpha: 1)
    var codeBlockBorderWidth: CGFloat = 1
    var codeBlockBorderRadius: CGFloat = 8
    var codeBlockPadding: CGFloat = 16

    var blockquoteBorderWidth: CGFloat = 3
    var blockquoteGapWidth: CGFloat = 16
    var blockquoteBorderColor: UIColor = UIColor(red: 0.82, green: 0.84, blue: 0.86, alpha: 1)
    var blockquoteBackgroundColor: UIColor = UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1)

    var listGapWidth: CGFloat = 12
    var listBulletSize: CGFloat = 6
    var listBulletColor: UIColor = UIColor(red: 0.42, green: 0.45, blue: 0.50, alpha: 1)
    var listMarkerColor: UIColor = UIColor(red: 0.42, green: 0.45, blue: 0.50, alpha: 1)
    var listMarkerFont: UIFont = .systemFont(ofSize: 16, weight: .medium)

    init(styleConfig: MarkdownStyleConfig) {
        if let color = styleConfig.codeBlock.backgroundColor {
            codeBlockBackgroundColor = color
        }
        if let color = styleConfig.codeBlock.borderColor {
            codeBlockBorderColor = color
        }
        if let width = styleConfig.codeBlock.borderWidth {
            codeBlockBorderWidth = width
        }
        if let radius = styleConfig.codeBlock.borderRadius {
            codeBlockBorderRadius = radius
        }
        if let padding = styleConfig.codeBlock.padding {
            codeBlockPadding = padding
        }

        if let width = styleConfig.blockquote.borderWidth {
            blockquoteBorderWidth = width
        }
        if let gap = styleConfig.blockquote.gapWidth {
            blockquoteGapWidth = gap
        }
        if let color = styleConfig.blockquote.borderColor {
            blockquoteBorderColor = color
        }
        if let color = styleConfig.blockquote.backgroundColor {
            blockquoteBackgroundColor = color
        }

        if let gap = styleConfig.list.gapWidth {
            listGapWidth = max(gap, 4)
        }
        if let size = styleConfig.list.bulletSize {
            listBulletSize = size
        }
        if let color = styleConfig.list.bulletColor {
            listBulletColor = color
        }
        if let color = styleConfig.list.markerColor {
            listMarkerColor = color
        }
        if let font = styleConfig.list.font {
            listMarkerFont = font
        }
    }
}

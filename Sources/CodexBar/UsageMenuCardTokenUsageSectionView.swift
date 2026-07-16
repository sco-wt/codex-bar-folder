import SwiftUI

struct UsageMenuCardTokenUsageSectionView: View {
    enum Style {
        case fullCard
        case overview

        var titleFont: Font {
            switch self {
            case .fullCard:
                .body
            case .overview:
                .footnote
            }
        }

        var spacing: CGFloat {
            switch self {
            case .fullCard:
                6
            case .overview:
                4
            }
        }

        var folderTitleTopPadding: CGFloat {
            switch self {
            case .fullCard:
                2
            case .overview:
                1
            }
        }

        var showsHint: Bool {
            switch self {
            case .fullCard:
                true
            case .overview:
                false
            }
        }
    }

    let section: UsageMenuCardView.Model.TokenUsageSection
    let style: Style
    @Environment(\.menuItemHighlighted) private var isHighlighted

    var body: some View {
        VStack(alignment: .leading, spacing: self.style.spacing) {
            Text(L("cost_header_estimated"))
                .font(self.style.titleFont)
                .fontWeight(.medium)
            Text(self.section.sessionLine)
                .font(.footnote)
                .lineLimit(1)
            Text(self.section.monthLine)
                .font(.footnote)
                .lineLimit(1)
            if !self.section.folderLines.isEmpty {
                Text(L("Top folders"))
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(MenuHighlightStyle.secondary(self.isHighlighted))
                    .padding(.top, self.style.folderTitleTopPadding)
                ForEach(self.section.folderLines, id: \.self) { line in
                    Text(line)
                        .font(.footnote)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            if self.style.showsHint,
               let hint = self.section.hintLine,
               !hint.isEmpty
            {
                Text(hint)
                    .font(.footnote)
                    .foregroundStyle(MenuHighlightStyle.secondary(self.isHighlighted))
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let error = self.section.errorLine, !error.isEmpty {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(MenuHighlightStyle.error(self.isHighlighted))
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .overlay {
                        ClickToCopyOverlay(copyText: self.section.errorCopyText ?? error)
                    }
            }
        }
    }
}

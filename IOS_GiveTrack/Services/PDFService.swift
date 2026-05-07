import UIKit

// MARK: - PDF Service
// Generates a GiveTrack Certificate of Impact PDF using UIGraphicsPDFRenderer.
// No import needed beyond UIKit — PDFKit is only needed for viewing, not generating.

final class PDFService {

    static let shared = PDFService()
    private init() {}

    // MARK: - Generate certificate PDF
    func generateCertificate(
        userName: String,
        totalDonated: Double,
        meals: Int,
        trees: Int,
        families: Int,
        months: Int,
        causes: [String],
        date: String
    ) -> URL? {

        let pageWidth:  CGFloat = 612
        let pageHeight: CGFloat = 820
        let margin:     CGFloat = 48
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let cgCtx = ctx.cgContext

            // ── Green header background ───────────────────────────
            let headerRect = CGRect(x: 0, y: 0, width: pageWidth, height: 110)
            cgCtx.setFillColor(UIColor(red: 0.18, green: 0.49, blue: 0.20, alpha: 1).cgColor)
            cgCtx.fill(headerRect)

            // ── GiveTrack header text ─────────────────────────────
            let headerAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.boldSystemFont(ofSize: 26),
                .foregroundColor: UIColor.white
            ]
            "💚 GiveTrack".draw(at: CGPoint(x: margin, y: 36), withAttributes: headerAttrs)

            // ── Certificate title ─────────────────────────────────
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont(name: "Georgia-Bold", size: 22) ?? UIFont.boldSystemFont(ofSize: 22),
                .foregroundColor: UIColor.black
            ]
            "Certificate of Impact".draw(at: CGPoint(x: margin, y: 140), withAttributes: titleAttrs)

            // ── Sub-title ─────────────────────────────────────────
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.systemFont(ofSize: 13),
                .foregroundColor: UIColor.darkGray
            ]
            "This certifies that \(userName) has made".draw(
                at: CGPoint(x: margin, y: 176), withAttributes: subAttrs)

            // ── Amount ────────────────────────────────────────────
            let amountAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.boldSystemFont(ofSize: 46),
                .foregroundColor: UIColor(red: 0.18, green: 0.49, blue: 0.20, alpha: 1)
            ]
            "$\(Int(totalDonated))".draw(at: CGPoint(x: margin, y: 200), withAttributes: amountAttrs)

            let periodAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.darkGray
            ]
            "in total verified donations · 2024–2025".draw(
                at: CGPoint(x: margin, y: 256), withAttributes: periodAttrs)

            // ── Divider ───────────────────────────────────────────
            cgCtx.setStrokeColor(UIColor.systemGray4.cgColor)
            cgCtx.setLineWidth(0.5)
            cgCtx.move(to:    CGPoint(x: margin, y: 284))
            cgCtx.addLine(to: CGPoint(x: pageWidth - margin, y: 284))
            cgCtx.strokePath()

            // ── Stats grid ────────────────────────────────────────
            let statItems: [(emoji: String, value: String, label: String)] = [
                ("🍱", "\(meals)",    "Meals"),
                ("🌳", "\(trees)",    "Trees"),
                ("💧", "\(families)", "Families"),
                ("📚", "\(months)",   "Months")
            ]

            let colWidth = (pageWidth - margin * 2) / CGFloat(statItems.count)
            for (i, stat) in statItems.enumerated() {
                let x = margin + CGFloat(i) * colWidth

                // Emoji
                let emojiAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 28)
                ]
                stat.emoji.draw(at: CGPoint(x: x + 10, y: 300), withAttributes: emojiAttrs)

                // Value
                let numAttrs: [NSAttributedString.Key: Any] = [
                    .font:            UIFont.boldSystemFont(ofSize: 20),
                    .foregroundColor: UIColor.black
                ]
                stat.value.draw(at: CGPoint(x: x + 8, y: 338), withAttributes: numAttrs)

                // Label
                let lblAttrs: [NSAttributedString.Key: Any] = [
                    .font:            UIFont.systemFont(ofSize: 11),
                    .foregroundColor: UIColor.darkGray
                ]
                stat.label.draw(at: CGPoint(x: x + 8, y: 362), withAttributes: lblAttrs)
            }

            // ── Divider 2 ─────────────────────────────────────────
            cgCtx.setStrokeColor(UIColor.systemGray5.cgColor)
            cgCtx.move(to:    CGPoint(x: margin, y: 390))
            cgCtx.addLine(to: CGPoint(x: pageWidth - margin, y: 390))
            cgCtx.strokePath()

            // ── Causes label ──────────────────────────────────────
            "Causes supported:".draw(at: CGPoint(x: margin, y: 406), withAttributes: subAttrs)

            // ── Cause pills ───────────────────────────────────────
            var xOffset: CGFloat = margin
            let pillBg = UIColor(red: 0.91, green: 0.96, blue: 0.91, alpha: 1)
            let pillTextAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]

            for cause in causes.prefix(4) {
                let textSize = (cause as NSString).size(withAttributes: pillTextAttrs)
                let pillRect = CGRect(x: xOffset, y: 428, width: textSize.width + 24, height: 26)

                // Draw pill background
                cgCtx.setFillColor(pillBg.cgColor)
                let pillPath = UIBezierPath(roundedRect: pillRect, cornerRadius: 13)
                pillPath.fill()

                // Draw pill text
                cause.draw(at: CGPoint(x: xOffset + 12, y: 434), withAttributes: pillTextAttrs)
                xOffset += textSize.width + 34
            }

            // ── Verified badge ────────────────────────────────────
            let badgeBg = UIColor(red: 0.91, green: 0.96, blue: 0.91, alpha: 1)
            cgCtx.setFillColor(badgeBg.cgColor)
            let badgeRect = CGRect(x: margin, y: 474, width: 280, height: 34)
            let badgePath = UIBezierPath(roundedRect: badgeRect, cornerRadius: 17)
            badgePath.fill()

            let badgeAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor(red: 0.18, green: 0.49, blue: 0.20, alpha: 1)
            ]
            "✓ Verified by GiveTrack · \(date)".draw(
                at: CGPoint(x: margin + 12, y: 484), withAttributes: badgeAttrs)

            // ── Impact breakdown heading ──────────────────────────
            let sectionAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor: UIColor.black
            ]
            "Your Impact Breakdown".draw(at: CGPoint(x: margin, y: 530), withAttributes: sectionAttrs)

            // ── Impact rows ───────────────────────────────────────
            let impactRows: [(label: String, value: String)] = [
                ("Meals provided to families",  "\(meals)"),
                ("Trees planted this year",     "\(trees)"),
                ("Families with clean water",   "\(families)"),
                ("Children's school months",    "\(months)")
            ]

            for (i, row) in impactRows.enumerated() {
                let y = CGFloat(556 + i * 28)
                let rowAttrs: [NSAttributedString.Key: Any] = [
                    .font:            UIFont.systemFont(ofSize: 13),
                    .foregroundColor: UIColor.darkGray
                ]
                let valAttrs: [NSAttributedString.Key: Any] = [
                    .font:            UIFont.boldSystemFont(ofSize: 13),
                    .foregroundColor: UIColor.black
                ]
                row.label.draw(at: CGPoint(x: margin, y: y), withAttributes: rowAttrs)
                row.value.draw(at: CGPoint(x: pageWidth - margin - 60, y: y), withAttributes: valAttrs)

                // Light row separator
                if i < impactRows.count - 1 {
                    cgCtx.setStrokeColor(UIColor.systemGray6.cgColor)
                    cgCtx.move(to:    CGPoint(x: margin, y: y + 22))
                    cgCtx.addLine(to: CGPoint(x: pageWidth - margin, y: y + 22))
                    cgCtx.strokePath()
                }
            }

            // ── Green footer ──────────────────────────────────────
            cgCtx.setFillColor(UIColor(red: 0.18, green: 0.49, blue: 0.20, alpha: 1).cgColor)
            cgCtx.fill(CGRect(x: 0, y: pageHeight - 52, width: pageWidth, height: 52))

            let footerAttrs: [NSAttributedString.Key: Any] = [
                .font:            UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor.white
            ]
            "givetrack.app  ·  Donate with purpose. See your real-world impact.".draw(
                at: CGPoint(x: margin, y: pageHeight - 34), withAttributes: footerAttrs)
        }

        // ── Save to temp directory ────────────────────────────────
        let safeName = userName.replacingOccurrences(of: " ", with: "_")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("GiveTrack_Certificate_\(safeName).pdf")
        do {
            try data.write(to: url)
            return url
        } catch {
            print("PDFService write error: \(error)")
            return nil
        }
    }
}

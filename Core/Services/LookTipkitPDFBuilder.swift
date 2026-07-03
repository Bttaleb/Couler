//
//  LookTipkitPDFBuilder.swift
//  Atelier
//

import UIKit

enum LookTipkitPDFBuilder {
    private static let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
    private static let margin: CGFloat = 48
    private static let contentBottom: CGFloat = pageRect.height - margin - 24

    static func render(_ input: LookTipkitPDFInput) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        return renderer.pdfData { context in
            drawCover(context: context, input: input)
            if !input.sketchImages.isEmpty || !input.fittingImages.isEmpty {
                drawVisualReference(context: context, input: input)
            }
            for garment in input.garments {
                drawGarment(context: context, garment: garment, input: input)
            }
            drawApproval(context: context, input: input)
        }
    }

    // MARK: - Pages

    private static func drawCover(context: UIGraphicsPDFRendererContext, input: LookTipkitPDFInput) {
        context.beginPage()
        var y = margin
        y = drawHeader(at: y, title: input.look.name, subtitle: input.collectionName)
        y += 12

        y = drawSectionTitle("Garments overview", at: y)
        for garment in input.garments {
            let summary = garmentSummary(garment, input: input)
            y = drawBody(summary, at: y)
        }

        y += 8
        y = drawSectionTitle("Fabrics in this look", at: y)
        let fabrics = uniqueFabrics(in: input.garments)
        if fabrics.isEmpty {
            y = drawBody("No fabrics linked.", at: y, tone: .secondary)
        } else {
            for fabric in fabrics {
                y = drawBody("\(fabric.name) · \(fabric.material) · \(fabric.weight.rawValue.capitalized)", at: y)
            }
        }

        let photoCount = input.sketchImages.count + input.fittingImages.count
        if photoCount > 0 {
            y += 8
            y = drawBody("Visual reference follows with all design and fitting photos.", at: y, tone: .secondary)
        }

        drawFooter(pageLabel: "Look overview")
    }

    private static func drawVisualReference(context: UIGraphicsPDFRendererContext, input: LookTipkitPDFInput) {
        context.beginPage()
        var y = margin
        y = drawHeader(at: y, title: "Visual reference", subtitle: input.look.name)
        y += 8

        if !input.sketchImages.isEmpty {
            y = drawSectionTitle(
                input.sketchImages.count == 1 ? "Design sketch" : "Design sketches",
                at: y
            )
            for (index, image) in input.sketchImages.enumerated() {
                if y > contentBottom - 120 {
                    drawFooter(pageLabel: "Visual reference")
                    context.beginPage()
                    y = margin
                }
                if input.sketchImages.count > 1 {
                    y = drawBody("Sketch \(index + 1)", at: y, tone: .secondary)
                }
                y = drawImage(
                    image,
                    at: y,
                    maxWidth: pageRect.width - margin * 2,
                    maxHeight: 240
                )
                y += 10
            }
        }

        if !input.fittingImages.isEmpty {
            if y > contentBottom - 160 {
                drawFooter(pageLabel: "Visual reference")
                context.beginPage()
                y = margin
            }

            y += 4
            y = drawSectionTitle(
                input.fittingImages.count == 1 ? "Fitting photo" : "Fitting photos",
                at: y
            )
            y = drawPhotoGrid(
                context: context,
                images: input.fittingImages,
                startY: y,
                pageLabel: "Visual reference"
            )
        } else {
            drawFooter(pageLabel: "Visual reference")
        }
    }

    private static func drawGarment(
        context: UIGraphicsPDFRendererContext,
        garment: Garment,
        input: LookTipkitPDFInput
    ) {
        context.beginPage()
        var y = margin
        y = drawHeader(at: y, title: garment.name, subtitle: input.look.name)

        if let fabric = garment.fabric.first {
            y = drawSectionTitle("Linked fabric", at: y)
            y = drawBody("\(fabric.name) · \(fabric.material) · \(fabric.weight.rawValue.capitalized)", at: y)
            y += 6
        }

        for displayArea in FittingConstants.predefinedNoteAreas {
            let persisted = FittingConstants.persistedArea(forDisplay: displayArea)
            let text = noteText(area: persisted, garmentId: garment.id, input: input)
            y = drawSectionTitle(displayArea, at: y)
            y = drawBody(text.isEmpty ? "—" : text, at: y, tone: text.isEmpty ? .secondary : .primary)
            y += 4
        }

        let customs = customNotes(garmentId: garment.id, input: input)
        if !customs.isEmpty {
            y += 4
            y = drawSectionTitle("Custom notes", at: y)
            for note in customs {
                let title = customTitle(for: note)
                y = drawBody("\(title): \(note.note)", at: y)
            }
        }

        y += 8
        y = drawSectionTitle("Status", at: y)
        _ = drawBody(statusLabel(garment.fittingStatus), at: y)

        drawFooter(pageLabel: garment.name)
    }

    private static func drawApproval(context: UIGraphicsPDFRendererContext, input: LookTipkitPDFInput) {
        context.beginPage()
        var y = margin
        y = drawHeader(at: y, title: "Approval", subtitle: input.look.name)
        y = drawSectionTitle("Look status", at: y)
        y = drawBody(statusLabel(lookStatus(for: input.garments)), at: y)

        if let name = input.exportedBy, !name.isEmpty {
            y += 8
            y = drawSectionTitle("Exported by", at: y)
            y = drawBody(name, at: y)
        }

        y += 8
        y = drawSectionTitle("Exported on", at: y)
        y = drawBody(formattedDate(input.exportedAt), at: y)

        y += 12
        y = drawSectionTitle("Garment statuses", at: y)
        for garment in input.garments {
            y = drawBody("\(garment.name) · \(statusLabel(garment.fittingStatus))", at: y)
        }

        drawFooter(pageLabel: "Approval sign-off")
    }

    // MARK: - Image layout

    @discardableResult
    private static func drawImage(
        _ image: UIImage,
        at y: CGFloat,
        maxWidth: CGFloat,
        maxHeight: CGFloat
    ) -> CGFloat {
        let aspect = image.size.width / max(image.size.height, 1)
        var drawW = maxWidth
        var drawH = drawW / aspect
        if drawH > maxHeight {
            drawH = maxHeight
            drawW = drawH * aspect
        }
        let rect = CGRect(x: margin, y: y, width: drawW, height: drawH)
        image.draw(in: rect)
        return rect.maxY + 8
    }

    @discardableResult
    private static func drawPhotoGrid(
        context: UIGraphicsPDFRendererContext,
        images: [UIImage],
        startY: CGFloat,
        pageLabel: String
    ) -> CGFloat {
        let columns = 2
        let gap: CGFloat = 10
        let contentWidth = pageRect.width - margin * 2
        let cellWidth = (contentWidth - gap) / CGFloat(columns)
        let cellHeight: CGFloat = 180
        let rowHeight = cellHeight + gap

        var y = startY
        var column = 0

        for (index, image) in images.enumerated() {
            if column == 0, y + cellHeight > contentBottom {
                drawFooter(pageLabel: pageLabel)
                context.beginPage()
                y = margin
            }

            let x = margin + CGFloat(column) * (cellWidth + gap)
            let cell = CGRect(x: x, y: y, width: cellWidth, height: cellHeight)
            drawAspectFill(image, in: cell)

            column += 1
            if column >= columns {
                column = 0
                y += rowHeight
            } else if index == images.count - 1 {
                y += rowHeight
            }
        }

        drawFooter(pageLabel: pageLabel)
        return y
    }

    private static func drawAspectFill(_ image: UIImage, in rect: CGRect) {
        let aspect = image.size.width / max(image.size.height, 1)
        var drawW = rect.width
        var drawH = drawW / aspect
        if drawH < rect.height {
            drawH = rect.height
            drawW = drawH * aspect
        }
        let drawRect = CGRect(
            x: rect.midX - drawW / 2,
            y: rect.midY - drawH / 2,
            width: drawW,
            height: drawH
        )

        guard let ctx = UIGraphicsGetCurrentContext() else {
            image.draw(in: drawRect)
            return
        }
        ctx.saveGState()
        ctx.addRect(rect)
        ctx.clip()
        image.draw(in: drawRect)
        ctx.restoreGState()

        UIColor(white: 0.92, alpha: 1).setStroke()
        UIBezierPath(roundedRect: rect, cornerRadius: 6).stroke()
    }

    // MARK: - Drawing helpers

    private enum TextTone {
        case primary
        case secondary
    }

    @discardableResult
    private static func drawHeader(at y: CGFloat, title: String, subtitle: String) -> CGFloat {
        var cursor = y
        cursor = drawText("COULER", at: cursor, font: .boldSystemFont(ofSize: 11), color: .darkGray)
        cursor += 10
        cursor = drawText(title, at: cursor, font: .boldSystemFont(ofSize: 22))
        cursor = drawText(subtitle, at: cursor, font: .systemFont(ofSize: 12), color: .darkGray)
        return cursor + 14
    }

    @discardableResult
    private static func drawSectionTitle(_ title: String, at y: CGFloat) -> CGFloat {
        drawText(title, at: y, font: .boldSystemFont(ofSize: 13))
    }

    @discardableResult
    private static func drawBody(_ text: String, at y: CGFloat, tone: TextTone = .primary) -> CGFloat {
        let color: UIColor = tone == .secondary ? .gray : .black
        let font = UIFont.systemFont(ofSize: 11)
        let width = pageRect.width - margin * 2
        let rect = CGRect(x: margin, y: y, width: width, height: .greatestFiniteMagnitude)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byWordWrapping
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph,
        ]
        let bounding = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attrs,
            context: nil
        )
        (text as NSString).draw(in: CGRect(x: margin, y: y, width: width, height: ceil(bounding.height)), withAttributes: attrs)
        return y + ceil(bounding.height) + 8
    }

    @discardableResult
    private static func drawText(_ text: String, at y: CGFloat, font: UIFont, color: UIColor = .black) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let size = (text as NSString).size(withAttributes: attrs)
        (text as NSString).draw(at: CGPoint(x: margin, y: y), withAttributes: attrs)
        return y + size.height + 4
    }

    private static func drawFooter(pageLabel: String) {
        let text = "Couler tipkit · \(pageLabel)"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9),
            .foregroundColor: UIColor.gray,
        ]
        let size = (text as NSString).size(withAttributes: attrs)
        (text as NSString).draw(
            at: CGPoint(x: pageRect.width - margin - size.width, y: pageRect.height - margin + 12),
            withAttributes: attrs
        )
    }

    // MARK: - Data helpers

    private static func noteText(area: String, garmentId: UUID, input: LookTipkitPDFInput) -> String {
        let rows = input.notesByGarmentId[garmentId] ?? []
        return rows.first(where: { $0.area == area })?.note.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private static func customNotes(garmentId: UUID, input: LookTipkitPDFInput) -> [FitNote] {
        (input.notesByGarmentId[garmentId] ?? [])
            .filter { !FittingConstants.isPredefinedPersistedArea($0.area) }
            .filter { !$0.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private static func customTitle(for note: FitNote) -> String {
        let title = FittingConstants.displayTitle(forPersistedArea: note.area)
        return title.isEmpty ? FittingConstants.defaultCustomNoteTitle : title
    }

    private static func garmentSummary(_ garment: Garment, input: LookTipkitPDFInput) -> String {
        let parts = FittingConstants.predefinedNoteAreas.compactMap { display -> String? in
            let text = noteText(area: FittingConstants.persistedArea(forDisplay: display), garmentId: garment.id, input: input)
            guard !text.isEmpty else { return nil }
            return "\(FittingConstants.persistedArea(forDisplay: display)): \(text)"
        }
        if parts.isEmpty {
            return "\(garment.name) — no notes yet"
        }
        return "\(garment.name) — \(parts.joined(separator: " · "))"
    }

    private static func uniqueFabrics(in garments: [Garment]) -> [Fabric] {
        var seen = Set<UUID>()
        var out: [Fabric] = []
        for garment in garments {
            for fabric in garment.fabric where seen.insert(fabric.id).inserted {
                out.append(fabric)
            }
        }
        return out
    }

    private static func lookStatus(for garments: [Garment]) -> Garment.FittingStatus {
        if garments.contains(where: { $0.fittingStatus == .needsWork }) { return .needsWork }
        if !garments.isEmpty && garments.allSatisfy({ $0.fittingStatus == .approved }) { return .approved }
        return .pending
    }

    private static func statusLabel(_ status: Garment.FittingStatus) -> String {
        switch status {
        case .approved: return "Approved"
        case .needsWork: return "Needs Work"
        case .pending: return "Pending"
        }
    }

    private static func formattedDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }
}

import Foundation

extension Collection {
    func furthestStep(
        looks: [Look],
        fabrics: [Fabric],
        fittings: [FitNote],
        approvals: [Approval]
    ) -> CollectionStep {
        if !approvals.isEmpty { return .approval }
        if !fittings.isEmpty { return .fitting }
        if !fabrics.isEmpty { return .fabric }
        if !looks.isEmpty { return .design }
        return .story
    }
}

//
//  PreviewRoute.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2026-12-16.
//

#if DEBUG
import SwiftUI

/// Sample routes shared by the package's previews.
enum PreviewRoute: Route {
    case item(Int)

    /// The items a preview sidebar lists.
    static let samples: [PreviewRoute] = [.item(1), .item(2), .item(3)]

    /// A display title for the route.
    var title: String {
        switch self {
        case let .item(number):
            "Item \(number)"
        }
    }

    func view() -> some View {
        Text(verbatim: title)
            .font(.largeTitle)
    }

    /// A split router with no selection.
    static func emptySplitRouter() -> Router<PreviewRoute> {
        Router(style: .split)
    }

    /// A split router with the first sample selected.
    static func selectedSplitRouter() -> Router<PreviewRoute> {
        let router = Router<PreviewRoute>(style: .split)
        if let first = samples.first {
            router.navigate(to: first)
        }
        return router
    }
}
#endif

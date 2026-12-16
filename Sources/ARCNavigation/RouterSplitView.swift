//
//  RouterSplitView.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2026-12-11.
//

import SwiftUI

/// Hosts a ``NavigationStyle/split`` router in a two-column `NavigationSplitView`.
///
/// The sidebar shows the wrapped content. The detail column holds a
/// `NavigationStack` whose root is the router's ``Router/selection``, or the
/// placeholder when nothing is selected. Values pushed with
/// `NavigationLink(value:)` inside the detail go onto ``Router/path``.
struct RouterSplitView<R: Route, Content: View, Placeholder: View, Destination: View>: View {
    @Bindable var router: Router<R>
    let content: Content
    let placeholder: () -> Placeholder
    let destination: (R) -> Destination

    var body: some View {
        NavigationSplitView(preferredCompactColumn: $router.compactColumn) {
            content
        } detail: {
            NavigationStack(path: $router.path) {
                SplitDetailRoot(selection: router.selection,
                                placeholder: placeholder,
                                destination: destination)
                    .navigationDestination(for: R.self, destination: destination)
            }
        }
        .navigationSplitViewStyle(.balanced)
        .environment(router)
    }
}

#if DEBUG

// MARK: - Previews

#Preview("Split - Nothing Selected") {
    RouterSplitView(router: PreviewRoute.emptySplitRouter(),
                    content: List(PreviewRoute.samples, id: \.self) { Text(verbatim: $0.title) },
                    placeholder: { Text(verbatim: "Nothing selected") },
                    destination: { $0.view() })
}

#Preview("Split - Item Selected") {
    RouterSplitView(router: PreviewRoute.selectedSplitRouter(),
                    content: List(PreviewRoute.samples, id: \.self) { Text(verbatim: $0.title) },
                    placeholder: { Text(verbatim: "Nothing selected") },
                    destination: { $0.view() })
}
#endif

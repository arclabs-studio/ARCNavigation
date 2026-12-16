//
//  SplitDetailRoot.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2026-12-11.
//

import SwiftUI

/// The root of a split view's detail column: the selected route, or a placeholder.
///
/// The selected view takes the route as its identity, so selecting another
/// item rebuilds the detail and resets its state instead of reusing it.
struct SplitDetailRoot<R: Route, Placeholder: View, Destination: View>: View {
    let selection: R?
    let placeholder: () -> Placeholder
    let destination: (R) -> Destination

    var body: some View {
        if let selection {
            destination(selection)
                .id(selection)
        } else {
            placeholder()
        }
    }
}

#if DEBUG

// MARK: - Previews

#Preview("Detail - Placeholder") {
    SplitDetailRoot<PreviewRoute, Text, PreviewRoute.Destination>(selection: nil,
                                                                  placeholder: { Text(verbatim: "Nothing selected") },
                                                                  destination: { $0.view() })
}

#Preview("Detail - Selected") {
    SplitDetailRoot(selection: PreviewRoute.samples.first,
                    placeholder: { Text(verbatim: "Nothing selected") },
                    destination: { $0.view() })
}
#endif

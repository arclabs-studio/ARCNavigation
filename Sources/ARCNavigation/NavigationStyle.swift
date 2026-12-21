//
//  NavigationStyle.swift
//  ARCNavigation
//
//  Created by ARC Labs Studio on 2026-12-11.
//

/// How a ``Router`` presents the routes it is asked to show.
///
/// The style is fixed when the router is created and must match the
/// container that hosts it: `.withRouter(_:destination:)` for ``stack`` and
/// `.withSplitRouter(_:placeholder:destination:)` for ``split``.
public enum NavigationStyle: Sendable {
    /// Every ``Router/navigate(to:)`` pushes onto a `NavigationStack`.
    case stack

    /// ``Router/navigate(to:)`` replaces the detail column of a
    /// `NavigationSplitView`.
    ///
    /// The route becomes ``Router/selection``. On narrow widths, where the
    /// split view collapses into one column, the detail column is brought
    /// to the top through ``Router/compactColumn``.
    case split
}

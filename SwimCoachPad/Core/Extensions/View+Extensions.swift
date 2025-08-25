//
//  View+Extensions.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import SwiftUI

extension View {
    /// Adds a card-like appearance to any view
    func cardStyle() -> some View {
        self
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: Constants.Design.cornerRadius))
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    /// Conditional view modifier
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

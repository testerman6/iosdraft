//
//  View+SafeFrame.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 21/09/2025.
//

import SwiftUI

extension View {
    /// Applies a frame with safe bounds checking to prevent NaN values
    func safeFrame(width: CGFloat? = nil, height: CGFloat? = nil, alignment: Alignment = .center) -> some View {
        let safeWidth = width?.isFinite == true ? max(width!, 0) : nil
        let safeHeight = height?.isFinite == true ? max(height!, 0) : nil
        
        return self.frame(width: safeWidth, height: safeHeight, alignment: alignment)
    }
    
    /// Applies a frame with minimum and maximum bounds
    func safeFrame(minWidth: CGFloat? = nil, maxWidth: CGFloat? = nil, minHeight: CGFloat? = nil, maxHeight: CGFloat? = nil, alignment: Alignment = .center) -> some View {
        let safeMinWidth = minWidth?.isFinite == true ? max(minWidth!, 0) : nil
        let safeMaxWidth = maxWidth?.isFinite == true ? max(maxWidth!, 0) : nil
        let safeMinHeight = minHeight?.isFinite == true ? max(minHeight!, 0) : nil
        let safeMaxHeight = maxHeight?.isFinite == true ? max(maxHeight!, 0) : nil
        
        return self.frame(minWidth: safeMinWidth, maxWidth: safeMaxWidth, minHeight: safeMinHeight, maxHeight: safeMaxHeight, alignment: alignment)
    }
    
    /// Ensures a CGFloat value is finite and positive
    func safeValue(_ value: CGFloat, fallback: CGFloat = 0) -> CGFloat {
        return value.isFinite ? max(value, 0) : fallback
    }
}

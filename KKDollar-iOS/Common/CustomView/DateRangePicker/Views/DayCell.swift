//
//  DayCell.swift
//  
//
//  Created by Alessio Moiso on 16.04.23.
//

import SwiftUI

struct DayCell: View {
	let content: String
	let isHighlighted: Bool
	let isSelected: Bool
	let isEnabled: Bool
	
	var body: some View {
        Text(content)
            .foregroundColor(isSelected ? .white : isHighlighted ? .main : (isEnabled) ? .primary : .secondary)
            .fontWeight(isSelected ? .bold : .regular)
            .frame(width: 40, height: 40)
            .background {
                if isSelected {
                    Circle()
                        .foregroundColor(isSelected ? Color.main : .clear)
                } else if isHighlighted {
                    Circle()
                        .stroke(Color.main, lineWidth: 1)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
	}
}

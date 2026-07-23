import SwiftUI

struct BoopLineItemView: View {
    var boop: BoopItem
    @State var showDetails: Bool = false
    @State var scale: CGFloat = 1
    
    var body: some View {
        let value = boop.value
        let hasChildren = value != nil && !(value is NSNull)
        let isOpen = hasChildren && showDetails
        let multiplier: CGFloat = isOpen ? 2.0 : 1
        
        LazyVStack(spacing: 10) {
            Button {
                withAnimation(.bouncy(duration: 0.4)) {
                    showDetails.toggle()
                }
            } label: {
                HStack(alignment: .center, spacing: 10) {
                    HStack(spacing: 12) {
                        Image(systemName: boop.eventCategory.symbol)
                            .foregroundColor(boop.eventCategory.color)
                        Text(boop.event)
                        Spacer()
                        HStack {
                            Text(boop.timestamp.formatted(date: .omitted, time: .standard))
                        }
                        .font(.caption)
                    }
                    Image(systemName: scale == 1 ? isOpen ? "minus.circle.fill" : "circle.fill" : "minus.circle.fill")
                        .resizable()
                        .foregroundStyle(hasChildren ? showDetails ? .gray : .blue : .clear)
                        .frame(width: 6, height: 6)
                        .scaleEffect(scale * multiplier)
                }
                .padding(.leading, 6)
                .padding(.trailing, 10)
                .padding(.vertical, 8)

            }
            .buttonStyle(.plain)
            
            if isOpen {
                VStack(spacing: 0) {
                    if let label = boop.label {
                        HStack {
                            Text(label)
                                .font(.caption)
                            Spacer()
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 10)
                        .background(Color.black.opacity(0.2))
                    }
                    Group {
                        switch boop.eventCategory {
                            case .appLaunch, .anyEvent:
                                if hasChildren, let value {
                                    JSONView(dictionary: value)
                                } else {
                                    EmptyView()
                                }
                            case .sessionStart, .sessionStop, .sessionFlop:
                                if let timeValue = value as? Int {
                                    JSONView(dictionary: timeValue)
                                }
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background(Color.black.opacity(0.3))
                }
                .clipShape(RoundedRectangle(cornerRadius: 5.0))
                .padding(3)
                .shadow(radius: 1)
            }
        }
        .background(boop.eventCategory.color.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 5.0))
        .onChange(of: showDetails) {
            guard showDetails else { return }
            
            withAnimation(.bouncy(duration: 0.2)) {
                scale = hasChildren ?  1.2 : 2.5
            } completion: {
                withAnimation(.bouncy) {
                    scale = 1.0
                    showDetails = hasChildren
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    let boop = BoopItem(
        event: BoopEvent.appLaunch.rawValue,
        label: "App Version",
        value: "1.0.0"
    )

    VStack {
        BoopLineItemView(boop: boop, showDetails: true)
        BoopLineItemView(boop: .appLaunch)
        BoopLineItemView(boop: .sessionStop)
        BoopLineItemView(boop: .tapEvent)
    }
}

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
                            .font(.system(size: 13))
                            .frame(width: 10, alignment: .leading)
                        Text(boop.event)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.primary.opacity(0.8))
                        if let label = boop.label, !isOpen {
                            Text(label)
                                .font(.caption)
                                .lineLimit(1)
                                .foregroundStyle(.primary.opacity(0.5))
                        }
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
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 10)
                        .background(boop.eventCategory.color.quinary)
                    }
                    Group {
                        if hasChildren, let value {
                            JSONView(dictionary: value)
                        } else {
                            EmptyView()
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background(boop.eventCategory.color.tertiary)
                }
                .clipShape(RoundedRectangle(cornerRadius: 5.0))
                .padding(3)
                .shadow(radius: 1)
            }
        }
        .background(boop.eventCategory.color.opacity(0.3))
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

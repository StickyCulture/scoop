import SwiftUI

struct BoopListView: View {
    var boops: [BoopItem]
    
    var body: some View {
        if boops.isEmpty {
            VStack {
                Spacer()
                Text("waiting for boops...")
                Spacer()
            }
        } else {
            ScrollView {
                LazyVStack(spacing: 5) {
                    ForEach(Array(boops.enumerated()), id: \.element.id) { offset, boop in
                        if offset == 0 || !Calendar.current.isDate(boop.timestamp, inSameDayAs: boops[offset - 1].timestamp) {
                            Text(boop.timestamp, format: .dateTime.weekday(.wide).month(.wide).day().year())
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                        }
                        BoopLineItemView(boop: boop)
                    }
                }
            }
        }
    }
}

#Preview {
    BoopListView(boops: [
        .sessionStop,
        .tapEvent,
        .zoomEvent,
        .sessionStart,
        .sessionFlop,
        .appLaunch,
    ])
}

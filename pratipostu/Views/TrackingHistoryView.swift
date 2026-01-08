import SwiftUI

struct TrackingHistoryView: View {
    @Binding var history: [TrackingHistoryItem]
    private let trackingHistoryKey = "trackingHistoryItems"

    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                if history.isEmpty {
                    Text("No tracking history yet.")
                        .foregroundColor(.gray)
                        .font(.title3)
                        .padding(.top, 30)
                } else {
                    ForEach(history.prefix(8)) { item in
                        NavigationLink(destination: TrackingDetailView(trackingNumber: item.trackingNumber, trackingId: item.trackingId)) {
                            HStack {
                                Image(systemName: "cube.box.fill")
                                    .foregroundColor(.blue)
                                    .font(.title2)
                                Text(item.trackingNumber)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Spacer()


                                Button(action: {
                                    if let index = history.firstIndex(where: { $0.trackingNumber == item.trackingNumber }) {
                                        history.remove(at: index)
                                        if let encoded = try? JSONEncoder().encode(history) {
                                            UserDefaults.standard.set(encoded, forKey: trackingHistoryKey)
                                        }
                                    }
                                }) {
                                    Image(systemName: "trash.fill")
                                        .foregroundColor(.red)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 2)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 20)
        }
        .navigationTitle("Historija Pošiljki")
    }
}

struct TrackingHistoryView_Previews: PreviewProvider {
    @State static var demoHistory = [
        TrackingHistoryItem(trackingNumber: "12345", trackingId: nil),
        TrackingHistoryItem(trackingNumber: "98765", trackingId: nil),
        TrackingHistoryItem(trackingNumber: "54321", trackingId: nil)
    ]

    static var previews: some View {
        TrackingHistoryView(history: $demoHistory)
    }
}


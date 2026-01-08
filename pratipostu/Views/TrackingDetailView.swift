import SwiftUI

struct TrackingDetailView: View {
    let trackingNumber: String
    let trackingId: String?

    private let trackingHistoryKey = "trackingHistoryItems"

    @State var isLoading: Bool = false
    @State var trackingData: TrackingData?
    @State var errorMessage: String?

    init(trackingNumber: String, trackingId: String? = nil) {
        self.trackingNumber = trackingNumber
        self.trackingId = trackingId
    }

    var body: some View {
        VStack {
            if trackingNumber.isEmpty {
                Text("Nije unesen broj pošiljke.")
                    .font(.title2)
                    .foregroundColor(.gray)
                    .padding()
                Spacer()
            } else if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.title2)
                    .foregroundColor(.red)
                    .padding()
                Spacer()
            } else if let trackingData = trackingData {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Broj pošiljke: \(trackingNumber)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.bottom, 10)

                        HStack {
                            Text("Kurir:")
                                .font(.headline)
                            Text(trackingData.courierCode.uppercased())
                                .font(.body)
                        }

                        HStack {
                            Text("Status:")
                                .font(.headline)
                            Text(trackingData.deliveryStatus.uppercased())
                                .font(.body)
                                .foregroundColor(trackingData.deliveryStatus == "delivered" ? .green : .blue)
                        }

                        Divider()
                            .padding(.vertical, 10)

                        Text("Historija praćenja:")
                            .font(.headline)
                            .padding(.bottom, 5)

                        ForEach(Array(trackingData.checkpoints.reversed().enumerated()), id: \.element.id) { index, checkpoint in
                            HStack(alignment: .top, spacing: 15) {
                                VStack {
                                    Circle()
                                        .fill(index == 0 ? Color.green : Color.blue)
                                        .frame(width: 16, height: 16)

                                    if index != trackingData.checkpoints.reversed().count - 1 {
                                        Rectangle()
                                            .fill(Color.blue.opacity(0.5))
                                            .frame(width: 2, height: 40)
                                    }
                                }

                                VStack(alignment: .leading, spacing: 5) {
                                    Text(checkpoint.trackingDetail)
                                        .font(.headline)
                                    if let location = checkpoint.location {
                                        Text(location)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Text(formatDate(checkpoint.checkpointDate))
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    .scaleEffect(2.0, anchor: .center)
            }
        }
        .navigationTitle("Detalji pošiljke")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await fetchTracking()
        }
    }

    @MainActor
    func fetchTracking() async {
        do {
            isLoading = true
            errorMessage = nil

            let result = try await TrackingAPI.getTracking(
                trackingNumber: trackingNumber,
                trackingId: trackingId
            )

            let data = result.response.data

        
            if data.checkpoints.isEmpty {
                errorMessage = "Broj pošiljke nije pronađen."
                trackingData = nil
                isLoading = false
                return
            }

            trackingData = data
            saveTrackingId(result.trackingId)
            isLoading = false

        } catch {
            errorMessage = "Greška pri učitavanju podataka."
            trackingData = nil
            isLoading = false
        }
    }


    func saveTrackingId(_ newTrackingId: String) {
        if let data = UserDefaults.standard.data(forKey: trackingHistoryKey),
           var items = try? JSONDecoder().decode([TrackingHistoryItem].self, from: data) {
            // Update existing item
            if let index = items.firstIndex(where: { $0.trackingNumber == trackingNumber }) {
                items[index] = TrackingHistoryItem(trackingNumber: trackingNumber, trackingId: newTrackingId)
            } else {
                
                items.insert(TrackingHistoryItem(trackingNumber: trackingNumber, trackingId: newTrackingId), at: 0)
            }
            if let encoded = try? JSONEncoder().encode(items) {
                UserDefaults.standard.set(encoded, forKey: trackingHistoryKey)
            }
        } else {
            
            let items = [TrackingHistoryItem(trackingNumber: trackingNumber, trackingId: newTrackingId)]
            if let encoded = try? JSONEncoder().encode(items) {
                UserDefaults.standard.set(encoded, forKey: trackingHistoryKey)
            }
        }
    }

    func formatDate(_ dateString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withColonSeparatorInTimeZone]

        if let date = isoFormatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "dd.MM.yyyy HH:mm"
            displayFormatter.locale = Locale(identifier: "bs_BA")
            return displayFormatter.string(from: date)
        }

        return dateString
    }
}

struct TrackingDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            TrackingDetailView(trackingNumber: "12345", trackingId: nil)
        }
    }
}



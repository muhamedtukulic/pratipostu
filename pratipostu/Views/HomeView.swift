import SwiftUI

struct HomeView: View {
    @State private var trackingNumber: String = ""
    @State private var history: [TrackingHistoryItem] = []
    private let trackingHistoryKey = "trackingHistoryItems"

    var body: some View {
        NavigationView {
            VStack(spacing: 25.0) {
                
                Text("PratiPoštu")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Unesite broj pošiljke")
                
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                TextField("Broj pošiljke…", text: $trackingNumber)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .keyboardType(.numberPad)
                
                NavigationLink(
                    destination: TrackingDetailView(trackingNumber: trackingNumber)
                ) {
                    HStack(spacing: 10) {
                        Image(systemName: "cube.box.fill")
                            .font(.title2)
                        Text("PratiPoštu")
                            .fontWeight(.semibold)
                            .font(.title3)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(trackingNumber.isEmpty ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(trackingNumber.isEmpty)
                .simultaneousGesture(TapGesture().onEnded {
                    if !trackingNumber.isEmpty && !history.contains(where: { $0.trackingNumber == trackingNumber }) {
                        let newItem = TrackingHistoryItem(trackingNumber: trackingNumber, trackingId: nil)
                        history.insert(newItem, at: 0)
                        if history.count > 8 {
                            history = Array(history.prefix(8))
                        }
                        if let encoded = try? JSONEncoder().encode(history) {
                            UserDefaults.standard.set(encoded, forKey: trackingHistoryKey)
                        }
                    }
                })
                
                Spacer()
                
                HStack(spacing: 10) {
                    Image("bhposta")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .padding(10)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                        .shadow(radius: 3)
                
                    Image("mostar")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .padding(10)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                        .shadow(radius: 3)
                    Image("banjaluka")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .padding(10)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                        .shadow(radius: 3)

                }
                
                Spacer()
                
                NavigationLink(
                    destination: TrackingHistoryView(history: $history)
                ) {
                    HStack(spacing: 10){
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.title2)
                            .foregroundColor(.white)
                        Text("Historija Pošiljki")
                            .fontWeight(.semibold)
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
                }
    
            
            }
            .padding()
            .onAppear {
                if let data = UserDefaults.standard.data(forKey: trackingHistoryKey),
                   let savedHistory = try? JSONDecoder().decode([TrackingHistoryItem].self, from: data) {
                    history = savedHistory
                }
            }
        }
    }
}

#Preview {
    HomeView()
}



import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var navigateToHome = false
    
    
    var body: some View {
        ZStack {
            Color.white 
                .ignoresSafeArea()

            VStack {
                Image(systemName: "cube.box.fill") 
                    .resizable()
                    .frame(width: 100, height: 100)
                    .scaleEffect(isAnimating ? 1.2 : 0.5)
                    .opacity(isAnimating ? 1 : 0)         
                    .animation(.easeInOut(duration: 1.2), value: isAnimating)
                
                Text("PratiPoštu")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .opacity(isAnimating ? 1 : 0)
                    .animation(.easeInOut(duration: 1.5), value: isAnimating)
            }
        }
        .onAppear {
            isAnimating = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                navigateToHome = true
                
            }
        }
        .fullScreenCover(isPresented: $navigateToHome) {
            
            HomeView()
        }
            
    }
}

struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView()
    }
}


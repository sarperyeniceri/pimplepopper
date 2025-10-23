import SwiftUI
import UIKit

// Çoklu dokunma olaylarını işlemek için bir UIViewRepresentable
struct MultiTouchView: UIViewRepresentable {
    @Binding var touchLocations: [CGPoint]

    // Coordinator'ı oluşturur
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // UIView oluşturur ve jest tanıyıcıyı ekler
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isMultipleTouchEnabled = true // Çoklu dokunmayı etkinleştir

        let gesture = TouchGesture(target: context.coordinator, action: #selector(context.coordinator.handleTouch))
        view.addGestureRecognizer(gesture)
        return view
    }

    // UIView'i güncellemek için (bu senaryoda boş)
    func updateUIView(_ uiView: UIView, context: Context) {}

    // SwiftUI ve UIKit arasında köprü kuran Coordinator
    class Coordinator: NSObject {
        var parent: MultiTouchView

        init(_ parent: MultiTouchView) {
            self.parent = parent
        }

        // Dokunma jestini işleyen fonksiyon
        @objc func handleTouch(gesture: TouchGesture) {
            // Tüm dokunma konumlarını alıp parent'taki @Binding'i günceller
            self.parent.touchLocations = gesture.allTouches.map { $0.location(in: gesture.view) }
        }
    }
}

// Tüm dokunmaları yakalamak için özel bir UIGestureRecognizer
class TouchGesture: UIGestureRecognizer {
    private(set) var allTouches = Set<UITouch>()

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        allTouches.formUnion(touches)
        state = .began
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        state = .changed
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        allTouches.subtract(touches)
        state = allTouches.isEmpty ? .ended : .changed
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        allTouches.subtract(touches)
        state = allTouches.isEmpty ? .cancelled : .changed
    }
    
    override func reset() {
        allTouches.removeAll()
        state = .possible
    }
}

// Ana SwiftUI Görünümü
struct ContentView: View {
    @State private var touchLocations: [CGPoint] = []

    var body: some View {
        ZStack {
            // Ten rengi arka plan
            RadialGradient(gradient: Gradient(colors: [Color(red: 0.96, green: 0.83, blue: 0.71), Color(red: 0.94, green: 0.80, blue: 0.65)]),
                           center: .center,
                           startRadius: 2,
                           endRadius: 650)
                .ignoresSafeArea()

            // Dokunma olaylarını yakalamak için görünmez katman
            MultiTouchView(touchLocations: $touchLocations)

            // Dokunulan yerleri görselleştirmek için
            ForEach(0..<touchLocations.count, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 80, height: 80)
                    .position(touchLocations[index])
                    .shadow(radius: 10)
            }
            
            // Başlık ve bilgilendirme metni
            VStack {
                Text("Pimple Popper")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.7))
                
                if !touchLocations.isEmpty {
                    Text("\(touchLocations.count) parmak algılandı")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.top, 2)
                        .transition(.opacity)
                }
                
                Spacer()
            }
            .padding(.top, 50)
            .animation(.easeInOut, value: touchLocations.count)

        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

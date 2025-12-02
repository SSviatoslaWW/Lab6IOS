import SwiftUI

struct APODView: View {
    
    @StateObject private var viewModel = APODViewModel()
    @StateObject private var settings = UserSettings()
    
    @State private var isShowingSettings = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Фон з налаштувань
                settings.backgroundColor.color
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    VStack {
                        ProgressView("Завантаження...")
                            .foregroundColor(settings.textColor.color)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.clear)
                }else if let errorMessage = viewModel.errorMessage {
                    Text("Помилка: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                } else if let apod = viewModel.apodData {
                    APODContentView(apod: apod)
                }
            }
            .environmentObject(settings) // передаємо в дочірні View
            .navigationTitle("Фото дня NASA")
            .onAppear {
                if viewModel.apodData == nil {
                    viewModel.loadData()
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.loadData()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
                    .environmentObject(settings)
            }
        }
    }
}

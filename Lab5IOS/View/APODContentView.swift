import SwiftUI

struct APODContentView: View {
    let apod: APODModel
    @EnvironmentObject var settings: UserSettings
    
    @State private var saveMessage: String? = nil
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // ---- Заголовок ----
                Text(apod.title)
                    .font(settings.fontStyle.font(size: settings.fontSize + 4))
                    .foregroundColor(settings.textColor.color)
                
                // ---- Кнопка Зберегти ----
                Button(action: {
                    saveAPODToFile(apod: apod)
                }) {
                    Label("Зберегти в файл", systemImage: "square.and.arrow.down")
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                // ---- Кнопка Відкрити останній файл ----
                Button(action: {
                    openLastAPODFile()
                }) {
                    Label("Відкрити останній файл", systemImage: "doc.text.magnifyingglass")
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                // ---- Повідомлення ----
                if let saveMessage = saveMessage {
                    Text(saveMessage)
                        .foregroundColor(.green)
                        .font(.caption)
                }
                
                // ---- Зображення або відео ----
                if apod.mediaType == "image" {
                    AsyncImage(url: URL(string: apod.url)) { phase in
                        switch phase {
                        case .empty:
                            ProgressView().frame(height: 300)
                        case .success(let image):
                            image.resizable().scaledToFit().cornerRadius(10)
                        case .failure:
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 300)
                                .foregroundColor(.gray)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else if apod.mediaType == "video" {
                    Link("Це відео. Відкрити у браузері",
                         destination: URL(string: apod.url)!)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                // ---- Текст ----
                Text(apod.explanation)
                    .font(settings.fontStyle.font(size: settings.fontSize))
                    .foregroundColor(settings.textColor.color)
                
                Text("Дата: \(apod.date)")
                    .font(.caption)
                    .foregroundColor(settings.textColor.color.opacity(0.7))
            }
            .padding()
        }
        .background(settings.backgroundColor.color.ignoresSafeArea())
    }
    
    // -----------------------------------------------------------
    // MARK: Функція ЗБЕРЕЖЕННЯ
    // -----------------------------------------------------------
    private func saveAPODToFile(apod: APODModel) {
        let text = """
        Title: \(apod.title)
        Date: \(apod.date)
        URL: \(apod.url)

        Explanation:
        \(apod.explanation)
        """
        
        do {
            let fm = FileManager.default
            let docsURL = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
            let fileName = "apod-\(apod.date).txt"
            let fileURL = docsURL.appendingPathComponent(fileName)
            
            try text.write(to: fileURL, atomically: true, encoding: .utf8)
            saveMessage = "Файл збережено: \(fileName)"
            print("APOD збережено у файл:", fileURL.path)
            
        } catch {
            saveMessage = "Помилка збереження!"
            print("Помилка:", error.localizedDescription)
        }
    }
    
    // -----------------------------------------------------------
    // MARK: Функція ВІДКРИТТЯ ОСТАННЬОГО ФАЙЛУ
    // -----------------------------------------------------------
    private func openLastAPODFile() {
        let fm = FileManager.default
        let docsURL = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        do {
            let files = try fm.contentsOfDirectory(
                at: docsURL,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: .skipsHiddenFiles
            )
            
            let apodFiles = files.filter { $0.lastPathComponent.hasPrefix("apod-") }
            guard !apodFiles.isEmpty else {
                print("Немає збережених APOD-файлів")
                return
            }
            
            let sorted = try apodFiles.sorted {
                let d1 = try $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate ?? .distantPast
                let d2 = try $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate ?? .distantPast
                return d1 > d2
            }
            
            let lastFile = sorted.first!
            
            // Відкриваємо через Share Sheet / QuickLook
            let activityVC = UIActivityViewController(activityItems: [lastFile], applicationActivities: nil)
            
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                scene.windows.first?.rootViewController?.present(activityVC, animated: true)
            }
            
        } catch {
            print("Помилка читання документів:", error.localizedDescription)
        }
    }
}

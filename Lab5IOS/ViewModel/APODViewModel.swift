import Foundation
import Combine

@MainActor
class APODViewModel: ObservableObject {
    
    @Published var apodData: APODModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let dataService = NasaDataService()
    
    func loadData() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let data = try await dataService.fetchAPOD()
                self.apodData = data
                
                // Після успішного отримання – зберігаємо текст у файл
                saveAPODToLocalFile(apod: data)
                
            } catch let error as NetworkError {
                switch error {
                case .invalidURL:
                    self.errorMessage = "Неправильна URL адреса."
                case .networkError(let err):
                    self.errorMessage = "Помилка мережі: \(err.localizedDescription)"
                case .decodingError:
                    self.errorMessage = "Помилка формату даних."
                case .invalidData:
                    self.errorMessage = "Отримано невірні дані від сервера."
                }
            } catch {
                self.errorMessage = "Невідома помилка: \(error.localizedDescription)"
            }
            
            self.isLoading = false
        }
    }
    
    private func saveAPODToLocalFile(apod: APODModel) {
        // Формуємо текст для збереження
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
            
            // Наприклад, один файл на дату
            let fileName = "apod-\(apod.date).txt"
            let fileURL = docsURL.appendingPathComponent(fileName)
            
            try text.write(to: fileURL, atomically: true, encoding: .utf8)
            // Для дебагу можна подивитись шлях
            print("APOD збережено у файл: \(fileURL.path)")
        } catch {
            print("Помилка збереження APOD у файл: \(error.localizedDescription)")
        }
    }
}

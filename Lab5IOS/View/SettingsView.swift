// SettingsView.swift
import SwiftUI

struct SettingsView: View {
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var settings: UserSettings
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Колір тексту")) {
                    Picker("Колір тексту", selection: $settings.textColor) {
                        ForEach(AppColor.allCases) { color in
                            Text(color.title).tag(color)
                        }
                    }
                }
                
                Section(header: Text("Колір фону")) {
                    Picker("Колір фону", selection: $settings.backgroundColor) {
                        ForEach(AppColor.allCases) { color in
                            Text(color.title).tag(color)
                        }
                    }
                }
                
                Section(header: Text("Розмір шрифту")) {
                    Slider(value: $settings.fontSize, in: 12...30, step: 1) {
                        Text("Розмір шрифту")
                    }
                    Text("Поточний: \(Int(settings.fontSize)) pt")
                }
                
                Section(header: Text("Стиль шрифту")) {
                    Picker("Стиль шрифту", selection: $settings.fontStyle) {
                        ForEach(AppFontStyle.allCases) { style in
                            Text(style.title).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Налаштування")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрити") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(UserSettings())
}

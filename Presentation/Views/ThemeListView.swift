//
//  ThemeListView.swift
//  SwiftMind
//
//  Created by uluana_roshina on 01.07.2026.
//
import SwiftUI

struct ThemeListView: View {
    @StateObject private var viewModel = DependencyFactory.shared.makeThemeListViewModel()
    @State private var showAddTheme = false
    @State private var newThemeName = ""
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if let error = viewModel.errorMessage {
                    Text("Error")
                } else {
                    List(){
                        ForEach(viewModel.themes) { theme in
                            NavigationLink(value: theme) {
                                Text(theme.name)
                            }
                        }
                        .onDelete {indexSet in
                            indexSet.forEach { index in
                                let theme = viewModel.themes[index]
                                viewModel.deleteTheme(theme)
                            }
                        }
                    }
                }
            }
            .navigationDestination(for: Theme.self) {
                theme in CardListView(theme: theme)
            }
            .navigationTitle("SwiftMind")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Карточки по каждой теме") {
                        Task {
                            await viewModel.generateCardForEachTheme()
                        }
                    }}
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Добавить") {
                        showAddTheme = true
                    }}
            }
            .task { viewModel.loadThemes()
            _ = await DependencyFactory.shared.notificationService.requestPermission()
            }
            .alert("Новая тема", isPresented: $showAddTheme) {
                TextField("Название темы", text: $newThemeName)
                Button("Добавить") {
                    let theme = Theme(id: UUID(), name: newThemeName, icon: "book")
                    viewModel.addTheme(theme)
                    newThemeName = ""
                }
             
                Button("Отмена", role: .cancel) {}
            }
        }
    }
}

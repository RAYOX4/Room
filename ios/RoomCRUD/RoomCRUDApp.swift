//
//  RoomCRUDApp.swift
//  RoomCRUD
//
//  Punto de entrada de la versión iOS de "Room CRUD App".
//  Equivalente a la declaración de actividades del AndroidManifest:
//  primero se muestra el Splash y después la pantalla principal.
//

import SwiftUI

@main
struct RoomCRUDApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

/// Controla la transición Splash -> MainView (equivalente a SplashActivity -> MainActivity).
struct RootView: View {
    @State private var mostrarSplash = true

    var body: some View {
        ZStack {
            if mostrarSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                MainView()
                    .transition(.opacity)
            }
        }
        .task {
            // Espera 3 segundos y abre la pantalla principal (igual que en Android).
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            withAnimation(.easeInOut(duration: 0.4)) {
                mostrarSplash = false
            }
        }
    }
}

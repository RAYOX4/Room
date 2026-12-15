//
//  SplashView.swift
//  RoomCRUD
//
//  Equivalente a SplashActivity / activity_splash.xml.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(red: 0x15 / 255, green: 0x65 / 255, blue: 0xC0 / 255)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Room App")
                    .font(.system(size: 32, weight: .bold))
                    .padding(.bottom, 32)

                Text("Integrantes del equipo:")
                    .font(.system(size: 18))
                    .padding(.bottom, 12)

                Text("• Mejía García Valeria\n• Pérez Enríquez Jesus Arturo")
                    .font(.system(size: 18))
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
            }
            .foregroundColor(.white)
            .padding(24)
        }
    }
}

struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView()
    }
}

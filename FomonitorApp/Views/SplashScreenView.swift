//
//  SplashScreenView.swift
//  FomonitorApp

import SwiftUI

struct SplashScreenView: View {
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            ContentView()
        } else {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Spacer()
                    
                    // App Logo/Icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                    }
                    .scaleEffect(size)
                    .opacity(opacity)
                    
                    Text("FOMONITOR")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                        .opacity(opacity)
                    
                    Text("Better Safe Than Sorry")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .opacity(opacity)
                    
                    Spacer()
                    
                    // Made in Finland
                    Text("made in Finland 🇫🇮")
                        .font(.system(size: 16, design: .rounded))
                        .italic()
                        .foregroundColor(.secondary)
                        .opacity(opacity)
                        .padding(.bottom, 40)
                }
                .onAppear {
                    withAnimation(.easeIn(duration: 1.2)) {
                        self.size = 1.0
                        self.opacity = 1.0
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashScreenView()
}


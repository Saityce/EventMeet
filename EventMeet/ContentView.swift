//
//  ContentView.swift
//  EventMeet
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = EventStore()
    @State private var selectedTab: Int = 0
    
    var body: some View {
        ZStack {
            // Ana içerik - TabView'ı gizli tab bar ile
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                
                CreateEventView()
                    .tag(1)
                
                MyEventsView()
                    .tag(2)
                
                ProfileView()
                    .tag(3)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .environmentObject(store)
            
            // Custom Floating Tab Bar
            VStack {
                Spacer()
                
                FloatingTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30) // Safe area için
            }
        }
        .onAppear {
            // Native tab bar'ı gizle
            UITabBar.appearance().isHidden = true
        }
        .onChange(of: selectedTab) { _, _ in
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
}

struct FloatingTabBar: View {
    @Binding var selectedTab: Int
    
    let tabs = [
        (icon: "house.fill", title: "Ana Sayfa"),
        (icon: "plus.circle", title: "Oluştur"),
        (icon: "calendar", title: "Etkinliklerim"),
        (icon: "person", title: "Profil")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                TabButton(
                    icon: tabs[index].icon,
                    title: tabs[index].title,
                    isSelected: selectedTab == index
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(tabBarBackground)
        .overlay(tabBarBorder)
    }
    
    private var tabBarBackground: some View {
        RoundedRectangle(cornerRadius: 35)
            .fill(.ultraThinMaterial)
            .shadow(color: .black.opacity(0.15), radius: 15, x: 0, y: 8)
    }
    
    private var tabBarBorder: some View {
        RoundedRectangle(cornerRadius: 35)
            .stroke(.white.opacity(0.3), lineWidth: 1)
    }
}

struct TabButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: isSelected ? 22 : 18, weight: .medium))
                    .foregroundColor(isSelected ? Color.emPrimary : .gray)
                
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? Color.emPrimary : .gray)
            }
            .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
            .background(buttonBackground)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var buttonBackground: some View {
        Group {
            if isSelected {
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.emPrimary.opacity(0.1))
                    .scaleEffect(1.05)
            } else {
                EmptyView()
            }
        }
    }
}

#Preview {
    ContentView()
}
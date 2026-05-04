//
//  ContentView.swift
//  143MemoryLane
//
//  Created by Roman on 4/23/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("memoryLane.onboardingComplete") private var onboardingComplete = false
    @StateObject private var viewModel = MemoryLaneViewModel()
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if onboardingComplete {
                mainTabInterface
            } else {
                OnboardingFlowView()
            }
        }
    }

    private var mainTabInterface: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            MemoriesFeedView(viewModel: viewModel)
                .tabItem {
                    Label("Memories", systemImage: "book.fill")
                }
                .tag(1)

            CalendarView(viewModel: viewModel)
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(2)

            YearsView(viewModel: viewModel)
                .tabItem {
                    Label("Years", systemImage: "clock.arrow.circlepath")
                }
                .tag(3)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
                .tag(4)

            MoreRootView(viewModel: viewModel)
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle")
                }
                .tag(5)
        }
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
        .tint(.memoryImportant)
        .toolbarBackground(
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.12, blue: 0.32),
                    Color.memoryBackground
                ],
                startPoint: .top,
                endPoint: .bottom
            ),
            for: .tabBar
        )
        .toolbarColorScheme(.dark, for: .tabBar)
        .shadow(color: Color.black.opacity(0.55), radius: 18, x: 0, y: -6)
    }
}

#Preview {
    ContentView()
}

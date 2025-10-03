//
//  ContentView.swift
//  Lyra
//
//  Created by Dax Crowley on 5/26/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var expenseManager = ExpenseManager()
    
    var body: some View {
        TabView {
            WeeklyView(expenseManager: expenseManager)
                .tabItem {
                    Image(systemName: "calendar.day.timeline.left")
                    Text("Weekly")
                }
            
            MonthlyView(expenseManager: expenseManager)
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Monthly")
                }
            
            YTDView(expenseManager: expenseManager)
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("YTD")
                }
        }
        .accentColor(.purple)
        .preferredColorScheme(.dark)
        .onAppear {
            // Customize tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.black
            appearance.shadowColor = UIColor.clear
            
            // Unselected tab item color
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor.gray
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.gray,
                .font: UIFont.systemFont(ofSize: 12, weight: .medium)
            ]
            
            // Selected tab item color
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemPurple
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor.systemPurple,
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
            ]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    ContentView()
}

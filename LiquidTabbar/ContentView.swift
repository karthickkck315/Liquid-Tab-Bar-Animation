//
//  ContentView.swift
//  LiquedTabbar
//
//  Created by IT-SSP on 18/06/26.
//

import SwiftUI

struct LiquidTabShape: Shape {

    var centerX: CGFloat

    var animatableData: CGFloat {
        get { centerX }
        set { centerX = newValue }
    }

    func path(in rect: CGRect) -> Path {

        var path = Path()

        let notchWidth: CGFloat = 70
        let notchDepth: CGFloat = 30

        path.move(to: .zero)

        path.addLine(to: CGPoint(x: centerX - notchWidth, y: 0))

        path.addCurve(
            to: CGPoint(x: centerX, y: -notchDepth),
            control1: CGPoint(x: centerX - 40, y: 0),
            control2: CGPoint(x: centerX - 35, y: -notchDepth)
        )

        path.addCurve(
            to: CGPoint(x: centerX + notchWidth, y: 0),
            control1: CGPoint(x: centerX + 35, y: -notchDepth),
            control2: CGPoint(x: centerX + 40, y: 0)
        )

        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))

        path.closeSubpath()

        return path
    }
}

struct ContentView: View {

    @State private var selectedTab: Tab = .home
    @Namespace private var animation

    var body: some View {
        ZStack(alignment: .bottom) {

            selectedTab.color
                .opacity(0.08)
                .ignoresSafeArea()

            VStack {
                Spacer()

                Image(systemName: selectedTab.icon)
                    .font(.system(size: 80))
                    .foregroundStyle(selectedTab.color)

                Text(selectedTab.title)
                    .font(.largeTitle.bold())

                Spacer()
            }

            LiquidTabBar(selectedTab: $selectedTab, animation: animation)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
    }
}

// MARK: - Liquid Tab Bar

struct LiquidTabBar: View {

    @Binding var selectedTab: Tab
    var animation: Namespace.ID
    @State private var tabBarWidth: CGFloat = 0

    var body: some View {

        GeometryReader { geo in

            let width = geo.size.width
            let tabWidth = width / CGFloat(Tab.allCases.count)

            ZStack(alignment: .topLeading) {

                LiquidTabShape(
                    centerX: tabWidth * (CGFloat(selectedTab.index) + 0.5)
                )
                .fill(.ultraThinMaterial)
                .glassEffect()
                .frame(height: 80)
                .shadow(radius: 10)

                Circle()
                    .fill(selectedTab.color.gradient)
                    .frame(width: 60, height: 60)
                    .overlay {
                        Image(systemName: selectedTab.icon)
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                    .offset(
                        x: tabWidth * CGFloat(selectedTab.index) + (tabWidth - 60) / 2,
                        y: -25
                    )
                    .matchedGeometryEffect(id: "LIQUID_TAB", in: animation)

                HStack(spacing: 0) {
                    ForEach(Tab.allCases, id: \.self) { tab in

                        Button {
                            withAnimation(.interactiveSpring(response: 0.45, dampingFraction: 0.75)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 6) {

                                Spacer()

                                Image(systemName: tab.icon)
                                    .font(.title3)
                                    .opacity(selectedTab == tab ? 0 : 1)

                                Text(tab.title)
                                    .font(.caption)
                                    .foregroundStyle(selectedTab == tab ? tab.color : .gray)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .frame(height: 80)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onEnded { value in

                        let index = Int(value.location.x / tabWidth)
                        let safeIndex = max(0, min(index, Tab.allCases.count - 1))

                        withAnimation(.interactiveSpring(response: 0.45, dampingFraction: 0.75)) {
                            selectedTab = Tab.allCases[safeIndex]
                        }
                    }
            )
        }
        .frame(height: 90)
    }
}

// MARK: - Tab Model

enum Tab: CaseIterable {
    case home
    case search
    case favorites
    case profile

    var title: String {
        switch self {
        case .home: return "Home"
        case .search: return "Search"
        case .favorites: return "Likes"
        case .profile: return "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .favorites: return "heart.fill"
        case .profile: return "person.fill"
        }
    }

    var color: Color {
        switch self {
        case .home: return .blue
        case .search: return .orange
        case .favorites: return .pink
        case .profile: return .purple
        }
    }

    var index: Int {
        switch self {
        case .home: return 0
        case .search: return 1
        case .favorites: return 2
        case .profile: return 3
        }
    }
}

#Preview {
    ContentView()
}

//
//  StatsView.swift
//  143MemoryLane
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView {
                    VStack(spacing: 20) {
                        Text("Statistics")
                            .memoryHeroTitleStyle()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatCard(
                                title: "Memories",
                                value: "\(viewModel.totalMemories)",
                                icon: "book.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Important",
                                value: "\(viewModel.importantMemories)",
                                icon: "star.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Favorites",
                                value: "\(viewModel.favoriteMemories)",
                                icon: "heart.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Day streak",
                                value: "\(viewModel.streakDays)",
                                icon: "flame.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Best streak",
                                value: "\(viewModel.longestStreakDays)",
                                icon: "chart.line.uptrend.xyaxis",
                                color: .memoryImportant
                            )
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Habit milestones")
                                .memorySectionTitleStyle()

                            Text("Based on your longest run of days with at least one memory.")
                                .font(.caption)
                                .foregroundColor(.memoryMuted)

                            ForEach(viewModel.streakMilestones) { milestone in
                                HStack {
                                    Image(systemName: milestone.unlocked ? "checkmark.seal.fill" : "seal")
                                        .foregroundColor(milestone.unlocked ? .memoryImportant : .memoryMuted)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(milestone.title)
                                            .foregroundColor(.white)
                                            .font(.subheadline)
                                        Text("\(milestone.days)+ days")
                                            .font(.caption2)
                                            .foregroundColor(.memoryMuted)
                                    }

                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .memoryDepthCard(cornerRadius: 18, emphasized: false)
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Activity by month")
                                .memorySectionTitleStyle()

                            if viewModel.monthlyActivity.isEmpty {
                                Text("Add memories to see your activity.")
                                    .font(.subheadline)
                                    .foregroundColor(.memoryMuted)
                            } else {
                                Chart {
                                    ForEach(viewModel.monthlyActivity) { data in
                                        BarMark(
                                            x: .value("Month", data.month),
                                            y: .value("Memories", data.count)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [
                                                    Color.memoryImportant,
                                                    Color(red: 0.95, green: 0.55, blue: 0.05)
                                                ],
                                                startPoint: .bottom,
                                                endPoint: .top
                                            )
                                        )
                                    }
                                }
                                .frame(height: 180)
                                .chartXAxis {
                                    AxisMarks { value in
                                        AxisValueLabel()
                                            .foregroundStyle(Color.memoryMuted)
                                    }
                                }
                                .chartYAxis {
                                    AxisMarks { value in
                                        AxisValueLabel()
                                            .foregroundStyle(Color.memoryMuted)
                                    }
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .memoryDepthCard(cornerRadius: 18, emphasized: false)
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Favorite categories")
                                .memorySectionTitleStyle()

                            if viewModel.categoryStats.isEmpty {
                                Text("No data yet.")
                                    .font(.subheadline)
                                    .foregroundColor(.memoryMuted)
                            } else {
                                ForEach(viewModel.categoryStats) { stat in
                                    HStack {
                                        Text(stat.emoji)
                                            .font(.title3)

                                        Text(stat.name)
                                            .foregroundColor(.white)

                                        Spacer()

                                        Text("\(stat.count)")
                                            .foregroundColor(.memoryImportant)
                                            .bold()
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .memoryDepthCard(cornerRadius: 18, emphasized: false)
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Common moods")
                                .memorySectionTitleStyle()

                            if viewModel.moodStats.isEmpty {
                                Text("No data yet.")
                                    .font(.subheadline)
                                    .foregroundColor(.memoryMuted)
                            } else {
                                ForEach(viewModel.moodStats) { stat in
                                    HStack {
                                        Image(systemName: stat.icon)
                                            .foregroundColor(.memoryImportant)
                                            .frame(width: 30)

                                        Text(stat.name)
                                            .foregroundColor(.white)

                                        Spacer()

                                        Text("\(stat.count)")
                                            .foregroundColor(.memoryImportant)
                                            .bold()
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .memoryDepthCard(cornerRadius: 18, emphasized: false)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

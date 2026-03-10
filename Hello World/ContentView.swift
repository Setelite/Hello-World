//
//  ContentView.swift
//  Hello World
//
//  Created by MAXIM GORNOSTAEV on 3/10/26.
//

import SwiftUI

struct ContentView: View {
    // Состояния для показа прогресса и запусков анимаций для заданий №1 и №2.
    @State private var showTask1Details = false
    @State private var showTask2Details = false
    @State private var animateHeader = false
    @State private var pulseTask1 = false
    @State private var pulseTask2 = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header

                    taskCard(
                        title: "Задание №1",
                        subtitle: "Базовый интерфейс и работа с компоновкой",
                        color: .blue,
                        isExpanded: showTask1Details,
                        isPulsing: pulseTask1,
                        action: {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                                showTask1Details.toggle()
                            }
                            pulseTask1.toggle()
                        },
                        details: [
                            "Создана аккуратная карточка с заголовком и описанием.",
                            "Добавлено раскрытие деталей через плавную spring-анимацию.",
                            "Сделан пульсирующий акцент, чтобы визуально отметить интерактивность."
                        ]
                    )

                    taskCard(
                        title: "Задание №2",
                        subtitle: "Работа с состоянием и реакцией интерфейса",
                        color: .green,
                        isExpanded: showTask2Details,
                        isPulsing: pulseTask2,
                        action: {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                showTask2Details.toggle()
                            }
                            pulseTask2.toggle()
                        },
                        details: [
                            "Добавлен второй независимый блок состояния.",
                            "Интерфейс реагирует на действия пользователя в реальном времени.",
                            "Использованы повторно те же UI-приёмы для закрепления практики."
                        ]
                    )

                    NavigationLink {
                        KnowledgeLabView()
                    } label: {
                        Label("Открыть Knowledge Studio", systemImage: "graduationcap")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(20)
            }
            .background(
                LinearGradient(
                    colors: [Color(.systemBackground), .cyan.opacity(0.12), .mint.opacity(0.1)],
                    startPoint: animateHeader ? .topLeading : .bottomTrailing,
                    endPoint: animateHeader ? .bottomTrailing : .topLeading
                )
                .ignoresSafeArea()
                // Непрерывная анимация фона помогает сделать экран «живым» без перегрузки. Смотрится по-современному.
                .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animateHeader)
            )
            .onAppear {
                animateHeader = true
            }
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(.indigo)
                .rotationEffect(.degrees(animateHeader ? 10 : -10))
                .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: animateHeader)

            Text("Hello, SwiftUI!")
                .font(.largeTitle.bold())

            Text("Практика по итогам трёх занятий")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func taskCard(
        title: String,
        subtitle: String,
        color: Color,
        isExpanded: Bool,
        isPulsing: Bool,
        action: @escaping () -> Void,
        details: [String]
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3.weight(.semibold))
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 32, height: 32)
                    .overlay {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption.bold())
                            .foregroundStyle(color)
                    }
            }

            Button(isExpanded ? "Свернуть" : "Показать, что изменено") {
                action()
            }
            .buttonStyle(.borderedProminent)
            .tint(color)
            .scaleEffect(isPulsing ? 1.03 : 0.97)
            .animation(.easeInOut(duration: 0.7).repeatCount(2, autoreverses: true), value: isPulsing)

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(details, id: \.self) { line in
                        Label(line, systemImage: "checkmark.circle.fill")
                            .font(.callout)
                            .foregroundStyle(.primary)
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(color.opacity(0.25), lineWidth: 1)
        }
        .shadow(color: color.opacity(0.15), radius: 8, y: 4)
    }
}

#Preview {
    ContentView()
}

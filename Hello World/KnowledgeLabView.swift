//
//  KnowledgeLabView.swift
//  Hello World
//
//  Created by MAXIM GORNOSTAEV on 3/10/26.
//

import SwiftUI
import Charts

struct KnowledgeEntry: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var details: String
    var category: String
    var imageName: String
}

struct QuizQuestion {
    var question: String
    var options: [String]
    var correctOption: String
    var rewardEntry: KnowledgeEntry
}

struct QuizTopic: Identifiable {
    let id = UUID()
    var title: String
    var category: String
    var questions: [QuizQuestion]
    var attempts: Int = 0
    var correct: Int = 0
}

@Observable
final class KnowledgeBaseModel {
    var entries: [KnowledgeEntry] = [
        KnowledgeEntry(title: "SwiftUI", details: "Декларативный UI-фреймворк от Apple.", category: "iOS", imageName: "swift"),
        KnowledgeEntry(title: "UIKit", details: "Классический UI-фреймворк, который можно встраивать в SwiftUI.", category: "iOS", imageName: "square.stack.3d.up")
    ]

    var quizTopics: [QuizTopic] = [
        QuizTopic(
            title: "SwiftUI Basics",
            category: "iOS",
            questions: [
                QuizQuestion(
                    question: "Какой фреймворк использует декларативный подход для интерфейса?",
                    options: ["UIKit", "SwiftUI", "CoreData"],
                    correctOption: "SwiftUI",
                    rewardEntry: KnowledgeEntry(
                        title: "Animation in SwiftUI",
                        details: "Анимации в SwiftUI добавляются через withAnimation и animation(_:value:).",
                        category: "UI",
                        imageName: "sparkles"
                    )
                )
            ]
        ),
        QuizTopic(
            title: "UIKit Essentials",
            category: "iOS",
            questions: [
                QuizQuestion(
                    question: "Какой класс отвечает за иерархию экранов в UIKit?",
                    options: ["UIViewController", "UIStackView", "UITableView"],
                    correctOption: "UIViewController",
                    rewardEntry: KnowledgeEntry(
                        title: "UIViewController",
                        details: "Контроллеры управляют жизненным циклом и интерфейсом в UIKit.",
                        category: "UIKit",
                        imageName: "rectangle.stack"
                    )
                )
            ]
        )
    ]

    var activeTopicID: QuizTopic.ID?
    var currentQuestionIndex = 0
    var totalQuizAttempts = 0
    var totalQuizCorrect = 0

    var solvedQuizCount = 0
    var addedManuallyCount = 0

    init() {
        activeTopicID = quizTopics.first?.id
    }

    func addManualEntry(title: String, details: String, category: String) {
        let newEntry = KnowledgeEntry(title: title, details: details, category: category, imageName: "book")
        withAnimation(.spring(duration: 0.35)) {
            entries.append(newEntry)
        }
        addedManuallyCount += 1
    }

    func updateEntry(id: KnowledgeEntry.ID, title: String, details: String, category: String, imageName: String) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        entries[index].title = title
        entries[index].details = details
        entries[index].category = category
        entries[index].imageName = imageName
    }

    func selectTopic(_ id: QuizTopic.ID) {
        activeTopicID = id
        currentQuestionIndex = 0
    }

    func currentTopic() -> QuizTopic? {
        guard let activeTopicID else { return nil }
        return quizTopics.first(where: { $0.id == activeTopicID })
    }

    func currentQuestion() -> QuizQuestion? {
        guard let topic = currentTopic(),
              topic.questions.indices.contains(currentQuestionIndex) else { return nil }
        return topic.questions[currentQuestionIndex]
    }

    @discardableResult
    func answer(_ option: String) -> Bool {
        guard let activeTopicID,
              let topicIndex = quizTopics.firstIndex(where: { $0.id == activeTopicID }),
              quizTopics[topicIndex].questions.indices.contains(currentQuestionIndex) else { return false }

        let question = quizTopics[topicIndex].questions[currentQuestionIndex]
        totalQuizAttempts += 1
        quizTopics[topicIndex].attempts += 1

        if option == question.correctOption {
            totalQuizCorrect += 1
            quizTopics[topicIndex].correct += 1

            if entries.contains(where: { $0.title == question.rewardEntry.title }) == false {
                withAnimation(.spring(duration: 0.35)) {
                    entries.append(question.rewardEntry)
                }
            }
            solvedQuizCount += 1
            return true
        }
        return false
    }

    func nextQuestion() {
        guard let topic = currentTopic() else { return }
        if topic.questions.isEmpty { return }
        currentQuestionIndex = (currentQuestionIndex + 1) % topic.questions.count
    }

    func addQuizTopic(title: String, category: String, questions: [QuizQuestion]) {
        let newTopic = QuizTopic(title: title, category: category, questions: questions)
        withAnimation(.spring(duration: 0.35)) {
            quizTopics.append(newTopic)
        }
        if activeTopicID == nil {
            activeTopicID = newTopic.id
        }
    }
}

struct KnowledgeLabView: View {
    @State private var model = KnowledgeBaseModel()
    @State private var selectedEntryID: KnowledgeEntry.ID?
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        if horizontalSizeClass == .compact {
            NavigationStack {
                KnowledgeListCompact(
                    model: model,
                    selectedEntryID: $selectedEntryID
                )
                .navigationTitle("Knowledge Lab")
            }
        } else {
            NavigationSplitView(columnVisibility: $columnVisibility) {
                InfoView(
                    entries: model.entries,
                    selectedEntryID: $selectedEntryID,
                    solvedQuizCount: model.solvedQuizCount,
                    addedManuallyCount: model.addedManuallyCount
                )
                .navigationTitle("Knowledge Lab")
            } detail: {
                KnowledgeDashboard(
                    model: model,
                    selectedEntryID: $selectedEntryID
                )
            }
        }
    }
}

struct InfoView: View {
    let entries: [KnowledgeEntry]
    @Binding var selectedEntryID: KnowledgeEntry.ID?
    let solvedQuizCount: Int
    let addedManuallyCount: Int

    var body: some View {
        List(selection: $selectedEntryID) {
            Section("База знаний") {
                ForEach(entries) { entry in
                    Label(entry.title, systemImage: entry.imageName)
                        .tag(entry.id)
                }
            }

            Section("Статистика") {
                Label("Решено викторин: \(solvedQuizCount)", systemImage: "checkmark.seal")
                Label("Добавлено вручную: \(addedManuallyCount)", systemImage: "square.and.pencil")
            }
        }
    }
}

struct KnowledgeListCompact: View {
    @Bindable var model: KnowledgeBaseModel
    @Binding var selectedEntryID: KnowledgeEntry.ID?

    var body: some View {
        List {
            Section("Knowledge Studio") {
                NavigationLink {
                    KnowledgeDashboard(
                        model: model,
                        selectedEntryID: $selectedEntryID
                    )
                } label: {
                    Label("Открыть студию", systemImage: "graduationcap")
                }
            }

            Section("База знаний") {
                ForEach(model.entries) { entry in
                    NavigationLink {
                        InfoDetails(entry: entry)
                            .onAppear {
                                selectedEntryID = entry.id
                            }
                    } label: {
                        Label(entry.title, systemImage: entry.imageName)
                    }
                }
            }

            Section("Статистика") {
                Label("Решено викторин: \(model.solvedQuizCount)", systemImage: "checkmark.seal")
                Label("Добавлено вручную: \(model.addedManuallyCount)", systemImage: "square.and.pencil")
            }
        }
    }
}

struct InfoDetails: View {
    let entry: KnowledgeEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(entry.category, systemImage: "folder")
                .font(.headline)
                .foregroundStyle(.secondary)

            Image(systemName: entry.imageName)
                .font(.system(size: 46))
                .foregroundStyle(.tint)
                .padding(.bottom, 4)

            Text(entry.title)
                .font(.largeTitle.bold())

            Text(entry.details)
                .font(.body)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(24)
        .navigationTitle("InfoDetails")
    }
}

struct KnowledgeDashboard: View {
    @Bindable var model: KnowledgeBaseModel
    @Binding var selectedEntryID: KnowledgeEntry.ID?

    @State private var chosenOption: String?
    @State private var showSuccess = false
    @State private var showFailure = false

    @State private var title = ""
    @State private var details = ""
    @State private var category = ""

    @State private var editTitle = ""
    @State private var editDetails = ""
    @State private var editCategory = ""
    @State private var editImageName = ""

    @State private var quizTopicTitle = ""
    @State private var quizTopicCategory = ""
    @State private var quizQuestionText = ""
    @State private var quizOptionsText = ""
    @State private var quizCorrectOption = ""
    @State private var rewardTitle = ""
    @State private var rewardDetails = ""
    @State private var rewardCategory = ""
    @State private var rewardImageName = ""
    @State private var draftQuestions: [QuizQuestion] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let activeEntry = model.entries.first(where: { $0.id == selectedEntryID }) {
                    Label("Активный InfoDetails: \(activeEntry.title)", systemImage: "scope")
                        .font(.headline)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(alignment: .trailing) {
                            Image(systemName: activeEntry.imageName)
                                .foregroundStyle(.tint)
                                .padding(.trailing, 12)
                        }
                } else {
                    Label("InfoDetails не выбран", systemImage: "circle.dotted")
                        .foregroundStyle(.secondary)
                }

                quizCard
                chartCard
                quizEditorCard
                editEntryCard
                addEntryCard
            }
            .padding(20)
        }
        .navigationTitle("Knowledge Studio")
        .onChange(of: selectedEntryID) { _, _ in
            syncEditorState()
        }
        .onAppear {
            syncEditorState()
        }
    }

    private var quizCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Викторина", systemImage: "brain.head.profile")
                .font(.title3.bold())

            if model.quizTopics.isEmpty {
                Text("Пока нет тем викторины. Добавьте тему ниже.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Тема", selection: Binding(
                    get: { model.activeTopicID ?? model.quizTopics.first?.id },
                    set: { newValue in
                        if let newValue { model.selectTopic(newValue) }
                        chosenOption = nil
                        showSuccess = false
                        showFailure = false
                    }
                )) {
                    ForEach(model.quizTopics) { topic in
                        Text(topic.title).tag(topic.id as QuizTopic.ID?)
                    }
                }
                .pickerStyle(.menu)

                if let question = model.currentQuestion() {
                    Text(question.question)
                        .font(.body)

                    ForEach(question.options, id: \.self) { option in
                        Button {
                            chosenOption = option
                            withAnimation(.snappy) {
                                showSuccess = model.answer(option)
                                showFailure = !showSuccess
                            }
                        } label: {
                            HStack {
                                Text(option)
                                Spacer()
                                if option == chosenOption {
                                    Image(systemName: option == question.correctOption ? "checkmark.circle.fill" : "xmark.circle.fill")
                                }
                            }
                        }
                        .buttonStyle(.bordered)
                        .tint(option == question.correctOption ? .green : .blue)
                    }

                    HStack {
                        Button("Следующий вопрос") {
                            withAnimation(.easeInOut) {
                                model.nextQuestion()
                                chosenOption = nil
                                showSuccess = false
                                showFailure = false
                            }
                        }
                        .buttonStyle(.bordered)

                        Spacer()

                        if let topic = model.currentTopic() {
                            Text("Вопрос \(model.currentQuestionIndex + 1) из \(topic.questions.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if showSuccess {
                        Label("Верно! Запись добавлена в базу знаний.", systemImage: "sparkles")
                            .foregroundStyle(.green)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    if showFailure {
                        Label("Неверно. Попробуйте следующий вопрос.", systemImage: "xmark.circle")
                            .foregroundStyle(.red)
                            .transition(.opacity)
                    }
                }
            }
        }
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .animation(.easeInOut, value: showSuccess)
        .animation(.easeInOut, value: showFailure)
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Статистика", systemImage: "chart.bar.xaxis")
                .font(.title3.bold())

            Chart {
                BarMark(
                    x: .value("Тип", "Викторина"),
                    y: .value("Количество", model.solvedQuizCount)
                )
                .foregroundStyle(.green.gradient)

                BarMark(
                    x: .value("Тип", "Ручной ввод"),
                    y: .value("Количество", model.addedManuallyCount)
                )
                .foregroundStyle(.blue.gradient)

                ForEach(categoryCounts(), id: \.category) { item in
                    BarMark(
                        x: .value("Тип", item.category),
                        y: .value("Количество", item.count)
                    )
                    .foregroundStyle(.orange.gradient)
                }
            }
            .frame(height: 180)
            .animation(.spring(), value: model.entries.count)

            Divider()

            HStack {
                Label("Попытки: \(model.totalQuizAttempts)", systemImage: "target")
                Label("Верные: \(model.totalQuizCorrect)", systemImage: "checkmark.circle")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Chart {
                ForEach(quizTopicStats(), id: \.id) { item in
                    BarMark(
                        x: .value("Тема", item.title),
                        y: .value("Успех", item.accuracy)
                    )
                    .foregroundStyle(.purple.gradient)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 140)
        }
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var quizEditorCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Редактор тем викторины", systemImage: "square.and.pencil")
                .font(.title3.bold())

            TextField("Название темы", text: $quizTopicTitle)
                .textFieldStyle(.roundedBorder)

            TextField("Категория темы", text: $quizTopicCategory)
                .textFieldStyle(.roundedBorder)

            Divider()

            TextField("Вопрос", text: $quizQuestionText)
                .textFieldStyle(.roundedBorder)

            TextField("Варианты (через запятую)", text: $quizOptionsText)
                .textFieldStyle(.roundedBorder)

            TextField("Правильный вариант", text: $quizCorrectOption)
                .textFieldStyle(.roundedBorder)

            TextField("Награда: заголовок", text: $rewardTitle)
                .textFieldStyle(.roundedBorder)

            TextField("Награда: категория", text: $rewardCategory)
                .textFieldStyle(.roundedBorder)

            TextField("Награда: иконка SF Symbols", text: $rewardImageName)
                .textFieldStyle(.roundedBorder)

            TextField("Награда: описание", text: $rewardDetails, axis: .vertical)
                .lineLimit(2...4)
                .textFieldStyle(.roundedBorder)

            Button("Добавить вопрос в черновик") {
                let options = quizOptionsText
                    .split(separator: ",")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                var normalizedOptions = options
                if options.contains(quizCorrectOption) == false, quizCorrectOption.isEmpty == false {
                    normalizedOptions.append(quizCorrectOption)
                }

                let rewardEntry = KnowledgeEntry(
                    title: rewardTitle.isEmpty ? quizQuestionText : rewardTitle,
                    details: rewardDetails.isEmpty ? "Добавлено из викторины." : rewardDetails,
                    category: rewardCategory.isEmpty ? quizTopicCategory : rewardCategory,
                    imageName: rewardImageName.isEmpty ? "sparkles" : rewardImageName
                )

                guard !quizQuestionText.isEmpty,
                      !normalizedOptions.isEmpty,
                      !quizCorrectOption.isEmpty else { return }

                let newQuestion = QuizQuestion(
                    question: quizQuestionText,
                    options: normalizedOptions,
                    correctOption: quizCorrectOption,
                    rewardEntry: rewardEntry
                )

                withAnimation(.easeInOut) {
                    draftQuestions.append(newQuestion)
                    quizQuestionText = ""
                    quizOptionsText = ""
                    quizCorrectOption = ""
                    rewardTitle = ""
                    rewardDetails = ""
                    rewardCategory = ""
                    rewardImageName = ""
                }
            }
            .buttonStyle(.bordered)
            .disabled(quizQuestionText.isEmpty || quizOptionsText.isEmpty || quizCorrectOption.isEmpty)

            if !draftQuestions.isEmpty {
                Text("Черновик вопросов: \(draftQuestions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Button("Создать тему викторины") {
                guard !quizTopicTitle.isEmpty,
                      !quizTopicCategory.isEmpty,
                      !draftQuestions.isEmpty else { return }

                model.addQuizTopic(title: quizTopicTitle, category: quizTopicCategory, questions: draftQuestions)
                withAnimation(.easeInOut) {
                    quizTopicTitle = ""
                    quizTopicCategory = ""
                    draftQuestions = []
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(quizTopicTitle.isEmpty || quizTopicCategory.isEmpty || draftQuestions.isEmpty)
        }
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var editEntryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Редактирование", systemImage: "slider.horizontal.3")
                .font(.title3.bold())

            if selectedEntryID == nil {
                Text("Выберите запись в базе знаний, чтобы редактировать текст или изображение.")
                    .foregroundStyle(.secondary)
            } else {
                TextField("Название", text: $editTitle)
                    .textFieldStyle(.roundedBorder)

                TextField("Категория", text: $editCategory)
                    .textFieldStyle(.roundedBorder)

                TextField("Описание", text: $editDetails, axis: .vertical)
                    .lineLimit(3...5)
                    .textFieldStyle(.roundedBorder)

                TextField("SF Symbols (например, book)", text: $editImageName)
                    .textFieldStyle(.roundedBorder)

                HStack {
                    Image(systemName: editImageName.isEmpty ? "questionmark" : editImageName)
                        .foregroundStyle(.tint)
                    Text("Предпросмотр иконки")
                        .foregroundStyle(.secondary)
                }

                Button("Сохранить изменения") {
                    guard let selectedEntryID else { return }
                    withAnimation(.easeInOut) {
                        model.updateEntry(
                            id: selectedEntryID,
                            title: editTitle,
                            details: editDetails,
                            category: editCategory,
                            imageName: editImageName.isEmpty ? "book" : editImageName
                        )
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(editTitle.isEmpty || editDetails.isEmpty || editCategory.isEmpty)
            }
        }
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var addEntryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Новая запись", systemImage: "plus.square.on.square")
                .font(.title3.bold())

            TextField("Название", text: $title)
                .textFieldStyle(.roundedBorder)

            TextField("Категория", text: $category)
                .textFieldStyle(.roundedBorder)

            TextField("Описание", text: $details, axis: .vertical)
                .lineLimit(3...5)
                .textFieldStyle(.roundedBorder)

            Button("Добавить в базу") {
                model.addManualEntry(title: title, details: details, category: category)
                withAnimation(.easeInOut) {
                    title = ""
                    details = ""
                    category = ""
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(title.isEmpty || details.isEmpty || category.isEmpty)
        }
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func categoryCounts() -> [(category: String, count: Int)] {
        let grouped = Dictionary(grouping: model.entries, by: \.category)
        return grouped.map { (key, value) in
            (category: key, count: value.count)
        }
        .sorted { $0.category < $1.category }
    }

    private func quizTopicStats() -> [(id: QuizTopic.ID, title: String, accuracy: Double)] {
        model.quizTopics.map { topic in
            let accuracy = topic.attempts == 0 ? 0 : (Double(topic.correct) / Double(topic.attempts)) * 100
            return (id: topic.id, title: topic.title, accuracy: accuracy)
        }
    }

    private func syncEditorState() {
        guard let selectedEntryID,
              let entry = model.entries.first(where: { $0.id == selectedEntryID }) else {
            editTitle = ""
            editDetails = ""
            editCategory = ""
            editImageName = ""
            return
        }
        editTitle = entry.title
        editDetails = entry.details
        editCategory = entry.category
        editImageName = entry.imageName
    }
}

#Preview {
    KnowledgeLabView()
}

import SwiftUI
import PhotosUI
import MapKit

struct CreateEventView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: EventStore
    
    // MARK: - State Properties
    @State private var currentStep: CreateEventStep = .templateSelection
    @State private var selectedTemplate: EventTemplate?
    @State private var eventTitle: String = ""
    @State private var selectedCategory: EventCategory = .other
    @State private var eventDate: Date = Date().addingTimeInterval(3600)
    @State private var eventTime: Date = Date().addingTimeInterval(3600)
    @State private var manualLocation: String = ""
    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var maxParticipants: Double = 5
    @State private var eventDescription: String = ""
    @State private var selectedImage: UIImage?
    @State private var requiresApproval: Bool = false
    @State private var participantsVisible: Bool = true
    
    // MARK: - UI State
    @FocusState private var titleFocused: Bool
    @State private var showImagePicker: Bool = false
    @State private var showMapPicker: Bool = false
    @State private var showingPreview: Bool = false
    @State private var isPublishing: Bool = false
    @State private var showSuccess: Bool = false
    
    // MARK: - Computed Properties
    var canProceedFromTemplate: Bool { selectedTemplate != nil }
    var canProceedFromStep1: Bool { !eventTitle.trimmingCharacters(in: .whitespaces).isEmpty && selectedCategory != .other }
    var canProceedFromStep2: Bool { !manualLocation.trimmingCharacters(in: .whitespaces).isEmpty || selectedCoordinate != nil }
    var canProceedFromStep3: Bool { eventDescription.count >= 10 }
    var canPublish: Bool { canProceedFromStep1 && canProceedFromStep2 && canProceedFromStep3 }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // MARK: - Progress Bar
                if currentStep != .templateSelection {
                    ProgressIndicator(currentStep: currentStep)
                }
                
                // MARK: - Content
                switch currentStep {
                case .templateSelection:
                    templateSelectionView
                case .basicInfo:
                    basicInfoStep
                case .locationSettings:
                    locationAndSettingsStep
                case .details:
                    detailsStep
                case .preview:
                    previewStep
                }
                
                Spacer()
                
                // MARK: - Navigation Buttons
                if currentStep != .templateSelection {
                    navigationButtons
                }
            }
            .padding(.horizontal, 20)
            .background(Color.emBackground.ignoresSafeArea())
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
                
                if currentStep != .templateSelection {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Taslak Kaydet") { saveDraft() }
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                PhotosPicker(selection: .constant(nil), matching: .images) {
                    Text("Fotoğraf Seç")
                }
            }
            .sheet(isPresented: $showMapPicker) {
                MapLocationPickerView(selectedCoordinate: $selectedCoordinate)
            }
            .fullScreenCover(isPresented: $showSuccess) {
                EventCreatedSuccessView {
                    dismiss()
                }
            }
        }
    }
    
    // MARK: - Progress Bar
    private var progressBar: some View {
        HStack(spacing: 8) {
            ForEach(1...3, id: \.self) { step in
                let stepEnum = CreateEventStep.allCases[step]
                let isCompleted = stepEnum.rawValue < currentStep.rawValue
                let isCurrent = stepEnum == currentStep
                
                HStack(spacing: 4) {
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 16, weight: .semibold))
                    } else {
                        Circle()
                            .fill(isCurrent ? Color.emPrimary : Color.gray.opacity(0.3))
                            .frame(width: 16, height: 16)
                    }
                    
                    if step < 3 {
                        Rectangle()
                            .fill(isCompleted ? Color.emPrimary : Color.gray.opacity(0.3))
                            .frame(height: 2)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Template Selection View
    private var templateSelectionView: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("🎉 Etkinlik Oluştur")
                    .font(.largeTitle.bold())
                    .foregroundColor(.emText)
                
                Text("Hızlı şablon seçin veya sıfırdan başlayın")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Template Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                ForEach(EventTemplate.allCases, id: \.self) { template in
                    TemplateSelectionCard(
                        template: template,
                        isSelected: selectedTemplate == template
                    ) {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            selectedTemplate = template
                            applyTemplate(template)
                            currentStep = .basicInfo
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(.top, 20)
    }
    
    // MARK: - Basic Info Step
    private var basicInfoStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Title Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Etkinlik Başlığı")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    TextField("Örn: Akşam Yürüyüşü", text: $eventTitle)
                        .font(.title2.bold())
                        .textFieldStyle(.roundedBorder)
                        .focused($titleFocused)
                        .onChange(of: eventTitle) { _, newValue in
                            if newValue.count > 50 {
                                eventTitle = String(newValue.prefix(50))
                            }
                        }
                    
                    Text("\(eventTitle.count)/50 karakter")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                
                // Category Selection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Kategori")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                        ForEach(EventCategory.allCases, id: \.self) { category in
                            CategorySelectionCard(
                                category: category,
                                isSelected: selectedCategory == category
                            ) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    selectedCategory = category
                                }
                            }
                        }
                    }
                }
                
                // Date and Time Selection
                VStack(alignment: .leading, spacing: 16) {
                    Text("Ne Zaman?")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    // Quick Date Options
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            QuickDateButton(title: "Bugün", isSelected: Calendar.current.isDateInToday(eventDate)) {
                                eventDate = Date()
                            }
                            QuickDateButton(title: "Yarın", isSelected: Calendar.current.isDateInTomorrow(eventDate)) {
                                eventDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
                            }
                            QuickDateButton(title: "Bu Hafta Sonu", isSelected: false) {
                                // Calculate next weekend
                            }
                            QuickDateButton(title: "Gelecek Hafta", isSelected: false) {
                                // Calculate next week
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                    
                    // Date and Time Pickers
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tarih")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            DatePicker("", selection: $eventDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Saat")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            DatePicker("", selection: $eventTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                        }
                    }
                }
            }
            .padding(.vertical, 20)
        }
    }
    
    // MARK: - Location and Settings Step
    private var locationAndSettingsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Location Selection
                VStack(alignment: .leading, spacing: 16) {
                    Text("Konum")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    // Manual Location Input
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.emPrimary)
                        TextField("Konum girin", text: $manualLocation)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    // Map Location Picker
                    Button {
                        showMapPicker = true
                    } label: {
                        HStack {
                            Image(systemName: "map.fill")
                            Text("📍 Haritadan Konum Seç")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.emPrimary.opacity(0.1))
                        .foregroundColor(.emPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    
                    // Popular Locations
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Popüler Yerler")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                PopularLocationCard(name: "Kordon Boyu", subtitle: "📍 İzmir")
                                PopularLocationCard(name: "Alsancak", subtitle: "📍 İzmir")
                                PopularLocationCard(name: "Bornova", subtitle: "📍 İzmir")
                                PopularLocationCard(name: "Karşıyaka", subtitle: "📍 İzmir")
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                }
                
                // Participant Settings
                VStack(alignment: .leading, spacing: 16) {
                    Text("Katılımcı Ayarları")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    VStack(spacing: 16) {
                        HStack {
                            Text("2")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Slider(value: $maxParticipants, in: 2...50, step: 1)
                                .accentColor(.emPrimary)
                            
                            Text("50+")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Text("\(Int(maxParticipants)) kişi")
                            .font(.title2.bold())
                            .foregroundColor(.emPrimary)
                            .frame(maxWidth: .infinity)
                    }
                    
                    // Quick Participant Options
                    HStack(spacing: 12) {
                        QuickParticipantButton(title: "5 kişi", value: 5) {
                            maxParticipants = 5
                        }
                        QuickParticipantButton(title: "10 kişi", value: 10) {
                            maxParticipants = 10
                        }
                        QuickParticipantButton(title: "20 kişi", value: 20) {
                            maxParticipants = 20
                        }
                        QuickParticipantButton(title: "Sınırsız", value: 999) {
                            maxParticipants = 999
                        }
                    }
                }
            }
            .padding(.vertical, 20)
        }
    }
    
    // MARK: - Details Step
    private var detailsStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Photo Upload
                VStack(alignment: .leading, spacing: 12) {
                    Text("Etkinlik Fotoğrafı")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                Button("Değiştir") {
                                    showImagePicker = true
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                                .padding(8),
                                alignment: .topTrailing
                            )
                    } else {
                        Button {
                            showImagePicker = true
                        } label: {
                            VStack(spacing: 12) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.emPrimary)
                                
                                Text("📸 Etkinlik Fotoğrafı Ekle")
                                    .font(.headline)
                                    .foregroundColor(.emPrimary)
                                
                                Text("Görsel etkinliğinizi daha çekici yapar")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [10]))
                                    .foregroundColor(.gray.opacity(0.5))
                            )
                        }
                    }
                }
                
                // Description
                VStack(alignment: .leading, spacing: 12) {
                    Text("Etkinlik Açıklaması")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    TextEditor(text: $eventDescription)
                        .frame(minHeight: 120)
                        .padding(12)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .onChange(of: eventDescription) { _, newValue in
                            if newValue.count > 500 {
                                eventDescription = String(newValue.prefix(500))
                            }
                        }
                    
                    Text("\(eventDescription.count)/500 karakter")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                
                // Additional Settings
                VStack(alignment: .leading, spacing: 16) {
                    Text("Ek Ayarlar")
                        .font(.headline)
                        .foregroundColor(.emText)
                    
                    VStack(spacing: 12) {
                        Toggle("Önceden onay gerekli", isOn: $requiresApproval)
                            .toggleStyle(SwitchToggleStyle(tint: .emPrimary))
                        
                        Toggle("Katılımcılar birbirini görebilir", isOn: $participantsVisible)
                            .toggleStyle(SwitchToggleStyle(tint: .emPrimary))
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(.vertical, 20)
        }
    }
    
    // MARK: - Preview Step
    private var previewStep: some View {
        VStack(spacing: 24) {
            Text("Etkinliğiniz böyle görünecek:")
                .font(.headline)
                .foregroundColor(.emText)
            
            // Event Card Preview
            EventCardPreview(
                title: eventTitle,
                category: selectedCategory,
                date: eventDate,
                time: eventTime,
                location: manualLocation,
                maxParticipants: Int(maxParticipants),
                description: eventDescription,
                image: selectedImage
            )
            .scaleEffect(0.95)
            .shadow(radius: 8)
            
            Spacer()
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentStep != .basicInfo {
                Button("← Geri") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep = currentStep.previous ?? .templateSelection
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            
            Spacer()
            
            if currentStep == .details {
                Button("Önizleme") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep = .preview
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!canProceedFromStep3)
            } else if currentStep == .preview {
                Button("🎉 Yayınla") {
                    publishEvent()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!canPublish || isPublishing)
                
                if isPublishing {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            } else {
                Button("İleri →") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentStep = currentStep.next ?? .details
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!canProceedFromCurrentStep)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Computed Properties
    private var navigationTitle: String {
        switch currentStep {
        case .templateSelection: return "Yeni Etkinlik"
        case .basicInfo: return "Temel Bilgiler"
        case .locationSettings: return "Konum & Ayarlar"
        case .details: return "Detaylar"
        case .preview: return "Önizleme"
        }
    }
    
    private var canProceedFromCurrentStep: Bool {
        switch currentStep {
        case .templateSelection: return canProceedFromTemplate
        case .basicInfo: return canProceedFromStep1
        case .locationSettings: return canProceedFromStep2
        case .details: return canProceedFromStep3
        case .preview: return canPublish
        }
    }
    
    // MARK: - Helper Methods
    private func applyTemplate(_ template: EventTemplate) {
        switch template {
        case .sport:
            selectedCategory = .sports
            eventDate = Date().addingTimeInterval(3600 * 2)
        case .music:
            selectedCategory = .music
            eventDate = Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date()
        case .food:
            selectedCategory = .food
            eventDate = Calendar.current.date(bySettingHour: 19, minute: 0, second: 0, of: Date()) ?? Date()
        case .coffee:
            selectedCategory = .other
            eventDate = Date().addingTimeInterval(3600)
        case .education:
            selectedCategory = .other
            eventDate = Date().addingTimeInterval(3600 * 3)
        case .custom:
            break
        }
        
        eventTime = eventDate
    }
    
    private func saveDraft() {
        // TODO: Implement draft saving
        print("Draft saved")
    }
    
    private func publishEvent() {
        isPublishing = true
        
        // Simulate publishing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isPublishing = false
            showSuccess = true
        }
    }
}

// MARK: - Supporting Views
struct TemplateSelectionCard: View {
    let template: EventTemplate
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Text(template.emoji)
                    .font(.system(size: 40))
                
                Text(template.title)
                    .font(.headline)
                    .foregroundColor(.emText)
                
                Text(template.description)
                    .font(.caption)
                    .foregroundColor(.emText.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Text("Hızlı Oluştur")
                    .font(.caption.bold())
                    .foregroundColor(.emSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.emSecondary.opacity(0.1))
                    .cornerRadius(12)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .fill(Color.white)
                    .shadow(color: isSelected ? .emPrimary.opacity(0.3) : .black.opacity(0.1), radius: 8, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(isSelected ? Color.emPrimary : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

struct ProgressIndicator: View {
    let currentStep: CreateEventStep
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(CreateEventStep.allCases, id: \.self) { step in
                if step == .templateSelection {
                    // Skip template selection in progress bar
                    EmptyView()
                } else {
                    Circle()
                        .fill(stepColor(for: step))
                        .frame(width: 12, height: 12)
                        .overlay(
                            Group {
                                if step.rawValue < currentStep.rawValue {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        )
                }
            }
        }
        .padding(.horizontal)
    }
    
    private func stepColor(for step: CreateEventStep) -> Color {
        if step.rawValue < currentStep.rawValue {
            return .emPrimary
        } else if step == currentStep {
            return .emPrimary
        } else {
            return .gray.opacity(0.3)
        }
    }
}

struct CategorySelectionCard: View {
    let category: EventCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(category.emoji)
                    .font(.title2)
                
                Text(category.name)
                    .font(.caption)
                    .foregroundColor(.emText)
                    .multilineTextAlignment(.center)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .fill(isSelected ? Color.emPrimary : Color.white)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(isSelected ? Color.emPrimary : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .foregroundColor(isSelected ? .white : .emText)
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.2), value: isSelected)
    }
}

struct QuickDateButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .foregroundColor(isSelected ? .white : .emText)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.emPrimary : Color.gray.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.emPrimary : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.2), value: isSelected)
    }
}

struct QuickParticipantButton: View {
    let title: String
    let value: Double
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .foregroundColor(.emText)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.gray.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PopularLocationCard: View {
    let name: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.emText)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

struct EventCardPreview: View {
    let title: String
    let category: EventCategory
    let date: Date
    let time: Date
    let location: String
    let maxParticipants: Int
    let description: String
    let image: UIImage?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text(category.emoji)
                    .font(.title2)
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(.emText)
                
                Spacer()
            }
            
            // Date and Location
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "calendar")
                    Text(date.emDisplay)
                    Image(systemName: "clock")
                    Text(time.emTimeDisplay)
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: "location")
                    Text(location)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            // Description
            if !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.emText)
                    .lineLimit(3)
            }
            
            // Footer
            HStack {
                Label("0/\(maxParticipants) kişi", systemImage: "person.2")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("Katıl")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.emPrimary)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .shadow(radius: 4)
    }
}

// MARK: - Extensions

// MARK: - Extensions
extension Date {
    var emTimeDisplay: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

// MARK: - Placeholder Views
struct MapLocationPickerView: View {
    @Binding var selectedCoordinate: CLLocationCoordinate2D?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Harita Konum Seçici")
                    .font(.headline)
                
                Text("Bu özellik yakında eklenecek")
                    .foregroundColor(.secondary)
                
                Button("Kapat") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .navigationTitle("Konum Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { dismiss() }
                }
            }
        }
    }
}

struct EventCreatedSuccessView: View {
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            // Confetti Animation Placeholder
            VStack(spacing: 16) {
                Text("🎉")
                    .font(.system(size: 80))
                
                Text("🎊")
                    .font(.system(size: 60))
                
                Text("✨")
                    .font(.system(size: 70))
            }
            .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: UUID())
            
            VStack(spacing: 16) {
                Text("🎉 Etkinliğiniz yayınlandı!")
                    .font(.largeTitle.bold())
                    .foregroundColor(.emText)
                    .multilineTextAlignment(.center)
                
                Text("Katılımcılar gelmeye başladığında bildirim alacaksınız")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                Button("Etkinliği Gör") {
                    onDismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                
                Button("Yeni Etkinlik Oluştur") {
                    onDismiss()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
        }
        .padding(32)
        .background(Color.emBackground.ignoresSafeArea())
    }
}



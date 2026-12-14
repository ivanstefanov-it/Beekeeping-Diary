import SwiftUI
import PhotosUI
import SwiftData

struct AddNewHiveScreen: View {
    let apiary: Apiary
    
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @State private var viewModel = CreateNewHiveViewModel()
    @State private var cameraImage: UIImage?
    @State private var photosPickerItem: PhotosPickerItem?
    @State private var showPhotoPicker = false
    @State private var showCamera = false
    @State private var showSourceDialog = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6))
                                .frame(height: 180)
                            
                            if let image = viewModel.previewImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 180)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            } else {
                                VStack {
                                    Image(systemName: "photo")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)
                                    
                                    Text("Tap to add photo")
                                        .foregroundColor(.gray)
                                        .font(.subheadline)
                                }
                            }
                        }
                        .onTapGesture {
                            showSourceDialog = true
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                
                Section("Hive Info") {
                    Picker("Hive type", selection: $viewModel.hiveType) {
                        ForEach(HiveTypes.allCases, id: \.self) {
                            Text($0.rawValue)
                        }
                    }

                    HStack {
                        Text("Frames")

                        Spacer()

                        TextField("10", value: $viewModel.numberOfFrames, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                    }

                    NavigationLink {
                        List {
                            ForEach(QueenColor.allCases, id: \.self) { color in
                                Button {
                                    viewModel.queenColor = color
                                } label: {
                                    HStack {
                                        Circle()
                                            .fill(color.swiftUIColor)
                                            .frame(width: 20, height: 20)
                                            .overlay {
                                                Circle()
                                                    .stroke(.gray, lineWidth: 1)
                                            }

                                        Text(color.displayName)

                                        Spacer()

                                        if viewModel.queenColor == color {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(colorScheme == .dark ? .white : .black)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .navigationTitle("Queen Color")
                    } label: {
                        HStack {
                            Text("Queen Color")

                            Spacer()

                            Circle()
                                .fill(viewModel.queenColor.swiftUIColor)
                                .frame(width: 16, height: 16)
                                .overlay {
                                    Circle()
                                        .stroke(.gray, lineWidth: 1)
                                }

                            Text(viewModel.queenColor.shortDisplayName)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("New Hive")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.save(context: context, apiary: apiary)
                        dismiss()
                    }
                }
            }
            .photosPicker(isPresented: $showPhotoPicker, selection: $photosPickerItem)
            .sheet(isPresented: $showCamera) {
                ImagePicker(image: $cameraImage)
            }
            .onChange(of: cameraImage) { _, newImage in
                if let newImage {
                    viewModel.setImage(newImage)
                }
            }
            .confirmationDialog("Select Image Source", isPresented: $showSourceDialog) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Take Photo", systemImage: "camera")
                    }
                }
                
                Button {
                    showPhotoPicker = true
                } label: {
                    Label("Choose from Library", systemImage: "photo")
                }
                
                if viewModel.previewImage != nil {
                    Button("Remove Photo", role: .destructive) {
                        viewModel.previewImage = nil
                        viewModel.setImage(nil)
                    }
                }
                
                Button("Cancel", role: .cancel) { }
            }
            .onChange(of: photosPickerItem) { _, newItem in
                viewModel.loadImage(from: newItem)
                photosPickerItem = nil
            }
        }
    }
}

#Preview {
    AddNewHiveScreen(
        apiary: .init(
            name: "Apiary name",
            city: "Sofia",
            registrationNumber: "1233121",
            hives: [.init(
                inspections: [.init(
                    haveQueen: false,
                    numbersOfOccupiedFrames: 10,
                    areEggsPresented: false,
                    areQueenCellsPresented: false,
                    areDroneCellsPresented: false,
                    numberOfFreeFrames: .none,
                    pollen: .none,
                    honey: .none,
                    cappedBrood: .none,
                    uncappedBrood: .none,
                    colonyStrenght: .medium,
                    broodPattern: .solid,
                    beeBehavior: .calm,
                    pestsAndDiseases: .ants,
                    hiveHygiene: .cleanHive,
                    swormingState: .none,
                    notes: "",
                    dateOfCreation: .now
                )],
                hiveType: .langstroth,
                numberOfFrames: 10,
                image: nil,
                queenColor: .none
            )]
        )
    )
}

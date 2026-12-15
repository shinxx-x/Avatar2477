import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var selectedJarName: String?
    @State private var selectedJarSize: Int64?
    @State private var statusMessage = "Chưa chọn tệp JAR"
    @State private var showingImporter = false
    @State private var isImporting = false

    private var jarURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Avatar258.jar")
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Avatar 24/7")
                            .font(.largeTitle.bold())
                        Text("Trình chạy Java ME độc lập — bản phát triển ban đầu")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    GroupBox("Tệp trò chơi") {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: "doc.zipper")
                                    .font(.title2)
                                VStack(alignment: .leading) {
                                    Text(selectedJarName ?? "Chưa có Avatar258.jar")
                                        .font(.headline)
                                    if let size = selectedJarSize {
                                        Text(ByteCountFormatter.string(fromByteCount: size, countStyle: .file))
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    } else {
                                        Text("Chọn JAR từ ứng dụng Tệp")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                            }
                            Button {
                                showingImporter = true
                            } label: {
                                Label("Chọn file JAR", systemImage: "folder")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding(.vertical, 4)
                    }

                    GroupBox("Trạng thái bộ máy Java ME") {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Chưa tích hợp VM Java ME", systemImage: "exclamationmark.circle")
                                .foregroundColor(.orange)
                            Text("Ứng dụng hiện mới nhập và lưu tệp JAR. Game chưa thể khởi chạy cho đến khi có VM CLDC 1.0 và các API MIDP 2.0 tương thích.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                    }

                    GroupBox("Tiến trình") {
                        VStack(alignment: .leading, spacing: 8) {
                            statusRow("Nhập JAR", complete: selectedJarName != nil)
                            statusRow("Đọc manifest MIDlet", complete: false)
                            statusRow("Khởi chạy game", complete: false)
                            statusRow("Tự động thao tác", complete: false)
                            statusRow("Duy trì nền 24/7", complete: false)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                    }

                    Text(statusMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.item],
            allowsMultipleSelection: false,
            onCompletion: handleImport
        )
        .overlay {
            if isImporting {
                ProgressView("Đang nhập JAR…")
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    @ViewBuilder
    private func statusRow(_ title: String, complete: Bool) -> some View {
        HStack {
            Image(systemName: complete ? "checkmark.circle.fill" : "circle")
                .foregroundColor(complete ? .green : .secondary)
            Text(title)
                .font(.subheadline)
            Spacer()
            Text(complete ? "Hoàn tất" : "Chưa làm")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            statusMessage = "Không thể chọn tệp: \(error.localizedDescription)"
        case .success(let urls):
            guard let source = urls.first else { return }
            isImporting = true
            let accessed = source.startAccessingSecurityScopedResource()
            defer {
                if accessed { source.stopAccessingSecurityScopedResource() }
                isImporting = false
            }

            do {
                let values = try source.resourceValues(forKeys: [.fileSizeKey, .nameKey])
                let data = try Data(contentsOf: source)
                guard data.count >= 4,
                      data[0] == 0x50, data[1] == 0x4B else {
                    statusMessage = "Tệp đã chọn không có chữ ký ZIP/JAR hợp lệ."
                    return
                }
                try data.write(to: jarURL, options: .atomic)
                selectedJarName = values.name ?? source.lastPathComponent
                selectedJarSize = Int64(data.count)
                statusMessage = "Đã lưu JAR vào vùng dữ liệu riêng của Avatar247. Đây chưa phải bước chạy game."
            } catch {
                statusMessage = "Lỗi khi lưu JAR: \(error.localizedDescription)"
            }
        }
    }
}

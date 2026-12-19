import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
import UIKit

@MainActor
final class SessionStore: ObservableObject {
    @Published var user: User?
    @Published var tasks: [DayTask] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    private var authListener: AuthStateDidChangeListenerHandle?
    private var taskListener: ListenerRegistration?

    init() {
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.user = user
                self?.listenToTasks()
            }
        }
    }

    deinit {
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
        taskListener?.remove()
    }

    func signUp(email: String, password: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        try await db.collection("users").document(result.user.uid).setData([
            "email": email,
            "createdAt": FieldValue.serverTimestamp()
        ])
    }

    func signIn(email: String, password: String) async throws {
        _ = try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func signOut() {
        do { try Auth.auth().signOut() }
        catch { errorMessage = error.localizedDescription }
    }

    private func listenToTasks() {
        taskListener?.remove()
        tasks = []
        guard let uid = user?.uid else { return }
        isLoading = true
        taskListener = db.collection("tasks")
            .whereField("ownerId", isEqualTo: uid)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                Task { @MainActor in
                    guard let self else { return }
                    self.isLoading = false
                    if let error {
                        self.errorMessage = error.localizedDescription
                        return
                    }
                    self.tasks = snapshot?.documents.map {
                        DayTask(id: $0.documentID, data: $0.data())
                    } ?? []
                }
            }
    }

    func addTask(title: String, note: String) async throws {
        guard let uid = user?.uid else { throw AppError.notSignedIn }
        try await db.collection("tasks").addDocument(data: [
            "ownerId": uid,
            "title": title,
            "note": note,
            "createdAt": FieldValue.serverTimestamp(),
            "completedDates": [String](),
            "photoURLs": [String: String]()
        ])
    }

    func deleteTask(_ task: DayTask) async throws {
        try await db.collection("tasks").document(task.id).delete()
        // Storage objects are retained only if separately removed; see README.
    }

    func completeTask(_ task: DayTask, image: UIImage?) async throws {
        guard let uid = user?.uid else { throw AppError.notSignedIn }
        let key = DateKey.string(from: .now)
        var updates: [String: Any] = [
            "completedDates": FieldValue.arrayUnion([key])
        ]

        if let image, let data = image.jpegData(compressionQuality: 0.78) {
            let path = "users/\(uid)/tasks/\(task.id)/\(key).jpg"
            let ref = Storage.storage().reference().child(path)
            _ = try await ref.putDataAsync(data, metadata: {
                let metadata = StorageMetadata()
                metadata.contentType = "image/jpeg"
                return metadata
            }())
            let url = try await ref.downloadURL()
            updates["photoURLs.\(key)"] = url.absoluteString
        }

        try await db.collection("tasks").document(task.id).updateData(updates)
    }

    func undoCompletion(_ task: DayTask) async throws {
        let key = DateKey.string(from: .now)
        try await db.collection("tasks").document(task.id).updateData([
            "completedDates": FieldValue.arrayRemove([key]),
            "photoURLs.\(key)": FieldValue.delete()
        ])
    }
}

enum AppError: LocalizedError {
    case notSignedIn
    var errorDescription: String? { "请先登录账号。" }
}

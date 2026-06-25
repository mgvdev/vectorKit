import Foundation

struct ProcessResult {
    let status: Int32
    let stdout: Data
    let stderr: Data
}

enum ProcessRunnerError: LocalizedError {
    case launchFailed(String)

    var errorDescription: String? {
        switch self {
        case .launchFailed(let message): return "Failed to launch engine: \(message)"
        }
    }
}

/// Runs an external executable asynchronously with cooperative cancellation.
///
/// Cancelling the surrounding `Task` terminates the child process. Standard output/error
/// are read only after termination, which is safe here because the engine writes its real
/// output to a file (the pipes carry only small diagnostic text).
enum ProcessRunner {
    static func run(executable: URL, arguments: [String]) async throws -> ProcessResult {
        try Task.checkCancellation()

        let process = Process()
        process.executableURL = executable
        process.arguments = arguments

        let outPipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = errPipe

        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                process.terminationHandler = { proc in
                    let out = outPipe.fileHandleForReading.readDataToEndOfFile()
                    let err = errPipe.fileHandleForReading.readDataToEndOfFile()
                    continuation.resume(
                        returning: ProcessResult(status: proc.terminationStatus, stdout: out, stderr: err)
                    )
                }
                do {
                    try process.run()
                } catch {
                    continuation.resume(throwing: ProcessRunnerError.launchFailed(error.localizedDescription))
                }
            }
        } onCancel: {
            process.terminate()
        }
    }
}

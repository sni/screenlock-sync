import Foundation

let directory = URL(fileURLWithPath: CommandLine.arguments[1])
let requests = DispatchQueue(label: "local.screenlock-sync.requests")

for (event, file) in [("Locked", "lock.sh"), ("Unlocked", "unlock.sh")] {
    let script = directory.appendingPathComponent(file)
    _ = DistributedNotificationCenter.default().addObserver(
        forName: Notification.Name("com.apple.screenIs\(event)"),
        object: nil, queue: .main
    ) { _ in
        requests.async {
            let task = Process()
            task.executableURL = script
            do {
                try task.run()
                task.waitUntilExit()
                if task.terminationStatus != 0 {
                    NSLog("%@ failed with status %d", file, task.terminationStatus)
                }
            } catch {
                NSLog("Cannot run %@: %@", file, error.localizedDescription)
            }
        }
    }
}

RunLoop.main.run()

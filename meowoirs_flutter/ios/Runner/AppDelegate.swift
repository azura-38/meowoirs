import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let collageShareChannelName = "com.limanex.meowoirs/collage_share"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "CollageSharePlugin") {
      let channel = FlutterMethodChannel(
        name: collageShareChannelName,
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "sharePngFile" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard
          let args = call.arguments as? [String: Any],
          let rawPath = args["filePath"] as? String
        else {
          result(
            FlutterError(
              code: "FILE_MISSING",
              message: "Collage PNG file path is missing.",
              details: nil
            )
          )
          return
        }

        let trimmedPath = rawPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPath.isEmpty, FileManager.default.fileExists(atPath: trimmedPath) else {
          result(
            FlutterError(
              code: "FILE_MISSING",
              message: "Collage PNG file could not be found.",
              details: nil
            )
          )
          return
        }

        let fileUrl = URL(fileURLWithPath: trimmedPath)
        var activityItems: [Any] = [fileUrl]
        if let text = args["text"] as? String, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
          activityItems.append(text)
        }

        DispatchQueue.main.async {
          guard let presenter = self?.topViewController() else {
            result("unavailable")
            return
          }

          let activityVC = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
          )
          if let subject = args["subject"] as? String, !subject.isEmpty {
            activityVC.setValue(subject, forKey: "subject")
          }
          if let popover = activityVC.popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = CGRect(
              x: presenter.view.bounds.midX,
              y: presenter.view.bounds.midY,
              width: 1,
              height: 1
            )
            popover.permittedArrowDirections = []
          }

          activityVC.completionWithItemsHandler = { _, completed, _, error in
            if let error = error {
              result(
                FlutterError(
                  code: "SHARE_FAILED",
                  message: error.localizedDescription,
                  details: nil
                )
              )
            } else {
              result(completed ? "shared" : "dismissed")
            }
          }

          presenter.present(activityVC, animated: true, completion: nil)
        }
      }
    }
  }

  private func topViewController() -> UIViewController? {
    let keyWindow = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var current = keyWindow?.rootViewController
    while let presented = current?.presentedViewController {
      current = presented
    }
    return current
  }
}

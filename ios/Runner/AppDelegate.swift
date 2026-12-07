import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
  // Aplikasi yang dibangun dengan SDK iOS 27 (Xcode 27) wajib memakai siklus
  // hidup UIScene; tanpa itu iOS 27 menolak meluncurkannya dan aplikasi mati di
  // layar pembuka (kejadian Angkasa Kata 1.4.8, 3 Nov 2026). Di UIScene jendela
  // baru ada saat SceneDelegate tersambung, sesudah didFinishLaunching. Dulu
  // controller diambil dari window?.rootViewController (Main.storyboard) — kini
  // nil. Mesin Flutter dinyalakan di sini supaya plugin dan channel
  // "com.orbit.digilib" terdaftar sebelum layar pertama; SceneDelegate memasang
  // mesin yang sama ke jendelanya dan memanggil makeSecure() seperti dulu.
  lazy var flutterEngine = FlutterEngine(name: "digilib")

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    flutterEngine.run()
    let channel = FlutterMethodChannel(name: "com.orbit.digilib", binaryMessenger: flutterEngine.binaryMessenger)
    startListening(for: channel)
    channel.setMethodCallHandler({
        (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
        switch call.method {
          case "removeSecure":
            self.window?.removeSecure()
            result(nil)
          default:
              result(nil)
        }
    })
    GeneratedPluginRegistrant.register(with: flutterEngine)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  } 

  private func startListening(for channel: FlutterMethodChannel) {
    if #available(iOS 11.0, *) {
    NotificationCenter.default.addObserver(
        forName: UIScreen.capturedDidChangeNotification,
        object: nil,
        queue: .main
      ) { notification in
        let isCaptured = UIScreen.main.isCaptured
        channel.invokeMethod("onScreenRecordingChanged", arguments: isCaptured)
      }
    }
    
    NotificationCenter.default.addObserver(
        forName: UIApplication.userDidTakeScreenshotNotification,
        object: nil,
        queue: .main
    ) { notification in
        channel.invokeMethod("onScreenshotTaken", arguments: nil)
    }
  }
}

//And this extension
extension UIWindow {
    /// Mengembalikan false (tanpa mengubah apa pun) bila layer jendela belum
    /// tertempel ke scene; kalau dipaksa, layer jendela masuk ke layer anaknya
    /// sendiri dan UIKit berputar tanpa henti.
    @discardableResult
    func makeSecure() -> Bool {
        guard let superlayer = self.layer.superlayer, viewWithTag(4450) == nil else { return false }
        let field = UITextField()
        field.isSecureTextEntry = true
        field.tag = 4450 // Tambahkan tag untuk identifikasi nanti
        // Berasal dari (0,0) seukuran jendela, tanpa constraint ke tengah: layer
        // jendela dipindah ke dalam layer field, jadi titik asal field = titik
        // asal tampilan. Dulu dipasang sebelum tata letak (field masih di 0,0);
        // di UIScene dipasang sesudahnya, dan field di tengah menggeser seluruh
        // tampilan setengah layar ke kanan bawah.
        field.frame = self.bounds
        field.isUserInteractionEnabled = false
        self.addSubview(field)
        superlayer.addSublayer(field.layer)
        if #available(iOS 17.0, *) {
          field.layer.sublayers?.last?.addSublayer(self.layer)
        } else {
          field.layer.sublayers?.first?.addSublayer(self.layer)
        }
        return true
    }
    
    func removeSecure() {
        if let field = self.viewWithTag(4450) as? UITextField {
            field.removeFromSuperview() // Menghapus UITextField dari UIWindow
        }
    }
}

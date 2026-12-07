import Flutter
import UIKit

// Siklus hidup UIScene — wajib untuk aplikasi yang dibangun dengan SDK iOS 27.
// Tanpa ini iOS 27 menolak meluncurkan aplikasi ("UIScene life cycle is
// required for apps built with this SDK") dan proses mati di layar pembuka.
//
// Flutter 3.19.1 (toolchain rilis) belum punya FlutterSceneDelegate, jadi
// jendelanya dibuat di sini dan memakai mesin yang dinyalakan AppDelegate.
// Pola yang sama sudah tayang di Angkasa Kata sejak 1.4.9.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  private var secureApplied = false

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene,
          let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
    let window = UIWindow(windowScene: windowScene)
    let controller = FlutterViewController(
      engine: appDelegate.flutterEngine, nibName: nil, bundle: nil)
    // Controller dari Main.storyboard dulu memasang LaunchScreen sendiri sampai
    // frame Flutter pertama; controller buatan kode tidak, sehingga layar
    // sempat hitam sesaat di antara layar pembuka dan splash.
    controller.loadDefaultSplashScreenView()
    window.rootViewController = controller
    self.window = window
    // FlutterAppDelegate dan channel removeSecure membaca AppDelegate.window.
    appDelegate.window = window
    window.makeKeyAndVisible()
  }

  func sceneDidBecomeActive(_ scene: UIScene) {
    // Perlindungan tangkapan & rekaman layar seperti sebelumnya (dulu dipasang
    // sekali di didFinishLaunching; dilepas read_controller lewat "removeSecure").
    // JANGAN dipindah ke willConnectTo: di sana layer jendela belum punya
    // superlayer, trik makeSecure membentuk siklus layer, dan aplikasi mati
    // (stack overflow di _recursiveEagerlyUpdateSafeAreaInsets, iOS 27, 8 Des 2026).
    guard !secureApplied, let window = window else { return }
    secureApplied = window.makeSecure()
  }

  func sceneDidDisconnect(_ scene: UIScene) {
    // iOS boleh memutus scene saat aplikasi di latar belakang. Lepaskan
    // FlutterViewController supaya mesin bisa dipasang ke controller baru
    // ketika scene tersambung lagi — satu mesin hanya boleh punya satu.
    if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
       appDelegate.window === window {
      appDelegate.window = nil
    }
    window = nil
    secureApplied = false
  }
}

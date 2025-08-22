// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum L10n {
  internal enum BannerView {
    internal enum Label {
      /// FAIL
      internal static let failResult = L10n.tr("Localizable", "BannerView.Label.failResult", fallback: "FAIL")
      /// %@ LEVEL
      internal static func level(_ p1: Any) -> String {
        return L10n.tr("Localizable", "BannerView.Label.level", String(describing: p1), fallback: "%@ LEVEL")
      }
      /// DONE
      internal static let winResult = L10n.tr("Localizable", "BannerView.Label.winResult", fallback: "DONE")
    }
  }
  internal enum Common {
    internal enum Alerts {
      /// Feature doesn't exist yet :(
      internal static let errorMissingFeatureText = L10n.tr("Localizable", "Common.Alerts.errorMissingFeatureText", fallback: "Feature doesn't exist yet :(")
      /// Error
      internal static let errorTitle = L10n.tr("Localizable", "Common.Alerts.errorTitle", fallback: "Error")
      /// Internet disconnected
      internal static let internetErrorTitle = L10n.tr("Localizable", "Common.Alerts.internetErrorTitle", fallback: "Internet disconnected")
      internal enum Purchase {
        /// Purchases are disabled in your device!
        internal static let disabled = L10n.tr("Localizable", "Common.Alerts.Purchase.disabled", fallback: "Purchases are disabled in your device!")
        /// Could not complete purchase process.
        /// Please try again.
        internal static let failed = L10n.tr("Localizable", "Common.Alerts.Purchase.failed", fallback: "Could not complete purchase process.\nPlease try again.")
        /// You've successfully bought this purchase!
        internal static let purchased = L10n.tr("Localizable", "Common.Alerts.Purchase.purchased", fallback: "You've successfully bought this purchase!")
        /// You've successfully restored your purchase!
        internal static let restored = L10n.tr("Localizable", "Common.Alerts.Purchase.restored", fallback: "You've successfully restored your purchase!")
      }
    }
    internal enum Comands {
      /// Cancel
      internal static let cancel = L10n.tr("Localizable", "Common.Comands.cancel", fallback: "Cancel")
      /// OK
      internal static let ok = L10n.tr("Localizable", "Common.Comands.ok", fallback: "OK")
    }
  }
  internal enum GameScene {
    internal enum Labels {
      /// Hold and drag me to set my flying path
      internal static let firstHint = L10n.tr("Localizable", "GameScene.Labels.firstHint", fallback: "Hold and drag me to set my flying path")
      /// During my flight, tap on the screen to accelerate me
      internal static let fourthHint = L10n.tr("Localizable", "GameScene.Labels.fourthHint", fallback: "During my flight, tap on the screen to accelerate me")
      /// Fuel indicator showing the power of my launch
      internal static let secondHint = L10n.tr("Localizable", "GameScene.Labels.secondHint", fallback: "Fuel indicator showing the power of my launch")
      /// Highlighted final point to land on
      internal static let thirdHint = L10n.tr("Localizable", "GameScene.Labels.thirdHint", fallback: "Highlighted final point to land on")
    }
  }
  internal enum LevelMapView {
    internal enum Label {
      /// UNIVERSE %@
      internal static func universe(_ p1: Any) -> String {
        return L10n.tr("Localizable", "LevelMapView.Label.universe", String(describing: p1), fallback: "UNIVERSE %@")
      }
    }
  }
  internal enum PauseScreen {
    internal enum Buttons {
      /// CONTINUE
      internal static let `continue` = L10n.tr("Localizable", "PauseScreen.Buttons.continue", fallback: "CONTINUE")
      /// MENU
      internal static let menu = L10n.tr("Localizable", "PauseScreen.Buttons.menu", fallback: "MENU")
      /// RETRY
      internal static let retry = L10n.tr("Localizable", "PauseScreen.Buttons.retry", fallback: "RETRY")
    }
  }
  internal enum RateUsView {
    internal enum Buttons {
      /// Send
      internal static let sendRating = L10n.tr("Localizable", "RateUsView.Buttons.sendRating", fallback: "Send")
    }
    internal enum Label {
      /// Rate
      /// Your Experience
      internal static let header = L10n.tr("Localizable", "RateUsView.Label.header", fallback: "Rate\nYour Experience")
    }
  }
  internal enum StartScreen {
    internal enum Buttons {
      /// ABOUT
      internal static let about = L10n.tr("Localizable", "StartScreen.Buttons.about", fallback: "ABOUT")
      /// GAME
      internal static let game = L10n.tr("Localizable", "StartScreen.Buttons.game", fallback: "GAME")
      /// LEVELS
      internal static let levels = L10n.tr("Localizable", "StartScreen.Buttons.levels", fallback: "LEVELS")
      /// MORE GAME
      internal static let moreApps = L10n.tr("Localizable", "StartScreen.Buttons.moreApps", fallback: "MORE GAME")
      /// PREFERENCES
      internal static let preferences = L10n.tr("Localizable", "StartScreen.Buttons.preferences", fallback: "PREFERENCES")
      /// REMOVE 
      ///    ADS
      internal static let removeAds = L10n.tr("Localizable", "StartScreen.Buttons.removeAds", fallback: "REMOVE \n   ADS")
      /// RESTORE PURCHASES
      internal static let restore = L10n.tr("Localizable", "StartScreen.Buttons.restore", fallback: "RESTORE PURCHASES")
    }
    internal enum Text {
      /// &
      internal static let and = L10n.tr("Localizable", "StartScreen.Text.and", fallback: "&")
      /// Privacy policy
      internal static let privacyPolicy = L10n.tr("Localizable", "StartScreen.Text.privacyPolicy", fallback: "Privacy policy")
      /// Terms of use
      internal static let termsOfUse = L10n.tr("Localizable", "StartScreen.Text.termsOfUse", fallback: "Terms of use")
    }
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type

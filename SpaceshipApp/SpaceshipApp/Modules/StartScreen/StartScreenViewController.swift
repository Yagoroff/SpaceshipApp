//
//  SettingsViewController.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 04.12.2022.
//

import StoreKit
import UIKit

final class StartScreenViewController: UIViewController {
    private lazy var startScreenView: StartScreenView = {
        let view = StartScreenView()
        view.viewDelegate = self
        return view
    }()
    
    weak var coordinator: CoordinatorProtocol?
    
    // MARK: - Initializers
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    // MARK: - View lifecycle
    override func loadView() {
        view = startScreenView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        IAPManager.shared.purchaseDelegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startScreenView.startRocketAnimation()
    }
}

extension StartScreenViewController: IAPManagerDelegate {
    func handlePurchaseStatus(status: IAPAlertType) {
        let alert = UIAlertController(
            title: nil,
            message: status.message(),
            preferredStyle: .alert
        )
        let handler: ((UIAlertAction) -> Void) = { [weak self] _ in
            guard let self else { return }
            if PreferencesStorage.isSubPurchased == true {
                self.startScreenView.hideRemoveAdsButton()
            }
        }
        alert.addAction(UIAlertAction(title: L10n.Common.Comands.ok, style: .cancel, handler: handler))
        present(alert, animated: true)
    }
}

// MARK: - StartScreenViewDelegate
extension StartScreenViewController: StartScreenViewDelegate {
    func startScreenViewRestoreButtonDidTap(_ startScreenView: StartScreenView) {
        IAPManager.shared.restorePurchase()
    }
    
    func startScreenViewDelegateLinkDidTap(_ startScreenView: StartScreenView, url: URL) {
        coordinator?.moveToWebDetailsScreen(url: url)
    }
    
    func startScreenViewPlayButtonDidTap(_ settingsScreenView: StartScreenView) {
        coordinator?.moveToGameScreen()
    }
    
    func startScreenViewLevelsButtonDidTap(_ startScreenView: StartScreenView) {
        coordinator?.moveToLevelMapScreen()
    }
    
    func startScreenViewAboutButtonDidTap(_ startScreenView: StartScreenView, url: URL) {
        coordinator?.moveToWebDetailsScreen(url: url)
    }
    
    func startScreenViewRateUsButtonDidTap(_ startScreenView: StartScreenView) {
        coordinator?.moveToRateUsScreen()
        AnalyticsManager.shared.log(.moreGames)
    }
    
    func startScreenViewMoreAppsButtonDidTap(_ startScreenView: StartScreenView) {
        coordinator?.moveToMoreGamesScreen()
    }
    
    func startScreenViewShareButtonDidTap(_ startScreenView: StartScreenView) {
        shareApp()
        AnalyticsManager.shared.log(.sharing)
    }
    
    func startScreenViewRemoveAdsButtonDidTap(_ startScreenView: StartScreenView) {
        IAPManager.shared.purchaseMyProduct(productID: .monthly)
    }
}

private extension StartScreenViewController {
    func throwErrorAlert() {
        let alert = UIAlertController(
            title: L10n.Common.Alerts.errorTitle,
                                      message: L10n.Common.Alerts.errorMissingFeatureText,
                                      preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(
            title: L10n.Common.Comands.cancel,
                                      style: .cancel,
                                      handler: nil
        ))
        present(alert, animated: true)
    }
    
    func shareApp() {
        let items = [URL(string: "https://apps.apple.com/pl/app/tap-beat-music-rhythm-trainer/id1608517152")]
        let ac = UIActivityViewController(activityItems: items as [Any], applicationActivities: nil)
        present(ac, animated: true)
    }
}

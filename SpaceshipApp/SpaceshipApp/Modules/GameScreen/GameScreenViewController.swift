//
//  GameScreenViewController.swift
//  DemoHit
//
//  Created by Игорь Ходжгоров on 23.11.2022.
//

import Combine
import GameplayKit
import GoogleMobileAds
import SpriteKit
import UIKit

final class GameScreenViewController: UIViewController {
    weak var coordinator: CoordinatorProtocol?
    private lazy var contentView = GameScreenView(frame: UIScreen.main.bounds)
    private var gameScene: GameScene?
    private var subscriptions = Set<AnyCancellable>()
    private var startingTime: CFTimeInterval = 0
    private lazy var finishTime: CFTimeInterval = 0
    
    // FIXME: Replace before posting!
    // Interstitial
    private var interstitial: GADInterstitialAd?
    private let interstitialAdUnitID: String = {
        #if DEBUG
            return "ca-app-pub-3940256099942544/4411468910" // Test
        #else
            return "ca-app-pub-9079483479822231/4625936252" // Ours
        #endif
    }()
    
    // Rewarded
    private var rewardedAd: GADRewardedAd?
    private let rewardedAdUnitID: String = {
        #if DEBUG
            return "ca-app-pub-3940256099942544/1712485313" // Test
        #else
            return "ca-app-pub-9079483479822231/4023301027" // Ours
        #endif
    }()
    
    override func loadView() {
        view = contentView
        startingTime = CACurrentMediaTime()
        AnalyticsManager.shared.log(.levelStarted(.init(numberLevel: PreferencesStorage.selectedNumberLevel)))
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.viewDelegate = self
        createScene(with: getLevelData(), withStartAnimation: true)
        createSubscription()
        addInternetConnectionObserver()
        NotificationCenter.default.post(name: .connectionNeedsToCheck, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
}

private extension GameScreenViewController {
    func createScene(with configuration: LevelValue, withStartAnimation: Bool) {
        let gravitySystem = GravitySystem()
        gameScene = GameScene(
            gravitySystem: gravitySystem,
            size: contentView.bounds.size,
            configuration: configuration,
            withStartAnimation: withStartAnimation
        )
        gameScene?.sceneDelegate = self
        gameScene?.scaleMode = .aspectFill
        gravitySystem.gravitySystemDelegate = gameScene
        loadRewardedAd()
        loadInterstitialAd()
        contentView.presentScene(gameScene)
    }
    
    func getLevelData() -> LevelValue {
        guard let sourcesURL = Bundle.main.url(forResource: "levels", withExtension: "json") else {
            fatalError("Could not find levels.json")
        }
        guard let levelData = try? Data(contentsOf: sourcesURL) else {
            fatalError("Could not conver data")
        }
        guard let levels = try? JSONDecoder().decode(Level.self, from: levelData) else {
            fatalError("There was a problem decoding the data")
        }
        guard let infoLevel = levels.getObject(at: PreferencesStorage.selectedNumberLevel - 1) else {
            fatalError("No level data found")
        }
        return infoLevel
    }
    
    func createSubscription() {
        PreferencesStorage.$starsCount
            .sink { count in
                self.contentView.starsCounter.text = String(count)
            }
            .store(in: &subscriptions)
    }
    
    @objc
    func throwConnectionAlert() {
        gameScene?.isPaused = true
        let alert = UIAlertController(
            title: L10n.Common.Alerts.errorTitle,
            message: L10n.Common.Alerts.internetErrorTitle,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(
            title: L10n.Common.Comands.ok,
            style: .cancel
        ) { [weak self] _ in
            guard let self else { return }
            self.contentView.removeBanner()
            self.contentView.removePauseScreenView()
            self.coordinator?.start()
        })
        present(alert, animated: true)
    }

    func addInternetConnectionObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(throwConnectionAlert),
            name: .connectionLostNotification,
            object: nil
        )
    }
}

extension GameScreenViewController: GameSceneDelegate {
    func gameSceneDidFinish(_ gameScene: GameScene, withResult win: Bool, withStars count: Int) {
        contentView.setBanner(withResult: win, countStars: count)
        if win {
            if PreferencesStorage.completedLevelsCount < LevelNumber.numberOfLevels &&
                PreferencesStorage.selectedNumberLevel == PreferencesStorage.completedLevelsCount {
                PreferencesStorage.completedLevelsCount += 1
                PreferencesStorage.starsCount += count
            }
            finishTime = CACurrentMediaTime() - startingTime
            AnalyticsManager.shared.log(.levelPassed(.init(
                numberLevel: PreferencesStorage.selectedNumberLevel,
                duration: finishTime
            )))
        }
        contentView.runBannerAnmation()
        gameScene.resetTeleportStateTimer = nil
        gameScene.isGamePaused = true
        NotificationCenter.default.post(name: .connectionNeedsToCheck, object: nil)
    }
}

extension GameScreenViewController: GameScreenViewDelegate {
    
    func gameScreenViewSettingsButtonDidTap(_ gameScreenView: GameScreenView) {
        guard gameScene?.isGamePaused == false else { return }
        contentView.setPauseScreen()
        contentView.runPauseAnmation()
        gameScene?.isGamePaused = true
    }
    
    func gameScreenViewMenuButtonDidTap(_ gameScreenView: GameScreenView) {
        contentView.removeBanner()
        contentView.removePauseScreenView()
        coordinator?.start()
    }
    
    func gameScreenViewRetryButtonDidTap(_ gameScreenView: GameScreenView) {
        showRewardedAd() /// let user play if ad not loaded
        contentView.removeBanner()
        contentView.removePauseScreenView()
        createScene(with: getLevelData(), withStartAnimation: false)
        NotificationCenter.default.post(name: .connectionNeedsToCheck, object: nil)
    }
    
    func gameScreenViewContinueButtonDidTap(_ gameScreenView: GameScreenView) {
        contentView.removePauseScreenView()
        gameScene?.isGamePaused = false
    }
    
    func gameScreenViewNextLevelButtonDidTap(_ gameScreenView: GameScreenView) {
        contentView.removeBanner()
        contentView.removePauseScreenView()
        if PreferencesStorage.selectedNumberLevel < LevelNumber.numberOfLevels {
            PreferencesStorage.selectedNumberLevel += 1
        }
        showInterstitialAd()
        createScene(with: getLevelData(), withStartAnimation: true)
        startingTime = CACurrentMediaTime()
        AnalyticsManager.shared.log(.levelStarted(.init(numberLevel: PreferencesStorage.selectedNumberLevel)))
    }
    
    func gameScreenViewAnimationButtonDidTap(_ gameScreenView: GameScreenView) {
        gameScene?.repeatAnimationToPlanet()
    }
}

extension GameScreenViewController: GADFullScreenContentDelegate {
    
    // MARK: Interstitial ad
    private func loadInterstitialAd() {
        guard !PreferencesStorage.isSubPurchased else { return }
        
        let request = GADRequest()
        GADInterstitialAd.load(
            withAdUnitID: interstitialAdUnitID,
            request: request
        ) { [self] ad, error in
            if let error = error {
                print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                return
            }
            interstitial = ad
            interstitial?.fullScreenContentDelegate = self
        }
    }
    
    private func showInterstitialAd() {
        guard !PreferencesStorage.isSubPurchased,
              let interstitial
        else { return }
        interstitial.present(fromRootViewController: self)
    }
    
    // MARK: Rewarded ad
    private func loadRewardedAd() {
        guard !PreferencesStorage.isSubPurchased else { return }
        
        let request = GADRequest()
        GADRewardedAd.load(
            withAdUnitID: self.rewardedAdUnitID,
            request: request
        ) { [self] ad, error in
            if let error = error {
                print("Failed to load rewarded ad with error: \(error.localizedDescription)")
                return
            }
            rewardedAd = ad
            print("Rewarded ad loaded.")
            rewardedAd?.fullScreenContentDelegate = self
        }
    }
    
    private func showRewardedAd() {
        guard !PreferencesStorage.isSubPurchased,
              let ad = rewardedAd
        else { return }

        ad.present(fromRootViewController: self) { [weak self] in
            guard let self else { return }
            self.retryAfterRewardedAd()
        }
    }
    
    private func retryAfterRewardedAd() {
//         No reward because we let the user play if the ad didn't load
    }

    /// Tells the delegate that the ad failed to present full screen content.
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad did fail to present full screen content.")
        if ad.description.lowercased().contains("reward") {
            loadRewardedAd()
        } else {
            loadInterstitialAd()
        }
    }
    
    /// Tells the delegate that the ad will present full screen content.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad will present full screen content.")
    }
    
    /// Tells the delegate that the ad dismissed full screen content.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
        createScene(with: getLevelData(), withStartAnimation: true)
    }
}

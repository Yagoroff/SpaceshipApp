//
//  MainCoordinator.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 05.12.2022.
//

import UIKit

protocol CoordinatorProtocol: AnyObject {
    func changeRootController()
    func moveToSplashScreen()
    func start()
    func moveToGameScreen()
    func moveToLevelMapScreen()
    func moveToWebDetailsScreen(url: URL?)
    func moveToRateUsScreen()
    func moveToMoreGamesScreen()
}

final class AppCoordinator: CoordinatorProtocol {
    
    weak var window: UIWindow?
    var navigationController: UINavigationController?
    private var factory: ScreenFactoryProtocol
    
    init(window: UIWindow?) {
        self.factory = ScreenFactory()
        self.window = window
        self.navigationController = UINavigationController()
        window?.rootViewController = navigationController
    }
    
    func changeRootController() {
        let viewController = factory.makeTargetTo(screen: .startScreen, of: self)
        navigationController = UINavigationController(rootViewController: viewController)
        window?.rootViewController = navigationController
    }
    
    func moveToSplashScreen() {
        let viewController = factory.makeTargetTo(screen: .splashScreen, of: self)
        navigationController?.push(to: viewController, animated: false)
    }
    
    func start() {
        navigationController?.popToRootViewController(animated: true)
    }
    
    func moveToLevelMapScreen() {
        let viewController = factory.makeTargetTo(screen: .levelMapScreen, of: self)
        navigationController?.push(to: viewController, animated: true)
    }
    
    func moveToGameScreen() {
        let viewController = factory.makeTargetTo(screen: .gameScreen, of: self)
        navigationController?.popToRootViewController(animated: true)
        navigationController?.push(to: viewController, animated: true)
    }
    
    func moveToWebDetailsScreen(url: URL?) {
        let viewController = factory.makeTargetTo(screen: .webDetailsScreen(context: url), of: self)
        navigationController?.push(to: viewController, animated: true)
    }
    
    func moveToRateUsScreen() {
        let viewController = factory.makeTargetTo(screen: .rateUs, of: self)
        navigationController?.push(to: viewController, animated: true)
    }
    
    func moveToMoreGamesScreen() {
        let viewController = factory.makeTargetTo(screen: .moreGames, of: self)
        navigationController?.push(to: viewController, animated: false)
    }
}

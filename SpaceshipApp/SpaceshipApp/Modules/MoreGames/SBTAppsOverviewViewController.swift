//
//  SBTAppOverviewViewController.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 01.12.2021.
//

import UIKit

public protocol SBTAppsOverviewViewControllerDelegate: AnyObject {
    
    /**
     Called when the User tap on the "Download on the App Store" button.
     
     - attention: If the User decides to close apps overview screen without redirection to App Store for any app parameters: application and appID - is nil.
     
     - parameter application: Name of the turned App.
     - parameter appID: App ID available in App Store.
     */
    func appsOverviewViewController(userDidOpenAppStoreFor application: String?, with appID: String?)
}

/**
 Create instance of this view controller and present it from your current screen to show Users all pull of available applications of 7thBeat Publisher.
 
 You are to just find out suitable event or time to use this module relatively user session.
 All necessery logic is already included in this overview and data fetching will be completed in background and asynchronously.
 
 - attention: Track some analytic markers if you want. Set a delegate property as your current UIViewController.
 
 - Preferable way to use:
 
 @code
 
 override func viewDidAppear(_ animated: Bool) {
 super.viewDidAppear(animated)
 if #NeedShowAppsOverview {
 let overviewVC = SBTAppsOverviewViewController(with: #YourAppAccentColor,
 and: #YourLocalizedTitle)
 overviewVC.delegate = self
 self.present(
 overviewVC,
 animated: true,
 completion: nil
 )
 }
 }
 
 @endcode
 */
public final class SBTAppsOverviewViewController: UIKit.UIViewController {
    
    weak var delegate: SBTAppsOverviewViewControllerDelegate?
    weak var coordinator: CoordinatorProtocol?
    
    // MARK: - UI complonents
    private var blurCover: UIView? {
        didSet {
            blurCover?.alpha = 0.8
        }
    }
    private let headerTitle: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.numberOfLines = 2
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        return label
    }()
    
    private lazy var backButton: BackButton = {
        let button = BackButton()
        button.addAction(UIAction { [weak self] _ in if let self {
            self.backButtonDidTap()
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private let pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.isUserInteractionEnabled = false
        return pageControl
    }()
    
    private let backgroundImage: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "background"))
        return imageView
    }()
    
    private let pageViewController: SBTAppsPagesViewController
    
    // MARK: - Initializer
    
    /**
     Use this Initializer to create and present complex Screen with all available 7thBeat apps in AppStore.
     Logic about fetching app's data and downloading images and AppStore links from API are already included here.
     
     - parameter accentColor: Set your own Accent for button and App tile background color on the screen according to your current App.
     - parameter title: Optionally set your Localized text to the screen header. Default is "More Apps".
     
     - attention : Don't use this module from your Storyboard or Xib initialization because of init?(coder:) is not implemented.
     */
    init(with accentColor: UIColor, and title: String? = "More Apps") {
        self.headerTitle.text = title
        self.pageViewController = SBTAppsPagesViewController(
            with: accentColor,
                                                             transitionStyle: .scroll,
                                                             navigationOrientation: .horizontal,
                                                             options: nil
        )
        super.init(nibName: nil, bundle: nil)
        modalTransitionStyle = .crossDissolve
        modalPresentationStyle = .overFullScreen
        self.pageViewController.submitChoosenApp = { [weak self] application, appID in
            self?.delegate?.appsOverviewViewController(userDidOpenAppStoreFor: application, with: appID)
        }
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UIViewController lifecycle methods
    override public func viewDidLoad() {
        super.viewDidLoad()
        pageViewController.pageDelegate = self
        setupSubviews()
    }
    
    override public func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let offset: CGFloat = 16
        let edge: CGFloat = 48
        blurCover?.frame = view.bounds
        
        backgroundImage.frame = CGRect(
            x: 0,
            y: 0,
            width: view.frame.width,
            height: view.frame.height
        )
        headerTitle.frame = CGRect(
            x: 2 * offset + edge,
            y: 1.6 * offset + offset,
            width: view.frame.width - 4 * offset - 2 * edge,
            height: edge
        )
        backButton.frame = CGRect(
            x: headerTitle.frame.minX - 4 * offset,
            y: headerTitle.frame.minY,
            width: edge,
            height: edge
        )
        pageViewController.view.frame = CGRect(
            x: 0,
            y: 0,
            width: view.frame.width,
            height: view.frame.height
        )
        pageControl.frame = CGRect(
            x: offset,
            y: view.center.y + 200,
            width: view.bounds.width - 2 * offset,
            height: 18
        )
    }
}

// MARK: - Service Methods
private extension SBTAppsOverviewViewController {
    
    func setupSubviews() {
        view.addSubview(backgroundImage)
        addChild(pageViewController)
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParent: self)
        view.addSubview(headerTitle)
        view.addSubview(backButton)
        view.addSubview(pageControl)
    }
    
    func backButtonDidTap() {
        coordinator?.start()
    }
}

// MARK: - Private Selectors
@objc
private extension SBTAppsOverviewViewController {
    
    func closeScreen(_ sender: UIButton) {
        delegate?.appsOverviewViewController(userDidOpenAppStoreFor: nil, with: nil)
        navigationController?.popViewController(animated: true)
        dismiss(animated: true, completion: nil)
    }
    
    func buttonDidTouchDown(_ sender: UIButton) {
    }
    
    func buttonDidTouchCancel(_ sender: UIButton) {
    }
}

// MARK: - SBTAppsPagesViewControllerDelegate
extension SBTAppsOverviewViewController: SBTAppsPagesViewControllerDelegate {
    
    func appsPagesViewController(pageViewController: SBTAppsPagesViewController, didUpdatePageCount count: Int) {
        pageControl.numberOfPages = count
    }
    
    func appsPagesViewController(pageViewController: SBTAppsPagesViewController, didUpdatePageIndex index: Int) {
        pageControl.currentPage = index
    }
}

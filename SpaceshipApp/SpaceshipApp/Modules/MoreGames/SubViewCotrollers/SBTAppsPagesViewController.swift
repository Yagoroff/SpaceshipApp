//
//  SBTAppsPageViewController.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 01.12.2021.
//

import Charts
import UIKit

final class SBTAppsPagesViewController: UIPageViewController {
    
    weak var pageDelegate: SBTAppsPagesViewControllerDelegate?
    var submitChoosenApp: ((String, String) -> Void)?
    
    private let appFetcher = SBTAppOverviewFetcher()
    
    private lazy var orderedAppPages: [SBTAppPageViewController] = []
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.isHidden = false
        return indicator
    }()
    
    private let accentColor: UIColor
    
    // MARK: - Initialization
    init(
        with accentColor: UIColor,
        transitionStyle: UIPageViewController.TransitionStyle,
        navigationOrientation: UIPageViewController.NavigationOrientation,
        options: [UIPageViewController.OptionsKey: Any]?
    ) {
        self.accentColor = accentColor
        self.loadingIndicator.color = accentColor
        super.init(transitionStyle: transitionStyle, navigationOrientation: navigationOrientation, options: options)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UIViewController lifecycle methods
    override func viewDidLoad() {
        super.viewDidLoad()
        dataSource = self
        delegate = self
        view.addSubview(loadingIndicator)
        fetchData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        loadingIndicator.center = view.center
    }
}

// MARK: - Service Methods
private extension SBTAppsPagesViewController {
    
    func fetchData() {
        loadingIndicator.startAnimating()
        appFetcher.downloadApps { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let objects):
                    self.setPagesOrder(with: objects)
                case .failure(let error):
                    self.showFailAlert(with: error.localizedDescription)
                }
            }
        }
    }
    
    func setPagesOrder(with objects: [SBTAppOverviewPromoData]) {
        objects.forEach { object in
            self.orderedAppPages.append(
                SBTAppPageViewController(
                    with: accentColor,
                    and: SBTAppPageViewModel(
                        name: object.title,
                        description: object.description,
                        appStoreId: object.appId,
                        iconURL: object.icon,
                        coverURL: object.cover
                    ),
                    submitChoosenApp
                )
            )
        }
        self.setupPages()
    }
    
    func setupPages() {
        self.setViewControllers(
            // swiftlint:disable all
            [self.orderedAppPages.first!],
            // swiftlint:enable all
            direction: .forward,
            animated: true,
            completion: nil
        )
        self.pageDelegate?.appsPagesViewController(
            pageViewController: self,
            didUpdatePageCount: self.orderedAppPages.count
        )
        self.loadingIndicator.stopAnimating()
    }
    
    func showFailAlert(with error: String) {
        let alert = UIAlertController(
            title: "Ooops!",
            message: error,
            preferredStyle: .actionSheet
        )
        let cancelAction = UIAlertAction(
            title: "OK",
            style: .cancel
        ) { [weak self] _ in
            self?.dismiss(animated: true) { [weak self] in
                self?.parent?.dismiss(animated: true)
            }
        }
        alert.addAction(cancelAction)
        present(alert, animated: true) { [weak self] in
            self?.loadingIndicator.stopAnimating()
        }
    }
}

// MARK: - UIPageViewControllerDelegate
extension SBTAppsPagesViewController: UIPageViewControllerDelegate {
    
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIKit.UIViewController], transitionCompleted completed: Bool) {
        if let firstViewController = viewControllers?.first as? SBTAppPageViewController,
           let index = orderedAppPages.firstIndex(of: firstViewController) {
            pageDelegate?.appsPagesViewController(
                pageViewController: self,
                didUpdatePageIndex: index
            )
        }
    }
}

// MARK: - UIPageViewControllerDataSource
extension SBTAppsPagesViewController: UIPageViewControllerDataSource {
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIKit.UIViewController) -> UIKit.UIViewController? {
        guard let appPage = viewController as? SBTAppPageViewController,
              let index = orderedAppPages.firstIndex(of: appPage) else {
            return nil
        }
        let prevIndex = index - 1
        guard prevIndex >= 0 else {
            return nil
        }
        guard orderedAppPages.count > prevIndex else {
            return nil
        }
        return orderedAppPages[prevIndex]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIKit.UIViewController) -> UIKit.UIViewController? {
        guard let appPage = viewController as? SBTAppPageViewController,
              let index = orderedAppPages.firstIndex(of: appPage)
        else {
            return nil
        }
        let nextIndex = index + 1
        let orderCount = orderedAppPages.count
        guard orderCount != nextIndex else {
            return nil
        }
        guard orderCount > nextIndex else {
            return nil
        }
        return orderedAppPages[nextIndex]
    }
}

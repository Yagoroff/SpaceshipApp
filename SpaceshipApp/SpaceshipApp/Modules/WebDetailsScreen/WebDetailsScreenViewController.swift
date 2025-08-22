//
//  WebDetailsScreenViewController.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 05.12.2022.
//

import UIKit
import WebKit

final class WebDetailsScreenViewController: UIViewController {
    
    private let webView = WKWebView()
    private var screenUrl: URL?
    
    init(screenUrl: URL?) {
        self.screenUrl = screenUrl
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = webView
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        webView.load(screenUrl)
    }
}

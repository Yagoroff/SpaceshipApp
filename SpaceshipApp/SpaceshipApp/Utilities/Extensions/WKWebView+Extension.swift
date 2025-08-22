//
//  WKWebView+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 05.12.2022.
//

import WebKit

extension WKWebView {
    func load(_ screenUrl: URL?) {
        guard let screenUrl = screenUrl else { return }
        let request = URLRequest(url: screenUrl)
        load(request)
    }
}

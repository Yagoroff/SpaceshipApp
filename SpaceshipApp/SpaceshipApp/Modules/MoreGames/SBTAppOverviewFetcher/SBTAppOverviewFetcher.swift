//
//  SBTAppOverviewFetcher.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 06.12.2021.
//

import Foundation
import UIKit

final class SBTAppOverviewFetcher {
    
    typealias FetchPromoResult = (Result<[SBTAppOverviewPromoData], SBTAppOverviewFetcher.APIError>) -> Void
    
    private let decoder = JSONDecoder()
    
    /// Using to sent to the service info about current language of the user.
    private let local: String = {
        return Locale.current.languageCode ?? "en"
    }()
    
    /// Local Structure to save critical API constants.
    ///
    /// - authToken: Universal API key to manage with authorization on backend service.
    /// - schemaURL: Schema of network transport protocol.
    /// - baseURL: URL basement of backend service.
    /// - promoAppsPath: Path for endpoint with Promo-apps objects.
    private enum URLConstants {
        // swiftlint:disable all
        static let authToken = "APP-1-1639395916927-iJXVkM4MpAOrxyvNTRu3fpdIlbI7So7LUepX8SvBUMxhKuPfayDSmE4jZB1ONMu87iFZzfailqCaV0LtEhgEt9pHsgCPYKX0zCsDzO4OLJKdrKYFdRAprzw2D8L5k8g2WDeKh3CoWYFZWvA1CbqfafDTBLcEiKo8E3SDpCo8O6k7KYZFpqxMh7lOehnRtyqJKmz55pH8jXqwEiTledlTbFuCyE07ojrvaeR70hjWMNK6lWViq8Sz4GeKKTRRmfY0"
        // swiftlint:enable all
        static let schemaURL = "https://"
        static let baseURL = "api.7thbeat.space/backend/"
        static let promoAppsPath = "v1/bpm/appsPartner"
    }
    
    private enum HTTPMethod: String {
        case GET
        case POST
        case PUT
        case DELETE
    }
    
    /// Description of two main errors to be presented for the user appearance.
    enum APIError: String, Error {
        case failFetching = "Something went wrong. Please visit 7thbeat.space for more apps."
        case poorConnection = "Could not reach connection to 7thbeat.space server. Check your network status."
        
        var localizedDescription: String {
            return self.rawValue
        }
    }
    
    /// Method to be used for creation of base authorized request to reach PromoApp objects.
    private func createRequest(
        with path: String,
        method: HTTPMethod,
        completion: @escaping (URLRequest) -> Void
    ) {
        guard let url = URL(string: URLConstants.schemaURL + URLConstants.baseURL + path + "?local=\(local)") else {
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = 15
        request.setValue(
            URLConstants.authToken,
                         forHTTPHeaderField: "X-Auth-Token"
        )
        completion(request)
    }
    
    /// Method responsible for managing of JSON objects, decoding and calling completion with array of promo apps objects or API error.
    private func manageData(_ data: Data, completion: @escaping FetchPromoResult) {
        do {
            let result = try decoder.decode(SBTAppOverviewPromoResponse.self, from: data)
            completion(.success(result.data))
        } catch {
            completion(.failure(APIError.failFetching))
        }
    }
}

extension SBTAppOverviewFetcher {
    
    /// Method can be used to download promo apps objects info in background.
    ///
    /// You are to setup logic of UI updating of your UIViewController in cases of successful data downoading or some API errors.
    func downloadApps(completion: @escaping FetchPromoResult) {
        createRequest(
            with: URLConstants.promoAppsPath,
            method: .GET
        ) { request in
            URLSession.shared.dataTask(with: request) { [weak self] data, _, error  in
                guard let data = data, error == nil else {
                    completion(.failure(APIError.poorConnection))
                    return
                }
                self?.manageData(data, completion: completion)
            }
            .resume()
        }
    }
    
    /// Static method to provide you with downloading image from your API by String of URL link in Global queue.
    ///
    /// In case of success completion will be called in Main queue asynchronously.
    /// - Parameter: The URL for which to download image data.
    /// - Completion: Return downloaded UIImage from network data.
    static func getImage(with urlString: String?, completion: @escaping (UIImage) -> Void) {
        DispatchQueue.global().async {
            if let string = urlString,
               let url = URL(string: string),
               let data = try? Data(contentsOf: url),
               let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    completion(image)
                }
            }
        }
    }
}

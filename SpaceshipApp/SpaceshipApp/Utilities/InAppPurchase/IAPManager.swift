//
//  IAPManager.swift
//  IAPManager
//
//  Created by Кирилл Пигалкин on 09.05.2023.
//

import StoreKit
import UIKit

enum IAPAlertType {
    case disabled
    case restored
    case purchased
    case failed
    
    func message() -> String {
        switch self {
        case .disabled:
            return L10n.Common.Alerts.Purchase.disabled
        case .restored:
            return L10n.Common.Alerts.Purchase.restored
        case .purchased:
            return L10n.Common.Alerts.Purchase.purchased
        case .failed:
            return L10n.Common.Alerts.Purchase.failed
        }
    }
}

protocol IAPManagerDelegate: AnyObject {
    func handlePurchaseStatus(status: IAPAlertType)
}

final class IAPManager: NSObject {
    static let shared = IAPManager()
    weak var purchaseDelegate: IAPManagerDelegate?
        
    private var productsRequest = SKProductsRequest()
    private var IAPProducts = [SKProduct]()
    private var pendingFetchProduct: IAPProduct?
    private var receipt: IAPReceipt?
        
    enum IAPProduct: String, CaseIterable {
        case free
        case monthly = "eu.senla.moscowIntershipApp"
        
        static func productIDs() -> Set<String> {
            var array = [String]()
            Self.allCases.forEach { array.append($0.rawValue) }
            return Set(array)
        }
    }
}

extension IAPManager {
    func purchaseMyProduct(productID: IAPProduct) {
        guard !IAPProducts.isEmpty else {
            pendingFetchProduct = productID
            fetchAvailableProducts()
            return
        }
    
        guard SKPaymentQueue.canMakePayments() else {
            purchaseDelegate?.handlePurchaseStatus(status: .disabled)
            return
        }

        for product in IAPProducts where product.productIdentifier == productID.rawValue {
            let payment = SKPayment(product: product)
            SKPaymentQueue.default().add(payment)
        }
    }
    
    func restorePurchase() {
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
    
    func startObserving() {
        SKPaymentQueue.default().add(self)
        fetchAvailableProducts()
        receiptSSLValidation()
    }
    
    func stopObserving() {
        SKPaymentQueue.default().remove(self)
    }
}

private extension IAPManager {
    func fetchAvailableProducts() {
        productsRequest.cancel()
        productsRequest = SKProductsRequest(productIdentifiers: IAPProduct.productIDs())
        productsRequest.delegate = self
        productsRequest.start()
    }
    
    func processReceipt() -> Bool {
        print("receiptValidationStarted")
        receipt = IAPReceipt()
        guard let receipt,
              receipt.isReachable,
              receipt.load(),
              receipt.validateSigning(),
              receipt.read(),
              receipt.validate()
        else {
            return false
        }
        print("receiptProcessingSuccess")
        return true
    }
    
    func receiptSSLValidation() {
        PreferencesStorage.isSubPurchased = processReceipt() ? true : false
    }
}

extension IAPManager: SKProductsRequestDelegate {
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        guard !response.products.isEmpty else { return }
        IAPProducts = response.products
        
        if let product = pendingFetchProduct {
            purchaseMyProduct(productID: product)
        }
     }
}

extension IAPManager: SKPaymentTransactionObserver {
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        purchaseDelegate?.handlePurchaseStatus(status: .restored)
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
        purchaseDelegate?.handlePurchaseStatus(status: .failed)
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            switch transaction.transactionState {
            case .purchased:
                SKPaymentQueue.default().finishTransaction(transaction)
                purchaseDelegate?.handlePurchaseStatus(status: .purchased)
                receiptSSLValidation()
            case .failed:
                SKPaymentQueue.default().finishTransaction(transaction)
                purchaseDelegate?.handlePurchaseStatus(status: .failed)
            case .restored:
                SKPaymentQueue.default().finishTransaction(transaction)
                receiptSSLValidation()
                purchaseDelegate?.handlePurchaseStatus(status: .restored)
            default:
                break
            }
        }
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, shouldAddStorePayment payment: SKPayment, for product: SKProduct) -> Bool {
        if SKPaymentQueue.canMakePayments() {
            let payment = SKPayment(product: product)
            SKPaymentQueue.default().add(payment)
            return true
        } else {
            return false
        }
    }
}

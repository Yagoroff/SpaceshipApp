//
//  IAPReceiptProductInfo.swift
//  IAPManager
//
//  Created by Кирилл Пигалкин on 09.05.2023.
//

import Foundation

struct IAPReceiptProductInfo {
    var quantity: Int?
    var productIdentifier: String?
    var transactionIdentifer: String?
    var originalTransactionIdentifier: String?
    var purchaseDate: Date?
    var originalPurchaseDate: Date?
    var subscriptionExpirationDate: Date?
    var subscriptionIntroductoryPricePeriod: Int?
    var subscriptionCancellationDate: Date?
    var webOrderLineId: Int?
    
    init?(with pointer: inout UnsafePointer<UInt8>?, payloadLength: Int) {
        guard let unwrappedPointer = pointer else { return }
        let endPointer = unwrappedPointer.advanced(by: payloadLength)
        var type: Int32 = 0
        var xclass: Int32 = 0
        var length = 0
        
        ASN1_get_object(&pointer, &length, &type, &xclass, payloadLength)
        guard type == V_ASN1_SET else { return nil }
        
        while let p = pointer, p < endPointer {
            ASN1_get_object(&pointer, &length, &type, &xclass, unwrappedPointer.distance(to: endPointer))
            guard type == V_ASN1_SEQUENCE else { return nil }
            guard let unwrappedPointer = pointer,
                  let attributeType = IAPOpenSSL.asn1Int(
                    p: &pointer, expectedLength: unwrappedPointer.distance(to: endPointer)
                  )
            else { return nil }
            
            guard let unwrappedPointer = pointer,
                  IAPOpenSSL.asn1Int(
                    p: &pointer, expectedLength: unwrappedPointer.distance(to: endPointer)
                  ) != nil
            else { return nil }
            
            guard let unwrappedPointer = pointer else { return }
            ASN1_get_object(&pointer, &length, &type, &xclass, unwrappedPointer.distance(to: endPointer))
            guard type == V_ASN1_OCTET_STRING else { return nil }

            var p = pointer
            switch IAPReceiptAttributeType(rawValue: attributeType) {
            case .quantity:
                quantity = IAPOpenSSL.asn1Int(p: &p, expectedLength: length)
            case .productIdentifier:
                productIdentifier = IAPOpenSSL.asn1String(p: &p, expectedLength: length)
            case .transactionIdentifer:
                transactionIdentifer = IAPOpenSSL.asn1String(p: &p, expectedLength: length)
            case .originalTransactionIdentifier:
                originalTransactionIdentifier = IAPOpenSSL.asn1String(p: &p, expectedLength: length)
            case .purchaseDate:
                purchaseDate = IAPOpenSSL.asn1Date(p: &p, expectedLength: length)
            case .originalPurchaseDate:
                originalPurchaseDate = IAPOpenSSL.asn1Date(p: &p, expectedLength: length)
            case .subscriptionExpirationDate:
                subscriptionExpirationDate = IAPOpenSSL.asn1Date(p: &p, expectedLength: length)
            case .subscriptionCancellationDate:
                subscriptionCancellationDate = IAPOpenSSL.asn1Date(p: &p, expectedLength: length)
            case .webOrderLineId:
                webOrderLineId = IAPOpenSSL.asn1Int(p: &p, expectedLength: length)
            default:
                break
            }
            guard let unwrappedPointer = pointer else { return }
            pointer = unwrappedPointer.advanced(by: length)
        }
    }
    
    private enum IAPReceiptAttributeType: Int {
        case quantity = 1701
        case productIdentifier = 1702
        case transactionIdentifer = 1703
        case originalTransactionIdentifier = 1705
        case purchaseDate = 1704
        case originalPurchaseDate = 1706
        case subscriptionExpirationDate = 1708
        case subscriptionCancellationDate = 1712
        case webOrderLineId = 1711
    }
}

//
//  IAPOpenSSL.swift
//  IAPManager
//
//  Created by Кирилл Пигалкин on 09.05.2023.
//

import Foundation

enum IAPOpenSSLAttributeType: Int {
    case bundleIdentifier       = 2
    case budleVersion           = 3
    case opaqueValue            = 4
    case computedGuid           = 5
    case receiptCreationDate    = 12
    case IAPReceipt             = 17
    case originalAppVersion     = 19
    case expirationDate         = 21
}

enum IAPOpenSSL {
    static func asn1Int(p: inout UnsafePointer<UInt8>?, expectedLength: Int) -> Int? {
        var tag: Int32          = 0
        var asn1Class: Int32    = 0
        var length: Int         = 0
        var value: Int? 
        
        ASN1_get_object(&p, &length, &tag, &asn1Class, expectedLength)
        guard tag == V_ASN1_INTEGER else { return value }
        guard let intObject = c2i_ASN1_INTEGER(nil, &p, length) else { return value }
        
        value = ASN1_INTEGER_get(intObject)
        ASN1_INTEGER_free(intObject)
        
        return value
    }
    
    static func asn1String(p: inout UnsafePointer<UInt8>?, expectedLength: Int) -> String? {
        var tag: Int32                  = 0
        var asn1Class: Int32            = 0
        var length: Int                 = 0
        var p2s: UnsafePointer<UInt8>?  = p
        
        ASN1_get_object(&p2s, &length, &tag, &asn1Class, expectedLength)
        guard let p2s else { return nil }
        switch tag {
        case V_ASN1_UTF8STRING:
            return String(
                bytesNoCopy: UnsafeMutableRawPointer(mutating: p2s),
                length: length,
                encoding: .utf8,
                freeWhenDone: false
            )
        case V_ASN1_IA5STRING:
            return String(
                bytesNoCopy: UnsafeMutablePointer(mutating: p2s),
                length: length,
                encoding: .ascii,
                freeWhenDone: false
            )
        default:
            return nil
        }
    }

    static func asn1Data(p: UnsafePointer<UInt8>, expectedLength: Int) -> Data {
        Data(bytes: p, count: expectedLength)
    }
    
    static func asn1Date(p: inout UnsafePointer<UInt8>?, expectedLength: Int) -> Date? {
        var tag: Int32                  = 0
        var asn1Class: Int32            = 0
        var length: Int                 = 0
        var p2s: UnsafePointer<UInt8>?  = p

        ASN1_get_object(&p2s, &length, &tag, &asn1Class, expectedLength)
        
        guard tag == V_ASN1_IA5STRING,
              let p2s
        else { return nil }
        let date = String(
            bytesNoCopy: UnsafeMutableRawPointer(mutating: p2s), length: length, encoding: .ascii, freeWhenDone: false
        )
        guard let date else { return nil }

        let rfc3339Formatter = DateFormatter()
        rfc3339Formatter.locale = Locale(identifier: "en_US_POSIX")
        rfc3339Formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
        rfc3339Formatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        return rfc3339Formatter.date(from: date)
    }
}

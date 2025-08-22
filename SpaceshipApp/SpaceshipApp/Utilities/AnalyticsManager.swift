//
//  AnalyticsManager.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 29.04.2023.
//

import Amplitude
import Foundation
import UIKit

final class AnalyticsManager {
    static let shared = AnalyticsManager()
    
    private enum Constants {
        static let isTrackingSessionEvents: Bool = true
        static let apiKey: String = "f33ddbfacfb43c5315ab0e7a7556669d"
    }
    
    func startConfigure() {
        Amplitude.instance().trackingSessionEvents = Constants.isTrackingSessionEvents
        Amplitude.instance().initializeApiKey(Constants.apiKey)
        Amplitude.instance().setUserId(UIDevice.current.identifierForVendor?.uuidString)
    }
    
    func log(_ event: AnalyticsEvent) {
        var parameters: [String: Any] = [:]
        switch event {
        case .levelStarted(let event):
            parameters = ["number_level": event.numberLevel]
        case .levelPassed(let event):
            parameters = [
                "number_level": event.numberLevel,
                "duration": "\(Int(event.duration)) seconds"
            ]
        case .rating(let event):
            parameters = ["count_stars": event.countStars]
        default:
            break
        }
        Amplitude.instance().logEvent(event.eventName, withEventProperties: parameters)
    }
}

enum AnalyticsEvent {
    case firstLaunch, levelStarted(RMLevelStartedEvent), levelPassed(RMLevelPassedEvent),
         onboardingSeen, moreGames, rating(RMRatingEvent), sharing
    
    var eventName: String {
        switch self {
        case .levelStarted:
            return "Level_Started"
        case .levelPassed:
            return "Level_Passed"
        case .rating:
            return "Rating"
        case .firstLaunch:
            return "First_Launch"
        case .onboardingSeen:
            return "Onboarding_Seen"
        case .moreGames:
            return "More_Games"
        case .sharing:
            return "Sharing"
        }
    }
}

struct RMLevelStartedEvent: Codable {
    let numberLevel: Int
}

struct RMLevelPassedEvent: Codable {
    let numberLevel: Int
    let duration: CFTimeInterval
}

struct RMRatingEvent: Codable {
    let countStars: Int
}

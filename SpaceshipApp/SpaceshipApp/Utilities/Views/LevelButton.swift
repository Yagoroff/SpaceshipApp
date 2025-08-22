//
//  LevelButton.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 21.12.2022.
//

import UIKit

enum LevelButtonStatus: String {
    case available
    case inaccessible
    case current
}

final class LevelButton: UIButton {
    
    var status: LevelButtonStatus
    var number: Int
    
    private enum Constants {
        static let height: CGFloat = 60.widthAdapted
        static let width: CGFloat = 60.widthAdapted
        static let heightCurrent: CGFloat = 75.widthAdapted
        static let widthCurrent: CGFloat = 75.widthAdapted
    }
    
    init(number: Int, status: LevelButtonStatus = .inaccessible) {
        self.number = number
        self.status = status
        super.init(frame: .zero)
        setNumber(number: number)
        setState(status: status)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var intrinsicContentSize: CGSize {
        setSize(status: status)
    }
    
    func updateStatus(status: LevelButtonStatus) {
        self.status = status
        setState(status: status)
    }
    
    func updateNumber(number: Int) {
        self.number = number
        setNumber(number: number)
    }
}

private extension LevelButton {
    func setSize(status: LevelButtonStatus) -> CGSize {
        switch status {
        case .available, .inaccessible:
            return CGSize(width: Constants.width, height: Constants.height)
        case .current:
            return CGSize(width: Constants.widthCurrent, height: Constants.heightCurrent)
        }
    }
    
    func setState(status: LevelButtonStatus) {
        switch status {
        case .available, .current:
            isEnabled = true
            titleLabel?.alpha = 1
        case .inaccessible:
            isEnabled = false
            titleLabel?.alpha = 0.3
        }
    }
    
    func setNumber(number: Int) {
        setTitle(String(number), for: .normal)
        titleLabel?.font = .gilroy(weight: .extrabold, size: .medium)
        switch number {
        case 1...10:
            setBackgroundImage(UIImage(named: "\(status)" + "-LevelButtonBackground-purple"), for: .normal)
        case 11...20:
            setBackgroundImage(UIImage(named: "\(status)" + "-LevelButtonBackground-blue"), for: .normal)
        case 21...LevelNumber.numberOfLevels:
            setBackgroundImage(UIImage(named: "\(status)" + "-LevelButtonBackground-green"), for: .normal)
        default:
            break
        }
    }
}

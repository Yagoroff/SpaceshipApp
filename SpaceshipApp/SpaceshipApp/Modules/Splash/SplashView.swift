//
//  SplashView.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 12.12.2022.
//

import UIKit

protocol SplashViewDelegate: AnyObject {
    func splashViewDidFinishAnimation(_ splashView: SplashView)
}

final class SplashView: UIView {
    weak var splashViewDelegate: SplashViewDelegate?
    private var layerAnimator = LayerAnimator()
    private let backgroundImage: UIImageView = {
        let image = UIImage(named: "launchScreenBackground")
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let logoImage: UIImageView = {
        let image = UIImage(named: "Logo")
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let astronautImage: UIImageView = {
        let image = UIImage(named: "launchScreenAstronaut")
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let rocketImage: UIImageView = {
        let image = UIImage(named: "flyingRocket")
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let progressBarLayer = CAShapeLayer()
    private let backgroundBarLayer = CAShapeLayer()
    private let counterPercentage: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .gilroy(weight: .extrabold, size: .large)
        return label
    }()
    private var xPositionProgressBar = CGFloat()
    private var yPositionProgressBar = CGFloat()
    private var xPositionBackgroundBar = CGFloat()
    private var yPositionBackgroundsBar = CGFloat()
    private var fromBezierPath = UIBezierPath()
    private var toBezierPath = UIBezierPath()
    private var fromPoint = CGPoint()
    private var toPoint = CGPoint()
    private let animationStartDate = Date()
    private enum Constants {
        static let divisibleHeight: Double = 3
        static let divisibleWidth: Double = 1.3
        static let indent: CGFloat = -50
        static let padding: CGFloat = -30
        static let widthLogo: CGFloat = 234
        static let heightLogo: CGFloat = 219
        static let widthAstronaut: CGFloat = 292
        static let heightAstronaut: CGFloat = 283
        static let widthProgressBar: CGFloat = 135
        static let minWidthProgressBar: CGFloat = 0
        static let heightProgressBar: CGFloat = 11
        static let widthBackgroundBar: CGFloat = 143
        static let heightBackgroundBar: CGFloat = 17
        static let cornerRadius: CGFloat = 15
        static let startValue: Double = 0
        static let endValue: Double = 100
        static let animationDuration: Double = 3
        static let timerTimeInterval: Double = 0.1
        static let colorProgressBar: Int = 0xAD7AFD
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubviews()
        makeConstraints()
        addLayers()
        layerAnimator.animatorDelegate = self
    }
        
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        fromPoint = CGPoint(x: 2 * Constants.indent, y: UIScreen.main.bounds.height / Constants.divisibleHeight)
        toPoint = CGPoint(x: UIScreen.main.bounds.width / Constants.divisibleWidth, y: 3 * Constants.indent)
        xPositionProgressBar = UIScreen.main.bounds.width / 2 - Constants.widthProgressBar / 2
        yPositionProgressBar = UIScreen.main.bounds.height / 2
        xPositionBackgroundBar = UIScreen.main.bounds.width / 2 - Constants.widthBackgroundBar / 2
        yPositionBackgroundsBar = UIScreen.main.bounds.height / 2 - (
                Constants.heightBackgroundBar - Constants.heightProgressBar
            ) / 2
    }
    
    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)
        progressBarLayer.path = UIBezierPath(
            roundedRect: CGRect(
                x: xPositionProgressBar,
                y: yPositionProgressBar,
                width: Constants.widthProgressBar,
                height: Constants.heightProgressBar
            ),
            cornerRadius: Constants.cornerRadius
        ).cgPath
        progressBarLayer.fillColor = UIColor(hex: Constants.colorProgressBar).cgColor
        backgroundBarLayer.path = UIBezierPath(
            roundedRect: CGRect(
                x: xPositionBackgroundBar,
                y: yPositionBackgroundsBar,
                width: Constants.widthBackgroundBar,
                height: Constants.heightBackgroundBar
            ),
            cornerRadius: Constants.cornerRadius
        ).cgPath
        backgroundBarLayer.fillColor = UIColor.white.cgColor
                
        fromBezierPath = UIBezierPath(
            roundedRect: CGRect(
                x: xPositionProgressBar,
                y: yPositionProgressBar,
                width: Constants.minWidthProgressBar,
                height: Constants.heightProgressBar
            ),
            cornerRadius: Constants.cornerRadius
        )
        toBezierPath = UIBezierPath(
            roundedRect: CGRect(
                x: xPositionProgressBar,
                y: yPositionProgressBar,
                width: Constants.widthProgressBar,
                height: Constants.heightProgressBar
            ),
            cornerRadius: Constants.cornerRadius
        )
    }
    
    func startAnimations() {
        layerAnimator.animate(
            image: rocketImage,
            from: fromPoint,
            to: toPoint,
            with: Constants.animationDuration
        )
        layerAnimator.animate(
            layer: progressBarLayer,
            from: fromBezierPath.cgPath,
            to: toBezierPath.cgPath,
            with: Constants.animationDuration
        )
        let timer = Timer(timeInterval: Constants.timerTimeInterval, repeats: true) { _	 in
            let now = Date()
            let elapsedTime = now.timeIntervalSince(self.animationStartDate)
            
            if elapsedTime > Constants.animationDuration {
                self.counterPercentage.text = "\(Int(Constants.endValue))%"
            } else {
                let percentage = elapsedTime / Constants.animationDuration
                let value = Constants.startValue + percentage * (Constants.endValue - Constants.startValue)
                self.counterPercentage.text = "\(Int(value))%"
            }
        }
        RunLoop.current.add(timer, forMode: .common)
    }
}

private extension SplashView {
    func addSubviews() {
        addSubview(backgroundImage)
        addSubview(logoImage)
        addSubview(astronautImage)
        addSubview(counterPercentage)
        addSubview(rocketImage)
    }
    
    func addLayers() {
        layer.addSublayer(backgroundBarLayer)
        layer.addSublayer(progressBarLayer)
    }
    
    func makeConstraints() {
        backgroundImage.translatesAutoresizingMaskIntoConstraints = false
        logoImage.translatesAutoresizingMaskIntoConstraints = false
        astronautImage.translatesAutoresizingMaskIntoConstraints = false
        counterPercentage.translatesAutoresizingMaskIntoConstraints = false
        rocketImage.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundImage.widthAnchor.constraint(equalTo: widthAnchor),
            backgroundImage.heightAnchor.constraint(equalTo: heightAnchor),
            backgroundImage.centerXAnchor.constraint(equalTo: centerXAnchor),
            backgroundImage.centerYAnchor.constraint(equalTo: centerYAnchor),
            logoImage.widthAnchor.constraint(equalToConstant: Constants.widthLogo),
            logoImage.heightAnchor.constraint(equalToConstant: Constants.heightLogo),
            logoImage.centerYAnchor.constraint(equalTo: centerYAnchor, constant: Constants.indent),
            logoImage.centerXAnchor.constraint(equalTo: centerXAnchor),
            astronautImage.trailingAnchor.constraint(equalTo: backgroundImage.trailingAnchor),
            astronautImage.bottomAnchor.constraint(equalTo: backgroundImage.bottomAnchor),
            astronautImage.widthAnchor.constraint(equalToConstant: Constants.widthAstronaut),
            astronautImage.heightAnchor.constraint(equalToConstant: Constants.heightAstronaut),
            counterPercentage.topAnchor.constraint(equalTo: logoImage.bottomAnchor, constant: Constants.padding),
            counterPercentage.centerXAnchor.constraint(equalTo: centerXAnchor),
            rocketImage.bottomAnchor.constraint(equalTo: topAnchor),
            rocketImage.leadingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
}

extension SplashView: AnimatorDelegate {
    func layerAnimatorDidFinishAnimation(_ layerAnimator: LayerAnimator) {
        splashViewDelegate?.splashViewDidFinishAnimation(self)
    }
}

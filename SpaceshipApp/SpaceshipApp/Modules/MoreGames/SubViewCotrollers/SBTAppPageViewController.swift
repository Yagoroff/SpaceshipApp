//
//  SBTAppPageViewController.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 01.12.2021.
//

import UIKit

final class SBTAppPageViewController: UIViewController {
    
    var submitChoosenApp: ((String, String) -> Void)?
    
    // MARK: - UI Components
    private let holder: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.clipsToBounds = true
        return view
    }()
    private let coverHolder: UIView = {
        let view = UIView()
        view.backgroundColor = #colorLiteral(red: 0.3919818401, green: 0, blue: 0.5789268017, alpha: 1).withAlphaComponent(0.8)
        view.clipsToBounds = true
        return view
    }()
    private let cover: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .darkGray
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let iconHolder: UIView = {
        let view = UIView()
        view.backgroundColor = #colorLiteral(red: 0.3919818401, green: 0, blue: 0.5789268017, alpha: 1)
        view.layer.cornerRadius = 12
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        return view
    }()
    private let icon: ShadowImageView = {
        let imageView = ShadowImageView()
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = false
        return imageView
    }()
    private let appName: UILabel = {
        let label = UILabel()
        label.textColor = .black
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.numberOfLines = 1
        return label
    }()
    private let appDescription: UILabel = {
        let label = UILabel()
        label.textColor = .black
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.numberOfLines = 2
        return label
    }()
    private let appStoreImage: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "SBTAppOverviewAppStoreButton"))
        imageView.contentMode = .scaleToFill
        imageView.layer.cornerRadius = 8
        return imageView
    }()
    
    // MARK: - Data Source
    private var viewModel: SBTAppPageViewModel?
    
    // MARK: - Initialization
    init(with accentColor: UIColor, and viewModel: SBTAppPageViewModel? = nil, _ completion: ((String, String) -> Void)? = nil) {
        self.viewModel = viewModel
        self.submitChoosenApp = completion
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UIViewController lifecycle methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupSubviews()
        addSubviews()
        holder.addGestureRecognizer(UITapGestureRecognizer(
            target: self,
            action: #selector(openAppStore)
        ))
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let holderHeight: CGFloat = min(view.bounds.height, 348) - 8
        holder.frame = CGRect(x: 0, y: 0, width: 300, height: holderHeight)
        holder.center = view.center
        
        cover.frame = CGRect(x: 0, y: 0, width: holder.bounds.width, height: holderHeight - 200)
        let path = UIBezierPath(
            roundedRect: cover.bounds,
            byRoundingCorners: [.bottomRight],
            cornerRadii: CGSize(width: 100, height: 100)
        )
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        cover.layer.mask = mask
        
        coverHolder.frame = cover.frame
        let pathHolder = UIBezierPath(
            roundedRect: coverHolder.bounds,
            byRoundingCorners: [.bottomRight],
            cornerRadii: CGSize(width: 100, height: 100)
        )
        let maskHolder = CAShapeLayer()
        maskHolder.path = pathHolder.cgPath
        coverHolder.layer.mask = maskHolder
        
        icon.frame = CGRect(x: holder.bounds.midX - 40, y: cover.frame.maxY - 40, width: 80, height: 80)
        iconHolder.frame = icon.frame
        
        appName.frame = CGRect(x: 8, y: icon.frame.maxY + 8, width: holder.bounds.width - 16, height: 22)
        
        appDescription.frame = CGRect(
            x: 16,
            y: appName.frame.maxY + 4,
            width: holder.bounds.width - 32,
            height: 44
        )
        appStoreImage.frame = CGRect(
            x: holder.bounds.midX - 90,
            y: appDescription.frame.maxY + 12,
            width: 180,
            height: 52
        )
    }
}

// MARK: - Service Methods
private extension SBTAppPageViewController {
    
    func setupSubviews() {
        appName.text = viewModel?.name
        appDescription.text = viewModel?.description
        SBTAppOverviewFetcher.getImage(with: viewModel?.coverURL) { image in
            self.cover.image = image
            UIView.animate(withDuration: 0.5, delay: 0.0, options: .curveEaseIn) {
                self.coverHolder.layer.opacity = 0.0
            }
        }
        SBTAppOverviewFetcher.getImage(with: viewModel?.iconURL) { image in
            self.icon.image = image
            UIView.animate(withDuration: 0.5, delay: 0.0, options: .curveEaseIn) {
                self.iconHolder.layer.opacity = 0.0
            }
        }
    }
    
    func addSubviews() {
        view.addSubview(holder)
        holder.addSubview(cover)
        holder.addSubview(coverHolder)
        holder.addSubview(icon)
        holder.addSubview(iconHolder)
        holder.addSubview(appName)
        holder.addSubview(appDescription)
        holder.addSubview(appStoreImage)
    }
}

// MARK: - Private Selectors
@objc
private extension SBTAppPageViewController {
    
    func openAppStore() {
        guard let lang = Locale.current.languageCode,
              let market = Locale.current.regionCode?.lowercased(),
              let appId = viewModel?.appStoreId,
              let appName = viewModel?.name,
              let url = URL(string: "https://apps.apple.com/\(market)/app/pro-bpm-drums-tempo-detection/id\(appId)?l=\(lang)"),
              UIApplication.shared.canOpenURL(url) else {
            return
        }
        UIApplication.shared.open(
            url,
            options: [:]
        ) { [weak self] _ in
            self?.submitChoosenApp?(appName, appId)
            self?.dismiss(animated: true, completion: nil)
        }
    }
    
    func buttonDidTouchDown(_ sender: UIButton) {
    }
    
    func buttonDidTouchCancel(_ sender: UIButton) {
    }
}

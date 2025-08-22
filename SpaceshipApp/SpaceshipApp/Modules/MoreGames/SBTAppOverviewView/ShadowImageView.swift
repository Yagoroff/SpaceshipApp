//
//  ShadowImageView.swift
//  BPMApp
//
//  Created by Mikhail Ivanov on 27.12.2021.
//

import UIKit

class ShadowImageView: UIView {

    private var imageView: UIImageView
    
    var image: UIImage? {
        get {
            return imageView.image
        }
        set {
            imageView.image = newValue
        }
    }
    
    init(image: UIImage? = nil) {
        imageView = UIImageView(image: image)
        super.init(frame: .zero)
        
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        
        addSubview(imageView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.frame = bounds
        imageView.layer.cornerRadius = layer.cornerRadius
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

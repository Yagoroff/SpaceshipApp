//
//  LevelMapView.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 23.12.2022.
//

import Foundation
import UIKit

protocol LevelMapViewDelegate: AnyObject {
    func levelMapViewBackToMainMenuButtonDidTap(_ levelMapView: LevelMapView)
    func levelMapViewCellDidTap(button: LevelButton, _ levelMapView: LevelMapView)
    func levelMapViewQuestionMarkButtonDidTap(_ levelMapView: LevelMapView)
}

final class LevelMapView: UIView {
    weak var viewDelegate: LevelMapViewDelegate?
    let collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewLayout())
        collectionView.backgroundColor = .clear
        collectionView.bounces = false
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.register(LevelMapViewCell.self, forCellWithReuseIdentifier: LevelMapViewCell.reuseId)
        collectionView.register(DotCell.self, forCellWithReuseIdentifier: DotCell.reuseId)
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        return collectionView
    }()
    private lazy var backgroundImage: UIImageView = {
        let image = UIImage(named: "levelBackground")
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private lazy var questionMarkButton: UIButton = {
        let button = UIButton()
        let image = UIImage(named: "questionMark")
        button.setImage(image, for: .normal)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.levelMapViewQuestionMarkButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    private lazy var backButton: BackButton = {
        let button = BackButton()
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.levelMapViewBackToMainMenuButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    private lazy var universeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .gilroy(weight: .extrabold, size: .medium)
        label.text = L10n.LevelMapView.Label.universe(1)
        return label
    }()
    private lazy var starImage: UIImageView = {
        let image = UIImage(named: "stars")
        let imageView = UIImageView(image: image)
        return imageView
    }()
    private lazy var counterStars: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .gilroy(weight: .extrabold, size: .small)
        label.text = String(PreferencesStorage.starsCount)
        return label
    }()

    private enum Constants {
        static let indent: CGFloat = 10.widthAdapted
        static let padding: CGFloat = 25.widthAdapted
        static let numberForPlacement: Int = 4
        static let itemSizeWidth: CGFloat = 1 / 3
        static let itemSizeHeight: CGFloat = 1
        static let groupSizeWidth: CGFloat = 1
        static let groupSizeHeight: CGFloat = 1 / 7
        static let numberOfItemsInSection: Int = 3
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCollectionView()
        addSubviews()
        makeConstraints()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension LevelMapView {
    func changeStatesButtons() {
        for i in 0..<Constants.numberOfItemsInSection * LevelNumber.numberOfLevels {
            let cell = collectionView.cellForItem(at: IndexPath(row: i, section: 0)) as? LevelMapViewCell
            let lineNumber = i / 3
            if LevelNumber.numberOfLevels - lineNumber <= PreferencesStorage.completedLevelsCount {
                cell?.changeStatus(status: .available)
            }
        }
    }
}

private extension LevelMapView {
    func addSubviews() {
        addSubview(backgroundImage)
        addSubview(collectionView)
        addSubview(questionMarkButton)
        addSubview(backButton)
        addSubview(universeLabel)
        addSubview(starImage)
        addSubview(counterStars)
    }
    
    func setupCollectionView() {
        collectionView.collectionViewLayout = createLayout()
        collectionView.dataSource = self
    }
    
    func makeConstraints() {
        backgroundImage.translatesAutoresizingMaskIntoConstraints = false
        questionMarkButton.translatesAutoresizingMaskIntoConstraints = false
        starImage.translatesAutoresizingMaskIntoConstraints = false
        counterStars.translatesAutoresizingMaskIntoConstraints = false
        backButton.translatesAutoresizingMaskIntoConstraints = false
        universeLabel.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundImage.widthAnchor.constraint(equalTo: widthAnchor),
            backgroundImage.heightAnchor.constraint(equalTo: heightAnchor),
            backgroundImage.centerXAnchor.constraint(equalTo: centerXAnchor),
            backgroundImage.centerYAnchor.constraint(equalTo: centerYAnchor),
            backButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: Constants.indent),
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.padding),
            universeLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            universeLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            counterStars.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            counterStars.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.padding),
            starImage.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            starImage.trailingAnchor.constraint(equalTo: counterStars.leadingAnchor, constant: -Constants.indent),
            questionMarkButton.bottomAnchor.constraint(
                equalTo: safeAreaLayoutGuide.bottomAnchor,
                constant: -Constants.padding
            ),
            questionMarkButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.padding),
            collectionView.widthAnchor.constraint(equalTo: widthAnchor),
            collectionView.heightAnchor.constraint(equalTo: heightAnchor),
            collectionView.centerXAnchor.constraint(equalTo: centerXAnchor),
            collectionView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    func createLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(Constants.itemSizeWidth),
            heightDimension: .fractionalHeight(Constants.itemSizeHeight)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(Constants.groupSizeWidth),
            heightDimension: .fractionalHeight(Constants.groupSizeHeight)
        )
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: groupSize,
            subitems: [item]
        )

        let section = NSCollectionLayoutSection(group: group)
        let layout = UICollectionViewCompositionalLayout(section: section)
        return layout
    }
    
    func checkForRowNumber(with indexPath: IndexPath, cell: LevelMapViewCell, emptyCell: UICollectionViewCell) -> UICollectionViewCell {
        let dotCell = collectionView.dequeueReusableCell(
            withReuseIdentifier: DotCell.reuseId,
            for: indexPath
        ) as? DotCell
        guard let dotCell = dotCell else { return emptyCell }
        let lineNumber = indexPath.row / 3
        guard lineNumber.isMultiple(of: Constants.numberForPlacement) else {
            if indexPath.row.isMultiple(of: 3) {
                dotCell.configureDotShape(at: .rightTop)
            } else if indexPath.row % 3 == 1 {
                cell.configureCell(number: LevelNumber.numberOfLevels - lineNumber, at: .topLeftToRightBottom)
                return cell
            } else if indexPath.row % 3 == 2 {
                dotCell.configureDotShape(at: .leftBottom)
            } else {
                return emptyCell
            }
            return dotCell
        }
        
        if indexPath.row.isMultiple(of: 3) {
            dotCell.configureDotShape(at: .rightBottom)
        } else if indexPath.row % 3 == 1 {
            cell.configureCell(number: LevelNumber.numberOfLevels - lineNumber, at: .topRightToLeftBottom)
            return cell
        } else if indexPath.row % 3 == 2 {
            dotCell.configureDotShape(at: .leftTop)
        } else {
            return emptyCell
        }
        return dotCell
    }
}

extension LevelMapView: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        Constants.numberOfItemsInSection * LevelNumber.numberOfLevels
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: LevelMapViewCell.reuseId,
            for: indexPath
        ) as? LevelMapViewCell
        let emptyCell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "Cell",
            for: indexPath
        )
        guard let cell = cell else { return emptyCell }
        cell.viewDelegate = self
        let lineNumber = indexPath.row / 3
        switch lineNumber % Constants.numberForPlacement {
        case 0:
            return checkForRowNumber(with: indexPath, cell: cell, emptyCell: emptyCell)
        case 1:
            guard indexPath.row.isMultiple(of: 3) else { return emptyCell }
            cell.configureCell(number: LevelNumber.numberOfLevels - lineNumber, at: .rightSide)
        case 2:
            return checkForRowNumber(with: indexPath, cell: cell, emptyCell: emptyCell)
        case 3:
            guard indexPath.row % 3 == 2 else { return emptyCell }
            cell.configureCell(number: LevelNumber.numberOfLevels - lineNumber, at: .leftSide)
        default:
            break
        }
        return cell
    }
}

extension LevelMapView: LevelMapViewCellDelegate {
    func levelMapViewCellLevelButtonDidTap(button: LevelButton, _ levelMapViewCell: LevelMapViewCell) {
        viewDelegate?.levelMapViewCellDidTap(button: button, self)
    }
}

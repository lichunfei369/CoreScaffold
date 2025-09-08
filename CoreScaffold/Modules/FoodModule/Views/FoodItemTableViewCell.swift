//
//  FoodItemTableViewCell.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/2.
//

import UIKit
import SnapKit
import Kingfisher

/// 食物项目表格单元格
class FoodItemTableViewCell: BaseTableViewCell {
    
    // MARK: - UI Components
    
    /// 食物图片
    private lazy var foodImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = UIColor.systemGray6
        return imageView
    }()
    
    /// 食物名称标签
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.textColor = UIColor.label
        label.numberOfLines = 1
        return label
    }()
    
    /// 食物描述标签
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = UIColor.secondaryLabel
        label.numberOfLines = 2
        return label
    }()
    
    /// 价格标签
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.textColor = UIColor.systemBlue
        label.textAlignment = .right
        return label
    }()
    
    /// 评分标签
    private lazy var ratingLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor.systemOrange
        return label
    }()
    
    /// 产地标签
    private lazy var countryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor.tertiaryLabel
        label.textAlignment = .right
        return label
    }()
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCellUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCellUI()
    }
    
    // MARK: - Setup
    
    private func setupCellUI() {
        selectionStyle = .none
        
        containerView.addSubview(foodImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(descriptionLabel)
        containerView.addSubview(priceLabel)
        containerView.addSubview(ratingLabel)
        containerView.addSubview(countryLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        foodImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(12)
            make.width.height.equalTo(80)
            make.bottom.lessThanOrEqualToSuperview().offset(-12)
        }
        
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(foodImageView.snp.right).offset(12)
            make.top.equalTo(foodImageView.snp.top)
            make.right.equalTo(priceLabel.snp.left).offset(-8)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.left.equalTo(nameLabel.snp.left)
            make.top.equalTo(nameLabel.snp.bottom).offset(4)
            make.right.equalTo(nameLabel.snp.right)
        }
        
        priceLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.top.equalTo(nameLabel.snp.top)
            make.width.greaterThanOrEqualTo(60)
        }
        
        ratingLabel.snp.makeConstraints { make in
            make.left.equalTo(nameLabel.snp.left)
            make.top.equalTo(descriptionLabel.snp.bottom).offset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-12)
        }
        
        countryLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalTo(ratingLabel.snp.centerY)
            make.left.greaterThanOrEqualTo(ratingLabel.snp.right).offset(8)
        }
    }
    
    // MARK: - Configuration
    
    override func configure(with data: Any?) {
        guard let foodItem = data as? FoodItem else { return }
        
        nameLabel.text = foodItem.name
        descriptionLabel.text = foodItem.dsc
        priceLabel.text = String(format: "$%.2f", foodItem.price)
        countryLabel.text = foodItem.country
        
        // 设置评分显示
        let stars = String(repeating: "⭐", count: foodItem.rate)
        ratingLabel.text = "\(stars) (\(foodItem.rate))"
        
        // 加载图片
        if let imageURL = URL(string: foodItem.img) {
            foodImageView.kf.setImage(
                with: imageURL,
                placeholder: UIImage(systemName: "photo"),
                options: [
                    .transition(.fade(0.3)),
                    .cacheOriginalImage
                ]
            )
        }
    }
    
    override class func cellHeight(for data: Any?) -> CGFloat {
        return 104 // 固定高度：12 + 80 + 12
    }
    
    // MARK: - Reuse
    
    override func prepareForReuse() {
        super.prepareForReuse()
        foodImageView.kf.cancelDownloadTask()
        foodImageView.image = nil
        nameLabel.text = nil
        descriptionLabel.text = nil
        priceLabel.text = nil
        ratingLabel.text = nil
        countryLabel.text = nil
    }
}
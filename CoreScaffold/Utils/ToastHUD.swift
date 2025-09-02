//
//  ToastHUD.swift

/*
    使用示例
    ToastHUD.show(message: "Transcript copied", position: .top)
    ToastHUD.show(message: "操作成功完成", position: .bottom)
    ToastHUD.show(message: "中间弹出提示", position: .center)
 */


import UIKit
import SnapKit

enum ToastPosition {
    case top
    case center
    case bottom
}

class ToastHUD: UIView {
    
    // MARK: - 界面元素
    private let containerView = UIView()
    private let iconImageView = UIImageView()
    private let messageLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    
    // MARK: - 属性
    private var position: ToastPosition = .top
    private var dismissTimer: Timer?
    
    // MARK: - 初始化
    init(message: String, position: ToastPosition = .top) {
        super.init(frame: .zero)
        self.position = position
        setupUI()
        setupConstraints()
        setupContent(message: message)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 界面设置
    private func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0.1)
        
        // 容器视图
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 8
        
        // 图标
        iconImageView.image = UIImage(systemName: "checkmark.circle.fill")
        iconImageView.tintColor = .systemGreen
        iconImageView.contentMode = .scaleAspectFit
        
        // 文本标签
        messageLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        messageLabel.textColor = .black
        messageLabel.numberOfLines = 0
        
        // 关闭按钮
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .systemGray
        closeButton.addTarget(self, action: #selector(dismissToast), for: .touchUpInside)
        
        addSubview(containerView)
        containerView.addSubview(iconImageView)
        containerView.addSubview(messageLabel)
        containerView.addSubview(closeButton)
        
        // 添加右滑手势
        setupSwipeGesture()
    }
    
    private func setupConstraints() {
        containerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            if position == .top {
                make.top.equalTo(safeAreaLayoutGuide).offset(16)
            } else if position == .center {
                make.centerY.equalToSuperview()
            } else {
                make.bottom.equalTo(safeAreaLayoutGuide).offset(-16)
            }
            make.height.greaterThanOrEqualTo(60)
        }
        
        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.size.equalTo(24)
        }
        
        messageLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(12)
            make.trailing.equalTo(closeButton.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
        }
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.size.equalTo(24)
        }
    }
    
    private func setupContent(message: String) {
        messageLabel.text = message
    }
    
    // 设置右滑手势
    private func setupSwipeGesture() {
        let swipeGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture))
        swipeGesture.direction = .right
        containerView.addGestureRecognizer(swipeGesture)
    }
    
    // MARK: - 操作方法
    @objc private func dismissToast() {
        dismiss()
    }
    
    @objc private func handleSwipeGesture() {
        dismissWithSwipe()
    }
    
    // MARK: - Animation
    private func show() {
        guard let window = getKeyWindow() else { return }
        
        frame = window.bounds
        window.addSubview(self)
        
        // Initial position
        let initialOffset: CGFloat = position == .top ? -200 : 200
        containerView.transform = CGAffineTransform(translationX: 0, y: initialOffset)
        alpha = 0
        
        // Animate in
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.2, options: .curveEaseOut) {
            self.containerView.transform = .identity
            self.alpha = 1
        }
        
        // Auto dismiss after 3 seconds
        dismissTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            self.dismiss()
        }
    }
    
    // MARK: - Helper
    private func getKeyWindow() -> UIWindow? {
        if #available(iOS 15.0, *) {
            return UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first { $0.isKeyWindow }
        } else {
            return UIApplication.shared.windows.first { $0.isKeyWindow }
        }
    }
    
    private func dismiss() {
        dismissTimer?.invalidate()
        
        let finalOffset: CGFloat
        if position == .top {
            finalOffset = -200
        } else if position == .bottom {
            finalOffset = 200
        } else {
            finalOffset = 0 // center 淡出即可
        }
        
        UIView.animate(withDuration: 0.3, animations: {
            if self.position == .center {
                self.alpha = 0 // center 只淡出，不移动
            } else {
                self.containerView.transform = CGAffineTransform(translationX: 0, y: finalOffset)
                self.alpha = 0
            }
        }) { _ in
            self.removeFromSuperview()
        }
    }
    
    // 右滑移除动画
    private func dismissWithSwipe() {
        dismissTimer?.invalidate()
        
        UIView.animate(withDuration: 0.3, animations: {
            self.containerView.transform = CGAffineTransform(translationX: 300, y: 0)
            self.alpha = 0
        }) { _ in
            self.removeFromSuperview()
        }
    }
    
    // MARK: - Static Methods
    static func show(message: String, position: ToastPosition = .top) {
        DispatchQueue.main.async {
            let toast = ToastHUD(message: message, position: position)
            toast.show()
        }
    }
}

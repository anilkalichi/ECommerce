import UIKit

final class OrderTrackingViewController: UIViewController {
    private let orderID: String
    private let statusLabel = UILabel()
    private let foodImageView = UIImageView()
    private let pulseView = UIView()
    private let viewModel = OrderTrackingViewModel()

    init(orderID: String) {
        self.orderID = orderID
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Order \(orderID)"
        view.backgroundColor = .systemBackground
        setupUI()
        startAnimations()

        Task {
            await viewModel.load(orderID: orderID)
            statusLabel.text = viewModel.statusText
            updateFoodVisual(for: viewModel.statusText)
        }
    }

    private func setupUI() {
        pulseView.translatesAutoresizingMaskIntoConstraints = false
        pulseView.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.2)
        pulseView.layer.cornerRadius = 56

        foodImageView.translatesAutoresizingMaskIntoConstraints = false
        foodImageView.tintColor = .systemOrange
        foodImageView.contentMode = .scaleAspectFit
        foodImageView.image = UIImage(systemName: "takeoutbag.and.cup.and.straw.fill")

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = .systemFont(ofSize: 24, weight: .semibold)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.text = "Loading order status..."

        view.addSubview(pulseView)
        view.addSubview(foodImageView)
        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            pulseView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pulseView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -70),
            pulseView.widthAnchor.constraint(equalToConstant: 112),
            pulseView.heightAnchor.constraint(equalToConstant: 112),

            foodImageView.centerXAnchor.constraint(equalTo: pulseView.centerXAnchor),
            foodImageView.centerYAnchor.constraint(equalTo: pulseView.centerYAnchor),
            foodImageView.widthAnchor.constraint(equalToConstant: 58),
            foodImageView.heightAnchor.constraint(equalToConstant: 58),

            statusLabel.topAnchor.constraint(equalTo: pulseView.bottomAnchor, constant: 28),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    private func startAnimations() {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.fromValue = 1.0
        pulse.toValue = 1.08
        pulse.duration = 0.9
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulseView.layer.add(pulse, forKey: "pulse")

        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .curveEaseInOut]) {
            self.foodImageView.transform = CGAffineTransform(translationX: 0, y: -6)
        }
    }

    private func updateFoodVisual(for status: String) {
        let lower = status.lowercased()
        if lower.contains("preparing") {
            foodImageView.image = UIImage(systemName: "flame.fill")
        } else if lower.contains("shipped") || lower.contains("delivery") {
            foodImageView.image = UIImage(systemName: "scooter")
        } else if lower.contains("delivered") {
            foodImageView.image = UIImage(systemName: "checkmark.seal.fill")
        } else {
            foodImageView.image = UIImage(systemName: "takeoutbag.and.cup.and.straw.fill")
        }
    }
}

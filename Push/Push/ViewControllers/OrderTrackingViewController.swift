import UIKit

final class OrderTrackingViewController: UIViewController {
    private let orderID: String
    private let statusLabel = UILabel()
    private let hotelNameLabel = UILabel()
    private let foodImageView = UIImageView()
    private let pulseView = UIView()
    private let viewModel = OrderTrackingViewModel()
    private let phonePeButton = UIButton(type: .system)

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
            // If your view model exposes a name (e.g., restaurant/hotel), set it here. Placeholder remains otherwise.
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

        hotelNameLabel.translatesAutoresizingMaskIntoConstraints = false
        hotelNameLabel.font = .systemFont(ofSize: 18, weight: .regular)
        hotelNameLabel.textAlignment = .center
        hotelNameLabel.numberOfLines = 0
        // Default to a random hotel name placeholder until actual data is available
        hotelNameLabel.text = [
            "Sunset Inn",
            "Blue Orchid Hotel",
            "Maple Leaf Residency",
            "Grand Vista",
            "Coral Cove Suites",
            "Silverline Stay"
        ].randomElement()

        phonePeButton.translatesAutoresizingMaskIntoConstraints = false
        phonePeButton.setTitle("Pay with PhonePe", for: .normal)
        phonePeButton.setTitleColor(.label, for: .normal)
        phonePeButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        phonePeButton.backgroundColor = UIColor.secondarySystemBackground
        phonePeButton.layer.cornerRadius = 12
        phonePeButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        // Replace "PhonePeLogo" with the exact name of your asset if different
        let phonePeImage = UIImage(named: "PhonePeLogo")?.withRenderingMode(.alwaysOriginal)
        phonePeButton.setImage(phonePeImage, for: .normal)
        phonePeButton.imageView?.contentMode = .scaleAspectFit
        phonePeButton.tintColor = nil
        // Space between image and title
        phonePeButton.semanticContentAttribute = .forceLeftToRight
        phonePeButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -4, bottom: 0, right: 8)
        phonePeButton.addTarget(self, action: #selector(didTapPhonePe), for: .touchUpInside)

        view.addSubview(pulseView)
        view.addSubview(foodImageView)
        view.addSubview(statusLabel)
        view.addSubview(hotelNameLabel)
        view.addSubview(phonePeButton)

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
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            hotelNameLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8),
            hotelNameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            hotelNameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            phonePeButton.topAnchor.constraint(equalTo: hotelNameLabel.bottomAnchor, constant: 24),
            phonePeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            phonePeButton.heightAnchor.constraint(equalToConstant: 48),
            phonePeButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 220)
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

    @objc private func didTapPhonePe() {
        // TODO: Integrate with your payment gateway flow here
        // For now, just provide a simple feedback
        let alert = UIAlertController(title: "PhonePe", message: "Proceeding to PhonePe payment for order #\(orderID)", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}


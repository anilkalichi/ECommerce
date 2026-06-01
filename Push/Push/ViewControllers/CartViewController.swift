import UIKit

final class CartViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let gatewayStackView = UIStackView()
    private let gatewayTitleLabel = UILabel()
    private let placeOrderButton = UIButton(type: .system)
    private let totalLabel = UILabel()
    private let viewModel = CartViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Cart"
        view.backgroundColor = .systemBackground
        setupUI()
        configureGatewaysUI()
        reloadView()
    }

    private func setupUI() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self

        gatewayTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        gatewayTitleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        gatewayTitleLabel.text = "Choose UPI App"

        gatewayStackView.translatesAutoresizingMaskIntoConstraints = false
        gatewayStackView.axis = .horizontal
        gatewayStackView.spacing = 8
        gatewayStackView.distribution = .fillEqually

        totalLabel.translatesAutoresizingMaskIntoConstraints = false
        totalLabel.font = .boldSystemFont(ofSize: 18)

        placeOrderButton.translatesAutoresizingMaskIntoConstraints = false
        placeOrderButton.setTitle("Pay (Open UPI App)", for: .normal)
        placeOrderButton.addTarget(self, action: #selector(placeOrderTapped), for: .touchUpInside)

        view.addSubview(tableView)
        view.addSubview(gatewayTitleLabel)
        view.addSubview(gatewayStackView)
        view.addSubview(totalLabel)
        view.addSubview(placeOrderButton)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: gatewayTitleLabel.topAnchor, constant: -12),

            gatewayTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            gatewayTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            gatewayTitleLabel.bottomAnchor.constraint(equalTo: gatewayStackView.topAnchor, constant: -8),

            gatewayStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            gatewayStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            gatewayStackView.heightAnchor.constraint(equalToConstant: 64),
            gatewayStackView.bottomAnchor.constraint(equalTo: totalLabel.topAnchor, constant: -12),

            totalLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            totalLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            totalLabel.bottomAnchor.constraint(equalTo: placeOrderButton.topAnchor, constant: -12),

            placeOrderButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            placeOrderButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            placeOrderButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            placeOrderButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func configureGatewaysUI() {
        gatewayStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for (index, gateway) in viewModel.gateways.enumerated() {
            var config = UIButton.Configuration.filled()
            config.title = gateway.rawValue
            config.image = UIImage(systemName: gateway.symbolName)
            config.imagePlacement = .top
            config.imagePadding = 4
            config.cornerStyle = .medium

            let button = UIButton(configuration: config)
            button.tag = index
            button.addTarget(self, action: #selector(gatewayTapped(_:)), for: .touchUpInside)
            gatewayStackView.addArrangedSubview(button)
        }

        selectGateway(at: 0)
    }

    private func selectGateway(at index: Int) {
        guard index >= 0, index < viewModel.gateways.count else { return }
        viewModel.selectedGateway = viewModel.gateways[index]

        for (idx, view) in gatewayStackView.arrangedSubviews.enumerated() {
            guard let button = view as? UIButton else { continue }
            button.alpha = (idx == index) ? 1.0 : 0.55
        }
    }

    private func reloadView() {
        totalLabel.text = "Total: \(viewModel.totalText)"
        tableView.reloadData()
    }

    @objc private func gatewayTapped(_ sender: UIButton) {
        selectGateway(at: sender.tag)
    }

    @objc private func placeOrderTapped() {
        guard let url = viewModel.upiPaymentURL() else {
            presentErrorAlert(message: "Cart is empty or payment URL could not be created.")
            return
        }

        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            presentErrorAlert(message: "Selected UPI app is not installed on this phone.")
        }
    }

    private func presentErrorAlert(message: String) {
        let alert = UIAlertController(title: "Payment", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension CartViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.cartItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let cartItem = viewModel.cartItems[indexPath.row]
        cell.textLabel?.text = cartItem.item.name
        cell.detailTextLabel?.text = "Qty: \(cartItem.quantity) • $\(String(format: "%.2f", cartItem.item.price))"
        return cell
    }
}

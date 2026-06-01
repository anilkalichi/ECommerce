import UIKit

final class MenuViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let viewModel: MenuViewModel

    init(restaurant: Restaurant) {
        self.viewModel = MenuViewModel(restaurant: restaurant)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel.title
        view.backgroundColor = .systemBackground
        setupNavigationItems()
        setupTableView()

        Task {
            await viewModel.loadMenu()
            tableView.reloadData()
        }
    }

    private func setupNavigationItems() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Cart",
            style: .plain,
            target: self,
            action: #selector(openCart)
        )
    }

    @objc private func openCart() {
        let vc = CartViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 96
        tableView.separatorStyle = .none
        tableView.register(FoodItemCell.self, forCellReuseIdentifier: FoodItemCell.reuseID)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

extension MenuViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.menu.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: FoodItemCell.reuseID, for: indexPath) as? FoodItemCell else {
            return UITableViewCell()
        }
        let item = viewModel.menu[indexPath.row]
        cell.configure(with: item)
        return cell
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.alpha = 0
        cell.transform = CGAffineTransform(translationX: 0, y: 14)
        UIView.animate(withDuration: 0.35, delay: Double(indexPath.row) * 0.03, options: [.curveEaseOut]) {
            cell.alpha = 1
            cell.transform = .identity
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.addToCart(item: viewModel.menu[indexPath.row])

        if let cell = tableView.cellForRow(at: indexPath) {
            UIView.animate(withDuration: 0.12, animations: {
                cell.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
            }) { _ in
                UIView.animate(withDuration: 0.12) {
                    cell.transform = .identity
                }
            }
        }

        let alert = UIAlertController(title: "Added to Cart", message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

private final class FoodItemCell: UITableViewCell {
    static let reuseID = "FoodItemCell"

    private let cardView = UIView()
    private let foodImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with item: FoodItem) {
        titleLabel.text = item.name
        subtitleLabel.text = "\(item.description) • $\(String(format: "%.2f", item.price))"
        foodImageView.image = UIImage(systemName: symbol(for: item.name))
    }

    private func setupUI() {
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .secondarySystemBackground
        cardView.layer.cornerRadius = 14

        foodImageView.translatesAutoresizingMaskIntoConstraints = false
        foodImageView.tintColor = .systemOrange
        foodImageView.contentMode = .scaleAspectFit

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = .systemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2

        contentView.addSubview(cardView)
        cardView.addSubview(foodImageView)
        cardView.addSubview(titleLabel)
        cardView.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            foodImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            foodImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            foodImageView.widthAnchor.constraint(equalToConstant: 46),
            foodImageView.heightAnchor.constraint(equalToConstant: 46),

            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: foodImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -10)
        ])
    }

    private func symbol(for foodName: String) -> String {
        let key = foodName.lowercased()
        if key.contains("pizza") { return "fork.knife.circle.fill" }
        if key.contains("biryani") || key.contains("rice") { return "takeoutbag.and.cup.and.straw.fill" }
        if key.contains("dosa") { return "birthday.cake.fill" }
        if key.contains("burger") { return "takeoutbag.and.cup.and.straw" }
        if key.contains("sushi") { return "fish.fill" }
        return "fork.knife"
    }
}

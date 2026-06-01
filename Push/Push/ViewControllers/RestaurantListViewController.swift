import UIKit

final class RestaurantListViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let viewModel = RestaurantListViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Foodie Express"
        view.backgroundColor = .systemBackground
        setupTableView()
        observeDeepLinks()

        Task {
            await viewModel.loadRestaurants()
            tableView.reloadData()
        }
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func observeDeepLinks() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleOrderDeepLink(_:)),
            name: .didReceiveOrderDeepLink,
            object: nil
        )
    }

    @objc private func handleOrderDeepLink(_ notification: Notification) {
        guard let orderID = notification.userInfo?["orderID"] as? String else { return }
        let trackingVC = OrderTrackingViewController(orderID: orderID)
        navigationController?.pushViewController(trackingVC, animated: true)
    }
}

extension RestaurantListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.restaurants.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let restaurant = viewModel.restaurants[indexPath.row]
        cell.textLabel?.text = restaurant.name
        cell.detailTextLabel?.text = "\(restaurant.cuisine) • ⭐️ \(restaurant.rating)"
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let restaurant = viewModel.restaurants[indexPath.row]
        let vc = MenuViewController(restaurant: restaurant)
        navigationController?.pushViewController(vc, animated: true)
    }
}

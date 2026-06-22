//
//  CartViewController.swift
//  pearlbaku
//
//  Created by salchug on 17.01.26.
//

import UIKit

class CartViewController: UIViewController {

    // MARK: - UI: Navigation Bar Area

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "My Order"
        l.font = UIFont.boldSystemFont(ofSize: 20)
        l.textColor = UIColor(hex: "#1E1E1E")
        l.textAlignment = .center
        return l
    }()

    private let backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        btn.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        btn.tintColor = UIColor(hex: "#1E1E1E")
        btn.backgroundColor = UIColor(hex: "#F5F5F5")
        btn.layer.cornerRadius = 18
        return btn
    }()

    // MARK: - UI: Empty State

    private let emptyStateView = UIView()

    private let emptyChefImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "cart_empty_chef")
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        return iv
    }()

    private let emptyTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Your cart feels empty. Add\nsomething delicious!"
        l.font = UIFont.boldSystemFont(ofSize: 18)
        l.textColor = UIColor(hex: "#1E1E1E")
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()

    private let backToMenuButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Back to Menu", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        btn.backgroundColor = UIColor(hex: "#F4A933")
        btn.layer.cornerRadius = 14
        return btn
    }()

    // MARK: - UI: Filled State

    private let filledStateView = UIView()

    private let tableView: UITableView = {
        let tv = UITableView()
        tv.separatorStyle = .none
        tv.backgroundColor = UIColor(hex: "#F5F5F5")
        tv.showsVerticalScrollIndicator = false
        tv.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 20, right: 0)
        return tv
    }()

    private let summaryCardView: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 20
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.08
        v.layer.shadowOffset = CGSize(width: 0, height: -2)
        v.layer.shadowRadius = 10
        return v
    }()

    private let totalLabel: UILabel = {
        let l = UILabel()
        l.text = "Total"
        l.font = UIFont.systemFont(ofSize: 15)
        l.textColor = UIColor(hex: "#AAAAAA")
        return l
    }()

    private let totalPriceLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.boldSystemFont(ofSize: 20)
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }()

    private let checkoutButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Checkout", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        btn.backgroundColor = UIColor(hex: "#F4A933")
        btn.layer.cornerRadius = 14
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "#F5F5F5")
        navigationController?.setNavigationBarHidden(true, animated: false)

        setupLayout()
        setupConstraints()

        tableView.dataSource = self
        tableView.delegate   = self
        tableView.register(CartItemCell.self, forCellReuseIdentifier: "CartItemCell")

        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        backToMenuButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        checkoutButton.addTarget(self, action: #selector(checkoutTapped), for: .touchUpInside)

        NotificationCenter.default.addObserver(self, selector: #selector(cartChanged), name: .cartDidChange, object: nil)
        updateCartState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
        updateCartState()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - State

    @objc private func cartChanged() {
        tableView.reloadData()
        updateCartState()
    }

    private func updateCartState() {
        let empty = CartManager.shared.isEmpty
        emptyStateView.isHidden  = !empty
        filledStateView.isHidden = empty
        totalPriceLabel.text = String(format: "%.2f ₼", CartManager.shared.totalPrice())
    }

    // MARK: - Actions

    @objc private func backTapped() {
        tabBarController?.selectedIndex = 0
    }

    @objc private func checkoutTapped() {
        // TODO: Navigate to checkout/payment screen
        let alert = UIAlertController(title: "Checkout", message: "Payment coming soon!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Layout

    private func setupLayout() {
        [backButton, titleLabel, emptyStateView, filledStateView].forEach { view.addSubview($0) }

        // Empty state
        [emptyChefImageView, emptyTitleLabel, backToMenuButton].forEach { emptyStateView.addSubview($0) }

        // Filled state
        [tableView, summaryCardView].forEach { filledStateView.addSubview($0) }
        [totalLabel, totalPriceLabel, checkoutButton].forEach { summaryCardView.addSubview($0) }
    }

    private func setupConstraints() {
        ([backButton, titleLabel, emptyStateView, filledStateView,
          emptyChefImageView, emptyTitleLabel, backToMenuButton,
          tableView, summaryCardView, totalLabel, totalPriceLabel, checkoutButton
         ] as [UIView]).forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        let safeTop = view.safeAreaLayoutGuide.topAnchor

        NSLayoutConstraint.activate([

            // Nav
            backButton.topAnchor.constraint(equalTo: safeTop, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 36),
            backButton.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            // Empty state — full remaining space
            emptyStateView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 0),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            // Chef image — centered, large
            emptyChefImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyChefImageView.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor, constant: -60),
            emptyChefImageView.widthAnchor.constraint(equalToConstant: 220),
            emptyChefImageView.heightAnchor.constraint(equalToConstant: 220),

            emptyTitleLabel.topAnchor.constraint(equalTo: emptyChefImageView.bottomAnchor, constant: 20),
            emptyTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor, constant: 40),
            emptyTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor, constant: -40),

            backToMenuButton.topAnchor.constraint(equalTo: emptyTitleLabel.bottomAnchor, constant: 28),
            backToMenuButton.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor, constant: 24),
            backToMenuButton.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor, constant: -24),
            backToMenuButton.heightAnchor.constraint(equalToConstant: 52),

            // Filled state — full remaining space
            filledStateView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 8),
            filledStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filledStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            filledStateView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            // Summary card pinned to bottom
            summaryCardView.leadingAnchor.constraint(equalTo: filledStateView.leadingAnchor),
            summaryCardView.trailingAnchor.constraint(equalTo: filledStateView.trailingAnchor),
            summaryCardView.bottomAnchor.constraint(equalTo: filledStateView.bottomAnchor),
            summaryCardView.heightAnchor.constraint(equalToConstant: 110),

            totalLabel.topAnchor.constraint(equalTo: summaryCardView.topAnchor, constant: 18),
            totalLabel.leadingAnchor.constraint(equalTo: summaryCardView.leadingAnchor, constant: 24),

            totalPriceLabel.topAnchor.constraint(equalTo: totalLabel.bottomAnchor, constant: 2),
            totalPriceLabel.leadingAnchor.constraint(equalTo: summaryCardView.leadingAnchor, constant: 24),

            checkoutButton.centerYAnchor.constraint(equalTo: summaryCardView.centerYAnchor),
            checkoutButton.trailingAnchor.constraint(equalTo: summaryCardView.trailingAnchor, constant: -24),
            checkoutButton.widthAnchor.constraint(equalToConstant: 130),
            checkoutButton.heightAnchor.constraint(equalToConstant: 48),

            // Table fills space above summary card
            tableView.topAnchor.constraint(equalTo: filledStateView.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: filledStateView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: filledStateView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: summaryCardView.topAnchor)
        ])
    }
}

// MARK: - UITableView

extension CartViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        CartManager.shared.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CartItemCell", for: indexPath) as! CartItemCell
        let cartItem = CartManager.shared.items[indexPath.row]
        cell.configure(with: cartItem)

        cell.onRemoveTapped = { [weak self] in
            guard let self = self else { return }
            CartManager.shared.remove(cartItem.food)
            tableView.reloadData()
            self.updateCartState()
        }

        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 110
    }
}

// MARK: - CartItemCell

class CartItemCell: UITableViewCell {

    var onRemoveTapped: (() -> Void)?

    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 16
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.05
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 6
        return v
    }()

    private let foodImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.backgroundColor = UIColor(hex: "#F0F0F0")
        return iv
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.boldSystemFont(ofSize: 15)
        l.textColor = UIColor(hex: "#1E1E1E")
        l.numberOfLines = 2
        return l
    }()

    private let priceLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.boldSystemFont(ofSize: 15)
        l.textColor = UIColor(hex: "#F4A933")
        return l
    }()

    private let quantityLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 13)
        l.textColor = UIColor(hex: "#AAAAAA")
        return l
    }()

    private let removeButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .medium)
        btn.setImage(UIImage(systemName: "xmark", withConfiguration: config), for: .normal)
        btn.tintColor = UIColor(hex: "#AAAAAA")
        return btn
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        setupCell()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupCell() {
        contentView.addSubview(cardView)
        [foodImageView, nameLabel, priceLabel, quantityLabel, removeButton].forEach {
            cardView.addSubview($0)
        }
        [cardView, foodImageView, nameLabel, priceLabel, quantityLabel, removeButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            foodImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 10),
            foodImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            foodImageView.widthAnchor.constraint(equalToConstant: 72),
            foodImageView.heightAnchor.constraint(equalToConstant: 72),

            removeButton.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 10),
            removeButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            removeButton.widthAnchor.constraint(equalToConstant: 24),
            removeButton.heightAnchor.constraint(equalToConstant: 24),

            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: foodImageView.trailingAnchor, constant: 14),
            nameLabel.trailingAnchor.constraint(equalTo: removeButton.leadingAnchor, constant: -8),

            priceLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -14),
            priceLabel.leadingAnchor.constraint(equalTo: foodImageView.trailingAnchor, constant: 14),

            quantityLabel.centerYAnchor.constraint(equalTo: priceLabel.centerYAnchor),
            quantityLabel.leadingAnchor.constraint(equalTo: priceLabel.trailingAnchor, constant: 8)
        ])

        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)
    }

    @objc private func removeTapped() { onRemoveTapped?() }

    func configure(with cartItem: CartItem) {
        nameLabel.text  = cartItem.food.name
        priceLabel.text = String(format: "%.2f ₼", cartItem.food.price * Double(cartItem.quantity))
        quantityLabel.text = "×\(cartItem.quantity)"
        foodImageView.image = UIImage(named: cartItem.food.imageName) ?? UIImage(named: "food_placeholder")
    }
}

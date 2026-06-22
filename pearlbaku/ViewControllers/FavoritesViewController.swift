//
//  FavoritesViewController.swift
//  pearlbaku
//
//  Created by salchug on 17.01.26.
//

import UIKit

class FavoritesViewController: UIViewController {

    // MARK: - UI

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Favorite"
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

    private let tableView: UITableView = {
        let tv = UITableView()
        tv.separatorStyle = .none
        tv.backgroundColor = UIColor(hex: "#F5F5F5")
        tv.showsVerticalScrollIndicator = false
        tv.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 20, right: 0)
        return tv
    }()

    // Empty state for when favorites list is empty
    private let emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "No favorites yet.\nTap ♡ on any dish to save it here."
        l.font = UIFont.systemFont(ofSize: 15)
        l.textColor = UIColor(hex: "#AAAAAA")
        l.textAlignment = .center
        l.numberOfLines = 2
        l.isHidden = true
        return l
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
        tableView.register(FavoriteItemCell.self, forCellReuseIdentifier: "FavoriteItemCell")

        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        NotificationCenter.default.addObserver(self, selector: #selector(favoritesChanged), name: .favoritesDidChange, object: nil)
        updateEmptyState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
        updateEmptyState()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Actions

    @objc private func backTapped() {
        // Go back to Home tab
        tabBarController?.selectedIndex = 0
    }

    @objc private func favoritesChanged() {
        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = FavoritesManager.shared.items.isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.isHidden  = isEmpty
    }

    // MARK: - Layout

    private func setupLayout() {
        [backButton, titleLabel, tableView, emptyLabel].forEach { view.addSubview($0) }
    }

    private func setupConstraints() {
        [backButton, titleLabel, tableView, emptyLabel].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 36),
            backButton.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            tableView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
}

// MARK: - UITableViewDataSource & Delegate

extension FavoritesViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        FavoritesManager.shared.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FavoriteItemCell", for: indexPath) as! FavoriteItemCell
        let item = FavoritesManager.shared.items[indexPath.row]
        cell.configure(with: item)

        // Remove (X) button
        cell.onRemoveTapped = { [weak self] in
            guard let self = self else { return }
            FavoritesManager.shared.remove(item)
            tableView.reloadData()
            self.updateEmptyState()
        }

        // Add to cart (bag icon)
        cell.onAddToCartTapped = { [weak self] in
            CartManager.shared.add(item)
            self?.showAddedToCartFeedback()
        }

        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }

    // MARK: - Feedback

    private func showAddedToCartFeedback() {
        let banner = UIView()
        banner.backgroundColor = UIColor(hex: "#F4A933")
        banner.layer.cornerRadius = 12
        banner.alpha = 0

        let label = UILabel()
        label.text = "Added to cart ✓"
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false

        banner.addSubview(label)
        view.addSubview(banner)
        banner.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            banner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -80),
            banner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            banner.heightAnchor.constraint(equalToConstant: 44),
            label.centerXAnchor.constraint(equalTo: banner.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: banner.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: banner.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: banner.trailingAnchor, constant: -20)
        ])

        UIView.animate(withDuration: 0.3, animations: { banner.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, animations: { banner.alpha = 0 }) { _ in
                banner.removeFromSuperview()
            }
        }
    }
}

// MARK: - FavoriteItemCell

class FavoriteItemCell: UITableViewCell {

    var onRemoveTapped:    (() -> Void)?
    var onAddToCartTapped: (() -> Void)?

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
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }()

    private let removeButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .medium)
        btn.setImage(UIImage(systemName: "xmark", withConfiguration: config), for: .normal)
        btn.tintColor = UIColor(hex: "#AAAAAA")
        return btn
    }()

    private let addToCartButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .regular)
        btn.setImage(UIImage(systemName: "handbag", withConfiguration: config), for: .normal)
        btn.tintColor = UIColor(hex: "#555555")
        btn.backgroundColor = UIColor(hex: "#F5F5F5")
        btn.layer.cornerRadius = 18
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
        [foodImageView, nameLabel, priceLabel, removeButton, addToCartButton].forEach {
            cardView.addSubview($0)
        }

        [cardView, foodImageView, nameLabel, priceLabel, removeButton, addToCartButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            // Food image — left side, square
            foodImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 10),
            foodImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            foodImageView.widthAnchor.constraint(equalToConstant: 80),
            foodImageView.heightAnchor.constraint(equalToConstant: 80),

            // X button — top right
            removeButton.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 10),
            removeButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            removeButton.widthAnchor.constraint(equalToConstant: 24),
            removeButton.heightAnchor.constraint(equalToConstant: 24),

            // Name — next to image
            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 18),
            nameLabel.leadingAnchor.constraint(equalTo: foodImageView.trailingAnchor, constant: 14),
            nameLabel.trailingAnchor.constraint(equalTo: removeButton.leadingAnchor, constant: -8),

            // Price — below name
            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            priceLabel.leadingAnchor.constraint(equalTo: foodImageView.trailingAnchor, constant: 14),

            // Cart button — bottom right
            addToCartButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
            addToCartButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            addToCartButton.widthAnchor.constraint(equalToConstant: 36),
            addToCartButton.heightAnchor.constraint(equalToConstant: 36)
        ])

        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)
        addToCartButton.addTarget(self, action: #selector(cartTapped), for: .touchUpInside)
    }

    @objc private func removeTapped() { onRemoveTapped?() }
    @objc private func cartTapped()   { onAddToCartTapped?() }

    func configure(with item: FoodItem) {
        nameLabel.text  = item.name
        priceLabel.text = String(format: "%.2f ₼", item.price)
        foodImageView.image = UIImage(named: item.imageName) ?? UIImage(named: "food_placeholder")
    }
}

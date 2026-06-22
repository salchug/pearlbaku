//
//  HomeViewController.swift
//  pearlbaku
//
//  Created by salchug on 02.01.26.
//

import UIKit
import FirebaseAuth

// MARK: - Category model (keep as-is)

struct Category {
    let name: String
    let imageName: String
}

// MARK: - HomeViewController

class HomeViewController: UIViewController {

    var userName: String  = UserSession.shared.userName
    var userEmail: String = UserSession.shared.userEmail

    // MARK: - Master data (all food items)
    private let allFoodItems: [FoodItem] = [
        FoodItem(id: "1", name: "Beef Steak",      subtitle: "Classic", price: 12.50, rating: 4.5, imageName: "food_beefsteak"),
        FoodItem(id: "2", name: "Caesar Salad",    subtitle: "Fresh",   price: 8.00,  rating: 4.3, imageName: "food_beefsteak"),
        FoodItem(id: "3", name: "Grilled Chicken", subtitle: "Spicy",   price: 10.00, rating: 4.7, imageName: "food_beefsteak"),
        FoodItem(id: "4", name: "Pancakes",        subtitle: "Sweet",   price: 7.50,  rating: 4.6, imageName: "food_beefsteakata")
    ]

    // Displayed (filtered) lists
    private var filteredFavorites:  [FoodItem] = []
    private var filteredMostOrdered: [FoodItem] = []

    // Raw (unfiltered) source lists
    private var favoritesSource:   [FoodItem] = []
    private var mostOrderedSource: [FoodItem] = []

    private var isSearching: Bool = false

    // MARK: - Categories
    private let categories: [Category] = [
        Category(name: "Fast Food",  imageName: "cat_fastfood"),
        Category(name: "Beverages",  imageName: "cat_beverages"),
        Category(name: "Salads",     imageName: "cat_salads"),
        Category(name: "Desserts",   imageName: "cat_desserts"),
        Category(name: "Cakes",      imageName: "cat_cakes")
    ]

    // MARK: - UI: Scroll + Content
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = false
        sv.backgroundColor = UIColor(hex: "#F5F5F5")
        return sv
    }()

    private let contentView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(hex: "#F5F5F5")
        return v
    }()

    // MARK: - UI: Header
    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "person.circle.fill")
        iv.tintColor = UIColor(hex: "#F4A933")
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 24
        return iv
    }()

    private let welcomeLabel: UILabel = {
        let l = UILabel()
        l.text = "Welcome!"
        l.font = UIFont.boldSystemFont(ofSize: 18)
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 14)
        l.textColor = UIColor(hex: "#555555")
        return l
    }()

    private let locationButton: UIButton = {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "chevron.down")?.withConfiguration(
            UIImage.SymbolConfiguration(pointSize: 10, weight: .medium)
        )
        config.imagePlacement = .trailing
        config.imagePadding = 6
        btn.configuration = config
        btn.tintColor = UIColor(hex: "#1E1E1E")
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        return btn
    }()

    // MARK: - UI: Search
    private let searchContainerView: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 16
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.06
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 8
        return v
    }()

    private let searchIconView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "magnifyingglass")
        iv.tintColor = UIColor(hex: "#AAAAAA")
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let searchTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Search here..."
        tf.font = UIFont.systemFont(ofSize: 14)
        tf.textColor = UIColor(hex: "#3D3D3D")
        tf.borderStyle = .none
        tf.backgroundColor = .clear
        tf.returnKeyType = .search
        tf.clearButtonMode = .whileEditing
        return tf
    }()

    private let filterButton: UIButton = {
        let btn = UIButton()
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        btn.setImage(UIImage(systemName: "slider.horizontal.3", withConfiguration: config), for: .normal)
        btn.tintColor = .white
        btn.backgroundColor = UIColor(hex: "#F4A933")
        btn.layer.cornerRadius = 14
        return btn
    }()

    // MARK: - UI: No Results Empty State
    private let emptyStateView: UIView = {
        let v = UIView()
        v.isHidden = true
        return v
    }()

    private let emptyStateImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "no_results_illustration")
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let emptyStateTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "No Results Found"
        l.font = UIFont.boldSystemFont(ofSize: 20)
        l.textColor = UIColor(hex: "#1E1E1E")
        l.textAlignment = .center
        return l
    }()

    private let emptyStateSubtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Check your spelling and search again."
        l.font = UIFont.systemFont(ofSize: 14)
        l.textColor = UIColor(hex: "#AAAAAA")
        l.textAlignment = .center
        return l
    }()

    // MARK: - UI: Categories
    private let categoriesLabel: UILabel = {
        let l = UILabel()
        l.text = "Categories"
        l.font = UIFont.boldSystemFont(ofSize: 18)
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }()

    private var categoriesCollectionView: UICollectionView!

    // MARK: - UI: Promo Banner
    private let promoBannerView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(hex: "#F4A933")
        v.layer.cornerRadius = 18
        v.clipsToBounds = true
        return v
    }()

    private let promoTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Happiness Starts\nwith a Slice"
        l.font = UIFont.boldSystemFont(ofSize: 20)
        l.textColor = .white
        l.numberOfLines = 2
        return l
    }()

    private let promoSubtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Freshly made cheesecake,\nready to order now."
        l.font = UIFont.systemFont(ofSize: 12)
        l.textColor = UIColor.white.withAlphaComponent(0.9)
        l.numberOfLines = 2
        return l
    }()

    private let promoOrderButton: UIButton = {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.plain()
        config.title = "Order Now"
        config.baseForegroundColor = UIColor(hex: "#F4A933")
        config.background.backgroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
        btn.configuration = config
        btn.layer.cornerRadius = 10
        btn.clipsToBounds = true
        return btn
    }()

    private let promoFoodImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "promo_food")
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()

    // MARK: - UI: Food Sections
    private let favoritesLabel:    UILabel = HomeViewController.makeSectionLabel("Customer Favorites")
    private let mostOrderedLabel:  UILabel = HomeViewController.makeSectionLabel("Most Ordered Dishes")
    private var favoritesCollectionView:   UICollectionView!
    private var mostOrderedCollectionView: UICollectionView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "#F5F5F5")
        navigationController?.setNavigationBarHidden(true, animated: false)

        // Seed display lists from master
        favoritesSource    = Array(allFoodItems.prefix(2))
        mostOrderedSource  = Array(allFoodItems.suffix(2))
        filteredFavorites  = favoritesSource
        filteredMostOrdered = mostOrderedSource

        setupCollectionViews()
        setupLayout()
        setupConstraints()
        populateUserData()

        searchTextField.delegate = self
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)

        NotificationCenter.default.addObserver(self, selector: #selector(favoritesChanged), name: .favoritesDidChange, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Refresh heart states when returning from another tab
        favoritesCollectionView.reloadData()
        mostOrderedCollectionView.reloadData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Data helpers

    @objc private func favoritesChanged() {
        favoritesCollectionView.reloadData()
        mostOrderedCollectionView.reloadData()
    }

    // MARK: - Search logic

    @objc private func searchTextChanged() {
        guard let query = searchTextField.text, !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            resetSearch()
            return
        }
        isSearching = true
        let q = query.lowercased()
        filteredFavorites   = favoritesSource.filter   { $0.name.lowercased().contains(q) || $0.subtitle.lowercased().contains(q) }
        filteredMostOrdered = mostOrderedSource.filter { $0.name.lowercased().contains(q) || $0.subtitle.lowercased().contains(q) }

        let noResults = filteredFavorites.isEmpty && filteredMostOrdered.isEmpty
        showEmptyState(noResults)
        favoritesCollectionView.reloadData()
        mostOrderedCollectionView.reloadData()
    }

    private func resetSearch() {
        isSearching = false
        filteredFavorites   = favoritesSource
        filteredMostOrdered = mostOrderedSource
        showEmptyState(false)
        favoritesCollectionView.reloadData()
        mostOrderedCollectionView.reloadData()
    }

    private func showEmptyState(_ show: Bool) {
        emptyStateView.isHidden   = !show
        categoriesLabel.isHidden  = show
        categoriesCollectionView.isHidden = show
        promoBannerView.isHidden  = show
        favoritesLabel.isHidden   = show
        favoritesCollectionView.isHidden  = show
        mostOrderedLabel.isHidden = show
        mostOrderedCollectionView.isHidden = show
    }

    // MARK: - Setup helpers

    private func populateUserData() {
        nameLabel.text = userName
        locationButton.setTitle(userEmail.isEmpty ? "What would you like today?" : userEmail, for: .normal)
    }

    private static func makeSectionLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.boldSystemFont(ofSize: 18)
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }

    private func makeHorizontalFoodLayout(itemWidth: CGFloat = 220, itemHeight: CGFloat = 260) -> UICollectionViewFlowLayout {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: itemWidth, height: itemHeight)
        layout.minimumLineSpacing = 14
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return layout
    }

    private func setupCollectionViews() {
        // Categories
        let catLayout = UICollectionViewFlowLayout()
        catLayout.scrollDirection = .horizontal
        catLayout.itemSize = CGSize(width: 110, height: 50)
        catLayout.minimumLineSpacing = 10
        catLayout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        categoriesCollectionView = UICollectionView(frame: .zero, collectionViewLayout: catLayout)
        categoriesCollectionView.showsHorizontalScrollIndicator = false
        categoriesCollectionView.backgroundColor = .clear
        categoriesCollectionView.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
        categoriesCollectionView.dataSource = self
        categoriesCollectionView.delegate   = self

        // Favorites
        favoritesCollectionView = UICollectionView(frame: .zero, collectionViewLayout: makeHorizontalFoodLayout())
        favoritesCollectionView.showsHorizontalScrollIndicator = false
        favoritesCollectionView.backgroundColor = .clear
        favoritesCollectionView.register(FoodCardCell.self, forCellWithReuseIdentifier: "FoodCardCell")
        favoritesCollectionView.dataSource = self
        favoritesCollectionView.delegate   = self
        favoritesCollectionView.tag = 0

        // Most Ordered
        mostOrderedCollectionView = UICollectionView(frame: .zero, collectionViewLayout: makeHorizontalFoodLayout())
        mostOrderedCollectionView.showsHorizontalScrollIndicator = false
        mostOrderedCollectionView.backgroundColor = .clear
        mostOrderedCollectionView.register(FoodCardCell.self, forCellWithReuseIdentifier: "FoodCardCell")
        mostOrderedCollectionView.dataSource = self
        mostOrderedCollectionView.delegate   = self
        mostOrderedCollectionView.tag = 1
    }

    // MARK: - Layout

    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        [profileImageView, welcomeLabel, nameLabel, locationButton,
         searchContainerView, filterButton,
         emptyStateView,
         categoriesLabel, categoriesCollectionView,
         promoBannerView,
         favoritesLabel, favoritesCollectionView,
         mostOrderedLabel, mostOrderedCollectionView
        ].forEach { contentView.addSubview($0) }

        [searchIconView, searchTextField].forEach { searchContainerView.addSubview($0) }
        [promoTitleLabel, promoSubtitleLabel, promoOrderButton, promoFoodImageView].forEach { promoBannerView.addSubview($0) }

        // Empty state subviews
        [emptyStateImageView, emptyStateTitleLabel, emptyStateSubtitleLabel].forEach { emptyStateView.addSubview($0) }
    }

    private func setupConstraints() {
        ([scrollView, contentView,
          profileImageView, welcomeLabel, nameLabel, locationButton,
          searchContainerView, searchIconView, searchTextField, filterButton,
          emptyStateView, emptyStateImageView, emptyStateTitleLabel, emptyStateSubtitleLabel,
          categoriesLabel, categoriesCollectionView,
          promoBannerView, promoTitleLabel, promoSubtitleLabel, promoOrderButton, promoFoodImageView,
          favoritesLabel, favoritesCollectionView,
          mostOrderedLabel, mostOrderedCollectionView
         ] as [UIView]).forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        NSLayoutConstraint.activate([

            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            // Header
            profileImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            profileImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            profileImageView.widthAnchor.constraint(equalToConstant: 48),
            profileImageView.heightAnchor.constraint(equalToConstant: 48),

            welcomeLabel.topAnchor.constraint(equalTo: profileImageView.topAnchor, constant: 2),
            welcomeLabel.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: 10),

            nameLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 2),
            nameLabel.leadingAnchor.constraint(equalTo: welcomeLabel.leadingAnchor),

            locationButton.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 8),
            locationButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),

            // Search
            searchContainerView.topAnchor.constraint(equalTo: locationButton.bottomAnchor, constant: 16),
            searchContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            searchContainerView.trailingAnchor.constraint(equalTo: filterButton.leadingAnchor, constant: -10),
            searchContainerView.heightAnchor.constraint(equalToConstant: 48),

            searchIconView.leadingAnchor.constraint(equalTo: searchContainerView.leadingAnchor, constant: 14),
            searchIconView.centerYAnchor.constraint(equalTo: searchContainerView.centerYAnchor),
            searchIconView.widthAnchor.constraint(equalToConstant: 18),
            searchIconView.heightAnchor.constraint(equalToConstant: 18),

            searchTextField.leadingAnchor.constraint(equalTo: searchIconView.trailingAnchor, constant: 8),
            searchTextField.trailingAnchor.constraint(equalTo: searchContainerView.trailingAnchor, constant: -14),
            searchTextField.centerYAnchor.constraint(equalTo: searchContainerView.centerYAnchor),

            filterButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            filterButton.centerYAnchor.constraint(equalTo: searchContainerView.centerYAnchor),
            filterButton.widthAnchor.constraint(equalToConstant: 48),
            filterButton.heightAnchor.constraint(equalToConstant: 48),

            // Empty State
            emptyStateView.topAnchor.constraint(equalTo: searchContainerView.bottomAnchor, constant: 40),
            emptyStateView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            emptyStateView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            emptyStateView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),

            emptyStateImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor, constant: 40),
            emptyStateImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 260),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 260),

            emptyStateTitleLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 20),
            emptyStateTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),

            emptyStateSubtitleLabel.topAnchor.constraint(equalTo: emptyStateTitleLabel.bottomAnchor, constant: 8),
            emptyStateSubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateSubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptyStateSubtitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: emptyStateView.bottomAnchor),

            // Categories
            categoriesLabel.topAnchor.constraint(equalTo: searchContainerView.bottomAnchor, constant: 24),
            categoriesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),

            categoriesCollectionView.topAnchor.constraint(equalTo: categoriesLabel.bottomAnchor, constant: 12),
            categoriesCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            categoriesCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            categoriesCollectionView.heightAnchor.constraint(equalToConstant: 56),

            // Promo Banner
            promoBannerView.topAnchor.constraint(equalTo: categoriesCollectionView.bottomAnchor, constant: 20),
            promoBannerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            promoBannerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            promoBannerView.heightAnchor.constraint(equalToConstant: 140),

            promoTitleLabel.topAnchor.constraint(equalTo: promoBannerView.topAnchor, constant: 20),
            promoTitleLabel.leadingAnchor.constraint(equalTo: promoBannerView.leadingAnchor, constant: 20),
            promoTitleLabel.trailingAnchor.constraint(equalTo: promoFoodImageView.leadingAnchor, constant: -8),

            promoSubtitleLabel.topAnchor.constraint(equalTo: promoTitleLabel.bottomAnchor, constant: 6),
            promoSubtitleLabel.leadingAnchor.constraint(equalTo: promoBannerView.leadingAnchor, constant: 20),
            promoSubtitleLabel.trailingAnchor.constraint(equalTo: promoFoodImageView.leadingAnchor, constant: -8),

            promoOrderButton.topAnchor.constraint(equalTo: promoSubtitleLabel.bottomAnchor, constant: 12),
            promoOrderButton.leadingAnchor.constraint(equalTo: promoBannerView.leadingAnchor, constant: 20),

            promoFoodImageView.trailingAnchor.constraint(equalTo: promoBannerView.trailingAnchor, constant: -16),
            promoFoodImageView.centerYAnchor.constraint(equalTo: promoBannerView.centerYAnchor),
            promoFoodImageView.widthAnchor.constraint(equalToConstant: 120),
            promoFoodImageView.heightAnchor.constraint(equalToConstant: 120),

            // Customer Favorites
            favoritesLabel.topAnchor.constraint(equalTo: promoBannerView.bottomAnchor, constant: 24),
            favoritesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),

            favoritesCollectionView.topAnchor.constraint(equalTo: favoritesLabel.bottomAnchor, constant: 12),
            favoritesCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            favoritesCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            favoritesCollectionView.heightAnchor.constraint(equalToConstant: 260),

            // Most Ordered
            mostOrderedLabel.topAnchor.constraint(equalTo: favoritesCollectionView.bottomAnchor, constant: 24),
            mostOrderedLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),

            mostOrderedCollectionView.topAnchor.constraint(equalTo: mostOrderedLabel.bottomAnchor, constant: 12),
            mostOrderedCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            mostOrderedCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            mostOrderedCollectionView.heightAnchor.constraint(equalToConstant: 260),
            mostOrderedCollectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
    }
}

// MARK: - UITextFieldDelegate

extension HomeViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        resetSearch()
        return true
    }
}

// MARK: - UICollectionView

extension HomeViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == categoriesCollectionView  { return categories.count }
        if collectionView == favoritesCollectionView   { return filteredFavorites.count }
        return filteredMostOrdered.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == categoriesCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
            cell.configure(with: categories[indexPath.item])
            return cell
        }

        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FoodCardCell", for: indexPath) as! FoodCardCell
        let item = collectionView == favoritesCollectionView
            ? filteredFavorites[indexPath.item]
            : filteredMostOrdered[indexPath.item]
        cell.configure(with: item)

        // Heart tap → toggle favorites, stay on home
        cell.onFavoriteTapped = { [weak self] in
            guard let self = self else { return }
            FavoritesManager.shared.toggle(item)
            collectionView.reloadItems(at: [indexPath])
        }

        return cell
    }
}

// MARK: - CategoryCell

class CategoryCell: UICollectionViewCell {

    private let containerView: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 22
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.06
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 6
        return v
    }()

    private let foodImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 16
        return iv
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        l.textColor = UIColor(hex: "#1E1E1E")
        l.textAlignment = .center
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(containerView)
        containerView.addSubview(foodImageView)
        containerView.addSubview(nameLabel)

        [containerView, foodImageView, nameLabel].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 2),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 2),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -2),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -2),

            foodImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            foodImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            foodImageView.widthAnchor.constraint(equalToConstant: 32),
            foodImageView.heightAnchor.constraint(equalToConstant: 32),

            nameLabel.leadingAnchor.constraint(equalTo: foodImageView.trailingAnchor, constant: 6),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            nameLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with category: Category) {
        nameLabel.text = category.name
        foodImageView.image = UIImage(named: category.imageName) ?? UIImage(systemName: "fork.knife")
        foodImageView.tintColor = UIColor(hex: "#F4A933")
    }
}

// MARK: - FoodCardCell

class FoodCardCell: UICollectionViewCell {

    var onFavoriteTapped: (() -> Void)?

    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 20
        v.clipsToBounds = true
        return v
    }()

    private let foodImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = UIColor(hex: "#F0F0F0")
        return iv
    }()

    private let favoriteButton: UIButton = {
        let btn = UIButton()
        btn.setImage(UIImage(systemName: "heart"), for: .normal)
        btn.setImage(UIImage(systemName: "heart.fill"), for: .selected)
        btn.tintColor = UIColor(hex: "#F4A933")
        btn.backgroundColor = .white
        btn.layer.cornerRadius = 16
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOpacity = 0.1
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 4
        return btn
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.boldSystemFont(ofSize: 16)
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 13)
        l.textColor = UIColor(hex: "#AAAAAA")
        return l
    }()

    private let starImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "star.fill")
        iv.tintColor = UIColor(hex: "#F4A933")
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let ratingLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        l.textColor = UIColor(hex: "#555555")
        return l
    }()

    private let priceLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.boldSystemFont(ofSize: 15)
        l.textColor = UIColor(hex: "#1E1E1E")
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCard()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupCard() {
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.08
        contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
        contentView.layer.shadowRadius = 10

        contentView.addSubview(cardView)
        [foodImageView, favoriteButton, nameLabel, subtitleLabel, starImageView, ratingLabel, priceLabel].forEach {
            cardView.addSubview($0)
        }

        [cardView, foodImageView, favoriteButton, nameLabel, subtitleLabel,
         starImageView, ratingLabel, priceLabel].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            foodImageView.topAnchor.constraint(equalTo: cardView.topAnchor),
            foodImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            foodImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            foodImageView.heightAnchor.constraint(equalToConstant: 160),

            favoriteButton.topAnchor.constraint(equalTo: foodImageView.topAnchor, constant: 10),
            favoriteButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -10),
            favoriteButton.widthAnchor.constraint(equalToConstant: 32),
            favoriteButton.heightAnchor.constraint(equalToConstant: 32),

            nameLabel.topAnchor.constraint(equalTo: foodImageView.bottomAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),

            subtitleLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            subtitleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),

            starImageView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            starImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            starImageView.widthAnchor.constraint(equalToConstant: 14),
            starImageView.heightAnchor.constraint(equalToConstant: 14),

            ratingLabel.centerYAnchor.constraint(equalTo: starImageView.centerYAnchor),
            ratingLabel.leadingAnchor.constraint(equalTo: starImageView.trailingAnchor, constant: 4),

            priceLabel.centerYAnchor.constraint(equalTo: starImageView.centerYAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12)
        ])

        favoriteButton.addTarget(self, action: #selector(favTapped), for: .touchUpInside)
    }

    @objc private func favTapped() {
        favoriteButton.isSelected.toggle()
        onFavoriteTapped?()
    }

    func configure(with item: FoodItem) {
        nameLabel.text    = item.name
        subtitleLabel.text = item.subtitle
        ratingLabel.text  = "\(item.rating)"
        priceLabel.text   = String(format: "%.2f ₼", item.price)
        foodImageView.image = UIImage(named: item.imageName) ?? UIImage(named: "food_placeholder")
        favoriteButton.isSelected = FavoritesManager.shared.contains(item)
    }
}


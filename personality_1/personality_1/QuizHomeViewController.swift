//
//  QuizHomeViewController.swift
//  QuizMaster - REDESIGNED
//
//  Horizontal scrolling card layout with 3D perspective
//

import UIKit

class QuizHomeViewController: UIViewController {
    
    // MARK: - Outlets (connect in storyboard OR create programmatically)
    @IBOutlet var quizGrid: UICollectionView!
    @IBOutlet var historyBtn: UIBarButtonItem!
    
    private var backgroundGradient: CAGradientLayer?
    private var scrollView: UIScrollView!
    private var cardStackView: UIStackView!
    
    // MARK: - Quiz Data with NEW styling
    struct QuizOption {
        let name: String
        let icon: String
        let info: String
        let themeColor: UIColor
        let accentColor: UIColor
        let quizId: String
    }
    
    let availableQuizzes: [QuizOption] = [
        QuizOption(
            name: "Find Your Perfect Sport",
            icon: "⚡️",  // Changed from soccer ball
            info: "Discover the sport that matches your energy and style",
            themeColor: UIColor(red: 255/255, green: 94/255, blue: 77/255, alpha: 1.0),
            accentColor: UIColor(red: 255/255, green: 195/255, blue: 0/255, alpha: 1.0),
            quizId: "sport-finder"
        ),
        QuizOption(
            name: "Your Personality Country",
            icon: "🗺", // Changed from globe
            info: "Which nation's spirit resonates with yours?",
            themeColor: UIColor(red: 74/255, green: 144/255, blue: 226/255, alpha: 1.0),
            accentColor: UIColor(red: 142/255, green: 68/255, blue: 173/255, alpha: 1.0),
            quizId: "country-match"
        )
    ]
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        applyBackground()
        configureNavBar()
        
        // Check if using storyboard collection view or creating programmatically
        if quizGrid == nil {
            setupProgrammaticUI()
        } else {
            configureGrid()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        quizGrid?.reloadData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }
    
    // MARK: - Setup
    func applyBackground() {
        backgroundGradient?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = view.bounds
        
        // Vibrant gradient from magenta to deep purple
        let color1 = UIColor(red: 41/255, green: 128/255, blue: 185/255, alpha: 1.0).cgColor
        let color2 = UIColor(red: 26/255, green: 188/255, blue: 156/255, alpha: 1.0).cgColor
        
        gradient.colors = [color1, color2]
        gradient.startPoint = CGPoint(x: 0.3, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.7, y: 1.0)
        
        view.layer.insertSublayer(gradient, at: 0)
        backgroundGradient = gradient
    }
    
    func configureNavBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.tintColor = .white
        
        let style = UINavigationBarAppearance()
        style.configureWithTransparentBackground()
        style.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        style.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        
        navigationController?.navigationBar.standardAppearance = style
        navigationController?.navigationBar.scrollEdgeAppearance = style
        navigationController?.navigationBar.compactAppearance = style
        
        title = "Explore"
    }
    
    func setupProgrammaticUI() {
        // Create horizontal scroll view with cards
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 30)
        view.addSubview(scrollView)
        
        cardStackView = UIStackView()
        cardStackView.axis = .horizontal
        cardStackView.spacing = 20
        cardStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(cardStackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 500),
            
            cardStackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            cardStackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            cardStackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            cardStackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            cardStackView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
        
        // Create cards
        for quiz in availableQuizzes {
            let card = createQuizCard(for: quiz)
            cardStackView.addArrangedSubview(card)
        }
    }
    
    func createQuizCard(for quiz: QuizOption) -> UIView {
        let cardWidth: CGFloat = UIScreen.main.bounds.width - 80
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.widthAnchor.constraint(equalToConstant: cardWidth).isActive = true
        
        // Gradient background for card
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: cardWidth, height: 500)
        gradientLayer.colors = [quiz.themeColor.cgColor, quiz.accentColor.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 30
        card.layer.insertSublayer(gradientLayer, at: 0)
        
        card.layer.cornerRadius = 30
        card.clipsToBounds = true
        
        // Shadow
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOffset = CGSize(width: 0, height: 20)
        card.layer.shadowRadius = 30
        card.layer.shadowOpacity = 0.4
        card.layer.masksToBounds = false
        
        // Icon
        let iconLabel = UILabel()
        iconLabel.text = quiz.icon
        iconLabel.font = UIFont.systemFont(ofSize: 100)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(iconLabel)
        
        // Title
        let titleLabel = UILabel()
        titleLabel.text = quiz.name
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .black)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        // Info
        let infoLabel = UILabel()
        infoLabel.text = quiz.info
        infoLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        infoLabel.textColor = UIColor(white: 1.0, alpha: 0.9)
        infoLabel.textAlignment = .center
        infoLabel.numberOfLines = 3
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(infoLabel)
        
        // Start button
        let startBtn = UIButton(type: .system)
        startBtn.setTitle("Start Quiz", for: .normal)
        startBtn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        startBtn.setTitleColor(quiz.themeColor, for: .normal)
        startBtn.backgroundColor = .white
        startBtn.layer.cornerRadius = 25
        startBtn.translatesAutoresizingMaskIntoConstraints = false
        startBtn.tag = availableQuizzes.firstIndex(where: { $0.quizId == quiz.quizId }) ?? 0
        startBtn.addTarget(self, action: #selector(quizCardTapped(_:)), for: .touchUpInside)
        card.addSubview(startBtn)
        
        // Completion badge (if completed)
        let completed = ResultsTracker.instance.isCompleted(id: quiz.quizId)
        if completed {
            let badge = UIView()
            badge.backgroundColor = UIColor(red: 46/255, green: 204/255, blue: 113/255, alpha: 1.0)
            badge.layer.cornerRadius = 15
            badge.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(badge)
            
            let checkLabel = UILabel()
            checkLabel.text = "✓"
            checkLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
            checkLabel.textColor = .white
            checkLabel.textAlignment = .center
            checkLabel.translatesAutoresizingMaskIntoConstraints = false
            badge.addSubview(checkLabel)
            
            NSLayoutConstraint.activate([
                badge.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
                badge.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
                badge.widthAnchor.constraint(equalToConstant: 30),
                badge.heightAnchor.constraint(equalToConstant: 30),
                
                checkLabel.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
                checkLabel.centerYAnchor.constraint(equalTo: badge.centerYAnchor)
            ])
        }
        
        NSLayoutConstraint.activate([
            iconLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 80),
            iconLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 30),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 30),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -30),
            
            infoLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            infoLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 40),
            infoLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -40),
            
            startBtn.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -40),
            startBtn.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            startBtn.widthAnchor.constraint(equalToConstant: 180),
            startBtn.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        return card
    }
    
    func configureGrid() {
        quizGrid.delegate = self
        quizGrid.dataSource = self
        quizGrid.backgroundColor = .clear
        quizGrid.register(QuizCardCell.self, forCellWithReuseIdentifier: "QuizCardCell")
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 30
        layout.minimumInteritemSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 30, left: 30, bottom: 30, right: 30)
        
        quizGrid.collectionViewLayout = layout
    }
    
    // MARK: - Actions
    @objc func quizCardTapped(_ sender: UIButton) {
        let quiz = availableQuizzes[sender.tag]
        
        // Haptic
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        if quiz.quizId == "sport-finder" {
            performSegue(withIdentifier: "toSportQuiz", sender: nil)
        } else if quiz.quizId == "country-match" {
            performSegue(withIdentifier: "toCountryQuiz", sender: nil)
        }
    }
    
    @IBAction func openHistory(_ sender: Any) {
        performSegue(withIdentifier: "toHistory", sender: nil)
    }
}

// MARK: - CollectionView Methods (if using storyboard collection view)
extension QuizHomeViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return availableQuizzes.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "QuizCardCell", for: indexPath) as! QuizCardCell
        let quiz = availableQuizzes[indexPath.item]
        
        let completed = ResultsTracker.instance.isCompleted(id: quiz.quizId)
        
        cell.setup(with: quiz, completed: completed)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 60
        let width = collectionView.frame.width - padding
        return CGSize(width: width, height: width * 0.8)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let quiz = availableQuizzes[indexPath.item]
        
        if quiz.quizId == "sport-finder" {
            performSegue(withIdentifier: "toSportQuiz", sender: nil)
        } else if quiz.quizId == "country-match" {
            performSegue(withIdentifier: "toCountryQuiz", sender: nil)
        }
    }
}

// MARK: - QuizCardCell (redesigned with diagonal split)
class QuizCardCell: UICollectionViewCell {
    
    private let iconDisplay: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 70)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let nameDisplay: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 24, weight: .heavy)
        lbl.textColor = .white
        lbl.textAlignment = .center
        lbl.numberOfLines = 2
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let infoDisplay: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        lbl.textColor = UIColor(white: 1.0, alpha: 0.85)
        lbl.textAlignment = .center
        lbl.numberOfLines = 3
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let checkMark: UILabel = {
        let lbl = UILabel()
        lbl.text = "✓"
        lbl.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        lbl.textColor = .white
        lbl.backgroundColor = UIColor(red: 46/255, green: 204/255, blue: 113/255, alpha: 1.0)
        lbl.textAlignment = .center
        lbl.layer.cornerRadius = 16
        lbl.clipsToBounds = true
        lbl.translatesAutoresizingMaskIntoConstraints = false
        lbl.isHidden = true
        return lbl
    }()
    
    private let cardContainer: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 28
        v.clipsToBounds = true
        return v
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        buildCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildCell()
    }
    
    private func buildCell() {
        contentView.addSubview(cardContainer)
        cardContainer.addSubview(iconDisplay)
        cardContainer.addSubview(nameDisplay)
        cardContainer.addSubview(infoDisplay)
        cardContainer.addSubview(checkMark)
        
        // Shadow
        cardContainer.layer.shadowColor = UIColor.black.cgColor
        cardContainer.layer.shadowOffset = CGSize(width: 0, height: 15)
        cardContainer.layer.shadowRadius = 25
        cardContainer.layer.shadowOpacity = 0.35
        cardContainer.layer.masksToBounds = false
        
        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            checkMark.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 16),
            checkMark.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
            checkMark.widthAnchor.constraint(equalToConstant: 32),
            checkMark.heightAnchor.constraint(equalToConstant: 32),
            
            iconDisplay.centerXAnchor.constraint(equalTo: cardContainer.centerXAnchor),
            iconDisplay.centerYAnchor.constraint(equalTo: cardContainer.centerYAnchor, constant: -40),
            
            nameDisplay.topAnchor.constraint(equalTo: iconDisplay.bottomAnchor, constant: 20),
            nameDisplay.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 20),
            nameDisplay.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -20),
            
            infoDisplay.topAnchor.constraint(equalTo: nameDisplay.bottomAnchor, constant: 12),
            infoDisplay.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 25),
            infoDisplay.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -25)
        ])
    }
    
    func setup(with quiz: QuizHomeViewController.QuizOption, completed: Bool) {
        iconDisplay.text = quiz.icon
        nameDisplay.text = quiz.name
        infoDisplay.text = quiz.info
        
        // Gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = cardContainer.bounds
        gradientLayer.colors = [quiz.themeColor.cgColor, quiz.accentColor.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 28
        
        cardContainer.layer.sublayers?.first(where: { $0 is CAGradientLayer })?.removeFromSuperlayer()
        cardContainer.layer.insertSublayer(gradientLayer, at: 0)
        
        checkMark.isHidden = !completed
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        cardContainer.layer.sublayers?.first(where: { $0 is CAGradientLayer })?.frame = cardContainer.bounds
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        iconDisplay.text = nil
        nameDisplay.text = nil
        infoDisplay.text = nil
        checkMark.isHidden = true
    }
}

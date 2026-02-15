//
//  OutcomeViewController.swift
//  QuizMaster - REDESIGNED RESULTS SCREEN
//

import UIKit

class OutcomeViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet var iconLabel: UILabel!
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var descriptionLabel: UILabel!
    @IBOutlet var descriptionContainer: UIView!
    
    // Attribute bars
    @IBOutlet var attributesContainer: UIView!
    @IBOutlet var attr1Title: UILabel!
    @IBOutlet var attr1Bar: UIProgressView!
    @IBOutlet var attr1Value: UILabel!
    
    @IBOutlet var attr2Title: UILabel!
    @IBOutlet var attr2Bar: UIProgressView!
    @IBOutlet var attr2Value: UILabel!
    
    @IBOutlet var attr3Title: UILabel!
    @IBOutlet var attr3Bar: UIProgressView!
    @IBOutlet var attr3Value: UILabel!
    
    // MARK: - Properties
    var userChoices: [Choice] = []
    var quizCategory: QuizFlowViewController.QuizCategory = .sport
    var duration: TimeInterval = 0
    private var backgroundGradient: CAGradientLayer?
    
    // NEW: Programmatic UI elements for better design
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var celebrationLabel: UILabel!
    private var shareButton: UIButton!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        applyBackground()
        navigationItem.hidesBackButton = true
        setupNavBar()
        setupModernUI()
        calculateOutcome()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateResults()
    }
    
    // MARK: - Setup
    func applyBackground() {
        backgroundGradient?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = view.bounds
        
        var color1: CGColor
        var color2: CGColor
        
        switch quizCategory {
        case .sport:
            // Warm gradient
            color1 = UIColor(red: 255/255, green: 152/255, blue: 0/255, alpha: 1.0).cgColor
            color2 = UIColor(red: 255/255, green: 87/255, blue: 34/255, alpha: 1.0).cgColor
        case .country:
            // Cool gradient
            color1 = UIColor(red: 52/255, green: 152/255, blue: 219/255, alpha: 1.0).cgColor
            color2 = UIColor(red: 46/255, green: 204/255, blue: 113/255, alpha: 1.0).cgColor
        }
        
        gradient.colors = [color1, color2]
        gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
        
        view.layer.insertSublayer(gradient, at: 0)
        backgroundGradient = gradient
    }
    
    func setupNavBar() {
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        navigationController?.navigationBar.tintColor = .white
        
        let style = UINavigationBarAppearance()
        style.configureWithTransparentBackground()
        style.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = style
        navigationController?.navigationBar.scrollEdgeAppearance = style
        
        navigationItem.title = "Your Result"
        
        let finishBtn = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(finishTapped))
        navigationItem.rightBarButtonItem = finishBtn
    }
    
    @objc func finishTapped() {
        // Haptic
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        navigationController?.popToRootViewController(animated: true)
    }
    
    func setupModernUI() {
        // Hide old outlets if they exist
        descriptionContainer?.isHidden = true
        attributesContainer?.isHidden = true
        
        // Create scroll view for better layout
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Celebration label at top
        celebrationLabel = UILabel()
        celebrationLabel.text = "🎉"
        celebrationLabel.font = UIFont.systemFont(ofSize: 60)
        celebrationLabel.textAlignment = .center
        celebrationLabel.alpha = 0
        celebrationLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(celebrationLabel)
        
        // Main icon - bigger and centered, no clipping
        iconLabel?.font = UIFont.systemFont(ofSize: 140)
        iconLabel?.textAlignment = .center
        iconLabel?.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        iconLabel?.layer.masksToBounds = false
        iconLabel?.clipsToBounds = false
        
        // Title - make it pop
        titleLabel?.font = UIFont.systemFont(ofSize: 28, weight: .black)
        titleLabel?.textColor = .white
        titleLabel?.textAlignment = .center
        titleLabel?.numberOfLines = 0
        titleLabel?.alpha = 0
        
        // Description card
        let descCard = UIView()
        descCard.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        descCard.layer.cornerRadius = 24
        descCard.clipsToBounds = true
        descCard.translatesAutoresizingMaskIntoConstraints = false
        descCard.alpha = 0
        contentView.addSubview(descCard)
        
        descriptionLabel?.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        descriptionLabel?.textColor = UIColor(white: 1.0, alpha: 0.95)
        descriptionLabel?.textAlignment = .center
        descriptionLabel?.numberOfLines = 0
        descriptionLabel?.removeFromSuperview()
        descCard.addSubview(descriptionLabel!)
        
        // Attributes card
        let attrCard = UIView()
        attrCard.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        attrCard.layer.cornerRadius = 24
        attrCard.clipsToBounds = true
        attrCard.translatesAutoresizingMaskIntoConstraints = false
        attrCard.alpha = 0
        contentView.addSubview(attrCard)
        
        // Move attribute labels into card
        [attr1Title, attr1Bar, attr1Value, attr2Title, attr2Bar, attr2Value, attr3Title, attr3Bar, attr3Value].forEach {
            $0?.removeFromSuperview()
            if let view = $0 {
                attrCard.addSubview(view)
            }
        }
        
        // Share button
        shareButton = UIButton(type: .system)
        shareButton.setTitle("Share Result", for: .normal)
        shareButton.setTitleColor(.white, for: .normal)
        shareButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        shareButton.backgroundColor = UIColor(white: 1.0, alpha: 0.25)
        shareButton.layer.cornerRadius = 28
        shareButton.clipsToBounds = true
        shareButton.alpha = 0
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.addTarget(self, action: #selector(shareResult), for: .touchUpInside)
        contentView.addSubview(shareButton)
        
        // Layout
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            celebrationLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            celebrationLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            descCard.topAnchor.constraint(equalTo: titleLabel!.bottomAnchor, constant: 30),
            descCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            descCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            descriptionLabel!.topAnchor.constraint(equalTo: descCard.topAnchor, constant: 24),
            descriptionLabel!.leadingAnchor.constraint(equalTo: descCard.leadingAnchor, constant: 20),
            descriptionLabel!.trailingAnchor.constraint(equalTo: descCard.trailingAnchor, constant: -20),
            descriptionLabel!.bottomAnchor.constraint(equalTo: descCard.bottomAnchor, constant: -24),
            
            attrCard.topAnchor.constraint(equalTo: descCard.bottomAnchor, constant: 20),
            attrCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            attrCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            attrCard.heightAnchor.constraint(equalToConstant: 220),
            
            shareButton.topAnchor.constraint(equalTo: attrCard.bottomAnchor, constant: 30),
            shareButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            shareButton.widthAnchor.constraint(equalToConstant: 200),
            shareButton.heightAnchor.constraint(equalToConstant: 56),
            shareButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
        
        setupAttributeConstraints(in: attrCard)
    }
    
    func setupAttributeConstraints(in container: UIView) {
        guard let t1 = attr1Title, let b1 = attr1Bar, let v1 = attr1Value,
              let t2 = attr2Title, let b2 = attr2Bar, let v2 = attr2Value,
              let t3 = attr3Title, let b3 = attr3Bar, let v3 = attr3Value else { return }
        
        [t1, b1, v1, t2, b2, v2, t3, b3, v3].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            t1.topAnchor.constraint(equalTo: container.topAnchor, constant: 24),
            t1.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            
            v1.centerYAnchor.constraint(equalTo: t1.centerYAnchor),
            v1.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            
            b1.topAnchor.constraint(equalTo: t1.bottomAnchor, constant: 8),
            b1.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            b1.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            b1.heightAnchor.constraint(equalToConstant: 8),
            
            t2.topAnchor.constraint(equalTo: b1.bottomAnchor, constant: 20),
            t2.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            
            v2.centerYAnchor.constraint(equalTo: t2.centerYAnchor),
            v2.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            
            b2.topAnchor.constraint(equalTo: t2.bottomAnchor, constant: 8),
            b2.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            b2.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            b2.heightAnchor.constraint(equalToConstant: 8),
            
            t3.topAnchor.constraint(equalTo: b2.bottomAnchor, constant: 20),
            t3.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            
            v3.centerYAnchor.constraint(equalTo: t3.centerYAnchor),
            v3.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            
            b3.topAnchor.constraint(equalTo: t3.bottomAnchor, constant: 8),
            b3.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            b3.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            b3.heightAnchor.constraint(equalToConstant: 8)
        ])
    }
    
    func animateResults() {
        // Icon pops in
        UIView.animate(withDuration: 0.6, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: []) {
            self.iconLabel?.transform = .identity
        }
        
        // Celebration
        UIView.animate(withDuration: 0.4, delay: 0.3) {
            self.celebrationLabel.alpha = 1.0
        }
        
        // Title fades in
        UIView.animate(withDuration: 0.5, delay: 0.5) {
            self.titleLabel?.alpha = 1.0
        }
        
        // Cards slide up
        UIView.animate(withDuration: 0.6, delay: 0.7, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: []) {
            self.descriptionLabel?.superview?.alpha = 1.0
        }
        
        UIView.animate(withDuration: 0.6, delay: 0.9, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: []) {
            self.attributesContainer?.superview?.alpha = 1.0
        }
        
        // Share button
        UIView.animate(withDuration: 0.5, delay: 1.1) {
            self.shareButton.alpha = 1.0
        }
    }
    
    @objc func shareResult() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        guard let title = titleLabel?.text, let desc = descriptionLabel?.text else { return }
        
        let textToShare = "I just completed a quiz on QuizMaster!\n\n\(title)\n\n\(desc)"
        let activityVC = UIActivityViewController(activityItems: [textToShare], applicationActivities: nil)
        activityVC.popoverPresentationController?.sourceView = shareButton
        present(activityVC, animated: true)
    }
    
    // MARK: - Calculate Outcome
    func calculateOutcome() {
        guard !userChoices.isEmpty else {
            showErrorState()
            return
        }
        
        switch quizCategory {
        case .sport:
            calculateSportResult()
        case .country:
            calculateCountryResult()
        }
    }
    
    func calculateSportResult() {
        let sports = userChoices.compactMap { $0.category.sportType }
        let counts = sports.reduce(into: [:]) { result, sport in
            result[sport, default: 0] += 1
        }
        
        guard let topSport = counts.sorted(by: { $0.1 > $1.1 }).first?.key else {
            showErrorState()
            return
        }
        
        iconLabel?.text = topSport.rawValue
        titleLabel?.text = topSport.name
        descriptionLabel?.text = topSport.description
        
        setupSportAttributes(topSport)
        
        saveToHistory(
            id: "sport-finder",
            title: "Find Your Perfect Sport",
            outcome: topSport.name,
            icon: topSport.rawValue,
            details: topSport.description
        )
    }
    
    func calculateCountryResult() {
        let countries = userChoices.compactMap { $0.category.countryType }
        let counts = countries.reduce(into: [:]) { result, country in
            result[country, default: 0] += 1
        }
        
        guard let topCountry = counts.sorted(by: { $0.1 > $1.1 }).first?.key else {
            showErrorState()
            return
        }
        
        iconLabel?.text = topCountry.rawValue
        titleLabel?.text = topCountry.name
        descriptionLabel?.text = topCountry.description
        
        setupCountryAttributes(topCountry)
        
        saveToHistory(
            id: "country-match",
            title: "Your Personality Country",
            outcome: topCountry.name,
            icon: topCountry.rawValue,
            details: topCountry.description
        )
    }
    
    func showErrorState() {
        iconLabel?.text = "❌"
        titleLabel?.text = "Oops!"
        descriptionLabel?.text = "Something went wrong. Please try again."
    }
    
    func saveToHistory(id: String, title: String, outcome: String, icon: String, details: String) {
        ResultsTracker.instance.recordCompletion(
            id: id,
            title: title,
            outcome: outcome,
            icon: icon,
            details: details,
            duration: duration
        )
    }
    
    // MARK: - Attributes
    func setupSportAttributes(_ sport: SportType) {
        guard attr1Bar != nil else { return }
        
        var attributes: [(String, Float)] = []
        
        switch sport {
        case .basketball:
            attributes = [
                ("Teamwork", 0.97),
                ("Speed", 0.93),
                ("Strategy", 0.89)
            ]
        case .swimming:
            attributes = [
                ("Discipline", 0.96),
                ("Endurance", 0.94),
                ("Focus", 0.91)
            ]
        case .tennis:
            attributes = [
                ("Agility", 0.95),
                ("Precision", 0.92),
                ("Mental Game", 0.94)
            ]
        case .running:
            attributes = [
                ("Stamina", 0.98),
                ("Determination", 0.96),
                ("Independence", 0.93)
            ]
        }
        
        applyAttributes(attributes)
    }
    
    func setupCountryAttributes(_ country: CountryType) {
        guard attr1Bar != nil else { return }
        
        var attributes: [(String, Float)] = []
        
        switch country {
        case .japan:
            attributes = [
                ("Precision", 0.97),
                ("Respect", 0.96),
                ("Innovation", 0.93)
            ]
        case .brazil:
            attributes = [
                ("Passion", 0.98),
                ("Social Spirit", 0.96),
                ("Joy", 0.95)
            ]
        case .france:
            attributes = [
                ("Sophistication", 0.96),
                ("Culture", 0.95),
                ("Refinement", 0.93)
            ]
        case .australia:
            attributes = [
                ("Adventure", 0.97),
                ("Friendliness", 0.95),
                ("Freedom", 0.94)
            ]
        }
        
        applyAttributes(attributes)
    }
    
    func applyAttributes(_ attributes: [(String, Float)]) {
        attr1Title?.text = attributes[0].0
        attr1Title?.textColor = .white
        attr1Title?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        attr1Bar?.progress = 0
        attr1Value?.text = "\(Int(attributes[0].1 * 100))%"
        attr1Value?.textColor = .white
        attr1Value?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        styleBar(attr1Bar)
        
        attr2Title?.text = attributes[1].0
        attr2Title?.textColor = .white
        attr2Title?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        attr2Bar?.progress = 0
        attr2Value?.text = "\(Int(attributes[1].1 * 100))%"
        attr2Value?.textColor = .white
        attr2Value?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        styleBar(attr2Bar)
        
        attr3Title?.text = attributes[2].0
        attr3Title?.textColor = .white
        attr3Title?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        attr3Bar?.progress = 0
        attr3Value?.text = "\(Int(attributes[2].1 * 100))%"
        attr3Value?.textColor = .white
        attr3Value?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        styleBar(attr3Bar)
        
        // Animate bars
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            UIView.animate(withDuration: 1.0, delay: 0, options: .curveEaseOut) {
                self.attr1Bar?.setProgress(attributes[0].1, animated: true)
            }
            UIView.animate(withDuration: 1.0, delay: 0.2, options: .curveEaseOut) {
                self.attr2Bar?.setProgress(attributes[1].1, animated: true)
            }
            UIView.animate(withDuration: 1.0, delay: 0.4, options: .curveEaseOut) {
                self.attr3Bar?.setProgress(attributes[2].1, animated: true)
            }
        }
    }
    
    func styleBar(_ bar: UIProgressView?) {
        guard let bar = bar else { return }
        
        bar.progressTintColor = .white
        bar.trackTintColor = UIColor(white: 1.0, alpha: 0.3)
        bar.layer.cornerRadius = 4
        bar.clipsToBounds = true
    }
}

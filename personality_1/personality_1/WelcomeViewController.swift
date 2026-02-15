//
//  WelcomeViewController.swift
//  QuizMaster - COMPLETE VERSION
//

import UIKit

class WelcomeViewController: UIViewController {
    
    private var backgroundGradient: CAGradientLayer?
    private var titleLabel: UILabel!
    private var startButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        applyBackground()
        setupUI()
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateEntrance()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    func applyBackground() {
        backgroundGradient?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = view.bounds
        
        let color1 = UIColor(red: 88/255, green: 86/255, blue: 214/255, alpha: 1.0).cgColor
        let color2 = UIColor(red: 41/255, green: 50/255, blue: 65/255, alpha: 1.0).cgColor
        
        gradient.colors = [color1, color2]
        gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
        
        view.layer.insertSublayer(gradient, at: 0)
        backgroundGradient = gradient
    }
    
    func setupUI() {
        // Title Label
        titleLabel = UILabel()
        titleLabel.text = "QuizMaster"
        titleLabel.font = UIFont.systemFont(ofSize: 52, weight: .black)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.alpha = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // Start Button
        startButton = UIButton(type: .system)
        startButton.setTitle("Get Started", for: .normal)
        startButton.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        startButton.setTitleColor(.white, for: .normal)
        startButton.backgroundColor = UIColor(red: 255/255, green: 107/255, blue: 129/255, alpha: 1.0)
        startButton.layer.cornerRadius = 28
        startButton.alpha = 0
        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        view.addSubview(startButton)
        
        // Constraints
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40),
            
            startButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 80),
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.widthAnchor.constraint(equalToConstant: 240),
            startButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    func animateEntrance() {
        // Title fades and scales in
        titleLabel.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: 0.8, delay: 0.2, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: []) {
            self.titleLabel.alpha = 1.0
            self.titleLabel.transform = .identity
        }
        
        // Button slides up
        startButton.transform = CGAffineTransform(translationX: 0, y: 30)
        UIView.animate(withDuration: 0.6, delay: 0.5, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: []) {
            self.startButton.alpha = 1.0
            self.startButton.transform = .identity
        }
    }
    
    @objc func startTapped() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        UIView.animate(withDuration: 0.1, animations: {
            self.startButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.startButton.transform = .identity
            }
        }
        
        performSegue(withIdentifier: "toHome", sender: nil)
    }
}

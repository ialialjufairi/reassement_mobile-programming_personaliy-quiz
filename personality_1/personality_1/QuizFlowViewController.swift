//
//  QuizFlowViewController.swift
//  QuizMaster - OPTIMIZED SLIDERS
//

import UIKit

enum QuestionDisplayType {
    case multipleChoice
    case slider
}

class QuizFlowViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet var progressBar: UIProgressView!
    @IBOutlet var questionLabel: UILabel!
    @IBOutlet var optionsStack: UIStackView!
    @IBOutlet var nextButton: UIButton?
    
    // MARK: - Properties
    var selectedQuiz: QuizCategory = .sport
    var questionIndex = 0
    var userChoices: [Choice] = []
    var quizStartTime: Date?
    private var backgroundGradient: CAGradientLayer?
    private var nextBarButton: UIBarButtonItem!
    
    // Slider-specific
    private var currentSlider: UISlider?
    private var sliderValueLabel: UILabel?
    private var sliderEmojiLabel: UILabel?
    private var lastSliderValue: Int = -1 // Track to avoid redundant updates
    
    enum QuizCategory {
        case sport
        case country
    }
    
    var questions: [QuizQuestion] {
        switch selectedQuiz {
        case .sport:
            return sportQuestions
        case .country:
            return countryQuestions
        }
    }
    
    func displayTypeForQuestion(_ index: Int) -> QuestionDisplayType {
        switch selectedQuiz {
        case .sport:
            return (index == 3 || index == 4) ? .slider : .multipleChoice
        case .country:
            return index == 1 ? .slider : .multipleChoice
        }
    }
    
    // MARK: - Sport Questions
    var sportQuestions: [QuizQuestion] {
        return [
            QuizQuestion(
                questionText: "How do you prefer to spend your weekends?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Playing team games with friends", sport: .basketball),
                    Choice(text: "Swimming laps at the pool", sport: .swimming),
                    Choice(text: "Playing competitive matches", sport: .tennis),
                    Choice(text: "Going for long runs outdoors", sport: .running)
                ]
            ),
            QuizQuestion(
                questionText: "What motivates you most?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Team success and camaraderie", sport: .basketball),
                    Choice(text: "Personal improvement and discipline", sport: .swimming),
                    Choice(text: "Strategic victories", sport: .tennis),
                    Choice(text: "Pushing my own limits", sport: .running)
                ]
            ),
            QuizQuestion(
                questionText: "Pick your ideal workout environment:",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Indoor court with a crowd", sport: .basketball),
                    Choice(text: "Calm pool with lanes", sport: .swimming),
                    Choice(text: "Tennis court for focused play", sport: .tennis),
                    Choice(text: "Open trails and fresh air", sport: .running)
                ]
            ),
            QuizQuestion(
                questionText: "What's your energy level like?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Steady and consistent", sport: .swimming),
                    Choice(text: "Moderate energy", sport: .tennis),
                    Choice(text: "High energy bursts", sport: .running),
                    Choice(text: "Very high energy!", sport: .basketball)
                ]
            ),
            QuizQuestion(
                questionText: "How competitive are you?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Not very competitive", sport: .swimming),
                    Choice(text: "Moderately competitive", sport: .running),
                    Choice(text: "Highly competitive", sport: .tennis),
                    Choice(text: "Extremely competitive!", sport: .basketball)
                ]
            ),
            QuizQuestion(
                questionText: "What kind of skills do you enjoy developing?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Teamwork and quick reflexes", sport: .basketball),
                    Choice(text: "Technique and breathing control", sport: .swimming),
                    Choice(text: "Strategy and precision", sport: .tennis),
                    Choice(text: "Stamina and mental toughness", sport: .running)
                ]
            )
        ]
    }
    
    // MARK: - Country Questions
    var countryQuestions: [QuizQuestion] {
        return [
            QuizQuestion(
                questionText: "What's your ideal vacation vibe?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Exploring ancient temples and gardens", country: .japan),
                    Choice(text: "Dancing at beach parties and festivals", country: .brazil),
                    Choice(text: "Visiting museums and cafés", country: .france),
                    Choice(text: "Surfing and hiking in nature", country: .australia)
                ]
            ),
            QuizQuestion(
                questionText: "How organized vs spontaneous are you?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Very organized", country: .japan),
                    Choice(text: "Balanced mix", country: .france),
                    Choice(text: "Pretty spontaneous", country: .australia),
                    Choice(text: "Extremely spontaneous!", country: .brazil)
                ]
            ),
            QuizQuestion(
                questionText: "What food sounds most appealing?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Fresh sushi and ramen", country: .japan),
                    Choice(text: "Grilled meats and tropical fruits", country: .brazil),
                    Choice(text: "Pastries and gourmet cuisine", country: .france),
                    Choice(text: "BBQ and fresh seafood", country: .australia)
                ]
            ),
            QuizQuestion(
                questionText: "How do you socialize?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "In small, respectful groups", country: .japan),
                    Choice(text: "In large, lively gatherings", country: .brazil),
                    Choice(text: "Over wine and conversation", country: .france),
                    Choice(text: "Outdoors with friends", country: .australia)
                ]
            ),
            QuizQuestion(
                questionText: "What values matter most to you?",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Harmony and tradition", country: .japan),
                    Choice(text: "Joy and celebration", country: .brazil),
                    Choice(text: "Elegance and culture", country: .france),
                    Choice(text: "Freedom and adventure", country: .australia)
                ]
            ),
            QuizQuestion(
                questionText: "Pick your dream home setting:",
                answerType: .singleChoice,
                choices: [
                    Choice(text: "Modern apartment in a bustling city", country: .japan),
                    Choice(text: "Colorful house near the beach", country: .brazil),
                    Choice(text: "Charming flat in a historic district", country: .france),
                    Choice(text: "House with an ocean or mountain view", country: .australia)
                ]
            )
        ]
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        applyBackground()
        quizStartTime = Date()
        setupUI()
        setupNavigationBar()
        displayQuestion()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }
    
    func applyBackground() {
        backgroundGradient?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = view.bounds
        
        var color1: CGColor
        var color2: CGColor
        
        switch selectedQuiz {
        case .sport:
            color1 = UIColor(red: 255/255, green: 152/255, blue: 0/255, alpha: 1.0).cgColor
            color2 = UIColor(red: 255/255, green: 111/255, blue: 0/255, alpha: 1.0).cgColor
        case .country:
            color1 = UIColor(red: 52/255, green: 152/255, blue: 219/255, alpha: 1.0).cgColor
            color2 = UIColor(red: 41/255, green: 128/255, blue: 185/255, alpha: 1.0).cgColor
        }
        
        gradient.colors = [color1, color2]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        
        view.layer.insertSublayer(gradient, at: 0)
        backgroundGradient = gradient
    }
    
    func setupUI() {
        progressBar?.progressTintColor = UIColor(white: 1.0, alpha: 0.9)
        progressBar?.trackTintColor = UIColor(white: 1.0, alpha: 0.2)
        progressBar?.layer.cornerRadius = 4
        progressBar?.clipsToBounds = true
        
        nextButton?.isHidden = true
        
        questionLabel?.textColor = .white
        questionLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        questionLabel?.numberOfLines = 0
    }
    
    func setupNavigationBar() {
        nextBarButton = UIBarButtonItem(title: "Next", style: .done, target: self, action: #selector(nextTapped))
        nextBarButton.setTitleTextAttributes([
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold),
            .foregroundColor: UIColor.white
        ], for: .normal)
        
        navigationItem.rightBarButtonItem = nil
        navigationController?.navigationBar.tintColor = .white
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
    }
    
    // MARK: - Display Question
    func displayQuestion() {
        optionsStack?.arrangedSubviews.forEach { $0.removeFromSuperview() }
        lastSliderValue = -1 // Reset
        
        let current = questions[questionIndex]
        questionLabel?.text = current.questionText
        
        let progress = Float(questionIndex) / Float(questions.count)
        progressBar?.setProgress(progress, animated: true)
        
        let displayType = displayTypeForQuestion(questionIndex)
        
        if displayType == .slider {
            createSliderQuestion(for: current)
        } else {
            createMultipleChoiceQuestion(for: current)
        }
        
        navigationItem.rightBarButtonItem = nil
    }
    
    // MARK: - Multiple Choice
    func createMultipleChoiceQuestion(for question: QuizQuestion) {
        for choice in question.choices {
            let btn = createChoiceButton(for: choice)
            optionsStack?.addArrangedSubview(btn)
        }
    }
    
    func createChoiceButton(for choice: Choice) -> UIButton {
        let btn = UIButton(type: .system)
        
        var config = UIButton.Configuration.plain()
        config.title = choice.text
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.systemFont(ofSize: 16, weight: .medium)
            outgoing.foregroundColor = .white
            return outgoing
        }
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        config.background.backgroundColor = UIColor(white: 1.0, alpha: 0.25)
        config.background.cornerRadius = 16
        config.titleLineBreakMode = .byWordWrapping
        config.titleAlignment = .center
        
        btn.configuration = config
        btn.layer.borderWidth = 2
        btn.layer.borderColor = UIColor.clear.cgColor
        btn.layer.cornerRadius = 16
        
        btn.addTarget(self, action: #selector(choiceTapped(_:)), for: .touchUpInside)
        btn.tag = optionsStack?.arrangedSubviews.count ?? 0
        
        return btn
    }
    
    @objc func choiceTapped(_ sender: UIButton) {
        optionsStack?.arrangedSubviews.forEach { view in
            if let btn = view as? UIButton {
                var config = btn.configuration
                config?.background.backgroundColor = UIColor(white: 1.0, alpha: 0.25)
                btn.configuration = config
                btn.layer.borderColor = UIColor.clear.cgColor
            }
        }
        
        var config = sender.configuration
        config?.background.backgroundColor = UIColor(white: 1.0, alpha: 0.4)
        sender.configuration = config
        sender.layer.borderColor = UIColor.white.cgColor
        
        let current = questions[questionIndex]
        let selectedChoice = current.choices[sender.tag]
        
        if userChoices.count > questionIndex {
            userChoices[questionIndex] = selectedChoice
        } else {
            userChoices.append(selectedChoice)
        }
        
        navigationItem.rightBarButtonItem = nextBarButton
    }
    
    // MARK: - Slider Question (OPTIMIZED)
    func createSliderQuestion(for question: QuizQuestion) {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        optionsStack?.addArrangedSubview(container)
        
        // Emoji
        let emojiLabel = UILabel()
        emojiLabel.text = "😐"
        emojiLabel.font = UIFont.systemFont(ofSize: 80)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(emojiLabel)
        sliderEmojiLabel = emojiLabel
        
        // Description
        let valueLabel = UILabel()
        valueLabel.text = question.choices[question.choices.count / 2].text
        valueLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        valueLabel.textColor = .white
        valueLabel.textAlignment = .center
        valueLabel.numberOfLines = 0
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(valueLabel)
        sliderValueLabel = valueLabel
        
        // Slider
        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = Float(question.choices.count - 1)
        slider.value = Float(question.choices.count - 1) / 2.0
        slider.isContinuous = true
        slider.tintColor = .white
        slider.minimumTrackTintColor = UIColor(white: 1.0, alpha: 0.9)
        slider.maximumTrackTintColor = UIColor(white: 1.0, alpha: 0.3)
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        slider.addTarget(self, action: #selector(sliderTouchEnded(_:)), for: [.touchUpInside, .touchUpOutside])
        container.addSubview(slider)
        currentSlider = slider
        
        // Min label
        let minLabel = UILabel()
        minLabel.text = "Low"
        minLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        minLabel.textColor = UIColor(white: 1.0, alpha: 0.7)
        minLabel.textAlignment = .left
        minLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(minLabel)
        
        // Max label
        let maxLabel = UILabel()
        maxLabel.text = "High"
        maxLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        maxLabel.textColor = UIColor(white: 1.0, alpha: 0.7)
        maxLabel.textAlignment = .right
        maxLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(maxLabel)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 320),
            
            emojiLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 30),
            emojiLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            valueLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 20),
            valueLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            valueLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            
            slider.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 50),
            slider.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            slider.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30),
            
            minLabel.topAnchor.constraint(equalTo: slider.bottomAnchor, constant: 8),
            minLabel.leadingAnchor.constraint(equalTo: slider.leadingAnchor),
            
            maxLabel.topAnchor.constraint(equalTo: slider.bottomAnchor, constant: 8),
            maxLabel.trailingAnchor.constraint(equalTo: slider.trailingAnchor)
        ])
        
        // Auto-select initial value
        sliderTouchEnded(slider)
    }
    
    @objc func sliderValueChanged(_ sender: UISlider) {
        let roundedValue = Int(sender.value.rounded())
        
        // Only update if value actually changed (prevents lag)
        guard roundedValue != lastSliderValue else { return }
        lastSliderValue = roundedValue
        
        sender.value = Float(roundedValue)
        
        let current = questions[questionIndex]
        
        // Update UI
        sliderEmojiLabel?.text = getSliderEmoji(for: roundedValue, total: current.choices.count)
        sliderValueLabel?.text = current.choices[roundedValue].text
    }
    
    @objc func sliderTouchEnded(_ sender: UISlider) {
        let roundedValue = Int(sender.value.rounded())
        let current = questions[questionIndex]
        let selectedChoice = current.choices[roundedValue]
        
        if userChoices.count > questionIndex {
            userChoices[questionIndex] = selectedChoice
        } else {
            userChoices.append(selectedChoice)
        }
        
        navigationItem.rightBarButtonItem = nextBarButton
    }
    
    func getSliderEmoji(for value: Int, total: Int) -> String {
        let percentage = Float(value) / Float(total - 1)
        
        if percentage < 0.25 {
            return "😌"
        } else if percentage < 0.5 {
            return "🙂"
        } else if percentage < 0.75 {
            return "😃"
        } else {
            return "🔥"
        }
    }
    
    // MARK: - Navigation
    @objc func nextTapped(_ sender: Any? = nil) {
        questionIndex += 1
        
        if questionIndex < questions.count {
            displayQuestion()
        } else {
            showResults()
        }
    }
    
    func showResults() {
        performSegue(withIdentifier: "toResults", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let resultsVC = segue.destination as? OutcomeViewController {
            resultsVC.userChoices = userChoices
            resultsVC.quizCategory = selectedQuiz
            
            if let startTime = quizStartTime {
                resultsVC.duration = Date().timeIntervalSince(startTime)
            }
        }
    }
}

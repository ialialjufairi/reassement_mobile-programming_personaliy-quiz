//
//  HistoryViewController.swift
//  QuizMaster - REDESIGNED HISTORY
//

import UIKit

class HistoryViewController: UIViewController {
    
    @IBOutlet var tableDisplay: UITableView!
    @IBOutlet var emptyMessage: UILabel!
    @IBOutlet var statsBox: UIView!
    @IBOutlet var totalLabel: UILabel!
    @IBOutlet var timeLabel: UILabel!
    
    private var backgroundGradient: CAGradientLayer?
    private var records: [ResultsTracker.CompletedQuiz] = []
    
    // Modern header view
    private var headerView: UIView!
    private var statsCard: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        applyBackground()
        setupNavBar()
        setupModernUI()
        loadRecords()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadRecords()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient?.frame = view.bounds
    }
    
    func applyBackground() {
        backgroundGradient?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = view.bounds
        
        // Modern gradient: Deep blue to purple
        let color1 = UIColor(red: 67/255, green: 97/255, blue: 238/255, alpha: 1.0).cgColor
        let color2 = UIColor(red: 114/255, green: 9/255, blue: 183/255, alpha: 1.0).cgColor
        
        gradient.colors = [color1, color2]
        gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
        
        view.layer.insertSublayer(gradient, at: 0)
        backgroundGradient = gradient
    }
    
    func setupNavBar() {
        title = "My Results"
        
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 20, weight: .bold)
        ]
        navigationController?.navigationBar.tintColor = .white
        
        let clearBtn = UIBarButtonItem(title: "Clear", style: .plain, target: self, action: #selector(clearAll))
        navigationItem.rightBarButtonItem = clearBtn
    }
    
    func setupModernUI() {
        // Hide old stats box
        statsBox?.isHidden = true
        
        // Setup table
        tableDisplay?.delegate = self
        tableDisplay?.dataSource = self
        tableDisplay?.backgroundColor = .clear
        tableDisplay?.separatorStyle = .none
        tableDisplay?.register(ModernRecordCell.self, forCellReuseIdentifier: "ModernRecordCell")
        tableDisplay?.contentInset = UIEdgeInsets(top: 20, left: 0, bottom: 20, right: 0)
        
        // Create modern stats header
        createStatsHeader()
    }
    
    func createStatsHeader() {
        // Stats card at top
        statsCard = UIView()
        statsCard.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        statsCard.layer.cornerRadius = 20
        statsCard.clipsToBounds = true
        statsCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statsCard)
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 0
        stackView.translatesAutoresizingMaskIntoConstraints = false
        statsCard.addSubview(stackView)
        
        // Quizzes stat
        let quizzesView = createStatView(icon: "📊", title: "Quizzes", value: "0")
        stackView.addArrangedSubview(quizzesView)
        quizzesView.tag = 100
        
        // Time stat
        let timeView = createStatView(icon: "⏱", title: "Time", value: "0m")
        stackView.addArrangedSubview(timeView)
        timeView.tag = 101
        
        // Average stat
        let avgView = createStatView(icon: "⭐", title: "Average", value: "0m")
        stackView.addArrangedSubview(avgView)
        avgView.tag = 102
        
        NSLayoutConstraint.activate([
            statsCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            statsCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statsCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            statsCard.heightAnchor.constraint(equalToConstant: 100),
            
            stackView.topAnchor.constraint(equalTo: statsCard.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: statsCard.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: statsCard.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: statsCard.bottomAnchor)
        ])
        
        // Adjust table view
        if let table = tableDisplay {
            table.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                table.topAnchor.constraint(equalTo: statsCard.bottomAnchor, constant: 20),
                table.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                table.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                table.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
    }
    
    func createStatView(icon: String, title: String, value: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = UIFont.systemFont(ofSize: 28)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(iconLabel)
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        valueLabel.textColor = .white
        valueLabel.textAlignment = .center
        valueLabel.tag = 1 // For updating
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(valueLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = UIColor(white: 1.0, alpha: 0.7)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            iconLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            iconLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            valueLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 4),
            valueLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 2),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor)
        ])
        
        return container
    }
    
    func updateStats() {
        let stats = ResultsTracker.instance.getStats()
        
        // Update quizzes count
        if let quizzesView = view.viewWithTag(100),
           let valueLabel = quizzesView.viewWithTag(1) as? UILabel {
            valueLabel.text = "\(stats.total)"
        }
        
        // Update time
        let mins = Int(stats.totalDuration) / 60
        if let timeView = view.viewWithTag(101),
           let valueLabel = timeView.viewWithTag(1) as? UILabel {
            valueLabel.text = "\(mins)m"
        }
        
        // Update average
        let avg = stats.total > 0 ? Int(stats.totalDuration / Double(stats.total)) / 60 : 0
        if let avgView = view.viewWithTag(102),
           let valueLabel = avgView.viewWithTag(1) as? UILabel {
            valueLabel.text = "\(avg)m"
        }
    }
    
    func loadRecords() {
        records = ResultsTracker.instance.fetchAll()
        
        emptyMessage?.isHidden = !records.isEmpty
        tableDisplay?.isHidden = records.isEmpty
        statsCard?.isHidden = records.isEmpty
        
        updateStats()
        tableDisplay?.reloadData()
    }
    
    @objc func clearAll() {
        let alert = UIAlertController(
            title: "Clear All Results?",
            message: "This will delete all your quiz history.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear", style: .destructive) { [weak self] _ in
            ResultsTracker.instance.clearAll()
            self?.loadRecords()
        })
        
        present(alert, animated: true)
    }
}

// MARK: - Table Methods
extension HistoryViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return records.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ModernRecordCell", for: indexPath) as! ModernRecordCell
        let record = records[indexPath.row]
        cell.configure(with: record, isFirst: indexPath.row == 0)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 110
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            ResultsTracker.instance.remove(at: indexPath.row)
            loadRecords()
        }
    }
}

// MARK: - Modern Record Cell with Timeline Design
class ModernRecordCell: UITableViewCell {
    
    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        v.layer.cornerRadius = 16
        v.clipsToBounds = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let iconDisplay: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 40)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        lbl.textColor = UIColor(white: 1.0, alpha: 0.6)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let outcomeLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        lbl.textColor = .white
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let dateLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        lbl.textColor = UIColor(white: 1.0, alpha: 0.5)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let durationBadge: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(white: 1.0, alpha: 0.2)
        v.layer.cornerRadius = 12
        v.clipsToBounds = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let durationLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        lbl.textColor = .white
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        buildCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        buildCell()
    }
    
    private func buildCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(cardView)
        cardView.addSubview(iconDisplay)
        cardView.addSubview(titleLabel)
        cardView.addSubview(outcomeLabel)
        cardView.addSubview(dateLabel)
        
        durationBadge.addSubview(durationLabel)
        cardView.addSubview(durationBadge)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            iconDisplay.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            iconDisplay.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            iconDisplay.widthAnchor.constraint(equalToConstant: 50),
            
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: iconDisplay.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            outcomeLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            outcomeLabel.leadingAnchor.constraint(equalTo: iconDisplay.trailingAnchor, constant: 12),
            outcomeLabel.trailingAnchor.constraint(equalTo: durationBadge.leadingAnchor, constant: -8),
            
            dateLabel.topAnchor.constraint(equalTo: outcomeLabel.bottomAnchor, constant: 6),
            dateLabel.leadingAnchor.constraint(equalTo: iconDisplay.trailingAnchor, constant: 12),
            
            durationBadge.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            durationBadge.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            durationBadge.heightAnchor.constraint(equalToConstant: 24),
            durationBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 50),
            
            durationLabel.centerXAnchor.constraint(equalTo: durationBadge.centerXAnchor),
            durationLabel.centerYAnchor.constraint(equalTo: durationBadge.centerYAnchor),
            durationLabel.leadingAnchor.constraint(equalTo: durationBadge.leadingAnchor, constant: 8),
            durationLabel.trailingAnchor.constraint(equalTo: durationBadge.trailingAnchor, constant: -8)
        ])
    }
    
    func configure(with record: ResultsTracker.CompletedQuiz, isFirst: Bool) {
        iconDisplay.text = record.icon
        titleLabel.text = record.title
        outcomeLabel.text = record.outcome
        
        // Format date nicely
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        dateLabel.text = formatter.localizedString(for: record.completedAt, relativeTo: Date())
        
        durationLabel.text = record.durationString
        
        // Subtle animation for first item
        if isFirst {
            cardView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            UIView.animate(withDuration: 0.3, delay: 0.1, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: []) {
                self.cardView.transform = .identity
            }
        }
    }
}

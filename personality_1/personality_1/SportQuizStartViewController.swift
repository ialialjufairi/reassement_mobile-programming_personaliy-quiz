//
//  SportQuizStartViewController.swift
//  QuizMaster - INSTANT START
//

import UIKit

class SportQuizStartViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 255/255, green: 152/255, blue: 0/255, alpha: 1.0)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Start immediately when view is about to appear
        performSegue(withIdentifier: "startSportQuiz", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let quizVC = segue.destination as? QuizFlowViewController {
            quizVC.selectedQuiz = .sport
        }
    }
}

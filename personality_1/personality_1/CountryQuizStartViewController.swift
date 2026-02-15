//
//  CountryQuizStartViewController.swift
//  QuizMaster - INSTANT START
//

import UIKit

class CountryQuizStartViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 52/255, green: 152/255, blue: 219/255, alpha: 1.0)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Start immediately when view is about to appear
        performSegue(withIdentifier: "startCountryQuiz", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let quizVC = segue.destination as? QuizFlowViewController {
            quizVC.selectedQuiz = .country
        }
    }
}

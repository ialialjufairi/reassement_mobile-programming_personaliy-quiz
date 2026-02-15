//
//  QuizQuestion.swift
//  QuizMaster
//

import Foundation

struct QuizQuestion {
    var questionText: String
    var answerType: AnswerStyle
    var choices: [Choice]
}

enum AnswerStyle {
    case singleChoice
    case multipleChoice
    case slider
}

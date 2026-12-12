package com.github.takumi616.quizforge.application.dto;

import com.github.takumi616.quizforge.domain.model.Quiz;

public record QuizResponse(Long id, String question, String answer) {

    public static QuizResponse from(Quiz quiz) {
        return new QuizResponse(quiz.getId(), quiz.getQuestion(), quiz.getAnswer());
    }
}

package com.github.takumi616.quizforge.domain.service;

import com.github.takumi616.quizforge.domain.model.Quiz;

import java.util.List;

public interface QuizService {
    List<Quiz> findAll();
}

package com.github.takumi616.quizforge.domain.repository;

import com.github.takumi616.quizforge.domain.model.Quiz;

import java.util.List;

public interface QuizRepository {
    List<Quiz> findAll();
}

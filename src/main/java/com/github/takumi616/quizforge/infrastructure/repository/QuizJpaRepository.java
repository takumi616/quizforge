package com.github.takumi616.quizforge.infrastructure.repository;

import com.github.takumi616.quizforge.domain.model.Quiz;
import com.github.takumi616.quizforge.domain.repository.QuizRepository;
import org.springframework.data.jpa.repository.JpaRepository;

public interface QuizJpaRepository extends JpaRepository<Quiz, Long>, QuizRepository {}

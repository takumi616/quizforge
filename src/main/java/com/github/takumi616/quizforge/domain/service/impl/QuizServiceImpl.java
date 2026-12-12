package com.github.takumi616.quizforge.domain.service.impl;

import com.github.takumi616.quizforge.domain.model.Quiz;
import com.github.takumi616.quizforge.domain.repository.QuizRepository;
import com.github.takumi616.quizforge.domain.service.QuizService;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class QuizServiceImpl implements QuizService {

    private final QuizRepository quizRepository;

    public QuizServiceImpl(QuizRepository quizRepository) {
        this.quizRepository = quizRepository;
    }

    @Override
    public List<Quiz> findAll() {
        return quizRepository.findAll();
    }
}

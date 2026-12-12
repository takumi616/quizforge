package com.github.takumi616.quizforge.application.controller;

import com.github.takumi616.quizforge.application.dto.QuizResponse;
import com.github.takumi616.quizforge.domain.service.QuizService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/quizzes")
public class QuizController {

    private final QuizService quizService;

    public QuizController(QuizService quizService) {
        this.quizService = quizService;
    }

    @GetMapping
    public List<QuizResponse> findAll() {
        return quizService.findAll()
                .stream()
                .map(QuizResponse::from)
                .toList();
    }
}

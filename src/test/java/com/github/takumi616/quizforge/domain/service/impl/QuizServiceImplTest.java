package com.github.takumi616.quizforge.domain.service.impl;

import com.github.takumi616.quizforge.domain.model.Quiz;
import com.github.takumi616.quizforge.domain.repository.QuizRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.BDDMockito.given;
import static org.mockito.Mockito.verify;

@ExtendWith(MockitoExtension.class)
class QuizServiceImplTest {

    @Mock
    private QuizRepository quizRepository;

    @InjectMocks
    private QuizServiceImpl quizService;

    @Test
    void findAll_returnsAllQuizzes() {
        List<Quiz> quizzes = List.of(new Quiz("Q1", "A1"), new Quiz("Q2", "A2"));
        given(quizRepository.findAll()).willReturn(quizzes);

        List<Quiz> result = quizService.findAll();

        assertThat(result).hasSize(2);
        assertThat(result.get(0).getQuestion()).isEqualTo("Q1");
        assertThat(result.get(0).getAnswer()).isEqualTo("A1");
        assertThat(result.get(1).getQuestion()).isEqualTo("Q2");
        assertThat(result.get(1).getAnswer()).isEqualTo("A2");
        verify(quizRepository).findAll();
    }

    @Test
    void findAll_returnsEmptyList_whenNoQuizzesExist() {
        given(quizRepository.findAll()).willReturn(List.of());

        List<Quiz> result = quizService.findAll();

        assertThat(result).isEmpty();
        verify(quizRepository).findAll();
    }
}

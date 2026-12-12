package com.github.takumi616.quizforge.application.controller;

import com.github.takumi616.quizforge.application.handler.GlobalExceptionHandler;
import com.github.takumi616.quizforge.domain.model.Quiz;
import com.github.takumi616.quizforge.domain.service.QuizService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.web.servlet.assertj.MockMvcTester;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.BDDMockito.given;

@ExtendWith(MockitoExtension.class)
class QuizControllerTest {

    @Mock
    private QuizService quizService;

    @InjectMocks
    private QuizController controller;

    private MockMvcTester mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcTester.of(List.of(controller),
                builder -> builder.setControllerAdvice(new GlobalExceptionHandler()).build());
    }

    @Test
    void findAll_returns200WithQuizList() {
        given(quizService.findAll()).willReturn(
                List.of(new Quiz("Q1", "A1"), new Quiz("Q2", "A2"))
        );

        assertThat(mockMvc.get().uri("/api/quizzes"))
                .hasStatusOk()
                .bodyJson()
                .hasPathSatisfying("$.length()", len -> assertThat(len).asNumber().isEqualTo(2))
                .hasPathSatisfying("$[0].question", q -> assertThat(q).asString().isEqualTo("Q1"))
                .hasPathSatisfying("$[0].answer", a -> assertThat(a).asString().isEqualTo("A1"))
                .hasPathSatisfying("$[1].question", q -> assertThat(q).asString().isEqualTo("Q2"))
                .hasPathSatisfying("$[1].answer", a -> assertThat(a).asString().isEqualTo("A2"));
    }

    @Test
    void findAll_returns200WithEmptyList_whenNoQuizzesExist() {
        given(quizService.findAll()).willReturn(List.of());

        assertThat(mockMvc.get().uri("/api/quizzes"))
                .hasStatusOk()
                .bodyJson()
                .hasPathSatisfying("$.length()", len -> assertThat(len).asNumber().isEqualTo(0));
    }
}

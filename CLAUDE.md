# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# テスト全実行
mvn test -B --no-transfer-progress

# 特定のテストクラスのみ実行
mvn test -pl . -Dtest=QuizServiceImplTest -B

# ビルド（テストスキップ）
mvn package -DskipTests -B

# ローカル起動（要: docker-compose で postgres を先に起動）
docker-compose up postgres -d
./mvnw spring-boot:run

# アプリ + DB を一括起動
docker-compose up --build
```

## アーキテクチャ

Spring Boot 4.2.0 / Java 27 / PostgreSQL。Terasoluna 風のレイヤードアーキテクチャ。

```
application/   HTTP 層: Controller, レスポンス DTO, ExceptionHandler
domain/        ビジネス層: Entity, Repository インターフェース（JPA 非依存）, Service インターフェース + 実装
infrastructure/ JPA 層: QuizJpaRepository（JpaRepository と domain の QuizRepository を両方継承）
```

**依存方向**: `application → domain ← infrastructure`  
`domain` は JPA に依存しない。`QuizJpaRepository extends JpaRepository<Quiz, Long>, QuizRepository` のパターンで Spring Data JPA の自動実装をドメインインターフェースとして注入する。

## テスト構成

Spring Boot 4.x では `@WebMvcTest` が廃止されたため、コントローラテストは **`MockMvcTester`**（Spring Framework 7.x の新 API）を使う。

| テストクラス | 方式 | DB |
|---|---|---|
| `QuizServiceImplTest` | `@ExtendWith(MockitoExtension.class)` + `@InjectMocks` | なし |
| `QuizControllerTest` | `MockMvcTester.of()` スタンドアロン + `@Mock` | なし |
| `QuizforgeApplicationTests` | `@SpringBootTest` + Testcontainers | PostgreSQL コンテナ自動起動 |

Testcontainers は `@ServiceConnection` で datasource を自動設定するため、テスト用の DB 設定は不要。

## 設定

`application.properties` の datasource はローカル開発用の値をベタ書き。本番（ECS）ではタスク定義の環境変数（`SPRING_DATASOURCE_URL` 等）が Spring Boot の優先順位により上書きする。

## 注意点

- Testcontainers 2.x（Spring Boot 4.x 採用）はモジュール名が `testcontainers-postgresql`（旧: `postgresql`）のようにプレフィックス付きに変わっている
- CI は `./mvnw` ではなくランナーの `mvn` を使用（wrapper の wget がランナーで失敗するため）

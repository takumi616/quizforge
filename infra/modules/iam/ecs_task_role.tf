# アプリケーション（コンテナ）が使うロール

resource "aws_iam_role" "task" {
  name               = "${var.name_prefix}-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume_role.json
}

data "aws_iam_policy_document" "task" {
  statement {
    sid       = "NotesList"
    actions   = ["s3:ListBucket"]
    resources = [var.notes_bucket_arn]
  }

  statement {
    sid       = "NotesRead"
    actions   = ["s3:GetObject"]
    resources = ["${var.notes_bucket_arn}/*"]
  }

  statement {
    sid = "BedrockInvoke"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = var.bedrock_resource_arns
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${var.name_prefix}-ecs-task-policy"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task.json
}

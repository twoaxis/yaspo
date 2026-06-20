using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Data.Migrations
{
    /// <inheritdoc />
    public partial class AddWrittenQuizzes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "ai_grading_mode",
                table: "quizzes",
                type: "longtext",
                nullable: false)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AlterColumn<int>(
                name: "selected_answer_index",
                table: "quiz_submission_answers",
                type: "int",
                nullable: true,
                oldClrType: typeof(int),
                oldType: "int");

            migrationBuilder.AddColumn<int>(
                name: "ai_suggested_score",
                table: "quiz_submission_answers",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "is_graded",
                table: "quiz_submission_answers",
                type: "tinyint(1)",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<int>(
                name: "score",
                table: "quiz_submission_answers",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<string>(
                name: "written_answer",
                table: "quiz_submission_answers",
                type: "longtext",
                nullable: true)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AddColumn<string>(
                name: "model_answer",
                table: "questions",
                type: "longtext",
                nullable: true)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AddColumn<string>(
                name: "type",
                table: "questions",
                type: "longtext",
                nullable: false)
                .Annotation("MySql:CharSet", "utf8mb4");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "ai_grading_mode",
                table: "quizzes");

            migrationBuilder.DropColumn(
                name: "ai_suggested_score",
                table: "quiz_submission_answers");

            migrationBuilder.DropColumn(
                name: "is_graded",
                table: "quiz_submission_answers");

            migrationBuilder.DropColumn(
                name: "score",
                table: "quiz_submission_answers");

            migrationBuilder.DropColumn(
                name: "written_answer",
                table: "quiz_submission_answers");

            migrationBuilder.DropColumn(
                name: "model_answer",
                table: "questions");

            migrationBuilder.DropColumn(
                name: "type",
                table: "questions");

            migrationBuilder.AlterColumn<int>(
                name: "selected_answer_index",
                table: "quiz_submission_answers",
                type: "int",
                nullable: false,
                defaultValue: 0,
                oldClrType: typeof(int),
                oldType: "int",
                oldNullable: true);
        }
    }
}

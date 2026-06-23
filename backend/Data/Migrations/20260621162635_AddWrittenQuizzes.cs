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
            migrationBuilder.AddColumn<bool>(
                name: "NeedsManualGrading",
                table: "quiz_submissions",
                type: "tinyint(1)",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<int>(
                name: "PointsAwarded",
                table: "quiz_submission_answers",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "WrittenAnswer",
                table: "quiz_submission_answers",
                type: "longtext",
                nullable: true)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AddColumn<string>(
                name: "ModelAnswer",
                table: "questions",
                type: "longtext",
                nullable: true)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AddColumn<int>(
                name: "Type",
                table: "questions",
                type: "int",
                nullable: false,
                defaultValue: 0);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "NeedsManualGrading",
                table: "quiz_submissions");

            migrationBuilder.DropColumn(
                name: "PointsAwarded",
                table: "quiz_submission_answers");

            migrationBuilder.DropColumn(
                name: "WrittenAnswer",
                table: "quiz_submission_answers");

            migrationBuilder.DropColumn(
                name: "ModelAnswer",
                table: "questions");

            migrationBuilder.DropColumn(
                name: "Type",
                table: "questions");
        }
    }
}

using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Data.Migrations
{
    /// <inheritdoc />
    public partial class EditAssignmentsTable : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "MaxGrade",
                table: "assignments",
                newName: "max_grade");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "assignments",
                newName: "created_at");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "max_grade",
                table: "assignments",
                newName: "MaxGrade");

            migrationBuilder.RenameColumn(
                name: "created_at",
                table: "assignments",
                newName: "CreatedAt");
        }
    }
}

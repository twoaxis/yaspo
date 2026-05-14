using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Data.Migrations
{
    /// <inheritdoc />
    public partial class AddCascadingDeletionPolicy : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_users_tenants_tenant",
                table: "users");

            migrationBuilder.AddForeignKey(
                name: "FK_users_tenants_tenant",
                table: "users",
                column: "tenant",
                principalTable: "tenants",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_users_tenants_tenant",
                table: "users");

            migrationBuilder.AddForeignKey(
                name: "FK_users_tenants_tenant",
                table: "users",
                column: "tenant",
                principalTable: "tenants",
                principalColumn: "id");
        }
    }
}

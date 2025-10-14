using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Data.Migrations
{
    /// <inheritdoc />
    public partial class EditAnnouncementsTable : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_announcements_tenants_tenant",
                table: "announcements");

            migrationBuilder.DropIndex(
                name: "IX_announcements_tenant",
                table: "announcements");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "announcements");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "announcements");

            migrationBuilder.DropColumn(
                name: "IsDeleted",
                table: "announcements");

            migrationBuilder.DropColumn(
                name: "Title",
                table: "announcements");

            migrationBuilder.DropColumn(
                name: "tenant",
                table: "announcements");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "announcements",
                type: "longtext",
                nullable: false)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "announcements",
                type: "datetime(6)",
                nullable: false,
                defaultValueSql: "CURRENT_TIMESTAMP");

            migrationBuilder.AddColumn<bool>(
                name: "IsDeleted",
                table: "announcements",
                type: "tinyint(1)",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<string>(
                name: "Title",
                table: "announcements",
                type: "varchar(250)",
                maxLength: 250,
                nullable: false,
                defaultValue: "")
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.AddColumn<string>(
                name: "tenant",
                table: "announcements",
                type: "varchar(255)",
                nullable: true)
                .Annotation("MySql:CharSet", "utf8mb4");

            migrationBuilder.CreateIndex(
                name: "IX_announcements_tenant",
                table: "announcements",
                column: "tenant");

            migrationBuilder.AddForeignKey(
                name: "FK_announcements_tenants_tenant",
                table: "announcements",
                column: "tenant",
                principalTable: "tenants",
                principalColumn: "id");
        }
    }
}

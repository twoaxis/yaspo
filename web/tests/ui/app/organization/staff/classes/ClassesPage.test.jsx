import { describe, expect, it, vi } from "vitest";
import { render, screen, act } from "@testing-library/react";
import ClassesPage from "../../../../../../src/ui/app/organization/staff/classes/ClassesPage";
import UserContext from "../../../../../../src/context/UserContext";
import { BrowserRouter } from "react-router-dom";
import React from "react";

vi.mock("../../../../../../src/services/classes.service", () => {
    return {
        default: class MockClassesService {
            getClasses() {
                return Promise.resolve({ data: [] });
            }
        }
    };
});

describe("ClassesPage", () => {
    it("renders the tenant name and user circle", async () => {
        const user = {
            type: "STAFF",
            name: "Test User",
            tenant: { name: "Test Tenant" },
            permissions: []
        };

        await act(async () => {
            render(
                <BrowserRouter>
                    <UserContext.Provider value={{ user }}>
                        <ClassesPage />
                    </UserContext.Provider>
                </BrowserRouter>
            );
        });

        expect(screen.getByText("Test Tenant")).toBeInTheDocument();
        expect(screen.getByText("T")).toBeInTheDocument();
    });

    it("shows create class button if user has MANAGE_CLASSES permission", async () => {
        const user = {
            type: "STAFF",
            name: "Test User",
            tenant: { name: "Test Tenant" },
            permissions: ["MANAGE_CLASSES"]
        };

        await act(async () => {
            render(
                <BrowserRouter>
                    <UserContext.Provider value={{ user }}>
                        <ClassesPage />
                    </UserContext.Provider>
                </BrowserRouter>
            );
        });

        expect(screen.getByText("Create new class")).toBeInTheDocument();
    });

    it("does not show create class button if user lacks MANAGE_CLASSES permission", async () => {
        const user = {
            type: "STAFF",
            name: "Test User",
            tenant: { name: "Test Tenant" },
            permissions: []
        };

        await act(async () => {
            render(
                <BrowserRouter>
                    <UserContext.Provider value={{ user }}>
                        <ClassesPage />
                    </UserContext.Provider>
                </BrowserRouter>
            );
        });

        expect(screen.queryByText("Create new class")).not.toBeInTheDocument();
    });
});

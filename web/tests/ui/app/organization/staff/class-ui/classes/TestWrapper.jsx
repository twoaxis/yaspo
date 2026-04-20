import React from 'react';
import { MemoryRouter, Route, Routes } from "react-router-dom";
import UserContext from "../../../../../../../../src/context/UserContext";
import ClassesPage from "../../../../../../../../src/ui/app/organization/staff/class-ui/classes/ClassesPage";

export default function TestWrapper() {
    const mockUser = {
        id: "staff-1",
        type: "STAFF",
        permissions: ["MANAGE_CLASSES"],
        tenant: { type: "ORGANIZATION" }
    };

    return (
        <MemoryRouter initialEntries={["/staff/classes"]}>
            <UserContext.Provider value={{ user: mockUser }}>
                <Routes>
                    <Route path="/staff/classes" element={<ClassesPage />} />
                    <Route path="*" element={<div id="navigated-away">Navigated!</div>} />
                </Routes>
            </UserContext.Provider>
        </MemoryRouter>
    );
}

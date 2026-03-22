import { sync_playwright } from "playwright";
import * as path from "path";

async function verify_feature() {
	const p = await sync_playwright().launch();
	const browser = await p.chromium.launch({ headless: true });
	const context = await browser.newContext({ recordVideo: { dir: "/home/jules/verification/video" } });
	const page = await context.newPage();

	try {
        // mock the auth to return true
        await page.route("**/auth/refresh", async (route) => {
            const json = { access_token: "fake_token" };
            await route.fulfill({ json });
        });

        await page.route("**/students", async (route) => {
            if (route.request().method() === "GET") {
                const json = [
                    { id: "1", name: "John Doe", email: "john@example.com" },
                    { id: "2", name: "Jane Smith", email: "jane@example.com" }
                ];
                await route.fulfill({ json });
            } else if (route.request().method() === "PUT") {
                 await route.fulfill({ status: 200 });
            }
        });

        await page.route("**/students/1", async (route) => {
            if (route.request().method() === "PATCH") {
                await route.fulfill({ status: 409, body: "Email already exists" });
            }
        });

		await page.goto("http://localhost:5173/");
        await page.evaluate(() => {
           localStorage.setItem("user", JSON.stringify({ id: "1", role: "Educator", name: "Staff User" }));
        });
        await page.goto("http://localhost:5173/dashboard");
		await page.waitForTimeout(500);

        // Click the first class in the dashboard to go to single class
        await page.getByRole("button", { name: "Class" }).first().click();
        await page.waitForTimeout(500);

        // Navigate to Students tab
        await page.getByRole("link", { name: "Students" }).click();
        await page.waitForTimeout(500);

        // Open the modal for the first student
        await page.getByText("John Doe").click();
        await page.waitForTimeout(500);

        // Open update modal
        await page.getByRole("button", { name: "Update" }).click();
        await page.waitForTimeout(500);

        // Fill out email
        await page.getByLabel("E-mail").fill("jane@example.com");
        await page.waitForTimeout(500);

        // Save changes
        await page.getByRole("button", { name: "Save Changes" }).click();
        await page.waitForTimeout(500);

		await page.screenshot({ path: "/home/jules/verification/verification.png" });
		await page.waitForTimeout(1000);
	} finally {
		await context.close();
		await browser.close();
	}
}

verify_feature().catch(console.error);

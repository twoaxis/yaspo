from playwright.sync_api import sync_playwright
import time

def verify_feature(page):
    # Mock auth refresh
    page.route("**/auth/refresh", lambda route: route.fulfill(json={"access_token": "fake"}))

    # Mock /students
    page.route("**/students", lambda route: route.fulfill(json=[{"id": "s1", "name": "John Doe", "email": "john@example.com"}]))

    # Mock /students/s1 for PATCH
    def handle_patch(route):
        if route.request.method == "PATCH":
            route.fulfill(status=409, body="Email already exists")
        else:
            route.continue_()
    page.route("**/students/s1", handle_patch)

    page.goto("http://localhost:5173/auth/login")

    # Force state
    token_script = """
    window.localStorage.setItem('refresh_token', 'fake');
    """
    page.evaluate(token_script)

    # Need to override token decoding
    # Let's intercept /auth/refresh and provide a token that decodes to our desired user
    import jwt
    # Create a dummy JWT token
    payload = {
        "id": "1",
        "email": "staff@example.com",
        "type": "STAFF",
        "tenant": {"id": "t1", "name": "My School"},
        "exp": 9999999999
    }
    encoded_jwt = jwt.encode(payload, "secret", algorithm="HS256")

    page.route("**/auth/refresh", lambda route: route.fulfill(json=encoded_jwt))

    page.goto("http://localhost:5173/staff/students")
    page.wait_for_timeout(1000)

    # Open student modal by clicking row or heading
    page.get_by_text("John Doe").click()
    page.wait_for_timeout(500)

    # Update student
    page.get_by_role("button", name="Update").click()
    page.wait_for_timeout(500)

    page.get_by_label("E-mail").fill("existing@example.com")
    page.wait_for_timeout(500)

    page.get_by_role("button", name="Save Changes").click()
    page.wait_for_timeout(1000)

    page.screenshot(path="/home/jules/verification/verification.png")

if __name__ == "__main__":
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context(record_video_dir="/home/jules/verification/video")
        page = context.new_page()
        try:
            verify_feature(page)
        finally:
            context.close()
            browser.close()

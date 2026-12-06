
const loginForm = document.getElementById("loginForm");
const signupForm = document.getElementById("signupForm");

const showSignup = document.getElementById("showSignup");
const showLogin = document.getElementById("showLogin");

const loginFormElement = document.getElementById("loginFormElement");
const signupFormElement = document.getElementById("signupFormElement");

const authMessage = document.getElementById("authMessage");

const loginButton = document.getElementById("loginButton");
const signupButton = document.getElementById("signupButton");

let csrfData = null;


// ======================================
// DISPLAY LOGIN / SIGNUP
// ======================================

function displayLogin() {
    signupForm.classList.remove("active");
    loginForm.classList.add("active");
    clearMessage();
}

function displaySignup() {
    loginForm.classList.remove("active");
    signupForm.classList.add("active");
    clearMessage();
}

showSignup.addEventListener("click", displaySignup);
showLogin.addEventListener("click", displayLogin);


// ======================================
// MESSAGE
// ======================================

function showMessage(message, success = false) {
    authMessage.textContent = message;

    authMessage.style.color = success
        ? "#4caf50"
        : "#ff6b4a";
}

function clearMessage() {
    authMessage.textContent = "";
}


// ======================================
// GET CSRF TOKEN
// ======================================

async function loadCsrfToken() {

    const response = await fetch("/api/auth/csrf", {
        method: "GET",
        credentials: "same-origin"
    });

    if (!response.ok) {
        throw new Error("Unable to initialize security token.");
    }

    csrfData = await response.json();

    return csrfData;
}


// ======================================
// LOGIN
// ======================================

loginFormElement.addEventListener("submit", async function(event) {

    event.preventDefault();

    clearMessage();

    loginButton.disabled = true;
    loginButton.textContent = "SIGNING IN...";

    try {

        if (!csrfData) {
            await loadCsrfToken();
        }

        const email = document.getElementById("loginEmail").value;
        const password = document.getElementById("loginPassword").value;

        const rememberMe = document.getElementById("rememberMe").checked;

        const formData = new URLSearchParams();

        formData.append("email", email);
        formData.append("password", password);

        if (rememberMe) {
            formData.append("remember-me", "on");
        }

        const response = await fetch("/login", {

            method: "POST",

            credentials: "same-origin",

            headers: {
                "Content-Type": "application/x-www-form-urlencoded",
                [csrfData.headerName]: csrfData.token
            },

            body: formData.toString(),

            redirect: "follow"

        });

        if (!response.ok) {
            throw new Error("Login failed. Please try again.");
        }

        const finalUrl = new URL(response.url);

        if (finalUrl.pathname === "/auth.html") {

            showMessage("Incorrect email or password.");

            return;
        }

        window.location.href = "/index.html";

    } catch (error) {

        console.error(error);

        showMessage("Unable to connect. Please check your server.");

    } finally {

        loginButton.disabled = false;
        loginButton.innerHTML = 'SIGN IN <span>→</span>';

    }

});


// ======================================
// SIGN UP
// ======================================

signupFormElement.addEventListener("submit", async function(event) {

    event.preventDefault();

    clearMessage();

    signupButton.disabled = true;
    signupButton.textContent = "CREATING ACCOUNT...";

    try {

        const name = document.getElementById("fullName").value.trim();

        const email = document.getElementById("signupEmail").value.trim();

        const password = document.getElementById("signupPassword").value;

        const confirmPassword = document.getElementById("confirmPassword").value;

        if (password !== confirmPassword) {
            showMessage("Passwords do not match!");
            return;
        }

        if (password.length < 6) {
            showMessage("Password must contain at least 6 characters.");
            return;
        }

        if (!csrfData) {
            await loadCsrfToken();
        }

        const response = await fetch("/api/auth/register", {

            method: "POST",

            credentials: "same-origin",

            headers: {
                "Content-Type": "application/json",
                [csrfData.headerName]: csrfData.token
            },

            body: JSON.stringify({
                fullName: name,
                email: email,
                password: password
            })

        });

        const result = await response.json();

        if (!response.ok) {
            showMessage(result.message || "Unable to create account.");
            return;
        }

        showMessage("Account created successfully! You can now sign in.", true);

        signupFormElement.reset();

        setTimeout(() => {
            displayLogin();
            document.getElementById("loginEmail").value = email;
        }, 1200);

    } catch (error) {

        console.error(error);

        showMessage("Unable to connect to the server.");

    } finally {

        signupButton.disabled = false;
        signupButton.innerHTML = 'CREATE ACCOUNT <span>→</span>';

    }

});


// ======================================
// INITIALIZATION
// ======================================

async function initializeAuth() {

    try {

        await loadCsrfToken();

        const params = new URLSearchParams(window.location.search);

        if (params.has("error")) {
            showMessage("Incorrect email or password.");
        }

        if (params.has("logout")) {
            showMessage("You have been logged out successfully.", true);
        }

    } catch (error) {

        console.error("Authentication initialization error:", error);

        showMessage("Security initialization failed. Please refresh the page.");

    }

}

initializeAuth();

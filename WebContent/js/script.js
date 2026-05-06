document.addEventListener("DOMContentLoaded", function() {
    
    const registerForm = document.getElementById("registerForm");
    if(registerForm) {
        registerForm.addEventListener("submit", function(e) {
            const password = document.getElementById("password").value;
            if(password.length < 4) {
                e.preventDefault();
                alert("Password must be at least 4 characters long");
            }
        });
    }

    // Set minimum date to today for booking
    const dateInput = document.getElementById("date");
    if(dateInput) {
        let today = new Date().toISOString().split('T')[0];
        dateInput.setAttribute('min', today);
    }
});

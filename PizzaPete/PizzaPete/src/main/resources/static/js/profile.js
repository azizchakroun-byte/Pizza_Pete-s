(() => {
  const API = "http://localhost:8080";
  const token = () => localStorage.getItem("pizza_token");
  const form = document.getElementById("profileForm");
  const message = document.getElementById("profileMessage");
  const save = document.getElementById("saveProfile");
  const photoInput = document.getElementById("profilePhoto");
  const avatar = document.getElementById("avatarPreview");
  let previewUrl = "";
  function say(text, error = false) { message.textContent = text; message.classList.toggle("is-error", error); }
  function authHeaders() { return { Authorization: `Bearer ${token()}` }; }

  async function loadProfile() {
    if (!token()) { location.href = `/auth.html?next=${encodeURIComponent("/profile.html")}`; return; }
    try {
      const response = await fetch(`${API}/api/users/me`, { headers: authHeaders() });
      if (response.status === 401) { localStorage.removeItem("pizza_token"); location.href = "/auth.html?next=%2Fprofile.html"; return; }
      if (!response.ok) throw new Error("Could not load your profile.");
      const user = await response.json();
      document.getElementById("fullName").value = user.fullName || "";
      document.getElementById("email").value = user.email || "";
      document.getElementById("phone").value = user.phone || "";
      document.getElementById("address").value = user.address || "";
      if (user.profilePhotoUrl) {
        const photo = await fetch(`${API}${user.profilePhotoUrl}`, { headers: authHeaders() });
        if (photo.ok) {
          previewUrl = URL.createObjectURL(await photo.blob());
          avatar.innerHTML = `<img src="${previewUrl}" alt="Profile photo">`;
        }
      }
    } catch (error) { say(error.message, true); }
  }

  photoInput.addEventListener("change", async () => {
    const file = photoInput.files?.[0];
    if (!file) return;
    if (!/^image\/(jpeg|png|webp)$/.test(file.type) || file.size > 5 * 1024 * 1024) { say("Choose a JPG, PNG, or WebP photo under 5 MB.", true); photoInput.value = ""; return; }
    const localUrl = URL.createObjectURL(file);
    avatar.innerHTML = `<img src="${localUrl}" alt="Selected profile photo">`;
    say("Uploading photo…");
    const body = new FormData(); body.append("photo", file);
    try {
      const response = await fetch(`${API}/api/users/me/photo`, { method: "POST", headers: authHeaders(), body });
      if (!response.ok) throw new Error((await response.json()).message || "Photo upload failed.");
      const user = await response.json();
      if (user.profilePhotoUrl) {
        const image = await fetch(`${API}${user.profilePhotoUrl}`, { headers: authHeaders() });
        if (image.ok) { if (previewUrl) URL.revokeObjectURL(previewUrl); previewUrl = URL.createObjectURL(await image.blob()); avatar.innerHTML = `<img src="${previewUrl}" alt="Profile photo">`; }
      }
      say("Profile photo updated.");
    } catch (error) { say(error.message, true); }
  });

  form.addEventListener("submit", async event => {
    event.preventDefault();
    save.disabled = true; say("Saving your profile…");
    try {
      const response = await fetch(`${API}/api/users/me`, { method: "PUT", headers: { ...authHeaders(), "Content-Type": "application/json" }, body: JSON.stringify({ fullName: document.getElementById("fullName").value.trim(), phone: document.getElementById("phone").value.trim(), address: document.getElementById("address").value.trim() }) });
      if (!response.ok) throw new Error("Could not save your profile.");
      say("Your profile has been saved.");
    } catch (error) { say(error.message, true); }
    finally { save.disabled = false; }
  });

  loadProfile();
})();

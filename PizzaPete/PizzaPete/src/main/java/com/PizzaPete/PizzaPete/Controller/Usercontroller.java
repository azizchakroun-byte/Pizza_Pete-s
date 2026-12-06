package com.PizzaPete.PizzaPete.Controller;

import com.PizzaPete.PizzaPete.entity.User;
import com.PizzaPete.PizzaPete.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.http.MediaType;
import java.nio.file.*;
import java.util.UUID;

import java.util.Map;

@RestController
@RequestMapping("/api/users")
public class Usercontroller {
    private final UserRepository userRepo;

    public Usercontroller(UserRepository userRepo) {
        this.userRepo = userRepo;
    }

    private final Path photoDir = Paths.get("uploads", "profile-photos").toAbsolutePath().normalize();

    @PostMapping(value = "/me/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<User> uploadPhoto(Authentication auth, @RequestPart("photo") MultipartFile photo) throws Exception {
        if (photo.isEmpty() || photo.getSize() > 5 * 1024 * 1024) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Photo must be under 5 MB");
        String type = photo.getContentType();
        String ext = "image/png".equals(type) ? ".png" : "image/webp".equals(type) ? ".webp" : ".jpg";
        Files.createDirectories(photoDir);
        String filename = UUID.randomUUID() + ext;
        Files.copy(photo.getInputStream(), photoDir.resolve(filename), StandardCopyOption.REPLACE_EXISTING);
        User user = userRepo.findByEmail(auth.getName()).orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED));
        user.setProfilePhotoUrl("/api/users/me/photo/" + filename);
        return ResponseEntity.ok(userRepo.save(user));
    }

    @GetMapping(value = "/me/photo/{filename}")
    public ResponseEntity<byte[]> getPhoto(Authentication auth, @PathVariable String filename) throws Exception {
        User user = userRepo.findByEmail(auth.getName()).orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED));
        if (user.getProfilePhotoUrl() == null || !user.getProfilePhotoUrl().endsWith(filename)) throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        Path file = photoDir.resolve(filename).normalize();
        if (!file.startsWith(photoDir) || !Files.exists(file)) throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        return ResponseEntity.ok().contentType(MediaType.parseMediaType(Files.probeContentType(file))).body(Files.readAllBytes(file));
    }

    @GetMapping("/me")
    public ResponseEntity<User> getMyProfile(Authentication auth) {
        User user = userRepo.findByEmail(auth.getName()).orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Utilisateur introuvable"));
        return ResponseEntity.ok(user);
    }

    @PutMapping("/me")
    public ResponseEntity<User> updateMyProfile(Authentication auth, @RequestBody Map<String, String> req) {
        User user = userRepo.findByEmail(auth.getName()).orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Utilisateur introuvable"));
        if (req.containsKey("fullName")) user.setFullName(req.get("fullName"));
        if (req.containsKey("phone")) user.setPhone(req.get("phone"));
        if (req.containsKey("address")) user.setAddress(req.get("address"));
        return ResponseEntity.ok(userRepo.save(user));
    }
}
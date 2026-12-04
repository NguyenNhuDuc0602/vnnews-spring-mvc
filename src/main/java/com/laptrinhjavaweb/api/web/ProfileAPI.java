package com.laptrinhjavaweb.api.web;

import java.io.File;
import java.io.IOException;
import java.util.Collections;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.laptrinhjavaweb.dto.UserDTO;
import com.laptrinhjavaweb.service.IProfileNewsService;
import com.laptrinhjavaweb.service.IUserService;
import com.laptrinhjavaweb.service.impl.CloudinaryService;

import jakarta.servlet.http.HttpServletRequest;

@RestController
public class ProfileAPI {

    private static final Set<String> ALLOWED_EXTENSIONS = Set.of(".jpg", ".jpeg", ".png", ".gif", ".webp");

    @Autowired
    private IUserService userService;

    @Autowired
    private IProfileNewsService profileNewsService;

    @Autowired
    private CloudinaryService cloudinaryService;

    @PostMapping("/api/profile/saved/{newsId}")
    public ResponseEntity<Map<String, Boolean>> toggleSave(@PathVariable("newsId") Long newsId) {
        String username = getCurrentUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        boolean saved = profileNewsService.toggleSave(username, newsId);
        return ResponseEntity.ok(Collections.singletonMap("saved", saved));
    }

    @PutMapping("/api/profile/info")
    public ResponseEntity<?> updateInfo(@RequestBody UserDTO dto) {
        String username = getCurrentUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        try {
            return ResponseEntity.ok(userService.updateProfile(username, dto));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/api/profile/password")
    public ResponseEntity<String> changePassword(@RequestBody Map<String, String> body) {
        String username = getCurrentUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        try {
            userService.changePassword(
                    username,
                    body.get("oldPassword"),
                    body.get("newPassword"),
                    body.get("confirmPassword")
            );
            return ResponseEntity.ok().build();
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/api/profile/avatar")
    public ResponseEntity<Map<String, String>> uploadAvatar(@RequestParam("file") MultipartFile file,
                                                            HttpServletRequest request) {
        String username = getCurrentUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        if (file == null || file.isEmpty()) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", "File trống!"));
        }
        String originalName = file.getOriginalFilename();
        String ext = "";
        if (originalName != null && originalName.contains(".")) {
            ext = originalName.substring(originalName.lastIndexOf(".")).toLowerCase();
        }
        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Chỉ hỗ trợ ảnh jpg, png, gif, webp!"));
        }

        try {
            String avatarUrl;
            if (cloudinaryService.isConfigured()) {
                avatarUrl = cloudinaryService.upload(file, "image", "vnnews/avatars");
            } else {
                String uploadPath = request.getServletContext().getRealPath("/template/upload");
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                String savedFileName = "avatar_" + UUID.randomUUID() + ext;
                file.transferTo(new File(uploadDir, savedFileName));
                avatarUrl = request.getContextPath() + "/template/upload/" + savedFileName;
            }
            userService.updateAvatar(username, avatarUrl);
            return ResponseEntity.ok(Collections.singletonMap("url", avatarUrl));
        } catch (IOException e) {
            return ResponseEntity.internalServerError()
                    .body(Collections.singletonMap("error", "Lỗi lưu ảnh: " + e.getMessage()));
        }
    }

    private String getCurrentUsername() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal())) {
            return null;
        }
        return auth.getName();
    }
}

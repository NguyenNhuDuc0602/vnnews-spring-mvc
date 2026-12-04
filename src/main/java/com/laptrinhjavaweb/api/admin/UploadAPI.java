package com.laptrinhjavaweb.api.admin;

import java.io.File;
import java.io.IOException;
import java.util.Collections;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.laptrinhjavaweb.service.impl.CloudinaryService;

import jakarta.servlet.http.HttpServletRequest;

@RestController
public class UploadAPI {

    private static final Set<String> ALLOWED_IMAGE_EXTENSIONS = Set.of(".jpg", ".jpeg", ".png", ".gif", ".webp");
    private static final Set<String> ALLOWED_VIDEO_EXTENSIONS = Set.of(".mp4", ".webm", ".ogg");

    @Autowired
    private CloudinaryService cloudinaryService;

    @PostMapping("/api/upload")
    public ResponseEntity<Map<String, String>> uploadImage(@RequestParam("file") MultipartFile file,
                                                           HttpServletRequest request) {
        return handleUpload(file, ALLOWED_IMAGE_EXTENSIONS,
                "Chỉ hỗ trợ ảnh jpg, png, gif, webp!", "image", "vnnews/images", request);
    }

    @PostMapping("/api/upload/video")
    public ResponseEntity<Map<String, String>> uploadVideo(@RequestParam("file") MultipartFile file,
                                                           HttpServletRequest request) {
        return handleUpload(file, ALLOWED_VIDEO_EXTENSIONS,
                "Chỉ hỗ trợ video mp4, webm, ogg!", "video", "vnnews/videos", request);
    }

    private ResponseEntity<Map<String, String>> handleUpload(MultipartFile file,
                                                             Set<String> allowedExtensions,
                                                             String invalidTypeMessage,
                                                             String resourceType,
                                                             String cloudinaryFolder,
                                                             HttpServletRequest request) {
        if (file == null || file.isEmpty()) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", "File trống!"));
        }
        String originalName = file.getOriginalFilename();
        String ext = "";
        if (originalName != null && originalName.contains(".")) {
            ext = originalName.substring(originalName.lastIndexOf(".")).toLowerCase();
        }
        if (!allowedExtensions.contains(ext)) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", invalidTypeMessage));
        }

        try {
            if (cloudinaryService.isConfigured()) {
                String secureUrl = cloudinaryService.upload(file, resourceType, cloudinaryFolder);
                return ResponseEntity.ok(Collections.singletonMap("url", secureUrl));
            }

            String uploadPath = request.getServletContext().getRealPath("/template/upload");
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            String savedFileName = UUID.randomUUID().toString() + ext;
            File destination = new File(uploadDir, savedFileName);
            file.transferTo(destination);
            String fileUrl = request.getContextPath() + "/template/upload/" + savedFileName;
            return ResponseEntity.ok(Collections.singletonMap("url", fileUrl));
        } catch (IOException e) {
            return ResponseEntity.internalServerError()
                    .body(Collections.singletonMap("error", "Lỗi lưu file: " + e.getMessage()));
        }
    }
}

package com.laptrinhjavaweb.api.web;

import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import com.laptrinhjavaweb.dto.ShortVideoCommentDTO;
import com.laptrinhjavaweb.service.IShortVideoService;
import com.laptrinhjavaweb.service.impl.ShortVideoRealtimeService;

@RestController
public class ShortVideoWebAPI {

    @Autowired
    private IShortVideoService shortVideoService;

    @Autowired
    private ShortVideoRealtimeService realtimeService;

    @GetMapping(value = "/api/vnews-go/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter stream() {
        return realtimeService.subscribe();
    }

    @PostMapping("/api/vnews-go/{id}/like")
    public ResponseEntity<?> toggleLike(@PathVariable("id") long id) {
        String username = getAuthenticatedUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Vui lòng đăng nhập để thả tim!");
        }
        try {
            return ResponseEntity.ok(shortVideoService.toggleLike(id, username));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/api/vnews-go/{id}/share")
    public ResponseEntity<?> share(@PathVariable("id") long id) {
        try {
            return ResponseEntity.ok(shortVideoService.incrementShare(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/api/vnews-go/{id}/comments")
    public List<ShortVideoCommentDTO> getComments(@PathVariable("id") long id) {
        return shortVideoService.getComments(id);
    }

    @PostMapping("/api/vnews-go/{id}/comments")
    public ResponseEntity<?> addComment(@PathVariable("id") long id,
                                        @RequestBody Map<String, Object> body) {
        String username = getAuthenticatedUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Vui lòng đăng nhập để bình luận!");
        }
        try {
            String content = body != null && body.get("content") != null ? body.get("content").toString() : null;
            Long parentId = null;
            if (body != null && body.get("parentId") != null && !body.get("parentId").toString().isEmpty()) {
                parentId = Long.parseLong(body.get("parentId").toString());
            }
            return ResponseEntity.ok(shortVideoService.addComment(id, username, content, parentId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/api/vnews-go/comments/{commentId}")
    public ResponseEntity<?> editComment(@PathVariable("commentId") long commentId,
                                         @RequestBody Map<String, String> body) {
        String username = getAuthenticatedUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Vui lòng đăng nhập!");
        }
        try {
            String content = body != null ? body.get("content") : null;
            return ResponseEntity.ok(shortVideoService.editComment(commentId, username, isAdmin(), content));
        } catch (AccessDeniedException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(e.getMessage());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @DeleteMapping("/api/vnews-go/comments/{commentId}")
    public ResponseEntity<?> deleteComment(@PathVariable("commentId") long commentId) {
        String username = getAuthenticatedUsername();
        if (username == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Vui lòng đăng nhập!");
        }
        try {
            return ResponseEntity.ok(shortVideoService.deleteComment(commentId, username, isAdmin()));
        } catch (AccessDeniedException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(e.getMessage());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    private String getAuthenticatedUsername() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal())) {
            return null;
        }
        return auth.getName();
    }

    private boolean isAdmin() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        return auth != null && auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }
}

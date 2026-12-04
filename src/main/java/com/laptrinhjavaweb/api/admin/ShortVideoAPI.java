package com.laptrinhjavaweb.api.admin;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.laptrinhjavaweb.dto.ShortVideoDTO;
import com.laptrinhjavaweb.service.IShortVideoService;

@RestController
public class ShortVideoAPI {

    @Autowired
    private IShortVideoService shortVideoService;

    @PostMapping("/api/short-video")
    public ResponseEntity<?> create(@RequestBody ShortVideoDTO dto) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            return ResponseEntity.ok(shortVideoService.save(dto, getUsername(auth), isAdmin(auth)));
        } catch (AccessDeniedException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(e.getMessage());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/api/short-video")
    public ResponseEntity<?> update(@RequestBody ShortVideoDTO dto) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            return ResponseEntity.ok(shortVideoService.save(dto, getUsername(auth), isAdmin(auth)));
        } catch (AccessDeniedException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(e.getMessage());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/api/short-video/status")
    public ResponseEntity<?> updateStatus(@RequestBody ShortVideoDTO dto) {
        if (dto.getId() == null || dto.getStatus() == null) {
            return ResponseEntity.badRequest().build();
        }
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            return ResponseEntity.ok(shortVideoService.updateStatus(
                    dto.getId(), dto.getStatus(), getUsername(auth), isAdmin(auth)));
        } catch (AccessDeniedException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(e.getMessage());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @DeleteMapping("/api/short-video")
    public ResponseEntity<?> delete(@RequestBody long[] ids) {
        try {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            shortVideoService.delete(ids, getUsername(auth), isAdmin(auth));
            return ResponseEntity.ok().build();
        } catch (AccessDeniedException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(e.getMessage());
        }
    }

    private String getUsername(Authentication auth) {
        return auth != null ? auth.getName() : null;
    }

    private boolean isAdmin(Authentication auth) {
        return auth != null && auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }
}

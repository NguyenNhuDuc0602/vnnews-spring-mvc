package com.laptrinhjavaweb.dto;

import java.util.ArrayList;
import java.util.List;

public class ShortVideoCommentDTO {
    private Long id;
    private Long shortVideoId;
    private Long parentId;
    private String content;
    private String fullName;
    private String userName;
    private String createdAt;
    private boolean edited;
    private List<ShortVideoCommentDTO> replies = new ArrayList<>();

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getShortVideoId() {
        return shortVideoId;
    }

    public void setShortVideoId(Long shortVideoId) {
        this.shortVideoId = shortVideoId;
    }

    public Long getParentId() {
        return parentId;
    }

    public void setParentId(Long parentId) {
        this.parentId = parentId;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public boolean isEdited() {
        return edited;
    }

    public void setEdited(boolean edited) {
        this.edited = edited;
    }

    public List<ShortVideoCommentDTO> getReplies() {
        return replies;
    }

    public void setReplies(List<ShortVideoCommentDTO> replies) {
        this.replies = replies;
    }
}

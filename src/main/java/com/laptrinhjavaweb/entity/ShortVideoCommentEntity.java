package com.laptrinhjavaweb.entity;

import java.util.ArrayList;
import java.util.List;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

@Entity
@Table(name = "short_video_comment")
public class ShortVideoCommentEntity extends BaseEntity {

    @Column(name = "content", columnDefinition = "NVARCHAR(MAX)", nullable = false)
    private String content;

    @Column(name = "edited")
    private Boolean edited = false;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "short_video_id", nullable = false)
    private ShortVideoEntity shortVideo;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private ShortVideoCommentEntity parent;

    @OneToMany(mappedBy = "parent", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("createdDate ASC")
    private List<ShortVideoCommentEntity> replies = new ArrayList<>();

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public Boolean getEdited() {
        return edited;
    }

    public void setEdited(Boolean edited) {
        this.edited = edited;
    }

    public ShortVideoEntity getShortVideo() {
        return shortVideo;
    }

    public void setShortVideo(ShortVideoEntity shortVideo) {
        this.shortVideo = shortVideo;
    }

    public UserEntity getUser() {
        return user;
    }

    public void setUser(UserEntity user) {
        this.user = user;
    }

    public ShortVideoCommentEntity getParent() {
        return parent;
    }

    public void setParent(ShortVideoCommentEntity parent) {
        this.parent = parent;
    }

    public List<ShortVideoCommentEntity> getReplies() {
        return replies;
    }

    public void setReplies(List<ShortVideoCommentEntity> replies) {
        this.replies = replies;
    }
}

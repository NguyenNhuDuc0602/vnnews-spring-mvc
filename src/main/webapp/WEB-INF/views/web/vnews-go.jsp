<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>VNNews GO - Short Video Tin Tức</title>
    <link href="<c:url value='/template/web/vendor/bootstrap/css/bootstrap.min.css'/>" rel="stylesheet">
    <style>
        * { box-sizing: border-box; }
        html, body {
            margin: 0;
            padding: 0;
            height: 100%;
            background: #0a0a0a;
            color: #fff;
            overflow: hidden;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
        }
        .go-layout {
            display: flex;
            height: 100vh;
            width: 100vw;
        }
        /* Sidebar trái giống VnE-GO */
        .go-sidebar {
            width: 240px;
            flex-shrink: 0;
            background: #121212;
            border-right: 1px solid #242424;
            display: flex;
            flex-direction: column;
            padding: 18px 14px;
            overflow-y: auto;
        }
        .go-back {
            color: #aaa;
            font-size: 0.85rem;
            text-decoration: none;
            margin-bottom: 14px;
            display: inline-flex;
            align-items: center;
        }
        .go-back:hover { color: #fff; text-decoration: none; }
        .go-brand {
            font-size: 1.45rem;
            font-weight: 800;
            letter-spacing: 0.5px;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .go-search-form {
            margin-bottom: 16px;
        }
        .go-search-input {
            background: #1f1f23;
            border: 1px solid #333;
            color: #fff;
            font-size: 0.85rem;
        }
        .go-search-input:focus {
            background: #27272a;
            border-color: #6366f1;
            color: #fff;
            box-shadow: none;
        }
        .go-search-input::placeholder { color: #888; }
        .go-badge {
            background: linear-gradient(135deg, #e11d48, #6366f1);
            color: #fff;
            padding: 2px 8px;
            border-radius: 6px;
            font-size: 0.95rem;
        }
        .go-section-title {
            font-size: 0.78rem;
            text-transform: uppercase;
            color: #777;
            letter-spacing: 0.8px;
            margin: 8px 8px 6px;
        }
        .go-cat-list {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 4px 0;
        }
        .go-cat-link {
            display: flex;
            align-items: center;
            padding: 8px 12px;
            border-radius: 8px;
            color: #ccc;
            font-size: 0.92rem;
            text-decoration: none;
            transition: background 0.15s, color 0.15s;
        }
        .go-cat-link:hover {
            background: #1f1f1f;
            color: #fff;
            text-decoration: none;
        }
        .go-cat-link.active {
            background: #27272a;
            color: #fff;
            font-weight: 600;
        }

        /* Vùng feed cuộn dọc kiểu Reels / Shorts */
        .go-feed-wrapper {
            flex: 1;
            position: relative;
            display: flex;
            justify-content: center;
            align-items: center;
            background: #0a0a0a;
        }
        .go-feed {
            width: 100%;
            height: 100vh;
            overflow-y: scroll;
            scroll-snap-type: y mandatory;
            scroll-behavior: smooth;
            scrollbar-width: none;
        }
        .go-feed::-webkit-scrollbar { display: none; }

        .go-slide {
            height: 100vh;
            width: 100%;
            scroll-snap-align: start;
            scroll-snap-stop: always;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 12px 0;
        }
        .go-card-row {
            display: flex;
            align-items: flex-end;
            gap: 16px;
            height: calc(100vh - 24px);
        }
        .go-player-card {
            position: relative;
            width: clamp(440px, 54vh, 600px);
            max-width: calc(100vw - 90px);
            height: 100%;
            background: #18181b;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.7);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .go-player-card video,
        .go-player-card iframe {
            width: 100%;
            height: 100%;
            border: 0;
            object-fit: cover;
            background: #000;
        }
        .go-top-controls {
            position: absolute;
            top: 12px;
            left: 12px;
            right: 12px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            z-index: 5;
            pointer-events: none;
        }
        .go-pill-btn {
            pointer-events: auto;
            background: rgba(0, 0, 0, 0.58);
            color: #fff;
            border: 1px solid rgba(255,255,255,0.18);
            border-radius: 20px;
            padding: 5px 12px;
            font-size: 0.8rem;
            cursor: pointer;
        }
        .go-pill-btn:hover { background: rgba(0, 0, 0, 0.82); }
        .go-wm {
            background: rgba(0, 0, 0, 0.45);
            padding: 3px 9px;
            border-radius: 6px;
            font-size: 0.75rem;
            font-weight: 700;
            letter-spacing: 0.5px;
        }
        .go-overlay {
            position: absolute;
            left: 0;
            right: 0;
            bottom: 0;
            padding: 48px 16px 16px;
            background: linear-gradient(transparent, rgba(0, 0, 0, 0.88) 55%);
            z-index: 4;
            pointer-events: none;
        }
        .go-overlay a { pointer-events: auto; }
        .go-title {
            font-size: 1rem;
            font-weight: 700;
            line-height: 1.35;
            margin: 6px 0;
            color: #fff;
        }
        .go-desc {
            font-size: 0.82rem;
            color: #d4d4d8;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            margin-bottom: 8px;
        }
        .go-meta {
            font-size: 0.76rem;
            color: #a1a1aa;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        /* Thanh nút hành động bên phải card */
        .go-actions {
            display: flex;
            flex-direction: column;
            gap: 14px;
            padding-bottom: 12px;
        }
        .go-action-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 3px;
        }
        .go-action-count {
            font-size: 0.76rem;
            color: #d4d4d8;
            font-weight: 600;
        }
        .go-action-btn {
            width: 44px;
            height: 44px;
            border-radius: 50%;
            background: #27272a;
            border: 1px solid #3f3f46;
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.15rem;
            cursor: pointer;
            text-decoration: none;
            transition: background 0.15s, transform 0.15s, border-color 0.15s;
        }
        .go-action-btn:hover {
            background: #3f3f46;
            color: #fff;
            text-decoration: none;
            transform: scale(1.06);
        }
        .go-action-btn.liked {
            background: #e11d48;
            border-color: #fb7185;
            color: #fff;
        }

        /* Drawer bình luận realtime */
        .go-comment-drawer {
            position: fixed;
            top: 0;
            right: -380px;
            width: 360px;
            max-width: 100vw;
            height: 100vh;
            background: #18181b;
            border-left: 1px solid #27272a;
            z-index: 50;
            display: flex;
            flex-direction: column;
            transition: right 0.25s ease;
            box-shadow: -8px 0 30px rgba(0, 0, 0, 0.6);
        }
        .go-comment-drawer.open { right: 0; }
        .go-drawer-header {
            padding: 14px 16px;
            border-bottom: 1px solid #27272a;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .go-drawer-body {
            flex: 1;
            overflow-y: auto;
            padding: 14px 16px;
        }
        .go-cmt-item {
            padding: 10px 12px;
            background: #27272a;
            border-radius: 10px;
            margin-bottom: 10px;
        }
        .go-drawer-footer {
            padding: 12px 16px;
            border-top: 1px solid #27272a;
            background: #121212;
        }

        /* Nút lên / xuống bên phải màn hình */
        .go-nav-arrows {
            position: fixed;
            right: 28px;
            top: 50%;
            transform: translateY(-50%);
            display: flex;
            flex-direction: column;
            gap: 10px;
            z-index: 20;
        }
        .go-nav-btn {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: #27272a;
            border: 1px solid #3f3f46;
            color: #fff;
            font-size: 1rem;
            cursor: pointer;
        }
        .go-nav-btn:hover { background: #3f3f46; }

        @media (max-width: 768px) {
            .go-layout { flex-direction: column; }
            .go-sidebar {
                width: 100%;
                height: auto;
                flex-direction: row;
                align-items: center;
                padding: 8px 12px;
                overflow-x: auto;
                white-space: nowrap;
                border-right: 0;
                border-bottom: 1px solid #242424;
            }
            .go-brand { margin-bottom: 0; margin-right: 12px; font-size: 1.1rem; }
            .go-search-form { margin-bottom: 0; margin-right: 10px; min-width: 170px; }
            .go-back { margin-bottom: 0; margin-right: 12px; }
            .go-section-title { display: none; }
            .go-cat-list { flex-direction: row; flex: none; padding: 0; }
            .go-cat-link { display: inline-block; margin-bottom: 0; margin-right: 4px; padding: 4px 10px; }
            .go-slide { height: calc(100vh - 54px); padding: 8px 6px; }
            .go-card-row { height: calc(100vh - 70px); gap: 8px; width: 100%; justify-content: center; }
            .go-player-card { width: calc(100vw - 68px); max-width: 440px; }
            .go-action-btn { width: 38px; height: 38px; font-size: 1rem; }
            .go-nav-arrows { display: none; }
        }
    </style>
</head>
<body>

<div class="go-layout">
    <!-- Sidebar trái -->
    <aside class="go-sidebar">
        <a href="<c:url value='/trang-chu'/>" class="go-back">&larr; VNNews</a>
        <div class="go-brand">
            <span>VNNews</span>
            <span class="go-badge">GO</span>
        </div>

        <form class="go-search-form" action="<c:url value='/vnews-go'/>" method="get">
            <c:if test="${not empty currentCategory}">
                <input type="hidden" name="category" value="${currentCategory}"/>
            </c:if>
            <div class="input-group input-group-sm">
                <input type="search" name="keyword" class="form-control go-search-input"
                       value="<c:out value='${keyword}'/>" placeholder="Tìm kiếm video..." aria-label="Tìm kiếm video"/>
                <div class="input-group-append">
                    <button class="btn btn-secondary" type="submit" title="Tìm">&#128269;</button>
                </div>
            </div>
            <c:if test="${not empty keyword}">
                <a href="<c:url value='/vnews-go${not empty currentCategory ? "?category=".concat(currentCategory) : ""}'/>"
                   class="d-inline-block mt-1 text-warning small">&times; Xóa từ khóa</a>
            </c:if>
        </form>

        <div class="go-section-title">Chuyên mục Shorts</div>
        <div class="go-cat-list">
            <a href="<c:url value='/vnews-go'/>"
               class="go-cat-link ${empty currentCategory ? 'active' : ''}">
                &#9654; Tất cả video
            </a>
            <c:forEach var="cat" items="${categories}">
                <a href="<c:url value='/vnews-go?category=${cat.key}'/>"
                   class="go-cat-link ${currentCategory == cat.key ? 'active' : ''}">
                    ${cat.value}
                </a>
            </c:forEach>
        </div>
    </aside>

    <!-- Feed video dọc -->
    <main class="go-feed-wrapper">
        <c:if test="${empty videos}">
            <div class="text-center p-4">
                <h5 class="text-light mb-2">Chưa có video nào trong chuyên mục này</h5>
                <p class="text-muted small mb-3">Admin / Editor có thể thêm video khi đăng hoặc sửa bài viết.</p>
                <a href="<c:url value='/vnews-go'/>" class="btn btn-sm btn-outline-light">Xem tất cả video</a>
            </div>
        </c:if>

        <c:if test="${not empty videos}">
            <div class="go-feed" id="goFeed">
                <c:forEach var="item" items="${videos}" varStatus="loop">
                    <c:url var="shareUrl" value="/vnews-go${not empty item.categoryCode ? '?category='.concat(item.categoryCode) : ''}"/>
                    <section class="go-slide" data-index="${loop.index}" data-video-url="<c:out value='${item.videoUrl}'/>">
                        <div class="go-card-row">
                            <div class="go-player-card">
                                <div class="go-top-controls">
                                    <button type="button" class="go-pill-btn btn-mute-toggle" style="display:none;">
                                        🔇 Bật tiếng
                                    </button>
                                    <span class="go-wm">VNNews GO</span>
                                </div>

                                <div class="go-media-slot w-100 h-100"></div>

                                <div class="go-overlay">
                                    <c:if test="${not empty item.categoryName}">
                                        <span class="badge badge-danger mb-1">${item.categoryName}</span>
                                    </c:if>
                                    <div class="go-title">${item.title}</div>
                                    <div class="go-desc">${item.description}</div>
                                    <div class="go-meta">
                                        <span>${item.authorName != null ? item.authorName : 'VNNews GO'}</span>
                                        <span>${item.viewCount != null ? item.viewCount : 0} lượt xem</span>
                                    </div>
                                </div>
                            </div>

                            <div class="go-actions">
                                <div class="go-action-item">
                                    <button type="button"
                                            class="go-action-btn btn-like-short ${item.liked ? 'liked' : ''}"
                                            data-id="${item.id}" title="Thả tim">
                                        &#10084;
                                    </button>
                                    <span class="go-action-count" id="like-count-${item.id}">${item.likeCount != null ? item.likeCount : 0}</span>
                                </div>
                                <div class="go-action-item">
                                    <button type="button"
                                            class="go-action-btn btn-open-comments"
                                            data-id="${item.id}" data-title="<c:out value='${item.title}'/>"
                                            title="Bình luận">
                                        &#128172;
                                    </button>
                                    <span class="go-action-count" id="comment-count-${item.id}">${item.commentCount != null ? item.commentCount : 0}</span>
                                </div>
                                <div class="go-action-item">
                                    <button type="button" class="go-action-btn btn-share-short"
                                            data-id="${item.id}"
                                            data-share-url="${pageContext.request.scheme}://${pageContext.request.serverName}:${pageContext.request.serverPort}${shareUrl}"
                                            title="Chia sẻ">
                                        &#8599;
                                    </button>
                                    <span class="go-action-count" id="share-count-${item.id}">${item.shareCount != null ? item.shareCount : 0}</span>
                                </div>
                            </div>
                        </div>
                    </section>
                </c:forEach>
            </div>

            <div class="go-nav-arrows">
                <button type="button" class="go-nav-btn" id="btnPrevShort" title="Video trước (▲)">&#9650;</button>
                <button type="button" class="go-nav-btn" id="btnNextShort" title="Video tiếp theo (▼)">&#9660;</button>
            </div>
        </c:if>
    </main>
</div>

<!-- Drawer bình luận realtime -->
<div class="go-comment-drawer" id="goCommentDrawer">
    <div class="go-drawer-header">
        <div>
            <div class="font-weight-bold small">Bình luận</div>
            <div class="text-muted" id="drawerVideoTitle" style="font-size: 0.78rem; max-width: 260px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;"></div>
        </div>
        <button type="button" class="btn btn-link text-light p-0" id="btnCloseDrawer" style="font-size: 1.2rem; text-decoration: none;">&times;</button>
    </div>
    <div class="go-drawer-body" id="drawerCommentList">
        <div class="text-muted small text-center mt-4">Đang tải bình luận...</div>
    </div>
    <div class="go-drawer-footer">
        <security:authorize access="isAnonymous()">
            <div class="text-center small text-muted">
                Vui lòng <a href="<c:url value='/dang-nhap'/>" class="text-warning font-weight-bold">đăng nhập</a> để bình luận.
            </div>
        </security:authorize>
        <security:authorize access="isAuthenticated()">
            <div id="replyingBanner" class="small text-info mb-2 d-flex justify-content-between align-items-center" style="display:none !important;">
                <span id="replyingText"></span>
                <button type="button" id="btnCancelReply" class="btn btn-link btn-sm text-warning p-0" style="text-decoration:none;">&times; Hủy</button>
            </div>
            <form id="drawerCommentForm" class="d-flex gap-2">
                <input type="text" id="drawerCommentInput" class="form-control form-control-sm go-search-input mr-2"
                       placeholder="Viết bình luận..." autocomplete="off" required/>
                <button type="submit" class="btn btn-danger btn-sm text-nowrap">Gửi</button>
            </form>
        </security:authorize>
    </div>
</div>

<security:authorize access="isAuthenticated()">
    <security:authentication property="principal.username" var="goCurrentUsername"/>
</security:authorize>
<security:authorize access="hasRole('ADMIN')" var="goIsAdmin"/>

<script>
document.addEventListener('DOMContentLoaded', function () {
    var apiBase = '<c:url value="/api/vnews-go"/>';
    var loginUrl = '<c:url value="/dang-nhap"/>';
    var currentUsername = '${goCurrentUsername}';
    var isAdminUser = ${goIsAdmin == true ? 'true' : 'false'};
    var feed = document.getElementById('goFeed');
    var slides = Array.prototype.slice.call(document.querySelectorAll('.go-slide'));
    if (!feed || slides.length === 0) return;

    var globalMuted = true;

    function getYoutubeId(url) {
        var match = url.match(/(?:youtube\.com\/(?:watch\?v=|shorts\/|embed\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/);
        return match ? match[1] : null;
    }

    // Khởi tạo player cho từng slide
    slides.forEach(function (slide) {
        var url = (slide.getAttribute('data-video-url') || '').trim();
        var slot = slide.querySelector('.go-media-slot');
        var muteBtn = slide.querySelector('.btn-mute-toggle');
        if (!url || !slot) return;

        var ytId = getYoutubeId(url);
        if (ytId) {
            var iframe = document.createElement('iframe');
            iframe.setAttribute('allow', 'autoplay; encrypted-media; picture-in-picture');
            iframe.setAttribute('allowfullscreen', 'true');
            iframe.setAttribute('data-yt-src', 'https://www.youtube.com/embed/' + ytId + '?autoplay=1&mute=1&loop=1&playlist=' + ytId + '&rel=0');
            slot.appendChild(iframe);
        } else {
            var video = document.createElement('video');
            video.src = url;
            video.loop = true;
            video.muted = globalMuted;
            video.playsInline = true;
            video.controls = true;
            slot.appendChild(video);

            if (muteBtn) {
                muteBtn.style.display = 'inline-block';
                muteBtn.addEventListener('click', function () {
                    globalMuted = !globalMuted;
                    document.querySelectorAll('.go-slide video').forEach(function (v) { v.muted = globalMuted; });
                    document.querySelectorAll('.btn-mute-toggle').forEach(function (b) {
                        b.textContent = globalMuted ? '🔇 Bật tiếng' : '🔊 Đang bật tiếng';
                    });
                });
            }
        }
    });

    // Tự động phát video đang nằm giữa màn hình, dừng video khác
    var observer = new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
            var slide = entry.target;
            var video = slide.querySelector('video');
            var iframe = slide.querySelector('iframe');
            if (entry.isIntersecting && entry.intersectionRatio >= 0.6) {
                if (video) {
                    video.muted = globalMuted;
                    video.play().catch(function () {});
                }
                if (iframe && !iframe.src) {
                    iframe.src = iframe.getAttribute('data-yt-src');
                }
            } else {
                if (video) {
                    video.pause();
                }
                if (iframe && iframe.src) {
                    iframe.removeAttribute('src');
                }
            }
        });
    }, { root: feed, threshold: 0.6 });

    slides.forEach(function (s) { observer.observe(s); });

    function getCurrentIndex() {
        var top = feed.scrollTop;
        var h = feed.clientHeight || 1;
        return Math.round(top / h);
    }

    function goToSlide(idx) {
        if (idx < 0 || idx >= slides.length) return;
        slides[idx].scrollIntoView({ behavior: 'smooth' });
    }

    var prevBtn = document.getElementById('btnPrevShort');
    var nextBtn = document.getElementById('btnNextShort');
    if (prevBtn) prevBtn.addEventListener('click', function () { goToSlide(getCurrentIndex() - 1); });
    if (nextBtn) nextBtn.addEventListener('click', function () { goToSlide(getCurrentIndex() + 1); });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowDown') { e.preventDefault(); goToSlide(getCurrentIndex() + 1); }
        if (e.key === 'ArrowUp') { e.preventDefault(); goToSlide(getCurrentIndex() - 1); }
    });

    document.querySelectorAll('.btn-like-short').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var id = this.getAttribute('data-id');
            var self = this;
            fetch(apiBase + '/' + id + '/like', { method: 'POST' })
                .then(function (res) {
                    if (res.status === 401) {
                        if (confirm('Bạn cần đăng nhập để thả tim. Chuyển đến trang đăng nhập?')) {
                            window.location.href = loginUrl;
                        }
                        return null;
                    }
                    return res.json();
                })
                .then(function (data) {
                    if (!data) return;
                    self.classList.toggle('liked', !!data.liked);
                    var el = document.getElementById('like-count-' + id);
                    if (el) el.textContent = data.likeCount;
                });
        });
    });

    document.querySelectorAll('.btn-share-short').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var id = this.getAttribute('data-id');
            var link = this.getAttribute('data-share-url');
            if (navigator.clipboard && link) {
                navigator.clipboard.writeText(link).catch(function () {});
            }
            fetch(apiBase + '/' + id + '/share', { method: 'POST' })
                .then(function (res) { return res.json(); })
                .then(function (data) {
                    var el = document.getElementById('share-count-' + id);
                    if (el && data) el.textContent = data.shareCount;
                    alert('Đã sao chép link chia sẻ!');
                });
        });
    });

    // Drawer bình luận + SSE realtime
    var drawer = document.getElementById('goCommentDrawer');
    var drawerTitle = document.getElementById('drawerVideoTitle');
    var drawerList = document.getElementById('drawerCommentList');
    var closeDrawerBtn = document.getElementById('btnCloseDrawer');
    var commentForm = document.getElementById('drawerCommentForm');
    var commentInput = document.getElementById('drawerCommentInput');
    var replyingBanner = document.getElementById('replyingBanner');
    var replyingText = document.getElementById('replyingText');
    var cancelReplyBtn = document.getElementById('btnCancelReply');
    var activeVideoId = null;
    var replyParentId = null;

    function clearReplyTarget() {
        replyParentId = null;
        if (replyingBanner) replyingBanner.setAttribute('style', 'display:none !important;');
        if (commentInput) commentInput.placeholder = 'Viết bình luận...';
    }

    if (cancelReplyBtn) {
        cancelReplyBtn.addEventListener('click', clearReplyTarget);
    }

    function escapeHtml(str) {
        var d = document.createElement('div');
        d.textContent = str || '';
        return d.innerHTML;
    }

    function buildCommentElement(c, isReply) {
        var item = document.createElement('div');
        item.className = isReply ? 'go-cmt-item mt-2 ml-3' : 'go-cmt-item';
        if (isReply) item.style.background = '#202024';
        if (c.id) item.setAttribute('data-comment-id', c.id);

        var canModify = isAdminUser || (currentUsername && c.userName === currentUsername);
        var editedBadge = c.edited ? ' <span class="text-muted go-edited-tag" style="font-size:0.7rem;">(đã sửa)</span>' : '';

        var actionsHtml = '<div class="mt-1 d-flex align-items-center" style="gap:10px; font-size:0.74rem;">';
        if (currentUsername) {
            actionsHtml += '<a href="#" class="text-info btn-reply-cmt">Trả lời</a>';
        }
        if (canModify) {
            actionsHtml += '<a href="#" class="text-warning btn-edit-cmt">Sửa</a>';
            actionsHtml += '<a href="#" class="text-danger btn-delete-cmt">Xóa</a>';
        }
        actionsHtml += '</div>';

        item.innerHTML =
            '<div class="d-flex justify-content-between align-items-center mb-1">' +
                '<strong class="small text-white">' + escapeHtml(c.fullName || c.userName) + '</strong>' +
                '<span class="text-muted go-cmt-time" style="font-size:0.72rem;">' + escapeHtml(c.createdAt) + editedBadge + '</span>' +
            '</div>' +
            '<div class="small text-light go-cmt-text">' + escapeHtml(c.content) + '</div>' +
            actionsHtml +
            (isReply ? '' : '<div class="go-cmt-replies border-left border-secondary pl-2 mt-2"></div>');

        var replyBtn = item.querySelector('.btn-reply-cmt');
        if (replyBtn) {
            replyBtn.addEventListener('click', function (e) {
                e.preventDefault();
                replyParentId = c.parentId ? c.parentId : c.id;
                if (replyingText) replyingText.textContent = 'Đang trả lời ' + (c.fullName || c.userName);
                if (replyingBanner) replyingBanner.style.display = 'flex';
                if (commentInput) {
                    commentInput.placeholder = 'Trả lời ' + (c.fullName || c.userName) + '...';
                    commentInput.focus();
                }
            });
        }

        var editBtn = item.querySelector('.btn-edit-cmt');
        if (editBtn) {
            editBtn.addEventListener('click', function (e) {
                e.preventDefault();
                var textEl = item.querySelector('.go-cmt-text');
                if (!textEl || item.querySelector('.go-edit-box')) return;
                var oldText = textEl.textContent;
                var box = document.createElement('div');
                box.className = 'go-edit-box mt-1';
                box.innerHTML =
                    '<input type="text" class="form-control form-control-sm go-search-input mb-1 go-edit-input" value="' + escapeHtml(oldText) + '"/>' +
                    '<button type="button" class="btn btn-xs btn-success btn-sm mr-1 go-save-edit">Lưu</button>' +
                    '<button type="button" class="btn btn-xs btn-secondary btn-sm go-cancel-edit">Hủy</button>';
                textEl.style.display = 'none';
                textEl.parentNode.insertBefore(box, textEl.nextSibling);

                box.querySelector('.go-cancel-edit').addEventListener('click', function () {
                    box.remove();
                    textEl.style.display = '';
                });
                box.querySelector('.go-save-edit').addEventListener('click', function () {
                    var newText = box.querySelector('.go-edit-input').value.trim();
                    if (!newText) return;
                    fetch(apiBase + '/comments/' + c.id, {
                        method: 'PUT',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ content: newText })
                    }).then(function (res) { return res.ok ? res.json() : null; })
                      .then(function (data) {
                          box.remove();
                          textEl.style.display = '';
                          if (data && data.comment) updateCommentInDom(data.comment);
                      });
                });
            });
        }

        var delBtn = item.querySelector('.btn-delete-cmt');
        if (delBtn) {
            delBtn.addEventListener('click', function (e) {
                e.preventDefault();
                if (!confirm('Xóa bình luận này?')) return;
                fetch(apiBase + '/comments/' + c.id, { method: 'DELETE' })
                    .then(function (res) { return res.ok ? res.json() : null; })
                    .then(function (data) {
                        if (data) removeCommentFromDom(data.videoId, data.commentId, data.commentCount);
                    });
            });
        }

        return item;
    }

    function appendCommentItem(c) {
        if (!drawerList || !c) return;
        if (c.id && drawerList.querySelector('[data-comment-id="' + c.id + '"]')) {
            return;
        }
        var emptyMsg = drawerList.querySelector('.empty-cmt-msg');
        if (emptyMsg) emptyMsg.remove();

        if (c.parentId) {
            var parentEl = drawerList.querySelector('[data-comment-id="' + c.parentId + '"]');
            if (parentEl) {
                var repliesBox = parentEl.querySelector('.go-cmt-replies');
                if (repliesBox) {
                    repliesBox.appendChild(buildCommentElement(c, true));
                    return;
                }
            }
        }

        var el = buildCommentElement(c, false);
        drawerList.appendChild(el);
        if (c.replies && c.replies.length > 0) {
            var rBox = el.querySelector('.go-cmt-replies');
            c.replies.forEach(function (r) {
                if (rBox && !drawerList.querySelector('[data-comment-id="' + r.id + '"]')) {
                    rBox.appendChild(buildCommentElement(r, true));
                }
            });
        }
        drawerList.scrollTop = drawerList.scrollHeight;
    }

    function updateCommentInDom(c) {
        if (!drawerList || !c || !c.id) return;
        var el = drawerList.querySelector('[data-comment-id="' + c.id + '"]');
        if (!el) return;
        var textEl = el.querySelector('.go-cmt-text');
        if (textEl) textEl.textContent = c.content;
        var timeEl = el.querySelector('.go-cmt-time');
        if (timeEl && !timeEl.querySelector('.go-edited-tag')) {
            timeEl.innerHTML = escapeHtml(c.createdAt) + ' <span class="text-muted go-edited-tag" style="font-size:0.7rem;">(đã sửa)</span>';
        }
    }

    function removeCommentFromDom(videoId, commentId, commentCount) {
        var cmtEl = document.getElementById('comment-count-' + videoId);
        if (cmtEl && commentCount !== undefined) cmtEl.textContent = commentCount;
        if (drawerList && commentId) {
            var el = drawerList.querySelector('[data-comment-id="' + commentId + '"]');
            if (el) el.remove();
            if (drawerList.querySelectorAll('.go-cmt-item').length === 0) {
                drawerList.innerHTML = '<div class="text-muted small text-center mt-4 empty-cmt-msg">Chưa có bình luận nào. Hãy là người đầu tiên!</div>';
            }
        }
    }

    function openComments(videoId, title) {
        activeVideoId = String(videoId);
        clearReplyTarget();
        if (drawerTitle) drawerTitle.textContent = title || '';
        if (drawerList) drawerList.innerHTML = '<div class="text-muted small text-center mt-4">Đang tải bình luận...</div>';
        if (drawer) drawer.classList.add('open');

        fetch(apiBase + '/' + videoId + '/comments')
            .then(function (res) { return res.json(); })
            .then(function (list) {
                if (!drawerList) return;
                drawerList.innerHTML = '';
                if (!list || list.length === 0) {
                    drawerList.innerHTML = '<div class="text-muted small text-center mt-4 empty-cmt-msg">Chưa có bình luận nào. Hãy là người đầu tiên!</div>';
                } else {
                    list.forEach(appendCommentItem);
                }
            });
    }

    document.querySelectorAll('.btn-open-comments').forEach(function (btn) {
        btn.addEventListener('click', function () {
            openComments(this.getAttribute('data-id'), this.getAttribute('data-title'));
        });
    });

    if (closeDrawerBtn && drawer) {
        closeDrawerBtn.addEventListener('click', function () {
            drawer.classList.remove('open');
            activeVideoId = null;
            clearReplyTarget();
        });
    }

    if (commentForm && commentInput) {
        commentForm.addEventListener('submit', function (e) {
            e.preventDefault();
            if (!activeVideoId) return;
            var content = commentInput.value.trim();
            if (!content) return;
            var bodyPayload = { content: content };
            if (replyParentId) bodyPayload.parentId = replyParentId;
            commentInput.value = '';
            clearReplyTarget();

            fetch(apiBase + '/' + activeVideoId + '/comments', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(bodyPayload)
            }).then(function (res) {
                if (res.status === 401) {
                    window.location.href = loginUrl;
                    return null;
                }
                return res.ok ? res.json() : null;
            }).then(function (data) {
                if (!data) return;
                var cmtEl = document.getElementById('comment-count-' + data.videoId);
                if (cmtEl) cmtEl.textContent = data.commentCount;
                if (data.comment) appendCommentItem(data.comment);
            });
        });
    }

    // Kết nối SSE realtime (cập nhật tym, share, comment từ mọi tab/người dùng ngay lập tức)
    if (typeof EventSource !== 'undefined') {
        var evtSource = new EventSource(apiBase + '/stream');
        evtSource.addEventListener('stats', function (e) {
            try {
                var data = JSON.parse(e.data);
                var likeEl = document.getElementById('like-count-' + data.videoId);
                var shareEl = document.getElementById('share-count-' + data.videoId);
                var cmtEl = document.getElementById('comment-count-' + data.videoId);
                if (likeEl) likeEl.textContent = data.likeCount;
                if (shareEl) shareEl.textContent = data.shareCount;
                if (cmtEl) cmtEl.textContent = data.commentCount;
            } catch (err) {}
        });
        evtSource.addEventListener('comment', function (e) {
            try {
                var data = JSON.parse(e.data);
                var cmtEl = document.getElementById('comment-count-' + data.videoId);
                if (cmtEl) cmtEl.textContent = data.commentCount;
                if (drawer && drawer.classList.contains('open') && String(data.videoId) === activeVideoId && data.comment) {
                    appendCommentItem(data.comment);
                }
            } catch (err) {}
        });
        evtSource.addEventListener('comment_updated', function (e) {
            try {
                var data = JSON.parse(e.data);
                if (drawer && drawer.classList.contains('open') && String(data.videoId) === activeVideoId && data.comment) {
                    updateCommentInDom(data.comment);
                }
            } catch (err) {}
        });
        evtSource.addEventListener('comment_deleted', function (e) {
            try {
                var data = JSON.parse(e.data);
                if (drawer && drawer.classList.contains('open') && String(data.videoId) === activeVideoId) {
                    removeCommentFromDom(data.videoId, data.commentId, data.commentCount);
                } else {
                    var cmtEl = document.getElementById('comment-count-' + data.videoId);
                    if (cmtEl) cmtEl.textContent = data.commentCount;
                }
            } catch (err) {}
        });
    }
});
</script>
</body>
</html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${article.title} - VNNews</title>
</head>
<body>

<div class="container mt-4 mb-5">
    <div class="row">
        <!-- Cột trái: Nội dung chi tiết bài viết -->
        <div class="col-lg-8">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <nav aria-label="breadcrumb" class="flex-grow-1 mr-2">
                    <ol class="breadcrumb bg-light px-3 py-2 small mb-0">
                        <li class="breadcrumb-item"><a href="<c:url value='/trang-chu'/>">Trang chủ</a></li>
                        <c:if test="${not empty article.categoryName}">
                            <li class="breadcrumb-item">
                                <a href="<c:url value='/trang-chu?category=${article.categoryCode}'/>">${article.categoryName}</a>
                            </li>
                        </c:if>
                        <li class="breadcrumb-item active" aria-current="page">Chi tiết</li>
                    </ol>
                </nav>
                <security:authorize access="hasAnyRole('ADMIN', 'EDITOR')">
                    <a href="<c:url value='/quan-tri/trang-chu'/>" class="btn btn-sm btn-outline-dark text-nowrap">
                        &larr; Về Dashboard
                    </a>
                </security:authorize>
            </div>

            <h1 class="h2 font-weight-bold mb-2">${article.title}</h1>
            <div class="d-flex justify-content-between align-items-center text-muted small border-bottom pb-3 mb-3">
                <div>
                    <c:if test="${not empty article.authorName}">
                        Tác giả: <strong>${article.authorName}</strong> &middot;
                    </c:if>
                    <c:if test="${not empty article.publishedDate}">
                        Ngày đăng: <fmt:formatDate value="${article.publishedDate}" pattern="dd/MM/yyyy HH:mm"/> &middot;
                    </c:if>
                    Lượt xem: <strong>${article.viewCount != null ? article.viewCount : 0}</strong>
                </div>
                <security:authorize access="isAuthenticated()">
                    <button type="button" id="btnToggleSave"
                            class="btn btn-sm ${isSaved ? 'btn-warning text-dark' : 'btn-outline-secondary'}">
                        ${isSaved ? '★ Đã lưu' : '☆ Lưu tin'}
                    </button>
                </security:authorize>
            </div>

            <p class="lead font-weight-normal text-dark">${article.shortDescription}</p>

            <c:if test="${not empty article.thumbnail}">
                <div class="my-3 text-center">
                    <img src="${article.thumbnail}" class="img-fluid rounded" alt="${article.title}">
                </div>
            </c:if>

            <div class="article-content my-4" id="articleContentBody" style="line-height: 1.8; font-size: 1.05rem;">
                ${article.content}
            </div>

            <c:if test="${not empty article.videoUrl}">
                <div class="my-4" id="articleVideoContainer" data-video-url="<c:out value='${article.videoUrl}'/>"></div>
                <script>
                    (function () {
                        var box = document.getElementById('articleVideoContainer');
                        var contentEl = document.getElementById('articleContentBody');
                        if (!box) return;
                        var url = (box.getAttribute('data-video-url') || '').trim();
                        if (!url) return;

                        var match = url.match(/(?:youtube\.com\/(?:watch\?v=|shorts\/|embed\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/);
                        if (match) {
                            box.innerHTML = '<div class="embed-responsive embed-responsive-16by9 rounded shadow-sm">' +
                                '<iframe class="embed-responsive-item" src="https://www.youtube.com/embed/' + match[1] + '" allowfullscreen></iframe>' +
                                '</div>';
                        } else {
                            var video = document.createElement('video');
                            video.controls = true;
                            video.className = 'w-100 rounded shadow-sm';
                            video.style.maxHeight = '480px';
                            var source = document.createElement('source');
                            source.src = url;
                            video.appendChild(source);
                            box.appendChild(video);
                        }

                        // Chèn video vào giữa nội dung (sau đoạn đầu tiên / giữa bài) nếu bài có nhiều đoạn
                        if (contentEl) {
                            var blocks = contentEl.querySelectorAll(':scope > p, :scope > div, :scope > h2, :scope > h3, :scope > h4, :scope > ul, :scope > ol, :scope > blockquote');
                            if (blocks.length >= 2) {
                                var insertIndex = Math.max(0, Math.floor(blocks.length / 2) - 1);
                                var anchor = blocks[insertIndex];
                                anchor.parentNode.insertBefore(box, anchor.nextSibling);
                            }
                        }
                    })();
                </script>
            </c:if>

            <!-- Khu vực Bình luận -->
            <div class="mt-5 pt-4 border-top" id="comment-section">
                <h5 class="font-weight-bold mb-3">Bình luận (<span id="comment-count">${fn:length(comments)}</span>)</h5>

                <security:authorize access="isAnonymous()">
                    <div class="alert alert-light border">
                        Vui lòng <a href="<c:url value='/dang-nhap'/>" class="font-weight-bold">đăng nhập</a> để gửi bình luận.
                    </div>
                </security:authorize>

                <security:authorize access="isAuthenticated()">
                    <div class="card mb-4 bg-light border-0">
                        <div class="card-body">
                            <div class="form-group mb-2">
                                <textarea id="commentContent" class="form-control" rows="3" placeholder="Viết bình luận của bạn..."></textarea>
                            </div>
                            <div class="d-flex justify-content-between align-items-center">
                                <span id="commentError" class="text-danger small"></span>
                                <button type="button" id="btnSendComment" class="btn btn-primary btn-sm">Gửi bình luận</button>
                            </div>
                        </div>
                    </div>
                </security:authorize>

                <security:authorize access="isAuthenticated()">
                    <security:authentication property="principal.username" var="currentUsername"/>
                </security:authorize>
                <security:authorize access="hasRole('ADMIN')" var="isAdmin"/>

                <div id="comment-list">
                    <c:forEach var="cmt" items="${comments}">
                        <div class="media mb-3 pb-3 border-bottom comment-item" data-id="${cmt.id}">
                            <div class="media-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <strong><c:out value="${cmt.fullName}"/></strong>
                                    <div>
                                        <small class="text-muted mr-2 comment-time">
                                            <c:choose>
                                                <c:when test="${cmt.edited and not empty cmt.modifiedDate}">
                                                    <fmt:formatDate value="${cmt.modifiedDate}" pattern="dd/MM/yyyy HH:mm"/> (đã chỉnh sửa)
                                                </c:when>
                                                <c:when test="${not empty cmt.createdDate}">
                                                    <fmt:formatDate value="${cmt.createdDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                </c:when>
                                            </c:choose>
                                        </small>
                                        <c:if test="${not empty currentUsername and currentUsername == cmt.userName}">
                                            <button type="button" class="btn btn-link btn-sm p-0 mr-2 text-primary btn-edit-comment">Sửa</button>
                                        </c:if>
                                        <c:if test="${isAdmin or (not empty currentUsername and currentUsername == cmt.userName)}">
                                            <button type="button" class="btn btn-link btn-sm p-0 text-danger btn-delete-comment">Xóa</button>
                                        </c:if>
                                    </div>
                                </div>
                                <p class="mb-0 mt-1 comment-text"><c:out value="${cmt.content}"/></p>
                            </div>
                        </div>
                    </c:forEach>
                    <c:if test="${empty comments}">
                        <p id="no-comment-msg" class="text-muted small">Chưa có bình luận nào. Hãy là người đầu tiên bình luận!</p>
                    </c:if>
                </div>
            </div>

            <!-- Bài viết liên quan -->
            <c:if test="${not empty relatedNews}">
                <div class="mt-5 pt-3 border-top">
                    <h5 class="font-weight-bold mb-3">Tin cùng chuyên mục</h5>
                    <div class="row">
                        <c:forEach var="rel" items="${relatedNews}">
                            <c:url var="relUrl" value="${not empty rel.slug ? '/bai-viet/'.concat(rel.slug) : '/chi-tiet?id='.concat(rel.id)}"/>
                            <div class="col-md-6 mb-3">
                                <div class="card h-100 border-0 shadow-sm">
                                    <a href="${relUrl}">
                                        <img src="${not empty rel.thumbnail ? rel.thumbnail : 'https://placehold.co/400x220?text=News'}"
                                             class="card-img-top" style="height: 140px; object-fit: cover;" alt="${rel.title}">
                                    </a>
                                    <div class="card-body p-2">
                                        <a href="${relUrl}" class="text-dark font-weight-bold small">${rel.title}</a>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>
        </div>

        <!-- Cột phải: Tin đọc nhiều -->
        <div class="col-lg-4">
            <div class="card shadow-sm">
                <div class="card-header bg-dark text-white font-weight-bold">
                    Tin đọc nhiều
                </div>
                <ul class="list-group list-group-flush">
                    <c:forEach var="hot" items="${mostViewed}" varStatus="loop">
                        <c:url var="hotItemUrl" value="${not empty hot.slug ? '/bai-viet/'.concat(hot.slug) : '/chi-tiet?id='.concat(hot.id)}"/>
                        <li class="list-group-item">
                            <span class="badge badge-danger mr-2">${loop.index + 1}</span>
                            <a href="${hotItemUrl}" class="text-dark">${hot.title}</a>
                            <div class="small text-muted mt-1">
                                ${hot.viewCount != null ? hot.viewCount : 0} lượt xem
                            </div>
                        </li>
                    </c:forEach>
                </ul>
            </div>
        </div>
    </div>
</div>

<c:url var="commentAPI" value="/api/comment"/>
<c:url var="saveNewsAPI" value="/api/profile/saved/${article.id}"/>
<script>
    window.addEventListener('DOMContentLoaded', function () {
        $('#btnToggleSave').on('click', function () {
            var $btn = $(this);
            $.ajax({
                url: '${saveNewsAPI}',
                type: 'POST',
                dataType: 'json',
                success: function (res) {
                    if (res.saved) {
                        $btn.removeClass('btn-outline-secondary').addClass('btn-warning text-dark').text('★ Đã lưu');
                    } else {
                        $btn.removeClass('btn-warning text-dark').addClass('btn-outline-secondary').text('☆ Lưu tin');
                    }
                },
                error: function (xhr) {
                    if (xhr.status === 401) {
                        window.location.href = "<c:url value='/dang-nhap'/>";
                    }
                }
            });
        });
        var currentUsername = '${currentUsername}';
        var isAdmin = ${isAdmin ? 'true' : 'false'};
        var newsId = ${article.id};

        function escapeHtml(text) {
            return $('<div>').text(text || '').html();
        }

        function formatDate(timestamp) {
            if (!timestamp) return 'Vừa xong';
            var d = new Date(timestamp);
            if (isNaN(d.getTime())) return 'Vừa xong';
            var pad = function (n) { return n < 10 ? '0' + n : n; };
            return pad(d.getDate()) + '/' + pad(d.getMonth() + 1) + '/' + d.getFullYear() + ' ' +
                pad(d.getHours()) + ':' + pad(d.getMinutes());
        }

        function buildCommentHtml(cmt) {
            var timeText = cmt.edited && cmt.modifiedDate
                ? formatDate(cmt.modifiedDate) + ' (đã chỉnh sửa)'
                : formatDate(cmt.createdDate);
            var isOwner = currentUsername && cmt.userName === currentUsername;
            var actions = '';
            if (isOwner) {
                actions += '<button type="button" class="btn btn-link btn-sm p-0 mr-2 text-primary btn-edit-comment">Sửa</button>';
            }
            if (isAdmin || isOwner) {
                actions += '<button type="button" class="btn btn-link btn-sm p-0 text-danger btn-delete-comment">Xóa</button>';
            }
            return '<div class="media mb-3 pb-3 border-bottom comment-item" data-id="' + cmt.id + '">' +
                '<div class="media-body">' +
                '<div class="d-flex justify-content-between align-items-center">' +
                '<strong>' + escapeHtml(cmt.fullName || cmt.userName) + '</strong>' +
                '<div>' +
                '<small class="text-muted mr-2 comment-time">' + timeText + '</small>' +
                actions +
                '</div>' +
                '</div>' +
                '<p class="mb-0 mt-1 comment-text">' + escapeHtml(cmt.content) + '</p>' +
                '</div></div>';
        }

        function refreshComments() {
            if ($('#comment-list .edit-comment-box').length > 0) return;
            $.ajax({
                url: '${commentAPI}?newsId=' + newsId,
                type: 'GET',
                dataType: 'json',
                success: function (list) {
                    $('#comment-count').text(list.length);
                    if (list.length === 0) {
                        $('#comment-list').html('<p id="no-comment-msg" class="text-muted small">Chưa có bình luận nào. Hãy là người đầu tiên bình luận!</p>');
                        return;
                    }
                    var html = '';
                    for (var i = 0; i < list.length; i++) {
                        html += buildCommentHtml(list[i]);
                    }
                    $('#comment-list').html(html);
                }
            });
        }

        setInterval(refreshComments, 4000);

        $('#btnSendComment').on('click', function () {
            var content = $('#commentContent').val().trim();
            $('#commentError').text('');
            if (!content) {
                $('#commentError').text('Vui lòng nhập nội dung bình luận.');
                return;
            }
            $.ajax({
                url: '${commentAPI}',
                type: 'POST',
                contentType: 'application/json',
                dataType: 'json',
                data: JSON.stringify({
                    newsId: newsId,
                    content: content
                }),
                success: function (res) {
                    $('#commentContent').val('');
                    $('#no-comment-msg').remove();
                    $('#comment-list').prepend(buildCommentHtml(res));
                    $('#comment-count').text($('#comment-list .comment-item').length);
                },
                error: function (xhr) {
                    if (xhr.status === 401) {
                        window.location.href = "<c:url value='/dang-nhap'/>";
                    } else {
                        $('#commentError').text('Không thể gửi bình luận, vui lòng thử lại.');
                    }
                }
            });
        });

        // Sửa bình luận (hiện form sửa inline)
        $('#comment-list').on('click', '.btn-edit-comment', function () {
            var $item = $(this).closest('.comment-item');
            if ($item.find('.edit-comment-box').length > 0) return;
            var $textEl = $item.find('.comment-text');
            var oldContent = $textEl.text();
            $textEl.hide();
            var editBox = '<div class="edit-comment-box mt-2">' +
                '<textarea class="form-control form-control-sm mb-2 edit-comment-input" rows="2">' + escapeHtml(oldContent) + '</textarea>' +
                '<button type="button" class="btn btn-primary btn-sm mr-2 btn-save-edit">Lưu</button>' +
                '<button type="button" class="btn btn-secondary btn-sm btn-cancel-edit">Hủy</button>' +
                '</div>';
            $item.find('.media-body').append(editBox);
        });

        // Hủy sửa bình luận
        $('#comment-list').on('click', '.btn-cancel-edit', function () {
            var $item = $(this).closest('.comment-item');
            $item.find('.edit-comment-box').remove();
            $item.find('.comment-text').show();
        });

        // Lưu bình luận đã sửa
        $('#comment-list').on('click', '.btn-save-edit', function () {
            var $item = $(this).closest('.comment-item');
            var commentId = $item.data('id');
            var newContent = $item.find('.edit-comment-input').val().trim();
            if (!newContent) {
                alert('Nội dung bình luận không được để trống!');
                return;
            }
            $.ajax({
                url: '${commentAPI}',
                type: 'PUT',
                contentType: 'application/json',
                dataType: 'json',
                data: JSON.stringify({
                    id: commentId,
                    content: newContent
                }),
                success: function (res) {
                    $item.find('.comment-text').text(res.content).show();
                    $item.find('.comment-time').text(formatDate(res.modifiedDate) + ' (đã chỉnh sửa)');
                    $item.find('.edit-comment-box').remove();
                },
                error: function () {
                    alert('Không thể cập nhật bình luận!');
                }
            });
        });

        // Xóa bình luận
        $('#comment-list').on('click', '.btn-delete-comment', function () {
            if (!confirm('Bạn có chắc muốn xóa bình luận này?')) return;
            var $item = $(this).closest('.comment-item');
            var commentId = $item.data('id');
            $.ajax({
                url: '${commentAPI}/' + commentId,
                type: 'DELETE',
                success: function () {
                    $item.remove();
                    $('#comment-count').text($('#comment-list .comment-item').length);
                },
                error: function () {
                    alert('Không thể xóa bình luận!');
                }
            });
        });
    });
</script>
</body>
</html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Trang chủ - VNNews</title>
</head>
<body>

<div class="container mt-4 mb-5">

    <!-- Tin nổi bật (Hot News) -->
    <c:if test="${not empty hotNews}">
        <c:url var="hotUrl" value="${not empty hotNews.slug ? '/bai-viet/'.concat(hotNews.slug) : '/chi-tiet?id='.concat(hotNews.id)}"/>
        <div class="row align-items-center bg-light border rounded p-3 mb-4 shadow-sm">
            <div class="col-lg-7 mb-3 mb-lg-0">
                <a href="${hotUrl}">
                    <img class="img-fluid rounded w-100" style="max-height: 360px; object-fit: cover;"
                         src="${not empty hotNews.thumbnail ? hotNews.thumbnail : 'https://placehold.co/900x450?text=VNNews'}"
                         alt="${hotNews.title}">
                </a>
            </div>
            <div class="col-lg-5">
                <span class="badge badge-danger mb-2">TIN NỔI BẬT</span>
                <c:if test="${not empty hotNews.categoryName}">
                    <span class="badge badge-secondary mb-2">${hotNews.categoryName}</span>
                </c:if>
                <h2 class="font-weight-bold h3">
                    <a href="${hotUrl}" class="text-dark text-decoration-none">${hotNews.title}</a>
                </h2>
                <p class="text-muted">${hotNews.shortDescription}</p>
                <div class="small text-muted mb-3">
                    <span>Lượt xem: ${hotNews.viewCount != null ? hotNews.viewCount : 0}</span>
                </div>
                <a class="btn btn-primary btn-sm" href="${hotUrl}">Đọc tiếp &rarr;</a>
            </div>
        </div>
    </c:if>

    <!-- Tiêu đề bộ lọc nếu đang tìm kiếm hoặc xem theo chuyên mục -->
    <c:if test="${not empty keyword}">
        <div class="alert alert-info">
            Kết quả tìm kiếm cho từ khóa: <strong>"${keyword}"</strong> (${model.totalItem} bài viết)
        </div>
    </c:if>
    <c:if test="${not empty currentCategory}">
        <h4 class="border-bottom pb-2 mb-3 text-uppercase font-weight-bold">
            Chuyên mục: ${categories[currentCategory]}
        </h4>
    </c:if>

    <div class="row">
        <!-- Cột trái: Danh sách bài viết -->
        <div class="col-lg-8">
            <h5 class="border-bottom pb-2 mb-3 font-weight-bold">Tin mới nhất</h5>

            <c:if test="${empty model.listResult}">
                <div class="alert alert-secondary">Chưa có bài viết nào được xuất bản.</div>
            </c:if>

            <c:forEach var="item" items="${model.listResult}">
                <c:url var="detailUrl" value="${not empty item.slug ? '/bai-viet/'.concat(item.slug) : '/chi-tiet?id='.concat(item.id)}"/>
                <div class="card mb-3 border-0 border-bottom pb-3">
                    <div class="row no-gutters">
                        <div class="col-md-4">
                            <a href="${detailUrl}">
                                <img src="${not empty item.thumbnail ? item.thumbnail : 'https://placehold.co/400x250?text=News'}"
                                     class="img-fluid rounded w-100" style="height: 150px; object-fit: cover;"
                                     alt="${item.title}">
                            </a>
                        </div>
                        <div class="col-md-8">
                            <div class="card-body py-0 px-md-3">
                                <c:if test="${not empty item.categoryName}">
                                    <span class="badge badge-light border text-primary mb-1">${item.categoryName}</span>
                                </c:if>
                                <h5 class="card-title mb-1">
                                    <a href="${detailUrl}" class="text-dark font-weight-bold">${item.title}</a>
                                </h5>
                                <p class="card-text text-muted small mb-2">${item.shortDescription}</p>
                                <p class="card-text">
                                    <small class="text-muted">
                                        Lượt xem: ${item.viewCount != null ? item.viewCount : 0}
                                        <c:if test="${not empty item.authorName}">
                                            &middot; Tác giả: ${item.authorName}
                                        </c:if>
                                    </small>
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>

            <!-- Phân trang -->
            <c:if test="${model.totalPage > 1}">
                <nav aria-label="Page navigation">
                    <ul class="pagination justify-content-center mt-4">
                        <c:forEach begin="1" end="${model.totalPage}" var="p">
                            <c:url var="pageUrl" value="/trang-chu">
                                <c:param name="page" value="${p}"/>
                                <c:if test="${not empty currentCategory}">
                                    <c:param name="category" value="${currentCategory}"/>
                                </c:if>
                                <c:if test="${not empty keyword}">
                                    <c:param name="keyword" value="${keyword}"/>
                                </c:if>
                            </c:url>
                            <li class="page-item ${p == model.page ? 'active' : ''}">
                                <a class="page-link" href="${pageUrl}">${p}</a>
                            </li>
                        </c:forEach>
                    </ul>
                </nav>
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
                            <a href="${hotItemUrl}" class="text-dark font-weight-medium">${hot.title}</a>
                            <div class="small text-muted mt-1">
                                ${hot.viewCount != null ? hot.viewCount : 0} lượt xem
                            </div>
                        </li>
                    </c:forEach>
                    <c:if test="${empty mostViewed}">
                        <li class="list-group-item text-muted small">Chưa có dữ liệu.</li>
                    </c:if>
                </ul>
            </div>
        </div>
    </div>

</div>

</body>
</html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<c:url var="profileInfoAPI" value="/api/profile/info"/>
<c:url var="profilePasswordAPI" value="/api/profile/password"/>
<c:url var="profileAvatarAPI" value="/api/profile/avatar"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Thông tin tài khoản - VNNews</title>
</head>
<body>

<div class="container mt-4 mb-5">
    <div class="row">
        <!-- Sidebar trái -->
        <div class="col-md-3 mb-4">
            <div class="card shadow-sm">
                <div class="card-body">
                    <div class="d-flex align-items-center mb-3 pb-3 border-bottom">
                        <div id="sidebarAvatarWrap" class="mr-3">
                            <c:choose>
                                <c:when test="${not empty user.avatar}">
                                    <img src="${user.avatar}" alt="Avatar" class="rounded-circle"
                                         style="width: 48px; height: 48px; object-fit: cover;">
                                </c:when>
                                <c:otherwise>
                                    <div class="rounded-circle bg-secondary text-white d-flex align-items-center justify-content-center font-weight-bold"
                                         style="width: 48px; height: 48px; font-size: 1.2rem;">
                                        ${fn:toUpperCase(fn:substring(not empty user.fullName ? user.fullName : user.userName, 0, 1))}
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div style="min-width: 0;">
                            <div class="font-weight-bold text-truncate" id="sidebarFullName"><c:out value="${user.fullName}"/></div>
                            <div class="small text-muted">
                                <c:if test="${not empty user.createdDate}">
                                    Tham gia từ <fmt:formatDate value="${user.createdDate}" pattern="MM/yyyy"/>
                                </c:if>
                            </div>
                        </div>
                    </div>

                    <div class="list-group list-group-flush">
                        <a href="<c:url value='/tai-khoan?tab=info'/>"
                           class="list-group-item list-group-item-action border-0 px-1 ${tab != 'comments' and tab != 'saved' and tab != 'viewed' ? 'font-weight-bold text-primary' : 'text-dark'}">
                            Thông tin chung
                        </a>
                        <a href="<c:url value='/tai-khoan?tab=comments'/>"
                           class="list-group-item list-group-item-action border-0 px-1 ${tab == 'comments' ? 'font-weight-bold text-primary' : 'text-dark'}">
                            Ý kiến của bạn (${fn:length(comments)})
                        </a>
                        <a href="<c:url value='/tai-khoan?tab=saved'/>"
                           class="list-group-item list-group-item-action border-0 px-1 ${tab == 'saved' ? 'font-weight-bold text-primary' : 'text-dark'}">
                            Tin đã lưu (<span id="sidebarSavedCount">${savedCount}</span>)
                        </a>
                        <a href="<c:url value='/tai-khoan?tab=viewed'/>"
                           class="list-group-item list-group-item-action border-0 px-1 ${tab == 'viewed' ? 'font-weight-bold text-primary' : 'text-dark'}">
                            Tin đã xem (${viewedCount})
                        </a>
                        <a href="<c:url value='/thoat'/>"
                           class="list-group-item list-group-item-action border-0 px-1 text-danger">
                            Thoát
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <!-- Nội dung bên phải -->
        <div class="col-md-9">
            <c:if test="${tab != 'comments' and tab != 'saved' and tab != 'viewed'}">
                <div class="card shadow-sm">
                    <div class="card-body p-4">
                        <h4 class="font-weight-bold mb-4">Thông tin tài khoản</h4>

                        <!-- Ảnh đại diện -->
                        <div class="py-3 border-bottom">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="font-weight-bold mb-2">Ảnh đại diện</div>
                                    <div id="mainAvatarWrap">
                                        <c:choose>
                                            <c:when test="${not empty user.avatar}">
                                                <img src="${user.avatar}" alt="Avatar" class="rounded-circle"
                                                     style="width: 56px; height: 56px; object-fit: cover;">
                                            </c:when>
                                            <c:otherwise>
                                                <div class="rounded-circle bg-secondary text-white d-flex align-items-center justify-content-center font-weight-bold"
                                                     style="width: 56px; height: 56px; font-size: 1.4rem;">
                                                    ${fn:toUpperCase(fn:substring(not empty user.fullName ? user.fullName : user.userName, 0, 1))}
                                                </div>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div>
                                    <input type="file" id="avatarFileInput" accept="image/*" style="display:none;"/>
                                    <a href="javascript:void(0)" id="btnChangeAvatar" class="text-muted"><u>Thay ảnh đại diện</u></a>
                                </div>
                            </div>
                        </div>

                        <!-- Họ tên -->
                        <div class="py-3 border-bottom">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="font-weight-bold">Họ tên</div>
                                    <div class="text-muted mt-1" id="displayFullName">
                                        <c:out value="${not empty user.fullName ? user.fullName : 'Chưa có dữ liệu'}"/>
                                    </div>
                                </div>
                                <a href="javascript:void(0)" class="text-muted btn-toggle-box" data-target="#editNameBox"><u>Thay đổi</u></a>
                            </div>
                            <div id="editNameBox" class="mt-3" style="display:none; max-width: 400px;">
                                <div class="input-group input-group-sm">
                                    <input type="text" id="inputFullName" class="form-control" value="<c:out value='${user.fullName}'/>">
                                    <div class="input-group-append">
                                        <button type="button" id="btnSaveFullName" class="btn btn-primary">Lưu</button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Email -->
                        <div class="py-3 border-bottom">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="font-weight-bold">Email</div>
                                    <div class="text-muted mt-1" id="displayEmail">
                                        <c:out value="${not empty user.email ? user.email : 'Chưa có dữ liệu'}"/>
                                    </div>
                                </div>
                                <a href="javascript:void(0)" class="text-muted btn-toggle-box" data-target="#editEmailBox"><u>Thay đổi</u></a>
                            </div>
                            <div id="editEmailBox" class="mt-3" style="display:none; max-width: 400px;">
                                <div class="input-group input-group-sm">
                                    <input type="email" id="inputEmail" class="form-control" value="<c:out value='${user.email}'/>">
                                    <div class="input-group-append">
                                        <button type="button" id="btnSaveEmail" class="btn btn-primary">Lưu</button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Mật khẩu -->
                        <div class="py-3 border-bottom">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="font-weight-bold">Mật khẩu</div>
                                    <div class="text-muted mt-1">&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;</div>
                                </div>
                                <a href="javascript:void(0)" class="text-muted btn-toggle-box" data-target="#editPasswordBox"><u>Thay đổi</u></a>
                            </div>
                            <div id="editPasswordBox" class="mt-3" style="display:none; max-width: 400px;">
                                <div class="form-group mb-2">
                                    <input type="password" id="oldPassword" class="form-control form-control-sm" placeholder="Mật khẩu hiện tại">
                                </div>
                                <div class="form-group mb-2">
                                    <input type="password" id="newPassword" class="form-control form-control-sm" placeholder="Mật khẩu mới (tối thiểu 6 ký tự)">
                                </div>
                                <div class="form-group mb-2">
                                    <input type="password" id="confirmPassword" class="form-control form-control-sm" placeholder="Nhập lại mật khẩu mới">
                                </div>
                                <button type="button" id="btnSavePassword" class="btn btn-primary btn-sm">Cập nhật mật khẩu</button>
                            </div>
                        </div>

                        <!-- Tên đăng nhập & Quyền -->
                        <div class="py-3">
                            <div class="font-weight-bold">Tên đăng nhập</div>
                            <div class="text-muted mt-1">
                                <c:out value="${user.userName}"/>
                                <span class="badge badge-secondary ml-2">${user.roleCode}</span>
                            </div>
                        </div>
                    </div>
                </div>
            </c:if>

            <!-- Tab Ý kiến của bạn -->
            <c:if test="${tab == 'comments'}">
                <div class="card shadow-sm">
                    <div class="card-body p-4">
                        <h4 class="font-weight-bold mb-4">Ý kiến của bạn (${fn:length(comments)})</h4>
                        <c:if test="${empty comments}">
                            <p class="text-muted">Bạn chưa có bình luận nào.</p>
                        </c:if>
                        <c:forEach var="cmt" items="${comments}">
                            <c:url var="articleUrl" value="${not empty cmt.newsSlug ? '/bai-viet/'.concat(cmt.newsSlug) : '/chi-tiet?id='.concat(cmt.newsId)}"/>
                            <div class="py-3 border-bottom">
                                <div class="small text-muted mb-1">
                                    Trong bài: <a href="${articleUrl}" class="font-weight-bold"><c:out value="${cmt.newsTitle}"/></a>
                                    &middot; <fmt:formatDate value="${cmt.createdDate}" pattern="dd/MM/yyyy HH:mm"/>
                                </div>
                                <p class="mb-0"><c:out value="${cmt.content}"/></p>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>
            <!-- Tab Tin đã lưu -->
            <c:if test="${tab == 'saved'}">
                <div class="card shadow-sm">
                    <div class="card-body p-4">
                        <h4 class="font-weight-bold mb-4">Tin đã lưu (${savedCount})</h4>
                        <c:if test="${empty savedNews}">
                            <p class="text-muted">Bạn chưa lưu bài viết nào.</p>
                        </c:if>
                        <c:forEach var="item" items="${savedNews}">
                            <c:url var="itemUrl" value="${not empty item.slug ? '/bai-viet/'.concat(item.slug) : '/chi-tiet?id='.concat(item.id)}"/>
                            <div class="media py-3 border-bottom saved-news-item" data-id="${item.id}">
                                <a href="${itemUrl}">
                                    <img src="${not empty item.thumbnail ? item.thumbnail : 'https://placehold.co/160x100?text=News'}"
                                         class="mr-3 rounded" style="width: 120px; height: 78px; object-fit: cover;" alt="${item.title}">
                                </a>
                                <div class="media-body">
                                    <div class="d-flex justify-content-between align-items-start">
                                        <h6 class="mt-0 mb-1 font-weight-bold">
                                            <a href="${itemUrl}" class="text-dark"><c:out value="${item.title}"/></a>
                                        </h6>
                                        <button type="button" class="btn btn-link btn-sm text-danger p-0 ml-2 btn-unsave" data-id="${item.id}">Bỏ lưu</button>
                                    </div>
                                    <p class="small text-muted mb-1"><c:out value="${item.shortDescription}"/></p>
                                    <small class="text-muted">
                                        <c:if test="${not empty item.categoryName}">
                                            <span class="badge badge-light border mr-1">${item.categoryName}</span>
                                        </c:if>
                                        Đã lưu lúc <fmt:formatDate value="${item.publishedDate}" pattern="dd/MM/yyyy HH:mm"/>
                                    </small>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <!-- Tab Tin đã xem -->
            <c:if test="${tab == 'viewed'}">
                <div class="card shadow-sm">
                    <div class="card-body p-4">
                        <h4 class="font-weight-bold mb-4">Tin đã xem (${viewedCount})</h4>
                        <c:if test="${empty viewedNews}">
                            <p class="text-muted">Bạn chưa xem bài viết nào.</p>
                        </c:if>
                        <c:forEach var="item" items="${viewedNews}">
                            <c:url var="itemUrl" value="${not empty item.slug ? '/bai-viet/'.concat(item.slug) : '/chi-tiet?id='.concat(item.id)}"/>
                            <div class="media py-3 border-bottom">
                                <a href="${itemUrl}">
                                    <img src="${not empty item.thumbnail ? item.thumbnail : 'https://placehold.co/160x100?text=News'}"
                                         class="mr-3 rounded" style="width: 120px; height: 78px; object-fit: cover;" alt="${item.title}">
                                </a>
                                <div class="media-body">
                                    <h6 class="mt-0 mb-1 font-weight-bold">
                                        <a href="${itemUrl}" class="text-dark"><c:out value="${item.title}"/></a>
                                    </h6>
                                    <p class="small text-muted mb-1"><c:out value="${item.shortDescription}"/></p>
                                    <small class="text-muted">
                                        <c:if test="${not empty item.categoryName}">
                                            <span class="badge badge-light border mr-1">${item.categoryName}</span>
                                        </c:if>
                                        Xem lúc <fmt:formatDate value="${item.publishedDate}" pattern="dd/MM/yyyy HH:mm"/>
                                    </small>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>
        </div>
    </div>
</div>

<script>
    window.addEventListener('DOMContentLoaded', function () {
        $('.btn-unsave').on('click', function () {
            var $row = $(this).closest('.saved-news-item');
            var newsId = $(this).data('id');
            $.ajax({
                url: '<c:url value="/api/profile/saved/"/>' + newsId,
                type: 'POST',
                success: function () {
                    $row.remove();
                    var count = $('.saved-news-item').length;
                    $('#sidebarSavedCount').text(count);
                }
            });
        });
        $('.btn-toggle-box').on('click', function () {
            var target = $(this).data('target');
            $(target).slideToggle(150);
        });

        $('#btnChangeAvatar').on('click', function () {
            $('#avatarFileInput').click();
        });

        $('#avatarFileInput').on('change', function () {
            var file = this.files[0];
            if (!file) return;
            var formData = new FormData();
            formData.append('file', file);
            $.ajax({
                url: '${profileAvatarAPI}',
                type: 'POST',
                data: formData,
                processData: false,
                contentType: false,
                success: function (res) {
                    var imgSmall = '<img src="' + res.url + '" class="rounded-circle" style="width: 48px; height: 48px; object-fit: cover;">';
                    var imgMain = '<img src="' + res.url + '" class="rounded-circle" style="width: 56px; height: 56px; object-fit: cover;">';
                    $('#sidebarAvatarWrap').html(imgSmall);
                    $('#mainAvatarWrap').html(imgMain);
                },
                error: function (xhr) {
                    alert((xhr.responseJSON && xhr.responseJSON.error) ? xhr.responseJSON.error : 'Upload ảnh thất bại!');
                }
            });
        });

        $('#btnSaveFullName').on('click', function () {
            var fullName = $('#inputFullName').val().trim();
            if (!fullName) {
                alert('Họ tên không được để trống!');
                return;
            }
            $.ajax({
                url: '${profileInfoAPI}',
                type: 'PUT',
                contentType: 'application/json',
                dataType: 'json',
                data: JSON.stringify({fullName: fullName}),
                success: function (res) {
                    $('#displayFullName').text(res.fullName);
                    $('#sidebarFullName').text(res.fullName);
                    $('#editNameBox').slideUp(150);
                },
                error: function (xhr) {
                    alert(xhr.responseText || 'Không thể cập nhật họ tên!');
                }
            });
        });

        $('#btnSaveEmail').on('click', function () {
            var email = $('#inputEmail').val().trim();
            $.ajax({
                url: '${profileInfoAPI}',
                type: 'PUT',
                contentType: 'application/json',
                dataType: 'json',
                data: JSON.stringify({email: email}),
                success: function (res) {
                    $('#displayEmail').text(res.email || 'Chưa có dữ liệu');
                    $('#editEmailBox').slideUp(150);
                },
                error: function (xhr) {
                    alert(xhr.responseText || 'Không thể cập nhật email!');
                }
            });
        });

        $('#btnSavePassword').on('click', function () {
            var oldPassword = $('#oldPassword').val();
            var newPassword = $('#newPassword').val();
            var confirmPassword = $('#confirmPassword').val();
            if (!oldPassword) {
                alert('Vui lòng nhập mật khẩu hiện tại!');
                return;
            }
            if (!newPassword || newPassword.length < 6) {
                alert('Mật khẩu mới phải có ít nhất 6 ký tự!');
                return;
            }
            if (newPassword !== confirmPassword) {
                alert('Mật khẩu xác nhận không khớp!');
                return;
            }
            $.ajax({
                url: '${profilePasswordAPI}',
                type: 'PUT',
                contentType: 'application/json',
                data: JSON.stringify({
                    oldPassword: oldPassword,
                    newPassword: newPassword,
                    confirmPassword: confirmPassword
                }),
                success: function () {
                    alert('Đổi mật khẩu thành công!');
                    $('#oldPassword, #newPassword, #confirmPassword').val('');
                    $('#editPasswordBox').slideUp(150);
                },
                error: function (xhr) {
                    alert(xhr.responseText || 'Không thể đổi mật khẩu!');
                }
            });
        });
    });
</script>
</body>
</html>

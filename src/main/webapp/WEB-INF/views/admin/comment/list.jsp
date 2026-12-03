<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp"%>
<c:url var="commentAPI" value="/api/comment"/>
<c:url var="commentStatusAPI" value="/api/comment/status"/>
<c:url var="commentURL" value="/quan-tri/binh-luan/danh-sach"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản lý bình luận</title>
</head>
<body>
<div class="main-content">
    <div class="main-content-inner">
        <div class="breadcrumbs ace-save-state" id="breadcrumbs">
            <ul class="breadcrumb">
                <li>
                    <i class="ace-icon fa fa-home home-icon"></i>
                    <a href="<c:url value='/quan-tri/trang-chu'/>">Trang chủ</a>
                </li>
                <li class="active">Quản lý bình luận</li>
            </ul>
        </div>
        <div class="page-content">
            <div class="page-header">
                <h1>Danh sách bình luận</h1>
            </div>

            <div class="row">
                <div class="col-xs-12">
                    <table class="table table-bordered table-hover">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Người bình luận</th>
                                <th>Bài viết</th>
                                <th>Nội dung</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="cmt" items="${comments}">
                                <tr>
                                    <td>${cmt.id}</td>
                                    <td><c:out value="${cmt.fullName}"/> (<c:out value="${cmt.userName}"/>)</td>
                                    <td><c:out value="${cmt.newsTitle}"/></td>
                                    <td><c:out value="${cmt.content}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${cmt.status == 1}">
                                                <span class="label label-success">Hiển thị</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="label label-default">Đang ẩn</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:if test="${cmt.status == 1}">
                                            <button type="button" class="btn btn-xs btn-warning btn-toggle-cmt" data-id="${cmt.id}" data-status="0">
                                                <i class="fa fa-eye-slash"></i> Ẩn
                                            </button>
                                        </c:if>
                                        <c:if test="${cmt.status != 1}">
                                            <button type="button" class="btn btn-xs btn-success btn-toggle-cmt" data-id="${cmt.id}" data-status="1">
                                                <i class="fa fa-eye"></i> Hiện
                                            </button>
                                        </c:if>
                                        <button type="button" class="btn btn-xs btn-danger btn-del-cmt" data-id="${cmt.id}">
                                            <i class="fa fa-trash"></i> Xóa
                                        </button>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty comments}">
                                <tr>
                                    <td colspan="6" class="center text-muted">Chưa có bình luận nào.</td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    $('.btn-toggle-cmt').click(function () {
        var id = $(this).data('id');
        var status = $(this).data('status');
        $.ajax({
            url: '${commentStatusAPI}',
            type: 'PUT',
            contentType: 'application/json',
            data: JSON.stringify({id: id, status: status}),
            success: function () {
                window.location.href = '${commentURL}';
            },
            error: function () {
                alert('Không thể cập nhật trạng thái bình luận!');
            }
        });
    });

    $('.btn-del-cmt').click(function () {
        if (!confirm('Bạn có chắc muốn xóa vĩnh viễn bình luận này?')) return;
        var id = $(this).data('id');
        $.ajax({
            url: '${commentAPI}/' + id,
            type: 'DELETE',
            success: function () {
                window.location.href = '${commentURL}';
            },
            error: function () {
                alert('Không thể xóa bình luận!');
            }
        });
    });
</script>
</body>
</html>

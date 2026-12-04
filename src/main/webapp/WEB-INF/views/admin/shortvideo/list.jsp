<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp"%>
<c:url var="shortVideoAPI" value="/api/short-video"/>
<c:url var="shortVideoStatusAPI" value="/api/short-video/status"/>
<c:url var="listURL" value="/quan-tri/vnews-go/danh-sach"/>
<c:url var="editURL" value="/quan-tri/vnews-go/chinh-sua"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản lý VNNews GO</title>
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
                <li class="active">Quản lý VNNews GO</li>
            </ul>
        </div>

        <div class="page-content">
            <div class="page-header clearfix">
                <h1 class="pull-left">Danh sách Short Video (VNNews GO)</h1>
                <a href="${editURL}" class="btn btn-primary btn-sm pull-right">
                    <i class="ace-icon fa fa-plus"></i> Thêm video ngắn
                </a>
            </div>

            <div class="row">
                <div class="col-xs-12">
                    <div class="table-responsive">
                    <table class="table table-bordered table-hover">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Tiêu đề</th>
                                <th>Chuyên mục</th>
                                <th>Tác giả</th>
                                <th>Video URL</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="v" items="${videos}">
                                <tr>
                                    <td>${v.id}</td>
                                    <td><strong><c:out value="${v.title}"/></strong></td>
                                    <td><c:out value="${v.categoryName}"/></td>
                                    <td><c:out value="${v.authorName}"/></td>
                                    <td style="max-width: 220px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
                                        <a href="<c:out value='${v.videoUrl}'/>" target="_blank"><c:out value="${v.videoUrl}"/></a>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${v.status == 0}">
                                                <span class="label label-default">Nháp</span>
                                            </c:when>
                                            <c:when test="${v.status == 1}">
                                                <span class="label label-warning">Chờ duyệt</span>
                                            </c:when>
                                            <c:when test="${v.status == 2}">
                                                <span class="label label-success">Đã xuất bản</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="label label-danger">Đang ẩn</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <security:authorize access="hasRole('ADMIN')" var="isAdmin"/>
                                        <c:if test="${isAdmin || v.status != 2}">
                                            <a href="${editURL}?id=${v.id}" class="btn btn-xs btn-info">
                                                <i class="fa fa-pencil"></i> Sửa
                                            </a>
                                        </c:if>

                                        <security:authorize access="hasRole('EDITOR')">
                                            <c:if test="${v.status == 0}">
                                                <button type="button" class="btn btn-xs btn-warning btn-status-video" data-id="${v.id}" data-status="1">
                                                    <i class="fa fa-paper-plane"></i> Gửi duyệt
                                                </button>
                                            </c:if>
                                        </security:authorize>

                                        <security:authorize access="hasRole('ADMIN')">
                                            <c:if test="${v.status != 2}">
                                                <button type="button" class="btn btn-xs btn-success btn-status-video" data-id="${v.id}" data-status="2">
                                                    <i class="fa fa-check"></i> Duyệt xuất bản
                                                </button>
                                            </c:if>
                                            <c:if test="${v.status == 2}">
                                                <button type="button" class="btn btn-xs btn-default btn-status-video" data-id="${v.id}" data-status="3">
                                                    <i class="fa fa-eye-slash"></i> Ẩn
                                                </button>
                                            </c:if>
                                        </security:authorize>

                                        <c:if test="${isAdmin || v.status != 2}">
                                            <button type="button" class="btn btn-xs btn-danger btn-delete-video" data-id="${v.id}">
                                                <i class="fa fa-trash"></i> Xóa
                                            </button>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty videos}">
                                <tr>
                                    <td colspan="7" class="center text-muted">Chưa có video ngắn nào.</td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    $('.btn-status-video').click(function () {
        var id = $(this).data('id');
        var status = $(this).data('status');
        $.ajax({
            url: '${shortVideoStatusAPI}',
            type: 'PUT',
            contentType: 'application/json',
            data: JSON.stringify({id: id, status: status}),
            success: function () {
                window.location.href = '${listURL}';
            },
            error: function (xhr) {
                alert(xhr.responseText || 'Không thể cập nhật trạng thái!');
            }
        });
    });

    $('.btn-delete-video').click(function () {
        if (!confirm('Bạn có chắc muốn xóa video này khỏi VNNews GO?')) return;
        var id = $(this).data('id');
        $.ajax({
            url: '${shortVideoAPI}',
            type: 'DELETE',
            contentType: 'application/json',
            data: JSON.stringify([id]),
            success: function () {
                window.location.href = '${listURL}';
            },
            error: function (xhr) {
                alert(xhr.responseText || 'Không thể xóa video!');
            }
        });
    });
</script>
</body>
</html>

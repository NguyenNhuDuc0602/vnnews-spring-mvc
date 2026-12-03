<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp"%>
<c:url var="userAPI" value="/api/user"/>
<c:url var="userURL" value="/quan-tri/nguoi-dung/danh-sach"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản lý tài khoản</title>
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
                <li class="active">Quản lý tài khoản</li>
            </ul>
        </div>
        <div class="page-content">
            <div class="page-header">
                <h1>Danh sách tài khoản</h1>
            </div>

            <div class="row">
                <div class="col-xs-12">
                    <table class="table table-bordered table-hover">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Username</th>
                                <th>Họ tên</th>
                                <th>Email</th>
                                <th>Quyền (Role)</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${users}">
                                <tr>
                                    <td>${u.id}</td>
                                    <td><strong><c:out value="${u.userName}"/></strong></td>
                                    <td><c:out value="${u.fullName}"/></td>
                                    <td><c:out value="${u.email}"/></td>
                                    <td>
                                        <select class="form-control input-sm user-role-select" data-id="${u.id}">
                                            <c:forEach var="r" items="${roles}">
                                                <option value="${r.code}" ${u.roleCode == r.code ? 'selected' : ''}>${r.code}</option>
                                            </c:forEach>
                                        </select>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.status == 1}">
                                                <span class="label label-success">Hoạt động</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="label label-danger">Đã khóa</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:if test="${u.status == 1}">
                                            <button type="button" class="btn btn-xs btn-danger btn-toggle-user" data-id="${u.id}" data-status="0">
                                                <i class="fa fa-lock"></i> Khóa
                                            </button>
                                        </c:if>
                                        <c:if test="${u.status != 1}">
                                            <button type="button" class="btn btn-xs btn-success btn-toggle-user" data-id="${u.id}" data-status="1">
                                                <i class="fa fa-unlock"></i> Mở khóa
                                            </button>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    $('.user-role-select').change(function () {
        var id = $(this).data('id');
        var roleCode = $(this).val();
        $.ajax({
            url: '${userAPI}',
            type: 'PUT',
            contentType: 'application/json',
            data: JSON.stringify({id: id, roleCode: roleCode}),
            success: function () {
                window.location.href = '${userURL}';
            },
            error: function (xhr) {
                alert(xhr.responseText || 'Không thể cập nhật quyền!');
                window.location.href = '${userURL}';
            }
        });
    });

    $('.btn-toggle-user').click(function () {
        var id = $(this).data('id');
        var status = $(this).data('status');
        $.ajax({
            url: '${userAPI}',
            type: 'PUT',
            contentType: 'application/json',
            data: JSON.stringify({id: id, status: status}),
            success: function () {
                window.location.href = '${userURL}';
            },
            error: function (xhr) {
                alert(xhr.responseText || 'Không thể cập nhật trạng thái!');
            }
        });
    });
</script>
</body>
</html>

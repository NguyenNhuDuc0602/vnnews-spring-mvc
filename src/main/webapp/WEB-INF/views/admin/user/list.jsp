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
            <div class="page-header clearfix">
                <h1 class="pull-left">Danh sách tài khoản</h1>
                <button type="button" class="btn btn-primary btn-sm pull-right" data-toggle="modal" data-target="#createUserModal">
                    <i class="ace-icon fa fa-plus"></i> Thêm tài khoản
                </button>
            </div>

            <div class="row">
                <div class="col-xs-12">
                    <div class="table-responsive">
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
</div>

<!-- Modal tạo tài khoản -->
<div class="modal fade" id="createUserModal" tabindex="-1" role="dialog" aria-labelledby="createUserModalLabel">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <form id="createUserForm">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                        <span aria-hidden="true">&times;</span>
                    </button>
                    <h4 class="modal-title" id="createUserModalLabel">Tạo tài khoản mới</h4>
                </div>
                <div class="modal-body">
                    <div id="createUserError" class="alert alert-danger" style="display:none;"></div>
                    <div class="form-group">
                        <label for="newUserName">Tên đăng nhập <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="newUserName" required minlength="3" placeholder="Ít nhất 3 ký tự, không chứa khoảng trắng"/>
                    </div>
                    <div class="form-group">
                        <label for="newFullName">Họ và tên <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="newFullName" required placeholder="Nhập họ và tên"/>
                    </div>
                    <div class="form-group">
                        <label for="newEmail">Email <span class="text-danger">*</span></label>
                        <input type="email" class="form-control" id="newEmail" required placeholder="Nhập email nhận link đặt mật khẩu"/>
                    </div>
                    <div class="alert alert-info small" style="margin-bottom: 12px;">
                        <i class="ace-icon fa fa-envelope"></i>
                        Vì lý do bảo mật, hệ thống sẽ tự gửi link kích hoạt để người dùng tự đặt mật khẩu qua email.
                    </div>
                    <div class="row">
                        <div class="col-sm-6">
                            <div class="form-group">
                                <label for="newRoleCode">Quyền (Role)</label>
                                <select class="form-control" id="newRoleCode">
                                    <c:forEach var="r" items="${roles}">
                                        <option value="${r.code}" ${r.code == 'USER' ? 'selected' : ''}>${r.code}</option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="form-group">
                                <label for="newStatus">Trạng thái</label>
                                <select class="form-control" id="newStatus">
                                    <option value="1" selected>Hoạt động</option>
                                    <option value="0">Đã khóa</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary" id="btnCreateUser">
                        <i class="ace-icon fa fa-check"></i> Tạo tài khoản
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    $('#createUserModal').on('show.bs.modal', function () {
        $('#createUserError').hide().text('');
        $('#createUserForm')[0].reset();
    });

    $('#createUserForm').submit(function (e) {
        e.preventDefault();
        var userName = $('#newUserName').val().trim();
        var fullName = $('#newFullName').val().trim();
        var email = $('#newEmail').val().trim();

        function showErr(msg) {
            $('#createUserError').text(msg).show();
        }

        if (userName.length < 3 || userName.length > 50) {
            showErr('Tên đăng nhập phải từ 3 đến 50 ký tự!');
            return;
        }
        if (/\s/.test(userName)) {
            showErr('Tên đăng nhập không được chứa khoảng trắng!');
            return;
        }
        if (!fullName || fullName.length > 100) {
            showErr('Họ và tên không được để trống và tối đa 100 ký tự!');
            return;
        }
        if (!email || email.length > 150 || !/^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(email)) {
            showErr('Vui lòng nhập email hợp lệ để gửi link đặt mật khẩu!');
            return;
        }

        var payload = {
            userName: userName,
            fullName: fullName,
            email: email,
            roleCode: $('#newRoleCode').val(),
            status: parseInt($('#newStatus').val(), 10)
        };
        $('#btnCreateUser').prop('disabled', true);
        $('#createUserError').hide();
        $.ajax({
            url: '${userAPI}',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify(payload),
            success: function (msg) {
                alert(msg || 'Đã tạo tài khoản và gửi email đặt mật khẩu!');
                window.location.href = '${userURL}';
            },
            error: function (xhr) {
                $('#createUserError').text(xhr.responseText || 'Không thể tạo tài khoản!').show();
                $('#btnCreateUser').prop('disabled', false);
            }
        });
    });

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

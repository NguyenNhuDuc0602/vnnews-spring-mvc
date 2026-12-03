<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp"%>
<c:url var="categoryAPI" value="/api/category"/>
<c:url var="categoryURL" value="/quan-tri/the-loai/danh-sach"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản lý chuyên mục</title>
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
                <li class="active">Quản lý chuyên mục</li>
            </ul>
        </div>
        <div class="page-content">
            <div class="page-header">
                <h1>
                    Danh sách chuyên mục
                    <button type="button" class="btn btn-sm btn-success pull-right" id="btnOpenAdd">
                        <i class="ace-icon fa fa-plus"></i> Thêm chuyên mục
                    </button>
                </h1>
            </div>

            <div class="row">
                <div class="col-xs-12">
                    <table class="table table-bordered table-hover">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Tên chuyên mục</th>
                                <th>Mã code (URL)</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="cat" items="${categories}">
                                <tr>
                                    <td>${cat.id}</td>
                                    <td><c:out value="${cat.name}"/></td>
                                    <td><code><c:out value="${cat.code}"/></code></td>
                                    <td>
                                        <button type="button" class="btn btn-xs btn-primary btn-edit-cat"
                                                data-id="${cat.id}" data-name="<c:out value='${cat.name}'/>" data-code="<c:out value='${cat.code}'/>">
                                            <i class="fa fa-pencil"></i> Sửa
                                        </button>
                                        <button type="button" class="btn btn-xs btn-danger btn-delete-cat" data-id="${cat.id}">
                                            <i class="fa fa-trash"></i> Xóa
                                        </button>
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

<!-- Modal Thêm / Sửa chuyên mục -->
<div class="modal fade" id="categoryModal" tabindex="-1" role="dialog">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal">&times;</button>
                <h4 class="modal-title" id="modalTitle">Thêm chuyên mục</h4>
            </div>
            <div class="modal-body">
                <input type="hidden" id="catId"/>
                <div class="form-group">
                    <label for="catName">Tên chuyên mục</label>
                    <input type="text" class="form-control" id="catName" placeholder="Ví dụ: Công nghệ"/>
                </div>
                <div class="form-group">
                    <label for="catCode">Mã code (để trống sẽ tự tạo từ tên)</label>
                    <input type="text" class="form-control" id="catCode" placeholder="cong-nghe"/>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-default" data-dismiss="modal">Đóng</button>
                <button type="button" class="btn btn-primary" id="btnSaveCategory">Lưu</button>
            </div>
        </div>
    </div>
</div>

<script>
    $('#btnOpenAdd').click(function () {
        $('#modalTitle').text('Thêm chuyên mục');
        $('#catId').val('');
        $('#catName').val('');
        $('#catCode').val('');
        $('#categoryModal').modal('show');
    });

    $('.btn-edit-cat').click(function () {
        $('#modalTitle').text('Cập nhật chuyên mục');
        $('#catId').val($(this).data('id'));
        $('#catName').val($(this).data('name'));
        $('#catCode').val($(this).data('code'));
        $('#categoryModal').modal('show');
    });

    $('#btnSaveCategory').click(function () {
        var id = $('#catId').val();
        var name = $('#catName').val().trim();
        var code = $('#catCode').val().trim();
        if (!name) {
            alert('Vui lòng nhập tên chuyên mục!');
            return;
        }
        $.ajax({
            url: '${categoryAPI}',
            type: id ? 'PUT' : 'POST',
            contentType: 'application/json',
            dataType: 'json',
            data: JSON.stringify({id: id || null, name: name, code: code}),
            success: function () {
                window.location.href = '${categoryURL}';
            },
            error: function () {
                alert('Không thể lưu chuyên mục!');
            }
        });
    });

    $('.btn-delete-cat').click(function () {
        if (!confirm('Bạn có chắc muốn xóa chuyên mục này?')) return;
        var id = $(this).data('id');
        $.ajax({
            url: '${categoryAPI}',
            type: 'DELETE',
            contentType: 'application/json',
            data: JSON.stringify([id]),
            success: function () {
                window.location.href = '${categoryURL}';
            },
            error: function () {
                alert('Không thể xóa chuyên mục (có thể đang chứa bài viết)!');
            }
        });
    });
</script>
</body>
</html>

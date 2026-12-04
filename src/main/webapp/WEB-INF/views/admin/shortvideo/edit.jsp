<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp"%>
<c:url var="shortVideoAPI" value="/api/short-video"/>
<c:url var="listURL" value="/quan-tri/vnews-go/danh-sach"/>
<c:url var="uploadVideoAPI" value="/api/upload/video"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${not empty model.id ? 'Sửa video VNNews GO' : 'Thêm video VNNews GO'}</title>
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
                <li><a href="${listURL}">Quản lý VNNews GO</a></li>
                <li class="active">${not empty model.id ? 'Chỉnh sửa' : 'Thêm mới'}</li>
            </ul>
        </div>

        <div class="page-content">
            <div class="page-header">
                <h1>${not empty model.id ? 'Cập nhật Short Video' : 'Thêm Short Video mới (VNNews GO)'}</h1>
            </div>

            <div class="row">
                <div class="col-xs-12">
                    <div id="shortVideoError" class="alert alert-danger" style="display:none;"></div>
                    <form class="form-horizontal" id="shortVideoForm">
                        <input type="hidden" id="videoId" value="${model.id}"/>

                        <div class="form-group">
                            <label class="col-sm-3 control-label no-padding-right" for="categoryCode">Chuyên mục</label>
                            <div class="col-sm-9">
                                <select id="categoryCode" class="col-xs-10 col-sm-5">
                                    <option value="">-- Chọn chuyên mục --</option>
                                    <c:forEach var="cat" items="${categories}">
                                        <option value="${cat.key}" ${model.categoryCode == cat.key ? 'selected' : ''}>${cat.value}</option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="col-sm-3 control-label no-padding-right" for="title">Tiêu đề <span class="text-danger">*</span></label>
                            <div class="col-sm-9">
                                <input type="text" id="title" class="col-xs-10 col-sm-6" value="<c:out value='${model.title}'/>" required/>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="col-sm-3 control-label no-padding-right" for="videoUrl">Video <span class="text-danger">*</span></label>
                            <div class="col-sm-9">
                                <input type="file" id="videoFile" accept="video/mp4,video/webm,video/ogg" class="col-xs-10 col-sm-6" style="margin-bottom: 8px;"/>
                                <input type="text" id="videoUrl" class="col-xs-10 col-sm-6" value="<c:out value='${model.videoUrl}'/>"
                                       placeholder="Hoặc dán link YouTube / URL Cloudinary .mp4" required/>
                                <div class="clearfix"></div>
                                <div id="videoUploadStatus" class="text-info small" style="margin-top: 4px; display:none;">Đang tải video lên Cloudinary...</div>
                                <div id="videoPreviewContainer" style="margin-top: 10px; max-width: 360px; display:none;"></div>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="col-sm-3 control-label no-padding-right" for="description">Mô tả ngắn</label>
                            <div class="col-sm-9">
                                <textarea id="description" rows="4" class="col-xs-10 col-sm-6"><c:out value="${model.description}"/></textarea>
                            </div>
                        </div>

                        <security:authorize access="hasRole('ADMIN')">
                            <div class="form-group">
                                <label class="col-sm-3 control-label no-padding-right" for="status">Trạng thái</label>
                                <div class="col-sm-9">
                                    <select id="status" class="col-xs-10 col-sm-3">
                                        <option value="0" ${model.status == 0 ? 'selected' : ''}>Nháp</option>
                                        <option value="1" ${model.status == 1 ? 'selected' : ''}>Chờ duyệt</option>
                                        <option value="2" ${model.status == null || model.status == 2 ? 'selected' : ''}>Đã xuất bản</option>
                                        <option value="3" ${model.status == 3 ? 'selected' : ''}>Đang ẩn</option>
                                    </select>
                                </div>
                            </div>
                        </security:authorize>

                        <div class="clearfix form-actions">
                            <div class="col-md-offset-3 col-md-9">
                                <button type="submit" class="btn btn-info" id="btnSaveShortVideo">
                                    <i class="ace-icon fa fa-check bigger-110"></i>
                                    ${not empty model.id ? 'Cập nhật' : 'Thêm video'}
                                </button>
                                &nbsp;&nbsp;
                                <a href="${listURL}" class="btn">Quay lại</a>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function getYoutubeEmbed(url) {
        var match = url.match(/(?:youtube\.com\/(?:watch\?v=|shorts\/|embed\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/);
        return match ? 'https://www.youtube.com/embed/' + match[1] : null;
    }

    function renderPreview(url) {
        var box = $('#videoPreviewContainer');
        if (!url) {
            box.empty().hide();
            return;
        }
        var yt = getYoutubeEmbed(url);
        if (yt) {
            box.html('<iframe width="100%" height="220" src="' + yt + '" frameborder="0" allowfullscreen></iframe>').show();
        } else {
            box.html('<video controls style="width:100%; max-height:260px;"><source src="' + $('<div>').text(url).html() + '"></video>').show();
        }
    }

    $(document).ready(function () {
        renderPreview($('#videoUrl').val().trim());
    });

    $('#videoFile').change(function () {
        var file = this.files[0];
        if (!file) return;
        var formData = new FormData();
        formData.append('file', file);
        $('#videoUploadStatus').show();
        $.ajax({
            url: '${uploadVideoAPI}',
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            success: function (res) {
                $('#videoUploadStatus').hide();
                $('#videoUrl').val(res.url);
                renderPreview(res.url);
            },
            error: function (xhr) {
                $('#videoUploadStatus').hide();
                var msg = (xhr.responseJSON && xhr.responseJSON.error) ? xhr.responseJSON.error : 'Upload video thất bại!';
                alert(msg);
            }
        });
    });

    $('#videoUrl').on('input', function () {
        renderPreview($(this).val().trim());
    });

    $('#shortVideoForm').submit(function (e) {
        e.preventDefault();
        $('#shortVideoError').hide();
        var id = $('#videoId').val();
        var payload = {
            id: id ? parseInt(id, 10) : null,
            categoryCode: $('#categoryCode').val(),
            title: $('#title').val().trim(),
            videoUrl: $('#videoUrl').val().trim(),
            description: $('#description').val().trim(),
            status: $('#status').length ? parseInt($('#status').val(), 10) : null
        };
        $.ajax({
            url: '${shortVideoAPI}',
            type: id ? 'PUT' : 'POST',
            contentType: 'application/json',
            data: JSON.stringify(payload),
            success: function () {
                window.location.href = '${listURL}';
            },
            error: function (xhr) {
                $('#shortVideoError').text(xhr.responseText || 'Không thể lưu video!').show();
            }
        });
    });
</script>
</body>
</html>

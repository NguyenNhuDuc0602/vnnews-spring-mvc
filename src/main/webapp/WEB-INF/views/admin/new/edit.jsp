<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@include file="/common/taglib.jsp"%>
<c:url var="newURL" value="/quan-tri/bai-viet/danh-sach"/>
<c:url var="editNewURL" value="/quan-tri/bai-viet/chinh-sua"/>
<c:url var="newAPI" value="/api/new"/>
<c:url var="uploadAPI" value="/api/upload"/>
<c:url var="uploadVideoAPI" value="/api/upload/video"/>
<html>
<head>
<title>Chỉnh sửa bài viết</title>
</head>
<body>
<div class="main-content">
	<div class="main-content-inner">
		<div class="breadcrumbs" id="breadcrumbs">
			<script type="text/javascript">
				try {
					ace.settings.check('breadcrumbs', 'fixed')
				} catch (e) {
				}
			</script>

			<ul class="breadcrumb">
				<li><i class="ace-icon fa fa-home home-icon"></i> <a href="#">Home</a>
				</li>

				<li><a href="#">Forms</a></li>
				<li class="active">Form Elements</li>
			</ul>
			<!-- /.breadcrumb -->
		</div>
		<div class="page-content">
			<div class="row">
				<div class="col-xs-12">
					<c:if test="${not empty message}">
						<div class="alert alert-${alert}">
  							${message}
						</div>
					</c:if>
					<div id="validationError" class="alert alert-danger" style="display:none;"></div>
					<form:form class="form-horizontal" role="form" id="formSubmit" modelAttribute="model">
						<div class="form-group">
							  <label for="categoryCode" class="col-sm-3 control-label no-padding-right">Thể loại:</label>
							  <div class="col-sm-9">
							  	 <form:select path="categoryCode" id="categoryCode">
							  	 	<form:option value="" label="-- Chọn thể loại --"/>
							  	 	<form:options items="${categories}"/>
							  	 </form:select>
							  </div>
						</div>
						<div class="form-group">
								<label class="col-sm-3 control-label no-padding-right" for="form-field-1">Tên bài viết</label>
								<div class="col-sm-9">
									<form:input path="title" cssClass="col-xs-10 col-sm-5"/>
								</div>
						</div>
						<div class="form-group">
								<label class="col-sm-3 control-label no-padding-right" for="thumbnail">Ảnh đại diện</label>
								<div class="col-sm-9">
									<input type="file" id="thumbnailFile" accept="image/*" class="col-xs-10 col-sm-5" style="margin-bottom: 8px;"/>
									<form:input path="thumbnail" cssClass="col-xs-10 col-sm-5" id="thumbnail" placeholder="Hoặc dán URL ảnh https://..."/>
									<div class="clearfix"></div>
									<img id="thumbnailPreview" src="${model.thumbnail}" alt="Preview"
										 style="max-height: 150px; margin-top: 8px; ${empty model.thumbnail ? 'display:none;' : ''}"/>
								</div>
						</div>
						<div class="form-group">
								<label class="col-sm-3 control-label no-padding-right" for="videoUrl">Video bài viết</label>
								<div class="col-sm-9">
									<input type="file" id="videoFile" accept="video/mp4,video/webm,video/ogg" class="col-xs-10 col-sm-5" style="margin-bottom: 8px;"/>
									<form:input path="videoUrl" cssClass="col-xs-10 col-sm-5" id="videoUrl" placeholder="Hoặc dán link YouTube / URL video (.mp4)"/>
									<div class="clearfix"></div>
									<div id="videoUploadStatus" class="text-info small" style="margin-top: 4px; display:none;">Đang tải video lên...</div>
									<div id="videoPreviewContainer" style="margin-top: 8px; max-width: 420px; ${empty model.videoUrl ? 'display:none;' : ''}"></div>
								</div>
						</div>
						<security:authorize access="hasRole('ADMIN')">
							<div class="form-group">
								<label class="col-sm-3 control-label no-padding-right" for="isHot">Tin nổi bật</label>
								<div class="col-sm-9">
									<div class="checkbox">
										<label>
											<input type="checkbox" id="isHot" ${model.isHot ? 'checked' : ''}/> Đưa lên đầu trang chủ
										</label>
									</div>
								</div>
							</div>
						</security:authorize>
						<div class="form-group">
						  	<label for="shortDescription" class="col-sm-3 control-label no-padding-right">Mô tả ngắn:</label>
						  	<div class="col-sm-9">
						  		<form:textarea path="shortDescription" rows="5" cols="10" cssClass="form-control" id="shortDescription"/>
						  	</div>
						</div>
						<div class="form-group">
						  	<label for="content" class="col-sm-3 control-label no-padding-right">Nội dung:</label>
						  	<div class="col-sm-9">
						  		<form:textarea path="content" rows="5" cols="10" cssClass="form-control" id="content"/>
						  	</div>
						</div>
						<form:hidden path="id" id="newId"/>
						<div class="clearfix form-actions">
							<div class="col-md-offset-3 col-md-9">
											<c:if test="${not empty model.id}">
												<button class="btn btn-info" type="button" id="btnAddOrUpdateNew">
													<i class="ace-icon fa fa-check bigger-110"></i>
													Cập nhật bài viết
												</button>
											</c:if>
											<c:if test="${empty model.id}">
												<button class="btn btn-info" type="button" id="btnAddOrUpdateNew">
													<i class="ace-icon fa fa-check bigger-110"></i>
													Thêm bài viết
												</button>
											</c:if>

											&nbsp; &nbsp; &nbsp;
											<button class="btn" type="reset">
												<i class="ace-icon fa fa-undo bigger-110"></i>
												Hủy
											</button>
							</div>
						</div>
					</form:form>
				</div>
			</div>
		</div>
	</div>
</div>

<script src="https://cdn.ckeditor.com/4.22.1/standard/ckeditor.js"></script>
<script>
	var editor = '';
	$(document).ready(function () {
		if (typeof CKEDITOR !== 'undefined') {
			editor = CKEDITOR.replace('content', {
				versionCheck: false
			});
		}
	});

	$('#thumbnailFile').change(function () {
		var file = this.files[0];
		if (!file) return;
		var formData = new FormData();
		formData.append('file', file);
		$.ajax({
			url: '${uploadAPI}',
			type: 'POST',
			data: formData,
			processData: false,
			contentType: false,
			success: function (res) {
				$('#thumbnail').val(res.url);
				$('#thumbnailPreview').attr('src', res.url).show();
			},
			error: function (xhr) {
				var msg = (xhr.responseJSON && xhr.responseJSON.error) ? xhr.responseJSON.error : 'Upload ảnh thất bại!';
				alert(msg);
			}
		});
	});

	$('#thumbnail').on('input', function () {
		var val = $(this).val().trim();
		if (val) {
			$('#thumbnailPreview').attr('src', val).show();
		} else {
			$('#thumbnailPreview').hide();
		}
	});

	function getYoutubeEmbedUrl(url) {
		var match = url.match(/(?:youtube\.com\/(?:watch\?v=|shorts\/|embed\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/);
		return match ? 'https://www.youtube.com/embed/' + match[1] : null;
	}

	function renderVideoPreview(url) {
		var container = $('#videoPreviewContainer');
		if (!url) {
			container.empty().hide();
			return;
		}
		var ytEmbed = getYoutubeEmbedUrl(url);
		if (ytEmbed) {
			container.html('<iframe width="100%" height="236" src="' + ytEmbed + '" frameborder="0" allowfullscreen></iframe>').show();
		} else {
			container.html('<video controls style="width:100%; max-height:240px;"><source src="' + $('<div>').text(url).html() + '">Trình duyệt không hỗ trợ video.</video>').show();
		}
	}

	$(document).ready(function () {
		renderVideoPreview($('#videoUrl').val().trim());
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
				renderVideoPreview(res.url);
			},
			error: function (xhr) {
				$('#videoUploadStatus').hide();
				var msg = (xhr.responseJSON && xhr.responseJSON.error) ? xhr.responseJSON.error : 'Upload video thất bại!';
				alert(msg);
			}
		});
	});

	$('#videoUrl').on('input', function () {
		renderVideoPreview($(this).val().trim());
	});

	$('#btnAddOrUpdateNew').click(function (e) {
	    e.preventDefault();
	    $('#validationError').hide().text('');
	    var data = {};
	    var formData = $('#formSubmit').serializeArray();
	    $.each(formData, function (i, v) {
            data[""+v.name+""] = v.value;
        });
	    if (typeof CKEDITOR !== 'undefined' && CKEDITOR.instances.content) {
	    	data["content"] = CKEDITOR.instances.content.getData();
	    }
	    if ($('#isHot').length > 0) {
	    	data["isHot"] = $('#isHot').is(':checked');
	    }

	    if (!data["categoryCode"]) {
	    	showValidationError('Vui lòng chọn thể loại bài viết!');
	    	return;
	    }
	    if (!data["title"] || !data["title"].trim()) {
	    	showValidationError('Tiêu đề bài viết không được để trống!');
	    	return;
	    }
	    if (!data["shortDescription"] || !data["shortDescription"].trim()) {
	    	showValidationError('Mô tả ngắn không được để trống!');
	    	return;
	    }
	    var plainContent = $('<div>').html(data["content"] || '').text().trim();
	    if (!plainContent) {
	    	showValidationError('Nội dung bài viết không được để trống!');
	    	return;
	    }

	    var id = $('#newId').val();
	    if (id == "") {
	    	addNew(data);
	    } else {
	    	updateNew(data);
	    }
	});

	function showValidationError(msg) {
		$('#validationError').text(msg).show();
		$('html, body').animate({ scrollTop: 0 }, 200);
	}

	function addNew(data) {
		$.ajax({
            url: '${newAPI}',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify(data),
            dataType: 'json',
            success: function (result) {
            	window.location.href = "${editNewURL}?id="+result.id+"&message=insert_success";
            },
            error: function (xhr) {
            	if (xhr.status === 400 && xhr.responseText) {
            		showValidationError(xhr.responseText);
            	} else {
            		window.location.href = "${newURL}?page=1&limit=5&message=error_system";
            	}
            }
        });
	}

	function updateNew(data) {
		$.ajax({
            url: '${newAPI}',
            type: 'PUT',
            contentType: 'application/json',
            data: JSON.stringify(data),
            dataType: 'json',
            success: function (result) {
            	window.location.href = "${editNewURL}?id="+result.id+"&message=update_success";
            },
            error: function (xhr) {
            	if ((xhr.status === 400 || xhr.status === 403) && xhr.responseText) {
            		showValidationError(xhr.responseText);
            	} else {
            		window.location.href = "${editNewURL}?id="+$('#newId').val()+"&message=error_system";
            	}
            }
        });
	}
</script>
</body>
</html>
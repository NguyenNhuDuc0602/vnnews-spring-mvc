<%@include file="/common/taglib.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<c:url var="newAPI" value="/api/new"/>
<c:url var="newStatusAPI" value="/api/new/status"/>
<c:url var="newURL" value="/quan-tri/bai-viet/danh-sach"/>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>

	<head>
		<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
		<title>Danh sách bài viết</title>
	</head>

	<body>
		<div class="main-content">
		<form action="<c:url value='/quan-tri/bai-viet/danh-sach'/>" id="formSubmit" method="get">

				<div class="main-content-inner">
					<div class="breadcrumbs ace-save-state" id="breadcrumbs">
						<ul class="breadcrumb">
							<li>
								<i class="ace-icon fa fa-home home-icon"></i>
								<a href="#">Trang chủ</a>
							</li>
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
								<div class="widget-box table-filter">
									<div class="table-btn-controls">
										<div class="pull-right tableTools-container">
											<div class="dt-buttons btn-overlap btn-group">
												<c:url var="createNewURL" value="/quan-tri/bai-viet/chinh-sua"/>
												<a flag="info"
												   class="dt-button buttons-colvis btn btn-white btn-primary btn-bold" data-toggle="tooltip"
												   title='Thêm bài viết' href='${createNewURL}'>
															<span>
																<i class="fa fa-plus-circle bigger-110 purple"></i>
															</span>
												</a>
												<button id="btnDelete" type="button" onclick="warningBeforeDelete()"
														class="dt-button buttons-html5 btn btn-white btn-primary btn-bold" data-toggle="tooltip" title='Xóa bài viết'>
																<span>
																	<i class="fa fa-trash-o bigger-110 pink"></i>
																</span>
												</button>
											</div>
										</div>
									</div>
								</div>
								<div class="row">
									<div class="col-xs-12">
										<div class="table-responsive">
											<table class="table table-bordered">
												<thead>
													<tr>
														<th><input type="checkbox" id="checkAll"></th>
														<th>Tên bài viết</th>
														<th>Tác giả</th>
														<th>Trạng thái</th>
														<th>Thao tác</th>
													</tr>
												</thead>
												<tbody>
													<security:authorize access="hasRole('ADMIN')" var="isAdmin"/>
													<c:forEach var="item" items="${model.listResult}">
														<tr>
															<td><input type="checkbox" id="checkbox_${item.id}" value="${item.id}"></td>
															<td>
																<c:out value="${item.title}"/>
																<c:if test="${item.isHot}">
																	<span class="label label-danger">HOT</span>
																</c:if>
															</td>
															<td><c:out value="${item.authorName}"/></td>
															<td>
																<c:choose>
																	<c:when test="${item.status == 1}">
																		<span class="label label-warning">Chờ duyệt</span>
																	</c:when>
																	<c:when test="${item.status == 2}">
																		<span class="label label-success">Đã xuất bản</span>
																	</c:when>
																	<c:when test="${item.status == 3}">
																		<span class="label label-danger">Ẩn / Từ chối</span>
																	</c:when>
																	<c:otherwise>
																		<span class="label label-default">Nháp</span>
																	</c:otherwise>
																</c:choose>
															</td>
															<td>
																<c:url var="updateNewURL" value="/quan-tri/bai-viet/chinh-sua">
																	<c:param name="id" value="${item.id}"/>
																</c:url>
																<c:if test="${isAdmin or item.status != 2}">
																	<a class="btn btn-sm btn-primary btn-edit" data-toggle="tooltip"
																	   title="Cập nhật bài viết" href='${updateNewURL}'><i class="fa fa-pencil-square-o" aria-hidden="true"></i>
																	</a>
																</c:if>
																<c:if test="${not isAdmin and (item.status == 0 or item.status == 3)}">
																	<button type="button" class="btn btn-sm btn-warning btn-status"
																			data-id="${item.id}" data-status="1" title="Gửi duyệt">
																		<i class="fa fa-paper-plane" aria-hidden="true"></i> Gửi duyệt
																	</button>
																</c:if>
																<c:if test="${isAdmin and item.status != 2}">
																	<button type="button" class="btn btn-sm btn-success btn-status"
																			data-id="${item.id}" data-status="2" title="Duyệt & Xuất bản">
																		<i class="fa fa-check" aria-hidden="true"></i> Xuất bản
																	</button>
																</c:if>
																<c:if test="${isAdmin and item.status == 2}">
																	<button type="button" class="btn btn-sm btn-danger btn-status"
																			data-id="${item.id}" data-status="3" title="Ẩn bài viết">
																		<i class="fa fa-eye-slash" aria-hidden="true"></i> Ẩn
																	</button>
																</c:if>
															</td>
														</tr>
													</c:forEach>
												</tbody>
											</table>
											<ul class="pagination" id="pagination"></ul>
											<input type="hidden" value="" id="page" name="page"/>
											<input type="hidden" value="" id="limit" name="limit"/>
										</div>
									</div>
								</div>
							</div>
						</div>
					</div>
				</div>
		</form>
		</div>
		<!-- /.main-content -->
		<script>
			var totalPages = ${model.totalPage};
			var currentPage = ${model.page};
			$(function () {
		        window.pagObj = $('#pagination').twbsPagination({
		            totalPages: totalPages,
		            visiblePages: 10,
		            startPage: currentPage,
		            onPageClick: function (event, page) {
		            	if (currentPage != page) {
		            		$('#limit').val(2);
							$('#page').val(page);
							$('#formSubmit').submit();
						}
		            }
		        });
		    });

			function warningBeforeDelete() {
					var ids = $('tbody input[type=checkbox]:checked').map(function () {
			            return $(this).val();
			        }).get();
					if (ids.length === 0) {
						alert('Vui lòng chọn ít nhất 1 bài viết để xóa!');
						return;
					}
					swal({
					  title: "Xác nhận xóa",
					  text: "Bạn có chắc chắn muốn xóa hay không",
					  type: "warning",
					  showCancelButton: true,
					  confirmButtonClass: "btn-success",
					  cancelButtonClass: "btn-danger",
					  confirmButtonText: "Xác nhận",
					  cancelButtonText: "Hủy bỏ",
					}).then(function(isConfirm) {
					  if (isConfirm) {
							deleteNew(ids);
					  }
					});
			}
			function deleteNew(data) {
		        $.ajax({
		            url: '${newAPI}',
		            type: 'DELETE',
		            contentType: 'application/json',
		            data: JSON.stringify(data),
		            success: function (result) {
		                window.location.href = "${newURL}?page=1&limit=5&message=delete_success";
		            },
		            error: function (error) {
		            	window.location.href = "${newURL}?page=1&limit=5&message=error_system";
		            }
		        });
		    }

			$('.btn-status').click(function () {
				var id = $(this).data('id');
				var status = $(this).data('status');
				$.ajax({
					url: '${newStatusAPI}',
					type: 'PUT',
					contentType: 'application/json',
					data: JSON.stringify({id: id, status: status}),
					success: function () {
						window.location.href = "${newURL}?page=${model.page}&limit=${model.limit}&message=update_success";
					},
					error: function () {
						window.location.href = "${newURL}?page=${model.page}&limit=${model.limit}&message=error_system";
					}
				});
			});
		</script>
	</body>
	</html>
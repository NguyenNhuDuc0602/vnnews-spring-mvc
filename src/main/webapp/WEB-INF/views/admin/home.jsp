<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<title>Dashboard - Quản trị</title>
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
                <li class="active">Dashboard</li>
            </ul>
        </div>
        <div class="page-content">
            <div class="page-header">
                <h1>Tổng quan hệ thống</h1>
            </div>

            <div class="row">
                <div class="col-xs-12 infobox-container">
                    <div class="infobox infobox-blue">
                        <div class="infobox-icon">
                            <i class="ace-icon fa fa-newspaper-o"></i>
                        </div>
                        <div class="infobox-data">
                            <span class="infobox-data-number">${totalNews}</span>
                            <div class="infobox-content">Tổng bài viết</div>
                        </div>
                    </div>

                    <div class="infobox infobox-orange">
                        <div class="infobox-icon">
                            <i class="ace-icon fa fa-clock-o"></i>
                        </div>
                        <div class="infobox-data">
                            <span class="infobox-data-number">${pendingNews}</span>
                            <div class="infobox-content">Chờ duyệt</div>
                        </div>
                    </div>

                    <div class="infobox infobox-green">
                        <div class="infobox-icon">
                            <i class="ace-icon fa fa-check-circle"></i>
                        </div>
                        <div class="infobox-data">
                            <span class="infobox-data-number">${publishedNews}</span>
                            <div class="infobox-content">Đã xuất bản</div>
                        </div>
                    </div>

                    <div class="infobox infobox-red">
                        <div class="infobox-icon">
                            <i class="ace-icon fa fa-eye"></i>
                        </div>
                        <div class="infobox-data">
                            <span class="infobox-data-number">${totalViews}</span>
                            <div class="infobox-content">Tổng lượt xem</div>
                        </div>
                    </div>

                    <div class="infobox infobox-pink">
                        <div class="infobox-icon">
                            <i class="ace-icon fa fa-comments"></i>
                        </div>
                        <div class="infobox-data">
                            <span class="infobox-data-number">${totalComments}</span>
                            <div class="infobox-content">Bình luận</div>
                        </div>
                    </div>

                    <div class="infobox infobox-purple">
                        <div class="infobox-icon">
                            <i class="ace-icon fa fa-users"></i>
                        </div>
                        <div class="infobox-data">
                            <span class="infobox-data-number">${totalUsers}</span>
                            <div class="infobox-content">Tài khoản</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="space-12"></div>

            <div class="row">
                <div class="col-xs-12">
                    <div class="widget-box">
                        <div class="widget-header">
                            <h4 class="widget-title lighter smaller">
                                <i class="ace-icon fa fa-fire red"></i> Top bài viết đọc nhiều nhất
                            </h4>
                        </div>
                        <div class="widget-body">
                            <div class="widget-main no-padding">
                                <table class="table table-bordered table-striped">
                                    <thead>
                                        <tr>
                                            <th>#</th>
                                            <th>Tiêu đề</th>
                                            <th>Thể loại</th>
                                            <th>Tác giả</th>
                                            <th>Lượt xem</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${topViewedNews}" varStatus="loop">
                                            <tr>
                                                <td>${loop.index + 1}</td>
                                                <td><c:out value="${item.title}"/></td>
                                                <td><c:out value="${item.categoryName}"/></td>
                                                <td><c:out value="${item.authorName}"/></td>
                                                <td><span class="badge badge-info">${item.viewCount}</span></td>
                                            </tr>
                                        </c:forEach>
                                        <c:if test="${empty topViewedNews}">
                                            <tr>
                                                <td colspan="5" class="center text-muted">Chưa có bài viết xuất bản.</td>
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
    </div>
</div>
</body>
</html>

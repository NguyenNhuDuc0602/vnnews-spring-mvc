<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>

<!-- Navigation -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark fixed-top shadow-sm">
    <div class="container">
        <a class="navbar-brand font-weight-bold text-uppercase" href="<c:url value='/trang-chu'/>">
            <span class="text-danger">VN</span>News
        </a>
        <button class="navbar-toggler" type="button" data-toggle="collapse" data-target="#navbarResponsive"
                aria-controls="navbarResponsive" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarResponsive">
            <ul class="navbar-nav mr-auto">
                <li class="nav-item ${empty currentCategory ? 'active' : ''}">
                    <a class="nav-link" href="<c:url value='/trang-chu'/>">Trang chủ</a>
                </li>
                <c:forEach var="cat" items="${categories}">
                    <li class="nav-item ${currentCategory == cat.key ? 'active' : ''}">
                        <a class="nav-link" href="<c:url value='/trang-chu?category=${cat.key}'/>">${cat.value}</a>
                    </li>
                </c:forEach>
            </ul>

            <form class="form-inline my-2 my-lg-0 mr-3" action="<c:url value='/trang-chu'/>" method="get">
                <div class="input-group input-group-sm">
                    <input class="form-control" type="search" name="keyword"
                           value="${keyword}" placeholder="Tìm kiếm tin tức..." aria-label="Search">
                    <div class="input-group-append">
                        <button class="btn btn-outline-light" type="submit">Tìm</button>
                    </div>
                </div>
            </form>

            <ul class="navbar-nav">
                <security:authorize access="isAnonymous()">
                    <li class="nav-item">
                        <a class="nav-link" href="<c:url value='/dang-nhap'/>">Đăng nhập</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<c:url value='/dang-ky'/>">Đăng ký</a>
                    </li>
                </security:authorize>
                <security:authorize access="isAuthenticated()">
                    <security:authorize access="hasAnyRole('ADMIN', 'EDITOR')">
                        <li class="nav-item">
                            <a class="nav-link text-warning" href="<c:url value='/quan-tri/trang-chu'/>">Quản trị</a>
                        </li>
                    </security:authorize>
                    <li class="nav-item">
                        <a class="nav-link text-light" href="<c:url value='/tai-khoan'/>">
                            Xin chào, <security:authentication property="principal.fullName"/>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<c:url value='/thoat'/>">Thoát</a>
                    </li>
                </security:authorize>
            </ul>
        </div>
    </div>
</nav>

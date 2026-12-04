<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title><sitemesh:write property='title' default='Trang chủ' /></title>

    <!-- Bootstrap core CSS -->
    <link href="<c:url value='/template/web/vendor/bootstrap/css/bootstrap.min.css'/>" rel="stylesheet">

    <!-- Custom styles for this template -->
    <link href="<c:url value='/template/web/css/small-business.css'/>" rel="stylesheet">

    <sitemesh:write property='head' />
</head>
<body class="d-flex flex-column min-vh-100">

    <%@ include file="/common/web/header.jsp" %>

    <!-- Page Content -->
    <sitemesh:write property='body' />

    <%@ include file="/common/web/footer.jsp" %>

    <!-- Bootstrap core JavaScript -->
    <script src="<c:url value='/template/web/vendor/jquery/jquery.min.js'/>"></script>
    <script src="<c:url value='/template/web/vendor/bootstrap/js/bootstrap.bundle.min.js'/>"></script>

</body>
</html>

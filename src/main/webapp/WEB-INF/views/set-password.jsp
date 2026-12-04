<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Đặt mật khẩu - VNNews</title>
    <link href="<c:url value='/template/web/vendor/bootstrap/css/bootstrap.min.css'/>" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #f5f7fa 0%, #e4e9f2 100%);
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
        }
        .auth-card {
            border: none;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
        }
        .auth-brand {
            font-size: 1.8rem;
            font-weight: 800;
            letter-spacing: -0.5px;
        }
        .auth-input {
            border-radius: 10px;
            padding: 10px 14px;
            height: auto;
            border-color: #dde2e8;
        }
        .btn-auth-primary {
            background-color: #9f224e;
            border-color: #9f224e;
            color: #fff;
            border-radius: 10px;
            padding: 10px;
            font-weight: 600;
        }
        .btn-auth-primary:hover {
            background-color: #7d183c;
            border-color: #7d183c;
            color: #fff;
        }
    </style>
</head>
<body class="d-flex align-items-center justify-content-center" style="min-height: 100vh;">

<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-5 col-lg-4">
            <div class="card auth-card">
                <div class="card-body p-4 p-md-5">
                    <div class="text-center mb-4">
                        <a href="<c:url value='/trang-chu'/>" class="auth-brand text-decoration-none">
                            <span style="color: #9f224e;">VN</span><span class="text-dark">News</span>
                        </a>
                        <p class="text-muted small mt-1 mb-0">Thiết lập mật khẩu tài khoản</p>
                    </div>

                    <c:if test="${not empty error}">
                        <div class="alert alert-danger py-2 small">${error}</div>
                    </c:if>

                    <c:if test="${valid}">
                        <form action="<c:url value='/dat-mat-khau'/>" method="post">
                            <input type="hidden" name="token" value="<c:out value='${token}'/>"/>
                            <div class="form-group">
                                <label class="small font-weight-bold text-secondary">Mật khẩu mới</label>
                                <input type="password" name="newPassword" class="form-control auth-input"
                                       placeholder="Ít nhất 6 ký tự" minlength="6" required>
                            </div>
                            <div class="form-group">
                                <label class="small font-weight-bold text-secondary">Xác nhận mật khẩu</label>
                                <input type="password" name="confirmPassword" class="form-control auth-input"
                                       placeholder="Nhập lại mật khẩu" minlength="6" required>
                            </div>
                            <button type="submit" class="btn btn-auth-primary btn-block mt-3">Xác nhận đặt mật khẩu</button>
                        </form>
                    </c:if>

                    <div class="text-center mt-4">
                        <a href="<c:url value='/dang-nhap'/>" class="small text-muted">&larr; Quay lại đăng nhập</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>

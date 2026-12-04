<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Đăng nhập - VNNews</title>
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
        .auth-input:focus {
            border-color: #9f224e;
            box-shadow: 0 0 0 0.15rem rgba(159, 34, 78, 0.15);
        }
        .btn-auth-primary {
            background-color: #9f224e;
            border-color: #9f224e;
            color: #fff;
            border-radius: 10px;
            padding: 10px;
            font-weight: 600;
            transition: background-color 0.2s ease;
        }
        .btn-auth-primary:hover {
            background-color: #7d183c;
            border-color: #7d183c;
            color: #fff;
        }
        .divider {
            display: flex;
            align-items: center;
            text-align: center;
            color: #8c95a0;
            font-size: 0.85rem;
            margin: 18px 0;
        }
        .divider::before,
        .divider::after {
            content: '';
            flex: 1;
            border-bottom: 1px solid #e5e8ec;
        }
        .divider:not(:empty)::before { margin-right: 12px; }
        .divider:not(:empty)::after { margin-left: 12px; }
        .btn-google {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            background-color: #ffffff;
            color: #3c4043;
            border: 1px solid #dadce0;
            border-radius: 10px;
            padding: 10px 16px;
            font-weight: 500;
            font-size: 0.95rem;
            text-decoration: none !important;
            transition: background-color 0.15s ease, box-shadow 0.15s ease;
        }
        .btn-google:hover {
            background-color: #f8f9fa;
            color: #202124;
            box-shadow: 0 2px 6px rgba(0, 0, 0, 0.08);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="row justify-content-center align-items-center min-vh-100 py-4">
            <div class="col-md-5 col-lg-4">
                <div class="card auth-card">
                    <div class="card-body p-4 p-md-5">
                        <div class="text-center mb-4">
                            <div class="auth-brand">
                                <span style="color:#9f224e;">VN</span><span class="text-dark">News</span>
                            </div>
                            <p class="text-muted small mb-0">Đăng nhập để bình luận và lưu tin tức</p>
                        </div>

                        <c:if test="${param.incorrectAccount != null}">
                            <div class="alert alert-danger py-2 small">
                                Sai tên đăng nhập hoặc mật khẩu!
                            </div>
                        </c:if>
                        <c:if test="${param.oauthError != null}">
                            <div class="alert alert-danger py-2 small">
                                Đăng nhập bằng Google thất bại! Vui lòng kiểm tra lại hoặc thử lại sau.
                            </div>
                        </c:if>
                        <c:if test="${param.accessDenied != null}">
                            <div class="alert alert-warning py-2 small">
                                Bạn không có quyền truy cập trang này!
                            </div>
                        </c:if>
                        <c:if test="${param.registerSuccess != null}">
                            <div class="alert alert-success py-2 small">
                                Đăng ký thành công! Vui lòng đăng nhập.
                            </div>
                        </c:if>
                        <c:if test="${param.resetSuccess != null}">
                            <div class="alert alert-success py-2 small">
                                Đặt mật khẩu thành công! Vui lòng đăng nhập.
                            </div>
                        </c:if>

                        <form action="<c:url value='/j_spring_security_check'/>" method="post">
                            <div class="form-group mb-3">
                                <label for="userName" class="small font-weight-bold text-secondary">Tên đăng nhập</label>
                                <input type="text" class="form-control auth-input" id="userName" name="j_username" placeholder="Nhập username" required>
                            </div>
                            <div class="form-group mb-4">
                                <label for="password" class="small font-weight-bold text-secondary">Mật khẩu</label>
                                <input type="password" class="form-control auth-input" id="password" name="j_password" placeholder="Nhập mật khẩu" required>
                            </div>
                            <button type="submit" class="btn btn-auth-primary btn-block w-100">Đăng nhập</button>
                        </form>

                        <div class="divider">Hoặc</div>

                        <a href="<c:url value='/oauth2/authorization/google'/>" class="btn-google w-100">
                            <svg width="18" height="18" viewBox="0 0 48 48">
                                <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
                                <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
                                <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>
                                <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
                            </svg>
                            <span>Đăng nhập bằng Google</span>
                        </a>

                        <div class="text-center mt-4 small">
                            <span class="text-muted">Chưa có tài khoản?</span>
                            <a href="<c:url value='/dang-ky'/>" class="font-weight-bold" style="color:#9f224e;">Đăng ký ngay</a>
                        </div>
                        <div class="text-center mt-2 small">
                            <a href="<c:url value='/trang-chu'/>" class="text-muted">&larr; Quay về trang chủ</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>

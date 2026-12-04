<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>

<!-- Footer -->
<footer class="bg-dark text-light pt-5 pb-4 mt-auto border-top border-secondary">
    <div class="container">
        <div class="row">
            <!-- Cột 1: Thương hiệu -->
            <div class="col-md-5 mb-4 mb-md-0">
                <h5 class="font-weight-bold text-uppercase mb-3" style="letter-spacing: 0.5px;">
                    <span class="text-danger">VN</span><span class="text-white">News</span>
                </h5>
                <p class="small text-white-50 mb-2" style="line-height: 1.65;">
                    Cổng thông tin điện tử tổng hợp — Cập nhật tin tức thời sự, kinh tế, công nghệ,
                    thể thao, đời sống và video ngắn VNNews GO nhanh chóng, chính xác 24/7.
                </p>
            </div>

            <!-- Cột 2: Chuyên mục & Liên kết nhanh -->
            <div class="col-6 col-md-3 mb-4 mb-md-0">
                <h6 class="font-weight-bold text-uppercase text-white mb-3 small">Khám phá</h6>
                <ul class="list-unstyled small mb-0">
                    <li class="mb-2"><a href="<c:url value='/trang-chu'/>" class="text-white-50">Trang chủ</a></li>
                    <li class="mb-2"><a href="<c:url value='/vnews-go'/>" class="text-info font-weight-bold">&#9654; VNNews GO</a></li>
                    <li class="mb-2"><a href="<c:url value='/trang-chu?category=thoi-su'/>" class="text-white-50">Thời sự</a></li>
                    <li class="mb-2"><a href="<c:url value='/trang-chu?category=cong-nghe'/>" class="text-white-50">Công nghệ</a></li>
                    <li><a href="<c:url value='/trang-chu?category=kinh-doanh'/>" class="text-white-50">Kinh doanh</a></li>
                </ul>
            </div>

            <!-- Cột 3: Tòa soạn & Liên hệ -->
            <div class="col-6 col-md-4">
                <h6 class="font-weight-bold text-uppercase text-white mb-3 small">Tòa soạn &amp; Liên hệ</h6>
                <ul class="list-unstyled small text-white-50 mb-0" style="line-height: 1.8;">
                    <li>Địa chỉ: Tầng 10, Tòa nhà VNNews, Hà Nội</li>
                    <li>Đường dây nóng: <strong class="text-light">1900 2026</strong></li>
                    <li>Email: <a href="mailto:toasoan@vnnews.vn" class="text-light">toasoan@vnnews.vn</a></li>
                    <li>Hợp tác truyền thông: <a href="mailto:ads@vnnews.vn" class="text-light">ads@vnnews.vn</a></li>
                </ul>
            </div>
        </div>

        <div class="border-top border-secondary pt-3 mt-4 d-flex flex-column flex-sm-row justify-content-between align-items-center small text-white-50">
            <div>&copy; 2026 <strong class="text-white">VNNews</strong>. All rights reserved.</div>
            <div class="mt-2 mt-sm-0">Báo điện tử tiếng Việt &middot; 2026</div>
        </div>
    </div>
</footer>

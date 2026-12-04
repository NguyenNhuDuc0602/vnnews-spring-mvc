<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/common/taglib.jsp" %>
<c:url var="weatherAPI" value="/api/weather"/>

<!-- Tầng 1: Topbar (Logo, Thời tiết, Thứ ngày tháng, Tìm kiếm, Tài khoản) -->
<header class="bg-dark text-light border-bottom border-secondary" style="position: relative; z-index: 1035;">
    <div class="container py-2">
        <div class="d-flex flex-wrap align-items-center justify-content-between">
            <div class="d-flex align-items-center flex-wrap">
                <a class="navbar-brand font-weight-bold text-uppercase mr-3 mb-0 p-0" style="font-size: 1.4rem; letter-spacing: 0.5px;"
                   href="<c:url value='/trang-chu'/>">
                    <span class="text-danger">VN</span><span class="text-white">News</span>
                </a>

                <!-- Widget Thời tiết -->
                <div class="dropdown border-left border-secondary pl-3 mr-3">
                    <a class="text-light text-decoration-none dropdown-toggle d-flex align-items-center" href="#"
                       id="weatherDropdown" role="button" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false"
                       title="Xem và chọn khu vực thời tiết" style="font-size: 0.9rem;">
                        <span id="weatherCity" class="text-white-50 mr-1">Hà Nội</span>
                        <span id="weatherIcon" class="mr-1">⛅</span>
                        <span id="weatherTemp" class="font-weight-bold text-white">--°C</span>
                    </a>
                    <div class="dropdown-menu p-3 shadow-sm" aria-labelledby="weatherDropdown" style="min-width: 250px; z-index: 1040;">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <strong id="weatherDetailCity" class="text-dark">Hà Nội</strong>
                            <span id="weatherDetailDesc" class="badge badge-info">--</span>
                        </div>
                        <div class="small text-muted mb-2">
                            <div>Độ ẩm: <strong id="weatherHumidity">--%</strong></div>
                            <div>Gió: <strong id="weatherWind">-- km/h</strong></div>
                        </div>
                        <hr class="my-2">
                        <div class="form-group mb-2">
                            <label for="weatherCitySelect" class="small font-weight-bold text-dark mb-1">Chọn khu vực:</label>
                            <select class="form-control form-control-sm" id="weatherCitySelect">
                                <option value="hanoi">Hà Nội</option>
                                <option value="hcm">TP. Hồ Chí Minh</option>
                                <option value="danang">Đà Nẵng</option>
                                <option value="haiphong">Hải Phòng</option>
                                <option value="cantho">Cần Thơ</option>
                                <option value="hue">Huế</option>
                                <option value="nhatrang">Nha Trang</option>
                                <option value="dalat">Đà Lạt</option>
                            </select>
                        </div>
                        <button type="button" class="btn btn-outline-primary btn-sm btn-block" id="btnWeatherGeo">
                            📍 Dùng vị trí hiện tại
                        </button>
                    </div>
                </div>

                <!-- Thứ, ngày/tháng/năm -->
                <span id="currentVnDate" class="border-left border-secondary pl-3 text-white-50 small d-none d-lg-inline"></span>
            </div>

            <div class="d-flex flex-wrap align-items-center justify-content-between mt-2 mt-md-0 flex-grow-1 flex-md-grow-0" style="gap: 8px;">
                <form class="form-inline flex-grow-1 flex-md-grow-0 mr-md-2" action="<c:url value='/trang-chu'/>" method="get">
                    <div class="input-group input-group-sm w-100">
                        <input class="form-control" type="search" name="keyword"
                               value="${keyword}" placeholder="Tìm kiếm tin tức..." aria-label="Search">
                        <div class="input-group-append">
                            <button class="btn btn-outline-light" type="submit">Tìm</button>
                        </div>
                    </div>
                </form>

                <div class="d-flex flex-wrap align-items-center small">
                    <security:authorize access="isAnonymous()">
                        <a class="text-light mr-3" href="<c:url value='/dang-nhap'/>">Đăng nhập</a>
                        <a class="btn btn-sm btn-danger" href="<c:url value='/dang-ky'/>">Đăng ký</a>
                    </security:authorize>
                    <security:authorize access="isAuthenticated()">
                        <security:authorize access="hasAnyRole('ADMIN', 'EDITOR')">
                            <a class="btn btn-sm btn-warning font-weight-bold text-dark mr-3"
                               href="<c:url value='/quan-tri/trang-chu'/>"
                               title="Quay lại trang quản trị">
                                &#9881; Dashboard
                            </a>
                        </security:authorize>
                        <a class="text-light font-weight-bold mr-3" href="<c:url value='/tai-khoan'/>">
                            Xin chào, <security:authentication property="principal.fullName"/>
                        </a>
                        <a class="text-white-50" href="<c:url value='/thoat'/>">Thoát</a>
                    </security:authorize>
                </div>
            </div>
        </div>
    </div>
</header>

<!-- Tầng 2: Thanh chuyên mục 1 dòng + nút ☰ Tất cả chuyên mục (sticky khi cuộn) -->
<nav class="navbar navbar-dark bg-dark border-bottom border-secondary shadow-sm sticky-top py-1">
    <div class="container d-flex flex-nowrap align-items-center justify-content-between">
        <ul class="navbar-nav flex-row flex-nowrap overflow-hidden mr-2" style="white-space: nowrap; flex: 1 1 auto; min-width: 0; overflow: hidden;">
            <li class="nav-item">
                <a class="nav-link px-2 font-weight-bold text-info" href="<c:url value='/vnews-go'/>">&#9654; VNNews GO</a>
            </li>
            <li class="nav-item ${empty currentCategory ? 'active' : ''}">
                <a class="nav-link px-2 font-weight-bold ${empty currentCategory ? 'text-warning' : 'text-light'}"
                   href="<c:url value='/trang-chu'/>">Trang chủ</a>
            </li>
            <c:forEach var="cat" items="${categories}">
                <li class="nav-item ${currentCategory == cat.key ? 'active' : ''}">
                    <a class="nav-link px-2 ${currentCategory == cat.key ? 'text-warning font-weight-bold' : 'text-light'}"
                       href="<c:url value='/trang-chu?category=${cat.key}'/>">${cat.value}</a>
                </li>
            </c:forEach>
        </ul>
        <button type="button" id="btnAllCategories" class="btn btn-link text-light p-1 ml-2 flex-shrink-0"
                title="Tất cả chuyên mục" aria-expanded="false"
                style="font-size: 1.2rem; line-height: 1; text-decoration: none;">
            &#9776;
        </button>
    </div>

    <!-- Mega-menu Tất cả chuyên mục -->
    <div id="allCategoriesMenu" class="bg-white text-dark border-bottom shadow"
         style="display: none; position: absolute; left: 0; right: 0; top: 100%; z-index: 1030;">
        <div class="container py-3">
            <div class="d-flex justify-content-between align-items-center border-bottom pb-2 mb-3">
                <h6 class="m-0 font-weight-bold">Tất cả chuyên mục</h6>
                <button type="button" id="btnCloseCategories" class="btn btn-link btn-sm text-muted p-0" style="text-decoration: none;">
                    Đóng &#10005;
                </button>
            </div>
            <div class="row">
                <div class="col-6 col-sm-4 col-md-3 mb-2">
                    <a class="d-block py-1 ${empty currentCategory ? 'text-danger font-weight-bold' : 'text-dark'}"
                       href="<c:url value='/trang-chu'/>">Trang chủ</a>
                </div>
                <c:forEach var="cat" items="${categories}">
                    <div class="col-6 col-sm-4 col-md-3 mb-2">
                        <a class="d-block py-1 ${currentCategory == cat.key ? 'text-danger font-weight-bold' : 'text-dark'}"
                           href="<c:url value='/trang-chu?category=${cat.key}'/>">${cat.value}</a>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
</nav>

<script>
document.addEventListener('DOMContentLoaded', function () {
    // Toggle bảng Tất cả chuyên mục (nút ☰)
    var btnAllCat = document.getElementById('btnAllCategories');
    var btnCloseCat = document.getElementById('btnCloseCategories');
    var allCatMenu = document.getElementById('allCategoriesMenu');
    if (btnAllCat && allCatMenu) {
        btnAllCat.addEventListener('click', function (e) {
            e.stopPropagation();
            var isOpen = allCatMenu.style.display === 'block';
            allCatMenu.style.display = isOpen ? 'none' : 'block';
            btnAllCat.setAttribute('aria-expanded', String(!isOpen));
        });
        if (btnCloseCat) {
            btnCloseCat.addEventListener('click', function () {
                allCatMenu.style.display = 'none';
                btnAllCat.setAttribute('aria-expanded', 'false');
            });
        }
        allCatMenu.addEventListener('click', function (e) {
            e.stopPropagation();
        });
        document.addEventListener('click', function () {
            if (allCatMenu.style.display === 'block') {
                allCatMenu.style.display = 'none';
                btnAllCat.setAttribute('aria-expanded', 'false');
            }
        });
    }

    // Hiển thị thứ, ngày/tháng/năm tiếng Việt
    var dateEl = document.getElementById('currentVnDate');
    if (dateEl) {
        var days = ['Chủ nhật', 'Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy'];
        var now = new Date();
        dateEl.textContent = days[now.getDay()] + ', ' + now.getDate() + '/' + (now.getMonth() + 1) + '/' + now.getFullYear();
    }

    var apiBase = '${weatherAPI}';
    var STORAGE_KEY = 'vnnews_weather_pref';
    var citySelect = document.getElementById('weatherCitySelect');
    var geoBtn = document.getElementById('btnWeatherGeo');

    function renderWeather(data) {
        if (!data) return;
        document.getElementById('weatherIcon').textContent = data.icon || '⛅';
        document.getElementById('weatherTemp').textContent = Math.round(data.temperature) + '°C';
        document.getElementById('weatherCity').textContent = data.city || '';
        document.getElementById('weatherDetailCity').textContent = data.city || '';
        document.getElementById('weatherDetailDesc').textContent = data.description || '';
        document.getElementById('weatherHumidity').textContent = data.humidity + '%';
        document.getElementById('weatherWind').textContent = data.windSpeed + ' km/h';
    }

    function loadWeather(params) {
        var query = new URLSearchParams();
        if (params.lat != null && params.lon != null) {
            query.set('lat', params.lat);
            query.set('lon', params.lon);
            if (params.city) query.set('city', params.city);
        } else if (params.city) {
            query.set('city', params.city);
        }
        fetch(apiBase + '?' + query.toString())
            .then(function (res) {
                if (!res.ok) throw new Error('Weather error');
                return res.json();
            })
            .then(renderWeather)
            .catch(function () {
                document.getElementById('weatherTemp').textContent = '--°C';
            });
    }

    var saved = null;
    try {
        saved = JSON.parse(localStorage.getItem(STORAGE_KEY));
    } catch (e) {}

    if (saved && saved.city && !saved.lat && citySelect) {
        citySelect.value = saved.city;
    }
    loadWeather(saved || { city: 'hanoi' });

    if (citySelect) {
        citySelect.addEventListener('click', function (e) { e.stopPropagation(); });
        citySelect.addEventListener('change', function () {
            var pref = { city: this.value };
            localStorage.setItem(STORAGE_KEY, JSON.stringify(pref));
            loadWeather(pref);
        });
    }

    if (geoBtn) {
        geoBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            geoBtn.disabled = true;

            function fallbackIpLocation() {
                fetch('https://ipapi.co/json/')
                    .then(function (res) { return res.json(); })
                    .then(function (ipData) {
                        if (ipData && ipData.latitude && ipData.longitude) {
                            var pref = {
                                lat: ipData.latitude,
                                lon: ipData.longitude,
                                city: ipData.city || 'Vị trí của bạn'
                            };
                            localStorage.setItem(STORAGE_KEY, JSON.stringify(pref));
                            loadWeather(pref);
                        } else {
                            alert('Không thể lấy vị trí. Vui lòng chọn thành phố từ danh sách.');
                        }
                        geoBtn.disabled = false;
                    })
                    .catch(function () {
                        alert('Không thể lấy vị trí. Vui lòng chọn thành phố từ danh sách.');
                        geoBtn.disabled = false;
                    });
            }

            if (!navigator.geolocation) {
                fallbackIpLocation();
                return;
            }
            navigator.geolocation.getCurrentPosition(
                function (pos) {
                    var pref = {
                        lat: pos.coords.latitude,
                        lon: pos.coords.longitude,
                        city: 'Vị trí của bạn'
                    };
                    localStorage.setItem(STORAGE_KEY, JSON.stringify(pref));
                    loadWeather(pref);
                    geoBtn.disabled = false;
                },
                function () {
                    fallbackIpLocation();
                },
                { timeout: 5000 }
            );
        });
    }
});
</script>

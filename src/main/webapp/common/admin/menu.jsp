<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@include file="/common/taglib.jsp"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<div id="sidebar" class="sidebar responsive ace-save-state">
    <script type="text/javascript">
        try{ace.settings.loadState('sidebar')}catch(e){}
    </script>
    <ul class="nav nav-list">
        <li>
            <a href='<c:url value="/quan-tri/trang-chu"/>'>
                <i class="menu-icon fa fa-tachometer"></i>
                <span class="menu-text">Dashboard</span>
            </a>
            <b class="arrow"></b>
        </li>

        <li>
            <a href="#" class="dropdown-toggle">
                <i class="menu-icon fa fa-newspaper-o"></i>
                <span class="menu-text">Quản lý bài viết</span>
                <b class="arrow fa fa-angle-down"></b>
            </a>
            <b class="arrow"></b>
            <ul class="submenu">
                <li>
                    <a href='<c:url value="/quan-tri/bai-viet/danh-sach?page=1&limit=5"/>'>
                        <i class="menu-icon fa fa-caret-right"></i>
                        DS bài viết
                    </a>
                    <b class="arrow"></b>
                </li>
                <li>
                    <a href='<c:url value="/quan-tri/bai-viet/chinh-sua"/>'>
                        <i class="menu-icon fa fa-caret-right"></i>
                        Thêm bài viết
                    </a>
                    <b class="arrow"></b>
                </li>
            </ul>
        </li>

        <li>
            <a href="#" class="dropdown-toggle">
                <i class="menu-icon fa fa-play-circle"></i>
                <span class="menu-text">Quản lý VNNews GO</span>
                <b class="arrow fa fa-angle-down"></b>
            </a>
            <b class="arrow"></b>
            <ul class="submenu">
                <li>
                    <a href='<c:url value="/quan-tri/vnews-go/danh-sach"/>'>
                        <i class="menu-icon fa fa-caret-right"></i>
                        DS video ngắn
                    </a>
                    <b class="arrow"></b>
                </li>
                <li>
                    <a href='<c:url value="/quan-tri/vnews-go/chinh-sua"/>'>
                        <i class="menu-icon fa fa-caret-right"></i>
                        Thêm video ngắn
                    </a>
                    <b class="arrow"></b>
                </li>
            </ul>
        </li>

        <security:authorize access="hasRole('ADMIN')">
            <li>
                <a href='<c:url value="/quan-tri/the-loai/danh-sach"/>'>
                    <i class="menu-icon fa fa-folder-open"></i>
                    <span class="menu-text">Quản lý chuyên mục</span>
                </a>
                <b class="arrow"></b>
            </li>
            <li>
                <a href='<c:url value="/quan-tri/binh-luan/danh-sach"/>'>
                    <i class="menu-icon fa fa-comments"></i>
                    <span class="menu-text">Quản lý bình luận</span>
                </a>
                <b class="arrow"></b>
            </li>
            <li>
                <a href='<c:url value="/quan-tri/nguoi-dung/danh-sach"/>'>
                    <i class="menu-icon fa fa-users"></i>
                    <span class="menu-text">Quản lý tài khoản</span>
                </a>
                <b class="arrow"></b>
            </li>
        </security:authorize>

        <li>
            <a href='<c:url value="/trang-chu"/>'>
                <i class="menu-icon fa fa-globe"></i>
                <span class="menu-text">Xem trang đọc tin</span>
            </a>
            <b class="arrow"></b>
        </li>
    </ul>
    <div class="sidebar-toggle sidebar-collapse">
        <i class="ace-icon fa fa-angle-double-left ace-save-state" data-icon1="ace-icon fa fa-angle-double-left" data-icon2="ace-icon fa fa-angle-double-right"></i>
    </div>
</div>

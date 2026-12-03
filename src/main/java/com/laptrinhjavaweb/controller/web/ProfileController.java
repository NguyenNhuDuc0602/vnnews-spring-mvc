package com.laptrinhjavaweb.controller.web;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import com.laptrinhjavaweb.service.ICategoryService;
import com.laptrinhjavaweb.service.ICommentService;
import com.laptrinhjavaweb.service.IProfileNewsService;
import com.laptrinhjavaweb.service.IUserService;

@Controller
public class ProfileController {

    @Autowired
    private IUserService userService;

    @Autowired
    private ICommentService commentService;

    @Autowired
    private ICategoryService categoryService;

    @Autowired
    private IProfileNewsService profileNewsService;

    @RequestMapping(value = "/tai-khoan", method = RequestMethod.GET)
    public ModelAndView profilePage(@RequestParam(value = "tab", defaultValue = "info") String tab) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal())) {
            return new ModelAndView("redirect:/dang-nhap");
        }
        String username = auth.getName();
        ModelAndView mav = new ModelAndView("web/profile");
        mav.addObject("categories", categoryService.findAll());
        mav.addObject("user", userService.findByUserName(username));
        mav.addObject("comments", commentService.findByUserName(username));
        mav.addObject("savedCount", profileNewsService.countSavedNews(username));
        mav.addObject("viewedCount", profileNewsService.countViewedNews(username));
        if ("saved".equals(tab)) {
            mav.addObject("savedNews", profileNewsService.findSavedNews(username));
        } else if ("viewed".equals(tab)) {
            mav.addObject("viewedNews", profileNewsService.findViewedNews(username));
        }
        mav.addObject("tab", tab);
        return mav;
    }
}

package com.laptrinhjavaweb.controller.web;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import com.laptrinhjavaweb.dto.NewDTO;
import com.laptrinhjavaweb.dto.UserDTO;
import com.laptrinhjavaweb.service.ICategoryService;
import com.laptrinhjavaweb.service.ICommentService;
import com.laptrinhjavaweb.service.INewService;
import com.laptrinhjavaweb.service.IProfileNewsService;
import com.laptrinhjavaweb.service.IShortVideoService;
import com.laptrinhjavaweb.service.IUserService;

@Controller(value = "homeControllerOfWeb")
public class HomeController {

    @Autowired
    private INewService newService;

    @Autowired
    private IShortVideoService shortVideoService;

    @Autowired
    private ICategoryService categoryService;

    @Autowired
    private IUserService userService;

    @Autowired
    private ICommentService commentService;

    @Autowired
    private IProfileNewsService profileNewsService;

    @RequestMapping(value = "/trang-chu", method = RequestMethod.GET)
    public ModelAndView homePage(@RequestParam(value = "category", required = false) String category,
                                 @RequestParam(value = "keyword", required = false) String keyword,
                                 @RequestParam(value = "page", defaultValue = "1") int page,
                                 @RequestParam(value = "limit", defaultValue = "6") int limit) {
        ModelAndView mav = new ModelAndView("web/home");
        mav.addObject("categories", categoryService.findAll());
        mav.addObject("model", newService.findPublishedNews(category, keyword, page, limit));
        mav.addObject("mostViewed", newService.findMostViewedNews());
        if ((category == null || category.trim().isEmpty()) && (keyword == null || keyword.trim().isEmpty())) {
            mav.addObject("hotNews", newService.findHotNews());
        }
        mav.addObject("currentCategory", category);
        mav.addObject("keyword", keyword);
        return mav;
    }

    @RequestMapping(value = "/bai-viet/{slug}", method = RequestMethod.GET)
    public ModelAndView detailBySlug(@PathVariable("slug") String slug) {
        return renderDetail(newService.findPublishedBySlugAndIncreaseView(slug));
    }

    @RequestMapping(value = "/chi-tiet", method = RequestMethod.GET)
    public ModelAndView detailById(@RequestParam("id") Long id) {
        return renderDetail(newService.findPublishedByIdAndIncreaseView(id));
    }

    private ModelAndView renderDetail(NewDTO article) {
        if (article == null) {
            return new ModelAndView("redirect:/trang-chu");
        }
        ModelAndView mav = new ModelAndView("web/detail");
        boolean isSaved = false;
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.isAuthenticated() && !"anonymousUser".equals(auth.getPrincipal())) {
            profileNewsService.recordView(auth.getName(), article.getId());
            isSaved = profileNewsService.isSaved(auth.getName(), article.getId());
        }
        mav.addObject("categories", categoryService.findAll());
        mav.addObject("article", article);
        mav.addObject("isSaved", isSaved);
        mav.addObject("comments", commentService.findByNewsId(article.getId()));
        mav.addObject("relatedNews", newService.findRelatedNews(article.getCategoryCode(), article.getId()));
        mav.addObject("mostViewed", newService.findMostViewedNews());
        return mav;
    }

    @RequestMapping(value = "/vnews-go", method = RequestMethod.GET)
    public ModelAndView vnewsGoPage(@RequestParam(value = "category", required = false) String category,
                                    @RequestParam(value = "keyword", required = false) String keyword) {
        ModelAndView mav = new ModelAndView("web/vnews-go");
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String currentUsername = (auth != null && auth.isAuthenticated() && !"anonymousUser".equals(auth.getPrincipal()))
                ? auth.getName()
                : null;
        mav.addObject("videos", shortVideoService.findPublished(category, keyword, currentUsername));
        mav.addObject("categories", categoryService.findAll());
        mav.addObject("currentCategory", category);
        mav.addObject("keyword", keyword);
        return mav;
    }

    @RequestMapping(value = "/dang-ky", method = RequestMethod.GET)
    public ModelAndView registerPage() {
        ModelAndView mav = new ModelAndView("register");
        mav.addObject("model", new UserDTO());
        return mav;
    }

    @RequestMapping(value = "/dang-ky", method = RequestMethod.POST)
    public ModelAndView registerSubmit(@ModelAttribute("model") UserDTO userDTO) {
        try {
            userService.register(userDTO);
            return new ModelAndView("redirect:/dang-nhap?registerSuccess");
        } catch (IllegalArgumentException | IllegalStateException e) {
            ModelAndView mav = new ModelAndView("register");
            mav.addObject("model", userDTO);
            mav.addObject("error", e.getMessage());
            return mav;
        }
    }

    @RequestMapping(value = "/dang-nhap", method = RequestMethod.GET)
    public ModelAndView loginPage() {
        return new ModelAndView("login");
    }

    @RequestMapping(value = "/dat-mat-khau", method = RequestMethod.GET)
    public ModelAndView setPasswordPage(@RequestParam(value = "token", required = false) String token) {
        ModelAndView mav = new ModelAndView("set-password");
        boolean valid = userService.isValidResetToken(token);
        mav.addObject("valid", valid);
        mav.addObject("token", token);
        if (!valid) {
            mav.addObject("error", "Link đặt mật khẩu không hợp lệ hoặc đã hết hạn!");
        }
        return mav;
    }

    @RequestMapping(value = "/dat-mat-khau", method = RequestMethod.POST)
    public ModelAndView setPasswordSubmit(@RequestParam("token") String token,
                                          @RequestParam("newPassword") String newPassword,
                                          @RequestParam("confirmPassword") String confirmPassword) {
        try {
            userService.resetPasswordByToken(token, newPassword, confirmPassword);
            return new ModelAndView("redirect:/dang-nhap?resetSuccess");
        } catch (IllegalArgumentException e) {
            ModelAndView mav = new ModelAndView("set-password");
            mav.addObject("valid", userService.isValidResetToken(token));
            mav.addObject("token", token);
            mav.addObject("error", e.getMessage());
            return mav;
        }
    }

    @RequestMapping(value = "/accessDenied", method = RequestMethod.GET)
    public ModelAndView accessDenied() {
        return new ModelAndView("redirect:/dang-nhap?accessDenied");
    }
}

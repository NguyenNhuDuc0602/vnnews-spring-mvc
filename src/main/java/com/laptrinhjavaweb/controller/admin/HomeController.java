package com.laptrinhjavaweb.controller.admin;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.servlet.ModelAndView;

import com.laptrinhjavaweb.repository.CategoryRepository;
import com.laptrinhjavaweb.repository.CommentRepository;
import com.laptrinhjavaweb.repository.NewRepository;
import com.laptrinhjavaweb.repository.UserRepository;
import com.laptrinhjavaweb.service.INewService;

@Controller(value = "homeControllerOfAdmin")
public class HomeController {

    @Autowired
    private NewRepository newRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CommentRepository commentRepository;

    @Autowired
    private INewService newService;

    @RequestMapping(value = "/quan-tri/trang-chu", method = RequestMethod.GET)
    public ModelAndView homePage() {
        ModelAndView mav = new ModelAndView("admin/home");
        mav.addObject("totalNews", newRepository.count());
        mav.addObject("pendingNews", newRepository.countByStatus(INewService.STATUS_PENDING));
        mav.addObject("publishedNews", newRepository.countByStatus(INewService.STATUS_PUBLISHED));
        mav.addObject("totalViews", newRepository.sumViewCount());
        mav.addObject("totalCategories", categoryRepository.count());
        mav.addObject("totalUsers", userRepository.count());
        mav.addObject("totalComments", commentRepository.count());
        mav.addObject("topViewedNews", newService.findMostViewedNews());
        return mav;
    }
}

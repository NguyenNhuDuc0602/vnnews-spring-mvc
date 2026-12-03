package com.laptrinhjavaweb.controller.admin;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.servlet.ModelAndView;

import com.laptrinhjavaweb.service.ICommentService;

@Controller
public class CommentController {

    @Autowired
    private ICommentService commentService;

    @RequestMapping(value = "/quan-tri/binh-luan/danh-sach", method = RequestMethod.GET)
    public ModelAndView showList() {
        ModelAndView mav = new ModelAndView("admin/comment/list");
        mav.addObject("comments", commentService.findAllForAdmin());
        return mav;
    }
}

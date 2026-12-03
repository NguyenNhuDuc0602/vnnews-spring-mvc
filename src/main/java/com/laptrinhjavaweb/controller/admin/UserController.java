package com.laptrinhjavaweb.controller.admin;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.servlet.ModelAndView;

import com.laptrinhjavaweb.repository.RoleRepository;
import com.laptrinhjavaweb.service.IUserService;

@Controller
public class UserController {

    @Autowired
    private IUserService userService;

    @Autowired
    private RoleRepository roleRepository;

    @RequestMapping(value = "/quan-tri/nguoi-dung/danh-sach", method = RequestMethod.GET)
    public ModelAndView showList() {
        ModelAndView mav = new ModelAndView("admin/user/list");
        mav.addObject("users", userService.findAll());
        mav.addObject("roles", roleRepository.findAll());
        return mav;
    }
}

package com.laptrinhjavaweb.controller.admin;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import com.laptrinhjavaweb.dto.ShortVideoDTO;
import com.laptrinhjavaweb.service.ICategoryService;
import com.laptrinhjavaweb.service.IShortVideoService;

@Controller
public class ShortVideoController {

    @Autowired
    private IShortVideoService shortVideoService;

    @Autowired
    private ICategoryService categoryService;

    @RequestMapping(value = "/quan-tri/vnews-go/danh-sach", method = RequestMethod.GET)
    public ModelAndView showList() {
        ModelAndView mav = new ModelAndView("admin/shortvideo/list");
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String username = auth != null ? auth.getName() : null;
        boolean isAdmin = isAdmin(auth);
        mav.addObject("videos", shortVideoService.findAllForAdmin(username, isAdmin));
        return mav;
    }

    @RequestMapping(value = "/quan-tri/vnews-go/chinh-sua", method = RequestMethod.GET)
    public ModelAndView editPage(@RequestParam(value = "id", required = false) Long id) {
        ModelAndView mav = new ModelAndView("admin/shortvideo/edit");
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String username = auth != null ? auth.getName() : null;
        boolean isAdmin = isAdmin(auth);
        ShortVideoDTO model = id != null
                ? shortVideoService.findByIdForAdmin(id, username, isAdmin)
                : new ShortVideoDTO();
        if (model == null) {
            model = new ShortVideoDTO();
        }
        mav.addObject("model", model);
        mav.addObject("categories", categoryService.findAll());
        return mav;
    }

    private boolean isAdmin(Authentication auth) {
        return auth != null && auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }
}

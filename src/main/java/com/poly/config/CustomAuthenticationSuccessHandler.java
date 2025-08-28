package com.poly.config;

import com.poly.entity.User;
import com.poly.service.CustomUserDetails;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.security.core.Authentication;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.security.web.savedrequest.HttpSessionRequestCache;
import org.springframework.security.web.savedrequest.RequestCache;
import org.springframework.security.web.savedrequest.SavedRequest;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
public class CustomAuthenticationSuccessHandler implements AuthenticationSuccessHandler {

    private final RequestCache requestCache = new HttpSessionRequestCache();

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request,
                                        HttpServletResponse response,
                                        Authentication authentication) throws IOException {

        // ✅ Lưu user vào session
        Object principal = authentication.getPrincipal();
        if (principal instanceof CustomUserDetails customUserDetails) {
            User user = customUserDetails.getUser();
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
        }

        HttpSession session = request.getSession(false);

        // ⭐ 1. Ưu tiên pendingCartCourseId → auto-add
        if (session != null && session.getAttribute("pendingCartCourseId") != null) {
            response.sendRedirect("/cart/auto-add");
            return;
        }

        // 2. Nếu có redirectAfterLogin (public page như /about, /list, /search)
        if (session != null && session.getAttribute("redirectAfterLogin") != null) {
            String redirectUrl = (String) session.getAttribute("redirectAfterLogin");
            session.removeAttribute("redirectAfterLogin");
            response.sendRedirect(redirectUrl);
            return;
        }

        // 3. Nếu có SavedRequest (private page bị chặn)
        SavedRequest savedRequest = requestCache.getRequest(request, response);
        if (savedRequest != null) {
            response.sendRedirect(savedRequest.getRedirectUrl());
            return;
        }

        // 4. Fallback → /index
        response.sendRedirect("/index");
    }
}

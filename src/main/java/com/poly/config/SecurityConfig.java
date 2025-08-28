package com.poly.config;

import com.poly.entity.User;
import com.poly.service.CustomUserDetailsService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean; // Make sure this is imported
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.builders.AuthenticationManagerBuilder;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder; // Make sure this is imported
import org.springframework.security.crypto.password.PasswordEncoder; // Make sure this is imported
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.security.web.savedrequest.HttpSessionRequestCache;
import org.springframework.security.web.util.matcher.AntPathRequestMatcher;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Autowired
    private CustomUserDetailsService customUserDetailsService;
    
    @Autowired
    private CustomAuthenticationSuccessHandler customAuthenticationSuccessHandler;


    // THIS IS THE MISSING PART OR INCORRECTLY PLACED PART
    @Bean
    public PasswordEncoder passwordEncoder() { // This method defines the BCryptPasswordEncoder bean
        return new BCryptPasswordEncoder();
    }

    // You can keep configureGlobal or remove it if not needed depending on your
    // Spring Security version.
    // For Spring Security 6+, the DaoAuthenticationProvider is often configured
    // directly
    // within the SecurityFilterChain or implicitly.
    // Let's ensure DaoAuthenticationProvider is correctly set up for your
    // CustomUserDetailsService.

    @Bean
    public DaoAuthenticationProvider authenticationProvider() {
        DaoAuthenticationProvider authProvider = new DaoAuthenticationProvider();
        authProvider.setUserDetailsService(customUserDetailsService);
        authProvider.setPasswordEncoder(passwordEncoder());
        return authProvider;
    }

    // This method is often replaced by directly using authenticationProvider() in
    // HttpSecurity
    // For Spring Security 6+, it's more common to configure this directly in the
    // http.build() part.
    // Let's try removing configureGlobal and rely on the new way.
    /*
     * @Autowired
     * public void configureGlobal(AuthenticationManagerBuilder auth) throws
     * Exception {
     * auth.userDetailsService(customUserDetailsService).passwordEncoder(
     * passwordEncoder());
     * }
     */
//    @Bean
//    public AuthenticationSuccessHandler authenticationSuccessHandler() {
//        return (HttpServletRequest request, HttpServletResponse response, Authentication authentication) -> {
//            Object principal = authentication.getPrincipal();
//            if (principal instanceof com.poly.service.CustomUserDetails customUserDetails) {
//                User user = customUserDetails.getUser();
//                HttpSession session = request.getSession();
//                session.setAttribute("user", user);
//            }
//            response.sendRedirect("/index");
//        };
//    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(
                        "/", "/index", "/Login_Sigin", "/login", "/register",
                        "/search**", "/forgot-password", "/changePass", "/Policy", "/Terms", "/About", "/chatAI",
                        "/css/**", "/js/**", "/images/**", "/course-detail/**", "/list/**", "/upload/**",
                        "/cart/add/**",
                        // Favicon and PWA assets
                        "/favicon.ico", "/favicon.png", "/favicon.svg", "/apple-touch-icon.png", "/site.webmanifest"
                ).permitAll()
                .requestMatchers("/admin/**", "/Crud_Course", "/Crud_User", "/admin/discount",
                        "/Crud_Categories", "/Statistic_Revenue", "/admin/statistics/certificate",
                        "/admin/statistics/students")
                .hasRole("ADMIN")
                .requestMatchers("/profile", "/change-password-authenticated", "/CourseInProgess",
                        "/history-payment", "/cart", "/video-learning/**")
                .hasAnyRole("USER", "ADMIN")
                .anyRequest().authenticated()
            )
            .formLogin(form -> form
                .loginPage("/Login_Sigin")
                .loginProcessingUrl("/login")
                .usernameParameter("email")
                .successHandler(customAuthenticationSuccessHandler)
                .failureUrl("/Login_Sigin?error=true")
                .permitAll()
            )
            .logout(logout -> logout
                .logoutUrl("/logout")
                .logoutSuccessUrl("/index?logout")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .permitAll()
            )
            .exceptionHandling(exception -> exception
                .accessDeniedPage("/access-denied")
            )
            .requestCache(cache -> cache.requestCache(new HttpSessionRequestCache())); // ⭐ Không còn ?continue

        return http.build();
    }



}
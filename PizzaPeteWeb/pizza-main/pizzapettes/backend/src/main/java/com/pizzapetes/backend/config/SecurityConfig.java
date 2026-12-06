
package com.pizzapetes.backend.config;

import com.pizzapetes.backend.service.UserDetailsServiceImpl;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;

@Configuration
public class SecurityConfig {

    private final UserDetailsServiceImpl userDetailsService;

    public SecurityConfig(UserDetailsServiceImpl userDetailsService) {
        this.userDetailsService = userDetailsService;
    }

    // ======================================
    // PASSWORD ENCODER
    // ======================================

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    // ======================================
    // SECURITY CONFIGURATION
    // ======================================

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http)
            throws Exception {

        http

            // CSRF PROTECTION
            .csrf(csrf -> csrf
                .csrfTokenRepository(
                    CookieCsrfTokenRepository.withHttpOnlyFalse()
                )
            )

            // PUBLIC AND PRIVATE PAGES
            .authorizeHttpRequests(auth -> auth

                // PUBLIC PAGES
                .requestMatchers(
                    "/",
                    "/index.html",
                    "/menu.html",
                    "/auth.html"
                ).permitAll()

                // PUBLIC RESOURCES
                .requestMatchers(
                    "/css/**",
                    "/js/**",
                    "/images/**",
                    "/videos/**",
                    "/favicon.ico"
                ).permitAll()

                // AUTHENTICATION API
                .requestMatchers(
                    "/api/auth/csrf",
                    "/api/auth/register"
                ).permitAll()

                // OTHER API ROUTES REQUIRE AUTHENTICATION
                .anyRequest().authenticated()
            )

            // LOGIN
            .formLogin(form -> form

                .loginPage("/auth.html")

                .loginProcessingUrl("/login")

                .usernameParameter("email")

                .passwordParameter("password")

                .defaultSuccessUrl("/index.html", true)

                .failureUrl("/auth.html?error=true")

                .permitAll()
            )

            // REMEMBER ME - 14 DAYS
            .rememberMe(remember -> remember

                .key("pizza-petes-remember-me-secret-2026")

                .tokenValiditySeconds(14 * 24 * 60 * 60)

                .userDetailsService(userDetailsService)
            )

            // LOGOUT
            .logout(logout -> logout

                .logoutUrl("/logout")

                .logoutSuccessUrl("/index.html?logout=true")

                .invalidateHttpSession(true)

                .deleteCookies("JSESSIONID", "remember-me")

                .permitAll()
            );

        return http.build();
    }
}

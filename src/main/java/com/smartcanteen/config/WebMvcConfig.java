package com.smartcanteen.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.ViewControllerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    private final PortalAccessInterceptor portalAccessInterceptor;

    public WebMvcConfig(PortalAccessInterceptor portalAccessInterceptor) {
        this.portalAccessInterceptor = portalAccessInterceptor;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(portalAccessInterceptor).addPathPatterns("/api/**");
    }

    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        registry.addViewController("/student").setViewName("forward:/index.html");
        registry.addViewController("/kds").setViewName("forward:/kds.html");
        registry.addViewController("/admin").setViewName("forward:/admin.html");
    }
}

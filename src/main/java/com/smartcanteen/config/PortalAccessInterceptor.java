package com.smartcanteen.config;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpMethod;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.io.IOException;
import java.util.Collection;
import java.util.Set;

@Component
public class PortalAccessInterceptor implements HandlerInterceptor {

    private static final String ROLE_ATTRIBUTE = "portalRole";

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws IOException {
        String requiredRole = requiredRole(request);
        if (requiredRole == null) {
            return true;
        }

        HttpSession session = request.getSession(false);
        if (session != null && hasRequiredRole(session, requiredRole)) {
            return true;
        }

        response.sendError(session == null || session.getAttribute(ROLE_ATTRIBUTE) == null
                ? HttpServletResponse.SC_UNAUTHORIZED : HttpServletResponse.SC_FORBIDDEN);
        return false;
    }

    private boolean hasRequiredRole(HttpSession session, String requiredRole) {
        Object roles = session.getAttribute("portalRoles");
        Object currentRole = session.getAttribute(ROLE_ATTRIBUTE);
        boolean hasAdminOrKitchen = hasRole(roles, "KITCHEN") || hasRole(roles, "ADMIN")
                || "KITCHEN".equals(currentRole) || "ADMIN".equals(currentRole);
        if ("KITCHEN_OR_ADMIN".equals(requiredRole)) {
            return hasAdminOrKitchen;
        }
        return hasRole(roles, requiredRole)
                || requiredRole.equals(currentRole);
    }

    private boolean hasRole(Object roles, String role) {
        if (roles instanceof Collection<?> collection) {
            return collection.contains(role);
        }
        return false;
    }

    private String requiredRole(HttpServletRequest request) {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        String method = request.getMethod();

        if (path.startsWith("/api/dashboard/")
                || path.startsWith("/api/inventory")
                || path.startsWith("/api/notifications/")
                || path.startsWith("/api/wallet/")) {
            return "ADMIN";
        }

        if (HttpMethod.PATCH.matches(method) && path.matches("/api/menu/\\d+/toggle")) {
            return "ADMIN";
        }

        if (path.equals("/api/orders/kds/active")
                || (HttpMethod.PATCH.matches(method) && path.matches("/api/orders/\\d+/status"))) {
            return "KITCHEN";
        }

        if (path.equals("/api/orders") && HttpMethod.GET.matches(method)) {
            return "KITCHEN_OR_ADMIN";
        }

        if (path.matches("/api/orders/\\d+") && HttpMethod.GET.matches(method)) {
            return "KITCHEN_OR_ADMIN";
        }

        return null;
    }
}

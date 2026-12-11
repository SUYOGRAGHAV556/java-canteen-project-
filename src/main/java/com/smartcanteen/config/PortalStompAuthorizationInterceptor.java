package com.smartcanteen.config;

import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.MessagingException;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.Set;

@Component
public class PortalStompAuthorizationInterceptor implements ChannelInterceptor {

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        StompHeaderAccessor accessor = StompHeaderAccessor.wrap(message);
        if (accessor.getCommand() != StompCommand.SUBSCRIBE) {
            return message;
        }

        String destination = accessor.getDestination();
        if (destination == null) {
            return message;
        }

        Map<String, Object> sessionAttributes = accessor.getSessionAttributes();
        String role = sessionAttributes == null ? null : (String) sessionAttributes.get("portalRole");
        Object roles = sessionAttributes == null ? null : sessionAttributes.get("portalRoles");
        boolean kitchenOrAdmin = hasRole(roles, "KITCHEN") || hasRole(roles, "ADMIN")
                || "KITCHEN".equals(role) || "ADMIN".equals(role);
        boolean admin = hasRole(roles, "ADMIN") || "ADMIN".equals(role);

        if ("/topic/orders".equals(destination) && !kitchenOrAdmin) {
            throw new MessagingException("Staff authentication is required for the kitchen order stream");
        }
        if (("/topic/inventory-alerts".equals(destination)
                || "/topic/inventory-updates".equals(destination)
                || "/topic/notifications".equals(destination)) && !admin) {
            throw new MessagingException("Owner authentication is required for this stream");
        }

        return message;
    }

    private boolean hasRole(Object roles, String role) {
        if (roles instanceof Iterable<?> iterable) {
            for (Object value : iterable) {
                if (role.equals(value)) {
                    return true;
                }
            }
        }
        return false;
    }
}

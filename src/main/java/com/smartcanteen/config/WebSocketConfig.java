package com.smartcanteen.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.messaging.simp.config.ChannelRegistration;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;
import org.springframework.web.socket.server.HandshakeInterceptor;
import org.springframework.web.socket.server.support.HttpSessionHandshakeInterceptor;

@Configuration
@EnableWebSocketMessageBroker
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    private final PortalStompAuthorizationInterceptor portalStompAuthorizationInterceptor;

    public WebSocketConfig(PortalStompAuthorizationInterceptor portalStompAuthorizationInterceptor) {
        this.portalStompAuthorizationInterceptor = portalStompAuthorizationInterceptor;
    }

    @Override
    public void configureMessageBroker(MessageBrokerRegistry config) {
        // Enable a simple memory-based message broker for prefix /topic
        config.enableSimpleBroker("/topic");
        // Prefix for messages bound for methods annotated with @MessageMapping
        config.setApplicationDestinationPrefixes("/app");
    }

    @Override
    public void configureClientInboundChannel(ChannelRegistration registration) {
        registration.interceptors(portalStompAuthorizationInterceptor);
    }

    @Override
    public void registerStompEndpoints(StompEndpointRegistry registry) {
        HandshakeInterceptor sessionInterceptor = new HttpSessionHandshakeInterceptor();
        // WebSocket handshake endpoint with SockJS fallback
        registry.addEndpoint("/ws-canteen")
                .addInterceptors(sessionInterceptor)
                .withSockJS();

        // Also allow raw WebSocket without SockJS if client prefers
        registry.addEndpoint("/ws-canteen")
                .addInterceptors(sessionInterceptor);
    }
}

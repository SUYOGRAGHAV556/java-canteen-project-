package com.smartcanteen.dto;

import com.smartcanteen.model.Order;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.time.ZoneId;

import static org.junit.jupiter.api.Assertions.assertEquals;

class OrderResponseTimestampTest {

    @Test
    void includesServerOffsetInOrderTimestamps() {
        LocalDateTime createdAt = LocalDateTime.of(2026, 12, 12, 10, 15);
        LocalDateTime updatedAt = createdAt.plusMinutes(2);
        LocalDateTime estimatedPickupTime = createdAt.plusMinutes(12);
        Order order = new Order();
        order.setCreatedAt(createdAt);
        order.setUpdatedAt(updatedAt);
        order.setEstimatedPickupTime(estimatedPickupTime);

        OrderResponse response = new OrderResponse(order);
        ZoneId serverZone = ZoneId.systemDefault();

        assertEquals(createdAt.atZone(serverZone).toOffsetDateTime(), response.getCreatedAt());
        assertEquals(updatedAt.atZone(serverZone).toOffsetDateTime(), response.getUpdatedAt());
        assertEquals(estimatedPickupTime.atZone(serverZone).toOffsetDateTime(), response.getEstimatedPickupTime());
    }
}

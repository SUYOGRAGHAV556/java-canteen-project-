package com.smartcanteen.model;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartcanteen.dto.MenuItemToggleRequest;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class MenuItemAvailabilityJsonTest {

    private final ObjectMapper objectMapper = new ObjectMapper().findAndRegisterModules();

    @Test
    void exposesAvailabilityUsingTheFrontendPropertyName() throws Exception {
        MenuItem item = new MenuItem(
                "Test Meal", Category.MEALS, BigDecimal.TEN, "", "", true, false, 5);

        JsonNode json = objectMapper.readTree(objectMapper.writeValueAsString(item));

        assertTrue(json.has("available"));
        assertFalse(json.get("available").asBoolean());
        assertFalse(json.has("isAvailable"));
    }

    @Test
    void acceptsAvailabilityToggleRequestFromTheAdminUi() throws Exception {
        MenuItemToggleRequest request = objectMapper.readValue(
                "{\"available\":false}", MenuItemToggleRequest.class);

        assertFalse(request.getAvailable());
    }
}

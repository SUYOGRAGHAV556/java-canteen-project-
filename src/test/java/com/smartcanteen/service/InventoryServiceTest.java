package com.smartcanteen.service;

import com.smartcanteen.dto.InventoryAdjustRequest;
import com.smartcanteen.model.InventoryItem;
import com.smartcanteen.repository.InventoryItemRepository;
import com.smartcanteen.repository.RecipeIngredientRepository;
import org.junit.jupiter.api.Test;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.SimpMessagingTemplate;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class InventoryServiceTest {

    @Test
    void stockAdjustmentLoadsTheRowWithAWriteLock() {
        InventoryItemRepository inventoryRepository = mock(InventoryItemRepository.class);
        RecipeIngredientRepository recipeRepository = mock(RecipeIngredientRepository.class);
        SimpMessagingTemplate messagingTemplate = new NoOpMessagingTemplate();
        InventoryItem item = new InventoryItem(
                "Rice", BigDecimal.TEN, "kg", BigDecimal.ONE, BigDecimal.ONE);
        when(inventoryRepository.findByIdForUpdate(1L)).thenReturn(Optional.of(item));
        when(inventoryRepository.save(item)).thenReturn(item);

        InventoryService service = new InventoryService(
                inventoryRepository, recipeRepository, messagingTemplate);
        InventoryItem updated = service.adjustStock(
                1L, new InventoryAdjustRequest(BigDecimal.ONE, "Restock"));

        assertEquals(new BigDecimal("11"), updated.getCurrentStock());
        verify(inventoryRepository).findByIdForUpdate(1L);
        verify(inventoryRepository, never()).findById(1L);
    }

    private static class NoOpMessagingTemplate extends SimpMessagingTemplate {
        private NoOpMessagingTemplate() {
            super(new MessageChannel() {
                @Override
                public boolean send(Message<?> message) {
                    return true;
                }

                @Override
                public boolean send(Message<?> message, long timeout) {
                    return true;
                }
            });
        }

        @Override
        public void convertAndSend(String destination, Object payload) {
        }
    }
}

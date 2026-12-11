package com.smartcanteen.dto;

import com.smartcanteen.model.PaymentMethod;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;

public class OrderCreateRequest {

    @NotBlank(message = "Customer name is required")
    @Size(max = 80, message = "Customer name must be 80 characters or fewer")
    private String customerName;

    @Size(max = 30, message = "Customer phone must be 30 characters or fewer")
    private String customerPhone;

    @NotNull(message = "Payment method is required")
    private PaymentMethod paymentMethod = PaymentMethod.CASH_COUNTER;

    private String pickupTimeOption = "ASAP (10-15m)";
    private String specialInstructions;

    @NotEmpty(message = "Order must contain at least one item")
    private List<OrderItemDto> items;

    public OrderCreateRequest() {}

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getCustomerPhone() {
        return customerPhone;
    }

    public void setCustomerPhone(String customerPhone) {
        this.customerPhone = customerPhone;
    }

    public PaymentMethod getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(PaymentMethod paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getPickupTimeOption() {
        return pickupTimeOption;
    }

    public void setPickupTimeOption(String pickupTimeOption) {
        this.pickupTimeOption = pickupTimeOption;
    }

    public String getSpecialInstructions() {
        return specialInstructions;
    }

    public void setSpecialInstructions(String specialInstructions) {
        this.specialInstructions = specialInstructions;
    }

    public List<OrderItemDto> getItems() {
        return items;
    }

    public void setItems(List<OrderItemDto> items) {
        this.items = items;
    }
}

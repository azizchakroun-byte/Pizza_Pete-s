package com.PizzaPete.PizzaPete.Controller;

import com.PizzaPete.PizzaPete.entity.*;
import com.PizzaPete.PizzaPete.repository.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.util.Map;
import java.util.List;

@RestController
@RequestMapping("/api/orders")
public class Ordercontroller {
    private final OrderRepository orderRepo;
    private final UserRepository userRepo;
    private final CatalogRepository catalogRepo;

    public Ordercontroller(OrderRepository orderRepo, UserRepository userRepo, CatalogRepository catalogRepo) {
        this.orderRepo = orderRepo;
        this.userRepo = userRepo;
        this.catalogRepo = catalogRepo;
    }

    public record PizzaCustomization(String dough, String sauce, String cheese, List<String> toppings) {}

    public record CartItemRequest(
            @NotNull Long catalogId,
            @NotNull @Min(1) @Max(50) Integer quantity,
            PizzaCustomization customization) {}

    public record OrderRequest(
            @NotEmpty(message = "Le panier est vide") List<@Valid CartItemRequest> items,
            String deliveryAddress, String deliveryPhone, String deliveryInstructions) {}

    private static final Map<String, BigDecimal> DOUGH_PRICES = Map.of(
            "Classic", BigDecimal.ZERO, "Thin", BigDecimal.ZERO,
            "Whole wheat", new BigDecimal("1.00"), "Gluten-free", new BigDecimal("2.00"));
    private static final Map<String, BigDecimal> SAUCE_PRICES = Map.of(
            "Tomato", BigDecimal.ZERO, "Spicy tomato", new BigDecimal("0.50"),
            "Pesto", new BigDecimal("1.00"), "White garlic", new BigDecimal("1.00"));
    private static final Map<String, BigDecimal> CHEESE_PRICES = Map.of(
            "Mozzarella", BigDecimal.ZERO, "Vegan mozzarella", new BigDecimal("1.50"),
            "Extra mozzarella", new BigDecimal("1.50"), "Gorgonzola", new BigDecimal("1.50"));
    private static final Map<String, BigDecimal> TOPPING_PRICES = Map.of(
            "Pepperoni", new BigDecimal("1.25"), "Mushrooms", new BigDecimal("0.75"),
            "Black olives", new BigDecimal("0.75"), "Red onion", new BigDecimal("0.75"),
            "Roasted peppers", new BigDecimal("0.75"), "Fresh basil", new BigDecimal("0.50"),
            "Artichokes", new BigDecimal("1.00"), "Cherry tomatoes", new BigDecimal("0.75"));

    @PostMapping
    @Transactional
    public Order placeOrder(Authentication auth, @Valid @RequestBody OrderRequest req) {
        User user = userRepo.findByEmail(auth.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Utilisateur introuvable"));
        Order order = new Order();
        order.setUser(user);
        String deliveryAddress = blankToNull(req.deliveryAddress()) != null ? req.deliveryAddress().trim() : user.getAddress();
        String deliveryPhone = blankToNull(req.deliveryPhone()) != null ? req.deliveryPhone().trim() : user.getPhone();
        if (blankToNull(deliveryAddress) == null || blankToNull(deliveryPhone) == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Delivery address and phone are required");
        }
        order.setDeliveryAddress(deliveryAddress);
        order.setDeliveryPhone(deliveryPhone);
        order.setDeliveryInstructions(blankToNull(req.deliveryInstructions()));

        BigDecimal total = BigDecimal.ZERO;

        for (CartItemRequest itemReq : req.items()) {
            CatalogItem catalogItem = catalogRepo.findById(itemReq.catalogId())
                    .filter(c -> Boolean.TRUE.equals(c.getAvailable()))
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND,
                            "Produit introuvable ou indisponible: " + itemReq.catalogId()));

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setCatalogItem(catalogItem);
            orderItem.setQuantity(itemReq.quantity());
            BigDecimal extra = customizationPrice(itemReq.customization(), catalogItem.getCategory());
            orderItem.setUnitPrice(catalogItem.getPrix().add(extra));
            orderItem.setCustomization(formatCustomization(itemReq.customization()));

            order.getItems().add(orderItem);
            total = total.add(catalogItem.getPrix().add(extra).multiply(BigDecimal.valueOf(itemReq.quantity())));
        }

        order.setTotalPrice(total);
        return orderRepo.save(order);
    }

    private static String blankToNull(String value) { return value == null || value.isBlank() ? null : value; }

    private static BigDecimal customizationPrice(PizzaCustomization c, String category) {
        if (c == null) return BigDecimal.ZERO;
        if (!"PIZZA".equalsIgnoreCase(category)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Only pizzas can be customized");
        }
        BigDecimal price = optionPrice(DOUGH_PRICES, c.dough(), "dough")
                .add(optionPrice(SAUCE_PRICES, c.sauce(), "sauce"))
                .add(optionPrice(CHEESE_PRICES, c.cheese(), "cheese"));
        List<String> toppings = c.toppings() == null ? List.of() : c.toppings();
        if (toppings.size() > 8 || toppings.stream().distinct().count() != toppings.size()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Choose up to 8 different toppings");
        }
        for (String topping : toppings) price = price.add(optionPrice(TOPPING_PRICES, topping, "topping"));
        return price;
    }

    private static BigDecimal optionPrice(Map<String, BigDecimal> allowed, String value, String kind) {
        BigDecimal price = allowed.get(value);
        if (price == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid pizza " + kind);
        return price;
    }

    private static String formatCustomization(PizzaCustomization c) {
        if (c == null) return null;
        return "Dough: " + c.dough() + "; Sauce: " + c.sauce() + "; Cheese: " + c.cheese()
                + "; Toppings: " + String.join(", ", c.toppings() == null ? List.of() : c.toppings());
    }

    @GetMapping("/my-orders")
    public List<Order> getMyOrders(Authentication auth) {
        User user = userRepo.findByEmail(auth.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Utilisateur introuvable"));
        return orderRepo.findByUserIdOrderByCreatedAtDesc(user.getId());
    }
}

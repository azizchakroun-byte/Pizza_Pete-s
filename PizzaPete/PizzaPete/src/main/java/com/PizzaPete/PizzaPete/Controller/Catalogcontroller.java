package com.PizzaPete.PizzaPete.Controller;

import com.PizzaPete.PizzaPete.entity.CatalogItem;
import com.PizzaPete.PizzaPete.repository.CatalogRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/catalog")
public class Catalogcontroller {
    private final CatalogRepository catalogRepo;

    public Catalogcontroller(CatalogRepository catalogRepo) {
        this.catalogRepo = catalogRepo;
    }

    @GetMapping
    public List<CatalogItem> getMenu() {
        return catalogRepo.findByAvailableTrue();
    }
}
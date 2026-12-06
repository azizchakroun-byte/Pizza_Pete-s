package com.PizzaPete.PizzaPete.repository;

import com.PizzaPete.PizzaPete.entity.CatalogItem;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface CatalogRepository extends JpaRepository<CatalogItem, Long> {
    List<CatalogItem> findByAvailableTrue();
}
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available)
SELECT 'Margherita', 'La classique italienne', 'Moyenne', 'Fine', 'Sauce tomate, Mozzarella, Basilic', 14.00, true
    WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Margherita' AND taille = 'Moyenne');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available)
SELECT 'Pepperoni', 'Pepperoni épicé et fromage', 'Moyenne', 'Fine', 'Sauce tomate, Mozzarella, Pepperoni', 17.50, true
    WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Pepperoni' AND taille = 'Moyenne');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available)
SELECT '4 Fromages', 'Quatre fromages fondus', 'Grande', 'Épaisse', 'Mozzarella, Gorgonzola, Parmesan, Chèvre', 22.00, true
    WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = '4 Fromages' AND taille = 'Grande');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url)
SELECT 'Diavola', 'Spicy salami, tomato and mozzarella', 'Moyenne', 'Fine', 'Tomato, mozzarella, spicy salami, chili oil', 18.50, true, 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=1000&q=85'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Diavola' AND taille = 'Moyenne');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url)
SELECT 'Capricciosa', 'A generous Italian favourite', 'Moyenne', 'Fine', 'Tomato, mozzarella, ham, mushrooms, artichokes, olives', 19.50, true, 'https://images.unsplash.com/photo-1564936281291-294551497d81?auto=format&fit=crop&w=1000&q=85'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Capricciosa' AND taille = 'Moyenne');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url)
SELECT 'Prosciutto e Rucola', 'Parma ham with fresh rocket', 'Grande', 'Fine', 'Tomato, mozzarella, Parma ham, rocket, parmesan', 23.00, true, 'https://images.unsplash.com/photo-1664309641932-0e03e0771b97?auto=format&fit=crop&w=1000&q=85'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Prosciutto e Rucola' AND taille = 'Grande');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url)
SELECT 'Ortolana', 'Roasted seasonal vegetables', 'Moyenne', 'Fine', 'Tomato, mozzarella, zucchini, peppers, eggplant, basil', 18.00, true, 'https://images.unsplash.com/photo-1708075260187-5326f625b320?auto=format&fit=crop&w=1000&q=85'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Ortolana' AND taille = 'Moyenne');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url)
SELECT 'Marinara', 'Simple, classic and dairy-free', 'Moyenne', 'Fine', 'Tomato, garlic, oregano, extra virgin olive oil', 13.00, true, 'https://images.unsplash.com/photo-1564936281291-294551497d81?auto=format&fit=crop&w=1000&q=85'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Marinara' AND taille = 'Moyenne');

UPDATE catalog SET category = 'PIZZA' WHERE category IS NULL;

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Aranciata Rossa', 'Sicilian blood orange soda, bright and gently sparkling', '330 ml', '—', 'Blood orange, sparkling water', 5.50, true, '/images/drinks/Aranciata%20Rossa.png', 'DRINK'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Aranciata Rossa');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Berry Fizz', 'A sparkling blend of berries with a fresh citrus finish', '330 ml', '—', 'Mixed berries, lemon, sparkling water', 6.00, true, '/images/drinks/Berry%20Fizz.png', 'DRINK'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Berry Fizz');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Limonata al Basilico', 'Italian lemon soda lifted with fragrant fresh basil', '330 ml', '—', 'Lemon, basil, sparkling water', 5.50, true, '/images/drinks/Limonata%20al%20Basilico.png', 'DRINK'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Limonata al Basilico');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Peach Rosmarino', 'Peach sparkling soda with a delicate rosemary aroma', '330 ml', '—', 'Peach, rosemary, sparkling water', 6.00, true, '/images/drinks/Peach%20Rosmarino.png', 'DRINK'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Peach Rosmarino');

INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Tiramisù', 'Espresso-soaked savoiardi, mascarpone cream and cocoa', 'Portion', '—', 'Espresso, mascarpone, cocoa', 8.00, true, '/images/desserts/tiramisu.png', 'DESSERT'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Tiramisù');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Cannoli Siciliani', 'Crisp pastry shells filled with sweet ricotta cream', '2 pieces', '—', 'Ricotta, orange zest, pistachio', 7.50, true, '/images/desserts/cannoli.png', 'DESSERT'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Cannoli Siciliani');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Gelato della Casa', 'Creamy Italian gelato, served in the flavour of the day', '2 scoops', '—', 'Fresh milk, seasonal flavour', 6.50, true, '/images/desserts/Gelato.png', 'DESSERT'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Gelato della Casa');
INSERT INTO catalog (name, description, taille, pate, garnitures, prix, available, image_url, category)
SELECT 'Panna Cotta', 'Silky vanilla panna cotta with a bright berry coulis', 'Portion', '—', 'Vanilla, cream, berry coulis', 7.00, true, '/images/desserts/Panna%20Cotta.png', 'DESSERT'
WHERE NOT EXISTS (SELECT 1 FROM catalog WHERE name = 'Panna Cotta');

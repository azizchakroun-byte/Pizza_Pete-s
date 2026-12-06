
// ==========================================
// PIZZA PETE'S - MENU
// ==========================================

const products = [

    // ==========================================
    // PIZZAS
    // ==========================================

    {
        name: "Margherita",
        category: "pizzas",
        description: "Tomate, mozzarella, basilic frais et huile d'olive.",
        price: 18,
        image: "/images/pizzas/margherita.jpg"
    },
    {
        name: "Diavola",
        category: "pizzas",
        description: "Mozzarella, sauce tomate et salami épicé.",
        price: 25,
        image: "/images/pizzas/diavola.jpg"
    },
    {
        name: "Burrata",
        category: "pizzas",
        description: "Burrata crémeuse, tomates et basilic frais.",
        price: 32,
        image: "/images/pizzas/burrata.jpg"
    },
    {
        name: "Capricciosa",
        category: "pizzas",
        description: "Champignons, jambon, olives et mozzarella.",
        price: 27,
        image: "/images/pizzas/capricciosa.jpg"
    },
    {
        name: "Quattro Formaggi",
        category: "pizzas",
        description: "Une combinaison généreuse de quatre fromages.",
        price: 30,
        image: "/images/pizzas/quattro-formaggi.jpg"
    },
    {
        name: "Napoletana",
        category: "pizzas",
        description: "Tomate, anchois, câpres et olives.",
        price: 24,
        image: "/images/pizzas/napoletana.jpg"
    },
    {
        name: "Tartufo",
        category: "pizzas",
        description: "Une pizza raffinée aux saveurs délicates de truffe.",
        price: 35,
        image: "/images/pizzas/tartufo.jpg"
    },

    // ==========================================
    // DRINKS
    // ==========================================

    {
        name: "Berry Fizz",
        category: "drinks",
        description: "Une boisson pétillante aux fruits rouges.",
        price: 9,
        image: "/images/drinks/Berry Fizz.png"
    },
    {
        name: "Aranciata Rossa",
        category: "drinks",
        description: "Une boisson rafraîchissante à l'orange rouge.",
        price: 8,
        image: "/images/drinks/Aranciata Rossa.png"
    },
    {
        name: "Limonata al Basilico",
        category: "drinks",
        description: "Une limonade fraîche au citron et au basilic.",
        price: 8,
        image: "/images/drinks/Limonata al Basilico.png"
    },
    {
        name: "Peach Rosmarino",
        category: "drinks",
        description: "Une boisson délicate à la pêche et au romarin.",
        price: 9,
        image: "/images/drinks/Peach Rosmarino.png"
    },

    // ==========================================
    // EXTRA TOPPINGS
    // ==========================================

    {
        name: "Extra Mozzarella",
        category: "extras",
        description: "Une portion supplémentaire de mozzarella.",
        price: 4,
        image: "/images/extras/extra-mozzarella.jpg"
    },
    {
        name: "Extra Olives",
        category: "extras",
        description: "Olives savoureuses.",
        price: 3,
        image: "/images/extras/extra-olives.jpg"
    },
    {
        name: "Extra Mushrooms",
        category: "extras",
        description: "Champignons frais.",
        price: 4,
        image: "/images/extras/extra-mushrooms.jpg"
    },

    // ==========================================
    // DESSERTS
    // ==========================================

    {
        name: "Tiramisu",
        category: "desserts",
        description: "Le célèbre dessert italien au café et mascarpone.",
        price: 12,
        image: "/images/desserts/tiramisu.png"
    },
    {
        name: "Cannoli",
        category: "desserts",
        description: "Pâtisserie italienne croustillante et crémeuse.",
        price: 10,
        image: "/images/desserts/cannoli.png"
    },
    {
        name: "Gelato",
        category: "desserts",
        description: "Glace italienne onctueuse.",
        price: 9,
        image: "/images/desserts/Gelato.png"
    },
    {
        name: "Panna Cotta",
        category: "desserts",
        description: "Un dessert italien délicat et gourmand.",
        price: 11,
        image: "/images/desserts/Panna Cotta.png"
    },
    {
        name: "Crème Brûlée",
        category: "desserts",
        description: "Crème à la vanille avec une fine couche de caramel.",
        price: 11,
        image: "/images/desserts/Crème Brûlée.png"
    },

    // ==========================================
    // OFFERS
    // ==========================================

    {
        name: "Solo Experience",
        category: "offers",
        description: "Une pizza Margherita et une boisson.",
        price: 23,
        image: "/images/offers/solo-experience.jpg"
    },
    {
        name: "Duo Experience",
        category: "offers",
        description: "Deux pizzas et deux boissons.",
        price: 49,
        image: "/images/offers/duo-experience.jpg"
    },
    {
        name: "Family Experience",
        category: "offers",
        description: "Trois pizzas, quatre boissons et un dessert.",
        price: 85,
        image: "/images/offers/family-experience.jpg"
    }
];


// ==========================================
// CREATE PRODUCT CARD
// ==========================================

function createProductCard(product) {

    return `
        <article class="product-card reveal visible"
                 data-category="${product.category}">

            <div class="product-image">
                <img
                    src="${product.image}"
                    alt="${product.name}"
                    loading="lazy"
                    onerror="this.style.display='none'; console.error('Image introuvable :', this.src)"
                >
            </div>

            <div class="product-content">

                <h3>${product.name}</h3>

                <p>${product.description}</p>

                <div class="product-bottom">

                    <span class="product-price">
                        ${product.price} DT
                    </span>

                    <button
                        class="add-btn"
                        aria-label="Ajouter ${product.name}"
                        data-name="${product.name}">
                        +
                    </button>

                </div>

            </div>

        </article>
    `;
}


// ==========================================
// DISPLAY PRODUCTS
// ==========================================

const containers = {
    pizzas: "pizzaProducts",
    drinks: "drinkProducts",
    extras: "extraProducts",
    desserts: "dessertProducts",
    offers: "offerProducts"
};

function displayProducts() {

    Object.entries(containers).forEach(([category, id]) => {

        const container = document.getElementById(id);

        if (!container) {
            return;
        }

        const categoryProducts = products.filter(
            product => product.category === category
        );

        container.innerHTML = categoryProducts
            .map(createProductCard)
            .join("");

    });

}

displayProducts();


// ==========================================
// CATEGORY FILTERS
// ==========================================

const filterButtons = document.querySelectorAll(".filter-btn");

filterButtons.forEach(button => {

    button.addEventListener("click", () => {

        filterButtons.forEach(btn => {
            btn.classList.remove("active");
        });

        button.classList.add("active");

        const category = button.dataset.filter;

        document.querySelectorAll(".product-card").forEach(card => {

            if (
                category === "all" ||
                card.dataset.category === category
            ) {
                card.style.display = "";
            } else {
                card.style.display = "none";
            }

        });

        if (category !== "all") {

            const section = document.getElementById(category);

            if (section) {
                section.scrollIntoView({
                    behavior: "smooth",
                    block: "start"
                });
            }

        }

    });

});


// ==========================================
// CART DEMONSTRATION
// ==========================================

let cartCount = 0;

const cartCountElement = document.getElementById("cartCount");
const cartNotice = document.getElementById("cartNotice");

document.addEventListener("click", event => {

    const addButton = event.target.closest(".add-btn");

    if (!addButton) {
        return;
    }

    const productName = addButton.dataset.name;

    cartCount++;

    if (cartCountElement) {
        cartCountElement.textContent = cartCount;
    }

    if (cartNotice) {

        cartNotice.textContent =
            `${productName} ajouté au panier !`;

        cartNotice.classList.add("show");

        setTimeout(() => {
            cartNotice.classList.remove("show");
        }, 2500);

    }

});
